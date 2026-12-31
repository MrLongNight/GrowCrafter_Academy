import json
import tempfile
import unittest
from pathlib import Path

from build_audio_manifest import build_manifest, read_cues


class AudioManifestTests(unittest.TestCase):
    def test_reads_cue_rows_and_preserves_pending_status(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            matrix = root / "matrix.md"
            matrix.write_text(
                "| `s01.fan.loop` | loop | S01 | P0-MVP | CC0-Rohkandidat vorhanden | note |\n",
                encoding="utf-8",
            )
            runtime = root / "runtime"
            runtime.mkdir()
            manifest = build_manifest(matrix, runtime, 1024)
            self.assertEqual(len(manifest["cues"]), 1)
            self.assertEqual(manifest["cues"][0]["id"], "s01.fan.loop")
            self.assertEqual(manifest["cues"][0]["status"], "pending_approval")

    def test_matches_only_exact_expected_stem(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            matrix = root / "matrix.md"
            matrix.write_text(
                "| `s01.fan.loop` | loop | S01 | P0-MVP | fehlt | note |\n",
                encoding="utf-8",
            )
            runtime = root / "runtime"
            (runtime / "sfx").mkdir(parents=True)
            (runtime / "sfx" / "s01_fan_loop.ogg").write_bytes(b"OggS")
            cue = build_manifest(matrix, runtime, 1024)["cues"][0]
            self.assertEqual(cue["file"], "sfx/s01_fan_loop.ogg")
            self.assertEqual(cue["status"], "pending_approval")

    def test_rejects_non_ogg_and_oversized_assets(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            matrix = root / "matrix.md"
            matrix.write_text(
                "| `s01.fan.loop` | loop | S01 | P0-MVP | fehlt | note |\n",
                encoding="utf-8",
            )
            runtime = root / "runtime"
            runtime.mkdir()
            (runtime / "wrong.wav").write_bytes(b"x")
            with self.assertRaisesRegex(ValueError, "non-OGG"):
                build_manifest(matrix, runtime, 10)
            (runtime / "wrong.wav").unlink()
            (runtime / "large.ogg").write_bytes(b"x" * 11)
            with self.assertRaisesRegex(ValueError, "exceeds budget"):
                build_manifest(matrix, runtime, 10)

    def test_requires_positive_budget_and_rejects_duplicate_ids(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            matrix = root / "matrix.md"
            matrix.write_text(
                "| `s01.fan.loop` | loop | S01 | P0-MVP | fehlt | note |\n"
                "| `s01.fan.loop` | loop | S01 | P0-MVP | fehlt | note |\n",
                encoding="utf-8",
            )
            runtime = root / "runtime"
            runtime.mkdir()
            with self.assertRaisesRegex(ValueError, "greater than zero"):
                build_manifest(matrix, runtime, 0)
            with self.assertRaisesRegex(ValueError, "duplicate"):
                read_cues(matrix)


    def test_ignores_its_generated_manifest_on_rebuild(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            matrix = root / "matrix.md"
            matrix.write_text(
                "| `s01.fan.loop` | loop | S01 | P0-MVP | fehlt | note |\n",
                encoding="utf-8",
            )
            runtime = root / "runtime"
            runtime.mkdir()
            (runtime / "audio_manifest.json").write_text("{}", encoding="utf-8")
            self.assertEqual(len(build_manifest(matrix, runtime, 1024)["cues"]), 1)


if __name__ == "__main__":
    unittest.main()
