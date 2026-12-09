#!/usr/bin/env python3
"""UI-IMPL-R3 R9a: terrain-production-v3 importer (V-P1-01; design status review, visualResult pass, NOT
user-approved). Template: terrain_v2_import.py (kept, with assets/formal/terrain-v2 and terrain_v2.gd, as history).

Source of truth: research/2026-10-30-ui-design-pack/terrain-production-v3/manifest.json (schema
ef-terrain-production/2). Differences from v2 handled here: the base role is "clearable-ground" and RGBA (ground
of the initial + expansion areas only); base + permanentOuter + permanentInner rebuild the opaque continuous
clean landscape (gated: every pixel alpha 255).
- Gates: manifest version / schema; sourceFieldsSha256 == the product's content fields.json (the logic the
  layers were cut for); every runtime layer's sha256 / role / canvas / map origin / cell / pixel size
  (clearable-ground 12, permanent 24, removable-obstacle 34 = 70);
  field canvas and origin match the approved art margin; cell size is 100 x 75.
  Every content expansion of a field has exactly one obstacle layer per theme.
- Copies the 70 PNGs, names kept, into the NEW versioned directory assets/formal/terrain-v3/<F>/<theme>/
  (terrain-v2 and the FT09 composites are not touched). .import = the same settings as the adopted
  whole-field composites (lossless, mipmaps); an engine-completed .import (uid / remap) is kept.
- Derives 12 thumbnails (assets/formal/terrain-v3/thumbs/<F>-<theme>.png): base + both permanent layers +
  every obstacle (the initial, nothing-bought state), cropped to the map rect, 480 px wide. Checked against
  the package's own <theme>-stage-0 preview (same crop) — mean abs channel difference recorded and gated.
- Writes src/formal/ui/terrain_v3.gd (GENERATED) and docs/formal-art/terrain-v3-import-record.json.
For #20, the F01 candidate layers come from the pinned delivery record. Its original map crop is
checked against the original stage-0 preview. --f01-root can point to the extracted ZIP for import.
Usage: python3 docs/formal-art/terrain_v3_import.py [--check] [--source DIR] [--f01-root DIR]
"""
import argparse, hashlib, json, re, shutil
from pathlib import Path
from PIL import Image, ImageChops, ImageStat
P = Path(__file__).resolve().parents[2]
SOURCE_RECORD_PATH = Path('research/2026-10-30-ui-design-pack/terrain-production-v3')
SRC = P.parents[1] / SOURCE_RECORD_PATH
DST = P / 'assets/formal/terrain-v3'
GD = P / 'src/formal/ui/terrain_v3.gd'
REC = P / 'docs/formal-art/terrain-v3-import-record.json'
FIELDS = P / 'content/formal-f1-content-1.0.1/fields.json'
IMPORT_TEMPLATE = P / 'assets/formal/fields/F01-v006/F01-whole-day.png.import'
THUMB_W = 480
THUMB_MAX_DIFF = 2.0  # mean abs channel difference vs the package stage-0 preview (0..255); same rule as v2
ROLES = {'base': 'clearable-ground', 'outer': 'permanent', 'inner': 'permanent'}  # obstacles: removable-obstacle
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def die(message):
    raise SystemExit('TERRAIN-V3 IMPORT FAIL: ' + message)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--check', action='store_true')
    parser.add_argument('--source', type=Path, default=SRC, help='Original terrain-production-v3 source directory')
    parser.add_argument('--f01-root', type=Path, default=P, help='Root of the extracted F01 delivery, defaults to the checked-in assets')
    args = parser.parse_args()
    check = args.check
    source_dir = args.source.resolve()
    delivery_file = P / 'docs/formal-art/f01-terrain-delivery.json'
    delivery = json.loads(delivery_file.read_text())
    if delivery['canvas'] != [2060, 1566] or delivery['origin'] != [230, 333]:
        die('F01 delivery geometry')
    delivered = delivery['sha256']
    m = json.loads((source_dir / 'manifest.json').read_text())
    if m.get('version') != 'terrain-production-v3' or m.get('schema') != 'ef-terrain-production/2': die('manifest version / schema')
    if m.get('userVisualApproved') is not False: die('unexpected userVisualApproved (the record must not claim approval)')
    if m['sourceFieldsSha256'] != sha(FIELDS): die('fields.json differs from the one the layers were cut for')
    content = {f['id']: f for f in json.loads(FIELDS.read_text())['fields']}
    by_id = {a['id']: a for a in m['assets']}
    rt = [a for a in m['assets'] if a['role'] in ('clearable-ground', 'permanent', 'removable-obstacle')]
    if len(rt) != 70: die('runtime layer count %d' % len(rt))
    table, rows, thumbs, opaque, ground_rows = {}, [], {}, {}, {}
    for f in m['fields']:
        fid = f['id']; c = content.get(fid)
        if c is None: die('field not in content: ' + fid)
        w, h = c['width'], c['height']
        if f['grid'] != [w, h]: die('grid differs ' + fid)
        expected_canvas = [(w + 4) * 100, (h + 4) * 75]
        expected_origin = [200, 150]
        if fid == 'F01' and f['canvasPx'] == [2060, 1566]:
            expected_canvas = [2060, 1566]
            expected_origin = [230, 333]
        if f['canvasPx'] != expected_canvas or f['mapOriginPx'] != expected_origin:
            die('unexpected canvas or map origin ' + fid)
        if f['cellPx'] != [100, 75]: die('cell differs ' + fid)
        source_origin = list(f['mapOriginPx'])
        revised = fid == 'F01'
        if revised:
            expected_canvas = delivery['canvas']
            expected_origin = delivery['origin']
        eids = [e['id'] for e in c['expansions']]
        if sorted(e['id'] for e in f['expansions']) != sorted(eids): die('expansion ids differ ' + fid)
        entry = {'canvas': expected_canvas, 'origin': expected_origin, 'cell': f['cellPx'], 'visual_status': delivery['revision'] if revised else f.get('visualStatus', '')}
        for th in ('day', 'night'):
            t = f['themes'][th]
            if t.get('overhang') or t.get('lighting'): die('unexpected overhang / lighting layers ' + fid)
            if sorted(t['obstacles']) != sorted(eids): die('obstacle layers != expansions %s %s' % (fid, th))
            layers = {'base': t['base'], 'outer': t['permanentOuter'], 'inner': t['permanentInner']}
            for e in eids: layers[e] = t['obstacles'][e]
            out, sources = {}, {}
            for k, rel in layers.items():
                a = next((x for x in rt if x['file'] == rel), None)
                if a is None: die('layer not in the asset list: ' + rel)
                if a['canvasPx'] != f['canvasPx'] or a['theme'] != th or a['field'] != fid: die('layer metadata ' + rel)
                if a['role'] != ROLES.get(k, 'removable-obstacle') or (k in eids and a.get('owner') != k): die('layer role / owner ' + rel)
                if a['mapOriginPx'] != source_origin or a['cellPx'] != [100, 75] or a.get('alpha') != 'RGBA': die('layer origin / cell / alpha ' + rel)
                s = source_dir / rel
                if sha(s) != a['sha256']: die('layer sha256: ' + rel)
                d = DST / fid / th / Path(rel).name
                source_name = str(SOURCE_RECORD_PATH / rel)
                source_hash = a['sha256']
                if revised:
                    source_name = d.relative_to(P).as_posix()
                    source_hash = delivered[source_name]
                    s = args.f01_root / source_name
                    if sha(s) != source_hash: die('F01 candidate sha256: ' + source_name)
                sources[k] = s
                with Image.open(s) as im:
                    if list(im.size) != expected_canvas: die('layer pixel size ' + rel)
                    if im.mode != 'RGBA': die('layer mode (RGBA expected) ' + rel)
                out[k] = 'res://' + str(d.relative_to(P))
                rows.append({'id': a['id'], 'role': a['role'], 'owner': a.get('owner'), 'from': source_name,
                             'sha256': source_hash, 'source_svg_sha256': None if revised else a.get('sourceSha256'), 'to': str(d.relative_to(P))})
                if check:
                    if not d.exists() or sha(d) != source_hash: die('committed copy differs: ' + str(d))
                    di = Path(str(d) + '.import')
                    if not di.exists() or 'mipmaps/generate=true' not in di.read_text() or 'path="res://.godot/imported/' not in di.read_text():
                        die('import settings / remap missing: ' + str(di))
                else:
                    d.parent.mkdir(parents=True, exist_ok=True)
                    if not d.is_file() or sha(d) != source_hash: shutil.copyfile(s, d)
                    _write_import(d)
            # Thumbnail: the initial (nothing bought) state, cropped to the map rect.
            tp = DST / 'thumbs' / ('%s-%s.png' % (fid, th))
            ground = _compose([sources['base'], sources['outer'], sources['inner']])
            amin = ground.getchannel('A').getextrema()[0]
            if amin != 255: die('base + outer + inner is not opaque everywhere %s %s (min alpha %d)' % (fid, th, amin))
            opaque[fid + '-' + th] = True
            # Derived runtime ground: the exact base + outer + inner composite (opaque). Drawing the three RGBA layers
            # separately leaves a filtered seam where their complementary edges meet at map scale (R9a, measured);
            # one pre-composited opaque ground is pixel-identical at native size and seam-free when scaled.
            gp = DST / fid / th / 'ground-composite.png'
            g_rgb = ground.convert('RGB')
            if revised:
                source_ground = args.f01_root / gp.relative_to(P)
                if sha(source_ground) != delivered[gp.relative_to(P).as_posix()]: die('F01 ground digest')
                if not check and source_ground.resolve() != gp.resolve(): shutil.copyfile(source_ground, gp)
                if sha(gp) != delivered[gp.relative_to(P).as_posix()]: die('committed F01 ground digest')
            if check or revised:
                if not gp.exists(): die('ground composite missing ' + str(gp))
                with Image.open(gp) as old:
                    if old.convert('RGB').tobytes() != g_rgb.tobytes(): die('ground composite differs ' + str(gp))
                if not check:
                    _write_import(gp)
                gi = Path(str(gp) + '.import')
                if check and (not gi.exists() or 'path="res://.godot/imported/' not in gi.read_text()): die('import settings / remap missing: ' + str(gi))
            else:
                gp.parent.mkdir(parents=True, exist_ok=True)
                _save_if_changed(g_rgb, gp)
                _write_import(gp)
            ground_rows['%s-%s' % (fid, th)] = {'path': str(gp.relative_to(P)), 'sha256': sha(gp), 'rule': 'alpha_composite(base, outer, inner), opaque, RGB'}
            img = _compose([sources['base'], sources['outer'], sources['inner']] + [sources[e] for e in eids])
            ox, oy = expected_origin
            box = (ox, oy, ox + w * 100, oy + h * 75)
            crop = img.crop(box)
            prev_rel = [p for p in t['statePreviews'] if p.endswith('stage-0.png')][0]
            prev = by_id.get('%s-preview-%s-stage-0' % (fid, th))
            if prev is None or sha(source_dir / prev_rel) != prev['sha256']: die('stage-0 preview sha ' + prev_rel)
            with Image.open(source_dir / prev_rel) as pv:
                sx, sy = source_origin
                pcrop = pv.convert('RGB').crop((sx, sy, sx + w * 100, sy + h * 75))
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
                _save_if_changed(small, tp)
                _write_import(tp)
            thumbs['%s-%s' % (fid, th)] = {'path': 'res://' + str(tp.relative_to(P)), 'stage0_mean_abs_diff': round(diff, 3), 'size': list(small.size)}
            out['thumb'] = 'res://' + str(tp.relative_to(P))
            out['ground'] = 'res://' + str(gp.relative_to(P))
            entry[th] = out
        entry['expansions'] = eids
        table[fid] = entry
    lines = ['extends RefCounted',
             '## GENERATED by docs/formal-art/terrain_v3_import.py from research/2026-10-30-ui-design-pack/',
             '## terrain-production-v3/manifest.json (design status: review, visualResult pass, NOT user-approved).',
             '## Do not edit by hand. Each field specifies its canvas and the art-pixel origin of map cell (0,0).',
             '## layers bottom -> top: base (RGBA clearable ground) -> outer -> inner (permanent; the three together are',
             '## the opaque continuous ground; the product draws their exact pre-composite "ground") -> one obstacle layer',
             '## per expansion id (hidden once that id is bought). Display only: buildability / hits / purchase stay',
             '## fields.json + World.land; never read collision from these pixels.',
             'const VERSION := "terrain-production-v3"',
             'const ART_CELL := Vector2(100, 75)',
             'const ORIGIN := Vector2(200, 150)',
             '## FIELDS[id] = {canvas, origin, cell, visual_status, expansions, day: {base, outer, inner, <eid>.., thumb, ground}, night: {..}}',
             'const FIELDS := ' + json.dumps(table, ensure_ascii=False, indent='\t'),
             '']
    text = '\n'.join(lines)
    if check:
        if GD.read_text() != text: die('generated table differs')
    else:
        GD.write_text(text)
    done = json.loads((source_dir.parent / 'design-terrain-production-v3.done').read_text())
    record = json.dumps({
        'version': 'terrain-production-v3', 'schema': m['schema'],
        'design_status_at_import': m['status'], 'visual_result': m['visualResult'], 'design_done_visual_result': done.get('visualResult'),
        'userVisualApproved': False, 'user_visual_approved_note': 'NOT approved by the user; design self-review / independent thumbnail review only',
        'independent_review': m['independentReview'], 'production_ready': m['productionReady'],
        'productIntegrated': 'candidate (UI-IMPL-R3 R9a, local branch feature/ui-design-pack-r9; replaces terrain-v2 as the drawn layers; not accepted, not released)',
        'source_manifest': str(SOURCE_RECORD_PATH / 'manifest.json'), 'source_manifest_sha256': sha(source_dir / 'manifest.json'),
        'f01_revision': {'record': str(delivery_file.relative_to(P)), 'archive_sha256': delivery['archive_sha256'],
                         'source': delivery['revision'] + ' from Ash, based on the original terrain-v3 field',
                         'visual_status': 'candidate for review'},
        'fields_json_sha256': m['sourceFieldsSha256'],
        'ground_opaque_check': opaque,
        'provenance': 'regional sources made with an image-generation tool (imagegen) by the design task; prompts / hashes / reconstruction: %s, %s; no third-party stock imagery listed' % (m['sourceProvenance'], m['compositionSource']),
        'licence': 'internal design asset; usage terms of the image-generation output must be confirmed before any public release (release is not authorised)',
        'use': 'map terrain layers (FieldView) and region thumbnails (FieldThumbnail)',
        'replacement_plan': 'terrain-v3 is the candidate drawn by the product from R9a; terrain-v2 (assets/formal/terrain-v2, terrain_v2.gd, terrain-v2-import-record.json) stays in the tree as history, not drawn. If the user rejects v3, a revised delivery is imported into a new versioned directory (terrain-v4) or the product reverts to the previous table; release check (image-generation terms, package size) before any publication',
        'derived': {'ground_composites': ground_rows, 'ground_rule': 'runtime draws ground-composite.png (= base + outer + inner, exact, opaque) under the obstacle layers; the three source layers stay imported and gated',
                    'thumbnails': thumbs, 'rule': 'base + outer + inner + every obstacle (stage 0), map-rect crop, Lanczos to %d px wide; mean abs diff vs stage-0 preview <= %.1f' % (THUMB_W, THUMB_MAX_DIFF)},
        'assets': rows}, ensure_ascii=False, indent=1) + '\n'
    if check:
        if REC.read_text() != record: die('import record differs')
        print('TERRAIN-V3 CHECK PASS (70 layers, 12 opaque ground composites, 12 thumbnails, table and provenance)')
        return
    REC.write_text(record)
    print('TERRAIN-V3 IMPORT PASS: 70 layers + 12 thumbnails ->', DST.relative_to(P), '; table ->', GD.relative_to(P))


def _save_if_changed(image, path):
    if path.exists():
        with Image.open(path) as old:
            if old.mode == image.mode and old.size == image.size and old.tobytes() == image.tobytes():
                return
    image.save(path, optimize=True)


def _compose(rels):
    base = None
    for r in rels:
        with Image.open(r) as im:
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
