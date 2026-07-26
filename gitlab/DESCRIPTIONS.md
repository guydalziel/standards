# GitLab Descriptions

Applies to every GitLab group and project. See [`NAMING.md`](NAMING.md) for the rule that a human-readable
label belongs in `description` rather than in `name`; this document covers what that description should say.

## Every Project and Group Has One

A description is the only place GitLab shows what a repository is without opening it. It appears in the group
overview, in search results, in the project header, and in the API output that tooling reads. A repository
with an empty description is invisible to all four.

More than half the projects in this organization had no description when this was written. The cost is not
theoretical: `site-infra` and `website` sat side by side in the same subgroup, one holding an ACM
certificate, a CloudFront distribution, and a DNS zone, the other holding nothing at all, and nothing on
either page said so.

## The Rules

- **One sentence, ending in a full stop.** Whether it is a full sentence or a noun phrase, it ends the same
  way, so a list of projects reads as one voice.
- **Sentence case.** Capitalize the first word and proper nouns, nothing else.
- **Under 120 characters.** GitLab truncates in list views, and a description that only makes sense when
  fully expanded fails at the job it exists for.
- **Say what the thing is and what it is for.** Not how it is built, not what it depends on, not its history.
- **No preamble.** `This repository contains`, `A repo that`, and `Used for` add length and say nothing.
  Start with the noun.
- **Repeat the type, not the name.** `aws-vpc-lookup` is usefully described as a Terraform module, because a
  reader meeting it in search results has no path context. It is not usefully described as "the aws-vpc-lookup
  repository", which the name already said.

## Examples

Good, taken from this organization:

- `Terraform module for an AWS EC2 instance.`
- `Python CLI program to manage AWS Route 53 records.`
- `Detailed report of an AWS VPC and everything attached to it.`
- `Landing README shown on the reference group's GitLab overview page.`

Avoid:

- `Terraform` (says nothing the group path did not)
- `This repository contains the Terraform code used to build the VPC network for AWS.` (preamble, and 82
  characters spent on what six words would carry)
- `WIP` (a state, not a description, and one that outlives the work every time)

## Groups

The same rules. A group description says what the group collects: `Reusable Terraform modules.` rather than
`Modules`.

## Setting One

```bash
curl --request PUT --header "PRIVATE-TOKEN: <token>" \
  "https://gitlab.com/api/v4/projects/<id_or_path>" \
  --data-urlencode "description=Terraform module for an AWS ECS cluster."
```

Group descriptions use the same field on `/groups/<id_or_path>`.
