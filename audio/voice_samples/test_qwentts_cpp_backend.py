import importlib.util
import io
import unittest
import wave
from pathlib import Path

path=Path(__file__).with_name("qwentts_cpp_backend.py")
spec=importlib.util.spec_from_file_location("qwentts_cpp_backend",path)
module=importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)

def make_wav(seconds=1,rate=24000):
    stream=io.BytesIO()
    with wave.open(stream,"wb") as wav:
        wav.setnchannels(1); wav.setsampwidth(2); wav.setframerate(rate)
        wav.writeframes(b"\0\0"*seconds*rate)
    return stream.getvalue()

class QwenCppBackendTests(unittest.TestCase):
    def test_builds_german_voice_design_request(self):
        payload=module.build_request_payload({"text":"Guten Morgen.","voiceId":"de_voice_a","emotion":"neutral","seed":17})
        self.assertEqual(payload["language"],"German")
        self.assertEqual(payload["seed"],17)
        self.assertEqual(payload["response_format"],"wav")
        self.assertIn("Männliche deutsche Stimme",payload["instructions"])
    def test_rejects_non_german_job(self):
        with self.assertRaisesRegex(ValueError,"auf Deutsch"):
            module.build_request_payload({"text":"Hello","voiceId":"de_voice_a","emotion":"neutral","language":"English"})
    def test_reads_duration_and_rate(self):
        self.assertEqual(module.wav_duration_seconds(make_wav(2)),(2.0,24000))
    def test_rejects_invalid_wav(self):
        with self.assertRaises(ValueError): module.wav_duration_seconds(b"not-a-wave")

if __name__=="__main__": unittest.main()
