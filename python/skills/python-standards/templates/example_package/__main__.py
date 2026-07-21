"""Module entry point for ``python -m example_package``."""

from .cli import main

if __name__ == "__main__":
    raise SystemExit(main())
