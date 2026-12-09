import tempfile
import unittest
from pathlib import Path

from check_coverage import evaluate_coverage


class CoverageGateTest(unittest.TestCase):
    def setUp(self):
        self.temporary_directory = tempfile.TemporaryDirectory()
        self.root = Path(self.temporary_directory.name)
        self.core = self.root / "lib" / "core"
        self.core.mkdir(parents=True)
        self.report = self.root / "lcov.info"

    def tearDown(self):
        self.temporary_directory.cleanup()

    def write_core_file(self, name, content="// fixture\n"):
        path = self.core / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(content, encoding="utf-8")
        return path

    def write_report(self, *sources):
        self.report.write_text("\n".join(sources), encoding="utf-8")

    def test_unimported_core_file_is_counted_as_zero_and_fails(self):
        self.write_core_file("covered.dart")
        self.write_core_file("untested.dart")
        self.write_report(
            "SF:lib/core/covered.dart",
            *(f"DA:{line},1" for line in range(1, 11)),
            "end_of_record",
        )

        passed, output = evaluate_coverage(self.core, self.report)

        self.assertFalse(passed)
        self.assertTrue(any("untested.dart: 0.0%" in line for line in output))
        self.assertTrue(any("Coverage gate failed:" in line for line in output))

    def test_all_files_meet_per_file_and_aggregate_thresholds(self):
        self.write_core_file("first.dart")
        self.write_core_file("nested/second.dart")
        self.write_report(
            "SF:lib/core/first.dart",
            *(f"DA:{line},1" for line in range(1, 11)),
            "end_of_record",
            "SF:lib/core/nested/second.dart",
            *(f"DA:{line},{1 if line <= 8 else 0}" for line in range(1, 11)),
            "end_of_record",
        )

        passed, output = evaluate_coverage(self.core, self.report)

        self.assertTrue(passed)
        self.assertIn("Core line coverage: 18/20 (90.0%)", output)
        self.assertIn("Coverage gate passed.", output)

    def test_marked_declaration_only_file_can_be_omitted_from_lcov(self):
        self.write_core_file(
            "declarations.dart",
            "// coverage: declaration-only\nconst int answer = 42;\n",
        )
        self.write_core_file("logic.dart")
        self.write_report(
            "SF:lib/core/logic.dart",
            *(f"DA:{line},1" for line in range(1, 11)),
            "end_of_record",
        )

        passed, output = evaluate_coverage(self.core, self.report)

        self.assertTrue(passed)
        self.assertIn(
            "lib/core/declarations.dart: N/A (marked declaration-only; omitted by Dart coverage)",
            output,
        )

    def test_unmarked_file_with_empty_lcov_entry_fails(self):
        self.write_core_file("empty.dart")
        self.write_core_file("logic.dart")
        self.write_report(
            "SF:lib/core/empty.dart",
            "end_of_record",
            "SF:lib/core/logic.dart",
            *(f"DA:{line},1" for line in range(1, 11)),
            "end_of_record",
        )

        passed, output = evaluate_coverage(self.core, self.report)

        self.assertFalse(passed)
        self.assertTrue(any("empty.dart: 0.0%" in line for line in output))

    def test_per_file_threshold_fails_even_when_aggregate_is_high(self):
        self.write_core_file("weak.dart")
        self.write_core_file("strong.dart")
        self.write_report(
            "SF:lib/core/weak.dart",
            *(f"DA:{line},{1 if line <= 7 else 0}" for line in range(1, 11)),
            "end_of_record",
            "SF:lib/core/strong.dart",
            *(f"DA:{line},1" for line in range(1, 101)),
            "end_of_record",
        )

        passed, output = evaluate_coverage(self.core, self.report)

        self.assertFalse(passed)
        self.assertTrue(any("weak.dart: 7/10 (70.0%)" in line for line in output))
        self.assertTrue(any("Core line coverage: 107/110" in line for line in output))


if __name__ == "__main__":
    unittest.main()
