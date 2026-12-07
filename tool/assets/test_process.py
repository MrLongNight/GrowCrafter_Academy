import json
import tempfile
import unittest
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw
from process import remove_chroma_background, split_grid, normalize_sprite, normalize_shared_sprites, process_config

class ChromaKeyTests(unittest.TestCase):
    def test_removes_edge_connected_magenta_but_preserves_disconnected_detail(self):
        image = Image.new("RGB",(20,20),(255,0,255))
        draw = ImageDraw.Draw(image); draw.rectangle((5,5,14,14), fill=(40,150,70))
        draw.point((9,9), fill=(255,0,255))
        result = np.asarray(remove_chroma_background(image, edge_threshold=150))
        self.assertEqual(int(result[0,0,3]),0)
        self.assertEqual(int(result[9,9,3]),255)
        self.assertEqual(tuple(result[9,9,:3]),(255,0,255))
        self.assertEqual(int(result[7,7,3]),255)

    def test_decontaminates_antialiased_edge(self):
        image=Image.new("RGB",(12,12),(255,0,255))
        draw=ImageDraw.Draw(image); draw.rectangle((4,4,7,7),fill=(255,255,255))
        image.putpixel((3,5),(255,128,255))
        pixel=np.asarray(remove_chroma_background(image,edge_threshold=150))[5,3]
        self.assertGreater(int(pixel[3]),0); self.assertLess(int(pixel[3]),255)
        self.assertGreater(int(pixel[1]),240)

    def test_auto_detects_a_flat_green_background(self):
        image=Image.new("RGB",(24,24),(178,225,133))
        ImageDraw.Draw(image).rectangle((7,7,16,16),fill=(55,85,45))
        result=np.asarray(remove_chroma_background(image,key_color=None))
        self.assertEqual(int(result[0,0,3]),0)
        self.assertEqual(int(result[10,10,3]),255)

    def test_auto_removes_only_outer_frame_and_preserves_inset_color_regions(self):
        image=Image.new("RGB",(30,30),(255,255,255))
        draw=ImageDraw.Draw(image); draw.rectangle((3,3,26,26),fill=(190,75,135))
        draw.rectangle((10,10,19,19),fill=(35,40,35))
        result=np.asarray(remove_chroma_background(image,key_color=None))
        self.assertEqual(int(result[0,0,3]),0)
        self.assertEqual(int(result[5,5,3]),255)
        self.assertEqual(int(result[14,14,3]),255)

    def test_auto_removes_large_inset_rectangular_background_card(self):
        image=Image.new("RGB",(100,100),(240,240,240))
        draw=ImageDraw.Draw(image)
        draw.rectangle((18,12,82,88),fill=(190,75,135))
        draw.ellipse((35,35,65,65),fill=(35,95,45))
        result=np.asarray(remove_chroma_background(image,key_color=None))
        self.assertEqual(int(result[20,20,3]),0)
        self.assertEqual(int(result[50,50,3]),255)

    def test_auto_preserves_irregular_magenta_object_shadow(self):
        image=Image.new("RGB",(100,100),(245,245,245))
        draw=ImageDraw.Draw(image)
        draw.polygon([(40,30),(75,40),(68,72),(50,66),(35,52)],fill=(190,75,135))
        result=np.asarray(remove_chroma_background(image,key_color=None))
        self.assertEqual(int(result[48,47,3]),255)

class GridSplitTests(unittest.TestCase):
    def test_row_major_split_and_transparent_normalization(self):
        sheet=Image.new("RGB",(40,20),(255,0,255)); draw=ImageDraw.Draw(sheet)
        draw.rectangle((2,2,8,17),fill=(220,20,20)); draw.rectangle((22,2,28,17),fill=(20,20,220))
        cells=split_grid(sheet,1,2)
        self.assertEqual(len(cells),2); self.assertEqual(cells[0].size,(20,20))
        sprite=normalize_sprite(remove_chroma_background(cells[0]),64,4)
        pixels=np.asarray(sprite)
        self.assertEqual(sprite.mode,"RGBA"); self.assertEqual(int(pixels[0,0,3]),0)
        self.assertGreater(int(pixels[:,:,3].max()),0)

    def test_splits_non_divisible_dimensions_without_losing_edge_pixels(self):
        cells = split_grid(Image.new("RGB",(41,20)),1,2)
        self.assertEqual([cell.width for cell in cells],[20,21])
        self.assertEqual(sum(cell.width for cell in cells),41)

class SharedScaleTests(unittest.TestCase):
    def test_shared_scale_preserves_relative_sprite_heights(self):
        small=Image.new("RGBA",(40,40),(0,0,0,0))
        large=Image.new("RGBA",(40,40),(0,0,0,0))
        ImageDraw.Draw(small).rectangle((15,20,24,29),fill=(20,150,30,255))
        ImageDraw.Draw(large).rectangle((10,10,29,29),fill=(20,150,30,255))
        out=normalize_shared_sprites([small,large],100,10)
        heights=[im.getchannel("A").getbbox()[3]-im.getchannel("A").getbbox()[1] for im in out]
        self.assertAlmostEqual(heights[1]/heights[0],2.0,delta=0.15)


class PipelineIntegrationTests(unittest.TestCase):
    def test_grid_processing_creates_draft_children_and_contact_sheet(self):
        with tempfile.TemporaryDirectory() as td:
            root=Path(td); source=root/"source.png"
            sheet=Image.new("RGB",(40,20),(255,0,255)); draw=ImageDraw.Draw(sheet)
            draw.rectangle((2,2,8,17),fill=(220,20,20)); draw.rectangle((22,2,28,17),fill=(20,20,220))
            sheet.save(source)
            manifest=root/"manifest.json"
            manifest.write_text(json.dumps({"assets":[{"id":"test_sheet","phase":"MVP","status":"draft","promptId":"p","source":"chatgpt","date":"2026-12-07"}]}))
            cfg=root/"processing.json"
            cfg.write_text(json.dumps({"assets":[{"id":"test_sheet","source":str(source),"mode":"grid","rows":1,"columns":2,"names":["red","blue"],"output_dir":str(root/"sprites"),"canvas_size":64,"padding":4}]}))
            qa=root/"qa"; result=process_config(cfg,manifest,qa)
            entries={x["id"]:x for x in json.loads(manifest.read_text())["assets"]}
            self.assertEqual(len(result["outputs"]),2)
            self.assertTrue((root/"sprites/red.png").is_file())
            self.assertTrue((root/"sprites/blue.png").is_file())
            self.assertTrue((qa/"test_sheet_contact.png").is_file())
            self.assertEqual(entries["test_sheet"]["role"],"source_sheet")
            self.assertEqual(entries["red"]["status"],"draft")
            self.assertEqual(entries["blue"]["transferStatus"],"in_repo")

if __name__ == "__main__":
    unittest.main()
