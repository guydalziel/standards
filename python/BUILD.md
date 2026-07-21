# Build Guide

This repository is documentation and a Claude Code skill, not a distributable Python package — there is
nothing to `hatch build` or publish. Hatch is used only to run its test suite and linter with the same
tooling as the projects these standards apply to.

## Prerequisites

- Python 3.10 or newer
- `hatch` installed locally

Install Hatch if needed:

```bash
python3 -m pip install hatch
```

## Running Tests

```bash
hatch run test
```

That runs:

```bash
python -m unittest discover -s tests -v
```

This includes `tests/test_scaffold.py`, which copies `skills/python-standards/templates/` into a temporary
directory, renames the `example_package`/`example-package` placeholders, and runs the generated project's own
test suite — proving the scaffold template stays valid as the standards evolve.

## Linting

```bash
hatch run ruff check .
```

This lints every tracked Python file in the repository, including the example project under
`skills/python-standards/templates/`.

## Installing the skill

Symlink this domain's skill directory into your personal Claude Code skills directory so `SKILL.md`'s
relative links to the docs in this same `python/` directory keep working:

```bash
ln -s /home/gdalziel/repos/engineering/standards/python/skills/python-standards ~/.claude/skills/python-standards
```
