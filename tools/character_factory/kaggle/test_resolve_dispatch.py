#!/usr/bin/env python3
"""Unit tests for tools/character_factory/kaggle/resolve_dispatch.py."""

from __future__ import annotations

import json
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from resolve_dispatch import resolve_dispatch  # noqa: E402


class TestResolveDispatch(unittest.TestCase):
    def setUp(self) -> None:
        self._tmp = tempfile.TemporaryDirectory()
        self.root = Path(self._tmp.name)
        img = self.root / "game_assets/source/characters/c07_frau_dutt_bomberjacke/apose.jpg"
        img.parent.mkdir(parents=True, exist_ok=True)
        img.write_bytes(b"\xff\xd8\xff\xe0")
        c01 = self.root / "game_assets/source/characters/test/apose.png"
        c01.parent.mkdir(parents=True, exist_ok=True)
        c01.write_bytes(b"\x89PNG")
        self.queue = self.root / "dispatch_queue.json"

    def tearDown(self) -> None:
        self._tmp.cleanup()

    def test_push_disabled_skips(self) -> None:
        self.queue.write_text(
            json.dumps({"schemaVersion": 1, "activeRequest": {"enabled": False, "mode": "cleanup_and_face"}}),
            encoding="utf-8",
        )
        res = resolve_dispatch(event_name="push", env={}, queue_path=self.queue, repo_root=self.root)
        self.assertEqual(res["should_run"], "false")

    def test_push_enabled_char15f(self) -> None:
        self.queue.write_text(
            json.dumps(
                {
                    "schemaVersion": 1,
                    "activeRequest": {
                        "requestId": "char-15f-c01-face-v1",
                        "taskId": "CHAR-15F",
                        "characterId": "c01_spieler_hoodie",
                        "mode": "cleanup_and_face",
                        "inputImage": "game_assets/source/characters/test/apose.png",
                        "sourceRunId": "52791613073",
                        "faceCrop": "660,240,840,410",
                        "enabled": True,
                    },
                }
            ),
            encoding="utf-8",
        )
        res = resolve_dispatch(event_name="push", env={}, queue_path=self.queue, repo_root=self.root)
        self.assertEqual(res["should_run"], "true")
        self.assertEqual(res["mode"], "cleanup_and_face")
        self.assertEqual(res["source_run_id"], "52791613073")
        self.assertEqual(res["raw_artifact_name"], "char-15c-trellis2-output")
        self.assertEqual(res["clean_artifact_name"], "char-clean-c01_spieler_hoodie")

    def test_workflow_dispatch_full_character_c07(self) -> None:
        env = {
            "INPUT_MODE": "full_character",
            "INPUT_CHARACTER_ID": "c07_frau_dutt_bomberjacke",
            "INPUT_INPUT_IMAGE": "game_assets/source/characters/c07_frau_dutt_bomberjacke/apose.jpg",
            "INPUT_FACE_CROP": "auto",
        }
        res = resolve_dispatch(event_name="workflow_dispatch", env=env, queue_path=self.queue, repo_root=self.root)
        self.assertEqual(res["should_run"], "true")
        self.assertEqual(res["dataset_slug"], "gca-char-c07-input")
        self.assertEqual(res["kernel_slug"], "gca-char-c07-trellis2")
        self.assertEqual(res["raw_artifact_name"], "char-c07-trellis2-output")
        self.assertEqual(res["clean_artifact_name"], "char-clean-c07_frau_dutt_bomberjacke")

    def test_cat_quadruped_blocked(self) -> None:
        env = {
            "INPUT_MODE": "full_character",
            "INPUT_CHARACTER_ID": "c10_katze_orange",
            "INPUT_INPUT_IMAGE": "game_assets/source/characters/c10_katze_orange/apose.png",
        }
        with self.assertRaises(ValueError) as ctx:
            resolve_dispatch(event_name="workflow_dispatch", env=env, queue_path=self.queue, repo_root=self.root)
        self.assertIn("c10_katze", str(ctx.exception))

    def test_invalid_mode_and_missing_source_run_id(self) -> None:
        with self.assertRaises(ValueError):
            resolve_dispatch(
                event_name="workflow_dispatch",
                env={"INPUT_MODE": "bogus_mode"},
                queue_path=self.queue,
                repo_root=self.root,
            )
        with self.assertRaises(ValueError):
            resolve_dispatch(
                event_name="workflow_dispatch",
                env={"INPUT_MODE": "cleanup_and_face", "INPUT_SOURCE_RUN_ID": ""},
                queue_path=self.queue,
                repo_root=self.root,
            )


if __name__ == "__main__":
    unittest.main()
