import tempfile
import unittest
from pathlib import Path

from generate_original_mvp_sfx import build_candidates


class OriginalMvpSfxTests(unittest.TestCase):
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
