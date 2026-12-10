import sys
import unittest
from pathlib import Path

# Make repository modules importable when this file is executed directly.
sys.path.insert(0, str(Path(__file__).resolve().parents[2]))
from tools.audio.kitten_tts2_config import benchmark_settings
from kitten_tts_cpp import KittenTTS


class BenchmarkSettingsTests(unittest.TestCase):
    def test_native_cpu_binding_imports(self):
        self.assertTrue(callable(KittenTTS))

    def test_empty_github_dispatch_inputs_use_defaults(self):
        self.assertEqual(benchmark_settings({"KITTEN_VOICE": "", "KITTEN_THREADS": ""}), ("Bella", 4))

    def test_explicit_values_are_used(self):
        self.assertEqual(benchmark_settings({"KITTEN_VOICE": "Bruno", "KITTEN_THREADS": "2"}), ("Bruno", 2))

    def test_invalid_thread_count_is_rejected(self):
        with self.assertRaises(ValueError):
            benchmark_settings({"KITTEN_THREADS": "fast"})

    def test_zero_threads_is_rejected(self):
        with self.assertRaises(ValueError):
            benchmark_settings({"KITTEN_THREADS": "0"})


if __name__ == "__main__":
    unittest.main()
