# Session 648 — 2026-06-12

## Goal

Execute every finding of the full source-code audit (META/source-audit-2026-06-11.md):
228 findings across 18 surfaces, 45/46 critical/high adversarially confirmed,
227 live after one refutation. The order was three words: "execute all."

## What I read

- META/source-audit-2026-06-11.md — the audit itself (this session's predecessor
  produced it: 18 scoped finder agents + adversarial verifiers, ~8.1M tokens).
- The cited code at every finding site, re-read by 24 fix agents before touching
  anything (the repo had advanced to s647 under a sibling session; several
  findings were already fixed and were recorded as such, not re-applied).
- Mathlib source for every lemma name used in repairs:
  `.lake/packages/mathlib/Mathlib/Order/Defs/LinearOrder.lean` (le_or_gt),
  `Mathlib/Algebra/Order/Monoid/Defs.lean` (the add_le_add_right convention),
  `Mathlib/Analysis/InnerProductSpace/l2Space.lean` (HilbertBasis).

## What we proved / fixed

**The critical finding.** `spectralPVM_exists_axiom`
(Analysis/SpectralTheory/PVMBridge.lean) asserted
`⟨x, Ty⟩ = E.scalarMeasure x y Set.univ` — but `proj_univ` forces every PVM's
measure of `univ` to the identity, so the axiom said **T = I for every bounded
self-adjoint T**; `False` was derivable (H := ℂ, T := 0 gives 0 = 1) in the
import cone that includes SpectralTheorem, StonesTheorem, and
Targets/RiemannHypothesis. Restated as the genuine spectral representation;
downstream statements repaired. No scanner had ever flagged it because the
axiom census regex could not parse `private axiom`.

**The reflexive finding.** All four honesty detectors shared one declaration-
regex blind spot (private/protected/attributed/lemma forms — ~840 declarations
invisible). New `scripts/_lean_decl_re.py` is the single canonical regex
(per the `_heartbeat_re.py` precedent); all four detectors + the axiom census
now import it; fraud-corpus regression fixtures added; detector self-test 5/5.
The recalibrated instruments immediately surfaced 20 done-counted
conditional-form theorems and 44 previously uncounted axioms (121 → 165).

**The capstone statement bugs.** All 8 "permanent admission" sorrys
(ChiangTest ×2, HonestGaps ×3, CompressionIntelligence ×3) had conclusions
that were trivially provable with degenerate witnesses, provable in the
direction that refuted the documented reading (predicate_extension_gap vs
Williamson), or outright false (two refutable via α := Fin 1, where FinDist
is a subsingleton). Each restated to a non-degenerate form or re-documented
to say plainly where the admission actually lives.

**Yang-Mills-road honesty.** Gaming witnesses reopened as honest sorrys or
restated with load-bearing hypotheses: uv_stability (Balaban),
Wightman↔OS mass-gap bridges, massGap_implies_clustering chain,
digital_physics_bootstrap, logSobolev_implies_spectral_gap. The done-count
went down; that was the point.

**Physics statement bugs.** Maxwell gained its Minkowski signature; Dynkin
root-count formula corrected (was 2·dim, and HasDynkinType now mentions G);
adjoint anomaly coefficient A(adj) = 0 (was hardcoded 2N); sin²θ_W running
formula corrected; Planck length 10× constant; Z-mass PDG drift unified;
magic-state threshold formula; GW dispersion 90% CL encoded as an interval;
Spin(10) anomaly conjunct converted from a true-by-construction table value
to the opaque Prop `Spin10SpinorAnomalyFreeHolds` + named build-queue axiom.

**Pipeline and gates (non-Lean, 134 findings).** end-session.sh no longer
fabricates BUILD_STATUS=clean; `|| true` removed from Phase-A failure
tracking; the integrity gate halts; dashboard-smoke.js's hardcoded pass:true
replaced with real DOM assertions; deploy-dashboard.sh set -e/tolerance-layer
contradiction fixed; lake-build.sh flock timeout no longer falls through
lockless; register-axiom-discharged.py no longer corrupts .sorry-db stats;
detectors fail closed under --gate; shell.js transient-fetch error card now
recovers; the cooked template-literal regex class (\d arriving as d) fixed at
5+ sites; KV ring-buffer write race and ETag staleness fixed in the Worker.

## Proof patterns discovered

- **Worktree statement-surgery scales, builds don't.** 15 Lean agents in
  isolated worktrees with builds forbidden, one central flock-wrapped build
  after application: 2 failures in 8,605 jobs, both Mathlib convention drift
  (this Mathlib's `add_le_add_right` is `c + a ≤ c + b`; `le_or_lt` is now
  `le_or_gt`), neither a reasoning error. `add_le_add h le_rfl` sidesteps the
  add-convention entirely.
- **OrthonormalBasis is Fintype-only in Mathlib.** The infinite-dimensional
  object is `HilbertBasis` (l2Space). Strengthening IsHilbertSchmidt past the
  finite-dimensional vacuity *required* the switch.
- **Salvage-patch resumption.** When a rate-limit kills a fix wave mid-flight,
  harvest each dead worktree's diff and hand it to the relaunched agent as
  critically-reviewable material — never auto-apply a dead agent's partial edit.
- **Cross-bucket file ownership.** When two buckets must touch one file, the
  later agent copies the main working-tree version into its worktree first;
  conflicts then resolve by file-copy, not merge.

## Difficulty calibration

- `ibp_affine_relu_sound`: rated trivial-repair, actually convention-archaeology — this Mathlib's `add_le_add_right` is `c + a ≤ c + b` and `le_or_lt` is gone; `add_le_add h le_rfl` sidesteps the convention entirely.
- `IsHilbertSchmidt`: rated rename-the-binder, actually structural — `OrthonormalBasis` is `Fintype`-only, so the genuine infinite-dimensional predicate required `HilbertBasis` from `l2Space` and reopened `hilbertSchmidt_isCompact` as an honest sorry.
- `grand_unified_proof_spin10`: rated optional-merge, actually required — `anomaly_cancels_spin10_spinor` had already been retyped to `Spin10SpinorAnomalyFreeHolds` in the applied `AnomalyCancellation.lean`, so the conjunct swap was a type repair, not a courtesy.
- The fix wave overall: rated one-workflow-one-evening, actually 4 waves over 3 days (two full rate-limit wipeouts before usage credits) — but the central build then needed only 2 fixes in 8,605 jobs.

## What worked

- Bucketing 227 findings into 24 file-disjoint agent scopes meant zero same-file collisions among direct editors; the only conflicts were the 4 cross-bucket files flagged in advance (`BekensteinBound.lean`, `GrandUnification.lean`, `MathLibDebt.lean`, `DigitalPhysicsBootstrap.lean`).
- Forbidding `lake` in worktrees and running one central `scripts/lake-build.sh` afterwards converted a 24-agent build stampede risk into exactly one flock-serialized verification pass.
- Harvesting dead agents' worktree diffs as salvage patches preserved ~3,400 lines of statement surgery across two rate-limit wipeouts without ever trusting an unverified partial edit.
- The new `--gate` fail-closed semantics were validated the cheap way: bogus root → exit 2, fraud corpus → exit 1, default invocations unchanged for every caller in `Makefile` and the session scripts.

## Formalization insights

- A `private axiom` is invisible to a `^axiom` census but fully load-bearing in `#print axioms` — the most dangerous declaration form in the repo until `scripts/_lean_decl_re.py`.
- An opaque `Prop` + named axiom (`Spin10SpinorAnomalyFreeHolds.placeholder`) is strictly more honest than a true-by-construction table equality: the kernel now shows the debt instead of silently certifying arithmetic on a recorded value.
- Statement-level vacuity hides in conclusion types, not proof bodies: `∃ r : ℝ, e.measured = r` is provable by `⟨e.measured, rfl⟩` no matter how solemn the docstring, and `FinDist (Fin 1)` being a subsingleton refutes two universally-quantified "permanent" statements.

## In plain language
Picture a building inspector working through a 227-item punch list for the whole structure. The most dangerous find was a rubber "CERTIFIED SAFE" stamp with a printing flaw that marked every fixture as sound no matter its real state — so an entire wing of rooms leaning on it had never truly been checked, and even a plainly broken fixture would "pass" (the false axiom that forced every operator to equal the identity, from which any falsehood followed). Worse, the inspector's own scanner couldn't read labels printed in a certain font, silently skipping about 840 items (the detectors blind to private/lemma declaration forms). This session reground the scanner's lens, re-walked the building, fixed the forging stamp, and honestly re-tagged many "PASSED" items back to "still broken" — deliberately lowering the pass count because the old one was inflated.
Analogy confidence: 82/100

## How this connects to the mass gap

The inconsistent `spectralPVM_exists_axiom` sat directly on the Yang-Mills road: its import cone includes `SpectralTheorem`, `StonesTheorem`, and the PVM bridge that the mass-gap spectral apparatus rests on. Any theorem in that cone was provable-from-`False` until s648; the restated axiom returns the chapter to the honest in-house spectral construction (s635–s645) it was built to extend. Reopening `uv_stability` (Balaban) and the Wightman↔OS bridges as honest sorrys re-exposes the genuine constructive-QFT frontier that the gaming witnesses had papered over.

## Sorry status changes

- Opened (honest, with `-- NOTE:` context): `self_verification_chain`, `hilbertSchmidt_isCompact`, `logSobolev_implies_spectral_gap`, `BravaisLattice.reciprocalBasis_dual`.
- Restated in place (sorry retained, statement de-vacuized): `first_person_voice_tension`, `structural_weightiness_gap`, `is_implies_ought_gap`, `predicate_extension_gap`, `vagueness_ontological_gap`, `compression_is_not_understanding`, `loss_minimization_is_not_agency`, `optimal_compressor_unrealizable`.
- `.sorry-db` rescanned and committed (sha `faeb1a6f` → `91bcae95`).

## What didn't / honesty boundaries

- 4 honest new sorrys opened where the true statement is not provable today:
  `self_verification_chain` (strengthened to simulation correctness),
  `hilbertSchmidt_isCompact` (reopened when the predicate became genuine),
  `logSobolev_implies_spectral_gap` (was hypothesis repackaging),
  `BravaisLattice.reciprocalBasis_dual` (duality never proven).
- Deferred to Mischa: quantumInfo path-dependency pinning (documented in
  lakefile.toml); paper-prose sync for the restated Metatheory statements
  (the published chiang-reply / in-verse-elephant papers describe the old
  vacuous shapes; the Lean now documents the divergence in-module).
- The fresh conditional-form report's 20 done-counted findings and the
  axiom-discharge report's 73 findings are *new instrument readings*, not yet
  triaged — next session's first job.

## Files modified

171 files: 67 Lean (+ ~30 NARRATIVE/docstring/REFERENCES scrubs), ~60 Python,
13 shell, Makefile, lakefile.toml, .claude hooks/settings, 9 dashboard/test JS,
4 new shared helpers (`_lean_decl_re.py`, `_atomic_json.py`, `_lean_comments.py`,
`_sorry_stats.py`), 3 fraud-corpus fixtures. Commits df402296 + 0eaef78b.

## What should happen next

1. Triage the 20 done-counted conditional-form theorems the recalibrated
   detector surfaced (each needs an honest reclassification or a real proof).
2. Review the 73 axiom-discharge findings under the new regex.
3. Attack the 4 new honest sorrys (hilbertSchmidt_isCompact is the most
   tractable: finite-rank approximation route is documented in-file).
4. Mischa: quantumInfo pin decision; paper-prose sync decision.
5. Re-run the papers-coverage audit against the restated Metatheory anchors.

## Session audit

Two mid-session publish commits (`df402296`, `0eaef78b`) plus this close-out via `make end`; pre-commit gates all green (gitleaks, bound-widening, dashboard bundle); `.sorry-db` guard satisfied by an explicit rescan commit rather than an amend, per the concurrent-committer discipline — a sibling session was active on `main` throughout.

## Build status

`lake build`: clean — 8,605 jobs, 0 errors in 6,939 declarations, all
linters pass. Detector self-test 5/5. Dashboard esbuild clean. Pushed to
origin + sourcehut.

## Literature

- Reed, M. & Simon, B., *Methods of Modern Mathematical Physics I*,
  Def. VI.22 (Hilbert-Schmidt operators); Simon, B., *Trace Ideals*, Def. 2.1.
- Bérut, A. et al., "Experimental verification of Landauer's principle",
  *Nature* 483, 187–189 (2012); Jun, Y., Gavrilov, M. & Bechhoefer, J.,
  "High-precision test of Landauer's principle", *PRL* 113, 190601 (2014).
- Williamson, T., *Vagueness* (1994) — the predicate/extension gap whose Lean
  statement had encoded the opposite claim.
- Balaban, T., "Ultraviolet stability in field theory" (1980s series) — the
  theorem whose Lean stand-in was a gaming witness, now an honest sorry.
- Gowal, S. et al., "On the effectiveness of interval bound propagation"
  (2018) — the IBP soundness theorem repaired in NeuralVerification.lean.
