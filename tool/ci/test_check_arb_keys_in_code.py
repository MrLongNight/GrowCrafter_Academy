"""Unit tests for the Dart localization reference checker."""

from __future__ import annotations

import json
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

from check_arb_keys_in_code import inspect_localizations, main


def _project(root: Path, dart: str, arb: dict[str, object]) -> None:
    source = root / "lib/ui/example.dart"
    source.parent.mkdir(parents=True)
    source.write_text(dart, encoding="utf-8")
    localization = root / "lib/l10n/app_de.arb"
    localization.parent.mkdir(parents=True)
    localization.write_text(json.dumps(arb, ensure_ascii=False), encoding="utf-8")


class CheckArbKeysInCodeTest(unittest.TestCase):
    def test_matching_references_pass_and_metadata_is_ignored(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            _project(
                root,
                "final title = l10n.home_title; final count = l10n.item_count(3);",
                {
                    "@@locale": "de",
                    "home_title": "Start",
                    "item_count": "{count} Einträge",
                    "@item_count": {"description": "Count label"},
                },
            )
            report = inspect_localizations(root)
        self.assertEqual(report["status"], "passed")
        self.assertEqual(report["referencedKeyCount"], 2)

    def test_missing_and_unused_keys_are_reported_separately(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            _project(root, "Text(l10n.missing_title);", {"unused_title": "Unused"})
            report = inspect_localizations(root)
        self.assertEqual(report["missingKeys"], ["missing_title"])
        self.assertEqual(report["unusedKeys"], ["unused_title"])

    def test_comments_and_string_literals_are_not_references(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            _project(
                root,
                "// l10n.line_comment\n/* l10n.block_comment */\n"
                "final text = 'l10n.string_literal'; Text(l10n.actual_key);",
                {"actual_key": "Actual"},
            )
            report = inspect_localizations(root)
        self.assertEqual(report["status"], "passed")

    def test_nested_block_comments_are_ignored(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            _project(
                root,
                "/* outer /* l10n.hidden */ end */ Text(l10n.visible);",
                {"visible": "Visible"},
            )
            report = inspect_localizations(root)
        self.assertEqual(report["status"], "passed")

    def test_raw_and_multiline_string_literals_are_not_references(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            _project(
                root,
                "final raw = r'l10n.raw_literal';\\n"
                "final multiline = \"\"\"\\n"
                "  l10n.multiline_literal\\n"
                "  \"\"\";\\n"
                "Text(l10n.actual_key);",
                {"actual_key": "Actual"},
            )
            report = inspect_localizations(root)
        self.assertEqual(report["status"], "passed")
        self.assertEqual(report["referencedKeyCount"], 1)

    def test_invalid_arb_json_is_reported(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            source = root / "lib/main.dart"
            source.parent.mkdir()
            source.write_text("Text(l10n.title);", encoding="utf-8")
            arb = root / "lib/l10n/app_de.arb"
            arb.parent.mkdir()
            arb.write_text("{invalid", encoding="utf-8")
            report = inspect_localizations(root)
        self.assertTrue(any("valid ARB JSON" in item for item in report["errors"]))

    def test_cli_json_report_and_exit_code(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            _project(root, "Text(l10n.missing);", {"unused": "Unused"})
            with patch("sys.stdout") as stdout:
                result = main(["--root", str(root), "--json"])
                output = "".join(call.args[0] for call in stdout.write.call_args_list)
        report = json.loads(output)
        self.assertEqual(result, 1)
        self.assertEqual(report["missingKeys"], ["missing"])
        self.assertEqual(report["unusedKeys"], ["unused"])

    def test_missing_lib_directory_is_an_input_error(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            with patch("sys.stdout") as stdout:
                result = main(["--root", temporary, "--json"])
                output = "".join(call.args[0] for call in stdout.write.call_args_list)
        report = json.loads(output)
        self.assertEqual(result, 2)
        self.assertTrue(any("lib: source directory is missing" in e for e in report["errors"]))


if __name__ == "__main__":
    unittest.main()
