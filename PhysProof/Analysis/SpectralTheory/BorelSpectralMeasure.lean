/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/- @dashboard
id: borel_spectral_measure
label: Borel-grade SpectralMeasureB / HasMassGapB
phase: 1
difficulty: medium
blocks:
blockedBy: borel_pvm
desc: The Borel-grade successor of the flagship spectral-measure trio (s797, executing the 2026-08-06 audit P0 repair). SpectralMeasureB carries a BorelPVM plus the weak-operator tie RepresentsBW — the grade spectral_theoremB actually PROVES — so existence is a theorem (canonicalSpectralMeasureB, no axiom) and the value is unique (spectralMeasureB_subsingleton). HasMassGapB restates the Clay gap conjuncts over measurable bands; hasMassGapB_witness_independent shows the gap is a property of the operator alone. BorelPVM4 + marginalPVMB + JointSpectralMeasureB port the 4-momentum joint structure to the same grade. WightmanTheory rides these since s797.
relevance: The all-sets SpectralMeasure demanded a PVM that, at continuous-spectrum operators, cannot exist under CH (s733, Banach-Kuratowski 1929) — so the Clay-flagship HasMassGap was CH-unsatisfiable at exactly the physical Yang-Mills Hamiltonian. This module is the repair: the same three gap conjuncts, over the grade where the spectral theorem is true and proved in-house.
ref: META/spectral-general-case-program-2026-07-23.md, SpectralUniqueness.lean
integrity: 100
findings: 0
contagion: 0
links:
  - Reed & Simon, Methods of Modern Mathematical Physics Vol. I, Thm VIII.6 | https://doi.org/10.1016/B978-0-12-585001-8.X5001-6 | source
  - Schmüdgen, Unbounded Self-adjoint Operators on Hilbert Space, Thm 5.8 | https://doi.org/10.1007/978-94-007-4753-1 | source
  - Banach & Kuratowski, Sur une généralisation du problème de la mesure, Fund. Math. 14 (1929) | https://doi.org/10.4064/fm-14-1-127-131 | source
  - Jaffe & Witten, Quantum Yang-Mills Theory (Clay problem statement) | https://www.claymath.org/millennium/yang-mills-the-maths-gap/ | source
---
# Borel-grade spectral measures and the repaired mass-gap predicate

`SpectralMeasureB` / `HasMassGapB` / `JointSpectralMeasureB`: the flagship
trio at the grade where the spectral theorem is a theorem.
-/

/- NARRATIVE
Session 797 executes the approved P0 repair of the 2026-08-06 full-tree
audit. The flagship `SpectralMeasure` (ClampedIntegral.lean, s771 form)
carries an ALL-SETS `ProjectionValuedMeasure`, and the project's own s733
recon showed that grade is not innocently general: at a continuous-spectrum
operator a representing all-sets PVM would extend Lebesgue measure to every
subset of an interval — impossible under CH (Banach–Kuratowski 1929). So
`HasMassGap`, the predicate the Yang–Mills road names as its Clay target,
was unsatisfiable-under-CH at exactly the physical Hamiltonian it exists to
describe.

The proved successor grade already existed: `BorelPVM` (Stage 0, s736) with
`spectral_theoremB` (s781) proving `∃! E, RepresentsBW T hsa E`. This module
packages that grade into the structure/predicate shapes the flagship
consumers need: `SpectralMeasureB` (pvm + RepresentsBW tie), `HasMassGapB`
(the same three gap conjuncts over measurable bands), and the 4-component
`BorelPVM4` / `JointSpectralMeasureB` for the Wightman spectral condition.
Because the tie is the grade `spectral_theoremB` proves, existence of a
`SpectralMeasureB` is a THEOREM (`canonicalSpectralMeasureB`, via the RMK
lift — no axiom, no choice beyond the classical base), uniqueness makes the
structure a subsingleton, and the mass gap becomes witness-independent —
a property of the operator alone, which the legacy grade never had.

The legacy all-sets trio stays in place (additive-only mandate) for the
clamp-road consumers (diagonal witnesses, Stone's theorem, condensed
matter); `WightmanAxioms.lean` — the Clay flagship — migrates to this
grade in the same session.
-/

/- PLAIN
The prize question was accidentally written against an instrument spec that
cannot be built: it asked about a detector reporting on EVERY conceivable
region of the energy axis, and set theory forbids such a detector for the
continuous signals the question is actually about. The corrected question
uses the buildable spec — surveyable (Borel) regions — and this file is the
corrected question's vocabulary: the detector-plus-certificate bundle, the
gap statement, and the four-channel joint version. The bonus of asking it
right: the detector provably exists and is provably unique, so "does the
energy spectrum have a gap" stops depending on which detector you bought.
confidence: 82
breaks: "Cannot be built" is relative to ZFC+CH, not engineering; "detector" compresses a projection-valued measure, whose values are subspace projections rather than pointer readings; RepresentsBW's first-moment clause has no detector counterpart.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="8" y="10" width="26" height="16" rx="2" stroke="var(--red)" stroke-dasharray="3 2"/>
  <text x="9" y="36" font-size="6" fill="var(--red)" stroke="none">all-sets: no such device</text>
  <rect x="46" y="10" width="26" height="16" rx="2" stroke="var(--green)" stroke-width="2"/>
  <path d="M50 18 L55 23 L66 12" stroke="var(--green)" stroke-width="2"/>
  <text x="44" y="36" font-size="6" fill="var(--green)" stroke="none">Borel: exists, unique</text>
  <line x1="12" y1="58" x2="68" y2="58" stroke="var(--text3)"/>
  <line x1="24" y1="58" x2="34" y2="58" stroke="var(--red)" stroke-width="4"/>
  <text x="10" y="70" font-size="7" fill="var(--text3)" stroke="none">the gap (0, Δ): same three conjuncts</text></svg>
-/

import PhysProof.Analysis.SpectralTheory.SpectralUniqueness
import Mathlib.Util.AssertNoSorry

noncomputable section

namespace PhysProof

open MeasureTheory Set Function

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-! ## The gap conjuncts at the Borel grade -/

/-- **Borel-grade spectral gap of a raw PVM**: no spectral mass on any
measurable subset of `(0, Δ)`, and nonzero mass at or above `Δ`. The same
three conjuncts as the legacy `HasMassGap` (`ClampedIntegral.lean`), with
the vanishing clause quantified over MEASURABLE sets — the only sets a
Borel PVM answers for, and the only ones any downstream proof ever sampled.

Factored out at the raw-PVM level so that restriction bridges
(`HasMassGap.toBorelPVM_hasGap` below) and future construction roads can
state gap facts without packaging a full `SpectralMeasureB`. -/
def BorelPVM.HasGap (E : BorelPVM H) (Δ : ℝ) : Prop :=
  0 < Δ ∧
  (∀ (S : Set ℝ) (hS : MeasurableSet S), S ⊆ Set.Ioo 0 Δ →
    E.proj S hS = OrthogonalProjection.zero) ∧
  E.proj (Set.Ici Δ) measurableSet_Ici ≠ OrthogonalProjection.zero

/-! ## `SpectralMeasureB` — the spectral measure at the provable grade -/

/-- **The Borel-grade spectral measure of a self-adjoint operator** (s797,
2026-08-06 audit P0 repair).

PROVENANCE: the all-sets `SpectralMeasure` (`ClampedIntegral.lean`) demands
a PVM grade that is CH-unsatisfiable at continuous spectrum (s733,
Banach–Kuratowski 1929) — the Clay-flagship gap predicate rode on it.
This structure is the migration target: `pvm` is a `BorelPVM`, and the tie
is `RepresentsBW` — the weak-operator grade `spectral_theoremB` (s781)
actually PROVES, exists-and-unique, for every self-adjoint operator on a
nontrivial space.

Consequences packaged below: `canonicalSpectralMeasureB` (existence by
construction, not axiom), `spectralMeasureB_subsingleton` (uniqueness), and
`hasMassGapB_witness_independent` (the gap is a property of `T` alone). -/
structure SpectralMeasureB (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint) where
  /-- The Borel-grade projection-valued measure. -/
  pvm : BorelPVM H
  /-- The weak-operator-grade tie: scalar clauses (domain characterization +
  energy identity) plus the sign-reading first-moment clause. This is the
  exact predicate of `spectral_theoremB`. -/
  represents : BoundedTransformLift.RepresentsBW T hsa pvm

/-- **Mass gap predicate at the Borel grade** (s797). A self-adjoint `T`
with Borel spectral measure `E` has a mass gap of size `Δ > 0` when its
spectrum has no measurable mass in `(0, Δ)` yet does meet `[Δ, ∞)`.

This is the honest form of the Clay-target predicate: unlike the legacy
`HasMassGap` (all-sets grade, CH-unsatisfiable at continuous spectrum per
s733), every ingredient here EXISTS for the physical Hamiltonian —
`spectral_theoremB` supplies the unique witness. `WightmanTheory.hasMassGap`
delegates here since s797. -/
def HasMassGapB (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasureB T hsa) (Δ : ℝ) : Prop :=
  E.pvm.HasGap Δ

/-! ## Existence and uniqueness — theorems, not axioms -/

/-- **The canonical Borel spectral measure** of a self-adjoint operator:
the RMK/bounded-transform lift with its s775 `RepresentsBW` certificate.
Existence of a `SpectralMeasureB` is a construction, not an axiom — this
is the payoff of migrating to the grade the spectral theorem is true at. -/
noncomputable def canonicalSpectralMeasureB (T : UnboundedOperator H)
    (hsa : T.IsSelfAdjoint) [Nontrivial H] : SpectralMeasureB T hsa :=
  ⟨BoundedTransformLift.spectralBorelPVMUnbounded T hsa,
   BoundedTransformLift.representsBW_lift T hsa⟩

/-- Existence, packaged: every self-adjoint operator on a nontrivial
complex Hilbert space HAS a Borel-grade spectral measure. The legacy
all-sets grade could not state this theorem (its existence claim is
unprovable in ZFC and false under CH at continuous spectrum). -/
theorem spectralMeasureB_exists (T : UnboundedOperator H)
    (hsa : T.IsSelfAdjoint) [Nontrivial H] :
    Nonempty (SpectralMeasureB T hsa) :=
  ⟨canonicalSpectralMeasureB T hsa⟩

/-- **Uniqueness: `SpectralMeasureB` is a subsingleton.** Any two values
carry `RepresentsBW` ties, and `spectral_theoremB`'s uniqueness half pins
their PVMs to each other; the tie field is a `Prop`, so the values are
equal. The spectral measure of an operator is THE spectral measure. -/
theorem spectralMeasureB_subsingleton {T : UnboundedOperator H}
    {hsa : T.IsSelfAdjoint} [Nontrivial H]
    (E₁ E₂ : SpectralMeasureB T hsa) : E₁ = E₂ := by
  obtain ⟨p₁, r₁⟩ := E₁
  obtain ⟨p₂, r₂⟩ := E₂
  obtain rfl : p₁ = p₂ :=
    (BoundedTransformLift.spectral_theoremB T hsa).unique r₁ r₂
  rfl

/-- **The mass gap is witness-independent** — a property of the operator
alone. At the legacy grade (pre-s771) this was FALSE by the decorative-
parameter defect; at the s771 clamp grade it was unaddressed; at this
grade it is a two-line consequence of uniqueness. -/
theorem hasMassGapB_witness_independent {T : UnboundedOperator H}
    {hsa : T.IsSelfAdjoint} [Nontrivial H]
    {E E' : SpectralMeasureB T hsa} {Δ : ℝ}
    (h : HasMassGapB T hsa E Δ) : HasMassGapB T hsa E' Δ := by
  rw [spectralMeasureB_subsingleton E' E]
  exact h

/-! ## Bridge from the legacy grade -/

/-- **Restriction bridge**: a legacy all-sets gap certificate descends to
the Borel restriction of its PVM. This is the one direction that exists
(no map goes Borel → all-sets, which is the whole point); it lets the
constructed legacy witnesses (diagonal models, tight-binding) feed
Borel-grade gap statements without re-proving their spectral analysis. -/
theorem HasMassGap.toBorelPVM_hasGap {T : UnboundedOperator H}
    {hsa : T.IsSelfAdjoint} {E : SpectralMeasure T hsa} {Δ : ℝ}
    (h : HasMassGap T hsa E Δ) :
    E.pvm.toBorelPVM.HasGap Δ :=
  ⟨h.1, fun S _ hsub => h.2.1 S hsub, h.2.2⟩

/-! ## The 4-component joint structure at the Borel grade -/

/-- **Borel-grade 4-component projection-valued measure** on `Fin 4 → ℝ`
(momentum space): the additive parallel of `ProjectionValuedMeasure4`
(`PVMIntegration.lean`) with `proj` defined only on measurable sets — the
same s797 repair as `SpectralMeasureB`, at the joint level. The Wightman
spectral condition (W3) quantifies over subsets of the complement of the
forward light cone; at this grade it does so over the measurable ones,
which is all the classical axiom (Streater–Wightman Ch. 3) ever asserted. -/
structure BorelPVM4 (H : Type*) [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] [CompleteSpace H] where
  proj : ∀ S : Set (Fin 4 → ℝ), MeasurableSet S → OrthogonalProjection H
  proj_empty : proj ∅ MeasurableSet.empty = OrthogonalProjection.zero
  proj_univ : proj Set.univ MeasurableSet.univ = OrthogonalProjection.id
  proj_inter : ∀ (S T : Set (Fin 4 → ℝ)) (hS : MeasurableSet S)
    (hT : MeasurableSet T),
    (proj (S ∩ T) (hS.inter hT)).toClm = (proj S hS).toClm.comp (proj T hT).toClm
  proj_iUnion_disjoint : ∀ (f : ℕ → Set (Fin 4 → ℝ))
    (hf : ∀ i, MeasurableSet (f i)), Pairwise (Disjoint on f) →
    ∀ (x : H), Filter.Tendsto
      (fun n => Finset.sum (Finset.range n) (fun i => (proj (f i) (hf i)).toClm x))
      Filter.atTop (nhds ((proj (⋃ i, f i) (MeasurableSet.iUnion hf)).toClm x))

namespace BorelPVM4

/-- Congruence for `proj` under set equality, transporting the
measurability witness (mirror of `BorelPVM.proj_congr`). -/
theorem proj_congr (E : BorelPVM4 H) {S T : Set (Fin 4 → ℝ)} (h : S = T)
    (hS : MeasurableSet S) (hT : MeasurableSet T) :
    E.proj S hS = E.proj T hT := by
  subst h; rfl

end BorelPVM4

/-- Every all-sets 4-component PVM restricts to the Borel grade (mirror of
`ProjectionValuedMeasure.toBorelPVM`; no map goes back). -/
def ProjectionValuedMeasure4.toBorelPVM4 (E : ProjectionValuedMeasure4 H) :
    BorelPVM4 H where
  proj S _ := E.proj S
  proj_empty := E.proj_empty
  proj_univ := E.proj_univ
  proj_inter S T _ _ := E.proj_inter S T
  proj_iUnion_disjoint f _ hdisj x := E.proj_iUnion_disjoint f hdisj x

@[simp]
theorem ProjectionValuedMeasure4.toBorelPVM4_proj
    (E : ProjectionValuedMeasure4 H) (S : Set (Fin 4 → ℝ))
    (hS : MeasurableSet S) :
    E.toBorelPVM4.proj S hS = E.proj S := rfl

/-- **The marginal Borel PVM of a 4-component Borel PVM along coordinate
`μ`**: pull each measurable `S ⊆ ℝ` back to the slab `{p | p μ ∈ S}`
(measurable, since the coordinate projection is measurable) and apply the
joint projection. Port of `ProjectionValuedMeasure4.marginalPVM` (s771) to
the Borel grade; all four laws are instances of the joint laws because
preimage commutes with `∅`/`univ`/`∩`/`⋃` and preserves disjointness. -/
noncomputable def BorelPVM4.marginalPVMB (E4 : BorelPVM4 H) (μ : Fin 4) :
    BorelPVM H where
  proj S hS := E4.proj ((fun p => p μ) ⁻¹' S) (hS.preimage (measurable_pi_apply μ))
  proj_empty :=
    (E4.proj_congr (Set.preimage_empty) _ MeasurableSet.empty).trans E4.proj_empty
  proj_univ :=
    (E4.proj_congr (Set.preimage_univ) _ MeasurableSet.univ).trans E4.proj_univ
  proj_inter S T hS hT := by
    rw [E4.proj_congr (Set.preimage_inter)
      ((hS.inter hT).preimage (measurable_pi_apply μ))
      ((hS.preimage (measurable_pi_apply μ)).inter
        (hT.preimage (measurable_pi_apply μ)))]
    exact E4.proj_inter _ _ _ _
  proj_iUnion_disjoint f hf hdisj x := by
    have hdisjP : Pairwise
        (Disjoint on fun i => (fun p : Fin 4 → ℝ => p μ) ⁻¹' f i) :=
      fun i j hij => (hdisj hij).preimage _
    have h := E4.proj_iUnion_disjoint _
      (fun i => (hf i).preimage (measurable_pi_apply μ)) hdisjP x
    rwa [E4.proj_congr (Set.preimage_iUnion).symm
      (MeasurableSet.iUnion fun i => (hf i).preimage (measurable_pi_apply μ))
      ((MeasurableSet.iUnion hf).preimage (measurable_pi_apply μ))] at h

/-- **The Borel-grade joint spectral measure of four commuting self-adjoint
operators** (s797, migrating the s771 `JointSpectralMeasure` from the
CH-unsatisfiable all-sets grade — see the `SpectralMeasureB` provenance).

The tie is stated PER COMPONENT through `marginalPVMB`, at the
`RepresentsBW` grade: each `P μ` is represented — scalar clauses plus
first-moment tie — by the `μ`-marginal of the joint measure. This is the
standard content of the joint spectral theorem (Reed & Simon Vol. I,
Thm VIII.6: `P μ = ∫ p_μ dE(p)`), at the grade proved in-house for single
operators. What the field does NOT state (honest scope, unchanged from
s771): joint-support properties tying the components to each OTHER. -/
structure JointSpectralMeasureB (P : Fin 4 → UnboundedOperator H)
    (hsa : ∀ μ, (P μ).IsSelfAdjoint) where
  /-- The joint (4-component) Borel projection-valued measure. -/
  pvm : BorelPVM4 H
  /-- The weak-operator-grade tie, per component: each operator `P μ` is
  represented by the `μ`-marginal of the joint measure. -/
  represents : ∀ μ : Fin 4,
    BoundedTransformLift.RepresentsBW (P μ) (hsa μ) (pvm.marginalPVMB μ)

/-! ## Inline probes (CLAUDE.md core principle 6) -/

#check @SpectralMeasureB
#check @HasMassGapB
#check @canonicalSpectralMeasureB
#check @spectralMeasureB_subsingleton
#check @BorelPVM4
#check @BorelPVM4.marginalPVMB
#check @JointSpectralMeasureB

section Probes

-- The canonical spectral measure satisfies its own tie by construction.
example (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint) [Nontrivial H] :
    BoundedTransformLift.RepresentsBW T hsa (canonicalSpectralMeasureB T hsa).pvm :=
  (canonicalSpectralMeasureB T hsa).represents

-- Any SpectralMeasureB value IS the canonical one (uniqueness, projected).
example (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint) [Nontrivial H]
    (E : SpectralMeasureB T hsa) : E = canonicalSpectralMeasureB T hsa :=
  spectralMeasureB_subsingleton E _

-- The marginal of a restricted all-sets 4-PVM is the restriction of its
-- all-sets marginal — the two roads to a 1-D Borel PVM commute, projwise.
example (E : ProjectionValuedMeasure4 H) (μ : Fin 4) (S : Set ℝ)
    (hS : MeasurableSet S) :
    (E.toBorelPVM4.marginalPVMB μ).proj S hS
      = ((E.marginalPVM μ).toBorelPVM).proj S hS := rfl

-- A legacy gap certificate descends to the Borel restriction.
example (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasure T hsa) (Δ : ℝ) (h : HasMassGap T hsa E Δ) :
    E.pvm.toBorelPVM.HasGap Δ :=
  h.toBorelPVM_hasGap

end Probes

end PhysProof

-- ============================================================
-- Sorry regression guards: this module is entirely sorry-free.
namespace PhysProof
assert_no_sorry BorelPVM.HasGap
assert_no_sorry canonicalSpectralMeasureB
assert_no_sorry spectralMeasureB_exists
assert_no_sorry spectralMeasureB_subsingleton
assert_no_sorry hasMassGapB_witness_independent
assert_no_sorry HasMassGap.toBorelPVM_hasGap
assert_no_sorry ProjectionValuedMeasure4.toBorelPVM4
assert_no_sorry BorelPVM4.marginalPVMB
end PhysProof
