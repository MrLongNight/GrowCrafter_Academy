#!/usr/bin/env python3
"""Mirror only user-approved WebP/OGG assets from game_assets into Flutter assets/."""
from __future__ import annotations
import argparse, hashlib, json, re, shutil, subprocess
from pathlib import Path

APPROVED=re.compile(r"^(?P<stem>.+)_OK\.(?P<ext>webp|ogg)$",re.I)
ALLOWED=("scenes/","sprites/","audio/")

def _sha(path):
    h=hashlib.sha256()
    with Path(path).open("rb") as f:
        for chunk in iter(lambda:f.read(1024*1024),b""): h.update(chunk)
    return h.hexdigest()

def _runtime_rel(source_rel):
    parts=Path(source_rel).parts
    if not parts or parts[0] not in {"scenes","sprites","audio"}: return None
    match=APPROVED.fullmatch(Path(source_rel).name)
    if not match: return None
    return (Path(*parts[:-1])/(match.group("stem")+"."+match.group("ext").lower()))

def _check_pubspec(pubspec):
    text=Path(pubspec).read_text(encoding="utf-8")
    required=("assets/scenes/","assets/sprites/","assets/audio/","assets/data/","assets/content/")
    missing=[p for p in required if p not in text]
    if missing: raise RuntimeError("pubspec.yaml missing runtime asset declarations: "+", ".join(missing))
    if "old_assets/" in text: raise RuntimeError("old_assets/ must never be bundled by Flutter")

def sync(root="game_assets",runtime="assets",pubspec="pubspec.yaml",manifest=None,run_check=True):
    root=Path(root).resolve(); runtime=Path(runtime).resolve()
    if not root.is_dir(): raise FileNotFoundError(root)
    manifest=Path(manifest) if manifest else runtime/"manifest.json"
    _check_pubspec(pubspec)
    staged=[]
    for category in ("scenes","sprites","audio"):
        base=root/category
        if not base.exists(): continue
        for source in sorted(base.rglob("*")):
            if not source.is_file(): continue
            rel=source.relative_to(root).as_posix()
            dest_rel=_runtime_rel(rel)
            if dest_rel is None: continue
            dest=runtime/dest_rel
            staged.append((source,dest,rel,dest_rel.as_posix()))
    destinations={}
    for source,dest,source_rel,dest_rel in staged:
        digest=_sha(source)
        if dest_rel in destinations and destinations[dest_rel]!=digest:
            raise RuntimeError(f"Two approved sources map to {dest_rel}")
        destinations[dest_rel]=digest

    manifest.parent.mkdir(parents=True,exist_ok=True)
    try: data=json.loads(manifest.read_text(encoding="utf-8"))
    except (OSError,json.JSONDecodeError): data={"schemaVersion":2,"project":"GrowCrafter Academy","assets":[]}
    data.setdefault("schemaVersion",2); data.setdefault("project","GrowCrafter Academy"); data.setdefault("assets",[])
    # Remove stale runtime files previously managed here, but never touch unrelated assets.
    previous_managed=[a for a in data["assets"] if a.get("managedBy")=="game_assets_sync"]
    desired_files={dest_rel for _,_,_,dest_rel in staged}
    for previous in previous_managed:
        relative=previous.get("file","")
        if relative.startswith(runtime.name+"/"):
            stale=runtime.parent/relative
            if relative[len(runtime.name)+1:] not in desired_files and stale.is_file():
                stale.unlink()
    data["assets"]=[a for a in data["assets"] if a.get("managedBy")!="game_assets_sync"]
    for source,dest,source_rel,dest_rel in staged:
        dest.parent.mkdir(parents=True,exist_ok=True)
        shutil.copy2(source,dest)
        item_id=re.sub(r"[^a-z0-9]+","_",Path(dest_rel).with_suffix("").as_posix().lower()).strip("_")
        role=Path(dest_rel).parts[0][:-1] if Path(dest_rel).parts[0].endswith("s") else Path(dest_rel).parts[0]
        data["assets"].append({
            "id":item_id,"file":(Path(runtime.name)/Path(dest_rel)).as_posix(),
            "status":"approved","managedBy":"game_assets_sync","source":"game_assets",
            "sourceFile":source_rel,"role":role,"sha256":_sha(dest),
            "licenseVerified":False
        })
    manifest.write_text(json.dumps(data,indent=2,ensure_ascii=False)+"\n",encoding="utf-8")
    if run_check:
        dart=shutil.which("dart")
        if dart:
            subprocess.run([dart,"run","tool/check.dart"],check=True)
        else:
            print("WARNING: dart not found; pubspec compatibility was checked, tool/check.dart was not executed.")
    print(f"Synchronized {len(staged)} approved asset(s) to {runtime}.")
    return len(staged)

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("--root",default="game_assets");p.add_argument("--runtime",default="assets")
    p.add_argument("--pubspec",default="pubspec.yaml");p.add_argument("--manifest")
    p.add_argument("--skip-dart-check",action="store_true")
    a=p.parse_args()
    sync(a.root,a.runtime,a.pubspec,a.manifest,not a.skip_dart_check)
if __name__=="__main__":main()
