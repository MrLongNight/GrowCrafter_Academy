import ast
import unittest
from pathlib import Path
SOURCE = Path(__file__).with_name("benchmark_kitten_tts2_cpu.py")
TREE = ast.parse(SOURCE.read_text(encoding="utf-8"))
def assignment(name):
    for node in TREE.body:
        if isinstance(node, ast.Assign) and any(isinstance(t, ast.Name) and t.id == name for t in node.targets):
            return ast.literal_eval(node.value)
    raise AssertionError(f"Missing literal assignment: {name}")
class KittenTTS2CpuBenchmarkTests(unittest.TestCase):
    def test_exactly_ten_distinct_sentence_samples(self):
        samples = assignment("SAMPLES")
        self.assertEqual(len(samples), 10)
        self.assertEqual(len({label for label, _ in samples}), 10)
        self.assertTrue(all(text.strip() for _, text in samples))
    def test_non_hq_runtime_configuration(self):
        self.assertEqual(assignment("DECODER"), "student_w4")
        self.assertEqual(assignment("PRESET"), "stable")
        self.assertEqual(assignment("MODEL"), "KittenML/kitten-tts-2")
    def test_voice_and_thread_inputs_are_supported(self):
        source = SOURCE.read_text(encoding="utf-8")
        self.assertIn('os.getenv("KITTEN_VOICE", "Bella")', source)
        self.assertIn('os.getenv("KITTEN_THREADS", "4")', source)
if __name__ == "__main__":
    unittest.main()
