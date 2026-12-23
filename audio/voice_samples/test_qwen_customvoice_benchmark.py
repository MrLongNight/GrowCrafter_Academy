import importlib.util, json, tempfile, unittest, wave
from pathlib import Path
path = Path(__file__).with_name("qwen_customvoice_benchmark.py")
spec = importlib.util.spec_from_file_location("qwen_customvoice_benchmark", path)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)

def write_wav(path):
    path.parent.mkdir(parents=True, exist_ok=True)
    with wave.open(str(path), "wb") as wav:
        wav.setparams((1, 2, 24000, 240, "NONE", "not compressed"))
        wav.writeframes(b"\0\0" * 240)

class CustomVoiceBenchmarkTests(unittest.TestCase):
    def test_split_is_quantization_isolated(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            source = root / "source.json"
            source.write_text(json.dumps({"jobs":[
                {"id":"q8","quantization":"Q8_0"},
                {"id":"q4","quantization":"Q4_K_M"},
                {"id":"bf16","quantization":"BF16"},
            ]}))
            target = root / "q4.json"
            self.assertEqual(module.split_manifest(source, "Q4_K_M", target), 1)
            self.assertEqual(json.loads(target.read_text())["jobs"][0]["id"], "q4")
            bf16 = root / "bf16.json"
            with self.assertRaisesRegex(ValueError, "include_reference=True"):
                module.split_manifest(source, "BF16", bf16)
            self.assertEqual(module.split_manifest(source, "BF16", bf16, include_reference=True), 1)
            self.assertEqual(json.loads(bf16.read_text())["jobs"][0]["id"], "bf16")

    def test_composite_order_and_300ms_gaps(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            results = []
            for key in module.COMPOSITE_IDS:
                path = root / (key + ".wav")
                write_wav(path)
                results.append({"id":key,"status":"generated","output":str(path),"parameters":{"seed":42}})
            data = module.build_composite(results, root / "out")
            self.assertEqual([x["clip_id"] for x in data["composite_order"]], module.COMPOSITE_IDS)
            with wave.open(str(root / "out" / "vivian_all_variants.wav"), "rb") as wav:
                self.assertEqual(wav.getnframes(), len(module.COMPOSITE_IDS)*240 + (len(module.COMPOSITE_IDS)-1)*7200)

if __name__ == "__main__":
    unittest.main()
