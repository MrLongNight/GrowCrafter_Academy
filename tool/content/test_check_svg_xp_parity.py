import json
import tempfile
import unittest
from pathlib import Path

from check_svg_xp_parity import compare_xp, skill_tree_stage_xp, svg_stage_xp


def write_svg(path: Path, stage_id: str, xp: int) -> None:
    path.write_text(
        f'<svg xmlns="http://www.w3.org/2000/svg"><text>{stage_id} · Einsteiger</text>'
        f'<text>Voraussetzung: keine · Prüfung: 10 Fragen · 80 % · +{xp} XP</text></svg>',
        encoding="utf-8",
    )


class SvgXpParityTests(unittest.TestCase):
    def test_extracts_stage_xp_from_svg_metadata(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "overview.svg"
            write_svg(path, "T8_S1", 200)
            self.assertEqual(svg_stage_xp(path), {"T8_S1": 200})

    def test_reads_runtime_stage_exam_rewards(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "skill_tree.json"
            path.write_text(json.dumps({"tracks": [{"stages": [
                {"stage_id": "T8_S1", "exam": {"xp_reward": 200}},
                {"stage_id": "T1_S1", "exam": {"xp_reward": 99}},
            ]}]}), encoding="utf-8")
            self.assertEqual(skill_tree_stage_xp(path), {"T8_S1": 200})

    def test_reports_xp_mismatch(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            svg = root / "overview.svg"
            tree = root / "skill_tree.json"
            write_svg(svg, "T8_S1", 201)
            tree.write_text(json.dumps({"tracks": [{"stages": [
                {"stage_id": "T8_S1", "exam": {"xp_reward": 200}}
            ]}]}), encoding="utf-8")
            self.assertIn("T8_S1: SVG has 201 XP; skill_tree.json has 200 XP",
                          compare_xp((svg,), tree))

    def test_reports_missing_stage_on_either_side(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            svg = root / "overview.svg"
            tree = root / "skill_tree.json"
            write_svg(svg, "T8_S1", 200)
            tree.write_text(json.dumps({"tracks": [{"stages": [
                {"stage_id": "T8_S1", "exam": {"xp_reward": 200}},
                {"stage_id": "T9_S1", "exam": {"xp_reward": 220}}
            ]}]}), encoding="utf-8")
            errors = compare_xp((svg,), tree)
            self.assertIn("T9_S1: missing from SVGs", errors)

    def test_reports_duplicate_stage_across_svg_files(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            first = root / "t8.svg"
            second = root / "t9.svg"
            tree = root / "skill_tree.json"
            write_svg(first, "T8_S1", 200)
            write_svg(second, "T8_S1", 200)
            tree.write_text(json.dumps({"tracks": [{"stages": [
                {"stage_id": "T8_S1", "exam": {"xp_reward": 200}}
            ]}]}), encoding="utf-8")
            self.assertIn(
                "T8_S1: duplicate stage across SVGs",
                compare_xp((first, second), tree),
            )

    def test_reports_malformed_svg(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            svg = root / "broken.svg"
            tree = root / "skill_tree.json"
            svg.write_text("<svg>", encoding="utf-8")
            tree.write_text('{"tracks":[]}', encoding="utf-8")
            self.assertTrue(compare_xp((svg,), tree))


if __name__ == "__main__":
    unittest.main()
