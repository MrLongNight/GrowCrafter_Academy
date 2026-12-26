"""S01 manifest gates and magenta-sheet framing helpers."""
from __future__ import annotations

from pathlib import PurePosixPath
from typing import Any

import numpy as np
from PIL import Image

_STALE_L3 = {
    "door_states_01",
    "door_states_02",
    "terminal_display_bezel_02_trans_ok.webp",
}


def validate_manifest_counts(data: dict[str, Any], entries: list[dict[str, Any]]) -> None:
    declared = data.get("total_assets", data.get("images_count"))
    if declared is None:
        return
    if not isinstance(declared, int) or isinstance(declared, bool):
        raise ValueError("total_assets must be an integer when declared")
    if declared != len(entries):
        raise ValueError(
            f"total_assets={declared} does not match len(assets)={len(entries)}"
        )


def validate_l3_references(data: dict[str, Any], entries: list[dict[str, Any]]) -> None:
    stale = set(_STALE_L3)
    superseded = data.get("superseded_sources", [])
    if not isinstance(superseded, list):
        raise ValueError("superseded_sources must be an array")
    for item in superseded:
        values = [item] if isinstance(item, str) else (
            [item.get(key) for key in
             ("source_filename", "filename", "file", "repo_target_path")]
            if isinstance(item, dict) else []
        )
        for value in values:
            if isinstance(value, str) and value.strip():
                stale.add(PurePosixPath(value.replace("\\", "/")).name.casefold())
    stale_stems = {PurePosixPath(name).stem.casefold() for name in stale}
    for item in entries:
        values = [item.get(key) for key in (
            "id", "source_filename", "filename", "repo_target_path",
            "repo_path", "target_path",
        )]
        names = {
            PurePosixPath(value.replace("\\", "/")).name.casefold()
            for value in values if isinstance(value, str) and value.strip()
        }
        stems = {PurePosixPath(name).stem.casefold() for name in names}
        if names & stale or stems & stale_stems:
            matched = names & stale or stems & stale_stems
            raise ValueError(
                "Manifest retains a stale/superseded L3 reference: "
                + ", ".join(sorted(matched))
            )


def trim_white_frame_from_magenta_sheet(image: Image.Image) -> tuple[Image.Image, bool]:
    rgba = image.convert("RGBA")
    pixels = np.asarray(rgba, dtype=np.uint8)
    if min(rgba.size) < 8:
        return rgba, False
    rgb = pixels[:, :, :3]
    alpha = pixels[:, :, 3] > 8
    magenta = (
        (rgb[:, :, 0] > 150) & (rgb[:, :, 2] > 110)
        & (rgb[:, :, 1] < np.minimum(rgb[:, :, 0], rgb[:, :, 2]) * 0.62)
        & alpha
    )
    if float(magenta.mean()) < 0.05:
        return rgba, False
    white = (rgb.min(axis=2) >= 244) & alpha
    top, bottom, left, right = 0, rgba.height, 0, rgba.width
    # Real S01 exports can carry a 4 px frame around a 44 px sheet.
    # Allow up to 10% while still requiring near-solid white edge rows.
    limit = max(1, round(min(rgba.size) * 0.10))
    removed = 0
    for _ in range(limit):
        if top >= bottom - 8 or white[top, left:right].mean() < 0.98:
            break
        top += 1
        removed += 1
    for _ in range(limit):
        if bottom <= top + 8 or white[bottom - 1, left:right].mean() < 0.98:
            break
        bottom -= 1
        removed += 1
    for _ in range(limit):
        if left >= right - 8 or white[top:bottom, left].mean() < 0.98:
            break
        left += 1
        removed += 1
    for _ in range(limit):
        if right <= left + 8 or white[top:bottom, right - 1].mean() < 0.98:
            break
        right -= 1
        removed += 1
    if not removed:
        return rgba, False
    return rgba.crop((left, top, right, bottom)), True
