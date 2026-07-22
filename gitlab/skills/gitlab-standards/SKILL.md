---
name: naming-standards
description: House naming convention for GitLab groups and projects (name must equal path, kebab-case, no separate display name). Use when creating a GitLab group/project, or auditing existing ones for a name/path mismatch.
---

# Naming Standards

## When to Use This

Applies whenever a GitLab group or project is created, or when auditing an existing org for naming drift.
Language-agnostic — it governs the GitLab layer, not code inside any given repo.

## Creating a New Group or Project

Read [`../../GITLAB_NAMING.md`](../../GITLAB_NAMING.md). Set `name` explicitly to the same kebab-case string
as `path` at creation time — do not accept whatever capitalized, spaced text was typed into a "Project name"
field and leave it as the display name while GitLab auto-slugifies a different string into `path`. If a
human-readable label is wanted, put it in `description`, never in `name`.

## Auditing an Existing Org

For each group and project, compare `name` and `path` (both available via the GitLab API,
`GET /groups/:id` and `GET /projects/:id`). Flag any mismatch. Fixing `name` to match `path` is a
display-string-only change — it does not touch `path`, so it never breaks a clone URL, CI variable, or
container registry prefix, and needs no coordination with anyone who has the repo cloned. See
`GITLAB_NAMING.md`'s "Fixing an Existing Group or Project" section for the exact API calls.
