# Coding Standards

These standards are derived from two house Python CLI projects (`db-extract-events`,
`aws-route53-manager`) and apply to any small Python CLI/tooling project of the same shape. Every rule below
cites the concrete convention it comes from; this is not generic Python advice.

## Python Version Baseline

- Target Python 3.10 or newer. Use native `X | None` union syntax, not `Optional[X]`.
- Do not add `from __future__ import annotations`. The 3.10 floor already supports the syntax used here
  without it.
- Use `match`/`case` for structural validation of external payloads (see `HostedZone.from_api_payload` in
  `aws-route53-manager`'s `models.py`), not chains of `isinstance`/`in` checks.
- Every repository ships `tests/test_python310_compatibility.py`, which AST-parses the whole codebase with
  `feature_version=(3, 10)` to catch any accidental use of newer-only syntax.

## Naming

- Function names are verb-first and describe behaviour: `validate_ttl`, `find_best_hosted_zone`,
  `resolve_tenant_name`. Avoid noun-only names for functions that act (`ttl_validation` is a worse name than
  `validate_ttl`).
- Prefix module-private helpers with a single leading underscore: `_normalise_dns_name`, `_drain_queue`,
  `_configure_library_logging`.
- Do not abbreviate beyond established domain terms. `ttl`, `dns`, `id`, `url` are fine. Do not shorten
  `record_name` to `rn` or `tenant_id` to `tid`.
- Test method names describe the scenario and expected outcome:
  `test_extract_call_events_stops_when_output_dir_exists`, not `test_extract_2`.

## Documentation

- Every module has a one-line module docstring as its first statement, describing what the module is for
  (`"""Central loguru configuration for the extract-call-events CLI."""`), not restating the filename.
- Every public function and class gets a one-line docstring describing *behaviour*, not implementation:
  `"""Return the most specific hosted zone that can manage record_name."""`, not
  `"""Loops through hosted zones and checks each one."""`.
- Do not add multi-paragraph docstrings or inline comments explaining *what* code does. Well-named
  identifiers already do that. Reserve comments for a genuinely non-obvious *why*: a hidden constraint, a
  workaround for a specific bug, or behaviour that would surprise a reader. The comment above
  `_STDLIB_LEVEL_EQUIVALENTS` in `py-cli-common`'s `logging.py` is the house example. It explains that stdlib
  logging has no `TRACE` or `SUCCESS` level.

## Type Hints

- Every function and method signature is fully type-hinted, including private helpers and test fixtures.
- Use `collections.abc` types (`Mapping`, `Callable`) for parameters, concrete types (`dict`, `list`) for
  return values, matching `aws-route53-manager`'s `manager.py`.

## Data Classes

- Model value objects as `@dataclass(frozen=True, slots=True)`; see `HostedZone`, `RecordChangeRequest`,
  `RecordChangeResult` in `aws-route53-manager`'s `models.py`.
- Only use a mutable, non-frozen dataclass (or a plain class) when the object's identity is genuinely mutated
  after construction. Prefer constructing a new frozen instance over mutating an existing one.
- Validate and normalize fields in `__post_init__`, writing through `object.__setattr__` since the dataclass is
  frozen (see `RecordChangeRequest.__post_init__`).

## Error Handling

- Every package has a central `errors.py` with one base exception (`FooError(Exception)`) and specific
  subclasses per failure mode (`DependencyError`, `InvalidAwsResponseError`, `RecordValidationError`, ...).
- Never raise a bare `ValueError` or `Exception` for a domain failure: always a named subclass of the
  package's base exception. (`db-extract-events`'s original `secrets_manager.py` did this before being
  corrected to raise `SecretRetrievalError`; it's the one anti-pattern that motivated writing this document
  down.)
- Always chain wrapped exceptions with `raise NewError(...) from original_exc`, never swallow the original
  traceback.
- A validation-flavoured exception may multiply-inherit both the package base exception and the relevant stdlib
  exception when there's an established convention of catching that stdlib type. See
  `RecordValidationError(Route53ManagerError, ValueError)` in `aws-route53-manager`'s `errors.py`. Use this
  sparingly; it is not a substitute for a real domain exception hierarchy.

## Optional Dependencies

- Import optional third-party runtime dependencies (`boto3`, `loguru`) lazily, inside the function or method
  that needs them. Guard the import with `except ModuleNotFoundError`, raising the package's `DependencyError`
  with a clear message. See `Route53Manager._build_default_client` and `aws-route53-manager`'s own
  `logging.py`'s `_get_loguru_logger`.
- This keeps `import package_name` itself always safe, even in an environment missing some of the declared
  dependencies. This is useful for introspection, version checks, and fast test collection.
- A module may also guard a module-level third-party import with a `try`/`except ModuleNotFoundError` that
  defines fallback exception classes. The module can then still be imported for its type names without the
  dependency installed. See the `BotoCoreError`/`ClientError` fallback at the top of `manager.py`.

## Linting and Formatting

- `ruff` is the sole lint/format gate: `select = ["B", "E", "F", "I", "UP"]`, `line-length = 140`,
  `target-version = "py310"`.
- CI runs both the test suite and `ruff check .` as required gates (see this repo's own
  `.gitlab-ci.yml`).
- Never disable a lint or type check inline without a comment explaining the specific reason.
