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

    def test_first_eight_bars_are_pad_only_then_rhythm_builds(self):
        for bar in range(8):
            name, kick, bass, drums, pad, stabs = section_at(bar)
            self.assertEqual(name, "intro")
            self.assertEqual((kick, bass, drums, stabs), (0.0, 0.0, 0.0, 0.0))
            self.assertGreater(pad, 0.0)
        _, kick_in, bass_in, drums_in, _, stabs_in = section_at(8)
        self.assertGreater(kick_in, 0.0)
        self.assertGreater(bass_in, 0.0)
        self.assertGreater(drums_in, 0.0)
        self.assertGreater(stabs_in, 0.0)

    def test_breakdown_is_less_dense_than_main_groove(self):
        _, kick_a, bass_a, drums_a, _, _ = section_at(24)
        _, kick_b, bass_b, drums_b, _, _ = section_at(52)
        self.assertLess(kick_b, kick_a)
        self.assertLess(drums_b, drums_a)
        self.assertLess(bass_b, bass_a)

    def test_final_eight_bars_are_pad_only_and_fade_out(self):
        pad_levels = []
        for bar in range(112, 120):
            name, kick, bass, drums, pad, stabs = section_at(bar)
            self.assertEqual(name, "outro_pad")
            self.assertEqual((kick, bass, drums, stabs), (0.0, 0.0, 0.0, 0.0))
            self.assertGreater(pad, 0.0)
            pad_levels.append(pad)
        self.assertGreater(pad_levels[0], pad_levels[-1])
        _, kick_before, _, drums_before, _, _ = section_at(111)
        self.assertGreater(kick_before, 0.0)
        self.assertGreater(drums_before, 0.0)


if __name__ == "__main__":
    unittest.main()
