#!/usr/bin/env python3
"""Resolve parameters for CHAR · Kaggle GPU Pipeline from either workflow_dispatch or dispatch_queue.json."""

from __future__ import annotations

import argparse
import json
import os
import re
import sys
from pathlib import Path
from typing import Any

VALID_MODES = (
    "full_character",
    "cleanup_and_face",
    "preprocess_and_stage",
    "trellis2_infer",
    "trellis2_collect",
    "smoke_test",
    "collect_only",
)

# Character pipeline rule (CHARACTER_PIPELINE_REVIEW F4): no shared 1.90 m height.
# Explicit queue targetHeight wins; otherwise use the per-character default.
DEFAULT_TARGET_HEIGHT = {
    "c01": "1.80",
    "c02": "1.80",
    "c03": "1.80",
    "c04": "1.80",
    "c05": "1.68",
    "c06": "1.68",
    "c07": "1.68",
    "c08": "1.68",
    "c09": "1.68",
    "c10": "0.28",
}
INPUT_IMAGE_REQUIRED_MODES = (
    "full_character",
    "cleanup_and_face",
    "preprocess_and_stage",
    "trellis2_infer",
)


def default_target_height(char_id_raw: str) -> str:
    short = _short_char_slug(clean_slug(char_id_raw, "c01"))
    return DEFAULT_TARGET_HEIGHT.get(short, "1.80")


def _validate_target_height(value: str) -> str:
    text = (value or "").strip()
    try:
        number = float(text)
    except ValueError as exc:
        raise ValueError(f"::error::Invalid targetHeight '{value}'. Expected meters as a number.") from exc
    if not (0.05 <= number <= 3.0):
        raise ValueError(f"::error::Invalid targetHeight '{value}'. Expected 0.05..3.0 meters.")
    return f"{number:.3f}".rstrip("0").rstrip(".")


def _validate_yaw_deg(value: str) -> str:
    text = (value or "").strip() or "0"
    try:
        number = float(text)
    except ValueError as exc:
        raise ValueError(f"::error::Invalid yawDeg '{value}'. Expected degrees as a number.") from exc
    if not (-360.0 <= number <= 360.0):
        raise ValueError(f"::error::Invalid yawDeg '{value}'. Expected -360..360 degrees.")
    return f"{number:.3f}".rstrip("0").rstrip(".") or "0"


def clean_slug(val: str, fallback: str = "") -> str:
    slug = re.sub(r"[^a-z0-9-]+", "-", (val or "").strip().lower()).strip("-")
    slug = re.sub(r"-{2,}", "-", slug)
    return slug or fallback


def _short_char_slug(char_id: str) -> str:
    slug = clean_slug(char_id, "c01")
    m = re.match(r"^(c\d+)", slug)
    return m.group(1) if m else slug[:24].strip("-") or "c01"


def resolve_dispatch(
    *,
    event_name: str,
    env: dict[str, str],
    queue_path: Path,
    repo_root: Path,
) -> dict[str, str]:
    ev = (event_name or "workflow_dispatch").strip().lower()
    if ev == "push":
        if not queue_path.is_file():
            return {"should_run": "false", "reason": "queue_missing"}
        data: dict[str, Any] = json.loads(queue_path.read_text(encoding="utf-8"))
        req = data.get("activeRequest")
        if not isinstance(req, dict) or req.get("enabled") is not True:
            return {"should_run": "false", "reason": "disabled"}

        request_id = str(req.get("requestId") or "").strip()
        task_id = str(req.get("taskId") or "").strip()
        char_id_raw = str(req.get("characterId") or "").strip()
        mode = str(req.get("mode") or "").strip()
        input_image = str(req.get("inputImage") or "").strip()
        target_height_raw = str(req.get("targetHeight") or "").strip()
        yaw_deg_raw = str(req.get("yawDeg") or "").strip()
        source_run_id = str(req.get("sourceRunId") or "").strip()
        face_crop = str(req.get("faceCrop") or "auto").strip()
        face_image = str(req.get("faceImage") or "").strip()
        dataset_slug_raw = str(req.get("datasetSlug") or "").strip()
        kernel_slug_raw = str(req.get("kernelSlug") or "").strip()
        kaggle_username = str(req.get("kaggleUsername") or "").strip()
        timeout_seconds = str(req.get("timeoutSeconds") or "1800").strip()
        tex_size = str(req.get("texSize") or "2048").strip()
        target_tris = str(req.get("targetTris") or "15000").strip()
        body_type_raw = str(req.get("bodyType") or req.get("body_type") or "").strip()
    else:
        request_id = "manual-dispatch"
        task_id = env.get("INPUT_TASK_ID", "").strip()
        char_id_raw = env.get("INPUT_CHARACTER_ID", "").strip()
        mode = env.get("INPUT_MODE", "full_character").strip()
        input_image = env.get("INPUT_INPUT_IMAGE", "").strip()
        target_height_raw = env.get("INPUT_TARGET_HEIGHT", "").strip()
        yaw_deg_raw = env.get("INPUT_YAW_DEG", "").strip()
        source_run_id = env.get("INPUT_SOURCE_RUN_ID", "").strip()
        face_crop = env.get("INPUT_FACE_CROP", "auto").strip() or "auto"
        face_image = env.get("INPUT_FACE_IMAGE", "").strip()
        dataset_slug_raw = env.get("INPUT_DATASET_SLUG", "").strip()
        kernel_slug_raw = env.get("INPUT_KERNEL_SLUG", "").strip()
        kaggle_username = env.get("INPUT_KAGGLE_USERNAME", "").strip()
        timeout_seconds = env.get("INPUT_TIMEOUT_SECONDS", "1800").strip() or "1800"
        tex_size = env.get("INPUT_TEX_SIZE", "2048").strip() or "2048"
        target_tris = env.get("INPUT_TARGET_TRIS", "15000").strip() or "15000"
        body_type_raw = env.get("INPUT_BODY_TYPE", "").strip()

    if mode not in VALID_MODES:
        raise ValueError(f"::error::Invalid mode '{mode}'. Valid: {', '.join(VALID_MODES)}")

    # D3D-QUAD-01: bodyType separates humanoids and quadrupeds.
    body_type = (body_type_raw or "humanoid").lower()
    if body_type not in ("humanoid", "quadruped"):
        raise ValueError(
            f"::error::Invalid bodyType '{body_type_raw}'. Valid: humanoid, quadruped"
        )

    # Quadruped safety guard: never send a quadruped through the 22-bone humanoid pipeline.
    guard_haystack = f"{char_id_raw} {input_image}".lower()
    if body_type == "quadruped" or "c10_katze" in guard_haystack:
        label = char_id_raw or "quadruped"
        raise ValueError(
            f"::error::Refusing to run humanoid 3D pipeline on quadruped asset '{label}'. "
            "bodyType='quadruped' requires a dedicated quadruped rig (c10_katze_orange is a quadruped)."
        )

    if mode == "cleanup_and_face":
        if not source_run_id or not source_run_id.isdigit():
            raise ValueError(
                f"::error::mode=cleanup_and_face requires a numeric source_run_id (got '{source_run_id}')."
            )

    if mode in INPUT_IMAGE_REQUIRED_MODES:
        if not input_image:
            raise ValueError(
                "::error::input_image is required for mode "
                f"'{mode}'. Set inputImage in dispatch_queue.json or pass the workflow input."
            )
        img_path = repo_root / input_image
        if not img_path.is_file():
            raise ValueError(
                f"::error::Input image '{input_image}' not found under repository root '{repo_root}'."
            )

    # Optional frontal portrait (D3D-FACE-02 / 2a): if set, it must be a repo image file.
    if face_image:
        ext = Path(face_image).suffix.lower()
        if ext not in (".png", ".jpg", ".jpeg", ".webp"):
            raise ValueError(
                f"::error::faceImage '{face_image}' must be a PNG, JPG or WebP file."
            )
        if not (repo_root / face_image).is_file():
            raise ValueError(
                f"::error::faceImage '{face_image}' not found under repository root '{repo_root}'."
            )

    char_id = clean_slug(char_id_raw, "c01_spieler_hoodie").replace("-", "_")
    short_slug = _short_char_slug(char_id)
    target_height = _validate_target_height(target_height_raw or default_target_height(char_id_raw))
    yaw_deg = _validate_yaw_deg(yaw_deg_raw)
    is_legacy_c01 = not char_id_raw or short_slug == "c01"

    default_ds = "gca-char-15c-input" if is_legacy_c01 else f"gca-char-{short_slug}-input"
    default_ks = (
        "gca-char-15c-trellis2"
        if mode in ("full_character", "trellis2_infer", "trellis2_collect", "cleanup_and_face") and is_legacy_c01
        else ("gca-char-15b-gpu-check" if mode in ("smoke_test", "collect_only") else f"gca-char-{short_slug}-trellis2")
    )

    dataset_slug = clean_slug(dataset_slug_raw, default_ds)
    kernel_slug = clean_slug(kernel_slug_raw, default_ks)

    if mode in ("smoke_test", "collect_only"):
        raw_artifact_name = "char-15b-kaggle-gpu-check"
    elif is_legacy_c01:
        raw_artifact_name = "char-15c-trellis2-output"
    else:
        raw_artifact_name = f"char-{short_slug}-trellis2-output"

    clean_artifact_name = f"char-clean-{char_id}"

    return {
        "should_run": "true",
        "request_id": request_id,
        "task_id": task_id,
        "mode": mode,
        "character_id": char_id,
        "body_type": body_type,
        "input_image": input_image,
        "source_run_id": source_run_id,
        "face_crop": face_crop,
        "face_image": face_image,
        "dataset_slug": dataset_slug,
        "kernel_slug": kernel_slug,
        "kaggle_username": kaggle_username,
        "timeout_seconds": timeout_seconds,
        "tex_size": tex_size,
        "target_tris": target_tris,
        "target_height": target_height,
        "yaw_deg": yaw_deg,
        "raw_artifact_name": raw_artifact_name,
        "clean_artifact_name": clean_artifact_name,
    }


def main() -> int:
    parser = argparse.ArgumentParser(description="Resolve char-kaggle.yml dispatch parameters.")
    parser.add_argument("--repo-root", default=".", help="Path to repository root.")
    parser.add_argument(
        "--queue",
        default="tools/character_factory/kaggle/dispatch_queue.json",
        help="Path to dispatch_queue.json relative to repo-root.",
    )
    parser.add_argument("--event", default=os.environ.get("EVENT_NAME", "workflow_dispatch"))
    parser.add_argument("--print-json", action="store_true", help="Print resolved JSON to stdout.")
    args = parser.parse_args()

    repo_root = Path(args.repo_root).resolve()
    queue_path = Path(args.queue)
    if not queue_path.is_absolute():
        queue_path = repo_root / queue_path

    try:
        out = resolve_dispatch(
            event_name=args.event,
            env=dict(os.environ),
            queue_path=queue_path,
            repo_root=repo_root,
        )
    except ValueError as exc:
        print(str(exc), file=sys.stderr)
        return 1

    gh_output = os.environ.get("GITHUB_OUTPUT")
    if gh_output:
        with Path(gh_output).open("a", encoding="utf-8") as f:
            for k, v in out.items():
                f.write(f"{k}={v}\n")

    if args.print_json or not gh_output:
        print(json.dumps(out, indent=2))
    return 0


if __name__ == "__main__":
    sys.exit(main())
