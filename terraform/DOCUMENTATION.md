# Terraform Documentation and Examples

Every module, root or reusable, has a `README.md`. A reusable module's README has a specific job. It lets a
consumer decide whether the module fits, copy a correct usage example, and understand the contract without
reading the implementation.

Prose here follows the house writing standard in [`../writing/`](../writing/README.md). What follows is
Terraform-specific structure on top of it.

## Section Order

A reusable module's README has three kinds of section. They are an opening, a reference block that
`terraform-docs` generates from the HCL, and narrative sections maintained by hand. Use this order:

| Section | Source |
|---------|--------|
| H1 module name | hand-written |
| Short purpose statement | hand-written |
| Usage | hand-written |
| Requirements | generated |
| Providers | generated |
| Modules | generated |
| Resources | generated |
| Data Sources | generated |
| Inputs | generated |
| Outputs | generated |
| Input Detail | hand-written, where needed |
| Output Detail | hand-written, where needed |
| Behaviour | hand-written |
| Limitations | hand-written |
| Examples | hand-written |

The seven generated sections are contiguous and sit inside the `terraform-docs` markers. Input Detail and
Output Detail appear only where an input or output is too complex for one table row. Every other section is
required.

A generated section never disappears. Where a module calls no child modules or reads no data sources, the
heading stays and the tool writes an explicit sentence under it. "This module reads no data sources" tells a
reader something; a missing heading doesn't.

A root module needs far less than this. Its README covers purpose, how to run it, and what it assumes about
the backend and credentials, and it carries no generated block.

## The Generated Block

Every module repository carries a `.terraform-docs.yml` copied verbatim from
[`docs/.terraform-docs.yml`](docs/.terraform-docs.yml) in this repository. The config is the standard; a
module that edits its local copy has forked the format rather than adopted it.

[`docs/bootstrap-module-docs.sh`](docs/bootstrap-module-docs.sh) does the mechanical part of adopting this.
It copies the config in, sets the H1 to the module name, and inserts the markers into their slot after Usage.
It also adds the documentation CI include where the module has no pipeline, then regenerates. It then names
the hand-written sections still missing. That's the part that needs judgement about the module. Re-running it
is safe, since each step checks for its own result first.

Regenerate from the module root:

```console
$ terraform-docs .
README.md updated successfully
```

The tool rewrites everything between `<!-- BEGIN_TF_DOCS -->` and `<!-- END_TF_DOCS -->` and leaves the rest
of the file alone. Place the markers where the section order puts them: after Usage, before Input Detail.

Three rules follow from generation:

- Never hand-edit inside the markers. The next regeneration discards the edit, and in the meantime the README
  disagrees with both the HCL and the tool.
- To change what a table says, change the HCL. A wrong input description is fixed in the `variable` block's
  `description`, which is where [`INTERFACE.md`](INTERFACE.md) governs its wording anyway.
- Regenerate in the same commit as the HCL change. CI runs `terraform-docs --output-check` and fails on a
  stale block, so a forgotten regeneration blocks the merge request rather than reaching a consumer.

`terraform-docs` merges managed resources and data sources into one table. The house config splits them on
resource mode. "What does this create" and "what does this expect to already exist" are different questions
for a consumer.

Two CI jobs enforce all of this, both defined in
[`ci/module-docs.gitlab-ci.yml`](ci/module-docs.gitlab-ci.yml). `terraform_docs` runs `--output-check` and
fails on a stale generated block. `readme_sections` checks the H1, the purpose statement, the marker pair, and
the section order above. A module can therefore neither drop a hand-written section nor reorder the generated
ones by forking its config.

A module already on [`ci/module.gitlab-ci.yml`](ci/module.gitlab-ci.yml) inherits both. A module not yet on
the shared pipeline includes the documentation file directly. That gates the README without also turning on
the linter, the scanner, and the policy set.

## The Pre-Commit Hook

Regenerating by hand works, and the gate catches you when you forget. The hook in
[`docs/pre-commit`](docs/pre-commit) removes the forgetting. It regenerates the block as part of the commit,
so an HCL change and its documentation reach GitLab together. That costs no failed pipeline and no second
push. [`docs/bootstrap-module-docs.sh`](docs/bootstrap-module-docs.sh) installs it. A clone already on the
standard adopts it with a copy:

```console
$ cp terraform/docs/pre-commit .git/hooks/pre-commit && chmod +x .git/hooks/pre-commit
```

The hook is a convenience and not a control, and the difference matters. Hooks live in `.git/hooks`, which no
clone carries and no push transmits, and `git commit --no-verify` skips the ones that are there. The
`terraform_docs` job is what actually holds the line. Installing the hook widely is not a reason to relax the
gate.

Two behaviours are worth knowing about:

- It generates from the staged content rather than the working tree, because the commit is what reaches CI.
  An unstaged edit to a variable stays out of the block.
- It writes and stages `README.md` only where the working copy still matches the staged one. Where the README
  carries unstaged edits of its own, overwriting it would discard work nobody offered. The hook stops and
  asks you to stage or stash first.

The hook runs the same pinned image as the gate, and falls back to a native `terraform-docs` only where its
version matches that pin. Where neither is available it says so and lets the commit through, leaving the gate
to catch a stale block. Generated output changes between releases, so a hook on one version and a gate on
another disagree with no way to satisfy both. [`ci/test/run-tests.sh`](ci/test/run-tests.sh) asserts that the
gate, the bootstrap script, and the hook all pin the same version.

## Opening

Open with a plain-language statement of what the module does. Say whether it looks resources up or creates
them, name the cloud concepts involved, and describe the main selection or creation behaviour. Keep
implementation detail out of it. `aws-vpc-lookup` is lookup-only and `aws-security-group` creates resources,
and each README says so in its first line.

The H1 is the module name as the repository spells it: `# aws-security-group`, not `# Security Group`. A
consumer arriving from a `source` argument matches on that string.

## Usage

Show the paths a consumer actually takes.

- Use `hcl` fences.
- Show the remote module source a consumer should use, pinned to a version or tag.
- Use realistic placeholder values, never real account IDs, credentials, or domains. A comment standing in
  for a value (`name = # required`) is not valid HCL and not a usage example.
- Split materially different workflows into separate examples rather than one example with everything
  commented out.
- Keep each example minimal. Omit optional inputs unless the example exists specifically to show one.
- Match variable and attribute names to the schema exactly. A README example that doesn't `terraform validate`
  is a bug.

## Reading the Generated Sections

The generated tables carry the facts. Two of them need a decision in the HCL rather than in the README:

- Version constraints come from `required_version` and `required_providers`, so the Requirements table cannot
  drift. It can still be wrong. Don't claim OpenTofu support the CI never exercises.
- The Resources and Data Sources lists link each address to its provider documentation. They describe what a
  block is, not what it's for. Where a data source's purpose isn't obvious from its type, explain it in
  Behaviour: "resolves the VPC by tag" belongs there, not beside `aws_vpc.by_tags`.

## Input and Output Detail

The generated Inputs table gives name, description, type, default, and whether the input is required. That is
enough for a primitive. Add a subsection under Input Detail or Output Detail where it isn't:

- For an object variable, give an attribute table covering each attribute's meaning and whether it's required.
  The generated type block shows the shape; the attribute table explains it.
- Document validation constraints in consumer language rather than as a restated regex. A regex in a
  `validation` block that disagrees with the README is a defect in one of the two.
- Where a variable carries an internal default used only for validation or nested defaults, explain it. The
  generated table and the code will otherwise appear to disagree.
- For a structured output, include an `hcl` shape block and a realistic example. Quote map keys in examples
  where they aren't valid bare HCL identifiers.

Head each subsection with the input or output name in backticks, the way `aws-security-group` heads its
`rules` subsection and `aws-vpc-lookup` its `subnets` one.

## Behaviour and Limitations

These two sections are what separate a usable module README from a generated one. Cover the behaviour a
consumer will otherwise discover at apply time:

- Ordering guarantees, and where none exists.
- Uniqueness assumptions, particularly for map keys derived from caller input.
- Lookup matching rules and case sensitivity.
- What happens when optional metadata is missing.

Limitations state the boundaries and the deliberate non-goals: unsupported values, resource types, or modes,
and error-prone edge cases such as duplicate keys. Keep them factual. A limitation is a fact about scope, not
an apology.

Neither section is a place for boilerplate. "This module declares its requirements but configures no
provider" is true of every module in the house and tells a consumer nothing about this one.

## Examples

- A local example under `example/` uses a local module source (`../`) so it validates in CI against the
  working tree.
- A README example uses the remote source with a pinned ref, because that's what a consumer will paste.
- Keep the two synchronized. They drift silently otherwise, since only one of them runs.
- A runnable example includes provider configuration; mark anything that isn't runnable as a snippet.
- No real account IDs, credentials, domains, or secrets, and no secrets in example `.tfvars`. See
  [`SECURITY.md`](SECURITY.md).

Where a module ships no `example/` directory, the Examples section says so and points at the Usage section.

## Prose Style

- Document the public contract, not every implementation detail.
- Don't explain Terraform basics. The reader knows what a variable is.
- Use backticks for identifiers, variable names, resource names, attributes, and literal values in
  hand-written prose. Inside the generated block, the tool's rendering governs.
- Tables in hand-written sections follow [`../writing/TABLES.md`](../writing/TABLES.md).
