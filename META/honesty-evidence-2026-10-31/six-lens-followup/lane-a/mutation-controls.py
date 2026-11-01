"""Bounded seeded regressions, copied only into temporary owned evidence trees."""
from pathlib import Path
import subprocess,tempfile,shutil,json,hashlib
root=Path.cwd();out=root/'META/honesty-evidence-2026-10-31/six-lens-followup/lane-a'
cases=[
('C1-sorry-carrier-counted','classify-proof-kind.py','elif "sorryAx" in axioms:','elif False:','test-honesty-evidence.py','ConsumerUnknownTests.test_current_census_qualified_counts_are_separate_from_legacy_arithmetic'),
('C2-partial-count-called-complete','classify-proof-kind.py','and unknown_done == 0','', 'test-honesty-evidence.py','ConsumerUnknownTests.test_one_unknown_entry_withholds_complete_qualified_counts'),
('C3-stale-entry-evidence','classify-proof-kind.py','if not current:\n        return "unverified", None','if False:\n        return "unverified", None','test-honesty-evidence.py','ConsumerUnknownTests.test_stale_populated_census_supplies_no_entry_evidence'),
('C4-impure-genuine-qualified','classify-proof-kind.py','qualified_genuine += evidence == "pure-kernel-census"','qualified_genuine += evidence != "unverified"','test-honesty-evidence.py','ConsumerUnknownTests.test_current_census_qualified_counts_are_separate_from_legacy_arithmetic'),
('C5-ignore-detector-failure','classify-proof-kind.py','_entry_closure(entry, census, pure, census_current and not detector_failures)','_entry_closure(entry, census, pure, census_current)','test-honesty-evidence.py','ConsumerUnknownTests.test_detector_failures_withhold_entry_and_count_evidence'),
('K8-ignore-fresh-coverage','axiom-closure-census.py','if invalid:\n            return refuse','if False:\n            return refuse','test-axiom-census-cache.py','CachePairTests.test_fresh_query_omitting_bound_module_refuses_and_preserves_files'),
('K9-query-binding-race','axiom-closure-census.py','if binding_content(capture_binding(Path(PROJECT_DIR))) != binding_content(binding0):','if False:','test-axiom-census-cache.py','CachePairTests.test_query_content_change_refuses_without_writes'),
('K10-cache-binding-race','axiom-closure-census.py','if binding_content(capture_binding(Path(PROJECT_DIR))) != binding_content(binding0) or build_lock_held():','if False:','test-axiom-census-cache.py','CachePairTests.test_cache_hit_content_change_refuses_without_writes'),
('K11-sibling-race','axiom-closure-census.py','reasons.append("census sibling files changed while read")','pass','test-honesty-evidence.py','ContentEvidenceTests.test_sibling_changed_while_read_is_rejected'),
('B3-ambient-lean-path','_honesty_binding.py','if (os.environ if command_env is None else command_env).get("LEAN_PATH"):','if False:','test-honesty-evidence.py','ContentEvidenceTests.test_ambient_search_path_is_rejected'),
('B4-toolchain-pin-mismatch','_honesty_binding.py','or pin.split(":", 1)[1].removeprefix("v") != identity[1]','or False','test-honesty-evidence.py','ToolchainDiscoveryTests.test_effective_toolchain_pin_mismatch_rejected'),
('B8-missing-toolchain-proofs','_honesty_binding.py','raise ValueError("missing toolchain proof artifacts")','pass','test-honesty-evidence.py','ToolchainDiscoveryTests.test_missing_toolchain_proof_artifacts_rejected'),
('B2-missing-project-artifact','_honesty_binding.py','errors.append(f"missing project artifact: {expected}")','pass','test-honesty-evidence.py','ContentEvidenceTests.test_missing_artifact_remains_invalid_even_with_new_binding'),
('G1-cross-module-resolution','_honesty_binding.py','pure.get("pure_modules", {}).items() if mod == module','pure.get("pure_modules", {}).items() if True','test-honesty-evidence.py','ConsumerUnknownTests.test_current_genuine_checker_rejects_cross_module_and_ambiguous_matches'),
('G2-first-ambiguous-resolution','_honesty_binding.py','if len(hits) != 1:\n        return unknown','if not hits:\n        return unknown','test-honesty-evidence.py','ContentEvidenceTests.test_range_rejects_wrong_module_and_nonunique_ranges'),
('P1-commit-in-content-identity','_honesty_binding.py','for key in ("commit", "tree", "worktree_matches_head"):','for key in ("worktree_matches_head",):','test-honesty-evidence.py','ContentEvidenceTests.test_metadata_only_commit_and_census_commit_preserve_content_observation'),
]
results=[]
for name,file,old,new,suite,test in cases:
 with tempfile.TemporaryDirectory(prefix='mutant-',dir=out) as temp:
  tree=Path(temp);(tree/'scripts').mkdir();(tree/'tests').mkdir()
  for src in ['_honesty_binding.py','axiom-closure-census.py','classify-proof-kind.py','genuine-closure-check.py','_atomic_json.py','_warrant_lib.py','_lean_comments.py']:
   shutil.copyfile(root/'scripts'/src,tree/'scripts'/src)
  shutil.copyfile(root/'tests'/suite,tree/'tests'/suite)
  target=tree/'scripts'/file;s=target.read_text();assert old in s,(name,old)
  target.write_text(s.replace(old,new,1))
  argv=['python3',str(tree/'tests'/suite),test];r=subprocess.run(argv,cwd=tree,capture_output=True,text=True,timeout=30)
  log=out/(name+'.log');log.write_text(r.stdout+r.stderr)
  killed=r.returncode!=0 and ('FAIL:' in r.stderr or 'FAILED (failures=' in r.stderr)
  results.append({'name':name,'file':file,'test':test,'exit_code':r.returncode,'killed_by_assertion':killed,'log':log.name,'log_sha256':hashlib.sha256(log.read_bytes()).hexdigest()})
record={'scope':'Seeded regression controls in temporary fixture copies; no Lean/build or live stores. Not exhaustive mutation analysis.','results':results}
(out/'mutation-results.json').write_text(json.dumps(record,indent=2)+'\n')
print(json.dumps({'killed':sum(x['killed_by_assertion'] for x in results),'total':len(results),'survivors':[x['name'] for x in results if not x['killed_by_assertion']]},indent=2))
raise SystemExit(0 if all(x['killed_by_assertion'] for x in results) else 1)
