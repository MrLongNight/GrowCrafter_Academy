"""Tests for explicit QA-to-OK approvals and metadata synchronization."""
import json
import tempfile
import unittest
from pathlib import Path

from approve import approve_files, _resolve_files


class ApprovalTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.root = Path(self.temp.name) / "game_assets"
        self.folder = self.root / "scenes" / "S01_growshop" / "l2_dynamic"
        self.folder.mkdir(parents=True)
        self.qa = self.folder / "fan_trans_QA.webp"
        self.qa.write_bytes(b"qa-frame")
        (self.folder / "assets_meta.json").write_text(json.dumps({
            "assets": [{
                "file": "fan_trans_QA.webp",
                "status": "QA",
                "sequence": {"id": "fan", "row": 1, "fps": 6},
                "integration_resolved": {"layout": "single_sequence"}
            }]
        }), encoding="utf-8")

    def tearDown(self):
        self.temp.cleanup()

    def test_approval_renames_file_and_updates_metadata(self):
        result = approve_files(
            self.root, ["scenes/S01_growshop/l2_dynamic/fan_trans_QA.webp"],
            approved_at="2026-12-13T23:00:00+01:00"
        )
        ok = self.folder / "fan_trans_OK.webp"
        self.assertTrue(ok.is_file())
        self.assertFalse(self.qa.exists())
        self.assertEqual(result["approved"], 1)
        meta = json.loads((self.folder / "assets_meta.json").read_text())
        record = meta["assets"][0]
        self.assertEqual(record["file"], ok.name)
        self.assertEqual(record["status"], "OK")
        self.assertEqual(record["approval"], "approved")
        self.assertEqual(record["approved_at"], "2026-12-13T23:00:00+01:00")
        self.assertEqual(record["sequence"]["fps"], 6)

    def test_scene_asset_selector_resolves_grouped_loop_frame(self):
        grouped = self.folder / "fan_trans_g01_f01_QA.webp"
        grouped.write_bytes(b"grouped-qa-frame")

        resolved = _resolve_files(self.root, None, "S01_growshop", "fan")

        self.assertEqual(resolved, [grouped])

    def test_existing_ok_file_is_not_overwritten(self):
        ok = self.folder / "fan_trans_OK.webp"
        ok.write_bytes(b"existing-approved-frame")
        with self.assertRaisesRegex(FileExistsError, "already exists"):
            approve_files(self.root, ["scenes/S01_growshop/l2_dynamic/fan_trans_QA.webp"])
        self.assertEqual(ok.read_bytes(), b"existing-approved-frame")
        self.assertTrue(self.qa.is_file())

    def test_missing_metadata_record_rejects_approval(self):
        (self.folder / "assets_meta.json").write_text('{"assets":[]}', encoding="utf-8")
        with self.assertRaisesRegex(ValueError, "metadata record"):
            approve_files(self.root, ["scenes/S01_growshop/l2_dynamic/fan_trans_QA.webp"])
        self.assertTrue(self.qa.is_file())


if __name__ == "__main__":
    unittest.main()
