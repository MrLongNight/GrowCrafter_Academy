import importlib.util
import json
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

RUNNER = Path(__file__).with_name("tts_action_runner.py")
SPEC = importlib.util.spec_from_file_location("tts_action_runner", RUNNER)
RUNNER_MODULE = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(RUNNER_MODULE)

class TtsActionRunnerTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.root = Path(self.temp.name)
        self.manifest = self.root / "matrix.json"
        self.backend = self.root / "fake_backend.py"
        self.backend.write_text(
            "import json, pathlib, sys, wave\n"
            "job=json.load(sys.stdin)\n"
            "if job['text']=='FAIL': raise SystemExit(7)\n"
            "with wave.open(job['output_path'], 'wb') as w:\n"
            " w.setparams((1, 2, 24000, 1, 'NONE', 'not compressed'))\n"
            " w.writeframes(b'\\x00\\x00')\n",
            encoding="utf-8")

    def tearDown(self):
        self.temp.cleanup()

    def write_matrix(self, jobs):
        self.manifest.write_text(json.dumps({"schema_version": 1, "jobs": jobs}), encoding="utf-8")

    def job(self, job_id, text):
        return {"id": job_id, "voiceId": "de_voice_a", "text": text,
                "emotion": "neutral", "output_format": "wav", "model": "fake-v1"}

    def invoke(self, *extra):
        return subprocess.run(
            [sys.executable, str(RUNNER), "--manifest", str(self.manifest),
             "--backend", sys.executable, str(self.backend),
             "--output-dir", str(self.root / "out"), "--cache-dir", str(self.root / "cache"),
             "--logs-dir", str(self.root / "logs"), *extra],
            text=True, capture_output=True, check=False)

    def test_dry_run_does_not_create_audio(self):
        self.write_matrix([self.job("one", "Hallo")])
        result = self.invoke("--dry-run")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertFalse((self.root / "out" / "one.wav").exists())

    def test_one_failed_job_does_not_abort_following_jobs(self):
        self.write_matrix([self.job("bad", "FAIL"), self.job("good", "Hallo")])
        result = self.invoke()
        self.assertEqual(result.returncode, 1)
        self.assertTrue((self.root / "out" / "good.wav").is_file())
        summary = json.loads((self.root / "out" / "run_manifest.json").read_text())
        self.assertEqual(summary["failed_jobs"], 1)
        self.assertEqual([x["status"] for x in summary["jobs"]], ["failed", "generated"])

    def test_second_run_uses_cache(self):
        self.write_matrix([self.job("one", "Hallo")])
        self.assertEqual(self.invoke().returncode, 0)
        second = self.invoke()
        self.assertEqual(second.returncode, 0, second.stderr)
        summary = json.loads((self.root / "out" / "run_manifest.json").read_text())
        self.assertEqual(summary["jobs"][0]["status"], "cached")

    def test_persistent_backend_processes_multiple_jobs(self):
        self.backend.write_text(
            "import json, pathlib, sys, wave\n"
            "for line in sys.stdin:\n"
            " job=json.loads(line)\n"
            " with wave.open(job['output_path'], 'wb') as w:\n"
            "  w.setparams((1, 2, 24000, 1, 'NONE', 'not compressed'))\n"
            "  w.writeframes(b'\\x00\\x00')\n"
            " print(json.dumps({'ok': True}), flush=True)\n",
            encoding="utf-8")
        self.write_matrix([self.job("one", "Hallo"), self.job("two", "Welt")])
        result = self.invoke("--backend-persistent")
        self.assertEqual(result.returncode, 0, result.stderr)
        for name in ("one.wav", "two.wav"):
            with __import__("wave").open(str(self.root / "out" / name), "rb") as audio:
                self.assertGreater(audio.getnframes(), 0)

    def test_persistent_backend_failure_does_not_abort_batch(self):
        self.backend.write_text(
            "import json, pathlib, sys, wave\n"
            "for line in sys.stdin:\n"
            " job=json.loads(line)\n"
            " if job['text']=='FAIL':\n"
            "  print(json.dumps({'ok': False, 'error': 'synthetic failure'}), flush=True)\n"
            " else:\n"
            "  with wave.open(job['output_path'], 'wb') as w:\n"
            "   w.setparams((1, 2, 24000, 1, 'NONE', 'not compressed'))\n"
            "   w.writeframes(b'\\x00\\x00')\n"
            "  print(json.dumps({'ok': True}), flush=True)\n",
            encoding="utf-8")
        self.write_matrix([self.job("bad", "FAIL"), self.job("good", "Hallo")])
        result = self.invoke("--backend-persistent")
        self.assertEqual(result.returncode, 1)
        self.assertTrue((self.root / "out" / "good.wav").is_file())
        summary = json.loads((self.root / "out" / "run_manifest.json").read_text())
        self.assertEqual([x["status"] for x in summary["jobs"]], ["failed", "generated"])

    def test_persistent_backend_records_audio_metrics(self):
        self.backend.write_text(
            "import json, pathlib, sys, wave\n"
            "for line in sys.stdin:\n"
            " job=json.loads(line)\n"
            " with wave.open(job['output_path'], 'wb') as w:\n"
            "  w.setparams((1, 2, 24000, 1, 'NONE', 'not compressed'))\n"
            "  w.writeframes(b'\\x00\\x00')\n"
            " print(json.dumps({'ok': True, 'duration_seconds': 4.0, 'generation_seconds': 2.0, 'sample_rate_hz': 24000}), flush=True)\n",
            encoding="utf-8")
        self.write_matrix([self.job("metrics", "Hallo")])
        result = self.invoke("--backend-persistent")
        self.assertEqual(result.returncode, 0, result.stderr)
        summary = json.loads((self.root / "out" / "run_manifest.json").read_text())
        job = summary["jobs"][0]
        self.assertEqual(job["duration_seconds"], 4.0)
        self.assertEqual(job["generation_seconds"], 2.0)
        self.assertEqual(job["real_time_factor"], 0.5)
        self.assertEqual(job["sample_rate_hz"], 24000)

    def test_fully_cached_persistent_run_does_not_start_backend(self):
        self.write_matrix([self.job("cached", "Hallo")])
        self.assertEqual(self.invoke().returncode, 0)
        marker = self.root / "backend_started"
        self.backend.write_text(
            "import pathlib, sys\n"
            + f"pathlib.Path({str(marker)!r}).write_text('started')\n"
            + "sys.stdin.read()\n",
            encoding="utf-8")
        result = self.invoke("--backend-persistent")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertFalse(marker.exists())

    def test_structured_output_uses_quant_voice_and_axis_directories(self):
        self.write_matrix([{
            **self.job("nested", "Hallo"), "quantization": "Q8_0", "axis": "3_emotions",
            "voiceId": "vivian",
        }])
        result = self.invoke("--structured-output")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertTrue((self.root / "out" / "Q8_0" / "vivian" / "3_emotions" / "nested.wav").is_file())

    def test_dry_run_writes_manifest(self):
        self.write_matrix([self.job("one", "Hallo")])
        result = self.invoke("--dry-run")
        self.assertEqual(result.returncode, 0, result.stderr)
        summary = json.loads((self.root / "out" / "run_manifest.json").read_text())
        self.assertEqual(summary["jobs"][0]["status"], "planned")

    def test_reference_audio_content_changes_cache_key(self):
        reference = self.root / "voice.wav"
        reference.write_bytes(b"voice-a")
        job = self.job("one", "Hallo")
        job["voiceReference"] = str(reference)
        first = RUNNER_MODULE.job_key(job)
        reference.write_bytes(b"voice-b")
        second = RUNNER_MODULE.job_key(job)
        self.assertNotEqual(first, second)

    def test_duplicate_job_ids_are_rejected(self):
        self.write_matrix([self.job("same", "A"), self.job("same", "B")])
        result = self.invoke("--dry-run")
        self.assertEqual(result.returncode, 2)
        self.assertIn("Doppelte Job-ID", result.stderr)

    def test_corrupt_cached_audio_is_regenerated(self):
        self.write_matrix([self.job("one", "Hallo")])
        self.assertEqual(self.invoke().returncode, 0)
        cache_file = next((self.root / "cache").glob("*.wav"))
        cache_file.write_bytes(b"not a wav file")
        second = self.invoke()
        self.assertEqual(second.returncode, 0, second.stderr)
        summary = json.loads((self.root / "out" / "run_manifest.json").read_text())
        self.assertEqual(summary["jobs"][0]["status"], "generated")
        with __import__("wave").open(str(self.root / "out" / "one.wav"), "rb") as audio:
            self.assertGreater(audio.getnframes(), 0)

    def test_truncated_wav_is_rejected(self):
        import wave
        path = self.root / "truncated.wav"
        with wave.open(str(path), "wb") as audio:
            audio.setparams((1, 2, 24000, 100, "NONE", "not compressed"))
            audio.writeframes(b"\\x00\\x00" * 100)
        path.write_bytes(path.read_bytes()[:-40])
        with self.assertRaisesRegex(ValueError, "abgeschnitten"):
            RUNNER_MODULE.validate_audio(path, "wav")

    def test_backend_invalid_wav_is_rejected(self):
        self.write_matrix([self.job("bad_audio", "Hallo")])
        self.backend.write_text(
            "import json, pathlib, sys\\n"
            "job=json.load(sys.stdin)\\n"
            "pathlib.Path(job['output_path']).write_bytes(b'not a wav file')\\n",
            encoding="utf-8")
        result = self.invoke()
        self.assertEqual(result.returncode, 1)
        summary = json.loads((self.root / "out" / "run_manifest.json").read_text())
        self.assertEqual(summary["jobs"][0]["status"], "failed")

if __name__ == "__main__":
    unittest.main()
