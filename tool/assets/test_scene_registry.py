import unittest

from scene_registry import SCENE_IDS, validate_scene_id


class SceneRegistryTests(unittest.TestCase):
    def test_city_street_scenes_have_distinct_stable_ids(self):
        self.assertIn("stadt_strasse_01", SCENE_IDS)
        self.assertIn("stadt_strasse_02", SCENE_IDS)
        self.assertNotEqual(
            validate_scene_id("stadt_strasse_01"),
            validate_scene_id("stadt_strasse_02"),
        )

    def test_unregistered_scene_id_is_rejected(self):
        with self.assertRaisesRegex(ValueError, "not registered"):
            validate_scene_id("stadt_strasse_1")

    def test_scene_id_is_not_silently_normalized(self):
        with self.assertRaisesRegex(ValueError, "not registered"):
            validate_scene_id("Stadtstrasse 1")

    def test_workflow_uses_registered_choice_and_passes_resolved_id_to_artifacts(self):
        workflow = (
            __import__("pathlib").Path(__file__).resolve().parents[2]
            / ".github" / "workflows" / "assets-process-one-scene.yml"
        ).read_text(encoding="utf-8")
        self.assertIn("type: choice", workflow)
        options = workflow.split("        options:", 1)[1].split("      force_reprocess:", 1)[0]
        self.assertEqual(
            {line.strip()[2:] for line in options.splitlines() if line.strip().startswith("- ")},
            set(SCENE_IDS),
        )
        self.assertIn('echo "scene_id=$scene_id" >> "$GITHUB_OUTPUT"', workflow)
        self.assertIn("steps.resolve_scene_id.outputs.scene_id", workflow)
        self.assertNotIn("SCENE_ID: ${{ env.SCENE_ID }}", workflow)


if __name__ == "__main__":
    unittest.main()
