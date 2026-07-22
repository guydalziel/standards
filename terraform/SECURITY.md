# Terraform Security and State

## Remote State

- Use a remote state backend with locking (S3 + DynamoDB, or equivalent) and encryption enabled — local state
  is a single point of loss and gives no protection against concurrent applies corrupting it.
- Restrict who can read or write state to the roles that genuinely need it. State routinely contains resource
  attributes — including some that are sensitive even when the corresponding Terraform variable was marked
  `sensitive = true` — so read access to state is equivalent to read access to those values.
- Keep `.tfstate` and any local state backup files out of git — add them to `.gitignore` even in a repo that
  always uses a remote backend, as a safety net against a misconfigured or accidentally-omitted backend block.

## Secrets

- Never hardcode a credential, token, or password in a `.tf` file or a tracked `.tfvars` — reference Secrets
  Manager, Vault, or an environment variable instead. See [`../python/SECURITY.md`](../python/SECURITY.md) for
  the same rule applied to application code.
- Mark any variable or output that holds a secret as `sensitive = true`. This doesn't encrypt anything, but it
  keeps the value out of CLI output and plan summaries, which is where accidental disclosure usually happens.
- Don't write a sensitive output to a local file or the console as a debugging shortcut — pull it from state
  or the backing secret store instead.
