import json
import tempfile
import unittest
from pathlib import Path
from PIL import Image
from convert_c01_masters_to_webp import SHEET_STEMS, convert_character_masters, CHARACTER_ID

class ConvertC01MastersTests(unittest.TestCase):
    def test_converts_seven_sheets_losslessly_and_preserves_jpg(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            ids = ["body", "head_hands", "face_parts_3q", "face_parts_front",
                   "face_parts_side", "hands_extra", "hands_device"]
            assets = []
            for index, stem in enumerate(SHEET_STEMS):
                source = root / f"{stem}.jpg"
                Image.new("RGB", (2720, 1530), (index * 20, 40, 220)).save(source, "JPEG", quality=94)
                assets.append({"id": ids[index], "filename": f"{stem}.png"})
            (root / f"{CHARACTER_ID}_manifest.json").write_text(json.dumps({
                "character_id": CHARACTER_ID, "assets": assets
            }), encoding="utf-8")
            (root / f"{CHARACTER_ID}_summary.md").write_text(
                "**Quellformat / Zielformat:** `.png` → `.webp`\n", encoding="utf-8"
            )
            result = convert_character_masters(root)
            self.assertEqual(result["count"], 7)
            for stem in SHEET_STEMS:
                jpg, webp = root / f"{stem}.jpg", root / f"{stem}.webp"
                self.assertTrue(jpg.is_file())
                self.assertTrue(webp.is_file())
                with Image.open(jpg) as original, Image.open(webp) as converted:
                    self.assertEqual(converted.format, "WEBP")
                    self.assertEqual(converted.size, original.size)
                    self.assertEqual(converted.convert("RGB").tobytes(), original.convert("RGB").tobytes())
            updated = json.loads((root / f"{CHARACTER_ID}_manifest.json").read_text())
            self.assertEqual(updated["repo_master_format"], "webp_lossless")
            self.assertTrue(all(item.get("repo_webp_path", "").endswith(".webp") for item in updated["assets"]))

if __name__ == "__main__":
    unittest.main()
