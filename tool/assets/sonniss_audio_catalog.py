#!/usr/bin/env python3
"""Index Sonniss GDC ZIPs through HTTP range requests; never download whole bundles."""
from __future__ import annotations
import argparse, csv, io, json, re
from collections import defaultdict
from pathlib import PurePosixPath
from urllib.parse import urlparse
from datetime import datetime, timezone
import requests
from remotezip import RemoteZip

TRACKLIST_URL = "https://docs.google.com/spreadsheets/d/1MkoGwA6FfgNXhye9wLnY0gNLvjEp4H2iYXM1YxMI6Qs/export?format=csv"
BUNDLE_URLS = [f"https://downloads.sonniss.com/Sonniss.com-GDC2026-GameAudioBundle{i}of5.zip" for i in range(1, 6)]
CATEGORIES = {
    "zipper": (r"zipper|zip pull|zip fastener",),
    "fabric_velcro": (r"fabric|cloth|velcro|hook.?and.?loop|canvas",),
    "fans_ventilation": (r"\b(?:fan|ventilat\w*)\s+(?:motor|start|stop|running|idle|spinning|whirr|hum|noise|loop|low|medium|high)\b|\b(?:motor|rotor)\s+(?:start|stop|running|idle|spinning|whirr|hum|noise)\b",),
    "controller_switch_relay": (r"\brelay\b|\bswitch\b|\bbutton\b|\bdial\b|\bknob\b|control panel|electronic beep|electronic click",),
    "water": (r"\bwater\b.*\b(?:pour|from bottle|splash|drip|flow|spray|running|faucet|tap|watering|hose)\b|\b(?:pour|spray|drip|faucet|tap)\b.*\bwater\b|spray bottle|liquid pour|liquid dispense|liquid spray",),
    "scissors_harvest": (r"scissor|shear|snip|prun|garden tool|harvest cut",),
    "fertilizer_dosing": (r"fertili[sz]er|dosing|measure liquid|liquid dispense|dropper|nutrient solution",),
}
MAX_PER_CATEGORY = 4
USER_AGENT = "GrowCrafter-Academy-AudioCatalog/1.2 (metadata-only; range requests)"

def norm(value: str) -> str:
    return re.sub(r"[^a-z0-9]+", " ", value.casefold()).strip()

def classify(filename: str) -> list[str]:
    value = norm(filename)
    return [category for category, patterns in CATEGORIES.items() if any(re.search(pattern, value) for pattern in patterns)]

def parse_tracklist_csv(csv_text: str, year: str) -> dict[str, dict]:
    rows = list(csv.reader(io.StringIO(csv_text)))
    header_index = next((index for index, row in enumerate(rows)
                         if any(cell.strip().casefold() == "filename" for cell in row)), None)
    if header_index is None:
        raise RuntimeError(f"Sonniss {year} tracklist CSV has no FILENAME header")
    headers = [cell.strip() for cell in rows[header_index]]
    result = {}
    for values in rows[header_index + 1:]:
        row = dict(zip(headers, values))
        filename = (row.get("FILENAME") or row.get("Filename") or "").strip()
        if filename:
            result[PurePosixPath(filename).name.casefold()] = {
                "filename": filename, "library": (row.get("LIBRARY NAME") or "").strip(),
                "supplier": (row.get("SUPPLIER") or "").strip(), "library_url": (row.get("URL") or "").strip(),
                "source_year": year,
            }
    if not result:
        raise RuntimeError(f"Sonniss {year} tracklist CSV returned no filename rows")
    return result

def verify_range_support(session: requests.Session, url: str) -> None:
    response = session.get(url, headers={"Range": "bytes=0-0"}, stream=True, timeout=45)
    try:
        if response.status_code != 206 or not response.headers.get("Content-Range", "").startswith("bytes 0-0/"):
            raise RuntimeError(f"Server does not support byte ranges for {url} (HTTP {response.status_code}); refusing full archive download")
    finally:
        response.close()

def scan_archives(session: requests.Session, tracklist: dict[str, dict]) -> list[dict]:
    found = []
    for archive_url in BUNDLE_URLS:
        verify_range_support(session, archive_url)
        with RemoteZip(archive_url, session=session) as remote:
            for info in remote.infolist():
                if info.is_dir():
                    continue
                basename = PurePosixPath(info.filename).name.casefold()
                source = tracklist.get(basename)
                if not source:
                    continue
                categories = classify(source["filename"] + " " + source["library"])
                if categories:
                    found.append({**source, "archive": PurePosixPath(urlparse(archive_url).path).name,
                        "member": info.filename, "compressed_bytes": info.compress_size,
                        "uncompressed_bytes": info.file_size, "crc32": f"{info.CRC:08x}", "categories": categories})
    return found

def select_candidates(found: list[dict]) -> list[dict]:
    by_category: dict[str, list[dict]] = defaultdict(list)
    tokens = {
        "zipper": ("zipper", "zip pull", "zip fastener"),
        "fabric_velcro": ("fabric", "cloth", "velcro", "canvas", "hook and loop"),
        "fans_ventilation": ("fan", "ventilat", "air condition", "motor", "rotor"),
        "controller_switch_relay": ("relay", "switch", "button", "dial", "knob", "beep"),
        "water": ("water", "liquid", "pour", "spray", "drip", "faucet"),
        "scissors_harvest": ("scissor", "shear", "snip", "prun", "harvest"),
        "fertilizer_dosing": ("fertilizer", "fertiliser", "dosing", "dropper", "nutrient solution"),
    }
    for item in found:
        for category in item["categories"]:
            filename = norm(item["filename"])
            score = sum(1 for token in tokens[category] if token in filename)
            by_category[category].append((score, item))
    selected = {}
    for category, rows in by_category.items():
        rows.sort(key=lambda pair: (-pair[0], pair[1]["filename"].casefold()))
        for score, item in rows[:MAX_PER_CATEGORY]:
            key = item["filename"].casefold()
            selected.setdefault(key, {**item, "selection_score": score})
    return sorted(selected.values(), key=lambda item: (item["categories"][0], item["filename"].casefold()))

def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--output", default="docs/assets/sonniss_gdc_catalog.json")
    args = parser.parse_args()
    session = requests.Session()
    session.headers.update({"User-Agent": USER_AGENT})
    response = session.get(TRACKLIST_URL, timeout=45)
    response.raise_for_status()
    tracklist = parse_tracklist_csv(response.content.decode("utf-8-sig"), "2026")
    matched = scan_archives(session, tracklist)
    selected = select_candidates(matched)
    if not selected:
        raise RuntimeError("No GrowCrafter P0 candidates matched the official Sonniss filelist")
    payload = {
        "source": "Sonniss GDC Game Audio Bundle 2026", "source_url": "https://gdc.sonniss.com/",
        "tracklist_url": TRACKLIST_URL, "license_url": "https://sonniss.com/gdc-bundle-license/",
        "license_version": "2.0 (effective 2026-08-27)",
        "license_scope": "Commercial use in finished games/media projects; no attribution; no redistribution as standalone sound effects or sound libraries; no AI/ML training.",
        "generated_at": datetime.now(timezone.utc).isoformat(),
        "selection_policy": "Filename/library semantic matching against GrowCrafter P0 cues; max four candidates per category; metadata only.",
        "tracklist_entries": len(tracklist), "matched_audio_entries": len(matched), "selected_candidates": len(selected),
        "coverage_by_category": {category: sum(category in item["categories"] for item in selected) for category in CATEGORIES},
        "uncovered_categories": [category for category in CATEGORIES if not any(category in item["categories"] for item in selected)],
        "downloaded_audio_bytes": 0, "archives_downloaded": 0, "range_indexed_archives": len(BUNDLE_URLS),
        "candidates": selected,
    }
    output = __import__("pathlib").Path(args.output)
    output.parent.mkdir(parents=True, exist_ok=True)
    output.write_text(json.dumps(payload, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    print(json.dumps({key: payload[key] for key in ("tracklist_entries", "matched_audio_entries", "selected_candidates",
        "downloaded_audio_bytes", "archives_downloaded", "range_indexed_archives")}, indent=2))

if __name__ == "__main__":
    main()
