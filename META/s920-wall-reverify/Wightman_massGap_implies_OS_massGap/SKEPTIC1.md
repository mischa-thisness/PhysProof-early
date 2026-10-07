# SKEPTIC 1 — Wightman_massGap_implies_OS_massGap (Reconstruction.lean:2062)

Target verdict under test: PROVABLE_AS_STATED_DEGENERATE; OSTheory is a singleton
(every OSTheory = trivialOSTheory), wall conclusion <-> 0 < Δ.

## S1-1 — statement and definitions re-read (by reading)
- Live wall (Reconstruction.lean ~2056-2062): `{FI : Type*} [Fintype FI] [DecidableEq FI] {H : Type*}
  [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H] (_qft : WightmanTheory FI H)
  (Δ : ℝ) (_hΔ : 0 < Δ) (_hqft : _qft.hasMassGap Δ) : ∃ os : OSTheory, os.hasMassGap Δ`, body `sorry`.
- `SchwingerFunction n := (EuclideanSpace ℝ (Fin (4*n)) → ℝ) → ℝ` (OsterwalderSchrader.lean:227).
- `OSTheory.schwinger_linear` quantifies over ALL functions f g; `euclidean_covariance` over all
  R with R*Rᵀ=1, all a, all f. So the coboundary argument (linear + invariant under one nonzero
  translation on the space of ALL functions => 0) is mathematically sound: τ(x)=x−(a,…,a) has the
  fundamental domain {0 ≤ x₀ < 1} (first block's time coord), so F ↦ F − F∘τ is onto.
- n = 0: ℝ^{4·0} is a point, linearity + `schwinger_zero` forces S₀ f = f 0. Remaining fields are
  Props, so proof irrelevance gives os = trivialOSTheory. Sound.
- Only one `structure OSTheory` in the tree (OsterwalderSchrader.lean:400); no shadowing.
- git: Reconstruction.lean / OsterwalderSchrader.lean / WightmanAxioms.lean clean vs HEAD;
  oleans (17:45, 18:10 on 2026-10-06) newer than sources (Aug 9, Oct 6 17:33, Sep 25). So the probes
  see the live definitions.

## S1-2 — copied probes re-run (COMPILED)
skeptic1/WallProbe.lean and skeptic1/SingletonProbe.lean are byte-identical copies (sha256 match).
Both exit 0; every #print axioms = [propext, Classical.choice, Quot.sound], no sorryAx, no project
axiom. Outputs in skeptic1/WallProbe.out, skeptic1/SingletonProbe.out. Reproduces the verdict's
claims (1)-(5) exactly as listed.
- `wall_provable : type_of% @PhysProof.Wightman_massGap_implies_OS_massGap.{u,v}` — type_of% takes
  the live constant's type verbatim, universe-polymorphic in both Type* binders; the proof term
  elaborates against that exact type, so no statement drift is possible here.

## S1-3 — olean staleness side-note (by reading; checked further in S1-5)
`PhysProof/Analysis/UnboundedOperator/BorelGradeCalculus.lean` (mtime 2026-10-05 10:14, commit
998a1ea5b 10:04) is newer than its olean (2026-10-04 17:44). Relevant only if it is in the import
closure of Reconstruction; checked by an #eval over the environment's module list below.

## S1-4 — independent control probe (COMPILED: skeptic1/SkepticProbe.lean, exit 0)
All #print axioms = [propext, Classical.choice, Quot.sound] unless noted. Output: skeptic1/SkepticProbe.out.
- C0 control: `#print axioms PhysProof.Wightman_massGap_implies_OS_massGap` = [propext, sorryAx,
  Classical.choice, Quot.sound]; `#check` prints `∀ {FI : Type u_1} [Fintype FI] [DecidableEq FI]
  {H : Type u_2} [...] (_qft : WightmanTheory FI H) (Δ : ℝ), 0 < Δ → _qft.hasMassGap Δ →
  ∃ os, os.hasMassGap Δ`. So the probes target the live, still-sorry'd constant.
- C1: hand-written `WallStmt.{u,v}` (universes explicit, same binders/instances) is `rfl`-equal to
  `type_of% @PhysProof.Wightman_massGap_implies_OS_massGap.{u,v}` (`wallStmt_eq_live`), and
  `wallStmt_holds` proves it with the reverted witness. Confirms claim (1) without relying on type_of%.
- C2 (sideways axis): `schwinger_eq_zero_spatial` re-derives S_n ≡ 0 (n ≥ 1) from invariance under the
  SPATIAL unit translation e₁ (floor of x₁), not the time translation used in WallProbe. From it,
  `schwingerFn_eq_trivial` and `OSTheory_eq_trivial'` (every os = trivialOSTheory) and
  `wall_conclusion_iff'` ((∃ os, os.hasMassGap Δ) ↔ 0 < Δ). Claims (2)-(4) reproduced by a second route.
- C3 (consistency / not-proving-too-much): `S0_not_collapsed`: ¬ ∀ os n g, os.schwingerFn n g = 0
  (fails at n = 0 via schwinger_zero). The collapse argument does not prove False.
- C4 (mutation controls on the abstract lemma, X = ℝ, σ x = x − 1): `geom_hyps_hold` shows the
  height/base/reconstruction hypotheses are jointly satisfiable; `mutantA` (evaluation at 0: linear,
  nonzero, NOT σ-invariant) and `mutantB` (indicator of f ≠ 0: σ-invariant, nonzero, NOT linear) show
  that dropping either analytic hypothesis breaks the conclusion. So both OSTheory fields used
  (schwinger_linear, euclidean_covariance) are load-bearing; the lemma is not vacuous.
- C5: `tripwire_direction` (any P with ¬ P trivialOSTheory has ¬ ∃ os, P os) and
  `strengthened_gap_unsat` (¬ ∃ os, os.hasMassGap Δ ∧ ∃ f, os.schwingerFn 2 f ≠ 0), with both conjuncts
  separately satisfiable (examples in file). Confirms knock-on (a): strengthening hasMassGap alone
  to exclude the zero kernel makes the wall's conclusion unsatisfiable.

## S1-5 — olean staleness resolved (COMPILED: skeptic1/StaleCheck.lean, exit 0)
BorelGradeCalculus IS in the probe closure (55 PhysProof modules listed by #eval in SkepticProbe.out),
but the loaded olean contains `PhysProof.BorelPVM.offDiagOpB_tendsto_strong`, the declaration added by
merge 998a1ea5b. So the newer mtime is a checkout touch, not stale content. In any case the verdict's
claims are about the conclusion side (OSTheory, OsterwalderSchrader.olean fresh) and the wall
hypotheses are unused, so they would survive a stale WightmanTheory olean.

## S1-6 — sibling check (COMPILED: skeptic1/SiblingTieProbe.lean, exit 0) — beyond the verdict
`twoPointTie_always`: `OSReconstructionTwoPointTie os qft` holds for EVERY os and EVERY qft, with
R := 0 (both the Gram tie and the heat-semigroup tie reduce to 0 = 0 since S₂ ≡ 0).
`reconstructionProperty_iff`: `OSReconstructionWithMassGapProperty FI os Δ hΔ hos` ↔
∃ H … qft, qft.isNontrivial ∧ qft.hasMassGap Δ. So the s799 strengthening of
`os_reconstruction_with_mass_gap_and_nontriviality_axiom` is vacated: the axiom again factors through
"∀ Δ > 0, ∃ nontrivial gapped qft", which the s799 note said it had stopped doing. This is the
"stronger claim" that the s803 note (OsterwalderSchrader.lean ~855-864) calls "not established ... and
not obviously true"; it is now kernel-checked, and it needs no gap hypothesis. Supports knock-on (b)/(c).
Axioms: [propext, Classical.choice, Quot.sound].

## S1-7 — what remains UNCHECKED (agree with the verdict's list)
- Satisfiability of `qft.hasMassGap Δ` (not load-bearing: conclusion is hypothesis-free).
- That a Schwartz-domain OSTheory removes the collapse (argued: ∫ f is a nonzero translation-invariant
  tempered distribution; F − F∘τ need not be Schwartz-onto since ∫ g ≠ 0 obstructs). Not compiled.
- Per-consumer re-audit of other OSTheory users beyond the tie/property checked in S1-6.

## Skeptic verdict
NOT REFUTED. Every compiled claim reproduces (byte-identical copies, exit 0, kernel three only), the
statement match is confirmed twice (type_of% and a hand-written rfl copy), the collapse is re-derived
on a second translation axis, the argument is shown not to prove too much (S₀ survives) and its two
analytic premises are shown load-bearing by mutants. The degenerate-provable classification and the
"do not land wall_provable" instruction stand.
