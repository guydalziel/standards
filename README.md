# standards

House engineering standards and practices, each paired with a Claude Code skill that applies it.

Consolidates what used to be scattered across single-purpose repos. `python-tooling`, for one, housed both
the Python standards and a naming rule that had nothing to do with Python. A directory here is either a
**cross-cutting concern** that applies regardless of language, or a **technology domain** that bundles
everything specific to it.

## Layout

```
standards/
├── gitlab/          cross-cutting: GitLab group/project naming
├── writing/         cross-cutting: Oxford English technical writing standard
├── spacelift/       domain: Spacelift resource naming conventions
├── ansible/         domain: role layout, centralized version config, runtime correctness
├── python/          domain: coding, structure, security, testing, plus a scaffold skill
└── terraform/       domain: file layout, code style, module interface, docs, security, CI
```

A new cross-cutting concern gets its own top-level directory only when it demonstrably applies across more
than one domain. A git-commit-message convention or a code-review checklist would qualify. That's the test
`gitlab/` already passed: `NAMING.md` explicitly documents that it isn't Python-specific. A new domain, which
means a new language or a new tool, gets its own top-level directory. It then grows its own concern-docs
inside it the way `python/` did.

## Using the Skills

Each domain (and `gitlab/`) has a `skills/<name>/` directory with a `SKILL.md` written to be read by Claude
Code. Symlink whichever ones you want active into your personal skills directory:

```bash
ln -s ~/repos/reference/standards/gitlab/skills/gitlab-standards       ~/.claude/skills/gitlab-standards
ln -s ~/repos/reference/standards/writing/skills/writing-standards     ~/.claude/skills/writing-standards
ln -s ~/repos/reference/standards/spacelift/skills/spacelift-standards ~/.claude/skills/spacelift-standards
ln -s ~/repos/reference/standards/ansible/skills/ansible-standards     ~/.claude/skills/ansible-standards
ln -s ~/repos/reference/standards/python/skills/python-standards       ~/.claude/skills/python-standards
ln -s ~/repos/reference/standards/terraform/skills/terraform-standards ~/.claude/skills/terraform-standards
```

Each `SKILL.md` links to its own domain's docs by relative path (e.g. `../../CODING_STANDARDS.md`), so it only
resolves correctly when loaded from inside a checkout of this repo: a symlink, not a copied-out zip.

## Adding a New Standard

1. Decide whether the standard is cross-cutting or belongs inside an existing domain. A cross-cutting concern
   gets its own top-level directory.
2. Write the doc(s) describing the standard. Cite the concrete convention or incident it comes from.
   - See any existing doc here for the style.
   - Generic advice with no house example attached doesn't belong.
3. Add `skills/<name>/SKILL.md` with `name` and `description` frontmatter. Have it read the doc(s) and
   describe how to apply them.
   - The description is what triggers the skill, so make it specific about when to use it.
4. Update this README's layout diagram.
5. Add that domain's own `README.md` if the standard is a new domain.
