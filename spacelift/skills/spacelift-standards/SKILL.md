---
name: spacelift-standards
description: House Spacelift conventions covering resource naming (kebab-case names matching derived identifiers) for spaces, stacks, modules, policies, contexts, and cloud integrations. Use when creating or reviewing Spacelift resources, or auditing an account for naming drift.
---

# Spacelift Standards

## When to Use This

Applies to any Spacelift resource: spaces, stacks, modules, policies, contexts, cloud integrations.

## Naming

Read [`../../NAMING.md`](../../NAMING.md) before creating a resource, not after. Spacelift derives an
identifier from the name at creation and never revises it. A name typed as `AWS plan baseline` therefore
leaves a permanent `aws-plan-baseline` identifier alongside it.

Flag, and fix if asked to:

- A name that isn't kebab-case, or that differs from the identifier Spacelift derived from it.
- A module named with its provider prefix (`aws-vpc-network`), which yields
  `terraform-aws-aws-vpc-network`. The name omits the provider; Spacelift adds it.
- A cloud integration named after the account alone (`sandbox01`) rather than `<provider>-<account>`.
- A space whose name no longer matches the AWS OU or account it mirrors.

Do not rename a resource created from a vendor template or integration. `trivy-Trivy` keeps its name.

## Before Adding a Policy or Context

Check whether one already exists. This account carried an unattached `trivy-Trivy` context and a matching
plan policy for some time. A second, worse implementation was written before anyone noticed the first. List
existing contexts and policies, and check what they are attached to, before building.

A policy or context attached to nothing does nothing. Attachment is the thing worth verifying, not
creation.

## Verifying a Policy Actually Runs

A plan policy reading `input.third_party_metadata.custom.<key>` needs a hook that writes
`<key>.custom.spacelift.json` at the project root. Without it the policy evaluates against no input and
passes everything. The run log states which inputs it found:

```
Loading custom plan policy inputs...
1 custom plan policy input found: trivy
```

`0 custom plan policy inputs found` means the policy is decorative.
