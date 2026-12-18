import json
import tempfile
import unittest
import zipfile
from pathlib import Path

from import_kenney_footsteps import (
    attach_provenance,
    import_archive,
    normalize_license_bytes,
)


class KenneyFootstepImportTests(unittest.TestCase):
    def _archive(self, root: Path, license_bytes: bytes | None = None) -> Path:
        archive = root / "kenney.zip"
        with zipfile.ZipFile(archive, "w") as pack:
            pack.writestr(
                "License.txt",
                license_bytes
                if license_bytes is not None
                else b"License: Creative Commons Zero (CC0)\n",
            )
            for surface in ("concrete", "wood", "grass"):
                for index in range(5):
                    pack.writestr(
                        f"Audio/footstep_{surface}_{index:03d}.ogg",
                        f"source-{surface}-{index}".encode(),
                    )
        return archive

    def test_normalizes_tabs_spaces_bom_and_windows_line_endings(self):
        raw = b"\xef\xbb\xbfCC0 License\t  \r\nSecond line \t\r\n\t \r\n"
        normalized = normalize_license_bytes(raw)
        self.assertEqual(normalized, b"CC0 License\nSecond line\n\n")
        self.assertFalse(any(line.endswith((b" ", b"\t")) for line in normalized.splitlines()))

    def test_imports_only_fifteen_surface_footsteps_with_source_hashes(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            output = root / "sfx"
            manifest = import_archive(
                self._archive(root, b"CC0 License\t  \r\n"), output
            )

            self.assertEqual(len(manifest["assets"]), 15)
            self.assertEqual(manifest["license"], "CC0-1.0")
            license_path = output / "KENNEY-IMPACT-SOUNDS-LICENSE.txt"
            self.assertTrue(license_path.is_file())
            self.assertEqual(license_path.read_bytes(), b"CC0 License\n")
            self.assertNotEqual(
                manifest["license_sha256"], manifest["original_license_sha256"]
            )
            self.assertTrue((output / "footstep_wood_006__oneshot_NEW.ogg").is_file())
            self.assertFalse((output / "impactGlass_light_000__oneshot_NEW.ogg").exists())
            saved = json.loads((output / "kenney_impact_footsteps_sources.json").read_text())
            self.assertEqual(saved["archive_sha256"], manifest["archive_sha256"])
            self.assertEqual(len({item["source_sha256"] for item in saved["assets"]}), 15)

    def test_rejects_archive_without_cc0_license_evidence(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            archive = root / "bad.zip"
            with zipfile.ZipFile(archive, "w") as pack:
                pack.writestr("License.txt", "All rights reserved")
            with self.assertRaisesRegex(ValueError, "does not explicitly identify CC0"):
                import_archive(archive, root / "sfx")

    def test_attaches_provenance_only_to_qa_records(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            output = root / "sfx"
            manifest = import_archive(self._archive(root), output)
            records = [
                {"file": asset["qa_file"], "status": "QA", "sha256": "a" * 64}
                for asset in manifest["assets"]
            ]
            (output / "assets_meta.json").write_text(json.dumps({"audio": records}))
            self.assertEqual(attach_provenance(output), 15)
            updated = json.loads((output / "assets_meta.json").read_text())
            self.assertTrue(all(item["provenance"]["status"] == "verified" for item in updated["audio"]))
            self.assertTrue(all(item["status"] == "QA" for item in updated["audio"]))


if __name__ == "__main__":
    unittest.main()
