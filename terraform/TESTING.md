# Terraform Testing and CI Gates

## Required Checks

Every stack's CI pipeline runs, on every commit:

- `tofu fmt -check -recursive` (or `terraform fmt -check -recursive`). This fails the build on unformatted
  files rather than fixing them silently, so formatting stays a visible part of the diff.
- `tofu validate`
- A linter (`tflint`) for semantic issues `validate` doesn't catch: unused variables, provider-specific
  argument mistakes.
- A security scanner (`checkov` or `trivy`) to catch misconfigurations before they reach `apply`. A public S3
  bucket and an overly permissive security group rule are the usual finds. `tfsec` covered the same ground but
  was folded into Trivy in 2023 and is no longer developed as a standalone tool.

A reusable module runs two further checks, both covered in [`DOCUMENTATION.md`](DOCUMENTATION.md). The first
is `terraform-docs --output-check`, which fails on a generated README block that no longer matches the HCL.
The second is a section-order check over the README. A root module carries no generated block and needs
neither.

Run `fmt` and `validate` locally before opening a review rather than waiting for the pipeline to report what
a two-second command would have. Where `validate` can't run locally because providers can't be downloaded,
say so in the merge request instead of leaving the gap unexplained.

## Test Depth

Formatting and validation are the floor, not the whole story. Add real tests once a module has logic that can
be wrong while still being valid HCL.

- Test any module with non-trivial expressions, complex validation rules, or high-risk resources.
- Prefer static tests for validation behaviour and output shapes. They run without credentials and without
  provider calls, so they run on every commit rather than nightly.
- Reserve integration tests that create real infrastructure for modules where the blast radius is acceptable
  and teardown is reliable. A test that leaks resources on failure costs more than it catches.
- Validate the `example/` directories too. An example nobody runs is documentation that's wrong and doesn't
  know it. See [`DOCUMENTATION.md`](DOCUMENTATION.md).

## Plan Idempotency

A `terraform plan` run twice in a row against unchanged infrastructure should produce no diff. A stack that
shows perpetual drift on repeated plans usually has one of two causes. Either a provider default is fighting a
resource argument, or a value is derived non-deterministically, such as an unpinned AMI lookup. Treat a
non-empty repeat-plan as a bug in the stack, not as expected noise.

## No Manual Changes

Every resource is created and changed through Terraform. A manually-created or manually-edited resource is
invisible to `plan` until an explicit `import`, and in the meantime makes every subsequent plan for that
resource untrustworthy. See [`MODULE_DESIGN.md`](MODULE_DESIGN.md) for adopting one properly.

## Review Checklist

Before Terraform work counts as complete:

- `fmt -check -recursive` and `validate` pass, or the blocker is documented.
- Variable and output descriptions follow [`INTERFACE.md`](INTERFACE.md).
- Validation messages start lowercase and end with a full stop, and each regex matches what the README claims.
- Public outputs are stable, sorted where order is exposed, and carry no secrets.
- The generated README block is current, and hand-written output examples match the actual output shape.
- Example input names match the module schema exactly.
- Lookup assumptions, ordering guarantees, and limitations are documented.
- No `.terraform/` directory, state file, or crash log is committed.
- No secrets, credentials, or real account-specific values appear anywhere, examples included.
