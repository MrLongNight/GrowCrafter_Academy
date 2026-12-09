import json
import tempfile
import unittest
from pathlib import Path
from PIL import Image, ImageDraw
from process import generate_rotor_frames, normalize_shared_sprites, normalize_sprite, process_config, remove_chroma_regions, remove_magenta_background, remove_small_alpha_components, split_grid

class ProductionAssetConfigTests(unittest.TestCase):
    def test_shop_harvest_category_uses_eighth_master_cell(self):
        config = json.loads(
            Path("assets/processing.json").read_text(encoding="utf-8")
        )
        spec = next(
            asset
            for asset in config["assets"]
            if asset["id"] == "shop_category_icons_master_sheet"
        )

        self.assertEqual(len(spec["names"]), 9)
        self.assertEqual(
            spec["names"][:6],
            [
                "shop_kategorie_genetik",
                "shop_kategorie_substrat",
                "shop_kategorie_licht",
                "shop_kategorie_klima",
                "shop_kategorie_bewaesserung",
                "shop_kategorie_naehrstoffe",
            ],
        )
        self.assertIsNone(spec["names"][6])
        self.assertEqual(spec["names"][7], "shop_kategorie_ernte")
        self.assertIsNone(spec["names"][8])
        self.assertEqual(spec["output_suffix"], "_final")
        self.assertTrue(
            all(name is None or not name.endswith("_final") for name in spec["names"])
        )


class GridSplitTests(unittest.TestCase):
    def test_splits_row_major_and_keeps_remainder_pixels(self):
        cells=split_grid(Image.new("RGB",(41,20),(12,34,56)),1,2)
        self.assertEqual([c.width for c in cells],[20,21])
        self.assertEqual(sum(c.width for c in cells),41)
        self.assertEqual(cells[0].getpixel((0,0)),(12,34,56))
    def test_cell_inset_removes_grid_borders_from_each_cell(self):
        image=Image.new("RGB",(40,40),(184,87,145))
        draw=ImageDraw.Draw(image)
        for top in (0,20):
            for left in (0,20):
                draw.rectangle((left,top,left+19,top+19),outline=(35,35,40),width=3)
                draw.rectangle((left+7,top+7,left+12,top+12),fill=(220,180,80))
        cells=split_grid(image,2,2,cell_inset=3)
        self.assertEqual([cell.size for cell in cells],[(14,14)]*4)
        self.assertTrue(all(cell.getpixel((0,0))!=(35,35,40) for cell in cells))
        self.assertTrue(all(cell.getpixel((13,13))!=(35,35,40) for cell in cells))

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
    def test_magenta_key_can_remove_enclosed_background_holes_when_enabled(self):
        image=Image.new("RGB",(40,40),(45,120,70))
        ImageDraw.Draw(image).rectangle((12,12,27,27),fill=(193,83,152))
        options={"color":[193,83,152],"chroma_tolerance":0.02,"edge_tolerance":0.22,"min_brightness":35,"require_background_at_border":False}
        default_result=remove_magenta_background(image,options)
        self.assertEqual(default_result.getpixel((20,20))[3],255)
        options["remove_interior_key"]=True
        cleared_result=remove_magenta_background(image,options)
        self.assertEqual(cleared_result.getpixel((20,20))[3],0)
        self.assertEqual(cleared_result.getpixel((5,5))[3],255)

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


class SmallComponentRemovalTests(unittest.TestCase):
    def test_removes_tiny_isolated_alpha_specks_and_preserves_main_sprite(self):
        image=Image.new("RGBA",(24,24),(0,0,0,0))
        d=ImageDraw.Draw(image)
        d.rectangle((7,7,16,16),fill=(45,50,55,255))
        d.point((1,1),fill=(190,40,140,255))
        result=remove_small_alpha_components(image,5)
        self.assertEqual(result.getpixel((1,1))[3],0)
        self.assertEqual(result.getpixel((10,10))[3],255)
        self.assertEqual(result.getchannel("A").getbbox(),(7,7,17,17))

    def test_rejects_removing_the_entire_sprite(self):
        image=Image.new("RGBA",(4,4),(0,0,0,0))
        ImageDraw.Draw(image).point((1,1),fill=(40,40,40,255))
        with self.assertRaises(ValueError):
            remove_small_alpha_components(image,2)


class RotorAnimationTests(unittest.TestCase):
    def test_rotates_only_inner_disk_and_keeps_housing_fixed(self):
        image=Image.new("RGBA",(64,64),(0,0,0,0))
        d=ImageDraw.Draw(image)
        d.ellipse((6,6,58,58),fill=(35,35,40,255))
        d.polygon([(31,11),(37,30),(32,32),(27,30)],fill=(180,180,185,255))
        d.rectangle((57,25,62,39),fill=(55,55,60,255))
        frames=generate_rotor_frames(image,(32,32),18,8)
        self.assertEqual(len(frames),8)
        self.assertTrue(all(frame.size==(64,64) for frame in frames))
        self.assertNotEqual(list(frames[0].getdata()),list(frames[1].getdata()))
        self.assertEqual(frames[0].getpixel((60,32)),frames[1].getpixel((60,32)))
        self.assertEqual(frames[0].getpixel((1,1))[3],frames[1].getpixel((1,1))[3])

    def test_rejects_rotor_region_outside_canvas(self):
        image=Image.new("RGBA",(32,32),(20,20,20,255))
        with self.assertRaises(ValueError):
            generate_rotor_frames(image,(2,2),8,8)


class EnclosedChromaRegionTests(unittest.TestCase):
    def test_removes_only_key_colored_pixels_inside_configured_region(self):
        image=Image.new("RGBA",(24,24),(0,0,0,0))
        d=ImageDraw.Draw(image)
        d.ellipse((3,3,21,21),fill=(196,45,149,255))
        d.ellipse((3,3,21,21),outline=(40,40,45,255),width=4)
        d.point((1,1),fill=(196,45,149,255))
        result=remove_chroma_regions(image,[[7,7,17,17]],[196,45,149],0.04,35)
        self.assertEqual(result.getpixel((12,12))[3],0)
        self.assertEqual(result.getpixel((3,12))[3],255)
        self.assertEqual(result.getpixel((1,1))[3],255)

    def test_rejects_regions_outside_canvas(self):
        image=Image.new("RGBA",(10,10),(0,0,0,0))
        with self.assertRaises(ValueError):
            remove_chroma_regions(image,[[-1,0,5,5]],[196,45,149],0.04,35)


class ChromaKeyTests(unittest.TestCase):

    def test_enclosed_magenta_square_is_removed_from_alpha_bordered_asset(self):
        with tempfile.TemporaryDirectory() as td:
            root = Path(td)
            source = root / "enclosed_square.png"
            image = Image.new("RGBA", (100, 100), (0, 0, 0, 0))
            draw = ImageDraw.Draw(image)
            draw.rectangle((8, 8, 92, 92), fill=(195, 79, 132, 255))
            draw.rounded_rectangle((30, 30, 70, 70), radius=6, fill=(55, 60, 65, 255))
            image.save(source)

            manifest = root / "manifest.json"
            manifest.write_text(json.dumps({"assets": [{
                "id": "enclosed_square", "phase": "MVP", "status": "draft",
                "promptId": "p", "source": "game_asset_studio", "date": "2026-12-09"
            }]}), encoding="utf-8")
            config = root / "processing.json"
            config.write_text(json.dumps({"assets": [{
                "id": "enclosed_square", "source": str(source), "mode": "single",
                "output": str(root / "output.png"), "canvas_size": 64, "padding": 4,
                "background_removal": {
                    "color": [255, 0, 255], "auto_color_from_border": True,
                    "chroma_tolerance": 0.04, "auto_chroma_tolerance": 0.04,
                    "remove_interior_key": True, "min_removed_fraction": 0.025
                }
            }]}), encoding="utf-8")

            process_config(config, manifest, root / "qa")
            output = Image.open(root / "output.png").convert("RGBA")
            self.assertEqual(output.getpixel((0, 0))[3], 0)
            self.assertEqual(output.getpixel((32, 32))[3], 255)

    def test_interior_auto_key_removes_magenta_and_preserves_brown_pot_and_seed(self):
        image = Image.new("RGB", (64, 64), (195, 42, 150))
        draw = ImageDraw.Draw(image)
        # Brown foreground stays distinct from a vivid magenta background at 0.12 chroma tolerance.
        draw.rounded_rectangle((15, 25, 49, 55), radius=7, fill=(139, 76, 58), outline=(65, 35, 29), width=3)
        draw.ellipse((26, 13, 38, 29), fill=(110, 64, 44), outline=(65, 35, 29), width=2)
        draw.rectangle((18, 30, 46, 37), fill=(85, 55, 42))

        result = remove_magenta_background(image, {
            "color": [255, 0, 255],
            "auto_color_from_border": True,
            "chroma_tolerance": 0.12,
            "auto_chroma_tolerance": 0.12,
            "remove_interior_key": True,
            "min_removed_fraction": 0.05,
        })

        self.assertEqual(result.getpixel((0, 0))[3], 0)
        self.assertEqual(result.getpixel((5, 5))[3], 0)
        self.assertEqual(result.getpixel((32, 45))[3], 255)
        self.assertEqual(result.getpixel((32, 20))[3], 255)
        self.assertEqual(result.getpixel((32, 33))[3], 255)

    def test_edge_connected_auto_key_preserves_brown_pot_close_to_pink_background(self):
        image = Image.new("RGB", (64, 64), (195, 79, 132))
        draw = ImageDraw.Draw(image)
        # Brown pot and seed tones are intentionally close in hue to the pink backdrop.
        draw.rounded_rectangle((15, 25, 49, 55), radius=7, fill=(139, 76, 58), outline=(65, 35, 29), width=3)
        draw.ellipse((26, 13, 38, 29), fill=(110, 64, 44), outline=(65, 35, 29), width=2)
        draw.rectangle((18, 30, 46, 37), fill=(85, 55, 42))

        result = remove_magenta_background(image, {
            "color": [255, 0, 255],
            "auto_color_from_border": True,
            "chroma_tolerance": 0.04,
            "auto_chroma_tolerance": 0.04,
            "min_removed_fraction": 0.05,
        })

        self.assertEqual(result.getpixel((0, 0))[3], 0)
        self.assertEqual(result.getpixel((32, 45))[3], 255)
        self.assertEqual(result.getpixel((32, 20))[3], 255)
        self.assertEqual(result.getpixel((32, 33))[3], 255)

    def test_border_estimator_chooses_dominant_backdrop_not_mixed_channel_median(self):
        image = Image.new("RGB", (100, 60), (246, 28, 173))
        draw = ImageDraw.Draw(image)
        # A substantial secondary pink object touches the perimeter band.
        draw.rectangle((0, 0, 11, 59), fill=(195, 79, 132))
        draw.rectangle((35, 18, 65, 42), fill=(55, 60, 65))

        from process import _estimate_border_color
        key = _estimate_border_color(image)

        self.assertGreater(key[0], 230)
        self.assertLess(key[1], 40)
        self.assertGreater(key[2], 160)

    def test_auto_border_key_removes_actual_rendered_magenta_not_prompt_hex(self):
        image = Image.new("RGB", (48, 32), (246, 28, 173))
        draw = ImageDraw.Draw(image)
        draw.rectangle((2, 2, 10, 6), fill=(120, 13, 87))  # connected tinted backdrop
        draw.rectangle((14, 7, 35, 25), fill=(52, 57, 63))
        draw.rectangle((20, 12, 24, 16), fill=(246, 28, 173))  # enclosed object detail

        result = remove_magenta_background(image, {
            "color": [255, 0, 255],  # prompt color is deliberately not the rendered color
            "auto_color_from_border": True,
            "chroma_tolerance": 0.06,
            "auto_chroma_tolerance": 0.18,
            "edge_tolerance": 0.24,
            "min_removed_fraction": 0.05,
        })

        self.assertEqual(result.getpixel((0, 0))[3], 0)
        self.assertEqual(result.getpixel((5, 3))[3], 0)
        self.assertEqual(result.getpixel((15, 8))[3], 255)
        self.assertEqual(result.getpixel((22, 14))[3], 255)

    def test_fixed_wrong_key_fails_instead_of_silently_publishing_opaque_background(self):
        image = Image.new("RGB", (40, 30), (246, 28, 173))
        ImageDraw.Draw(image).rounded_rectangle((12, 5, 28, 25), radius=3, fill=(60, 65, 70))

        with self.assertRaisesRegex(ValueError, "configured key does not match"):
            remove_magenta_background(image, {
                "color": [255, 0, 255],
                "chroma_tolerance": 0.02,
                "min_removed_fraction": 0.025,
            })

    def test_auto_key_is_estimated_once_from_master_for_all_grid_cells(self):
        with tempfile.TemporaryDirectory() as td:
            root = Path(td)
            source = root / "sheet.png"
            sheet = Image.new("RGB", (80, 40), (246, 28, 173))
            draw = ImageDraw.Draw(sheet)
            draw.rectangle((12, 10, 27, 30), fill=(50, 60, 70))
            draw.rectangle((52, 10, 67, 30), fill=(65, 70, 75))
            sheet.save(source)

            manifest = root / "manifest.json"
            manifest.write_text(json.dumps({"assets": [{"id": "test_sheet"}]}), encoding="utf-8")
            config = root / "config.json"
            config.write_text(json.dumps({"assets": [{
                "id": "test_sheet", "source": str(source), "mode": "grid",
                "rows": 1, "columns": 2, "names": ["first", "second"],
                "output_dir": str(root / "sprites"), "canvas_size": 64, "padding": 4,
                "background_removal": {
                    "color": [255, 0, 255], "auto_color_from_border": True,
                    "chroma_tolerance": 0.06, "auto_chroma_tolerance": 0.18,
                    "min_removed_fraction": 0.05
                }
            }]}), encoding="utf-8")

            process_config(config, manifest, root / "qa")
            for name in ("first", "second"):
                output = Image.open(root / "sprites" / f"{name}.png").convert("RGBA")
                self.assertEqual(output.getpixel((0, 0))[3], 0)
                self.assertEqual(output.getpixel((32, 32))[3], 255)
                self.assertIsNotNone(output.getchannel("A").getbbox())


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


    def test_explicit_cell_boxes_key_the_master_before_tight_foreground_crops(self):
        with tempfile.TemporaryDirectory() as td:
            root = Path(td)
            source = root / "tight_cells.png"
            sheet = Image.new("RGB", (100, 40), (246, 28, 173))
            draw = ImageDraw.Draw(sheet)
            draw.rectangle((10, 5, 45, 35), fill=(45, 115, 65))
            draw.rectangle((55, 5, 90, 35), fill=(55, 75, 160))
            sheet.save(source)

            manifest = root / "manifest.json"
            manifest.write_text(json.dumps({"assets": [{
                "id": "tight_sheet", "phase": "MVP", "status": "draft",
                "promptId": "p", "source": "game_asset_studio", "date": "2026-12-09"
            }]}), encoding="utf-8")
            config = root / "processing.json"
            config.write_text(json.dumps({"assets": [{
                "id": "tight_sheet", "source": str(source), "mode": "grid",
                "cell_boxes": [[10, 5, 45, 35], [55, 5, 90, 35]],
                "names": ["plant_a", "plant_b"], "output_dir": str(root / "sprites"),
                "canvas_size": 64, "padding": 4, "scale_mode": "shared",
                "background_removal": {
                    "color": [255, 0, 255], "auto_color_from_border": True,
                    "auto_chroma_tolerance": 0.18, "min_removed_fraction": 0.05,
                    "remove_interior_key": True
                }
            }]}), encoding="utf-8")

            process_config(config, manifest, root / "qa")
            for name in ("plant_a", "plant_b"):
                output = Image.open(root / "sprites" / f"{name}.png").convert("RGBA")
                self.assertEqual(output.getpixel((0, 0))[3], 0)
                self.assertEqual(output.getpixel((32, 32))[3], 255)

    def test_grid_processing_uses_explicit_cell_boxes_to_remove_panel_frames(self):
        with tempfile.TemporaryDirectory() as td:
            root=Path(td); source=root/"sheet.png"
            sheet=Image.new("RGB",(200,100),(193,83,152)); draw=ImageDraw.Draw(sheet)
            draw.rectangle((10,10,90,90),outline=(35,35,40),width=3)
            draw.rectangle((110,10,190,90),outline=(35,35,40),width=3)
            draw.ellipse((35,35,65,65),fill=(45,100,170))
            draw.ellipse((135,35,165,65),fill=(45,100,170))
            sheet.save(source)
            manifest=root/"manifest.json"
            manifest.write_text(json.dumps({"assets":[{"id":"test_sheet","phase":"MVP","status":"draft","promptId":"p","source":"game_asset_studio","date":"2026-12-09"}]}),encoding="utf-8")
            config=root/"processing.json"
            config.write_text(json.dumps({"assets":[{
                "id":"test_sheet","source":str(source),"mode":"grid","rows":1,"columns":2,
                "cell_boxes":[[14,14,86,86],[114,14,186,86]],
                "names":["first","second"],"output_dir":str(root/"sprites"),
                "canvas_size":64,"padding":4,
                "background_removal":{"color":[193,83,152],"chroma_tolerance":0.02,"edge_tolerance":0.22,"min_brightness":35}
            }]}),encoding="utf-8")
            result=process_config(config,manifest,root/"qa")
            self.assertEqual(len(result["outputs"]),2)
            for name in ("first","second"):
                output=Image.open(root/"sprites"/f"{name}.png").convert("RGBA")
                self.assertEqual(output.getpixel((0,0))[3],0)
                self.assertGreater(output.getchannel("A").getbbox()[2],0)
                self.assertEqual(output.getpixel((32,32))[3],255)

    def test_grid_processing_skips_unnamed_blank_cell(self):
        with tempfile.TemporaryDirectory() as td:
            root=Path(td); source=root/"sheet.png"
            sheet=Image.new("RGB",(80,40),(193,83,152)); draw=ImageDraw.Draw(sheet)
            draw.rectangle((4,4,35,35),fill=(45,95,170))
            sheet.save(source)
            manifest=root/"manifest.json"
            manifest.write_text(json.dumps({"assets":[{"id":"test_sheet","phase":"MVP","status":"draft","promptId":"p","source":"game_asset_studio","date":"2026-12-09"}]}),encoding="utf-8")
            config=root/"processing.json"
            config.write_text(json.dumps({"assets":[{
                "id":"test_sheet","source":str(source),"mode":"grid","rows":1,"columns":2,
                "cell_inset":2,"names":["present",None],"output_dir":str(root/"sprites"),
                "canvas_size":64,"padding":4,
                "background_removal":{"color":[193,83,152],"chroma_tolerance":0.02,"edge_tolerance":0.22,"min_brightness":35}
            }]}),encoding="utf-8")
            result=process_config(config,manifest,root/"qa")
            self.assertEqual(len(result["outputs"]),1)
            self.assertTrue((root/"sprites"/"present.png").is_file())
            self.assertFalse((root/"sprites"/"None.png").exists())
            entries={a["id"]:a for a in json.loads(manifest.read_text(encoding="utf-8"))["assets"]}
            self.assertEqual(entries["test_sheet"]["derivedFiles"],[(root/"sprites"/"present.png").as_posix()])

    def test_grid_processing_reuses_master_key_for_every_cropped_cell(self):
        with tempfile.TemporaryDirectory() as td:
            root=Path(td); source=root/"sheet.png"
            sheet=Image.new("RGB",(80,40),(246,28,173)); draw=ImageDraw.Draw(sheet)
            for left in (0,40):
                draw.rectangle((left,0,left+39,39),outline=(35,35,40),width=3)
                draw.rectangle((left+15,14,left+24,25),fill=(40,100,180))
            # The second icon is deliberately wider and approaches the cell edge,
            # so estimating a separate key from that cell's perimeter would be unsafe.
            draw.rectangle((52,6,76,33),fill=(65,70,75))
            sheet.save(source)
            manifest=root/"manifest.json"
            manifest.write_text(json.dumps({"assets":[{"id":"test_sheet","phase":"MVP","status":"draft","promptId":"p","source":"game_asset_studio","date":"2026-12-09"}]}),encoding="utf-8")
            config=root/"processing.json"
            config.write_text(json.dumps({"assets":[{
                "id":"test_sheet","source":str(source),"mode":"grid","rows":1,"columns":2,
                "cell_inset":4,"names":["first","second"],"output_dir":str(root/"sprites"),
                "canvas_size":64,"padding":4,
                "background_removal":{
                    "color":[255,0,255],"auto_color_from_border":True,
                    "chroma_tolerance":0.06,"auto_chroma_tolerance":0.18,
                    "edge_tolerance":0.22,"min_brightness":35,
                    "min_removed_fraction":0.025,"max_residual_edge_fraction":0.025
                }
            }]}),encoding="utf-8")
            result=process_config(config,manifest,root/"qa")
            self.assertEqual(len(result["outputs"]),2)
            for name in ("first","second"):
                output=Image.open(root/"sprites"/f"{name}.png").convert("RGBA")
                self.assertEqual(output.getpixel((0,0))[3],0)
                self.assertIsNotNone(output.getchannel("A").getbbox())
                self.assertEqual(output.getpixel((32,32))[3],255)

    def test_single_asset_crop_box_removes_external_bars_before_normalization(self):
        with tempfile.TemporaryDirectory() as td:
            root=Path(td); source=root/"source.png"
            image=Image.new("RGB",(100,80),(193,83,152)); draw=ImageDraw.Draw(image)
            draw.rectangle((0,0,14,79),fill=(0,0,0))
            draw.rectangle((85,0,99,79),fill=(0,0,0))
            draw.ellipse((35,25,64,54),fill=(70,125,65))
            image.save(source)
            manifest=root/"manifest.json"
            manifest.write_text(json.dumps({"assets":[{"id":"test_single","phase":"MVP","status":"draft","promptId":"p","source":"game_asset_studio","date":"2026-12-09"}]}),encoding="utf-8")
            config=root/"processing.json"
            config.write_text(json.dumps({"assets":[{
                "id":"test_single","source":str(source),"mode":"single","output":str(root/"out.png"),
                "canvas_size":64,"padding":4,"trim":True,"crop_box":[15,0,85,80],
                "background_removal":{"color":[193,83,152],"chroma_tolerance":0.02,"edge_tolerance":0.22,"min_brightness":35}
            }]}),encoding="utf-8")
            process_config(config,manifest,root/"qa")
            output=Image.open(root/"out.png").convert("RGBA")
            opaque_black=sum(1 for r,g,b,a in output.getdata() if a>0 and max(r,g,b)<10)
            self.assertLess(opaque_black,30)  # small dark comic-outline pixels are valid; external bars are not
            self.assertIsNotNone(output.getchannel("A").getbbox())

    def test_single_asset_can_generate_eight_rotor_frames(self):
        with tempfile.TemporaryDirectory() as td:
            root=Path(td); source=root/"fan.png"
            image=Image.new("RGBA",(64,64),(0,0,0,0))
            d=ImageDraw.Draw(image)
            d.ellipse((8,8,56,56),fill=(35,35,40,255))
            d.polygon([(31,10),(37,30),(32,32),(27,30)],fill=(180,180,185,255))
            d.point((1,1),fill=(190,40,140,255))
            image.save(source)
            manifest=root/"manifest.json"
            manifest.write_text(json.dumps({"assets":[{"id":"fan_base","phase":"MVP","status":"draft","promptId":"p","source":"game_asset_studio","date":"2026-12-07"}]}),encoding="utf-8")
            names=[f"fan_anim_{i:02d}" for i in range(1,9)]
            config=root/"processing.json"
            config.write_text(json.dumps({"assets":[{
                "id":"fan_base","source":str(source),"mode":"single","output":str(root/"base.png"),
                "canvas_size":64,"padding":4,"min_component_area":5,
                "rotor_animation":{"frame_count":8,"center":[32,32],"radius":18,"names":names,"output_dir":str(root/"frames")}
            }]}),encoding="utf-8")
            result=process_config(config,manifest,root/"qa")
            entries={a["id"]:a for a in json.loads(manifest.read_text(encoding="utf-8"))["assets"]}
            self.assertEqual(len(result["outputs"]),9)
            self.assertEqual(len([name for name in names if (root/"frames"/f"{name}.png").is_file()]),8)
            self.assertEqual(len([name for name in names if entries[name]["sourceId"]=="fan_base"]),8)
            self.assertEqual(Image.open(root/"base.png").getpixel((0,0))[3],0)
            self.assertTrue((root/"qa"/"fan_base_contact.png").is_file())


    def test_blue_chroma_key_removes_enclosed_background_and_preserves_plant_colors(self):
        key = (0, 70, 255)
        image = Image.new("RGBA", (64, 64), (*key, 255))
        draw = ImageDraw.Draw(image)
        outline = (59, 42, 32, 255)
        green = (95, 174, 75, 255)

        # Plant stem and leaves in the project palette.
        draw.line((32, 56, 32, 8), fill=outline, width=5)
        draw.ellipse((17, 12, 27, 22), fill=green)
        draw.ellipse((37, 12, 47, 22), fill=green)

        # A closed outline creates a blue pocket that edge-only removal misses.
        draw.rectangle((18, 30, 46, 48), outline=outline, width=3)

        result = remove_magenta_background(
            image,
            {
                "color": list(key),
                "chroma_tolerance": 0.08,
                "edge_tolerance": 0.45,
                "min_brightness": 35,
                "min_removed_fraction": 0.025,
                "max_residual_edge_fraction": 0.025,
                "remove_interior_key": True,
            },
        )

        self.assertEqual(result.getpixel((0, 0))[3], 0)
        self.assertEqual(result.getpixel((32, 54))[3], 255)
        self.assertEqual(result.getpixel((22, 16))[3], 255)
        self.assertEqual(result.getpixel((25, 38))[3], 0)
        self.assertFalse(
            any(pixel[:3] == key and pixel[3] > 0 for pixel in result.getdata())
        )


class BackgroundRemovalLayerTests(unittest.TestCase):
    def test_second_chroma_key_does_not_restore_pixels_removed_by_first_key(self):
        image = Image.new("RGBA", (16, 16), (64, 139, 184, 255))
        draw = ImageDraw.Draw(image)
        draw.rectangle((0, 0, 15, 2), fill=(27, 66, 138, 255))

        first = remove_magenta_background(
            image,
            {
                "color": [64, 139, 184],
                "chroma_tolerance": 0.08,
                "edge_tolerance": 0.45,
                "min_removed_fraction": 0.025,
                "residual_chroma_tolerance": 0.08,
                "max_residual_edge_fraction": 0.025,
                "remove_interior_key": True,
            },
        )
        second = remove_magenta_background(
            first,
            {
                "color": [27, 66, 138],
                "chroma_tolerance": 0.08,
                "edge_tolerance": 0.45,
                "remove_interior_key": True,
            },
        )

        self.assertEqual(first.getpixel((8, 3))[3], 0)
        self.assertEqual(second.getpixel((8, 3))[3], 0)
        self.assertEqual(second.getpixel((8, 0))[3], 0)

    def test_process_config_applies_multiple_background_keys_to_a_single_sprite(self):
        with tempfile.TemporaryDirectory() as td:
            root = Path(td)
            source = root / "layered_blue.png"
            image = Image.new("RGBA", (64, 64), (64, 139, 184, 255))
            draw = ImageDraw.Draw(image)
            draw.rectangle((0, 0, 63, 4), fill=(27, 66, 138, 255))
            draw.line((32, 58, 32, 10), fill=(59, 42, 32, 255), width=5)
            draw.ellipse((18, 15, 28, 25), fill=(95, 174, 75, 255))
            draw.ellipse((36, 15, 46, 25), fill=(95, 174, 75, 255))
            image.save(source)

            manifest = root / "manifest.json"
            manifest.write_text(
                json.dumps({"assets": [{
                    "id": "layered_blue",
                    "phase": "MVP",
                    "status": "draft",
                    "promptId": "p",
                    "source": "game_asset_studio",
                    "date": "2026-12-09",
                }]}),
                encoding="utf-8",
            )
            config = root / "processing.json"
            config.write_text(
                json.dumps({"assets": [{
                    "id": "layered_blue",
                    "source": str(source),
                    "mode": "single",
                    "output": str(root / "output.png"),
                    "canvas_size": 64,
                    "padding": 0,
                    "trim": False,
                    "background_removal_layers": [
                        {
                            "color": [64, 139, 184],
                            "chroma_tolerance": 0.08,
                            "edge_tolerance": 0.45,
                            "min_removed_fraction": 0.025,
                            "residual_chroma_tolerance": 0.08,
                            "max_residual_edge_fraction": 0.025,
                            "remove_interior_key": True,
                        },
                        {
                            "color": [27, 66, 138],
                            "chroma_tolerance": 0.08,
                            "edge_tolerance": 0.45,
                            "remove_interior_key": True,
                        },
                    ],
                }]}),
                encoding="utf-8",
            )

            process_config(config, manifest, root / "qa")
            result = Image.open(root / "output.png").convert("RGBA")
            self.assertEqual(result.getpixel((0, 0))[3], 0)
            self.assertEqual(result.getpixel((10, 10))[3], 0)
            self.assertEqual(result.getpixel((32, 55))[3], 255)
            self.assertEqual(result.getpixel((23, 20))[3], 255)


class BlackBackgroundChromaKeyTests(unittest.TestCase):
    def test_black_background_removal_preserves_dark_brown_comic_outlines(self):
        image = Image.new("RGBA", (64, 64), (0, 0, 0, 255))
        draw = ImageDraw.Draw(image)
        outline = (59, 42, 32, 255)
        green = (95, 174, 75, 255)

        draw.line((32, 56, 32, 8), fill=outline, width=5)
        draw.ellipse((14, 14, 28, 28), fill=green, outline=outline, width=3)
        draw.ellipse((36, 14, 50, 28), fill=green, outline=outline, width=3)

        result = remove_magenta_background(
            image,
            {
                "color": [0, 0, 0],
                "chroma_tolerance": 0.012,
                "edge_tolerance": 0.04,
                "min_brightness": 0,
                "min_removed_fraction": 0.30,
                "residual_chroma_tolerance": 0.02,
                "max_residual_edge_fraction": 0.01,
            },
        )

        self.assertEqual(result.getpixel((0, 0))[3], 0)
        self.assertEqual(result.getpixel((32, 32))[3], 255)
        self.assertEqual(result.getpixel((20, 20))[3], 255)
        self.assertEqual(result.getpixel((44, 20))[3], 255)

if __name__=="__main__": unittest.main()
