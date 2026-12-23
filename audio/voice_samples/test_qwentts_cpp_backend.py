import importlib.util
import unittest
from pathlib import Path

path = Path(__file__).with_name("qwentts_cpp_backend.py")
spec = importlib.util.spec_from_file_location("qwentts_cpp_backend", path)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)

class CustomVoiceBackendTests(unittest.TestCase):
    def job(self, **extra):
        return {"text": "Willkommen im Growshop.", "voiceId": "vivian",
                "emotion": "neutral", "language": "German", **extra}

    def test_customvoice_sampling_payload(self):
        payload = module.build_request_payload(self.job(temperature=1.1, top_k=50,
            repetition_penalty=1.10, seed=7))
        self.assertEqual(payload["model"], module.MODEL_ALIAS)
        self.assertEqual(payload["voice"], "vivian")
        self.assertEqual(payload["language"], "German")
        self.assertEqual(payload["temperature"], 1.1)
        self.assertEqual(payload["top_k"], 50)
        self.assertEqual(payload["repetition_penalty"], 1.10)
        self.assertEqual(payload["seed"], 7)
        self.assertEqual(payload["instructions"], "")

    def test_emotion_recipe_precedes_secondary_override(self):
        payload = module.build_request_payload(self.job(emotion="anger",
            emotion_instruction="furious, seething, enraged tone",
            instruct_override="Speak faster and louder."))
        self.assertEqual(payload["instructions"],
                         "furious, seething, enraged tone. Speak faster and louder.")

    def test_language_voice_and_emotion_are_validated(self):
        for value in ({"language": "English"}, {"voiceId": "unknown"}, {"emotion": "elated"}):
            with self.assertRaises(ValueError):
                module.build_request_payload(self.job(**value))

    def test_reads_talker_ms_per_frame_from_server_log(self):
        import tempfile
        with tempfile.TemporaryDirectory() as temp:
            path = Path(temp) / "server.log"
            path.write_text("[Perf] TalkerDecode 900.0 ms (75 frames, 12.00 ms/frame)\n")
            result = module.read_server_perf(path, 0)
            self.assertEqual(result["talker_ms_total"], 900.0)
            self.assertEqual(result["talker_frames"], 75)
            self.assertEqual(result["talker_ms_per_frame"], 12.0)

    def test_inline_tags_are_passed_through_not_stripped(self):
        text = "Willkommen. [hmm] Für dich."
        self.assertEqual(module.build_request_payload(self.job(text=text))["input"], text)
        self.assertEqual(module.INLINE_TAGS.findall(text), ["[hmm]"])

if __name__ == "__main__":
    unittest.main()
