import json
import tempfile
import unittest
from pathlib import Path

from audit_manifest_filenames import audit_folder


class ManifestFilenameAuditTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.asset_dir = Path(self.temp.name)
        self.manifest = self.asset_dir / "manifest.json"

    def write_manifest(self, assets):
        self.manifest.write_text(
            json.dumps({"assets": assets}), encoding="utf-8"
        )

    def touch(self, name):
        (self.asset_dir / name).write_bytes(b"")

    def test_exact_manifest_match_passes(self):
        self.write_manifest([
            {"id": "soil", "filename": "soil.jpg"},
            {"id": "lamp", "source_filename": "lamp.png"},
        ])
        self.touch("soil.jpg")
        self.touch("lamp.png")

        result = audit_folder(self.asset_dir, self.manifest)

        self.assertTrue(result["ok"])
        self.assertEqual(result["expected_count"], 2)
        self.assertEqual(result["actual_count"], 2)

    def test_timestamp_upload_is_reported(self):
        self.write_manifest([{"id": "soil", "filename": "soil.jpg"}])
        self.touch("1797373678338.jpg")

        result = audit_folder(self.asset_dir, self.manifest)

        self.assertFalse(result["ok"])
        self.assertEqual(
            result["timestamp_filenames"], ["1797373678338.jpg"]
        )
        self.assertEqual(result["missing_files"], ["soil.jpg"])
        self.assertEqual(
            result["unexpected_files"], ["1797373678338.jpg"]
        )

    def test_missing_and_unexpected_files_are_separated(self):
        self.write_manifest([
            {"id": "a", "repo_target_path": "assets/a.png"},
            {"id": "b", "drive_filename": "folder/b.jpg"},
        ])
        self.touch("a.png")
        self.touch("extra.jpeg")

        result = audit_folder(self.asset_dir, self.manifest)

        self.assertEqual(result["missing_files"], ["b.jpg"])
        self.assertEqual(result["unexpected_files"], ["extra.jpeg"])

    def test_timestamp_pattern_is_anchored(self):
        self.write_manifest([])
        for name in ("123.PNG", "42.jpg.bak", "x123.jpg", "123.jpeg"):
            self.touch(name)

        result = audit_folder(self.asset_dir, self.manifest)

        self.assertEqual(result["timestamp_filenames"], ["123.PNG"])

    def test_manifest_entries_without_filename_are_reported(self):
        self.write_manifest([{"id": "nameless"}])

        result = audit_folder(self.asset_dir, self.manifest)

        self.assertEqual(
            result["manifest_entries_without_filename"], ["nameless"]
        )

    def test_invalid_manifest_shape_is_rejected(self):
        self.manifest.write_text('{"items": []}', encoding="utf-8")

        with self.assertRaisesRegex(ValueError, "assets"):
            audit_folder(self.asset_dir, self.manifest)


if __name__ == "__main__":
    unittest.main()
