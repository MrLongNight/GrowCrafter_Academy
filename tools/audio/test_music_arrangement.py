import unittest
from music_arrangement import BAR_SECONDS, PROFILES, profile_duration, section_at


EXPECTED_DURATIONS = {
    "deep_dub_loop": 384.0,
    "night_shift": 422.4,
    "glass_garden": 480.0,
    "soft_circuit": 537.6,
    "blue_hour": 672.0,
}

EXPECTED_SECTIONS = {
    "deep_dub_loop": ["intro", "groove_a", "breakdown", "groove_b", "bridge", "groove_c", "outro"],
    "night_shift": ["intro", "groove_a", "bridge", "breakdown", "groove_b", "interlude", "groove_c", "outro"],
    "glass_garden": ["intro", "texture", "groove_a", "breakdown", "groove_b", "bridge", "reprise", "outro"],
    "soft_circuit": ["intro", "groove_a", "breakdown", "groove_b", "interlude", "groove_c", "bridge", "outro"],
    "blue_hour": ["intro", "groove_a", "breakdown", "groove_b", "bridge", "groove_c", "breakdown_b", "reprise", "outro"],
}


class MusicArrangementTests(unittest.TestCase):
    def test_each_track_has_its_own_duration_between_six_and_twelve_minutes(self):
        durations = []
        for name, config in PROFILES.items():
            duration = profile_duration(name)
            self.assertGreaterEqual(duration, 360.0)
            self.assertLessEqual(duration, 720.0)
            self.assertAlmostEqual(duration, EXPECTED_DURATIONS[name])
            self.assertEqual(config["bars"] * BAR_SECONDS, duration)
            durations.append(duration)
        self.assertEqual(len(set(durations)), 5)

    def test_each_track_has_a_distinct_section_sequence(self):
        sequences = []
        for name, config in PROFILES.items():
            names = [section for _, _, section in config["sections"]]
            self.assertEqual(names, EXPECTED_SECTIONS[name])
            sequences.append(tuple(names))
        self.assertEqual(len(set(sequences)), 5)

    def test_opening_transition_is_pad_only_and_then_builds(self):
        for name, config in PROFILES.items():
            for bar in range(config["beatless_intro"]):
                section, kick, bass, drums, pad, stabs = section_at(bar, name)
                self.assertEqual(section, "intro")
                self.assertEqual((kick, bass, drums, stabs), (0.0, 0.0, 0.0, 0.0))
                self.assertGreater(pad, 0.0)
            ramp_bar = config["beatless_intro"] + (1 if config["beatless_intro"] % 2 == 0 else 0)
            _, kick, bass, drums, _, stabs = section_at(ramp_bar, name)
            self.assertGreater(kick, 0.0)
            self.assertGreater(bass, 0.0)
            self.assertGreater(drums, 0.0)
            self.assertGreater(stabs, 0.0)

    def test_final_transition_is_pad_only_and_preceded_by_a_rhythmic_fade(self):
        for name, config in PROFILES.items():
            first_pad_bar = config["bars"] - config["beatless_outro"]
            pad_levels = []
            for bar in range(first_pad_bar, config["bars"]):
                section, kick, bass, drums, pad, stabs = section_at(bar, name)
                self.assertEqual(section, "outro_pad")
                self.assertEqual((kick, bass, drums, stabs), (0.0, 0.0, 0.0, 0.0))
                self.assertGreater(pad, 0.0)
                pad_levels.append(pad)
            self.assertGreater(pad_levels[0], pad_levels[-1])
            _, kick, _, drums, _, _ = section_at(first_pad_bar - 1, name)
            self.assertGreater(kick, 0.0)
            self.assertGreater(drums, 0.0)

    def test_breakdowns_are_less_dense_than_groove_sections(self):
        for name, config in PROFILES.items():
            breakdown_bar = next(start for start, _, section in config["sections"]
                                 if section == "breakdown")
            groove_bar = next(start for start, _, section in config["sections"]
                              if section == "groove_b")
            _, kick_g, bass_g, drums_g, _, _ = section_at(groove_bar, name)
            _, kick_b, bass_b, drums_b, _, _ = section_at(breakdown_bar, name)
            self.assertLess(kick_b, kick_g)
            self.assertLess(drums_b, drums_g)
            self.assertLess(bass_b, bass_g)


if __name__ == "__main__":
    unittest.main()
