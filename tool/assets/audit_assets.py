#!/usr/bin/env python3
"""Read-only visual and alpha audit for every repository PNG asset."""
from __future__ import annotations
import argparse, json, re
from collections import Counter
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

CHECK_A = (232, 232, 232, 255)
CHECK_B = (194, 194, 194, 255)

def checker(size, cell=12):
    image = Image.new("RGBA", size, CHECK_A)
    draw = ImageDraw.Draw(image)
    for y in range(0, size[1], cell):
        for x in range(0, size[0], cell):
            if (x // cell + y // cell) % 2:
                draw.rectangle((x, y, min(x+cell-1,size[0]-1), min(y+cell-1,size[1]-1)), fill=CHECK_B)
    return image

def inspect(path, root, runtime):
    with Image.open(path) as opened:
        rgba = opened.convert("RGBA")
        width, height = rgba.size
        alpha = rgba.getchannel("A")
        minimum, maximum = alpha.getextrema()
        histogram = alpha.histogram()
        total = width * height
        transparent = histogram[0]
        semitransparent = sum(histogram[1:255])
        opaque = histogram[255]
        border = ([alpha.getpixel((x,0)) for x in range(width)]
                  + [alpha.getpixel((x,height-1)) for x in range(width)]
                  + [alpha.getpixel((0,y)) for y in range(1,max(1,height-1))]
                  + [alpha.getpixel((width-1,y)) for y in range(1,max(1,height-1))])
        edge_nontransparent = sum(value > 0 for value in border)
        bbox = alpha.getbbox()
        issues = []
        if runtime and minimum == 255: issues.append("NO_TRANSPARENT_BACKGROUND")
        if runtime and edge_nontransparent: issues.append("NONTRANSPARENT_OUTER_EDGE")
        if runtime and transparent / total < 0.01: issues.append("TRANSPARENCY_BELOW_1_PERCENT")
        if runtime and semitransparent / total > 0.12: issues.append("HIGH_SEMITRANSPARENT_AREA_REVIEW_FOR_SHADOW")
        record = {
            "path": path.relative_to(root).as_posix(), "width": width, "height": height,
            "mode": opened.mode, "alpha_min": minimum, "alpha_max": maximum,
            "transparent_percent": round(transparent/total*100,3),
            "semtransparent_percent": round(semitransparent/total*100,3),
            "opaque_percent": round(opaque/total*100,3),
            "nontransparent_outer_edge_pixels": edge_nontransparent,
            "outer_edge_pixels": len(border), "alpha_bbox": list(bbox) if bbox else None,
            "runtime": runtime, "issues": issues,
        }
        preview_bg = checker(rgba.size)
        preview_bg.alpha_composite(rgba)
        preview = preview_bg.convert("RGB")
        preview.thumbnail((176,176), Image.Resampling.LANCZOS)
        return record, preview

def contact_sheet(items, output):
    if not items: return
    thumb, label_h, columns = 190, 34, 5
    rows = (len(items)+columns-1)//columns
    sheet = Image.new("RGB",(columns*thumb,rows*(thumb+label_h)),(245,245,245))
    draw = ImageDraw.Draw(sheet)
    try: font = ImageFont.truetype("DejaVuSans.ttf",10)
    except OSError: font = ImageFont.load_default()
    for index,(name,preview) in enumerate(items):
        row,column = divmod(index,columns)
        x,y = column*thumb,row*(thumb+label_h)
        tile = checker((thumb-8,thumb-8))
        tile.alpha_composite(preview.convert("RGBA"),((tile.width-preview.width)//2,(tile.height-preview.height)//2))
        sheet.paste(tile.convert("RGB"),(x+4,y+4))
        label = name if len(name)<=29 else "…"+name[-28:]
        draw.text((x+5,y+thumb+2),label,fill=(20,20,20),font=font)
    output.parent.mkdir(parents=True,exist_ok=True)
    sheet.save(output,"PNG",optimize=True)

def main():
    parser=argparse.ArgumentParser()
    parser.add_argument("--root",type=Path,default=Path("."))
    parser.add_argument("--output",type=Path,default=Path("build/asset-audit"))
    args=parser.parse_args()
    root=args.root.resolve(); output=args.output.resolve()
    groups={}; records=[]
    for base,runtime in ((root/"game_assets/runtime/sprites",True),(root/"game_assets/runtime/ui",True),
                         (root/"game_assets/runtime/source/generated",False),(root/"game_assets/runtime/draft",False)):
        if not base.exists(): continue
        for path in sorted(base.rglob("*.png")):
            try: record,preview=inspect(path,root,runtime)
            except Exception as exc:
                records.append({"path":path.relative_to(root).as_posix(),"runtime":runtime,
                                "issues":["READ_ERROR"],"error":str(exc)})
                continue
            records.append(record)
            group=path.parent.relative_to(base).as_posix()
            group="root" if group=="." else group
            groups.setdefault(("runtime" if runtime else "source")+"_"+group,[]).append((path.name,preview))
    output.mkdir(parents=True,exist_ok=True)
    for group,items in groups.items():
        safe=re.sub(r"[^a-zA-Z0-9_-]+","_",group)
        contact_sheet(items,output/(safe+"_contact.png"))
    runtime_records=[r for r in records if r.get("runtime")]
    summary={
        "total_pngs":len(records),"runtime_pngs":len(runtime_records),
        "source_and_draft_pngs":len(records)-len(runtime_records),
        "runtime_with_issues":sum(bool(r.get("issues")) for r in runtime_records),
        "runtime_no_transparency":sum("NO_TRANSPARENT_BACKGROUND" in r.get("issues",[]) for r in runtime_records),
        "runtime_edge_touching":sum("NONTRANSPARENT_OUTER_EDGE" in r.get("issues",[]) for r in runtime_records),
        "runtime_shadow_review":sum("HIGH_SEMITRANSPARENT_AREA_REVIEW_FOR_SHADOW" in r.get("issues",[]) for r in runtime_records),
        "issue_counts":dict(Counter(issue for r in records for issue in r.get("issues",[]))),
    }
    (output/"asset-audit.json").write_text(json.dumps({"summary":summary,"assets":records},indent=2,ensure_ascii=False)+"\n",encoding="utf-8")
    print(json.dumps(summary,indent=2,ensure_ascii=False))

if __name__=="__main__": main()
