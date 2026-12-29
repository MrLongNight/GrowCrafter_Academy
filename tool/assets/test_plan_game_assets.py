"""Tests for incremental asset planning and render-vs-metadata invalidation."""
import hashlib
import json
import tempfile
import unittest
from pathlib import Path

from plan_game_assets import build_plan, PROCESSOR_VERSION, _render_parameters, _integration_parameters
from process_game_assets import parse_source_name


class AssetPlanTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.base = Path(self.temp.name)
        self.root = self.base / "game_assets"
        self.folder = self.root / "scenes" / "S03_wohnzimmer" / "l2_dynamic"
        self.folder.mkdir(parents=True)
        self.source = self.folder / "fan__loop4x2__m_NEW.png"
        self.source.write_bytes(b"synthetic-source-v1")
        self.index_path = self.root / "scenes" / "S03_wohnzimmer" / "ASSET_IMPORT_INDEX.json"
        self._write_index(fps=6)

    def tearDown(self):
        self.temp.cleanup()

    def _write_index(self, fps):
        record = {
            "id": "fan",
            "target_path": "game_assets/scenes/S03_wohnzimmer/l2_dynamic/fan__loop4x2__m_NEW.png",
            "layout": "row_groups",
            "columns": 4,
            "rows": 2,
            "frame_count": 8,
            "frames_per_sequence": 4,
            "sequences": [
                {"id": "ceiling_fan", "row": 1, "fps": fps, "playback": "loop", "order": [1, 2, 3, 4]},
                {"id": "table_fan", "row": 2, "fps": 5, "playback": "loop", "order": [1, 2, 3, 4]},
            ],
            "integration_resolved": {
                "layout": "row_groups",
                "sequences": [
                    {"id": "ceiling_fan", "row": 1, "fps": fps, "playback": "loop", "order": [1, 2, 3, 4]},
                    {"id": "table_fan", "row": 2, "fps": 5, "playback": "loop", "order": [1, 2, 3, 4]},
                ],
                "background": "magenta_#FF00FE",
                "anchor_source": "bottom_center",
            },
            "background": "magenta_#FF00FE",
            "anchor_source": "bottom_center",
        }
        self.index_path.write_text(json.dumps({
            "schema_version": 2, "scene": "S03_wohnzimmer", "assets": [record]
        }), encoding="utf-8")

    def _first_plan_and_write_ledger(self):
        plan = build_plan(self.root)
        self.assertEqual(len(plan["render"]), 1)
        item = plan["render"][0]
        self.assertEqual(item["source"], "scenes/S03_wohnzimmer/l2_dynamic/fan__loop4x2__m_NEW.png")
        ledger = {"schema_version": 1, "sources": {
            item["source"]: {
                "sha256": item["sha256"],
                "processor_version": item["processor_version"],
                "params_hash": item["params_hash"],
                "render_params_hash": item["render_params_hash"],
                "integration_hash": item["integration_hash"],
                "outputs": item["outputs"],
                "processed_at": "2026-12-13T00:00:00Z",
            }
        }}
        state = self.root / "_state"
        state.mkdir(parents=True, exist_ok=True)
        (state / "processed_sources.json").write_text(json.dumps(ledger), encoding="utf-8")
        for relative in item["outputs"]:
            stem_path = self.root / relative
            output = stem_path.with_name(stem_path.name + "_QA.webp")
            output.parent.mkdir(parents=True, exist_ok=True)
            output.write_bytes(b"existing-qa-output")
        return item

    def test_new_source_is_planned_for_render(self):
        plan = build_plan(self.root)
        self.assertEqual(len(plan["render"]), 1)
        self.assertFalse(plan["metadata_only"])
        self.assertFalse(plan["skip"])
        self.assertEqual(plan["render"][0]["reason"], "new_source")

    def test_unchanged_source_with_all_outputs_is_skipped(self):
        self._first_plan_and_write_ledger()
        plan = build_plan(self.root)
        self.assertEqual(plan["render"], [])
        self.assertEqual(plan["metadata_only"], [])
        self.assertEqual(len(plan["skip"]), 1)

    def test_integration_only_change_is_metadata_only(self):
        self._first_plan_and_write_ledger()
        self._write_index(fps=8)
        plan = build_plan(self.root)
        self.assertEqual(plan["render"], [])
        self.assertEqual(len(plan["metadata_only"]), 1)
        self.assertEqual(plan["metadata_only"][0]["reason"], "integration_changed: runtime metadata only")

    def test_source_sha_change_requires_render(self):
        self._first_plan_and_write_ledger()
        self.source.write_bytes(b"synthetic-source-v2")
        plan = build_plan(self.root)
        self.assertEqual(len(plan["render"]), 1)
        self.assertEqual(plan["render"][0]["reason"], "source_changed")

    def test_processor_version_change_requires_render(self):
        self._first_plan_and_write_ledger()
        plan = build_plan(self.root, processor_version="test-next-version")
        self.assertEqual(len(plan["render"]), 1)
        self.assertEqual(plan["render"][0]["reason"], "processor_version_changed")

    def test_missing_output_requires_render(self):
        self._first_plan_and_write_ledger()
        plan = build_plan(self.root)
        stem_path = self.root / plan["skip"][0]["outputs"][0]
        stem_path.with_name(stem_path.name + "_QA.webp").unlink()
        plan = build_plan(self.root)
        self.assertEqual(len(plan["render"]), 1)
        self.assertEqual(plan["render"][0]["reason"], "outputs_missing")

    def test_row_group_plan_has_grouped_output_names_and_frames_per_sequence(self):
        plan = build_plan(self.root)
        outputs = plan["render"][0]["outputs"]
        self.assertEqual(len(outputs), 8)
        self.assertTrue(any("_trans_g02_f04" in value for value in outputs))

    def test_renderer_contract_hashes_local_matte_and_transparent_edge_bleed(self):
        info = parse_source_name(self.source)
        params = _render_parameters(info, {
            "background": "magenta_#FF00FE",
            "key_tolerance": 12,
        })

        self.assertEqual(PROCESSOR_VERSION, "2.12.0")
        self.assertEqual(params["key"]["outer_tolerance"], 64.0)
        self.assertEqual(params["key"]["edge_bleed_radius"], 2.0)
        self.assertEqual(
            params["key"]["matte_algorithm"],
            "chroma_excess_projection_v2+despill+rgb_edge_bleed",
        )
        self.assertEqual(params["gutter_aware_slicing"], True)
        self.assertEqual(params["require_transparency"], True)
        self.assertEqual(params["processor_contract"], "image-render-v2.12")

    def test_bare_opaque_and_black_backgrounds_disable_transparency_requirement(self):
        info = parse_source_name(self.source)
        for background in ("opaque", "black", "opaque_no_magenta", "black_#000000"):
            params = _render_parameters(info, {"background": background})
            self.assertFalse(params["require_transparency"], background)

    def test_switching_keying_pipeline_triggers_incremental_rerender(self):
        self._first_plan_and_write_ledger()
        plan = build_plan(self.root, keying_pipeline="two-pass")
        self.assertEqual(len(plan["render"]), 1)
        self.assertEqual(plan["render"][0]["reason"], "render_parameters_changed")
        self.assertEqual(plan["keying_pipeline"], "two-pass")

    def test_render_parameters_use_resolved_background_when_manifest_value_is_null(self):
        info = parse_source_name(self.source)
        integration = {
            "background": None,
            "integration_resolved": {"background": "magenta_#FF00FE"},
        }
        params = _render_parameters(info, integration)
        self.assertEqual(params["key"]["background"], "magenta_#FF00FE")

    def test_incremental_integration_hash_includes_unknown_custom_directives(self):
        integration = {
            "integration_resolved": {"layout": "row_groups"},
            "row_scale_factors": {"row_1": 1.0, "row_2": 0.5},
            "custom_animation": {"easing": "ping_pong"},
        }
        params = _integration_parameters(integration)
        self.assertEqual(params["row_scale_factors"]["row_2"], 0.5)
        self.assertEqual(params["custom_animation"]["easing"], "ping_pong")

    def test_force_without_an_explicit_selector_is_rejected(self):
        with self.assertRaisesRegex(ValueError, "explicit asset selector"):
            build_plan(self.root, force=True)

    def test_force_is_selective_and_never_implicitly_global(self):
        other = self.folder / "curtains__loop4x1__s_NEW.png"
        other.write_bytes(b"other")
        plan = build_plan(self.root, only=["S03_wohnzimmer/fan"], force=True)
        self.assertEqual([item["source"].split("/")[-1] for item in plan["render"]], [self.source.name])
        self.assertEqual(plan["skip"], [])
        self.assertFalse(plan["errors"])


if __name__ == "__main__":
    unittest.main()
