import json, tempfile, unittest
from pathlib import Path
from scene_action import resolve_scene

class SceneActionTests(unittest.TestCase):
    def fixture(self, base):
        root=base/"game_assets"; scene=root/"scenes"/"demo"; layer=scene/"l1_base"
        layer.mkdir(parents=True)
        (layer/"one_NEW.png").write_bytes(b"image")
        (scene/"extra_NEW.png").write_bytes(b"not declared")
        (scene/"demo_manifest.json").write_text(json.dumps({"scene_id":"demo","assets":[
            {"repo_target_path":"game_assets/scenes/demo/l1_base/one_NEW.png"}]}))
        (scene/"demo_summary.md").write_text("# Demo")
        return root
    def test_only_declared_asset_selected(self):
        with tempfile.TemporaryDirectory() as d:
            r=resolve_scene(self.fixture(Path(d)),"demo")
            self.assertEqual(r["selectors"],["scenes/demo/l1_base/one_NEW.png"])
    def test_foreign_scene_target_rejected(self):
        with tempfile.TemporaryDirectory() as d:
            root=self.fixture(Path(d)); p=root/"scenes/demo/demo_manifest.json"
            data=json.loads(p.read_text()); data["assets"][0]["repo_target_path"]="game_assets/scenes/other/l1_base/one_NEW.png"
            p.write_text(json.dumps(data))
            with self.assertRaisesRegex(ValueError,"escapes scene"): resolve_scene(root,"demo")
    def test_missing_summary_rejected(self):
        with tempfile.TemporaryDirectory() as d:
            root=self.fixture(Path(d)); (root/"scenes/demo/demo_summary.md").unlink()
            with self.assertRaisesRegex(ValueError,"demo_summary.md"): resolve_scene(root,"demo")
if __name__=="__main__": unittest.main()
