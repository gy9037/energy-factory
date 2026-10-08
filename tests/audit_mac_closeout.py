"""Read-only audit of fixed latest Mac run; writes only a verification summary."""
import hashlib, json, pathlib, re, struct
root=pathlib.Path(__file__).resolve().parents[1]
folder=root/'docs/verification/evidence/mac-20261007T115026Z'
run=json.loads((folder/'mac-runtime.json').read_text())
assert run['result']=='pass' and run['headless'] is False
assert run['executable_sha256']=='93ac5519181bf4c7a5d14199c6575c2708716644b14447b62e913317590b6eb5'
assert run['archive_sha256']=='66c154eb7d7d17f96a476a3bfe6b4149da2ac89c48bf841426cfe3a004c18f4a'
rows=[]
for entry in run['runs']:
    label=entry['label'];raw=(folder/f'{label}-envelope.json').read_bytes()
    env=json.loads(raw);assert hashlib.sha256(env['payload'].encode()).hexdigest()==env['checksum']
    data=json.loads(env['payload']);assert data['state']==entry['state']
    assert data['revision']==entry['revision'] and data['utc_anchor']==entry['anchor']
    log=(folder/f'{label}.log').read_text()
    matches=re.findall(r'P0_SAVED revision=(\d+) ticks=(\d+) coins=(\d+) anchor=(\d+)',log)
    assert matches
    assert tuple(map(int,matches[-1]))==(data['revision'],int(data['state']['ticks']),data['state']['coins'],data['utc_anchor'])
    assert 'ERROR:' not in log
    rows.append({'label':label,'rawEnvelopeSHA256':hashlib.sha256(raw).hexdigest(),'logPairMatches':True})
assert run['runs'][0]['elapsed_wall_seconds']>=300 and run['runs'][1]['elapsed_wall_seconds']>=60
assert [x['exit'] for x in run['runs']]==[0,0,-9,0]
assert len({x['pid'] for x in run['runs']})==4
png=(folder/'mac-five-minute.png').read_bytes();assert png[:8]==b'\x89PNG\r\n\x1a\n'
summary={'gameSource':'a8f4c2a59b7ec23e2bb53f2b631c6cfcea9525b4','checks':rows,'screenshotSize':struct.unpack('>II',png[16:24]),'visualInspection':False,'desktopWindowsVerified':False}
(folder/'audit.json').write_text(json.dumps(summary,indent=2))
print(json.dumps(summary))
