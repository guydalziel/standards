# Terraform Code Style

Formatting, naming, and expression conventions for Terraform/OpenTofu HCL. This covers what goes *inside* a
file. See [`FILE_LAYOUT.md`](FILE_LAYOUT.md) for which file a block belongs in, and
[`INTERFACE.md`](INTERFACE.md) for the variable and output contract a module exposes to its callers.

## Formatting

- Run `tofu fmt -recursive` (or `terraform fmt -recursive`) before every commit. Indentation and keyword
  casing aren't a matter of taste; they're whatever the formatter produces.
- Order arguments within a resource block: core attributes first, then nested blocks, then meta-arguments
  (`lifecycle`, `depends_on`, `count`/`for_each`) last.
- Keep one blank line between top-level blocks and never two in a row. The formatter doesn't collapse
  multiple blank lines, so this stays a review item.
- Put one argument per line once a block has more than one argument. A block collapsed onto one line hides
  the next argument added to it inside an already-long diff line.
- Break a long expression across lines where the break improves readability. `fmt` won't do this for you.
- Use ASCII punctuation in code, examples, and documentation. A typographic quote or dash pasted in from a
  rendered document is a syntax error in HCL and an invisible diff in prose.
- Use `hcl` fenced code blocks in Markdown, not `terraform` and not a bare fence.

## Naming and Tagging

- Resource and data source names are lowercase, singular, and underscore-delimited (`aws_instance.web`, not
  `aws_instance.Webs`).
- Variables, locals, outputs, and module call labels are `snake_case` as well. Tag keys follow their own
  convention; see Tag Keys below.
- Name a single object in the singular and a collection in the plural: `subnet_id` for one, `subnet_ids` for a
  list, set, or map.
- Names describe purpose, not implementation. `private_subnet_ids` beats `computed_values`.
- Abbreviate only where the abbreviation is the standard term in the domain: `vpc`, `arn`, `az`, `iam`, `kms`.
- Avoid `this`, `main`, or `default` as a resource label unless the module has exactly one obvious object of
  that type. This rule is about resource labels, not file names; `70-main.tf` remains the correct file name in
  the common case (see [`FILE_LAYOUT.md`](FILE_LAYOUT.md)).

## Tag Keys

A house-defined tag key is lowercase, with hyphens between words: `environment`, `managed-by`,
`subnet-number`. Tag keys are case-sensitive in AWS. A mix of `Environment` and `environment` across an estate
produces two unrelated keys, two cost-allocation series, and IAM conditions that match neither reliably.

- Every resource that supports tags gets `environment`, `owner`, and `managed-by = "terraform"` at minimum,
  plus `project` where the stack belongs to a named piece of work. Propagate these through a shared `locals`
  map rather than repeating them per resource.
- A tag key defined outside this organization keeps the exact form its owner requires, whatever the house
  convention says. Lowercasing one of these doesn't make it non-compliant, it makes it non-functional:
  - `Name` is AWS's display-name tag. Renaming it to `name` leaves every resource blank in the console.
  - `kubernetes.io/role/elb` and `kubernetes.io/role/internal-elb` are read verbatim by the AWS cloud
    provider to select subnets for load balancer placement. The same goes for `kubernetes.io/cluster/<name>`
    and `karpenter.sh/discovery`.
  - The `aws:` prefix is reserved by AWS and can't be set at all.
- A module merges its standard tags in one place and doesn't silently overwrite a caller's tag unless it owns
  that key by policy. Document which keys the module sets.

### `Name`

Every resource that supports tags sets `Name`, including the resource types that already carry a native
`name`, `family`, or `stage_name` argument.

Setting it only where AWS provides no other label is the more economical rule. This estate followed that rule
by habit before anything was written down. It was dropped for two reasons.

Enforcement is the first. A rule that exempts resource types needs a list of them, and that list has to track
every provider release that adds tag support. "Declares tags, therefore declares `Name`" needs no list and is
checked by `policy/module.rego`.

The second is that a native `name` and a `Name` tag are not interchangeable to everything downstream. A tag is
what cost allocation, Resource Groups, tag-based IAM conditions, and most third-party tooling can actually
see; a resource argument is not.

The duplication this produces on a resource such as `aws_lb` is the accepted cost.

`Name` describes the resource, not the module that made it. Where a module creates several resources, each
gets its own value rather than all sharing the module's name: `web-alb`, `web-alb-https`, `web-alb-tg-8080`.

Changing an existing tag key is a remove-and-add, not a rename. Before applying one to live infrastructure,
check two things:

- Whether the old key is activated as a cost allocation tag. The history under it doesn't migrate.
- Whether it's referenced in an IAM or SCP condition such as `aws:ResourceTag/Environment`, which stops
  matching.

See [`TESTING.md`](TESTING.md) for the plan review this warrants.

## Expressions

- Reference variables directly (`var.x`) instead of through interpolation-only syntax (`"${var.x}"`). Reserve
  interpolation for embedding a value inside a longer string.
- Prefer built-in functions (`format`, `join`, `merge`, `coalesce`) over manual string concatenation.
- Use `for_each` or `count` for repeated resources instead of hand-duplicating blocks.
- Use `jsonencode()`/`yamlencode()` when a resource argument expects a structured document, rather than
  building the string by hand.
- Move a complex condition into a named local rather than nesting it inline. A conditional a reviewer has to
  parse twice belongs behind a name.
- Use `try()` only where missing or malformed data is genuinely expected. A broad `try()` wrapped around a
  whole expression turns a real error into a silently wrong value.
- Use `can()` for validation probes, particularly around a `regex()` or a type conversion that can fail.
- Use `lookup()` where a missing map key is expected and the fallback is part of the module's contract. Use
  direct attribute access where the attribute is required, so a missing one fails loudly instead of
  defaulting.
- Use `coalesce()` only where falling back past a `null` is the intended behaviour, not as a general
  default-value idiom.
- Don't rely on implicit type conversion. Terraform's automatic conversion between strings and numbers is
  convenient until a value such as `"08"` reaches it.

## Collections

- Pick the collection type by what it guarantees. Use a list when order matters, a set when uniqueness matters
  and order doesn't, and a map when stable identity matters.
- Use a map with stable keys for `for_each`. A key derived from a list index or from provider-returned order
  destroys and re-creates resources whenever the underlying collection shifts.
- Sort any list exposed through an output, and convert a set to a sorted list before exposing it. Provider
  ordering is not a stable contract, and an unsorted output produces a spurious diff for every consumer.
- Where a map key comes from caller input or from provider data, document what has to be unique. A duplicate
  key is a plan-time error whose message doesn't name the caller's actual mistake.

## Locals

- A local names a meaningful intermediate value. It isn't a place to rename a variable once; `local.vpc_id =
  var.vpc_id` adds a hop and no meaning.
- Use a local for an expression repeated across resources, so a change to it happens in one place.
- Keep related locals together, and keep them deterministic: sort anything that feeds an output or a
  `for_each`.
- Comment a local only where the expression isn't self-explanatory. A better name usually removes the need.

## Data Sources

- A data source belongs in the module's contract, not hidden in its implementation. A lookup decides what the
  module operates on, so the caller needs to know what it matches. `aws-vpc-lookup` is the extreme case: a
  module built entirely out of `40-data.tf` and `90-outputs.tf`.
- Keep a lookup selector specific enough to match exactly one object, and document the matching rules,
  including case sensitivity, per [`DOCUMENTATION.md`](DOCUMENTATION.md).
- Validate caller input where an ambiguous or empty match would produce a confusing provider error, or worse,
  silently select the wrong resource. See [`INTERFACE.md`](INTERFACE.md).
- Don't depend on the order a data source returns results in. Sort before exposing anything derived from it.
- Comment a multi-step lookup where the chain of data sources isn't obvious from the names alone.

## Resources

- Prefer `for_each` over `count` wherever instances need stable identity. Under `count`, removing the second
  of three subnets renumbers the third and destroys it.
- Reserve `count` for simple enable/disable behaviour (`count = var.enabled ? 1 : 0`) and for genuinely
  positional resources.
- Use a `dynamic` block only where it removes real duplication, or where an optional nested block leaves no
  alternative. It usually costs more readability than it saves.
- Set an argument explicitly when its value matters to security, durability, cost, or behaviour, even where
  the current provider default already matches. A provider default can change across a major version; an
  explicit argument can't.
- Add a `lifecycle` block only for a stated reason. See [`MODULE_DESIGN.md`](MODULE_DESIGN.md) for when each
  meta-argument applies.
- Use `depends_on` only where Terraform can't infer the dependency from a reference. An unnecessary one slows
  the graph and obscures the real relationship.

## Providers and Version Pinning

- Declare every provider in `required_providers` with an explicit `source` and version constraint. No implicit
  latest.
- Use pessimistic constraints (`~>`) rather than open-ended `>=`, so a provider bump is a deliberate action.
- Set `required_version` in the `terraform` block so the CLI itself is pinned across contributors' machines,
  not just the providers.
- A reusable module doesn't configure a provider. It declares what it requires and receives the configured
  provider from its caller. A module that genuinely owns provider aliases is the rare exception, and justifies
  itself in its own README.
- Keep constraints as narrow as practical without blocking an ordinary patch upgrade. Don't fold a provider
  major-version bump into an unrelated change.

## Comments

- A comment explains why, not what. The HCL already says what.
- Prefer a clearer name over a comment that compensates for an unclear one.
- Keep a comment next to the behaviour it explains, and delete it when that behaviour moves or changes. A
  stale comment misleads more than a missing one.
- The cases that earn a comment: non-obvious provider behaviour, a migration constraint, deliberate drift
  handling, and a security trade-off.
- Don't use comments inside a variable's `type` expression to document its attributes. See
  [`INTERFACE.md`](INTERFACE.md) for where attribute documentation belongs.

## Documentation

- Every `variable` and `output` has both a `description` and an explicit `type`. An untyped or undescribed
  input is a support burden on whoever calls the module next. See [`INTERFACE.md`](INTERFACE.md) for the full
  variable and output contract.
- Every module (root or reusable) has a `README.md`. See [`DOCUMENTATION.md`](DOCUMENTATION.md) for its
  required structure, and [`FILE_LAYOUT.md`](FILE_LAYOUT.md) for where the module's other files live.
