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

    def test_hash_match_precedes_same_filename_fallback(self):
        with tempfile.TemporaryDirectory() as temp:
            source = Path(temp) / "same.png"
            source.write_bytes(b"second-version")
            import hashlib
            digest = hashlib.sha256(b"second-version").hexdigest()
            mapping = {
                "same.png": "game_assets/scenes/growshop/old__full__raw_NEW.png",
                f"sha256:{digest}": "game_assets/scenes/wohnzimmer/new__full__raw_NEW.png",
            }
            self.assertEqual(
                resolve_transfer_target(mapping, source),
                "game_assets/scenes/wohnzimmer/new__full__raw_NEW.png",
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


if __name__ == "__main__":
    unittest.main()
