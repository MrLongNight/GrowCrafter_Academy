#!/usr/bin/env python3
"""Build and synchronize a compact, current Gemini context snapshot to Google Drive."""
# Commit metadata is retrieved through the GitHub API; checkout remains shallow.
# A missing Drive credential intentionally leaves a measurable local size-check run.
from __future__ import annotations

import hashlib
import json
import os
import subprocess
import sys
import zipfile
from pathlib import Path, PurePosixPath
from typing import Any
from urllib.request import Request as UrlRequest, urlopen

MAX_ARCHIVE_BYTES = 99_900_000
MANAGED_BY = "growcrafter-gemini-context-sync"
DRIVE_API = "https://www.googleapis.com/drive/v3"
TEXT_SUFFIXES = {
    ".dart", ".py", ".yml", ".yaml", ".json", ".md", ".txt", ".toml",
    ".xml", ".gradle", ".properties", ".sh", ".kt", ".java", ".swift",
    ".html", ".css", ".js", ".ts", ".sql", ".arb", ".lock", ".cfg", ".csv",
}
ROOT_FILES = {
    "README.md", "CHANGELOG.md", "agents.md", "pubspec.yaml", "pubspec.lock",
    "analysis_options.yaml", "Makefile", "Gemfile", "Podfile",
}
ALLOWED_ROOT_DIRS = {
    ".github", "docs", "lib", "tool", "tools", "test", "test_journeys",
    "integration_test", "android", "ios", "web", "assets", "game_assets",
}
DENIED_PARTS = {
    ".git", ".dart_tool", "build", "node_modules", ".idea", ".gradle",
    "coverage", "_transfer_logs", "_inbox_unmapped",
}
DENIED_SUFFIXES = {
    ".png", ".jpg", ".jpeg", ".webp", ".gif", ".bmp", ".tif", ".tiff",
    ".psd", ".ai", ".svgz", ".mp3", ".wav", ".ogg", ".m4a", ".flac",
    ".mp4", ".mov", ".zip", ".7z", ".rar", ".apk", ".aab", ".so",
    ".dylib", ".dll", ".exe", ".class", ".jar", ".keystore", ".p12",
    ".pem", ".pfx",
}


def is_candidate(raw_path: str) -> bool:
    path = PurePosixPath(raw_path)
    if path.is_absolute() or ".." in path.parts or not path.parts:
        return False
    if any(part in DENIED_PARTS for part in path.parts):
        return False
    name = path.name
    lowered = name.casefold()
    if lowered.startswith(".env") or "secret" in lowered or "credential" in lowered or lowered in {
        "credentials.json", "service-account.json", "id_rsa", "id_ed25519",
        "secrets.yaml", "secrets.yml", "key.properties", "local.properties", ".npmrc", ".pypirc",
    }:
        return False
    if path.suffix.casefold() in DENIED_SUFFIXES:
        return False
    if len(path.parts) == 1:
        return name in ROOT_FILES
    if path.parts[0] not in ALLOWED_ROOT_DIRS:
        return False
    # game_assets can be very large: retain only textual manifests and docs.
    if path.parts[0] == "game_assets" and path.suffix.casefold() not in {
        ".json", ".md", ".yaml", ".yml", ".txt",
    }:
        return False
    return path.suffix.casefold() in TEXT_SUFFIXES or name in {
        "Dockerfile", "Makefile", "Podfile", "Gemfile",
    }


def tracked_files(repository: Path) -> list[Path]:
    result = subprocess.run(
        ["git", "ls-files", "-z"], cwd=repository, check=True,
        capture_output=True,
    )
    paths = [
        repository / raw.decode("utf-8")
        for raw in result.stdout.split(b"\0") if raw
        and is_candidate(raw.decode("utf-8"))
    ]
    return sorted(path for path in paths if path.is_file())


def fetch_git_history(token: str, limit: int = 500) -> str:
    """Fetch recent commit metadata through the GitHub API without deepening checkout."""
    if not token:
        raise RuntimeError("GITHUB_TOKEN is required to include commit history.")
    commits: list[dict[str, Any]] = []
    page = 1
    while len(commits) < limit:
        page_size = min(100, limit - len(commits))
        request = UrlRequest(
            "https://api.github.com/repos/MrLongNight/GrowCrafter_Academy/commits"
            f"?per_page={page_size}&page={page}",
            headers={
                "Accept": "application/vnd.github+json",
                "Authorization": f"Bearer {token}",
                "X-GitHub-Api-Version": "2022-11-28",
                "User-Agent": "GrowCrafter-Gemini-Context-Sync",
            },
        )
        with urlopen(request, timeout=30) as response:
            batch = json.loads(response.read().decode("utf-8"))
        if not batch:
            break
        commits.extend(batch)
        if len(batch) < page_size:
            break
        page += 1
    lines = [
        "# Git-Commit-Historie",
        "",
        f"Enthalten sind die letzten {len(commits)} Commits (maximal {limit}).",
        "Quelle: GitHub-Commit-API; keine Diffs und keine Autor-E-Mail-Adressen.",
        "",
    ]
    for item in commits:
        details = item.get("commit", {})
        author = details.get("author") or {}
        date = (author.get("date") or "Datum unbekannt")[:10]
        message = (details.get("message") or "(ohne Commit-Nachricht)").splitlines()[0]
        message = message.replace("|", "\\|").strip()
        sha = item.get("sha", "")[:12]
        url = item.get("html_url", "")
        lines.append(f"- {date} · {sha} · {message} ([Commit]({url}))")
    return "\n".join(lines) + "\n"


def build_archive(
    repository: Path, destination: Path, extra_files: dict[str, bytes] | None = None
) -> dict[str, Any]:
    files = tracked_files(repository)
    if not files:
        raise RuntimeError("The allowlist selected no tracked project files.")
    manifest: list[dict[str, Any]] = []
    destination.parent.mkdir(parents=True, exist_ok=True)
    with zipfile.ZipFile(
        destination, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=6
    ) as archive:
        for path in files:
            relative = path.relative_to(repository).as_posix()
            content = path.read_bytes()
            # Git LFS pointer files are not useful context and can mislead Gemini.
            if content.startswith(b"version https://git-lfs.github.com/spec/v1\n"):
                continue
            archive.writestr(relative, content)
            manifest.append({
                "path": relative,
                "size_bytes": len(content),
                "sha256": hashlib.sha256(content).hexdigest(),
            })
        for relative, content in sorted((extra_files or {}).items()):
            if relative in {item["path"] for item in manifest}:
                raise RuntimeError(f"Generated snapshot path collides with repository file: {relative}")
            archive.writestr(relative, content)
            manifest.append({
                "path": relative,
                "size_bytes": len(content),
                "sha256": hashlib.sha256(content).hexdigest(),
            })
        archive.writestr(
            "GEMINI_SNAPSHOT_MANIFEST.json",
            json.dumps({
                "schema_version": 1,
                "repository": "MrLongNight/GrowCrafter_Academy",
                "files": manifest,
                "file_count": len(manifest),
            }, ensure_ascii=False, indent=2) + "\n",
        )
    size = destination.stat().st_size
    if size > MAX_ARCHIVE_BYTES:
        destination.unlink(missing_ok=True)
        raise RuntimeError(
            f"Snapshot is {size} bytes; limit is {MAX_ARCHIVE_BYTES} bytes (99.9 MB decimal). "
            "Reduce the allowlist rather than uploading an oversized archive."
        )
    return {"file_count": len(manifest), "archive_bytes": size}


def drive_service(service_account_json: str):
    from google.auth.transport.requests import Request
    from google.oauth2.service_account import Credentials
    from googleapiclient.discovery import build

    credentials = Credentials.from_service_account_info(
        json.loads(service_account_json),
        scopes=["https://www.googleapis.com/auth/drive"],
    )
    credentials.refresh(Request())
    return build("drive", "v3", credentials=credentials, cache_discovery=False)


def sync_archive(service: Any, folder_id: str, archive_path: Path) -> dict[str, Any]:
    from googleapiclient.http import MediaFileUpload

    query = (
        f"'{folder_id}' in parents and trashed = false and "
        f"appProperties has {{ key='managed_by' and value='{MANAGED_BY}' }}"
    )
    existing = service.files().list(
        q=query, pageSize=100,
        fields="files(id,name,modifiedTime,appProperties)",
        supportsAllDrives=True, includeItemsFromAllDrives=True,
    ).execute().get("files", [])
    metadata = {
        "name": "GrowCrafter_Academy_Gemini_Context.zip",
        "mimeType": "application/zip",
        "appProperties": {"managed_by": MANAGED_BY},
    }
    target = next((item for item in existing if item.get("name") == metadata["name"]), None)
    media = MediaFileUpload(str(archive_path), mimetype="application/zip", resumable=True)
    if target:
        uploaded = service.files().update(
            fileId=target["id"], media_body=media, body=metadata,
            fields="id,name", supportsAllDrives=True,
        ).execute()
    else:
        metadata["parents"] = [folder_id]
        uploaded = service.files().create(
            body=metadata, media_body=media, fields="id,name",
            supportsAllDrives=True,
        ).execute()
    # Delete only duplicate archives carrying this script's ownership marker.
    # No other file in the user's Drive folder is ever touched.
    deleted: list[str] = []
    for stale in existing:
        if stale.get("id") != uploaded.get("id") and stale.get("id"):
            service.files().delete(
                fileId=stale["id"], supportsAllDrives=True
            ).execute()
            deleted.append(stale["id"])
    return {
        "file_id": uploaded.get("id"),
        "name": uploaded.get("name", metadata["name"]),
        "duplicates_deleted": len(deleted),
    }


def main() -> int:
    folder_id = os.environ.get("GEMINI_DRIVE_FOLDER_ID", "").strip()
    service_json = os.environ.get("GOOGLE_SERVICE_ACCOUNT_JSON", "").strip()
    github_token = os.environ.get("GITHUB_TOKEN", "").strip()
    repository = Path(os.environ.get("GITHUB_WORKSPACE", ".")).resolve()
    archive_path = repository / "build" / "gemini-context" / "GrowCrafter_Academy_Gemini_Context.zip"
    try:
        history = fetch_git_history(github_token)
        summary = build_archive(
            repository, archive_path,
            {"GEMINI_GIT_HISTORY.md": history.encode("utf-8")},
        )
        if not folder_id or not service_json:
            print(
                "::notice::Gemini snapshot size check only: "
                f"{summary['file_count']} files, {summary['archive_bytes']} bytes "
                f"({summary['archive_bytes'] / 1_000_000:.3f} MB). "
                "Upload skipped because Drive credentials are not configured."
            )
            return 0
        result = sync_archive(drive_service(service_json), folder_id, archive_path)
        print(
            "Gemini Drive snapshot synchronized: "
            f"{summary['file_count']} files, {summary['archive_bytes']} bytes, "
            f"Drive file {result.get('file_id')}, "
            f"duplicate managed archives removed: {result['duplicates_deleted']}."
        )
        return 0
    except Exception as exc:
        print(f"::error::Gemini Drive snapshot failed: {type(exc).__name__}: {exc}")
        return 1


if __name__ == "__main__":
    sys.exit(main())
