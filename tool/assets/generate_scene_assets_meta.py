#!/usr/bin/env python3
"""Generate per-scene runtime metadata from approved manifest entries and WebP files."""
from __future__ import annotations

import json
import re
import struct
from collections import defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
MANIFEST = ROOT / "game_assets/runtime/manifest.json"
SCENE_ROOT = ROOT / "game_assets/runtime/scenes"


def webp_dimensions(path: Path) -> tuple[int, int]:
    """Read WebP dimensions from RIFF chunks without third-party dependencies."""
    data = path.read_bytes()
    if len(data) < 30 or data[:4] != b"RIFF" or data[8:12] != b"WEBP":
        raise ValueError(f"Not a valid WebP file: {path}")
    offset = 12
    while offset + 8 <= len(data):
        chunk = data[offset : offset + 4]
        size = struct.unpack_from("<I", data, offset + 4)[0]
        payload = offset + 8
        if chunk == b"VP8X" and size >= 10:
            return (
                1 + int.from_bytes(data[payload + 4 : payload + 7], "little"),
                1 + int.from_bytes(data[payload + 7 : payload + 10], "little"),
            )
        if chunk == b"VP8 " and size >= 10:
            width = struct.unpack_from("<H", data, payload + 6)[0] & 0x3FFF
            height = struct.unpack_from("<H", data, payload + 8)[0] & 0x3FFF
            return width, height
        if chunk == b"VP8L" and size >= 5 and data[payload] == 0x2F:
            b1, b2, b3, b4 = data[payload + 1 : payload + 5]
            width = 1 + (((b2 & 0x3F) << 8) | b1)
            height = 1 + (((b4 & 0x0F) << 10) | (b3 << 2) | ((b2 & 0xC0) >> 6))
            return width, height
        offset = payload + size + (size & 1)
    raise ValueError(f"WebP dimensions not found: {path}")


def sequence_shape(asset: dict) -> dict:
    name = Path(asset["file"]).stem
    group_frame = re.search(r"_g(\d+)_f(\d+)$", name)
    flat_frame = re.search(r"_f(\d+)$", name)
    numbered_cell = re.search(r"_(\d+)_trans$", name)
    sequence = asset.get("sequence") or {}
    return {
        "sequenceId": sequence.get("id"),
        "row": sequence.get("row"),
        "group": sequence.get("group") or (
            int(group_frame.group(1)) if group_frame else None
        ),
        "frame": int(group_frame.group(2)) if group_frame else (
            int(flat_frame.group(1)) if flat_frame else None
        ),
        "cellIndex": int(numbered_cell.group(1)) if numbered_cell else None,
        "fps": asset.get("fps"),
        "playback": asset.get("playback"),
        "frames": asset.get("frames", 1),
        "framesPerSequence": asset.get("framesPerSequence"),
        "sequenceDefinition": sequence or None,
        "integrationResolved": asset.get("integrationResolved"),
    }


def main() -> None:
    manifest = json.loads(MANIFEST.read_text(encoding="utf-8"))
    by_scene: dict[str, list[dict]] = defaultdict(list)
    for asset in manifest.get("assets", []):
        match = re.match(r"game_assets/runtime/scenes/([^/]+)/", asset.get("file", ""))
        if match and asset.get("role") == "scene" and asset.get("file", "").endswith(".webp"):
            by_scene[match.group(1)].append(asset)

    for scene_id, assets in sorted(by_scene.items()):
        records = []
        for asset in sorted(assets, key=lambda item: item["file"]):
            path = ROOT / asset["file"]
            width, height = webp_dimensions(path)
            records.append({
                "id": asset.get("id"),
                "file": str(Path(asset["file"]).relative_to(SCENE_ROOT / scene_id)),
                "layer": asset.get("layer") or Path(asset["file"]).parent.name,
                "width": width,
                "height": height,
                "anchor": asset.get("anchor"),
                "anchorSource": asset.get("anchorSource"),
                "anchorApplied": asset.get("anchorApplied"),
                "blendMode": asset.get("blendMode"),
                **sequence_shape(asset),
            })
        payload = {
            "schemaVersion": 1,
            "sceneId": scene_id,
            "canvas": {"width": 1920, "height": 1080},
            "sourceManifest": "game_assets/runtime/manifest.json",
            "assets": records,
        }
        target = SCENE_ROOT / scene_id / "assets_meta.json"
        target.write_text(json.dumps(payload, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"{scene_id}: {len(records)} runtime WebPs -> {target.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
