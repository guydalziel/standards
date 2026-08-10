# Terraform Module Interface

A module's `variable` and `output` blocks are its public API. Everything else is implementation a caller
shouldn't have to read. This document covers how that interface is declared, validated, described, and
changed over time.

Three related documents cover the surrounding decisions:

- [`MODULE_DESIGN.md`](MODULE_DESIGN.md): how wide the interface should be in the first place.
- [`CODE_STYLE.md`](CODE_STYLE.md): HCL formatting and naming.
- [`DOCUMENTATION.md`](DOCUMENTATION.md): how the interface is written up in the README.

## Variable Blocks

- Declare `description`, `type`, and `nullable` on every variable. Terraform defaults `nullable` to `true`,
  which quietly permits a caller to pass `null` and bypass the default.
- Set `nullable = false` unless `null` is a meaningful value the module handles deliberately.
- Include `default` only when the input is genuinely optional. A variable with no default is how a module
  states that a value is required.
- Prefer a precise object type over `any`. `any` moves every type error from plan time to apply time, and
  moves the module's real contract into prose that can drift.
- Use `optional(...)` attributes inside an object type where nested defaults make the interface clearer than
  a flat list of variables.
- Order the arguments consistently: `description`, `type`, `default`, `nullable`, then `validation` blocks.

## Descriptions

A variable description says what the variable represents, not how to use it. The caller already knows they
are setting a value; what they don't know is what the module expects that value to mean.

- Lead with the noun, and use "for" phrasing where it reads naturally.
- Keep the description type-agnostic. The `type` argument already states the type, so "List of subnet IDs"
  wastes the line.
- Use sentence case, and don't end with a full stop. (This is the opposite of the GitLab project description
  rule in [`../gitlab/NAMING.md`](../gitlab/NAMING.md), which does take a full stop. Different surface,
  different convention.)

```hcl
description = "Tags for VPC lookup"
description = "CIDR blocks for private subnets"
description = "Identifier for the KMS key"
```

Avoid long explanations, marketing tone, and procedural instructions such as "Specify the subnet ID where you
want the instance to run". Behaviour a caller has to rely on belongs in the README, not squeezed into a
description.

## Validation

Validate close to the variable. A `validation` block fails at plan time with a message the module author
wrote. The same bad value reaching the provider fails at apply time with a message nobody controls.

- Validate values with known constraints, mutually exclusive inputs, and at-least-one-of input sets.
- Validate a string format where the downstream provider error would be less clear than a local one.
- Wrap a `regex()` or a type conversion in `can()`, since either can fail outright rather than return false.
- Keep the boolean expression readable. A condition that needs its own explanation belongs in a local.
- Keep the regex and the documented constraint in exact agreement. A regex that's stricter than the README is
  a bug report waiting to happen; one that's looser is a false sense of safety.

Validation error messages start lowercase, end with a full stop, name the offending variable or attribute,
and state the contract rather than the implementation:

```hcl
validation {
  condition     = var.selector.vpc_id == null || can(regex("^vpc-([0-9a-f]{8}|[0-9a-f]{17})$", var.selector.vpc_id))
  error_message = "selector.vpc_id must be a valid VPC ID."
}
```

## Output Blocks

- Every output has a `description`.
- Mark any output carrying a secret as `sensitive = true`, and prefer not to output the secret at all. See
  [`SECURITY.md`](SECURITY.md).
- Keep output values stable and predictable across applies. Sort lists and canonicalize sets before exposing
  them, per the collections rules in [`CODE_STYLE.md`](CODE_STYLE.md).
- Group values into one structured output where they form a single concept. Expose a scalar where consumers
  commonly need exactly that one value. `aws-vpc-lookup` is the shape to copy: a lookup module whose entire
  purpose is its `90-outputs.tf`.

Output descriptions follow an "X of Y" pattern, in sentence case, with no trailing full stop:

```hcl
description = "ID of the VPC"
description = "ARNs of the private subnets"
description = "Data of the VPC subnets"
```

## Changing the Interface

Renaming a variable, renaming an output, or changing an output's shape breaks every caller, whether or not
the module is versioned as a breaking release. Resource address changes break state.

- Treat changes to variable names, output names, output shapes, and resource addresses as breaking unless
  compatibility is explicitly preserved.
- Prefer additive changes. A new optional variable with a default costs a caller nothing.
- Keep defaults backward compatible unless the release is deliberately a breaking one. A changed default is a
  behaviour change that no caller's diff will show.
- Give a renamed input or output a deprecation period where practical, accepting both names for one release.
- Update examples and the README in the same change as the interface itself. A README that documents last
  release's variable names is worse than no README.
- Document breaking changes in release notes or the README, including what a caller has to do about it.
