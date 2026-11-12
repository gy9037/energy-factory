"""Pure process-list contract tests; no process/tracer/privilege is started."""
import importlib.util
import hashlib
import json
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch

spec=importlib.util.spec_from_file_location('rio_driver',Path(__file__).with_name('driver.py'))
driver=importlib.util.module_from_spec(spec); spec.loader.exec_module(driver)


class TracerIdentityTests(unittest.TestCase):
    def rows(self,text): return patch.object(driver.sp,'check_output',return_value=text)

    def test_exact_sole_pid_root(self):
        with self.rows('456 0 /usr/bin/fs_usage -w -f filesys -f network -t 60 123\n'):
            pid,argv=driver.tracer_for(123)
        self.assertEqual(pid,456); self.assertEqual(argv,driver.TRACE_ARGS+['123'])

    def test_nonroot_other_pid_or_extra_selector_rejected(self):
        for row in ['456 502 /usr/bin/fs_usage -w -f filesys -f network -t 60 123',
                    '456 0 /usr/bin/fs_usage -w -f filesys -f network -t 60 124',
                    '456 0 /usr/bin/fs_usage -w -f filesys -f network -t 60 123 124',
                    '456 0 /usr/bin/fs_usage -w -e -f filesys -f network -t 60 123']:
            with self.subTest(row=row),self.rows(row),self.assertRaises(AssertionError): driver.tracer_for(123)

    def test_both_filters_and_bounded_timeout_required(self):
        for row in ['456 0 fs_usage -w -f filesys -t 60 123',
                    '456 0 fs_usage -w -f network -t 60 123',
                    '456 0 fs_usage -w -f filesys -f network 123',
                    '456 0 fs_usage -w -f filesys -f network -t 600 123']:
            with self.subTest(row=row),self.rows(row),self.assertRaises(AssertionError): driver.tracer_for(123)

    def test_duplicate_tracers_rejected(self):
        row='0 /usr/bin/fs_usage -w -f filesys -f network -t 60 123\n'
        with self.rows('456 '+row+'789 '+row),self.assertRaises(AssertionError): driver.tracer_for(123)

    def test_shell_or_sudo_wrapper_not_attach_proof(self):
        with self.rows('456 0 sudo /usr/bin/fs_usage -w -f filesys -f network -t 60 123\n'),self.assertRaises(AssertionError):
            driver.tracer_for(123)

    def test_metadata_tracks_save_siblings_without_following_cache_link(self):
        with tempfile.TemporaryDirectory() as tmp:
            root=Path(tmp); save=root/'isolated-default'; save.mkdir()
            cache=root/'runtime-cache'; cache.mkdir()
            (save/'shader_cache').symlink_to(cache,target_is_directory=True)
            before=driver.metadata([str(save)])
            (cache/'shader.bin').write_bytes(b'non-save runtime cache')
            self.assertEqual(before,driver.metadata([str(save)]))
            self.assertIn('shader_cache',before[str(save)])
            (save/'unexpected-save.json').write_text('{}')
            self.assertNotEqual(before,driver.metadata([str(save)]))

    def test_analyze_keeps_raw_bytes_and_missing_control_not_run(self):
        fixtures=driver.load_module('rio_synthetic_fixture',Path(__file__).with_name('test_parser.py'))
        text,markers,provenance,manifest=fixtures.fixture()
        markers['controls']=[]; markers['runtime_pass']=False
        raw=text.encode()+fixtures.line(25,'read','F=19 invalid-BYTES').encode().replace(b'BYTES',b'\x8f')+b'\n'
        with tempfile.TemporaryDirectory() as tmp:
            run=Path(tmp); source=run/'source'/driver.REL; source.mkdir(parents=True)
            (source/'parser.py').write_bytes(Path(__file__).with_name('parser.py').read_bytes())
            manifest['source_commit']='synthetic-only'
            for name,value in [('fixed-input.json',manifest),('markers.json',markers),('tracer.json',provenance),
                               ('protection-result.json',dict(default_metadata_identical=True,changed_input=[])),
                               ('runtime/result.json',dict(failures=1,observer_final_gate=dict(ok=False))),
                               ('game-exit.json',dict(exit=1,reason='normal'))]:
                path=run/name; path.parent.mkdir(parents=True,exist_ok=True); driver.write(path,value)
            (run/'trace.txt').write_bytes(raw)
            with patch.object(driver,'integrity',return_value=[]): driver.analyze(run)
            analysis=json.loads((run/'analysis.json').read_text()); final=json.loads((run/'final.json').read_text())
            self.assertEqual((run/'trace.txt').read_bytes(),raw)
            self.assertEqual(analysis['trace_sha256'],hashlib.sha256(raw).hexdigest())
            self.assertEqual(analysis['undecodable_byte_count'],1)
            self.assertEqual(final['status'],'NOT RUN')

    def test_controller_only_matches_exact_related_root_tracers(self):
        controller=driver.load_module('rio_wait_go',Path(__file__).with_name('wait_go.py'))
        good='456 0 /usr/bin/fs_usage -w -f filesys -f network -t 60 123\n'
        self.assertEqual(controller.related_tracers('456 502 fs_usage 123\n',123),[])
        self.assertEqual(controller.related_tracers('456 0 sudo /usr/bin/fs_usage 123\n',123),[])
        self.assertTrue(controller.related_tracers(good,123)[0]['exact'])
        self.assertFalse(controller.related_tracers(good.replace('60 123','60 123 999'),123)[0]['exact'])
        self.assertEqual(len(controller.related_tracers(good+good.replace('456','457'),123)),2)

    def test_controller_keeps_30_minute_wait_bounded_by_A(self):
        controller=driver.load_module('rio_wait_go_deadline',Path(__file__).with_name('wait_go.py'))
        self.assertEqual(controller.poll_deadline(1000,1000),2799)
        self.assertEqual(controller.poll_deadline(1000,1300)-1300,1499)
        self.assertLess(controller.poll_deadline(1000,1300),1000+driver.BOOT_WAIT_SECONDS)


if __name__=='__main__': unittest.main(verbosity=2)
