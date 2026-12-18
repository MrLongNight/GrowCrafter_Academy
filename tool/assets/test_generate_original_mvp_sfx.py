import tempfile
import unittest
from pathlib import Path

from generate_original_mvp_sfx import attach_provenance, build_candidates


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
                    __import__("json").dumps({"audio": records})
                )

            self.assertEqual(attach_provenance(output), 38)
            for folder in ("sfx", "equipment"):
                target = output if folder == "sfx" else root / folder
                metadata = __import__("json").loads(
                    (target / "assets_meta.json").read_text()
                )
                for record in metadata["audio"]:
                    provenance = record["provenance"]
                    self.assertTrue(provenance["source_url"])
                    self.assertTrue(provenance["license_url"])
                    self.assertEqual(record["status"], "QA")

    def test_builds_deterministic_project_owned_qa_sources(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            manifest = build_candidates(root)
            self.assertEqual(manifest["approval"], "QA_ONLY_WAITING_FOR_USER_LISTENING_APPROVAL")
            self.assertEqual(manifest["license"], "Project-owned original procedural synthesis; no third-party samples")
            self.assertTrue(manifest["source_url"].endswith("generate_original_mvp_sfx.py"))
            self.assertTrue(manifest["license_url"].endswith("ORIGINAL-MVP-SFX-LICENSE.txt"))
            self.assertGreaterEqual(len(manifest["assets"]), 35)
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
