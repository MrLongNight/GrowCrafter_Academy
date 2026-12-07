import json
import tempfile
import unittest
from pathlib import Path
from PIL import Image, ImageDraw
from process import normalize_shared_sprites, normalize_sprite, process_config, remove_magenta_background, split_grid

class GridSplitTests(unittest.TestCase):
    def test_splits_row_major_and_keeps_remainder_pixels(self):
        cells=split_grid(Image.new("RGB",(41,20),(12,34,56)),1,2)
        self.assertEqual([c.width for c in cells],[20,21])
        self.assertEqual(sum(c.width for c in cells),41)
        self.assertEqual(cells[0].getpixel((0,0)),(12,34,56))
    def test_rejects_invalid_grid(self):
        with self.assertRaises(ValueError): split_grid(Image.new("RGB",(10,10)),0,2)

class TransparencyPreservationTests(unittest.TestCase):
    def test_opaque_background_pixels_are_preserved_by_normalizer(self):
        image=Image.new("RGB",(20,20),(255,0,255))
        ImageDraw.Draw(image).rectangle((5,5,14,14),fill=(40,150,70))
        result=normalize_sprite(image,64,4)
        self.assertEqual(result.mode,"RGBA")
        self.assertEqual(result.getchannel("A").getbbox(),(4,4,60,60))
        self.assertIn((255,0,255,255),set(result.getdata()))
    def test_existing_alpha_transparency_is_preserved(self):
        image=Image.new("RGBA",(20,20),(0,0,0,0))
        ImageDraw.Draw(image).rectangle((5,5,14,14),fill=(40,150,70,255))
        result=normalize_sprite(image,64,4)
        bbox=result.getchannel("A").getbbox()
        self.assertIsNotNone(bbox); self.assertGreater(bbox[0],0); self.assertGreater(bbox[1],0)
        self.assertEqual(result.getpixel((0,0))[3],0)
    def test_shared_scale_preserves_relative_sizes(self):
        small=Image.new("RGBA",(40,40),(0,0,0,0)); large=Image.new("RGBA",(40,40),(0,0,0,0))
        ImageDraw.Draw(small).rectangle((15,20,24,29),fill=(20,150,30,255))
        ImageDraw.Draw(large).rectangle((10,10,29,29),fill=(20,150,30,255))
        outputs=normalize_shared_sprites([small,large],100,10)
        boxes=[im.getchannel("A").getbbox() for im in outputs]
        heights=[b[3]-b[1] for b in boxes]
        self.assertAlmostEqual(heights[1]/heights[0],2.0,delta=0.15)
    def test_rejects_fully_transparent_sprite(self):
        with self.assertRaises(ValueError): normalize_sprite(Image.new("RGBA",(10,10),(0,0,0,0)),64)
    def test_content_scale_reduces_visible_sprite_without_changing_canvas(self):
        image=Image.new("RGBA",(100,100),(0,0,0,0))
        ImageDraw.Draw(image).rectangle((10,10,89,89),fill=(20,150,30,255))
        normal=normalize_sprite(image,128,8)
        reduced=normalize_sprite(image,128,8,content_scale=0.7)
        self.assertEqual(reduced.size,(128,128))
        normal_box=normal.getchannel("A").getbbox()
        reduced_box=reduced.getchannel("A").getbbox()
        self.assertLess(reduced_box[2]-reduced_box[0],normal_box[2]-normal_box[0])
        self.assertLess(reduced_box[3]-reduced_box[1],normal_box[3]-normal_box[1])
    def test_content_scale_rejects_invalid_values(self):
        image=Image.new("RGBA",(10,10),(255,0,0,255))
        for value in (0,-0.1,1.01):
            with self.subTest(value=value), self.assertRaises(ValueError):
                normalize_sprite(image,64,content_scale=value)

class ChromaKeyTests(unittest.TestCase):
    def test_removes_magenta_background_and_connected_shadow_but_preserves_enclosed_magenta_detail(self):
        image=Image.new("RGB",(32,24),(236,19,145))
        d=ImageDraw.Draw(image)
        # A dimmed version of the same pink hue, connected to the backdrop.
        d.rectangle((2,2,10,5),fill=(90,7,55))
        # Foreground device with an enclosed pink detail.
        d.rectangle((12,7,25,19),fill=(55,58,62))
        d.rectangle((17,11,19,13),fill=(236,19,145))
        result=remove_magenta_background(image)
        self.assertEqual(result.getpixel((0,0))[3],0)
        self.assertEqual(result.getpixel((5,3))[3],0)
        self.assertEqual(result.getpixel((13,8))[3],255)
        self.assertEqual(result.getpixel((18,12))[3],255)

    def test_pipeline_accepts_opaque_magenta_source_only_when_keying_is_configured(self):
        with tempfile.TemporaryDirectory() as td:
            root=Path(td); source=root/"thermometer.png"
            image=Image.new("RGB",(40,30),(236,19,145))
            ImageDraw.Draw(image).rounded_rectangle((12,5,28,25),radius=3,fill=(60,65,70))
            image.save(source)
            manifest=root/"manifest.json"
            manifest.write_text(json.dumps({"assets":[{"id":"thermometer"}]}),encoding="utf-8")
            config=root/"config.json"
            config.write_text(json.dumps({"assets":[{
                "id":"thermometer","source":str(source),"mode":"single","output":str(root/"out.png"),
                "canvas_size":64,"padding":4,"background_removal":{"color":[236,19,145],"chroma_tolerance":0.08,"edge_tolerance":0.22}
            }]}),encoding="utf-8")
            process_config(config,manifest,root/"qa")
            output=Image.open(root/"out.png").convert("RGBA")
            self.assertEqual(output.getpixel((0,0))[3],0)
            self.assertGreater(output.getchannel("A").getbbox()[2],0)
            # The downloaded master remains an untouched opaque source archive.
            self.assertEqual(Image.open(source).convert("RGBA").getchannel("A").getextrema(),(255,255))

class PipelineIntegrationTests(unittest.TestCase):
    def test_opaque_source_is_rejected_before_outputs_are_written(self):
        with tempfile.TemporaryDirectory() as td:
            root=Path(td); source=root/"opaque.png"; Image.new("RGB",(20,20),(255,0,255)).save(source)
            manifest=root/"manifest.json"; manifest.write_text(json.dumps({"assets":[{"id":"sheet"}]}),encoding="utf-8")
            config=root/"config.json"; config.write_text(json.dumps({"assets":[{"id":"sheet","source":str(source),"mode":"single","output":str(root/"out.png")}]}),encoding="utf-8")
            with self.assertRaisesRegex(ValueError,"no transparent pixels"):
                process_config(config,manifest,root/"qa")
            self.assertFalse((root/"out.png").exists())
    def test_grid_processing_creates_draft_children_from_transparent_sheet(self):
        with tempfile.TemporaryDirectory() as td:
            root=Path(td); source=root/"sheet.png"
            sheet=Image.new("RGBA",(40,20),(0,0,0,0)); d=ImageDraw.Draw(sheet)
            d.rectangle((2,2,8,17),fill=(220,20,20,255)); d.rectangle((22,2,28,17),fill=(20,20,220,255)); sheet.save(source)
            manifest=root/"manifest.json"
            manifest.write_text(json.dumps({"assets":[{"id":"test_sheet","phase":"MVP","status":"draft","promptId":"p","source":"chatgpt","date":"2026-12-07"}]}),encoding="utf-8")
            config=root/"processing.json"
            config.write_text(json.dumps({"assets":[{"id":"test_sheet","source":str(source),"mode":"grid","rows":1,"columns":2,"names":["red","blue"],"output_dir":str(root/"sprites"),"canvas_size":64,"padding":4}]}),encoding="utf-8")
            qa=root/"qa"; result=process_config(config,manifest,qa)
            entries={a["id"]:a for a in json.loads(manifest.read_text(encoding="utf-8"))["assets"]}
            self.assertEqual(len(result["outputs"]),2); self.assertTrue((root/"sprites/red.png").is_file())
            self.assertTrue((qa/"test_sheet_contact.png").is_file())
            self.assertEqual(entries["test_sheet"]["processing"],"cropped_and_normalized")
            self.assertEqual(entries["red"]["status"],"draft")
            self.assertEqual(Image.open(root/"sprites/red.png").getpixel((0,0))[3],0)

if __name__=="__main__": unittest.main()
