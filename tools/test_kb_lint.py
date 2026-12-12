# Test calls are made up; never use a real call sign in this public repo.
"""Tests for tools/kb_lint.py. Run: python3 -m unittest tools/test_kb_lint.py -v"""
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import kb_lint  # noqa: E402

GOOD = """# Example issue on the alpha build

## Issue

How do I start?

## Environment

Alpha build, any service.

## Resolution

1. Sign up.
2. Wait for approval.

## Cause

Not applicable.

## Metadata

- ID: KB-0001
- State: Draft
- Audience: member
- Sources:
  - https://marscom.app/devices
- Last checked: 2026-12-12
- Related GUIDE page: none
"""


def bad(old, new):
    assert old in GOOD, old
    return GOOD.replace(old, new)


class StructureTests(unittest.TestCase):
    def test_good_sample_is_clean(self):
        self.assertEqual(kb_lint.lint_text(GOOD), [])

    def test_missing_section(self):
        text = bad("## Cause\n\nNot applicable.\n\n", "")
        self.assertTrue(any("Cause" in p for p in kb_lint.lint_text(text)))

    def test_empty_section(self):
        text = bad("How do I start?", "")
        self.assertTrue(any("'## Issue' is empty" in p for p in kb_lint.lint_text(text)))

    def test_missing_title(self):
        text = bad("# Example issue on the alpha build\n", "")
        self.assertTrue(any("Title" in p for p in kb_lint.lint_text(text)))

    def test_invalid_state(self):
        text = bad("State: Draft", "State: Maybe")
        self.assertTrue(any("State must be" in p for p in kb_lint.lint_text(text)))

    def test_all_states_accepted(self):
        for st in kb_lint.STATES:
            self.assertEqual(kb_lint.lint_text(bad("State: Draft", "State: " + st)), [])

    def test_no_source(self):
        text = bad("- Sources:\n  - https://marscom.app/devices\n", "- Sources:\n")
        self.assertTrue(any("source" in p for p in kb_lint.lint_text(text)))

    def test_inline_source_counts(self):
        text = bad("- Sources:\n  - https://marscom.app/devices\n", "- Sources: https://marscom.app/devices\n")
        self.assertEqual(kb_lint.lint_text(text), [])

    def test_missing_metadata_field(self):
        text = bad("- Related GUIDE page: none\n", "")
        self.assertTrue(any("Related GUIDE page" in p for p in kb_lint.lint_text(text)))

    def test_bad_date_and_id(self):
        text = bad("2026-12-12", "12 Dec").replace("KB-0001", "KB-1")
        probs = kb_lint.lint_text(text)
        self.assertTrue(any("YYYY-MM-DD" in p for p in probs))
        self.assertTrue(any("KB-0001" in p for p in probs))


class ForbiddenTests(unittest.TestCase):
    def flagged(self, extra, needle):
        probs = kb_lint.lint_text(bad("1. Sign up.", extra))
        self.assertTrue(any(needle in p for p in probs), probs)

    def test_frequency_unit(self):
        self.flagged("1. Tune to 7 MHz.", "frequency")

    def test_frequency_dotted(self):
        self.flagged("1. Use 14.1085 for the test.", "frequency")

    def test_channel_next_to_frequency(self):
        self.flagged("1. Channel 5 is 7.1020.", "channel index")

    def test_call_sign(self):
        self.flagged("1. Ask QX1QQ.", "call-sign")

    def test_call_sign_other_shapes(self):
        self.flagged("1. Ask QX4QQ.", "call-sign")
        self.flagged("1. Ask QX0QQ.", "call-sign")

    def test_n0call_allowed(self):
        self.assertEqual(kb_lint.lint_text(bad("1. Sign up.", "1. Use N0CALL as the example.")), [])

    # The calls in the SSID tests below are made up: Q and X prefixes that
    # are not issued amateur prefixes. Never use a real call sign here.
    def test_call_trailing_digit(self):
        self.flagged("1. Ask QX9QQ7.", "call-sign")
        self.flagged("1. Ask QX9QQ15.", "call-sign")

    def test_call_trailing_digit_reports_whole_token(self):
        self.flagged("1. Ask QX9QQ15.", "'QX9QQ15'")

    def test_call_ssid_dash(self):
        self.flagged("1. Ask QX9QQ-7.", "'QX9QQ-7'")
        self.flagged("1. Ask QX9QQ-15.", "'QX9QQ-15'")

    def test_call_ssid_slash(self):
        self.flagged("1. Ask QX9QQ/7.", "'QX9QQ/7'")
        self.flagged("1. Ask QX9QQ/15.", "'QX9QQ/15'")

    def test_digit_first_call_ssid(self):
        self.flagged("1. Ask 4QX4QQ7.", "'4QX4QQ7'")
        self.flagged("1. Ask 4QX4QQ-3.", "'4QX4QQ-3'")

    def test_n0call_with_ssid_allowed(self):
        for form in ("N0CALL-7", "N0CALL/7", "N0CALL7", "N0CALL-15"):
            self.assertEqual(kb_lint.lint_text(bad("1. Sign up.", "1. Use " + form + ".")), [], form)

    def test_plain_tokens_with_digits_pass(self):
        ok = "1. Use RSP2, FT857D, ACP127, T1 and H1 at 22.3 on Linux."
        self.assertEqual(kb_lint.lint_text(bad("1. Sign up.", ok)), [])

    def test_key_words(self):
        for phrase in ("Load the key tape.", "Copy the key file.", "The roster is kept.", "See the net schedule."):
            self.flagged("1. " + phrase, "forbidden word")

    def test_message_block(self):
        self.flagged("```message\nHello\n```", "message-text")

    def test_message_header(self):
        self.flagged("ZCZC 001", "message-text")

    def test_url_digits_ignored(self):
        text = bad("https://marscom.app/devices", "https://example.org/a/14.1085/x")
        self.assertEqual(kb_lint.lint_text(text), [])

    def test_ordinary_tokens_pass(self):
        ok = "1. Use an FT-857D, an RSP2, STANAG 5066 and ACP 127 at T1 on Linux Mint 22.3."
        self.assertEqual(kb_lint.lint_text(bad("1. Sign up.", ok)), [])


class CommandTests(unittest.TestCase):
    def test_main_exit_codes(self):
        with tempfile.TemporaryDirectory(dir=str(Path(__file__).resolve().parent)) as d:
            good = Path(d) / "good.md"
            good.write_text(GOOD, encoding="utf-8")
            badf = Path(d) / "bad.md"
            badf.write_text(bad("State: Draft", "State: Nope"), encoding="utf-8")
            self.assertEqual(kb_lint.main([str(good)]), 0)
            self.assertEqual(kb_lint.main([str(badf)]), 1)

    def test_default_skips_template_and_readme(self):
        names = [p.name for p in kb_lint.default_files(Path(__file__).resolve().parent.parent)]
        self.assertNotIn("_template.md", names)
        self.assertNotIn("README.md", names)

    def test_repo_articles_are_clean(self):
        self.assertEqual(kb_lint.main([]), 0)


if __name__ == "__main__":
    unittest.main()
