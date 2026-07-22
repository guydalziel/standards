---
name: terraform-standards
description: House Terraform/OpenTofu conventions covering file layout (00-providers/10-backend/.../90-outputs numbering), code style, module design, state security, and CI testing gates. Use when writing, reviewing, or reorganizing a Terraform root module or reusable module.
---

# Terraform Standards

## When to Use This

Applies to any Terraform or OpenTofu root module or reusable module.

## Reviewing or Writing a Stack's Files

Read [`../../FILE_LAYOUT.md`](../../FILE_LAYOUT.md), then check or place each file against the table there:
`00-providers.tf`, optionally `10-backend.tf`, `20-variables.tf`, optionally `30-locals.tf` and `40-data.tf`,
`70-main.tf` (or an earned `71-`/`72-` split), optionally `90-outputs.tf`.

Flag, and fix if asked to:

- A `00-terraform.tf` name instead of `00-providers.tf` (the file's contents — `terraform{}` + `provider{}`
  blocks — are unchanged; only the name is wrong).
- Any numbered slot outside the six categories in `FILE_LAYOUT.md` (e.g. a `60-security.tf` holding a single
  module call) — fold it into `70-main.tf` or an earned split.
- A `70-main.tf` renamed to something domain-specific (e.g. `70-network.tf`) when the stack has no `71-`/`72-`
  splits to justify the rename.
- A real value (a real CIDR, account ID, or credential) sitting in a tracked `terraform.tfvars` instead of a
  gitignored one with a committed `terraform.tfvars.example` alongside it.

## Writing or Reviewing Code Style

Read [`../../CODE_STYLE.md`](../../CODE_STYLE.md) and apply it directly: formatting, resource/data source
naming, required tags, expression style, and provider version pinning.

## Designing or Reviewing Module Boundaries

Read [`../../MODULE_DESIGN.md`](../../MODULE_DESIGN.md) when a module's scope, inputs/outputs, source
versioning, or a lifecycle meta-argument (`create_before_destroy`, `prevent_destroy`, `ignore_changes`) is in
question.

## State and Secrets

Read [`../../SECURITY.md`](../../SECURITY.md) when setting up or reviewing a backend, or when a variable or
output might carry a secret.

## CI Setup

Read [`../../TESTING.md`](../../TESTING.md) for the required pipeline checks (`fmt`, `validate`, `tflint`, a
security scanner) and the plan-idempotency and no-manual-changes rules.

## Reorganizing an Existing Stack

1. Read `FILE_LAYOUT.md`'s table and decide the target file for each existing block.
2. Move blocks with `git mv` where the whole file maps 1:1 to a new name (a pure rename); use targeted edits
   where a file needs to split or merge into an existing one.
3. Run `tofu fmt -check` and, network access permitting, `tofu validate` after every move — a layout change
   should never alter behavior, so both should report no drift beyond the file boundaries themselves.
4. Commit the reorganization on its own, separate from any behavioral change in the same stack.
