# Grammar and Punctuation

Adapted from the USU Engineering Writing Center's common-grammar-mistakes page. See
[`SPELLING.md`](SPELLING.md) for the one place this deviates from the source: quotation-mark punctuation
follows the British logical convention, not the American one.

## Commas

- Place a comma before a coordinating conjunction that joins two independent clauses: "The role passed lint,
  but it still crashed at runtime." The conjunctions are `and`, `but`, `or`, `so`, `nor`, `for`, and `yet`.
- Use a comma after an introductory phrase or clause: "After the merge, run the full suite."
- Use the Oxford comma before the final item in a list of three or more: "Python, Terraform, and Ansible."
- Use commas between coordinate adjectives before a noun: "a direct, practical approach."
- Set off a non-essential appositive or clause with commas; don't set off an essential one. "My colleague
  Guy" needs no commas (there may be more than one colleague; the name is essential to identify which one).
  "Route 53, which handles DNS, is a separate service" does need them (the clause is extra information, not
  needed to identify Route 53).
- A clause introduced by `that` is essential and takes no commas. A clause introduced by `which` is
  non-essential and does.

## Semicolons

Join two independent clauses with a semicolon when a transitional word sits between them. The usual ones are
`however`, `therefore`, `furthermore`, and `consequently`: "The change looked safe; however, it broke a
downstream consumer." A semicolon can also join two closely related independent clauses without a
conjunction: "The build passed; the deploy still failed."

## Sentence Fragments and Run-ons

A dependent clause can't stand alone as a sentence: "Based on the 2010 data" is a fragment, not a sentence.
Attach it to an independent clause, or make it one: "The estimate was based on the 2010 data."

Two independent clauses need a conjunction, a semicolon, or a full stop between them, not just a comma or
nothing at all.

- Wrong (run-on): "The build passed the deploy still failed."
- Wrong (comma splice): "The build passed, the deploy still failed."
- Right: "The build passed; the deploy still failed."

## Parallel Structure

Items in a list or a compound predicate take the same grammatical form.

- Wrong: "The role installs the package, configures the service, and restarting is handled by a handler."
- Right: "The role installs the package, configures the service, and restarts it via a handler."

## Pronoun Reference

A pronoun refers unambiguously to one specific noun. If a sentence has two candidates, name the one you
mean instead of leaving `it` or `they` to guess from.

## Misplaced Modifiers

Put a modifying phrase next to the word it modifies. "Only" is the usual offender: it silently changes
meaning depending on where it sits.

- "The role only runs on the control node" (as opposed to also configuring it, or doing anything else there).
- "The role runs only on the control node" (as opposed to running on any other node).

Place it next to whichever word it's actually restricting.

## Possessives

- Singular: add `'s` ("the role's default").
- Plural ending in `s`: add `'` only ("the modules' shared variable").
- Compound: add `'s` to the last element only ("Terraform and Ansible's shared convention").
- No apostrophe on a plural of a number, acronym, or letter used as a plural: "the 2020s," "several APIs,"
  not "API's."

## Colons

Use a colon after a complete independent clause to introduce a list or an explanation: "The pipeline has
three stages: validate, plan, apply." Don't use a colon after an incomplete clause ("The pipeline stages
are:" needs a noun after `are`, not a colon).

## Subject-Verb Agreement

A singular subject takes a singular verb even when other nouns sit between them. Write "The list of
dependencies is long," not "are long": `list` is the subject, not `dependencies`.

## Homophones and Near-Misses

Check these on review, since they pass spell-check clean either way.

- `affect` (verb, to influence) versus `effect` (usually a noun, the result).
- `their` versus `they're` versus `there`.
- `its` (possessive) versus `it's` (`it is`).
- `principle` (a rule) versus `principal` (primary, or a person in charge).
