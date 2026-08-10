# Testing

## Framework and Discovery

- Write tests as `unittest.TestCase` classes under `tests/`.
- Every project's test suite must run two ways without any code changes:
  - `python -m unittest discover -s tests -v` (the `hatch run test` script)
  - `pytest` (what `hatch test` runs internally)
- Don't use `pytest`-only features (bare `assert`, fixtures, `parametrize`) that would break the `unittest`
  discovery path. This is why every test file here is a plain `unittest.TestCase` subclass, and why
  parametrized cases use `self.subTest(...)` instead of `@pytest.mark.parametrize`.

## Required Baseline Tests

Every package ships:

- `tests/test_package.py`: asserts the package exposes a non-empty string `__version__` at import time.
- `tests/test_python310_compatibility.py`: AST-parses every tracked `.py` file with
  `feature_version=(3, 10)`. A newer-syntax accident then fails CI immediately, rather than surfacing when
  someone runs the code on an older interpreter.

## Structure

- One test module per source module: `tests/test_db_extract.py` tests `extract_call_events/db_extract.py`,
  `tests/test_validation.py` tests `aws_route53_manager/validation.py`.
- Name test methods for the scenario and expected outcome:
  `test_extract_call_events_stops_when_output_dir_exists`, `test_configure_logging_raises_configuration_error_when_loguru_unavailable`.

## Mocking

- Mock at the external boundary (the `boto3` client, the `psycopg` connection, the top-level
  `_get_loguru_logger` function), not the function under test itself.
- A test may patch a module attribute that another module imported by reference. `cli.py` doing
  `from .logging import configure_logging` is the usual case. Patch it where it's *used*
  (`cli.configure_logging`), not only where it's defined. The exception is a test specifically exercising
  `logging.py`'s own behaviour.
- Prefer a small fake class over a `MagicMock` when a collaborator's behaviour needs to be genuinely stateful
  across a test (see `FakeDatabase` in `test_db_extract.py`).

## Coverage Expectations

- Every raised exception path in `errors.py` needs at least one test that triggers it. The test asserts on the
  exception's attributes: message, exit code, and level where applicable.
- Every CLI flag needs a `test_parse_arguments_*` case verifying its default and its override behaviour.
- `logging.py` needs its own dedicated `test_logging.py` in every project, not just a spot-check through
  `cli.py`'s tests.

`logging.py` is vendored independently per project rather than published as a shared, centrally-tested
package. That shared-package approach added more CI and packaging overhead than it saved. The trade-off is
that no single tested source protects every copy from drifting apart.

A missing `test_logging.py` is exactly how a real behavioural difference between two copies went unnoticed.
One copy passed loguru's `TRACE`/`SUCCESS` level names straight to stdlib `logging.setLevel`, which
recognizes neither and raises `ValueError`. A test asserting `configure_logging("TRACE", ...)` doesn't raise
would have caught it immediately. When changing `logging.py` in one project, check whether the same fix
belongs in the others' copies too.
