# Terraform Module Design

Boundaries and lifecycle decisions for a Terraform/OpenTofu module: what belongs together, what doesn't, and
how a module signals stability to whoever consumes it. See [`FILE_LAYOUT.md`](FILE_LAYOUT.md) for how a
module's own files are organized once its scope is decided, and [`INTERFACE.md`](INTERFACE.md) for how the
inputs and outputs at that boundary are declared and changed.

## Module Boundaries

- A module serves one well-defined purpose (network, compute, IAM). Resist folding an unrelated resource into
  an existing module just because it's convenient to deploy alongside it.
- Don't mix high-volatility and low-volatility resources in the same module or stack. A resource that changes
  every deploy (an application release) shouldn't force a plan/apply cycle on a resource that almost never
  changes (a VPC). Separate by environment or component boundary, not just by directory.
- Expose only the inputs and outputs a caller actually needs. A module's variable list is its API surface, and
  a wide one invites callers to depend on incidental detail.
- Reference module sources by an immutable version or tag, never a branch. A branch reference means the
  module's behaviour can change under a consumer without their `terraform init` noticing anything.
- Wrap a third-party module only where the wrapper enforces real policy: house naming, required tags, a
  security baseline, or a composition callers would otherwise get wrong. A wrapper that forwards 30 variables
  and adds nothing is a second interface to maintain and a second place for the docs to drift.
- Keep a wrapper's input names identical to the child module's where they pass straight through. A renamed
  passthrough forces a reader to hold two vocabularies at once.

## Sourcing

- Use a pinned remote source (version, tag, or commit SHA) wherever a consumer calls the module.
- Use a local relative source (`../`) in the module's own `example/` directory, so CI validates the working
  tree rather than the last published tag. See [`DOCUMENTATION.md`](DOCUMENTATION.md).

## Version Constraints

- Keep provider and module constraints as narrow as practical without blocking an ordinary patch upgrade.
  See [`CODE_STYLE.md`](CODE_STYLE.md) for the pinning syntax.
- Don't upgrade a provider major version as part of an unrelated change. It's a change with its own blast
  radius and deserves its own diff.
- Document a breaking provider or Terraform version bump where consumers have to act on it.

## Lifecycle Meta-Arguments

- Use `create_before_destroy` only when replacement would otherwise cause an operationally unacceptable gap,
  such as a load balancer target. It is not a default-on safety switch.
- Use `prevent_destroy` sparingly, only on genuinely irreplaceable or hard-to-recreate resources. Applying it
  broadly just turns into a wall of `terraform state rm` workarounds when a legitimate destroy is needed.
- Review every `ignore_changes` entry when it's added and periodically after. Each one is a place where
  `terraform plan` will silently stop reflecting real drift. Never use it to paper over unmanaged drift
  without a comment saying what's managing the value instead.

## Moving and Importing Resources

A resource's address is part of the module's contract, because it's the key state is stored under. Renaming
one without a `moved` block destroys and re-creates real infrastructure.

- Use a `moved` block for every resource address change. It's the difference between a rename and an outage.
- Keep a `moved` block in place long enough for downstream consumers to have upgraded past it. Removing one
  early re-arms the destroy for anyone who skipped a release.
- Remove old `moved` blocks only as part of a documented breaking release, not as routine tidying.
- Prefer a declarative `import` block over a manual `terraform import` where the Terraform/OpenTofu version
  supports it, so the adoption is reviewable in the diff rather than recorded in someone's shell history.
- Where a manual import is unavoidable, document the steps in the module's README. See
  [`TESTING.md`](TESTING.md) for why an unimported resource makes every later plan untrustworthy.
