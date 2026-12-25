import tempfile
import unittest
from pathlib import Path
from process_free_sfx_library import catalog_key, output_filename, slugify, load_catalog

class SourceCatalogTests(unittest.TestCase):
    def test_slugify_normalizes_names(self):
        self.assertEqual(slugify("UI / Confirm & Error"), "ui_confirm_error")
        self.assertEqual(slugify("  "), "uncategorized")
    def test_catalog_key_maps_upstream_prefix(self):
        self.assertEqual(catalog_key("sounds/sfx-kit/everyday-props/paper.wav"), "sfx-kit/everyday-props/paper.wav")
    def test_output_filename_is_stable_and_collision_resistant(self):
        self.assertEqual(output_filename("sfx-kit/everyday-props/Paper Crumple.wav", "0123456789abcdef"), "paper_crumple_01234567_QA.ogg")
    def test_catalog_reader_preserves_quoted_commas(self):
        with tempfile.TemporaryDirectory() as temp:
            path = Path(temp) / "catalog.csv"
            path.write_text('path,source,category,sha256\n"sounds/sfx-kit/everyday-props/paper.wav",sfx-kit,"props, paper",abc\n', encoding="utf-8")
            row = load_catalog(path)["sfx-kit/everyday-props/paper.wav"]
            self.assertEqual(row["category"], "props, paper")
            self.assertEqual(row["sha256"], "abc")

if __name__ == "__main__": unittest.main()
