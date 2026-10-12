#!/bin/bash
# E1-RES read-only resource audit: product assets vs registry manifest, package members, icon, embedded license strings.
source /tmp/e1env.sh
ROOT="/Users/guoyong/AI开发项目/Idea Lab/reactor-idle"
O="$EV/E1-RES"; mkdir -p "$O"
cp "$0" "$O/e1_res.sh"
python3 - "$ROOT" "$O" <<'PY'
import json,hashlib,os,sys
root,o=sys.argv[1:]
R=os.path.join(root,"research/RI-P5-assets-draft"); P=os.path.join(root,"product/energy-factory-p5/assets/p5")
m=json.load(open(os.path.join(R,"manifest.json")))
reg={f["file"]:f for f in m["files"]}
prod={}
for r,_,ns in os.walk(P):
    for n in ns:
        if n.endswith(".import"):continue
        p=os.path.join(r,n);rel=os.path.relpath(p,P)
        prod[rel]=hashlib.sha256(open(p,"rb").read()).hexdigest()
h=lambda p:hashlib.sha256(open(p,"rb").read()).hexdigest()
out={"registry_manifest":os.path.join(R,"manifest.json"),"registry_manifest_sha256":h(os.path.join(R,"manifest.json")),
 "registry_md":os.path.join(R,"resources.md"),"registry_md_sha256":h(os.path.join(R,"resources.md")),"manifest_version":m.get("version"),
 "product_asset_dir":P,"product_files":len(prod),"registry_files":len(reg),
 "match":sorted(k for k in prod if k in reg and reg[k]["sha256"]==prod[k]),
 "mismatch":sorted(k for k in prod if k in reg and reg[k]["sha256"]!=prod[k]),
 "unregistered_in_product":sorted(k for k in prod if k not in reg),
 "registered_not_shipped":sorted(k for k in reg if k not in prod),
 "per_file":{k:{"product_sha256":prod[k],"registry_sha256":reg.get(k,{}).get("sha256"),"group":reg.get(k,{}).get("group")} for k in sorted(prod)}}
json.dump(out,open(os.path.join(o,"assets_vs_registry.json"),"w"),ensure_ascii=False,indent=1)
print("assets: product",len(prod),"match",len(out["match"]),"mismatch",len(out["mismatch"]),"unregistered",len(out["unregistered_in_product"]))
PY
cd "$P5"
{ echo "# git ls-files media outside assets/p5 and docs/ (expect none) @ $(git rev-parse HEAD)"
  git ls-files | grep -i -E "\.(png|jpg|jpeg|webp|svg|ttf|otf|ttc|woff2?|ogg|wav|mp3|icns|ico|fnt|tres|res)$" | grep -v "^assets/p5/" | grep -v "^docs/"
  echo "# end"
  echo; echo "# project.godot icon/font/theme settings (expect none)"; grep -n -i "icon\|font\|theme" project.godot; echo "# end"
  echo; echo "# export_presets.cfg icon settings"; grep -n -i "icon" export_presets.cfg; echo "# end"
  echo; echo "# pck members (E1-00/pck-members-from-export-log.txt) by class"
  M="$EV/E1-00/pck-members-from-export-log.txt"
  echo "total $(grep -c . "$M")"; echo "assets/p5 import remaps $(grep -c "assets/p5/" "$M")"; echo "imported ctex $(grep -c "\.ctex$" "$M")"
  echo "scripts gdc $(grep -c "\.gdc$" "$M")"; echo "font/license-like members $(grep -c -i -E "font|ttf|otf|woff|license|copyright|notice" "$M")"
} > "$O/repo_and_pck_scan.txt"
T="$ROOT/product/energy-factory/.tools/export-templates/templates/macos.zip"
{ echo "# package icon.icns vs export template default"
  echo "package icon.icns $(shasum -a 256 "$APP/Contents/Resources/icon.icns" | cut -c1-64)"
  echo "template macos_template.app/Contents/Resources/icon.icns $(unzip -p "$T" macos_template.app/Contents/Resources/icon.icns | shasum -a 256 | cut -c1-64)"
  echo "template macos.zip $(shasum -a 256 "$T" | cut -c1-64) (registry resources.md §4.2 records 88df5e2e6fee99088699be66e6d42e4da4fb0c5619d054297d755a49558a4792)"
  echo; echo "# package top-level members (E1-00/zip-listing.txt): no LICENSE/COPYRIGHT/NOTICE file"
  grep -i -c -E "license|copyright|notice" "$EV/E1-00/zip-listing.txt"
  echo; echo "# product src: any license/credits display (expect none)"; grep -n -i "license\|copyright\|版权\|许可\|credits\|致谢" src/*.gd; echo "# end"
  echo; echo "# embedded license strings in shipped binary $BIN (LC_ALL=C grep -a -c -F)"
  for s in "OFL-1.1" "Open Sans" "Permission is hereby granted, free of charge" "Godot Engine contributors" "Andrea Calabr" "CC-BY-4.0" "Apache-2.0"; do printf "%s\t%s\n" "$s" "$(LC_ALL=C grep -a -c -F "$s" "$BIN")"; done
  echo; echo "# context of misc/logo entry (strings -n 6)"; LC_ALL=C strings -n 6 "$BIN" | grep -B3 -A1 "Andrea Calabr" | head -6
} > "$O/package_icon_license.txt"
{ echo "# runtime font hits measured in E1-05 (T2, this Mac, macOS $(sw_vers -productVersion))"
  F="$EV/E1-05/t2_font_run1/out/e1_05_result.json"
  echo "source $F sha256 $(shasum -a 256 "$F" | cut -c1-64)"
  grep -o "PingFang[^\"]*\|Lucida[^\"]*" "$F" | sort | uniq -c
  python3 -c "import json,sys;print(json.dumps(json.load(open(sys.argv[1]))['record']['font_config'],ensure_ascii=False))" "$F"
} > "$O/fonts_runtime.txt"
cd "$O" && shasum -a 256 * > SHA256SUMS.txt && cat SHA256SUMS.txt
