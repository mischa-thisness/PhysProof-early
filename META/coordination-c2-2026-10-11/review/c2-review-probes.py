#!/usr/bin/env python3
import hashlib, importlib.util, json, os, subprocess, tempfile, unittest
from pathlib import Path
from unittest.mock import patch
ROOT=Path('/home/mischa/.codex/worktrees/coordination-c2-hardening')
SOURCE=ROOT/'PhysProof/scripts/coordination.py'
spec=importlib.util.spec_from_file_location('review_coordination',SOURCE)
c=importlib.util.module_from_spec(spec); spec.loader.exec_module(c)
class IndependentProbes(unittest.TestCase):
    def setUp(self):
        self.temp=tempfile.TemporaryDirectory(prefix='c2-review-fixture-',dir=ROOT)
        self.repo=Path(self.temp.name)/'repo'; self.repo.mkdir()
        self.git('init','-b','main'); self.git('config','user.name','Fixture'); self.git('config','user.email','fixture@example.invalid')
        self.git('config','commit.gpgsign','false'); self.git('config','core.hooksPath','/dev/null')
        (self.repo/'proof.lean').write_text('fixture source\n')
        self.receipt=':(literal)receipt.bin'; self.content=b'\x00\xffreceipt\r\n  \x00'
        (self.repo/self.receipt).write_bytes(self.content)
        self.git('--literal-pathspecs','add','--','proof.lean',self.receipt); self.git('commit','-qm','fixture')
        self.reg=c.Registry(self.repo); self.row=self.reg.claim('fixture','fixture-owner',['proof.lean'])
    def tearDown(self): self.temp.cleanup()
    def git(self,*args): return c.git(self.repo,*args)
    def submit(self): return self.reg.operation('submit','fixture',self.row['token'],evidence=[self.receipt])
    def snapshot(self): return (self.reg.directory/'registry.json').read_bytes()
    def test_binary_literal_receipt_exact_hash(self):
        head=self.git('rev-parse','HEAD'); result=self.submit(); receipt=result['evidence'][0]
        self.assertEqual(receipt['head'],head); self.assertEqual(result['head'],head)
        self.assertEqual(receipt['sha256'],hashlib.sha256(self.content).hexdigest())
        self.assertEqual(c.git_bytes(self.repo,'cat-file','blob',receipt['blob']),self.content)
    def test_staged_receipt_hidden_by_restored_working_bytes_refused(self):
        before=self.snapshot(); (self.repo/self.receipt).write_bytes(b'changed staged bytes')
        self.git('--literal-pathspecs','add','--',self.receipt); (self.repo/self.receipt).write_bytes(self.content)
        with self.assertRaises(c.CoordinationError): self.submit()
        self.assertEqual(before,self.snapshot())
    def test_head_moves_after_blob_read_refused(self):
        before=self.snapshot(); original=c.committed_evidence
        def moving(*args):
            result=original(*args); self.git('commit','--allow-empty','-qm','move during check'); return result
        with patch.object(c,'committed_evidence',moving),self.assertRaises(c.CoordinationError): self.submit()
        self.assertEqual(before,self.snapshot())
    def test_branch_moves_after_blob_read_refused(self):
        before=self.snapshot(); original=c.committed_evidence
        def moving(*args):
            result=original(*args); self.git('switch','-c','unowned'); return result
        with patch.object(c,'committed_evidence',moving),self.assertRaises(c.CoordinationError): self.submit()
        self.assertEqual(before,self.snapshot())
if __name__=='__main__': unittest.main(verbosity=2)
