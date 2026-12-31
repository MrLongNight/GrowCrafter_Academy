import tempfile
import unittest
from pathlib import Path

from report_audio_coverage import build_report, read_matrix, read_routes


class AudioCoverageReportTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.root = Path(self.temp.name)
        self.matrix = self.root / "matrix.md"
        self.router = self.root / "router.dart"
        self.runtime = self.root / "runtime"
        self.runtime.mkdir()

    def tearDown(self):
        self.temp.cleanup()

    def write_inputs(self, matrix=None, router=None):
        self.matrix.write_text(matrix or (
            "| `s01.shop.transaction` | ui | S01 | P0-MVP | QA vorhanden | note |\n"
            "| `s04.water` | sfx | S04 | P0-MVP | QA vorhanden | note |\n"
            "| `global.music.game` | music | Global | P1-Polish | fehlt | note |\n"
        ), encoding="utf-8")
        self.router.write_text(router or (
            "static const routes = {\n"
            "  'S01_growshop': {\n"
            "    SceneAudioAction.purchase: 's01.shop.transaction',\n"
            "  },\n"
            "};\n"
        ), encoding="utf-8")

    def test_reports_missing_p0_and_unrouted_p0_separately(self):
        self.write_inputs()
        (self.runtime / "sfx").mkdir()
        (self.runtime / "sfx" / "s01_shop_transaction.ogg").write_bytes(b"OggS")
        report = build_report(self.matrix, self.router, self.runtime)
        self.assertEqual(report["missingP0Cues"], ["s04.water"])
        self.assertEqual(report["unroutedP0Cues"], ["s04.water"])
        self.assertEqual(report["runtimeOggCount"], 1)

    def test_recognizes_route_and_runtime_file(self):
        self.write_inputs()
        (self.runtime / "s04_water.ogg").write_bytes(b"OggS")
        report = build_report(self.matrix, self.router, self.runtime)
        self.assertEqual(report["missingP0Cues"], ["s01.shop.transaction"])
        self.assertEqual(report["unroutedP0Cues"], ["s04.water"])

    def test_reports_routes_that_do_not_exist_in_matrix(self):
        self.write_inputs(router=(
            "'S01_growshop': { SceneAudioAction.purchase: 'unknown.cue' }"
        ))
        report = build_report(self.matrix, self.router, self.runtime)
        self.assertEqual(report["routesToUnknownCues"], ["unknown.cue"])

    def test_rejects_empty_or_duplicate_matrix(self):
        self.matrix.write_text("no cue rows\n", encoding="utf-8")
        with self.assertRaisesRegex(ValueError, "no cue rows"):
            read_matrix(self.matrix)
        self.matrix.write_text(
            "| `s04.water` | sfx | S04 | P0-MVP | fehlt | note |\n"
            "| `s04.water` | sfx | S04 | P0-MVP | fehlt | note |\n",
            encoding="utf-8",
        )
        with self.assertRaisesRegex(ValueError, "duplicate"):
            read_matrix(self.matrix)

    def test_ignores_non_ogg_and_placeholder_files(self):
        self.write_inputs()
        (self.runtime / ".gitkeep").write_text("", encoding="utf-8")
        (self.runtime / "candidate.wav").write_bytes(b"wav")
        report = build_report(self.matrix, self.router, self.runtime)
        self.assertEqual(report["runtimeOggCount"], 0)


if __name__ == "__main__":
    unittest.main()
