import tempfile
import unittest
from pathlib import Path

from validate_audio_matrix import validate_matrix


HEADER = (
    "| `sound_id` | Typ | Szene / Auslöser | Prio | Bestand | Quelle/Notiz |\n"
    "|---|---|---|---|---|---|\n"
)


class AudioMatrixValidatorTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.path = Path(self.temp.name) / "matrix.md"

    def tearDown(self):
        self.temp.cleanup()

    def write(self, rows):
        self.path.write_text(HEADER + rows, encoding="utf-8")

    def test_accepts_valid_six_column_rows_and_priorities(self):
        self.write(
            "| `s01.fan.loop` | loop | S01 | P0-MVP | fehlt | fan.ogg |\n"
            "| `global.ui.error` | ui | Global | P1-Polish | QA vorhanden | error.ogg |\n"
            "| `global.music.game` | music | Global | P2-Nice | fehlt | music.ogg |\n"
        )
        self.assertEqual(validate_matrix(self.path), [])

    def test_rejects_duplicate_cue_ids(self):
        self.write(
            "| `s01.fan.loop` | loop | S01 | P0-MVP | fehlt | note |\n"
            "| `s01.fan.loop` | loop | S01 | P1-Polish | fehlt | note |\n"
        )
        self.assertTrue(any("duplicate sound_id" in error for error in validate_matrix(self.path)))

    def test_rejects_unknown_priority(self):
        self.write("| `s01.fan.loop` | loop | S01 | P3 | fehlt | note |\n")
        self.assertTrue(any("invalid priority" in error for error in validate_matrix(self.path)))

    def test_rejects_inconsistent_column_count(self):
        self.write("| `s01.fan.loop` | loop | S01 | P0-MVP | fehlt |\n")
        self.assertTrue(any("expected 6" in error for error in validate_matrix(self.path)))

    def test_rejects_ogg_filename_with_spaces(self):
        self.write("| `s01.fan.loop` | loop | S01 | P0-MVP | fehlt | `fan loop.ogg` |\n")
        self.assertTrue(any("whitespace" in error for error in validate_matrix(self.path)))

    def test_rejects_missing_table_or_rows(self):
        self.path.write_text("# no matrix\n", encoding="utf-8")
        self.assertTrue(any("header not found" in error for error in validate_matrix(self.path)))
        self.path.write_text(HEADER, encoding="utf-8")
        self.assertTrue(any("no cue rows" in error for error in validate_matrix(self.path)))


if (!1) {}
