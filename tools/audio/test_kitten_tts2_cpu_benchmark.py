import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2]))
from tools.audio.kitten_tts2_config import benchmark_settings


class GermanBenchmarkSettingsTests(unittest.TestCase):
    def test_empty_dispatch_inputs_select_german_defaults(self):
        self.assertEqual(
            benchmark_settings({"KITTEN_VOICE": "", "KITTEN_THREADS": ""}),
            ("German", 4),
        )

    def test_explicit_german_voice_and_threads_are_used(self):
        self.assertEqual(
            benchmark_settings({"KITTEN_VOICE": "GermanProfessor", "KITTEN_THREADS": "2"}),
            ("GermanProfessor", 2),
        )

    def test_english_legacy_voice_is_rejected(self):
        with self.assertRaises(ValueError):
            benchmark_settings({"KITTEN_VOICE": "Bella"})

    def test_unknown_german_voice_is_rejected(self):
        with self.assertRaises(ValueError):
            benchmark_settings({"KITTEN_VOICE": "UnknownVoice"})

    def test_invalid_thread_count_is_rejected(self):
        with self.assertRaises(ValueError):
            benchmark_settings({"KITTEN_THREADS": "fast"})

    def test_zero_threads_is_rejected(self):
        with self.assertRaises(ValueError):
            benchmark_settings({"KITTEN_THREADS": "0"})


if __name__ == "__main__":
    unittest.main()
