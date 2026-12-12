#!/usr/bin/env python3
"""Lint the MARSCOM APP knowledge articles in kb/.

Usage: python3 tools/kb_lint.py [path ...]
With no path it checks every kb/*.md except kb/README.md and files whose name
starts with an underscore (the template). Exit 0 when clean, 1 on any problem,
2 on a usage error. Standard library only.
"""
import re
import sys
from pathlib import Path

STATES = ("Draft", "Not validated", "Validated", "Archived")
AUDIENCES = ("member", "keymaster", "developer")
SECTIONS = ("Issue", "Environment", "Resolution", "Cause", "Metadata")
META_FIELDS = ("ID", "State", "Audience", "Sources", "Last checked", "Related GUIDE page")

URL_RE = re.compile(r"https?://\S+")
FENCE_RE = re.compile(r"^\s*(```|~~~)\s*(\S*)")

# Frequency-shaped: a number with a frequency unit, or a bare dotted
# number with three to six decimals (7.102, 14.1085).
FREQ_UNIT_RE = re.compile(r"(?<![\w.])\d[\d,]*(?:\.\d+)?\s*(?:[kKMG]?Hz)\b", re.I)
FREQ_DOT_RE = re.compile(r"(?<![\w.])\d{1,3}\.\d{3,6}(?!\d|\.\d)")
CHANNEL_RE = re.compile(r"\b(?:channel|chan|ch)\b[\s#:.-]*(?:index|id|no\.?|number)?[\s#:.-]*\d+", re.I)

# Call-sign-shaped: 1-2 letters, a digit, 1-4 letters (QX1QQ, QX4QQ, QX0QQ),
# or a digit-first prefix (4X4AB). An optional SSID follows: a bare digit
# (QX1QQ7), -N or /N (QX1QQ-7, QX1QQ/7), up to two digits (0-15). The call
# itself is group "call". N0CALL is the one allowed example, with or without
# an SSID.
CALL_RE = re.compile(r"\b(?P<call>[A-Z]{1,2}\d[A-Z]{1,4}|\d[A-Z]{1,2}\d[A-Z]{1,3})(?:[-/]?\d{1,2})?\b")
CALL_ALLOWED = {"N0CALL"}

KEY_WORDS = (
    (r"key[\s_-]*tapes?", "key tape"),
    (r"key[\s_-]*files?", "key file"),
    (r"key[\s_-]*material", "key material"),
    (r"keymat\b", "key material"),
    (r"MSCCipher\w*", "cipher library name"),
    (r"\bCRYPTO\b", "CRYPTO folder name"),
    (r"\brosters?\b", "roster"),
    (r"net[\s_-]*schedules?", "net schedule"),
    (r"pass[\s-]?phrase", "passphrase"),
    (r"BEGIN [A-Z ]*PRIVATE KEY", "private key block"),
    (r"\.key\b", ".key file"),
)

MSG_LINE_RE = re.compile(r"^\s*(?:ZCZC\b|NNNN\s*$|SUBJ[:/]|BT\s*$|PRIORITY:|MESSAGE TEXT\b)", re.I)
MSG_FENCE_TAGS = {"message", "msg", "text", "acp127", "acp126"}


def strip_urls(line):
    return URL_RE.sub(" ", line)


def parse(text):
    """Return (title, {section: body_lines})."""
    title = None
    sections = {}
    current = None
    in_fence = False
    for line in text.splitlines():
        if FENCE_RE.match(line):
            in_fence = not in_fence
        if not in_fence:
            m = re.match(r"^#\s+(.+?)\s*$", line)
            if m and title is None:
                title = m.group(1)
                current = None
                continue
            m = re.match(r"^##\s+(.+?)\s*$", line)
            if m:
                current = m.group(1)
                sections[current] = []
                continue
        if current is not None:
            sections[current].append(line)
    return title, sections


def meta_value(lines, field):
    """Value of '- Field: value' with any indented bullets that follow."""
    out = None
    for i, line in enumerate(lines):
        m = re.match(r"^[-*]\s+" + re.escape(field) + r"\s*:\s*(.*)$", line, re.I)
        if m:
            out = [m.group(1).strip()]
            for nxt in lines[i + 1:]:
                if re.match(r"^\s+[-*]\s+(.+)$", nxt):
                    out.append(re.match(r"^\s+[-*]\s+(.+)$", nxt).group(1).strip())
                else:
                    break
            break
    return out


def check_structure(text):
    problems = []
    title, sections = parse(text)
    if not title or title.startswith("<"):
        problems.append("missing Title (a single '# ' heading)")
    for name in SECTIONS:
        if name not in sections:
            problems.append("missing section '## %s'" % name)
        elif name != "Metadata" and not any(l.strip() for l in sections[name]):
            problems.append("section '## %s' is empty" % name)
    meta = sections.get("Metadata")
    if meta is None:
        return problems
    for field in META_FIELDS:
        val = meta_value(meta, field)
        if val is None:
            problems.append("Metadata field '%s' missing" % field)
            continue
        joined = " ".join(v for v in val if v)
        if not joined:
            problems.append("Metadata field '%s' is empty" % field)
        if field == "ID" and joined and not re.fullmatch(r"KB-\d{4}", joined):
            problems.append("ID must look like KB-0001, got '%s'" % joined)
        if field == "State" and joined and joined not in STATES:
            problems.append("State must be one of %s, got '%s'" % (", ".join(STATES), joined))
        if field == "Audience" and joined and joined not in AUDIENCES:
            problems.append("Audience must be one of %s, got '%s'" % (", ".join(AUDIENCES), joined))
        if field == "Last checked" and joined and not re.fullmatch(r"\d{4}-\d{2}-\d{2}", joined):
            problems.append("Last checked must be YYYY-MM-DD, got '%s'" % joined)
        if field == "Sources":
            srcs = [v for v in val[1:] if v] + ([val[0]] if val[0] else [])
            if not srcs:
                problems.append("at least one source is required")
    return problems


def check_forbidden(text):
    problems = []
    in_fence = False
    for n, raw in enumerate(text.splitlines(), 1):
        fm = FENCE_RE.match(raw)
        if fm:
            if not in_fence and fm.group(2).lower() in MSG_FENCE_TAGS:
                problems.append("line %d: message-text block (fenced '%s')" % (n, fm.group(2)))
            in_fence = not in_fence
            continue
        line = strip_urls(raw)
        if MSG_LINE_RE.match(line):
            problems.append("line %d: message-text header line" % n)
        freq = FREQ_UNIT_RE.search(line) or FREQ_DOT_RE.search(line)
        if freq:
            problems.append("line %d: frequency-shaped number '%s'" % (n, freq.group(0).strip()))
            ch = CHANNEL_RE.search(line)
            if ch:
                problems.append("line %d: channel index next to a frequency ('%s')" % (n, ch.group(0).strip()))
        for m in CALL_RE.finditer(line):
            if m.group("call") not in CALL_ALLOWED:
                problems.append("line %d: call-sign-shaped token '%s'" % (n, m.group(0)))
        for pat, label in KEY_WORDS:
            km = re.search(pat, line, 0 if pat == r"\bCRYPTO\b" else re.I)
            if km:
                problems.append("line %d: forbidden word (%s): '%s'" % (n, label, km.group(0)))
    return problems


def lint_text(text):
    return check_structure(text) + check_forbidden(text)


def default_files(root):
    kb = root / "kb"
    return sorted(p for p in kb.glob("*.md") if p.name != "README.md" and not p.name.startswith("_"))


def main(argv):
    root = Path(__file__).resolve().parent.parent
    files = [Path(a) for a in argv] if argv else default_files(root)
    bad = 0
    for path in files:
        try:
            text = path.read_text(encoding="utf-8")
        except OSError as exc:
            print("%s: cannot read: %s" % (path, exc))
            return 2
        for p in lint_text(text):
            print("%s: %s" % (path, p))
            bad += 1
    if bad:
        print("kb_lint: %d problem(s) in %d file(s)" % (bad, len(files)))
        return 1
    print("kb_lint: %d article(s) clean" % len(files))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
