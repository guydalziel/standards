# Terraform Policy as Code

House standards are enforced by Rego at two points, against two different inputs. Knowing which point can
see what is the whole design.

## Two Enforcement Points

| | Source policy | Plan policy |
|---|---|---|
| Runs in | GitLab CI, on merge request | Spacelift, during a run |
| Input | the HCL itself, parsed to JSON | `tofu plan` output |
| Sees | declarations: variables, outputs, provider constraints | resolved values: real CIDRs, real tags, what will change |
| Cannot see | what a value resolves to at apply time | anything about a module that no stack calls |
| Tool | `conftest --parser hcl2` | Spacelift `PLAN` policy |

**A reusable module never produces a plan.** Nothing calls it in CI, so no plan exists, so a Spacelift plan
policy can never evaluate it. Source policy is the only enforcement a module gets before release. This is why
both exist rather than one.

The reverse also holds. Source policy cannot tell whether `var.cidr` is `10.0.0.0/8`, because at that point
it is an unresolved variable. Only the plan knows.

## Source Policy

[`policy/module.rego`](policy/module.rego) encodes the module contract rules from
[`INTERFACE.md`](INTERFACE.md) and [`CODE_STYLE.md`](CODE_STYLE.md). It asserts that:

- Every variable declares a description, a type, and `nullable`.
- No variable is typed `any`.
- Every output is described.
- No description ends in a full stop.
- Provider constraints are pessimistic.
- `required_version` is set.
- A reusable module declares no provider block.

It runs from [`ci/module.gitlab-ci.yml`](ci/module.gitlab-ci.yml), which every module repository includes.

## Plan Policy

The `aws-plan-baseline` policy in Spacelift covers what only a plan can show:

- Static IAM access keys.
- Public admin-port ingress.
- S3 public access misconfiguration.
- Missing mandatory tags on resources about to be created.
- Destructive deletes in production without a `breakglass` label.

## Writing a Rule

Verify the shape of the input before writing the rule against it. The HCL2 parser produces
`input.variable[name]` as a map, not a list. A rule written against the wrong shape fails open: it matches
nothing, reports nothing, and looks like a pass.

Test both directions. A rule that fires on a broken fixture but not on a clean module is proven. A rule that
merely produces no output has proven nothing. The `trivy-Trivy` policy in this organization's Spacelift
account sat attached to nothing for months, reporting success on every run it never saw.

## Third-Party Input

A plan policy can read data a hook publishes, exposed as `input.third_party_metadata.custom.<key>` from a
file named `<key>.custom.spacelift.json` at the project root. The Trivy integration uses this. The run log
states what it found:

```
Loading custom plan policy inputs...
1 custom plan policy input found: trivy
```

`0 custom plan policy inputs found` means the policy is evaluating against nothing.
