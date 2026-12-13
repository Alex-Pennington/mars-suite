# library: curated documents

`library/` is the curated document library for MARSCOM APP. It sits beside the source in
mars-suite.

## What goes here

Documents that may be public, curated by Alex. Nothing is added without him.

## Source

The documents come from Alex's PUBLIC_LIBRARY share on uror, copied 2026-12-13. The PDFs are as
received, byte for byte; only a few file names have a typo fixed. [`INDEX.md`](INDEX.md) lists every
document with its sha256 and original path, and records what was dropped and renamed.

## Layout and citing

Files sit at `library/<category>/<file>.pdf`, with a text copy `<file>.txt` beside each PDF. The
text copy marks every page start with a line `=== page N ===`. Cite a passage as
`mars-suite/library/<path>`, page N. The page number is the PDF page, which is the number in the
`=== page N ===` line.

## How it is used

The help agent searches `kb/` first and then this library.

## Public rules

The same rules as [`kb/`](../kb/README.md#public-rules) apply to every document here. No
recordings or audio, no frequencies or channel indexes, no call signs, no keys or CUI, no content
from private repositories.
