"""Regression tests for recursive Drive ingestion and hash-first source resolution."""
import tempfile
import unittest
from types import SimpleNamespace
from unittest.mock import Mock, patch
from pathlib import Path

from sync_drive_transfer import (
    _gdown,
    _iter_drive_files,
    _write_download_file,
    resolve_transfer_target,
)


class FakeResponse:
    def __init__(self, payload):
        self.payload = payload

    def raise_for_status(self):
        return None

    def json(self):
        return self.payload


class FakeSession:
    def __init__(self, pages):
        self.pages = pages
        self.calls = []

    def get(self, url, params=None, headers=None, timeout=None):
        key = (params.get("q"), params.get("pageToken"))
        self.calls.append(key)
        return FakeResponse(self.pages[key])


class DriveImportTests(unittest.TestCase):
    def test_gdown_uses_supported_download_folder_arguments(self):
        downloader = Mock(return_value=["manifest.json", "summary.md"])
        fake_gdown = SimpleNamespace(download_folder=downloader)
        with tempfile.TemporaryDirectory() as temp, patch.dict("sys.modules", {"gdown": fake_gdown}):
            count = _gdown("public-folder-id", Path(temp))
        self.assertEqual(count, 2)
        self.assertEqual(downloader.call_args.kwargs["use_cookies"], False)
        self.assertEqual(downloader.call_args.kwargs["retries"], 3)
        self.assertTrue(downloader.call_args.kwargs["remaining_ok"])

    def test_hash_match_precedes_same_filename_fallback(self):
        with tempfile.TemporaryDirectory() as temp:
            source = Path(temp) / "same.png"
            source.write_bytes(b"second-version")
            import hashlib
            digest = hashlib.sha256(b"second-version").hexdigest()
            mapping = {
                "same.png": "game_assets/scenes/S01_growshop/old__full__raw_NEW.png",
                f"sha256:{digest}": "game_assets/scenes/S03_wohnzimmer/new__full__raw_NEW.png",
            }
            self.assertEqual(
                resolve_transfer_target(mapping, source),
                "game_assets/scenes/S03_wohnzimmer/new__full__raw_NEW.png",
            )

    def test_recursive_listing_preserves_nested_relative_paths_and_paginates(self):
        pages = {
            ("'root' in parents and trashed = false", None): {
                "files": [
                    {"id": "folder-a", "name": "Wohnzimmer", "mimeType": "application/vnd.google-apps.folder"},
                    {"id": "root-image", "name": "same.png", "mimeType": "image/png"},
                ],
                "nextPageToken": "root-page-2",
            },
            ("'root' in parents and trashed = false", "root-page-2"): {
                "files": [{"id": "root-second", "name": "second.png", "mimeType": "image/png"}]
            },
            ("'folder-a' in parents and trashed = false", None): {
                "files": [{"id": "nested-image", "name": "same.png", "mimeType": "image/png"}]
            },
        }
        session = FakeSession(pages)
        files = list(_iter_drive_files(session, "root", "test-token"))
        paths = {relative.as_posix() for _, relative in files}
        self.assertEqual(paths, {"same.png", "second.png", "Wohnzimmer/same.png"})
        self.assertIn(("'root' in parents and trashed = false", "root-page-2"), session.calls)

    def test_recursive_listing_rejects_path_traversal_in_drive_folder_names(self):
        pages = {
            ("'root' in parents and trashed = false", None): {
                "files": [{
                    "id": "bad-folder",
                    "name": "../outside",
                    "mimeType": "application/vnd.google-apps.folder",
                }]
            }
        }
        with self.assertRaisesRegex(ValueError, "unsafe Drive name"):
            list(_iter_drive_files(FakeSession(pages), "root", "test-token"))

    def test_download_path_collision_with_different_bytes_is_rejected(self):
        with tempfile.TemporaryDirectory() as temp:
            target = Path(temp) / "scene" / "same.png"
            self.assertTrue(_write_download_file(target, b"first"))
            self.assertFalse(_write_download_file(target, b"first"))
            with self.assertRaisesRegex(ValueError, "collision"):
                _write_download_file(target, b"different")


    def test_scene_scoped_sync_imports_only_selected_scene_assets_and_documents(self):
        import json
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            root = base / "game_assets"
            root.mkdir()
            work = base / "drive-transfer"
            qa = base / "qa"

            def fake_download(folder_id, dest):
                dest.mkdir(parents=True, exist_ok=True)
                manifest = {
                    "items": [
                        {"source_filename": "street.png", "repo_target_path": "game_assets/scenes/S07_stadtstrasse_02/l1_base/street__full__raw_NEW.png"},
                        {"source_filename": "room.png", "repo_target_path": "game_assets/scenes/S03_wohnzimmer/l1_base/room__full__raw_NEW.png"},
                    ]
                }
                (dest / "S07_stadtstrasse_02_manifest.json").write_text(json.dumps(manifest), encoding="utf-8")
                (dest / "S07_stadtstrasse_02_summary.md").write_text("# Street", encoding="utf-8")
                (dest / "S03_wohnzimmer_manifest.json").write_text("{}", encoding="utf-8")
                (dest / "street.png").write_bytes(b"street")
                (dest / "room.png").write_bytes(b"room")
                return 5

            with patch("sync_drive_transfer._download", side_effect=fake_download):
                result = __import__("sync_drive_transfer").sync_transfer(
                    root=root, workdir=work, qa_dir=qa, scene_id="S07_stadtstrasse_02",
                    timestamp="20261215T000000Z",
                )

            selected = root / "scenes/S07_stadtstrasse_02/l1_base/street__full__raw_NEW.png"
            unrelated = root / "scenes/S03_wohnzimmer/l1_base/room__full__raw_NEW.png"
            self.assertTrue(selected.is_file())
            self.assertFalse(unrelated.exists())
            transfer_logs = root / "_transfer_logs/20261215T000000Z_drive-transfer"
            self.assertTrue((transfer_logs / "S07_stadtstrasse_02_manifest.json").is_file())
            self.assertTrue((transfer_logs / "S07_stadtstrasse_02_summary.md").is_file())
            self.assertFalse((transfer_logs / "S03_wohnzimmer_manifest.json").exists())
            self.assertEqual(result["copied"], 3)


    def test_zero_download_fails_closed_before_importing_partial_files(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            root = base / "game_assets"
            existing = root / "scenes/S07_stadtstrasse_02/l1_base/street__full__raw_NEW.png"
            existing.parent.mkdir(parents=True)
            existing.write_bytes(b"known-good")
            work = base / "drive-transfer"

            def partial_download(folder_id, dest):
                dest.mkdir(parents=True, exist_ok=True)
                (dest / "partial.png").write_bytes(b"partial-transfer")
                return 0

            with patch("sync_drive_transfer._download", side_effect=partial_download):
                with self.assertRaisesRegex(RuntimeError, "downloaded no files"):
                    __import__("sync_drive_transfer").sync_transfer(
                        root=root, workdir=work, scene_id="S07_stadtstrasse_02"
                    )

            self.assertEqual(existing.read_bytes(), b"known-good")
            self.assertFalse((root / "_inbox_unmapped/partial.png").exists())


if __name__ == "__main__":
    unittest.main()
