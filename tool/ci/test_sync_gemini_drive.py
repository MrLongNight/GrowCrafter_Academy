import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

from sync_gemini_drive import MAX_ARCHIVE_BYTES, build_archive, is_candidate


class GeminiSnapshotTests(unittest.TestCase):
    def test_allowlist_includes_source_and_docs_but_excludes_media_and_secrets(self):
        self.assertTrue(is_candidate("lib/game/world.dart"))
        self.assertTrue(is_candidate("docs/architecture/DECISIONS.md"))
        self.assertTrue(is_candidate(".github/workflows/dev-build-pipeline.yml"))
        self.assertTrue(is_candidate("game_assets/scenes/S01/manifest.json"))
        self.assertTrue(is_candidate("assets/data/catalog.json"))
        self.assertEqual(MAX_ARCHIVE_BYTES, 99_900_000)
        self.assertFalse(is_candidate("game_assets/scenes/S01/hero.webp"))
        self.assertFalse(is_candidate("assets/images/hero.png"))
        self.assertFalse(is_candidate(".env.production"))
        self.assertFalse(is_candidate("credentials.json"))
        self.assertFalse(is_candidate("../outside.md"))

    def test_archive_contains_only_tracked_allowlisted_text_files_and_manifest(self):
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            (root / "lib/game").mkdir(parents=True)
            (root / "docs").mkdir()
            (root / "assets").mkdir()
            (root / "lib/game/world.dart").write_text("void main() {}", encoding="utf-8")
            (root / "docs/plan.md").write_text("# Plan", encoding="utf-8")
            (root / "assets/hero.png").write_bytes(b"not included")
            (root / ".env").write_text("PRIVATE", encoding="utf-8")
            output = root / "snapshot.zip"
            tracked = "lib/game/world.dart\0docs/plan.md\0assets/hero.png\0.env\0"
            with patch("sync_gemini_drive.subprocess.run") as run:
                run.return_value.stdout = tracked.encode()
                summary = build_archive(root, output, {"GEMINI_GIT_HISTORY.md": b"# History\\n- test commit\\n"})
            self.assertEqual(summary["file_count"], 2)
            self.assertLessEqual(summary["archive_bytes"], MAX_ARCHIVE_BYTES)
            import zipfile
            with zipfile.ZipFile(output) as archive:
                self.assertEqual(
                    set(archive.namelist()),
                    {"lib/game/world.dart", "docs/plan.md", "GEMINI_GIT_HISTORY.md", "GEMINI_SNAPSHOT_MANIFEST.json"},
                )


if __name__ == "__main__":
    unittest.main()
