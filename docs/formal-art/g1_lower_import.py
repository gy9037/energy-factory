#!/usr/bin/env python3
"""UI-IMPL-R3 R7a: G1-lower-v1 importer (C-03, user decision: lower the G1 tower; D10 done).

Source of truth: research/2026-10-30-ui-design-pack/g1-lower-v1/manifest.json (56 assets, geometry).
- Verifies every asset's sha256 against the manifest and that the product source each one replaces
  still has the manifest's sourceSha256 (the design was made on the current product art).
- Copies the 56 SVGs, names kept, into the NEW versioned directory assets/formal/art-g1-lower-v1/
  {buildings,wind-body,overlays,motion}/ (old v004 / B04 sources are not overwritten); each gets an
  .import with the same settings as its replaced source (svg/scale 2.0, mipmaps), uid / remap dropped so
  the engine regenerates them.
- Writes src/formal/ui/art_g1_lower.gd (GENERATED): the G1 rotor table (body path, new pivot, frame
  offset), the rotor frame directory, the static building paths, the overlay paths and the visible upper
  bounds (manifest geometry). art_b04.gd / art_v004.gd stay their own generators' outputs (untouched).
- Writes docs/formal-art/g1-lower-import-record.json (provenance: source, sha256, use, replacement node).
Usage: python3 docs/formal-art/g1_lower_import.py [--check]
"""
import hashlib, json, re, shutil, sys
from pathlib import Path
P = Path(__file__).resolve().parents[2]
SRC = P.parents[1] / 'research/2026-10-30-ui-design-pack/g1-lower-v1'
DST = P / 'assets/formal/art-g1-lower-v1'
GD = P / 'src/formal/ui/art_g1_lower.gd'
REC = P / 'docs/formal-art/g1-lower-import-record.json'
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def die(m): print('G1-LOWER IMPORT FAIL:', m); sys.exit(1)

def main():
    check = '--check' in sys.argv
    m = json.loads((SRC / 'manifest.json').read_text())
    if m.get('version') != 'G1-lower-v1': die('manifest version')
    assets = m['assets']
    if len(assets) != 56: die('asset count %d' % len(assets))
    rows = []
    for a in assets:
        f = SRC / a['file']
        if sha(f) != a['sha256']: die('asset sha256: ' + a['file'])
        src = Path(a['source'])
        if not src.exists() or sha(src) != a['sourceSha256']: die('product source changed since the design: ' + str(src))
        sub = a['file'].split('/')[1]
        if sub not in ('buildings', 'wind-body', 'overlays', 'motion'): die('unknown asset group ' + sub)
        dst = DST / sub / f.name
        rows.append({'id': a['id'], 'from': str(f.relative_to(SRC.parents[2])), 'sha256': a['sha256'],
                     'to': str(dst.relative_to(P)), 'replaces': str(src.relative_to(P)), 'replaces_sha256': a['sourceSha256']})
        if check:
            if not dst.exists() or sha(dst) != a['sha256']: die('committed copy differs: ' + str(dst))
            di = Path(str(dst) + '.import')
            if not di.exists() or 'svg/scale=2.0' not in di.read_text() or 'path="res://.godot/imported/' not in di.read_text():
                die('import settings / remap missing: ' + str(di))
            continue
        dst.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(f, dst)
        dimp = Path(str(dst) + '.import')
        if dimp.exists() and 'path="res://.godot/imported/' in dimp.read_text():
            continue  # keep the engine-completed .import (uid / remap) committed after the first import
        imp = Path(str(src) + '.import')
        if not imp.exists(): die('no .import for ' + str(src))
        t = imp.read_text()
        t = re.sub(r'^uid=.*\n', '', t, flags=re.M)
        t = re.sub(r'^path=.*\n', '', t, flags=re.M)
        t = re.sub(r'^dest_files=.*\n', '', t, flags=re.M)
        t = re.sub(r'^source_file=.*$', 'source_file="res://%s"' % dst.relative_to(P), t, flags=re.M)
        (Path(str(dst) + '.import')).write_text(t)
    g = m['geometry']
    def res(sub, name): return 'res://assets/formal/art-g1-lower-v1/%s/%s' % (sub, name)
    rotor = {}
    build = {}
    over = {}
    for deg in (0, 90, 180, 270):
        ge = g[str(deg)]
        for th in ('day', 'night'):
            rotor['r%d-%s' % (deg, th)] = [res('wind-body', 'g1-r%d-%s-rotorless.svg' % (deg, th)), ge['rotorPivot'][0], ge['rotorPivot'][1], ge['phaseFrame']]
            build['r%d-%s' % (deg, th)] = res('buildings', 'g1-r%d-%s-v004.svg' % (deg, th))
            over['r%d-%s' % (deg, th)] = [res('overlays', 'g1-r%d-%s-selected.svg' % (deg, th)), res('overlays', 'g1-r%d-%s-hover.svg' % (deg, th))]
    for k in ('0', '90', '180', '270'):
        if g[k]['base'] != ([62, 219] if k in ('0', '180') else [162, 144]): die('G1_BASE changed in the design (%s)' % k)
        if g[k]['splitY'] != (200 if k in ('0', '180') else 125): die('G1_SPLIT changed in the design (%s)' % k)
        if g[k]['runtimeRotorScaleMultiplier'] != 1: die('rotor runtime scale must stay 1')
    up = [g['0']['upperVisibleBoundsArtUnits'], g['90']['upperVisibleBoundsArtUnits']]
    pad = g['0']['upperBoundsSuggestedPadding']
    ovc = [g['0']['overlayCanvas'], g['90']['overlayCanvas']]
    lines = ['extends RefCounted',
             '## GENERATED by docs/formal-art/g1_lower_import.py from research/2026-10-30-ui-design-pack/g1-lower-v1/',
             '## manifest.json (G1-lower-v1, C-03: lower the G1 tower). Do not edit by hand. The G1 rotorless body,',
             '## the 24 rotor frames and the static building of the same version; rotor pivot moved to (62,190) /',
             '## (162,115); canvas, G1_BASE, G1_SPLIT and the logical 1x1 footprint unchanged. The 45% rotor shape',
             '## is baked into the SVGs (runtime scale stays 1).',
             'const VERSION := "G1-lower-v1"',
             'const DIR := "res://assets/formal/art-g1-lower-v1/"',
             '## ROTOR["r<deg>-<theme>"] = [rotorless body res, pivot x, y (canvas units), frame offset]',
             'const ROTOR := ' + json.dumps(rotor, ensure_ascii=False, indent='\t').replace('\n', '\n'),
             '## Static (non-animated) G1 building of the same version.',
             'const BUILDING := ' + json.dumps(build, ensure_ascii=False, indent='\t'),
             '## Hover / selected single-cell overlays (not drawn for G1: the product draws its one native cell frame).',
             'const OVERLAY := ' + json.dumps(over, ensure_ascii=False, indent='\t'),
             '## Overlay canvas [w, h] per orientation (index 0 = r0/r180, 1 = r90/r270); never stretched back.',
             'const OVERLAY_CANVAS := ' + json.dumps(ovc),
             '## Visible upper bounds [x, y, w, h] (canvas units) of nacelle + blades + tower above split, all 12 frames;',
             '## index as OVERLAY_CANVAS. Used for occlusion (not the transparent canvas).',
             'const UPPER_VISIBLE := ' + json.dumps(up),
             'const UPPER_PAD := ' + json.dumps(pad),
             '',
             '',
             'static func rotor_frame(theme: String, i: int) -> String:',
             '\treturn "%smotion/wind-rotor-%s-%02d.svg" % [DIR, theme, i]',
             '']
    text = '\n'.join(lines)
    if check:
        if GD.read_text() != text: die('generated table differs')
        print('G1-LOWER CHECK PASS (56 assets, table)')
        return
    GD.write_text(text)
    REC.write_text(json.dumps({'version': 'G1-lower-v1', 'decision': m['decision'], 'design_status_at_import': m['status'],
        'source_manifest': str((SRC / 'manifest.json').relative_to(SRC.parents[2])), 'source_manifest_sha256': sha(SRC / 'manifest.json'),
        'licence': 'internal design asset derived from the product\'s own v004 / B04 SVGs (native SVG geometry edit, no external or generated imagery)',
        'use': 'G1 map art (static, rotorless body, rotor frames, overlays) in FieldView',
        'replacement_node': 'stays until the user\'s shape review of G1-lower-v1; a revised version is imported into a new versioned directory',
        'assets': rows}, ensure_ascii=False, indent=1) + '\n')
    print('G1-LOWER IMPORT PASS: 56 assets ->', DST.relative_to(P), '; table ->', GD.relative_to(P))

if __name__ == '__main__':
    main()
