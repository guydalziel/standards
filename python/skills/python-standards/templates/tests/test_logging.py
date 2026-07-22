"""Unit tests for the vendored CLI logging configuration."""

import logging as stdlib_logging
import unittest
from unittest.mock import MagicMock, patch

from example_package import logging as cli_logging


class ConfigureLoggingTests(unittest.TestCase):
    """Validate loguru sink setup and stdlib log interception."""

    def setUp(self) -> None:
        package_logger = stdlib_logging.getLogger("example_package")
        self.addCleanup(package_logger.handlers.clear)

    def test_configure_logging_adds_four_sinks_for_default_level(self) -> None:
        loguru_logger_mock = MagicMock()

        with patch.object(cli_logging, "_get_loguru_logger", return_value=loguru_logger_mock):
            cli_logging.configure_logging()

        self.assertEqual(loguru_logger_mock.add.call_count, 4)
        loguru_logger_mock.remove.assert_called_once()

    def test_configure_logging_accepts_trace_level_without_raising(self) -> None:
        loguru_logger_mock = MagicMock()

        with patch.object(cli_logging, "_get_loguru_logger", return_value=loguru_logger_mock):
            cli_logging.configure_logging("TRACE")

        package_logger = stdlib_logging.getLogger("example_package")
        self.assertEqual(package_logger.level, stdlib_logging.DEBUG)

    def test_configure_logging_accepts_success_level_without_raising(self) -> None:
        loguru_logger_mock = MagicMock()

        with patch.object(cli_logging, "_get_loguru_logger", return_value=loguru_logger_mock):
            cli_logging.configure_logging("SUCCESS")

        package_logger = stdlib_logging.getLogger("example_package")
        self.assertEqual(package_logger.level, stdlib_logging.INFO)

    def test_configure_logging_installs_intercept_handler_for_package(self) -> None:
        loguru_logger_mock = MagicMock()

        with patch.object(cli_logging, "_get_loguru_logger", return_value=loguru_logger_mock):
            cli_logging.configure_logging()

        package_logger = stdlib_logging.getLogger("example_package")
        self.assertEqual(len(package_logger.handlers), 1)
        self.assertIsInstance(package_logger.handlers[0], cli_logging._InterceptHandler)
        self.assertFalse(package_logger.propagate)

    def test_configure_logging_raises_configuration_error_when_loguru_unavailable(self) -> None:
        with patch.object(
            cli_logging,
            "_get_loguru_logger",
            side_effect=cli_logging.LoggingConfigurationError("loguru is required for CLI logging."),
        ):
            with self.assertRaises(cli_logging.LoggingConfigurationError):
                cli_logging.configure_logging()


class InterceptHandlerTests(unittest.TestCase):
    """Validate the stdlib-to-loguru bridge handler."""

    def test_emit_forwards_stdlib_record_to_loguru(self) -> None:
        loguru_logger_mock = MagicMock()
        loguru_logger_mock.level.return_value.name = "WARNING"

        with patch.object(cli_logging, "_get_loguru_logger", return_value=loguru_logger_mock):
            handler = cli_logging._InterceptHandler()
            record = stdlib_logging.LogRecord(
                name="example_package",
                level=stdlib_logging.WARNING,
                pathname=__file__,
                lineno=1,
                msg="a warning",
                args=(),
                exc_info=None,
            )
            handler.emit(record)

        loguru_logger_mock.opt.assert_called_once()
        loguru_logger_mock.opt.return_value.log.assert_called_once_with("WARNING", "a warning")
