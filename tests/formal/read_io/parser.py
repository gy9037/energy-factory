"""Fail-closed fs_usage reader. Pure analysis: never starts a tracer or opens a socket.

PROCESS.nnn is a thread ID, not a PID. PID attribution requires the externally
recorded exact, sole-PID root-tracer argv; thread IDs are retained independently.
Unknown format/ownership/timing/path is evidence debt, never an empty-zero PASS.
"""
import argparse
import datetime as dt
import hashlib
import json
import re
from pathlib import Path

TRACE_ARGS = ['/usr/bin/fs_usage', '-w', '-f', 'filesys', '-f', 'network', '-t', '60']
NEEDED = {'open', 'read', 'write', 'fsync', 'mmap', 'connect', 'accept', 'send', 'recv'}
LINE = re.compile(r'^(\d\d:\d\d:\d\d\.\d{6})\s+(\S+)\s+(.*?)\s+(\d+\.\d+)\s*(?:W\s+)?(\S+)\.(\d+)\s*$')
FD = re.compile(r'\bF=(0x[0-9a-fA-F]+|\d+)\b')


def syscall(call):
    c = call.lower().removesuffix('_nocancel')
    for name, pattern in [
        ('open', r'open(?:at)?'), ('read', r'(?:pread|read)(?:v)?'),
        ('write', r'(?:pwrite|write)(?:v)?'), ('fsync', r'(?:f|fullf)sync'),
        ('mmap', r'(?:mmap|map_fd)'), ('connect', r'connect(?:x)?'),
        ('accept', r'accept(?:4)?'), ('send', r'send(?:to|msg)?'),
        ('recv', r'recv(?:from|msg)?'), ('close', r'close'),
        ('socket', r'(?:socket|bind|listen|shutdown|getsockname|setsockopt)'),
        ('wait', r'(?:kevent|kevent64|select|poll|pselect)')]:
        if re.fullmatch(pattern, c):
            return name
    return 'other'


def intervals(markers):
    pending, spans, errors = {}, [], []
    previous = None
    for row in markers:
        try:
            clock = row['clock']
            assert 0 <= clock['hi_us'] - clock['lo_us'] <= 2000
            if previous:
                # Wall/monotonic delta disagreement detects jumps without changing either clock.
                assert abs((clock['lo_us']-previous['lo_us']) -
                           (clock['mono_us']-previous['mono_us'])) <= 2000
            previous = clock
            key = row['id']
            if row['edge'] == 'enter':
                assert key not in pending
                pending[key] = row
            else:
                start = pending.pop(key)
                assert (row['kind'], row['label']) == (start['kind'], start['label'])
                assert clock['lo_us'] >= start['clock']['hi_us']
                spans.append(dict(id=key, kind=row['kind'], label=row['label'],
                                  start=start['clock']['lo_us'], end=clock['hi_us'],
                                  inner_start=start['clock']['hi_us'], inner_end=clock['lo_us']))
        except (KeyError, AssertionError, TypeError):
            errors.append('invalid/unpaired/clock-discontinuous marker')
    if pending:
        errors.append('missing marker exit')
    return spans, errors


def analyze(trace, markers, provenance, manifest):
    # fs_usage paths can contain arbitrary bytes. Keep the exact byte identity;
    # surrogateescape is reversible, and each undecodable line fails closed.
    raw_trace = trace if isinstance(trace, bytes) else trace.encode('utf-8', errors='surrogateescape')
    trace = raw_trace.decode('utf-8', errors='surrogateescape')
    errors, violations, events = [], [], []
    pid = markers.get('pid')
    if not (provenance.get('uid') == 0 and provenance.get('argv') == TRACE_ARGS+[str(pid)]
            and provenance.get('game_pid') == pid and provenance.get('nonce') == markers.get('nonce')
            and provenance.get('identity_verified') is True):
        errors.append('sole target PID/root tracer provenance not verified')
    spans, bad = intervals(markers.get('markers', [])); errors += bad
    phases = [s for s in spans if s['kind'] == 'phase']
    queries = [s for s in spans if s['kind'] == 'query']
    expected = {'PC_PRE', 'BOOT', 'Q_COLD_IDS', 'Q_REPEAT_ID', 'C_FIRST_SHELL',
                'U_OPERATIONS', 'U_RESEARCH', 'U_DEVICES', 'U_REGION', 'PC_POST'}
    if {s['label'] for s in phases} != expected or len(phases) != len(expected):
        errors.append('phase inventory incomplete/duplicate')
    if markers.get('marker_overflow') or not markers.get('runtime_pass') or not queries:
        errors.append('runner/marker/query hard gate not healthy')
    if len(queries) != markers.get('query_calls'):
        errors.append('query span/call count mismatch')
    for q in queries:
        if not any(p['start'] <= q['start'] <= q['end'] <= p['end'] for p in phases):
            errors.append('query outside top-level phase')
    controls = {str(c.get('phase', '')).upper(): c for c in markers.get('controls', [])}
    seen = {p: set() for p in ('PRE', 'POST')}
    for name in seen:
        c = controls.get(name, {})
        if not (c.get('ok') is True and c.get('pid') == pid and c.get('main_tid')
                and c.get('address') == '127.0.0.1' and 0 < c.get('port', 0) < 65536
                and c.get('bytes') == 65536 and c.get('mmap_sum') == 1440
                and c.get('file') == f"rpc_{markers.get('nonce')}_{name.lower()}.bin"):
            errors.append('same-PID native control unhealthy '+name)
    if not trace.strip():
        errors.append('empty trace')
    anchor = phases[0]['start'] if phases else 0
    # Stored UTC offset is captured by the nonroot operator driver, not inferred from shell locale.
    offset = provenance.get('utc_offset_seconds', 0)
    midnight = ((anchor // 1000000 + offset) // 86400)*86400 - offset
    fds = {}  # FDs belong to the process, not an individual thread. Clear every close lifetime.
    control_fds = {}
    allow = manifest.get('c_resource_paths', [])
    for number, raw in enumerate(trace.splitlines(), 1):
        if not raw.strip():
            continue
        if any(0xdc80 <= ord(c) <= 0xdcff for c in raw):
            errors.append(f'line {number}: non-UTF8 bytes retained; attribution unresolved')
        match = LINE.match(raw.strip())
        if not match:
            # Even a lost-events warning or unknown header must be reviewed, not hidden.
            errors.append(f'line {number}: unparsed/lost/diagnostic line')
            events.append(dict(line=number, raw=raw, attribution='UNPARSED'))
            continue
        tod, call, body, duration, owner, tid = match.groups(); tid = int(tid)
        hour, minute, sec = tod.split(':')
        day_us = int((int(hour)*3600+int(minute)*60)*1000000)+int(round(float(sec)*1000000))
        at = min(((midnight+d)*1000000+day_us for d in (-86400, 0, 86400)), key=lambda t: abs(t-anchor))
        uncertainty = int(round(float(duration)*1000000))+2
        low, high = at-uncertainty, at+uncertainty
        phase_hits = [p for p in phases if low <= p['end'] and high >= p['start']]
        query_hits = [q for q in queries if low <= q['end'] and high >= q['start']]
        phase = phase_hits[0]['label'] if len(phase_hits) == 1 else 'OUTSIDE'
        event = dict(line=number, raw=raw, call=call, category=syscall(call), tid=tid,
                     owner=owner, target_pid=pid, timestamp_us=at, uncertainty_us=uncertainty,
                     phase=phase, queries=[q['id'] for q in query_hits], attribution='OUTSIDE')
        events.append(event)
        if owner not in manifest.get('process_names', ['Godot']):
            errors.append(f'line {number}: owner name unverified')
        fd_match = FD.search(body)
        fd = int(fd_match[1], 16 if fd_match[1].startswith('0x') else 10) if fd_match else None
        event['fd'] = fd
        candidates = [p for p in allow if p in body]
        path = candidates[0] if len(candidates) == 1 else None
        if event['category'] == 'open':
            fds[fd] = path
        elif not path:
            path = fds.get(fd)
        event['path'] = path
        if event['category'] == 'close':
            fds.pop(fd, None)
            control_fds.pop(fd, None)
        if phase_hits and (len(phase_hits) != 1 or not
                          phase_hits[0]['inner_start'] <= low <= high <= phase_hits[0]['inner_end']):
            errors.append(f'line {number}: top-level boundary ambiguous')
        if phase.startswith('PC_'):
            c = controls.get(phase[3:], {})
            kind = event['category']
            # File canary attribution requires exact basename on open, then its recorded FD;
            # socket attribution requires same main thread, precise control span and known FD.
            if kind == 'open' and fd == c.get('file_fd') and c.get('file', '\0') in body:
                control_fds[fd] = phase
            file_hit = (kind == 'open' and control_fds.get(fd) == phase) or (
                kind in {'read', 'write', 'fsync', 'mmap'} and fd == c.get('file_fd') and control_fds.get(fd) == phase)
            socket_hit = kind in {'connect', 'accept', 'send', 'recv'} and fd in c.get('socket_fds', [])
            if tid == c.get('main_tid') and (file_hit or socket_hit) and not re.search(r'\[\s*\d+\s*\]', body):
                seen[phase[3:]].add(kind)
                event['attribution'] = 'POSITIVE_CONTROL'
            else:
                event['attribution'] = 'CONTROL_SETUP_OR_UNRESOLVED'
            continue
        strict_q = phase.startswith('Q_') or bool(query_hits)
        if event['category'] in {'connect', 'accept', 'send', 'recv', 'socket'} and not strict_q:
            violations.append(f'line {number}: network event outside loopback positive control')
        if query_hits and not any(q['inner_start'] <= low <= high <= q['inner_end'] for q in query_hits):
            errors.append(f'line {number}: query boundary ambiguous')
        if strict_q:
            event['attribution'] = 'Q_EVENT'
            # wait syscalls do not prove disk/socket transfer, but unknown events cannot pass.
            if event['category'] == 'wait':
                errors.append(f'line {number}: wait during query needs attribution')
            else:
                violations.append(f'line {number}: event in strict Q/query window')
        elif phase.startswith(('C_', 'U_')):
            if phase.startswith('C_') and path and event['category'] in {'open', 'read', 'mmap', 'close'}:
                event['attribution'] = 'C_BOUND_LOCAL_RESOURCE'
            elif event['category'] in {'write', 'fsync', 'connect', 'accept', 'send', 'recv', 'socket'}:
                event['attribution'] = 'UNEXPECTED_WINDOW_IO'
                violations.append(f'line {number}: unexpected write/network in {phase}')
            else:
                event['attribution'] = 'UNRESOLVED_WINDOW_EVENT'
                errors.append(f'line {number}: {phase} path/purpose/thread not fully attributable')
    missing = {p: sorted(NEEDED-seen[p]) for p in seen if NEEDED-seen[p]}
    status = 'NOT RUN' if missing or not trace.strip() else ('FAIL' if violations else ('INCONCLUSIVE' if errors else 'PASS'))
    return dict(schema='read-root-io-analysis-v1', status=status, missing_controls=missing,
                controls_seen={k: sorted(v) for k, v in seen.items()}, errors=errors,
                violations=violations, events=events,
                windows={p['label']: dict(start=p['start'], end=p['end'],
                         event_lines=[e['line'] for e in events if e.get('phase') == p['label']]) for p in phases},
                trace_sha256=hashlib.sha256(raw_trace).hexdigest(),
                trace_encoding='utf-8/surrogateescape',
                undecodable_byte_count=sum(0xdc80 <= ord(c) <= 0xdcff for c in trace),
                note='No manual/native input or whole READ acceptance implied. Unknown attribution remains open.')


def main():
    ap = argparse.ArgumentParser(); ap.add_argument('run', type=Path); a = ap.parse_args(); r = a.run
    output = r/'analysis.json'
    if output.exists():
        raise SystemExit('Preserve existing analysis; use a new run for a rerun')
    result = analyze((r/'trace.txt').read_bytes(), json.loads((r/'markers.json').read_text()),
                     json.loads((r/'tracer.json').read_text()), json.loads((r/'fixed-input.json').read_text()))
    output.write_text(json.dumps(result, ensure_ascii=True, indent=2)+'\n')
    print(result['status'], 'controls missing:', result['missing_controls'],
          'violations:', len(result['violations']), 'unresolved:', len(result['errors']))


if __name__ == '__main__':
    main()
