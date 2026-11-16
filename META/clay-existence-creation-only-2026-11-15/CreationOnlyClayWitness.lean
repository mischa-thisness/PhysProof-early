import PhysProof.Physics.QFT.HKClustering.WightmanFreeRealization
import PhysProof.Targets.YangMillsMassGap
import PhysProof.Algebra.LieGroup.SOConnectivity
import PhysProof.Util.AssertPureKernel
import PhysProof.Util.AssertNotAxiom
import Mathlib.Util.AssertNoSorry

/-!
# A creation-only field inhabits the type of `constructive_yang_mills_existence_axiom`

META evidence (session 1061), not a module of the build. It changes no in-tree statement and
retires nothing. It compiles the witness that the s919 axiom sweep argued but did not compile
(`META/s919-scope/axiom-sweep/qft-axioms/NOTES.md` §9).

**The construction.** `creationOnlyField FI m hm : WightmanTheory FI (ScalarFockSpace m hm)` keeps
every non-field datum of the pure-kernel free scalar theory `WightmanTie.freeWightman` (Hilbert
space, finite-particle domain, vacuum, the second-quantised Poincaré representation, the
energy-momentum operators and both spectral measures) and replaces the Segal field
`a(f̃) + a†(f̃)` by the bare creation operator `φ_α(f) := a†(f̃)`, `f̃ = massShellRestriction m hm f`,
for every index `α`. `spinRep` is the Kronecker delta. The stored fields hold for these reasons:

* locality: creation operators commute on the finite-particle domain (`creation_comm`), for every
  pair of test functions, spacelike or not;
* covariance: `Γ(U) a†(u) = a†(U u) Γ(U)` (`secondQuantization_creation`) with the public
  identification `freeWightman_rep_eq` and `poincareOneParticle_restriction`;
* the spectral fields and the gap are the free field's, so `hasMassGap Δ ↔ 0 < Δ ≤ 2πm`.

**What is proved (all pure kernel unless stated).**

* `creationOnlyField_isNontrivial` (`[Nonempty FI]`): `a†(f̃)Ω` is not a multiple of `Ω`.
* `creationOnlyField_vacuum_inner_field`: `⟨Ω, φ_α(f) x⟩ = 0` for every domain vector `x`, so every
  Wightman function with at least one field vanishes (`creationOnlyField_smearedWightmanFunction_cons`),
  in particular the two-point function (`creationOnlyField_twoPoint_zero`).
* `existsVanishingTwoPointTheory G`: the s919 hypothesis, discharged at `FI = yangMillsFieldContent G`.
* `constructive_yang_mills_existence_axiom_type_inhabited :
  type_of% @PhysProof.constructive_yang_mills_existence_axiom.{u}` — the axiom's exact type, proved
  without the axiom. Its closure is the kernel three plus `PhysProof.compact_simple_classification`,
  which enters through `lieDim` in the statement's own field-index type (the axiom's type names it
  too) and through `lieDim_pos`. The same term proves the type of the in-tree headline
  `yang_mills_existence_and_mass_gap_unconditional`, whose in-tree proof uses the axiom.
* The hermiticity hole is load-bearing. `FieldsSymmetric qft` (a predicate defined HERE, not a field
  of `WightmanTheory`, and not proposed as one) says `⟨φ_α(f)x, y⟩ = ⟨x, φ_α(f)y⟩` on the domain.
  The free Segal field satisfies it (`freeWightman_fieldsSymmetric`); the creation-only field does not
  (`creationOnlyField_not_fieldsSymmetric`). Every symmetric nontrivial theory violates the
  `schwingerDysonCondition` for the identity operator (`not_schwingerDyson_id_of_symmetric`), and the
  action `S(ψ) = 1 + ½∫ψ²` is admissible with `IsEulerLagrangeOpOf S id`
  (`isEulerLagrangeOpOf_quadAction`). Hence the axiom's conclusion with a `FieldsSymmetric` conjunct
  added is false (`hermitian_clay_type_false`, at universe 0, using the in-tree compact simple
  group `SO(5)`), and the actual free field fails the classical-limit clause at that input
  (`freeWightman_not_hasClassicalLimit_quadAction`) where the creation-only field passes.

**What is not proved or claimed.** Nothing here is about Yang–Mills: the witness is a free
non-hermitian field on a group-independent index type. `spinRep` is the Kronecker delta, which the
type does not require to be a representation of `SL(2,ℂ)` on the gauge-field indices. `WightmanTheory`
has no field for linearity or tempered continuity of `f ↦ φ(f)`, none for cyclicity of `Ω`, and none
for hermiticity; nothing here adds one. The refutation of the hermitian variant is at one admissible
input (`S = 1 + ½∫ψ²`, `D = id`) and universe 0; it is the compiled form of s919's forward warning,
shifted by `1` so that `hNontrivial` holds at `ψ = 0`. The reduction `clay_of_vanishing_twoPoint` is a
re-checked port of `S919QFT.clay_of_vanishing_twoPoint` against the current `hasClassicalLimit` and
`schwingerDysonCondition` (WightmanAxioms.lean:1054, :961).
-/

noncomputable section

namespace ClayCreationOnly

open PhysProof PhysProof.WightmanTie MeasureTheory

/-! ## The creation-only field -/

section Construction

variable (FI : Type*) [Fintype FI] [DecidableEq FI] (m : ℝ) (hm : 0 < m)

/-- **The creation-only free field.** All non-field data are `freeWightman`'s; the field is the
creation operator `φ_α(f) = a†(f̃)` on the finite-particle domain, the same for every index; the
spin matrix is the Kronecker delta. No field of `WightmanTheory` asks `φ_α(f)` to be symmetric, so
nothing excludes this field. -/
def creationOnlyField : WightmanTheory FI (ScalarFockSpace m hm) where
  separable := (freeWightman m hm).separable
  commonDomain := scalarFPDomain m hm
  domain_dense := (freeWightman m hm).domain_dense
  vacuum := (freeWightman m hm).vacuum
  vacuum_in_domain := (freeWightman m hm).vacuum_in_domain
  vacuum_norm := (freeWightman m hm).vacuum_norm
  poincareRep := (freeWightman m hm).poincareRep
  poincareRep_mul := (freeWightman m hm).poincareRep_mul
  poincareRep_one := (freeWightman m hm).poincareRep_one
  poincareRep_unitary := (freeWightman m hm).poincareRep_unitary
  vacuum_invariant := (freeWightman m hm).vacuum_invariant
  vacuum_unique := (freeWightman m hm).vacuum_unique
  energyMomentumOp := (freeWightman m hm).energyMomentumOp
  momentum_selfAdjoint := (freeWightman m hm).momentum_selfAdjoint
  translations_generated := (freeWightman m hm).translations_generated
  spectralMeasureH := (freeWightman m hm).spectralMeasureH
  jointSpectralMeasure := (freeWightman m hm).jointSpectralMeasure
  spectralCondition := (freeWightman m hm).spectralCondition
  fieldMap := fun _ f =>
    { toFun := fun x =>
        ⟨BoseFockSpace.creation (OneParticleSpace m hm) (massShellRestriction m hm f) x.val,
          BoseFockSpace.creation_mem_finiteParticle _ _ x.2⟩
      map_add' := fun x y =>
        Subtype.ext (BoseFockSpace.creation_add_of_finite _ _ x.2 y.2)
      map_smul' := fun c x =>
        Subtype.ext (BoseFockSpace.creation_smul_of_finite _ c x.2) }
  spinRep := fun _ α β => if α = β then 1 else 0
  poincareRep_domain := (freeWightman m hm).poincareRep_domain
  covariance := fun g α f x => by
    simp only [ite_smul, one_smul, zero_smul, Finset.sum_ite_eq, Finset.mem_univ, ite_true]
    change (freeWightman m hm).poincareRep g
        (BoseFockSpace.creation (OneParticleSpace m hm) (massShellRestriction m hm f) x.val) =
      BoseFockSpace.creation (OneParticleSpace m hm)
        (massShellRestriction m hm (poincareActTestFn g f))
        ((freeWightman m hm).poincareRep g x.val)
    rw [freeWightman_rep_eq]
    change BoseFockSpace.secondQuantization (OneParticleSpace m hm)
        (FockAntiunitary.poincareOneParticle m hm g)
        (BoseFockSpace.creation (OneParticleSpace m hm) (massShellRestriction m hm f) x.val) =
      BoseFockSpace.creation (OneParticleSpace m hm)
        (massShellRestriction m hm (poincareActTestFn g f))
        (BoseFockSpace.secondQuantization (OneParticleSpace m hm)
          (FockAntiunitary.poincareOneParticle m hm g) x.val)
    rw [BoseFockSpace.secondQuantization_creation _ _ _ x.2,
      FockAntiunitary.poincareOneParticle_restriction]
  locality := fun _ _ _ _ _ x =>
    Subtype.ext (BoseFockSpace.creation_comm _ _ x.2)

end Construction

/-! ## Its properties -/

section Properties

variable {FI : Type*} [Fintype FI] [DecidableEq FI] (m : ℝ) (hm : 0 < m)

theorem creationOnlyField_fieldMap_apply (α : FI) (f : SchwartzSpace4)
    (x : (creationOnlyField FI m hm).commonDomain) :
    ((creationOnlyField FI m hm).fieldMap α f x : ScalarFockSpace m hm) =
      BoseFockSpace.creation (OneParticleSpace m hm) (massShellRestriction m hm f) x.val :=
  rfl

theorem creationOnlyField_vacuum :
    (creationOnlyField FI m hm).vacuum = BoseFockSpace.vacuum (OneParticleSpace m hm) :=
  rfl

/-- **The vacuum never sees the field.** `⟨Ω, a†(u) x⟩ = ⟨a(u)Ω, x⟩ = 0` for every domain vector. -/
theorem creationOnlyField_vacuum_inner_field (α : FI) (f : SchwartzSpace4)
    (x : (creationOnlyField FI m hm).commonDomain) :
    @inner ℂ (ScalarFockSpace m hm) _ (creationOnlyField FI m hm).vacuum
      ((creationOnlyField FI m hm).fieldMap α f x : ScalarFockSpace m hm) = 0 :=
  BoseFockSpace.vacuum_inner_creation _ x.2

/-- **The two-point function vanishes**, for every pair of indices and test functions. -/
theorem creationOnlyField_twoPoint_zero (α β : FI) (f g : SchwartzSpace4) :
    @inner ℂ (ScalarFockSpace m hm) _ (creationOnlyField FI m hm).vacuum
      ((creationOnlyField FI m hm).fieldMap α f
        ((creationOnlyField FI m hm).fieldMap β g
          ⟨(creationOnlyField FI m hm).vacuum,
            (creationOnlyField FI m hm).vacuum_in_domain⟩) : ScalarFockSpace m hm) = 0 :=
  creationOnlyField_vacuum_inner_field m hm α f _

/-- **Every Wightman function with at least one field vanishes.** -/
theorem creationOnlyField_smearedWightmanFunction_cons (α : FI) (f : SchwartzSpace4)
    (ops : List (FI × SchwartzSpace4)) :
    smearedWightmanFunction (creationOnlyField FI m hm) ((α, f) :: ops) = 0 :=
  creationOnlyField_vacuum_inner_field m hm α f _

/-- The gap set is the free field's, `(0, 2πm]` (the spectral data are copied, by `Iff.rfl` up to
the free-field normalisation theorem). -/
theorem creationOnlyField_hasMassGap_iff {Δ : ℝ} :
    (creationOnlyField FI m hm).hasMassGap Δ ↔ 0 < Δ ∧ Δ ≤ 2 * Real.pi * m :=
  freeWightman_hasMassGap_iff m hm

theorem creationOnlyField_hasMassGap :
    (creationOnlyField FI m hm).hasMassGap (2 * Real.pi * m) :=
  freeWightman_hasMassGap m hm

set_option backward.isDefEq.respectTransparency false in
/-- **Nontrivial** whenever there is a field index: `a†(f̃)Ω ≠ 0` and `⟨Ω, a†(f̃)Ω⟩ = 0`, so it is not
a multiple of `Ω`. -/
theorem creationOnlyField_isNontrivial [Nonempty FI] :
    (creationOnlyField FI m hm).isNontrivial := by
  obtain ⟨f, hf⟩ := massShellRestriction_nonzero m hm
  refine ⟨Classical.arbitrary FI, f, ?_⟩
  intro _
  rintro ⟨c, hc⟩
  have heq : BoseFockSpace.creation (OneParticleSpace m hm) (massShellRestriction m hm f)
      (BoseFockSpace.vacuum (OneParticleSpace m hm)) =
      c • BoseFockSpace.vacuum (OneParticleSpace m hm) := Subtype.ext_iff.mp hc
  have h1 := BoseFockSpace.vacuum_inner_creation (massShellRestriction m hm f)
    (BoseFockSpace.vacuum_hasFiniteParticles (h := OneParticleSpace m hm))
  rw [heq, inner_smul_right, BoseFockSpace.vacuum_inner_self, mul_one] at h1
  rw [h1, zero_smul] at heq
  exact BoseFockSpace.DomainEscaper.creation_vacuum_ne_zero _ hf heq

/-- Negative control for the `[Nonempty FI]` binder: with no field index there is nothing to be
nontrivial. -/
theorem creationOnlyField_not_isNontrivial_of_isEmpty [IsEmpty FI] :
    ¬ (creationOnlyField FI m hm).isNontrivial := by
  rintro ⟨α, _⟩
  exact isEmptyElim α

end Properties

/-! ## Hermiticity: the predicate the type lacks -/

section Hermiticity

variable {FI : Type*} [Fintype FI] [DecidableEq FI]
  {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- Symmetry of every field operator on the domain, `⟨φ_α(f)x, y⟩ = ⟨x, φ_α(f)y⟩` (test functions
are real, so this is hermiticity). Defined in this file only; `WightmanTheory` has no such field. -/
def FieldsSymmetric (qft : WightmanTheory FI H) : Prop :=
  ∀ (α : FI) (f : SchwartzSpace4) (x y : qft.commonDomain),
    @inner ℂ H _ (qft.fieldMap α f x : H) (y : H) =
      @inner ℂ H _ (x : H) (qft.fieldMap α f y : H)

/-- With symmetric fields, nontriviality forces a nonzero diagonal two-point function:
`⟨Ω, φ(f)φ(f)Ω⟩ = ‖φ(f)Ω‖²`. -/
theorem exists_twoPoint_ne_zero (qft : WightmanTheory FI H) (hsym : FieldsSymmetric qft)
    (hnt : qft.isNontrivial) :
    ∃ (α : FI) (f : SchwartzSpace4),
      @inner ℂ H _ qft.vacuum
        (qft.fieldMap α f (qft.fieldMap α f ⟨qft.vacuum, qft.vacuum_in_domain⟩) : H) ≠ 0 := by
  obtain ⟨α, f, hf⟩ := hnt
  refine ⟨α, f, fun h0 => hf ⟨0, ?_⟩⟩
  have h := hsym α f ⟨qft.vacuum, qft.vacuum_in_domain⟩
    (qft.fieldMap α f ⟨qft.vacuum, qft.vacuum_in_domain⟩)
  have h2 : (qft.fieldMap α f ⟨qft.vacuum, qft.vacuum_in_domain⟩ : H) = 0 :=
    inner_self_eq_zero.mp (h.trans h0)
  apply Subtype.ext
  rw [h2]
  simp

/-- The identity map, read as an Euler–Lagrange operator. -/
def idOp : (MinkowskiSpace → ℝ) → MinkowskiSpace → ℝ := fun φ x => φ x

/-- **A symmetric nontrivial theory violates the field equation of `D = id`.** The pinned `Df` is
`f`, and the condition would make the diagonal two-point function vanish. -/
theorem not_schwingerDyson_id_of_symmetric (qft : WightmanTheory FI H)
    (hsym : FieldsSymmetric qft) (hnt : qft.isNontrivial) :
    ¬ schwingerDysonCondition qft idOp := by
  intro hsd
  obtain ⟨α, f, hne⟩ := exists_twoPoint_ne_zero qft hsym hnt
  obtain ⟨Df, hpin, hzero⟩ := hsd α f f
  have hDf : Df = f := by
    ext x
    rw [hpin x]
    simp only [idOp, Equiv.symm_apply_apply]
  subst hDf
  exact hne hzero

end Hermiticity

section HermiticityInstances

variable {FI : Type*} [Fintype FI] [DecidableEq FI] (m : ℝ) (hm : 0 < m)

/-- Positive control for the predicate: the actual free (Segal) field is symmetric. -/
theorem freeWightman_fieldsSymmetric : FieldsSymmetric (freeWightman m hm) :=
  fun _ f x y => BoseFockSpace.segalField_symmetric (massShellRestriction m hm f) x.2 y.2

/-- **The creation-only field is not symmetric** (any nonempty index type). -/
theorem creationOnlyField_not_fieldsSymmetric [Nonempty FI] :
    ¬ FieldsSymmetric (creationOnlyField FI m hm) := by
  intro hsym
  obtain ⟨α, f, hne⟩ := exists_twoPoint_ne_zero _ hsym (creationOnlyField_isNontrivial m hm)
  exact hne (creationOnlyField_twoPoint_zero m hm α α f f)

/-- Negative control for the vanishing hypothesis of the s919 reduction: the actual free field's
diagonal two-point function does not vanish identically. -/
theorem freeWightman_twoPoint_not_identically_zero :
    ∃ (α : Unit) (f : SchwartzSpace4),
      @inner ℂ (ScalarFockSpace m hm) _ (freeWightman m hm).vacuum
        ((freeWightman m hm).fieldMap α f ((freeWightman m hm).fieldMap α f
          ⟨(freeWightman m hm).vacuum, (freeWightman m hm).vacuum_in_domain⟩) :
            ScalarFockSpace m hm) ≠ 0 :=
  exists_twoPoint_ne_zero _ (freeWightman_fieldsSymmetric m hm) (freeWightman_isNontrivial m hm)

end HermiticityInstances

/-! ## An admissible action whose field equation the free field cannot meet -/

section QuadAction

/-- `S(ψ) = 1 + ½ ∫ ψ²`. The `1` makes `S 0 ≠ 0`; the integral is Mathlib's Bochner integral, which
is `0` on non-integrable `ψ²`, so `S ≥ 1` everywhere. -/
def quadAction (ψ : MinkowskiSpace → ℝ) : ℝ :=
  1 + (1 / 2 : ℝ) * ∫ x : EuclideanSpace ℝ (Fin 4), (ψ (WithLp.equiv 2 (Fin 4 → ℝ) x)) ^ 2

theorem integrable_schwartz_mul (φ h : SchwartzSpace4) :
    Integrable (fun x : EuclideanSpace ℝ (Fin 4) => φ x * h x) :=
  h.integrable.bdd_mul φ.continuous.aestronglyMeasurable
    (Filter.Eventually.of_forall fun x => SchwartzMap.norm_le_seminorm ℝ φ x)

theorem quadAction_line (φ h : SchwartzSpace4) (t : ℝ) :
    quadAction (fun x => φ ((WithLp.equiv 2 (Fin 4 → ℝ)).symm x) +
        t * h ((WithLp.equiv 2 (Fin 4 → ℝ)).symm x)) =
      1 + (1 / 2 : ℝ) * ((∫ x, φ x * φ x) + 2 * t * (∫ x, φ x * h x) +
        t ^ 2 * (∫ x, h x * h x)) := by
  unfold quadAction
  congr 2
  have e1 : ∀ x : EuclideanSpace ℝ (Fin 4),
      (φ ((WithLp.equiv 2 (Fin 4 → ℝ)).symm (WithLp.equiv 2 (Fin 4 → ℝ) x)) +
        t * h ((WithLp.equiv 2 (Fin 4 → ℝ)).symm (WithLp.equiv 2 (Fin 4 → ℝ) x))) ^ 2 =
      φ x * φ x + (2 * t) * (φ x * h x) + t ^ 2 * (h x * h x) := by
    intro x
    simp only [Equiv.symm_apply_apply]
    ring
  simp_rw [e1]
  have i1 := integrable_schwartz_mul φ φ
  have i2 := integrable_schwartz_mul φ h
  have i3 := integrable_schwartz_mul h h
  have hA : (∫ x, (φ x * φ x + 2 * t * (φ x * h x) + t ^ 2 * (h x * h x))) =
      (∫ x, (φ x * φ x + 2 * t * (φ x * h x))) + ∫ x, t ^ 2 * (h x * h x) :=
    integral_add (i1.add (i2.const_mul _)) (i3.const_mul _)
  have hB : (∫ x, (φ x * φ x + 2 * t * (φ x * h x))) =
      (∫ x, φ x * φ x) + ∫ x, 2 * t * (φ x * h x) :=
    integral_add i1 (i2.const_mul _)
  rw [hA, hB, integral_const_mul, integral_const_mul]

theorem hasDerivAt_quadratic (A B C : ℝ) :
    HasDerivAt (fun t : ℝ => 1 + (1 / 2 : ℝ) * (A + 2 * t * B + t ^ 2 * C)) B 0 := by
  have h1 : HasDerivAt (fun t : ℝ => 2 * t * B) (2 * 1 * B) 0 :=
    ((hasDerivAt_id (0 : ℝ)).const_mul 2).mul_const B
  have h2 : HasDerivAt (fun t : ℝ => t ^ 2 * C) ((2 : ℕ) * (0 : ℝ) ^ (2 - 1) * C) 0 :=
    (hasDerivAt_pow 2 (0 : ℝ)).mul_const C
  have h3 := (((h1.const_add A).add h2).const_mul (1 / 2 : ℝ)).const_add 1
  convert h3 using 1
  ring

/-- **`id` is the Euler–Lagrange operator of `S = 1 + ½∫ψ²`** in the sense of the Clay axiom's
hypothesis `hEL`: first variation `∫ φ h` along Schwartz directions, Schwartz preserving. -/
theorem isEulerLagrangeOpOf_quadAction : IsEulerLagrangeOpOf quadAction idOp := by
  refine ⟨fun φ h => ?_, fun f => ⟨f, fun x => by simp only [idOp, Equiv.symm_apply_apply]⟩⟩
  have hfun : (fun t : ℝ => quadAction (fun x => φ ((WithLp.equiv 2 (Fin 4 → ℝ)).symm x) +
        t * h ((WithLp.equiv 2 (Fin 4 → ℝ)).symm x))) =
      fun t => 1 + (1 / 2 : ℝ) * ((∫ x, φ x * φ x) + 2 * t * (∫ x, φ x * h x) +
        t ^ 2 * (∫ x, h x * h x)) := funext (quadAction_line φ h)
  rw [hfun]
  simp only [idOp, Equiv.symm_apply_apply]
  exact hasDerivAt_quadratic _ _ _

theorem quadAction_ge_one (ψ : MinkowskiSpace → ℝ) : 1 ≤ quadAction ψ := by
  unfold quadAction
  have : 0 ≤ ∫ x : EuclideanSpace ℝ (Fin 4), (ψ (WithLp.equiv 2 (Fin 4 → ℝ) x)) ^ 2 :=
    integral_nonneg fun x => sq_nonneg _
  linarith

theorem quadAction_zero : quadAction 0 = 1 := by
  simp [quadAction]

theorem quadAction_boundedBelow : ∃ C : ℝ, ∀ φ : MinkowskiSpace → ℝ, quadAction φ ≥ C :=
  ⟨1, quadAction_ge_one⟩

theorem quadAction_minimizer :
    ∃ φ₀ : MinkowskiSpace → ℝ, ∀ φ : MinkowskiSpace → ℝ, quadAction φ₀ ≤ quadAction φ :=
  ⟨0, fun φ => quadAction_zero ▸ quadAction_ge_one φ⟩

theorem quadAction_nontrivial : ∃ φ : MinkowskiSpace → ℝ, quadAction φ ≠ 0 :=
  ⟨0, by rw [quadAction_zero]; exact one_ne_zero⟩

/-- **No symmetric theory meets the axiom's conclusion at `(S, D) = (1 + ½∫ψ², id)`**, on any
field-index type. -/
theorem no_symmetric_theory_hasClassicalLimit_quadAction (FI : Type*) [Fintype FI]
    [DecidableEq FI] :
    ¬ ∃ (H : Type) (_ : NormedAddCommGroup H) (_ : InnerProductSpace ℂ H) (_ : CompleteSpace H)
      (qft : WightmanTheory FI H),
      FieldsSymmetric qft ∧ qft.isNontrivial ∧ (∃ Δ : ℝ, 0 < Δ ∧ qft.hasMassGap Δ) ∧
        qft.hasClassicalLimit quadAction idOp := by
  rintro ⟨H, _, _, _, qft, hsym, hnt, -, hcl⟩
  exact not_schwingerDyson_id_of_symmetric qft hsym hnt hcl.2.2.2

/-- The actual free field fails the classical-limit clause at this admissible input. -/
theorem freeWightman_not_hasClassicalLimit_quadAction (m : ℝ) (hm : 0 < m) :
    ¬ (freeWightman m hm).hasClassicalLimit quadAction idOp := fun h =>
  not_schwingerDyson_id_of_symmetric _ (freeWightman_fieldsSymmetric m hm)
    (freeWightman_isNontrivial m hm) h.2.2.2

end QuadAction

/-! ## The s919 reduction, re-anchored, and its discharge -/

section Clay

universe u

/-- A nontrivial gapped Wightman theory on the Yang–Mills field content whose diagonal two-point
function vanishes identically (s919, `ClayInputsDecorative.lean:38`, restated verbatim). -/
def ExistsVanishingTwoPointTheory (G : Type u) [TopologicalSpace G] [Group G]
    [CompactSimpleLieGroup G] : Prop :=
  ∃ (H : Type) (_ : NormedAddCommGroup H) (_ : InnerProductSpace ℂ H)
    (_ : CompleteSpace H) (qft : WightmanTheory (yangMillsFieldContent G) H),
    qft.isNontrivial ∧ (∃ Δ : ℝ, 0 < Δ ∧ qft.hasMassGap Δ) ∧
    ∀ (i : yangMillsFieldContent G) (f g : SchwartzSpace4),
      @inner ℂ H _ qft.vacuum
        (qft.fieldMap i f (qft.fieldMap i g ⟨qft.vacuum, qft.vacuum_in_domain⟩) : H) = 0

/-- **The s919 reduction, re-checked against the current definitions.** The first three
`hasClassicalLimit` conjuncts are the hypotheses verbatim; the homogeneous Schwinger–Dyson conjunct
reads the two-point function only at `(Df, g)`, with `Df` supplied by `hEL.2`. -/
theorem clay_of_vanishing_twoPoint (G : Type u) [TopologicalSpace G] [Group G]
    [CompactSimpleLieGroup G] (hex : ExistsVanishingTwoPointTheory G)
    (classicalAction : (MinkowskiSpace → ℝ) → ℝ)
    (eulerLagrangeOp : (MinkowskiSpace → ℝ) → MinkowskiSpace → ℝ)
    (hEL : IsEulerLagrangeOpOf classicalAction eulerLagrangeOp)
    (hBoundedBelow : ∃ C : ℝ, ∀ φ : MinkowskiSpace → ℝ, classicalAction φ ≥ C)
    (hMinimizer : ∃ φ₀ : MinkowskiSpace → ℝ,
      ∀ φ : MinkowskiSpace → ℝ, classicalAction φ₀ ≤ classicalAction φ)
    (hNontrivial : ∃ φ : MinkowskiSpace → ℝ, classicalAction φ ≠ 0) :
    ∃ (H_space : Type)
      (_ : NormedAddCommGroup H_space)
      (_ : InnerProductSpace ℂ H_space)
      (_ : CompleteSpace H_space)
      (qft : WightmanTheory (yangMillsFieldContent G) H_space),
      qft.isNontrivial ∧
      (∃ Δ : ℝ, 0 < Δ ∧ qft.hasMassGap Δ) ∧
      qft.hasClassicalLimit classicalAction eulerLagrangeOp := by
  obtain ⟨H, i1, i2, i3, qft, hnt, hgap, hW⟩ := hex
  refine ⟨H, i1, i2, i3, qft, hnt, hgap, hBoundedBelow, hMinimizer, hNontrivial, ?_⟩
  dsimp only [schwingerDysonCondition]
  intro i f g
  obtain ⟨Df, hDf⟩ := hEL.2 f
  exact ⟨Df, hDf, hW i Df g⟩

/-- The Yang–Mills field-index type is inhabited: `lieDim G > 0`. This is where
`compact_simple_classification` enters a proof (it is already in the type, through `lieDim`). -/
theorem yangMillsFieldContent_nonempty (G : Type u) [TopologicalSpace G] [Group G]
    [CompactSimpleLieGroup G] : Nonempty (yangMillsFieldContent G) :=
  show Nonempty (Fin 4 × Fin (lieDim G)) from ⟨((0 : Fin 4), ⟨0, lieDim_pos G⟩)⟩

/-- **The s919 hypothesis holds**: the creation-only field at mass `1`, on `yangMillsFieldContent G`. -/
theorem existsVanishingTwoPointTheory (G : Type u) [TopologicalSpace G] [Group G]
    [CompactSimpleLieGroup G] : ExistsVanishingTwoPointTheory G := by
  have := yangMillsFieldContent_nonempty G
  exact ⟨ScalarFockSpace 1 one_pos, inferInstance, inferInstance, inferInstance,
    creationOnlyField (yangMillsFieldContent G) 1 one_pos,
    creationOnlyField_isNontrivial 1 one_pos,
    ⟨2 * Real.pi * 1, by positivity, creationOnlyField_hasMassGap 1 one_pos⟩,
    fun i f g => creationOnlyField_twoPoint_zero 1 one_pos i i f g⟩

/-- **The exact type of `constructive_yang_mills_existence_axiom`, proved without it.** For every
compact simple `G` and every admissible `(S, D, hEL)`, the creation-only free field of mass `1` is the
witness. Closure: kernel three plus `compact_simple_classification` (through `lieDim`, which the
axiom's own type names). -/
theorem constructive_yang_mills_existence_axiom_type_inhabited :
    type_of% @PhysProof.constructive_yang_mills_existence_axiom.{u} :=
  fun G _ _ _ S D hEL hB hM hN =>
    clay_of_vanishing_twoPoint G (existsVanishingTwoPointTheory G) S D hEL hB hM hN

/-- The in-tree headline's statement is the same type; its in-tree proof uses the axiom, this one
does not. -/
example : type_of% @PhysProof.yang_mills_existence_and_mass_gap_unconditional.{u} :=
  constructive_yang_mills_existence_axiom_type_inhabited.{u}

/-- Non-vacuity of the hypotheses (s919 control): the constant action `1` with operator `0`. -/
example : IsEulerLagrangeOpOf (fun _ => (1 : ℝ)) (fun _ _ => 0) ∧
    (∃ C : ℝ, ∀ φ : MinkowskiSpace → ℝ, (fun _ => (1 : ℝ)) φ ≥ C) ∧
    (∃ φ₀ : MinkowskiSpace → ℝ, ∀ φ : MinkowskiSpace → ℝ,
      (fun _ => (1 : ℝ)) φ₀ ≤ (fun _ => (1 : ℝ)) φ) ∧
    (∃ φ : MinkowskiSpace → ℝ, (fun _ => (1 : ℝ)) φ ≠ 0) :=
  ⟨isEulerLagrangeOpOf_const 1, ⟨1, fun _ => le_rfl⟩, ⟨0, fun _ => le_rfl⟩,
   ⟨0, one_ne_zero⟩⟩

end Clay

/-! ## Concrete instances at `SO(5)` -/

section SO5

attribute [local instance] PhysProof.SO5_is_compact_simple

/-- The axiom's conclusion at the in-tree compact simple group `SO(5)` and the non-constant
admissible action `1 + ½∫ψ²` with `D = id`: met by the creation-only field. -/
theorem clay_conclusion_SO5_quadAction :
    ∃ (H : Type) (_ : NormedAddCommGroup H) (_ : InnerProductSpace ℂ H) (_ : CompleteSpace H)
      (qft : WightmanTheory (yangMillsFieldContent (SpecialOrthogonalGroup 5)) H),
      qft.isNontrivial ∧ (∃ Δ : ℝ, 0 < Δ ∧ qft.hasMassGap Δ) ∧
        qft.hasClassicalLimit quadAction idOp :=
  constructive_yang_mills_existence_axiom_type_inhabited (SpecialOrthogonalGroup 5) quadAction idOp
    isEulerLagrangeOpOf_quadAction quadAction_boundedBelow quadAction_minimizer
    quadAction_nontrivial

/-- **The axiom's type with a hermiticity conjunct is false** (universe 0): at `G = SO(5)`,
`S = 1 + ½∫ψ²`, `D = id`, no symmetric theory satisfies it. So the axiom's present truth rests on
`WightmanTheory` having no hermiticity field. -/
theorem hermitian_clay_type_false :
    ¬ (∀ (G : Type) [TopologicalSpace G] [Group G] [CompactSimpleLieGroup G]
        (S : (MinkowskiSpace → ℝ) → ℝ) (D : (MinkowskiSpace → ℝ) → MinkowskiSpace → ℝ),
        IsEulerLagrangeOpOf S D → (∃ C : ℝ, ∀ φ : MinkowskiSpace → ℝ, S φ ≥ C) →
        (∃ φ₀ : MinkowskiSpace → ℝ, ∀ φ : MinkowskiSpace → ℝ, S φ₀ ≤ S φ) →
        (∃ φ : MinkowskiSpace → ℝ, S φ ≠ 0) →
        ∃ (H : Type) (_ : NormedAddCommGroup H) (_ : InnerProductSpace ℂ H) (_ : CompleteSpace H)
          (qft : WightmanTheory (yangMillsFieldContent G) H),
          FieldsSymmetric qft ∧ qft.isNontrivial ∧ (∃ Δ : ℝ, 0 < Δ ∧ qft.hasMassGap Δ) ∧
            qft.hasClassicalLimit S D) := fun hall =>
  no_symmetric_theory_hasClassicalLimit_quadAction (yangMillsFieldContent (SpecialOrthogonalGroup 5))
    (hall (SpecialOrthogonalGroup 5) quadAction idOp isEulerLagrangeOpOf_quadAction
      quadAction_boundedBelow quadAction_minimizer quadAction_nontrivial)

end SO5

/-! ## Inline checks and concrete instances -/

#check @creationOnlyField
#check (creationOnlyField Unit 1 one_pos : WightmanTheory Unit (ScalarFockSpace 1 one_pos))
#check @constructive_yang_mills_existence_axiom_type_inhabited

example : (creationOnlyField Unit 1 one_pos).isNontrivial :=
  creationOnlyField_isNontrivial 1 one_pos

example : (creationOnlyField (Fin 4 × Fin 3) 1 one_pos).hasMassGap (2 * Real.pi) := by
  simpa using creationOnlyField_hasMassGap (FI := Fin 4 × Fin 3) 1 one_pos

/-- Control: the copied gap is sharp, so the spectral data are not vacuous: no gap above `2πm`. -/
example : ¬ (creationOnlyField Unit 1 one_pos).hasMassGap (3 * Real.pi) := by
  rw [creationOnlyField_hasMassGap_iff]
  rintro ⟨-, h⟩
  nlinarith [Real.pi_pos]

example : ¬ (creationOnlyField Empty 1 one_pos).isNontrivial :=
  creationOnlyField_not_isNontrivial_of_isEmpty 1 one_pos

example : ¬ FieldsSymmetric (creationOnlyField Unit 1 one_pos) :=
  creationOnlyField_not_fieldsSymmetric 1 one_pos

end ClayCreationOnly

/-! ## Kernel evidence -/

#print axioms ClayCreationOnly.creationOnlyField
#print axioms ClayCreationOnly.creationOnlyField_isNontrivial
#print axioms ClayCreationOnly.creationOnlyField_hasMassGap
#print axioms ClayCreationOnly.creationOnlyField_hasMassGap_iff
#print axioms ClayCreationOnly.creationOnlyField_vacuum_inner_field
#print axioms ClayCreationOnly.creationOnlyField_twoPoint_zero
#print axioms ClayCreationOnly.creationOnlyField_smearedWightmanFunction_cons
#print axioms ClayCreationOnly.creationOnlyField_not_isNontrivial_of_isEmpty
#print axioms ClayCreationOnly.exists_twoPoint_ne_zero
#print axioms ClayCreationOnly.not_schwingerDyson_id_of_symmetric
#print axioms ClayCreationOnly.freeWightman_fieldsSymmetric
#print axioms ClayCreationOnly.creationOnlyField_not_fieldsSymmetric
#print axioms ClayCreationOnly.freeWightman_twoPoint_not_identically_zero
#print axioms ClayCreationOnly.isEulerLagrangeOpOf_quadAction
#print axioms ClayCreationOnly.quadAction_boundedBelow
#print axioms ClayCreationOnly.quadAction_minimizer
#print axioms ClayCreationOnly.quadAction_nontrivial
#print axioms ClayCreationOnly.no_symmetric_theory_hasClassicalLimit_quadAction
#print axioms ClayCreationOnly.freeWightman_not_hasClassicalLimit_quadAction
#print axioms ClayCreationOnly.clay_of_vanishing_twoPoint
#print axioms ClayCreationOnly.yangMillsFieldContent_nonempty
#print axioms ClayCreationOnly.existsVanishingTwoPointTheory
#print axioms ClayCreationOnly.constructive_yang_mills_existence_axiom_type_inhabited
#print axioms ClayCreationOnly.clay_conclusion_SO5_quadAction
#print axioms ClayCreationOnly.hermitian_clay_type_false
#print axioms PhysProof.yang_mills_existence_and_mass_gap_unconditional

assert_pure_kernel ClayCreationOnly.creationOnlyField
assert_pure_kernel ClayCreationOnly.creationOnlyField_isNontrivial
assert_pure_kernel ClayCreationOnly.creationOnlyField_hasMassGap
assert_pure_kernel ClayCreationOnly.creationOnlyField_hasMassGap_iff
assert_pure_kernel ClayCreationOnly.creationOnlyField_vacuum_inner_field
assert_pure_kernel ClayCreationOnly.creationOnlyField_twoPoint_zero
assert_pure_kernel ClayCreationOnly.creationOnlyField_smearedWightmanFunction_cons
assert_pure_kernel ClayCreationOnly.creationOnlyField_not_isNontrivial_of_isEmpty
assert_pure_kernel ClayCreationOnly.exists_twoPoint_ne_zero
assert_pure_kernel ClayCreationOnly.not_schwingerDyson_id_of_symmetric
assert_pure_kernel ClayCreationOnly.freeWightman_fieldsSymmetric
assert_pure_kernel ClayCreationOnly.creationOnlyField_not_fieldsSymmetric
assert_pure_kernel ClayCreationOnly.freeWightman_twoPoint_not_identically_zero
assert_pure_kernel ClayCreationOnly.isEulerLagrangeOpOf_quadAction
assert_pure_kernel ClayCreationOnly.quadAction_boundedBelow
assert_pure_kernel ClayCreationOnly.quadAction_minimizer
assert_pure_kernel ClayCreationOnly.quadAction_nontrivial
assert_pure_kernel ClayCreationOnly.no_symmetric_theory_hasClassicalLimit_quadAction
assert_pure_kernel ClayCreationOnly.freeWightman_not_hasClassicalLimit_quadAction

-- The Yang–Mills-indexed declarations carry `compact_simple_classification` through `lieDim`
-- (as the axiom's own type does), so they are pinned against the Clay axiom and against `sorry`.
assert_no_sorry ClayCreationOnly.clay_of_vanishing_twoPoint
assert_no_sorry ClayCreationOnly.existsVanishingTwoPointTheory
assert_no_sorry ClayCreationOnly.constructive_yang_mills_existence_axiom_type_inhabited
assert_no_sorry ClayCreationOnly.clay_conclusion_SO5_quadAction
assert_no_sorry ClayCreationOnly.hermitian_clay_type_false
assert_not_axiom ClayCreationOnly.constructive_yang_mills_existence_axiom_type_inhabited uses
  PhysProof.constructive_yang_mills_existence_axiom
assert_not_axiom ClayCreationOnly.clay_conclusion_SO5_quadAction uses
  PhysProof.constructive_yang_mills_existence_axiom
assert_not_axiom ClayCreationOnly.hermitian_clay_type_false uses
  PhysProof.constructive_yang_mills_existence_axiom
-- Positive control for the pin above: the in-tree headline's proof does use the axiom.
assert_uses_axiom_matching PhysProof.yang_mills_existence_and_mass_gap_unconditional uses
  "PhysProof.constructive_yang_mills_existence_axiom"
