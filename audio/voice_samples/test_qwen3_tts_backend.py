import importlib.util
import unittest
from pathlib import Path

BACKEND = Path(__file__).with_name("qwen3_tts_backend.py")
SPEC = importlib.util.spec_from_file_location("qwen3_tts_backend", BACKEND)
MODULE = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(MODULE)


class Qwen3TtsBackendTests(unittest.TestCase):
    def test_builds_voice_and_emotion_instruction(self):
        instruction = MODULE.build_instruction({"voiceId": "de_voice_a", "emotion": "friendly_encouraging"})
        self.assertIn("Männliche deutsche Stimme", instruction)
        self.assertIn("freundlich", instruction)

    def test_rejects_unknown_voice(self):
        with self.assertRaisesRegex(ValueError, "Unbekannte voiceId"):
            MODULE.build_instruction({"voiceId": "missing", "emotion": "neutral"})

    def test_rejects_unknown_emotion(self):
        with self.assertRaisesRegex(ValueError, "Nicht unterstütztes Emotionsprofil"):
            MODULE.build_instruction({"voiceId": "de_voice_a", "emotion": "tag_haha"})

    def test_emotion_profiles_specify_audible_delivery_not_only_labels(self):
        expected = {
            "friendly_encouraging": ("Lächeln", "Intonation", "Tempo"),
            "curious_surprised": ("Tonhöhe", "Pause", "Staunen"),
            "concerned_serious": ("angespannt", "verlangsame", "Pause"),
            "firm_angry": ("verärgert", "Intensität", "artikuliere"),
        }
        for emotion, cues in expected.items():
            with self.subTest(emotion=emotion):
                instruction = MODULE.build_instruction({"voiceId": "de_voice_a", "emotion": emotion})
                for cue in cues:
                    self.assertIn(cue.casefold(), instruction.casefold())

    def test_three_voice_profiles_are_distinct(self):
        self.assertEqual(len(set(MODULE.VOICE_DESCRIPTIONS.values())), 3)


if __name__ == "__main__":
    unittest.main()
