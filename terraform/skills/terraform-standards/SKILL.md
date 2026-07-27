---
name: terraform-standards
description: House Terraform/OpenTofu conventions covering file layout (00-providers/10-backend/.../90-outputs numbering), code style, module interface (variables, validation, outputs), module design, documentation, state security, and CI testing gates. Use when writing, reviewing, or reorganizing a Terraform root module or reusable module.
---

# Terraform Standards

## When to Use This

Applies to any Terraform or OpenTofu root module or reusable module.

## Reviewing or Writing a Stack's Files

Read [`../../FILE_LAYOUT.md`](../../FILE_LAYOUT.md), then check or place each file against the table there:
`00-providers.tf`, optionally `10-backend.tf`, `20-variables.tf`, optionally `30-locals.tf` and `40-data.tf`,
`70-main.tf` (or an earned `71-`/`72-` split), optionally `90-outputs.tf`.

Flag, and fix if asked to:

- A `00-terraform.tf` name instead of `00-providers.tf`. The file's contents (`terraform{}` + `provider{}`
  blocks) are unchanged; only the name is wrong.
- Any numbered slot outside the six categories in `FILE_LAYOUT.md`, such as a `60-security.tf` holding a
  single module call. Fold it into `70-main.tf` or an earned split.
- A `70-main.tf` renamed to something domain-specific (e.g. `70-network.tf`) when the stack has no `71-`/`72-`
  splits to justify the rename.
- A real value (a real CIDR, account ID, or credential) sitting in a tracked `terraform.tfvars` instead of a
  gitignored one with a committed `terraform.tfvars.example` alongside it.
- A committed `.terraform.lock.hcl` in a reusable module, or a missing one in a root module.

Unnumbered files (`main.tf`, `variables.tf`) are the community convention, not the house one. Convert them in
a house stack; leave them alone in a vendored third-party module.

## Writing or Reviewing Code Style

Read [`../../CODE_STYLE.md`](../../CODE_STYLE.md) and apply it directly: formatting, resource/data source
naming, required tags, expression style, collection and `for_each` key stability, locals, comments, and
provider version pinning.

On tag keys specifically, flag a house-defined key that isn't lowercase-hyphen (`Environment` rather than
`environment`), but never rewrite an externally-defined one. `Name`, `kubernetes.io/*`, `karpenter.sh/*`, and
anything `aws:`-prefixed keep their exact form; changing them breaks console display, load balancer subnet
discovery, or the API call itself. Treat any tag key change on a live stack as a plan-review item, not a
formatting fix, since the old key's cost allocation history doesn't follow the rename.

## Writing or Reviewing a Module's Inputs and Outputs

Read [`../../INTERFACE.md`](../../INTERFACE.md) whenever a `variable` or `output` block is added or changed.

Flag, and fix if asked to:

- A variable missing `description`, `type`, or `nullable`, or typed `any` where an object type would do.
- A variable description that restates the type ("List of subnet IDs"), gives procedural instructions, or
  ends with a full stop. Output descriptions follow an "X of Y" pattern, also with no full stop.
- A validation `error_message` that doesn't start lowercase, doesn't end with a full stop, or describes the
  implementation rather than the contract.
- A regex in a `validation` block that disagrees with what the README documents.
- An output exposing an unsorted list or set, or carrying a secret.
- A renamed variable, renamed output, changed output shape, or changed default presented as non-breaking.

## Designing or Reviewing Module Boundaries

Read [`../../MODULE_DESIGN.md`](../../MODULE_DESIGN.md) when a module's scope, sourcing and version pinning,
a lifecycle meta-argument (`create_before_destroy`, `prevent_destroy`, `ignore_changes`), or a resource
address change is in question. Any resource rename needs a `moved` block; without one, the rename is a
destroy and re-create.

## State and Secrets

Read [`../../SECURITY.md`](../../SECURITY.md) when setting up or reviewing a backend, or when a variable or
output might carry a secret. A reusable module never declares its own backend.

## Module Documentation

Read [`../../DOCUMENTATION.md`](../../DOCUMENTATION.md) when writing or reviewing a module README or an
`example/` directory. Requirements through Outputs are generated from the HCL by `terraform-docs` and sit
inside the `<!-- BEGIN_TF_DOCS -->` markers. Every other section is hand-written. Prose follows
[`../../../writing/`](../../../writing/README.md).

Flag, and fix if asked to:

- An edit inside the markers. Change the `variable` or `output` description in the HCL and regenerate. The
  next regeneration discards the edit anyway.
- A hand-maintained Inputs, Outputs, Requirements, Providers, Resources, or Data Sources table outside the
  markers. It is a second copy of a generated table and will drift from the code.
- A `.terraform-docs.yml` differing from [`../../docs/.terraform-docs.yml`](../../docs/.terraform-docs.yml).
  The config is the standard, so a local edit forks the format rather than adopting it.
- An H1 spelling the module differently from the repository, such as `# Security Group` for
  `aws-security-group`. A consumer arriving from a `source` argument matches on the repository spelling.
- A missing Behaviour or Limitations section, or one filled with boilerplate true of every module.
- A change to a variable or output without the regenerated block in the same commit.

To put an existing module onto the standard, run
[`../../docs/bootstrap-module-docs.sh`](../../docs/bootstrap-module-docs.sh) against the module root. It does
the mechanical conversion and then reports which hand-written sections are still missing. It also installs
[`../../docs/pre-commit`](../../docs/pre-commit), which regenerates the block at commit time so an HCL change
and its documentation land together. Treat that hook as a convenience rather than a control: hooks live
outside the repository and `--no-verify` skips them, so the `terraform_docs` CI job is still what enforces
the generated block.

## CI Setup

Read [`../../TESTING.md`](../../TESTING.md) for the required pipeline checks (`fmt`, `validate`, `tflint`, a
security scanner), test depth, the plan-idempotency and no-manual-changes rules, and the pre-merge review
checklist to run before calling the work done.

## Reorganizing an Existing Stack

1. Read `FILE_LAYOUT.md`'s table and decide the target file for each existing block.
2. Move blocks with `git mv` where the whole file maps 1:1 to a new name (a pure rename); use targeted edits
   where a file needs to split or merge into an existing one.
3. Run `tofu fmt -check` and, network access permitting, `tofu validate` after every move. A layout change
   should never alter behaviour, so both should report no drift beyond the file boundaries themselves.
4. Commit the reorganization on its own, separate from any behavioural change in the same stack.
