#!/usr/bin/env python3
"""Import scene backgrounds and scene-specific ambient overlays; create review sheets."""
import argparse, json, os, urllib.request, hashlib
from pathlib import Path
from collections import deque
from PIL import Image, ImageOps, ImageDraw

ROOT=Path(".")
def remove_edge_magenta(image):
    im=image.convert("RGBA")
    px=im.load(); w,h=im.size
    def is_key(c):
        r,g,b,a=c
        return a>0 and r>105 and b>105 and r>g*1.35 and b>g*1.25 and abs(r-b)<100
    q=deque()
    seen=bytearray(w*h)
    for x in range(w):
        for y in (0,h-1):
            if is_key(px[x,y]): q.append((x,y))
    for y in range(h):
        for x in (0,w-1):
            if is_key(px[x,y]): q.append((x,y))
    while q:
        x,y=q.popleft(); idx=y*w+x
        if seen[idx]: continue
        seen[idx]=1
        if not is_key(px[x,y]): continue
        px[x,y]=(px[x,y][0],px[x,y][1],px[x,y][2],0)
        for nx,ny in ((x-1,y),(x+1,y),(x,y-1),(x,y+1)):
            if 0<=nx<w and 0<=ny<h and not seen[ny*w+nx] and is_key(px[nx,ny]): q.append((nx,ny))
    return im

def download(url,path):
    path.parent.mkdir(parents=True,exist_ok=True)
    req=urllib.request.Request(url,headers={"User-Agent":"GrowCrafter-Scene-Asset-Importer/1.0"})
    with urllib.request.urlopen(req,timeout=120) as r, path.open("wb") as f:
        f.write(r.read())
    with Image.open(path) as im: im.verify()

def main():
    ap=argparse.ArgumentParser()
    ap.add_argument("--config",default="assets/scene_sources.json")
    ap.add_argument("--only",action="append",default=[])
    args=ap.parse_args()
    cfg=json.loads(Path(args.config).read_text())
    assets=[a for a in cfg["assets"] if not args.only or a["id"] in args.only]
    if args.only and len(assets)!=len(set(args.only)): raise SystemExit("Unknown or duplicate asset id in --only")
    report=[]; thumbs={"background":[],"overlay":[]}
    for a in assets:
        src=Path(a["sourcePath"]); out=Path(a["outputPath"])
        if not src.exists(): download(a["url"],src)
        with Image.open(src) as opened:
            original=ImageOps.exif_transpose(opened).convert("RGBA")
        if a["type"]=="overlay":
            result=remove_edge_magenta(original)
            out.parent.mkdir(parents=True,exist_ok=True); result.save(out,optimize=True)
            alpha=result.getchannel("A")
            transparent= sum(1 for v in alpha.getdata() if v==0)
            treatment="edge-connected magenta chroma key; enclosed pixels preserved"
        else:
            out.parent.mkdir(parents=True,exist_ok=True); original.save(out,optimize=True)
            transparent=0; treatment="opaque scene background; no keying or crop"
        digest=hashlib.sha256(out.read_bytes()).hexdigest()
        w,h=original.size
        report.append({"id":a["id"],"type":a["type"],"scene":a["scene"],"source":str(src),"output":str(out),"width":w,"height":h,"aspectRatio":round(w/h,4),"transparentPixels":transparent,"sha256":digest,"processing":treatment,"status":"draft_pending_visual_review"})
        canvas=Image.new("RGB",(400,250),(36,36,36))
        thumb=original.copy(); thumb.thumbnail((380,205))
        if a["type"]=="overlay":
            bg=Image.new("RGBA",thumb.size,(90,90,90,255)); bg.alpha_composite(thumb); thumb=bg
        canvas.paste(thumb.convert("RGB"),((400-thumb.width)//2,8))
        ImageDraw.Draw(canvas).text((10,220),f'{a["id"]}  {w}x{h}',fill="white")
        thumbs[a["type"]].append(canvas)
        print(f'IMPORTED {a["id"]}: {w}x{h} -> {out}')
    qa=Path("build/scene-asset-qa"); qa.mkdir(parents=True,exist_ok=True)
    for kind,items in thumbs.items():
        if not items: continue
        cols=2; rows=(len(items)+cols-1)//cols
        sheet=Image.new("RGB",(cols*400,rows*250),(22,22,22))
        for i,im in enumerate(items): sheet.paste(im,((i%cols)*400,(i//cols)*250))
        sheet.save(qa/f"{kind}-contact-sheet.jpg",quality=88)
    Path("assets/scene-import-report.json").write_text(json.dumps({"imported":report},indent=2)+"\n")
    print(f"Created QA sheets and report for {len(report)} assets.")
if __name__=="__main__": main()
