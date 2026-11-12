"""Classify raw Godot errors; unknown ordinary errors always block, not just script errors."""
import re

KNOWN_IMPORT = {
    "ERROR: Cannot open file 'res://formal_main.tscn'.": 'at: load (scene/resources/resource_format_text.cpp:1442)',
    'ERROR: Failed loading resource: res://formal_main.tscn.': 'at: _load (core/io/resource_loader.cpp:317)',
}

def classify(stdout, stderr, job):
    records = []
    known_counts = {message: 0 for message in KNOWN_IMPORT}
    for stream, raw in [('stdout', stdout), ('stderr', stderr)]:
        text = raw.decode('utf-8', errors='replace') if isinstance(raw, bytes) else raw
        text = re.sub(r'\x1b\[[0-9;]*m', '', text)
        lines = text.splitlines()
        starts = [i for i,line in enumerate(lines) if 'ERROR:' in line]
        for pos,i in enumerate(starts):
            end = starts[pos+1] if pos+1<len(starts) else len(lines)
            message = lines[i].strip()
            block = '\n'.join(lines[i:end])
            product = 'res://src/' in block
            known = (job == 'import' and stream == 'stderr' and message in KNOWN_IMPORT
                     and KNOWN_IMPORT[message] in block and not product
                     and known_counts[message] == 0)
            if known: known_counts[message] += 1
            records.append({'stream':stream,'line':i+1,'message':message,
                            'category':'known_import_missing_scene' if known else 'unexplained_error',
                            'product_trace':product,'script_error':'SCRIPT ERROR:' in message})
    unknown = sum(r['category']=='unexplained_error' for r in records)
    return {'total':len(records),'known_import':known_counts,'unexplained':unknown,
            'product_trace_errors':sum(r['product_trace'] for r in records),
            'script_errors':sum(r['script_error'] for r in records),
            'pass':unknown==0,'records':records}

def job_ok(job, errors):
    return (job['exit']==0 and not job['timeout'] and not job['script_errors']
            and errors['pass'] and (job['name']=='import' or
            (job.get('checks',0)>0 and job.get('failures')==0)))

def attempt_ok(root):
    import json
    final=json.loads((root/'final-integrity.json').read_text())
    # Re-read raw logs, never trust only an older boolean or precomputed error count.
    return final['pass'] and final['source_unchanged'] and all(
        job_ok(j, classify((root/'jobs'/j['name']/'stdout.txt').read_bytes(),
                           (root/'jobs'/j['name']/'stderr.txt').read_bytes(), j['name']))
        for j in final['jobs'])
