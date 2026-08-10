---
name: writing-standards
description: 'Use when writing or reviewing prose in this organization''s repositories: READMEs, standards docs, architecture notes, docstrings, and code comments. Also use when choosing British vs American spelling, fixing passive voice, expressing numbers, formatting a table, or writing procedural steps and runbooks. Not for code identifiers, third-party proper nouns or API names, or a LICENSE file''s own wording.'
---

# Writing Standards

## When to Use This

Applies to prose: READMEs, standards docs, architecture notes, docstrings, and comments. Not code identifiers,
not third-party proper nouns or API names, not legal text such as a `LICENSE` file's own wording.

## Classify the Section First

Every `##` section is either procedural or descriptive, and the two follow different rules. Classify by
section, not by file: a README's overview is descriptive and its usage section is procedural.

- **Procedural** (tells the reader to do something): [`../../PROCEDURES.md`](../../PROCEDURES.md). One
  instruction per sentence, imperative mood, 20 words per sentence, no `-ing` forms, warnings before the step
  they guard.
- **Descriptive** (explains, describes, or lists facts): [`../../VOICE.md`](../../VOICE.md). 25 words per
  sentence, six sentences per paragraph, simple tenses preferred.

The rest of the rules (spelling, numbers, grammar, tables) apply to both.

## Writing New Prose

Read [`../../VOICE.md`](../../VOICE.md) for voice and structure, [`../../PROCEDURES.md`](../../PROCEDURES.md)
if any part of what you're writing is procedural, [`../../SPELLING.md`](../../SPELLING.md) for Oxford
spelling, and [`../../NUMBERS.md`](../../NUMBERS.md) for number expression. Apply them directly as you write;
don't draft first and correct after.

## Reviewing Existing Prose

Check, in this order:

1. **Check spelling** ([`../../SPELLING.md`](../../SPELLING.md)).
   - Oxford `-ize` where it applies; `-yse` for `analyse`, `catalyse`, and `paralyse`.
   - Standard British spellings elsewhere: `colour`, `centre`, `travelled`.
   - Confirm nothing exempt got changed: code identifiers, proper nouns, third-party API field names.
   - Leave `program` (computer sense) and `dialog` (UI sense) as they are.
2. **Check number expression** ([`../../NUMBERS.md`](../../NUMBERS.md)).
   - Zero through nine spelled out; 10 and above as numerals.
   - Identifiers are always numerals: port numbers, exit codes, version numbers.
   - Measured quantities are always numerals.
3. **Check grammar and punctuation** ([`../../GRAMMAR.md`](../../GRAMMAR.md)).
   - Comma splices, run-ons, and dangling modifiers.
   - The Oxford comma.
   - Logical (not American) quotation punctuation.
4. **Check any tables** ([`../../TABLES.md`](../../TABLES.md)).
   - A lead-in sentence introduces the table.
   - Units sit in the header, not in every cell.
   - Numeric columns are right-aligned.
5. **Check descriptive sections** ([`../../VOICE.md`](../../VOICE.md)).
   - Active voice. Sentences within 25 words, paragraphs within six sentences.
   - Noun clusters within three nouns.
   - No filler words and no vague generalizations.
   - One term per concept, used consistently.
   - Narrative perspective matches: second person for instructions, neutral third person for rules.
6. **Check procedural sections** ([`../../PROCEDURES.md`](../../PROCEDURES.md)).
   - One instruction per sentence, imperative and verb-first.
   - Sentences within 20 words. Sequences written as numbered lists.
   - No `-ing` forms. Helper words kept.
   - A warning sits before the step it guards.
   - No rationale wedged into a step.

## Auditing an Existing Repository

Read every Markdown file and every docstring/comment written as prose (not the code itself). Flag deviations
per the checklist above. Fix directly rather than just flagging, the same way [`../../../gitlab/skills/gitlab-standards/SKILL.md`](../../../gitlab/skills/gitlab-standards/SKILL.md)
fixes a name/path mismatch on sight rather than only reporting it.
