"""Decode the five v005 CompressedTexture2D files (.ctex) written by a run's source-after import and count the
opaque pixels of mip level 0, next to the package preview (reference/<K>-r0-day.png, 1x canvas) of the same kind.
Godot 4 .ctex: 'GST2', u32 version, u32 w, u32 h, u32 flags, u32 mip limit, 3 x u32 reserved; then the image:
u32 data format, u16 w, u16 h, u32 mipmaps, u32 image format, and u32 size + payload per level. The level-0
payload is WebP (decoded with dwebp to a temporary PNG) or PNG. Alpha counted at >= 128 and > 0; the texture is
the 2x canvas (svg/scale 2.0), so the expected opaque count is about 4x the preview's.
usage: python3 -B artC_ctex.py <run dir> <out json>"""
import hashlib
import json
import pathlib
import shutil
import struct
import subprocess
import sys
import tempfile
import zlib

KINDS = ['C1', 'S1', 'C3', 'G2', 'G3']


def png_rgba(b):
    q, idat, ihdr = 8, b'', None
    while q < len(b):
        n = struct.unpack('>I', b[q:q + 4])[0]
        t, d = b[q + 4:q + 8], b[q + 8:q + 8 + n]
        if t == b'IHDR':
            ihdr = struct.unpack('>IIBBBBB', d)
        if t == b'IDAT':
            idat += d
        q += 12 + n
    w, h, bd, ct = ihdr[:4]
    assert bd == 8 and ct in (2, 6) and ihdr[6] == 0, ihdr
    ch = 4 if ct == 6 else 3
    raw, stride = zlib.decompress(idat), w * ch
    prev, a128, a1 = bytearray(stride), 0, 0
    for y in range(h):
        ft = raw[y * (stride + 1)]
        line = bytearray(raw[y * (stride + 1) + 1:(y + 1) * (stride + 1)])
        for i in range(stride):
            a = line[i - ch] if i >= ch else 0
            up = prev[i]
            c = prev[i - ch] if i >= ch else 0
            if ft == 1: line[i] = (line[i] + a) & 255
            elif ft == 2: line[i] = (line[i] + up) & 255
            elif ft == 3: line[i] = (line[i] + ((a + up) >> 1)) & 255
            elif ft == 4:
                pp = a + up - c
                pa, pb, pc = abs(pp - a), abs(pp - up), abs(pp - c)
                line[i] = (line[i] + (a if pa <= pb and pa <= pc else (up if pb <= pc else c))) & 255
        if ch == 4:
            al = line[3::4]
            a128 += sum(1 for v in al if v >= 128)
            a1 += sum(1 for v in al if v)
        else:
            a128 += w
            a1 += w
        prev = line
    return {'size': [w, h], 'color_type': ct, 'alpha_ge_128': a128, 'alpha_gt_0': a1}


def main():
    run, out = pathlib.Path(sys.argv[1]).resolve(), pathlib.Path(sys.argv[2])
    imp = run/'source-after/.godot/imported'
    dwebp = shutil.which('dwebp')
    res = {'run': run.name, 'dwebp': dwebp, 'kinds': {}}
    for k in KINDS:
        hits = sorted(imp.glob('%s-r0-day-v005-proposal.svg-*.ctex' % k))
        assert len(hits) == 1, (k, hits)
        b = hits[0].read_bytes()
        assert b[:4] == b'GST2'
        v, w, h = struct.unpack('<3I', b[4:16])
        df, iw, ih, mips, fmt = struct.unpack('<IHHII', b[36:52])
        sz = struct.unpack('<I', b[52:56])[0]
        payload = b[56:56 + sz]
        row = {'ctex': hits[0].name, 'bytes': len(b), 'sha256': hashlib.sha256(b).hexdigest(), 'version': v,
               'size': [w, h], 'data_format': df, 'image_size': [iw, ih], 'mipmaps': mips, 'image_format': fmt,
               'level0_bytes': sz}
        if payload[:4] == b'RIFF' and payload[8:12] == b'WEBP':
            row['level0_codec'] = 'webp'
            with tempfile.TemporaryDirectory() as td:
                (pathlib.Path(td)/'l0.webp').write_bytes(payload)
                subprocess.run([dwebp, '-quiet', str(pathlib.Path(td)/'l0.webp'), '-o',
                                str(pathlib.Path(td)/'l0.png')], check=True)
                row['level0'] = png_rgba((pathlib.Path(td)/'l0.png').read_bytes())
        elif payload[:4] == b'\x89PNG':
            row['level0_codec'] = 'png'
            row['level0'] = png_rgba(payload)
        else:
            row['level0_codec'] = 'other: ' + payload[:12].hex()
        ref = run/'reference'/('%s-r0-day.png' % k)
        if ref.exists():
            row['reference'] = dict(png_rgba(ref.read_bytes()), file='reference/' + ref.name)
            if 'level0' in row:
                row['opaque_ratio_vs_4x_reference'] = round(row['level0']['alpha_ge_128'] /
                                                            (4 * row['reference']['alpha_ge_128']), 4)
        res['kinds'][k] = row
    shas = [r['sha256'] for r in res['kinds'].values()]
    res['distinct_ctex'] = len(set(shas))
    res['blank'] = [k for k, r in res['kinds'].items() if r.get('level0', {}).get('alpha_gt_0', 0) == 0]
    out.write_text(json.dumps(res, indent=1) + '\n')
    print(json.dumps({k: [r['bytes'], r.get('level0', {}).get('alpha_ge_128'), r.get('opaque_ratio_vs_4x_reference')]
                      for k, r in res['kinds'].items()}), 'distinct', res['distinct_ctex'], 'blank', res['blank'])


main()
