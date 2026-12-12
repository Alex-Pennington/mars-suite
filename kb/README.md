# kb: knowledge articles for MARSCOM APP operators

`kb/` holds short knowledge articles that answer the questions operators of MARSCOM APP ask.
It follows Knowledge-Centered Service (KCS): an article is a complete thought, not a complete
sentence, built from a real question, and fixed when it is found wrong. Each article covers one
issue and uses the fields of KCS Technique 4.1.

This folder is public. Everything in it is public the moment it lands.

## Article fields

Copy [`_template.md`](_template.md) to `kb/<short-name>.md`. Every article has:

| Field | Where | What |
|---|---|---|
| Title | the `# ` heading | The main issue on the main environment |
| Issue | `## Issue` | The operator's words |
| Environment | `## Environment` | Build, radio type, service, world, language, screen |
| Resolution | `## Resolution` | The answer, or numbered steps |
| Cause | `## Cause` | Why it happens, or "Not applicable." |
| Metadata | `## Metadata` | ID, State, Audience, Sources, Last checked, Related GUIDE page |

## States

| State | Meaning |
|---|---|
| Draft | Written from a source. Nobody has validated it. Do not treat it as settled. |
| Not validated | A published article that was flagged or corrected and is waiting for another check. |
| Validated | Alex validated it. An article that describes screen steps may instead be validated by a passing walk. |
| Archived | No longer true or no longer needed. Kept for the record. |

Only Alex, or a passing walk for an article that describes screen steps, moves an article to
Validated. An agent never does.

## Public rules

- No recordings or audio.
- No frequencies and no channel indexes.
- Name a station by its alpha unit, never by its call sign. `N0CALL` is the one allowed example.
- No names or call signs of people.
- No keys, key tapes, key files, rosters, net schedules, message text or CUI.
- No content from private repositories. Describe behaviour; do not paste code.
- Every claim has a source. Mark what you did not read as "unchecked".

## Check an article

```
python3 tools/kb_lint.py              # every article in kb/
python3 tools/kb_lint.py kb/one.md    # one file
python3 -m unittest tools/test_kb_lint.py
```

The lint checks every `kb/*.md` except this README and files that start with an underscore.
It fails (exit 1) on a missing field, an invalid state, no source, a frequency-shaped number, a
channel index beside a frequency, a call-sign-shaped token, a key or tape word, or a block of
message text. A good article can still trip it; reword the article rather than weaken the lint.

## How agents use it

- The help agent on a station searches `kb/` first, then the GUIDE pages, then docs and code. It
  cites the article it used.
- Agents that write articles follow the `marscom-helpdesk` skill: reuse an existing article before
  writing a new one, state Draft, and run the lint before every pull request.
- A wrong article is flagged or corrected and set to Not validated. It is not published as is.
- Articles land by pull request on `main`.
- The curated document library in [`../library/`](../library/README.md) is searched after `kb/`.
