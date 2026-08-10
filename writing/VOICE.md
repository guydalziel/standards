# Voice and Prose Style

Derived from the USU Engineering Writing Center's technical writing standards, adapted for software
engineering documentation rather than printed academic reports. That covers READMEs, standards docs,
architecture notes, docstrings, and comments. The sentence and paragraph limits come from ASD-STE100
(Simplified Technical English). See "Deviations from the Sources" at the end of this document for where and
why the house rule differs from either source.

This document governs descriptive text: overviews, rationale, and reference material. Text that tells a reader
to do something follows the tighter rules in [`PROCEDURES.md`](PROCEDURES.md).

## Voice

Use active voice: the subject performs the action. Passive voice is acceptable when the action matters more
than the actor, or the actor is genuinely unknown. Write "the connection was reset" when you don't know what
reset it.

## Tone

- Bias-free and gender-neutral. Use singular "they" rather than "he" as a generic pronoun.
- Objective: state what is true, not what you feel about it. Avoid `feel`, `think`, `believe`, `like`, `love`
  as hedges on a factual claim.
- Neutral: a reader should not be able to tell from the prose alone whether the author enjoyed writing it.

## Readability

- Keep paragraphs short: one idea per paragraph, six sentences at most. Sentences are countable; rendered line
  length depends on the viewer, so it isn't a rule anyone can apply consistently.
- Keep sentences to 25 words at most. A sentence that needs several commas to hold one idea together usually
  wants to be two sentences. This is the same instinct behind cutting em-dash-heavy phrasing from the
  terraform and ansible standards docs. Prefer shorter, plainer sentences over long qualified ones.
- Every paragraph has one topic sentence; the rest support it. If a paragraph is doing two jobs, split it.
- Use transitions to carry the reader between ideas: sequence (`first`, `next`), contrast (`however`,
  `although`), conclusion (`therefore`, `in summary`). Don't force one in where the ideas already connect.

## Sentence Structure

Eliminate wordiness. If a sentence can lose a clause without losing meaning, lose the clause.

Avoid the em-dash as a default connector. A sentence built as "clause, em-dash, reason" is usually two
sentences that got fused out of habit rather than because they needed to be one. Use a full stop, a colon, or
a semicolon instead. A colon introduces an explanation or a list; a semicolon joins two independent clauses.
Vary which one you reach for, rather than swapping every em-dash for the same alternative. A parenthetical
aside can usually just be parentheses.

This isn't a hard ban, and an occasional em-dash is fine. A document with one in nearly every paragraph reads
as a stylistic tic rather than a deliberate choice.

## Noun Clusters

Keep a run of nouns to three at most. Past that, a reader has to guess which noun modifies which, and the
guess is often wrong. Break the cluster with a preposition.

- Wrong: "the cluster autoscaler configuration file template".
- Right: "the template for the cluster autoscaler's configuration file".

Infrastructure vocabulary stacks nouns faster than most technical writing, so this rule earns its place here
more than it would elsewhere.

## Keep the Helper Words

Don't drop articles, prepositions, or relative pronouns to make a sentence shorter. Telegraphic prose saves a
few words and costs the reader more than it saves.

- Wrong: "Set variable module consumes."
- Right: "Set the variable that the module consumes."

Split the sentence instead.

## Terminology and Acronyms

Spell out a term in full on first use in a document, with the acronym in parentheses. Use the acronym
afterwards: "Infrastructure as Code (IaC)". Acronyms in everyday engineering use (`AWS`, `CLI`, `API`, `HTTP`,
`CI`) don't need spelling out.

Use one word for a thing, everywhere. If it's a `module`, it's never also a `component` or a `package`. The
reverse holds too: don't use one word for two concepts. Varying the word makes prose less repetitive and
documentation less reliable, and reliability wins.

## Avoid

- Redundancies: `true fact`, `absolutely free`, `merge together`.
- Non-specific quantifiers where a real value exists: `several instances` when you mean `3 instances`.
- Filler words: `that`, `very`, `just`, `really`, `quite`, `simply`.
- Vague generalisations: `everyone knows`, `always`, `never` (unless the claim is actually universal).
- Obscure vocabulary where a plain word says the same thing.
- Opening a sentence with a bare `It` or `This` with no clear antecedent. Name the thing: "This change" not
  "This".

## Narrative Perspective

- Second person (`you`) for instructions and how-to steps: READMEs' usage sections, a skill's numbered steps.
- Neutral third person for standards and rules, stated as a fact rather than an instruction. Write "A module
  serves one well-defined purpose," not "You should make your module serve one purpose."
- First person (`I`, `we`) essentially never appears in this documentation. It has no natural place in a
  standards doc or a README.

## Verb Tense

Keep tense consistent within a passage. Shift tense only when the actual timing changes: "The role used to
hardcode the version; it now reads it from `group_vars/all/versions.yml`."

Prefer the simple tenses: simple present, simple past, simple future. Stacked auxiliaries add length without
adding meaning.

- Wrong: "The role has been reading the version from `group_vars` since the refactor."
- Right: "The role reads the version from `group_vars`."

Prefer a simple tense over an `-ing` form where one works. "The module creates the bucket" beats "The module
is creating the bucket". This is a preference here and a hard rule in [`PROCEDURES.md`](PROCEDURES.md). In an
instruction, an `-ing` form reads as a description rather than a command.

## Examples

Ground a rule in a real example from a real repo wherever one exists, rather than inventing a hypothetical.
[`../terraform/FILE_LAYOUT.md`](../terraform/FILE_LAYOUT.md) does exactly this: it cites a real anti-pattern
found in `aws-ec2-instances`. Avoid clichés and slang.

## Deviations from the Sources

The USU material targets printed academic and engineering reports. Three deliberate departures for software
documentation:

- **Contractions are allowed.** Both sources avoid them: USU recommends spelling out `it is`, `does not`, and
  so on, and STE practice does the same. House documentation uses contractions freely, this repository's own
  standards docs included. They read as direct rather than stilted for a senior-engineer audience. Stripping
  them from the existing corpus would be pure churn for no clarity gain.
- **No print formatting rules.** Margins, font family, and line spacing don't apply to Markdown in a git
  repository. What does carry over: keep prose lines wrapped at a readable width and let the renderer handle
  the rest.
- **No title-and-surname convention.** The source's "use Dr./Ms./Professor with a last name" rule is for
  formal correspondence about named individuals; it has no application here.

ASD-STE100 targets aircraft maintenance manuals written for a global audience of non-native English readers.
Its departures are recorded in [`PROCEDURES.md`](PROCEDURES.md), since most of them concern procedural text.
One lands here. The standard bans `-ing` forms outright; this document softens that to a preference, because
the full ban turns explanation prose into staccato.
