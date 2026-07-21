"""Unit tests for package-level exports."""

import unittest

import example_package


class PackageTests(unittest.TestCase):
    """Validate package metadata exposed at import time."""

    def test_package_exposes_string_version(self) -> None:
        self.assertIsInstance(example_package.__version__, str)
        self.assertTrue(example_package.__version__)
