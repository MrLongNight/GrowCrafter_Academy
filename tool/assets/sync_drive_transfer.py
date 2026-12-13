#!/usr/bin/env python3
"""Sync the public GrowCrafter Drive transfer folder before any asset processing."""
from __future__ import annotations
import argparse, base64, datetime as dt, hashlib, json, os, re, shutil, subprocess
from pathlib import Path, PurePosixPath
from typing import Any

FOLDER_ID = "1LCEfE12TT5wLepw6aqlqmcrJuBkD3yPb"
ASSET_EXTS = {".png", ".jpg", ".jpeg", ".webp", ".wav", ".mp3", ".ogg", ".m4a", ".flac"}
LOG_EXTS = {".json", ".md"}


def _slug(value: str) -> str:
    return re.sub(r"[^A-Za-z0-9._-]+", "_", value).strip("._-")[:80] or "drive-transfer"


def transfer_target_path(filename: str, root: str | Path = "game_assets", *,
                         batch_name: str = "drive-transfer", timestamp: str = "19700101T000000Z") -> Path:
    """Map flattened `--` names or explicit `game_assets/` paths into the asset tree."""
    root = Path(root)
    normalized = filename.replace("\\", "/")
    path = PurePosixPath(normalized)
    if path.is_absolute() or not path.parts or any(p in ("", ".", "..") for p in path.parts):
        raise ValueError(f"Unsafe Drive path: {filename}")
    suffix = Path(path.name).suffix.lower()
    if suffix in LOG_EXTS:
        return root / "_transfer_logs" / f"{_slug(timestamp)}_{_slug(batch_name)}" / path.name
    if suffix not in ASSET_EXTS:
        raise ValueError(f"Unsupported transfer extension: {suffix or '<none>'}")
    if path.parts[0] == root.name:
        relative = PurePosixPath(*path.parts[1:])
    elif "--" in path.name or "--" in normalized:
        relative = PurePosixPath(*normalized.split("--"))
    else:
        relative = PurePosixPath("_incoming", *path.parts)
    if not relative.parts or any(p in ("", ".", "..") for p in relative.parts):
        raise ValueError(f"Unsafe mapped Drive path: {filename}")
    target = root.joinpath(*relative.parts)
    try:
        target.resolve().relative_to(root.resolve())
    except ValueError as exc:
        raise ValueError(f"Mapped path escapes {root}: {filename}") from exc
    return target


def _manifest(download_dir: Path) -> tuple[dict[str, str], str]:
    mapping: dict[str, str] = {}
    batch = "drive-transfer"
    for file in download_dir.rglob("*.json"):
        if file.name.lower() not in {"batch_manifest.json", "manifest.json", "index.json", "import_manifest.json"}:
            continue
        try:
            data = json.loads(file.read_text(encoding="utf-8"))
        except (OSError, UnicodeError, json.JSONDecodeError):
            continue
        if not isinstance(data, dict):
            continue
        batch = str(data.get("batch_name") or data.get("batch") or data.get("id") or batch)
        for key in ("files", "items", "assets", "entries"):
            for item in data.get(key, []) if isinstance(data.get(key), list) else []:
                if not isinstance(item, dict):
                    continue
                name = item.get("file_name") or item.get("filename") or item.get("name")
                dest = item.get("target_path") or item.get("repo_path") or item.get("path")
                if isinstance(name, str) and isinstance(dest, str):
                    mapping[Path(name).name] = dest
    return mapping, _slug(batch)


def _sha(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1024 * 1024), b""):
            h.update(chunk)
    return h.hexdigest()


def _drive_api(folder_id: str, dest: Path, api_key: str | None, service_json: str | None) -> int:
    import requests
    headers = {}
    if service_json:
        from google.auth.transport.requests import Request
        from google.oauth2.service_account import Credentials
        credentials = Credentials.from_service_account_info(
            json.loads(service_json), scopes=["https://www.googleapis.com/auth/drive.readonly"])
        credentials.refresh(Request())
        headers["Authorization"] = f"Bearer {credentials.token}"
    params = {"q": f"'{folder_id}' in parents and trashed=false", "pageSize": "1000",
              "fields": "nextPageToken,files(id,name,mimeType)"}
    if api_key and not service_json:
        params["key"] = api_key
    session, count = requests.Session(), 0
    while True:
        data = session.get("https://www.googleapis.com/drive/v3/files", params=params,
                           headers=headers, timeout=60)
        data.raise_for_status()
        listing = data.json()
        for item in listing.get("files", []):
            if item.get("mimeType") == "application/vnd.google-apps.folder":
                continue
            fid, name = item.get("id"), item.get("name")
            if not fid or not name:
                continue
            response = session.get(f"https://www.googleapis.com/drive/v3/files/{fid}",
                params={"alt": "media", **({"key": api_key} if api_key and not service_json else {})},
                headers=headers, timeout=180, stream=True)
            response.raise_for_status()
            with (dest / Path(name).name).open("wb") as out:
                for chunk in response.iter_content(1024 * 1024):
                    if chunk: out.write(chunk)
            count += 1
        token = listing.get("nextPageToken")
        if not token: break
        params["pageToken"] = token
    return count


def _gdown(folder_id: str, dest: Path) -> int:
    import gdown
    result = gdown.download_folder(
        url=f"https://drive.google.com/drive/folders/{folder_id}",
        output=str(dest),
        quiet=False,
        use_cookies=False,
        retries=3,
    )
    return len(result or [])


def _rclone(folder_id: str, dest: Path) -> int:
    config = os.environ.get("RCLONE_CONFIG_B64")
    exe = shutil.which("rclone")
    if not config or not exe:
        return 0
    conf = Path.home() / ".config/rclone/rclone.conf"
    conf.parent.mkdir(parents=True, exist_ok=True)
    conf.write_bytes(base64.b64decode(config))
    env = os.environ.copy(); env["RCLONE_CONFIG"] = str(conf)
    remote = os.environ.get("RCLONE_REMOTE", "gdrive")
    run = subprocess.run([exe, "copy", f"{remote}:", str(dest), "--drive-root-folder-id", folder_id],
                         env=env, text=True, capture_output=True)
    if run.returncode:
        raise RuntimeError(run.stderr[-1200:])
    return sum(1 for p in dest.rglob("*") if p.is_file())


def _download(folder_id: str, dest: Path) -> int:
    key = os.getenv("GOOGLE_DRIVE_API_KEY") or os.getenv("GDRIVE_API_KEY")
    service = os.getenv("GOOGLE_SERVICE_ACCOUNT_JSON") or os.getenv("GDRIVE_SERVICE_ACCOUNT_JSON")
    errors = []
    if key or service:
        try:
            n = _drive_api(folder_id, dest, key, service)
            if n: print(f"Drive API: {n} Datei(en) geladen."); return n
        except Exception as exc:
            errors.append(f"Drive API: {type(exc).__name__}: {exc}")
    else:
        print("::warning::Kein Drive-Credential-Secret hinterlegt. Der öffentlich freigegebene Betrachterordner "
              "wird anonym über gdown geladen; Secrets sind für diesen öffentlichen Ordner nicht erforderlich.")
    if os.getenv("RCLONE_CONFIG_B64"):
        try:
            n = _rclone(folder_id, dest)
            if n: print(f"rclone: {n} Datei(en) gefunden."); return n
        except Exception as exc:
            errors.append(f"rclone: {type(exc).__name__}: {exc}")
    try:
        n = _gdown(folder_id, dest)
        if n: print(f"gdown: {n} Datei(en) geladen."); return n
        errors.append("gdown: keine herunterladbaren Dateien im Drive-Ordner gefunden")
    except Exception as exc:
        errors.append(f"gdown: {type(exc).__name__}: {exc}")
    print("::warning::Drive-Sync lieferte keine Dateien. Bereits vorhandene game_assets-Dateien werden "
          "weiterverarbeitet. " + " | ".join(errors))
    return 0


def sync_transfer(folder_id: str = FOLDER_ID, root: str | Path = "game_assets",
                  workdir: str | Path = "build/drive-transfer", timestamp: str | None = None) -> dict[str, Any]:
    root = Path(root).resolve()
    if not root.is_dir():
        raise FileNotFoundError(f"Asset root not found: {root}")
    work = Path(workdir).resolve()
    if work.exists(): shutil.rmtree(work)
    work.mkdir(parents=True, exist_ok=True)
    downloaded = _download(folder_id, work)
    stamp = timestamp or dt.datetime.now(dt.timezone.utc).strftime("%Y%m%dT%H%M%SZ")
    manifest_map, batch = _manifest(work)
    copied = skipped = 0
    changed, errors = False, []
    for source in sorted(p for p in work.rglob("*") if p.is_file()):
        try:
            if source.suffix.lower() in LOG_EXTS:
                target = transfer_target_path(source.name, root, batch_name=batch, timestamp=stamp)
            elif source.name in manifest_map:
                manifest_path = PurePosixPath(manifest_map[source.name])
                if manifest_path.is_absolute() or any(part in ("", ".", "..") for part in manifest_path.parts):
                    raise ValueError("Manifest contains an unsafe destination path")
                if manifest_path.parts[0] == root.name or "--" in manifest_map[source.name]:
                    target = transfer_target_path(manifest_map[source.name], root, batch_name=batch, timestamp=stamp)
                else:
                    target = root.joinpath(*manifest_path.parts)
                if target.is_relative_to(root / "_transfer_logs"):
                    raise ValueError("Manifest asset target cannot be inside _transfer_logs/")
            else:
                source_name = source.name if "--" in source.name else source.relative_to(work).as_posix()
                target = transfer_target_path(source_name, root, batch_name=batch, timestamp=stamp)
            target.parent.mkdir(parents=True, exist_ok=True)
            if target.exists() and _sha(target) == _sha(source):
                skipped += 1; continue
            shutil.copy2(source, target); copied += 1
            if target.suffix.lower() in ASSET_EXTS: changed = True
            print(f"Imported: {source.name} -> {target.relative_to(root).as_posix()}")
        except Exception as exc:
            errors.append(f"{source.name}: {type(exc).__name__}: {exc}")
    output = os.getenv("GITHUB_OUTPUT")
    if output:
        with open(output, "a", encoding="utf-8") as f:
            f.write(f"changed={'true' if changed else 'false'}\ndownloaded={downloaded}\ncopied={copied}\n")
    for message in errors: print(f"::warning::Transferdatei übersprungen: {message}")
    print(f"Drive transfer complete: downloaded={downloaded}, copied={copied}, unchanged={skipped}, errors={len(errors)}")
    return {"downloaded": downloaded, "copied": copied, "unchanged": skipped,
            "changed_assets": changed, "errors": errors}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--folder-id", default=FOLDER_ID)
    parser.add_argument("--root", default="game_assets")
    parser.add_argument("--workdir", default="build/drive-transfer")
    args = parser.parse_args()
    try:
        sync_transfer(args.folder_id, args.root, args.workdir)
    except Exception as exc:
        print(f"::warning::Drive-Transfer-Sync nicht vollständig: {type(exc).__name__}: {exc}. "
              "Vorhandene Repository-Dateien werden weiterverarbeitet.")
        if os.getenv("GITHUB_OUTPUT"):
            with open(os.environ["GITHUB_OUTPUT"], "a", encoding="utf-8") as f:
                f.write("changed=false\ndownloaded=0\ncopied=0\n")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())