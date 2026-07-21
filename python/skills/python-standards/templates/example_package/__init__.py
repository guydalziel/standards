"""One-sentence description of the package."""

from importlib.metadata import PackageNotFoundError
from importlib.metadata import version as package_version

from .errors import DependencyError, ExamplePackageError


def _resolve_package_version() -> str:
    """Return the installed or generated package version."""

    try:
        from ._version import version
    except ImportError:
        try:
            return package_version("example-package")
        except PackageNotFoundError:
            return "0+unknown"

    return version


__version__ = _resolve_package_version()

__all__ = [
    "DependencyError",
    "ExamplePackageError",
    "__version__",
]
