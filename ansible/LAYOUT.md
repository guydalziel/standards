# Role and Playbook Layout

## Role Directory Structure

A role has exactly the subdirectories it needs, no empty stubs for future use. Compare `kubeadm-aws-spot`'s
three node-prep roles:

| Role | `defaults/` | `tasks/` | `handlers/` | `templates/` | Why |
|---|---|---|---|---|---|
| `k8s_node_prep` | yes | yes | no | no | Tunes the running system directly (sysctls, packages); nothing to restart via a handler |
| `containerd` | yes | yes | yes | no | Manages a systemd service; config changes `notify:` a `Restart containerd` handler |
| `kubeadm_init` | yes | yes | no | yes | Renders a config file from a template before running a command against it |

Add `handlers/` only when a task actually has a `notify:` that needs it. Add `templates/` only when a role
renders a `.j2` file. An empty `handlers/main.yml` with no handlers in it is a sign the role was scaffolded
from a copy-paste and never trimmed.

## `defaults/main.yml` Contents

Everything a role exposes for a caller to override, and nothing else. See `CONFIGURATION.md` for the one
exception: version pins never live here even though they're technically role-tunable. They live in
`group_vars/all/versions.yml`.

## `tasks/main.yml` Task Naming

A task's `name:` states the effect, not the mechanism. It also says which hosts it matters for, where that
isn't obvious from the play. Write `Allow Calico IP-in-IP overlay traffic (all nodes)` or `Generate a fresh
join command on the control node`, not `Run firewalld module` or `Task 3`. A reader scanning
`ansible-playbook --list-tasks` output should understand what the playbook does without opening a single file.

## `site.yml` Play Structure

One play per logical stage, tagged so a stage can run alone:

```yaml
- name: Build Kubernetes-ready Rocky 10 nodes
  hosts: k8s
  tags: [prep]
  roles: [k8s_node_prep, containerd, kfirewall]

- name: Initialize the control plane and CNI
  hosts: control
  tags: [bootstrap]
  roles: [kubeadm_init, cni_calico]
```

Play `hosts:` is as narrow as the roles inside it require. `kubeadm_init` and `cni_calico` only make sense on
the control node. That play therefore targets `hosts: control`, not the whole `k8s` group, even though a
broader target would "work" by skipping via `when:`. Scoping via `hosts:` is what makes
`ansible-playbook --list-hosts` an accurate answer to "what does this play touch". The alternative is reading
every task's `when:` to determine it.

Play order encodes the real dependency chain, since Ansible runs plays top to bottom. Init-and-CNI comes
before join, because a worker's join step delegates a token-generation task to the control node, so control
must already be initialized. Join comes before the final verify-and-fetch play.

## `ansible.cfg` and `requirements.yml`

`ansible.cfg`'s `inventory` points at the file the infrastructure layer generates (e.g. Terraform's rendered
`inventory.yml`), never a hand-maintained inventory living alongside it, which drifts from the real
infrastructure the moment either one changes without the other. `requirements.yml` lists every collection a
role actually calls a module from (`ansible.posix.firewalld` → `ansible.posix` listed), not a speculative
"might need later" list.
