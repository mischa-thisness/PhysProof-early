import PhysProof.Physics.QFT.FreeField.FreeScalarSchwartzTie
import PhysProof.Physics.QFT.Axioms.ForwardConeLaplaceW3
import PhysProof.Physics.QFT.Axioms.CPTTheorem
import PhysProof.Physics.QFT.Constructive.ClusterExpansion

/-!
# Evidence for three glossary revisions (not a module of the build)

This file lives in a META package. It is checked once against main's build with the loop's
single-file `lean-check.sh` and is never imported. It declares nothing public: it only
resolves the declarations the revised `wightman`, `forward-tube` and `cluster-expansion`
glossary entries cite, prints their axioms, and instantiates them on concrete cases.

What it checks, and nothing more:

* `WightmanTie.zeroFieldTheory qft` is a `WightmanTheory` for every `qft`, its smeared fields
  are definitionally `0`, and it keeps `qft`'s vacuum; it is not `isNontrivial`.
* At `m = 1` the free theory is `isNontrivial` while its zero-field version is not (the naive
  variant "the zero-field theory is nontrivial" is refuted, not merely ill-typed).
* The two `FreeScalarSchwartzTie.zeroFieldTheory_*` statements resolve at their cited names.
* `ForwardConeLaplace` gives an analytic transform on the tube for the unit mass at
  `timeDir = (1,0,0,0)`, a finite measure carried by the closed cone.
* `WightmanForwardTubeProperty qft` holds for every `qft` with a constant function and without
  `wightman_forward_tube_analyticity_axiom` (the existing entry's degeneracy claim), and that
  axiom is still declared at the base revision.

It does not check the glossary prose; that comparison is the review receipts' job.
-/

open PhysProof MeasureTheory

namespace GlossaryRevisionEvidence

/-! ## wightman: the zero-field record -/

#check @WightmanTie.zeroFieldTheory
#check @WightmanTie.zeroFieldTheory_not_isNontrivial
#check @WightmanTie.freeWightman_isNontrivial
#check @FreeScalarSchwartzTie.zeroFieldTheory_schwartzTwoPointTie
#check @FreeScalarSchwartzTie.zeroFieldTheory_euclidean_massGap

section ZeroField

variable {H : Type} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- Every smeared field of the zero-field theory is `0`, for every input theory. -/
example (qft : WightmanTheory Unit H) (f : PhysProof.Physics.QFT.Axioms.SchwartzSpace4)
    (x : (WightmanTie.zeroFieldTheory qft).commonDomain) :
    (WightmanTie.zeroFieldTheory qft).fieldMap () f x = 0 := rfl

/-- It keeps the input theory's vacuum. -/
example (qft : WightmanTheory Unit H) : (WightmanTie.zeroFieldTheory qft).vacuum = qft.vacuum :=
  rfl

/-- It is not nontrivial, for every input theory. -/
example (qft : WightmanTheory Unit H) : ¬ (WightmanTie.zeroFieldTheory qft).isNontrivial :=
  WightmanTie.zeroFieldTheory_not_isNontrivial qft

end ZeroField

/-- Concrete case `m = 1`: the free theory is nontrivial ... -/
example : (WightmanTie.freeWightman 1 one_pos).isNontrivial :=
  WightmanTie.freeWightman_isNontrivial 1 one_pos

/-- ... and the naive variant "its zero-field version is nontrivial too" is refuted. -/
example : ¬ (WightmanTie.zeroFieldTheory (WightmanTie.freeWightman 1 one_pos)).isNontrivial :=
  WightmanTie.zeroFieldTheory_not_isNontrivial _

/-- The Euclidean tie and its existential mass-gap form hold for the zero-field theory at `m = 1`. -/
example := FreeScalarSchwartzTie.zeroFieldTheory_euclidean_massGap 1 one_pos

/-! ## forward-tube: the measure-level transform and the degenerate property -/

#check @ForwardConeLaplace.analyticOn_coneLaplace
#check @ForwardConeLaplace.continuousOn_coneLaplace_closedTube
#check @ForwardConeLaplace.tendsto_coneLaplace_smeared
#check @ForwardConeLaplaceW3.forwardTube_eq_lorentz
#check @wightman_forward_tube_analyticity_axiom

/-- The unit mass at `(1,0,0,0)` is carried by the closed cone; its transform is analytic on the
open tube. -/
example : AnalyticOn ℂ (ForwardConeLaplace.coneLaplace (Measure.dirac ForwardConeLaplace.timeDir))
    ForwardConeLaplace.forwardTube :=
  ForwardConeLaplace.analyticOn_coneLaplace _
    (ForwardConeLaplace.ae_dirac_mem ForwardConeLaplace.timeDir_mem)

/-- `WightmanForwardTubeProperty` is met by a constant function, with no project axiom: the base
point `(i,0,0,0)` lies in the tube and the constant `‖Ω‖²` is analytic everywhere. -/
theorem forwardTubeProperty_of_const {FI : Type*} [Fintype FI] [DecidableEq FI]
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (qft : WightmanTheory FI H) : WightmanForwardTubeProperty qft := by
  refine ⟨⟨ForwardConeLaplace.timeI, ?_⟩, ⟨fun _ => (‖qft.vacuum‖ : ℂ) ^ 2,
    analyticOn_const, rfl⟩⟩
  have h := ForwardConeLaplace.timeI_mem_forwardTube
  rw [ForwardConeLaplaceW3.forwardTube_eq_lorentz] at h
  exact h

/-- The origin, where the property evaluates `F`, is not in the open tube on which `F` must be
analytic, so analyticity puts no constraint on that value. -/
example : (0 : Fin 4 → ℂ) ∉ ForwardConeLaplace.forwardTube := by
  simp [ForwardConeLaplace.forwardTube]

/-! ## cluster-expansion: the cited declarations still resolve -/

#check @PhysProof.ClusterExpansion.cluster_expansion_convergence
#check @PhysProof.ClusterExpansion.polymerDistance
#check @PhysProof.ClusterExpansion.weakCoupling_massGap

#print axioms WightmanTie.zeroFieldTheory
#print axioms WightmanTie.zeroFieldTheory_not_isNontrivial
#print axioms WightmanTie.freeWightman_isNontrivial
#print axioms FreeScalarSchwartzTie.zeroFieldTheory_schwartzTwoPointTie
#print axioms FreeScalarSchwartzTie.zeroFieldTheory_euclidean_massGap
#print axioms ForwardConeLaplace.analyticOn_coneLaplace
#print axioms ForwardConeLaplace.continuousOn_coneLaplace_closedTube
#print axioms ForwardConeLaplace.tendsto_coneLaplace_smeared
#print axioms forwardTubeProperty_of_const

end GlossaryRevisionEvidence
