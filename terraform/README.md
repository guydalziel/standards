# terraform

House Terraform/OpenTofu conventions.

- [`FILE_LAYOUT.md`](FILE_LAYOUT.md) — the numbered-prefix file convention (`00-providers.tf` through
  `90-outputs.tf`) for root modules and reusable modules.
- [`CODE_STYLE.md`](CODE_STYLE.md) — formatting, naming, tagging, expressions, and provider version pinning.
- [`MODULE_DESIGN.md`](MODULE_DESIGN.md) — module boundaries, inputs/outputs, sourcing, and lifecycle
  meta-arguments.
- [`SECURITY.md`](SECURITY.md) — remote state locking/encryption, state access, and secrets handling.
- [`TESTING.md`](TESTING.md) — required CI checks, plan idempotency, and the no-manual-changes rule.
- [`skills/terraform-standards/`](skills/terraform-standards/) — a Claude Code skill that applies these when
  writing, reviewing, or reorganizing a Terraform stack.

See the [repo root README](../README.md) for how this fits alongside the other standards domains.
