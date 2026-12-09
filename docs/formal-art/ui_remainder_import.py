#!/usr/bin/env python3
"""Pinned, byte-identical SVG import. --check never writes; no PNG duplication."""
import argparse, hashlib, json, sys, xml.etree.ElementTree as ET
from pathlib import Path
P=Path(__file__).resolve().parents[2]
D=P.parents[1]/'research/art-ui-remainder-20261024'
PIN='67b7aec5e398048d1a014fdd5be9a0d90130d472d2ceeb6744e8ca616bd51835'
SEAL='4fb5d9455609fcc79c82cb2183e27277722ad6e065c383c5bcc0e94d02b4e5a5'
DEST=P/'assets/formal/ui-remainder-v1'
RECORD=P/'docs/formal-art/ui-remainder-import-record.json'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def main():
    ap=argparse.ArgumentParser();ap.add_argument('--check',action='store_true');ap.add_argument('--source',type=Path,default=D);ap.add_argument('--dest',type=Path,default=DEST);a=ap.parse_args()
    try:
        assert sha(a.source/'manifest.json')==PIN,'manifest SHA'
        assert sha(a.source/'SHA256SUMS')==SEAL,'seal SHA'
        for line in (a.source/'SHA256SUMS').read_text().splitlines():
            h,p=line.split('  ',1);assert sha(a.source/p)==h,'source member '+p
        data=json.loads((a.source/'manifest.json').read_text());ids=set();entries=[]
        for asset in data['assets']:
            id_=asset['id'];assert id_ not in ids;ids.add(id_)
            src=a.source/asset['file'];assert sha(src)==asset['sha256'],id_
            node=ET.fromstring(src.read_text());assert [int(node.get('width')),int(node.get('height'))]==asset['pixel_size']
            assert node.get('viewBox')=='0 0 %d %d'%tuple(asset['pixel_size'])
            for e in node.iter():
                assert e.tag.rsplit('}',1)[-1] not in ['image','script','foreignObject','text']
                assert not any(k.endswith('href') or 'url(' in v for k,v in e.attrib.items())
            dest=a.dest/(id_+'.svg')
            if not a.check:
                assert a.dest==DEST,'write only product asset destination'
                a.dest.mkdir(parents=True,exist_ok=True);dest.write_bytes(src.read_bytes())
            assert sha(dest)==asset['sha256'],'destination SHA '+id_
            entries.append({'id':id_,'source':asset['file'],'source_sha256':asset['sha256'],'destination':'res://assets/formal/ui-remainder-v1/'+dest.name,'destination_sha256':sha(dest),'source_size':asset['pixel_size'],'display_base_size':asset['display_size'],'anchor':asset['anchor'],'alpha':asset['alpha'],'states':asset['states'],'nine_slice_ltrb':asset['nine_slice_ltrb'],'rights':asset['rights'],'consumption_contract':asset.get('consumption_contract'),
              'consumer_status':'S1 style candidate' if asset['nine_slice_ltrb'] is not None else 'imported only; S2/S3 pending',
              'planned_consumers':asset['consumer_paths'],'sampling':'UIArt caches Image.load_svg_from_string(svg, s), s=1/1.25/1.5; texture and slice both s, no node scale; no reliance on imported q'})
        assert len(ids)==46 and len(list(a.dest.glob('*.svg')))==46
        record={'schema_version':1,'manifest_sha256':PIN,'source_seal_sha256':SEAL,'source_root':str(a.source),'assets':entries,'asset_count':46,'engine':'4.7.2.stable.official.ed1daf0bf','scope':'S1 import; not 46/46 integration','rights':data['rights']}
        if a.check:assert json.loads(RECORD.read_text())==record,'record drift'
        else:RECORD.write_text(json.dumps(record,ensure_ascii=False,indent=2)+'\n')
        print('46 SVG / 0 problems; '+('check read-only' if a.check else 'imported'))
    except Exception as e:
        print('FAIL:',e);return 1
    return 0
if __name__=='__main__':sys.exit(main())
