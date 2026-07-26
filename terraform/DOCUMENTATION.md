# Terraform Documentation and Examples

Every module, root or reusable, has a `README.md`. A reusable module's README has a specific job: let a
consumer decide whether the module fits, copy a correct usage example, and understand the contract without
reading the implementation first.

Prose here follows the house writing standard in [`../writing/`](../writing/README.md). What follows is
Terraform-specific structure on top of it.

## Section Order

Use this order for a reusable module's README:

1. H1 module name
2. Short purpose statement
3. Usage
4. Requirements
5. Providers
6. Modules
7. Resources
8. Data Sources
9. Inputs
10. Outputs
11. Behaviour
12. Limitations
13. Examples

Omit a section only where it doesn't apply and another section already makes that absence obvious. For the
standard reference sections, prefer one explicit sentence over silence: "This module does not create
resources" tells a reader something; a missing heading doesn't. A root module needs far less than this. Its
README covers purpose, how to run it, and what it assumes about the backend and credentials.

## Opening

Open with a plain-language statement of what the module does. Say whether it looks resources up or creates
them, name the cloud concepts involved, and describe the main selection or creation behaviour. Keep
implementation detail out of it. `aws-vpc-lookup` is lookup-only and `aws-security-group` creates resources,
and each README says so in its first line.

## Usage

Show the paths a consumer actually takes.

- Use `hcl` fences.
- Show the remote module source a consumer should use, pinned to a version or tag.
- Use realistic placeholder values, never real account IDs, credentials, or domains.
- Split materially different workflows into separate examples rather than one example with everything
  commented out.
- Keep each example minimal. Omit optional inputs unless the example exists specifically to show one.
- Match variable and attribute names to the schema exactly. A README example that doesn't `terraform validate`
  is a bug.

## Requirements, Providers, Modules, Resources, and Data Sources

- List Terraform/OpenTofu and provider versions in a table, with constraints identical to `required_version`
  and `required_providers`. A drifted table is a support ticket.
- Don't document a tool the module isn't tested with. Claiming OpenTofu support the CI never exercises is a
  guess presented as a fact.
- Use provider names as consumers see them (`AWS`), with source values matching `required_providers`.
- List only resources the module itself creates.
- For a data source, explain what it's for rather than restating the block name. "Resolves the VPC by tag"
  beats "aws_vpc data source".

## Inputs and Outputs

Lead with a summary table, then add a subsection for each input or output complex enough to need one. See
[`../writing/TABLES.md`](../writing/TABLES.md) for table formatting.

- Input table columns: Name, Description, Type, Required, Default.
- Descriptions match the variable descriptions in the code, in the style set by
  [`INTERFACE.md`](INTERFACE.md).
- Use `n/a` for a default the caller must supply, even where the variable carries an internal default used
  only for validation or nested defaults. Where that's the case, explain it in the variable's subsection,
  because the code and the table will otherwise appear to disagree.
- For an object variable, give both an attribute table and an `hcl` type block.
- Document validation constraints in consumer language, not as a restated regex.
- For a primitive output, the table is enough. For a structured one, include an `hcl` shape block and a
  realistic example. Quote map keys in examples where they aren't valid bare HCL identifiers.
- Keep every default in the README synchronized with the `.tf` default.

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

## Examples

- A local example under `example/` uses a local module source (`../`) so it validates in CI against the
  working tree.
- A README example uses the remote source with a pinned ref, because that's what a consumer will paste.
- Keep the two synchronized. They drift silently otherwise, since only one of them runs.
- A runnable example includes provider configuration; mark anything that isn't runnable as a snippet.
- No real account IDs, credentials, domains, or secrets, and no secrets in example `.tfvars`. See
  [`SECURITY.md`](SECURITY.md).

## Prose Style

- Document the public contract, not every implementation detail.
- Don't explain Terraform basics. The reader knows what a variable is.
- Use backticks for identifiers, variable names, resource names, attributes, and literal values.
- Don't hand-maintain a large section that a tool generates. Either generate it or write it; a half-updated
  `terraform-docs` block is the worst of both.
