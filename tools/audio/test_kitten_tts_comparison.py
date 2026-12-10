import importlib.util
import unittest
from pathlib import Path

SCRIPT = Path(__file__).with_name("generate_kitten_tts_comparison.py")
SPEC = importlib.util.spec_from_file_location("kitten_comparison", SCRIPT)
MODULE = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(MODULE)

class KittenComparisonConfigTests(unittest.TestCase):
    def test_comparison_has_three_female_three_male_and_one_narrator(self):
        voices = MODULE.VOICES
        self.assertEqual(sum(v["gender"] == "female" and v["role"] == "character" for v in voices), 3)
        self.assertEqual(sum(v["gender"] == "male" and v["role"] == "character" for v in voices), 3)
        self.assertEqual(sum(v["role"] == "narrator" for v in voices), 1)

    def test_every_voice_has_both_language_mappings(self):
        for voice in MODULE.VOICES:
            self.assertTrue(voice["en"])
            self.assertTrue(voice["de"])

    def test_same_language_text_is_used_for_every_voice(self):
        self.assertEqual(set(MODULE.TEXTS), {"en", "de"})
        for text in MODULE.TEXTS.values():
            self.assertGreaterEqual(len(text.split()), 45)
            self.assertLessEqual(len(text.split()), 90)

    def test_delivery_variants_are_distinct_and_documented_as_pacing(self):
        ids = [delivery["id"] for delivery in MODULE.DELIVERIES]
        self.assertEqual(len(ids), len(set(ids)))
        self.assertIn("calm_pacing", ids)
        self.assertIn("upbeat_pacing", ids)
        self.assertEqual(MODULE.DELIVERIES[0]["speed"], 1.0)

if __name__ == "__main__":
    unittest.main()
