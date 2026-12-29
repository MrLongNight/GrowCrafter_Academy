"""Regression tests for recursive Drive ingestion and hash-first source resolution."""
import json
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
    _ignored_source_reasons,
    _manifest_summary_from_data,
    validate_scene_document_pair,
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


class ManifestSummaryFallbackTests(unittest.TestCase):
    def test_manifest_only_scene_can_generate_an_exact_inventory_summary(self):
        scene_id = "S05_stadtstrasse_01"
        manifest = {
            "scene_id": scene_id,
            "assets": [
                {
                    "index": 1,
                    "id": "street_cleanplate",
                    "drive_filename": "1797218412662.jpg",
                    "repo_target_path": (
                        f"game_assets/scenes/{scene_id}/l1_base/"
                        "cleanplate__full__raw_NEW.png"
                    ),
                    "description": "Wohnstraße Cleanplate",
                },
                {
                    "index": 2,
                    "id": "street_pedestrian",
                    "drive_filename": "1797218415109.jpg",
                    "repo_target_path": (
                        f"game_assets/scenes/{scene_id}/l2_dynamic/"
                        "pedestrian__loop3x2__m_NEW.png"
                    ),
                    "description": "Passanten-Loop",
                },
            ],
        }
        summary = _manifest_summary_from_data(manifest, scene_id)
        self.assertIn("ausschließlich aus dem Szenenmanifest erzeugt", summary)
        self.assertIn("1797218412662.jpg", summary)
        self.assertIn("cleanplate__full__raw_NEW.png", summary)
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            manifest_path = root / f"{scene_id}_manifest.json"
            summary_path = root / f"{scene_id}_summary.md"
            manifest_path.write_text(json.dumps(manifest), encoding="utf-8")
            summary_path.write_text(summary, encoding="utf-8")
            self.assertEqual(
                validate_scene_document_pair(manifest_path, summary_path, scene_id),
                2,
            )

    def test_scene_sync_normalizes_native_google_doc_summary_without_extension(self):
        import sync_drive_transfer

        scene_id = "S05_stadtstrasse_01"
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            root = base / "game_assets"
            root.mkdir()
            work = base / "drive-transfer"
            native_guide = (
                "# Native S05 Summary\\n\\n"
                "| Nr. | Asset | Layer | Format |\\n"
                "|---:|---|---|---|\\n"
                "| 01 | cleanplate__full__raw_NEW.png | l1_base | full |\\n"
            )
            manifest = {
                "scene_id": scene_id,
                "assets": [{
                    "index": 1,
                    "id": "street_cleanplate",
                    "repo_target_path": (
                        f"game_assets/scenes/{scene_id}/l1_base/"
                        "cleanplate__full__raw_NEW.png"
                    ),
                    "layer": "l1_base",
                    "format": "full",
                }],
            }

            def download(folder_id, dest, selected_scene=None):
                scene_dir = dest / scene_id
                scene_dir.mkdir(parents=True, exist_ok=True)
                (scene_dir / f"{scene_id}_manifest.json").write_text(
                    json.dumps(manifest), encoding="utf-8"
                )
                (scene_dir / f"{scene_id} Summary").write_text(native_guide, encoding="utf-8")
                (scene_dir / "1797218412662.jpg").write_bytes(b"cleanplate")
                return 3

            with patch("sync_drive_transfer._download", side_effect=download):
                result = sync_drive_transfer.sync_transfer(
                    root=root,
                    workdir=work,
                    qa_dir=base / "qa",
                    scene_id=scene_id,
                    timestamp="20261218T190000Z",
                )

            normalized = work / scene_id / f"{scene_id}_summary.md"
            self.assertTrue(normalized.is_file())
            self.assertEqual(normalized.read_text(encoding="utf-8"), native_guide)
            self.assertFalse((work / scene_id / f"{scene_id} Summary").exists())
            self.assertEqual(result["scene_report"]["unmapped_sources"], [])
            self.assertEqual(len(result["scene_report"]["transfers"]), 1)

    def test_scene_sync_generates_missing_guide_and_maps_numeric_drive_files(self):
        import sync_drive_transfer

        scene_id = "S05_stadtstrasse_01"
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            root = base / "game_assets"
            root.mkdir()
            work = base / "drive-transfer"

            def download(folder_id, dest, selected_scene=None):
                dest.mkdir(parents=True, exist_ok=True)
                manifest = {
                    "scene_id": scene_id,
                    "assets": [
                        {
                            "index": 1,
                            "id": "street_cleanplate",
                            "repo_target_path": (
                                f"game_assets/scenes/{scene_id}/l1_base/"
                                "cleanplate__full__raw_NEW.png"
                            ),
                        },
                        {
                            "index": 2,
                            "id": "street_props",
                            "repo_target_path": (
                                f"game_assets/scenes/{scene_id}/l2_dynamic/"
                                "props__grid2x1__m_NEW.png"
                            ),
                        },
                    ],
                }
                (dest / f"{scene_id}_manifest.json").write_text(
                    json.dumps(manifest), encoding="utf-8"
                )
                (dest / "1797218412662.jpg").write_bytes(b"cleanplate")
                (dest / "1797218415109.jpg").write_bytes(b"props")
                return 3

            with patch("sync_drive_transfer._download", side_effect=download):
                result = sync_drive_transfer.sync_transfer(
                    root=root,
                    workdir=work,
                    qa_dir=base / "qa",
                    scene_id=scene_id,
                    timestamp="20261218T150000Z",
                )

            generated = work / f"{scene_id}_summary.md"
            self.assertTrue(generated.is_file())
            self.assertIn("automatisch erzeugtes Asset-Inventar", generated.read_text())
            self.assertEqual(result["errors"], [])
            self.assertEqual(result["scene_report"]["unmapped_sources"], [])
            self.assertTrue(
                (root / f"scenes/{scene_id}/l1_base/cleanplate__full__raw_NEW.png").is_file()
            )
            self.assertTrue(
                (root / f"scenes/{scene_id}/l2_dynamic/props__grid2x1__m_NEW.png").is_file()
            )

    def test_scene_sync_uses_committed_summary_when_drive_summary_is_stale_and_manifest_matches(self):
        import sync_drive_transfer

        scene_id = "S10_entsorgung"
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            root = base / "game_assets"
            repo_scene = root / "scenes" / scene_id
            repo_scene.mkdir(parents=True)
            work = base / "drive-transfer" / scene_id
            work.mkdir(parents=True)
            assets = [
                {"id": "one", "repo_path": f"game_assets/scenes/{scene_id}/l1_base/one__full__raw_NEW.png"},
                {"id": "two", "repo_path": f"game_assets/scenes/{scene_id}/l2_dynamic/two__grid2x1__m_NEW.png"},
            ]
            manifest_data = {"scene_id": scene_id, "assets": assets}
            manifest_bytes = json.dumps(manifest_data).encode("utf-8")
            (repo_scene / f"{scene_id}_manifest.json").write_bytes(manifest_bytes)
            (work / f"{scene_id}_manifest.json").write_bytes(manifest_bytes)
            canonical = (
                "| Nr. | Datei |\\n|---:|---|\\n"
                "| 01 | one__full__raw_NEW.png |\\n"
                "| 02 | two__grid2x1__m_NEW.png |\\n"
            )
            stale = "| Datei |\\n|---|\\n| one__full__raw_NEW.png |\\n"
            (repo_scene / f"{scene_id}_summary.md").write_text(canonical, encoding="utf-8")
            downloaded_summary = work / f"{scene_id}_summary.md"
            downloaded_summary.write_text(stale, encoding="utf-8")

            count, used_repository_guide = sync_drive_transfer.validate_scene_documents_with_repo_fallback(
                work / f"{scene_id}_manifest.json",
                downloaded_summary,
                repo_scene,
                scene_id,
            )

            self.assertEqual(count, 2)
            self.assertTrue(used_repository_guide)
            self.assertEqual(downloaded_summary.read_text(encoding="utf-8"), canonical)
            self.assertEqual(
                validate_scene_document_pair(
                    work / f"{scene_id}_manifest.json", downloaded_summary, scene_id
                ),
                2,
            )

    def test_manifest_summary_fallback_rejects_targets_outside_the_scene(self):
        scene_id = "S05_stadtstrasse_01"
        manifest = {
            "scene_id": scene_id,
            "assets": [{
                "id": "wrong-scene",
                "repo_target_path": (
                    "game_assets/scenes/S06_stadtstrasse_02/l1_base/"
                    "cleanplate__full__raw_NEW.png"
                ),
            }],
        }
        with self.assertRaisesRegex(ValueError, "escapes its scene"):
            _manifest_summary_from_data(manifest, scene_id)


class DriveImportTests(unittest.TestCase):
    def test_gdown_uses_supported_download_folder_arguments(self):
        downloader = Mock(return_value=["manifest.json", "summary.md"])
        fake_gdown = SimpleNamespace(download_folder=downloader)
        with tempfile.TemporaryDirectory() as temp, patch.dict("sys.modules", {"gdown": fake_gdown}):
            count = _gdown("public-folder-id", Path(temp))
        self.assertEqual(count, 2)
        self.assertEqual(downloader.call_args.kwargs["use_cookies"], True)
        self.assertEqual(downloader.call_args.kwargs["retries"], 3)

    def test_direct_scene_folder_gdown_downloads_folder_without_root_lookup(self):
        scene_id = "S08_stadtpark"
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            scene_dir = root / scene_id
            folder_listing = SimpleNamespace(text="", raise_for_status=Mock())
            session = SimpleNamespace(get=Mock(return_value=folder_listing))

            def folder_download(**kwargs):
                target = Path(kwargs["output"])
                target.mkdir(parents=True, exist_ok=True)
                (target / f"{scene_id}_manifest.json").write_text(
                    json.dumps({"scene_id": scene_id, "assets": []}), encoding="utf-8"
                )
                (target / f"{scene_id}_summary.md").write_text("# S08 summary", encoding="utf-8")
                (target / "new-source.png").write_bytes(b"image")
                return ["manifest", "summary", "image"]

            folder_downloader = Mock(side_effect=folder_download)
            fake_gdown = SimpleNamespace(download_folder=folder_downloader)
            with (
                patch.dict("sys.modules", {"gdown": fake_gdown}),
                patch("requests.Session", return_value=session),
            ):
                count = _gdown(
                    "direct-scene-folder-id", root, scene_id, folder_is_scene=True
                )

            self.assertEqual(count, 3)
            self.assertEqual(session.get.call_count, 1)
            self.assertEqual(
                session.get.call_args.kwargs["params"],
                {"id": "direct-scene-folder-id"},
            )
            self.assertEqual(
                folder_downloader.call_args.kwargs["id"],
                "direct-scene-folder-id",
            )
            self.assertEqual(
                folder_downloader.call_args.kwargs["output"],
                str(scene_dir),
            )
            self.assertTrue((scene_dir / "new-source.png").is_file())

    def test_scene_scoped_gdown_downloads_only_the_selected_folder(self):
        scene_id = "S06_stadtstrasse_02"
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            response = SimpleNamespace(
                text='<a href="/drive/folders/selected-folder-id-123456789012345">S06_stadtstrasse_02</a>'
                     '<a href="/drive/folders/other-folder-id-123456789012345">S03_wohnzimmer</a>',
                raise_for_status=Mock(),
            )
            selected_folder_listing = SimpleNamespace(text="", raise_for_status=Mock())
            session = SimpleNamespace(get=Mock(side_effect=[response, selected_folder_listing]))
            selected_manifest = SimpleNamespace(
                path="S06_stadtstrasse_02_manifest.json",
                local_path=str(root / scene_id / "S06_stadtstrasse_02_manifest.json"),
            )
            selected_summary = SimpleNamespace(
                path="S06_stadtstrasse_02_summary.md",
                local_path=str(root / scene_id / "S06_stadtstrasse_02_summary.md"),
            )
            def folder_download(**kwargs):
                target = Path(kwargs["output"])
                (target / "S06_stadtstrasse_02_manifest.json").write_text(
                    json.dumps({"scene_id": scene_id, "assets": []}), encoding="utf-8"
                )
                (target / "S06_stadtstrasse_02_summary.md").write_text("# summary", encoding="utf-8")
                return [selected_manifest, selected_summary]

            folder_downloader = Mock(side_effect=folder_download)
            fake_gdown = SimpleNamespace(download_folder=folder_downloader)
            with (
                patch.dict("sys.modules", {"gdown": fake_gdown}),
                patch("requests.Session", return_value=session),
            ):
                count = _gdown("public-folder-id", root, scene_id)

            self.assertEqual(count, 2)
            self.assertEqual(session.get.call_count, 2)
            self.assertEqual(session.get.call_args_list[0].args[0], "https://drive.google.com/embeddedfolderview")
            self.assertEqual(session.get.call_args_list[0].kwargs["params"], {"id": "public-folder-id"})
            self.assertEqual(session.get.call_args_list[1].args[0], "https://drive.google.com/embeddedfolderview")
            self.assertEqual(
                session.get.call_args_list[1].kwargs["params"],
                {"id": "selected-folder-id-123456789012345"},
            )
            self.assertEqual(folder_downloader.call_args.kwargs["id"], "selected-folder-id-123456789012345")
            self.assertEqual(folder_downloader.call_args.kwargs["output"], str(root / scene_id))
            self.assertNotIn("skip_download", folder_downloader.call_args.kwargs)
            self.assertTrue(folder_downloader.call_args.kwargs["use_cookies"])
            self.assertTrue((root / scene_id / "S06_stadtstrasse_02_manifest.json").is_file())
            self.assertFalse((root / "S03_wohnzimmer").exists())


    def test_scene_scoped_gdown_exports_native_google_doc_manifest_after_gdown_failure(self):
        scene_id = "S02_seedshop"
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            scene_dir = root / scene_id
            scene_dir.mkdir()
            (scene_dir / f"{scene_id}_summary.md").write_text("# summary", encoding="utf-8")
            folder_html = (
                '<a href="/drive/folders/selected-folder-id-123456789012345">S02_seedshop</a>'
                '<a href="/document/d/native-doc-id-1234567890123456789012345678901234567890/edit">'
                'S02_seedshop_manifest.json</a>'
            )
            folder_responses = [
                SimpleNamespace(text=folder_html, raise_for_status=Mock()),
                SimpleNamespace(text=(
                    '<a href="/document/d/native-doc-id-1234567890123456789012345678901234567890/edit">'
                    'S02_seedshop_manifest.json</a>'
                ), raise_for_status=Mock()),
            ]
            exported = SimpleNamespace(
                content=b'{"scene_id":"S02_seedshop","assets":[]}',
                raise_for_status=Mock(),
            )
            session = SimpleNamespace(get=Mock(side_effect=folder_responses + [exported]))
            fake_gdown = SimpleNamespace(download_folder=Mock(side_effect=RuntimeError("native doc unsupported")))
            with (
                patch.dict("sys.modules", {"gdown": fake_gdown}),
                patch("requests.Session", return_value=session),
            ):
                count = _gdown("public-folder-id", root, scene_id)
            self.assertEqual(count, 2)
            manifest = json.loads((scene_dir / f"{scene_id}_manifest.json").read_text(encoding="utf-8"))
            self.assertEqual(manifest["scene_id"], scene_id)
            self.assertIn("/export?format=txt", session.get.call_args_list[-1].args[0])

    def test_scene_scoped_gdown_exports_native_docs_even_when_gdown_download_succeeds(self):
        scene_id = "S04_schlafzimmer_growzelt"
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            scene_dir = root / scene_id
            folder_html = (
                '<a href="/drive/folders/selected-folder-id-123456789012345">S04_schlafzimmer_growzelt</a>'
                '<a href="/document/d/native-manifest-id-1234567890123456789012345678901234567890/edit">'
                'S04_schlafzimmer_manifest.json</a>'
                '<a href="/document/d/native-summary-id-1234567890123456789012345678901234567890/edit">'
                'S04_schlafzimmer_summary.md</a>'
                '<a href="/document/d/native-layout-id-1234567890123456789012345678901234567890/edit">'
                'S04_schlafzimmer_growzelt_layout.json</a>'
            )
            listing_html = folder_html.split("</a>", 1)[1]
            listing_html = listing_html.replace(
                '<a href="/drive/folders/selected-folder-id-123456789012345">S04_schlafzimmer_growzelt</a>', ""
            )
            responses = [
                SimpleNamespace(text=folder_html, raise_for_status=Mock()),
                SimpleNamespace(text=listing_html, raise_for_status=Mock()),
                SimpleNamespace(
                    content=b'{"scene_id":"S04_schlafzimmer_growzelt","assets":[]}',
                    raise_for_status=Mock(),
                ),
                SimpleNamespace(content=b"# S04 summary", raise_for_status=Mock()),
                SimpleNamespace(
                    content=b'{"scene_id":"S04_schlafzimmer_growzelt","canvas":{"width":1920,"height":1080}}',
                    raise_for_status=Mock(),
                ),
            ]
            session = SimpleNamespace(get=Mock(side_effect=responses))

            def successful_download(**kwargs):
                scene_dir.mkdir(parents=True, exist_ok=True)
                (scene_dir / "1797208881278.jpg").write_bytes(b"image")
                (scene_dir / "S04_schlafzimmer_growzelt_transfer_mapping.json").write_text(
                    '{"items":[]}', encoding="utf-8"
                )
                return ["image", "transfer mapping"]

            fake_gdown = SimpleNamespace(download_folder=Mock(side_effect=successful_download))
            with (
                patch.dict("sys.modules", {"gdown": fake_gdown}),
                patch("requests.Session", return_value=session),
            ):
                count = _gdown("public-folder-id", root, scene_id)

            self.assertTrue((scene_dir / "S04_schlafzimmer_manifest.json").is_file())
            self.assertTrue((scene_dir / "S04_schlafzimmer_summary.md").is_file())
            self.assertTrue((scene_dir / f"{scene_id}_manifest.json").is_file())
            self.assertTrue((scene_dir / f"{scene_id}_summary.md").is_file())
            self.assertTrue((scene_dir / f"{scene_id}_layout.json").is_file())
            self.assertGreaterEqual(count, 6)
            self.assertIn("/export?format=txt", session.get.call_args_list[2].args[0])
            self.assertIn("/export?format=txt", session.get.call_args_list[3].args[0])

    def test_scene_scoped_gdown_normalizes_short_document_basenames_for_canonical_scene(self):
        scene_id = "S04_schlafzimmer_growzelt"
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            response = SimpleNamespace(
                text='<a href="/drive/folders/selected-folder-id-123456789012345">S04_schlafzimmer_growzelt</a>',
                raise_for_status=Mock(),
            )
            session = SimpleNamespace(get=Mock(return_value=response))
            def folder_download(**kwargs):
                target = Path(kwargs["output"])
                target.mkdir(parents=True, exist_ok=True)
                (target / "S04_schlafzimmer_manifest.json").write_text(
                    json.dumps({"scene_id": scene_id, "assets": []}), encoding="utf-8"
                )
                (target / "S04_schlafzimmer_summary.md").write_text(
                    "# Schlafzimmer Growzelt\\n", encoding="utf-8"
                )
                return ["manifest", "summary"]
            fake_gdown = SimpleNamespace(download_folder=Mock(side_effect=folder_download))
            with (
                patch.dict("sys.modules", {"gdown": fake_gdown}),
                patch("requests.Session", return_value=session),
            ):
                count = _gdown("public-folder-id", root, scene_id)
            scene_dir = root / scene_id
            self.assertEqual(count, 4)
            self.assertTrue((scene_dir / f"{scene_id}_manifest.json").is_file())
            self.assertTrue((scene_dir / f"{scene_id}_summary.md").is_file())
            self.assertTrue((scene_dir / "S04_schlafzimmer_manifest.json").is_file())
            self.assertTrue((scene_dir / "S04_schlafzimmer_summary.md").is_file())
            canonical = json.loads((scene_dir / f"{scene_id}_manifest.json").read_text(encoding="utf-8"))
            self.assertEqual(canonical["scene_id"], scene_id)

    def test_scene_scoped_gdown_rejects_manifest_with_different_scene_id(self):
        scene_id = "S04_schlafzimmer_growzelt"
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            response = SimpleNamespace(
                text='<a href="/drive/folders/selected-folder-id-123456789012345">S04_schlafzimmer_growzelt</a>',
                raise_for_status=Mock(),
            )
            session = SimpleNamespace(get=Mock(return_value=response))
            def folder_download(**kwargs):
                target = Path(kwargs["output"])
                target.mkdir(parents=True, exist_ok=True)
                (target / "S04_schlafzimmer_manifest.json").write_text(
                    json.dumps({"scene_id": "S04_schlafzimmer", "assets": []}), encoding="utf-8"
                )
                (target / "S04_schlafzimmer_summary.md").write_text("# Summary\\n", encoding="utf-8")
                return ["manifest", "summary"]
            fake_gdown = SimpleNamespace(download_folder=Mock(side_effect=folder_download))
            with (
                patch.dict("sys.modules", {"gdown": fake_gdown}),
                patch("requests.Session", return_value=session),
            ):
                with self.assertRaisesRegex(RuntimeError, "declares scene_id='S04_schlafzimmer'"):
                    _gdown("public-folder-id", root, scene_id)

    def test_scene_scoped_gdown_rejects_partial_file_downloads(self):
        scene_id = "S01_growshop"
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            response = SimpleNamespace(
                text='<a href="/drive/folders/selected-folder-id-123456789012345">S01_growshop</a>',
                raise_for_status=Mock(),
            )
            session = SimpleNamespace(get=Mock(return_value=response))
            files = [
                SimpleNamespace(path="manifest.json", local_path=str(root / scene_id / "manifest.json")),
                SimpleNamespace(path="image.png", local_path=str(root / scene_id / "image.png")),
            ]
            def folder_download(**kwargs):
                target = Path(kwargs["output"])
                target.mkdir(parents=True, exist_ok=True)
                (target / "manifest.json").write_text("{}", encoding="utf-8")
                return files

            fake_gdown = SimpleNamespace(download_folder=Mock(side_effect=folder_download))
            with (
                patch.dict("sys.modules", {"gdown": fake_gdown}),
                patch("requests.Session", return_value=session),
            ):
                with self.assertRaisesRegex(RuntimeError, "required document"):
                    _gdown("public-folder-id", root, scene_id)


    def test_scene_scoped_gdown_reports_mapping_files_when_scene_documents_are_absent(self):
        scene_id = "S04_schlafzimmer_growzelt"
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            response = SimpleNamespace(
                text='<a href="/drive/folders/selected-folder-id-123456789012345">S04_schlafzimmer_growzelt</a>',
                raise_for_status=Mock(),
            )
            session = SimpleNamespace(get=Mock(return_value=response))

            def folder_download(**kwargs):
                target = Path(kwargs["output"])
                target.mkdir(parents=True, exist_ok=True)
                (target / "1797208881278.jpg").write_bytes(b"image")
                (target / "S04_schlafzimmer_growzelt_mapping_report.md").write_text(
                    "# Mapping report", encoding="utf-8"
                )
                (target / "S04_schlafzimmer_growzelt_transfer_mapping.json").write_text(
                    '{"items": []}', encoding="utf-8"
                )
                return ["image", "mapping report", "transfer mapping"]

            fake_gdown = SimpleNamespace(download_folder=Mock(side_effect=folder_download))
            with (
                patch.dict("sys.modules", {"gdown": fake_gdown}),
                patch("requests.Session", return_value=session),
            ):
                with self.assertRaisesRegex(RuntimeError, "found manifests=\\[\\], summaries=\\[\\]") as caught:
                    _gdown("public-folder-id", root, scene_id)

            message = str(caught.exception)
            self.assertIn("S04_schlafzimmer_growzelt_mapping_report.md", message)
            self.assertIn("S04_schlafzimmer_growzelt_transfer_mapping.json", message)
            self.assertIn("1797208881278.jpg", message)

    def test_validate_scene_document_pair_rejects_manifest_without_scene_id_or_assets(self):
        from sync_drive_transfer import validate_scene_document_pair
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            scene_id = "S04_schlafzimmer_growzelt"
            manifest = root / f"{scene_id}_manifest.json"
            summary = root / f"{scene_id}_summary.md"
            manifest.write_text(json.dumps({
                "schema_version": 1,
                "scene": scene_id,
                "inventory": [{"id": "bedroom-base"}],
            }), encoding="utf-8")
            summary.write_text("# S04 summary\\n", encoding="utf-8")
            with self.assertRaisesRegex(ValueError, "missing or mismatched scene identifier"):
                validate_scene_document_pair(manifest, summary, scene_id)

    def test_validate_scene_document_pair_accepts_utf8_bom_manifest(self):
        from sync_drive_transfer import validate_scene_document_pair
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            scene_id = "S02_seedshop"
            manifest = root / f"{scene_id}_manifest.json"
            summary = root / f"{scene_id}_summary.md"
            payload = {
                "scene_id": scene_id,
                "assets": [{
                    "id": "seedshop-test",
                    "repo_path": "game_assets/scenes/S02_seedshop/test__full__raw_NEW.png"
                }]
            }
            manifest.write_text("\ufeff" + json.dumps(payload), encoding="utf-8")
            summary.write_text("| Asset |\n|---|\n| test__full__raw_NEW.png |\n", encoding="utf-8")
            self.assertEqual(validate_scene_document_pair(manifest, summary, scene_id), 1)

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

    def test_scene_scoped_api_listing_does_not_descend_into_other_folders(self):
        pages = {
            ("'root' in parents and trashed = false", None): {
                "files": [
                    {"id": "selected-folder", "name": "S06_stadtstrasse_02",
                     "mimeType": "application/vnd.google-apps.folder"},
                    {"id": "other-folder", "name": "S03_wohnzimmer",
                     "mimeType": "application/vnd.google-apps.folder"},
                    {"id": "root-image", "name": "root.png", "mimeType": "image/png"},
                ]
            },
            ("'selected-folder' in parents and trashed = false", None): {
                "files": [{"id": "selected-image", "name": "street.png", "mimeType": "image/png"}]
            },
        }
        session = FakeSession(pages)
        files = list(_iter_drive_files(
            session, "root", "test-token", scene_id="S06_stadtstrasse_02"
        ))
        self.assertEqual(
            [(file_id, relative.as_posix()) for file_id, relative in files],
            [("selected-image", "S06_stadtstrasse_02/street.png")],
        )
        self.assertNotIn(("'other-folder' in parents and trashed = false", None), session.calls)

    def test_scene_scoped_api_listing_requires_the_requested_folder(self):
        pages = {
            ("'root' in parents and trashed = false", None): {
                "files": [{"id": "other-folder", "name": "S03_wohnzimmer",
                           "mimeType": "application/vnd.google-apps.folder"}]
            }
        }
        with self.assertRaisesRegex(FileNotFoundError, "S06_stadtstrasse_02"):
            list(_iter_drive_files(
                FakeSession(pages), "root", "test-token", scene_id="S06_stadtstrasse_02"
            ))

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

            def fake_download(folder_id, dest, scene_id=None):
                dest.mkdir(parents=True, exist_ok=True)
                manifest = {"scene_id": "S06_stadtstrasse_02", "assets": [{
                    "id": "street",
                    "source_filename": "street.png",
                    "repo_path": "game_assets/scenes/S06_stadtstrasse_02/l1_base/street__full__raw_NEW.png",
                }]}
                (dest / "S06_stadtstrasse_02_manifest.json").write_text(json.dumps(manifest), encoding="utf-8")
                (dest / "S06_stadtstrasse_02_summary.md").write_text(
                    "| Asset |\n|---|\n| street__full__raw_NEW.png |\n", encoding="utf-8"
                )
                (dest / "S06_stadtstrasse_02_layout.json").write_text(json.dumps({
                    "scene_id": "S06_stadtstrasse_02",
                    "canvas": {"width": 1920, "height": 1080},
                    "clips": {}, "moving_tracks": [], "slots": [],
                }), encoding="utf-8")
                (dest / "S03_wohnzimmer_manifest.json").write_text("{}", encoding="utf-8")
                (dest / "street.png").write_bytes(b"street")
                (dest / "room.png").write_bytes(b"room")
                return 6

            with patch("sync_drive_transfer._download", side_effect=fake_download):
                result = __import__("sync_drive_transfer").sync_transfer(
                    root=root, workdir=work, qa_dir=qa, scene_id="S06_stadtstrasse_02",
                    timestamp="20261215T000000Z",
                )

            selected = root / "scenes/S06_stadtstrasse_02/l1_base/street__full__raw_NEW.png"
            unrelated = root / "scenes/S03_wohnzimmer/l1_base/room__full__raw_NEW.png"
            self.assertTrue(selected.is_file())
            self.assertFalse(unrelated.exists())
            transfer_logs = root / "_transfer_logs/20261215T000000Z_drive-transfer"
            self.assertTrue((transfer_logs / "S06_stadtstrasse_02_manifest.json").is_file())
            self.assertTrue((transfer_logs / "S06_stadtstrasse_02_summary.md").is_file())
            self.assertTrue((transfer_logs / "S06_stadtstrasse_02_layout.json").is_file())
            self.assertFalse((transfer_logs / "S03_wohnzimmer_manifest.json").exists())
            self.assertEqual(result["scene_report"]["layout_file"], "S06_stadtstrasse_02_layout.json")
            self.assertEqual(result["copied"], 4)


    def test_s01_scene_sync_rejects_a_missing_layout_document(self):
        import sync_drive_transfer

        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            root = base / "game_assets"
            root.mkdir()
            work = base / "drive-transfer"

            def fake_download(folder_id, dest, scene_id=None):
                dest.mkdir(parents=True, exist_ok=True)
                (dest / "S01_growshop_manifest.json").write_text(json.dumps({
                    "scene_id": "S01_growshop",
                    "assets": [{
                        "id": "counter",
                        "repo_path": "game_assets/scenes/S01_growshop/l1_base/counter__full__raw_NEW.png",
                    }],
                }), encoding="utf-8")
                (dest / "S01_growshop_summary.md").write_text(
                    "| Asset |\\n|---|\\n| counter__full__raw_NEW.png |\\n", encoding="utf-8"
                )
                return 2

            with patch("sync_drive_transfer._download", side_effect=fake_download):
                with self.assertRaisesRegex(RuntimeError, "requires exactly one layout JSON"):
                    sync_drive_transfer.sync_transfer(
                        root=root, workdir=work, qa_dir=base / "qa", scene_id="S01_growshop"
                    )

    def test_s01_sync_filters_the_shared_transfer_root_by_scene_id(self):
        import sync_drive_transfer
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            root = base / "game_assets"
            root.mkdir()
            calls = []

            def fake_download(folder_id, dest, scene_id=None):
                calls.append((folder_id, scene_id))
                dest.mkdir(parents=True, exist_ok=True)
                (dest / "S01_growshop_manifest.json").write_text(json.dumps({
                    "scene_id": "S01_growshop",
                    "assets": [{"id": "counter", "repo_path": "game_assets/scenes/S01_growshop/l1_base/counter__full__raw_NEW.png"}],
                }), encoding="utf-8")
                (dest / "S01_growshop_summary.md").write_text(
                    "| Asset |\\n|---|\\n| counter__full__raw_NEW.png |\\n", encoding="utf-8"
                )
                (dest / "S01_growshop_layout.json").write_text(json.dumps({
                    "scene_id": "S01_growshop",
                    "schema_version": "2.0",
                    "global_scale": {
                        "virtual_pixels_per_game_meter": 120,
                        "game_meters_per_virtual_pixel": 0.0083333333,
                    },
                    "canvas": {"width": 1920, "height": 1080},
                    "full_layers": {"base": ["counter"]},
                    "clips": {}, "moving_tracks": [], "slots": [],
                }), encoding="utf-8")
                return 3

            with patch("sync_drive_transfer._download", side_effect=fake_download):
                sync_drive_transfer.sync_transfer(
                    folder_id="main-transfer-folder",
                    root=root,
                    workdir=base / "drive",
                    qa_dir=base / "qa",
                    scene_id="S01_growshop",
                )

            self.assertEqual(
                calls,
                [("main-transfer-folder", "S01_growshop")],
            )
            archived_layouts = list((root / "_transfer_logs").glob("*/S01_growshop_layout.json"))
            self.assertEqual(len(archived_layouts), 1)


    def test_zero_download_fails_closed_before_importing_partial_files(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            root = base / "game_assets"
            existing = root / "scenes/S06_stadtstrasse_02/l1_base/street__full__raw_NEW.png"
            existing.parent.mkdir(parents=True)
            existing.write_bytes(b"known-good")
            work = base / "drive-transfer"

            def partial_download(folder_id, dest, scene_id=None):
                dest.mkdir(parents=True, exist_ok=True)
                (dest / "partial.png").write_bytes(b"partial-transfer")
                return 0

            with patch("sync_drive_transfer._download", side_effect=partial_download):
                with self.assertRaisesRegex(RuntimeError, "downloaded no files"):
                    __import__("sync_drive_transfer").sync_transfer(
                        root=root, workdir=work, scene_id="S06_stadtstrasse_02"
                    )

            self.assertEqual(existing.read_bytes(), b"known-good")
            self.assertFalse((root / "_inbox_unmapped/partial.png").exists())


class DriveHardeningTests(unittest.TestCase):
    SCENE = "S06_stadtstrasse_02"

    def _run_scene_sync(self, fake_download, *, mapping=None):
        import json
        import sync_drive_transfer
        base = Path(self._temp.name)
        root = base / "game_assets"
        root.mkdir(exist_ok=True)
        if mapping is not None:
            (root / "transfer_mapping.json").write_text(json.dumps(mapping), encoding="utf-8")
        with patch("sync_drive_transfer._download", side_effect=fake_download):
            result = sync_drive_transfer.sync_transfer(
                root=root, workdir=base / "drive", qa_dir=base / "qa",
                scene_id=self.SCENE, timestamp="20261215T000000Z",
            )
        return root, base / "qa", result

    def setUp(self):
        self._temp = tempfile.TemporaryDirectory()

    def tearDown(self):
        self._temp.cleanup()

    def test_identical_transfer_documents_are_archived_only_once(self):
        import sync_drive_transfer

        def download(folder_id, dest, scene_id=None):
            dest.mkdir(parents=True, exist_ok=True)
            (dest / f"{self.SCENE}_manifest.json").write_text(json.dumps({
                "scene_id": self.SCENE,
                "assets": [{"id": "street", "repo_path": f"game_assets/scenes/{self.SCENE}/l1_base/street__full__raw_NEW.png"}],
            }), encoding="utf-8")
            (dest / f"{self.SCENE}_summary.md").write_text(
                "| Asset |\\n|---|\\n| street__full__raw_NEW.png |\\n", encoding="utf-8"
            )
            return 2

        root = Path(self._temp.name) / "game_assets"
        root.mkdir(exist_ok=True)
        for timestamp in ("20261215T010000Z", "20261215T020000Z"):
            with patch("sync_drive_transfer._download", side_effect=download):
                sync_drive_transfer.sync_transfer(
                    root=root,
                    workdir=Path(self._temp.name) / "drive",
                    qa_dir=Path(self._temp.name) / "qa",
                    scene_id=self.SCENE,
                    timestamp=timestamp,
                )

        archives = [path for path in (root / "_transfer_logs").iterdir() if path.is_dir()]
        self.assertEqual(len(archives), 1)
        self.assertEqual(len(list(archives[0].iterdir())), 2)

    def test_failed_download_reports_every_cause_and_never_continues(self):
        import os
        import sync_drive_transfer
        broken = Mock(side_effect=RuntimeError("Cannot retrieve the folder information"))
        with patch.dict(os.environ, {}, clear=True), \
                patch("sync_drive_transfer._gdown", broken), \
                tempfile.TemporaryDirectory() as temp:
            with self.assertRaises(RuntimeError) as caught:
                sync_drive_transfer._download("folder", Path(temp))
        message = str(caught.exception)
        self.assertIn("nothing was imported", message)
        self.assertIn("Cannot retrieve the folder information", message)

    def test_scene_run_rejects_manifest_without_scene_identity_when_summary_is_missing(self):
        def download_without_summary(folder_id, dest, scene_id=None):
            dest.mkdir(parents=True, exist_ok=True)
            (dest / f"{self.SCENE}_manifest.json").write_text("{}", encoding="utf-8")
            (dest / "street.png").write_bytes(b"x")
            return 2

        with self.assertRaisesRegex(RuntimeError, "missing or mismatched scene identifier"):
            self._run_scene_sync(download_without_summary)
        self.assertFalse((Path(self._temp.name) / "game_assets/_inbox_unmapped").exists())

    def test_other_scenes_conflicting_mapping_does_not_break_selected_scene(self):
        import json
        repo_mapping = {"items": [{
            "source_filename": "room.png",
            "repo_target_path": "game_assets/scenes/S03_wohnzimmer/l1_base/room__full__raw_NEW.png",
        }]}

        def download(folder_id, dest, scene_id=None):
            dest.mkdir(parents=True, exist_ok=True)
            (dest / f"{self.SCENE}_manifest.json").write_text(json.dumps({
                "scene_id": self.SCENE,
                "assets": [{
                    "id": "street",
                    "source_filename": "street.png",
                    "repo_path": f"game_assets/scenes/{self.SCENE}/l1_base/street__full__raw_NEW.png",
                }],
            }), encoding="utf-8")
            (dest / f"{self.SCENE}_summary.md").write_text(
                "| Asset |\n|---|\n| street__full__raw_NEW.png |\n", encoding="utf-8"
            )
            # Another scene's manifest and mapping disagree with the repository mapping.
            (dest / "S03_wohnzimmer_manifest.json").write_text(json.dumps({"items": [{
                "source_filename": "room.png",
                "repo_target_path": "game_assets/scenes/S03_wohnzimmer/l1_base/OTHER__full__raw_NEW.png",
            }]}), encoding="utf-8")
            (dest / "transfer_mapping.json").write_text(json.dumps({"items": [{
                "source_filename": "room.png",
                "repo_target_path": "game_assets/scenes/S03_wohnzimmer/l1_base/OTHER2__full__raw_NEW.png",
            }]}), encoding="utf-8")
            (dest / "street.png").write_bytes(b"street")
            (dest / "room.png").write_bytes(b"room")
            return 5

        root, qa, result = self._run_scene_sync(download, mapping=repo_mapping)
        self.assertEqual(result["errors"], [])
        self.assertTrue((root / f"scenes/{self.SCENE}/l1_base/street__full__raw_NEW.png").is_file())
        self.assertFalse((root / "scenes/S03_wohnzimmer").exists())
        saved = json.loads((root / "transfer_mapping.json").read_text(encoding="utf-8"))
        # Out-of-scene Drive mapping entries are ignored; the repository mapping stays untouched.
        self.assertEqual(saved, repo_mapping)

    def test_scene_report_lists_transfers_and_unmapped_sources(self):
        import json

        def download(folder_id, dest, scene_id=None):
            dest.mkdir(parents=True, exist_ok=True)
            (dest / f"{self.SCENE}_manifest.json").write_text(json.dumps({
                "scene_id": self.SCENE,
                "assets": [{"id": "street", "repo_path": f"game_assets/scenes/{self.SCENE}/l1_base/street__full__raw_NEW.png"}],
            }), encoding="utf-8")
            (dest / f"{self.SCENE}_summary.md").write_text(
                "| Asset |\\n|---|\\n| street__full__raw_NEW.png |\\n", encoding="utf-8"
            )
            (dest / "transfer_mapping.json").write_text(json.dumps({"items": [{
                "source_filename": "street.png",
                "repo_target_path": f"game_assets/scenes/{self.SCENE}/l1_base/street__full__raw_NEW.png",
            }]}), encoding="utf-8")
            (dest / "street.png").write_bytes(b"street")
            (dest / "mystery.png").write_bytes(b"unknown")
            return 4

        root, qa, result = self._run_scene_sync(download)
        report = json.loads((qa / "scene_sync_report.json").read_text(encoding="utf-8"))
        self.assertEqual(report["unmapped_sources"], ["mystery.png"])
        self.assertEqual(
            [(item["source"], item["status"]) for item in report["transfers"]],
            [("street.png", "copied")],
        )
        self.assertFalse((root / "_inbox_unmapped").exists())

    def test_existing_manifest_and_mapping_helpers_stay_backward_compatible(self):
        import json
        from sync_drive_transfer import _manifest, merge_transfer_mapping_data
        drive = Path(self._temp.name) / "drive"
        drive.mkdir()
        repo = Path(self._temp.name) / "transfer_mapping.json"
        repo.write_text(json.dumps({"items": [{
            "source_filename": "shared.jpg",
            "repo_target_path": "game_assets/scenes/S01_growshop/a__full__raw_NEW.jpg",
        }]}), encoding="utf-8")
        (drive / "transfer_mapping.json").write_text(json.dumps({"items": [{
            "source_filename": "shared.jpg",
            "repo_target_path": "game_assets/scenes/S01_growshop/b__full__raw_NEW.jpg",
        }]}), encoding="utf-8")
        mapping, _ = _manifest(drive, repo)
        self.assertEqual(mapping["shared.jpg"], "game_assets/scenes/S01_growshop/a__full__raw_NEW.jpg")
        with self.assertRaisesRegex(ValueError, "repo_target_path"):
            merge_transfer_mapping_data(
                {"items": [{"source_filename": "s.jpg", "repo_target_path": "a"}]},
                {"items": [{"source_filename": "s.jpg", "repo_target_path": "b"}]},
            )


if __name__ == "__main__":
    unittest.main()


class SceneDocumentInventoryTests(unittest.TestCase):
    def test_manifest_and_markdown_inventory_must_match(self):
        import json
        import tempfile
        from pathlib import Path
        from sync_drive_transfer import validate_scene_document_pair
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            manifest = root / "S01_growshop_updates_manifest.json"
            guide = root / "S01_growshop_updates_guide.md"
            assets = [
                {"id": "one", "repo_path": "game_assets/scenes/S01_growshop/l1_base/one__full__raw_NEW.png"},
                {"id": "two", "repo_path": "game_assets/scenes/S01_growshop/l2_dynamic/two__loop4x1__l_NEW.png"},
            ]
            manifest.write_text(json.dumps({"scene_id": "S01_growshop", "assets": assets}), encoding="utf-8")
            guide.write_text("| Datei | Typ |\\n|---|---|\\n| `one__full__raw_NEW.png` | Base |\\n| `two__loop4x1__l_NEW.png` | Loop |\\n", encoding="utf-8")
            self.assertEqual(validate_scene_document_pair(manifest, guide, "S01_growshop"), 2)
            guide.write_text("| Datei |\\n|---|\\n| `one__full__raw_NEW.png` |\\n", encoding="utf-8")
            with self.assertRaisesRegex(ValueError, "inventory mismatch"):
                validate_scene_document_pair(manifest, guide, "S01_growshop")

    def test_manifest_accepts_canonical_scene_id_without_scene_field(self):
        import json
        import tempfile
        from pathlib import Path
        from sync_drive_transfer import validate_scene_document_pair
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            manifest = root / "S01_growshop_manifest.json"
            guide = root / "S01_growshop_summary.md"
            manifest.write_text(json.dumps({
                "scene_id": "S01_growshop",
                "assets": [{
                    "id": "counter",
                    "repo_path": "game_assets/scenes/S01_growshop/l1_base/counter__full__raw_NEW.png",
                }],
            }), encoding="utf-8")
            guide.write_text(
                "| Datei | Typ |\\n|---|---|\\n| `counter__full__raw_NEW.png` | Base |\\n",
                encoding="utf-8",
            )
            self.assertEqual(validate_scene_document_pair(manifest, guide, "S01_growshop"), 1)


class StrictSceneIdContractTests(unittest.TestCase):
    def test_manifest_rejects_legacy_scene_field_without_scene_id(self):
        import json, tempfile
        from pathlib import Path
        from sync_drive_transfer import validate_scene_document_pair
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            manifest = root / "S01_growshop_manifest.json"
            guide = root / "S01_growshop_summary.md"
            manifest.write_text(json.dumps({"scene": "S01_growshop", "assets": [{"id": "counter", "repo_path": "game_assets/scenes/S01_growshop/l1_base/counter__full__raw_NEW.png"}]}), encoding="utf-8")
            guide.write_text("| Datei | Typ |\\n|---|---|\\n| `counter__full__raw_NEW.png` | Base |\\n", encoding="utf-8")
            with self.assertRaisesRegex(ValueError, "missing or mismatched scene identifier"):
                validate_scene_document_pair(manifest, guide, "S01_growshop")

    def test_manifest_index_id_and_double_dash_guide_columns_validate_cleanly(self):
        import json, tempfile
        from pathlib import Path
        from sync_drive_transfer import validate_scene_document_pair
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            manifest = root / "S03_wohnzimmer_manifest.json"
            guide = root / "S03_wohnzimmer_summary.md"
            manifest.write_text(
                "\ufeff" + json.dumps({
                    "scene_id": "S03_wohnzimmer",
                    "assets": [{
                        "index": 1,
                        "repo_target_path": "game_assets/scenes/S03_wohnzimmer/l1_base/cleanplate__full__raw_NEW.jpg",
                    }],
                }),
                encoding="utf-8",
            )
            guide.write_text(
                "| Drive | Target |\n|---|---|\n"
                "| `scenes--S03_wohnzimmer--l1_base--cleanplate__full__raw_NEW.jpg` "
                "| `game_assets/scenes/S03_wohnzimmer/l1_base/cleanplate__full__raw_NEW.jpg` |\n",
                encoding="utf-8",
            )
            self.assertEqual(validate_scene_document_pair(manifest, guide, "S03_wohnzimmer"), 1)

    def test_scene_scoped_manifest_and_merge_ignore_unrelated_scene_mapping_conflicts(self):
        import json, tempfile
        from pathlib import Path
        from sync_drive_transfer import _manifest, merge_transfer_mapping_data

        repo_data = {
            "items": [
                {
                    "source_filename": "1797155286220.jpg",
                    "repo_target_path": "game_assets/scenes/S06_stadtstrasse_01/l1_base/old__full__raw_NEW.jpg",
                },
                {
                    "source_filename": "1797155286220.jpg",
                    "repo_target_path": "game_assets/scenes/S01_growshop/l0_behind/sky_street_day__full__raw_NEW.jpg",
                },
                {
                    "source_filename": "001.jpg",
                    "repo_target_path": "game_assets/scenes/S02_seedshop/l1_base/cleanplate__full__raw_NEW.jpg",
                },
            ]
        }
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            work = base / "work"
            work.mkdir()
            repo_mapping = base / "transfer_mapping.json"
            repo_mapping.write_text(json.dumps(repo_data), encoding="utf-8")

            mapping, _ = _manifest(work, repo_mapping, scene_id="S02_seedshop")
            self.assertEqual(
                mapping.get("001.jpg"),
                "game_assets/scenes/S02_seedshop/l1_base/cleanplate__full__raw_NEW.jpg",
            )
            self.assertNotIn("1797155286220.jpg", mapping)

            with self.assertRaisesRegex(ValueError, "conflicting targets"):
                _manifest(work, repo_mapping, scene_id=None)

            merged = merge_transfer_mapping_data(repo_data, {"items": []}, scene_id="S02_seedshop")
            self.assertEqual(len(merged["items"]), 3)

            conflicting_s02 = {
                "items": [
                    {
                        "source_filename": "001.jpg",
                        "repo_target_path": "game_assets/scenes/S02_seedshop/l1_base/a__full__raw_NEW.jpg",
                    },
                    {
                        "source_filename": "001.jpg",
                        "repo_target_path": "game_assets/scenes/S02_seedshop/l1_base/b__full__raw_NEW.jpg",
                    },
                ]
            }
            repo_mapping.write_text(json.dumps(conflicting_s02), encoding="utf-8")
            with self.assertRaisesRegex(ValueError, "conflicting targets"):
                _manifest(work, repo_mapping, scene_id="S02_seedshop")

    def test_repository_transfer_mapping_has_no_conflicting_source_filenames(self):
        import json
        from pathlib import Path
        from sync_drive_transfer import _mapping_entries, _source_key

        repo_mapping = Path(__file__).resolve().parents[2] / "game_assets" / "transfer_mapping.json"
        data = json.loads(repo_mapping.read_text(encoding="utf-8"))
        seen: dict[str, str] = {}
        for item in _mapping_entries(data, "Repository transfer_mapping.json", strict=True):
            key = _source_key(item["source_filename"])
            target = item["repo_target_path"]
            if key in seen:
                self.assertEqual(
                    seen[key], target,
                    f"Conflicting repository mapping for {item['source_filename']}: {seen[key]} vs {target}",
                )
            seen[key] = target

    def test_s08_numeric_drive_filenames_map_to_verified_manifest_assets(self):
        import json
        from pathlib import Path
        from sync_drive_transfer import _mapping_entries, _source_key

        repo_mapping = Path(__file__).resolve().parents[2] / "game_assets" / "transfer_mapping.json"
        data = json.loads(repo_mapping.read_text(encoding="utf-8"))
        entries = {
            _source_key(item["source_filename"]): item["repo_target_path"]
            for item in _mapping_entries(data, "Repository transfer_mapping.json", strict=True)
        }
        expected = {
            "1797562053830.jpg": "game_assets/scenes/S08_stadtpark/l4_fx_light/park_evening_mist__full__raw_NEW.png",
            "1797562394216.jpg": "game_assets/scenes/S08_stadtpark/l2_dynamic/buddy_alex_walk__loop3x2__l_NEW.png",
            "1797562398530.jpg": "game_assets/scenes/S08_stadtpark/l2_dynamic/buddy_sam_sit_walk__loop4x2__l_NEW.png",
            "1797562401832.jpg": "game_assets/scenes/S08_stadtpark/l2_dynamic/buddy_marco_sit_run__loop4x2__l_NEW.png",
            "1797562404436.jpg": "game_assets/scenes/S08_stadtpark/l2_dynamic/patrol_officer_night_walk__loop3x2__l_NEW.png",
            "1797562407813.jpg": "game_assets/scenes/S08_stadtpark/l2_dynamic/witness_dogwalker_park__loop3x2__m_NEW.png",
            "1797562410472.jpg": "game_assets/scenes/S08_stadtpark/l2_dynamic/park_animals_squirrel_bird__loop4x2__s_NEW.png",
            "1797562414829.jpg": "game_assets/scenes/S08_stadtpark/l2_dynamic/park_ambient_leaves_moths__loop4x2__s_NEW.png",
            "1797562421919.jpg": "game_assets/scenes/S08_stadtpark/l2_dynamic/hangout_prop_loops__loop4x2__s_NEW.png",
        }
        for source, target in expected.items():
            self.assertEqual(entries.get(source), target, f"Missing or incorrect S08 mapping for {source}")

    def test_logical_layer_asset_markdown_table_validates_and_fails_closed_on_mismatch(self):
        import json, tempfile
        from pathlib import Path
        from sync_drive_transfer import validate_scene_document_pair

        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            manifest = root / "S03_wohnzimmer_manifest.json"
            guide = root / "S03_wohnzimmer_summary.md"
            manifest.write_text(json.dumps({
                "scene_id": "S03_wohnzimmer",
                "assets": [
                    {
                        "index": 1,
                        "repo_target_path": "game_assets/scenes/S03_wohnzimmer/l1_base/cleanplate__full__raw_NEW.jpg",
                    },
                    {
                        "index": 2,
                        "repo_target_path": "game_assets/scenes/S03_wohnzimmer/l2_dynamic/tv_weather__loop4x3__m_NEW.jpg",
                    },
                ],
            }), encoding="utf-8")
            guide.write_text(
                "| Nr. | Asset | Layer | Format |\n|---|---|---|---|\n"
                "| 01 | `l1_base/cleanplate` | `l1_base` | `full` |\n"
                "| 02 | `l2_dynamic/tv_weather` | `l2_dynamic` | `4x3-Sequenz` |\n",
                encoding="utf-8",
            )
            self.assertEqual(validate_scene_document_pair(manifest, guide, "S03_wohnzimmer"), 2)

            guide.write_text(
                "| Nr. | Asset | Layer | Format |\n|---|---|---|---|\n"
                "| 01 | `l1_base/cleanplate` | `l1_base` | `full` |\n",
                encoding="utf-8",
            )
            with self.assertRaisesRegex(ValueError, "inventory mismatch.*tv_weather"):
                validate_scene_document_pair(manifest, guide, "S03_wohnzimmer")





class SceneScopedTransferCliTests(unittest.TestCase):
    def test_scene_run_fails_with_all_unmapped_sources_and_manifest_count(self):
        import contextlib
        import io
        import sync_drive_transfer

        unmapped = [
            "S04_schlafzimmer_growzelt/1797208881278.jpg",
            "S04_schlafzimmer_growzelt/1797208883207.jpg",
        ]
        result = {
            "downloaded": 4,
            "errors": [],
            "scene_report": {
                "scene_id": "S04_schlafzimmer_growzelt",
                "manifest_asset_count": 30,
                "transfers": [],
                "out_of_scene_sources": [],
                "unmapped_sources": unmapped,
            },
        }
        output = io.StringIO()
        with patch.object(sync_drive_transfer, "sync_transfer", return_value=result), patch(
            "sys.argv", ["sync_drive_transfer.py", "--scene-id", "S04_schlafzimmer_growzelt"]
        ), contextlib.redirect_stdout(output):
            status = sync_drive_transfer.main()

        self.assertEqual(status, 1)
        self.assertIn("30 manifest asset entries", output.getvalue())
        self.assertIn("0 mapped image files", output.getvalue())
        self.assertIn("2 unmapped Drive files", output.getvalue())
        for source in unmapped:
            self.assertIn(source, output.getvalue())


class IgnoredSourceMappingTests(unittest.TestCase):
    def test_scene_specific_ignored_sources_are_reported_as_explicit_exclusions(self):
        data = {"ignored_sources": [
            {"scene_id": "S08_stadtpark", "source_filename": "1797581753700.jpg",
             "reason": "Alternative front-facing sheet; side-view source selected."},
            {"scene_id": "S09_other", "source_filename": "other.jpg", "reason": "Other scene."}
        ]}
        ignored = _ignored_source_reasons(data, "S08_stadtpark")
        self.assertEqual(
            ignored,
            {"1797581753700.jpg": "Alternative front-facing sheet; side-view source selected."}
        )

    def test_ignored_sources_require_a_documented_reason(self):
        with self.assertRaisesRegex(ValueError, "requires source_filename and reason"):
            _ignored_source_reasons({"ignored_sources": [
                {"scene_id": "S08_stadtpark", "source_filename": "ignored.jpg"}
            ]}, "S08_stadtpark")
