import unittest
from music_arrangement import BAR_COUNT, BAR_SECONDS, DURATION_SECONDS, SECTIONS, section_at


class MusicArrangementTests(unittest.TestCase):
    def test_arrangement_has_intro_development_breakdown_and_outro(self):
        self.assertEqual(
            [section for _, _, section in SECTIONS],
            ["intro", "groove_a", "breakdown", "groove_b", "bridge", "outro"],
        )

    def test_playtest_tracks_are_between_four_and_five_minutes(self):
        self.assertGreaterEqual(DURATION_SECONDS, 240)
        self.assertLessEqual(DURATION_SECONDS, 300)
        self.assertAlmostEqual(DURATION_SECONDS, 288.0)
        self.assertAlmostEqual(DURATION_SECONDS, BAR_COUNT * BAR_SECONDS)

    def test_intro_starts_without_rhythm_and_builds_in(self):
        name0, kick0, bass0, drums0, _, _ = section_at(0)
        name15, kick15, bass15, drums15, _, _ = section_at(15)
        self.assertEqual(name0, "intro")
        self.assertEqual((kick0, bass0, drums0), (0.0, 0.0, 0.0))
        self.assertGreater(kick15, kick0)
        self.assertGreater(bass15, bass0)
        self.assertGreater(drums15, drums0)

    def test_breakdown_is_less_dense_than_main_groove(self):
        _, kick_a, bass_a, drums_a, _, _ = section_at(24)
        _, kick_b, bass_b, drums_b, _, _ = section_at(52)
        self.assertLess(kick_b, kick_a)
        self.assertLess(drums_b, drums_a)
        self.assertLess(bass_b, bass_a)

    def test_outro_fades_rhythm_away(self):
        _, kick_start, _, drums_start, _, _ = section_at(104)
        _, kick_end, _, drums_end, pad_end, _ = section_at(119)
        self.assertGreater(kick_start, kick_end)
        self.assertGreater(drums_start, drums_end)
        self.assertGreater(pad_end, 0)


if __name__ == "__main__":
    unittest.main()
