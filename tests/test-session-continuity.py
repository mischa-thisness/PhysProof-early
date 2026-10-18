#!/usr/bin/env python3
"""Behavioral controls for immutable research records and event identity."""
import importlib.util
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest
from concurrent.futures import ThreadPoolExecutor

ROOT=Path(__file__).resolve().parents[1]
SCRIPT=ROOT/'scripts/_session_continuity.py'


class ContinuityTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        if SCRIPT.exists():
            spec=importlib.util.spec_from_file_location('continuity',SCRIPT)
            cls.m=importlib.util.module_from_spec(spec);spec.loader.exec_module(cls.m)

    def setUp(self):
        self.assertTrue(SCRIPT.exists(),'continuity backend is not implemented')
        self.tmp=tempfile.TemporaryDirectory();self.root=Path(self.tmp.name)
        (self.root/'JOURNAL').mkdir();(self.root/'JOURNAL/evidence.md').write_text('Actual observation')

    def tearDown(self):
        if hasattr(self,'tmp'):self.tmp.cleanup()

    def record(self,**kw):
        return dict(schema_version=1,id='record-one',kind='session',recorded_at='2026-10-04T21:00:00Z',
                    author='codex',session_id='916',title='Continuity',outcome='Verified writer behavior',
                    changes=['Atomic records'],uncertainty='Live publication unchecked',next_decision='Inspect the live view',
                    evidence=[dict(label='Observation',path='JOURNAL/evidence.md')],**kw)

    def test_atomic_concurrent_distinct_records_both_survive(self):
        records=[self.record(),self.record()];records[1]['id']='record-two'
        with ThreadPoolExecutor(2) as pool:list(pool.map(lambda r:self.m.add_record(self.root,r),records))
        self.assertEqual(len(list((self.root/'JOURNAL/continuity').glob('*.json'))),2)

    def test_duplicate_id_rejects_without_overwrite(self):
        r=self.record();self.m.add_record(self.root,r)
        before=(self.root/'JOURNAL/continuity/record-one.json').read_bytes()
        r['outcome']='Changed claim'
        with self.assertRaises((ValueError,FileExistsError)):self.m.add_record(self.root,r)
        self.assertEqual((self.root/'JOURNAL/continuity/record-one.json').read_bytes(),before)

    def test_boolean_schema_version_is_not_version_one(self):
        r=self.record();r['schema_version']=True
        with self.assertRaises(ValueError):self.m.add_record(self.root,r)

    def test_concurrent_same_id_has_exactly_one_winner(self):
        def write(_):
            try:self.m.add_record(self.root,self.record());return True
            except (ValueError,FileExistsError):return False
        with ThreadPoolExecutor(8) as p:out=list(p.map(write,range(8)))
        self.assertEqual(sum(out),1)
        self.assertEqual(json.loads((self.root/'JOURNAL/continuity/record-one.json').read_text())['outcome'],'Verified writer behavior')

    def test_unsafe_ids_paths_urls_and_symlinks_reject(self):
        for mutate in [lambda r:r.update(id='../escape'),lambda r:r['evidence'][0].update(path='/etc/passwd'),
                       lambda r:r['evidence'][0].update(path='JOURNAL/../../etc/passwd'),
                       lambda r:r.update(evidence=[dict(label='bad',url='javascript:alert(1)')]),
                       lambda r:r['evidence'][0].update(path='.env')]:
            r=self.record();mutate(r)
            with self.assertRaises(ValueError):self.m.add_record(self.root,r)
        (self.root/'JOURNAL/link.md').symlink_to('/etc/passwd')
        r=self.record();r['evidence'][0]['path']='JOURNAL/link.md'
        with self.assertRaises(ValueError):self.m.add_record(self.root,r)

    def test_symlink_record_directory_is_not_followed(self):
        outside=self.root/'outside';outside.mkdir()
        (self.root/'JOURNAL/continuity').symlink_to(outside,target_is_directory=True)
        with self.assertRaises(ValueError):self.m.add_record(self.root,self.record())
        self.assertEqual(list(outside.iterdir()),[])

    def test_builder_does_not_read_through_symlinked_journal(self):
        self.m.add_record(self.root,self.record())
        journal=self.root/'JOURNAL';journal.rename(self.root/'outside')
        journal.symlink_to(self.root/'outside',target_is_directory=True)
        report=self.m.build_report(self.root)
        self.assertEqual(report['sessions'],{})
        self.assertTrue(any(w['code']=='unsafe_directory' for w in report['warnings']))

    def test_conflicting_capsules_are_visible_not_last_writer_wins(self):
        a=self.record();b=self.record();b.update(id='other',outcome='Result remains unchecked')
        self.m.add_record(self.root,a);self.m.add_record(self.root,b)
        report=self.m.build_report(self.root)
        self.assertTrue(report['sessions']['916']['conflict'])
        self.assertEqual(len(report['sessions']['916']['records']),2)
        self.assertTrue(any(w['code']=='session_conflict' for w in report['warnings']))

    def test_distinct_investigations_share_a_session_and_preserve_every_account(self):
        for author in ('codex','Claude Fable'):
            with self.subTest(author=author):
                # Exercise both same-author and cross-author concurrent work.
                other=Path(self.tmp.name)/author;other.mkdir()
                (other/'JOURNAL').mkdir();(other/'JOURNAL/evidence.md').write_text('Evidence')
                a=self.record(investigation_id='geometry')
                b=dict(self.record(investigation_ids=['tooling']),id='other',author=author,outcome='Tooling passed')
                paths=[self.m.add_record(other,r) for r in (a,b)]
                before=[p.read_bytes() for p in paths]
                report=self.m.build_report(other)
                self.assertFalse(report['sessions']['916']['conflict'])
                self.assertEqual(len(report['sessions']['916']['records']),2)
                self.assertTrue(self.m.check_session(other,'916')['ok'])
                self.assertEqual([p.read_bytes() for p in paths],before)

    def test_legacy_capsule_and_explicit_investigation_are_not_conflated(self):
        a=self.record()
        b=dict(self.record(investigation_id='maintenance'),id='other',author='Claude Fable',outcome='Maintenance passed')
        for r in (a,b):self.m.add_record(self.root,r)
        self.assertTrue(self.m.check_session(self.root,'916')['ok'])

    def test_shared_investigation_disagreement_is_flagged_across_authors(self):
        a=self.record(investigation_id='geometry')
        b=dict(self.record(investigation_id='geometry'),id='other',author='Claude Fable',outcome='Counterexample found')
        for r in (a,b):self.m.add_record(self.root,r)
        self.assertFalse(self.m.check_session(self.root,'916')['ok'])
        self.assertIn('investigation geometry',self.m.build_report(self.root)['warnings'][0]['message'])

    def test_overlapping_plural_scopes_cannot_hide_disagreement(self):
        a=self.record(investigation_ids=['geometry','tooling'])
        b=dict(self.record(investigation_ids=['qft','geometry']),id='other',outcome='Counterexample found')
        c=dict(self.record(investigation_id='independent'),id='latest',outcome='A separate result')
        for r in (a,b,c):self.m.add_record(self.root,r)
        report=self.m.build_report(self.root)
        self.assertTrue(report['sessions']['916']['conflict'])
        conflict=next(w for w in report['warnings'] if w['code']=='session_conflict')
        self.assertEqual(set(conflict['record_ids']),{'record-one','other'})
        self.assertFalse(self.m.check_session(self.root,'916')['ok'])

    def test_scope_order_and_singular_plural_alias_do_not_create_disagreement(self):
        a=self.record(investigation_id='geometry',investigation_ids=['tooling'])
        b=dict(self.record(investigation_ids=['tooling','geometry','geometry']),id='other',author='Claude Fable')
        for r in (a,b):self.m.add_record(self.root,r)
        self.assertTrue(self.m.check_session(self.root,'916')['ok'])

    def test_unscoped_disagreement_stays_flagged_across_authors(self):
        a=self.record();b=dict(self.record(),id='other',author='Claude Fable',outcome='Unchecked')
        for r in (a,b):self.m.add_record(self.root,r)
        self.assertFalse(self.m.check_session(self.root,'916')['ok'])

    def test_valid_later_account_cannot_hide_missing_evidence_in_another_scope(self):
        (self.root/'JOURNAL/earlier.md').write_text('First observation')
        a=self.record(investigation_id='geometry');a['evidence'][0]['path']='JOURNAL/earlier.md'
        b=dict(self.record(investigation_id='tooling'),id='other',recorded_at='2026-10-05T21:00:00Z')
        for r in (a,b):self.m.add_record(self.root,r)
        (self.root/'JOURNAL/earlier.md').unlink()
        report=self.m.build_report(self.root)
        self.assertFalse(report['sessions']['916']['conflict'])
        self.assertFalse(report['sessions']['916']['evidence_valid'])
        self.assertFalse(self.m.check_session(self.root,'916')['ok'])

    def test_affirmative_followup_requires_evidence(self):
        r={k:v for k,v in self.record().items() if k in ('schema_version','id','recorded_at','author','session_id')}
        r.update(kind='followup',subject=dict(kind='decision',id='decision'),status='resolved',summary='Closed',evidence=[])
        with self.assertRaises(ValueError):self.m.add_record(self.root,r)

    def test_deleted_evidence_preserves_record_but_disables_resolution(self):
        self.m.add_record(self.root,self.record())
        (self.root/'JOURNAL/evidence.md').unlink()
        report=self.m.build_report(self.root)
        self.assertFalse(report['sessions']['916']['evidence_valid'])
        self.assertTrue(any(w['code']=='missing_evidence' for w in report['warnings']))

    def test_conflicting_followups_keep_decision_pending(self):
        base=dict(schema_version=1,recorded_at='2026-10-04T21:00:00Z',author='codex',session_id='916',evidence=[dict(label='proof',path='JOURNAL/evidence.md')])
        self.m.add_record(self.root,dict(base,id='d',kind='decision',decision_id='choice',text='Ready?',status='open'))
        for n,status in enumerate(('resolved','revised')):
            self.m.add_record(self.root,dict(base,id='f'+str(n),kind='followup',subject=dict(kind='decision',id='choice'),status=status,summary=status))
        d=self.m.build_report(self.root)['decisions'][0]
        self.assertEqual(d['effective_status'],'conflict');self.assertTrue(d['conflict'])

    def test_compatible_followups_do_not_conflict_merely_because_prose_differs(self):
        base=dict(schema_version=1,recorded_at='2026-10-04T21:00:00Z',author='codex',session_id='916',evidence=[dict(label='proof',path='JOURNAL/evidence.md')])
        self.m.add_record(self.root,dict(base,id='d',kind='decision',decision_id='choice',text='Ready?',status='open'))
        for n,status in enumerate(('resolved','verified')):
            self.m.add_record(self.root,dict(base,id='f'+str(n),kind='followup',subject=dict(kind='decision',id='choice'),status=status,summary='Independent account '+str(n)))
        report=self.m.build_report(self.root)
        self.assertFalse(report['decisions'][0]['conflict'])
        self.assertFalse(any(f['conflict'] for f in report['followups']))

    def test_new_archived_events_require_explicit_utc_timestamp(self):
        with self.assertRaises(ValueError):self.m.archive_event(self.root,dict(event_id='bad-date',type='note',message='Observed',timestamp='yesterday'))

    def test_event_id_cannot_be_reused_in_another_session(self):
        e=dict(event_id='same-event',session_id='916',type='note',message='Observed',timestamp='2026-10-04T21:00:00Z')
        self.m.archive_event(self.root,e)
        with self.assertRaises(ValueError):self.m.archive_event(self.root,dict(e,session_id='917'))

    def test_report_preserves_original_event_payloads_exactly(self):
        original=dict(event_id='no-attribution',session_id='916',type='note',target='spectral β',
            message='Checked π → spectrum; café',timestamp='2026-10-04T21:00:00Z',progress=0.75,
            details=dict(received_at='authored observation',nested=['λ',0.125]))
        events=[original,dict(original,event_id='authored-attribution',attribution='author recorded'),
            self.m.prepare_event(self.root,dict(type='note',target='Unicode β',message='π ≠ 0',progress=0.5),
                {'PHYSPROOF_SESSION_ID':'916','PHYSPROOF_AGENT':'codex'})]
        for event in events:self.m.archive_event(self.root,event)
        expected={event['event_id']:event for event in events}
        actual={event['event_id']:event for event in self.m.build_report(self.root)['events']}
        self.assertEqual(actual,expected,'report must not add, remove, or replace archived payload fields')
        self.assertNotIn('attribution',actual['no-attribution'])

    def test_exact_event_selector_cannot_resolve_ambiguous_events(self):
        for i in range(2):self.m.archive_event(self.root,dict(event_id='e'+str(i),session_id='916',type='stuck',target='target',message=str(i),timestamp='2026-10-04T21:00:00Z'))
        base=self.record();base={k:v for k,v in base.items() if k in ('schema_version','recorded_at','author','session_id','evidence')}
        self.m.add_record(self.root,dict(base,id='f',kind='followup',subject=dict(kind='event',session_id='916',target='target',type='stuck'),status='resolved',summary='Fixed'))
        self.assertEqual(self.m.build_report(self.root)['followups'][0]['match_status'],'ambiguous')

    def test_unassigned_event_does_not_invent_session_from_title(self):
        e=self.m.prepare_event(self.root,dict(type='note',target='session_999',message='Session999 complete'),{})
        self.assertNotIn('session_id',e);self.assertNotIn('investigation_id',e)
        self.assertEqual(e['attribution'],'unassigned');self.assertTrue(e['event_id'])

    def test_event_fallback_explicit_overrides_and_stable_retry(self):
        (self.root/'.session-number').write_text('916\n')
        e=self.m.prepare_event(self.root,dict(type='note',target='x',message='Observed'),{'PHYSPROOF_SESSION_ID':'917','PHYSPROOF_INVESTIGATION_ID':'thread-1','PHYSPROOF_AGENT':'codex'})
        self.assertEqual((e['session_id'],e['investigation_id'],e['agent']),('917','thread-1','codex'))
        self.m.archive_event(self.root,e)
        replay=self.m.prepare_event(self.root,e,{'PHYSPROOF_SESSION_ID':'999'})
        self.assertEqual(replay,e)
        self.m.archive_event(self.root,replay)
        self.assertEqual(len(list((self.root/'JOURNAL/events/917').glob('*.json'))),1)

    def test_missing_authored_capsule_is_legacy_only_before_916(self):
        self.assertEqual(self.m.check_session(self.root,'915')['ok'],True)
        self.assertEqual(self.m.check_session(self.root,'916')['ok'],False)

    def test_heartbeat_subject_key_normalizes_optional_prefix(self):
        self.assertEqual(
            self.m.subject_key({'kind':'heartbeat','id':'heartbeat-752'}),
            self.m.subject_key({'kind':'heartbeat','id':'752'})
        )


if __name__=='__main__':unittest.main(verbosity=2)
