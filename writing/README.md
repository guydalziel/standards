# writing

Cross-cutting technical writing conventions for all prose in this organization's documentation: READMEs,
standards docs, architecture notes, and code comments/docstrings. Not scoped to one language or tool.

Derived from the USU Engineering Writing Center's technical writing standards, number-expression rules,
tables and figures guidance, and common grammar mistakes page. Adapted for software engineering documentation
rather than printed academic reports, and written in Oxford English throughout.

The sentence and paragraph limits, and the rules for procedural text, come from ASD-STE100 (Simplified
Technical English). This standard adopts that standard's writing rules only, not its dictionary of approved
words, and it doesn't adopt its American spelling. Oxford English governs throughout.

- [`VOICE.md`](VOICE.md): descriptive text. Active voice, tone, readability, sentence and paragraph limits,
  noun clusters, narrative perspective, and the deliberate departures from the source material.
- [`PROCEDURES.md`](PROCEDURES.md): procedural text. One instruction per sentence, imperative mood, warnings
  before the step they guard, and the tighter sentence limit that applies to steps.
- [`SPELLING.md`](SPELLING.md): Oxford spelling specifically (not the same as general British spelling), and
  what's exempt from it (proper nouns, code identifiers, third-party API names).
- [`NUMBERS.md`](NUMBERS.md): when to spell out a number versus use a numeral, with an identifiers exception
  for port numbers, exit codes, and version numbers.
- [`GRAMMAR.md`](GRAMMAR.md): comma, semicolon, and punctuation rules, including the British logical
  quotation-punctuation convention.
- [`TABLES.md`](TABLES.md): Markdown table formatting.
- [`skills/writing-standards/`](skills/writing-standards/): a Claude Code skill that applies all of the
  above when writing or reviewing prose.

See the [repo root README](../README.md) for how this fits alongside the other standards domains.
