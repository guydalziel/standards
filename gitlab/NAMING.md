# GitLab Naming

Applies to every GitLab group and project, regardless of language. This is not a Python-specific rule, it
just lives alongside the other house standards.

## The Rule

A group or project's **name** and **path** must be the identical string, and that string must be
kebab-case: lowercase ASCII letters, digits, and hyphens only. No spaces, no capital letters, no separate
"friendly" name.

- Good: path `py-cli-common`, name `py-cli-common`.
- Bad, all three found and fixed in this org:
  - Path `aws-route53-manager`, name was `AWS Route53 Manager`.
  - Path `tf-aws-network-vpc`, name was `Terraform AWS VPC Network`.
  - Path `py-fastapi-k8s-helm`, name was `4C Security Reference Architecture`, which has no visible
    relationship to its own path.

All three now have name equal to path.

`name` and `path` are independent GitLab fields. Nothing enforces the name being kebab-case or matching the
path. They drift apart silently the moment someone types a capitalized, spaced title into the "Project name"
field.

For a Python project, this string is also the package's `project.name` in `pyproject.toml`. See
[`../python/CODING_STANDARDS.md`](../python/CODING_STANDARDS.md). One string therefore names the git repo,
the GitLab URL, the package-registry distribution, and the console-script entry point, with no translation
step between them.

## Word Order and Prefixes

Kebab-case and `name` equal to `path` settle the *form* of a name. They say nothing about which words appear
or in what order, which is where this organization's repositories actually diverged.

Order words from general to specific: provider, then service, then qualifier.

- `aws-vpc-network`, `aws-vpc-lookup`, `aws-security-group` all follow it.
- `tf-aws-network-vpc` does not, on two counts: it carries a tool prefix, and it reverses `vpc` and
  `network` relative to every sibling. Sorted alphabetically, it files under `t` rather than beside the
  other `aws-` repositories it belongs with.

Do not prefix a repository with the tool that reads it. The containing group already says so. A repository in
`automation/iac/modules` needs no `tf-` or `terraform-` on the front. The prefix actively hurts: every such
repository sorts together under one letter, instead of grouping by what it manages.

Keep a compound word hyphenated rather than run together. `aws-vpcinfo` reads as one token and breaks the
general-to-specific ordering that `aws-vpc-info` preserves.

## Groups

Same rule. A subgroup that exists purely for organization, such as `tooling`, `iac`, or `reference`, is named
that one path word. It isn't named an expanded phrase like "Operations Tooling" or "Infrastructure as Code".

## Human-Readable Labels Go in `description`, Not `name`

If a more descriptive label is wanted, put it in the group's or project's **description** field. A
description is free text and doesn't leak into clone URLs, breadcrumbs, tab-completion, or
cross-repository references. That is exactly where "Operations Tooling" or "AWS Route53 Manager" belongs
if it's wanted at all.

The rules for what a description says, and how long it may be, are in [`DESCRIPTIONS.md`](DESCRIPTIONS.md).
A description always ends with a full stop, whether it's a full sentence or a noun phrase (`Terraform module
for an AWS EC2 instance.`). Nothing enforces this any more than it enforces `name` matching `path`. A mix of
styles creeps in the same way: some written as a sentence, some as a title fragment. Consistent punctuation
is what makes a page listing several groups or projects side by side read as one voice instead of several.
GitLab's own group and project list view is that page.

## Creating a New Group or Project

Set `name` explicitly to the same string as `path` at creation time. Don't accept whatever capitalized,
spaced text was typed into the "Project name" field. GitLab otherwise auto-slugifies a different string into
`path`, leaving the two to disagree.

## Fixing an Existing Group or Project

Changing `name` to match `path` does **not** change `path`, so it does not change the clone URL, CI
variables, container registry prefix, or web URL. This is a display-string fix only, safe to apply without
coordinating a rename/redirect.

```bash
# Project (id_or_path is the numeric ID or URL-encoded path_with_namespace)
curl --request PUT --header "PRIVATE-TOKEN: <token>" \
  "https://gitlab.com/api/v4/projects/<id_or_path>" \
  --data "name=<path>"

# Group
curl --request PUT --header "PRIVATE-TOKEN: <token>" \
  "https://gitlab.com/api/v4/groups/<id_or_path>" \
  --data "name=<path>"
```
