import unittest

import numpy as np
from PIL import Image

from s01_pipeline_gates import (
    trim_white_frame_from_magenta_sheet,
    validate_l3_references,
    validate_manifest_counts,
)


class S01PipelineGateTests(unittest.TestCase):
    def test_manifest_count_must_match_assets_length(self):
        validate_manifest_counts({"total_assets": 2}, [{"id": "a"}, {"id": "b"}])
        with self.assertRaisesRegex(ValueError, "does not match"):
            validate_manifest_counts({"total_assets": 3}, [{"id": "a"}, {"id": "b"}])

    def test_manifest_count_rejects_non_integer_and_boolean(self):
        for value in ("2", True):
            with self.subTest(value=value), self.assertRaises(ValueError):
                validate_manifest_counts({"total_assets": value}, [{"id": "a"}])

    def test_obsolete_l3_alias_is_rejected(self):
        entry = {"id": "old-door", "repo_target_path": "l3_occlusion/door_states_01.webp"}
        with self.assertRaisesRegex(ValueError, "stale/superseded L3"):
            validate_l3_references({}, [entry])

    def test_superseded_source_cannot_remain_in_assets(self):
        data = {"superseded_sources": [{"source_filename": "old_terminal.webp"}]}
        with self.assertRaisesRegex(ValueError, "stale/superseded L3"):
            validate_l3_references(data, [{"source_filename": "old_terminal.webp"}])

    def test_white_frame_is_trimmed_only_around_magenta_sheet(self):
        pixels = np.full((44, 44, 3), (255, 255, 255), dtype=np.uint8)
        pixels[4:40, 4:40] = (255, 0, 255)
        pixels[12:32, 12:32] = (35, 160, 65)
        result, changed = trim_white_frame_from_magenta_sheet(Image.fromarray(pixels))
        self.assertTrue(changed)
        self.assertEqual(result.size, (36, 36))
        self.assertEqual(result.getpixel((8, 8))[:3], (35, 160, 65))

    def test_non_magenta_white_frame_is_preserved(self):
        image = Image.new("RGB", (44, 44), (255, 255, 255))
        result, changed = trim_white_frame_from_magenta_sheet(image)
        self.assertFalse(changed)
        self.assertEqual(result.size, image.size)


if __name__ == "__main__":
    unittest.main()
