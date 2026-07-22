# Terraform Module Design

Boundaries and lifecycle decisions for a Terraform/OpenTofu module — what belongs together, what doesn't, and
how a module signals stability to whoever consumes it. See [`FILE_LAYOUT.md`](FILE_LAYOUT.md) for how a
module's own files are organized once its scope is decided.

## Module Boundaries

- A module serves one well-defined purpose (network, compute, IAM) — resist folding an unrelated resource
  into an existing module just because it's convenient to deploy alongside it.
- Don't mix high-volatility and low-volatility resources in the same module or stack: a resource that changes
  every deploy (an application release) shouldn't force a plan/apply cycle on a resource that almost never
  changes (a VPC). Separate by environment or component boundary, not just by directory.
- Expose only the inputs and outputs a caller actually needs — a module's variable list is its API surface,
  and a wide one invites callers to depend on incidental detail.
- Reference module sources by an immutable version or tag, never a branch — a branch reference means the
  module's behavior can change under a consumer without their `terraform init` noticing anything.

## Lifecycle Meta-Arguments

- Use `create_before_destroy` only when replacement would otherwise cause an operationally unacceptable gap
  (e.g. a load balancer target) — it is not a default-on safety switch.
- Use `prevent_destroy` sparingly, only on genuinely irreplaceable or hard-to-recreate resources — applying it
  broadly just turns into a wall of `terraform state rm` workarounds when a legitimate destroy is needed.
- Review every `ignore_changes` entry when it's added and periodically after — each one is a place where
  `terraform plan` will silently stop reflecting real drift.
