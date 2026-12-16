#!/usr/bin/env python3
"""Validate a scene's Drive inventory before downloading directly into game_assets."""
from __future__ import annotations

import argparse
from concurrent.futures import ThreadPoolExecutor
from html.parser import HTMLParser
import json
import os
from pathlib import Path, PurePosixPath
import re
from typing import Any

from scene_registry import validate_scene_id
from sync_drive_transfer import _iter_drive_files, validate_scene_document_pair

IMAGE_EXTENSIONS = {".png", ".jpg", ".jpeg", ".webp"}
TEXT_DOCUMENT_EXTENSIONS = {".json", ".md"}
_PUBLIC_FOLDER_UA = (
    "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) "
    "AppleWebKit/537.36 (KHTML, like Gecko) Chrome/98.0.4758.102 Safari/537.36"
)


class _EmbeddedDriveLinkParser(HTMLParser):
    def __init__(self) -> None:
        super().__init__()
        self._href: str | None = None
        self._text: list[str] = []
        self.links: list[tuple[str, str]] = []

    def handle_starttag(self, tag: str, attrs: list[tuple[str, str | None]]) -> None:
        if tag == "a":
            self._href = dict(attrs).get("href") or ""
            self._text = []

    def handle_data(self, data: str) -> None:
        if self._href is not None:
            self._text.append(data)

    def handle_endtag(self, tag: str) -> None:
        if tag == "a" and self._href is not None:
            self.links.append((self._href, "".join(self._text).strip()))
            self._href = None


def _parse_public_drive_folder(session: Any, folder_id: str) -> list[tuple[str, str, str]]:
    """Return [(kind, id, name), ...] from Drive's public embeddedfolderview HTML."""
    response = session.get(
        "https://drive.google.com/embeddedfolderview",
        params={"id": folder_id},
        headers={"User-Agent": _PUBLIC_FOLDER_UA},
        timeout=60,
    )
    response.raise_for_status()
    parser = _EmbeddedDriveLinkParser()
    parser.feed(response.text)
    entries: list[tuple[str, str, str]] = []
    for href, name in parser.links:
        if not name:
            continue
        folder_match = re.match(
            r"https://drive\.google\.com/drive/folders/([-\w]{10,})",
            href,
        )
        if folder_match:
            entries.append(("folder", folder_match.group(1), name))
            continue
        file_match = re.match(
            r"https://drive\.google\.com/file/d/([-\w]{10,})/view",
            href,
        )
        if file_match:
            entries.append(("file", file_match.group(1), name))
            continue
        docs_match = re.match(
            r"https://docs\.google\.com/(\w+)/d/([-\w]{10,})/",
            href,
        )
        if docs_match:
            doc_kind, doc_id = docs_match.groups()
            entries.append((f"gdoc:{doc_kind}", doc_id, name))
    return entries


def _list_public_drive_folder_tree(
    session: Any,
    scene_folder_id: str,
    scene_id: str,
) -> list[tuple[str, PurePosixPath]]:
    """Recursively list one public Drive scene folder via embeddedfolderview, preserving Google Docs."""
    remote: list[tuple[str, PurePosixPath]] = []
    pending: list[tuple[str, PurePosixPath]] = [(scene_folder_id, PurePosixPath(scene_id))]
    while pending:
        current_id, prefix = pending.pop()
        for kind, entry_id, name in _parse_public_drive_folder(session, current_id):
            if name in {"", ".", ".."} or "/" in name or "\\" in name:
                raise ValueError(f"unsafe Drive name in folder {current_id}: {name!r}")
            relative = prefix / name
            if kind == "folder":
                pending.append((entry_id, relative))
            elif kind == "gdoc:document":
                remote.append((f"gdoc:{entry_id}", relative))
            else:
                remote.append((f"gdown:{entry_id}", relative))
    return remote


def _credentials() -> tuple[str | None, str | None]:
    api_key = os.getenv("GOOGLE_DRIVE_API_KEY") or os.getenv("GDRIVE_API_KEY")
    service_json = os.getenv("GOOGLE_SERVICE_ACCOUNT_JSON") or os.getenv("GDRIVE_SERVICE_ACCOUNT_JSON")
    token = None
    if service_json:
        from google.auth.transport.requests import Request
        from google.oauth2.service_account import Credentials
        credentials = Credentials.from_service_account_info(
            json.loads(service_json), scopes=["https://www.googleapis.com/auth/drive.readonly"])
        credentials.refresh(Request())
        token = credentials.token
    return token, api_key


def _download(session: Any, file_id: str, token: str | None, api_key: str | None) -> bytes:
    response = session.get(
        f"https://www.googleapis.com/drive/v3/files/{file_id}",
        params={"alt": "media", **({"key": api_key} if api_key and not token else {})},
        headers={"Authorization": f"Bearer {token}"} if token else {},
        timeout=180,
    )
    response.raise_for_status()
    return response.content


def _export_google_doc_text(
    session: Any,
    file_id: str,
    token: str | None = None,
    api_key: str | None = None,
) -> bytes:
    """Export a native Google Docs file as plain UTF-8 text (BOM-stripped)."""
    if token or api_key:
        response = session.get(
            f"https://www.googleapis.com/drive/v3/files/{file_id}/export",
            params={"mimeType": "text/plain", **({"key": api_key} if api_key and not token else {})},
            headers={"Authorization": f"Bearer {token}"} if token else {},
            timeout=180,
        )
    else:
        response = session.get(
            f"https://docs.google.com/document/d/{file_id}/export",
            params={"format": "txt"},
            timeout=180,
        )
    response.raise_for_status()
    content_type = str(response.headers.get("Content-Type", "")).casefold()
    payload = response.content.removeprefix(b"\xef\xbb\xbf")
    head = payload.lstrip()[:64].lower()
    if (
        not payload.strip()
        or "text/html" in content_type
        or head.startswith((b"<!doctype html", b"<html"))
    ):
        raise RuntimeError(
            f"Google Docs plain-text export for {file_id} did not return text "
            f"(content_type={content_type or 'unknown'})"
        )
    return payload


def _source_name(asset: dict[str, Any]) -> str | None:
    for key in ("source_filename", "source_file", "file_name", "filename"):
        value = asset.get(key)
        if isinstance(value, str) and value.strip():
            return PurePosixPath(value.replace("\\", "/")).name
    return None


def _remove_stale_extension_siblings(destination: Path) -> None:
    """Remove obsolete same-stem *_NEW siblings with another image extension to prevent ambiguity."""
    if not destination.parent.is_dir() or destination.suffix.lower() not in IMAGE_EXTENSIONS:
        return
    stem_cf = destination.stem.casefold()
    for sibling in destination.parent.iterdir():
        if (
            sibling.is_file()
            and sibling != destination
            and sibling.stem.casefold() == stem_cf
            and sibling.suffix.lower() in IMAGE_EXTENSIONS
        ):
            sibling.unlink()


def _write_atomic_bytes(destination: Path, payload: bytes) -> tuple[bytes, bool]:
    _remove_stale_extension_siblings(destination)
    if destination.is_file() and destination.read_bytes() == payload:
        return payload, False
    temporary = destination.with_name(destination.name + ".drive-download")
    temporary.write_bytes(payload)
    temporary.replace(destination)
    return payload, True


def _list_gdown_scene_files(session: Any, folder_id: str, scene_id: str, root: Path) -> list[tuple[str, PurePosixPath]]:
    """Resolve the selected scene folder, then recurse only inside that folder.

    A recursive listing of the whole Drive tree lets an inaccessible file in an
    unrelated scene abort this scene's run. Inspect the root one level deep,
    then ask gdown to inventory only the selected scene folder — falling back
    to embeddedfolderview recursion when gdown chokes on native Google Docs.
    """
    import gdown
    from bs4 import BeautifulSoup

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

    try:
        listed = gdown.download_folder(
            id=matches[0],
            output=str(root / scene_id),
            quiet=False,
            use_cookies=True,
            retries=3,
            skip_download=True,
        )
    except Exception as exc:
        if type(exc).__name__ == "FileURLRetrievalError":
            return _list_public_drive_folder_tree(session, matches[0], scene_id)
        raise

    remote: list[tuple[str, PurePosixPath]] = []
    for item in listed or []:
        relative = PurePosixPath(item.path.replace("\\", "/"))
        if relative.is_absolute() or any(part in {"", ".", ".."} for part in relative.parts):
            raise ValueError(f"Unsafe path returned by Google Drive inventory: {item.path!r}")
        remote.append((f"gdown:{item.id}", PurePosixPath(scene_id) / relative))
    return remote


def sync_scene(folder_id: str, root: Path, scene_id: str, *, download_images: bool = True) -> dict[str, Any]:
    import requests

    scene_id = validate_scene_id(scene_id)
    root = root.resolve()
    scene_dir = root / "scenes" / scene_id
    token, api_key = _credentials()
    session = requests.Session()
    use_gdown = not token and not api_key
    if use_gdown:
        remote = _list_gdown_scene_files(session, folder_id, scene_id, root)
        if not remote:
            raise FileNotFoundError(f"Drive folder contains no files in scene folder {scene_id!r}")
    else:
        remote = list(_iter_drive_files(session, folder_id, token, api_key, scene_id))

    def download_to_path(file_id: str, destination: Path, *, http_session: Any = None) -> tuple[bytes, bool]:
        destination.parent.mkdir(parents=True, exist_ok=True)
        active_session = http_session or session
        is_text_doc = destination.suffix.lower() in TEXT_DOCUMENT_EXTENSIONS
        if file_id.startswith("gdoc:"):
            raw_id = file_id.removeprefix("gdoc:")
            if not is_text_doc:
                raise RuntimeError(
                    f"Google Doc {destination.name} ({raw_id}) cannot be downloaded as a binary image"
                )
            payload = _export_google_doc_text(active_session, raw_id)
            print(
                f"::notice::Exported Google Doc {destination.name} ({raw_id}) "
                "as plain text via Docs export."
            )
            return _write_atomic_bytes(destination, payload)
        if not file_id.startswith("gdown:"):
            try:
                payload = _download(active_session, file_id, token, api_key)
            except Exception as exc:
                status_code = getattr(getattr(exc, "response", None), "status_code", None)
                if is_text_doc and status_code == 403:
                    try:
                        payload = _export_google_doc_text(active_session, file_id, token, api_key)
                    except Exception:
                        raise exc
                    print(
                        f"::notice::Exported Google Doc {destination.name} ({file_id}) "
                        "as plain text via Drive export."
                    )
                else:
                    raise
            return _write_atomic_bytes(destination, payload)
        import gdown
        raw_id = file_id.removeprefix("gdown:")
        temporary = destination.with_name(destination.name + ".gdown-download")
        try:
            result = gdown.download(
                url=f"https://drive.google.com/uc?id={raw_id}",
                output=str(temporary), quiet=False, use_cookies=True, retries=3,
            )
            if not result or not temporary.is_file() or temporary.stat().st_size == 0:
                temporary.unlink(missing_ok=True)
                raise RuntimeError(f"gdown failed to download {file_id} to {destination}")
            payload = temporary.read_bytes()
            temporary.unlink(missing_ok=True)
        except Exception as exc:
            temporary.unlink(missing_ok=True)
            if is_text_doc:
                try:
                    payload = _export_google_doc_text(active_session, raw_id)
                except Exception:
                    raise exc
                print(
                    f"::notice::Exported Google Doc {destination.name} ({raw_id}) "
                    "as plain text via Docs export fallback."
                )
            else:
                raise
        return _write_atomic_bytes(destination, payload)

    by_name: dict[str, list[tuple[str, PurePosixPath]]] = {}
    for file_id, relative in remote:
        by_name.setdefault(relative.name.casefold(), []).append((file_id, relative))

    manifest_name = f"{scene_id}_manifest.json"
    summary_name = f"{scene_id}_summary.md"
    manifests = by_name.get(manifest_name.casefold(), [])
    summaries = by_name.get(summary_name.casefold(), [])
    if len(manifests) != 1 or len(summaries) != 1:
        raise RuntimeError(
            f"Expected exactly one {manifest_name} and {summary_name} in Drive; "
            f"found manifests={len(manifests)}, summaries={len(summaries)}")
    scene_dir.mkdir(parents=True, exist_ok=True)

    # Documents are fetched first and placed at their permanent scene location.
    manifest_path = scene_dir / manifest_name
    summary_path = scene_dir / summary_name
    manifest_bytes, _ = download_to_path(manifests[0][0], manifest_path)
    summary_bytes, _ = download_to_path(summaries[0][0], summary_path)

    try:
        manifest = json.loads(manifest_bytes.decode("utf-8-sig"))
    except (UnicodeError, json.JSONDecodeError) as exc:
        raise ValueError(f"Invalid scene manifest {manifest_name}: {exc}") from exc
    if not isinstance(manifest, dict) or manifest.get("scene_id") != scene_id:
        raise ValueError(f"{manifest_name} must declare canonical scene_id={scene_id!r}")
    assets = manifest.get("assets")
    if not isinstance(assets, list) or not assets:
        raise ValueError(f"{manifest_name} must contain a non-empty assets array")

    # Count and document parity are checked before a single image is downloaded.
    inventory_count = validate_scene_document_pair(manifest_path, summary_path, scene_id)
    remote_images = [
        (file_id, relative) for file_id, relative in remote
        if relative.suffix.lower() in IMAGE_EXTENSIONS
    ]
    if len(remote_images) != len(assets):
        raise ValueError(
            f"Drive/manifest image count mismatch for {scene_id}: "
            f"Drive={len(remote_images)}, JSON={len(assets)}; no images downloaded")

    numeric = sorted(
        (item for item in remote_images if item[1].stem.isdigit()),
        key=lambda item: int(item[1].stem))
    mapping: dict[str, tuple[str, PurePosixPath]] = {}
    remote_by_stem: dict[str, list[tuple[str, PurePosixPath]]] = {}
    for file_id, relative in remote_images:
        key = relative.name.casefold()
        if key in mapping and mapping[key][0] != file_id:
            raise ValueError(f"Ambiguous duplicate Drive image basename: {relative.name}")
        mapping[key] = (file_id, relative)
        remote_by_stem.setdefault(relative.stem.casefold(), []).append((file_id, relative))

    # Repository transfer_mapping.json remains the authoritative source-name map.
    # Index both the complete target path and its basename so harmless differences
    # in folder prefixes or source extensions do not break a declared mapping.
    mapped_sources: dict[str, str] = {}
    mapped_sources_by_basename: dict[str, str] = {}
    mapping_path = root / "transfer_mapping.json"
    if mapping_path.is_file():
        try:
            mapping_data = json.loads(mapping_path.read_text(encoding="utf-8"))
        except (OSError, UnicodeError, json.JSONDecodeError) as exc:
            raise ValueError(f"Cannot read repository transfer mapping: {exc}") from exc
        if not isinstance(mapping_data, dict):
            raise ValueError("Repository transfer mapping root must be a JSON object")
        for key in ("items", "files", "assets", "entries"):
            entries = mapping_data.get(key)
            if not isinstance(entries, list):
                continue
            for entry in entries:
                if not isinstance(entry, dict):
                    continue
                source_name = (entry.get("source_filename") or entry.get("file_name")
                               or entry.get("filename") or entry.get("name"))
                mapped_target = (entry.get("repo_target_path") or entry.get("target_path")
                                 or entry.get("repo_path") or entry.get("path"))
                if not isinstance(source_name, str) or not isinstance(mapped_target, str):
                    continue
                normalized_target = PurePosixPath(mapped_target.replace("\\", "/"))
                if (len(normalized_target.parts) >= 5
                        and normalized_target.parts[:3] == ("game_assets", "scenes", scene_id)):
                    source_basename = PurePosixPath(source_name.replace("\\", "/")).name
                    mapped_sources[normalized_target.with_suffix("").as_posix().casefold()] = source_basename
                    basename_key = normalized_target.stem.casefold()
                    previous = mapped_sources_by_basename.get(basename_key)
                    if previous is not None and previous.casefold() != source_basename.casefold():
                        raise ValueError(
                            f"Repository transfer mapping has conflicting source filenames "
                            f"for target basename {normalized_target.name}: {previous}, {source_basename}")
                    mapped_sources_by_basename[basename_key] = source_basename
    assignments: list[tuple[str, PurePosixPath, Path]] = []
    used: set[str] = set()
    unmapped_assets: list[dict[str, object]] = []
    for asset in assets:
        if not isinstance(asset, dict):
            raise ValueError("Manifest assets must all be JSON objects")
        target_value = asset.get("repo_target_path") or asset.get("repo_path") or asset.get("target_path")
        if not isinstance(target_value, str):
            raise ValueError(f"Asset {asset.get('id', '?')} has no repo target path")
        target = PurePosixPath(target_value.replace("\\", "/"))
        if (target.is_absolute() or any(p in {"", ".", ".."} for p in target.parts)
                or len(target.parts) != 5
                or target.parts[:3] != ("game_assets", "scenes", scene_id)
                or target.suffix.lower() not in IMAGE_EXTENSIONS
                or not target.stem.endswith("_NEW")):
            raise ValueError(f"Unsafe/non-canonical scene target: {target_value}")

        source = _source_name(asset)
        if source is None:
            source = mapped_sources.get(target.with_suffix("").as_posix().casefold())
        if source is None:
            source = mapped_sources_by_basename.get(target.stem.casefold())
        match = mapping.get(source.casefold()) if source else None
        if match is None and source:
            source_stem_matches = remote_by_stem.get(PurePosixPath(source).stem.casefold(), [])
            if len(source_stem_matches) == 1:
                match = source_stem_matches[0]
            elif len(source_stem_matches) > 1:
                raise ValueError(
                    f"Ambiguous Drive source stem for asset {asset.get('id', target.name)}: "
                    f"source={source!r}, candidates={[item[1].as_posix() for item in source_stem_matches]}")
        if match is None:
            match = mapping.get(target.name.casefold())
        if match is None:
            target_stem_matches = remote_by_stem.get(target.stem.casefold(), [])
            if len(target_stem_matches) == 1:
                match = target_stem_matches[0]
        if match is None and isinstance(asset.get("index"), int) and numeric:
            index = asset["index"]
            if 1 <= index <= len(numeric):
                match = numeric[index - 1]
        if match is None:
            mapping_candidates = [
                {"target": key, "source": value}
                for key, value in mapped_sources.items()
                if PurePosixPath(key).stem.casefold() == target.stem.casefold()
            ]
            drive_candidates = [
                relative.as_posix()
                for _, relative in remote_images
                if relative.stem.casefold() == target.stem.casefold()
                or (source and relative.stem.casefold() == PurePosixPath(source).stem.casefold())
            ]
            unmapped_assets.append({
                "asset_id": asset.get("id", target.name),
                "target": target.as_posix(),
                "declared_source": source,
                "matching_repository_mappings": mapping_candidates,
                "matching_drive_candidates": drive_candidates[:20],
            })
            continue
        file_id, relative = match
        if file_id in used:
            raise ValueError(f"Drive image {relative} is mapped more than once")
        used.add(file_id)
        destination = root / Path(*target.parts[1:])
        if destination.suffix.lower() != relative.suffix.lower():
            destination = destination.with_suffix(relative.suffix.lower())
        if not destination.resolve().is_relative_to(scene_dir.resolve()):
            raise ValueError(f"Image target escapes scene directory: {destination}")
        assignments.append((file_id, relative, destination))

    unused = [relative.as_posix() for file_id, relative in remote_images if file_id not in used]
    if unmapped_assets:
        raise ValueError(
            f"Cannot map Drive image to manifest asset(s) for {scene_id}: "
            f"unmapped_manifest_assets={json.dumps(unmapped_assets, ensure_ascii=False)}; "
            f"unassigned_drive_images={unused}; "
            "correct source_filename/transfer_mapping.json; no image was downloaded.")
    if unused:
        raise ValueError(f"Unmapped Drive image(s) for {scene_id}: {unused}; no images downloaded")

    downloaded = 0
    if download_images and assignments:
        workers = min(3 if use_gdown else 4, len(assignments))

        def _fetch_one(entry: tuple[str, PurePosixPath, Path]) -> tuple[tuple[str, PurePosixPath, Path], bool, Exception | None]:
            file_id, _rel, destination = entry
            try:
                local_session = requests.Session() if workers > 1 and not use_gdown else session
                try:
                    _, changed = download_to_path(file_id, destination, http_session=local_session)
                finally:
                    if local_session is not session:
                        local_session.close()
                return entry, changed, None
            except Exception as exc:
                return entry, False, exc

        if workers > 1:
            with ThreadPoolExecutor(max_workers=workers) as pool:
                results = list(pool.map(_fetch_one, assignments))
        else:
            results = [_fetch_one(entry) for entry in assignments]

        for entry, changed, error in results:
            if error is not None:
                # Retry sequentially once to handle transient Drive/gdown rate-limits.
                file_id, _rel, destination = entry
                _, changed = download_to_path(file_id, destination)
            if changed:
                downloaded += 1

    report = {
        "scene_id": scene_id,
        "drive_image_count": len(remote_images),
        "manifest_asset_count": len(assets),
        "validated_inventory_count": inventory_count,
        "downloaded_images": downloaded,
        "images_downloaded": download_images,
        "scene_directory": scene_dir.as_posix(),
        "documents": [manifest_path.as_posix(), summary_path.as_posix()],
        "images": [destination.relative_to(root).as_posix() for _, _, destination in assignments],
    }
    print(json.dumps(report, ensure_ascii=False, indent=2))
    return report


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--folder-id", required=True)
    parser.add_argument("--root", default="game_assets")
    parser.add_argument("--scene-id", required=True)
    parser.add_argument("--report", default="build/scene_direct_sync_report.json")
    parser.add_argument(
        "--documents-only",
        action="store_true",
        help="Validate the complete Drive image inventory and mappings without downloading image files.",
    )
    args = parser.parse_args()
    try:
        report = sync_scene(
            args.folder_id, Path(args.root), args.scene_id,
            download_images=not args.documents_only,
        )
        output = Path(args.report)
        output.parent.mkdir(parents=True, exist_ok=True)
        output.write_text(json.dumps(report, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
        return 0
    except Exception as exc:
        output = Path(args.report)
        output.parent.mkdir(parents=True, exist_ok=True)
        error = {
            "type": type(exc).__name__,
            "message": str(exc),
        }
        if type(exc).__name__ == "FileURLRetrievalError":
            error["remediation"] = (
                "Cookie-enabled gdown could not retrieve this file after retries. "
                "Inspect the Google response and retry after a cooldown; this "
                "exception alone does not establish a sharing-permission failure."
            )
        failure_report = {
            "schema_version": 1,
            "status": "failed",
            "scene_id": args.scene_id,
            "folder_id": args.folder_id,
            "download_images": not args.documents_only,
            "error": error,
        }
        output.write_text(
            json.dumps(failure_report, ensure_ascii=False, indent=2) + "\n",
            encoding="utf-8",
        )
        print(f"Direct scene sync failed: {type(exc).__name__}: {exc}")
        if error.get("remediation"):
            print(f"Direct sync remediation: {error['remediation']}")
        print(f"Direct scene sync diagnostic report: {output}")
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
