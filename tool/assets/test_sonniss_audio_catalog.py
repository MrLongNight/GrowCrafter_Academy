import unittest
from sonniss_audio_catalog import classify, norm, parse_tracklist_csv, select_candidates

class SonnissCatalogTests(unittest.TestCase):
    def test_classifies_explicit_physical_audio_terms(self):
        self.assertIn("zipper", classify("Tent Zipper Fast Pull.wav"))
        self.assertIn("fans_ventilation", classify("Ventilation Fan Motor Start.wav"))
        self.assertIn("scissors_harvest", classify("Garden Scissors Snips.wav"))
        self.assertEqual(classify("Epic Cinematic Explosion.wav"), [])
        self.assertNotIn("fans_ventilation", classify("Fantasy Game Inventory.wav"))
        self.assertNotIn("fans_ventilation", classify("Fan Speed Dial Fast.wav"))
        self.assertIn("controller_switch_relay", classify("Fan Speed Dial Fast.wav"))
        self.assertIn("water", classify("Campfire Water from Bottle Pour.wav"))
        self.assertIn("water", classify("Spray Bottle, Spray 1.wav"))
        self.assertNotIn("water", classify("Water Polo League Match.wav"))
        self.assertNotIn("water", classify("Water Liquid Impact Bubble Sci Fi Hit.wav"))
    def test_tracklist_parser_skips_2023_preamble_rows(self):
        csv_text = "GAME AUDIO BUNDLE 2023 - TRACKLIST,,,,\n,,,,\nFILENAME,LIBRARY NAME,SUPPLIER,URL\nZip Pull.wav,Foley,Creator,https://example.test/library\n"
        rows = parse_tracklist_csv(csv_text, "2023")
        self.assertIn("zip pull.wav", rows)
        self.assertEqual(rows["zip pull.wav"]["library"], "Foley")
        self.assertEqual(rows["zip pull.wav"]["source_year"], "2023")

    def test_normalization(self):
        self.assertEqual(norm("Fan—Motor / START"), "fan motor start")
    def test_candidate_selection_is_capped_and_deduplicated(self):
        rows = [{"filename": f"Water Pour {i}.wav", "library": "Water Foley", "categories": ["water"],
                 "archive": "part1.zip", "member": f"Water Pour {i}.wav", "source_year": "2026"} for i in range(7)]
        selected = select_candidates(rows)
        self.assertEqual(len(selected), 4)
        self.assertEqual(len({row["filename"] for row in selected}), 4)
    def test_multicue_file_is_not_duplicated(self):
        row = {"filename": "Fabric Zipper Rustle.wav", "library": "Tent Foley",
               "categories": ["zipper", "fabric_velcro"], "archive": "part1.zip", "member": "Fabric Zipper Rustle.wav", "source_year": "2026"}
        selected = select_candidates([row])
        self.assertEqual(len(selected), 1)
        self.assertEqual(set(selected[0]["categories"]), {"zipper", "fabric_velcro"})

if __name__ == "__main__":
    unittest.main()
