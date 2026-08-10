# Spacelift Resource Naming

Applies to every Spacelift resource: spaces, stacks, modules, policies, contexts, and cloud integrations.

## The Rule

A resource's **name** is kebab-case: lowercase ASCII letters, digits, and hyphens only. Where Spacelift
derives an identifier from the name, the name and the identifier must be the identical string.

This is the same rule as [`../gitlab/NAMING.md`](../gitlab/NAMING.md), for the same reason. Spacelift
slugifies a name into an identifier at creation: a policy named `AWS plan baseline` gets the identifier
`aws-plan-baseline`. The identifier is what appears in Terraform configuration, API calls, and URLs, while
the name is what appears in the console. Two strings for one resource, and no way to guess one from the
other without looking.

Both policies in this organization were created that way and have been renamed to match their identifiers.

## Identifiers Are Immutable

Renaming a resource does not change an identifier Spacelift has already derived. The `sandbox` space still
carries the identifier `sandboxes-01KT52FT5ZNFTKTSV8B2VMBGYM` because it was created as `sandboxes` and
renamed afterwards. Nothing can now bring the two into agreement short of recreating the space and moving
every stack inside it.

Get the name right at creation. It is a display-string fix afterwards at best, and a rebuild at worst.

## Per Resource Type

| Resource | Pattern | Example |
|---|---|---|
| Space | the AWS OU or account it mirrors | `security`, `workload`, `sandbox01` |
| Stack | `<account>-<component>-<instance>` | `sandbox01-vpc-01` |
| Module | `<service>-<thing>`, no provider prefix | `vpc-network` |
| Policy | `<subject>-<action>` | `aws-plan-baseline`, `tag-driven-module-release` |
| Context | `<purpose>-<scope>` | `terragrunt-runtime` |
| Cloud integration | `<provider>-<account>` | `aws-sandbox01` |

Modules omit the provider because Spacelift adds it. A module named `vpc-network` with
`terraform_provider = "aws"` becomes `terraform-aws-vpc-network`, which is what the Terraform module
registry expects. Naming the module `aws-vpc-network` produces `terraform-aws-aws-vpc-network`; this
organization shipped that exact mistake and corrected it before any version was published.

## Third-Party Resources Keep Their Own Names

A resource created from a vendor's template or integration keeps the name that vendor gave it, whatever
this standard says. The `trivy-Trivy` context and its matching policy came from Spacelift's Trivy
integration. Renaming them would break the correspondence with the vendor's own documentation and mounted
scripts, for no gain.

This is the same carve-out that [`../terraform/CODE_STYLE.md`](../terraform/CODE_STYLE.md) makes for tag keys
such as `Name` and `kubernetes.io/role/elb`. House conventions govern what this organization creates, not what
it consumes.

## Spaces Mirror the AWS Organization

A space is named after the OU or account it corresponds to, so a reader can move between the AWS console
and Spacelift without translating. Where an OU is renamed, the space follows, subject to the immutability
above.
