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


if __name__ == "__main__":
    unittest.main()
