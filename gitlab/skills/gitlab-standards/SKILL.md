---
name: gitlab-standards
description: 'Use when creating a GitLab group or project, renaming one, or auditing an org for naming drift: a name that differs from its path, a non-kebab-case path, or a description missing its final full stop. Governs the GitLab layer only, not code inside any repo.'
---

# GitLab Standards

## When to Use This

Applies whenever a GitLab group or project is created, or when auditing an existing org for naming drift.
Language-agnostic; it governs the GitLab layer, not code inside any given repo.

## Creating a New Group or Project

Read [`../../NAMING.md`](../../NAMING.md). Set `name` explicitly to the same kebab-case string as `path` at
creation time. Don't accept whatever capitalized, spaced text was typed into the "Project name" field.
GitLab otherwise auto-slugifies a different string into `path`. Where a human-readable label is wanted, put
it in `description`, never in `name`, and end it with a full stop.

## Auditing an Existing Org

For each group and project, compare `name` and `path` (both available via the GitLab API,
`GET /groups/:id` and `GET /projects/:id`). Flag any mismatch. Fixing `name` to match `path` is a
display-string-only change. It doesn't touch `path`, so it never breaks a clone URL, CI variable, or
container registry prefix. It needs no coordination with anyone who has the repo cloned. See `NAMING.md`'s
"Fixing an Existing Group or Project" section for the exact API calls.

Also check every non-empty `description` ends with a full stop. This is the same kind of drift as a name/path
mismatch. Nothing enforces it, so it accumulates one inconsistent entry at a time. Fixing it is the same PUT
call as fixing `name`, just with `description=<text ending in a full stop>` instead of `name=<path>`.
