#!/usr/bin/env python3
"""UI-IMPL-R3 R7: terrain-production-v2 importer (AC-R3-01; D12 delivered, design status review / needs-fix).

Source of truth: research/2026-10-30-ui-design-pack/terrain-production-v2/manifest.json.
- Gates: manifest version / schema; sourceFieldsSha256 == the product's content fields.json (the logic the
  layers were cut for); every runtime layer's sha256 (base 12, permanent 24, removable-obstacle 34 = 70);
  canvas / map origin / cell size per field equal the product grid ((w + 4) x 100, (h + 4) x 75, origin
  (200, 150)); every content expansion of a field has exactly one obstacle layer per theme.
- Copies the 70 PNGs, names kept, into the NEW versioned directory assets/formal/terrain-v2/<F>/<theme>/
  (the FT09 F01-v006 / F02-v009 composites are not touched). .import = the same settings as the adopted
  whole-field composites (lossless, mipmaps); an engine-completed .import (uid / remap) is kept.
- Derives 12 thumbnails (assets/formal/terrain-v2/thumbs/<F>-<theme>.png): base + both permanent layers +
  every obstacle (the initial, nothing-bought state), cropped to the map rect, 480 px wide. Checked against
  the package's own <theme>-stage-0 preview (same crop) — mean abs channel difference recorded and gated.
- Writes src/formal/ui/terrain_v2.gd (GENERATED) and docs/formal-art/terrain-v2-import-record.json.
Usage: python3 docs/formal-art/terrain_v2_import.py [--check]
"""
import hashlib, json, re, shutil, sys
from pathlib import Path
from PIL import Image, ImageChops, ImageStat
P = Path(__file__).resolve().parents[2]
SRC = P.parents[1] / 'research/2026-10-30-ui-design-pack/terrain-production-v2'
DST = P / 'assets/formal/terrain-v2'
GD = P / 'src/formal/ui/terrain_v2.gd'
REC = P / 'docs/formal-art/terrain-v2-import-record.json'
FIELDS = P / 'content/formal-f1-content-1.0.1/fields.json'
IMPORT_TEMPLATE = P / 'assets/formal/fields/F01-v006/F01-whole-day.png.import'
THUMB_W = 480
THUMB_MAX_DIFF = 2.0  # mean abs channel difference vs the package stage-0 preview (0..255)
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def die(m): print('TERRAIN-V2 IMPORT FAIL:', m); sys.exit(1)


def main():
    check = '--check' in sys.argv
    m = json.loads((SRC / 'manifest.json').read_text())
    if m.get('version') != 'terrain-production-v2' or m.get('schema') != 'ef-terrain-production/1': die('manifest version / schema')
    if m['sourceFieldsSha256'] != sha(FIELDS): die('fields.json differs from the one the layers were cut for')
    content = {f['id']: f for f in json.loads(FIELDS.read_text())['fields']}
    by_id = {a['id']: a for a in m['assets']}
    rt = [a for a in m['assets'] if a['role'] in ('base', 'permanent', 'removable-obstacle')]
    if len(rt) != 70: die('runtime layer count %d' % len(rt))
    table, rows, thumbs = {}, [], {}
    for f in m['fields']:
        fid = f['id']; c = content.get(fid)
        if c is None: die('field not in content: ' + fid)
        w, h = c['width'], c['height']
        if f['grid'] != [w, h]: die('grid differs ' + fid)
        if f['mapOriginPx'] != [200, 150] or f['cellPx'] != [100, 75]: die('origin / cell differs ' + fid)
        if f['canvasPx'] != [(w + 4) * 100, (h + 4) * 75]: die('canvas is not the 2-cell padded grid ' + fid)
        eids = [e['id'] for e in c['expansions']]
        if sorted(e['id'] for e in f['expansions']) != sorted(eids): die('expansion ids differ ' + fid)
        entry = {'canvas': f['canvasPx'], 'origin': f['mapOriginPx'], 'cell': f['cellPx'], 'visual_status': f.get('visualStatus', '')}
        for th in ('day', 'night'):
            t = f['themes'][th]
            if t.get('overhang') or t.get('lighting'): die('unexpected overhang / lighting layers ' + fid)
            if sorted(t['obstacles']) != sorted(eids): die('obstacle layers != expansions %s %s' % (fid, th))
            layers = {'base': t['base'], 'outer': t['permanentOuter'], 'inner': t['permanentInner']}
            for e in eids: layers[e] = t['obstacles'][e]
            out = {}
            for k, rel in layers.items():
                a = next((x for x in rt if x['file'] == rel), None)
                if a is None: die('layer not in the asset list: ' + rel)
                if a['canvasPx'] != f['canvasPx'] or a['theme'] != th or a['field'] != fid: die('layer metadata ' + rel)
                s = SRC / rel
                if sha(s) != a['sha256']: die('layer sha256: ' + rel)
                with Image.open(s) as im:
                    if list(im.size) != f['canvasPx']: die('layer pixel size ' + rel)
                    if k == 'base' and im.mode not in ('RGB', 'RGBA'): die('base mode ' + rel)
                d = DST / fid / th / Path(rel).name
                out[k] = 'res://' + str(d.relative_to(P))
                rows.append({'id': a['id'], 'role': a['role'], 'owner': a.get('owner'), 'from': str(s.relative_to(SRC.parents[2])),
                             'sha256': a['sha256'], 'source_svg_sha256': a.get('sourceSha256'), 'to': str(d.relative_to(P))})
                if check:
                    if not d.exists() or sha(d) != a['sha256']: die('committed copy differs: ' + str(d))
                    di = Path(str(d) + '.import')
                    if not di.exists() or 'mipmaps/generate=true' not in di.read_text() or 'path="res://.godot/imported/' not in di.read_text():
                        die('import settings / remap missing: ' + str(di))
                else:
                    d.parent.mkdir(parents=True, exist_ok=True)
                    shutil.copyfile(s, d)
                    _write_import(d)
            # Thumbnail: the initial (nothing bought) state, cropped to the map rect.
            tp = DST / 'thumbs' / ('%s-%s.png' % (fid, th))
            img = _compose(SRC, [layers['base'], layers['outer'], layers['inner']] + [layers[e] for e in eids])
            box = (200, 150, 200 + w * 100, 150 + h * 75)
            crop = img.crop(box)
            prev_rel = [p for p in t['statePreviews'] if p.endswith('stage-0.png')][0]
            prev = by_id.get('%s-preview-%s-stage-0' % (fid, th))
            if prev is None or sha(SRC / prev_rel) != prev['sha256']: die('stage-0 preview sha ' + prev_rel)
            with Image.open(SRC / prev_rel) as pv:
                pcrop = pv.convert('RGB').crop(box)
            diff = sum(ImageStat.Stat(ImageChops.difference(crop.convert('RGB'), pcrop)).mean) / 3.0
            if diff > THUMB_MAX_DIFF: die('composite differs from the stage-0 preview %s %s: %.2f' % (fid, th, diff))
            small = crop.convert('RGB').resize((THUMB_W, round(THUMB_W * crop.size[1] / crop.size[0])), Image.LANCZOS)
            if check:
                if not tp.exists(): die('thumbnail missing ' + str(tp))
                with Image.open(tp) as old:
                    if old.size != small.size or sum(ImageStat.Stat(ImageChops.difference(old.convert('RGB'), small)).mean) / 3.0 > 0.5:
                        die('thumbnail differs ' + str(tp))
            else:
                tp.parent.mkdir(parents=True, exist_ok=True)
                small.save(tp, optimize=True)
                _write_import(tp)
            thumbs['%s-%s' % (fid, th)] = {'path': 'res://' + str(tp.relative_to(P)), 'stage0_mean_abs_diff': round(diff, 3), 'size': list(small.size)}
            out['thumb'] = 'res://' + str(tp.relative_to(P))
            entry[th] = out
        entry['expansions'] = eids
        table[fid] = entry
    lines = ['extends RefCounted',
             '## GENERATED by docs/formal-art/terrain_v2_import.py from research/2026-10-30-ui-design-pack/',
             '## terrain-production-v2/manifest.json (design status: review, visualResult needs-fix, not user-approved).',
             '## Do not edit by hand. Per field: a 2-cell padded canvas (art cell 100x75, map cell (0,0) at ORIGIN);',
             '## layers bottom -> top: base (opaque cleared ground) -> outer -> inner (permanent) -> one obstacle layer',
             '## per expansion id (hidden once that id is bought). Display only: buildability / hits / purchase stay',
             '## fields.json + World.land; never read collision from these pixels.',
             'const VERSION := "terrain-production-v2"',
             'const ART_CELL := Vector2(100, 75)',
             'const ORIGIN := Vector2(200, 150)',
             '## FIELDS[id] = {canvas, origin, cell, visual_status, expansions, day: {base, outer, inner, <eid>.., thumb}, night: {..}}',
             'const FIELDS := ' + json.dumps(table, ensure_ascii=False, indent='\t'),
             '']
    text = '\n'.join(lines)
    if check:
        if GD.read_text() != text: die('generated table differs')
        print('TERRAIN-V2 CHECK PASS (70 layers, 12 thumbnails, table)')
        return
    GD.write_text(text)
    gen = json.loads((SRC / m['sourceProvenance']).read_text()) if (SRC / m['sourceProvenance']).exists() else []
    REC.write_text(json.dumps({
        'version': 'terrain-production-v2', 'design_status_at_import': m['status'], 'visual_result': m['visualResult'],
        'user_visual_approved': m['userVisualApproved'], 'independent_review': m['independentReview'], 'production_ready': m['productionReady'],
        'source_manifest': str((SRC / 'manifest.json').relative_to(SRC.parents[2])), 'source_manifest_sha256': sha(SRC / 'manifest.json'),
        'fields_json_sha256': m['sourceFieldsSha256'],
        'provenance': 'regional paintings and cleared-ground materials made with an image-generation tool by the design task (prompts / '
                      'references: %s, %s; %d paint jobs), composited and owner-clipped by the package scripts; no third-party '
                      'stock imagery listed' % (m['sourceProvenance'], m['groundProvenance'], len(gen)),
        'licence': 'internal design asset; usage terms of the image-generation tool output must be confirmed before any public '
                   'release (release is not authorised); temporary for the R7 review candidate',
        'use': 'map terrain layers (FieldView) and region thumbnails (FieldThumbnail)',
        'replacement_node': 'stays until the user\'s visual review of terrain v2 (visualResult needs-fix); a revised delivery is '
                            'imported into a new versioned directory; release check before any publication',
        'derived': {'thumbnails': thumbs, 'rule': 'base + outer + inner + every obstacle (stage 0), map-rect crop, Lanczos to %d px wide' % THUMB_W},
        'assets': rows}, ensure_ascii=False, indent=1) + '\n')
    print('TERRAIN-V2 IMPORT PASS: 70 layers + 12 thumbnails ->', DST.relative_to(P), '; table ->', GD.relative_to(P))


def _compose(root, rels):
    base = None
    for r in rels:
        with Image.open(root / r) as im:
            im = im.convert('RGBA')
            base = im if base is None else Image.alpha_composite(base, im)
    return base


def _write_import(d):
    di = Path(str(d) + '.import')
    if di.exists() and 'path="res://.godot/imported/' in di.read_text():
        return  # keep the engine-completed .import (uid / remap) committed after the first import
    t = IMPORT_TEMPLATE.read_text()
    t = re.sub(r'^uid=.*\n', '', t, flags=re.M)
    t = re.sub(r'^path=.*\n', '', t, flags=re.M)
    t = re.sub(r'^dest_files=.*\n', '', t, flags=re.M)
    t = re.sub(r'^source_file=.*$', 'source_file="res://%s"' % d.relative_to(P), t, flags=re.M)
    di.write_text(t)


if __name__ == '__main__':
    main()
