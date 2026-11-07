import PhysProof.Physics.QFT.Axioms.HaagKastler

/-! Lens-4 read-only probes (2026-11-04). Not part of the build.
Models for the HK predicate, the two Borchers axioms and the information bridge.
Everything here must print only propext, Classical.choice, Quot.sound. -/

set_option autoImplicit false
open PhysProof

namespace Lens4
universe u v

/-! ## A. The one-point net, exactly as the docstring describes it: `C(PUnit, ℂ)`,
evaluation as vacuum. -/

abbrev Pt : Type u := C(PUnit.{u+1}, ℂ)

noncomputable def onePointNet : LocalAlgebraNet.{u, u} where
  algebra := fun _ => Pt.{u}
  algebraInst := fun _ => inferInstance
  inclusion := fun _ _ _ => StarAlgHom.id ℂ Pt.{u}
  globalAlgebra := Pt.{u}
  globalInst := inferInstance
  embed := fun _ => StarAlgHom.id ℂ Pt.{u}
  embed_compatible := fun _ _ _ _ => rfl

noncomputable def evalCLM : Pt.{u} →L[ℂ] ℂ :=
  ContinuousMap.evalCLM ℂ PUnit.unit

noncomputable def onePointHK : HKTheory.{u, u} where
  net := onePointNet.{u}
  locality := fun _ _ _ a₁ a₂ => @Commute.all Pt.{u} _ _ _
  poincareAction := fun _ => StarAlgHom.id ℂ Pt.{u}
  action_compatible := fun _ _ a => ⟨a, rfl⟩
  vacuum := evalCLM.{u}
  vacuum_positive := fun a => by
    show 0 ≤ (star ((show Pt.{u} from a) PUnit.unit) * (show Pt.{u} from a) PUnit.unit).re
    rw [Complex.star_def, ← Complex.normSq_eq_conj_mul_self, Complex.ofReal_re]
    exact Complex.normSq_nonneg _
  vacuum_normalized := rfl
  vacuum_invariant := fun _ _ => rfl
  spectralCondition := fun _ _ => rfl

/-- Every truncated correlation of the one-point net is exactly zero. -/
theorem onePoint_truncated_zero (O₁ O₂ : Set MinkowskiSpace)
    (a₁ : onePointHK.{u}.net.algebra O₁) (a₂ : onePointHK.{u}.net.algebra O₂) :
    onePointHK.{u}.vacuum (onePointHK.{u}.net.embed O₁ a₁ * onePointHK.{u}.net.embed O₂ a₂)
      - onePointHK.{u}.vacuum (onePointHK.{u}.net.embed O₁ a₁) *
        onePointHK.{u}.vacuum (onePointHK.{u}.net.embed O₂ a₂) = 0 := by
  show (show Pt.{u} from a₁) PUnit.unit * (show Pt.{u} from a₂) PUnit.unit
    - (show Pt.{u} from a₁) PUnit.unit * (show Pt.{u} from a₂) PUnit.unit = 0
  exact sub_self _

/-- The one-point net has every positive mass gap. -/
theorem onePoint_hasMassGap (Δ : ℝ) (hΔ : 0 < Δ) : onePointHK.{u}.hasMassGap Δ := by
  refine ⟨hΔ, 1, one_pos, ?_⟩
  intro O₁ O₂ a₁ a₂ _ d _ _
  rw [onePoint_truncated_zero, norm_zero]
  positivity

/-- ... and every positive completed gap. -/
theorem onePoint_hasCausallyCompleteMassGap (Δ : ℝ) (hΔ : 0 < Δ) :
    onePointHK.{u}.hasCausallyCompleteMassGap Δ :=
  HKTheory.hasCausallyCompleteMassGap_of_hasMassGap _ (onePoint_hasMassGap Δ hΔ)

/-- The conclusion of `wightman_to_haagKastler_unconditional`, no project axiom. -/
theorem witness_unconditional {FI : Type*} [Fintype FI] [DecidableEq FI]
    {H : Type u} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (qft : WightmanTheory FI H) :
    ∃ hk : HKTheory.{u, u}, ∀ Δ : ℝ, qft.hasMassGap Δ → hk.hasMassGap Δ :=
  ⟨onePointHK.{u}, fun Δ hgap => onePoint_hasMassGap Δ hgap.1⟩

/-- Exact-statement anchor: this term inhabits the in-tree theorem's own type. -/
example : type_of% @PhysProof.wightman_to_haagKastler_unconditional :=
  @witness_unconditional

/-- Exact-statement anchor for the named property's composed theorem. -/
example : type_of% @PhysProof.borchersWightmanHKNetProperty :=
  @witness_unconditional

/-- The conditional form's two hypotheses can be dropped: same conclusion, no `hk`, no
`h_gap`. -/
example {FI : Type*} [Fintype FI] [DecidableEq FI]
    {H : Type u} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (qft : WightmanTheory FI H) (_hk : HKTheory.{u, u})
    (_h_gap : ∀ Δ : ℝ, qft.hasMassGap Δ → _hk.hasMassGap Δ) :
    ∃ hk : HKTheory.{u, u}, ∀ Δ : ℝ, qft.hasMassGap Δ → hk.hasMassGap Δ :=
  witness_unconditional qft

/-! ## B. Joint model of the two axioms by a degenerate net function. -/

/-- Exact type of `borchers_wightman_hk_net` at universes `(u, v)`. -/
noncomputable def netModel : type_of% @PhysProof.borchers_wightman_hk_net.{u, v} :=
  fun _ => onePointHK.{u}

/-- The statement of `borchers_wightman_hk_gap_transfer` with the opaque constant replaced
by the model. -/
theorem gapModel {FI : Type v} [Fintype FI] [DecidableEq FI]
    {H : Type u} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (qft : WightmanTheory FI H) :
    ∀ Δ : ℝ, qft.hasMassGap Δ → (netModel.{u, v} qft).hasMassGap Δ :=
  fun Δ hgap => onePoint_hasMassGap Δ hgap.1

/-- The pair as a closed existential statement: the two axioms have a joint model. -/
theorem pair_satisfiable :
    ∃ net : (∀ {FI : Type v} [Fintype FI] [DecidableEq FI]
        {H : Type u} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H],
        WightmanTheory FI H → HKTheory.{u, u}),
      ∀ {FI : Type v} [Fintype FI] [DecidableEq FI]
        {H : Type u} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
        (qft : WightmanTheory FI H),
        ∀ Δ : ℝ, qft.hasMassGap Δ → (net qft).hasMassGap Δ :=
  ⟨fun _ => onePointHK.{u}, fun _ Δ hgap => onePoint_hasMassGap Δ hgap.1⟩

/-! ## C. Control in the other direction: a two-point constant net with no gap at any rate.
Without this, the one-point witness could be an artefact of a predicate true of all nets. -/

abbrev Two : Type u := ULift.{u} (Bool → ℂ)

end Lens4

#print axioms Lens4.onePointHK
#print axioms Lens4.onePoint_hasMassGap
#print axioms Lens4.onePoint_hasCausallyCompleteMassGap
#print axioms Lens4.witness_unconditional
#print axioms Lens4.netModel
#print axioms Lens4.gapModel
#print axioms Lens4.pair_satisfiable
