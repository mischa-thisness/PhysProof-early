#!/usr/bin/env python3
"""Run emit.sh in isolated repositories with a stub transport; never send a live event."""
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest
from datetime import datetime, timedelta, timezone

ROOT=Path(__file__).resolve().parents[1]


class EmissionIdentityTests(unittest.TestCase):
    def setUp(self):
        self.tmp=tempfile.TemporaryDirectory();self.root=Path(self.tmp.name)
        (self.root/'scripts').mkdir();(self.root/'bin').mkdir()
        for name in ('emit.sh','session-record.py','_session_continuity.py'):
            if (ROOT/'scripts'/name).exists():shutil.copy2(ROOT/'scripts'/name,self.root/'scripts'/name)
        self.env={k:v for k,v in os.environ.items() if not k.startswith('PHYSPROOF_')}
        # The sandbox must not be discovered as part of an enclosing checkout:
        # emit.sh follows the Git common directory to the canonical project, so
        # with TMPDIR inside a worktree an un-fenced copy writes the real
        # activity log, archive and queue (and the queue is later flushed live).
        self.env['GIT_CEILING_DIRECTORIES']=str(self.root.resolve().parent)
        self.env['PATH']=str(self.root/'bin')+':'+self.env.get('PATH','')
        self.env['STUB_PAYLOADS']=str(self.root/'sent.jsonl')
        curl=self.root/'bin/curl'
        curl.write_text('#!/bin/bash\nwhile [ "$#" -gt 0 ]; do if [ "$1" = "-d" ]; then printf "%s\\n" "$2" >> "$STUB_PAYLOADS"; fi; shift; done\nprintf "\\n503"\n')
        curl.chmod(0o755)

    def tearDown(self):self.tmp.cleanup()

    def emit(self,*args,**env):
        return subprocess.run(['bash',str(self.root/'scripts/emit.sh'),'note','observed','This is an actual test observation',*args],env={**self.env,**env},capture_output=True,text=True,timeout=20)

    def events(self):return [json.loads(p.read_text()) for p in (self.root/'JOURNAL/events').glob('*/*.json')]

    def test_offline_event_has_archive_and_explicit_session_fallback(self):
        (self.root/'.session-number').write_text('916\n')
        r=self.emit(PHYSPROOF_AGENT='codex');self.assertEqual(r.returncode,0,r.stderr)
        self.assertEqual(len(self.events()),1,'offline activity must still preserve structured identity')
        e=self.events()[0];self.assertEqual(e['session_id'],'916');self.assertEqual(e['agent'],'codex')
        self.assertTrue(e['timestamp'].endswith(('Z','+00:00')))
        self.assertIn('note | observed | This is an actual test observation',(self.root/'JOURNAL/activity.log').read_text())

    def test_cli_overrides_environment_attribution(self):
        r=self.emit('--session','917','--investigation','review','--agent','claude-fable',PHYSPROOF_SESSION_ID='916',PHYSPROOF_AGENT='codex')
        self.assertEqual(r.returncode,0,r.stderr);self.assertEqual(len(self.events()),1)
        e=self.events()[0];self.assertEqual((e['session_id'],e['investigation_id'],e['agent']),('917','review','claude-fable'))

    def test_unassigned_is_not_filled_from_message_or_clock(self):
        self.assertEqual(self.emit().returncode,0);self.assertEqual(len(self.events()),1)
        self.assertNotIn('session_id',self.events()[0]);self.assertNotIn('agent',self.events()[0])

    def test_failed_transport_queue_retains_the_archived_identity(self):
        r=self.emit(PHYSPROOF_DASH_URL='https://example.invalid',PHYSPROOF_SYNC_KEY='test',PHYSPROOF_SESSION_ID='916')
        self.assertEqual(r.returncode,0,r.stderr);self.assertEqual(len(self.events()),1)
        original=self.events()[0];queued=json.loads((self.root/'.emit-queue').read_text())
        self.assertEqual(queued,original)
        subprocess.run(['bash',str(self.root/'scripts/emit.sh'),'--flush'],env={**self.env,'PHYSPROOF_DASH_URL':'https://example.invalid','PHYSPROOF_SYNC_KEY':'test','EMIT_FLUSH_MAX_EVENTS':'1'},check=True,capture_output=True,timeout=20)
        sent=[json.loads(line) for line in (self.root/'sent.jsonl').read_text().splitlines()]
        self.assertEqual([e['event_id'] for e in sent],[original['event_id'],original['event_id']])

    def test_unsafe_session_is_rejected_without_escape(self):
        r=self.emit(PHYSPROOF_SESSION_ID='../../escape')
        self.assertNotEqual(r.returncode,0);self.assertEqual(self.events(),[])

    def test_queue_horizon_handles_utc_and_legacy_local_timestamps(self):
        now=datetime.now(timezone.utc);local=timezone(timedelta(hours=-6))
        stamps=[(now-timedelta(hours=25)).isoformat(),
                (now-timedelta(hours=25)).astimezone(local).replace(tzinfo=None).isoformat(),
                (now-timedelta(hours=1)).isoformat()]
        queued=[dict(event_id='queued-'+str(i),type='note',message='Observed',timestamp=s) for i,s in enumerate(stamps)]
        (self.root/'.emit-queue').write_text(''.join(json.dumps(e)+'\n' for e in queued))
        subprocess.run(['bash',str(self.root/'scripts/emit.sh'),'--flush'],env={**self.env,'TZ':'Etc/GMT+6',
            'PHYSPROOF_DASH_URL':'https://example.invalid','PHYSPROOF_SYNC_KEY':'test'},check=True,capture_output=True,timeout=20)
        sent=[json.loads(line) for line in (self.root/'sent.jsonl').read_text().splitlines()]
        self.assertEqual([e['event_id'] for e in sent],['queued-2'],'UTC and legacy events expire at the same 24-hour horizon')
        archived=[json.loads(line) for line in (self.root/'.emit-queue-archive').read_text().splitlines()]
        self.assertEqual([e['event_id'] for e in archived],['queued-0','queued-1'])


if __name__=='__main__':unittest.main(verbosity=2)
