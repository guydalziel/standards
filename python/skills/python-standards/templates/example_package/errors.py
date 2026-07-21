"""Shared exception types for the example package."""


class ExamplePackageError(Exception):
    """Base exception for example package failures."""


class DependencyError(ExamplePackageError):
    """Raised when an optional runtime dependency is unavailable."""
