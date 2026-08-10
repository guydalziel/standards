# Procedural Writing

Rules for text that tells a reader to do something: a README usage section, a runbook, a troubleshooting note,
the numbered steps in a skill. Adapted from ASD-STE100 (Simplified Technical English), the controlled-language
standard the aerospace and defence industries use for maintenance documentation.

ASD-STE100 is the copyright of the AeroSpace and Defence Industries Association of Europe. Every rule below is
stated in house wording and adapted for software documentation. This standard adopts the writing rules only.
It doesn't adopt the STE dictionary of approved words, which is aerospace maintenance vocabulary and has
almost no overlap with software.

See [`VOICE.md`](VOICE.md) for descriptive text. The two sets overlap, but procedural text is held to the
tighter limits below. A reader who follows a procedure acts on each sentence, rather than reading a passage
for understanding.

## Which Rules Apply

Classify by section, not by file. A README holds an overview and a usage section, and each `##` section
follows the rules for its own kind.

| The section | Kind | Governed by |
|---|---|---|
| Tells the reader to do something | procedural | this document |
| Explains, describes, or lists facts | descriptive | [`VOICE.md`](VOICE.md) |

A step states an instruction and nothing else. Rationale for why the step exists belongs in a descriptive
paragraph before the list, or in a note after it. Don't wedge it into the step.

## One Instruction per Sentence

A sentence carries one action. Two actions need two sentences, or two steps.

- Wrong: "Run `hatch run test`, then run `hatch run ruff check .` and fix anything it reports."
- Right: three numbered steps, one action each.

## Start with the Verb

Write an instruction in the imperative, verb first. The reader is the implied subject, so don't name them.

- Wrong: "The test suite should be run before you push."
- Wrong: "You will want to run the test suite."
- Right: "Run the test suite before you push."

## Sentence Length: 20 Words

Keep a procedural sentence to 20 words or fewer. A step that doesn't fit is usually two steps.

This is tighter than the 25-word limit [`VOICE.md`](VOICE.md) sets for descriptive text.

## Paragraph Length: Six Sentences

Keep a procedural paragraph to six sentences or fewer. Prose that runs longer is usually a numbered list that
hasn't been written as one yet.

## Write a Sequence as a Numbered List

A sequence of actions is a numbered list, one action per item. It isn't a paragraph strung together with
`then` and `after that`.

- Wrong: "Clone the repo, then run the bootstrap script, and after that commit the generated block."
- Right:

  1. Clone the repository.
  2. Run `terraform/docs/bootstrap-module-docs.sh`.
  3. Commit the generated reference block.

## Keep the Helper Words

[`VOICE.md`](VOICE.md) covers this rule, and it applies here with more force. The 20-word limit is the reason
people drop articles and relative pronouns in the first place.

- Wrong: "Edit file bootstrap script created."
- Right: "Edit the file that the bootstrap script created."

If a step only fits the limit by losing its helper words, split the step instead.

## Put a Warning Before the Step

A warning or a caution goes immediately before the step it guards, never after it. A reader who meets the
warning after the action has already taken the action.

Start a warning with the command form, not with a description of the hazard.

- Wrong: "Note that state file corruption is possible here."
- Right: "Back up the state file before you run this command. A failed apply can leave it unusable."

## Use a Vertical List for Branching Conditions

More than two conditions become a vertical list, not a nested clause.

- Wrong: "If the runner is shared, set the tag, unless the project overrides it, in which case leave it unset."
- Right:

  - Shared runner: set the tag.
  - Project overrides the tag: leave it unset.
  - Dedicated runner: no tag is needed.

## No `-ing` Forms

Write the simple form of the verb. An `-ing` form in an instruction reads as a description of something in
progress rather than as a command.

- Wrong: "Configuring the runner", "Installing the dependencies".
- Right: "Configure the runner", "Install the dependencies".

This applies to headings on procedural sections too: "Configure the Module", not "Configuring the Module".

The rule is strict here and relaxed for descriptive text, where [`VOICE.md`](VOICE.md) asks only that you
prefer a simple tense where one works.

## One Term per Concept

[`VOICE.md`](VOICE.md) covers this rule too. A reader following a procedure pays the highest price when it
breaks. They have to stop and work out whether a second name means a second thing.

## Worked Example

A step with its rationale baked in, from a hypothetical runbook:

> 1. Because the shared state bucket is versioned and a failed apply can leave a partial write that the next
>    plan reads as current, you should probably take a backup of the state file first, and then you can run
>    `tofu apply`.

That's one numbered step carrying a rationale, a hedge, and two actions, in a 43-word sentence. Rewritten:

> Back up the state file before you apply. The shared bucket is versioned, and a failed apply can leave a
> partial write that the next plan reads as current.
>
> 1. Run `tofu state pull > backup.tfstate`.
> 2. Run `tofu apply`.

The warning comes first, the rationale sits in descriptive text above the list, and each step is one action in
the imperative.

## Deviations from the Source

ASD-STE100 targets aircraft maintenance manuals written for a global audience of non-native English readers.
Four deliberate departures for software documentation:

- **No approved-word dictionary.** The standard's second half locks roughly 900 words to one meaning and one
  part of speech each. It's aerospace vocabulary, it's licensed from ASD, and it has no software terms in it.
  The writing rules carry over; the dictionary doesn't.
- **Contractions are allowed.** STE practice avoids them. House documentation uses them freely, for the reason
  [`VOICE.md`](VOICE.md) already records: they read as direct rather than stilted for this audience.
- **Oxford English is preserved.** The standard's own examples use American spelling.
  [`SPELLING.md`](SPELLING.md) governs spelling here, and nothing in this document overrides it.
- **The `-ing` ban is procedural only.** STE applies it throughout. Applied to explanation prose it turns
  rationale into staccato, so [`VOICE.md`](VOICE.md) softens it to a preference.
