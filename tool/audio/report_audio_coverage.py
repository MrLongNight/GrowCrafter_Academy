#!/usr/bin/env python3
"""Read-only comparison of the audio needs matrix, scene router and runtime files."""

from __future__ import annotations

import argparse
import json
import re
from pathlib import Path

TICK = chr(96)
CUE_ROW = re.compile(
    r"^\| " + TICK + r"(?P<id>[^" + TICK + r"]+)" + TICK
    + r" \| (?P<type>sfx|loop|ambience|ui|music|voice|media) "
    + r"\|.*?\| (?P<priority>P[0-2]-(?:MVP|Polish|Nice)) \| (?P<inventory>[^|]+) \|",
    re.MULTILINE,
)
ROUTE = re.compile(r"['\"](?P<scene>[^'\"]+)['\"]\s*:\s*\{(?P<body>[^{}]*)\}", re.DOTALL)
ACTION = re.compile(r"SceneAudioAction\.(?P<action>\w+)\s*:\s*['\"](?P<cue>[^'\"]+)['\"]")


def read_matrix(path: Path) -> list[dict[str, str]]:
    text = path.read_text(encoding="utf-8")
    cues = [m.groupdict() for m in CUE_ROW.finditer(text)]
    if not cues:
        raise ValueError(f"{path}: no cue rows found")
    ids = [cue["id"] for cue in cues]
    if len(ids) != len(set(ids)):
        raise ValueError(f"{path}: duplicate cue IDs")
    return cues


def read_routes(path: Path) -> list[dict[str, str]]:
    text = path.read_text(encoding="utf-8")
    routes = []
    for scene in ROUTE.finditer(text):
        routes.extend(
            {"scene": scene.group("scene"), **action.groupdict()}
            for action in ACTION.finditer(scene.group("body"))
        )
    return routes


def build_report(matrix: Path, router: Path, runtime_dir: Path) -> dict[str, object]:
    cues = read_matrix(matrix)
    routes = read_routes(router)
    runtime_files = sorted(
        p for p in runtime_dir.rglob("*")
        if p.is_file() and p.suffix.lower() == ".ogg"
    )
    runtime_stems = {p.stem for p in runtime_files}
    cue_ids = {cue["id"] for cue in cues}
    routed_ids = {route["cue"] for route in routes}
    p0_ids = {cue["id"] for cue in cues if cue["priority"] == "P0-MVP"}
    available = {cue_id for cue_id in cue_ids if cue_id.replace(".", "_") in runtime_stems}
    return {
        "matrixCueCount": len(cues),
        "routerRouteCount": len(routes),
        "runtimeOggCount": len(runtime_files),
        "missingP0Cues": sorted(p0_ids - available),
        "unroutedP0Cues": sorted(p0_ids - routed_ids),
        "routesToUnknownCues": sorted(routed_ids - cue_ids),
        "runtimeFiles": [p.relative_to(runtime_dir).as_posix() for p in runtime_files],
    }


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--matrix", type=Path, default=Path("docs/assets/AUDIO_NEEDS_MATRIX.md"))
    parser.add_argument("--router", type=Path, default=Path("lib/core/audio/scene_audio_router.dart"))
    parser.add_argument("--runtime-dir", type=Path, default=Path("game_assets/runtime/audio"))
    parser.add_argument("--json", action="store_true", help="print machine-readable JSON")
    args = parser.parse_args()
    try:
        report = build_report(args.matrix, args.router, args.runtime_dir)
    except (OSError, ValueError) as error:
        parser.error(str(error))
    if args.json:
        print(json.dumps(report, ensure_ascii=False, indent=2))
    else:
        print(f"Matrix cues: {report['matrixCueCount']}")
        print(f"Router routes: {report['routerRouteCount']}")
        print(f"Runtime OGGs: {report['runtimeOggCount']}")
        print("Missing P0 cues: " + (", ".join(report["missingP0Cues"]) or "none"))
        print("Unrouted P0 cues: " + (", ".join(report["unroutedP0Cues"]) or "none"))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
