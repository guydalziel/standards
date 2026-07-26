# Terraform Security and State

## Remote State

- Configure a backend only in a root module, in `10-backend.tf`. A reusable module never declares one; the
  root module that calls it owns where state lives. See [`FILE_LAYOUT.md`](FILE_LAYOUT.md).
- Keep environment-specific backend values out of reusable modules entirely, and document the backend a root
  module expects in its README.
- Use an S3 backend with native locking enabled (`use_lockfile = true`) and server-side encryption. Terraform
  1.10 and the equivalent OpenTofu release added this using S3's own conditional-write support, which replaced
  the older pattern of a separate DynamoDB table for locking. A `dynamodb_table` argument in a backend block
  is now a sign the config predates that change and should be migrated. Local state, either way, is a single
  point of loss and gives no protection against concurrent applies corrupting it.
- Restrict who can read or write state to the roles that genuinely need it. State routinely contains resource
  attributes that are sensitive even when the corresponding Terraform variable was marked `sensitive = true`,
  so read access to state is equivalent to read access to those values.
- Keep `.tfstate`, any local state backup files, and `crash.log` out of git. Add them to `.gitignore` even in
  a repo that always uses a remote backend, as a safety net against a misconfigured or accidentally omitted
  backend block. A crash log carries the same variable values state does.

## Secrets

- Never hardcode a credential, token, or password in a `.tf` file or a tracked `.tfvars`. Reference Secrets
  Manager, Vault, or an environment variable instead. See [`../python/SECURITY.md`](../python/SECURITY.md) for
  the same rule applied to application code.
- Mark any variable or output that holds a secret as `sensitive = true`. This doesn't encrypt anything, but it
  keeps the value out of CLI output and plan summaries, which is where accidental disclosure usually happens.
- Don't write a sensitive output to a local file or the console as a debugging shortcut. Pull it from state or
  the backing secret store instead.
- Don't expose a credential, private key, or token as a module output at all. `sensitive = true` keeps it out
  of the CLI transcript, not out of the state file a consumer's whole team can read.
- Keep secrets out of examples, including example `.tfvars`. An example is the most-copied code in a module.

## Secure Defaults

- Default to the closed configuration. A module creates a private resource unless it exists specifically to
  create a public one, and a caller opts in to exposure rather than out of it.
- Avoid wildcard IAM actions and resources. Where one is genuinely required, say why in a comment next to it,
  since the next reviewer will otherwise treat it as an oversight and either remove it or copy it.
- Document security-relevant behaviour and limitations in the module README, per
  [`DOCUMENTATION.md`](DOCUMENTATION.md). A caller can't compensate for a boundary they don't know about.
