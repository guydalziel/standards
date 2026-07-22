---
name: writing-standards
description: House technical writing standard, Oxford English (organize/analyse spelling, active voice, number expression, grammar, and table formatting), for all prose in READMEs, standards docs, architecture notes, and code comments. Use when writing or reviewing any prose in this organisation's repositories.
---

# Writing Standards

## When to Use This

Applies to prose: READMEs, standards docs, architecture notes, docstrings, and comments. Not code identifiers,
not third-party proper nouns or API names, not legal text such as a `LICENSE` file's own wording.

## Writing New Prose

Read [`../../VOICE.md`](../../VOICE.md) for voice and structure, [`../../SPELLING.md`](../../SPELLING.md)
for Oxford spelling, and [`../../NUMBERS.md`](../../NUMBERS.md) for number expression. Apply all three
directly as you write; don't draft first and correct after.

## Reviewing Existing Prose

Check, in this order:

1. **Spelling** ([`../../SPELLING.md`](../../SPELLING.md)): Oxford `-ize` where it applies, `-yse` for
   `analyse`/`catalyse`/`paralyse`, standard British spellings elsewhere (`colour`, `centre`, `travelled`).
   Confirm nothing exempt got changed: code identifiers, proper nouns, third-party API field names,
   `program` (computer sense), `dialog` (UI sense).
2. **Numbers** ([`../../NUMBERS.md`](../../NUMBERS.md)): zero through nine spelled out, 10+ as numerals,
   except identifiers (port numbers, exit codes, versions) and measured quantities, which are always
   numerals.
3. **Grammar and punctuation** ([`../../GRAMMAR.md`](../../GRAMMAR.md)): comma splices, run-ons, dangling
   modifiers, the Oxford comma, and logical (not American) quotation punctuation.
4. **Tables** ([`../../TABLES.md`](../../TABLES.md)), if any are present: introduced by a lead-in sentence,
   units in the header, numeric columns right-aligned.
5. **Voice** ([`../../VOICE.md`](../../VOICE.md)): active voice, short paragraphs and sentences, no filler
   words, no vague generalisations, narrative perspective matches the content (second person for
   instructions, neutral third person for rules).

## Auditing an Existing Repository

Read every Markdown file and every docstring/comment written as prose (not the code itself). Flag deviations
per the checklist above. Fix directly rather than just flagging, the same way [`../../../gitlab/skills/gitlab-standards/SKILL.md`](../../../gitlab/skills/gitlab-standards/SKILL.md)
fixes a name/path mismatch on sight rather than only reporting it.
