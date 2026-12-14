import hashlib
import tempfile
import unittest
from pathlib import Path

from process_audio import (
    AUDIO_PROCESSOR_VERSION,
    _audio_needs_processing,
    _audio_params_hash,
    _select_audio_sources,
    process_root,
)


class AudioIncrementalTests(unittest.TestCase):
    def test_audio_ledger_skips_only_matching_source_version_params_and_output(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp) / "game_assets"
            folder = root / "audio" / "music"
            folder.mkdir(parents=True)
            source = folder / "ambient_loop_NEW.wav"
            source.write_bytes(b"source-v1")
            output = folder / "ambient_loop_QA.ogg"
            output.write_bytes(b"qa-output")
            info = {"name": "ambient", "kind": "loop", "ext": "wav"}
            digest = hashlib.sha256(source.read_bytes()).hexdigest()
            ledger = {"sources": {
                "audio/music/ambient_loop_NEW.wav": {
                    "sha256": digest,
                    "processor_version": AUDIO_PROCESSOR_VERSION,
                    "params_hash": _audio_params_hash(info, source),
                    "outputs": ["audio/music/ambient_loop_QA.ogg"],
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
            source = folder / "click_oneshot_NEW.wav"
            source.write_bytes(b"source")
            info = {"name": "click", "kind": "oneshot", "ext": "wav"}
            digest = hashlib.sha256(source.read_bytes()).hexdigest()
            ledger = {"sources": {
                "audio/click_oneshot_NEW.wav": {
                    "sha256": digest,
                    "processor_version": AUDIO_PROCESSOR_VERSION,
                    "params_hash": _audio_params_hash(info, source),
                    "outputs": ["audio/click_oneshot_QA.ogg"],
                    "status": "QA",
                }
            }}

            self.assertTrue(_audio_needs_processing(source, root, info, ledger))
            (folder / "click_oneshot_QA.ogg").write_bytes(b"qa")
            self.assertFalse(_audio_needs_processing(source, root, info, ledger))
            (folder / "click_oneshot_FAIL.ogg").write_bytes(b"fail")
            self.assertTrue(_audio_needs_processing(source, root, info, ledger))

    def test_audio_selector_rejects_bare_name_in_multiple_scenes(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp) / "game_assets"
            first = root / "scenes" / "growshop" / "audio" / "fan_loop_NEW.wav"
            second = root / "scenes" / "wohnzimmer" / "audio" / "fan_loop_NEW.wav"
            first.parent.mkdir(parents=True)
            second.parent.mkdir(parents=True)
            first.write_bytes(b"one")
            second.write_bytes(b"two")
            with self.assertRaisesRegex(ValueError, "ambiguous across scenes"):
                _select_audio_sources(root, [first, second], ["fan"])

    def test_audio_force_requires_explicit_selector(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp) / "game_assets"
            root.mkdir()
            with self.assertRaisesRegex(ValueError, "explicit audio selector"):
                process_root(root, force=True)


if __name__ == "__main__":
    unittest.main()
