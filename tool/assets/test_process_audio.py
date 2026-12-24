import hashlib
import tempfile
import unittest
from pathlib import Path

from process_audio import (
    AUDIO_PROCESSOR_VERSION,
    _audio_needs_processing,
    _audio_params_hash,
    _oneshot_gain_db,
    _select_audio_sources,
    parse_audio_source_name,
    process_file,
    process_root,
)


class OneShotGainTests(unittest.TestCase):
    def test_gain_targets_consistent_rms_without_exceeding_peak_ceiling(self):
        gain = _oneshot_gain_db(peak_dbfs=-12.0, mean_dbfs=-32.0)
        self.assertAlmostEqual(gain, 9.0)

    def test_transient_peak_limits_gain_even_when_rms_is_quiet(self):
        gain = _oneshot_gain_db(peak_dbfs=-2.0, mean_dbfs=-30.0)
        self.assertAlmostEqual(gain, -1.0)

    def test_quiet_source_gain_is_bounded(self):
        gain = _oneshot_gain_db(peak_dbfs=-40.0, mean_dbfs=-60.0)
        self.assertAlmostEqual(gain, 18.0)

    def test_silence_is_rejected(self):
        with self.assertRaisesRegex(ValueError, "komplette Stille"):
            _oneshot_gain_db(float("-inf"), float("-inf"))


class OneShotTrimmedRmsTests(unittest.TestCase):
    def test_rms_is_measured_from_trimmed_audio_before_gain_is_applied(self):
        from unittest.mock import patch

        with tempfile.TemporaryDirectory() as temp:
            folder = Path(temp)
            source = folder / "click__oneshot_NEW.wav"
            output = folder / "click_oneshot_QA.ogg"
            source.write_bytes(b"source")
            measured_paths = []
            commands = []

            def fake_run(args, check=True):
                commands.append(args)
                Path(args[-1]).write_bytes(b"intermediate-or-output")

            def fake_volume_stats(path):
                measured_paths.append(Path(path))
                return -12.0, -32.0, "trimmed statistics"

            with patch("process_audio._run", side_effect=fake_run), patch(
                "process_audio._volume_stats", side_effect=fake_volume_stats
            ):
                from process_audio import _run_ffmpeg
                _run_ffmpeg(source, output, "oneshot", 1)

            self.assertEqual(len(commands), 2)
            self.assertIn("silenceremove", commands[0][commands[0].index("-af") + 1])
            self.assertEqual(measured_paths, [Path(commands[0][-1])])
            self.assertNotEqual(measured_paths[0], source)
            self.assertIn("volume=9.00dB", commands[1][commands[1].index("-af") + 1])
            self.assertEqual(commands[1][commands[1].index("-i") + 1], str(measured_paths[0]))
            self.assertTrue(output.is_file())
            self.assertFalse(measured_paths[0].exists())


class AudioIncrementalTests(unittest.TestCase):
    def test_audio_ledger_skips_only_matching_source_version_params_and_output(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp) / "game_assets"
            folder = root / "audio" / "music"
            folder.mkdir(parents=True)
            source = folder / "ambient__loop_NEW.wav"
            source.write_bytes(b"source-v1")
            output = folder / "ambient__loop_QA.ogg"
            output.write_bytes(b"qa-output")
            info = {"name": "ambient", "kind": "loop", "ext": "wav"}
            digest = hashlib.sha256(source.read_bytes()).hexdigest()
            ledger = {"sources": {
                "audio/music/ambient__loop_NEW.wav": {
                    "sha256": digest,
                    "processor_version": f"audio-{AUDIO_PROCESSOR_VERSION}",
                    "params_hash": _audio_params_hash(info, source),
                    "outputs": ["audio/music/ambient__loop_QA.ogg"],
                    "status": "QA",
                }
            }}

            self.assertFalse(_audio_needs_processing(source, root, info, ledger))

            source.write_bytes(b"source-v2")
            self.assertTrue(_audio_needs_processing(source, root, info, ledger))

    def test_audio_ledger_reprocesses_when_output_is_missing_or_failed(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp) / "game_assets"
            folder = root / "audio"
            folder.mkdir(parents=True)
            source = folder / "click__oneshot_NEW.wav"
            source.write_bytes(b"source")
            info = {"name": "click", "kind": "oneshot", "ext": "wav"}
            digest = hashlib.sha256(source.read_bytes()).hexdigest()
            ledger = {"sources": {
                "audio/click__oneshot_NEW.wav": {
                    "sha256": digest,
                    "processor_version": f"audio-{AUDIO_PROCESSOR_VERSION}",
                    "params_hash": _audio_params_hash(info, source),
                    "outputs": ["audio/click__oneshot_QA.ogg"],
                    "status": "QA",
                }
            }}

            self.assertTrue(_audio_needs_processing(source, root, info, ledger))
            (folder / "click__oneshot_QA.ogg").write_bytes(b"qa")
            self.assertFalse(_audio_needs_processing(source, root, info, ledger))
            fail_path = folder / "click__oneshot_FAIL.ogg"
            fail_path.write_bytes(b"fail")
            self.assertTrue(_audio_needs_processing(source, root, info, ledger))
            fail_path.unlink()
            ledger["sources"]["audio/click__oneshot_NEW.wav"]["status"] = "FAIL"
            self.assertTrue(_audio_needs_processing(source, root, info, ledger))

    def test_audio_selector_rejects_bare_name_in_multiple_scenes(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp) / "game_assets"
            first = root / "scenes" / "growshop" / "audio" / "fan__loop_NEW.wav"
            second = root / "scenes" / "wohnzimmer" / "audio" / "fan__loop_NEW.wav"
            first.parent.mkdir(parents=True)
            second.parent.mkdir(parents=True)
            first.write_bytes(b"one")
            second.write_bytes(b"two")
            with self.assertRaisesRegex(ValueError, "ambiguous across scenes"):
                _select_audio_sources(root, [first, second], ["fan"])

    def test_audio_processing_does_not_replace_malformed_shared_metadata(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp) / "game_assets"
            folder = root / "audio"
            folder.mkdir(parents=True)
            source = folder / "click__oneshot_NEW.wav"
            source.write_bytes(b"source")
            meta = folder / "assets_meta.json"
            meta.write_text("{ invalid json", encoding="utf-8")
            with self.assertRaisesRegex(ValueError, "Cannot read audio metadata"):
                process_root(root)
            self.assertEqual(meta.read_text(encoding="utf-8"), "{ invalid json")

    def test_legacy_audio_output_seeds_hash_ledger_without_rerendering(self):
        import json
        from unittest.mock import patch
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp) / "game_assets"
            folder = root / "audio" / "music"
            folder.mkdir(parents=True)
            source = folder / "ambient__loop_NEW.wav"
            source.write_bytes(b"existing-source")
            output = folder / "ambient__loop_QA.ogg"
            output.write_bytes(b"existing-qa")
            output_hash = hashlib.sha256(output.read_bytes()).hexdigest()
            (folder / "assets_meta.json").write_text(json.dumps({
                "audio": [{"file": output.name, "status": "QA", "sha256": output_hash}]
            }), encoding="utf-8")
            result_path = Path(temp) / "build" / "audio_process_result.json"

            with patch("process_audio.process_file") as process:
                process_root(root, result_file=result_path)
                process.assert_not_called()

            ledger = json.loads((root / "_state" / "processed_sources.json").read_text(encoding="utf-8"))
            entry = ledger["sources"]["audio/music/ambient__loop_NEW.wav"]
            self.assertEqual(entry["sha256"], hashlib.sha256(source.read_bytes()).hexdigest())
            self.assertEqual(entry["output_sha256"], output_hash)
            result = json.loads(result_path.read_text(encoding="utf-8"))
            self.assertEqual(result["skipped"], 1)
            self.assertTrue(any("legacy" in warning.lower() for warning in result["warnings"]))

    def test_audio_process_result_records_qa_failures_for_final_gate(self):
        from unittest.mock import patch
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp) / "game_assets"
            folder = root / "audio"
            folder.mkdir(parents=True)
            source = folder / "click__oneshot_NEW.wav"
            source.write_bytes(b"source")
            result_path = Path(temp) / "build" / "audio_process_result.json"
            failed_output = folder / "click__oneshot_FAIL.ogg"

            def fake_process_file(_source):
                failed_output.write_bytes(b"fail")
                return failed_output, {"file": failed_output.name, "status": "FAIL"}, "decode failed"

            with patch("process_audio.process_file", side_effect=fake_process_file):
                process_root(root, result_file=result_path)

            result = __import__("json").loads(result_path.read_text(encoding="utf-8"))
            self.assertEqual(len(result["failed_sources"]), 1)
            self.assertIn("decode failed", result["failed_sources"][0]["error"])

    def test_audio_force_requires_explicit_selector(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp) / "game_assets"
            root.mkdir()
            with self.assertRaisesRegex(ValueError, "explicit audio selector"):
                process_root(root, force=True)

    def test_radio_track_is_parsed_as_full_track_not_loop(self):
        info = parse_audio_source_name("station_jazz__track_NEW.mp3")
        self.assertEqual(info, {"name": "station_jazz", "kind": "track", "ext": "mp3"})

    def test_full_music_track_skips_loop_boundary_check(self):
        from unittest.mock import patch
        with tempfile.TemporaryDirectory() as temp:
            folder = Path(temp) / "game_assets" / "audio" / "music"
            folder.mkdir(parents=True)
            source = folder / "station_jazz__track_NEW.mp3"
            source.write_bytes(b"source")
            output = folder / "station_jazz_track_QA.ogg"

            def fake_encode(_source, target, _kind, _channels, _loudness):
                target.write_bytes(b"encoded ogg")

            with patch("process_audio._probe", return_value=({"channels": 2}, 240.0)), \
                 patch("process_audio._run_ffmpeg", side_effect=fake_encode), \
                 patch("process_audio._apply_peak_headroom", return_value=(-2.0, -18.0, 0.0)), \
                 patch("process_audio._loop_boundary_check") as boundary:
                result, record, error = process_file(source)

            self.assertEqual(result, output)
            self.assertIsNone(error)
            self.assertEqual(record["status"], "QA")
            self.assertIsNone(record["loop_boundary_checked"])
            boundary.assert_not_called()


if __name__ == "__main__":
    unittest.main()
