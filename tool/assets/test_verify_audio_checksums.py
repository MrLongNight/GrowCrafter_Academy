#!/usr/bin/env python3
"""Unit tests for verify_audio_checksums.py."""
from __future__ import annotations

import hashlib
import io
import json
import sys
import tempfile
from contextlib import redirect_stdout
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from verify_audio_checksums import main, verify_audio_tree


class VerifyAudioChecksumsTest(unittest.TestCase):
    def test_repo_audio_tree_passes(self) -> None:
        audio_root = Path(__file__).resolve().parents[2] / "game_assets" / "audio"
        errors = verify_audio_tree(audio_root)
        self.assertEqual(errors, [])
        self.assertEqual(main(["--root", str(audio_root)]), 0)

    def test_summary_does_not_claim_per_file_license_verification(self) -> None:
        audio_root = Path(__file__).resolve().parents[2] / "game_assets" / "audio"
        output = io.StringIO()
        with redirect_stdout(output):
            self.assertEqual(main(["--root", str(audio_root)]), 0)
        self.assertIn("does not grant listening approval", output.getvalue())

    def test_corrupted_file_fails(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root / "sfx").mkdir(parents=True)
            (root / "sfx" / "ORIGINAL-MVP-SFX-LICENSE.txt").write_text("CC0")
            audio = root / "sfx" / "ui_click_oneshot_QA.ogg"
            audio.write_bytes(b"original-bytes")
            digest = hashlib.sha256(b"original-bytes").hexdigest()
            (root / "sfx" / "assets_meta.json").write_text(
                json.dumps({"audio": [{"file": audio.name, "sha256": digest, "status": "QA", "provenance": {"status": "verified", "source": "fixture", "source_url": "https://example.com/source", "creator": "test", "license": "CC0-1.0", "license_url": "https://creativecommons.org/publicdomain/zero/1.0/"}}]})
            )
            self.assertEqual(verify_audio_tree(root), [])

            audio.write_bytes(b"corrupted-bytes")
            errors = verify_audio_tree(root)
            self.assertEqual(len(errors), 1)
            self.assertIn("SHA-256 mismatch", errors[0])
            self.assertEqual(main(["--root", str(root)]), 1)

    def test_missing_file_and_license_fail(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root / "sfx").mkdir(parents=True)
            (root / "sfx" / "assets_meta.json").write_text(
                json.dumps(
                    {
                        "audio": [
                            {
                                "file": "missing.ogg",
                                "sha256": "0" * 64,
                            }
                        ]
                    }
                )
            )
            errors = verify_audio_tree(root)
            self.assertTrue(any("license file" in e for e in errors))
            self.assertTrue(any("Missing audio file" in e for e in errors))


    def test_missing_provenance_fails(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root / "sfx").mkdir(parents=True)
            (root / "sfx" / "ORIGINAL-MVP-SFX-LICENSE.txt").write_text("CC0")
            audio = root / "sfx" / "ui_click_oneshot_QA.ogg"
            audio.write_bytes(b"fixture")
            record = {"file": audio.name, "sha256": hashlib.sha256(b"fixture").hexdigest()}
            (root / "sfx" / "assets_meta.json").write_text(json.dumps({"audio": [record]}))
            self.assertTrue(any("missing per-file provenance" in e for e in verify_audio_tree(root)))

    def test_unresolved_provenance_cannot_be_ok(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root / "sfx").mkdir(parents=True)
            (root / "sfx" / "ORIGINAL-MVP-SFX-LICENSE.txt").write_text("CC0")
            audio = root / "sfx" / "unlicensed_OK.ogg"
            audio.write_bytes(b"fixture")
            record = {"file": audio.name, "sha256": hashlib.sha256(b"fixture").hexdigest(),
                      "status": "OK", "provenance": {"status": "unresolved"}}
            (root / "sfx" / "assets_meta.json").write_text(json.dumps({"audio": [record]}))
            self.assertTrue(any("cannot be approved" in e for e in verify_audio_tree(root)))

    def test_scene_audio_category_is_checksum_and_provenance_checked(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root / "sfx").mkdir(parents=True)
            (root / "sfx" / "ORIGINAL-MVP-SFX-LICENSE.txt").write_text("CC0")
            scene_dir = root / "scene-audio"
            scene_dir.mkdir()
            audio = scene_dir / "s03_roomtone_loop_QA.ogg"
            audio.write_bytes(b"scene-audio-fixture")
            record = {
                "file": audio.name,
                "sha256": hashlib.sha256(audio.read_bytes()).hexdigest(),
                "status": "QA",
                "provenance": {
                    "status": "verified", "source": "fixture",
                    "source_url": "https://example.com/source", "creator": "test",
                    "license": "CC0-1.0",
                    "license_url": "https://creativecommons.org/publicdomain/zero/1.0/",
                },
            }
            (scene_dir / "assets_meta.json").write_text(json.dumps({"audio": [record]}))
            self.assertEqual(verify_audio_tree(root), [])
            audio.write_bytes(b"tampered")
            self.assertTrue(any("SHA-256 mismatch" in e for e in verify_audio_tree(root)))

    def test_scene_audio_missing_provenance_fails(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root / "sfx").mkdir(parents=True)
            (root / "sfx" / "ORIGINAL-MVP-SFX-LICENSE.txt").write_text("CC0")
            scene_dir = root / "scene-audio"
            scene_dir.mkdir()
            audio = scene_dir / "roomtone_QA.ogg"
            audio.write_bytes(b"fixture")
            record = {"file": audio.name, "sha256": hashlib.sha256(b"fixture").hexdigest()}
            (scene_dir / "assets_meta.json").write_text(json.dumps({"audio": [record]}))
            self.assertTrue(any("missing per-file provenance" in e for e in verify_audio_tree(root)))


if __name__ == "__main__":
    unittest.main()
