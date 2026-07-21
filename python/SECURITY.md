# Security

## Credentials

- Get AWS credentials only from boto3's standard credential chain (`AWS_PROFILE`, environment variables, IAM
  roles, shared config files) or from AWS Secrets Manager. Never hard-code a credential, and never log one —
  `db-extract-events`'s `secrets_manager.py` retrieves and validates a DB credential but never logs the parsed
  `DbSecret` object itself.
- Never commit a token, API key, or password to any tracked file. When a project depends on a private package
  registry (see `py-cli-common`'s `BUILD.md`), the auth token is supplied via an environment variable or CI/CD
  variable, never written into `pyproject.toml`, `.gitlab-ci.yml`, or any other committed file.

## Validating External Input

- Validate every external payload — AWS API responses, Secrets Manager payloads, database rows — against a
  schema before trusting any field. Use `pydantic.BaseModel` for structured secrets (`DbSecret` in
  `secrets_manager.py`) or `match`/`case` shape checks for AWS API responses
  (`HostedZone.from_api_payload`, `RecordChangeResult.from_api_response`).
- Treat an unexpected response shape as an error (`InvalidAwsResponseError`), not as a value to coerce or
  ignore.
- Validate and normalise all CLI-supplied values before they reach an AWS or database call — DNS names, record
  values, and TTLs are all validated in `aws-route53-manager`'s `validation.py` before `Route53Manager` ever
  sees them.

## Database Access

- Use parameter binding for every query value; never build SQL through string interpolation or f-strings. Use
  server-side identifier quoting for table/column names that come from CLI arguments (`db_client.py`).
- Open database sessions read-only with autocommit and a UTC time zone unless a project genuinely needs write
  access.
- Validate all call IDs (or other query keys sourced from a file) as well-formed before they're used in a
  query — `db-extract-events` validates every ID as a UUID in `identifiers.py` before batching it into a query.

## Resource Bounds

- Bound any worker queue or thread pool that writes untrusted-volume input to disk. `db-extract-events`'s
  background JSON writer uses a bounded `Queue(maxsize=5)` so a large input file can't unboundedly grow memory
  ahead of the database.
- Sanitise any identifier taken from external data (a tenant ID, a call ID) before using it as a filesystem
  path segment (`safe_stem` in `io_utils.py`).

## Dependency Hygiene

- Pin dependency minimums with `>=`, never an unpinned latest and never an exact `==` pin without a specific
  reason. Keep `dev` extras (`pytest`, `ruff`) isolated from runtime `dependencies`.
- Review any new third-party dependency for whether it needs to be a hard runtime dependency or can be
  imported lazily behind a `DependencyError` (see CODING_STANDARDS.md's "Optional Dependencies" section).

## CI and Local Checks

- Never skip a pre-commit or CI hook (`--no-verify`) to get a change through faster.
- Never disable a lint or type check inline without a comment explaining the specific, narrow reason — a
  blanket `# noqa` with no explanation hides real problems from the next reader.
