#!/usr/bin/env python3
"""CHAR-15C CPU preprocessing: BiRefNet (MIT) background removal + TRELLIS.2 1024x1024 framing.

Runs exclusively on CPU (GitHub Actions runner) so zero Kaggle GPU quota is spent on
background removal or image preparation.

License compliance:
- Explicitly uses ``birefnet-general`` (ZhengPeng7/BiRefNet, MIT license) via ``rembg``.
- Never uses ``bria-rmbg`` (CC BY-NC 4.0).
"""

from __future__ import annotations

import argparse
import hashlib
import json
import sys
import time
from pathlib import Path

import numpy as np
from PIL import Image


def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def keep_significant_components(alpha: np.ndarray, threshold: int, min_fraction: float = 0.01) -> np.ndarray:
    """Drop tiny stray alpha speckles (< min_fraction of largest component) if scipy is available."""
    mask = alpha > threshold
    if not mask.any():
        return alpha
    try:
        from scipy import ndimage

        labeled, num = ndimage.label(mask)
        if num <= 1:
            return alpha
        counts = np.bincount(labeled.ravel())
        counts[0] = 0
        largest = int(counts.max())
        keep = counts >= max(16, int(largest * min_fraction))
        clean_mask = keep[labeled]
        out = alpha.copy()
        out[~clean_mask] = 0
        return out
    except ImportError:
        return alpha


def make_checkerboard(size: int, tile: int = 32) -> Image.Image:
    ys, xs = np.indices((size, size))
    board = (((xs // tile) + (ys // tile)) % 2 == 0)
    gray = np.where(board, 210, 165).astype(np.uint8)
    rgb = np.stack([gray, gray, gray], axis=-1)
    return Image.fromarray(rgb, mode="RGB")


def preprocess(
    input_path: Path,
    out_dir: Path,
    size: int = 1024,
    pad_factor: float = 1.06,
    alpha_threshold: int = 12,
) -> dict:
    t0 = time.monotonic()
    if not input_path.is_file():
        raise FileNotFoundError(f"Input image not found: {input_path}")

    out_dir.mkdir(parents=True, exist_ok=True)
    src_img = Image.open(input_path).convert("RGB")
    src_w, src_h = src_img.size

    # Explicitly pin MIT-licensed ZhengPeng7/BiRefNet (never bria-rmbg).
    from rembg import new_session, remove

    session = new_session("birefnet-general", providers=["CPUExecutionProvider"])
    cutout_rgba = remove(src_img, session=session).convert("RGBA")

    arr = np.array(cutout_rgba, dtype=np.uint8)
    arr[:, :, 3] = keep_significant_components(arr[:, :, 3], threshold=alpha_threshold)
    alpha = arr[:, :, 3]

    ys, xs = np.where(alpha > alpha_threshold)
    if ys.size == 0 or xs.size == 0:
        raise RuntimeError("BiRefNet produced an empty foreground mask.")

    x0, x1 = int(xs.min()), int(xs.max()) + 1
    y0, y1 = int(ys.min()), int(ys.max()) + 1
    fg_w, fg_h = x1 - x0, y1 - y0
    fg_ratio = float((alpha > alpha_threshold).mean())

    cropped = Image.fromarray(arr[y0:y1, x0:x1], mode="RGBA")

    # Scale tightly into square canvas with pad_factor breathing room (head/hands/feet intact).
    target_span = max(64, int(round(size / pad_factor)))
    scale = target_span / float(max(fg_w, fg_h))
    new_w = max(1, int(round(fg_w * scale)))
    new_h = max(1, int(round(fg_h * scale)))
    resized = cropped.resize((new_w, new_h), Image.Resampling.LANCZOS)

    canvas_rgba = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    paste_x = (size - new_w) // 2
    paste_y = (size - new_h) // 2
    canvas_rgba.paste(resized, (paste_x, paste_y), resized)

    # Composite onto solid black (#000000) for TRELLIS.2 DINOv3 conditioning.
    canvas_black = Image.new("RGB", (size, size), (0, 0, 0))
    canvas_black.paste(canvas_rgba, (0, 0), canvas_rgba)

    rgba_path = out_dir / "apose_cutout_rgba.png"
    black_path = out_dir / "apose_trellis2_1024.png"
    preview_path = out_dir / "cutout_preview.png"

    canvas_rgba.save(rgba_path, format="PNG", optimize=True)
    canvas_black.save(black_path, format="PNG", optimize=True)

    # Build 3-panel visual QA preview (Original | Checkerboard RGBA | Black-BG TRELLIS.2 input).
    panel_size = 512
    orig_thumb = Image.new("RGB", (panel_size, panel_size), (32, 32, 32))
    orig_copy = src_img.copy()
    orig_copy.thumbnail((panel_size, panel_size), Image.Resampling.LANCZOS)
    orig_thumb.paste(orig_copy, ((panel_size - orig_copy.width) // 2, (panel_size - orig_copy.height) // 2))

    checker = make_checkerboard(panel_size)
    rgba_small = canvas_rgba.resize((panel_size, panel_size), Image.Resampling.LANCZOS)
    checker.paste(rgba_small, (0, 0), rgba_small)

    black_small = canvas_black.resize((panel_size, panel_size), Image.Resampling.LANCZOS)

    preview = Image.new("RGB", (panel_size * 3, panel_size), (20, 20, 20))
    preview.paste(orig_thumb, (0, 0))
    preview.paste(checker, (panel_size, 0))
    preview.paste(black_small, (panel_size * 2, 0))
    preview.save(preview_path, format="PNG", optimize=True)

    elapsed = round(time.monotonic() - t0, 2)
    report = {
        "task": "CHAR-15C-preprocess",
        "model": "birefnet-general (ZhengPeng7/BiRefNet, MIT)",
        "source_path": str(input_path),
        "source_sha256": sha256_file(input_path),
        "source_size": [src_w, src_h],
        "foreground_bbox": [x0, y0, x1, y1],
        "foreground_size": [fg_w, fg_h],
        "foreground_coverage_ratio": round(fg_ratio, 4),
        "output_size": [size, size],
        "pad_factor": pad_factor,
        "elapsed_seconds": elapsed,
        "outputs": {
            "trellis2_input": black_path.name,
            "trellis2_input_sha256": sha256_file(black_path),
            "trellis2_input_bytes": black_path.stat().st_size,
            "cutout_rgba": rgba_path.name,
            "cutout_rgba_bytes": rgba_path.stat().st_size,
            "preview": preview_path.name,
        },
    }
    report_path = out_dir / "preprocess_report.json"
    report_path.write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")
    return report


def main() -> int:
    parser = argparse.ArgumentParser(description="CPU BiRefNet (MIT) cutout & 1024x1024 framing for TRELLIS.2")
    parser.add_argument("--input", type=Path, required=True, help="Source A-pose image path")
    parser.add_argument("--out-dir", type=Path, required=True, help="Output directory")
    parser.add_argument("--size", type=int, default=1024, help="Square output resolution (default: 1024)")
    parser.add_argument("--pad-factor", type=float, default=1.06, help="Padding factor around subject (default: 1.06)")
    parser.add_argument("--alpha-threshold", type=int, default=12, help="Foreground alpha threshold (default: 12)")
    args = parser.parse_args()

    report = preprocess(
        input_path=args.input,
        out_dir=args.out_dir,
        size=args.size,
        pad_factor=args.pad_factor,
        alpha_threshold=args.alpha_threshold,
    )
    print(json.dumps(report, indent=2))
    return 0


if __name__ == "__main__":
    sys.exit(main())
