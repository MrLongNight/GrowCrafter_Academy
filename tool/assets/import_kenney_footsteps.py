#!/usr/bin/env python3
"""Import the documented Kenney Impact Sounds CC0 footsteps as QA-only sources."""
from __future__ import annotations

import argparse
import hashlib
import json
from pathlib import Path
import re
import zipfile

SOURCE_URL = "https://kenney.nl/assets/impact-sounds"
LICENSE_URL = "https://creativecommons.org/publicdomain/zero/1.0/"
CREATOR = "Kenney Vleugels (Kenney)"
SURFACES = ("concrete", "wood", "grass")
SOURCE_INDICES = range(5)
TARGET_INDICES = range(6, 11)


def sha256(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def normalize_license_bytes(raw: bytes) -> bytes:
    """Normalize BOM, line endings and all trailing Unicode whitespace."""
    text = raw.decode("utf-8-sig", errors="replace")
    return ("\n".join(line.rstrip() for line in text.splitlines()).rstrip() + "\n").encode("utf-8")


def _license_member(names: list[str]) -> str:
    matches = [name for name in names if Path(name).name.casefold() in {"license.txt", "licence.txt"}]
    if len(matches) != 1:
        raise ValueError(f"Expected exactly one pack license file, found {len(matches)}")
    return matches[0]


def import_archive(archive: Path, output_dir: Path) -> dict:
    archive_bytes = archive.read_bytes()
    archive_hash = sha256(archive_bytes)
    output_dir.mkdir(parents=True, exist_ok=True)

    with zipfile.ZipFile(archive) as pack:
        names = pack.namelist()
        license_name = _license_member(names)
        original_license_bytes = pack.read(license_name)
        license_text = original_license_bytes.decode("utf-8-sig", errors="replace")
        if not re.search(r"CC0|Creative Commons Zero", license_text, re.IGNORECASE):
            raise ValueError("Pack license file does not explicitly identify CC0")

        license_bytes = normalize_license_bytes(original_license_bytes)
        license_output = output_dir / "KENNEY-IMPACT-SOUNDS-LICENSE.txt"
        license_output.write_bytes(license_bytes)
        assets = []
        for surface in SURFACES:
            for source_index, target_index in zip(SOURCE_INDICES, TARGET_INDICES):
                member = f"Audio/footstep_{surface}_{source_index:03d}.ogg"
                matches = [name for name in names if name.casefold() == member.casefold()]
                if len(matches) != 1:
                    raise ValueError(f"Expected exactly one archive member {member}, found {len(matches)}")
                source_bytes = pack.read(matches[0])
                if not source_bytes:
                    raise ValueError(f"Empty source audio: {matches[0]}")
                target_stem = f"footstep_{surface}_{target_index:03d}"
                target = output_dir / f"{target_stem}__oneshot_NEW.ogg"
                if target.exists() and target.read_bytes() != source_bytes:
                    raise FileExistsError(f"Refusing to overwrite different source: {target}")
                target.write_bytes(source_bytes)
                assets.append({
                    "source_member": matches[0],
                    "source_sha256": sha256(source_bytes),
                    "source_file": target.name,
                    "qa_file": f"{target_stem}_oneshot_QA.ogg",
                    "surface": surface,
                    "source_index": source_index,
                    "target_index": target_index,
                })

    manifest = {
        "pack": "Kenney Impact Sounds 1.0",
        "creator": CREATOR,
        "source_url": SOURCE_URL,
        "license": "CC0-1.0",
        "license_url": LICENSE_URL,
        "license_file": license_output.name,
        "license_sha256": sha256(license_bytes),
        "original_license_sha256": sha256(original_license_bytes),
        "archive_sha256": archive_hash,
        "assets": assets,
        "approval": "QA_ONLY_WAITING_FOR_USER_LISTENING_APPROVAL",
    }
    (output_dir / "kenney_impact_footsteps_sources.json").write_text(
        json.dumps(manifest, indent=2, ensure_ascii=False) + "\n", encoding="utf-8"
    )
    return manifest


def attach_provenance(output_dir: Path) -> int:
    manifest_path = output_dir / "kenney_impact_footsteps_sources.json"
    manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
    metadata_path = output_dir / "assets_meta.json"
    metadata = json.loads(metadata_path.read_text(encoding="utf-8"))
    records = {entry.get("file"): entry for entry in metadata.get("audio", []) if isinstance(entry, dict)}
    attached = 0
    for asset in manifest["assets"]:
        record = records.get(asset["qa_file"])
        if record is None:
            raise ValueError(f"Missing processed QA metadata for {asset['qa_file']}")
        if record.get("status") != "QA" or record["file"].endswith("_OK.ogg"):
            raise ValueError(f"Unexpected approval state for {asset['qa_file']}")
        record["provenance"] = {
            "status": "verified",
            "source": manifest["pack"],
            "source_url": manifest["source_url"],
            "creator": manifest["creator"],
            "license": manifest["license"],
            "license_url": manifest["license_url"],
            "attribution_required": False,
            "evidence": (
                f"Original pack license stored as {manifest['license_file']} "
                f"(normalized SHA-256 {manifest['license_sha256']}; archive license "
                f"SHA-256 {manifest['original_license_sha256']}); archive SHA-256 "
                f"{manifest['archive_sha256']}; member {asset['source_member']} "
                f"SHA-256 {asset['source_sha256']}. Imported as QA only; "
                "technical processing does not grant listening approval."
            ),
        }
        attached += 1
    metadata_path.write_text(json.dumps(metadata, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    return attached


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--archive", type=Path)
    parser.add_argument("--output-dir", type=Path, default=Path("game_assets/audio/sfx"))
    parser.add_argument("--attach-provenance", action="store_true")
    args = parser.parse_args()
    if args.attach_provenance:
        print(f"Attached verified CC0 provenance to {attach_provenance(args.output_dir)} QA records.")
    else:
        if not args.archive:
            parser.error("--archive is required unless --attach-provenance is used")
        manifest = import_archive(args.archive, args.output_dir)
        print(f"Imported {len(manifest['assets'])} CC0 footstep source files as NEW/QA candidates.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
