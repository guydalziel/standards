# Correctness

`ansible-lint` and `ansible-playbook --syntax-check` prove a playbook parses. Neither proves it does the
right thing at runtime. Both bugs below passed lint and syntax-check clean.

## Idempotency: `when` Must Be a Real Expression, Not a String

`kubeadm-aws-spot`'s `containerd` role had a task meant to regenerate `config.toml` only when it was missing,
empty, or stale:

```yaml
# Before: always truthy, so this task "changed" and restarted containerd on every single run
when:
  - not _containerd_config.stat.exists or
    _containerd_config.stat.size == 0 or
    "'version = ' not in (_containerd_config_content.content | default('') | b64decode)"
```

The stray double quotes around the third clause turn it into a Jinja **string literal**, not a boolean
sub-expression. A non-empty string is always truthy, so the whole `or` chain is always true.

```yaml
# After: a real 3-part boolean expression
when: >-
  not _containerd_config.stat.exists or
  _containerd_config.stat.size == 0 or
  'version = ' not in (_containerd_config_content.content | default('') | b64decode)
```

Only the outer quoting changed. The inner `'version = '` single-quoted string is a legitimate Jinja literal
used correctly inside `not in`. The bug was the *wrapping* quotes, not that one.

**Check:** for any multi-clause `when:`, mentally evaluate it as Python/Jinja, not as English. A quoted
sub-clause in a boolean chain is a red flag; read it back as "always true" and ask why.

## Verify Module Arguments Against Real Runtime Semantics

`kubeadm-aws-spot`'s `kfirewall` role added a rich rule meant to allow Calico's IP-in-IP overlay (IP protocol
number **4**):

```yaml
# Before: lints clean, applies clean, does not unblock protocol 4
rich_rule: 'rule family="ipv4" source address="{{ vpc_cidr }}" protocol value="ipip" accept'
```

`firewalld` resolves a non-numeric `protocol value` via the target OS's `/etc/protocols`. On Rocky Linux,
`/etc/protocols` names protocol **94** `ipip` and protocol **4** `ipv4`, the opposite of what the rule's
author assumed. The rule was syntactically valid, applied without error, and allowed the wrong protocol
number. Cross-node pod networking stayed broken; nothing in `ansible-lint` or `firewalld`'s own validation
could have caught it.

```yaml
# After: numeric, unambiguous across distros
rich_rule: 'rule family="ipv4" source address="{{ vpc_cidr }}" protocol value="4" accept'
```

**Check:** some module arguments name a protocol, port, or option through a string the *target OS* resolves,
rather than Ansible itself. Verify those against that OS, not just against the module's own documentation.
Prefer the numeric or otherwise unambiguous form where one exists. Name resolution is a second, OS-specific
lookup that a reviewer can't see from the YAML alone.

## `changed_when` / `failed_when` on Every `command`/`shell` Task

`ansible.builtin.command` and `ansible.builtin.shell` report `changed: true` unconditionally unless told
otherwise. They have no idea whether the command they ran actually changed anything. Every such task needs
an explicit, reasoned `changed_when`/`failed_when`, not the module default. `cni_calico`'s idempotency check
is the pattern to copy:

```yaml
- name: Check whether Calico is already installed
  ansible.builtin.command: kubectl --kubeconfig /etc/kubernetes/admin.conf get daemonset calico-node -n kube-system
  register: _cni_calico_existing
  changed_when: false   # a read; never represents a state change
  failed_when: false    # rc != 0 means "not installed yet", not an error

- name: Apply the Calico manifest
  ansible.builtin.command: kubectl --kubeconfig /etc/kubernetes/admin.conf apply -f {{ cni_calico_manifest_url }}
  when: _cni_calico_existing.rc != 0
  changed_when: true    # only runs when it's actually going to change something
```

## `become` and `delegate_to` Are Independent

`delegate_to: localhost` does **not** cancel a play's inherited `become: true`. `kubeconfig_fetch` runs in a
play with `become: true`, which the tasks that read root-owned files on the remote control node need. Its two
`delegate_to: localhost` tasks therefore override it explicitly with `become: false`:

```yaml
- name: Point the fetched kubeconfig at the SSH-tunnelled local port
  ansible.builtin.replace:
    path: "{{ kubeconfig_fetch_local_dir }}/{{ kubeconfig_fetch_filename }}"
    regexp: 'server: https://.*:6443'
    replace: 'server: https://127.0.0.1:6443'
  delegate_to: localhost
  become: false   # without this, the task tries to sudo on the operator's own workstation
```

**Check:** any task with `delegate_to: localhost` (or any host outside the play's normal target) inside a
`become: true` play needs its own explicit `become:`. Don't assume delegation implies a fresh privilege
context.
