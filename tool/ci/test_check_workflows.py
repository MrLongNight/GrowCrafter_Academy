"""Unit tests for GitHub Actions workflow sanity checks."""

from __future__ import annotations

import json
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

from check_workflows import inspect_workflows, main


def _workflow(root: Path, name: str, source: str) -> None:
    directory = root / ".github" / "workflows"
    directory.mkdir(parents=True, exist_ok=True)
    (directory / name).write_text(source, encoding="utf-8")


class CheckWorkflowsTest(unittest.TestCase):
    def test_valid_workflow_passes_with_explicit_permissions_and_timeout(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            _workflow(
                root,
                "valid.yml",
                "name: CI\non: push\npermissions:\n  contents: read\njobs:\n"
                "  test:\n    runs-on: ubuntu-latest\n    timeout-minutes: 10\n"
                "    steps: []\n",
            )
            report = inspect_workflows(root)
        self.assertEqual(report["status"], "passed")
        self.assertEqual(report["filesScanned"], 1)

    def test_invalid_yaml_is_reported(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            _workflow(root, "broken.yml", "name: [unterminated\n")
            report = inspect_workflows(root)
        self.assertTrue(any(v["rule"] == "invalid_yaml" for v in report["violations"]))

    def test_job_scoped_permissions_are_accepted(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            _workflow(
                root,
                "job-permissions.yml",
                "name: CI\njobs:\n  build:\n    permissions:\n"
                "      contents: read\n    runs-on: ubuntu-latest\n"
                "    timeout-minutes: 5\n    steps: []\n",
            )
            report = inspect_workflows(root)
        self.assertEqual(report["status"], "passed")

    def test_each_job_needs_permissions_when_workflow_scope_is_absent(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            _workflow(
                root,
                "partial-job-permissions.yml",
                "name: CI\njobs:\n  build:\n    permissions: read-all\n"
                "    runs-on: ubuntu-latest\n    timeout-minutes: 5\n"
                "    steps: []\n  test:\n    runs-on: ubuntu-latest\n"
                "    timeout-minutes: 5\n    steps: []\n",
            )
            report = inspect_workflows(root)
        self.assertIn(
            "permissions_missing",
            {item["rule"] for item in report["violations"]},
        )

    def test_missing_permissions_and_job_timeout_are_reported(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            _workflow(root, "incomplete.yml", "name: CI\njobs:\n  build:\n    runs-on: ubuntu-latest\n")
            report = inspect_workflows(root)
        rules = {item["rule"] for item in report["violations"]}
        self.assertIn("permissions_missing", rules)
        self.assertIn("timeout_missing", rules)

    def test_reusable_workflow_call_job_does_not_need_timeout(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            _workflow(
                root,
                "caller.yml",
                "name: CI\npermissions:\n  contents: read\njobs:\n  call:\n"
                "    uses: ./.github/workflows/called.yml\n",
            )
            report = inspect_workflows(root)
        self.assertEqual(report["status"], "passed")

    def test_literal_secret_is_rejected_but_github_secret_expression_is_allowed(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            _workflow(
                root,
                "secrets.yml",
                "name: CI\npermissions:\n  contents: read\njobs:\n  test:\n"
                "    runs-on: ubuntu-latest\n    timeout-minutes: 5\n    env:\n"
                "      API_TOKEN: literal-token-value\n"
                "      SAFE_TOKEN: \"${{ secrets.SAFE_TOKEN }}\"\n",
            )
            report = inspect_workflows(root)
        hardcoded = [v for v in report["violations"] if v["rule"] == "hardcoded_secret"]
        self.assertEqual(len(hardcoded), 1)
        self.assertIn("API_TOKEN", hardcoded[0]["detail"])

    def test_credential_shaped_token_is_rejected(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            _workflow(
                root,
                "token.yml",
                "name: CI\npermissions: read-all\njobs:\n  test:\n"
                "    runs-on: ubuntu-latest\n    timeout-minutes: 5\n"
                "    steps:\n      - run: echo ghp_ABCDEFGHIJKLMNOPQRSTUVWXYZ1234567890\n",
            )
            report = inspect_workflows(root)
        self.assertTrue(any(v["rule"] == "secret_token_pattern" for v in report["violations"]))

    def test_cli_json_report_returns_nonzero_on_violation(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            _workflow(root, "incomplete.yml", "name: CI\njobs: {}\n")
            with patch("sys.stdout") as stdout:
                result = main(["--root", str(root), "--json"])
                output = "".join(call.args[0] for call in stdout.write.call_args_list)
        report = json.loads(output)
        self.assertEqual(result, 1)
        self.assertEqual(report["status"], "failed")

    def test_missing_workflow_directory_is_an_input_error(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            with patch("sys.stdout") as stdout:
                result = main(["--root", temporary, "--json"])
                output = "".join(call.args[0] for call in stdout.write.call_args_list)
        report = json.loads(output)
        self.assertEqual(result, 2)
        self.assertEqual(report["violations"][0]["rule"], "missing_directory")


if __name__ == "__main__":
    unittest.main()
