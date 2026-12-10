import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2]))
from tools.audio.kitten_tts2_config import benchmark_settings
from kitten_tts_cpp import KittenTTS


class BenchmarkSettingsTests(unittest.TestCase):
    def test_native_cpu_binding_imports(self):
        self.assertTrue(callable(KittenTTS))

    def test_empty_github_dispatch_inputs_select_german_quality_defaults(self):
        self.assertEqual(
            benchmark_settings({
                "KITTEN_VOICE": "",
                "KITTEN_THREADS": "",
                "KITTEN_DECODER": "",
                "KITTEN_PRESET": "",
            }),
            ("German", 4, "default", "expressive"),
        )

    def test_explicit_matrix_variant_is_used(self):
        self.assertEqual(
            benchmark_settings({
                "KITTEN_VOICE": "GermanProfessor",
                "KITTEN_THREADS": "2",
                "KITTEN_DECODER": "student_w8",
                "KITTEN_PRESET": "stable",
            }),
            ("GermanProfessor", 2, "student_w8", "stable"),
        )

    def test_english_only_legacy_voice_is_rejected(self):
        with self.assertRaises(ValueError):
            benchmark_settings({"KITTEN_VOICE": "Bella"})

    def test_unknown_decoder_is_rejected(self):
        with self.assertRaises(ValueError):
            benchmark_settings({"KITTEN_DECODER": "student_w16"})

    def test_unknown_preset_is_rejected(self):
        with self.assertRaises(ValueError):
            benchmark_settings({"KITTEN_PRESET": "cinematic"})

    def test_invalid_thread_count_is_rejected(self):
        with self.assertRaises(ValueError):
            benchmark_settings({"KITTEN_THREADS": "fast"})

    def test_zero_threads_is_rejected(self):
        with self.assertRaises(ValueError):
            benchmark_settings({"KITTEN_THREADS": "0"})


if __name__ == "__main__":
    unittest.main()
