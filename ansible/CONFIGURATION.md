# Configuration

Every version pin lives in exactly one file: `group_vars/all/versions.yml`. Nowhere else: not a role's
`defaults/main.yml`, not a play's `vars:` block.

## The Problem

`kubeadm-aws-spot`'s `ansible/site.yml` centralizes its Kubernetes version correctly:

```yaml
# ansible/site.yml
vars:
  k8s_node_prep_k8s_version: "1.36"
```

But `roles/cni_calico/defaults/main.yml` doesn't follow the same rule: the version is baked directly into a
URL, inside the role that happens to consume it:

```yaml
# roles/cni_calico/defaults/main.yml
cni_calico_manifest_url: "https://raw.githubusercontent.com/projectcalico/calico/v3.29.1/manifests/calico.yaml"
```

Someone auditing "what versions does this playbook install" has to already know to open `cni_calico`'s
defaults to find Calico's version. It isn't next to the Kubernetes version, or anywhere a maintainer would
naturally look first. Multiply this by every role that pins something, and a version bump means grepping the
whole role tree instead of editing one file.

`roles/containerd/defaults/main.yml` has a second, related problem: its "pin" isn't pinned at all.

```yaml
containerd_version: latest
```

`latest` means two runs of the same playbook, a week apart, can install different containerd versions. A
version that isn't a concrete value isn't managing anything.

## The Rule

1. Every concrete version (a package version, a container image tag, a manifest URL's release tag) is a key
   in `group_vars/all/versions.yml`. Never a literal inside a role's `defaults/main.yml` or a play's `vars:`.
2. A role's own `defaults/main.yml` may still define role-specific *structure* around a version. A templated
   URL or a derived path qualifies. The version string itself doesn't.
3. No unpinned `latest`. Where a role genuinely needs "whatever the OS repo currently has", that's a
   deliberate choice. Write the variable's comment saying so, rather than letting it read like an oversight.
   `k8s_node_prep_k8s_version` is the house case: it's a `pkgs.k8s.io` repo path component, tracking a minor
   line rather than a single release.
4. `group_vars/all/` is the target because it loads automatically for every host in every play. There's no
   `vars_files:` include to remember. There's no risk of a new role's tasks running before its version var
   is in scope. It also sits above role `defaults/` in Ansible's variable precedence. A role default is
   therefore overridden by the central file, without the role needing to know that file exists.

## Before / After

```yaml
# group_vars/all/versions.yml: every pin, one file
kubernetes_version: "1.36"        # tracks pkgs.k8s.io's v{{ }} stable line, not a single release; deliberate
cni_calico_version: "v3.29.1"
containerd_version: "2.2.1"       # was "latest"; pinned now
```

```yaml
# roles/cni_calico/defaults/main.yml: structure stays, the version string doesn't
cni_calico_manifest_url: "https://raw.githubusercontent.com/projectcalico/calico/{{ cni_calico_version }}/manifests/calico.yaml"
cni_calico_rollout_timeout: 300   # not a version, a role-local timeout tunable that stays here
```

```yaml
# ansible/site.yml: no longer needs its own vars: entry for this
- name: Build Kubernetes-ready Rocky 10 nodes
  hosts: k8s
  # k8s_node_prep_k8s_version now comes from group_vars/all/versions.yml automatically
```

Note what *doesn't* move: `cni_calico_rollout_timeout`, `kubeadm_init_api_wait_timeout`,
`kfirewall_node_port_range`. These are role-local operational tuning, not "which release are we on". Only
version and release identifiers belong in the central file. Moving every tunable there would defeat the
point, which is making versions specifically easy to find and bump together.

## Quick Reference

| Belongs in `group_vars/all/versions.yml` | Stays in the role's `defaults/main.yml` |
|---|---|
| A package/binary version (`containerd_version`) | A timeout (`cni_calico_rollout_timeout`) |
| A manifest/release tag (`cni_calico_version`) | A retry count (`kubeadm_join_retries`) |
| A Kubernetes minor version | A CIDR, port, or path (`kubeadm_init_pod_cidr`) |
| Anything you'd bump for a security patch | Anything you'd never change without changing the role's logic too |
