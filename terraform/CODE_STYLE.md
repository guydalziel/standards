# Terraform Code Style

Formatting, naming, and expression conventions for Terraform/OpenTofu HCL. This covers what goes *inside* a
file; see [`FILE_LAYOUT.md`](FILE_LAYOUT.md) for which file a block belongs in.

## Formatting

- Run `tofu fmt -recursive` (or `terraform fmt -recursive`) before every commit — two-space indentation and
  lowercase keywords are not a matter of taste, they're whatever the formatter produces.
- Order arguments within a resource block: core attributes first, then nested blocks, then meta-arguments
  (`lifecycle`, `depends_on`, `count`/`for_each`) last.

## Naming and Tagging

- Resource and data source names are lowercase, singular, and underscore-delimited (`aws_instance.web`, not
  `aws_instance.Webs`).
- Every resource that supports tags gets `Environment`, `Application`, `Owner`, and `ManagedBy = "terraform"`
  at minimum — propagate these through a shared `locals` map rather than repeating them per resource.

## Expressions

- Reference variables directly (`var.x`), not through interpolation-only syntax (`"${var.x}"`) — reserve
  interpolation for embedding a value inside a longer string.
- Prefer built-in functions (`format`, `join`, `merge`, `coalesce`) over manual string concatenation.
- Use `for_each` or `count` for repeated resources instead of hand-duplicating blocks.
- Use `jsonencode()`/`yamlencode()` when a resource argument expects a structured document, rather than
  building the string by hand.

## Providers and Version Pinning

- Declare every provider in `required_providers` with an explicit version constraint — no implicit latest.
- Use pessimistic constraints (`~>`) rather than open-ended `>=`, so a provider bump is a deliberate action.
- Set `required_version` in the `terraform` block so the CLI itself is pinned across contributors' machines,
  not just the providers.

## Documentation

- Every `variable` and `output` has both a `description` and an explicit `type` — an untyped or undescribed
  input is a support burden on whoever calls the module next.
- Every module (root or reusable) has a `README.md` documenting its purpose and, for a reusable module, its
  inputs and outputs — see [`FILE_LAYOUT.md`](FILE_LAYOUT.md) for where its files live.
