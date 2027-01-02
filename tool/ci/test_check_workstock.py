"""Unit tests for the read-only three-lane workstock validator."""

from __future__ import annotations

import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

from check_workstock import inspect_workstock, main


def _lanes(root: Path, engine: str, world: str, content: str) -> None:
    directory = root / "docs" / "implementation" / "tasks"
    directory.mkdir(parents=True, exist_ok=True)
    for name, source in (("ENGINE", engine), ("WORLD", world), ("CONTENT", content)):
        (directory / f"{name}.md").write_text(source, encoding="utf-8")


class CheckWorkstockTest(unittest.TestCase):
    def test_valid_lanes_are_counted_without_minimum_open_requirement(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            _lanes(
                root,
                "# Lane ENGINE\n## `DEV-1` · `P1` · `OPEN` — One\n"
                "## `DEV-2` · `P2` · `IN_PROGRESS` — Two\n",
                "# Lane WORLD\n## `WORLD-1` · `P0` · `READY_FOR_QM` — Three\n",
                "# Lane CONTENT\n## `CONTENT-1` · `P1` · `BLOCKED` — Four\n",
            )
            report = inspect_workstock(root)
        self.assertEqual(report["status"], "passed")
        self.assertEqual(report["lanes"]["ENGINE"]["OPEN"], 1)
        self.assertEqual(report["lanes"]["ENGINE"]["IN_PROGRESS"], 1)
        self.assertEqual(report["lanes"]["WORLD"]["READY_FOR_QM"], 1)
        self.assertEqual(report["totalOpen"], 1)

    def test_duplicate_task_id_across_lanes_is_rejected(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            duplicate = "## `DUP-1` · `P1` · `OPEN` — Duplicate\n"
            _lanes(root, duplicate, duplicate, "# Lane CONTENT\n")
            report = inspect_workstock(root)
        self.assertTrue(any("duplicate task ID" in error for error in report["errors"]))

    def test_unknown_status_is_rejected(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            _lanes(root, "## `DEV-1` · `P1` · `WAITING` — Unknown\n", "", "")
            report = inspect_workstock(root)
        self.assertTrue(any("unknown status 'WAITING'" in error for error in report["errors"]))

    def test_malformed_task_heading_is_rejected(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            _lanes(root, "## DEV-1 — Missing structured header\n", "", "")
            report = inspect_workstock(root)
        self.assertTrue(any("malformed task heading" in error for error in report["errors"]))

    def test_min_open_threshold_is_opt_in(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            _lanes(root, "", "", "")
            self.assertEqual(inspect_workstock(root)["status"], "passed")
            report = inspect_workstock(root, min_open=1)
        self.assertTrue(any("below required minimum 1" in error for error in report["errors"]))

    def test_missing_lane_file_is_rejected(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            _lanes(root, "", "", "")
            (root / "docs/implementation/tasks/WORLD.md").unlink()
            report = inspect_workstock(root)
        self.assertTrue(any("WORLD.md: required lane file is missing" in error for error in report["errors"]))

    def test_cli_min_open_returns_nonzero_when_threshold_is_not_met(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            _lanes(root, "", "", "")
            with patch("sys.stdout") as stdout:
                result = main(["--root", str(root), "--min-open", "6"])
                output = "".join(call.args[0] for call in stdout.write.call_args_list)
        self.assertEqual(result, 1)
        self.assertIn("ENGINE: OPEN=0", output)
        self.assertIn("OPEN task count 0 is below required minimum 6", output)

    def test_cli_without_minimum_accepts_zero_open_tasks(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            _lanes(root, "", "", "")
            self.assertEqual(main(["--root", str(root)]), 0)

    def test_optional_d3d_lane_is_validated_and_checks_duplicates(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            _lanes(root, "## `D3D-RIG-01` · `P0` · `OPEN` — Dup\n", "", "")
            d3d_path = root / "docs" / "implementation" / "tasks" / "3D_DESIGNER.md"
            d3d_path.write_text(
                "# Lane 3D\n## `D3D-RIG-01` · `P0` · `OPEN` — Dup\n"
                "## `D3D-FACE-01` · `P0` · `REWORK` — Face\n",
                encoding="utf-8",
            )
            report = inspect_workstock(root)
        self.assertEqual(report["optionalLanes"]["D3D"]["OPEN"], 1)
        self.assertEqual(report["optionalLanes"]["D3D"]["REWORK"], 1)
        self.assertTrue(any("duplicate task ID 'D3D-RIG-01'" in e for e in report["errors"]))


if __name__ == "__main__":
    unittest.main()
