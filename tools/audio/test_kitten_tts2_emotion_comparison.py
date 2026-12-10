import importlib.util
import unittest
from pathlib import Path

SCRIPT = Path(__file__).with_name("generate_kitten_tts2_emotion_comparison.py")
SPEC = importlib.util.spec_from_file_location("kitten_tts2_emotion", SCRIPT)
MODULE = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(MODULE)


class KittenTTS2EmotionConfigTests(unittest.TestCase):
    def test_uses_two_baseline_and_two_additional_english_voices(self):
        self.assertEqual(MODULE.VOICES, ("Bella", "Bruno", "Maeve", "Marcus"))
        self.assertIn("cozy storyteller", MODULE.VOICE_LABELS["Maeve"])
        self.assertIn("radio-DJ", MODULE.VOICE_LABELS["Marcus"])

    def test_covers_all_documented_emotions(self):
        self.assertEqual(
            {tag for _, tag in MODULE.EMOTIONS},
            {"[mundane]", "[joyful]", "[excited]", "[sad]", "[angry]",
             "[contemplative]", "[tender]", "[nervous]", "[stern]", "[surprised]"},
        )

    def test_covers_four_vocal_events(self):
        self.assertEqual(
            {variant for variant, _ in MODULE.VOCAL_EVENTS},
            {"joyful_laugh", "surprised_gasp", "tender_sigh", "stern_scoff"},
        )

    def test_emphasis_markup_uses_documented_triple_parentheses(self):
        self.assertEqual(len(MODULE.EMPHASIS), 1)
        self.assertIn("(((never)))", MODULE.EMPHASIS[0])

    def test_total_sample_count_is_60(self):
        self.assertEqual(
            len(MODULE.VOICES) * (
                len(MODULE.EMOTIONS) + len(MODULE.VOCAL_EVENTS) + len(MODULE.EMPHASIS)
            ),
            60,
        )

    def test_filenames_are_stable_and_normalized(self):
        self.assertEqual(
            MODULE.filename("Bella", "joyful"),
            "sample_voice_en_bella_joyful.ogg",
        )

    def test_ogg_conversion_is_mono_44100_vorbis(self):
        command = MODULE.ffmpeg_command(Path("in.wav"), Path("out.ogg"))
        self.assertIn("libvorbis", command)
        self.assertIn("44100", command)
        self.assertEqual(command[-1], "out.ogg")

    def test_standard_speed_is_not_overridden(self):
        source = SCRIPT.read_text(encoding="utf-8")
        self.assertNotIn("speed=", source)
        self.assertIn("model default / standard", source)


if __name__ == "__main__":
    unittest.main()
