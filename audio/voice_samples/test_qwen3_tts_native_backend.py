import importlib.util
import tempfile
import unittest
import wave
from pathlib import Path
from unittest.mock import patch

path = Path(__file__).with_name("qwen3_tts_native_backend.py")
spec = importlib.util.spec_from_file_location("qwen3_tts_native_backend", path)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)


class NativeQwen3TtsBackendTests(unittest.TestCase):
    def job(self, **extra):
        return {"text": "Willkommen. [hmm] Für dich. [pause:500ms] [sigh]",
            "voiceId": "vivian", "emotion": "sadness", "language": "German",
            "output_format": "wav", "output_path": "output.wav", "quantization": "INT8", **extra}

    def test_native_cli_receives_emotion_steer_rate_volume_and_markup(self):
        command = module.build_command(self.job(steer_weight=1.2, rate=0.85,
            volume=0.9, instruct_override="Speak warmly."))
        self.assertEqual(command[command.index("--emotion") + 1], "sad")
        self.assertEqual(command[command.index("--steer-weight") + 1], "1.2")
        self.assertEqual(command[command.index("--rate") + 1], "0.85")
        self.assertEqual(command[command.index("--volume") + 1], "0.9")
        self.assertEqual(command[command.index("--instruct") + 1], "Speak warmly.")
        self.assertIn("--int8", command)
        self.assertEqual(command[command.index("--text") + 1], self.job()["text"])

    def test_quantization_maps_only_to_upstream_native_modes(self):
        self.assertIn("--int8", module.build_command(self.job(quantization="INT8")))
        self.assertIn("--int4", module.build_command(self.job(quantization="INT4")))
        self.assertNotIn("--int8", module.build_command(self.job(quantization="BF16")))
        self.assertNotIn("--int4", module.build_command(self.job(quantization="BF16")))
        with self.assertRaisesRegex(ValueError, "Quantisierung"):
            module.build_command(self.job(quantization="Q8_0"))

    def test_neutral_emotion_does_not_add_steering_flag(self):
        self.assertNotIn("--emotion", module.build_command(self.job(emotion="neutral")))

    def test_invalid_voice_language_and_text_are_rejected(self):
        for changes in ({"voiceId": "unknown"}, {"language": "English"}, {"text": "  "}):
            with self.assertRaises(ValueError):
                module.build_command(self.job(**changes))

    def test_native_generation_reports_real_wav_metrics(self):
        with tempfile.TemporaryDirectory() as temp:
            target = Path(temp) / "voice.wav"
            def fake_run(command, **kwargs):
                output = Path(command[command.index("--output") + 1])
                with wave.open(str(output), "wb") as audio:
                    audio.setparams((1, 2, 24000, 24000, "NONE", "not compressed"))
                    audio.writeframes(b"\0\0" * 24000)
                class Result:
                    returncode = 0
                    stdout = ""
                    stderr = ""
                return Result()
            with patch.object(module.subprocess, "run", side_effect=fake_run):
                result = module.generate(self.job(output_path=str(target)))
            self.assertTrue(result["ok"])
            self.assertEqual(result["duration_seconds"], 1.0)
            self.assertEqual(result["sample_rate_hz"], 24000)
            self.assertEqual(result["parser_support"], "native")
            self.assertEqual(result["inline_tag_handling"], "native_inline_markup_parser")
            self.assertEqual(result["used_inline_tags"], ["[hmm]", "[pause:500ms]", "[sigh]"])

    def test_zero_steer_weight_is_rejected(self):
        with self.assertRaises(ValueError):
            module.build_command(self.job(steer_weight=0))


if __name__ == "__main__":
    unittest.main()
