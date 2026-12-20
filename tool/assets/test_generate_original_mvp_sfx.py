import json
import tempfile
import unittest
from pathlib import Path

from generate_original_mvp_sfx import (
    _zipper, _phone_ping, _flashlight_click, _paper_bag_rustle, _coin_clink,
    attach_provenance, build_candidates,
)


class OriginalMvpSfxTests(unittest.TestCase):
    def test_attaches_source_and_license_urls_to_every_qa_record(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            output = root / "sfx"
            manifest = build_candidates(output)
            records_by_folder = {"sfx": [], "equipment": []}
            for asset in manifest["assets"]:
                records_by_folder[asset["folder"]].append(
                    {
                        "file": f"{asset['name']}_{asset['kind']}_QA.ogg",
                        "status": "QA",
                        "sha256": "a" * 64,
                    }
                )
            for folder, records in records_by_folder.items():
                target = output if folder == "sfx" else root / folder
                target.mkdir(parents=True, exist_ok=True)
                (target / "assets_meta.json").write_text(
                    json.dumps({"audio": records})
                )

            self.assertEqual(attach_provenance(output), 14)
            for folder in ("sfx", "equipment"):
                target = output if folder == "sfx" else root / folder
                metadata = json.loads(
                    (target / "assets_meta.json").read_text()
                )
                for record in metadata["audio"]:
                    provenance = record["provenance"]
                    self.assertTrue(provenance["source_url"])
                    self.assertTrue(provenance["license_url"])
                    self.assertEqual(record["status"], "QA")

    def test_zipper_has_distinct_open_close_and_short_long_foley(self):
        opening_short = _zipper(0.48, 101, False)
        closing_short = _zipper(0.48, 103, True)
        opening_long = _zipper(1.05, 105, False)

        self.assertEqual(len(opening_short), int(44100 * 0.48))
        self.assertEqual(len(opening_long), int(44100 * 1.05))
        self.assertGreater(float(abs(opening_short).max()), 0.1)
        self.assertFalse((opening_short == closing_short).all())
        self.assertFalse((opening_short == opening_long[:len(opening_short)]).all())

    def test_procedural_foley_cues_are_deterministic_and_non_silent(self):
        from generate_original_mvp_sfx import _fan_switch, _plant_seed, _water_splash

        for generator in (_plant_seed, _water_splash, _fan_switch):
            first = generator(812)
            second = generator(812)
            self.assertEqual(first.shape, second.shape)
            self.assertTrue((first == second).all())
            self.assertGreater(float(abs(first).max()), 0.01)
            self.assertTrue(__import__('numpy').isfinite(first).all())

    def test_generated_level_up_is_longer_and_distinct_from_simple_ui_beeps(self):
        with tempfile.TemporaryDirectory() as temp:
            manifest = build_candidates(Path(temp))
            files = {item["name"]: item for item in manifest["assets"]}
            self.assertIn("level_up", files)
            self.assertIn("ui_confirm", files)
            level = (Path(temp) / files["level_up"]["file"]).read_bytes()
            confirm = (Path(temp) / files["ui_confirm"]["file"]).read_bytes()
            self.assertNotEqual(level, confirm)

    def test_new_scene_cues_are_deterministic_distinct_and_non_silent(self):
        for generator in (_phone_ping, _flashlight_click, _paper_bag_rustle, _coin_clink):
            first = generator(991)
            second = generator(991)
            self.assertEqual(first.shape, second.shape)
            self.assertTrue((first == second).all())
            self.assertGreater(float(abs(first).max()), 0.01)
            self.assertTrue(__import__('numpy').isfinite(first).all())

    def test_builds_deterministic_project_owned_qa_sources(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            manifest = build_candidates(root)
            self.assertEqual(manifest["approval"], "QA_ONLY_WAITING_FOR_USER_LISTENING_APPROVAL")
            self.assertEqual(manifest["license"], "Project-owned original procedural synthesis; no third-party samples")
            self.assertTrue(manifest["source_url"].endswith("generate_original_mvp_sfx.py"))
            self.assertTrue(manifest["license_url"].endswith("ORIGINAL-MVP-SFX-LICENSE.txt"))
            self.assertEqual(len(manifest["assets"]), 14)
            for asset in manifest["assets"]:
                source = (root / asset["file"]) if asset.get("folder", "sfx") == "sfx" else (root.parent / asset["folder"] / asset["file"])
                self.assertTrue(source.is_file())
                self.assertEqual(len(asset["sha256"]), 64)
                self.assertGreater(source.stat().st_size, 4000)
            first_hashes = {item["file"]: item["sha256"] for item in manifest["assets"]}
            second = build_candidates(root / "repeat")
            self.assertEqual(first_hashes, {item["file"]: item["sha256"] for item in second["assets"]})


if __name__ == "__main__":
    unittest.main()
