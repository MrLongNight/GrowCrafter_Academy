"""Regression tests for import safety, selection, and processing gates."""
import json
import tempfile
import unittest
from pathlib import Path

from sync_drive_transfer import merge_transfer_mapping_data, _manifest
from process_game_assets import evaluate_qa_gate, process_root, _write_process_summary
from asset_selection import resolve_asset_selection, select_queue_entries
from validate_pipeline_state import validate_pipeline_state, main as validate_main


class MappingMergeTests(unittest.TestCase):
    def test_repo_mapping_is_authoritative_and_new_drive_entries_are_enriched(self):
        with tempfile.TemporaryDirectory() as temp:
            folder = Path(temp)
            (folder / "new.jpg").write_bytes(b"new-drive-source")
            repo = {
                "items": [{
                    "source_filename": "existing.jpg",
                    "repo_target_path": "game_assets/scenes/S01_growshop/l1/cleanplate__full__raw_NEW.jpg",
                    "sequence_layout": "row_groups",
                    "repo_note": "keep-me",
                }]
            }
            drive = {
                "batch_name": "batch-17",
                "items": [
                    {
                        "source_filename": "existing.jpg",
                        "repo_target_path": "game_assets/scenes/S01_growshop/l1/cleanplate__full__raw_NEW.jpg",
                    },
                    {
                        "source_filename": "new.jpg",
                        "repo_target_path": "game_assets/scenes/S01_growshop/l2/props__grid2x2__s_NEW.jpg",
                    },
                ],
            }

            merged = merge_transfer_mapping_data(repo, drive, folder)

            self.assertEqual(len(merged["items"]), 2)
            existing = next(item for item in merged["items"] if item["source_filename"] == "existing.jpg")
            self.assertEqual(existing["sequence_layout"], "row_groups")
            self.assertEqual(existing["repo_note"], "keep-me")
            added = next(item for item in merged["items"] if item["source_filename"] == "new.jpg")
            self.assertEqual(added["batch"], "batch-17")
            self.assertEqual(added["sha256"], __import__("hashlib").sha256(b"new-drive-source").hexdigest())

    def test_mapping_merge_rejects_non_object_repository_root(self):
        with self.assertRaisesRegex(ValueError, "repository mapping root"):
            merge_transfer_mapping_data([], {"items": []})

    def test_new_mapping_entry_requires_a_source_hash(self):
        with tempfile.TemporaryDirectory() as temp:
            drive = {"items": [{
                "source_filename": "missing.jpg",
                "repo_target_path": "game_assets/scenes/S01_growshop/missing__full__raw_NEW.jpg",
            }]}
            with self.assertRaisesRegex(ValueError, "source file"):
                merge_transfer_mapping_data({"items": []}, drive, Path(temp))

    def test_conflicting_repo_target_path_is_rejected(self):
        repo = {"items": [{
            "source_filename": "same.jpg",
            "repo_target_path": "game_assets/scenes/S01_growshop/a__full__raw_NEW.jpg",
        }]}
        drive = {"items": [{
            "source_filename": "same.jpg",
            "repo_target_path": "game_assets/scenes/S01_growshop/b__full__raw_NEW.jpg",
        }]}
        with self.assertRaisesRegex(ValueError, "repo_target_path"):
            merge_transfer_mapping_data(repo, drive)

    def test_manifest_resolution_rejects_drive_target_override(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            drive = base / "drive"
            drive.mkdir()
            repository_mapping = base / "transfer_mapping.json"
            repository_mapping.write_text(json.dumps({
                "items": [{
                    "source_filename": "shared.jpg",
                    "repo_target_path": "game_assets/scenes/S01_growshop/a__full__raw_NEW.jpg",
                    "sequence_layout": "row_groups",
                }]
            }), encoding="utf-8")
            (drive / "transfer_mapping.json").write_text(json.dumps({
                "items": [{
                    "source_filename": "shared.jpg",
                    "repo_target_path": "game_assets/scenes/S01_growshop/b__full__raw_NEW.jpg",
                    "sequence_layout": "single_sequence",
                }]
            }), encoding="utf-8")

            with self.assertRaisesRegex(ValueError, "Mapping conflict"):
                _manifest(drive, repository_mapping)

    def test_manifest_resolution_rejects_sequence_layout_override(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            drive = base / "drive"
            drive.mkdir()
            repository_mapping = base / "transfer_mapping.json"
            target = "game_assets/scenes/S01_growshop/a__loop4x2__s_NEW.jpg"
            repository_mapping.write_text(json.dumps({
                "items": [{
                    "source_filename": "shared.jpg",
                    "repo_target_path": target,
                    "sequence_layout": "row_groups",
                }]
            }), encoding="utf-8")
            (drive / "transfer_mapping.json").write_text(json.dumps({
                "items": [{
                    "source_filename": "shared.jpg",
                    "repo_target_path": target,
                    "sequence_layout": "single_sequence",
                }]
            }), encoding="utf-8")

            with self.assertRaisesRegex(ValueError, "sequence_layout"):
                _manifest(drive, repository_mapping)

    def test_conflicting_sequence_layout_is_rejected(self):
        repo = {"items": [{
            "source_filename": "same.jpg",
            "repo_target_path": "game_assets/scenes/S01_growshop/a__loop4x2__s_NEW.jpg",
            "sequence_layout": "row_groups",
        }]}
        drive = {"items": [{
            "source_filename": "same.jpg",
            "repo_target_path": "game_assets/scenes/S01_growshop/a__loop4x2__s_NEW.jpg",
            "sequence_layout": "single_sequence",
        }]}
        with self.assertRaisesRegex(ValueError, "sequence_layout"):
            merge_transfer_mapping_data(repo, drive)


class DependencyPinTests(unittest.TestCase):
    def test_asset_pipeline_dependencies_are_exactly_pinned_and_used_by_workflow(self):
        requirements = Path(__file__).with_name("requirements.txt")
        self.assertTrue(requirements.is_file())
        lines = [
            line.strip() for line in requirements.read_text(encoding="utf-8").splitlines()
            if line.strip() and not line.lstrip().startswith("#")
        ]
        self.assertTrue(lines)
        self.assertTrue(all("==" in line for line in lines))
        workflow = (
            Path(__file__).resolve().parents[2]
            / ".github" / "workflows" / "assets-process-batch.yml"
        ).read_text(encoding="utf-8")
        self.assertGreaterEqual(workflow.count("-r tool/assets/requirements.txt"), 3)


class QueueSelectorTests(unittest.TestCase):
    def test_bare_queue_asset_name_is_rejected_when_present_in_multiple_scenes(self):
        queue = {"items": [
            {"id": "fan-growshop", "target_path": "game_assets/scenes/S01_growshop/l2_dynamic/fan__loop4x1__m_NEW.png"},
            {"id": "fan-wohnzimmer", "target_path": "game_assets/scenes/S03_wohnzimmer/l2_dynamic/fan__loop4x1__m_NEW.png"},
        ]}
        with self.assertRaisesRegex(ValueError, "ambiguous across scenes"):
            select_queue_entries(queue, ["fan"])


class PipelineStateTests(unittest.TestCase):
    def test_validator_imports_drive_sync_errors_into_gate_report(self):
        import sys
        from unittest.mock import patch
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            root = base / "game_assets"
            root.mkdir()
            build = base / "build"
            build.mkdir()
            report = build / "import_report.json"
            sync_error = build / "sync_error.json"
            sync_error.write_text(json.dumps({
                "errors": ["Drive mapping conflict for source.jpg"],
            }), encoding="utf-8")
            with patch.object(sys, "argv", [
                "validate_pipeline_state.py",
                "--root", str(root),
                "--report", str(report),
            ]):
                exit_code = validate_main()
            self.assertEqual(exit_code, 1)
            saved = json.loads(report.read_text(encoding="utf-8"))
            self.assertIn("Drive mapping conflict for source.jpg", saved["errors"])

    def test_validator_keeps_import_report_errors_as_gate_failures(self):
        import sys
        from unittest.mock import patch
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            root = base / "game_assets"
            root.mkdir()
            report = base / "build" / "import_report.json"
            report.parent.mkdir()
            report.write_text(json.dumps({
                "errors": ["Scene import conflict: cleanplate FPS mismatch"],
                "warnings": [],
            }), encoding="utf-8")
            with patch.object(sys, "argv", [
                "validate_pipeline_state.py",
                "--root", str(root),
                "--report", str(report),
            ]):
                exit_code = validate_main()
            self.assertEqual(exit_code, 1)
            saved = json.loads(report.read_text(encoding="utf-8"))
            self.assertIn("Scene import conflict: cleanplate FPS mismatch", saved["errors"])

    def test_unmapped_inbox_is_an_error_and_lists_files(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp) / "game_assets"
            inbox = root / "_inbox_unmapped"
            inbox.mkdir(parents=True)
            (inbox / "mystery.jpg").write_bytes(b"asset")

            report = validate_pipeline_state(root)

            self.assertTrue(any("mystery.jpg" in error for error in report["errors"]))

    def test_mapping_basename_collision_does_not_cover_multiple_sources(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp) / "game_assets"
            first = root / "scenes" / "S01_growshop" / "l1" / "shared__full__raw_NEW.png"
            second = root / "scenes" / "S03_wohnzimmer" / "l1" / "shared__full__raw_NEW.png"
            first.parent.mkdir(parents=True)
            second.parent.mkdir(parents=True)
            first.write_bytes(b"first")
            second.write_bytes(b"second")
            (root / "transfer_mapping.json").write_text(json.dumps({
                "items": [{
                    "source_filename": first.name,
                    "repo_target_path": "game_assets/scenes/S01_growshop/l1/shared__full__raw_NEW.png",
                }]
            }), encoding="utf-8")

            report = validate_pipeline_state(root)

            self.assertTrue(any("ambiguous" in error.casefold() for error in report["errors"]))

    def test_mapping_target_symlink_cannot_escape_asset_root(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            root = base / "game_assets"
            scene = root / "scenes" / "S01_growshop"
            scene.mkdir(parents=True)
            outside = base / "outside"
            outside.mkdir()
            (outside / "escape__full__raw_NEW.png").write_bytes(b"outside")
            (scene / "linked").symlink_to(outside, target_is_directory=True)
            (root / "transfer_mapping.json").write_text(json.dumps({
                "items": [{
                    "source_filename": "escape__full__raw_NEW.png",
                    "repo_target_path": "game_assets/scenes/S01_growshop/linked/escape__full__raw_NEW.png",
                }]
            }), encoding="utf-8")

            report = validate_pipeline_state(root)

            self.assertTrue(any("escapes" in error.casefold() for error in report["errors"]))

    def test_same_output_stem_with_different_grid_specs_is_an_error(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp) / "game_assets"
            folder = root / "scenes" / "S01_growshop" / "l2_dynamic"
            folder.mkdir(parents=True)
            (folder / "growshop_equipment_catalog__grid3x3__s_NEW.png").write_bytes(b"3x3")
            (folder / "growshop_equipment_catalog__grid4x4__s_NEW.png").write_bytes(b"4x4")

            report = validate_pipeline_state(root)

            self.assertTrue(any("growshop_equipment_catalog" in error for error in report["errors"]))


class WorkflowStructureTests(unittest.TestCase):
    def test_asset_workflow_is_valid_yaml_and_publishes_before_gate(self):
        import shutil
        import subprocess
        workflow = (
            Path(__file__).resolve().parents[2]
            / ".github" / "workflows" / "assets-process-batch.yml"
        )
        ruby = shutil.which("ruby")
        if ruby is None:
            self.skipTest("Ruby/Psych is not installed; no third-party YAML parser is permitted.")
        script = r"""
require "yaml"
workflow = YAML.load_file(ARGV.fetch(0), aliases: true)
abort "workflow root must be a mapping" unless workflow.is_a?(Hash)
jobs = workflow.fetch("jobs")
abort "pipeline must use plan/process/publish jobs" unless %w[plan process publish].all? { |name| jobs.key?(name) }
abort "process job must depend on plan" unless jobs.fetch("process").fetch("needs") == "plan"
abort "publish job must depend on plan and process" unless jobs.fetch("publish").fetch("needs") == %w[plan process]
steps = jobs.values.flat_map { |job| job.fetch("steps") }
names = steps.map { |step| step["name"] }
required = [
  "Import and validate per-scene JSON + Markdown document pairs",
  "Validate repository asset pipeline state",
  "Build incremental image processing plan",
  "Process images from the incremental plan",
  "Commit imported sources, processed assets, metadata & QA reports to main",
  "Gate import and processing results after publish"
]
positions = required.map { |name| names.index(name) }
abort "required workflow steps missing" if positions.any?(&:nil?)
abort "workflow step order is invalid" unless positions == positions.sort
gate = steps.find { |step| step["name"] == required.last }
abort "post-publish gate must run with always()" unless gate.fetch("if").include?("always()")
abort "unsafe rebase strategy remains" if steps.any? { |step| step["run"].to_s.include?("-X theirs") }
audio_step = steps.find { |step| step["name"] == "Process audio (OGG Vorbis 44.1 kHz, Trim/Normalize & Pre-QA)" }
abort "audio processing must emit a structured QA result" unless audio_step.fetch("run").include?("--result-file build/asset-qa/audio_process_result.json")
gate_run = steps.find { |step| step["name"] == "Gate import and processing results after publish" }.fetch("run")
abort "final gate must evaluate audio QA failures" unless gate_run.include?("audio_process_result.json")
publish_commit = steps.find { |step| step["name"] == "Commit imported sources, processed assets, metadata & QA reports to main" }
abort "generated-file rebase recovery must reapply source changes and replan" unless publish_commit.fetch("run").include?("git apply --3way") && publish_commit.fetch("run").include?("plan_game_assets.py")
queue_step = steps.find { |step| step["name"] == "Download optional import_queue.json image sources" }
abort "queue downloads must reject unscoped force" unless queue_step.fetch("run").include?("Force reprocessing requires an explicit asset selector")
process_step = steps.find { |step| step["name"] == "Process images from the incremental plan" }
abort "image processing must consume build/plan.json" unless process_step.fetch("run").include?("--plan build/plan.json")
abort "image processing must not use global --force" if process_step.fetch("run").match?(/args\s*\+=\s*\[--force\]/)
"""
        completed = subprocess.run(
            [ruby, "-e", script, str(workflow)],
            capture_output=True,
            text=True,
            check=False,
        )
        self.assertEqual(completed.returncode, 0, completed.stderr)


class S08ParkCoverExceptionTests(unittest.TestCase):
    def test_custom_regions_are_limited_to_the_exact_s08_asset_and_keep_clear_edges(self):
        from PIL import Image, ImageDraw
        from process_game_assets import _s08_park_cover_regions
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp) / "game_assets"
            source = root / "scenes/S08_stadtpark/l3_occlusion/park_cover_foreground__grid3x1__xl_NEW.png"
            source.parent.mkdir(parents=True)
            image = Image.new("RGB", (2688, 1512), (255, 0, 254))
            draw = ImageDraw.Draw(image)
            draw.rectangle((180, 80, 500, 1400), fill=(20, 20, 20))
            draw.rectangle((620, 90, 1600, 1400), fill=(20, 120, 20))
            draw.rectangle((1500, 940, 2540, 1400), fill=(20, 160, 20))

            cells = _s08_park_cover_regions(source, root, image)

            self.assertEqual(len(cells), 3)
            self.assertEqual([cell.size for cell in cells], [(420, 1415), (1090, 1425), (1230, 605)])
            self.assertIsNone(_s08_park_cover_regions(
                root / "scenes/S01_growshop/l3_occlusion/park_cover_foreground__grid3x1__xl_NEW.png",
                root, image,
            ))

    def test_custom_regions_reject_unverified_source_dimensions(self):
        from PIL import Image
        from process_game_assets import _s08_park_cover_regions
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp) / "game_assets"
            source = root / "scenes/S08_stadtpark/l3_occlusion/park_cover_foreground__grid3x1__xl_NEW.png"
            with self.assertRaisesRegex(ValueError, "2688x1512"):
                _s08_park_cover_regions(source, root, Image.new("RGB", (100, 100)))


class ProcessingGateTests(unittest.TestCase):
    def test_process_root_returns_structured_failures(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp) / "game_assets"
            folder = root / "scenes" / "S01_growshop"
            folder.mkdir(parents=True)
            (folder / "broken__trans__s_NEW.png").write_bytes(b"not-an-image")

            result = process_root(root, Path(temp) / "qa")

            self.assertEqual(result["processed"], 0)
            self.assertEqual(result["skipped"], 0)
            self.assertTrue(result["failed_sources"])
            self.assertEqual(result["fail_frames"], [])

    def test_qa_waivers_only_acknowledge_matching_files(self):
        result = {
            "processed": 1,
            "skipped": 0,
            "failed_sources": [],
            "fail_frames": [
                {"file": "plant_trans_FAIL.webp", "asset": "plant", "reason": "halo"}
            ],
        }
        waivers = {
            "waivers": [{
                "file": "plant_trans_FAIL.webp",
                "reason": "reviewed exception",
                "date": "2026-12-13",
            }]
        }

        self.assertEqual(evaluate_qa_gate(result, waivers), [])
        self.assertEqual(evaluate_qa_gate(result, {"waivers": []}), result["fail_frames"])

    def test_qa_summary_is_written_for_github_step_summary(self):
        import os
        from unittest.mock import patch
        with tempfile.TemporaryDirectory() as temp:
            summary = Path(temp) / "step-summary.md"
            result = {
                "processed": 2, "skipped": 1, "metadata_updated": [],
                "failed_sources": [{"source": "broken.png", "error": "decode"}],
                "fail_frames": [{"file": "plant_FAIL.webp", "asset": "plant", "reason": "halo"}],
            }
            with patch.dict(os.environ, {"GITHUB_STEP_SUMMARY": str(summary)}):
                _write_process_summary(result, Path(temp) / "result.json", result["fail_frames"])
            self.assertTrue(summary.is_file())
            text = summary.read_text(encoding="utf-8")
            self.assertIn("broken.png", text)
            self.assertIn("plant_FAIL.webp", text)

    def test_asset_selector_requires_scene_when_name_is_ambiguous(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp) / "game_assets"
            sources = [
                root / "scenes" / "S01_growshop" / "l2" / "cleanplate__full__raw_NEW.png",
                root / "scenes" / "S03_wohnzimmer" / "l1" / "cleanplate__full__raw_NEW.png",
            ]
            with self.assertRaisesRegex(ValueError, "ambiguous"):
                resolve_asset_selection(["cleanplate"], sources, root)

            selected = resolve_asset_selection(["S01_growshop/cleanplate"], sources, root)
            self.assertEqual(selected, [sources[0]])


if __name__ == "__main__":
    unittest.main()
