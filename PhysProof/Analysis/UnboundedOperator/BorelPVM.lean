/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/- @dashboard
id: borel_pvm
label: Borel-grade PVM (BorelPVM)
phase: 1
difficulty: medium
blocks:
blockedBy: spectral_measure
desc: PVMs with proj restricted to measurable sets — the grade where the textbook spectral theorem is true. Stage 0 of the general-case program; ported scalar/polarization/complex-measure layer + dyadic stepApprox.
relevance: The all-sets PVM laws are over-quantified — the s733 recon showed a representing all-sets PVM for a continuous-spectrum operator would extend Lebesgue measure to ALL subsets (impossible under CH, Banach–Kuratowski 1929; RVM-cardinal strength, Ulam 1930). BorelPVM is the additive parallel on which spectral_theoremB (Stage 5) is stated and PROVED, not axiomatized. All-sets PVMs restrict via toBorelPVM; no map goes back.
ref: META/spectral-general-case-program-2026-07-23.md, SpectralMeasure.lean
integrity: 100
findings: 0
contagion: 0
links:
  - Reed & Simon, Methods of Modern Mathematical Physics Vol. I, Thm VII.7-VII.8, VIII.6 | https://doi.org/10.1016/B978-0-12-585001-8.X5001-6 | source
  - Schmüdgen, Unbounded Self-adjoint Operators on Hilbert Space, Thm 5.8 | https://doi.org/10.1007/978-94-007-4753-1 | source
  - Banach & Kuratowski, Sur une généralisation du problème de la mesure, Fund. Math. 14 (1929) | https://doi.org/10.4064/fm-14-1-127-131 | source
  - Ulam, Zur Masstheorie in der allgemeinen Mengenlehre, Fund. Math. 16 (1930) | https://doi.org/10.4064/fm-16-1-140-150 | source
---
# Borel-grade projection-valued measures

`BorelPVM H` restricts the `proj` field to measurable sets — the honest home
of the spectral theorem. Stage 0 of the spectral general-case program.
-/

/- NARRATIVE
The all-sets `ProjectionValuedMeasure` structure demands `proj : Set ℝ →
OrthogonalProjection H` with multiplicativity and σ-additivity quantified over
ARBITRARY sets. Session 733's recon found this is not an innocent generality:
for multiplication by the coordinate on L²[0,1], an all-sets representing PVM
would induce a σ-additive total-mass-1 extension of Lebesgue measure to every
subset of [0,1] vanishing on singletons — impossible under CH
(Banach–Kuratowski 1929), and of real-valued-measurable-cardinal strength in
ZFC (Ulam 1930). The two spectral axioms stated over that structure
(`spectralPVM_exists_axiom`, `spectral_theorem_axiom`) are therefore not the
textbook theorem: they are unprovable-in-ZFC statements wearing its coat.

This file is Stage 0 of the supersession program
(`META/spectral-general-case-program-2026-07-23.md`): the ADDITIVE parallel
structure `BorelPVM` whose `proj` takes a `MeasurableSet` witness, plus the
port of the D5 scalar/polarization/complex-measure layer (the ~730-LOC public
drawer of `SpectralMeasure.lean`, whose proofs only ever sample measurable
sets — which is why they transfer) and the dyadic `stepApprox` (whose `Ico`
cells carry `measurableSet_Ico` for free). Every all-sets PVM restricts to a
`BorelPVM` (`ProjectionValuedMeasure.toBorelPVM`), so the diagonal program's
instances flow through untouched; by §0 of the program bank NO map goes the
other way — an all-sets extension of a Borel PVM cannot exist in general, and
none is attempted here.

The old structure, its axioms, and its consumers are untouched (additive-only
mandate). Stage 1 constructs the bounded spectral PVM at this grade via
Riesz–Markov, superseding the existence axiom with a theorem.
-/

/- PLAIN
A measuring instrument was specified to answer "how much of the signal falls
in region V?" for EVERY conceivable region V — including pathological dust
clouds no laboratory could ever delimit. It turns out no instrument satisfying
that spec can exist for ordinary continuous signals: the spec itself was
over-quantified, like demanding a map of a coastline accurate at every scale
simultaneously. This file writes the corrected spec: the instrument only
answers for surveyable regions (measurable sets), which is all any theorem
ever asked of it. Every existing instrument satisfies the corrected spec by
forgetting the impossible promise; nothing needs to be rebuilt, and the
promises that were actually used — total mass, additivity, interference
bookkeeping — carry over verbatim.
confidence: 78
breaks: "No instrument can exist" is relative to ZFC+CH (Banach–Kuratowski), not engineering; "surveyable" stands in for the Borel σ-algebra, whose closure laws have no coastline counterpart.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <path d="M10 24 q6 -10 14 -4 t12 2 q6 8 -2 12 q-10 6 -18 0 q-8 -4 -6 -10 z" stroke="var(--red)" stroke-dasharray="3 2"/>
  <line x1="10" y1="14" x2="36" y2="38" stroke="var(--red)"/>
  <line x1="36" y1="14" x2="10" y2="38" stroke="var(--red)"/>
  <text x="6" y="48" font-size="6" fill="var(--red)" stroke="none">every conceivable region</text>
  <rect x="48" y="16" width="24" height="18" rx="2" stroke="var(--green)" stroke-width="2"/>
  <path d="M52 26 L57 31 L68 20" stroke="var(--green)" stroke-width="2"/>
  <text x="46" y="44" font-size="6" fill="var(--green)" stroke="none">surveyable (Borel)</text>
  <line x1="12" y1="60" x2="68" y2="60" stroke="var(--text3)"/>
  <text x="10" y="72" font-size="7" fill="var(--text3)" stroke="none">the corrected spec - all any theorem used</text></svg>
-/

import PhysProof.Analysis.UnboundedOperator.SpectralMeasure
import Mathlib.Util.AssertNoSorry

noncomputable section

namespace PhysProof

open MeasureTheory Set Function

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- **Borel-grade projection-valued measure.**

A projection-valued measure on ℝ whose `proj` field is defined ONLY on
measurable sets: `proj : ∀ S : Set ℝ, MeasurableSet S → OrthogonalProjection H`,
with the four PVM laws (empty, total, multiplicativity, σ-additivity)
quantified over measurable sets.

This is the grade at which the spectral theorem is actually true
(Reed & Simon Vol. I Thm VII.7-VII.8 / VIII.6; Schmüdgen Thm 5.8 — both state
the Borel version). The all-sets `ProjectionValuedMeasure` quantifies
`proj_inter` / `proj_iUnion_disjoint` over arbitrary subsets, and the s733
recon (recorded in the `spectralPVM_exists_axiom` /
`spectral_theorem_axiom` docstrings) shows existence at that grade is not
provable in ZFC and fails under CH at continuous-spectrum instances.

`BorelPVM` is an ADDITIVE parallel structure (Stage 0 of
`META/spectral-general-case-program-2026-07-23.md`): the old structure, its
axioms, and its consumers are untouched. Every all-sets PVM restricts
(`ProjectionValuedMeasure.toBorelPVM`); by the program bank's §0 no junk
extension back is possible in general, and none is attempted.

Since `MeasurableSet S` is a `Prop`, proof irrelevance makes `proj S h`
independent of the witness `h` (see `BorelPVM.proj_proof_irrel`). -/
structure BorelPVM (H : Type*) [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] [CompleteSpace H] where
  proj : ∀ S : Set ℝ, MeasurableSet S → OrthogonalProjection H
  proj_empty : proj ∅ MeasurableSet.empty = OrthogonalProjection.zero
  proj_univ : proj univ MeasurableSet.univ = OrthogonalProjection.id
  proj_inter : ∀ (S T : Set ℝ) (hS : MeasurableSet S) (hT : MeasurableSet T),
    (proj (S ∩ T) (hS.inter hT)).toClm = (proj S hS).toClm.comp (proj T hT).toClm
  proj_iUnion_disjoint : ∀ (f : ℕ → Set ℝ) (hf : ∀ i, MeasurableSet (f i)),
    Pairwise (Disjoint on f) →
    ∀ (x : H), Filter.Tendsto
      (fun n => Finset.sum (Finset.range n) (fun i => (proj (f i) (hf i)).toClm x))
      Filter.atTop (nhds ((proj (⋃ i, f i) (MeasurableSet.iUnion hf)).toClm x))

namespace BorelPVM

/-- The projection does not depend on the measurability witness (proof
irrelevance — `MeasurableSet S` is a `Prop`). -/
theorem proj_proof_irrel (E : BorelPVM H) (S : Set ℝ)
    (h₁ h₂ : MeasurableSet S) : E.proj S h₁ = E.proj S h₂ := rfl

/-- Congruence for `proj` under set equality, transporting the measurability
witness. The safe replacement for rewriting a set equality underneath the
dependent `proj` argument (a raw `rw` would produce an ill-typed motive). -/
theorem proj_congr (E : BorelPVM H) {S T : Set ℝ} (h : S = T)
    (hS : MeasurableSet S) (hT : MeasurableSet T) :
    E.proj S hS = E.proj T hT := by
  subst h; rfl

-- NOTE (s826): Borel-grade `proj_subset_zero` (measurable `S ⊆ T`, `E(T) = 0`
-- ⟹ `E(S) = 0`) is NOT declared here. It already lives downstream at
-- `Analysis/SpectralTheory/BoundedBorelIntegration.lean:86`, alongside
-- `proj_subset` / `proj_commute`. Recorded because s826 wrote a duplicate of it
-- after grepping only this file — the structure's home is the intuitive place
-- to look and is the wrong one. The right check is a tree-wide grep.

/-- Borel-grade port of `ProjectionValuedMeasure.inner_proj_disjoint`
(s736, Stage 0): projections onto disjoint measurable sets have orthogonal
ranges — `⟨E(S)x, E(T)y⟩ = 0` for `S ∩ T = ∅`. -/
theorem inner_proj_disjoint (E : BorelPVM H) {S T : Set ℝ}
    (hS : MeasurableSet S) (hT : MeasurableSet T) (hST : Disjoint S T)
    (x y : H) :
    @inner ℂ H _ ((E.proj S hS).toClm x) ((E.proj T hT).toClm y) = 0 := by
  have hinter : S ∩ T = ∅ := Set.disjoint_iff_inter_eq_empty.mp hST
  have hproj : E.proj (S ∩ T) (hS.inter hT) = OrthogonalProjection.zero :=
    (E.proj_congr hinter (hS.inter hT) MeasurableSet.empty).trans E.proj_empty
  calc @inner ℂ H _ ((E.proj S hS).toClm x) ((E.proj T hT).toClm y)
      = @inner ℂ H _ x ((E.proj S hS).toClm ((E.proj T hT).toClm y)) := by
        rw [(E.proj S hS).self_adjoint]
    _ = @inner ℂ H _ x ((E.proj (S ∩ T) (hS.inter hT)).toClm y) := by
        rw [E.proj_inter S T hS hT]; rfl
    _ = 0 := by rw [hproj]; simp [OrthogonalProjection.zero]

/-- Borel-grade port of `ProjectionValuedMeasure.proj_finite_sum` (s736,
Stage 0): for a disjoint measurable family that is eventually empty, the
partial sums stabilize to the projection on the union. -/
theorem proj_finite_sum (E : BorelPVM H) (N : ℕ) (f : ℕ → Set ℝ)
    (hf : ∀ i, MeasurableSet (f i))
    (hf_disj : Pairwise (Disjoint on f))
    (hf_tail : ∀ k, N ≤ k → f k = ∅)
    (x : H) :
    Finset.sum (Finset.range N) (fun i => (E.proj (f i) (hf i)).toClm x) =
    (E.proj (⋃ i, f i) (MeasurableSet.iUnion hf)).toClm x := by
  have htend := E.proj_iUnion_disjoint f hf hf_disj x
  have hstab : ∀ n, N ≤ n →
      Finset.sum (Finset.range n) (fun i => (E.proj (f i) (hf i)).toClm x) =
      Finset.sum (Finset.range N) (fun i => (E.proj (f i) (hf i)).toClm x) := by
    intro n hn
    rw [← Finset.sum_range_add_sum_Ico (h := hn)]
    suffices Finset.sum (Finset.Ico N n)
        (fun i => (E.proj (f i) (hf i)).toClm x) = 0 by
      rw [this, add_zero]
    apply Finset.sum_eq_zero
    intro k hk
    rw [Finset.mem_Ico] at hk
    rw [(E.proj_congr (hf_tail k hk.1) (hf k) MeasurableSet.empty).trans
      E.proj_empty]
    simp [OrthogonalProjection.zero]
  set target := Finset.sum (Finset.range N)
    (fun i => (E.proj (f i) (hf i)).toClm x)
  have hconv : Filter.Tendsto (fun n => Finset.sum (Finset.range n)
      (fun i => (E.proj (f i) (hf i)).toClm x)) Filter.atTop (nhds target) :=
    tendsto_atTop_of_eventually_const hstab
  exact tendsto_nhds_unique hconv htend

/-- Borel-grade port of `ProjectionValuedMeasure.proj_pair_add` (s736,
Stage 0): binary additivity `E(S ∪ T) = E(S) + E(T)` pointwise, for disjoint
measurable `S`, `T`. -/
theorem proj_pair_add (E : BorelPVM H) {S T : Set ℝ}
    (hS : MeasurableSet S) (hT : MeasurableSet T) (hST : Disjoint S T)
    (x : H) :
    (E.proj (S ∪ T) (hS.union hT)).toClm x =
    (E.proj S hS).toClm x + (E.proj T hT).toClm x := by
  classical
  set f : ℕ → Set ℝ := fun k => if k = 0 then S else if k = 1 then T else ∅
    with hf
  have hfm : ∀ i, MeasurableSet (f i) := by
    intro i
    simp only [hf]
    split_ifs <;> first | exact hS | exact hT | exact MeasurableSet.empty
  have hf0 : f 0 = S := by simp [hf]
  have hf1 : f 1 = T := by simp [hf]
  have hf_tail : ∀ k, 2 ≤ k → f k = ∅ := by
    intro k hk
    have h0 : k ≠ 0 := by omega
    have h1 : k ≠ 1 := by omega
    simp [hf, h0, h1]
  have hf_disj : Pairwise (Disjoint on f) := by
    intro i j hij
    simp only [Function.onFun, hf]
    rcases lt_or_ge i 2 with hi | hi
    · rcases lt_or_ge j 2 with hj | hj
      · interval_cases i <;> interval_cases j <;> simp_all [hST.symm]
      · have hje : (if j = 0 then S else if j = 1 then T else ∅) = ∅ := by
          have h0 : j ≠ 0 := by omega
          have h1 : j ≠ 1 := by omega
          simp [h0, h1]
        rw [hje]
        exact Set.disjoint_iff_inter_eq_empty.mpr (Set.inter_empty _)
    · have hie : (if i = 0 then S else if i = 1 then T else ∅) = ∅ := by
        have h0 : i ≠ 0 := by omega
        have h1 : i ≠ 1 := by omega
        simp [h0, h1]
      rw [hie]
      exact Set.disjoint_iff_inter_eq_empty.mpr (Set.empty_inter _)
  have hunion : (⋃ i, f i) = S ∪ T := by
    ext y
    simp only [Set.mem_iUnion, Set.mem_union, hf]
    constructor
    · rintro ⟨i, hi⟩
      split_ifs at hi with h0 h1
      · exact Or.inl hi
      · exact Or.inr hi
      · exact absurd hi (Set.notMem_empty y)
    · rintro (hS' | hT')
      · exact ⟨0, by simp [hS']⟩
      · exact ⟨1, by simp [hT']⟩
  have hsum := E.proj_finite_sum 2 f hfm hf_disj hf_tail x
  have hcongr : E.proj (⋃ i, f i) (MeasurableSet.iUnion hfm) =
      E.proj (S ∪ T) (hS.union hT) :=
    E.proj_congr hunion _ _
  rw [hcongr] at hsum
  have hproj0 : E.proj (f 0) (hfm 0) = E.proj S hS := E.proj_congr hf0 _ _
  have hproj1 : E.proj (f 1) (hfm 1) = E.proj T hT := E.proj_congr hf1 _ _
  simp only [Finset.sum_range_succ, Finset.sum_range_zero, zero_add,
    hproj0, hproj1] at hsum
  exact hsum.symm

/-- Borel-grade port of `ProjectionValuedMeasure.proj_compl` (s736, Stage 0):
`E(Sᶜ) = id − E(S)` pointwise. -/
theorem proj_compl (E : BorelPVM H) {S : Set ℝ} (hS : MeasurableSet S)
    (x : H) :
    (E.proj Sᶜ hS.compl).toClm x = x - (E.proj S hS).toClm x := by
  have hpair := E.proj_pair_add (S := S) (T := Sᶜ) hS hS.compl
    disjoint_compl_right x
  have hcongr : E.proj (S ∪ Sᶜ) (hS.union hS.compl) =
      E.proj univ MeasurableSet.univ :=
    E.proj_congr (Set.union_compl_self S) _ _
  rw [hcongr, E.proj_univ] at hpair
  simp only [OrthogonalProjection.id, ContinuousLinearMap.id_apply] at hpair
  rw [eq_comm, add_comm] at hpair
  exact eq_sub_of_add_eq hpair

/-- Borel-grade port of `ProjectionValuedMeasure.hasSum_norm_sq_proj` (s736,
Stage 0): infinite Pythagorean theorem — for a pairwise disjoint measurable
family, `‖E(⋃ Sᵢ)x‖² = Σ' ‖E(Sᵢ)x‖²` in `HasSum` form. -/
theorem hasSum_norm_sq_proj (E : BorelPVM H) (f : ℕ → Set ℝ)
    (hf : ∀ i, MeasurableSet (f i)) (hf_disj : Pairwise (Disjoint on f))
    (x : H) :
    HasSum (fun i => ‖(E.proj (f i) (hf i)).toClm x‖ *
        ‖(E.proj (f i) (hf i)).toClm x‖)
      (‖(E.proj (⋃ i, f i) (MeasurableSet.iUnion hf)).toClm x‖ *
        ‖(E.proj (⋃ i, f i) (MeasurableSet.iUnion hf)).toClm x‖) := by
  have htend := E.proj_iUnion_disjoint f hf hf_disj x
  have hcont : Continuous (fun v : H => ‖v‖ * ‖v‖) :=
    continuous_norm.mul continuous_norm
  have hnorm_tend : Filter.Tendsto
      (fun n => ‖Finset.sum (Finset.range n)
          (fun i => (E.proj (f i) (hf i)).toClm x)‖ *
        ‖Finset.sum (Finset.range n)
          (fun i => (E.proj (f i) (hf i)).toClm x)‖)
      Filter.atTop
      (nhds (‖(E.proj (⋃ i, f i) (MeasurableSet.iUnion hf)).toClm x‖ *
        ‖(E.proj (⋃ i, f i) (MeasurableSet.iUnion hf)).toClm x‖)) :=
    hcont.continuousAt.tendsto.comp htend
  have hpyth : ∀ n, ‖Finset.sum (Finset.range n)
      (fun i => (E.proj (f i) (hf i)).toClm x)‖ *
      ‖Finset.sum (Finset.range n)
        (fun i => (E.proj (f i) (hf i)).toClm x)‖ =
      Finset.sum (Finset.range n)
        (fun i => ‖(E.proj (f i) (hf i)).toClm x‖ *
          ‖(E.proj (f i) (hf i)).toClm x‖) := by
    intro n
    apply ProjectionValuedMeasure.norm_sq_sum_orthogonal
    intro i _ j _ hij
    exact E.inner_proj_disjoint (hf i) (hf j) (hf_disj hij) x x
  have htend_sum : Filter.Tendsto
      (fun n => Finset.sum (Finset.range n)
        (fun i => ‖(E.proj (f i) (hf i)).toClm x‖ *
          ‖(E.proj (f i) (hf i)).toClm x‖))
      Filter.atTop
      (nhds (‖(E.proj (⋃ i, f i) (MeasurableSet.iUnion hf)).toClm x‖ *
        ‖(E.proj (⋃ i, f i) (MeasurableSet.iUnion hf)).toClm x‖)) := by
    have : (fun n => Finset.sum (Finset.range n)
        (fun i => ‖(E.proj (f i) (hf i)).toClm x‖ *
          ‖(E.proj (f i) (hf i)).toClm x‖)) =
      (fun n => ‖Finset.sum (Finset.range n)
          (fun i => (E.proj (f i) (hf i)).toClm x)‖ *
        ‖Finset.sum (Finset.range n)
          (fun i => (E.proj (f i) (hf i)).toClm x)‖) :=
      funext (fun n => (hpyth n).symm)
    rw [this]
    exact hnorm_tend
  exact (hasSum_iff_tendsto_nat_of_nonneg
    (fun i => mul_self_nonneg _) _).mpr htend_sum

/-! ## The diagonal scalar spectral measure at Borel grade -/

/-- The raw set function `S ↦ ‖E(S)x‖²` — already in the exact shape
`Measure.ofMeasurable` consumes. At Borel grade this needs no restriction
convention: `proj` is only defined on measurable sets. -/
private def scalarPVMSetFnB (E : BorelPVM H) (x : H) :
    ∀ (S : Set ℝ), MeasurableSet S → ENNReal :=
  fun S hS => ENNReal.ofReal
    (‖(E.proj S hS).toClm x‖ * ‖(E.proj S hS).toClm x‖)

private theorem scalarPVMSetFnB_empty (E : BorelPVM H) (x : H) :
    scalarPVMSetFnB E x ∅ MeasurableSet.empty = 0 := by
  simp only [scalarPVMSetFnB]
  rw [E.proj_empty]
  simp [OrthogonalProjection.zero]

private theorem scalarPVMSetFnB_iUnion (E : BorelPVM H) (x : H) :
    ∀ ⦃f : ℕ → Set ℝ⦄ (hf : ∀ i, MeasurableSet (f i)),
      Pairwise (Disjoint on f) →
      scalarPVMSetFnB E x (⋃ i, f i) (MeasurableSet.iUnion hf) =
      ∑' i, scalarPVMSetFnB E x (f i) (hf i) := by
  intro g hg hg_disj
  simp only [scalarPVMSetFnB]
  have hhas := E.hasSum_norm_sq_proj g hg hg_disj x
  set F : ℕ → ℝ := fun i =>
    ‖(E.proj (g i) (hg i)).toClm x‖ * ‖(E.proj (g i) (hg i)).toClm x‖
    with hF_def
  calc ENNReal.ofReal
        (‖(E.proj (⋃ i, g i) (MeasurableSet.iUnion hg)).toClm x‖ *
          ‖(E.proj (⋃ i, g i) (MeasurableSet.iUnion hg)).toClm x‖)
      = ENNReal.ofReal (∑' i, F i) := by rw [hhas.tsum_eq]
    _ = ∑' i, ENNReal.ofReal (F i) :=
        ENNReal.ofReal_tsum_of_nonneg (fun n => mul_self_nonneg _)
          hhas.summable

/-- **The diagonal scalar spectral measure at Borel grade** (Stage 0 port of
`ProjectionValuedMeasure.scalarPVMMeasure`, s736).

`μ_x(S) = ‖E(S)x‖²` as a positive finite Borel measure. At this grade the
construction is *more* natural than in the all-sets file: the set function is
literally of the shape `Measure.ofMeasurable` consumes, with no restriction
convention needed — `proj` was never defined off the σ-algebra. Total mass
`‖x‖²`; for a self-adjoint Hamiltonian this is the Born-rule energy
distribution of the state `x`. -/
noncomputable def scalarPVMMeasureB (E : BorelPVM H) (x : H) :
    MeasureTheory.Measure ℝ :=
  Measure.ofMeasurable (scalarPVMSetFnB E x)
    (scalarPVMSetFnB_empty E x) (scalarPVMSetFnB_iUnion E x)

/-- The Borel scalar spectral measure evaluated on a measurable set is
`‖E(S)x‖²`. -/
theorem scalarPVMMeasureB_apply (E : BorelPVM H) (x : H)
    (S : Set ℝ) (hS : MeasurableSet S) :
    scalarPVMMeasureB E x S =
    ENNReal.ofReal (‖(E.proj S hS).toClm x‖ * ‖(E.proj S hS).toClm x‖) := by
  unfold scalarPVMMeasureB
  rw [Measure.ofMeasurable_apply S hS]
  rfl

/-- Born-rule form at Borel grade (port of
`ProjectionValuedMeasure.scalarPVMMeasure_eq_re_inner`, s736):
`μ_x(S) = Re ⟨x, E(S)x⟩`. -/
theorem scalarPVMMeasureB_eq_re_inner (E : BorelPVM H) (x : H)
    (S : Set ℝ) (hS : MeasurableSet S) :
    scalarPVMMeasureB E x S =
    ENNReal.ofReal (RCLike.re (@inner ℂ H _ x ((E.proj S hS).toClm x))) := by
  rw [scalarPVMMeasureB_apply E x S hS]
  congr 1
  calc ‖(E.proj S hS).toClm x‖ * ‖(E.proj S hS).toClm x‖
      = RCLike.re (@inner ℂ H _ ((E.proj S hS).toClm x)
          ((E.proj S hS).toClm x)) := by
        rw [inner_self_eq_norm_mul_norm]
    _ = RCLike.re (@inner ℂ H _ x ((E.proj S hS).toClm
          ((E.proj S hS).toClm x))) := by
        rw [(E.proj S hS).self_adjoint]
    _ = RCLike.re (@inner ℂ H _ x ((E.proj S hS).toClm x)) := by
        rw [(E.proj S hS).apply_apply]

/-- The Borel scalar spectral measure of `∅` is zero. -/
theorem scalarPVMMeasureB_empty (E : BorelPVM H) (x : H) :
    scalarPVMMeasureB E x ∅ = 0 :=
  measure_empty

/-- Total mass of the Borel scalar spectral measure is `‖x‖²`. -/
theorem scalarPVMMeasureB_univ (E : BorelPVM H) (x : H) :
    scalarPVMMeasureB E x univ = ENNReal.ofReal (‖x‖ * ‖x‖) := by
  rw [scalarPVMMeasureB_apply E x univ MeasurableSet.univ, E.proj_univ]
  simp [OrthogonalProjection.id]

/-- The Borel scalar spectral measure is finite (total mass `‖x‖²`). -/
instance scalarPVMMeasureB_isFiniteMeasure (E : BorelPVM H) (x : H) :
    IsFiniteMeasure (scalarPVMMeasureB E x) where
  measure_univ_lt_top := by
    rw [scalarPVMMeasureB_univ]
    exact ENNReal.ofReal_lt_top

/-- Quadratic state-homogeneity at Borel grade (port of
`ProjectionValuedMeasure.scalarPVMMeasure_smul`, s736):
`μ_{c•x}(S) = ‖c‖² · μ_x(S)`. -/
theorem scalarPVMMeasureB_smul (E : BorelPVM H) (c : ℂ) (x : H)
    (S : Set ℝ) (hS : MeasurableSet S) :
    scalarPVMMeasureB E (c • x) S =
    ENNReal.ofReal (‖c‖ * ‖c‖) * scalarPVMMeasureB E x S := by
  rw [scalarPVMMeasureB_apply E (c • x) S hS, scalarPVMMeasureB_apply E x S hS,
    ← ENNReal.ofReal_mul (mul_nonneg (norm_nonneg c) (norm_nonneg c))]
  congr 1
  simp only [map_smul, norm_smul]
  ring

/-- Parallelogram law at Borel grade (port of
`ProjectionValuedMeasure.scalarPVMMeasure_parallelogram`, s736):
`μ_{x+y}(S) + μ_{x−y}(S) = 2(μ_x(S) + μ_y(S))`. -/
theorem scalarPVMMeasureB_parallelogram (E : BorelPVM H) (x y : H)
    (S : Set ℝ) (hS : MeasurableSet S) :
    scalarPVMMeasureB E (x + y) S + scalarPVMMeasureB E (x - y) S =
    2 * (scalarPVMMeasureB E x S + scalarPVMMeasureB E y S) := by
  rw [scalarPVMMeasureB_apply E (x + y) S hS,
    scalarPVMMeasureB_apply E (x - y) S hS,
    scalarPVMMeasureB_apply E x S hS, scalarPVMMeasureB_apply E y S hS]
  simp only [map_add, map_sub]
  rw [← ENNReal.ofReal_add (mul_self_nonneg _) (mul_self_nonneg _),
    parallelogram_law_with_norm_mul ℂ,
    ENNReal.ofReal_mul (by norm_num : (0:ℝ) ≤ 2),
    ENNReal.ofReal_ofNat,
    ENNReal.ofReal_add (mul_self_nonneg _) (mul_self_nonneg _)]

/-! ## Polarization: from the diagonal to the off-diagonal form -/

/-- Self-adjoint + idempotent collapse at Borel grade (port of
`ProjectionValuedMeasure.inner_proj_collapse`, s736):
`⟨x, E(S)y⟩ = ⟨E(S)x, E(S)y⟩`. -/
theorem inner_proj_collapse (E : BorelPVM H) (x y : H) {S : Set ℝ}
    (hS : MeasurableSet S) :
    @inner ℂ H _ x ((E.proj S hS).toClm y) =
    @inner ℂ H _ ((E.proj S hS).toClm x) ((E.proj S hS).toClm y) := by
  rw [(E.proj S hS).self_adjoint x ((E.proj S hS).toClm y),
    (E.proj S hS).apply_apply y]

/-- Polarisation of the off-diagonal form at Borel grade, norm form (port of
`ProjectionValuedMeasure.inner_proj_eq_polarization`, s736). -/
theorem inner_proj_eq_polarization (E : BorelPVM H) (x y : H) {S : Set ℝ}
    (hS : MeasurableSet S) :
    @inner ℂ H _ x ((E.proj S hS).toClm y) =
    ((‖(E.proj S hS).toClm (x + y)‖ : ℂ) ^ 2 -
        (‖(E.proj S hS).toClm (x - y)‖ : ℂ) ^ 2 +
      ((‖(E.proj S hS).toClm (x - Complex.I • y)‖ : ℂ) ^ 2 -
        (‖(E.proj S hS).toClm (x + Complex.I • y)‖ : ℂ) ^ 2) *
        Complex.I) / 4 := by
  rw [E.inner_proj_collapse x y hS,
    inner_eq_sum_norm_sq_div_four ((E.proj S hS).toClm x)
      ((E.proj S hS).toClm y)]
  simp only [map_add, map_sub, map_smul]
  rfl

/-- Polarisation through the diagonal Borel scalar measures (port of
`ProjectionValuedMeasure.scalarPVMMeasure_polarization`, s736): the
off-diagonal expectation `⟨x, E(S)y⟩` is recovered from the four diagonal
measures of the shifted states. -/
theorem scalarPVMMeasureB_polarization (E : BorelPVM H) (x y : H)
    {S : Set ℝ} (hS : MeasurableSet S) :
    @inner ℂ H _ x ((E.proj S hS).toClm y) =
    (((scalarPVMMeasureB E (x + y) S).toReal : ℂ) -
        ((scalarPVMMeasureB E (x - y) S).toReal : ℂ) +
      (((scalarPVMMeasureB E (x - Complex.I • y) S).toReal : ℂ) -
        ((scalarPVMMeasureB E (x + Complex.I • y) S).toReal : ℂ)) *
        Complex.I) / 4 := by
  have hμ : ∀ v : H, (scalarPVMMeasureB E v S).toReal =
      ‖(E.proj S hS).toClm v‖ ^ 2 := by
    intro v
    rw [scalarPVMMeasureB_apply E v S hS,
      ENNReal.toReal_ofReal (mul_self_nonneg _)]
    ring
  rw [E.inner_proj_eq_polarization x y hS, hμ (x + y), hμ (x - y),
    hμ (x - Complex.I • y), hμ (x + Complex.I • y)]
  push_cast
  ring

/-- Hermitian symmetry at Borel grade (port of
`ProjectionValuedMeasure.inner_proj_conj_symm`, s736):
`⟨y, E(S)x⟩ = conj ⟨x, E(S)y⟩`. -/
theorem inner_proj_conj_symm (E : BorelPVM H) (x y : H) {S : Set ℝ}
    (hS : MeasurableSet S) :
    @inner ℂ H _ y ((E.proj S hS).toClm x) =
    (starRingEnd ℂ) (@inner ℂ H _ x ((E.proj S hS).toClm y)) := by
  rw [inner_conj_symm ((E.proj S hS).toClm y) x,
    (E.proj S hS).self_adjoint y x]

/-- Finite additivity of the off-diagonal form at Borel grade (port of
`ProjectionValuedMeasure.inner_proj_pair_add`, s736). -/
theorem inner_proj_pair_add (E : BorelPVM H) {S T : Set ℝ}
    (hS : MeasurableSet S) (hT : MeasurableSet T) (hST : Disjoint S T)
    (x y : H) :
    @inner ℂ H _ x ((E.proj (S ∪ T) (hS.union hT)).toClm y) =
    @inner ℂ H _ x ((E.proj S hS).toClm y) +
      @inner ℂ H _ x ((E.proj T hT).toClm y) := by
  rw [E.proj_pair_add hS hT hST y, inner_add_right]

/-- Countable additivity of the off-diagonal form at Borel grade (port of
`ProjectionValuedMeasure.hasSum_inner_proj`, s736): `S ↦ ⟨x, E(S)y⟩` is a
Hermitian complex measure on the Borel σ-algebra, by polarising the four
diagonal `HasSum`s. -/
theorem hasSum_inner_proj (E : BorelPVM H) (f : ℕ → Set ℝ)
    (hf : ∀ i, MeasurableSet (f i)) (hf_disj : Pairwise (Disjoint on f))
    (x y : H) :
    HasSum (fun i => @inner ℂ H _ x ((E.proj (f i) (hf i)).toClm y))
      (@inner ℂ H _ x
        ((E.proj (⋃ i, f i) (MeasurableSet.iUnion hf)).toClm y)) := by
  have hA := Complex.hasSum_ofReal.mpr
    (E.hasSum_norm_sq_proj f hf hf_disj (x + y))
  have hB := Complex.hasSum_ofReal.mpr
    (E.hasSum_norm_sq_proj f hf hf_disj (x - y))
  have hC := Complex.hasSum_ofReal.mpr
    (E.hasSum_norm_sq_proj f hf hf_disj (x - Complex.I • y))
  have hD := Complex.hasSum_ofReal.mpr
    (E.hasSum_norm_sq_proj f hf hf_disj (x + Complex.I • y))
  have hcomb :=
    (((hA.sub hB).add ((hC.sub hD).mul_right Complex.I)).div_const 4)
  convert hcomb using 2 with i
  · rw [E.inner_proj_eq_polarization x y (hf i)]; push_cast; ring
  · rw [E.inner_proj_eq_polarization x y (MeasurableSet.iUnion hf)]
    push_cast; ring

/-! ## The off-diagonal complex spectral measure `μ_{x,y}` -/

/-- The off-diagonal complex set function at Borel grade. The `dite` on
measurability is now FORCED by the structure (there is no `proj` off the
σ-algebra to evaluate), where the all-sets file needed it only as a
convention — the Borel grade makes the `VectorMeasure` restriction axiom
definitionally natural. -/
private noncomputable def offDiagSetFnB (E : BorelPVM H) (x y : H) :
    Set ℝ → ℂ :=
  fun S =>
    letI := Classical.propDecidable (MeasurableSet S)
    if hS : MeasurableSet S then @inner ℂ H _ x ((E.proj S hS).toClm y)
    else 0

private theorem offDiagSetFnB_empty (E : BorelPVM H) (x y : H) :
    offDiagSetFnB E x y ∅ = 0 := by
  unfold offDiagSetFnB
  rw [dif_pos MeasurableSet.empty, E.proj_empty]
  simp [OrthogonalProjection.zero, inner_zero_right]

private theorem offDiagSetFnB_not_measurable (E : BorelPVM H) (x y : H)
    {S : Set ℝ} (hS : ¬ MeasurableSet S) : offDiagSetFnB E x y S = 0 := by
  unfold offDiagSetFnB
  rw [dif_neg hS]

private theorem offDiagSetFnB_apply (E : BorelPVM H) (x y : H)
    {S : Set ℝ} (hS : MeasurableSet S) :
    offDiagSetFnB E x y S = @inner ℂ H _ x ((E.proj S hS).toClm y) := by
  unfold offDiagSetFnB
  rw [dif_pos hS]

private theorem offDiagSetFnB_iUnion (E : BorelPVM H) (x y : H)
    {f : ℕ → Set ℝ} (hf : ∀ i, MeasurableSet (f i))
    (hf_disj : Pairwise (Disjoint on f)) :
    HasSum (fun i => offDiagSetFnB E x y (f i))
      (offDiagSetFnB E x y (⋃ i, f i)) := by
  rw [offDiagSetFnB_apply E x y (MeasurableSet.iUnion hf)]
  have hfun : (fun i => offDiagSetFnB E x y (f i))
            = (fun i => @inner ℂ H _ x ((E.proj (f i) (hf i)).toClm y)) := by
    funext i
    exact offDiagSetFnB_apply E x y (hf i)
  rw [hfun]
  exact E.hasSum_inner_proj f hf hf_disj x y

/-- **The off-diagonal complex spectral measure at Borel grade** (Stage 0
port of `ProjectionValuedMeasure.offDiagComplexMeasure`, s736): the form
`S ↦ ⟨x, E(S)y⟩` as a literal `MeasureTheory.ComplexMeasure ℝ`. The
`not_measurable'` axiom is discharged by the structure itself — at Borel
grade there is nothing to restrict. -/
noncomputable def offDiagComplexMeasureB (E : BorelPVM H) (x y : H) :
    MeasureTheory.ComplexMeasure ℝ where
  measureOf' := offDiagSetFnB E x y
  empty' := offDiagSetFnB_empty E x y
  not_measurable' _ hS := offDiagSetFnB_not_measurable E x y hS
  m_iUnion' _ hf hf_disj := offDiagSetFnB_iUnion E x y hf hf_disj

/-- `μ_{x,y}` at Borel grade evaluated on a measurable band is the
off-diagonal expectation. -/
theorem offDiagComplexMeasureB_apply (E : BorelPVM H) (x y : H)
    {S : Set ℝ} (hS : MeasurableSet S) :
    offDiagComplexMeasureB E x y S =
    @inner ℂ H _ x ((E.proj S hS).toClm y) :=
  offDiagSetFnB_apply E x y hS

/-! ## Measure-level and integral-level D5 lemmas -/

/-- Measure-level state-homogeneity at Borel grade (port of
`ProjectionValuedMeasure.scalarPVMMeasure_smul_measure`, s736). -/
theorem scalarPVMMeasureB_smul_measure (E : BorelPVM H) (c : ℂ) (x : H) :
    scalarPVMMeasureB E (c • x) =
    (ENNReal.ofReal (‖c‖ * ‖c‖)) • scalarPVMMeasureB E x := by
  ext S hS
  rw [Measure.smul_apply, smul_eq_mul, scalarPVMMeasureB_smul E c x S hS]

/-- Integral-level state-homogeneity at Borel grade (port of
`ProjectionValuedMeasure.integral_scalarPVMMeasure_smul`, s736). -/
theorem integral_scalarPVMMeasureB_smul (E : BorelPVM H) (c : ℂ) (x : H)
    (f : ℝ → ℂ) :
    ∫ t, f t ∂(scalarPVMMeasureB E (c • x)) =
      (‖c‖ * ‖c‖ : ℝ) • ∫ t, f t ∂(scalarPVMMeasureB E x) := by
  rw [scalarPVMMeasureB_smul_measure E c x, integral_smul_measure]
  congr 1
  exact ENNReal.toReal_ofReal (by positivity)

/-- Bounded measurable symbols are integrable against every Borel scalar
spectral measure (port of
`ProjectionValuedMeasure.scalarPVMMeasure_integrable_of_bounded`, s736). -/
theorem scalarPVMMeasureB_integrable_of_bounded (E : BorelPVM H) (v : H)
    {f : ℝ → ℂ} {C : ℝ}
    (hf_meas : AEStronglyMeasurable f (scalarPVMMeasureB E v))
    (hf_bdd : ∀ t, ‖f t‖ ≤ C) :
    Integrable f (scalarPVMMeasureB E v) :=
  (integrable_const C).mono' hf_meas (Filter.Eventually.of_forall hf_bdd)

/-- Measure-level parallelogram law at Borel grade (port of
`ProjectionValuedMeasure.scalarPVMMeasure_parallelogram_measure`, s736). -/
theorem scalarPVMMeasureB_parallelogram_measure (E : BorelPVM H) (x y : H) :
    scalarPVMMeasureB E (x + y) + scalarPVMMeasureB E (x - y) =
    (2 : ENNReal) • (scalarPVMMeasureB E x + scalarPVMMeasureB E y) := by
  ext S hS
  simp only [Measure.add_apply, Measure.smul_apply, smul_eq_mul]
  exact scalarPVMMeasureB_parallelogram E x y S hS

/-- Integral-level parallelogram law at Borel grade (port of
`ProjectionValuedMeasure.integral_scalarPVMMeasure_parallelogram`, s736). -/
theorem integral_scalarPVMMeasureB_parallelogram (E : BorelPVM H)
    (x y : H) (f : ℝ → ℂ)
    (h₁ : Integrable f (scalarPVMMeasureB E (x + y)))
    (h₂ : Integrable f (scalarPVMMeasureB E (x - y)))
    (h₃ : Integrable f (scalarPVMMeasureB E x))
    (h₄ : Integrable f (scalarPVMMeasureB E y)) :
    (∫ t, f t ∂(scalarPVMMeasureB E (x + y))) +
      (∫ t, f t ∂(scalarPVMMeasureB E (x - y))) =
    2 * ((∫ t, f t ∂(scalarPVMMeasureB E x)) +
      (∫ t, f t ∂(scalarPVMMeasureB E y))) := by
  rw [← integral_add_measure h₁ h₂,
    scalarPVMMeasureB_parallelogram_measure E x y,
    integral_smul_measure, ← integral_add_measure h₃ h₄,
    ENNReal.toReal_ofNat]
  rw [two_smul (R := ℝ), two_mul]

/-- Integral parallelogram law for bounded measurable symbols at Borel grade
(port of
`ProjectionValuedMeasure.integral_scalarPVMMeasure_parallelogram_of_bounded`,
s736). -/
theorem integral_scalarPVMMeasureB_parallelogram_of_bounded (E : BorelPVM H)
    (x y : H) {f : ℝ → ℂ} {C : ℝ} (hf_meas : Measurable f)
    (hf_bdd : ∀ t, ‖f t‖ ≤ C) :
    (∫ t, f t ∂(scalarPVMMeasureB E (x + y))) +
      (∫ t, f t ∂(scalarPVMMeasureB E (x - y))) =
    2 * ((∫ t, f t ∂(scalarPVMMeasureB E x)) +
      (∫ t, f t ∂(scalarPVMMeasureB E y))) :=
  integral_scalarPVMMeasureB_parallelogram E x y f
    (scalarPVMMeasureB_integrable_of_bounded E _
      hf_meas.aestronglyMeasurable hf_bdd)
    (scalarPVMMeasureB_integrable_of_bounded E _
      hf_meas.aestronglyMeasurable hf_bdd)
    (scalarPVMMeasureB_integrable_of_bounded E _
      hf_meas.aestronglyMeasurable hf_bdd)
    (scalarPVMMeasureB_integrable_of_bounded E _
      hf_meas.aestronglyMeasurable hf_bdd)

/-! ## The off-diagonal spectral integral `∫ f dμ_{x,y}` at Borel grade -/

/-- **The off-diagonal spectral integral at Borel grade** (Stage 0 port of
`ProjectionValuedMeasure.offDiagIntegral`, s736): the complex polarisation of
the four diagonal Bochner integrals against the shifted-state measures. -/
noncomputable def offDiagIntegralB (E : BorelPVM H) (f : ℝ → ℂ) (x y : H) :
    ℂ :=
  ((∫ t, f t ∂(scalarPVMMeasureB E (x + y))) -
      (∫ t, f t ∂(scalarPVMMeasureB E (x - y)))
    + ((∫ t, f t ∂(scalarPVMMeasureB E (x - Complex.I • y)))
        - (∫ t, f t ∂(scalarPVMMeasureB E (x + Complex.I • y))))
      * Complex.I) / 4

/-- Keystone at Borel grade (port of
`ProjectionValuedMeasure.offDiagIntegral_indicator`, s736): on the indicator
of a measurable band, the off-diagonal integral returns `⟨x, E(S)y⟩`. -/
theorem offDiagIntegralB_indicator (E : BorelPVM H) (x y : H)
    {S : Set ℝ} (hS : MeasurableSet S) :
    offDiagIntegralB E (fun t => S.indicator (fun _ => (1 : ℂ)) t) x y =
    @inner ℂ H _ x ((E.proj S hS).toClm y) := by
  have hint : ∀ v : H,
      (∫ t, S.indicator (fun _ => (1 : ℂ)) t ∂(scalarPVMMeasureB E v))
        = ((scalarPVMMeasureB E v S).toReal : ℂ) := by
    intro v
    rw [integral_indicator_const (1 : ℂ) hS, MeasureTheory.measureReal_def]
    change (((scalarPVMMeasureB E v) S).toReal • (1 : ℂ)) =
      (((scalarPVMMeasureB E v) S).toReal : ℂ)
    simp [RCLike.real_smul_eq_coe_mul]
  simp only [offDiagIntegralB, hint]
  exact (scalarPVMMeasureB_polarization E x y hS).symm

/-- The off-diagonal integral on an indicator equals the Borel complex
measure on that band (port of
`ProjectionValuedMeasure.offDiagIntegral_indicator_eq_measure`, s736). -/
theorem offDiagIntegralB_indicator_eq_measure (E : BorelPVM H) (x y : H)
    {S : Set ℝ} (hS : MeasurableSet S) :
    offDiagIntegralB E (fun t => S.indicator (fun _ => (1 : ℂ)) t) x y =
    offDiagComplexMeasureB E x y S := by
  rw [offDiagIntegralB_indicator E x y hS,
    offDiagComplexMeasureB_apply E x y hS]

/-- ℂ-homogeneity of the Borel off-diagonal integral in the symbol (port of
`ProjectionValuedMeasure.offDiagIntegral_smul`, s736). -/
theorem offDiagIntegralB_smul (E : BorelPVM H) (c : ℂ) (f : ℝ → ℂ)
    (x y : H) :
    offDiagIntegralB E (fun t => c • f t) x y =
    c • offDiagIntegralB E f x y := by
  simp only [offDiagIntegralB]
  rw [integral_smul c f, integral_smul c f, integral_smul c f,
    integral_smul c f]
  simp only [smul_eq_mul]
  ring

/-- The Borel off-diagonal integral of the zero symbol is `0`. -/
theorem offDiagIntegralB_zero (E : BorelPVM H) (x y : H) :
    offDiagIntegralB E (fun _ => (0 : ℂ)) x y = 0 := by
  unfold offDiagIntegralB
  simp [integral_zero]

/-- Additivity in the symbol under four-fold integrability (port of
`ProjectionValuedMeasure.offDiagIntegral_add`, s736). -/
theorem offDiagIntegralB_add (E : BorelPVM H) (f g : ℝ → ℂ) (x y : H)
    (hf₁ : Integrable f (scalarPVMMeasureB E (x + y)))
    (hg₁ : Integrable g (scalarPVMMeasureB E (x + y)))
    (hf₂ : Integrable f (scalarPVMMeasureB E (x - y)))
    (hg₂ : Integrable g (scalarPVMMeasureB E (x - y)))
    (hf₃ : Integrable f (scalarPVMMeasureB E (x - Complex.I • y)))
    (hg₃ : Integrable g (scalarPVMMeasureB E (x - Complex.I • y)))
    (hf₄ : Integrable f (scalarPVMMeasureB E (x + Complex.I • y)))
    (hg₄ : Integrable g (scalarPVMMeasureB E (x + Complex.I • y))) :
    offDiagIntegralB E (fun t => f t + g t) x y =
    offDiagIntegralB E f x y + offDiagIntegralB E g x y := by
  simp only [offDiagIntegralB]
  rw [integral_add hf₁ hg₁, integral_add hf₂ hg₂, integral_add hf₃ hg₃,
    integral_add hf₄ hg₄]
  ring

/-- Subtractivity in the symbol under four-fold integrability (port of
`ProjectionValuedMeasure.offDiagIntegral_sub`, s736). -/
theorem offDiagIntegralB_sub (E : BorelPVM H) (f g : ℝ → ℂ) (x y : H)
    (hf₁ : Integrable f (scalarPVMMeasureB E (x + y)))
    (hg₁ : Integrable g (scalarPVMMeasureB E (x + y)))
    (hf₂ : Integrable f (scalarPVMMeasureB E (x - y)))
    (hg₂ : Integrable g (scalarPVMMeasureB E (x - y)))
    (hf₃ : Integrable f (scalarPVMMeasureB E (x - Complex.I • y)))
    (hg₃ : Integrable g (scalarPVMMeasureB E (x - Complex.I • y)))
    (hf₄ : Integrable f (scalarPVMMeasureB E (x + Complex.I • y)))
    (hg₄ : Integrable g (scalarPVMMeasureB E (x + Complex.I • y))) :
    offDiagIntegralB E (fun t => f t - g t) x y =
    offDiagIntegralB E f x y - offDiagIntegralB E g x y := by
  simp only [offDiagIntegralB]
  rw [integral_sub hf₁ hg₁, integral_sub hf₂ hg₂, integral_sub hf₃ hg₃,
    integral_sub hf₄ hg₄]
  ring

/-- Bounded-symbol additivity at Borel grade (port of
`ProjectionValuedMeasure.offDiagIntegral_add_of_bounded`, s736). -/
theorem offDiagIntegralB_add_of_bounded (E : BorelPVM H) (f g : ℝ → ℂ)
    (x y : H) {Cf Cg : ℝ} (hf_meas : Measurable f) (hg_meas : Measurable g)
    (hf_bdd : ∀ t, ‖f t‖ ≤ Cf) (hg_bdd : ∀ t, ‖g t‖ ≤ Cg) :
    offDiagIntegralB E (fun t => f t + g t) x y =
    offDiagIntegralB E f x y + offDiagIntegralB E g x y :=
  offDiagIntegralB_add E f g x y
    (scalarPVMMeasureB_integrable_of_bounded E _
      hf_meas.aestronglyMeasurable hf_bdd)
    (scalarPVMMeasureB_integrable_of_bounded E _
      hg_meas.aestronglyMeasurable hg_bdd)
    (scalarPVMMeasureB_integrable_of_bounded E _
      hf_meas.aestronglyMeasurable hf_bdd)
    (scalarPVMMeasureB_integrable_of_bounded E _
      hg_meas.aestronglyMeasurable hg_bdd)
    (scalarPVMMeasureB_integrable_of_bounded E _
      hf_meas.aestronglyMeasurable hf_bdd)
    (scalarPVMMeasureB_integrable_of_bounded E _
      hg_meas.aestronglyMeasurable hg_bdd)
    (scalarPVMMeasureB_integrable_of_bounded E _
      hf_meas.aestronglyMeasurable hf_bdd)
    (scalarPVMMeasureB_integrable_of_bounded E _
      hg_meas.aestronglyMeasurable hg_bdd)

/-- Bounded-symbol subtractivity at Borel grade (port of
`ProjectionValuedMeasure.offDiagIntegral_sub_of_bounded`, s736). -/
theorem offDiagIntegralB_sub_of_bounded (E : BorelPVM H) (f g : ℝ → ℂ)
    (x y : H) {Cf Cg : ℝ} (hf_meas : Measurable f) (hg_meas : Measurable g)
    (hf_bdd : ∀ t, ‖f t‖ ≤ Cf) (hg_bdd : ∀ t, ‖g t‖ ≤ Cg) :
    offDiagIntegralB E (fun t => f t - g t) x y =
    offDiagIntegralB E f x y - offDiagIntegralB E g x y :=
  offDiagIntegralB_sub E f g x y
    (scalarPVMMeasureB_integrable_of_bounded E _
      hf_meas.aestronglyMeasurable hf_bdd)
    (scalarPVMMeasureB_integrable_of_bounded E _
      hg_meas.aestronglyMeasurable hg_bdd)
    (scalarPVMMeasureB_integrable_of_bounded E _
      hf_meas.aestronglyMeasurable hf_bdd)
    (scalarPVMMeasureB_integrable_of_bounded E _
      hg_meas.aestronglyMeasurable hg_bdd)
    (scalarPVMMeasureB_integrable_of_bounded E _
      hf_meas.aestronglyMeasurable hf_bdd)
    (scalarPVMMeasureB_integrable_of_bounded E _
      hg_meas.aestronglyMeasurable hg_bdd)
    (scalarPVMMeasureB_integrable_of_bounded E _
      hf_meas.aestronglyMeasurable hf_bdd)
    (scalarPVMMeasureB_integrable_of_bounded E _
      hg_meas.aestronglyMeasurable hg_bdd)

/-! ### Grounded (indicator-level) sesquilinearity of the off-diagonal
integral -/

/-- Additivity in the right state of the grounded Borel off-diagonal integral
(port of `ProjectionValuedMeasure.offDiagIntegral_indicator_add_right`,
s736). -/
theorem offDiagIntegralB_indicator_add_right (E : BorelPVM H)
    (x y₁ y₂ : H) {S : Set ℝ} (hS : MeasurableSet S) :
    offDiagIntegralB E (fun t => S.indicator (fun _ => (1 : ℂ)) t) x
      (y₁ + y₂) =
    offDiagIntegralB E (fun t => S.indicator (fun _ => (1 : ℂ)) t) x y₁ +
    offDiagIntegralB E (fun t => S.indicator (fun _ => (1 : ℂ)) t) x y₂ := by
  rw [offDiagIntegralB_indicator E x (y₁ + y₂) hS,
    offDiagIntegralB_indicator E x y₁ hS,
    offDiagIntegralB_indicator E x y₂ hS, map_add, inner_add_right]

/-- ℂ-homogeneity in the right state of the grounded Borel off-diagonal
integral (port of
`ProjectionValuedMeasure.offDiagIntegral_indicator_smul_right`, s736). -/
theorem offDiagIntegralB_indicator_smul_right (E : BorelPVM H)
    (c : ℂ) (x y : H) {S : Set ℝ} (hS : MeasurableSet S) :
    offDiagIntegralB E (fun t => S.indicator (fun _ => (1 : ℂ)) t) x
      (c • y) =
    c • offDiagIntegralB E (fun t => S.indicator (fun _ => (1 : ℂ)) t) x
      y := by
  rw [offDiagIntegralB_indicator E x (c • y) hS,
    offDiagIntegralB_indicator E x y hS, map_smul, inner_smul_right,
    smul_eq_mul]

/-- Hermitian symmetry of the grounded Borel off-diagonal integral (port of
`ProjectionValuedMeasure.offDiagIntegral_indicator_conj_symm`, s736). -/
theorem offDiagIntegralB_indicator_conj_symm (E : BorelPVM H) (x y : H)
    {S : Set ℝ} (hS : MeasurableSet S) :
    offDiagIntegralB E (fun t => S.indicator (fun _ => (1 : ℂ)) t) y x =
    (starRingEnd ℂ)
      (offDiagIntegralB E (fun t => S.indicator (fun _ => (1 : ℂ)) t)
        x y) := by
  rw [offDiagIntegralB_indicator E y x hS,
    offDiagIntegralB_indicator E x y hS]
  exact E.inner_proj_conj_symm x y hS

/-- Additivity in the left state of the grounded Borel off-diagonal integral
(port of `ProjectionValuedMeasure.offDiagIntegral_indicator_add_left`,
s736). -/
theorem offDiagIntegralB_indicator_add_left (E : BorelPVM H)
    (x₁ x₂ y : H) {S : Set ℝ} (hS : MeasurableSet S) :
    offDiagIntegralB E (fun t => S.indicator (fun _ => (1 : ℂ)) t)
      (x₁ + x₂) y =
    offDiagIntegralB E (fun t => S.indicator (fun _ => (1 : ℂ)) t) x₁ y +
    offDiagIntegralB E (fun t => S.indicator (fun _ => (1 : ℂ)) t) x₂ y := by
  rw [offDiagIntegralB_indicator E (x₁ + x₂) y hS,
    offDiagIntegralB_indicator E x₁ y hS,
    offDiagIntegralB_indicator E x₂ y hS, inner_add_left]

/-- Conjugate-homogeneity in the left state of the grounded Borel
off-diagonal integral (port of
`ProjectionValuedMeasure.offDiagIntegral_indicator_smul_left`, s736). -/
theorem offDiagIntegralB_indicator_smul_left (E : BorelPVM H)
    (c : ℂ) (x y : H) {S : Set ℝ} (hS : MeasurableSet S) :
    offDiagIntegralB E (fun t => S.indicator (fun _ => (1 : ℂ)) t)
      (c • x) y =
    (starRingEnd ℂ) c •
      offDiagIntegralB E (fun t => S.indicator (fun _ => (1 : ℂ)) t)
        x y := by
  rw [offDiagIntegralB_indicator E (c • x) y hS,
    offDiagIntegralB_indicator E x y hS, inner_smul_left, smul_eq_mul]

/-! ## The dyadic step approximation at Borel grade -/

/-- **Dyadic step approximation at Borel grade** (s736, Stage 0). The dyadic
`Ico` cells carry `measurableSet_Ico` for free, so the sampling sum needs no
measurability hypotheses. This is the object whose strong limit the Stage-1
tie theorem (`boundedBorelPVM_tie`) equates with `T x`, in the same statement
shape as `spectralPVM_exists_axiom`. -/
def stepApprox (E : BorelPVM H) (f : ℝ → ℂ) (n : ℕ) : H →L[ℂ] H :=
  let N := 2^n
  Finset.sum (Finset.range (2 * n * N)) (fun k =>
    let ik := (-(n : ℤ) * N + k : ℤ)
    let val := (ik : ℝ) / N
    (f val) • (E.proj (Ico val (val + 1/N)) measurableSet_Ico).toClm)

/-- Step approximation of the zero symbol is the zero CLM. -/
@[simp]
theorem stepApprox_zero (E : BorelPVM H) (n : ℕ) :
    stepApprox E (fun _ => (0 : ℂ)) n = 0 := by
  simp [stepApprox]

/-- `stepApprox` only samples `f` at the dyadic gridpoints (port of
`ProjectionValuedMeasure.stepApprox_congr`, s736). -/
theorem stepApprox_congr (E : BorelPVM H)
    (f g : ℝ → ℂ) (n : ℕ)
    (h : ∀ k ∈ Finset.range (2 * n * 2 ^ n),
      f ((↑(-(n : ℤ) * (2 : ℤ) ^ n + ↑k) : ℝ) / (2 : ℝ) ^ n) =
      g ((↑(-(n : ℤ) * (2 : ℤ) ^ n + ↑k) : ℝ) / (2 : ℝ) ^ n)) :
    stepApprox E f n = stepApprox E g n := by
  simp only [stepApprox]
  apply Finset.sum_congr rfl
  intro k hk
  have hfg := h k hk
  congr 1
  convert hfg using 2 <;> push_cast <;> ring

/-- Additivity of the Borel step approximation in the symbol. -/
theorem stepApprox_add (E : BorelPVM H)
    (f g : ℝ → ℂ) (n : ℕ) :
    stepApprox E (f + g) n = stepApprox E f n + stepApprox E g n := by
  simp only [stepApprox, Pi.add_apply, add_smul, ← Finset.sum_add_distrib]

/-- ℂ-homogeneity of the Borel step approximation in the symbol. -/
theorem stepApprox_smul (E : BorelPVM H)
    (c : ℂ) (f : ℝ → ℂ) (n : ℕ) :
    stepApprox E (c • f) n = c • stepApprox E f n := by
  simp only [stepApprox, Pi.smul_apply, smul_eq_mul, mul_smul,
    Finset.smul_sum]

/-- Negation of the Borel step approximation in the symbol. -/
theorem stepApprox_neg (E : BorelPVM H)
    (f : ℝ → ℂ) (n : ℕ) :
    stepApprox E (-f) n = -stepApprox E f n := by
  simp only [stepApprox, Pi.neg_apply, neg_smul, Finset.sum_neg_distrib]

/-- Subtraction of the Borel step approximation in the symbol. -/
theorem stepApprox_sub' (E : BorelPVM H)
    (f g : ℝ → ℂ) (n : ℕ) :
    stepApprox E (f - g) n = stepApprox E f n - stepApprox E g n := by
  simp only [sub_eq_add_neg, stepApprox_add, stepApprox_neg]

/-! ## The measurable pushforward (Stage 2 foundation, s747)

Stage 2 lifts the bounded spectral measure to the unbounded case through the
bounded transform `B = T(I+T²)^{-1/2}`, and the lift is a pushforward. The
legacy all-sets version (`pushforwardPVM`, SpectralTheorem.lean) carries a
live direction defect that the program bank (§1(d)) names as the root of the
s095/s148 "mass concentrates in (−1,1)" false-statement history. This section
is the Borel-grade replacement, built so the defect cannot recur silently.

**The design choice: the direction is a PARAMETER, not a buried constant.**
`pushforward E f hf` takes the map explicitly and is `E.proj (f ⁻¹' S)`. The
caller must name which map it is pushing along, and the two theorems below
make the consequence of naming the wrong one a mechanically checkable fact
rather than a fact about a comment.

**Why the legacy site got it wrong** — worth recording precisely, because the
obvious diagnosis is wrong. The file's two transform maps are *not* misnamed:
`invBoundedTransformFun` (`λ ↦ λ/√(1+λ²)`, ℝ → (−1,1)) and
`fwdBoundedTransformFun` (`t ↦ t/√(1−t²)`, (−1,1) → ℝ) are each consistent
with the B-centric convention their own docstrings declare, where "forward"
runs from the bounded picture onward to `T`. Nor is the docstring wrong: it
states `E_T(S) = E_B(ψ(S))` — the **image** — which is correct. The defect is
that the code writes the **preimage** `ψ ⁻¹' S` instead. Since `ψ`'s range is
`(−1,1)`, that preimage is empty for every `S` clear of the unit interval, so
`E_T(S) = 0` there and all the mass collapses inward. One symbol, and the
whole unbounded lift rests on it.

`pushforward_collapses_outside_bound` states that failure in general, and
`pushforward_boundedTransformSymbol_collapses` exhibits it at the actual
symbol — a kernel-checked witness that the legacy direction is wrong,
replacing three sessions of prose diagnosis. -/

/-- **Pushforward of a Borel PVM along a measurable map.**

`(E.pushforward f hf).proj S = E.proj (f ⁻¹' S)`. -/
def pushforward (E : BorelPVM H) (f : ℝ → ℝ) (hf : Measurable f) : BorelPVM H where
  proj S hS := E.proj (f ⁻¹' S) (hf hS)
  proj_empty := by
    have : f ⁻¹' (∅ : Set ℝ) = (∅ : Set ℝ) := Set.preimage_empty
    rw [proj_congr E this (hf MeasurableSet.empty) MeasurableSet.empty]
    exact E.proj_empty
  proj_univ := by
    have : f ⁻¹' (univ : Set ℝ) = (univ : Set ℝ) := Set.preimage_univ
    rw [proj_congr E this (hf MeasurableSet.univ) MeasurableSet.univ]
    exact E.proj_univ
  proj_inter := by
    intro S U hS hU
    have hpre : f ⁻¹' (S ∩ U) = (f ⁻¹' S) ∩ (f ⁻¹' U) := Set.preimage_inter
    rw [proj_congr E hpre (hf (hS.inter hU)) ((hf hS).inter (hf hU))]
    exact E.proj_inter _ _ (hf hS) (hf hU)
  proj_iUnion_disjoint := by
    intro g hg hd x
    have hpre : f ⁻¹' (⋃ i, g i) = ⋃ i, f ⁻¹' (g i) := Set.preimage_iUnion
    have hdis : Pairwise (Function.onFun Disjoint (fun i => f ⁻¹' (g i))) := by
      intro i j hij
      simp only [Function.onFun]
      rw [Set.disjoint_iff_inter_eq_empty, ← Set.preimage_inter]
      have h := hd hij
      simp only [Function.onFun] at h
      rw [h.inter_eq, Set.preimage_empty]
    have hmain := E.proj_iUnion_disjoint (fun i => f ⁻¹' (g i)) (fun i => hf (hg i)) hdis x
    rw [proj_congr E hpre (hf (MeasurableSet.iUnion hg))
      (MeasurableSet.iUnion (fun i => hf (hg i)))]
    exact hmain

@[simp]
theorem pushforward_proj (E : BorelPVM H) (f : ℝ → ℝ) (hf : Measurable f)
    (S : Set ℝ) (hS : MeasurableSet S) :
    (E.pushforward f hf).proj S hS = E.proj (f ⁻¹' S) (hf hS) := rfl

/-- **Nothing outside the range survives the pushforward.** -/
theorem pushforward_proj_eq_zero_of_disjoint_range (E : BorelPVM H) (f : ℝ → ℝ)
    (hf : Measurable f) {S : Set ℝ} (hS : MeasurableSet S)
    (h : Disjoint (Set.range f) S) :
    (E.pushforward f hf).proj S hS = OrthogonalProjection.zero := by
  have hemp : f ⁻¹' S = (∅ : Set ℝ) := by
    rw [Set.eq_empty_iff_forall_notMem]
    intro t ht
    exact Set.disjoint_left.mp h ⟨t, rfl⟩ ht
  rw [pushforward_proj]
  exact (proj_congr E hemp (hf hS) MeasurableSet.empty).trans E.proj_empty

/-- **The direction trap, as a theorem.** Pushing forward along a map whose
values are confined to `(−r, r)` sends EVERY measurable set outside that
window to the zero projection. -/
theorem pushforward_collapses_outside_bound (E : BorelPVM H) (f : ℝ → ℝ)
    (hf : Measurable f) {r : ℝ} (hr : ∀ t, |f t| < r)
    {S : Set ℝ} (hS : MeasurableSet S) (hS' : ∀ s ∈ S, r ≤ |s|) :
    (E.pushforward f hf).proj S hS = OrthogonalProjection.zero := by
  refine pushforward_proj_eq_zero_of_disjoint_range E f hf hS ?_
  rw [Set.disjoint_left]
  rintro s ⟨t, rfl⟩ hmem
  exact absurd (hS' _ hmem) (not_le.mpr (hr t))

/-- The bounded-transform symbol `λ ↦ λ/√(1+λ²)` never reaches `±1`. -/
theorem abs_boundedTransformSymbol_lt_one (t : ℝ) :
    |t / Real.sqrt (1 + t ^ 2)| < 1 := by
  have hpos : (0 : ℝ) < Real.sqrt (1 + t ^ 2) := Real.sqrt_pos.mpr (by positivity)
  rw [abs_div, abs_of_pos hpos, div_lt_one hpos, Real.lt_sqrt (abs_nonneg t), sq_abs]
  linarith

/-- **The live defect, exhibited.** -/
theorem pushforward_boundedTransformSymbol_collapses (E : BorelPVM H)
    (hm : Measurable (fun t : ℝ => t / Real.sqrt (1 + t ^ 2)))
    {S : Set ℝ} (hS : MeasurableSet S) (hS' : ∀ s ∈ S, 1 ≤ |s|) :
    (E.pushforward (fun t : ℝ => t / Real.sqrt (1 + t ^ 2)) hm).proj S hS
      = OrthogonalProjection.zero :=
  pushforward_collapses_outside_bound E _ hm
    (fun t => abs_boundedTransformSymbol_lt_one t) hS hS'

/-! ### The scalar change of variables (s752)

Stage 2's lift is a `pushforward`, and every scalar quantity the lift is
supposed to compute — the Born-rule distribution `μ_x`, the energy
`∫ λ² dμ_x` — is an integral against `scalarPVMMeasureB`. The two facts below
say those integrals may be evaluated upstairs, on the *bounded* picture, which
is the only picture where the measure was constructed.

Nothing here is specific to the bounded transform. `pushforward` is defined by
`proj S := E.proj (f ⁻¹' S)` and `scalarPVMMeasureB` by `Measure.ofMeasurable`
on `S ↦ ‖E(S)x‖²`, so the scalar measure of a pushforward is literally the
pushforward of the scalar measure, and Mathlib's `Measure.map_apply` supplies
the other half of the comparison. -/

/-- **The scalar measure of a pushforward is the pushforward of the scalar
measure**: `μ^{f_*E}_x = f_*(μ^E_x)`. Both sides evaluate on a measurable `S`
to `‖E(f ⁻¹' S)x‖²`. -/
theorem scalarPVMMeasureB_pushforward (E : BorelPVM H) (f : ℝ → ℝ)
    (hf : Measurable f) (x : H) :
    scalarPVMMeasureB (E.pushforward f hf) x
      = MeasureTheory.Measure.map f (scalarPVMMeasureB E x) := by
  refine MeasureTheory.Measure.ext (fun S hS => ?_)
  rw [scalarPVMMeasureB_apply _ x S hS, MeasureTheory.Measure.map_apply hf hS,
    scalarPVMMeasureB_apply E x (f ⁻¹' S) (hf hS)]
  rfl

/-- **Change of variables.** An integral against the lifted scalar measure is
an integral of the composed symbol against the original — `∫ g dμ^{f_*E}_x =
∫ (g ∘ f) dμ^E_x`.

This is what lets Stage 2 evaluate `∫ λ² dμ^T_x` as `∫ φ(t)² dμ^B_x(t)`, on
the bounded side where the measure exists. -/
theorem integral_scalarPVMMeasureB_pushforward (E : BorelPVM H) (f : ℝ → ℝ)
    (hf : Measurable f) (x : H) {g : ℝ → ℝ}
    (hg : MeasureTheory.AEStronglyMeasurable g
      (MeasureTheory.Measure.map f (scalarPVMMeasureB E x))) :
    ∫ t, g t ∂(scalarPVMMeasureB (E.pushforward f hf) x)
      = ∫ t, g (f t) ∂(scalarPVMMeasureB E x) := by
  rw [scalarPVMMeasureB_pushforward E f hf x]
  exact MeasureTheory.integral_map hf.aemeasurable hg

/-- The change of variables for a *measurable* symbol, with the
`AEStronglyMeasurable` side condition discharged. The form call sites want. -/
theorem integral_scalarPVMMeasureB_pushforward_of_measurable (E : BorelPVM H)
    (f : ℝ → ℝ) (hf : Measurable f) (x : H) {g : ℝ → ℝ} (hg : Measurable g) :
    ∫ t, g t ∂(scalarPVMMeasureB (E.pushforward f hf) x)
      = ∫ t, g (f t) ∂(scalarPVMMeasureB E x) :=
  integral_scalarPVMMeasureB_pushforward E f hf x hg.aestronglyMeasurable

/-- Total mass is preserved by the lift: `μ^{f_*E}_x(univ) = ‖x‖²`, the same
value the unlifted measure carries. A pushforward moves mass around; it never
creates or destroys any. -/
theorem scalarPVMMeasureB_pushforward_univ (E : BorelPVM H) (f : ℝ → ℝ)
    (hf : Measurable f) (x : H) :
    scalarPVMMeasureB (E.pushforward f hf) x Set.univ
      = scalarPVMMeasureB E x Set.univ := by
  rw [scalarPVMMeasureB_pushforward E f hf x,
    MeasureTheory.Measure.map_apply hf MeasurableSet.univ, Set.preimage_univ]

end BorelPVM

/-- **Restriction of an all-sets PVM to Borel grade.** Every
`ProjectionValuedMeasure` gives a `BorelPVM` by forgetting the values of
`proj` off the σ-algebra; the four laws restrict verbatim. In particular
every diagonal/atomic instance of the existing program flows through this
map unchanged.

**This map has no inverse in general** (program bank §0,
`META/spectral-general-case-program-2026-07-23.md`): extending a Borel PVM
of a continuous-spectrum operator to ALL sets would induce a σ-additive
total extension of Lebesgue measure — impossible under CH
(Banach–Kuratowski 1929), of real-valued-measurable-cardinal strength in
ZFC (Ulam 1930). No extension map is attempted anywhere in this
development; the asymmetry is the mathematical content of the Borel
grade. -/
def ProjectionValuedMeasure.toBorelPVM (E : ProjectionValuedMeasure H) :
    BorelPVM H where
  proj S _ := E.proj S
  proj_empty := E.proj_empty
  proj_univ := E.proj_univ
  proj_inter S T _ _ := E.proj_inter S T
  proj_iUnion_disjoint f _ hdisj x := E.proj_iUnion_disjoint f hdisj x

@[simp]
theorem ProjectionValuedMeasure.toBorelPVM_proj (E : ProjectionValuedMeasure H)
    (S : Set ℝ) (hS : MeasurableSet S) :
    E.toBorelPVM.proj S hS = E.proj S := rfl

section Probes

/-! ### Inline probes (CLAUDE.md core principle 6)

Consistency of the Borel port against the all-sets originals through the
restriction map: the ported scalar measure, complex measure, and step
approximation agree with the originals on every all-sets instance. -/

-- The Borel scalar measure of a restriction agrees with the original.
example (E : ProjectionValuedMeasure H) (x : H) (S : Set ℝ)
    (hS : MeasurableSet S) :
    E.toBorelPVM.scalarPVMMeasureB x S =
    ProjectionValuedMeasure.scalarPVMMeasure E x S := by
  rw [BorelPVM.scalarPVMMeasureB_apply _ x S hS,
    ProjectionValuedMeasure.scalarPVMMeasure_apply E x S hS]
  rfl

-- The Borel off-diagonal complex measure of a restriction agrees with the
-- original on measurable bands.
example (E : ProjectionValuedMeasure H) (x y : H) (S : Set ℝ)
    (hS : MeasurableSet S) :
    BorelPVM.offDiagComplexMeasureB E.toBorelPVM x y S =
    ProjectionValuedMeasure.offDiagComplexMeasure E x y S := by
  rw [BorelPVM.offDiagComplexMeasureB_apply _ x y hS,
    ProjectionValuedMeasure.offDiagComplexMeasure_apply E x y hS]
  rfl

-- The Borel step approximation of a restriction is the original step
-- approximation (definitionally: the same dyadic cells, the same
-- projections).
example (E : ProjectionValuedMeasure H) (f : ℝ → ℂ) (n : ℕ) :
    BorelPVM.stepApprox E.toBorelPVM f n =
    ProjectionValuedMeasure.stepApprox E f n := rfl

#check @BorelPVM.scalarPVMMeasureB
#check @BorelPVM.offDiagComplexMeasureB
#check @BorelPVM.offDiagIntegralB
#check @BorelPVM.stepApprox
#check @PhysProof.ProjectionValuedMeasure.toBorelPVM

end Probes

-- Guards: the Stage-0 headliners are sorry-free at birth.
assert_no_sorry BorelPVM.scalarPVMMeasureB
assert_no_sorry BorelPVM.scalarPVMMeasureB_polarization
assert_no_sorry BorelPVM.offDiagComplexMeasureB
assert_no_sorry BorelPVM.offDiagIntegralB
assert_no_sorry BorelPVM.offDiagIntegralB_indicator
assert_no_sorry BorelPVM.hasSum_norm_sq_proj
assert_no_sorry BorelPVM.hasSum_inner_proj
assert_no_sorry BorelPVM.stepApprox
assert_no_sorry ProjectionValuedMeasure.toBorelPVM

-- s747 — the Stage-2 measurable pushforward and the direction exhibits.
assert_no_sorry BorelPVM.pushforward
assert_no_sorry BorelPVM.pushforward_proj
assert_no_sorry BorelPVM.pushforward_proj_eq_zero_of_disjoint_range
assert_no_sorry BorelPVM.pushforward_collapses_outside_bound
assert_no_sorry BorelPVM.abs_boundedTransformSymbol_lt_one
assert_no_sorry BorelPVM.pushforward_boundedTransformSymbol_collapses

-- §pushforward — the scalar change of variables (s752).
assert_no_sorry BorelPVM.scalarPVMMeasureB_pushforward
assert_no_sorry BorelPVM.integral_scalarPVMMeasureB_pushforward
assert_no_sorry BorelPVM.integral_scalarPVMMeasureB_pushforward_of_measurable
assert_no_sorry BorelPVM.scalarPVMMeasureB_pushforward_univ

end PhysProof
