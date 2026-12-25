#!/usr/bin/env python3
"""Inventory and convert the 180 imported Free SFX Library WAV candidates.

Original WAV files are immutable. Converted files are technical QA copies only:
no trimming, gain changes, cue assignment, listening approval or runtime promotion.
"""
from __future__ import annotations
import argparse, csv, hashlib, json, re, shutil, subprocess, unicodedata
from collections import Counter, defaultdict
from pathlib import Path, PurePosixPath

DEFAULT_EXPECTED_COUNT = 180
AUDIO_ROOT = Path("game_assets/audio/sfx/source_candidates/free-sfx-library")
SOURCE_ROOTS = ("sfx-kit", "soundkit")

def slugify(value: str) -> str:
    value = unicodedata.normalize("NFKD", value).encode("ascii", "ignore").decode("ascii")
    value = re.sub(r"[^a-zA-Z0-9]+", "_", value).strip("_").lower()
    return value or "uncategorized"

def catalog_key(path: str) -> str:
    parts = PurePosixPath(path.replace("\\", "/")).parts
    if parts and parts[0] == "sounds": parts = parts[1:]
    return PurePosixPath(*parts).as_posix()

def output_filename(source_path: str, digest: str) -> str:
    return f"{slugify(Path(source_path).stem)}_{digest[:8]}_QA.ogg"

def sha256_file(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for chunk in iter(lambda: handle.read(1024 * 1024), b""): digest.update(chunk)
    return digest.hexdigest()

def load_catalog(path: Path) -> dict[str, dict[str, str]]:
    with path.open("r", encoding="utf-8-sig", newline="") as handle:
        rows = csv.DictReader(handle)
        if not rows.fieldnames or "path" not in rows.fieldnames or "sha256" not in rows.fieldnames:
            raise ValueError(f"Ungültiger Quellenkatalog: {path}")
        return {catalog_key(row["path"]): row for row in rows}

def probe(path: Path) -> dict[str, object]:
    result = subprocess.run(["ffprobe", "-v", "error", "-select_streams", "a:0",
        "-show_entries", "stream=codec_name,sample_rate,channels", "-show_entries", "format=duration",
        "-of", "json", str(path)], check=True, capture_output=True, text=True)
    data = json.loads(result.stdout); streams = data.get("streams", [])
    if not streams: raise ValueError(f"Kein decodierbarer Audiostream: {path}")
    stream = streams[0]; duration = float(data.get("format", {}).get("duration") or 0)
    if duration <= 0: raise ValueError(f"Ungültige Audiodauer: {path}")
    return {"codec": str(stream.get("codec_name", "")), "sample_rate": int(stream.get("sample_rate", 0)),
            "channels": int(stream.get("channels", 0)), "duration": duration}

def convert(source: Path, target: Path):
    before = probe(source); target.parent.mkdir(parents=True, exist_ok=True)
    subprocess.run(["ffmpeg", "-hide_banner", "-nostdin", "-loglevel", "error", "-y", "-i", str(source),
        "-map", "0:a:0", "-vn", "-map_metadata", "-1", "-ac", "1", "-ar", "44100",
        "-c:a", "libvorbis", "-q:a", "5", str(target)], check=True, capture_output=True, text=True)
    after = probe(target)
    if after["codec"] != "vorbis" or after["sample_rate"] != 44100 or after["channels"] != 1:
        raise ValueError(f"Zielformat-Prüfung fehlgeschlagen: {target}: {after}")
    if abs(float(after["duration"]) - float(before["duration"])) > 0.08:
        raise ValueError(f"Audiodauer unerwartet verändert: {source} ({before['duration']:.3f}s -> {after['duration']:.3f}s)")
    return before, after

def discover_sources(root: Path):
    found = []
    for source_root in SOURCE_ROOTS:
        folder = root / source_root
        if folder.exists(): found.extend(p for p in folder.rglob("*") if p.is_file() and p.suffix.lower() == ".wav")
    return sorted(found, key=lambda p: p.relative_to(root).as_posix().lower())

def run_batch(audio_root: Path = AUDIO_ROOT, expected_count: int = DEFAULT_EXPECTED_COUNT):
    audio_root = audio_root.resolve(); catalog = load_catalog(audio_root / "SOURCE_CATALOG.csv")
    sources = discover_sources(audio_root)
    if len(sources) != expected_count: raise ValueError(f"Erwartet: {expected_count} WAV-Dateien; gefunden: {len(sources)}")
    output_root = audio_root / "processed_qa"
    if output_root.exists(): shutil.rmtree(output_root)
    output_root.mkdir(parents=True)
    prepared = []; source_hashes = defaultdict(list); category_counts = Counter()
    for source in sources:
        rel = source.relative_to(audio_root).as_posix(); row = catalog.get(catalog_key(rel))
        if row is None: raise ValueError(f"Kein Katalogeintrag für WAV-Quelle: {rel}")
        source_hash = sha256_file(source); expected_hash = row.get("sha256", "").strip().lower()
        if expected_hash and source_hash != expected_hash: raise ValueError(f"SHA-256 stimmt nicht mit Upstream-Katalog überein: {rel}")
        source_hashes[source_hash].append(rel)
        source_name = slugify(row.get("source") or rel.split("/", 1)[0]); category = slugify(row.get("category") or "uncategorized")
        filename = output_filename(rel, source_hash); target_rel = PurePosixPath(source_name, category, filename).as_posix()
        target = output_root / target_rel; before, after = convert(source, target); category_counts[f"{source_name}/{category}"] += 1
        prepared.append({"source_path": rel, "processed_path": target_rel, "source": row.get("source", ""),
            "category": row.get("category", ""), "source_sha256": source_hash, "processed_sha256": sha256_file(target),
            "source_duration_seconds": f"{float(before['duration']):.6f}", "processed_duration_seconds": f"{float(after['duration']):.6f}",
            "source_sample_rate": before["sample_rate"], "source_channels": before["channels"], "source_codec": before["codec"],
            "target_sample_rate": after["sample_rate"], "target_channels": after["channels"], "target_codec": after["codec"],
            "status": "QA_TECHNICAL", "review_status": "UNHEARD_NOT_CUE_MATCHED",
            "license_note": "Upstream catalog/license notice; verify source-level terms before runtime use."})
    manifest = output_root / "AUDIO_CANDIDATE_CATALOG.csv"; fields = list(prepared[0].keys()) if prepared else []
    with manifest.open("w", encoding="utf-8", newline="") as handle:
        writer = csv.DictWriter(handle, fieldnames=fields); writer.writeheader(); writer.writerows(prepared)
    duplicates = {digest: paths for digest, paths in source_hashes.items() if len(paths) > 1}
    lines = ["# Aufbereiteter CC0-Free-SFX-WAV-Bestand", "", f"- Verarbeitete Originale: **{len(prepared)} WAV**",
        f"- Konvertierte QA-Kopien: **{len(prepared)} OGG/Vorbis**", "- Zielformat: **mono, 44,1 kHz, OGG/Vorbis Q5**",
        "- Originale: unverändert im jeweiligen Quellenordner", "- Verarbeitung: keine Stille-Entfernung, keine Pegeländerung, keine Kürzung",
        "- Hörprüfung: **nicht erfolgt**", "- Cue-Zuordnung: **nicht automatisch behauptet**", "- Runtime-Freigabe: **keine**",
        f"- Exakte SHA-256-Dubletten-Gruppen: **{len(duplicates)}** (alle Dateien bleiben erhalten)", "", "## Sortierung", "", "| Quelle / Kategorie | Dateien |", "|---|---:|"]
    for name, count in sorted(category_counts.items()): lines.append(f"| `{name}` | {count} |")
    lines += ["", "## Verarbeitungsregeln", "", "- Originalpfad, Upstream-Katalogeintrag und SHA-256 bleiben im CSV-Manifest erhalten.",
        "- QA-Dateinamen werden aus dem Originalnamen normalisiert und um die ersten acht Zeichen des Original-SHA-256 ergänzt.",
        "- Die Konvertierung reduziert auf mono/44,1 kHz und kodiert Vorbis Q5; Dauerabweichungen über 80 ms führen zum Abbruch.",
        "- Die WAV-Originale werden weder umbenannt noch überschrieben.",
        "- `QA_TECHNICAL` bedeutet ausschließlich technisch konvertiert und geprüft. Es ist keine Hör-, Lizenz- oder Runtime-Freigabe.",
        "- Lizenzangaben werden nicht pauschal auf CC0 vereinheitlicht. Vor Runtime-Verwendung muss der konkrete Quellenhinweis geprüft werden.", "", "## SHA-256-Dubletten", ""]
    if duplicates:
        for digest, paths in sorted(duplicates.items()): lines.append(f"- `{digest}`: " + ", ".join(f"`{p}`" for p in paths))
    else: lines.append("- Keine identischen WAV-Dateiinhalte im importierten Bestand gefunden.")
    (output_root / "README.md").write_text("\n".join(lines) + "\n", encoding="utf-8")
    return {"processed": len(prepared), "categories": dict(sorted(category_counts.items())),
        "duplicate_groups": len(duplicates), "manifest": str(manifest), "output_root": str(output_root)}

def main():
    parser = argparse.ArgumentParser(description=__doc__); parser.add_argument("--expected-count", type=int, default=DEFAULT_EXPECTED_COUNT)
    parser.add_argument("--audio-root", type=Path, default=AUDIO_ROOT); args = parser.parse_args()
    print(json.dumps(run_batch(args.audio_root, args.expected_count), ensure_ascii=False, indent=2))

if __name__ == "__main__": main()
