# Terraform Testing and CI Gates

## Required Checks

Every stack's CI pipeline runs, on every commit:

- `tofu fmt -check -recursive` (or `terraform fmt`) — fails the build on unformatted files rather than
  fixing them silently, so formatting stays a visible part of the diff.
- `tofu validate`
- A linter (`tflint`) for semantic issues `validate` doesn't catch — unused variables, provider-specific
  argument mistakes.
- A security scanner (`checkov` or `tfsec`) to catch misconfigurations — a public S3 bucket, an
  overly-permissive security group rule — before they reach `apply`.

## Plan Idempotency

A `terraform plan` run twice in a row against unchanged infrastructure should produce no diff. A stack that
shows perpetual drift on repeated plans usually means a provider default is fighting a resource argument, or a
value derived non-deterministically (e.g. an unpinned AMI lookup) — treat a non-empty repeat-plan as a bug in
the stack, not as expected noise.

## No Manual Changes

Every resource is created and changed through Terraform. A manually-created or manually-edited resource is
invisible to `plan` until an explicit `import`, and in the meantime makes every subsequent plan for that
resource untrustworthy.
