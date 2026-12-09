"""Synthetic format/attribution tests only. These are NOT real fs_usage evidence."""
import copy
import datetime as dt
import importlib.util
import hashlib
import json
from pathlib import Path
import unittest

spec=importlib.util.spec_from_file_location('rio_parser',Path(__file__).with_name('parser.py'))
parser=importlib.util.module_from_spec(spec); spec.loader.exec_module(parser)
BASE=int(dt.datetime(2026,10,20,12,tzinfo=dt.timezone.utc).timestamp()*1000000)
LABELS=['PC_PRE','BOOT','Q_COLD_IDS','Q_REPEAT_ID','C_FIRST_SHELL',
        'U_OPERATIONS','U_RESEARCH','U_DEVICES','U_REGION','PC_POST']


def marker(edge,kind,label,n,at):
    return dict(edge=edge,kind=kind,label=label,id=n,
                clock=dict(lo_us=BASE+int(at*1000000),hi_us=BASE+int(at*1000000),mono_us=int(at*1000000)))


def line(at,call,body='',tid=444):
    time=(dt.datetime.fromtimestamp(BASE/1000000+at,dt.timezone.utc)+dt.timedelta(hours=8)).strftime('%H:%M:%S.%f')
    return f'{time} {call} {body} 0.000001 Godot.{tid}'


def fixture():
    rows=[]
    for n,label in enumerate(LABELS):
        rows += [marker('enter','phase',label,n+1,n*2+.1),marker('exit','phase',label,n+1,n*2+1.9)]
    rows += [marker('enter','query','observation_view',100,4.5),marker('exit','query','observation_view',100,5.5)]
    rows.sort(key=lambda r:r['clock']['mono_us'])
    controls=[dict(ok=True,pid=123,main_tid=444,phase=p,file=f'rpc_abcdef123456_{p}.bin',
                   file_fd=9,socket_fds=[10,11,12],address='127.0.0.1',port=34567,bytes=65536,mmap_sum=1440) for p in ['pre','post']]
    markers=dict(pid=123,nonce='abcdef123456',markers=rows,query_calls=1,controls=controls,runtime_pass=True,marker_overflow=False)
    provenance=dict(uid=0,argv=parser.TRACE_ARGS+['123'],game_pid=123,nonce=markers['nonce'],identity_verified=True,utc_offset_seconds=28800)
    manifest=dict(c_resource_paths=['/sandbox/source/asset.ctex'],process_names=['Godot'])
    lines=[]
    for offset,p in [(0,'pre'),(18,'post')]:
        for i,(call,body) in enumerate([
            ('open',f'F=9 /sandbox/rpc_abcdef123456_{p}.bin'),('write','F=9 B=65536'),
            ('fsync','F=9'),('read','F=9 B=65536'),('mmap','F=9'),('close','F=9'),
            ('connect','F=11 127.0.0.1:34567'),('accept','F=10'),('sendto','F=11 B=4'),('recvfrom','F=12 B=4')]):
            lines.append(line(offset+.3+i*.05,call,body))
    return '\n'.join(lines)+'\n',markers,provenance,manifest


class ParserTests(unittest.TestCase):
    def run_case(self, extra='', change=None):
        t,m,p,f=fixture()
        if change: t,m,p,f=change(t,m,p,f)
        return parser.analyze(t+extra,m,p,f)

    def test_synthetic_healthy_and_tid_not_pid(self):
        r=self.run_case(); self.assertEqual(r['status'],'PASS'); self.assertEqual(r['events'][0]['tid'],444)
        self.assertEqual(r['events'][0]['target_pid'],123)

    def test_empty_never_zero(self):
        t,m,p,f=fixture(); r=parser.analyze('',m,p,f)
        self.assertEqual(r['status'],'NOT RUN')

    def test_bytes_keep_original_trace_hash(self):
        t,m,p,f=fixture(); raw=t.encode('utf-8')
        r=parser.analyze(raw,m,p,f)
        self.assertEqual(r['status'],'PASS')
        self.assertEqual(r['trace_sha256'],hashlib.sha256(raw).hexdigest())
        self.assertEqual(r['undecodable_byte_count'],0)

    def test_non_utf8_is_lossless_serializable_and_never_passes(self):
        t,m,p,f=fixture()
        extra=line(25,'read','F=19 /invalid-BYTES').encode().replace(b'BYTES',b'\x8f\xff')
        raw=t.encode()+extra+b'\n'
        r=parser.analyze(raw,m,p,f)
        self.assertEqual(r['status'],'INCONCLUSIVE')
        self.assertEqual(r['trace_sha256'],hashlib.sha256(raw).hexdigest())
        self.assertEqual(r['undecodable_byte_count'],2)
        saved=json.loads(json.dumps(r,ensure_ascii=True))
        self.assertEqual(saved['events'][-1]['raw'].encode('utf-8',errors='surrogateescape'),extra)
        self.assertTrue(any('non-UTF8' in e for e in saved['errors']))

    def test_every_control_required_at_both_ends(self):
        t,m,p,f=fixture()
        for phase in ['PC_PRE','PC_POST']:
            for required in parser.NEEDED:
                with self.subTest(phase=phase,required=required):
                    lines=t.splitlines()
                    at=0 if phase=='PC_PRE' else 10
                    for i in range(at,at+10):
                        if parser.syscall(parser.LINE.match(lines[i]).group(2))==required: lines[i]=''
                    r=parser.analyze('\n'.join(lines),m,p,f)
                    self.assertEqual(r['status'],'NOT RUN'); self.assertIn(required,r['missing_controls'][phase[3:]])

    def test_query_disk_and_network_are_failures(self):
        for call in ['open','read','write','fsync','mmap','connect','sendto','getattrlist']:
            with self.subTest(call=call):
                self.assertEqual(self.run_case(line(4.8,call,'F=7 /bad')+'\n')['status'],'FAIL')

    def test_u_query_not_hidden_as_ui_work(self):
        def add(t,m,p,f):
            m['markers'] += [marker('enter','query','cash_events',101,10.5),marker('exit','query','cash_events',101,11.5)]
            m['markers'].sort(key=lambda r:r['clock']['mono_us']); m['query_calls']+=1
            return t,m,p,f
        r=self.run_case(line(10.8,'read','F=5')+'\n',add)
        self.assertEqual(r['status'],'FAIL'); self.assertEqual(r['events'][-1]['attribution'],'Q_EVENT')

    def test_c_bound_resource_fd_lifetime(self):
        extra='\n'.join([line(8.5,'open','F=7 /sandbox/source/asset.ctex'),line(8.6,'read','F=7'),line(8.7,'close','F=7')])+'\n'
        self.assertEqual(self.run_case(extra)['status'],'PASS')
        self.assertEqual(self.run_case(extra+line(8.8,'read','F=7')+'\n')['status'],'INCONCLUSIVE')

    def test_c_unknown_truncated_and_write(self):
        self.assertEqual(self.run_case(line(8.5,'open','F=7 /.../asset.ctex')+'\n')['status'],'INCONCLUSIVE')
        self.assertEqual(self.run_case(line(8.5,'write','F=7 /sandbox/source/asset.ctex')+'\n')['status'],'FAIL')

    def test_cross_thread_fd_is_process_wide(self):
        extra=line(8.4,'open','F=7 /sandbox/source/asset.ctex')+'\n'+line(8.6,'read','F=7',555)+'\n'
        self.assertEqual(self.run_case(extra)['status'],'PASS')

    def test_provenance_requires_root_exact_single_pid(self):
        for key,val in [('uid',502),('argv',parser.TRACE_ARGS+['123','999']),('game_pid',999),('identity_verified',False)]:
            def change(t,m,p,f): p[key]=val; return t,m,p,f
            with self.subTest(key=key): self.assertEqual(self.run_case(change=change)['status'],'INCONCLUSIVE')

    def test_missing_exit_overflow_and_bad_clocks(self):
        def no_exit(t,m,p,f):
            m['markers']=[r for r in m['markers'] if not (r['id']==100 and r['edge']=='exit')]
            return t,m,p,f
        def overflow(t,m,p,f): m['marker_overflow']=True; return t,m,p,f
        def clock(t,m,p,f): m['markers'][1]['clock']['lo_us']+=20000; return t,m,p,f
        for change,want in [(no_exit,'INCONCLUSIVE'),(overflow,'INCONCLUSIVE'),(clock,'NOT RUN')]:
            with self.subTest(fault=change.__name__):
                self.assertEqual(self.run_case(change=change)['status'],want)

    def test_unparsed_loss_and_foreign_owner(self):
        self.assertEqual(self.run_case('fs_usage: dropped events\n')['status'],'INCONCLUSIVE')
        self.assertEqual(self.run_case(line(2.8,'read','F=7').replace('Godot.444','Other.444')+'\n')['status'],'INCONCLUSIVE')

    def test_boundary_not_clean_zero(self):
        self.assertEqual(self.run_case(line(8.1,'open','F=7 /sandbox/source/asset.ctex')+'\n')['status'],'INCONCLUSIVE')

    def test_control_wrong_thread_or_failure_not_accepted(self):
        t,m,p,f=fixture()
        self.assertEqual(parser.analyze(t.replace('Godot.444','Godot.999'),m,p,f)['status'],'NOT RUN')
        self.assertEqual(parser.analyze(t.replace('fsync F=9','fsync F=9 [5]'),m,p,f)['status'],'NOT RUN')

    def test_network_outside_canary_not_allowed(self):
        self.assertEqual(self.run_case(line(2.8,'connect','F=11 8.8.8.8:53')+'\n')['status'],'FAIL')

    def test_midnight_trace_resolution(self):
        t,m,p,f=fixture(); shift=4*3600*1000000  # local20:00 -> next midnight
        for row in m['markers']:
            for key in ['lo_us','hi_us']: row['clock'][key]+=shift
        t=t.replace('20:00:', '00:00:')
        self.assertEqual(parser.analyze(t,m,p,f)['status'],'PASS')


if __name__=='__main__': unittest.main(verbosity=2)
