# Gate dry-run: four staged Schmidhuber modules (2026-10-05)

Checkpoint log, appended as the run proceeds.

## Setup
- gatetree_base = `git archive 998a1ea5b` (unmodified), gatetree = same + 4 staged files at target paths + 4 import lines in PhysProof.lean
  (ShortGapDetector after ItFromBit.HardwareInTheLoop; KolmogorovUncomputable after AlgorithmicInfo.AlgorithmicProbability;
  CompressionProgress + BayesMixture after InformationTheory.SparseSubframe).
- Both trees: `.lake` symlinked read-only to the main build; a throwaway scratch `git init` + one commit of the base
  (hooks disabled) so git-reading scripts work; gatetree's five changes are staged, not committed (pre-commit shape).
- INTEGRITY_CHECKS: 48 targets (Makefile line 387). Recipes extracted; scripts grepped for emit/network/git-state/absolute-path writes.

## Checkpoint: pass 1 (both trees, committed state files as archived)
- 44 static checks + module-header run in both trees; deferred: lint, axioms, envcheck, proof-metrics (all run `lake env lean` on the whole tree / kernel replay).
- Exit codes identical in both trees (only rigor-gate-advisory, glossary-semantic, vacuous-axioms exit 1, in both; all pre-existing; the Makefile wraps the latter two in `|| true` and rigor-gate-advisory in an advisory echo).
- New findings naming the four files: name-claim polarity x2 (KolmogorovUncomputable), degenerate-witness mode-b x2 (KolmogorovUncomputable), construction-tautology undisclosed-low x6 (ShortGapDetector), tautology-audit definitional_rfl x1 (BayesMixture), noncomputable info x9, kernel-trust module tier transitive x2 (KolmogorovUncomputable, ShortGapDetector).
- Standalone compile of the four staged files against the current main build: exit 0, zero errors, zero warnings each.

## Checkpoint: pass 2 started
- Ran `SORRY_SCAN_NO_LOCK=1 scripts/sorry-scan.sh` and `scripts/scan-references.py` in both trees.
  This is the refresh that landing or close-out performs. It lets the consumers of `.sorry-db` and `.references-db` see the new nodes. scan-references: 449->453 files, +16 references, +4 narratives, +4 PLAIN glosses parsed (each with text, confidence, breaks, svg).

## Checkpoint: pass 2 finished
- Pass 2 changed nothing that names a module compared with pass 1. The only new difference is the PLG coverage line:
  `417/449` became `421/453` node files with an analogy, with gaps unchanged at 32 and text-only unchanged at 26. So all four PLAIN glosses count, each with an SVG.
- `narrative-audit --gate` (deploy gate, outside INTEGRITY_CHECKS) reports "no overclaims" in both trees.
  Nodes went from 459 to 463 and checkable status claims from 403 to 407, with no new coverage gap and no new stale underclaim.
- Commit-time `sorry-db-guard.sh`, simulated on the staged index: it WARNs (exit 0) that `.sorry-db` is not staged and a fresh scan would change it.
  At landing, run `sorry-scan.sh` followed by `classify-proof-kind.py`, then stage `.sorry-db`. Or let `make end` do it.

## Result

**Verdict.** None of the 44 static checks changes exit status when the four modules are added. Every exit code is identical in the baseline tree and the new tree.
The four checks that need a build were deferred. Per-module approximations of two of them (`lint`, `axioms`) came back clean.
Eleven advisory findings name the new files. One of them, D1, is rated `high` by its detector and is a false positive with a one-token fix. The rest are two optional renames (N1/N2), six optional one-line disclosures (C1-C6), and two findings that need no change (D2, T1).
Every finding has a fix, and each suggested edit was compiled clean in a scratch probe.

| module | findings | what to do before landing |
|--------|----------|---------------------------|
| m1_compression_progress | none | nothing |
| m2_kolmogorov_uncomputable | D1 degenerate-witness `high`, a false positive (`generic_modulus_of_decidable`); D2 degenerate-witness `medium` (`late_interest`); N1/N2 name-claim polarity `medium` | D1: at line 810, replace `fun _ => trivial` with `fun _ => Part.some_dom _` (probe compiled clean; detector 27 -> 26). D2: none. N1/N2: optional rename `no_computable_finder_within_*` -> `no_computable_finder_up_to_*` (18 occurrences; lint back to 16) |
| m3_bayes_mixture | T1 tautology-audit `definitional_rfl` (`fst_mixJoint_prob`) | none; the docstring already opens "Definitional (`rfl`)" |
| m7_short_gap_detector | C1-C6 construction-tautology undisclosed `low` (six inline `example`s) | optional: a one-line "definitional / read back by `decide`" docstring or `--` line on each (probe: undisclosed 91 -> 85, the baseline; compiled clean) |

### Per-check status (INTEGRITY_CHECKS, 48, plus module-header)

pass = same exit and no finding naming the four files; "new" = appears only with the modules (details in the per-module files).

- audit (+orphan-check prerequisite): pass. Files scanned 449 -> 453, files clean 436 -> 440. All four new files are clean.
- vacuous-update: pass (identical output).
- contagion: pass. contagion-gate: pass.
- deps: pass.
- csimp-gate: pass. csimp: pass.
- sig-drift: pass. 10974 -> 11196 signatures tracked; "No signature drift detected".
- sorry-docs: pass. The gate stays green at 39 sorrys. "Computable-required files checked" goes 14 -> 15 with 0 violations.
- lint: DEFERRED (needs a full build: `lake env lean` on `import PhysProof` + `#lint in PhysProof`).
  Approximation: each staged file with `import PhysProof.Linter` and `#lint in <its namespace>` appended gives "Found 0 errors ... with 19 linters" for all four (`raw/lint_probe/`).
- imports: pass. The nuclear-import ratchet is unchanged; none of the four imports bare `Mathlib`.
- architecture-layers: pass ("16 upward edge(s), all registered debt" in both).
- axioms: DEFERRED (needs a full build).
  Approximation: every theorem in all four files (188 theorems: 30 + 87 + 42 + 29) carries a compile-time `assert_pure_kernel` and `assert_no_sorry`, and each file compiles clean.
- envcheck: DEFERRED (kernel replay of the oleans).
- proof-metrics: DEFERRED (`lake env lean` over the tree).
- noncomputable: report-only, 9 new `info` entries (BayesMixture 7, KolmogorovUncomputable 2). No action.
- struct-fields, instance-sorrys, vacuous-axioms (exit 1 in both, pre-existing), citation-lint, proof-chain-lint: pass.
- tautologies: report-only, +1 (T1, BayesMixture). No action.
- dashboard-yaml-lint: pass, 453/453 valid. All `blockedBy` ids resolve and no id is duplicated (checked separately).
- glossary-semantic (exit 1 in both, 115 findings, pre-existing), glossary-coverage, doc-freshness, doc-stale, pillar-links, nolint-audit: pass.
- check-bounds: pass. It only reads `Validation/*.lean`.
- honesty-self-test, test-bound-widening: pass. Both are fixture-only and independent of the modules.
- plg-coverage: pass. 4 new PLAIN glosses parse; coverage 421/453 with gaps unchanged.
- admission-tags, axiom-gate: pass.
- degenerate-witness: new, D1 + D2 (KolmogorovUncomputable). The target runs `--summary` with no gate, and both are 0 critical.
- name-claim-lint: new, N1 + N2 (KolmogorovUncomputable). Advisory.
- trust-factor: pass (identical). The new declarations are not `.sorry-db`-tracked done entries.
- name-exists-lint, allsets-lint, phantom-params-gate, conclusion-defeq-gate, conditional-form-gate: pass. The scanned theorem count goes up by 188 (conditional-form gate: 8050 -> 8238 total theorems); nothing new is flagged.
- construction-tautology-gate: new, C1-C6 (ShortGapDetector), severity low. The gate trips at high, so it stays green.
- kernel-trust-gate: pass. 0 new findings. KolmogorovUncomputable and ShortGapDetector get tier `compiler-trusted-transitive`, which is an import over-approximation; the per-declaration `assert_pure_kernel` rules it out.
- rigor-gate-advisory: pass (same counts; exit 1 in both, pre-existing).
- orphan-check: pass, 453/453 reachable from root.
- docstring-kind-lint: pass.
- module-header (report-only, not wired): all four are CONFORMING (3 -> 7 conforming).

### Caveats on the method
- Compiles and lint probes ran against the main build in `/home/mischa/projects/PhysProof/.lake`.
  Main is now b4725b17b, one commit past the merge 998a1ea5b. `git diff main 998a1ea5b` touches none of the modules' dependency directories, nor `lakefile.toml`, `lake-manifest.json` or `lean-toolchain`.
- The scratch trees carry a one-commit git history. Checks that read history (doc-freshness, doc-stale, name-exists-lint, check-bounds) saw the same history in both trees, so the diff between trees holds. Their absolute output can differ from the real repository.
- Pass 2 refreshed `.sorry-db` with `sorry-scan.sh` alone, without `classify-proof-kind.py`, in both trees alike.
- Pre-existing tool problem, not caused by these modules: `trust-factor.py` reads degenerate-witness keys `findings`/`violations`, but the report writes `mode_b_findings`/`registry_violations`.
  The documented ×0.2 mode-b multiplier therefore never applies in either tree.
- Out of gate scope, noted for consistency: "Driven by Compression Progress" is cited three different ways across the modules.
  KolmogorovUncomputable gives arXiv v2 plus DOI 10.1007/978-3-642-02565-5_4, CompressionProgress gives arXiv v2 with no DOI, and ShortGapDetector gives LNCS 5499 pp. 48-76.
  All three identifiers appear as FETCHED in `lit/citation_hygiene.md` (row 62). The other cited DOIs and arXiv ids I spot-checked (Lindley, Sun–Gomez–Schmidhuber, Mittal–Gupta, Li–Vitányi, Kolmogorov 1968, Solomonoff 1964) are also FETCHED entries.

### Evidence
- `raw/pass1/{base,new}/`, `raw/pass2/{base,new}/`: one output file per check, with command and exit code. `raw/rungates.sh`: the runner.
- `raw/compile/`: standalone compile of each staged file. `raw/lint_probe/`: per-module `#lint`.
- `raw/probe_degenerate_fix/`: the D1 one-token diff and its compile output. `raw/probe_disclosure_SGD.diff`: the C1-C6 disclosure edits.
- `raw/narr*_gatetree*.txt`: full narrative-audit and its `--gate`, both trees.

DONE
