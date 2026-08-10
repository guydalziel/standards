# ansible

House conventions for Ansible playbooks and roles, derived from `kubeadm-aws-spot`'s node-prep and cluster
bootstrap automation. Two real bugs found in review shaped it: an idempotency check that was always true, and
a firewalld rule that allowed the wrong protocol number.

- [`CONFIGURATION.md`](CONFIGURATION.md): every version pin lives in one file, not scattered across role
  defaults. Answers "why is `containerd_version` set to `latest`, and why can't I find Calico's version next
  to Kubernetes's".
- [`LAYOUT.md`](LAYOUT.md): role directory structure, task naming, play/`site.yml` structure.
- [`CORRECTNESS.md`](CORRECTNESS.md): idempotency, verifying module arguments against real runtime (not just
  lint), `changed_when`/`failed_when` discipline, `become`/`delegate_to` interaction.
- [`skills/ansible-standards/`](skills/ansible-standards/): a Claude Code skill that applies all three when
  writing or reviewing Ansible code.

See the [repo root README](../README.md) for how this fits alongside the other standards domains.
