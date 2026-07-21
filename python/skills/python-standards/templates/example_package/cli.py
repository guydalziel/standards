"""Command-line interface for example-package."""

import argparse
import sys

from py_cli_common.logging import (
    DEFAULT_LOG_LEVEL,
    SUPPORTED_LOG_LEVELS,
    LoggingConfigurationError,
    configure_logging,
    logger,
)

from .errors import ExamplePackageError

PACKAGE_NAME = "example_package"
PROGRAM_NAME = "example-package"


def build_parser() -> argparse.ArgumentParser:
    """Create the command-line parser."""
    parser = argparse.ArgumentParser(
        prog=PROGRAM_NAME,
        description="One-sentence description of what this CLI does.",
    )
    parser.add_argument(
        "--log-level",
        type=str.upper,
        choices=SUPPORTED_LOG_LEVELS,
        default=DEFAULT_LOG_LEVEL,
        help=f"Console log verbosity, default: {DEFAULT_LOG_LEVEL}.",
    )
    parser.add_argument(
        "--log-timestamps",
        action="store_true",
        help="Include timestamps in console log output.",
    )
    return parser


def parse_arguments(args: list[str] | None = None) -> argparse.Namespace:
    """Parse CLI arguments."""
    return build_parser().parse_args(args)


def run(args: argparse.Namespace) -> int:
    """Run the program's workflow and return an exit code. Replace this with real work."""
    logger.info("example-package ran with no work configured yet")
    return 0


def main(argv: list[str] | None = None) -> int:
    """Parse arguments, run the program, and return an exit code."""
    args = parse_arguments(argv)

    try:
        configure_logging(
            args.log_level,
            package_name=PACKAGE_NAME,
            include_timestamps=args.log_timestamps,
        )
    except LoggingConfigurationError as exc:
        sys.stderr.write(f"Error: {exc}\n")
        return 1

    try:
        return run(args)
    except ExamplePackageError as exc:
        logger.error("{}", exc)
        return 1
