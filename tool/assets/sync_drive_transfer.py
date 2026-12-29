#!/usr/bin/env python3
"""Sync all or a selected scene subtree from the public GrowCrafter Drive folder."""
from __future__ import annotations
import argparse, base64, datetime as dt, hashlib, json, os, re, shutil, subprocess
from pathlib import Path, PurePosixPath
from typing import Any
from PIL import Image, ImageDraw, ImageFont

FOLDER_ID = "1LCEfE12TT5wLepw6aqlqmcrJuBkD3yPb"
ASSET_EXTS = {".png", ".jpg", ".jpeg", ".webp", ".wav", ".mp3", ".ogg", ".m4a", ".flac"}
LOG_EXTS = {".json", ".md"}


def _slug(value: str) -> str:
    return re.sub(r"[^A-Za-z0-9._-]+", "_", value).strip("._-")[:80] or "drive-transfer"


def transfer_target_path(filename: str, root: str | Path = "game_assets", *,
                         batch_name: str = "drive-transfer", timestamp: str = "19700101T000000Z") -> Path:
    """Resolve explicit paths, flattened double-hyphen paths, structured folders, or inbox fallback."""
    root = Path(root)
    normalized = filename.replace("\\", "/")
    path = PurePosixPath(normalized)
    if path.is_absolute() or not path.parts or any(p in ("", ".", "..") for p in path.parts):
        raise ValueError(f"Unsafe Drive path: {filename}")
    if path.name.lower() == "transfer_mapping.json":
        return root / "transfer_mapping.json"
    suffix = Path(path.name).suffix.lower()
    if suffix in LOG_EXTS:
        return root / "_transfer_logs" / f"{_slug(timestamp)}_{_slug(batch_name)}" / path.name
    if suffix not in ASSET_EXTS:
        raise ValueError(f"Unsupported transfer extension: {suffix or '<none>'}")
    if path.parts[0] == root.name:
        relative = PurePosixPath(*path.parts[1:])
    elif "--" in path.name or "--" in normalized:
        encoded = path.name if "--" in path.name else normalized
        relative = PurePosixPath(*encoded.split("--"))
        if not relative.parts or relative.parts[0] not in {"scenes", "sprites", "audio", "style_anchors"}:
            raise ValueError(f"Double-dash paths must start with scenes, sprites, audio, or style_anchors: {filename}")
        if suffix in ASSET_EXTS and not Path(relative.name).stem.endswith("_NEW"):
            raise ValueError(f"Double-dash media path must use the *_NEW input schema: {filename}")
    elif len(path.parts) > 1 and path.parts[0] in {"scenes", "sprites", "audio", "style_anchors"}:
        relative = path
    else:
        relative = PurePosixPath("_inbox_unmapped", path.name)
    if not relative.parts or any(p in ("", ".", "..") for p in relative.parts):
        raise ValueError(f"Unsafe mapped Drive path: {filename}")
    target = root.joinpath(*relative.parts)
    try:
        target.resolve().relative_to(root.resolve())
    except ValueError as exc:
        raise ValueError(f"Mapped path escapes {root}: {filename}") from exc
    return target


def _source_key(value: str) -> str:
    return Path(value.replace("\\", "/")).name.casefold()


def _mapping_entries(data: dict[str, Any], label: str, *, strict: bool = False) -> list[dict[str, Any]]:
    entries = None
    for key in ("items", "files", "assets", "entries"):
        if key not in data:
            continue
        candidate = data[key]
        if isinstance(candidate, list):
            entries = candidate
            break
        if strict:
            raise ValueError(f"{label}.{key} must be an array")
    if entries is None:
        return []
    result = []
    for index, item in enumerate(entries):
        if not isinstance(item, dict):
            if strict:
                raise ValueError(f"{label} item {index} must be an object")
            continue
        source = (item.get("source_filename") or item.get("file_name") or
                  item.get("filename") or item.get("name") or item.get("drive_filename"))
        target = item.get("repo_target_path") or item.get("target_path") or item.get("repo_path") or item.get("path")
        if isinstance(source, str) and isinstance(target, str):
            result.append({**item, "source_filename": source, "repo_target_path": target})
        elif strict:
            raise ValueError(f"{label} item {index} lacks source_filename/repo_target_path")
    return result



def _ignored_source_reasons(data: dict[str, Any], scene_id: str | None = None) -> dict[str, str]:
    """Return explicitly reviewed source exclusions, scoped to the selected scene."""
    if not isinstance(data, dict):
        raise ValueError("Repository transfer mapping root must be an object")
    entries = data.get("ignored_sources", [])
    if not isinstance(entries, list):
        raise ValueError("transfer_mapping.json.ignored_sources must be an array")
    ignored: dict[str, str] = {}
    for index, item in enumerate(entries):
        if not isinstance(item, dict):
            raise ValueError(f"ignored_sources item {index} must be an object")
        source = item.get("source_filename")
        reason = item.get("reason")
        item_scene = item.get("scene_id")
        if not isinstance(source, str) or not source.strip() or not isinstance(reason, str) or not reason.strip():
            raise ValueError(f"ignored_sources item {index} requires source_filename and reason")
        if item_scene is not None and item_scene != scene_id:
            continue
        key = _source_key(source)
        if key in ignored and ignored[key] != reason:
            raise ValueError(f"Conflicting ignore reasons for {source}")
        ignored[key] = reason.strip()
    return ignored

def _scene_scoped_mapping(data: dict[str, Any], scene_id: str | None) -> dict[str, Any]:
    """Return a copy of a mapping document that only keeps one scene's targets.

    A scene-scoped run must not fail because another scene's Drive entries disagree
    with the repository mapping.
    """
    if scene_id is None or not isinstance(data, dict):
        return data
    prefix = f"game_assets/scenes/{scene_id}/"
    scoped = dict(data)
    for key in ("items", "files", "assets", "entries"):
        if isinstance(scoped.get(key), list):
            scoped[key] = [
                item for item in scoped[key]
                if isinstance(item, dict) and str(
                    item.get("repo_target_path") or item.get("target_path")
                    or item.get("repo_path") or item.get("path") or ""
                ).replace("\\", "/").startswith(prefix)
            ]
    return scoped


def merge_transfer_mapping_data(repository_data: dict[str, Any] | None,
                                drive_data: dict[str, Any],
                                source_dir: str | Path | None = None,
                                scene_id: str | None = None) -> dict[str, Any]:
    """Merge a Drive sidecar without allowing it to rewrite repository-owned entries."""
    if repository_data is not None and not isinstance(repository_data, dict):
        raise ValueError("repository mapping root must be a JSON object")
    if not isinstance(drive_data, dict):
        raise ValueError("Drive mapping root must be a JSON object")
    repo = dict(repository_data) if repository_data is not None else {}
    repo_items = _mapping_entries(repo, "Repository transfer_mapping.json", strict=True)
    drive_items = _mapping_entries(drive_data, "Drive transfer_mapping.json", strict=True)
    scene_prefix = f"game_assets/scenes/{scene_id}/" if scene_id is not None else None
    merged: list[dict[str, Any]] = []
    positions: dict[str, int] = {}
    for item in repo_items:
        target_norm = item["repo_target_path"].replace("\\", "/")
        if scene_prefix is not None and not target_norm.startswith(scene_prefix):
            merged.append(dict(item))
            continue
        key = _source_key(item["source_filename"])
        if key in positions:
            previous = merged[positions[key]]
            for field in ("repo_target_path", "sequence_layout"):
                left, right = previous.get(field), item.get(field)
                if left is not None and right is not None and left != right:
                    raise ValueError(f"Repository mapping contains conflicting {field} for {item['source_filename']}")
            continue
        positions[key] = len(merged)
        merged.append(dict(item))

    batch = str(drive_data.get("batch_name") or drive_data.get("batch") or drive_data.get("id") or "drive-transfer")
    root = Path(source_dir) if source_dir is not None else None
    for item in drive_items:
        key = _source_key(item["source_filename"])
        if key in positions:
            existing = merged[positions[key]]
            for field in ("repo_target_path", "sequence_layout"):
                repo_value, drive_value = existing.get(field), item.get(field)
                if repo_value is not None and drive_value is not None and repo_value != drive_value:
                    raise ValueError(
                        f"Mapping conflict for {item['source_filename']}: {field} "
                        f"repository={repo_value!r}, drive={drive_value!r}"
                    )
            continue
        added = dict(item)
        added["batch"] = batch
        digest = added.get("sha256")
        if not isinstance(digest, str) or not re.fullmatch(r"[a-fA-F0-9]{64}", digest):
            digest = None
            if root and root.is_dir():
                matches = [
                    path for path in root.rglob("*")
                    if path.is_file() and path.name.casefold() == Path(item["source_filename"]).name.casefold()
                ]
                if len(matches) == 1:
                    digest = _sha(matches[0])
                elif len(matches) > 1:
                    hashes = {_sha(path) for path in matches}
                    if len(hashes) == 1:
                        digest = next(iter(hashes))
                    else:
                        raise ValueError(f"Cannot determine unique source hash for {item['source_filename']}")
            if root is not None and digest is None:
                raise ValueError(f"Cannot find source file for mapping entry {item['source_filename']!r}; SHA-256 is required")
            added["sha256"] = digest
        positions[key] = len(merged)
        merged.append(added)
    repo["items"] = merged
    return repo


def _merge_repository_mapping(repository_path: Path, drive_path: Path,
                              source_dir: Path | None = None,
                              scene_id: str | None = None) -> bool:
    """Persist a conflict-checked merge; repository entries remain authoritative."""
    repository_path = Path(repository_path)
    drive_path = Path(drive_path)
    try:
        repository_data = json.loads(repository_path.read_text(encoding="utf-8")) if repository_path.is_file() else {"items": []}
        drive_data = json.loads(drive_path.read_text(encoding="utf-8"))
    except (OSError, UnicodeError, json.JSONDecodeError) as exc:
        raise ValueError(f"Cannot load transfer mapping: {exc}") from exc
    drive_data = _scene_scoped_mapping(drive_data, scene_id)
    merged = merge_transfer_mapping_data(repository_data, drive_data, source_dir, scene_id=scene_id)
    if merged == repository_data:
        return False
    repository_path.parent.mkdir(parents=True, exist_ok=True)
    temporary = repository_path.with_name(repository_path.name + ".tmp")
    temporary.write_text(json.dumps(merged, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    os.replace(temporary, repository_path)
    return True


def _manifest(download_dir: Path, repository_mapping: Path | None = None,
              scene_id: str | None = None) -> tuple[dict[str, str], str]:
    """Build SHA-256-first source mappings; omit ambiguous basename fallbacks.

    With ``scene_id`` only ``transfer_mapping.json`` and ``<scene_id>_manifest.json`` from
    the Drive download are considered, restricted to that scene's targets.
    """
    mapping: dict[str, str] = {}
    name_targets: dict[str, set[str]] = {}
    original_names: dict[str, str] = {}
    batch = "drive-transfer"
    candidates: list[Path] = []
    repository_targets: dict[str, str] = {}
    repository_layouts: dict[str, Any] = {}
    if repository_mapping and repository_mapping.is_file():
        candidates.append(repository_mapping)
        try:
            repository_data = json.loads(repository_mapping.read_text(encoding="utf-8"))
        except (OSError, UnicodeError, json.JSONDecodeError) as exc:
            raise ValueError(f"Cannot read repository mapping {repository_mapping}: {exc}") from exc
        scoped_repository_data = _scene_scoped_mapping(repository_data, scene_id)
        for item in _mapping_entries(scoped_repository_data, "Repository transfer_mapping.json", strict=True):
            key = _source_key(item["source_filename"])
            target = item["repo_target_path"]
            previous = repository_targets.get(key)
            if previous is not None and previous != target:
                raise ValueError(f"Repository mapping contains conflicting targets for {item['source_filename']}")
            repository_targets[key] = target
            if item.get("sequence_layout") is not None:
                repository_layouts[key] = item["sequence_layout"]
    repository_path = repository_mapping.resolve() if repository_mapping else None
    in_scope_names = (
        None if scene_id is None
        else {"transfer_mapping.json", f"{scene_id}_manifest.json".lower()}
    )
    candidates.extend(
        path for path in sorted(download_dir.rglob("*.json"))
        if path.resolve() != repository_path
        and (in_scope_names is None or path.name.lower() in in_scope_names)
    )

    def add(source_name: str, target: str, digest: str | None = None) -> None:
        name = Path(source_name.replace("\\", "/")).name
        name_key = name.casefold()
        authoritative = repository_targets.get(name_key)
        # Repository mapping is the canonical source of truth. Drive sidecars can
        # contain stale filename-to-target entries; retain the repository target
        # and still index the downloaded bytes by SHA-256.
        if authoritative is not None:
            target = authoritative
        name_targets.setdefault(name_key, set()).add(target)
        original_names.setdefault(name_key, name)
        if isinstance(digest, str) and re.fullmatch(r"[a-fA-F0-9]{64}", digest):
            digest_key = f"sha256:{digest.lower()}"
            previous = mapping.get(digest_key)
            if previous is not None and previous != target:
                raise ValueError(f"SHA-256 mapping collision for {source_name}: {previous} vs {target}")
            mapping[digest_key] = target

    for file in candidates:
        lower_name = file.name.lower()
        if lower_name != "transfer_mapping.json" and not ("manifest" in lower_name or lower_name == "index.json"):
            continue
        try:
            data = json.loads(file.read_text(encoding="utf-8"))
        except (OSError, UnicodeError, json.JSONDecodeError):
            continue
        if not isinstance(data, dict):
            continue
        data = _scene_scoped_mapping(data, scene_id)
        batch = str(data.get("batch_name") or data.get("batch") or data.get("id") or batch)
        for item in _mapping_entries(data, file.name):
            source_key = _source_key(item["source_filename"])
            repo_layout = repository_layouts.get(source_key)
            drive_layout = item.get("sequence_layout")
            if repo_layout is not None and drive_layout is not None and repo_layout != drive_layout:
                raise ValueError(
                    f"Mapping conflict for {item['source_filename']}: "
                    f"sequence_layout repository={repo_layout!r}, transfer={drive_layout!r}"
                )
            add(item["source_filename"], item["repo_target_path"], item.get("sha256"))

        entries = data.get("assets", [])
        if isinstance(entries, list) and entries:
            indexed = [
                item for item in entries
                if isinstance(item, dict)
                and isinstance(item.get("index"), int)
                and isinstance(item.get("repo_target_path"), str)
            ]
            indices = sorted(item["index"] for item in indexed)
            if len(indexed) == len(entries) and indices == list(range(1, len(entries) + 1)):
                numeric_images = sorted(
                    (
                        candidate for candidate in file.parent.iterdir()
                        if candidate.is_file()
                        and candidate.suffix.lower() in {".png", ".jpg", ".jpeg", ".webp"}
                        and candidate.stem.isdigit()
                    ),
                    key=lambda candidate: int(candidate.stem),
                )
                if len(numeric_images) == len(indexed):
                    for item in indexed:
                        source_file = numeric_images[item["index"] - 1]
                        add(source_file.name, item["repo_target_path"], _sha(source_file))

    for name_key, targets in name_targets.items():
        if len(targets) == 1:
            mapping[original_names[name_key]] = next(iter(targets))

    return mapping, _slug(batch)



def _sha(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1024 * 1024), b""):
            h.update(chunk)
    return h.hexdigest()


def resolve_transfer_target(mapping: dict[str, str], source: Path) -> str | None:
    """Resolve a source by content hash first, then by its basename."""
    digest = _sha(source)
    target = mapping.get(f"sha256:{digest}")
    if target is not None:
        return target
    return mapping.get(source.name)


def _iter_drive_files(session: Any, folder_id: str, token: str | None,
                      api_key: str | None = None, scene_id: str | None = None,
                      folder_is_scene: bool = False):
    """Yield files from a Drive tree, optionally rooted at the selected scene folder."""
    if folder_is_scene and scene_id is None:
        raise ValueError("folder_is_scene requires scene_id")
    initial_prefix = PurePosixPath(scene_id) if folder_is_scene and scene_id else PurePosixPath()
    pending = [(folder_id, initial_prefix)]
    headers = {"Authorization": f"Bearer {token}"} if token else {}
    selected_folder_found = scene_id is None or folder_is_scene
    while pending:
        current_id, prefix = pending.pop()
        page_token = None
        while True:
            params = {
                "q": f"'{current_id}' in parents and trashed = false",
                "pageSize": "1000",
                "fields": "nextPageToken,files(id,name,mimeType)",
            }
            if api_key and not token:
                params["key"] = api_key
            if page_token:
                params["pageToken"] = page_token
            response = session.get(
                "https://www.googleapis.com/drive/v3/files",
                params=params,
                headers=headers,
                timeout=60,
            )
            response.raise_for_status()
            listing = response.json()
            children = sorted(
                listing.get("files", []),
                key=lambda item: str(item.get("name", "")).casefold(),
            )
            for item in children:
                file_id, name = item.get("id"), item.get("name")
                if not file_id or not name:
                    continue
                if (
                    not isinstance(name, str)
                    or name in {"", ".", ".."}
                    or "/" in name
                    or "\\" in name
                ):
                    raise ValueError(f"unsafe Drive name in folder {current_id}: {name!r}")
                relative = prefix / name
                if item.get("mimeType") == "application/vnd.google-apps.folder":
                    if not prefix.parts and scene_id is not None:
                        if name != scene_id:
                            continue
                        selected_folder_found = True
                    pending.append((file_id, relative))
                elif prefix.parts or scene_id is None:
                    yield file_id, relative
            page_token = listing.get("nextPageToken")
            if not page_token:
                break
    if not selected_folder_found:
        raise FileNotFoundError(f"Drive folder does not contain scene folder {scene_id!r}")


def _write_download_file(target: Path, content: bytes) -> bool:
    """Write a Drive download without allowing different files to collide."""
    target = Path(target)
    target.parent.mkdir(parents=True, exist_ok=True)
    if target.exists():
        existing = target.read_bytes()
        if existing == content:
            return False
        raise ValueError(f"Drive download path collision at {target}")
    target.write_bytes(content)
    return True


def _make_unmapped_review(root: Path, qa_dir: Path) -> int:
    """Create a labelled review sheet and report for unclassified inbox files."""
    inbox = root / "_inbox_unmapped"
    if not inbox.exists():
        return 0
    files = sorted(p for p in inbox.rglob("*") if p.is_file() and p.name != "UNMAPPED_REPORT.md")
    image_files = [p for p in files if p.suffix.lower() in {".jpg", ".jpeg", ".png", ".webp"}]
    if not files:
        report = inbox / "UNMAPPED_REPORT.md"
        if report.exists():
            report.unlink()
        stale_sheet = qa_dir / "unmapped_contact_sheet.png"
        if stale_sheet.exists():
            stale_sheet.unlink()
        return 0
    lines = [
        "# Unmapped Drive Transfer Files",
        "",
        "These files were downloaded but not assigned to a production asset path. No asset semantics were guessed.",
        "Add an entry to game_assets/transfer_mapping.json with source_filename and repo_target_path after visual review.",
        "",
        f"Files currently in inbox: **{len(files)}**",
        "",
        "| Filename | Size | SHA-256 | Reason |",
        "|---|---:|---|---|",
    ]
    for file in files:
        try:
            digest, size = _sha(file), file.stat().st_size
        except OSError:
            digest, size = "unavailable", 0
        lines.append(f"| {file.relative_to(inbox).as_posix()} | {size} bytes | {digest} | No valid mapping or canonical target path |")
    (inbox / "UNMAPPED_REPORT.md").write_text("\n".join(lines) + "\n", encoding="utf-8")
    stale_sheet = qa_dir / "unmapped_contact_sheet.png"
    if not image_files and stale_sheet.exists():
        stale_sheet.unlink()
    if image_files:
        columns, cell_w, image_h, label_h = 4, 260, 174, 42
        rows = (len(image_files) + columns - 1) // columns
        board = Image.new("RGB", (columns * cell_w, rows * (image_h + label_h)), (245, 245, 245))
        draw, font = ImageDraw.Draw(board), ImageFont.load_default()
        for index, file in enumerate(image_files):
            col, row = index % columns, index // columns
            x, y = col * cell_w, row * (image_h + label_h)
            label = file.relative_to(inbox).as_posix()
            draw.text((x + 7, y + 5), label[:72], fill=(25, 25, 25), font=font)
            try:
                with Image.open(file) as opened:
                    thumb = opened.convert("RGB")
                    thumb.thumbnail((cell_w - 14, image_h - 8), Image.Resampling.LANCZOS)
                    board.paste(thumb, (x + (cell_w - thumb.width) // 2, y + label_h + (image_h - thumb.height) // 2))
            except Exception as exc:
                draw.text((x + 7, y + label_h + 8), f"Could not preview: {type(exc).__name__}", fill=(160, 0, 0), font=font)
        qa_dir.mkdir(parents=True, exist_ok=True)
        board.save(qa_dir / "unmapped_contact_sheet.png", format="PNG", optimize=True)
    return len(image_files)


def _drive_api(folder_id: str, dest: Path, api_key: str | None, service_json: str | None,
               scene_id: str | None = None, folder_is_scene: bool = False) -> int:
    import requests

    headers = {}
    token = None
    if service_json:
        from google.auth.transport.requests import Request
        from google.oauth2.service_account import Credentials
        credentials = Credentials.from_service_account_info(
            json.loads(service_json), scopes=["https://www.googleapis.com/auth/drive.readonly"])
        credentials.refresh(Request())
        token = credentials.token
        headers["Authorization"] = f"Bearer {token}"

    session = requests.Session()
    count = 0
    for file_id, relative in _iter_drive_files(session, folder_id, token, api_key, scene_id, folder_is_scene):
        target = dest.joinpath(*relative.parts)
        response = session.get(
            f"https://www.googleapis.com/drive/v3/files/{file_id}",
            params={"alt": "media", **({"key": api_key} if api_key and not service_json else {})},
            headers=headers,
            timeout=180,
        )
        response.raise_for_status()
        try:
            target.resolve().relative_to(dest.resolve())
        except ValueError as exc:
            raise ValueError(f"Drive download target escapes destination: {relative}") from exc
        _write_download_file(target, response.content)
        count += 1
    return count


def _manifest_summary_from_data(data: dict[str, Any], scene_id: str) -> str:
    """Build an inventory-only guide when Drive omitted its paired Markdown file.

    This fallback never invents integration instructions: it reproduces the exact
    asset IDs, source names, target paths and descriptions already declared by the
    selected scene's manifest. The normal JSON/Markdown parity validator still runs.
    """
    if not isinstance(data, dict) or data.get("scene_id") != scene_id:
        raise ValueError(f"{scene_id} manifest has missing or mismatched scene identifier")
    assets = data.get("assets")
    if not isinstance(assets, list) or not assets:
        raise ValueError(f"{scene_id} manifest must contain a non-empty assets array")

    rows = [
        f"# {scene_id} – automatisch erzeugtes Asset-Inventar",
        "",
        "> Die Drive-Summary/Integration-Guide-Datei fehlte im Download. "
        "Dieses Inventar wurde ausschließlich aus dem Szenenmanifest erzeugt; "
        "es ergänzt keine visuellen oder technischen Freigaben.",
        "",
        "| Nr. | Asset-ID | Layer | Drive-Quelldatei | Repository-Ziel | Beschreibung |",
        "| ---: | --- | --- | --- | --- | --- |",
    ]
    for index, asset in enumerate(assets, 1):
        if not isinstance(asset, dict):
            raise ValueError(f"{scene_id} manifest asset {index} must be an object")
        asset_id = asset.get("id")
        if not isinstance(asset_id, str) or not asset_id.strip():
            if isinstance(asset.get("index"), int) and not isinstance(asset.get("index"), bool):
                asset_id = str(asset["index"])
            else:
                raise ValueError(f"{scene_id} manifest asset {index} lacks id")
        target = asset.get("repo_path") or asset.get("repo_target_path") or asset.get("target_path")
        if not isinstance(target, str):
            raise ValueError(f"{scene_id} manifest asset {index} lacks repo_path")
        normalized = target.replace("\\", "/")
        parts = PurePosixPath(normalized).parts
        if (
            len(parts) != 5
            or parts[:3] != ("game_assets", "scenes", scene_id)
            or PurePosixPath(normalized).suffix.lower() not in {".png", ".jpg", ".jpeg", ".webp"}
            or not PurePosixPath(normalized).stem.endswith("_NEW")
        ):
            raise ValueError(f"{scene_id} manifest target escapes its scene or is not a *_NEW image: {target}")
        source = asset.get("drive_filename") or asset.get("source_filename") or ""
        description = asset.get("description") or ""
        cells = [
            str(index),
            str(asset_id).replace("|", "\\|").replace("\n", " "),
            parts[3],
            str(source).replace("|", "\\|").replace("\n", " "),
            PurePosixPath(normalized).name,
            str(description).replace("|", "\\|").replace("\n", " "),
        ]
        rows.append("| " + " | ".join(cells) + " |")
    return "\n".join(rows) + "\n"


def _ensure_scene_summary(download_dir: Path, scene_id: str) -> bool:
    """Normalize a native Drive summary, or generate a labelled inventory fallback."""
    manifests = sorted(
        path for path in download_dir.rglob("*.json")
        if path.is_file()
        and path.name.casefold().startswith(scene_id.casefold())
        and "manifest" in path.name.casefold()
    )
    guides = sorted(
        path for path in download_dir.rglob("*.md")
        if path.is_file()
        and path.name.casefold().startswith(scene_id.casefold())
        and ("summary" in path.name.casefold() or "guide" in path.name.casefold())
    )
    if len(manifests) != 1 or guides:
        return False

    manifest_path = manifests[0]
    # gdown exports native Google Docs using their Drive title without a suffix.
    # The scene Summary is therefore present as Markdown text, but is otherwise
    # mistaken for an unmapped media file by the transfer loop.
    native_summaries = sorted(
        path for path in download_dir.rglob("*")
        if path.is_file()
        and path.name.casefold() == f"{scene_id} summary".casefold()
    )
    if len(native_summaries) > 1:
        raise RuntimeError(f"Ambiguous native Drive summaries for {scene_id}: {native_summaries}")
    summary_path = manifest_path.parent / f"{scene_id}_summary.md"
    if native_summaries:
        native_summary = native_summaries[0]
        try:
            content = native_summary.read_text(encoding="utf-8-sig")
        except (OSError, UnicodeError) as exc:
            raise RuntimeError(f"Cannot read native Drive summary for {scene_id}: {exc}") from exc
        if not content.lstrip().startswith("#"):
            raise RuntimeError(
                f"Native Drive summary for {scene_id} is not recognizable Markdown: "
                f"{native_summary.relative_to(download_dir).as_posix()}"
            )
        if summary_path.exists():
            raise RuntimeError(f"Refusing to overwrite existing scene summary: {summary_path}")
        summary_path.write_text(content, encoding="utf-8")
        native_summary.unlink()
        print(
            f"Normalized native Google Drive summary for {scene_id}: "
            f"{native_summary.relative_to(download_dir).as_posix()} -> {summary_path.name}"
        )
        return True

    try:
        data = json.loads(manifest_path.read_text(encoding="utf-8-sig"))
        summary = _manifest_summary_from_data(data, scene_id)
    except (OSError, UnicodeError, json.JSONDecodeError, ValueError) as exc:
        raise RuntimeError(f"Cannot generate inventory guide for {scene_id}: {exc}") from exc
    summary_path.write_text(summary, encoding="utf-8")
    print(
        f"::warning::Drive summary missing for {scene_id}; generated an inventory-only "
        f"guide from {manifest_path.name}. No integration or visual approval was inferred."
    )
    return True


def _gdown(folder_id: str, dest: Path, scene_id: str | None = None,
           folder_is_scene: bool = False) -> int:
    import gdown
    if scene_id is None:
        if folder_is_scene:
            raise ValueError("folder_is_scene requires scene_id")
        result = gdown.download_folder(
            url=f"https://drive.google.com/drive/folders/{folder_id}",
            output=str(dest),
            quiet=False,
            use_cookies=True,
            retries=3,
        )
        return len(result or [])

    # Resolve the selected scene folder from the root listing first. Never ask
    # gdown to recurse the shared root: unrelated scene files can be private or
    # temporarily unavailable and must not break this scene's import.
    import requests
    from bs4 import BeautifulSoup

    session = requests.Session()
    if folder_is_scene:
        matches = [folder_id]
    else:
        response = session.get(
            "https://drive.google.com/embeddedfolderview",
            params={"id": folder_id},
            timeout=60,
        )
        response.raise_for_status()
        soup = BeautifulSoup(response.text, "html.parser")
        matches: list[str] = []
        for link in soup.find_all("a"):
            href = link.get("href", "")
            if not isinstance(href, str):
                continue
            match = re.search(r"/folders/([A-Za-z0-9_-]{20,})", href)
            if match and link.get_text(" ", strip=True) == scene_id:
                matches.append(match.group(1))
        if len(matches) != 1:
            raise RuntimeError(
                f"Expected exactly one Drive folder named {scene_id!r} directly under "
                f"the configured root; found {len(matches)}"
            )

    selected_dir = dest / scene_id
    selected_dir.mkdir(parents=True, exist_ok=True)
    download_error: Exception | None = None
    try:
        result = gdown.download_folder(
            id=matches[0],
            output=str(selected_dir),
            quiet=False,
            use_cookies=True,
            retries=3,
        )
        files = result or []
    except Exception as exc:
        download_error = exc
        files = []

    # gdown cannot retrieve native Google Docs/Sheets as ordinary binary files.
    # Resolve those documents from the selected folder page and export them.
    if scene_id is not None:
        listing = session.get(
            "https://drive.google.com/embeddedfolderview",
            params={"id": matches[0]},
            timeout=60,
        )
        listing.raise_for_status()
        folder_soup = BeautifulSoup(listing.text, "html.parser")
        native_docs: dict[str, str] = {}
        for link in folder_soup.find_all("a"):
            href = link.get("href", "")
            name = link.get_text(" ", strip=True)
            if not isinstance(href, str) or not name:
                continue
            doc_match = re.search(
                r"/(?:document|spreadsheets|presentation)/d/([A-Za-z0-9_-]{20,})",
                href,
            )
            if doc_match and name.casefold().endswith((".json", ".md")):
                native_docs[name] = doc_match.group(1)

        for name, file_id in native_docs.items():
            target = selected_dir / name
            if target.is_file() and target.stat().st_size:
                continue
            export_urls = (
                f"https://docs.google.com/document/d/{file_id}/export?format=txt",
                f"https://docs.google.com/spreadsheets/d/{file_id}/export?format=csv",
            )
            last_error = None
            for export_url in export_urls:
                try:
                    exported = session.get(export_url, timeout=90)
                    exported.raise_for_status()
                    payload = exported.content
                    if not payload or b"<html" in payload[:512].lower():
                        continue
                    if target.suffix.lower() == ".json":
                        json.loads(payload.decode("utf-8-sig"))
                    _write_download_file(target, payload)
                    print(f"Exported native Google document: {name}")
                    break
                except Exception as exc:
                    last_error = exc
            else:
                if last_error is not None:
                    print(f"::warning::Native Google document export failed for {name}: {type(last_error).__name__}: {last_error}")

    # Shared scene folders can retain a shorter historical basename although
    # the folder and manifest use the canonical scene_id. Resolve by role, then
    # validate scene_id and create canonical aliases for downstream consumers.
    manifest_candidates = sorted(
        path for path in selected_dir.rglob("*.json")
        if path.is_file() and "manifest" in path.name.casefold()
    )
    summary_candidates = sorted(
        path for path in selected_dir.rglob("*.md")
        if path.is_file() and ("summary" in path.name.casefold() or "guide" in path.name.casefold())
    )
    layout_candidates = sorted(
        path for path in selected_dir.rglob("*.json")
        if path.is_file() and path.name.casefold().endswith("_layout.json")
    )
    if len(layout_candidates) > 1:
        raise RuntimeError(
            f"Drive scene {scene_id} has ambiguous layout documents: "
            f"{[path.name for path in layout_candidates]}"
        )
    if len(manifest_candidates) == 1 and not summary_candidates:
        _ensure_scene_summary(selected_dir, scene_id)
        summary_candidates = sorted(
            path for path in selected_dir.rglob("*.md")
            if path.is_file() and ("summary" in path.name.casefold() or "guide" in path.name.casefold())
        )
    if len(manifest_candidates) != 1 or len(summary_candidates) != 1:
        detail = f": {download_error}" if download_error is not None else ""
        downloaded_files = sorted(
            path.relative_to(selected_dir).as_posix()
            for path in selected_dir.rglob("*")
            if path.is_file()
        )
        raise RuntimeError(
            f"Drive scene {scene_id} required document pair: expected exactly one manifest and one summary/guide; "
            f"found manifests={[p.name for p in manifest_candidates]}, "
            f"summaries={[p.name for p in summary_candidates]}; "
            f"downloaded files={downloaded_files}{detail}"
        )
    manifest_source = manifest_candidates[0]
    try:
        manifest_data = json.loads(manifest_source.read_text(encoding="utf-8-sig"))
    except (OSError, UnicodeError, json.JSONDecodeError) as exc:
        raise RuntimeError(
            f"Drive scene {scene_id} manifest {manifest_source.name} is not valid JSON: "
            f"{type(exc).__name__}: {exc}"
        ) from exc
    declared_scene = manifest_data.get("scene_id") if isinstance(manifest_data, dict) else None
    if declared_scene != scene_id:
        raise RuntimeError(
            f"Drive scene folder is {scene_id}, but manifest {manifest_source.name} "
            f"declares scene_id={declared_scene!r}; expected {scene_id!r}"
        )
    if scene_id == "S01_growshop" and len(layout_candidates) != 1:
        raise RuntimeError(
            f"Drive scene {scene_id} requires exactly one *_layout.json; "
            f"found {[path.name for path in layout_candidates]}"
        )
    layout_source = layout_candidates[0] if layout_candidates else None
    if layout_source is not None:
        _validate_scene_layout(layout_source, scene_id, manifest_data)
    canonical_docs = [
        (manifest_source, selected_dir / f"{scene_id}_manifest.json"),
        (summary_candidates[0], selected_dir / f"{scene_id}_summary.md"),
    ]
    if layout_source is not None:
        canonical_docs.append((layout_source, selected_dir / f"{scene_id}_layout.json"))
    for source, canonical in canonical_docs:
        if source.resolve() == canonical.resolve():
            continue
        if canonical.exists() and canonical.read_bytes() != source.read_bytes():
            raise RuntimeError(
                f"Cannot normalize Drive document {source.name}: canonical filename "
                f"{canonical.name} already exists with different content"
            )
        if not canonical.exists():
            shutil.copy2(source, canonical)
        if source.resolve() != canonical.resolve() and source == layout_source:
            source.unlink()
        print(f"Resolved scene document basename: {source.name} -> {canonical.name}")
    required_docs = [
        selected_dir / f"{scene_id}_manifest.json",
        selected_dir / f"{scene_id}_summary.md",
    ]
    if scene_id == "S01_growshop":
        required_docs.append(selected_dir / f"{scene_id}_layout.json")
    missing_docs = [str(path) for path in required_docs if not path.is_file() or not path.stat().st_size]
    if missing_docs:
        detail = f": {download_error}" if download_error is not None else ""
        raise RuntimeError(
            f"Drive scene {scene_id} is incomplete after document resolution; "
            f"required document(s) missing: {', '.join(missing_docs)}{detail}"
        )
    return sum(1 for path in selected_dir.rglob("*") if path.is_file())


def _rclone(folder_id: str, dest: Path, scene_id: str | None = None,
            folder_is_scene: bool = False) -> int:
    config = os.environ.get("RCLONE_CONFIG_B64")
    exe = shutil.which("rclone")
    if not config or not exe:
        return 0
    conf = Path.home() / ".config/rclone/rclone.conf"
    conf.parent.mkdir(parents=True, exist_ok=True)
    conf.write_bytes(base64.b64decode(config))
    env = os.environ.copy(); env["RCLONE_CONFIG"] = str(conf)
    remote = os.environ.get("RCLONE_REMOTE", "gdrive")
    target_dir = Path(dest) / scene_id if folder_is_scene and scene_id else Path(dest)
    target_dir.mkdir(parents=True, exist_ok=True)
    command = [exe, "copy", f"{remote}:", str(target_dir), "--drive-root-folder-id", folder_id]
    if scene_id is not None and not folder_is_scene:
        command.extend(["--include", f"{scene_id}/**", "--exclude", "*"])
    run = subprocess.run(command, env=env, text=True, capture_output=True)
    if run.returncode:
        raise RuntimeError(run.stderr[-1200:])
    return sum(1 for p in dest.rglob("*") if p.is_file())


def _download(folder_id: str, dest: Path, scene_id: str | None = None,
              folder_is_scene: bool = False) -> int:
    key = os.getenv("GOOGLE_DRIVE_API_KEY") or os.getenv("GDRIVE_API_KEY")
    service = os.getenv("GOOGLE_SERVICE_ACCOUNT_JSON") or os.getenv("GDRIVE_SERVICE_ACCOUNT_JSON")
    errors = []
    if key or service:
        try:
            n = _drive_api(folder_id, dest, key, service, scene_id, folder_is_scene)
            if n: print(f"Drive API: {n} Datei(en) geladen."); return n
            errors.append("Drive API: Ordner enthält keine Dateien")
        except Exception as exc:
            errors.append(f"Drive API: {type(exc).__name__}: {exc}")
    else:
        print("::warning::Kein Drive-Credential-Secret hinterlegt (GOOGLE_DRIVE_API_KEY oder "
              "GOOGLE_SERVICE_ACCOUNT_JSON). Der anonyme gdown-Download wird von Google für "
              "GitHub-Runner häufig gedrosselt oder blockiert; ein API-Key ist die zuverlässige Variante.")
    if os.getenv("RCLONE_CONFIG_B64"):
        try:
            n = _rclone(folder_id, dest, scene_id, folder_is_scene)
            if n: print(f"rclone: {n} Datei(en) gefunden."); return n
            errors.append("rclone: keine Dateien gefunden")
        except Exception as exc:
            errors.append(f"rclone: {type(exc).__name__}: {exc}")
    try:
        n = _gdown(folder_id, dest, scene_id, folder_is_scene)
        if n: print(f"gdown: {n} Datei(en) geladen."); return n
        errors.append("gdown: keine herunterladbaren Dateien im Drive-Ordner gefunden")
    except Exception as exc:
        errors.append(f"gdown: {type(exc).__name__}: {exc}")
    # Never continue with whatever is already in the repository: an import must come from this download.
    raise RuntimeError("Drive download failed; nothing was imported. " + " | ".join(errors))


def validate_scene_document_pair(manifest_path: Path, summary_path: Path, scene_id: str) -> int:
    """Fail closed unless the JSON asset inventory and Markdown guide describe the same set."""
    try:
        data = json.loads(Path(manifest_path).read_text(encoding="utf-8-sig"))
    except (OSError, UnicodeError, json.JSONDecodeError) as exc:
        raise ValueError(f"Cannot read {scene_id} manifest: {exc}") from exc
    if not isinstance(data, dict):
        raise ValueError(f"{scene_id} manifest root must be a JSON object")
    # This function is called only for the selected scene's required manifest.
    # Never treat an unrelated/legacy mapping document as a valid empty inventory:
    # that previously returned 0 and allowed the transfer to continue misleadingly.
    # The canonical scene_id is mandatory; the legacy "scene" field is never an identifier.
    declared_scene = data.get("scene_id")
    if declared_scene != scene_id:
        raise ValueError(f"{scene_id} manifest has missing or mismatched scene identifier")
    assets = data.get("assets")
    if not isinstance(assets, list) or not assets:
        raise ValueError(f"{scene_id} manifest must contain a non-empty assets array")
    ids, paths = set(), set()
    for index, asset in enumerate(assets, 1):
        if not isinstance(asset, dict): raise ValueError(f"{scene_id} manifest asset {index} must be an object")
        raw_id = asset.get("id")
        if raw_id is None and isinstance(asset.get("index"), int) and not isinstance(asset.get("index"), bool):
            raw_id = str(asset["index"])
        asset_id = raw_id.strip() if isinstance(raw_id, str) and raw_id.strip() else None
        target = asset.get("repo_path") or asset.get("repo_target_path") or asset.get("target_path")
        if not asset_id or not isinstance(target, str):
            raise ValueError(f"{scene_id} manifest asset {index} lacks id/repo_path")
        if asset_id in ids or target in paths: raise ValueError(f"{scene_id} manifest has duplicate id/target: {asset_id}")
        if not target.replace("\\", "/").startswith(f"game_assets/scenes/{scene_id}/"):
            raise ValueError(f"{scene_id} manifest target escapes its scene: {target}")
        ids.add(asset_id); paths.add(target)
    try: guide = Path(summary_path).read_text(encoding="utf-8-sig")
    except (OSError, UnicodeError) as exc: raise ValueError(f"Cannot read {scene_id} guide: {exc}") from exc
    guide_names = set()
    guide_logical = set()
    for line in guide.splitlines():
        if "|" not in line: continue
        for cell in line.split("|"):
            value = cell.strip().strip("`").strip()
            if value.lower().endswith(("_new.png", "_new.jpg", "_new.jpeg", "_new.webp")):
                name = Path(value.replace("\\", "/")).name
                if "--" in name and name.lower().startswith(("scenes--", "sprites--", "audio--", "style_anchors--")):
                    name = name.split("--")[-1]
                guide_names.add(name)
            elif re.fullmatch(r"l\d+_[a-z0-9_]+/[A-Za-z0-9_.-]+", value):
                guide_logical.add(value)
    if guide_names:
        manifest_names = {Path(path).name for path in paths}
        missing, extra = sorted(manifest_names - guide_names), sorted(guide_names - manifest_names)
        if missing or extra:
            raise ValueError(f"{scene_id} inventory mismatch: JSON={len(manifest_names)}, Markdown={len(guide_names)}, missing={missing}, extra={extra}")
    elif guide_logical:
        manifest_logical = set()
        for path in paths:
            parts = PurePosixPath(path.replace("\\", "/")).parts
            if len(parts) >= 5:
                layer = parts[3]
                base = PurePosixPath(parts[-1]).stem.split("__", 1)[0]
                manifest_logical.add(f"{layer}/{base}")
            else:
                manifest_logical.add(PurePosixPath(path.replace("\\", "/")).stem.split("__", 1)[0])
        missing, extra = sorted(manifest_logical - guide_logical), sorted(guide_logical - manifest_logical)
        if missing or extra:
            raise ValueError(f"{scene_id} inventory mismatch: JSON={len(manifest_logical)}, Markdown={len(guide_logical)}, missing={missing}, extra={extra}")
    else:
        manifest_names = {Path(path).name for path in paths}
        raise ValueError(f"{scene_id} inventory mismatch: JSON={len(manifest_names)}, Markdown=0, missing={sorted(manifest_names)}, extra=[]")
    return len(assets)


def _validate_scene_layout(
    layout_path: Path, scene_id: str, manifest_data: dict[str, Any]
) -> dict[str, Any]:
    """Validate a downloaded scene layout against its paired manifest."""
    try:
        layout = json.loads(Path(layout_path).read_text(encoding="utf-8-sig"))
    except (OSError, UnicodeError, json.JSONDecodeError) as exc:
        raise ValueError(f"Cannot read {scene_id} layout {layout_path}: {exc}") from exc
    if not isinstance(layout, dict):
        raise ValueError(f"{scene_id} layout root must be a JSON object")
    if layout.get("scene_id") != scene_id:
        raise ValueError(
            f"{scene_id} layout has mismatched scene_id={layout.get('scene_id')!r}"
        )
    canvas = layout.get("canvas")
    if not isinstance(canvas, dict) or not all(
        isinstance(canvas.get(key), int)
        and not isinstance(canvas.get(key), bool)
        and canvas.get(key) > 0
        for key in ("width", "height")
    ):
        raise ValueError(f"{scene_id} layout canvas requires positive integer width and height")

    resolution = manifest_data.get("reference_resolution")
    if isinstance(resolution, dict) and (
        canvas.get("width") != resolution.get("width")
        or canvas.get("height") != resolution.get("height")
    ):
        raise ValueError(
            f"{scene_id} layout canvas {canvas.get('width')}x{canvas.get('height')} "
            f"differs from manifest reference_resolution "
            f"{resolution.get('width')}x{resolution.get('height')}"
        )
    manifest_scale = manifest_data.get("global_scale")
    if manifest_scale is not None and layout.get("global_scale") != manifest_scale:
        raise ValueError(
            f"{scene_id} layout global_scale {layout.get('global_scale')!r} "
            f"differs from manifest {manifest_scale!r}"
        )

    if scene_id == "S01_growshop":
        for key, expected_type in (
            ("full_layers", dict),
            ("clips", dict),
            ("moving_tracks", list),
            ("slots", list),
        ):
            if not isinstance(layout.get(key), expected_type):
                raise ValueError(
                    f"{scene_id} layout requires {key} as {expected_type.__name__}"
                )
    return layout


def validate_scene_documents_with_repo_fallback(
    manifest_path: Path,
    summary_path: Path,
    repository_scene_dir: str | Path,
    scene_id: str,
) -> tuple[int, bool]:
    """Use the committed guide only when its manifest is byte-identical to the Drive manifest."""
    try:
        return validate_scene_document_pair(manifest_path, summary_path, scene_id), False
    except ValueError as drive_error:
        repository_scene_dir = Path(repository_scene_dir)
        repository_manifest = repository_scene_dir / f"{scene_id}_manifest.json"
        repository_summary = repository_scene_dir / f"{scene_id}_summary.md"
        if not repository_manifest.is_file() or not repository_summary.is_file():
            raise drive_error
        if repository_manifest.read_bytes() != Path(manifest_path).read_bytes():
            raise drive_error
        try:
            inventory_count = validate_scene_document_pair(
                repository_manifest, repository_summary, scene_id
            )
        except ValueError as repository_error:
            raise ValueError(
                f"{drive_error}; committed repository document pair is also invalid: "
                f"{repository_error}"
            ) from repository_error
        shutil.copy2(repository_summary, summary_path)
        return inventory_count, True


def sync_transfer(folder_id: str = FOLDER_ID, root: str | Path = "game_assets",
                  workdir: str | Path = "build/drive-transfer", timestamp: str | None = None,
                  qa_dir: str | Path = "build/asset-qa", scene_id: str | None = None,
                  folder_is_scene: bool = False) -> dict[str, Any]:
    root = Path(root).resolve()
    if scene_id is not None:
        from scene_registry import validate_scene_id
        scene_id = validate_scene_id(scene_id)
    if not root.is_dir():
        raise FileNotFoundError(f"Asset root not found: {root}")
    work = Path(workdir).resolve()
    if work.exists():
        shutil.rmtree(work)
    work.mkdir(parents=True, exist_ok=True)
    # Always enumerate the transfer root and filter by the canonical scene folder.
    # A per-scene folder ID previously pointed at the transfer root, causing gdown
    # to download unrelated scenes and bypass the scene-scoped listing.
    downloaded = (
        _download(folder_id, work, scene_id, folder_is_scene=True)
        if folder_is_scene
        else _download(folder_id, work, scene_id)
    )
    if scene_id is not None:
        _ensure_scene_summary(work, scene_id)
    if downloaded <= 0:
        raise RuntimeError(
            "Drive sync downloaded no files; refusing to import partial or stale transfer contents."
        )
    inventory_count: int | None = None
    if scene_id is not None:
        manifests = [p for p in work.rglob("*.json") if p.is_file() and p.name.lower().startswith(scene_id.lower()) and "manifest" in p.name.lower()]
        guides = [p for p in work.rglob("*.md") if p.is_file() and p.name.lower().startswith(scene_id.lower()) and ("summary" in p.name.lower() or "guide" in p.name.lower())]
        layouts = [p for p in work.rglob(f"{scene_id}_layout.json") if p.is_file()]
        if len(manifests) != 1 or len(guides) != 1 or len(layouts) > 1:
            raise RuntimeError(
                f"Drive transfer for {scene_id} is incomplete or ambiguous: "
                f"manifests={[p.name for p in manifests]}, guides={[p.name for p in guides]}, "
                f"layouts={[p.name for p in layouts]}; refusing import."
            )
        if scene_id == "S01_growshop" and len(layouts) != 1:
            raise RuntimeError(f"Drive transfer for {scene_id} requires exactly one layout JSON.")
        manifest_data = json.loads(manifests[0].read_text(encoding="utf-8-sig"))
        layout_file = layouts[0] if layouts else None
        if layout_file is not None:
            _validate_scene_layout(layout_file, scene_id, manifest_data)
        inventory_count, used_repository_guide = validate_scene_documents_with_repo_fallback(
            manifests[0], guides[0], root / "scenes" / scene_id, scene_id
        )
        if used_repository_guide:
            print(
                f"::warning::Drive summary for {scene_id} was stale; using the committed "
                "repository summary because its manifest is byte-identical to the Drive manifest."
            )
        print(f"Validated {scene_id} inventory: {inventory_count} assets in JSON and Markdown.")
    # Snapshot only after the validated document pair has been selected, so QA
    # captures the exact pair that the importer will consume.
    if scene_id is not None and os.getenv("GITHUB_ACTIONS") == "true":
        snapshot_root = Path(qa_dir) / "scene_source_snapshot" / scene_id
        for source_file in sorted(p for p in work.rglob("*") if p.is_file()):
            relative = source_file.relative_to(work)
            snapshot_file = snapshot_root / relative
            snapshot_file.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(source_file, snapshot_file)
        print(f"Saved validated scene source snapshot for QA: {snapshot_root}")
    stamp = timestamp or dt.datetime.now(dt.timezone.utc).strftime("%Y%m%dT%H%M%SZ")
    manifest_map, batch = _manifest(work, root / "transfer_mapping.json", scene_id)
    repository_mapping_path = root / "transfer_mapping.json"
    if repository_mapping_path.is_file():
        try:
            repository_mapping_data = json.loads(repository_mapping_path.read_text(encoding="utf-8"))
        except (OSError, UnicodeError, json.JSONDecodeError) as exc:
            raise ValueError(f"Cannot read repository transfer mapping: {exc}") from exc
    else:
        repository_mapping_data = {"items": [], "ignored_sources": []}
    ignored_reason_by_name = _ignored_source_reasons(repository_mapping_data, scene_id)
    copied = skipped = unmapped = 0
    changed, errors = False, []
    transfers: list[dict[str, str]] = []
    out_of_scene: list[str] = []
    unmapped_sources: list[str] = []
    ignored_sources: list[dict[str, str]] = []
    for source in sorted(p for p in work.rglob("*") if p.is_file()):
        try:
            ignored_reason = ignored_reason_by_name.get(source.name.casefold())
            if ignored_reason is not None:
                ignored_sources.append({
                    "source": source.relative_to(work).as_posix(),
                    "reason": ignored_reason,
                })
                skipped += 1
                print(f"Explicitly ignored reviewed Drive source: {source.name} ({ignored_reason})")
                continue
            if source.name.lower() == "transfer_mapping.json":
                try:
                    if _merge_repository_mapping(root / "transfer_mapping.json", source, work, scene_id):
                        copied += 1
                        print("Merged Drive transfer_mapping.json into repository mapping.")
                    else:
                        skipped += 1
                except Exception as exc:
                    errors.append(f"{source.name}: mapping merge failed: {type(exc).__name__}: {exc}")
                continue
            elif source.suffix.lower() in LOG_EXTS:
                if scene_id is not None and source.name not in {
                    f"{scene_id}_manifest.json",
                    f"{scene_id}_summary.md",
                    f"{scene_id}_layout.json",
                }:
                    skipped += 1
                    continue
                digest = _sha(source)
                archive_root = root / "_transfer_logs"
                existing_archive = next(
                    (
                        candidate
                        for candidate in archive_root.glob(f"*/{source.name}")
                        if candidate.is_file() and _sha(candidate) == digest
                    ),
                    None,
                )
                if existing_archive is not None:
                    skipped += 1
                    print(
                        "Transfer log unchanged; existing archive retained: "
                        f"{existing_archive.relative_to(root).as_posix()}"
                    )
                    continue
                target = transfer_target_path(source.name, root, batch_name=batch, timestamp=stamp)
            elif (mapped_target := resolve_transfer_target(manifest_map, source)) is not None:
                target = transfer_target_path(mapped_target, root, batch_name=batch, timestamp=stamp)
                if target.is_relative_to(root / "_transfer_logs") or target.is_relative_to(root / "_inbox_unmapped"):
                    raise ValueError("Mapped asset destination cannot be a log or unmapped inbox path")
                if not target.stem.endswith("_NEW"):
                    raise ValueError("Mapped media filename must follow the *_NEW input schema")
                if scene_id is not None and not target.resolve().is_relative_to((root / "scenes" / scene_id).resolve()):
                    out_of_scene.append(source.name)
                    skipped += 1
                    continue
            else:
                if scene_id is not None:
                    source_name = source.name
                    scene_prefix = f"scenes--{scene_id}--".casefold()
                    if source_name.casefold().startswith(scene_prefix):
                        target = transfer_target_path(source_name, root, batch_name=batch, timestamp=stamp)
                        if not target.resolve().is_relative_to((root / "scenes" / scene_id).resolve()):
                            out_of_scene.append(source.relative_to(work).as_posix())
                            skipped += 1
                            continue
                    else:
                        unmapped_sources.append(source.relative_to(work).as_posix())
                        skipped += 1
                        continue
                else:
                    source_name = source.name if "--" in source.name else source.relative_to(work).as_posix()
                    target = transfer_target_path(source_name, root, batch_name=batch, timestamp=stamp)
            target.parent.mkdir(parents=True, exist_ok=True)
            if target.exists() and _sha(target) == _sha(source):
                skipped += 1
                status = "unchanged"
            else:
                shutil.copy2(source, target)
                copied += 1
                status = "copied"
                if target.suffix.lower() in ASSET_EXTS:
                    changed = True
                print(f"Imported: {source.name} -> {target.relative_to(root).as_posix()}")
            if target.suffix.lower() in ASSET_EXTS:
                transfers.append({
                    "source": source.name,
                    "target": target.relative_to(root).as_posix(),
                    "status": status,
                })
            if target.is_relative_to(root / "_inbox_unmapped"):
                unmapped += 1
            else:
                stale = root / "_inbox_unmapped" / source.name
                if stale.is_file() and _sha(stale) == _sha(source):
                    stale.unlink()
        except Exception as exc:
            errors.append(f"{source.name}: {type(exc).__name__}: {exc}")
    # A scene-scoped run must not ingest or review unrelated transfer files.
    unmapped_images = _make_unmapped_review(root, Path(qa_dir)) if scene_id is None else 0
    scene_report: dict[str, Any] | None = None
    if scene_id is not None:
        scene_report = {
            "schema_version": 1,
            "scene_id": scene_id,
            "downloaded": downloaded,
            "manifest_asset_count": inventory_count,
            "layout_file": layout_file.name if layout_file is not None else None,
            "transfers": transfers,
            "out_of_scene_sources": sorted(out_of_scene),
            "unmapped_sources": sorted(unmapped_sources),
            "ignored_sources": sorted(ignored_sources, key=lambda item: item["source"]),
            "errors": errors,
        }
        report_dir = Path(qa_dir)
        report_dir.mkdir(parents=True, exist_ok=True)
        (report_dir / "scene_sync_report.json").write_text(
            json.dumps(scene_report, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
        )
        if unmapped_sources:
            shown = ", ".join(sorted(unmapped_sources)[:20])
            print(f"::warning::{len(unmapped_sources)} Drive-Datei(en) ohne Zuordnung wurden im Szenenlauf "
                  f"übersprungen (nicht importiert): {shown}")
    output = os.getenv("GITHUB_OUTPUT")
    if output:
        with open(output, "a", encoding="utf-8") as f:
            f.write(f"changed={'true' if changed else 'false'}\ndownloaded={downloaded}\ncopied={copied}\nunmapped={unmapped_images}\n")
    for message in errors:
        print(f"::warning::Transferdatei übersprungen: {message}")
    print(f"Drive transfer complete: downloaded={downloaded}, copied={copied}, unchanged={skipped}, "
          f"unmapped_images={unmapped_images}, errors={len(errors)}")
    result = {"downloaded": downloaded, "copied": copied, "unchanged": skipped,
              "changed_assets": changed, "unmapped_images": unmapped_images, "errors": errors}
    if scene_report is not None:
        result["scene_report"] = scene_report
    return result


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--folder-id", default=FOLDER_ID)
    parser.add_argument("--root", default="game_assets")
    parser.add_argument("--workdir", default="build/drive-transfer")
    parser.add_argument("--qa-dir", default="build/asset-qa")
    parser.add_argument("--scene-id", default=None, help="Only import files mapped to this registered scene")
    parser.add_argument("--folder-is-scene", action="store_true", help="The supplied folder ID is the selected scene folder itself, not the shared parent folder")
    args = parser.parse_args()
    try:
        result = sync_transfer(args.folder_id, args.root, args.workdir, qa_dir=args.qa_dir, scene_id=args.scene_id, folder_is_scene=args.folder_is_scene)
        scene_report = result.get("scene_report") or {}
        unmapped = scene_report.get("unmapped_sources") or []
        out_of_scene = scene_report.get("out_of_scene_sources") or []
        if args.scene_id and (unmapped or out_of_scene):
            mapped_count = len(scene_report.get("transfers") or [])
            expected_count = scene_report.get("manifest_asset_count")
            details = []
            if expected_count is not None:
                details.append(f"{expected_count} manifest asset entries")
            details.append(f"{mapped_count} mapped image files")
            if unmapped:
                details.append(f"{len(unmapped)} unmapped Drive files")
            if out_of_scene:
                details.append(f"{len(out_of_scene)} files mapped outside the selected scene")
            print(
                f"::error::Scene {args.scene_id} transfer is incomplete: "
                + ", ".join(details)
                + "."
            )
            for source in unmapped:
                print(f"Unmapped Drive file: {source}")
            for source in out_of_scene:
                print(f"Out-of-scene Drive image: {source}")
            return 1
        return 1 if result.get("errors") else 0
    except Exception as exc:
        print(f"::error::Drive-Transfer-Sync fehlgeschlagen: {type(exc).__name__}: {exc}")
        if os.getenv("GITHUB_OUTPUT"):
            with open(os.environ["GITHUB_OUTPUT"], "a", encoding="utf-8") as f:
                f.write("changed=false\ndownloaded=0\ncopied=0\n")
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
