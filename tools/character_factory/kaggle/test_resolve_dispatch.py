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
        with self.assertRaises(ValueError) as ctx:
            resolve_dispatch(
                event_name="workflow_dispatch",
                env={
                    "INPUT_MODE": "cleanup_and_face",
                    "INPUT_SOURCE_RUN_ID": "",
                    "INPUT_INPUT_IMAGE": "game_assets/source/characters/c07_frau_dutt_bomberjacke/apose.jpg",
                },
                queue_path=self.queue,
                repo_root=self.root,
            )
        self.assertIn("source_run_id", str(ctx.exception))

    def test_input_image_is_required_without_test_face_fallback(self) -> None:
        env = {
            "INPUT_MODE": "cleanup_and_face",
            "INPUT_CHARACTER_ID": "c07_frau_dutt_bomberjacke",
            "INPUT_SOURCE_RUN_ID": "123456",
        }
        with self.assertRaises(ValueError) as ctx:
            resolve_dispatch(event_name="workflow_dispatch", env=env, queue_path=self.queue, repo_root=self.root)
        self.assertIn("input_image", str(ctx.exception))

        self.queue.write_text(
            json.dumps(
                {
                    "schemaVersion": 1,
                    "activeRequest": {
                        "requestId": "req-no-image",
                        "characterId": "c07_frau_dutt_bomberjacke",
                        "mode": "cleanup_and_face",
                        "sourceRunId": "123456",
                        "enabled": True,
                    },
                }
            ),
            encoding="utf-8",
        )
        with self.assertRaises(ValueError) as ctx:
            resolve_dispatch(event_name="push", env={}, queue_path=self.queue, repo_root=self.root)
        self.assertIn("input_image", str(ctx.exception))

    def test_target_height_and_yaw_defaults_per_character(self) -> None:
        expectations = {
            "c01_spieler_hoodie": ("1.8", "0"),
            "c02_handwerker_flanell": ("1.8", "0"),
            "c07_frau_dutt_bomberjacke": ("1.68", "0"),
            "c09_frau_parka_cargo": ("1.68", "0"),
        }
        for char_id, (height, yaw) in expectations.items():
            env = {
                "INPUT_MODE": "cleanup_and_face",
                "INPUT_CHARACTER_ID": char_id,
                "INPUT_INPUT_IMAGE": "game_assets/source/characters/c07_frau_dutt_bomberjacke/apose.jpg",
                "INPUT_SOURCE_RUN_ID": "123456",
            }
            res = resolve_dispatch(event_name="workflow_dispatch", env=env, queue_path=self.queue, repo_root=self.root)
            self.assertEqual(res["target_height"], height, char_id)
            self.assertEqual(res["yaw_deg"], yaw, char_id)

    def test_queue_target_height_and_yaw_override(self) -> None:
        self.queue.write_text(
            json.dumps(
                {
                    "schemaVersion": 1,
                    "activeRequest": {
                        "requestId": "req-c07",
                        "characterId": "c07_frau_dutt_bomberjacke",
                        "mode": "cleanup_and_face",
                        "inputImage": "game_assets/source/characters/c07_frau_dutt_bomberjacke/apose.jpg",
                        "sourceRunId": "123456",
                        "targetHeight": 1.70,
                        "yawDeg": -8,
                        "enabled": True,
                    },
                }
            ),
            encoding="utf-8",
        )
        res = resolve_dispatch(event_name="push", env={}, queue_path=self.queue, repo_root=self.root)
        self.assertEqual(res["target_height"], "1.7")
        self.assertEqual(res["yaw_deg"], "-8")

    def test_invalid_target_height_or_yaw_rejected(self) -> None:
        base = {
            "INPUT_MODE": "cleanup_and_face",
            "INPUT_CHARACTER_ID": "c07_frau_dutt_bomberjacke",
            "INPUT_INPUT_IMAGE": "game_assets/source/characters/c07_frau_dutt_bomberjacke/apose.jpg",
            "INPUT_SOURCE_RUN_ID": "123456",
        }
        for bad_height in ("0", "-1", "9", "abc"):
            with self.assertRaises(ValueError):
                resolve_dispatch(
                    event_name="workflow_dispatch",
                    env={**base, "INPUT_TARGET_HEIGHT": bad_height},
                    queue_path=self.queue,
                    repo_root=self.root,
                )
        with self.assertRaises(ValueError):
            resolve_dispatch(
                event_name="workflow_dispatch",
                env={**base, "INPUT_YAW_DEG": "361"},
                queue_path=self.queue,
                repo_root=self.root,
            )

    def test_face_image_optional_from_queue_and_dispatch(self) -> None:
        portrait = self.root / "game_assets/source/characters/c07_frau_dutt_bomberjacke/face.png"
        portrait.write_bytes(b"\x89PNG")
        portrait_rel = "game_assets/source/characters/c07_frau_dutt_bomberjacke/face.png"
        base_queue = {
            "requestId": "req-face",
            "characterId": "c07_frau_dutt_bomberjacke",
            "mode": "cleanup_and_face",
            "inputImage": "game_assets/source/characters/c07_frau_dutt_bomberjacke/apose.jpg",
            "sourceRunId": "123456",
            "enabled": True,
        }
        self.queue.write_text(
            json.dumps({"schemaVersion": 1, "activeRequest": {**base_queue, "faceImage": portrait_rel}}),
            encoding="utf-8",
        )
        res = resolve_dispatch(event_name="push", env={}, queue_path=self.queue, repo_root=self.root)
        self.assertEqual(res["face_image"], portrait_rel)

        env = {
            "INPUT_MODE": "cleanup_and_face",
            "INPUT_CHARACTER_ID": "c07_frau_dutt_bomberjacke",
            "INPUT_INPUT_IMAGE": "game_assets/source/characters/c07_frau_dutt_bomberjacke/apose.jpg",
            "INPUT_SOURCE_RUN_ID": "123456",
            "INPUT_FACE_IMAGE": portrait_rel,
        }
        res2 = resolve_dispatch(event_name="workflow_dispatch", env=env, queue_path=self.queue, repo_root=self.root)
        self.assertEqual(res2["face_image"], portrait_rel)
        res3 = resolve_dispatch(
            event_name="workflow_dispatch",
            env={k: v for k, v in env.items() if k != "INPUT_FACE_IMAGE"},
            queue_path=self.queue,
            repo_root=self.root,
        )
        self.assertEqual(res3["face_image"], "")

        # Missing file and unsupported extension are rejected.
        self.queue.write_text(
            json.dumps({"schemaVersion": 1, "activeRequest": {**base_queue, "faceImage": "missing/face.png"}}),
            encoding="utf-8",
        )
        with self.assertRaises(ValueError) as ctx:
            resolve_dispatch(event_name="push", env={}, queue_path=self.queue, repo_root=self.root)
        self.assertIn("faceImage", str(ctx.exception))
        self.queue.write_text(
            json.dumps({"schemaVersion": 1, "activeRequest": {**base_queue, "faceImage": "game_assets/source/characters/c07_frau_dutt_bomberjacke/apose.jpg.bmp"}}),
            encoding="utf-8",
        )
        with self.assertRaises(ValueError):
            resolve_dispatch(event_name="push", env={}, queue_path=self.queue, repo_root=self.root)

    def test_body_type_defaults_to_humanoid(self) -> None:
        env = {
            "INPUT_MODE": "full_character",
            "INPUT_CHARACTER_ID": "c07_frau_dutt_bomberjacke",
            "INPUT_INPUT_IMAGE": "game_assets/source/characters/c07_frau_dutt_bomberjacke/apose.jpg",
        }
        res = resolve_dispatch(event_name="workflow_dispatch", env=env, queue_path=self.queue, repo_root=self.root)
        self.assertEqual(res["body_type"], "humanoid")
        self.assertEqual(res["should_run"], "true")

    def test_body_type_quadruped_blocked_for_any_character(self) -> None:
        env = {
            "INPUT_MODE": "full_character",
            "INPUT_CHARACTER_ID": "c11_hund",
            "INPUT_BODY_TYPE": "quadruped",
            "INPUT_INPUT_IMAGE": "game_assets/source/characters/c07_frau_dutt_bomberjacke/apose.jpg",
        }
        with self.assertRaises(ValueError) as ctx:
            resolve_dispatch(event_name="workflow_dispatch", env=env, queue_path=self.queue, repo_root=self.root)
        self.assertIn("quadruped", str(ctx.exception))
        self.assertIn("c11_hund", str(ctx.exception))

    def test_body_type_invalid_rejected(self) -> None:
        env = {
            "INPUT_MODE": "full_character",
            "INPUT_CHARACTER_ID": "c07_frau_dutt_bomberjacke",
            "INPUT_BODY_TYPE": "bird",
            "INPUT_INPUT_IMAGE": "game_assets/source/characters/c07_frau_dutt_bomberjacke/apose.jpg",
        }
        with self.assertRaises(ValueError) as ctx:
            resolve_dispatch(event_name="workflow_dispatch", env=env, queue_path=self.queue, repo_root=self.root)
        self.assertIn("bodyType", str(ctx.exception))

    def test_queue_body_type_quadruped_blocked(self) -> None:
        self.queue.write_text(
            json.dumps(
                {
                    "schemaVersion": 1,
                    "activeRequest": {
                        "requestId": "req-quad",
                        "characterId": "c11_hund",
                        "bodyType": "quadruped",
                        "mode": "full_character",
                        "inputImage": "game_assets/source/characters/c07_frau_dutt_bomberjacke/apose.jpg",
                        "enabled": True,
                    },
                }
            ),
            encoding="utf-8",
        )
        with self.assertRaises(ValueError) as ctx:
            resolve_dispatch(event_name="push", env={}, queue_path=self.queue, repo_root=self.root)
        self.assertIn("quadruped", str(ctx.exception))


if __name__ == "__main__":
    unittest.main()
