"""Verifies the python-standards scaffold template stays a valid, working project."""

import shutil
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent
TEMPLATES_DIR = REPO_ROOT / "skills" / "python-standards" / "templates"


def _rename_scaffold_placeholders(project_dir: Path) -> None:
    """Rename the example_package/example-package placeholders in the copied template's Python code.

    Scoped to what this test actually needs: the package directory and the .py files that import it.
    Doc/config files (pyproject.toml, README.md, BUILD.md, .gitlab-ci.yml) keep their placeholder text here,
    since unittest discovery never reads them — SKILL.md's scaffold instructions cover substituting those
    for a real new project.
    """
    (project_dir / "example_package").rename(project_dir / "scaffold_test_pkg")

    python_files = [
        *(project_dir / "scaffold_test_pkg").rglob("*.py"),
        *(project_dir / "tests").rglob("*.py"),
    ]
    for python_file in python_files:
        python_file.write_text(python_file.read_text(encoding="utf-8").replace("example_package", "scaffold_test_pkg"), encoding="utf-8")


class ScaffoldTemplateTests(unittest.TestCase):
    """Validate that the scaffold template produces a working project."""

    def test_scaffolded_project_passes_its_own_baseline_tests(self) -> None:
        with tempfile.TemporaryDirectory() as tmp_dir:
            project_dir = Path(tmp_dir) / "scaffold-test-project"
            shutil.copytree(TEMPLATES_DIR, project_dir)
            _rename_scaffold_placeholders(project_dir)

            result = subprocess.run(
                [sys.executable, "-m", "unittest", "discover", "-s", "tests", "-v"],
                cwd=project_dir,
                capture_output=True,
                text=True,
            )

            self.assertEqual(result.returncode, 0, result.stderr)
