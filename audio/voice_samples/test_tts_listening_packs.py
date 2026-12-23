import importlib.util
import json
import tempfile
import unittest
import wave
from pathlib import Path

PACKER = Path(__file__).with_name("tts_listening_packs.py")
SPEC = importlib.util.spec_from_file_location("tts_listening_packs", PACKER)
MODULE = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(MODULE)
ROOT = Path(__file__).resolve().parents[2]


def write_wav(path: Path, sample_rate: int = 8000, frames: int = 80) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    with wave.open(str(path), "wb") as target:
        target.setnchannels(1)
        target.setsampwidth(2)
        target.setframerate(sample_rate)
        target.writeframes(b"\x01\x00" * frames)


class ListeningPackTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.root = Path(self.temp.name)
        self.jobs_path = self.root / "legacy_listening_fixture.json"
        # This test covers the legacy listening-pack format, not the independent
        # Qwen3 CustomVoice benchmark matrix used by the manual CPU workflow.
        job_ids = [
            f"{voice}_{text}_neutral"
            for text in MODULE.TEXT_ORDER
            for voice in MODULE.VOICE_ORDER
        ]
        job_ids.extend(
            f"de_voice_a_{suffix}"
            for suffix in MODULE.EMOTION_ORDER
            if f"de_voice_a_{suffix}" not in job_ids
        )
        self.jobs = [{"id": job_id} for job_id in job_ids]
        self.jobs_path.write_text(
            json.dumps({"schema_version": 1, "jobs": self.jobs}), encoding="utf-8"
        )
        self.audio = self.root / "audio"
        results = []
        for job in self.jobs:
            path = self.audio / f"{job['id']}.wav"
            write_wav(path)
            results.append({"id": job["id"], "status": "generated", "output": str(path)})
        self.run_path = self.root / "run_manifest.json"
        self.run_path.write_text(json.dumps({"failed_jobs": 0, "jobs": results}), encoding="utf-8")
        self.output = self.root / "packs"

    def tearDown(self):
        self.temp.cleanup()

    def test_builds_two_ordered_listening_files_from_thirteen_clips(self):
        index = MODULE.build_packs(self.run_path, self.jobs_path, self.output, pause_seconds=0.1)
        self.assertEqual(index["source_clip_count"], 13)
        self.assertEqual(index["listening_file_count"], 2)
        self.assertEqual(len(index["packs"][0]["clips"]), 9)
        self.assertEqual(len(index["packs"][1]["clips"]), 5)
        self.assertTrue((self.output / "01_stimmenvergleich.wav").is_file())
        self.assertTrue((self.output / "02_emotionen_und_vokaltags.wav").is_file())
        self.assertTrue((self.output / "listening_packs.json").is_file())
        labels = [clip["label"] for clip in index["packs"][0]["clips"]]
        self.assertIn("Alltag / Begrüßung – DE VOICE A", labels[0])
        self.assertIn("DE VOICE C", labels[2])
        with wave.open(str(self.output / "01_stimmenvergleich.wav"), "rb") as mixed:
            self.assertEqual(mixed.getnframes(), 9 * 80 + 8 * 800)

    def test_refuses_incomplete_benchmark(self):
        data = json.loads(self.run_path.read_text())
        data["jobs"][0]["status"] = "failed"
        data["failed_jobs"] = 1
        self.run_path.write_text(json.dumps(data))
        with self.assertRaisesRegex(ValueError, "fehlerfrei"):
            MODULE.build_packs(self.run_path, self.jobs_path, self.output)
        self.assertFalse(self.output.exists())

    def test_refuses_missing_source_clip(self):
        data = json.loads(self.run_path.read_text())
        data["jobs"][0]["output"] = str(self.root / "missing.wav")
        self.run_path.write_text(json.dumps(data))
        with self.assertRaisesRegex(ValueError, "fehlt oder ist leer"):
            MODULE.build_packs(self.run_path, self.jobs_path, self.output)

    def test_refuses_mixed_sample_rates(self):
        data = json.loads(self.run_path.read_text())
        write_wav(Path(data["jobs"][1]["output"]), sample_rate=16000)
        with self.assertRaisesRegex(ValueError, "Inkompatibles WAV-Format"):
            MODULE.build_packs(self.run_path, self.jobs_path, self.output)


if __name__ == "__main__":
    unittest.main()
