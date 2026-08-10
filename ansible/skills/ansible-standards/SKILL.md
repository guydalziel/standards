---
name: ansible-standards
description: 'Use when writing or reviewing Ansible: playbooks, roles, task files, group_vars, inventory, or ansible-lint and molecule runs. Also use when a task is not idempotent, reports changed every run, needs changed_when or failed_when, or mixes become with delegate_to.'
---

# Ansible Standards

## When to Use This

Applies to any Ansible playbook, role, or task file: provisioning, configuration management, or application
deployment.

## Writing or Reviewing a Role

Read [`../../LAYOUT.md`](../../LAYOUT.md) for directory structure, task naming, and play/`site.yml` shape.
Check:

- Does `defaults/main.yml` contain a version string (a package version, an image tag, a release URL)? That's
  a `CONFIGURATION.md` violation; flag it, it belongs in `group_vars/all/versions.yml`.
- Does the role have a `handlers/` or `templates/` directory with nothing using it? Trim it.
- Do task names state the effect ("Allow Calico IP-in-IP overlay traffic (all nodes)"), not the mechanism
  ("Run firewalld task")?

## Adding or Changing a Version Pin

Read [`../../CONFIGURATION.md`](../../CONFIGURATION.md). Every version lives in
`group_vars/all/versions.yml`; nothing else does. If a role's `defaults/main.yml` currently hardcodes one,
move it: add the variable to `group_vars/all/versions.yml`, reference it (`{{ var_name }}`) from wherever the
role used the literal. Reject `latest` as a pin; it isn't one.

## Reviewing for Correctness

Read [`../../CORRECTNESS.md`](../../CORRECTNESS.md). It is not covered by `ansible-lint` or
`--syntax-check`, both of which prove parsing, not behaviour. For every task, check:

- **`when:` clauses**: evaluate each as a real boolean expression by hand. A quoted sub-clause inside a
  boolean chain is a red flag (reads as an always-true string literal).
- **Module arguments naming a protocol/port/option**: verify against the *target OS's* resolution of that
  name, not just the module's docs. Prefer the numeric form when one exists.
- **Every `command`/`shell` task**: has an explicit, reasoned `changed_when`/`failed_when`? The module
  default (always "changed") is a red flag on any task that might be a no-op or a read.
- **Every `delegate_to` inside a `become: true` play**: has its own explicit `become:`? Delegation does not
  inherit or cancel the play's privilege escalation.

## Scaffolding a New Playbook

Follow `LAYOUT.md`'s directory table role-by-role. Create `group_vars/all/versions.yml` from the start, even
with one entry. Retrofitting it later means finding every version literal that snuck into role defaults in
the meantime.
