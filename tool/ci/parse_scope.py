#!/usr/bin/env python3
"""Schicht 0 scope detector and Commit-Tag parser for DEV Build Pipeline.

Determines which default CI layers must run based on changed paths, and
parses optional agent Commit-Message tags or manual workflow_dispatch inputs
for on-demand Special runs (screenshots, golden updates, Android E2E).
"""

from __future__ import annotations

import os
import re
import sys
from dataclasses import dataclass
from typing import Iterable

KNOWN_SCREENS = (
    "city_map",
    "s01_growshop",
    "s02_seedshop",
    "s03_wohnzimmer",
    "s04_grow_room",
    "s04_grow_room_open",
    "s05_stadtstrasse_01",
    "s06_stadtstrasse_02",
    "s08_stadtpark",
    "s10_entsorgung",
    "academy",
    "character_designer",
    "settings",
)

KNOWN_SCENARIOS = (
    "default_smoke",
    "01_city_map",
    "02_s01_growshop",
    "03_s02_seedshop",
    "04_s03_wohnzimmer",
    "05_s04_grow_room",
    "06_academy",
)

KNOWN_VIEWPORTS = ("reference_16_9", "phone_20_9", "all")
KNOWN_BACKENDS = ("auto", "gh_emulator", "ftl_virtual", "ftl_physical")

_TAG_PATTERN = re.compile(
    r"\[ci:(screenshots|goldens|viewport|android|backend)=([^\]]+)\]",
    re.IGNORECASE,
)


@dataclass(frozen=True)
class ScopeDecision:
    """Resolved CI layer flags and Special-Schiene parameters."""

    run_qa: bool
    run_asset_tests: bool
    run_world_scenes: bool
    run_ui_journey: bool
    run_golden_diff: bool
    run_android_build: bool
    special_screenshots: bool
    special_screens: str
    special_viewport: str
    special_screenshot_mode: str
    special_android: bool
    special_scenarios: str
    special_android_backend: str

    def to_output_dict(self) -> dict[str, str]:
        """Formats outputs as lowercase GitHub Actions strings."""
        return {
            "run_qa": _b(self.run_qa),
            "run_asset_tests": _b(self.run_asset_tests),
            "run_world_scenes": _b(self.run_world_scenes),
            "run_ui_journey": _b(self.run_ui_journey),
            "run_golden_diff": _b(self.run_golden_diff),
            "run_android_build": _b(self.run_android_build),
            "special_screenshots": _b(self.special_screenshots),
            "special_screens": self.special_screens,
            "special_viewport": self.special_viewport,
            "special_screenshot_mode": self.special_screenshot_mode,
            "special_android": _b(self.special_android),
            "special_scenarios": self.special_scenarios,
            "special_android_backend": self.special_android_backend,
        }


def _b(value: bool) -> str:
    return "true" if value else "false"


def _parse_bool(raw: str | None, default: bool = False) -> bool:
    if raw is None or not raw.strip():
        return default
    return raw.strip().lower() in {"1", "true", "yes", "on"}


def _matches_any(paths: Iterable[str], prefixes: tuple[str, ...]) -> bool:
    for path in paths:
        normalized = path.strip().lstrip("./")
        if not normalized:
            continue
        for prefix in prefixes:
            if prefix.endswith("/"):
                if normalized.startswith(prefix):
                    return True
            elif normalized == prefix:
                return True
    return False


def _validate_csv(
    raw: str,
    allowed: tuple[str, ...],
    *,
    allow_all: bool,
    field_name: str,
    warn_unknown: bool = False,
) -> str:
    tokens = [item.strip().lower() for item in raw.split(",") if item.strip()]
    if not tokens:
        valid = ", ".join(("all", *allowed) if allow_all else allowed)
        raise ValueError(
            f"Missing required {field_name}. Allowed values: {valid}"
        )
    allowed_set = set(allowed)
    if allow_all:
        allowed_set.add("all")
    invalid = [token for token in tokens if token not in allowed_set]
    if invalid:
        if not warn_unknown:
            valid = ", ".join(("all", *allowed) if allow_all else allowed)
            raise ValueError(
                f"Unknown {field_name}: {', '.join(invalid)}. "
                f"Allowed values: {valid}"
            )
        print(f"::warning::Unknown {field_name}: {', '.join(invalid)}; ignored.", file=sys.stderr)
        tokens = [token for token in tokens if token in allowed_set]
        if not tokens:
            return ""
    if "all" in tokens:
        return "all"
    # Preserve order while deduplicating.
    deduped = list(dict.fromkeys(tokens))
    return ",".join(deduped)


def parse_commit_tags(commit_message: str) -> dict[str, str]:
    """Extracts `[ci:<key>=<value>]` directives from a commit message."""
    tags: dict[str, str] = {}
    for match in _TAG_PATTERN.finditer(commit_message or ""):
        key = match.group(1).strip().lower()
        value = match.group(2).strip()
        if value:
            if key in {"screenshots", "goldens", "android"} and key in tags:
                values = [part.strip() for part in (tags[key] + "," + value).split(",") if part.strip()]
                tags[key] = ",".join(dict.fromkeys(values))
            else:
                tags[key] = value
    return tags


def evaluate_scope(
    *,
    event_name: str,
    changed_files: list[str],
    commit_message: str,
    run_default_pipeline: bool = True,
    input_enable_screenshots: bool = False,
    input_screens: str = "",
    input_viewport: str = "reference_16_9",
    input_update_goldens: bool = False,
    input_enable_android_e2e: bool = False,
    input_scenarios: str = "",
    input_android_backend: str = "auto",
) -> ScopeDecision:
    """Computes layer enablement and validates Special-Schiene requests."""
    event = event_name.strip().lower()
    tags = parse_commit_tags(commit_message)

    # 1. Default pipeline layers (Schicht 1-3)
    if event == "workflow_dispatch":
        run_qa = run_default_pipeline
        run_asset_tests = run_default_pipeline
        run_world_scenes = run_default_pipeline
        run_ui_journey = run_default_pipeline
        run_golden_diff = run_default_pipeline
        run_android_build = run_default_pipeline
    elif event == "schedule":
        # Nightly schedule runs only the Android smoke test unless overridden.
        run_qa = False
        run_asset_tests = False
        run_world_scenes = False
        run_ui_journey = False
        run_golden_diff = False
        run_android_build = False
    else:
        # Push on main: QA & APK always run; specialized layers run only on
        # matching path changes (or when the pipeline workflow itself changed).
        pipeline_changed = _matches_any(
            changed_files,
            (".github/workflows/dev-build-pipeline.yml", "tool/ci/"),
        )
        run_qa = True
        run_asset_tests = pipeline_changed or _matches_any(
            changed_files,
            (
                "tool/assets/",
                "game_assets/",
                ".github/workflows/dev-test-asset-tools.yml",
            ),
        )
        run_world_scenes = pipeline_changed or _matches_any(
            changed_files,
            (
                "lib/game/",
                "lib/ui/game/",
                "game_assets/scenes/",
                "game_assets/runtime/scenes/",
                "game_assets/runtime/manifest.json",
                "test/game/",
                ".github/workflows/dev-test-world-scenes.yml",
            ),
        )
        run_ui_journey = pipeline_changed or _matches_any(
            changed_files,
            (
                "lib/ui/",
                "lib/app/",
                "lib/game/",
                "lib/l10n/",
                "game_assets/runtime/data/",
                "test_journeys/",
                "pubspec.yaml",
                "pubspec.lock",
                ".github/workflows/dev-test-app-journeys.yml",
            ),
        )
        run_golden_diff = pipeline_changed or _matches_any(
            changed_files,
            (
                "lib/ui/",
                "lib/game/",
                "lib/l10n/",
                "game_assets/",
                "test_screenshots/",
                "pubspec.yaml",
                ".github/workflows/dev-capture-screenshots.yml",
            ),
        )
        run_android_build = _matches_any(
            changed_files,
            (
                "lib/",
                "android/",
                "assets/",
                "game_assets/runtime/",
                "pubspec.yaml",
                "pubspec.lock",
            ),
        )

    # 2. Special-Schiene: Screenshots / Golden-Update
    special_screenshots = False
    special_screens = ""
    special_screenshot_mode = "capture"
    raw_viewport = input_viewport or "reference_16_9"

    if event == "workflow_dispatch" and (
        input_enable_screenshots or input_update_goldens
    ):
        special_screenshots = True
        special_screens = _validate_csv(
            input_screens,
            KNOWN_SCREENS,
            allow_all=True,
            field_name="screens",
        )
        special_screenshot_mode = (
            "golden_update" if input_update_goldens else "capture"
        )
    elif "goldens" in tags:
        special_screenshots = True
        special_screens = _validate_csv(
            tags["goldens"],
            KNOWN_SCREENS,
            allow_all=True,
            field_name="[ci:goldens=...]",
            warn_unknown=True,
        )
        special_screenshots = bool(special_screens)
        special_screenshot_mode = "golden_update"
        raw_viewport = tags.get("viewport", raw_viewport)
    elif "screenshots" in tags:
        special_screenshots = True
        special_screens = _validate_csv(
            tags["screenshots"],
            KNOWN_SCREENS,
            allow_all=True,
            field_name="[ci:screenshots=...]",
            warn_unknown=True,
        )
        special_screenshots = bool(special_screens)
        special_screenshot_mode = "capture"
        raw_viewport = tags.get("viewport", raw_viewport)

    special_viewport = raw_viewport.strip().lower() or "reference_16_9"
    if special_viewport not in KNOWN_VIEWPORTS:
        raise ValueError(
            f"Unknown viewport '{special_viewport}'. "
            f"Allowed values: {', '.join(KNOWN_VIEWPORTS)}"
        )

    # 3. Special-Schiene: Targeted Android UI-Interaction E2E
    special_android = False
    special_scenarios = ""
    raw_backend = input_android_backend or "auto"

    if event == "workflow_dispatch" and input_enable_android_e2e:
        special_android = True
        special_scenarios = _validate_csv(
            input_scenarios,
            KNOWN_SCENARIOS,
            allow_all=True,
            field_name="scenarios",
        )
    elif event == "schedule":
        special_android = True
        special_scenarios = "default_smoke"
        raw_backend = "auto"
    elif "android" in tags:
        special_android = True
        special_scenarios = _validate_csv(
            tags["android"],
            KNOWN_SCENARIOS,
            allow_all=True,
            field_name="[ci:android=...]",
            warn_unknown=True,
        )
        special_android = bool(special_scenarios)
        raw_backend = tags.get("backend", raw_backend)

    special_android_backend = raw_backend.strip().lower() or "auto"
    if special_android_backend not in KNOWN_BACKENDS:
        raise ValueError(
            f"Unknown android backend '{special_android_backend}'. "
            f"Allowed values: {', '.join(KNOWN_BACKENDS)}"
        )

    return ScopeDecision(
        run_qa=run_qa,
        run_asset_tests=run_asset_tests,
        run_world_scenes=run_world_scenes,
        run_ui_journey=run_ui_journey,
        run_golden_diff=run_golden_diff,
        run_android_build=run_android_build,
        special_screenshots=special_screenshots,
        special_screens=special_screens,
        special_viewport=special_viewport,
        special_screenshot_mode=special_screenshot_mode,
        special_android=special_android,
        special_scenarios=special_scenarios,
        special_android_backend=special_android_backend,
    )


def main() -> int:
    changed_raw = os.environ.get("CHANGED_FILES", "")
    changed_files = [line.strip() for line in changed_raw.splitlines() if line.strip()]

    try:
        decision = evaluate_scope(
            event_name=os.environ.get("EVENT_NAME", "push"),
            changed_files=changed_files,
            commit_message=os.environ.get("COMMIT_MESSAGE", ""),
            run_default_pipeline=_parse_bool(
                os.environ.get("INPUT_RUN_DEFAULT_PIPELINE"), default=True
            ),
            input_enable_screenshots=_parse_bool(
                os.environ.get("INPUT_ENABLE_SCREENSHOTS"), default=False
            ),
            input_screens=os.environ.get("INPUT_SCREENS", ""),
            input_viewport=os.environ.get("INPUT_VIEWPORT", "reference_16_9"),
            input_update_goldens=_parse_bool(
                os.environ.get("INPUT_UPDATE_GOLDENS"), default=False
            ),
            input_enable_android_e2e=_parse_bool(
                os.environ.get("INPUT_ENABLE_ANDROID_E2E"), default=False
            ),
            input_scenarios=os.environ.get("INPUT_SCENARIOS", ""),
            input_android_backend=os.environ.get("INPUT_ANDROID_BACKEND", "auto"),
        )
    except ValueError as exc:
        print(f"::error::{exc}", file=sys.stderr)
        return 1

    outputs = decision.to_output_dict()
    github_output = os.environ.get("GITHUB_OUTPUT")
    if github_output:
        with open(github_output, "a", encoding="utf-8") as fh:
            for key, value in outputs.items():
                fh.write(f"{key}={value}\n")

    def _badge(flag: str) -> str:
        return "🟢 Aktiv" if flag == "true" else "⏭️ Übersprungen (0 Min.)"

    summary_lines = [
        "### 🧭 Schicht 0 · CI-Ablaufplan für diesen Run",
        "",
        "| Schicht / Baustein | Status | Details |",
        "|---|---|---|",
        f"| **Schicht 1** · QA (Unit/Widget, Coverage, Guardrails) | {_badge(outputs['run_qa'])} | Pflicht-Gate |",
        f"| **Schicht 1** · App-Journey UI-Flow | {_badge(outputs['run_ui_journey'])} | Headless UI-Smoke |",
        f"| **Schicht 1** · World-Scene-Tests | {_badge(outputs['run_world_scenes'])} | Szenen-Layer |",
        f"| **Schicht 1** · Asset-Tool-Tests | {_badge(outputs['run_asset_tests'])} | Python-Asset-Tools |",
        f"| **Schicht 2** · Visual Golden-Diff | {_badge(outputs['run_golden_diff'])} | Pixel-Vergleich (Warnung → Blocker) |",
        f"| **Schicht 3** · Android Release APK | {_badge(outputs['run_android_build'])} | Nach Schicht 1 + 2 |",
        f"| **Special** · Gezielte Screenshots / Goldens | {_badge(outputs['special_screenshots'])} | "
        f"`{outputs['special_screens'] or '-'}` · `{outputs['special_screenshot_mode']}` · `{outputs['special_viewport']}` |",
        f"| **Special** · Android E2E | {_badge(outputs['special_android'])} | "
        f"`{outputs['special_scenarios'] or '-'}` · `{outputs['special_android_backend']}` |",
    ]
    summary_text = "\n".join(summary_lines) + "\n"
    print(summary_text)

    summary_path = os.environ.get("GITHUB_STEP_SUMMARY")
    if summary_path:
        with open(summary_path, "a", encoding="utf-8") as fh:
            fh.write(summary_text)

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
