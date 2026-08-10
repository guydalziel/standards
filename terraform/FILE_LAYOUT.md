# Terraform File Layout

A numbered-prefix convention for splitting a Terraform/OpenTofu root module or reusable module into files.
The file name alone tells you where something lives in the config → vars → resources → outputs pipeline,
without opening it. Derived from house Terraform stacks (`kubeadm-aws-spot`, `aws-vpc-lookup`,
`aws-security-group`, `tf-aws-network-vpc`) after auditing them for drift. Three different names were in use
for the same file before this was written down.

Terraform does not care about file names or boundaries within a module; every file is concatenated by block
type. This convention exists purely for human navigation.

The wider Terraform community uses unnumbered names instead: `versions.tf`, `providers.tf`, `variables.tf`,
`locals.tf`, `data.tf`, `main.tf`, `outputs.tf`. That set carries no ordering, so a directory listing sorts
`data.tf` above `variables.tf` and tells a reader nothing about which file feeds which. House stacks use the
numbered scheme below. Expect the unnumbered names in third-party modules and don't renumber someone else's
module to match.

## The Rule

| File | Contents | Present when |
|---|---|---|
| `00-providers.tf` | `terraform { required_version, required_providers }` block, plus `provider` block(s) | Always |
| `10-backend.tf` | `terraform { backend "..." {} }` block only | Only when using a non-default (e.g. `s3`) backend; omitted for local state and for reusable modules, which never declare their own backend |
| `20-variables.tf` | every `variable` block | Always, if the config takes any input |
| `30-locals.tf` | every `locals` block | Only if the config needs derived values |
| `40-data.tf` | every `data` block | Only if the config reads external state |
| `70-main.tf` | the config's primary `resource`/`module` blocks | Always |
| `71-`, `72-`, … | named splits of `70` when one file covers more than a reviewer can hold in view at once | Only when a stack earns it; see Splitting `70`, below |
| `90-outputs.tf` | every `output` block | Only if the config exposes outputs |

Gaps at `50`, `60`, and `80` are deliberate, not oversights. They leave room to insert a new category later
without renumbering every file that follows it.

## Splitting `70`

`70-main.tf` may split into `71-*.tf`, `72-*.tf`, and so on when the config's resources cover more than one
distinct sub-concern within the same domain. See `aws-vpc-k8stest`'s `70-network.tf` (VPC + subnets),
`71-connectivity.tf` (IGW + NAT gateway), and `72-routes.tf` (route tables): three sub-concerns of "provision
this VPC," not three unrelated features.

`70-main.tf` itself keeps the literal name `main` in the common case, where a config's resources are one
cohesive block worth reading together. See `aws-ec2-instances/70-main.tf` (AMI lookup + instances + rendered
inventory) or `aws-security-group/70-main.tf`. A config may rename `70-main.tf` to something domain-specific,
such as `70-network.tf`, only when it also uses `71-`/`72-` splits. The rename then signals "this is the first
of several", not "I felt like a different name today".

Do not invent a one-off numbered slot for a single resource or module call that doesn't need its own file. See
Anti-Pattern, below.

## Anti-Pattern: an Ad Hoc Numbered Slot

`aws-ec2-instances` originally had a `60-security.tf` holding one `module "sg_k8s_cluster"` call. It had its
own number for no structural reason. It wasn't a data source, a distinct sub-concern of `70`, or anything else
the numbering scheme has a category for. It was folded into `70-main.tf`. A module or resource call belongs in
`70-main.tf` (or an earned `71-`/`72-` split) unless it is itself one of the five categories above.

## Reusable Modules

A reusable module (no backend, often no `locals`/`data`) still uses the same numbering with the non-applicable
files simply absent. Two house examples:

- `aws-vpc-lookup`: `00-providers.tf`, `20-variables.tf`, `30-locals.tf`, `40-data.tf`, `90-outputs.tf`. No
  `70-main.tf`, since the module has no resources of its own, only data lookups.
- `aws-security-group`: `00-providers.tf`, `20-variables.tf`, `30-locals.tf`, `70-main.tf`, `90-outputs.tf`.
  No `40-data.tf`, since it has no data sources.

## Fixed File Names Outside This Scheme

`terraform.tfvars`, `terraform.tfvars.example`, and `.terraform.lock.hcl` keep their Terraform-mandated names;
they are never renamed into the numbered scheme. `terraform.tfvars` (real values) is always gitignored, and
`terraform.tfvars.example` (placeholder values, safe to commit) is always tracked. See the `gitlab/` and
`python/SECURITY.md` standards for why real values never enter git history in the first place.

A root module commits `.terraform.lock.hcl`, so every contributor and the CI runner resolve the same provider
versions rather than each re-resolving the constraint. A reusable module doesn't. Its lock file records the
versions that happened to suit the module's own test run, and it has no authority over a consumer. The
consumer's root module does the resolving. Review a lock file diff on its own; a provider hash change buried
in a feature branch is how an unintended upgrade ships.

The generated `.terraform/` directory is never committed, in either case.

## `.gitignore`

Two canonical files, copied verbatim rather than written per repository:
[`gitignore/module.gitignore`](gitignore/module.gitignore) for a reusable module and
[`gitignore/root.gitignore`](gitignore/root.gitignore) for a root module. They differ by one entry, the lock
file, for the reason above.

```console
$ cp terraform/gitignore/module.gitignore ~/src/aws-security-group/.gitignore
```

Neither file names an example or test directory. Git matches a pattern containing no slash at every depth, so
`terraform.tfvars` covers `example/terraform.tfvars` too. A module that adds a directory later needs no edit.

A repository-specific entry is the exception, not the pattern to follow. `.trivyignore` in
`aws-application-load-balancer` earns its place by carrying a documented rule suppression. An entry covering
someone's local scratch directory belongs in `~/.config/git/ignore`, not in a repository every consumer reads.

Ignoring a file does not untrack one already committed. Where a repository has a lock file in its history,
`git rm --cached .terraform.lock.hcl` removes it from the index while leaving the local copy in place.
