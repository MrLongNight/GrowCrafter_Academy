import unittest
from pathlib import Path

from scene_registry import SCENES, SCENE_IDS, validate_scene_id


EXPECTED = {
    "S01_growshop": {"name": "Growshop (Innenraum)", "function": "Einkauf, Beratung & Equipment-Hub"},
    "S02_seedshop": {"name": "Seedshop / Mutterpflanzen-Growraum", "function": "Saatgut, Stecklinge & Verkaufstresen"},
    "S03_wohnzimmer": {"name": "Wohnzimmer", "function": "Haupt-Wohnraum, Lernen (Tablet/E-Book), Freizeit & Easter Eggs"},
    "S04_schlafzimmer_growzelt": {"name": "Schlafzimmer & Growzelt", "function": "Privater Indoor-Anbauraum inkl. Growzelt-Innenansicht für bis zu 3 Töpfe"},
    "S05_stadtstrasse_01": {"name": "Wohnstraße (Heimat-Kiez)", "function": "Übergang Wohnung und Stadt"},
    "S06_stadtstrasse_02": {"name": "Einkaufsstraße (Growshop-Meile)", "function": "Übergang zum Growshop"},
    "S07_balkon": {"name": "Balkon (2. OG)", "function": "Outdoor-Anbau direkt am Wohnzimmer"},
    "S08_stadtpark": {"name": "Stadtpark", "function": "Öffentliche Erholungs- & Lauf-Szene"},
    "S09_job_lager": {"name": "Nebenjob – Warenlager / Logistik", "function": "Geld verdienen"},
    "S10_entsorgung": {"name": "Entsorgungs-Station (Innenhof)", "function": "KCanG-konforme Überschuss-Vernichtung (> 50 g)"},
}


class SceneRegistryTests(unittest.TestCase):
    def test_registry_contains_exactly_the_ten_canonical_scene_ids_and_labels(self):
        self.assertEqual(SCENES, EXPECTED)
        self.assertEqual(SCENE_IDS, set(EXPECTED))

    def test_every_canonical_scene_id_validates_without_normalization(self):
        for scene_id in EXPECTED:
            with self.subTest(scene_id=scene_id):
                self.assertEqual(validate_scene_id(scene_id), scene_id)

    def test_legacy_or_unregistered_scene_ids_are_rejected(self):
        for legacy_id in (
            "growshop", "mutterpflanzen_growroom", "wohnzimmer",
            "schlafzimmer", "stadt_strasse_01", "stadt_strasse_02",
            "balkon_terrasse", "job", "gemeinschaftsgarten",
            "S04_schlafzimmer", "S05_schlafzimmer_growzelt", "S11_entsorgung",
            "stadt_strasse_03", "Stadtstrasse 1",
        ):
            with self.subTest(legacy_id=legacy_id):
                with self.assertRaisesRegex(ValueError, "not registered"):
                    validate_scene_id(legacy_id)

    def test_workflow_choices_match_the_canonical_registry_exactly(self):
        workflows_dir = Path(__file__).resolve().parents[2] / ".github" / "workflows"
        workflow = (workflows_dir / "assets-process-one-scene.yml").read_text(encoding="utf-8")
        self.assertIn("type: choice", workflow)
        self.assertIn("asset_source:", workflow)
        source_block = workflow.split("      asset_source:", 1)[1].split("      drive_folder_id:", 1)[0]
        source_options = {
            line.strip()[2:]
            for line in source_block.splitlines()
            if line.strip().startswith("- ")
        }
        self.assertEqual(
            source_options,
            {
                "scene", "city_map", "growshop_equipment", "seedshop_products",
                "plant_growth_strains", "harvest_vessels_ui",
            },
        )
        self.assertNotIn("characters", source_options)
        self.assertIn("inputs.asset_source == 'scene' ||", workflow)
        self.assertIn("github.event_name == 'push'", workflow)
        self.assertIn("contains(github.event.head_commit.message, '[GPT] S08:')", workflow)
        self.assertNotIn("inputs.asset_source == 'characters'", workflow)
        self.assertNotIn("import_characters:", workflow)
        for source_opt in (
            "scene",
            "city_map",
            "growshop_equipment",
            "seedshop_products",
            "plant_growth_strains",
            "harvest_vessels_ui",
        ):
            self.assertIn(f"- {source_opt}", workflow)
        self.assertIn("import_asset_package:", workflow)
        scene_block = workflow.split("      scene_id:", 1)[1].split("      force_reprocess:", 1)[0]
        options = scene_block.split("        options:", 1)[1]
        self.assertEqual(
            {line.strip()[2:] for line in options.splitlines() if line.strip().startswith("- ")},
            set(SCENE_IDS),
        )
        self.assertIn('echo "scene_id=$scene_id" >> "$GITHUB_OUTPUT"', workflow)
        self.assertIn("steps.resolve_scene_id.outputs.scene_id", workflow)
        self.assertNotIn('scene_id="${scene_id,,}"', workflow)
        self.assertIn("^[A-Za-z0-9][A-Za-z0-9_-]*$", workflow)
        self.assertNotIn("SCENE_ID: ${{ env.SCENE_ID }}", workflow)

        chroma_workflow = (workflows_dir / "assets-process-chroma.yml").read_text(encoding="utf-8")
        chroma_options = chroma_workflow.split("        options:", 1)[1].split("      dry_run:", 1)[0]
        self.assertEqual(
            {line.strip()[2:] for line in chroma_options.splitlines() if line.strip().startswith("- ")},
            set(SCENE_IDS),
        )


if __name__ == "__main__":
    unittest.main()
