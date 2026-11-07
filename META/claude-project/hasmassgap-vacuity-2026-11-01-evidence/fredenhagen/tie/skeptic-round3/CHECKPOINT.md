# skeptic-round3 checkpoint (Wightman tie)
Started 2026-11-06 21:29 MST. Subject: ../ (tie). Sources copied to src/ (sha256 equal to tie/ at copy time).
Build dir: build/ (empty at start). Mutants in mut/. Density combination in dens/.

## F1 (21:37) fresh rebuild: 24/24 exit 0
build.sh (my copy) compiled 14 deps + 10 tie modules from src/ into empty build/, cd'ing into the source dir
(Lean 4.36 refuses an input outside cwd root: first attempt failed on that, no olean produced).
0 errors, 0 sorry warnings. One deprecation warning (if_neg) in WightmanTieFinal.
axioms_census.py over logs/: 230 #print axioms lines; exactly one nonstandard:
freeWightman_eq -> PhysProof.freeScalarField_locality_axiom (expected; statement names freeScalarField).
Tie modules alone: 104 prints (matches colleague's count 104 / 103 standard + 1).
Density chain copies (dens/src, sha256 = originals) compiled into empty dens/build: 9/9 exit 0, 31 prints all standard.
Source scan: no axiom/sorry/native_decide/extern/implemented_by in any copied file;
allowUnsafeReducibility only for `attribute [local reducible] BoseFockSpace ScalarFockSpace` (elaborator-only).
OverlayCheck.lean not built: it needs a candidate HaagKastler patch overlay that main lacks (HKTheory.hasCollarMassGap absent on main).

## F2 (21:45) density combination compiled, unconditional, standard axioms
dens/src/WightmanTieFinalDR.lean = src/WightmanTieFinal.lean with the one line `import Density` -> `import DensityReduction`
(diff shows only that line). Compiled into dens/build against build/ (tie) + dens/build (chain).
dens/src/FreeRealizedNotHasMassGap.lean, exit 0:
  free_realized_not_hasMassGap (m) (hm : 0 < m) :
    (freeRealization m hm).IsBoundedCyclic ∧ (freeWightman m hm).hasMassGap (2*π*m) ∧
    ZeroEnergyNondegenerate (freeWightman m hm) ∧ ¬ (FreeScalarVacuumAlgebraNet.theory m hm).hasMassGap (2*π*m)
  := free_realization_not_hasMassGap_of_density m hm (DensityRoute.oneParticleTubeDensity m hm)
  axioms [propext, Classical.choice, Quot.sound]. Also free_realized_collar_but_not_hasMassGap (adds
  Lens3.HasCollarMassGap at 2πm and failure at every Δ), realized_gap_transfer_to_hasMassGap_false; all standard.
Control: ClashControl.lean (import WightmanTieFinal [built on Density] + DensitySkeleton) fails:
  "environment already contains 'PhysProof.DensityProbe.OneParticleTubeDensity' from Density". So the clash is real
  and the DR rebuild is what resolves it.
CombAudit.lean: pp.fullNames #check pins theory = PhysProof.FreeScalarVacuumAlgebraNet.theory, predicate =
  HKTheory.hasMassGap; comb_pin standard; restating the gap on freeScalarField itself (rw freeWightman_eq) picks up
  freeScalarField_locality_axiom, as expected.

## F3 (21:55) mutants on `covariant` (mut/MutCovariance.lean, exit 0, all standard axioms)
M-cov-1 (field deleted): RealizationNoCov twoConstHK qft built in ANY theory with a unit v ⊥ Ω
  (π f = f true • P + f false • (1-P), P = rank-one onto (Ω+v)/√2, ⟨Ω,PΩ⟩ = 1/2 gives state_eq).
  noCov_transfer_false: the covariance-free transfer is FALSE on freeWightman (gap 2πm, nondegenerate):
  twoConstHK never clusters. withCov_none: same net, same theory, with `covariant` there is no realization.
  => `covariant` is load-bearing.
M-cov-2 (covariance only for timeElement t): hasCommutationClustering and hasCollarMassGap still compile.
  => the lab-frame headlines use only time covariance (they are the abstract GappedRepresentation result plus
  time_eq_expOp). Full Poincare covariance is used only by hasDirectionalCommutationClustering / frame
  versions (lab_translate_pullback) and by the converse (coeff_eq_cov uses spatial shifts). Not overstatement
  in the code, but the notes' framing "a realization supplies the group law" matters only for the directional form.

## F4 (22:02) mutants on the hypothesis, rate, cyclicity (mut/MutHypRate.lean, exit 0, all standard)
(first compile had one rw failure -> the census showed sorryAx in two closures; fixed with state_eq.trans; clean now)
M-nd-1 transfer_without_nd_false: drop ZeroEnergyNondegenerate -> false (ZeroMomentum model + scalarLocal realization).
M-nd-2 fredenhagen_without_nd_false: operator-level FredenhagenBoundAt without nd -> false.
M-rate-1 transfer_faster_rate_false: ∀ ε>0, transfer at (1+ε)Δ false on freeRealization (free_not_clustering_above).
M-rate-2 collar_faster_rate_false: collar at (1+ε)2π false (Lens3.hasCollarMassGap_iff). rate_attained: 2πm holds.
M-cyc-1 converse_without_cyclicity_false: converse with no cyclicity false (one-point net in the model).
M-cyc-2 converse_with_global_cyclicity_false: with IsCyclic instead of IsBoundedCyclic false: scalarLocal
  realization of the model is cyclic and has HasCollarMassGap at every rate (new lemma scalarLocal_hasCollarMassGap:
  local algebras are scalars). So IsBoundedCyclic is load-bearing in nondegenerate_of_hasCollarMassGap.
clauses_each_refutable: each clause of free_realization_all_clauses fails on some instance.

## F5 (22:03) leanchecker (toolchain binary, module-local replay) exit 0 on all 34 modules
(14 deps, 10 tie, 8 density chain incl. DensityReduction, WightmanTieFinalDR, FreeRealizedNotHasMassGap);
negative control (nonexistent module) exit 1. Logs in replay/.

## F6 (22:12) freeWightman, open private, environment-wide axiom scan
mut/AuditFree.lean (exit 0): locality_statement_match: freeScalarField_locality_constructed m hm has the type
  `type_of% (freeScalarField_locality_axiom m hm)` (elaborator defeq), standard axioms. Field-wise rfl for
  fieldMap, poincareRep, spectralMeasureH, commonDomain. freeWightman and free_realization_all_clauses standard.
mut/AuditRflNeg.lean (expected fail, fails): `zeroFieldTheory (freeWightman 1 _) = freeScalarField 1 _ := rfl`
  is rejected, so freeWightman_eq's rfl is not accepting arbitrary data. (AuditRflNeg2 was malformed:
  its error is a structure-update elaboration error, not an rfl rejection; discarded.)
mut/EnvScan.lean: collectAxioms on EVERY constant of 26 modules (1071 constants; FredenhagenFinal not on the
  tie's import path, its 40 prints were standard): the only nonstandard closure is freeWightman_eq.
  Scanner control mut/EnvScanCtl.lean with a planted axiom: reports skepticUsesPlanted and the axiom. Load-bearing.
dens/src/EnvScanDens.lean: 248 constants of the chain + DR + combination: only freeWightman_eq nonstandard.
open private: kernel-irrelevant (name resolution only; closures follow private constants, printed with ✝).
  The private "_axiom"-named items used by freeWightman are defs/theorems, not axioms (freeWightman standard).
  Fidelity guard is freeWightman_eq (rfl); drift in the private names fails loudly at compile.

## F7 (22:20) reading: WightmanRealization fidelity, the counter-model, the notes
- leanchecker exit 0 on MutCovariance, MutHypRate, AuditFree as well.
- WightmanRealization = unital *-hom of the global algebra + vector state + Ad U covariance. It ties hk to (H, Ω, U)
  only: no fieldMap (free_net_realizes_zero_field), no faithfulness. Too weak as an EXISTENCE clause: the one-point net
  and the scalar-local net realize every theory, so "∃ realized net that clusters" is trivially true via one-point;
  content lives only in the ∀-R form (realized_transfer) or with IsBoundedCyclic. IsBoundedCyclic excludes one-point
  and scalar-local (compiled) and, by a hand argument (H grade, not compiled), any net whose local algebras generate an
  abelian algebra in a gapped theory (Koopman conjugation J commutes with U, spectrum symmetric, contradicts gap).
  Not too strong: the free net satisfies it with π = inclusion; any vacuum-sector covariant net in B(H) does.
- ZeroMomentum counter-model: every non-field field genuine (separable L², rep law U_mul, unitary, vacuum invariant,
  vacuum_unique by boost + wandering sets, Stone generators of marginals of borelPVM4(q), spectral condition via q ∈ V+,
  gap by band bump, degenerate by off-band bump). FieldIndex = Unit (nonempty). fieldMap = 0, spinRep = 1,
  commonDomain = ⊤: covariance and locality hold only because fields vanish. Shows: WightmanTheory as stored
  (no cyclicity clause, uniqueness only for cover-fixed vectors) does not entail ZeroEnergyNondegenerate. Does not
  show anything about a theory whose fields are cyclic; does not decide whether the model has any bounded-cyclic
  realization at all (the converse only shows none clusters).
- Notes overstatements: (1) record item 4 "a compiled counter-model satisfies every field" needs "with all smeared
  fields zero"; (2) record Stage B "whether every Wightman theory admits a bounded-cyclic realization ... in this
  structure it is false without nondegeneracy (intended_gap_transfer_false)": that theorem refutes existence of a
  bounded-cyclic realization WITH collar clustering, not existence of a bounded-cyclic realization; (3) record item 2's
  pending clause is now discharged (F2). OverlayCheck.lean not re-run (needs the patch overlay rebuilt under the tie).
