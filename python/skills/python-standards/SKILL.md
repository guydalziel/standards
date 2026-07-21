---
name: python-standards
description: House standards for small Python CLI/tooling projects (naming, structure, error handling, security, testing, hatch/ruff tooling). Use when writing or reviewing Python code in this style, or scaffolding a new project of this kind.
---

# Python Standards

## When to Use This

This skill applies to small Python command-line tools that talk to AWS and/or a database — the shape of
`db-extract-events` and `aws-route53-manager`. It is not a general Python style guide: it doesn't cover web
applications, data science notebooks, or long-running services.

## Reviewing or Writing Code in an Existing Project

Read [`../../CODING_STANDARDS.md`](../../CODING_STANDARDS.md) and [`../../SECURITY.md`](../../SECURITY.md),
then apply them directly to the code at hand.

## Scaffolding a New Project

1. Read [`../../PROJECT_STRUCTURE.md`](../../PROJECT_STRUCTURE.md).
2. Copy everything under `templates/` into the new project's root directory.
3. Rename the placeholder name throughout the copied files:
   - `example_package` → `<new_package_name>` (the import name)
   - `example-package` → `<new-project-name>` (the distribution name and console script name)
   - Rename the `example_package/` directory itself to `<new_package_name>/`.
   - Rename `pyproject.toml.template` → `pyproject.toml`, `README.md.template` → `README.md`,
     `BUILD.md.template` → `BUILD.md`, `.gitlab-ci.yml.template` → `.gitlab-ci.yml`.
   - Update the substituted name in: `pyproject.toml` (`name`, `[project.scripts]`), `README.md`, `BUILD.md`,
     `cli.py`'s `PROGRAM_NAME` and `PACKAGE_NAME` constants.
4. `py-cli-common` is already declared as a dependency in the template's `pyproject.toml` — see
   [`../../BUILD.md`](../../BUILD.md) in `py-cli-common`'s own repo, or the new project's copied `BUILD.md`,
   for how to authenticate against its package registry.
5. Fill in the real `description` in `pyproject.toml` and `README.md`, and replace `run()` in `cli.py` with
   the project's actual workflow.

## Adding Tests

Read [`../../TESTING.md`](../../TESTING.md).

## Build and CI Setup

Read [`../../BUILD.md`](../../BUILD.md) for this repo's own conventions, and use the copied
`.gitlab-ci.yml`/`BUILD.md` in the new project as the starting point for that project's own build docs.
