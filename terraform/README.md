# terraform

House Terraform/OpenTofu conventions.

- [`FILE_LAYOUT.md`](FILE_LAYOUT.md): the numbered-prefix file convention (`00-providers.tf` through
  `90-outputs.tf`) for root modules and reusable modules, plus lock file and `tfvars` policy.
- [`CODE_STYLE.md`](CODE_STYLE.md): formatting, naming, tagging, expressions, collections, locals, resource
  meta-arguments, comments, and provider version pinning.
- [`INTERFACE.md`](INTERFACE.md): the variable and output contract, description and validation style, and what
  counts as a breaking change to it.
- [`MODULE_DESIGN.md`](MODULE_DESIGN.md): module boundaries, sourcing, lifecycle meta-arguments, and
  `moved`/`import` blocks.
- [`SECURITY.md`](SECURITY.md): remote state locking/encryption, state access, secrets handling, and secure
  defaults.
- [`DOCUMENTATION.md`](DOCUMENTATION.md): module README structure and the `example/` directory convention.
- [`POLICY.md`](POLICY.md): where Rego runs, what each enforcement point can see, and how to add a rule.
- [`ci/module.gitlab-ci.yml`](ci/module.gitlab-ci.yml): shared CI for a module repository.
- [`TESTING.md`](TESTING.md): required CI checks, test depth, plan idempotency, the no-manual-changes rule,
  and the pre-merge review checklist.
- [`skills/terraform-standards/`](skills/terraform-standards/): a Claude Code skill that applies these when
  writing, reviewing, or reorganizing a Terraform stack.

Prose in a module's README and comments also follows the cross-cutting [`writing/`](../writing/README.md)
standard.

See the [repo root README](../README.md) for how this fits alongside the other standards domains.
