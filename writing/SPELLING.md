# Spelling: Oxford English

All original prose in this organisation's documentation uses British spelling in Oxford University Press
style ("Oxford spelling"), not mainstream British spelling and not American spelling. These are three
different things, and Oxford spelling in particular is easy to get wrong by assuming it means the same as
general British spelling.

## The `-ize` Group

Oxford spelling uses **`-ize`**, not `-ise`, for verbs formed with the Greek `-izo` suffix, and for their
derived nouns:

organize, organization; recognize; realize; prioritize; characterize; criticize; synthesize; summarize;
authorize; capitalize.

This is the one point where Oxford spelling agrees with American spelling and disagrees with the more common
"-ise everywhere" British convention. Don't default to `-ise` on these words on the assumption that British
means `-ise`; for this specific group, it doesn't.

## The `-yse` Group: an Exception Inside the Exception

A small set of verbs takes **`-yse`**, never `-yze`, in Oxford spelling, because they aren't part of the
Greek `-izo` group at all:

analyse, analyser, catalyse, paralyse, electrolyse, breathalyse.

American spelling uses `-yze` here (analyze). Oxford spelling does not switch these to `-ize`/`-ize`-family
endings; write `analyse`, not `analyze` and not `analize`.

## Verbs That Are Always `-ise`

A separate set of verbs never had an `-ize` form in any dialect, because they aren't built from the `-izo`
suffix pattern. These are `-ise` in every English variety, Oxford included:

advertise, advise, arise, chastise, circumcise, comprise, compromise, despise, devise, disguise, exercise,
franchise, improvise, incise, revise, supervise, surmise, surprise, televise.

## Standard British Spellings (Unaffected by `-ize`/`-ise`)

These follow ordinary British spelling regardless of the `-ize` question:

| British (use this) | American (don't use) |
|---|---|
| colour, behaviour, favour, honour | color, behavior, favor, honor |
| centre, metre, litre, fibre, calibre | center, meter, liter, fiber, caliber |
| defence, offence | defense, offense |
| grey | gray |
| travelled, travelling, modelled, modelling, cancelled, labelled, signalling | traveled, traveling, modeled, canceled, labeled, signaling |
| catalogue, dialogue | catalog, dialog |
| judgement | judgment |

## Noun/Verb Spelling Pairs

British English spells some words differently as a noun versus a verb. Both forms are Oxford spelling; use
the one that matches the word's role in the sentence:

- **licence** (noun: "a licence to operate") vs **license** (verb: "to license the software").
- **practice** (noun: "house practice") vs **practise** (verb: "practise good hygiene").

## What This Does Not Apply To

Never change the spelling of:

- A proper noun, product name, or third-party API/field name, even when the vendor spells it the American
  way. The GNU General Public **License** is named that way regardless of British `licence`/`license` rules;
  an AWS API field called `Color` or `Authorization` stays exactly as AWS spells it.
- A code identifier: a variable, function, class, file, or package name. Renaming
  `aws_cost_analysis.get_daily_colors()` to `get_daily_colours()` breaks the code; don't do it. Spelling
  rules apply to prose, not to the language a program is written in.
- `dialog` when it names a UI element (a "dialog box"), since that's the fixed technical term software
  documentation uses regardless of the general `dialogue` spelling rule above.
- **`program`**, when it means a computer program. Even mainstream British English spells this one the
  American way; `programme` is reserved for a broadcast, a schedule, or a plan of action, none of which come
  up often in engineering documentation.

## Quotation Punctuation

Use logical (British) punctuation with quotation marks: a comma or full stop goes inside the closing
quotation mark only when it's actually part of the quoted material, otherwise it goes outside.

- A task's name should state "the effect", not "the mechanism". The comma and full stop aren't part of
  either quoted word, so both sit outside the closing quotation mark.
- He said, "the build is broken." Here the full stop is part of what was said, so it stays inside.

This overrides the American convention (comma and full stop always inside the quotation mark) that some
general technical-writing style guides default to.
