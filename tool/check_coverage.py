#!/usr/bin/env python3
"""Enforce coverage for every Dart source file in lib/core."""

from pathlib import Path
import sys

# Dart VM coverage omits compile-time constants and abstract interface
# declarations entirely. These files intentionally contain declarations only.
# Remove the marker when executable logic is added so the normal gate applies.
DECLARATION_ONLY_MARKER = "// coverage: declaration-only"


def read_lcov(report: Path) -> dict[str, dict[int, int]]:
    coverage: dict[str, dict[int, int]] = {}
    current_source: str | None = None

    for line in report.read_text(encoding="utf-8").splitlines():
        if line.startswith("SF:"):
            source = line[3:].replace("\\", "/")
            marker = "lib/core/"
            if marker in source:
                current_source = source[source.rfind(marker):]
                coverage.setdefault(current_source, {})
            else:
                current_source = None
        elif current_source is not None and line.startswith("DA:"):
            fields = line[3:].split(",")
            if len(fields) >= 2:
                line_number = int(fields[0])
                hit_count = int(fields[1])
                previous = coverage[current_source].get(line_number, 0)
                coverage[current_source][line_number] = max(previous, hit_count)

    return coverage


def is_declaration_only(source_file: Path) -> bool:
    return DECLARATION_ONLY_MARKER in source_file.read_text(encoding="utf-8").splitlines()[:5]


def evaluate_coverage(core_root: Path, report: Path) -> tuple[bool, list[str]]:
    output: list[str] = []
    if not report.is_file():
        return False, ["Coverage report was not generated."]

    core_files = sorted(core_root.rglob("*.dart"))
    if not core_files:
        return False, [f"No Dart source files found under {core_root}."]

    coverage = read_lcov(report)
    project_root = core_root.parent.parent
    failures: list[str] = []
    total_lines = 0
    covered_lines = 0

    for source_file in core_files:
        relative_path = source_file.relative_to(project_root).as_posix()
        if relative_path not in coverage:
            if is_declaration_only(source_file):
                output.append(f"{relative_path}: N/A (marked declaration-only; omitted by Dart coverage)")
                continue
            output.append(
                f"{relative_path}: 0.0% (missing from LCOV; treated as untested)"
            )
            failures.append(relative_path)
            continue

        line_hits = coverage[relative_path]
        if not line_hits:
            if is_declaration_only(source_file):
                output.append(f"{relative_path}: N/A (declaration-only; no executable lines)")
                continue
            output.append(f"{relative_path}: 0.0% (empty LCOV entry; treated as untested)")
            failures.append(relative_path)
            continue

        file_total = len(line_hits)
        file_covered = sum(hit_count > 0 for hit_count in line_hits.values())
        percentage = 100 * file_covered / file_total
        output.append(
            f"{relative_path}: {file_covered}/{file_total} "
            f"({percentage:.1f}%)"
        )
        total_lines += file_total
        covered_lines += file_covered
        if percentage < 80:
            failures.append(relative_path)

    if total_lines == 0:
        output.append("No executable Core lines were found in the LCOV report.")
        return False, output

    overall = 100 * covered_lines / total_lines
    output.append(
        f"Core line coverage: {covered_lines}/{total_lines} ({overall:.1f}%)"
    )
    if overall < 90:
        output.append("Overall Core coverage must be at least 90%.")
        failures.append("overall coverage")

    if failures:
        output.append(
            "Coverage gate failed: every executable lib/core/*.dart file "
            "must reach 80%; aggregate Core coverage must reach 90%."
        )
        return False, output

    output.append("Coverage gate passed.")
    return True, output


def main() -> int:
    passed, output = evaluate_coverage(
        Path("lib/core"),
        Path("coverage/lcov.info"),
    )
    print("\n".join(output))
    return 0 if passed else 1


if __name__ == "__main__":
    sys.exit(main())
