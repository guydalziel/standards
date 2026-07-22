# Voice and Prose Style

Derived from the USU Engineering Writing Center's technical writing standards, adapted for software
engineering documentation (READMEs, standards docs, architecture notes, docstrings and comments) rather than
printed academic reports. See "Deviations from the Source" at the end of this document for where and why the
house rule differs from the source material.

## Voice

Use active voice: the subject performs the action. Passive voice is acceptable when the action matters more
than the actor, or the actor is genuinely unknown ("the connection was reset" when you don't know what reset
it).

## Tone

- Bias-free and gender-neutral. Use singular "they" rather than "he" as a generic pronoun.
- Objective: state what is true, not what you feel about it. Avoid `feel`, `think`, `believe`, `like`, `love`
  as hedges on a factual claim.
- Neutral: a reader should not be able to tell from the prose alone whether the author enjoyed writing it.

## Readability

- Keep paragraphs short: one idea per paragraph, generally under six lines.
- Keep sentences short. A sentence that needs several commas to hold one idea together usually wants to be
  two sentences. This is the same instinct behind cutting em-dash-heavy phrasing from the terraform and
  ansible standards docs elsewhere in this repository: shorter, plainer sentences over long qualified ones.
- Every paragraph has one topic sentence; the rest support it. If a paragraph is doing two jobs, split it.
- Use transitions to carry the reader between ideas: sequence (`first`, `next`), contrast (`however`,
  `although`), conclusion (`therefore`, `in summary`). Don't force one in where the ideas already connect.

## Sentence Structure

Eliminate wordiness. If a sentence can lose a clause without losing meaning, lose the clause.

Avoid the em-dash as a default connector. A sentence built as "clause, em-dash, reason" is usually two
sentences that got fused out of habit rather than because they needed to be one. Use a full stop, a colon
(when introducing an explanation or a list), or a semicolon (when joining two independent clauses) instead,
and vary which one, rather than swapping every em-dash for the same alternative. A parenthetical aside can
usually just be parentheses. This isn't a hard ban; an occasional em-dash is fine, but a document with one
in nearly every paragraph reads as a stylistic tic rather than a deliberate choice.

## Terminology and Acronyms

Spell out a term in full on first use in a document, with the acronym in parentheses, then use the acronym
afterwards: "Infrastructure as Code (IaC)". Acronyms in everyday engineering use (`AWS`, `CLI`, `API`, `HTTP`,
`CI`) don't need spelling out.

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
- Neutral third person, stated as a fact rather than an instruction, for standards and rules: "A module
  serves one well-defined purpose," not "You should make your module serve one purpose."
- First person (`I`, `we`) essentially never appears in this documentation. It has no natural place in a
  standards doc or a README.

## Verb Tense

Keep tense consistent within a passage. Shift tense only when the actual timing changes: "The role used to
hardcode the version; it now reads it from `group_vars/all/versions.yml`."

## Examples

Ground a rule in a real example from a real repo wherever one exists, the way
[`../terraform/FILE_LAYOUT.md`](../terraform/FILE_LAYOUT.md) cites a real anti-pattern found in
`aws-ec2-instances`, rather than inventing a hypothetical. Avoid clichés and slang.

## Deviations from the Source

The USU material targets printed academic and engineering reports. Three deliberate departures for software
documentation:

- **Contractions are allowed.** The source recommends spelling out `it is`, `does not`, and so on. House
  documentation (this repository's own standards docs included) uses contractions freely; it reads as
  direct rather than stilted for a senior-engineer audience, and rewriting the existing corpus to remove them
  would be pure churn for no clarity gain.
- **No print formatting rules.** Margins, font family, and line spacing don't apply to Markdown in a git
  repository. What does carry over: keep prose lines wrapped at a readable width and let the renderer handle
  the rest.
- **No title-and-surname convention.** The source's "use Dr./Ms./Professor with a last name" rule is for
  formal correspondence about named individuals; it has no application here.
