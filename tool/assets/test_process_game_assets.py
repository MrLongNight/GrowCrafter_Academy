import json
import tempfile
import unittest
from unittest.mock import patch

import process_game_assets
import process_audio
from pathlib import Path

from PIL import Image, ImageDraw

from process_game_assets import (
    contain, parse_source_name, process_file, qa_fail, remove_key,
    slice_grid, trim_alpha, _has_processed, _is_row_grouped_loop,
    _apply_scene_integration_to_record, _save, _border_key_ratio,
    _fit_shared_anchor, _fit_shared_bottom_center, _plan,
)
from process_audio import parse_audio_source_name, _peak_correction_db
from sync_ok_to_runtime import _runtime_rel
from sync_drive_transfer import transfer_target_path, _manifest, _make_unmapped_review


class GameAssetPipelineTests(unittest.TestCase):
    def test_magenta_key_residue_on_visible_edge_fails_qa(self):
        image = Image.new("RGBA", (40, 40), (0, 0, 0, 0))
        ImageDraw.Draw(image).line((0, 0, 39, 39), fill=(245, 0, 245, 255), width=2)
        self.assertIn("Magenta-Halo", qa_fail(image))

    def test_dark_purple_artwork_outline_on_visible_edge_passes_qa(self):
        image = Image.new("RGBA", (40, 40), (0, 0, 0, 0))
        ImageDraw.Draw(image).line((0, 0, 39, 39), fill=(126, 48, 116, 255), width=2)
        self.assertIsNone(qa_fail(image))

    def test_parse_grid_and_loop_schema(self):
        grid = parse_source_name("shelf_set_a__grid4x2__s_NEW.png")
        loop = parse_source_name("shop_cat__loop6x1__s_NEW.webp")
        self.assertEqual((grid["mode"], grid["cols"], grid["rows"]), ("grid", 4, 2))
        self.assertEqual((loop["mode"], loop["cols"], loop["rows"]), ("loop", 6, 1))

    def test_parse_character_source_name_with_canonical_id(self):
        parsed = parse_source_name("C01_character-male_head_hands__grid4x2__raw_NEW.jpg")
        self.assertEqual(parsed["name"], "c01_character-male_head_hands")
        self.assertEqual((parsed["mode"], parsed["cols"], parsed["rows"]), ("grid", 4, 2))

    def test_rejects_noncanonical_source_name(self):
        with self.assertRaises(ValueError):
            parse_source_name("bad image name.png")

    def test_edge_connected_and_enclosed_chroma_key_regions_are_removed(self):
        image = Image.new("RGB", (40, 40), (255, 0, 255))
        draw = ImageDraw.Draw(image)
        draw.rectangle((7, 7, 32, 32), fill=(20, 140, 45))
        draw.rectangle((15, 15, 24, 24), fill=(255, 0, 255))
        result = remove_key(image)
        self.assertEqual(result.getpixel((0, 0))[3], 0)
        self.assertEqual(result.getpixel((19, 19))[3], 0)
        self.assertEqual(result.getpixel((10, 10))[3], 255)

    def test_existing_alpha_is_preserved(self):
        image = Image.new("RGBA", (12, 12), (255, 0, 255, 255))
        image.putpixel((4, 4), (30, 50, 70, 64))
        result = remove_key(image)
        self.assertEqual(result.getpixel((4, 4))[3], 64)
        self.assertEqual(result.getpixel((0, 0))[3], 255)

    def test_trim_adds_padding_and_reports_original_bounds(self):
        image = Image.new("RGBA", (20, 20), (0, 0, 0, 0))
        image.putpixel((10, 10), (255, 255, 255, 255))
        trimmed, bounds = trim_alpha(image, 2)
        self.assertEqual(bounds, (10, 10, 11, 11))
        self.assertEqual(trimmed.size, (5, 5))

    def test_contain_preserves_aspect_ratio_and_target_canvas(self):
        image = Image.new("RGBA", (100, 50), (20, 30, 40, 255))
        fitted = contain(image, (120, 90))
        self.assertEqual(fitted.size, (120, 90))
        self.assertEqual(fitted.getchannel("A").getbbox(), (0, 15, 120, 75))

    def test_saved_asset_metadata_records_visible_alpha_geometry(self):
        with tempfile.TemporaryDirectory() as temp:
            folder = Path(temp)
            source = folder / "prop__trans__xs_NEW.png"
            image = Image.new("RGBA", (120, 90), (0, 0, 0, 0))
            ImageDraw.Draw(image).rectangle(
                (30, 10, 89, 79), fill=(40, 120, 60, 255)
            )

            output, record = _save(
                image,
                source,
                "prop_trans",
                "xs",
                "bottom_center",
                (0, 0),
                1,
                False,
                check_key_halo=False,
                require_transparency=True,
            )

            self.assertTrue(output.is_file())
            self.assertEqual(record["visible_bounds"], [30, 10, 90, 80])
            self.assertEqual(record["visible_width_px"], 60)
            self.assertEqual(record["visible_height_px"], 70)
            self.assertEqual(record["visible_width_ratio"], 0.5)
            self.assertEqual(record["visible_height_ratio"], round(70 / 90, 6))
            self.assertEqual(record["visible_bottom_gap_px"], 10)
            self.assertEqual(record["visible_center_offset_x_px"], 0.0)
            self.assertEqual(record["applied_scale"], 1.0)
            self.assertEqual(record["native_size"], [120, 90])

    def test_grid_cells_use_one_sheet_scale_and_bottom_center_anchor(self):
        wide = Image.new("RGBA", (80, 40), (40, 120, 60, 255))
        narrow = Image.new("RGBA", (40, 40), (40, 120, 60, 255))

        fitted = _fit_shared_bottom_center([wide, narrow], (120, 90))

        self.assertEqual([image.size for image in fitted], [(120, 90), (120, 90)])
        # The source pixels are retained; target canvas padding must not upscale art.
        self.assertEqual(fitted[0].getchannel("A").getbbox(), (20, 50, 100, 90))
        self.assertEqual(fitted[1].getchannel("A").getbbox(), (40, 50, 80, 90))

    def test_shared_bottom_center_only_downscales_when_a_cell_overflows(self):
        large = Image.new("RGBA", (240, 120), (40, 120, 60, 255))
        smaller = Image.new("RGBA", (160, 80), (40, 120, 60, 255))

        fitted = _fit_shared_bottom_center([large, smaller], (120, 90))

        self.assertEqual([image.size for image in fitted], [(120, 90), (120, 90)])
        self.assertEqual(fitted[0].getchannel("A").getbbox(), (0, 30, 120, 90))
        self.assertEqual(fitted[1].getchannel("A").getbbox(), (20, 50, 100, 90))

    def test_shared_anchor_modes_preserve_native_pixels_and_align_visible_canvas(self):
        image = Image.new("RGBA", (4, 2), (25, 50, 75, 255))
        target = (10, 8)
        expected = {
            "top_left": (0, 0, 4, 2),
            "top_center": (3, 0, 7, 2),
            "center": (3, 3, 7, 5),
            "center_left": (0, 3, 4, 5),
            "center_right": (6, 3, 10, 5),
            "bottom_center": (3, 6, 7, 8),
        }
        for anchor, bounds in expected.items():
            with self.subTest(anchor=anchor):
                fitted = _fit_shared_anchor([image], target, anchor)[0]
                self.assertEqual(fitted.size, target)
                self.assertEqual(fitted.getchannel("A").getbbox(), bounds)
                self.assertEqual(fitted.info["applied_scale"], 1.0)
                self.assertEqual(fitted.info["native_size"], [4, 2])

    def test_generic_grid_pipeline_uses_bottom_anchor_in_every_registered_scene(self):
        scene_ids = (
            "S01_growshop",
            "S02_seedshop",
            "S03_wohnzimmer",
            "S04_schlafzimmer_growzelt",
            "S05_stadtstrasse_01",
            "S06_stadtstrasse_02",
            "S07_balkon",
            "S08_stadtpark",
            "S09_job_lager",
            "S10_entsorgung",
        )
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp) / "game_assets"
            for scene_id in scene_ids:
                folder = root / "scenes" / scene_id / "l2_dynamic"
                folder.mkdir(parents=True)
                source = folder / "leaf__grid2x1__xs_NEW.png"
                sheet = Image.new("RGB", (80, 40), (255, 0, 255))
                draw = ImageDraw.Draw(sheet)
                draw.rectangle((4, 4, 25, 30), fill=(40, 120, 60))
                draw.rectangle((45, 8, 70, 30), fill=(40, 120, 60))
                sheet.save(source)

                planned = _plan(
                    source,
                    parse_source_name(source),
                    root,
                    [],
                    "legacy",
                    [],
                )

                self.assertEqual(len(planned), 2, scene_id)
                self.assertTrue(
                    all(item[2] == "bottom_center" for item in planned),
                    scene_id,
                )
                for item in planned:
                    self.assertEqual(item[0].size, (120, 90), scene_id)
                    bounds = item[0].getchannel("A").getbbox()
                    self.assertIsNotNone(bounds, scene_id)
                    self.assertGreaterEqual(bounds[3], 82, scene_id)

    def test_grid_processing_obeys_manifest_center_anchor(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp) / "game_assets"
            folder = root / "scenes" / "S02_seedshop" / "l2_dynamic"
            folder.mkdir(parents=True)
            source = folder / "wall_charts__grid2x1__xs_NEW.png"
            sheet = Image.new("RGB", (80, 40), (255, 0, 255))
            draw = ImageDraw.Draw(sheet)
            draw.rectangle((8, 8, 24, 28), fill=(40, 120, 60))
            draw.rectangle((48, 8, 64, 28), fill=(40, 120, 60))
            sheet.save(source)
            (folder.parent / "ASSET_IMPORT_INDEX.json").write_text(
                json.dumps({
                    "assets": [{
                        "id": "wall_charts",
                        "repo_target_path": (
                            "game_assets/scenes/S02_seedshop/l2_dynamic/"
                            "wall_charts__grid2x1__xs_NEW.png"
                        ),
                        "anchor": "center",
                        "background": "magenta_#FF00FF",
                    }],
                }),
                encoding="utf-8",
            )

            planned = _plan(
                source,
                parse_source_name(source),
                root,
                [],
                "legacy",
                [],
            )

            self.assertEqual(len(planned), 2)
            for image, _, anchor, _, _ in planned:
                self.assertEqual(anchor, "top_left")
                bounds = image.getchannel("A").getbbox()
                self.assertIsNotNone(bounds)
                self.assertAlmostEqual((bounds[0] + bounds[2]) / 2, 60, delta=1)
                self.assertAlmostEqual((bounds[1] + bounds[3]) / 2, 45, delta=1)

    def test_full_layer_render_path_remains_unchanged(self):
        with tempfile.TemporaryDirectory() as temp:
            folder = Path(temp)
            source = folder / "cleanplate__full__raw_NEW.png"
            Image.new("RGB", (640, 360), (55, 75, 95)).save(source)

            planned = _plan(
                source,
                parse_source_name(source),
                folder,
                [],
                "legacy",
                [],
            )

            self.assertEqual(len(planned), 1)
            image, stem, anchor, offset, _ = planned[0]
            self.assertEqual(stem, "cleanplate_full")
            self.assertEqual(image.size, (1920, 1080))
            self.assertEqual(anchor, "center")
            self.assertEqual(offset, (0, 0))
            self.assertEqual(image.getpixel((960, 540)), (55, 75, 95))

    def test_declared_wind_group_fails_closed_when_one_sheet_is_missing(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp) / "game_assets"
            folder = root / "scenes" / "S02_seedshop" / "l2_dynamic"
            folder.mkdir(parents=True)
            asset_ids = [
                f"mother_plants_giant_woody_wind_f{frame}"
                for frame in range(1, 7)
            ]
            for asset_id in asset_ids[:-1]:
                sheet = Image.new("RGB", (120, 80), (255, 0, 255))
                ImageDraw.Draw(sheet).rectangle(
                    (5, 5, 25, 65), fill=(45, 135, 55)
                )
                sheet.save(folder / f"{asset_id}__grid3x2__xs_NEW.png")
            scene_folder = folder.parent
            (scene_folder / "ASSET_MANIFEST.json").write_text(
                json.dumps({
                    "wind_animation_groups": {
                        "mother_plants_giant_woody_loop": {
                            "ordered_asset_ids": asset_ids,
                        },
                    },
                }),
                encoding="utf-8",
            )
            (scene_folder / "ASSET_IMPORT_INDEX.json").write_text(
                json.dumps({
                    "assets": [
                        {
                            "id": asset_id,
                            "repo_target_path": (
                                f"game_assets/scenes/S02_seedshop/l2_dynamic/"
                                f"{asset_id}__grid3x2__xs_NEW.png"
                            ),
                        }
                        for asset_id in asset_ids
                    ],
                }),
                encoding="utf-8",
            )
            source = folder / f"{asset_ids[0]}__grid3x2__xs_NEW.png"

            with self.assertRaisesRegex(ValueError, "incomplete"):
                _plan(
                    source,
                    parse_source_name(source),
                    root,
                    [],
                    "legacy",
                    [],
                )

    def test_declared_wind_sheets_share_cell_crop_and_scale(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp) / "game_assets"
            folder = root / "scenes" / "S02_seedshop" / "l2_dynamic"
            folder.mkdir(parents=True)
            asset_ids = [
                f"mother_plants_giant_woody_wind_f{frame}"
                for frame in range(1, 7)
            ]
            for frame_number, asset_id in enumerate(asset_ids, start=1):
                sheet = Image.new("RGB", (121, 80), (255, 0, 255))
                draw = ImageDraw.Draw(sheet)
                shift = frame_number - 1
                for row in range(2):
                    for column in range(3):
                        left = column * 40 + 4 + shift
                        top = row * 40 + 5
                        draw.rectangle(
                            (left, top, left + 12, top + 26),
                            fill=(45, 135, 55),
                        )
                sheet.save(folder / f"{asset_id}__grid3x2__xs_NEW.png")

            sample_sheet = Image.open(
                folder / f"{asset_ids[0]}__grid3x2__xs_NEW.png"
            )
            sample_cells = process_game_assets.slice_sheet(
                sample_sheet, 3, 2, background="magenta_#FF00FF"
            )
            self.assertGreater(
                len({cell.size for cell in sample_cells}),
                1,
                "The fixture must exercise variable widths across grid columns.",
            )

            scene_folder = folder.parent
            (scene_folder / "ASSET_MANIFEST.json").write_text(
                json.dumps({
                    "assets": [{"id": asset_id} for asset_id in asset_ids],
                    "wind_animation_groups": {
                        "mother_plants_giant_woody_loop": {
                            "ordered_asset_ids": asset_ids,
                        },
                    },
                }),
                encoding="utf-8",
            )
            (scene_folder / "ASSET_IMPORT_INDEX.json").write_text(
                json.dumps({
                    "assets": [
                        {
                            "id": asset_id,
                            "repo_target_path": (
                                f"game_assets/scenes/S02_seedshop/l2_dynamic/"
                                f"{asset_id}__grid3x2__xs_NEW.png"
                            ),
                            "layer": "l2_dynamic",
                            "background": "magenta_#FF00FF",
                        }
                        for asset_id in asset_ids
                    ],
                }),
                encoding="utf-8",
            )

            plans = []
            for asset_id in asset_ids[:2]:
                source = folder / f"{asset_id}__grid3x2__xs_NEW.png"
                plans.append(
                    _plan(
                        source,
                        parse_source_name(source),
                        root,
                        [],
                        "legacy",
                        [],
                    )
                )

            self.assertEqual(len(plans[0]), 6)
            self.assertTrue(all(item[2] == "bottom_center" for item in plans[0]))
            self.assertTrue(all(item[0].size == (120, 90) for item in plans[0]))
            self.assertTrue(all(item[0].info["applied_scale"] == 1.0 for item in plans[0]))
            first_frame_bounds = plans[0][0][0].getchannel("A").getbbox()
            second_frame_bounds = plans[1][0][0].getchannel("A").getbbox()
            self.assertIsNotNone(first_frame_bounds)
            self.assertIsNotNone(second_frame_bounds)
            self.assertGreater(second_frame_bounds[0], first_frame_bounds[0])

    def test_grid_is_row_major_and_covers_all_pixels(self):
        image = Image.new("RGB", (21, 10), "red")
        ImageDraw.Draw(image).rectangle((11, 0, 20, 9), fill="blue")
        cells = slice_grid(image, 2, 1)
        self.assertEqual(len(cells), 2)
        self.assertEqual(cells[0].size, (10, 10))
        self.assertEqual(cells[1].size, (11, 10))
        self.assertEqual(cells[1].getpixel((2, 2)), (0, 0, 255))

    def test_empty_alpha_fails_qa(self):
        self.assertIn("leere Zelle", qa_fail(Image.new("RGBA", (32, 32), (0, 0, 0, 0))))

    def test_original_grid_cut_edge_is_reported(self):
        image = Image.new("RGBA", (32, 32), (40, 70, 80, 255))
        self.assertIn("Zellkante", qa_fail(image, check_cell_edges=True))

    def test_trans_processing_keeps_input_and_writes_webp_qa(self):
        with tempfile.TemporaryDirectory() as temp:
            folder = Path(temp)
            source = folder / "leaf__trans__xs_NEW.png"
            image = Image.new("RGB", (40, 40), (255, 0, 255))
            ImageDraw.Draw(image).ellipse((10, 5, 29, 34), fill=(45, 130, 35))
            image.save(source)
            original = source.read_bytes()
            outputs, records, failures = process_file(source, folder, folder / "qa")
            self.assertEqual(source.read_bytes(), original)
            self.assertEqual(len(outputs), 1)
            self.assertTrue(outputs[0].name.endswith("_trans_QA.webp"))
            self.assertEqual(records[0]["status"], "QA")
            self.assertFalse(failures)
            with Image.open(outputs[0]) as actual:
                self.assertEqual(actual.size, (120, 90))

    def test_multirow_loop_sheet_splits_each_row_into_its_own_loop(self):
        with tempfile.TemporaryDirectory() as temp:
            folder = Path(temp)
            source = folder / "animated_props__loop2x2__xs_NEW.png"
            (folder / "transfer_mapping.json").write_text(
                '{"items":[{"repo_target_path":"game_assets/scenes/S01_growshop/l2_dynamic/animated_props__loop2x2__xs_NEW.png",'
                '"sequence_layout":"row_groups"}]}',
                encoding="utf-8",
            )
            sheet = Image.new("RGB", (80, 80), (255, 0, 255))
            draw = ImageDraw.Draw(sheet)
            draw.rectangle((4, 5, 14, 30), fill=(20, 90, 160))
            draw.rectangle((24, 5, 35, 30), fill=(20, 90, 160))
            draw.rectangle((44, 44, 56, 70), fill=(40, 130, 60))
            draw.rectangle((64, 44, 75, 70), fill=(40, 130, 60))
            sheet.save(source)
            outputs, records, _ = process_file(source, folder, folder / "qa")
            self.assertEqual(len(outputs), 4)
            self.assertTrue(outputs[0].name.endswith("_trans_g01_f01_QA.webp"))
            self.assertIn("_trans_g01_f02_", outputs[1].name)
            self.assertIn("_trans_g02_f01_", outputs[2].name)
            self.assertEqual([r["loop_group"] for r in records], [1, 1, 2, 2])
            self.assertEqual([r["loop_frame"] for r in records], [1, 2, 1, 2])
            self.assertEqual([r["frames"] for r in records], [2, 2, 2, 2])
            self.assertTrue(all(r["anchor"] == "bottom_center" for r in records))
            self.assertEqual(len(outputs), 4)
            for output in outputs:
                with Image.open(output) as frame:
                    self.assertEqual(frame.size, (120, 90))
                    bounds = frame.getchannel("A").getbbox()
                    self.assertIsNotNone(bounds)
                    self.assertEqual(
                        bounds[3], 90,
                        "every row-group frame must use the bottom anchor",
                    )

    def test_unmapped_multirow_loop_keeps_one_row_major_sequence(self):
        with tempfile.TemporaryDirectory() as temp:
            folder = Path(temp)
            source = folder / "pedestrian__loop2x2__xs_NEW.png"
            sheet = Image.new("RGB", (80, 80), (255, 0, 255))
            draw = ImageDraw.Draw(sheet)
            for x, y, colour in (
                (4, 4, (20, 90, 160)), (44, 4, (40, 130, 60)),
                (4, 44, (170, 90, 30)), (44, 44, (80, 70, 180)),
            ):
                draw.rectangle((x, y, x + 12, y + 22), fill=colour)
            sheet.save(source)
            outputs, records, _ = process_file(source, folder, folder / "qa")
            self.assertEqual(len(outputs), 4)
            self.assertTrue(outputs[0].name.endswith("_trans_f01_QA.webp") or "_trans_f01_FAIL.webp" in outputs[0].name)
            self.assertTrue(outputs[3].name.endswith("_trans_f04_QA.webp") or "_trans_f04_FAIL.webp" in outputs[3].name)
            self.assertEqual([r["frames"] for r in records], [4, 4, 4, 4])
            self.assertTrue(all("loop_group" not in r for r in records))

    def test_loop_outputs_share_canvas_and_bottom_center_anchor(self):
        with tempfile.TemporaryDirectory() as temp:
            folder = Path(temp)
            source = folder / "fan__loop2x1__xs_NEW.png"
            sheet = Image.new("RGB", (80, 40), (255, 0, 255))
            ImageDraw.Draw(sheet).rectangle((5, 5, 20, 32), fill=(20, 90, 160))
            ImageDraw.Draw(sheet).rectangle((48, 10, 70, 32), fill=(20, 90, 160))
            sheet.save(source)
            outputs, records, _ = process_file(source, folder, folder / "qa")
            self.assertEqual(len(outputs), 2)
            self.assertTrue(outputs[0].name.endswith("_trans_f01_QA.webp"))
            visible_bounds = []
            for output in outputs:
                with Image.open(output) as frame:
                    self.assertEqual(frame.size, (120, 90))
                    bounds = frame.getchannel("A").getbbox()
                    self.assertIsNotNone(bounds)
                    visible_bounds.append(bounds)
                    self.assertEqual(bounds[3], 90, "visible sprite must sit on the bottom anchor")
            self.assertEqual(len({bound[3] for bound in visible_bounds}), 1)
            self.assertTrue(all(r["anchor"] == "bottom_center" for r in records))

    def test_grid_cells_are_chroma_keyed_once_and_reused_for_edge_qa(self):
        with tempfile.TemporaryDirectory() as temp:
            folder = Path(temp)
            source = folder / "props__grid2x2__xs_NEW.png"
            sheet = Image.new("RGB", (80, 80), (255, 0, 255))
            draw = ImageDraw.Draw(sheet)
            draw.rectangle((4, 4, 30, 30), fill=(20, 90, 160))
            draw.rectangle((44, 4, 70, 30), fill=(40, 130, 60))
            draw.rectangle((4, 44, 30, 70), fill=(170, 90, 30))
            draw.rectangle((44, 44, 70, 70), fill=(80, 70, 180))
            sheet.save(source)

            with patch("process_game_assets.remove_key", wraps=remove_key) as keyer:
                outputs, records, failures = process_file(source, folder, folder / "qa")

            self.assertEqual(len(outputs), 4)
            self.assertEqual(len(records), 4)
            self.assertFalse(failures)
            self.assertEqual(keyer.call_count, 4)

    def test_processed_sibling_is_matched_to_the_same_mode(self):
        with tempfile.TemporaryDirectory() as temp:
            folder = Path(temp)
            (folder / "plant_full_QA.webp").write_bytes(b"placeholder")
            full = parse_source_name("plant__full__raw_NEW.png")
            trans = parse_source_name("plant__trans__s_NEW.png")
            self.assertTrue(_has_processed(folder, full))
            self.assertFalse(_has_processed(folder, trans))

    def test_grid_processed_sibling_matches_any_frame(self):
        with tempfile.TemporaryDirectory() as temp:
            folder = Path(temp)
            (folder / "shelf_02_trans_OK.webp").write_bytes(b"placeholder")
            grid = parse_source_name("shelf__grid4x2__s_NEW.png")
            self.assertTrue(_has_processed(folder, grid))

    def test_failed_image_sibling_is_not_treated_as_processed(self):
        with tempfile.TemporaryDirectory() as temp:
            folder = Path(temp)
            (folder / "shelf_01_trans_QA.webp").write_bytes(b"placeholder")
            (folder / "shelf_02_trans_FAIL.webp").write_bytes(b"placeholder")
            grid = parse_source_name("shelf__grid2x1__s_NEW.png")
            self.assertFalse(_has_processed(folder, grid))

    def test_failed_audio_sibling_is_not_treated_as_processed(self):
        with tempfile.TemporaryDirectory() as temp:
            folder = Path(temp)
            failed = folder / "ambient_loop_FAIL.ogg"
            failed.write_bytes(b"placeholder")
            self.assertFalse(process_audio._has_processed(folder, "ambient", "loop"))
            (folder / "ambient_loop_QA.ogg").write_bytes(b"placeholder")
            self.assertFalse(process_audio._has_processed(folder, "ambient", "loop"))
            failed.unlink()
            self.assertTrue(process_audio._has_processed(folder, "ambient", "loop"))

    def test_audio_peak_correction_only_attenuates_to_headroom(self):
        self.assertAlmostEqual(_peak_correction_db(0.0), -3.3)
        self.assertAlmostEqual(_peak_correction_db(-1.0), -2.3)
        self.assertAlmostEqual(_peak_correction_db(-3.0), -0.3)
        self.assertEqual(_peak_correction_db(-4.0), 0.0)
        self.assertAlmostEqual(_peak_correction_db(-0.8,target_dbfs=-1.3), -0.8)

    def test_music_loop_vorbis_peak_overshoot_is_corrected_before_qa(self):
        with tempfile.TemporaryDirectory() as temp:
            folder = Path(temp) / "audio" / "music"
            folder.mkdir(parents=True)
            source = folder / "ambient__loop_NEW.ogg"
            source.write_bytes(b"source")

            def fake_encode(_source, output, *_args, **_kwargs):
                output.write_bytes(b"encoded")

            with patch("process_audio._probe", side_effect=[
                ({"channels": 2, "sample_rate": "44100"}, 12.0),
                ({"channels": 2, "sample_rate": "44100"}, 12.0),
            ]), patch("process_audio._run_ffmpeg", side_effect=fake_encode), \
                 patch("process_audio._apply_peak_headroom", return_value=(-1.5, -20.0, -0.8)) as headroom, \
                 patch("process_audio._loop_boundary_check", return_value=True):
                output, record, error = process_audio.process_file(source)

            headroom.assert_called_once_with(output, 2, target_dbfs=-1.3)
            self.assertIsNone(error)
            self.assertEqual(record["status"], "QA")
            self.assertEqual(output.name, "ambient_loop_QA.ogg")

    def test_audio_schema_accepts_flac_and_rejects_bad_names(self):
        parsed = parse_audio_source_name("clip_fan_low__loop_NEW.flac")
        self.assertEqual((parsed["name"], parsed["kind"], parsed["ext"]),
                         ("clip_fan_low", "loop", "flac"))
        with self.assertRaises(ValueError):
            parse_audio_source_name("clip fan loop.mp3")

    def test_drive_transfer_double_dash_path_mapping(self):
        target = transfer_target_path(
            "scenes--S01_growshop--l2_dynamic--shelf_set_a__grid4x2__s_NEW.png",
            "game_assets",
        )
        self.assertEqual(
            target.as_posix(),
            "game_assets/scenes/S01_growshop/l2_dynamic/shelf_set_a__grid4x2__s_NEW.png",
        )

    def test_drive_transfer_prefixed_game_assets_path_is_preserved(self):
        target = transfer_target_path(
            "game_assets/scenes/S01_growshop/l2_dynamic/cat__loop6x1__s_NEW.png",
            "game_assets",
        )
        self.assertEqual(
            target.as_posix(),
            "game_assets/scenes/S01_growshop/l2_dynamic/cat__loop6x1__s_NEW.png",
        )

    def test_drive_transfer_documents_go_to_timestamped_log_folder(self):
        target = transfer_target_path(
            "batch_manifest.json",
            "game_assets",
            batch_name="S01_growshop_batch_01",
            timestamp="20261213T055700Z",
        )
        self.assertEqual(
            target.as_posix(),
            "game_assets/_transfer_logs/20261213T055700Z_S01_growshop_batch_01/batch_manifest.json",
        )

    def test_cli_rejects_global_force_without_asset_selector(self):
        import sys
        with tempfile.TemporaryDirectory() as temp, patch.object(
            sys, "argv", ["process_game_assets.py", "--root", temp, "--force"]
        ):
            self.assertEqual(process_game_assets.main(), 1)

    def test_workflow_enforces_required_processing_order(self):
        workflow = (
            Path(__file__).resolve().parents[2]
            / ".github"
            / "workflows"
            / "assets-process-batch.yml"
        ).read_text(encoding="utf-8")
        ordered_steps = [
            "Run asset pipeline unit tests",
            "Sync transfer files from Google Drive folder into game_assets/",
            "Import and validate per-scene JSON + Markdown document pairs",
            "Validate repository asset pipeline state",
            "Build incremental image processing plan",
            "Upload planned workspace for processing and publish",
            "Process images from the incremental plan",
            "Process audio (OGG Vorbis 44.1 kHz, Trim/Normalize & Pre-QA)",
            "Upload processed workspace for publish",
            "Commit imported sources, processed assets, metadata & QA reports to main",
        ]
        positions = [workflow.index(f"- name: {name}") for name in ordered_steps]
        self.assertEqual(positions, sorted(positions))

    def test_opaque_non_magenta_background_fails_transparent_sprite_qa(self):
        image = Image.new("RGBA", (32, 24), (35, 145, 55, 255))
        ImageDraw.Draw(image).rectangle((10, 6, 21, 17), fill=(220, 210, 180, 255))

        self.assertIn(
            "Hintergrund nicht freigestellt",
            qa_fail(image, require_transparency=True),
        )
        self.assertIsNone(qa_fail(image, require_transparency=False))

    def test_trans_sheet_with_opaque_non_magenta_background_generates_fail_output(self):
        with tempfile.TemporaryDirectory() as temp:
            folder = Path(temp)
            source = folder / "leaf__trans__s_NEW.png"
            image = Image.new("RGB", (40, 30), (35, 145, 55))
            ImageDraw.Draw(image).ellipse((12, 6, 27, 23), fill=(220, 210, 180))
            image.save(source)

            outputs, records, failures = process_file(source, folder, folder / "qa")

            self.assertTrue(outputs[0].name.endswith("_FAIL.webp"))
            self.assertEqual(records[0]["status"], "FAIL")
            self.assertIn("Hintergrund nicht freigestellt", records[0]["reason"])
            self.assertTrue(failures)

    def test_auto_key_does_not_remove_uniform_non_magenta_background(self):
        image = Image.new("RGB", (40, 30), (35, 145, 55))
        ImageDraw.Draw(image).rectangle((12, 8, 27, 21), fill=(220, 210, 180))

        result = remove_key(image)

        self.assertEqual(result.getpixel((0, 0))[3], 255)
        self.assertEqual(result.getpixel((18, 14))[3], 255)

    def test_soft_key_matte_uses_local_foreground_colour_for_edge_recovery(self):
        image = Image.new("RGBA", (40, 30), (255, 0, 254, 255))
        draw = ImageDraw.Draw(image)
        green = (20, 140, 50)
        yellow = (235, 205, 35)
        draw.rectangle((5, 5, 15, 24), fill=green)
        draw.rectangle((24, 5, 34, 24), fill=yellow)

        for point, foreground in (((4, 12), green), ((23, 12), yellow)):
            alpha = 0.12
            mixed = tuple(
                round((255, 0, 254)[channel] * (1 - alpha) + foreground[channel] * alpha)
                for channel in range(3)
            )
            image.putpixel(point, (*mixed, 255))

        result = remove_key(image, background="magenta_#FF00FE", tolerance=12)

        for point, foreground in (((4, 12), green), ((23, 12), yellow)):
            edge = result.getpixel(point)
            self.assertGreater(edge[3], 0)
            self.assertLess(edge[3], 255)
            for channel in range(3):
                self.assertLess(abs(edge[channel] - foreground[channel]), 8)

    def test_one_scene_publish_is_gated_on_processing_and_unwaived_qa(self):
        workflow = (
            Path(__file__).resolve().parents[2]
            / ".github"
            / "workflows"
            / "assets-process-one-scene.yml"
        ).read_text(encoding="utf-8")
        commit_step = workflow.split(
            "- name: Commit scene sources and generated processing outputs to main", 1
        )[1].split("- name: Final One Scene processing gate", 1)[0]

        self.assertIn("if: success() && !cancelled() && inputs.dry_run == false", commit_step)
        self.assertIn('process_status="$(cat build/scene_process_exit_code', commit_step)
        self.assertIn('qa_status="$(cat build/scene_qa_validation_exit_code', commit_step)
        self.assertIn("Veröffentlichung übersprungen: Processing-Exitcode=", commit_step)
        self.assertIn('result.get("unwaived_fail_frames", result.get("fail_frames", []))', workflow)

    def test_one_scene_run_summary_is_concise_and_reports_root_cause(self):
        workflow = (
            Path(__file__).resolve().parents[2]
            / ".github"
            / "workflows"
            / "assets-process-one-scene.yml"
        ).read_text(encoding="utf-8")
        publish_step = workflow.split(
            "- name: Commit scene sources and generated processing outputs to main", 1
        )[1].split("- name: Final One Scene processing gate", 1)[0]
        self.assertIn("record_publish_failure()", publish_step)
        self.assertIn('cat "$publish_log"', publish_step)
        self.assertIn("git rebase origin/main", publish_step)
        self.assertIn("git push origin HEAD:main", publish_step)
        self.assertIn("git stash push --keep-index", publish_step)
        self.assertIn("- name: Write concise One Scene summary", workflow)
        summary = workflow.split("- name: Write concise One Scene summary", 1)[1]
        self.assertIn("Fehlgeschlagen bei:", summary)
        self.assertIn("Weitere Schritte wurden deshalb übersprungen.", summary)
        self.assertIn("Manifest-Quellen verfügbar:", summary)
        self.assertIn("Drive-Dateien:", summary)
        self.assertIn('if name=="Drive-Download":', summary)
        self.assertIn("Im Szenenordner fehlen das Szenenmanifest und die Summary/Guide-Datei.", summary)
        self.assertIn("ast.literal_eval", summary)
        self.assertNotIn("Vollständige Drive-Download-Dateiliste", summary)
        self.assertNotIn("Nicht zugeordnete Drive-Dateien", summary)
        self.assertNotIn("Vollständige Fehlerursachen", workflow)
        self.assertNotIn("failed_steps=()", workflow)

    def test_keyer_recovers_magenta_background_when_a_corner_is_covered(self):
        image = Image.new("RGB", (80, 60), (255, 0, 255))
        draw = ImageDraw.Draw(image)
        draw.rectangle((0, 0, 25, 25), fill=(59, 42, 32))
        draw.rectangle((4, 4, 20, 20), fill=(45, 140, 50))
        result = remove_key(image)
        self.assertEqual(result.getpixel((79, 59))[3], 0)
        self.assertEqual(result.getpixel((5, 5))[3], 255)
        self.assertEqual(result.getpixel((40, 30))[3], 0)

    def test_keyer_removes_enclosed_magenta_background_islands(self):
        image = Image.new("RGB", (80, 60), (255, 0, 254))
        draw = ImageDraw.Draw(image)
        # A closed object outline separates the inner key-colour island
        # from the exterior background; both regions must become transparent.
        draw.rectangle((18, 8, 61, 51), fill=(35, 45, 55))
        draw.rectangle((24, 14, 55, 45), fill=(45, 140, 50))
        draw.rectangle((30, 20, 49, 39), fill=(255, 0, 254))
        result = remove_key(image)
        self.assertEqual(result.getpixel((0, 0))[3], 0)
        self.assertEqual(result.getpixel((40, 30))[3], 0)
        self.assertEqual(result.getpixel((20, 10))[3], 255)
        self.assertEqual(result.getpixel((40, 15))[3], 255)

    def test_jpg_source_is_keyed_with_jpeg_tolerance_and_dark_outline_survives(self):
        with tempfile.TemporaryDirectory() as temp:
            path = Path(temp) / "key_test.jpg"
            image = Image.new("RGB", (80, 60), (255, 0, 255))
            draw = ImageDraw.Draw(image)
            draw.rectangle((10, 8, 69, 51), fill=(59, 42, 32))
            draw.rectangle((14, 12, 65, 47), fill=(45, 140, 50))
            image.save(path, format="JPEG", quality=60, subsampling=2)
            with Image.open(path) as source:
                keyed = remove_key(source)
            self.assertEqual(keyed.getpixel((0, 0))[3], 0)
            self.assertEqual(keyed.getpixel((40, 30))[3], 255)
            self.assertEqual(keyed.getpixel((10, 30))[3], 255)

    def test_jpg_input_generates_webp_output_and_keeps_original(self):
        with tempfile.TemporaryDirectory() as temp:
            folder = Path(temp)
            source = folder / "leaf__trans__xs_NEW.jpg"
            image = Image.new("RGB", (80, 60), (255, 0, 255))
            ImageDraw.Draw(image).ellipse((20, 6, 59, 53), fill=(45, 140, 50))
            image.save(source, format="JPEG", quality=75)
            original = source.read_bytes()
            outputs, records, failures = process_file(source, folder, folder / "qa")
            self.assertEqual(source.read_bytes(), original)
            self.assertEqual(len(outputs), 1)
            self.assertTrue(outputs[0].name.endswith("_trans_QA.webp") or outputs[0].name.endswith("_trans_FAIL.webp"))
            self.assertEqual(outputs[0].suffix, ".webp")
            self.assertEqual(records[0]["status"], "QA" if not failures else "FAIL")

    def test_full_mode_keeps_black_background_for_screen_blend(self):
        with tempfile.TemporaryDirectory() as temp:
            folder = Path(temp)
            source = folder / "l4_glow__full__raw_NEW.jpg"
            image = Image.new("RGB", (320, 180), (0, 0, 0))
            ImageDraw.Draw(image).ellipse((120, 50, 200, 130), fill=(230, 210, 120))
            image.save(source, format="JPEG", quality=92)
            outputs, _, _ = process_file(source, folder, folder / "qa")
            with Image.open(outputs[0]) as result:
                self.assertEqual(result.size, (1920, 1080))
                self.assertLess(max(result.getpixel((0, 0))), 8)

    def test_full_mode_magenta_light_effect_is_not_key_halo_failure(self):
        with tempfile.TemporaryDirectory() as temp:
            folder = Path(temp)
            source = folder / "tent_magenta_glow__full__raw_NEW.jpg"
            image = Image.new("RGB", (320, 180), (0, 0, 0))
            ImageDraw.Draw(image).ellipse((-80, 90, 90, 270), fill=(255, 0, 255))
            image.save(source, format="JPEG", quality=92)
            outputs, records, failures = process_file(source, folder, folder / "qa")
            self.assertFalse(failures)
            self.assertEqual(records[0]["status"], "QA")
            self.assertTrue(outputs[0].name.endswith("_full_QA.webp"))

    def test_transfer_mapping_json_maps_random_jpg_to_exact_schema_path(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            transfer = root / "drive"
            transfer.mkdir()
            repo_mapping = root / "game_assets" / "transfer_mapping.json"
            repo_mapping.parent.mkdir()
            repo_mapping.write_text(
                '{"items":[{"source_filename":"1000013250.jpg",'
                '"repo_target_path":"game_assets/scenes/S01_growshop/l1_base/cleanplate__full__raw_NEW.jpg"}]}',
                encoding="utf-8",
            )
            (transfer / "transfer_mapping.json").write_text(
                '{"batch_name":"S01_growshop_import","items":[{"source_filename":"1000013250.jpg",'
                '"repo_target_path":"game_assets/scenes/S01_growshop/l2_dynamic/shelf_set_a__grid4x2__s_NEW.jpg"}]}',
                encoding="utf-8",
            )
            mapping, _ = _manifest(transfer, repo_mapping)
            self.assertEqual(
                mapping["1000013250.jpg"],
                "game_assets/scenes/S01_growshop/l1_base/cleanplate__full__raw_NEW.jpg",
            )

    def test_descriptive_manifest_filename_maps_source_to_repo_path(self):
        with tempfile.TemporaryDirectory() as temp:
            folder = Path(temp)
            manifest = {
                "items": [{
                    "source_filename": "987654321.jpg",
                    "repo_target_path": "game_assets/scenes/S01_growshop/l2_dynamic/test__trans__s_NEW.jpg",
                }]
            }
            (folder / "S01_growshop_updates_manifest.json").write_text(
                __import__("json").dumps(manifest), encoding="utf-8"
            )
            mapping, _ = _manifest(folder)
            self.assertEqual(
                mapping["987654321.jpg"],
                "game_assets/scenes/S01_growshop/l2_dynamic/test__trans__s_NEW.jpg",
            )

    def test_batch_manifest_drive_filename_maps_exact_source_name(self):
        with tempfile.TemporaryDirectory() as temp:
            folder = Path(temp)
            manifest = {
                "assets": [{
                    "drive_filename": "scenes--S03_wohnzimmer--l1_base--cleanplate__full__raw_NEW.png",
                    "repo_target_path": "game_assets/scenes/S03_wohnzimmer/l1_base/cleanplate__full__raw_NEW.png",
                }]
            }
            (folder / "S03_wohnzimmer_manifest.json").write_text(
                __import__("json").dumps(manifest), encoding="utf-8"
            )
            mapping, _ = _manifest(folder)
            self.assertEqual(
                mapping["scenes--S03_wohnzimmer--l1_base--cleanplate__full__raw_NEW.png"],
                "game_assets/scenes/S03_wohnzimmer/l1_base/cleanplate__full__raw_NEW.png",
            )

    def test_indexed_batch_manifest_maps_numeric_drive_files_when_counts_match(self):
        with tempfile.TemporaryDirectory() as temp:
            folder = Path(temp)
            (folder / "1002.jpg").write_bytes(b"second")
            (folder / "1001.jpg").write_bytes(b"first")
            manifest = {
                "assets": [
                    {"index": 1, "drive_filename": "one.png",
                     "repo_target_path": "game_assets/scenes/S03_wohnzimmer/l1_base/one__full__raw_NEW.jpg"},
                    {"index": 2, "drive_filename": "two.png",
                     "repo_target_path": "game_assets/scenes/S03_wohnzimmer/l2_dynamic/two__grid2x1__s_NEW.jpg"},
                ]
            }
            (folder / "S03_wohnzimmer_manifest.json").write_text(
                __import__("json").dumps(manifest), encoding="utf-8"
            )
            mapping, _ = _manifest(folder)
            self.assertEqual(mapping["1001.jpg"], manifest["assets"][0]["repo_target_path"])
            self.assertEqual(mapping["1002.jpg"], manifest["assets"][1]["repo_target_path"])

    def test_indexed_batch_manifest_leaves_count_mismatch_unmapped(self):
        with tempfile.TemporaryDirectory() as temp:
            folder = Path(temp)
            for name in ("1001.jpg", "1002.jpg", "1003.jpg"):
                (folder / name).write_bytes(b"image")
            manifest = {
                "assets": [
                    {"index": 1, "repo_target_path": "game_assets/scenes/S03_wohnzimmer/l1_base/one__full__raw_NEW.jpg"},
                    {"index": 2, "repo_target_path": "game_assets/scenes/S03_wohnzimmer/l1_base/two__full__raw_NEW.jpg"},
                ]
            }
            (folder / "S03_wohnzimmer_manifest.json").write_text(
                __import__("json").dumps(manifest), encoding="utf-8"
            )
            mapping, _ = _manifest(folder)
            self.assertNotIn("1001.jpg", mapping)
            self.assertNotIn("1002.jpg", mapping)
            self.assertNotIn("1003.jpg", mapping)

    def test_unmapped_random_jpg_routes_to_inbox(self):
        self.assertEqual(
            transfer_target_path("1000013250.jpg", "game_assets").as_posix(),
            "game_assets/_inbox_unmapped/1000013250.jpg",
        )

    def test_unmapped_inbox_writes_report_and_labelled_contact_sheet(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp) / "game_assets"
            inbox = root / "_inbox_unmapped"
            inbox.mkdir(parents=True)
            Image.new("RGB", (80, 60), (80, 140, 90)).save(inbox / "1000013250.jpg", quality=90)
            qa_dir = Path(temp) / "build" / "asset-qa"
            self.assertEqual(_make_unmapped_review(root, qa_dir), 1)
            self.assertTrue((inbox / "UNMAPPED_REPORT.md").is_file())
            self.assertTrue((qa_dir / "unmapped_contact_sheet.png").is_file())

    def test_runtime_mirror_maps_only_approved_webp_and_ogg(self):
        self.assertEqual(
            _runtime_rel("audio/sfx/water_pour_oneshot_OK.ogg").as_posix(),
            "audio/sfx/water_pour_oneshot.ogg",
        )
        self.assertIsNone(_runtime_rel("audio/sfx/water_pour_oneshot_QA.ogg"))
        self.assertIsNone(_runtime_rel("audio/sfx/source.wav"))

    def test_metadata_only_plan_fails_if_no_existing_frame_record_matches(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp) / "game_assets"
            folder = root / "scenes" / "S01_growshop" / "l2_dynamic"
            folder.mkdir(parents=True)
            source = folder / "fan__trans__xs_NEW.png"
            source.write_bytes(b"source")
            (folder.parent / "ASSET_IMPORT_INDEX.json").write_text(json.dumps({
                "schema_version": 2,
                "assets": [{
                    "target_path": "game_assets/scenes/S01_growshop/l2_dynamic/fan__trans__xs_NEW.png",
                    "layout": "single_sequence",
                    "integration_resolved": {"layout": "single_sequence"},
                }]
            }), encoding="utf-8")
            (folder / "assets_meta.json").write_text(json.dumps({
                "assets": [{"file": "unrelated_trans_QA.webp"}]
            }), encoding="utf-8")
            plan = {
                "render": [],
                "metadata_only": [{
                    "source": "scenes/S01_growshop/l2_dynamic/fan__trans__xs_NEW.png",
                    "sha256": "source-sha",
                    "processor_version": "2.2.0",
                    "params_hash": "params",
                    "render_params_hash": "render",
                    "integration_hash": "integration",
                    "outputs": ["scenes/S01_growshop/l2_dynamic/fan_trans"],
                }],
                "errors": [],
            }

            result = process_game_assets.process_root(root, root.parent / "qa", plan=plan)

            self.assertTrue(result["failed_sources"])
            self.assertFalse(result["metadata_updated"])
            self.assertFalse((root / "_state" / "processed_sources.json").exists())

    def test_metadata_only_plan_accepts_already_current_matching_frame_records(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp) / "game_assets"
            folder = root / "scenes" / "S01_growshop" / "l2_dynamic"
            folder.mkdir(parents=True)
            source = folder / "fan__trans__xs_NEW.png"
            source.write_bytes(b"source")
            integration = {
                "id": "fan",
                "target_path": "game_assets/scenes/S01_growshop/l2_dynamic/fan__trans__xs_NEW.png",
                "layout": "single_sequence",
                "frames_per_sequence": 1,
                "sequences": [{"id": "fan", "row": 1, "fps": 6, "playback": "loop", "order": [1]}],
                "integration_resolved": {
                    "layout": "single_sequence",
                    "sequences": [{"id": "fan", "row": 1, "fps": 6, "playback": "loop", "order": [1]}],
                },
            }
            (folder.parent / "ASSET_IMPORT_INDEX.json").write_text(json.dumps({
                "schema_version": 2, "assets": [integration]
            }), encoding="utf-8")
            record = {"file": "fan_trans_QA.webp", "anchor": "center"}
            _apply_scene_integration_to_record(record, integration)
            (folder / "assets_meta.json").write_text(json.dumps({"assets": [record]}), encoding="utf-8")
            plan = {
                "render": [],
                "metadata_only": [{
                    "source": "scenes/S01_growshop/l2_dynamic/fan__trans__xs_NEW.png",
                    "sha256": "source-sha",
                    "processor_version": "2.2.0",
                    "params_hash": "params",
                    "render_params_hash": "render",
                    "integration_hash": "integration",
                    "outputs": ["scenes/S01_growshop/l2_dynamic/fan_trans"],
                }],
                "errors": [],
            }

            result = process_game_assets.process_root(root, root.parent / "qa", plan=plan)

            self.assertFalse(result["failed_sources"])
            self.assertFalse(result["metadata_updated"])
            self.assertTrue((root / "_state" / "processed_sources.json").is_file())

    def test_manifest_layer_must_match_source_scene_layer(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp) / "game_assets"
            folder = root / "scenes" / "S01_growshop" / "l2_dynamic"
            folder.mkdir(parents=True)
            source = folder / "fan__trans__xs_NEW.png"
            Image.new("RGB", (40, 40), (255, 0, 254)).save(source)
            (folder.parent / "ASSET_IMPORT_INDEX.json").write_text(json.dumps({
                "schema_version": 2,
                "assets": [{
                    "target_path": "game_assets/scenes/S01_growshop/l2_dynamic/fan__trans__xs_NEW.png",
                    "layer": "l1_base",
                    "integration_resolved": {"layer": "l1_base"},
                }]
            }), encoding="utf-8")
            with self.assertRaisesRegex(ValueError, "layer.*does not match"):
                process_file(source, root, root.parent / "qa")

    def test_scene_index_layout_is_authoritative_over_legacy_mapping(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp) / "game_assets"
            folder = root / "scenes" / "S01_growshop" / "l2_dynamic"
            folder.mkdir(parents=True)
            source = folder / "fan__loop4x2__m_NEW.png"
            source.write_bytes(b"")
            (root / "transfer_mapping.json").write_text(json.dumps({
                "items": [{
                    "repo_target_path": "game_assets/scenes/S01_growshop/l2_dynamic/fan__loop4x2__m_NEW.png",
                    "sequence_layout": "row_groups"
                }]
            }), encoding="utf-8")
            (folder.parent / "ASSET_IMPORT_INDEX.json").write_text(json.dumps({
                "schema_version": 2,
                "assets": [{
                    "target_path": "game_assets/scenes/S01_growshop/l2_dynamic/fan__loop4x2__m_NEW.png",
                    "layout": "single_sequence",
                    "integration_resolved": {"layout": "single_sequence"}
                }]
            }), encoding="utf-8")
            info = parse_source_name(source)
            self.assertFalse(_is_row_grouped_loop(folder, info, source, root))

    def test_scene_index_row_groups_is_authoritative_without_mapping_flag(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp) / "game_assets"
            folder = root / "scenes" / "S01_growshop" / "l2_dynamic"
            folder.mkdir(parents=True)
            source = folder / "fan__loop4x2__m_NEW.png"
            source.write_bytes(b"")
            (folder.parent / "ASSET_IMPORT_INDEX.json").write_text(json.dumps({
                "schema_version": 2,
                "assets": [{
                    "target_path": "game_assets/scenes/S01_growshop/l2_dynamic/fan__loop4x2__m_NEW.png",
                    "layout": "row_groups",
                    "sequences": [
                        {"id": "fan_ceiling", "row": 1, "fps": 6, "playback": "loop"},
                        {"id": "fan_table", "row": 2, "fps": 5, "playback": "loop"}
                    ],
                    "frames_per_sequence": 4,
                    "integration_resolved": {"layout": "row_groups"}
                }]
            }), encoding="utf-8")
            info = parse_source_name(source)
            self.assertTrue(_is_row_grouped_loop(folder, info, source, root))

    def test_frame_record_receives_row_specific_sequence_and_keeps_nulls(self):
        integration = {
            "layout": "row_groups",
            "background": "magenta_#FF00FE",
            "frames_per_sequence": 4,
            "sequences": [
                {"id": "fan_ceiling", "row": 1, "fps": None, "playback": "loop", "order": [1,2,3,4]},
                {"id": "fan_table", "row": 2, "fps": 5, "playback": "loop", "order": [1,2,3,4]}
            ],
            "integration_resolved": {
                "layout": "row_groups",
                "sequences": [],
                "background": "magenta_#FF00FE",
                "anchor_source": "bottom_center"
            }
        }
        record = {"file": "fan_trans_g02_f03_QA.webp", "anchor": "bottom_center"}
        _apply_scene_integration_to_record(record, integration)
        self.assertEqual(record["sequence"]["id"], "fan_table")
        self.assertEqual(record["sequence"]["group"], 2)
        self.assertIsNone(record["sequence"]["fps"])
        self.assertEqual(record["sequence"]["frames_per_sequence"], 4)
        self.assertIn("background", record)

    def test_frame_metadata_uses_resolved_values_when_manifest_fields_are_null(self):
        integration = {
            "layout": "row_groups",
            "background": None,
            "blend_mode": None,
            "layer": None,
            "anchor_source": None,
            "frames_per_sequence": None,
            "integration_resolved": {
                "layout": "row_groups",
                "background": "magenta_#FF00FE",
                "blend_mode": "normal",
                "layer": "l2_dynamic",
                "anchor_source": "bottom_center",
                "frames_per_sequence": 4,
                "sequences": [{
                    "id": "fan", "row": 1, "fps": 6,
                    "playback": "loop", "order": [1, 2, 3, 4]
                }],
            },
            "sequences": [],
        }
        record = {"file": "fan_trans_g01_f01_QA.webp", "anchor": "bottom_center"}
        _apply_scene_integration_to_record(record, integration)
        self.assertEqual(record["background"], "magenta_#FF00FE")
        self.assertEqual(record["blend_mode"], "normal")
        self.assertEqual(record["layer"], "l2_dynamic")
        self.assertEqual(record["anchor_source"], "bottom_center")
        self.assertEqual(record["sequence"]["frames_per_sequence"], 4)

    def test_existing_ok_frame_is_never_overwritten_or_duplicated(self):
        with tempfile.TemporaryDirectory() as temp:
            folder = Path(temp)
            source = folder / "fan__trans__s_NEW.png"
            source.write_bytes(b"source")
            ok = folder / "fan_trans_OK.webp"
            original = b"approved-frame-do-not-touch"
            ok.write_bytes(original)

            output, record = _save(
                Image.new("RGBA", (16, 16), (20, 140, 50, 255)),
                source, "fan_trans", "s", "center", (0, 0), 1, False,
            )

            self.assertEqual(output, ok)
            self.assertEqual(ok.read_bytes(), original)
            self.assertFalse((folder / "fan_trans_QA.webp").exists())
            self.assertEqual(record["status"], "OK")
            self.assertEqual(record["approval"], "approved")

    def test_changed_source_marks_ok_approval_stale_without_overwriting_ok(self):
        with tempfile.TemporaryDirectory() as temp:
            folder = Path(temp)
            source = folder / "fan__trans__s_NEW.png"
            source.write_bytes(b"source")
            ok = folder / "fan_trans_OK.webp"
            original = b"approved-frame-do-not-touch"
            ok.write_bytes(original)

            output, record = _save(
                Image.new("RGBA", (16, 16), (20, 140, 50, 255)),
                source, "fan_trans", "s", "center", (0, 0), 1, False,
                approved_stale=True,
            )

            self.assertEqual(output.name, "fan_trans_QA.webp")
            self.assertEqual(ok.read_bytes(), original)
            self.assertEqual(record["approval"], "stale")
            self.assertTrue(record["supersedes_ok"])

    def test_maximum_key_tolerance_does_not_make_the_entire_image_transparent(self):
        image = Image.new("RGB", (40, 40), (255, 0, 254))
        ImageDraw.Draw(image).rectangle((10, 10, 29, 29), fill=(20, 140, 50))

        result = remove_key(image, background="magenta_#FF00FE", tolerance=64)

        self.assertEqual(result.getpixel((0, 0))[3], 0)
        self.assertEqual(result.getpixel((20, 20))[3], 255)

    def test_keyer_bleeds_neighbouring_foreground_rgb_into_transparent_edge_pixels(self):
        image = Image.new("RGB", (32, 24), (255, 0, 254))
        ImageDraw.Draw(image).rectangle((8, 5, 23, 18), fill=(20, 140, 50))

        result = remove_key(image, background="magenta_#FF00FE")

        transparent_edge = result.getpixel((7, 12))
        self.assertEqual(transparent_edge[3], 0)
        self.assertNotEqual(transparent_edge[:3], (255, 0, 254))
        self.assertLess(abs(transparent_edge[1] - 140), 8)

    def test_manifest_magenta_key_uses_soft_alpha_and_despills_edge(self):
        image = Image.new("RGBA", (30, 30), (255, 0, 254, 255))
        draw = ImageDraw.Draw(image)
        draw.rectangle((8, 8, 21, 21), fill=(20, 140, 50, 255))
        key = (255, 0, 254)
        foreground = (20, 140, 50)
        alpha = 0.12
        mixed = tuple(round(key[i] * (1 - alpha) + foreground[i] * alpha) for i in range(3))
        image.putpixel((8, 14), (*mixed, 255))

        result = remove_key(image, background="magenta_#FF00FE", tolerance=12)

        self.assertEqual(result.getpixel((0, 0))[3], 0)
        edge = result.getpixel((8, 14))
        self.assertGreater(edge[3], 0)
        self.assertLess(edge[3], 255)
        self.assertLess(abs(edge[0] - foreground[0]), 8)
        self.assertLess(abs(edge[1] - foreground[1]), 8)
        self.assertLess(abs(edge[2] - foreground[2]), 8)
        self.assertEqual(result.getpixel((14, 14))[3], 255)

    def test_manifest_can_preserve_explicit_magenta_led_region(self):
        image = Image.new("RGBA", (32, 32), (255, 0, 254, 255))
        draw = ImageDraw.Draw(image)
        draw.rectangle((5, 5, 26, 26), fill=(25, 130, 45, 255))
        draw.rectangle((14, 14, 18, 18), fill=(255, 0, 254, 255))

        result = remove_key(
            image,
            background="magenta_#FF00FE",
            keep_magenta_regions=[{"x": 13, "y": 13, "width": 7, "height": 7}],
        )

        self.assertEqual(result.getpixel((0, 0))[3], 0)
        self.assertEqual(result.getpixel((16, 16)), (255, 0, 254, 255))

    def test_expected_magenta_key_missing_on_existing_alpha_source_is_an_error(self):
        image = Image.new("RGBA", (32, 32), (25, 130, 45, 255))
        image.putpixel((0, 0), (0, 0, 0, 0))
        with self.assertRaisesRegex(ValueError, "expected magenta key"):
            remove_key(image, background="magenta_#FF00FE")

    def test_expected_magenta_key_missing_is_an_error(self):
        image = Image.new("RGBA", (32, 32), (25, 130, 45, 255))
        with self.assertRaisesRegex(ValueError, "expected magenta key"):
            remove_key(image, background="magenta_#FF00FE")

    def test_legacy_ff00ff_and_canonical_ff00fe_manifest_keys_are_both_supported(self):
        image = Image.new("RGBA", (24, 24), (255, 0, 255, 255))
        legacy = remove_key(image, background="magenta_#FF00FF")
        canonical = remove_key(image, background="magenta_#FF00FE")
        self.assertEqual(legacy.getpixel((0, 0))[3], 0)
        self.assertEqual(canonical.getpixel((0, 0))[3], 0)

    def test_opaque_or_black_background_is_not_keyed(self):
        image = Image.new("RGBA", (24, 24), (0, 0, 0, 255))
        result = remove_key(image, background="black_#000000")
        self.assertEqual(result.getpixel((0, 0)), (0, 0, 0, 255))
        self.assertEqual(result.getpixel((12, 12))[3], 255)

        opaque = remove_key(image, background="opaque_magenta_#FF00FE")
        self.assertEqual(opaque.getpixel((0, 0))[3], 255)

    def test_declared_key_reports_actual_source_key_color_deviation(self):
        image = Image.new("RGB", (40, 40), (240, 15, 250))
        ImageDraw.Draw(image).rectangle((10, 10, 29, 29), fill=(20, 140, 50))
        warnings = []

        result = remove_key(
            image, background="magenta_#FF00FE", warning_sink=warnings
        )

        self.assertEqual(result.getpixel((0, 0))[3], 0)
        self.assertTrue(any("detected source key" in warning.lower() for warning in warnings))

    def test_key_color_outside_canonical_tolerance_is_reported(self):
        image = Image.new("RGBA", (24, 24), (255, 0, 180, 255))
        warnings = []
        result = remove_key(
            image,
            background="magenta_#FF00B4",
            warning_sink=warnings,
        )
        self.assertEqual(result.getpixel((0, 0))[3], 0)
        self.assertTrue(any("differs from #FF00FE" in warning for warning in warnings))

    def test_halo_qa_checks_alpha_ring_inside_trimmed_crop(self):
        image = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
        draw = ImageDraw.Draw(image)
        draw.rectangle((5, 5, 10, 10), fill=(30, 130, 45, 255))
        image.putpixel((4, 7), (245, 0, 245, 180))
        self.assertGreater(_border_key_ratio(image), 0.005)
        self.assertIn("Magenta-Halo", qa_fail(image))

    def test_bare_opaque_background_directive_processes_full_scene_asset(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp) / "game_assets"
            folder = root / "scenes" / "S01_growshop" / "l1_base"
            folder.mkdir(parents=True)
            source = folder / "cleanplate__full__raw_NEW.jpg"
            Image.new("RGB", (320, 180), (90, 110, 80)).save(source, format="JPEG", quality=90)
            (root / "scenes" / "S01_growshop" / "ASSET_IMPORT_INDEX.json").write_text(json.dumps({
                "schema_version": 2,
                "scene": "S01_growshop",
                "assets": [{
                    "id": "cleanplate",
                    "target_path": "game_assets/scenes/S01_growshop/l1_base/cleanplate__full__raw_NEW.jpg",
                    "layer": "l1_base",
                    "background": "opaque",
                    "integration_resolved": {"background": "opaque", "layer": "l1_base"},
                }],
            }), encoding="utf-8")

            outputs, records, failures = process_file(source, root, root.parent / "qa")

            self.assertEqual(len(outputs), 1)
            self.assertFalse(failures)
            self.assertEqual(records[0]["status"], "QA")

    def test_slice_sheet_snaps_drifted_row_cuts_to_clean_magenta_gutters(self):
        from process_game_assets import slice_sheet

        sheet = Image.new("RGB", (200, 180), (255, 0, 255))
        draw = ImageDraw.Draw(sheet)
        # Tall row 1 (y=10..95) crosses the uniform midpoint y=90; row 2 sits at y=120..165
        draw.rectangle((20, 10, 80, 95), fill=(40, 130, 60))
        draw.rectangle((120, 10, 180, 95), fill=(40, 130, 60))
        draw.rectangle((20, 120, 80, 165), fill=(60, 80, 150))
        draw.rectangle((120, 120, 180, 165), fill=(60, 80, 150))

        warnings = []
        cells = slice_sheet(sheet, 2, 2, background="magenta_#FF00FF", warning_sink=warnings)

        self.assertEqual(len(cells), 4)
        self.assertTrue(any("gutters" in w for w in warnings))
        # Row 1 cells must contain the full green block without clipping y=95
        self.assertGreater(cells[0].height, 95)
        self.assertEqual(cells[0].getpixel((50, 94)), (40, 130, 60))
        self.assertEqual(cells[0].getpixel((50, cells[0].height - 1)), (255, 0, 255))

    def test_shadow_qa_rejects_baked_drop_shadow_but_allows_dark_antialiased_outline(self):
        # 1) Crisp dark sprite with 1px antialiased outline along bottom edge -> must PASS
        clean = Image.new("RGBA", (120, 90), (0, 0, 0, 0))
        draw = ImageDraw.Draw(clean)
        draw.rectangle((10, 20, 110, 84), fill=(35, 35, 38, 255))
        draw.line((10, 85, 110, 85), fill=(35, 35, 38, 120), width=1)
        self.assertIsNone(qa_fail(clean, require_transparency=True))

        # 2) Sprite with a baked wide semi-transparent gray floor shadow extending below -> must FAIL
        shadowed = Image.new("RGBA", (120, 90), (0, 0, 0, 0))
        sdraw = ImageDraw.Draw(shadowed)
        sdraw.rectangle((30, 15, 90, 72), fill=(50, 140, 60, 255))
        sdraw.ellipse((15, 75, 105, 89), fill=(40, 40, 42, 110))
        self.assertIn("Außenschatten", qa_fail(shadowed, require_transparency=True))

    def test_cell_edge_qa_flags_interior_slice_cuts_but_warns_on_outer_sheet_border(self):
        with tempfile.TemporaryDirectory() as temp:
            folder = Path(temp)
            # 1) Flush against outer left border x=0, clean magenta gutter between col 0 and col 1 -> PASS + warning
            flush_source = folder / "shelf_customer__loop2x1__xs_NEW.png"
            flush_sheet = Image.new("RGB", (120, 60), (255, 0, 255))
            fdraw = ImageDraw.Draw(flush_sheet)
            fdraw.rectangle((0, 6, 40, 54), fill=(90, 120, 70))
            fdraw.rectangle((70, 6, 110, 54), fill=(90, 120, 70))
            flush_sheet.save(flush_source)

            outputs, records, failures = process_file(flush_source, folder, folder / "qa")
            self.assertEqual(len(outputs), 2)
            self.assertFalse(failures)
            self.assertTrue(any("outer sheet edge" in w for w in records[0].get("processing_warnings", [])))

            # 2) Motif spanning across the interior cut (no magenta gutter) -> FAIL
            clipped_source = folder / "clipped__loop2x1__xs_NEW.png"
            clipped_sheet = Image.new("RGB", (120, 60), (255, 0, 255))
            ImageDraw.Draw(clipped_sheet).rectangle((20, 6, 100, 54), fill=(90, 120, 70))
            clipped_sheet.save(clipped_source)

            _, clipped_records, clipped_failures = process_file(clipped_source, folder, folder / "qa")
            self.assertTrue(clipped_failures)
            self.assertIn("Zellkante", clipped_records[0]["reason"])

    def test_slice_sheet_centers_gutter_when_uniform_cut_grazes_cell_edge(self):
        from process_game_assets import slice_sheet
        # 3-row sheet (height 300 -> nominal y cuts at 100 and 200) where
        # row 0 ends at y=99 and row 2 starts at y=201, with wide magenta
        # gutters [100..124] and [176..200]. Single-pixel uniform check at
        # y=100 and y=200 would graze the cells and trigger false Zellkante FAILs.
        sheet = Image.new("RGB", (120, 300), (255, 0, 255))
        draw = ImageDraw.Draw(sheet)
        draw.rectangle((10, 30, 110, 99), fill=(40, 120, 60))
        draw.rectangle((10, 125, 110, 175), fill=(40, 120, 60))
        draw.rectangle((10, 201, 110, 270), fill=(40, 120, 60))
        warnings = []
        cells = slice_sheet(sheet, 1, 3, background="magenta_#FF00FF", warning_sink=warnings)
        self.assertEqual(len(cells), 3)
        self.assertTrue(warnings)
        # Centered cuts should leave clean magenta rows at the bottom of cell 0
        # and top of cell 2 (well clear of y=99 and y=201).
        self.assertGreater(cells[0].height, 105)
        self.assertEqual(cells[0].getpixel((60, cells[0].height - 1)), (255, 0, 255))
        self.assertEqual(cells[2].getpixel((60, 0)), (255, 0, 255))


if __name__ == "__main__":
    unittest.main()
