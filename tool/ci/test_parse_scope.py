"""Unit tests for Schicht 0 CI scope & Commit-Tag parser."""

from __future__ import annotations

import unittest
from contextlib import redirect_stderr
from io import StringIO

from parse_scope import evaluate_scope, parse_commit_tags


class ParseScopeTest(unittest.TestCase):
    def test_logic_only_commit_skips_ui_asset_and_special_layers(self) -> None:
        decision = evaluate_scope(
            event_name="push",
            changed_files=["lib/core/sim/plant_state.dart", "test/core/sim/plant_state_test.dart"],
            commit_message="[M3] M3.4: adjust nutrient curve",
        )
        self.assertTrue(decision.run_qa)
        self.assertTrue(decision.run_android_build)
        self.assertFalse(decision.run_asset_tests)
        self.assertFalse(decision.run_world_scenes)
        self.assertFalse(decision.run_ui_journey)
        self.assertFalse(decision.run_golden_diff)
        self.assertFalse(decision.special_screenshots)
        self.assertFalse(decision.special_android)

    def test_android_build_runs_for_app_runtime_paths(self) -> None:
        for path in (
            "lib/core/sim/plant_state.dart",
            "android/app/build.gradle.kts",
            "assets/fonts/app.ttf",
            "game_assets/runtime/data/items.json",
            "pubspec.yaml",
            "pubspec.lock",
        ):
            with self.subTest(path=path):
                decision = evaluate_scope(
                    event_name="push",
                    changed_files=[path],
                    commit_message="[DEV-13] scope regression",
                )
                self.assertTrue(decision.run_android_build)

    def test_android_build_skips_tool_and_test_only_changes(self) -> None:
        for path in (
            "tool/ci/parse_scope.py",
            "test/core/sim/plant_state_test.dart",
            "test/ui/settings/settings_screen_test.dart",
            ".github/workflows/dev-quality-checks.yml",
        ):
            with self.subTest(path=path):
                decision = evaluate_scope(
                    event_name="push",
                    changed_files=[path],
                    commit_message="[DEV-13] scope regression",
                )
                self.assertFalse(decision.run_android_build)

    def test_manual_dispatch_enables_android_build_when_default_pipeline_enabled(self) -> None:
        decision = evaluate_scope(
            event_name="workflow_dispatch",
            changed_files=[],
            commit_message="",
            run_default_pipeline=True,
        )
        self.assertTrue(decision.run_android_build)

    def test_ui_scene_commit_enables_world_journey_and_golden_diff(self) -> None:
        decision = evaluate_scope(
            event_name="push",
            changed_files=["lib/ui/shop/seedshop_screen.dart", "lib/game/seedshop_scene_stage.dart"],
            commit_message="[S02] fix seedshop shelf alignment",
        )
        self.assertTrue(decision.run_qa)
        self.assertFalse(decision.run_asset_tests)
        self.assertTrue(decision.run_world_scenes)
        self.assertTrue(decision.run_ui_journey)
        self.assertTrue(decision.run_golden_diff)
        self.assertFalse(decision.special_screenshots)

    def test_commit_tags_activate_targeted_screenshots_and_android_e2e(self) -> None:
        msg = (
            "[S02] adjust shelf layout\n\n"
            "[ci:screenshots=s02_seedshop,s01_growshop] "
            "[ci:viewport=phone_20_9] "
            "[ci:android=03_s02_seedshop] "
            "[ci:backend=ftl_virtual]"
        )
        tags = parse_commit_tags(msg)
        self.assertEqual(tags["screenshots"], "s02_seedshop,s01_growshop")

        decision = evaluate_scope(
            event_name="push",
            changed_files=["lib/ui/shop/seedshop_screen.dart"],
            commit_message=msg,
        )
        self.assertTrue(decision.special_screenshots)
        self.assertEqual(decision.special_screens, "s02_seedshop,s01_growshop")
        self.assertEqual(decision.special_screenshot_mode, "capture")
        self.assertEqual(decision.special_viewport, "phone_20_9")
        self.assertTrue(decision.special_android)
        self.assertEqual(decision.special_scenarios, "03_s02_seedshop")
        self.assertEqual(decision.special_android_backend, "ftl_virtual")

    def test_commit_tags_merge_across_push_commit_messages(self) -> None:
        tags = parse_commit_tags("[DEV-07] [ci:screenshots=city_map]\n[GAME-03] [ci:screenshots=s10_entsorgung] [ci:android=05_s04_grow_room]")
        self.assertEqual(tags["screenshots"], "city_map,s10_entsorgung")
        self.assertEqual(tags["android"], "05_s04_grow_room")

    def test_s10_entsorgung_is_a_known_capture_target(self) -> None:
        decision = evaluate_scope(event_name="push", changed_files=["test_screenshots/capture_screens_test.dart"], commit_message="[DEV-07] [ci:screenshots=s10_entsorgung]")
        self.assertTrue(decision.special_screenshots)
        self.assertEqual(decision.special_screens, "s10_entsorgung")

    def test_unknown_screen_ids_warn_and_are_ignored(self) -> None:
        stderr = StringIO()
        with redirect_stderr(stderr):
            decision = evaluate_scope(event_name="push", changed_files=["lib/ui/game/city_map_screen.dart"], commit_message="[DEV-07] [ci:screenshots=city_map,unknown_screen]")
        self.assertTrue(decision.special_screenshots)
        self.assertEqual(decision.special_screens, "city_map")
        self.assertIn("::warning::Unknown", stderr.getvalue())

    def test_unknown_only_screen_ids_warn_without_capture(self) -> None:
        stderr = StringIO()
        with redirect_stderr(stderr):
            decision = evaluate_scope(event_name="push", changed_files=["lib/ui/game/city_map_screen.dart"], commit_message="[DEV-07] [ci:screenshots=unknown_screen]")
        self.assertFalse(decision.special_screenshots)
        self.assertEqual(decision.special_screens, "")

    def test_goldens_commit_tag_sets_golden_update_mode(self) -> None:
        decision = evaluate_scope(
            event_name="push",
            changed_files=["lib/ui/shop/seedshop_screen.dart"],
            commit_message="[S02] update layout [ci:goldens=s02_seedshop]",
        )
        self.assertTrue(decision.special_screenshots)
        self.assertEqual(decision.special_screenshot_mode, "golden_update")
        self.assertEqual(decision.special_screens, "s02_seedshop")

    def test_manual_dispatch_requires_screens_when_screenshots_enabled(self) -> None:
        with self.assertRaises(ValueError):
            evaluate_scope(
                event_name="workflow_dispatch",
                changed_files=[],
                commit_message="",
                run_default_pipeline=False,
                input_enable_screenshots=True,
                input_screens="",
            )

    def test_manual_dispatch_requires_scenarios_when_android_enabled(self) -> None:
        with self.assertRaises(ValueError):
            evaluate_scope(
                event_name="workflow_dispatch",
                changed_files=[],
                commit_message="",
                run_default_pipeline=False,
                input_enable_android_e2e=True,
                input_scenarios="",
            )

    def test_open_grow_room_screen_is_a_known_capture_target(self) -> None:
        decision = evaluate_scope(
            event_name="push",
            changed_files=["test_screenshots/capture_screens_test.dart"],
            commit_message="[DEV-03] open tent [ci:screenshots=s04_grow_room_open]",
        )
        self.assertTrue(decision.special_screenshots)
        self.assertEqual(decision.special_screens, "s04_grow_room_open")

    def test_schedule_event_runs_only_nightly_android_smoke(self) -> None:
        decision = evaluate_scope(
            event_name="schedule",
            changed_files=[],
            commit_message="",
        )
        self.assertFalse(decision.run_qa)
        self.assertFalse(decision.run_android_build)
        self.assertFalse(decision.special_screenshots)
        self.assertTrue(decision.special_android)
        self.assertEqual(decision.special_scenarios, "default_smoke")
        self.assertEqual(decision.special_android_backend, "auto")


if __name__ == "__main__":
    unittest.main()
