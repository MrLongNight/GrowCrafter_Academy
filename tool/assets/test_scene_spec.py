import unittest

from scene_spec import compile_scene_spec, parse_markdown_directives


class MarkdownDirectiveParserTests(unittest.TestCase):
    def test_parses_machine_directive_block_and_source_line(self):
        fence = chr(96) * 3
        guide = "\n".join([
            "# Scene", "",
            fence + "growcrafter-directives",
            '{"scene":"S01_growshop","directives":[{"asset":"fan","sequences":[{"row":1,"fps":6,"playback":"loop"}]}]}',
            fence, ""
        ])
        result = parse_markdown_directives(guide, "S01_growshop")
        self.assertFalse(result["errors"])
        self.assertEqual(result["directives"][0]["asset"], "fan")
        self.assertGreater(result["directives"][0]["source_line"], 1)

    def test_invalid_json_reports_markdown_line_number(self):
        fence = chr(96) * 3
        guide = "\n".join(["# Scene", "", fence + "growcrafter-directives",
                            '{"scene":"S01_growshop", "directives": [', fence, ""])
        result = parse_markdown_directives(guide, "S01_growshop")
        self.assertTrue(result["errors"])
        self.assertIn("line", result["errors"][0].lower())
        self.assertIn("4", result["errors"][0])


class SceneSpecResolutionTests(unittest.TestCase):
    def _manifest(self, **overrides):
        asset = {
            "id": "fan",
            "repo_path": "game_assets/scenes/S03_wohnzimmer/l2_dynamic/fan__loop4x2__m_NEW.png",
            "mode": "loop4x2",
            "columns": 4,
            "rows": 2,
            "frame_count": 8,
            "cells_or_frames": {"fps": 6},
            "background": None,
        }
        asset.update(overrides)
        return {"scene": "S03_wohnzimmer", "assets": [asset]}

    def _guide(self, directive):
        fence = chr(96) * 3
        return "\n".join([fence + "growcrafter-directives",
                           '{"scene":"S03_wohnzimmer","directives":[' + directive + "]}",
                           fence, ""])

    def test_rows_without_layout_is_an_import_error(self):
        result = compile_scene_spec(self._manifest(), "# Guide")
        self.assertTrue(any("layout" in error for error in result["errors"]))

    def test_row_groups_requires_exactly_one_sequence_per_row(self):
        manifest = self._manifest(layout="row_groups")
        result = compile_scene_spec(manifest, self._guide(
            '{"asset":"fan","sequences":[{"row":1,"fps":6}]}'
        ))
        self.assertTrue(any("sequences" in error.lower() and "2" in error for error in result["errors"]))

    def test_row_group_records_derive_frames_per_sequence_without_losing_frame_count(self):
        manifest = self._manifest(layout="row_groups", cells_or_frames={})
        result = compile_scene_spec(manifest, self._guide(
            '{"asset":"fan","sequences":[{"id":"ceiling_fan","row":1,"fps":6},'
            '{"id":"table_fan","row":2,"fps":5}]}'
        ))
        self.assertFalse(result["errors"])
        record = result["assets"][0]
        self.assertEqual(record["frame_count"], 8)
        self.assertEqual(record["frames_per_sequence"], 4)
        self.assertEqual([item["row"] for item in record["sequences"]], [1, 2])
        self.assertEqual(record["sequences"][0]["id"], "ceiling_fan")
        self.assertEqual(record["sequences"][1]["fps"], 5)

    def test_manifest_wins_but_conflicting_explicit_md_fps_is_an_error(self):
        manifest = self._manifest(layout="row_groups", cells_or_frames={"fps": 6})
        result = compile_scene_spec(manifest, self._guide(
            '{"asset":"fan","sequences":[{"row":1,"fps":4},{"row":2,"fps":6}]}'
        ))
        self.assertTrue(result["conflicts"])
        self.assertTrue(any("fps" in error for error in result["errors"]))

    def test_import_waiver_acknowledges_exact_conflict(self):
        manifest = self._manifest(layout="row_groups", cells_or_frames={"fps": 6})
        waivers = {"waivers": [{
            "asset": "fan", "field": "fps", "reason": "explicit reviewed exception", "date": "2026-12-13"
        }]}
        result = compile_scene_spec(manifest, self._guide(
            '{"asset":"fan","sequences":[{"row":1,"fps":4},{"row":2,"fps":6}]}'
        ), waivers=waivers)
        self.assertFalse(result["errors"])
        self.assertTrue(result["conflicts"][0]["waived"])

    def test_invalid_waiver_is_reported_even_without_a_conflict(self):
        manifest = self._manifest(layout="row_groups")
        waivers = {"waivers": [{
            "asset": "fan", "field": "fps", "reason": "reviewed", "date": "2026-99-99"
        }]}
        result = compile_scene_spec(manifest, "# Guide", waivers=waivers)
        self.assertTrue(any("invalid import waiver" in error.lower() for error in result["errors"]))

    def test_legacy_guide_is_warning_only_and_does_not_supply_values(self):
        manifest = self._manifest(layout="row_groups", cells_or_frames={})
        guide = "The fan has 4–6 FPS with Ping-Pong playback and an Einmal-Trigger."
        result = compile_scene_spec(manifest, guide)
        self.assertTrue(result["warnings"])
        self.assertIsNone(result["assets"][0]["sequences"][0].get("fps"))

    def test_frame_count_must_equal_columns_times_rows(self):
        result = compile_scene_spec(self._manifest(layout="row_groups", frame_count=7), "# Guide")
        self.assertTrue(any("frame_count" in error for error in result["errors"]))

    def test_markdown_fills_null_top_level_integration_fields_without_erasing_manifest_nulls(self):
        manifest = self._manifest(
            layout="row_groups",
            anchor=None,
            background=None,
            blend_mode=None,
            layer=None,
        )
        result = compile_scene_spec(manifest, self._guide(
            '{"asset":"fan","anchor":"bottom_center","background":"magenta_#FF00FE",'
            '"blend_mode":"normal","layer":"l2_dynamic",'
            '"sequences":[{"row":1},{"row":2}]}'
        ))
        record = result["assets"][0]
        self.assertIsNone(record["background"])
        self.assertEqual(record["integration_resolved"]["background"], "magenta_#FF00FE")
        self.assertEqual(record["integration_resolved"]["anchor_source"], "bottom_center")
        self.assertEqual(record["integration_resolved"]["blend_mode"], "normal")
        self.assertEqual(record["integration_resolved"]["layer"], "l2_dynamic")

    def test_manifest_fields_and_null_values_are_preserved(self):
        manifest = self._manifest(layout="row_groups", custom_animation={"mode": "swing"}, background=None)
        result = compile_scene_spec(manifest, self._guide(
            '{"asset":"fan","sequences":[{"row":1},{"row":2}]}'
        ))
        record = result["assets"][0]
        self.assertIn("custom_animation", record)
        self.assertIsNone(record["background"])

    def test_markdown_fills_explicit_null_sequence_fields(self):
        manifest = self._manifest(
            layout="row_groups",
            sequences=[
                {"id": "fan_top", "row": 1, "fps": None, "playback": None},
                {"id": "fan_bottom", "row": 2, "fps": 5, "playback": "loop"},
            ],
        )
        result = compile_scene_spec(manifest, self._guide(
            '{"asset":"fan","sequences":[{"row":1,"fps":6,"playback":"ping_pong"},'
            '{"row":2,"fps":5,"playback":"loop"}]}'
        ))
        self.assertFalse(result["errors"])
        self.assertEqual(result["assets"][0]["sequences"][0]["fps"], 6)
        self.assertEqual(result["assets"][0]["sequences"][0]["playback"], "ping_pong")

    def test_markdown_global_fps_and_playback_fill_missing_row_values(self):
        manifest = self._manifest(layout="row_groups", cells_or_frames={})
        result = compile_scene_spec(manifest, self._guide(
            '{"asset":"fan","fps":7,"playback":"ping_pong",'
            '"sequences":[{"row":1},{"row":2}]}'
        ))
        self.assertFalse(result["errors"])
        self.assertEqual(result["assets"][0]["sequences"][0]["fps"], 7)
        self.assertEqual(result["assets"][0]["sequences"][1]["playback"], "ping_pong")

    def test_markdown_sequence_trigger_fills_manifest_sequence(self):
        manifest = self._manifest(
            layout="row_groups",
            sequences=[
                {"id": "fan_top", "row": 1, "fps": 6, "playback": "once"},
                {"id": "fan_bottom", "row": 2, "fps": 6, "playback": "loop"},
            ],
        )
        result = compile_scene_spec(manifest, self._guide(
            '{"asset":"fan","sequences":[{"row":1,"trigger":"on_enter","reverse_playback":"once_reverse"},'
            '{"row":2}]}'
        ))
        self.assertEqual(result["assets"][0]["sequences"][0]["trigger"], "on_enter")
        self.assertEqual(result["assets"][0]["sequences"][0]["reverse_playback"], "once_reverse")

    def test_manifest_level_fps_overrides_markdown_row_values(self):
        manifest = self._manifest(
            layout="row_groups",
            cells_or_frames={"fps": 6, "playback": "loop"},
            sequences=[
                {"id": "fan_top", "row": 1, "fps": None, "playback": None},
                {"id": "fan_bottom", "row": 2, "fps": None, "playback": None},
            ],
        )
        result = compile_scene_spec(manifest, self._guide(
            '{"asset":"fan","sequences":[{"row":1,"fps":4,"playback":"ping_pong"},'
            '{"row":2,"fps":6,"playback":"loop"}]}'
        ))
        self.assertTrue(any(item["field"] == "fps" for item in result["conflicts"]))
        self.assertTrue(any(item["field"] == "playback" for item in result["conflicts"]))
        self.assertEqual(result["assets"][0]["sequences"][0]["fps"], 6)
        self.assertEqual(result["assets"][0]["sequences"][0]["playback"], "loop")

    def test_manifest_sequence_values_remain_authoritative_when_markdown_disagrees(self):
        manifest = self._manifest(
            layout="row_groups",
            sequences=[
                {"id": "fan_top", "row": 1, "fps": 6, "playback": "loop"},
                {"id": "fan_bottom", "row": 2, "fps": 5, "playback": "loop"},
            ],
        )
        result = compile_scene_spec(manifest, self._guide(
            '{"asset":"fan","sequences":[{"row":1,"fps":4,"playback":"ping_pong"},'
            '{"row":2,"fps":5,"playback":"loop"}]}'
        ))
        self.assertTrue(any(item["field"] == "fps" for item in result["conflicts"]))
        self.assertTrue(any(item["field"] == "playback" for item in result["conflicts"]))
        self.assertEqual(result["assets"][0]["sequences"][0]["fps"], 6)
        self.assertEqual(result["assets"][0]["sequences"][0]["playback"], "loop")

    def test_unmatched_markdown_directive_is_reported_instead_of_silently_ignored(self):
        result = compile_scene_spec(self._manifest(layout="row_groups"), self._guide(
            '{"asset":"misspelled_fan","sequences":[{"row":1,"fps":6},{"row":2,"fps":6}]}'
        ))
        self.assertTrue(any("no manifest asset" in warning.lower() for warning in result["warnings"]))

    def test_single_sequence_requires_exactly_one_sequence_record(self):
        manifest = self._manifest(
            layout="single_sequence",
            sequences=[
                {"id": "row_one", "row": 1, "fps": 6},
                {"id": "row_two", "row": 2, "fps": 6},
            ],
        )
        result = compile_scene_spec(manifest, "# Guide")
        self.assertTrue(any("single_sequence requires exactly one" in error for error in result["errors"]))

    def test_screen_blend_requires_full_mode_and_non_keyed_background(self):
        manifest = self._manifest(
            mode="trans",
            layout="single_sequence",
            blend_mode="screen",
            background="magenta_#FF00FE",
        )
        result = compile_scene_spec(manifest, "# Guide")
        self.assertTrue(any("screen/plus blend" in error.lower() for error in result["errors"]))

    def test_unknown_background_directive_is_rejected(self):
        manifest = self._manifest(layout="row_groups", background="pink")
        result = compile_scene_spec(manifest, "# Guide")
        self.assertTrue(any("invalid background" in error.lower() for error in result["errors"]))

    def test_conflicting_duplicate_mapping_layouts_are_rejected(self):
        manifest = self._manifest()
        mapping = {"items": [
            {
                "repo_target_path": "game_assets/scenes/S03_wohnzimmer/l2_dynamic/fan__loop4x2__m_NEW.png",
                "sequence_layout": "row_groups",
            },
            {
                "repo_target_path": "game_assets/scenes/S03_wohnzimmer/l2_dynamic/fan__loop4x2__m_NEW.jpg",
                "sequence_layout": "single_sequence",
            },
        ]}
        result = compile_scene_spec(manifest, "# Guide", mapping=mapping)
        self.assertTrue(any("conflicting transfer mapping" in error.lower() for error in result["errors"]))

    def test_waiver_requires_a_real_iso_calendar_date(self):
        manifest = self._manifest(layout="row_groups", cells_or_frames={"fps": 6})
        waivers = {"waivers": [{
            "asset": "fan", "field": "fps", "reason": "reviewed", "date": "2026-99-99"
        }]}
        result = compile_scene_spec(manifest, self._guide(
            '{"asset":"fan","fps":4}'
        ), waivers=waivers)
        self.assertTrue(result["errors"])
        self.assertFalse(result["conflicts"][0]["waived"])

    def test_legacy_mapping_layout_matches_manifest_target_with_transport_extension_difference(self):
        manifest = self._manifest()
        mapping = {"items": [{
            "repo_target_path": "game_assets/scenes/S03_wohnzimmer/l2_dynamic/fan__loop4x2__m_NEW.jpg",
            "sequence_layout": "row_groups"
        }]}
        result = compile_scene_spec(manifest, "# Guide", mapping=mapping)
        self.assertFalse(any("no layout" in error for error in result["errors"]))
        self.assertEqual(result["assets"][0]["layout"], "row_groups")

    def test_full_screen_blend_omitted_background_defaults_to_black_overlay(self):
        manifest = {
            "scene": "S02_seedshop",
            "assets": [{
                "id": "17",
                "repo_target_path": "game_assets/scenes/S02_seedshop/l4_fx_light/veg_led__full__raw_NEW.jpg",
                "layer": "l4_fx_light",
                "mode": "full",
                "blend_mode": "screen",
                "anchor": "top_left",
            }],
        }
        result = compile_scene_spec(manifest, "# Guide")
        self.assertFalse(result["errors"])
        record = result["assets"][0]
        self.assertNotIn("background", record)
        self.assertEqual(record["integration_resolved"]["background"], "black_#000000")
        self.assertTrue(any("black_#000000" in w for w in result["warnings"]))

    def test_full_screen_blend_still_rejects_magenta_background(self):
        manifest = {
            "scene": "S02_seedshop",
            "assets": [{
                "id": "17",
                "repo_target_path": "game_assets/scenes/S02_seedshop/l4_fx_light/veg_led__full__raw_NEW.jpg",
                "mode": "full",
                "blend_mode": "screen",
                "background": "magenta_#FF00FE",
            }],
        }
        result = compile_scene_spec(manifest, "# Guide")
        self.assertTrue(any("screen/plus blend" in error.lower() for error in result["errors"]))


    def test_legacy_chroma_magenta_background_is_normalized_at_import_boundary(self):
        manifest = self._manifest(layout="row_groups", background="chroma_magenta_#FF00FF")
        result = compile_scene_spec(manifest, "# Guide")
        self.assertFalse(result["errors"])
        self.assertEqual(
            result["assets"][0]["integration_resolved"]["background"],
            "magenta_#FF00FF",
        )
        self.assertTrue(any("normalized legacy background" in warning for warning in result["warnings"]))

    def test_legacy_pure_black_full_canvas_screen_overlay_is_normalized(self):
        manifest = {
            "scene": "S03_wohnzimmer",
            "assets": [{
                "id": "hall_lights",
                "repo_path": "game_assets/scenes/S03_wohnzimmer/l4_fx_light/hall_lights__full__raw_NEW.png",
                "mode": "trans",
                "blend_mode": "screen",
                "background": "pure_black_#000000",
            }],
        }
        result = compile_scene_spec(manifest, "# Guide")
        self.assertFalse(result["errors"])
        record = result["assets"][0]
        self.assertEqual(record["integration_resolved"]["background"], "black_#000000")
        self.assertTrue(any("inferred full-canvas mode" in warning for warning in result["warnings"]))


if __name__ == "__main__":
    unittest.main()
