import json
import tempfile
import sys
import unittest
from pathlib import Path, PurePosixPath
from unittest.mock import patch

import sync_scene_direct


class DirectSceneSyncTests(unittest.TestCase):
    def test_anonymous_inventory_recurses_only_into_the_selected_scene_folder(self):
        from types import SimpleNamespace
        import requests

        html = '''<html><body>
          <a href="https://drive.google.com/drive/folders/11111111111111111111111111111111">S01_growshop</a>
          <a href="https://drive.google.com/drive/folders/22222222222222222222222222222222">S02_seedshop</a>
          <a href="https://drive.google.com/drive/folders/33333333333333333333333333333333">S09_stadtpark</a>
        </body></html>'''
        response = SimpleNamespace(text=html, raise_for_status=lambda: None)
        calls = []
        def list_folder(**kwargs):
            calls.append(kwargs)
            return [
                SimpleNamespace(id="manifest-id", path="S02_seedshop_manifest.json"),
                SimpleNamespace(id="image-id", path="assets/001.jpg"),
            ]
        fake_gdown = SimpleNamespace(download_folder=list_folder)
        with (
            patch.object(requests.Session, "get", return_value=response),
            patch.dict("sys.modules", {"gdown": fake_gdown}),
        ):
            remote = sync_scene_direct._list_gdown_scene_files(
                requests.Session(), "root-folder", "S02_seedshop", Path("/tmp/game_assets")
            )
        self.assertEqual(calls[0]["id"], "22222222222222222222222222222222")
        self.assertTrue(calls[0]["use_cookies"], "folder inventory must retain gdown cookies")
        self.assertEqual(
            remote,
            [
                ("gdown:manifest-id", PurePosixPath("S02_seedshop/S02_seedshop_manifest.json")),
                ("gdown:image-id", PurePosixPath("S02_seedshop/assets/001.jpg")),
            ],
        )
    def test_source_name_accepts_drive_path_fields(self):
        self.assertEqual(
            sync_scene_direct._source_name({"source_filename": "folder/001.png"}),
            "001.png",
        )
        self.assertIsNone(sync_scene_direct._source_name({"id": "asset"}))

    def test_documents_and_images_are_written_directly_after_inventory_validation(self):
        scene = "S01_growshop"
        manifest_name = f"{scene}_manifest.json"
        summary_name = f"{scene}_summary.md"
        target = f"game_assets/scenes/{scene}/l2_static/item__full__raw_NEW.png"
        manifest = {
            "scene_id": scene,
            "assets": [{
                "id": "item",
                "index": 1,
                "source_filename": "001.png",
                "repo_path": target,
            }],
        }
        summary = (
            "# S01_growshop\n\n"
            "| Asset | Target |\n|---|---|\n"
            f"| item | {Path(target).name} |\n"
        ).encode()
        files = [
            ("manifest-id", PurePosixPath(scene) / manifest_name),
            ("summary-id", PurePosixPath(scene) / summary_name),
            ("image-id", PurePosixPath(scene) / "001.png"),
        ]
        payloads = {
            "manifest-id": json.dumps(manifest).encode(),
            "summary-id": summary,
            "image-id": b"image-bytes",
        }
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp) / "game_assets"
            with (
                patch.object(sync_scene_direct, "_credentials", return_value=("token", None)),
                patch.object(sync_scene_direct, "_iter_drive_files", return_value=iter(files)),
                patch.object(sync_scene_direct, "_download", side_effect=lambda _s, file_id, _t, _k: payloads[file_id]),
            ):
                result = sync_scene_direct.sync_scene("folder", root, scene)
            scene_dir = root / "scenes" / scene
            self.assertTrue((scene_dir / manifest_name).is_file())
            self.assertTrue((scene_dir / summary_name).is_file())
            self.assertEqual((scene_dir / "l2_static/item__full__raw_NEW.png").read_bytes(), b"image-bytes")
            self.assertEqual(result["downloaded_images"], 1)
            self.assertEqual(result["drive_image_count"], result["manifest_asset_count"])

    def test_uses_repository_transfer_mapping_when_manifest_has_no_source_name(self):
        scene = "S01_growshop"
        manifest_name = f"{scene}_manifest.json"
        summary_name = f"{scene}_summary.md"
        target = f"game_assets/scenes/{scene}/l2_static/street__full__raw_NEW.png"
        manifest = {"scene_id": scene, "assets": [{"id": "street", "repo_path": target}]}
        summary = f"# Scene\n\n| Target |\n|---|\n| {Path(target).name} |\n".encode()
        files = [
            ("manifest-id", PurePosixPath(scene) / manifest_name),
            ("summary-id", PurePosixPath(scene) / summary_name),
            ("image-id", PurePosixPath(scene) / "street.png"),
        ]
        payloads = {"manifest-id": json.dumps(manifest).encode(), "summary-id": summary, "image-id": b"street-image"}
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp) / "game_assets"
            root.mkdir()
            (root / "transfer_mapping.json").write_text(json.dumps({"items": [{
                "source_filename": "street.png", "repo_target_path": target
            }]}), encoding="utf-8")
            with (
                patch.object(sync_scene_direct, "_credentials", return_value=("token", None)),
                patch.object(sync_scene_direct, "_iter_drive_files", return_value=iter(files)),
                patch.object(sync_scene_direct, "_download", side_effect=lambda _s, file_id, _t, _k: payloads[file_id]),
            ):
                sync_scene_direct.sync_scene("folder", root, scene)
            self.assertEqual(
                (root / "scenes" / scene / "l2_static/street__full__raw_NEW.png").read_bytes(),
                b"street-image",
            )

    def test_repository_mapping_matches_source_by_stem_when_extension_differs(self):
        scene = "S01_growshop"
        manifest_name = f"{scene}_manifest.json"
        summary_name = f"{scene}_summary.md"
        target = f"game_assets/scenes/{scene}/l1_base/cleanplate__full__raw_NEW.png"
        manifest = {"scene_id": scene, "assets": [{"id": "cleanplate", "repo_path": target}]}
        summary = f"# Scene\n\n| Target |\n|---|\n| {Path(target).name} |\n".encode()
        files = [
            ("manifest-id", PurePosixPath(scene) / manifest_name),
            ("summary-id", PurePosixPath(scene) / summary_name),
            ("image-id", PurePosixPath(scene) / "1797155277034.jpg"),
        ]
        payloads = {"manifest-id": json.dumps(manifest).encode(), "summary-id": summary, "image-id": b"cleanplate"}
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp) / "game_assets"
            root.mkdir()
            (root / "transfer_mapping.json").write_text(json.dumps({"items": [{
                "source_filename": "1797155277034.jpg",
                "repo_target_path": f"game_assets/scenes/{scene}/l1_base/cleanplate__full__raw_NEW.jpg"
            }]}), encoding="utf-8")
            with (
                patch.object(sync_scene_direct, "_credentials", return_value=("token", None)),
                patch.object(sync_scene_direct, "_iter_drive_files", return_value=iter(files)),
                patch.object(sync_scene_direct, "_download", side_effect=lambda _s, file_id, _t, _k: payloads[file_id]),
            ):
                sync_scene_direct.sync_scene("folder", root, scene)
            self.assertEqual(
                (root / "scenes" / scene / "l1_base/cleanplate__full__raw_NEW.jpg").read_bytes(),
                b"cleanplate",
            )


    def test_drive_filename_logical_path_does_not_override_repository_source_mapping(self):
        scene = "S01_growshop"
        manifest_name = f"{scene}_manifest.json"
        summary_name = f"{scene}_summary.md"
        target = f"game_assets/scenes/{scene}/l1_base/cleanplate__full__raw_NEW.jpg"
        manifest = {"scene_id": scene, "assets": [{
            "id": "cleanplate",
            "drive_filename": "scenes--S01_growshop--l1_base--cleanplate__full__raw_NEW.jpg",
            "repo_path": target,
        }]}
        summary = f"# Scene\n\n| Target |\n|---|\n| {Path(target).name} |\n".encode()
        files = [
            ("manifest-id", PurePosixPath(scene) / manifest_name),
            ("summary-id", PurePosixPath(scene) / summary_name),
            ("image-id", PurePosixPath(scene) / "1797155277034.jpg"),
        ]
        payloads = {"manifest-id": json.dumps(manifest).encode(), "summary-id": summary, "image-id": b"cleanplate"}
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp) / "game_assets"
            root.mkdir()
            (root / "transfer_mapping.json").write_text(json.dumps({"items": [{
                "source_filename": "1797155277034.jpg", "repo_target_path": target
            }]}), encoding="utf-8")
            with (
                patch.object(sync_scene_direct, "_credentials", return_value=("token", None)),
                patch.object(sync_scene_direct, "_iter_drive_files", return_value=iter(files)),
                patch.object(sync_scene_direct, "_download", side_effect=lambda _s, file_id, _t, _k: payloads[file_id]),
            ):
                sync_scene_direct.sync_scene("folder", root, scene)
            self.assertEqual(
                (root / "scenes" / scene / "l1_base/cleanplate__full__raw_NEW.jpg").read_bytes(),
                b"cleanplate",
            )

    def test_reports_all_unmapped_assets_and_unused_drive_images_before_download(self):
        scene = "S01_growshop"
        manifest_name = f"{scene}_manifest.json"
        summary_name = f"{scene}_summary.md"
        target_one = f"game_assets/scenes/{scene}/l2_static/known__full__raw_NEW.png"
        target_two = f"game_assets/scenes/{scene}/l2_static/missing__full__raw_NEW.png"
        manifest = {
            "scene_id": scene,
            "assets": [
                {"id": "known", "source_filename": "001.png", "repo_path": target_one},
                {"id": "missing", "repo_path": target_two},
            ],
        }
        summary = (
            "# S01_growshop\n\n"
            "| Asset | Target |\n|---|---|\n"
            f"| known | {Path(target_one).name} |\n"
            f"| missing | {Path(target_two).name} |\n"
        ).encode()
        files = [
            ("manifest-id", PurePosixPath(scene) / manifest_name),
            ("summary-id", PurePosixPath(scene) / summary_name),
            ("image-1", PurePosixPath(scene) / "001.png"),
            ("image-2", PurePosixPath(scene) / "002.png"),
        ]
        payloads = {
            "manifest-id": json.dumps(manifest).encode(),
            "summary-id": summary,
            "image-1": b"known-image",
        }
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp) / "game_assets"
            root.mkdir()
            (root / "transfer_mapping.json").write_text(json.dumps({"items": [{
                "source_filename": "001.png", "repo_target_path": target_one
            }]}), encoding="utf-8")
            with (
                patch.object(sync_scene_direct, "_credentials", return_value=("token", None)),
                patch.object(sync_scene_direct, "_iter_drive_files", return_value=iter(files)),
                patch.object(sync_scene_direct, "_download", side_effect=lambda _s, file_id, _t, _k: payloads[file_id]) as download,
            ):
                with self.assertRaisesRegex(ValueError, "missing.*002.png"):
                    sync_scene_direct.sync_scene("folder", root, scene)
            self.assertEqual(
                [call.args[1] for call in download.call_args_list],
                ["manifest-id", "summary-id"],
            )

    def test_count_mismatch_fails_before_image_download(self):
        scene = "S01_growshop"
        manifest_name = f"{scene}_manifest.json"
        summary_name = f"{scene}_summary.md"
        target = f"game_assets/scenes/{scene}/l2_static/item__full__raw_NEW.png"
        manifest = {"scene_id": scene, "assets": [{"id": "item", "repo_path": target}]}
        summary = f"# Scene\n\n| Target |\n|---|\n| {Path(target).name} |\n".encode()
        files = [
            ("manifest-id", PurePosixPath(scene) / manifest_name),
            ("summary-id", PurePosixPath(scene) / summary_name),
            ("image-1", PurePosixPath(scene) / "001.png"),
            ("image-2", PurePosixPath(scene) / "002.png"),
        ]
        payloads = {
            "manifest-id": json.dumps(manifest).encode(),
            "summary-id": summary,
        }
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp) / "game_assets"
            with (
                patch.object(sync_scene_direct, "_credentials", return_value=("token", None)),
                patch.object(sync_scene_direct, "_iter_drive_files", return_value=iter(files)),
                patch.object(sync_scene_direct, "_download", side_effect=lambda _s, file_id, _t, _k: payloads[file_id]) as download,
            ):
                with self.assertRaisesRegex(ValueError, "image count mismatch"):
                    sync_scene_direct.sync_scene("folder", root, scene)
            self.assertEqual([call.args[1] for call in download.call_args_list], ["manifest-id", "summary-id"])
            self.assertTrue((root / "scenes" / scene / manifest_name).is_file())

    def test_removes_stale_same_stem_sibling_with_different_extension(self):
        scene = "S01_growshop"
        manifest_name = f"{scene}_manifest.json"
        summary_name = f"{scene}_summary.md"
        target = f"game_assets/scenes/{scene}/l1_base/cleanplate__full__raw_NEW.png"
        manifest = {"scene_id": scene, "assets": [{"id": "cleanplate", "source_filename": "001.jpg", "repo_path": target}]}
        summary = f"# Scene\n\n| Target |\n|---|\n| {Path(target).name} |\n".encode()
        files = [
            ("manifest-id", PurePosixPath(scene) / manifest_name),
            ("summary-id", PurePosixPath(scene) / summary_name),
            ("image-id", PurePosixPath(scene) / "001.jpg"),
        ]
        payloads = {"manifest-id": json.dumps(manifest).encode(), "summary-id": summary, "image-id": b"new-jpg"}
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp) / "game_assets"
            stale = root / "scenes" / scene / "l1_base" / "cleanplate__full__raw_NEW.png"
            stale.parent.mkdir(parents=True)
            stale.write_bytes(b"old-png")
            with (
                patch.object(sync_scene_direct, "_credentials", return_value=("token", None)),
                patch.object(sync_scene_direct, "_iter_drive_files", return_value=iter(files)),
                patch.object(sync_scene_direct, "_download", side_effect=lambda _s, file_id, _t, _k: payloads[file_id]),
            ):
                sync_scene_direct.sync_scene("folder", root, scene)
            self.assertFalse(stale.exists())
            self.assertEqual(stale.with_suffix(".jpg").read_bytes(), b"new-jpg")


    def test_failed_sync_writes_a_machine_readable_diagnostic_report(self):
        with tempfile.TemporaryDirectory() as temp:
            report = Path(temp) / "build" / "scene_direct_sync_report.json"
            argv = [
                "sync_scene_direct.py",
                "--folder-id", "folder-id",
                "--root", str(Path(temp) / "game_assets"),
                "--scene-id", "S02_seedshop",
                "--report", str(report),
            ]
            with (
                patch.object(sys, "argv", argv),
                patch.object(
                    sync_scene_direct,
                    "sync_scene",
                    side_effect=RuntimeError("FileURLRetrievalError: file is not publicly downloadable"),
                ),
            ):
                self.assertEqual(sync_scene_direct.main(), 1)
            payload = json.loads(report.read_text(encoding="utf-8"))
            self.assertEqual(payload["status"], "failed")
            self.assertEqual(payload["scene_id"], "S02_seedshop")
            self.assertEqual(payload["error"]["type"], "RuntimeError")
            self.assertIn("not publicly downloadable", payload["error"]["message"])

    def test_gdown_file_url_error_report_includes_actionable_drive_access_remediation(self):
        with tempfile.TemporaryDirectory() as temp:
            report = Path(temp) / "scene_direct_sync_report.json"
            argv = [
                "sync_scene_direct.py",
                "--folder-id", "folder-id",
                "--root", str(Path(temp) / "game_assets"),
                "--scene-id", "S02_seedshop",
                "--report", str(report),
            ]
            error_type = type("FileURLRetrievalError", (Exception,), {})
            error = error_type("Drive file unavailable")
            with (
                patch.object(sys, "argv", argv),
                patch.object(sync_scene_direct, "sync_scene", side_effect=error),
            ):
                self.assertEqual(sync_scene_direct.main(), 1)
            payload = json.loads(report.read_text(encoding="utf-8"))
            self.assertIn("does not establish a sharing-permission failure", payload["error"]["remediation"])
            self.assertIn("retry after a cooldown", payload["error"]["remediation"])

    def test_public_drive_listing_exports_google_doc_manifest_and_ignores_sibling_scenes(self):
        from types import SimpleNamespace
        scene = "S02_seedshop"
        manifest_name = f"{scene}_manifest.json"
        summary_name = f"{scene}_summary.md"
        target = f"game_assets/scenes/{scene}/l1_base/cleanplate__full__raw_NEW.jpg"
        manifest = {
            "scene_id": scene,
            "assets": [{
                "id": "01",
                "source_filename": "001.jpg",
                "repo_target_path": target,
            }],
        }
        summary = f"# {scene}\n\n| Target |\n|---|\n| {Path(target).name} |\n".encode("utf-8")
        root_html = (
            '<a href="https://drive.google.com/drive/folders/OTHER_SCENE_FOLDER_ID_12345">S01_growshop</a>'
            '<a href="https://drive.google.com/drive/folders/S02_SCENE_FOLDER_ID_1234567">S02_seedshop</a>'
        )
        scene_html = (
            f'<a href="https://docs.google.com/document/d/DOC_MANIFEST_FILE_ID/edit">{manifest_name}</a>'
            f'<a href="https://drive.google.com/file/d/SUMMARY_FILE_ID_123/view">{summary_name}</a>'
            '<a href="https://drive.google.com/file/d/IMAGE_FILE_ID_12345/view">001.jpg</a>'
        )
        file_url_error = type("FileURLRetrievalError", (Exception,), {})

        def fake_gdown_download_folder(**_kwargs):
            raise file_url_error("Failed to retrieve file url for Google Doc")

        def fake_gdown_download(url, output, **_kwargs):
            if "SUMMARY_FILE_ID_123" in url:
                Path(output).write_bytes(summary)
                return output
            if "IMAGE_FILE_ID_12345" in url:
                Path(output).write_bytes(b"img-bytes")
                return output
            raise AssertionError(f"Unexpected gdown download url {url}")

        class FakeResponse:
            def __init__(self, *, text: str = "", content: bytes = b"", content_type: str = "text/plain; charset=utf-8"):
                self.text = text
                self.content = content
                self.headers = {"Content-Type": content_type}
            def raise_for_status(self):
                return None

        class FakeSession:
            def get(self, url, params=None, **_kwargs):
                if "embeddedfolderview" in url and params == {"id": "ROOT_FOLDER_ID"}:
                    return FakeResponse(text=root_html, content_type="text/html")
                if "embeddedfolderview" in url and params == {"id": "S02_SCENE_FOLDER_ID_1234567"}:
                    return FakeResponse(text=scene_html, content_type="text/html")
                if "docs.google.com/document/d/DOC_MANIFEST_FILE_ID/export" in url and params == {"format": "txt"}:
                    return FakeResponse(content=b"\xef\xbb\xbf" + json.dumps(manifest).encode("utf-8"))
                raise AssertionError(f"Unexpected request: {url} {params}")

        fake_gdown = SimpleNamespace(
            download_folder=fake_gdown_download_folder,
            download=fake_gdown_download,
        )
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp) / "game_assets"
            with (
                patch.object(sync_scene_direct, "_credentials", return_value=(None, None)),
                patch.dict(sys.modules, {"gdown": fake_gdown}),
                patch("requests.Session", return_value=FakeSession()),
            ):
                result = sync_scene_direct.sync_scene("ROOT_FOLDER_ID", root, scene)
            self.assertEqual(result["downloaded_images"], 1)
            written_manifest = (root / "scenes" / scene / manifest_name).read_bytes()
            self.assertFalse(written_manifest.startswith(b"\xef\xbb\xbf"))
            self.assertEqual(json.loads(written_manifest.decode("utf-8"))["scene_id"], scene)

    def test_failed_google_docs_export_preserves_original_file_url_retrieval_error(self):
        from types import SimpleNamespace
        scene = "S02_seedshop"
        manifest_name = f"{scene}_manifest.json"
        summary_name = f"{scene}_summary.md"
        remote = [
            ("gdown:private-doc-id", PurePosixPath(scene) / manifest_name),
            ("gdown:summary-id", PurePosixPath(scene) / summary_name),
        ]
        file_url_error = type("FileURLRetrievalError", (Exception,), {})

        def fake_gdown_download(url, output, **_kwargs):
            raise file_url_error("Drive file unavailable")

        class FakeHtmlResponse:
            content = b"<!DOCTYPE html><html><body>Sign in</body></html>"
            headers = {"Content-Type": "text/html; charset=utf-8"}
            def raise_for_status(self):
                return None

        class FakeSession:
            def get(self, _url, **_kwargs):
                return FakeHtmlResponse()

        fake_gdown = SimpleNamespace(download=fake_gdown_download)
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp) / "game_assets"
            with (
                patch.object(sync_scene_direct, "_credentials", return_value=(None, None)),
                patch.object(sync_scene_direct, "_list_gdown_scene_files", return_value=remote),
                patch.dict(sys.modules, {"gdown": fake_gdown}),
                patch("requests.Session", return_value=FakeSession()),
            ):
                with self.assertRaises(file_url_error):
                    sync_scene_direct.sync_scene("folder", root, scene)

    def test_drive_api_403_falls_back_to_google_docs_export_for_json_manifest(self):
        scene = "S02_seedshop"
        manifest_name = f"{scene}_manifest.json"
        summary_name = f"{scene}_summary.md"
        target = f"game_assets/scenes/{scene}/l1_base/cleanplate__full__raw_NEW.jpg"
        manifest = {
            "scene_id": scene,
            "assets": [{
                "id": "01",
                "source_filename": "001.jpg",
                "repo_target_path": target,
            }],
        }
        summary = f"# {scene}\n\n| Target |\n|---|\n| {Path(target).name} |\n".encode("utf-8")
        files = [
            ("doc-manifest-id", PurePosixPath(scene) / manifest_name),
            ("summary-id", PurePosixPath(scene) / summary_name),
            ("image-id", PurePosixPath(scene) / "001.jpg"),
        ]

        class ForbiddenError(Exception):
            response = type("Resp", (), {"status_code": 403})()

        def fake_download(_s, file_id, _t, _k):
            if file_id == "doc-manifest-id":
                raise ForbiddenError("fileNotDownloadable")
            return summary if file_id == "summary-id" else b"img"

        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp) / "game_assets"
            with (
                patch.object(sync_scene_direct, "_credentials", return_value=("token", None)),
                patch.object(sync_scene_direct, "_iter_drive_files", return_value=iter(files)),
                patch.object(sync_scene_direct, "_download", side_effect=fake_download),
                patch.object(
                    sync_scene_direct,
                    "_export_google_doc_text",
                    return_value=json.dumps(manifest).encode("utf-8"),
                ) as export_mock,
            ):
                result = sync_scene_direct.sync_scene("folder", root, scene)
            self.assertEqual(result["downloaded_images"], 1)
            export_mock.assert_called_once()


if __name__ == "__main__":
    unittest.main()
