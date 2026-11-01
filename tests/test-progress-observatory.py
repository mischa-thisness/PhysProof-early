#!/usr/bin/env python3
"""Semantic controls for measured progress; no Lean invocation needed."""
import importlib.util
import json
from pathlib import Path
import sys
import tempfile
import unittest
import subprocess
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
SCRIPT = ROOT / "scripts/build-progress-observatory.py"


class ProgressTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        if not SCRIPT.exists():
            return
        spec = importlib.util.spec_from_file_location("progress", SCRIPT)
        cls.mod = importlib.util.module_from_spec(spec)
        sys.path.insert(0, str(ROOT / "scripts"))
        spec.loader.exec_module(cls.mod)

    def setUp(self):
        self.assertTrue(SCRIPT.exists(), "progress builder is not implemented")

    def test_session_outcomes_read_new_authored_records_without_cached_report(self):
        from _session_continuity import add_record
        with tempfile.TemporaryDirectory() as tmp:
            root=Path(tmp)
            def record(sid,title):
                return dict(schema_version=1,kind='session',author='Codex',session_id=sid,
                            investigation_id=title,title=title,outcome='A recorded outcome.',
                            changes=['A concrete change.'],uncertainty='Publication pending.',
                            next_decision='Read the published result.',evidence=[])
            add_record(root,record('9','older'))
            add_record(root,record('10','newer'))
            add_record(root,record('10','independent'))
            add_record(root,dict(schema_version=1,kind='followup',author='Codex',session_id='10',
                                subject=dict(kind='investigation',id='newer'),status='open',
                                summary='The later publication check is pending.',evidence=[]))
            result=self.mod.recent_session_activity(root)
            self.assertEqual(result['latest_session'],'10')
            self.assertEqual({r['title'] for r in result['items']},{'newer','independent'})
            self.assertTrue(all('recorded_at' in r for r in result['items']))
            self.assertEqual(result['items'][0]['title'],'independent')
            self.assertEqual(result['followups'][0]['summary'],'The later publication check is pending.')
            self.assertIn('distinct from reviewed',result['limits'][0])

    def inv(self, **kinds):
        return {n: dict(name=n, file="PhysProof/M.lean", line=i+1,
                        module="PhysProof.M", kind=k)
                for i, (n, k) in enumerate(kinds.items())}

    def census(self, impure=None, covered=True):
        impure = impure or {}
        return dict(query_scope="declaring-module-v1", scanned=10, pure=10-len(impure),
                    impure_count=len(impure),
                    impure={n: dict(module="PhysProof.M", axioms=a) for n,a in impure.items()},
                    module_totals={"PhysProof.M": dict(pure=10-len(impure), impure=len(impure))} if covered else {})

    def test_deletion_is_never_a_promotion_or_retirement(self):
        a=self.inv(ax="axiom", beneficiary="theorem")
        b=self.inv(new="theorem")
        d=self.mod.compare_snapshots(a,b,self.census({"ax":["ax"],"beneficiary":["ax"]}),self.census())
        self.assertEqual(d["newly_pure"], [])
        self.assertEqual(d["retired_axioms"], [])
        self.assertEqual({r["name"] for r in d["removed"]}, {"ax","beneficiary"})
        self.assertEqual([r["name"] for r in d["introduced"]], ["new"])

    def test_retirement_and_dependent_promotion_are_separate(self):
        a=self.inv(ax="axiom", beneficiary="theorem")
        b=self.inv(ax="theorem", beneficiary="theorem")
        d=self.mod.compare_snapshots(a,b,self.census({"ax":["ax"],"beneficiary":["ax"]}),self.census())
        self.assertEqual(len(d["retired_axioms"]),1)
        self.assertEqual(len(d["newly_pure"]),2)
        self.assertEqual({r["promotion_kind"] for r in d["newly_pure"]},{"axiom_to_theorem","existing_declaration"})

    def test_missing_census_module_is_unknown_not_pure(self):
        i=self.inv(result="theorem")
        d=self.mod.compare_snapshots(i,i,self.census({"result":["ax"]}),self.census(covered=False))
        self.assertEqual(d["newly_pure"],[])
        self.assertEqual([r["name"] for r in d["unknown"]],["result"])

    def test_native_and_sorry_are_not_kernel_axioms(self):
        i=self.inv(result="theorem")
        c=self.census({"result":["propext","Classical.choice","Quot.sound","sorryAx","result._native.native_decide.ax_1"]})
        self.assertEqual(self.mod.closure("result",i,c), {"sorryAx","result._native.native_decide.ax_1"})

    def test_current_pure_name_inventory_rejects_unmeasured_source_name(self):
        i=self.inv(real="theorem",unmeasured="theorem")
        c=self.census();c["_pure_names"]={"real"}
        self.assertEqual(self.mod.closure("real",i,c),set())
        self.assertIsNone(self.mod.closure("unmeasured",i,c))

    def test_private_assumption_links_to_its_authored_declaration(self):
        inv=self.inv(**{"PhysProof.hidden":"axiom"})
        ref=self.mod.assumption_reference("_private.PhysProof.M.0.PhysProof.hidden",inv)
        self.assertEqual(ref["file"],"PhysProof/M.lean")
        self.assertEqual(ref["name"],"PhysProof.hidden")

    def test_inconsistent_census_is_not_complete(self):
        c=self.census();c["impure"]["missing"]={"module":"PhysProof.M","axioms":["ax"]}
        c["impure_count"]=1
        self.assertFalse(self.mod.valid_census(c))
        c=self.census({"bad":["ax"]});c["impure"]["bad"]["axioms"]="not a list"
        self.assertFalse(self.mod.valid_census(c))

    def test_historical_snapshot_needs_exact_reviewed_pairing(self):
        c=self.census()
        review={"before_revision":"old","before_source_fingerprint":"source",
                "before_census_fingerprint":self.mod.digest(json.dumps(c,sort_keys=True))}
        self.assertTrue(self.mod.review_matches_snapshot(review,"before","old","source",c))
        self.assertFalse(self.mod.review_matches_snapshot(review,"before","new","source",c))
        self.assertFalse(self.mod.review_matches_snapshot(review,"before","old","changed",c))
        self.assertFalse(self.mod.review_matches_snapshot({},"before","old","source",c))

    def test_tradeoff_does_not_count_as_reduced_assumptions(self):
        i=self.inv(result="theorem")
        d=self.mod.compare_snapshots(i,i,self.census({"result":["old"]}),self.census({"result":["new"]}))
        self.assertEqual(d["reduced_assumptions"],[])
        self.assertEqual(len(d["assumption_changes"]),1)

    def test_same_name_changed_statement_is_flagged(self):
        a=self.inv(result="theorem");b=self.inv(result="theorem")
        a["result"]["signature_hash"]="strong"; b["result"]["signature_hash"]="weak"
        d=self.mod.compare_snapshots(a,b,self.census({"result":["ax"]}),self.census())
        self.assertEqual(d["newly_pure"],[])
        self.assertEqual(len(d["statement_changes"]),1)

    def test_namespace_sections_do_not_drop_namespace(self):
        src="namespace PhysProof\nsection Local\ntheorem a : True := trivial\nend Local\ntheorem b : True := trivial\nend PhysProof\n"
        self.assertEqual(set(self.mod.scan_source(src,"PhysProof/M.lean")),{"PhysProof.a","PhysProof.b"})

    def test_noncomputable_section_preserves_namespace(self):
        src="namespace PhysProof\nnoncomputable section localProof\ntheorem a : True := trivial\nend localProof\nprivate axiom b : True\nend PhysProof\n"
        self.assertEqual(set(self.mod.scan_source(src,"PhysProof/M.lean")),{"PhysProof.a","PhysProof.b"})

    def test_axiom_header_ends_before_the_next_declaration(self):
        a=self.mod.scan_source("namespace PhysProof\naxiom a : True\ntheorem b : True := a\nend PhysProof", "PhysProof/M.lean")
        b=self.mod.scan_source("namespace PhysProof\ntheorem a : True := trivial\ntheorem b : True := a\nend PhysProof", "PhysProof/M.lean")
        self.assertEqual(a["PhysProof.a"]["signature_hash"],b["PhysProof.a"]["signature_hash"])

    def test_include_hypothesis_weakening_changes_statement_fingerprint(self):
        a=self.mod.scan_source("namespace PhysProof\nvariable (h : False)\ntheorem proof : False := oldAx\nend PhysProof", "PhysProof/M.lean")
        b=self.mod.scan_source("namespace PhysProof\nvariable (h : False)\ninclude h\ntheorem proof : False := h\nend PhysProof", "PhysProof/M.lean")
        self.assertNotEqual(a["PhysProof.proof"]["signature_hash"],b["PhysProof.proof"]["signature_hash"])

    def test_closed_section_context_does_not_leak_to_next_statement(self):
        a=self.mod.scan_source("namespace PhysProof\nsection Foo\nvariable (h : False)\ninclude h\nend Foo\ntheorem proof : True := trivial\nend PhysProof", "PhysProof/M.lean")
        b=self.mod.scan_source("namespace PhysProof\ntheorem proof : True := trivial\nend PhysProof", "PhysProof/M.lean")
        self.assertEqual(a["PhysProof.proof"]["signature_hash"],b["PhysProof.proof"]["signature_hash"])

    def test_source_scanner_ignores_comment_and_string_declarations(self):
        src='/- axiom fake : False -/\nnamespace PhysProof\n-- axiom bogus : False\ndef label := "axiom spoof : False"\ntheorem good : True := trivial\nend PhysProof\n'
        self.assertEqual(set(self.mod.scan_source(src,"PhysProof/M.lean")),{"PhysProof.label","PhysProof.good"})

    def test_compiler_consumers_ignore_imports_duplicates_and_self(self):
        d={"module":"PhysProof.Physics.X","decls":{"consumer":[0,0,2,0,0,0,0,1]},
           "directImports":["PhysProof.M"],"references":{json.dumps({"c":{"n":"seed","m":"PhysProof.M"}}):
           {"usages":[[1,0,1,2,"seed"],[1,0,1,2,"consumer"],[1,0,1,2,"consumer"]]}}}
        consumers=self.mod.compiler_edges([d])
        self.assertEqual(consumers,{"seed":{"consumer"}})

    def test_missing_compiler_evidence_does_not_mean_zero_consumers(self):
        item=self.mod.reuse_item(dict(name="seed",file="PhysProof/M.lean",line=1),{}, {}, "unavailable")
        self.assertIsNone(item["consumer_count"])
        self.assertEqual(item["status"],"unavailable")

    def test_unknown_reuse_seed_is_not_measured_zero(self):
        item=self.mod.reuse_item(dict(name="absent",file="PhysProof/M.lean",line=1),{}, {}, "available")
        self.assertIsNone(item["consumer_count"])
        self.assertEqual(item["status"],"unavailable")

    def test_linked_cache_requires_matching_source_bytes(self):
        with tempfile.TemporaryDirectory() as tmp:
            p=Path(tmp);owner=p/"owner";work=p/"work"
            (owner/"PhysProof").mkdir(parents=True);(work/"PhysProof").mkdir(parents=True)
            cache=owner/".lake/build/lib/lean/PhysProof";cache.mkdir(parents=True)
            (owner/"PhysProof/M.lean").write_text("theorem proof : True := trivial")
            (cache/"M.ilean").write_text('{}')
            (work/".lake").symlink_to(owner/".lake",target_is_directory=True)
            (work/"PhysProof/M.lean").write_text("theorem proof : True := trivial")
            self.assertTrue(self.mod.compiler_source_current(work,"PhysProof/M.lean",cache/"M.ilean"))
            (work/"PhysProof/M.lean").write_text("axiom proof : False")
            self.assertFalse(self.mod.compiler_source_current(work,"PhysProof/M.lean",cache/"M.ilean"))

    def test_past_publication_receipt_never_attests_current_head(self):
        e=self.mod.publication_evidence([dict(commit="old",verified_at="2026-10-04T00:00:00Z")],"new")
        self.assertEqual(e["status"],"stale")
        self.assertEqual(e["revision"],"old")

    def test_historical_reference_preserves_its_revision_and_line(self):
        ref={"name":"proof","file":"PhysProof/M.lean","line":7,"revision":"old"}
        inv=self.inv(proof="theorem");inv["proof"]["line"]=99
        self.assertEqual(self.mod.resolve_ref(ref,inv),ref)

    def test_replay_cache_requires_verdict_and_revision_binding(self):
        e=self.mod.replay_evidence("leanprover/lean4:v4.30", "head")
        self.assertEqual(e["status"],"unavailable")
        e=self.mod.replay_evidence("fingerprint\n2026-10-01T00:00:00Z\nEnvironment replay: CLEAN (450 verified)","head")
        self.assertEqual(e["status"],"partial")
        self.assertIsNone(e["revision"])

    def build_fixture(self, root):
        reader = self.mod.validation_build_reader()
        files = {'PhysProof/A.lean': 'example : 1 = 1 := rfl',
                 'PhysProof.lean': 'import PhysProof.A', 'lakefile.toml': 'name = "PhysProof"',
                 'lake-manifest.json': '{}', 'lean-toolchain': 'leanprover/lean4:v4.30.0-rc1',
                 'META/custom/verification-build.log': 'Build completed successfully'}
        for path, content in files.items():
            p = root / path
            p.parent.mkdir(parents=True, exist_ok=True)
            p.write_text(content)
        receipt = dict(exit_code=0, source_fingerprint=reader.fingerprint(root),
                       command='bash scripts/lake-build.sh',
                       log='META/custom/verification-build.log',
                       log_sha256=reader.sha(root / 'META/custom/verification-build.log'),
                       checked_at='2026-10-11T12:00:00+00:00')
        (root / 'data').mkdir()
        (root / reader.RECEIPT_INDEX).write_text(json.dumps(['META/custom/build.json']))
        (root / 'META/custom/build.json').write_text(json.dumps(receipt))
        return receipt

    def test_custom_full_build_receipt_is_available_without_revision_or_replay_claim(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            receipt = self.build_fixture(root)
            result = self.mod.local_build_evidence(root)
            self.assertFalse((root / '.last-build-output.exit').exists())
            self.assertEqual(result['status'], 'available')
            self.assertIsNone(result['revision'])
            self.assertEqual(result['fingerprint'], receipt['source_fingerprint'])
            self.assertEqual(result['reference']['file'], 'META/custom/build.json')
            self.assertIn('No Git revision, independent replay or publication', result['detail'])

    def test_changed_source_or_config_invalidates_build_receipt(self):
        for file in ('PhysProof/A.lean', 'PhysProof.lean', 'lake-manifest.json', 'lean-toolchain'):
            with self.subTest(file=file), tempfile.TemporaryDirectory() as tmp:
                root = Path(tmp)
                self.build_fixture(root)
                (root / file).write_text('changed')
                self.assertEqual(self.mod.local_build_evidence(root)['status'], 'unavailable')

    def test_tampered_missing_or_failed_build_evidence_is_unavailable(self):
        for defect in ('tampered', 'missing', 'failed', 'malformed', 'false_exit', 'bad_index', 'targeted', 'missing_command'):
            with self.subTest(defect=defect), tempfile.TemporaryDirectory() as tmp:
                root = Path(tmp)
                receipt = self.build_fixture(root)
                if defect == 'tampered':
                    (root / receipt['log']).write_text('tampered')
                elif defect == 'missing':
                    (root / receipt['log']).unlink()
                elif defect == 'malformed':
                    (root / 'META/custom/build.json').write_text('{bad')
                elif defect == 'bad_index':
                    (root / 'data/validation-build-receipts.json').write_text('{bad')
                elif defect in ('targeted', 'missing_command'):
                    receipt['command'] = 'bash scripts/lake-build.sh PhysProof.A' if defect == 'targeted' else None
                    (root / 'META/custom/build.json').write_text(json.dumps(receipt))
                else:
                    receipt['exit_code'] = False if defect == 'false_exit' else 1
                    (root / 'META/custom/build.json').write_text(json.dumps(receipt))
                self.assertEqual(self.mod.local_build_evidence(root)['status'], 'unavailable')

    def test_exit_sidecar_remains_partial_when_receipt_is_stale(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            self.build_fixture(root)
            (root / 'PhysProof/A.lean').write_text('changed')
            (root / '.last-build-output.exit').write_text('0')
            result = self.mod.local_build_evidence(root)
            self.assertEqual(result['status'], 'partial')
            self.assertIsNone(result['revision'])
            self.assertNotIn('reference', result)

    def test_frontier_new_prerequisite_is_not_cleared(self):
        a=self.inv(old="theorem"); b=self.inv(old="theorem",new="theorem")
        d=self.mod.frontier_delta([{"name":"old"},{"name":"new"}],a,b,self.census({"old":["ax"]}),self.census())
        self.assertEqual([r["name"] for r in d["cleared"]],["old"])
        self.assertEqual([r["name"] for r in d["introduced"]],["new"])

    def test_empty_checkout_reports_missing_evidence_without_fake_zeros(self):
        with tempfile.TemporaryDirectory() as tmp:
            root=Path(tmp);(root/"PhysProof").mkdir()
            (root/"PhysProof/M.lean").write_text("namespace PhysProof\ntheorem result : True := trivial\nend PhysProof\n")
            (root/"PhysProof.lean").write_text("import PhysProof.M\n")
            for args in (("init","-q"),("add","."),("-c","user.name=Fixture","-c","user.email=fixture@example.invalid","commit","-qm","fixture")):
                subprocess.run(["git","-C",str(root),*args],check=True,capture_output=True)
            result=self.mod.build(root)
            for k in ("dividends","landmarks","scope_gains","reuse","frontier","dead_ends"):
                self.assertEqual(result[k]["status"],"unavailable",k)
            self.assertEqual(result["evidence"]["build"]["status"],"unavailable")
            self.assertEqual(result["evidence"]["publication"]["status"],"unavailable")

    def test_reviewed_scope_is_stale_and_unbound_census_is_unknown(self):
        with tempfile.TemporaryDirectory() as tmp:
            root=Path(tmp);(root/"PhysProof").mkdir();(root/"data").mkdir()
            source=root/"PhysProof/M.lean"
            source.write_text("namespace PhysProof\ntheorem result : True := trivial\nend PhysProof\n")
            (root/"PhysProof.lean").write_text("import PhysProof.M\n")
            for args in (("init","-q"),("add","."),("-c","user.name=Fixture","-c","user.email=fixture@example.invalid","commit","-qm","fixture")):
                subprocess.run(["git","-C",str(root),*args],check=True,capture_output=True)
            rev=subprocess.check_output(["git","-C",str(root),"rev-parse","HEAD"]).decode().strip()
            source.write_text("namespace PhysProof\nvariable (h : True)\ninclude h\ntheorem result : True := h\nend PhysProof\n")
            c=self.census({"PhysProof.result":["ax"]});c["lean_max_mtime"]=source.stat().st_mtime+100
            (root/".axiom-closure-census.json").write_text(json.dumps(c))
            ref={"name":"PhysProof.result","file":"PhysProof/M.lean","line":2}
            a={"reviewed_revision":rev,"scope_gains":[{"id":"scope","source":ref}],
               "landmarks":[{"id":"landmark","declaration":ref,"assumption_categories":{"ax":"physical_assumption"}}]}
            (root/"data/progress-evidence.json").write_text(json.dumps(a))
            result=self.mod.build(root)
            self.assertEqual(result["scope_gains"]["status"],"stale")
            self.assertEqual(result["scope_gains"]["items"][0]["status"],"stale")
            self.assertEqual(result["landmarks"]["status"],"stale")
            self.assertIsNone(result["landmarks"]["items"][0]["assumption_count"])
            self.assertEqual(result["landmarks"]["items"][0]["status"],"unknown")

    def test_v2_query_scope_is_not_current_without_content_binding(self):
        c=self.census()
        c["query_scope"]="declaring-module-v2-all-constants"
        self.assertTrue(self.mod.valid_census(c))  # Historical arithmetic only.
        with tempfile.TemporaryDirectory() as tmp:
            status=self.mod.strict_census_status(Path(tmp),c,{})
            self.assertFalse(status["current"])
            self.assertEqual(status["status"],"unverified")

    def test_content_bound_v2_census_defers_to_strict_census_status(self):
        with tempfile.TemporaryDirectory() as tmp:
            root=Path(tmp);(root/"PhysProof").mkdir();(root/"data").mkdir();(root/"scripts").mkdir()
            source=root/"PhysProof/M.lean"
            source.write_text("namespace PhysProof\ntheorem result : True := trivial\nend PhysProof\n")
            (root/"PhysProof.lean").write_text("import PhysProof.M\n")
            for args in (("init","-q"),("add","."),("-c","user.name=Fixture","-c","user.email=fixture@example.invalid","commit","-qm","fixture")):
                subprocess.run(["git","-C",str(root),*args],check=True,capture_output=True)
            rev=subprocess.check_output(["git","-C",str(root),"rev-parse","HEAD"]).decode().strip()
            c=self.census({"PhysProof.result":["ax"]})
            c["query_scope"]="declaring-module-v2-all-constants"
            c["binding"]={"schema":"physproof-honesty-inputs-v1"}
            c["lean_max_mtime"]=max(source.stat().st_mtime,(root/"PhysProof.lean").stat().st_mtime)+100
            (root/".axiom-closure-census.json").write_text(json.dumps(c))
            (root/"scripts/axiom-closure-census.py").write_text(
                "_UNSET = object()\n"
                "def census_status(census=_UNSET, pure=_UNSET, *, root=None):\n"
                "    return {'current': False, 'status': 'unverified', 'reasons': ['dependency drift']}\n"
            )
            ref={"name":"PhysProof.result","file":"PhysProof/M.lean","line":2}
            a={"reviewed_revision":rev,"landmarks":[{"id":"landmark","declaration":ref}]}
            (root/"data/progress-evidence.json").write_text(json.dumps(a))
            result=self.mod.build(root)
            self.assertEqual(result["methodology"]["census_status"],"stale")
            self.assertIsNone(result["methodology"]["census_binding"])
            self.assertEqual(result["landmarks"]["status"],"stale")
            self.assertEqual(result["landmarks"]["items"][0]["status"],"unknown")


class CurrentProgressTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        spec = importlib.util.spec_from_file_location("progress_content_fixture", ROOT / "tests/test-dashboard-freshness.py")
        cls.fixture_tools = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(cls.fixture_tools)
        spec = importlib.util.spec_from_file_location("current_progress", SCRIPT)
        cls.mod = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(cls.mod)

    def setUp(self):
        self.fixture = self.fixture_tools.content_fixture(self)
        self.root = self.fixture.root
        rev = self.fixture_tools.fixtures.git(self.root, "rev-parse", "HEAD")
        ref = {"name": "good", "file": "PhysProof/A.lean", "line": 1}
        annotations = {"reviewed_revision": rev, "landmarks": [{"id": "good", "declaration": ref}],
                       "scope_gains": [{"id": "good", "source": ref}]}
        (self.root / "data").mkdir()
        (self.root / "data/progress-evidence.json").write_text(json.dumps(annotations))

    def assert_unknown(self):
        result = self.mod.build(self.root)
        self.assertNotEqual(result["methodology"]["census_status"], "available")
        self.assertIsNone(result["methodology"]["census_binding"])
        self.assertEqual(result["methodology"]["census_evidence_status"], "unverified")
        self.assertTrue(result["methodology"]["census_evidence_reasons"])
        item = result["landmarks"]["items"][0]
        self.assertEqual(item["status"], "unknown")
        self.assertIsNone(item["assumption_count"])
        self.assertNotEqual(result["scope_gains"]["items"][0]["status"], "verified")

    def test_complete_current_pair_is_available(self):
        result = self.mod.build(self.root)
        self.assertEqual(result["methodology"]["census_status"], "available")
        self.assertEqual(result["methodology"]["census_binding"], "content-binding")
        self.assertEqual(result["methodology"]["census_query_scope"], "declaring-module-v2-all-constants")
        self.assertIn("private and generated", result["methodology"]["census_scanned_scope"])
        self.assertEqual(result["landmarks"]["status"], "available")
        self.assertEqual(result["landmarks"]["items"][0]["assumption_count"], 0)
        self.assertEqual(result["scope_gains"]["items"][0]["status"], "verified")

    def test_missing_binding_does_not_fall_back_to_timestamps(self):
        for row in (self.fixture.c, self.fixture.p):
            row.pop("binding", None)
            row.pop("binding_sha256", None)
            row["lean_max_mtime"] = 1e20
        self.fixture_tools.write_pair(self.fixture)
        self.assert_unknown()

    def test_corrupt_binding_is_unknown(self):
        self.fixture.c["binding_sha256"] = "0" * 64
        self.fixture_tools.write_pair(self.fixture)
        self.assert_unknown()

    def test_missing_and_malformed_sibling_are_unknown(self):
        path = self.root / ".axiom-closure-pure.json"
        for value in (None, "null", "[]", '"scalar"', "{", "{}"):
            with self.subTest(value=value):
                if value is None:
                    path.unlink(missing_ok=True)
                else:
                    path.write_text(value)
                self.assert_unknown()

    def test_missing_and_malformed_census_are_unknown(self):
        path = self.root / ".axiom-closure-census.json"
        for value in (None, "null", "[]", '"scalar"', "{", "{}"):
            with self.subTest(value=value):
                if value is None:
                    path.unlink(missing_ok=True)
                else:
                    path.write_text(value)
                self.assert_unknown()

    def test_same_mtime_source_edit_is_unknown(self):
        self.fixture.same_mtime_edit(self.root / "PhysProof/A.lean")
        self.assert_unknown()

    def test_name_absent_from_current_pair_does_not_inherit_purity(self):
        self.fixture.p["pure_names"] = ["different"]
        self.fixture.p["pure_modules"] = {"different": "PhysProof.A"}
        self.fixture.resign()
        self.fixture_tools.write_pair(self.fixture)
        result = self.mod.build(self.root)
        self.assertEqual(result["methodology"]["census_status"], "available")
        self.assertIsNone(result["landmarks"]["items"][0]["assumption_count"])
        self.assertEqual(result["scope_gains"]["items"][0]["status"], "unknown")

    def test_absent_status_api_cannot_use_timestamp_fallback(self):
        (self.root / "scripts/axiom-closure-census.py").write_text("legacy = True\n")
        self.assert_unknown()

    def test_absent_evaluator_cannot_pass(self):
        (self.root / "scripts/axiom-closure-census.py").unlink()
        with tempfile.TemporaryDirectory() as empty, patch.object(self.mod, "ROOT", Path(empty)):
            self.assert_unknown()

    def test_failed_evaluator_cannot_pass(self):
        (self.root / "scripts/axiom-closure-census.py").write_text("raise RuntimeError('fixture failure')\n")
        self.assert_unknown()


if __name__ == "__main__":
    unittest.main(verbosity=2)
