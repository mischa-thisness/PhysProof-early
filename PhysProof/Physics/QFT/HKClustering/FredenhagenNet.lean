import PhysProof.Physics.QFT.HKClustering.FredenhagenFreeNet
import PhysProof.Physics.QFT.HKClustering.FredenhagenBounded
import PhysProof.Physics.QFT.HKClustering.FredenhagenControls
/-!
# Net-level transfer with an explicit tie between net, vacuum and representation

`HKTheory.spectralCondition` is only time invariance of the state, and the record has no Hilbert space.
So the abstract theorem cannot be applied to a bare `HKTheory`. `GappedRepresentation` states the tie
that the review's stage C asks for: a representation of the global algebra, a vector giving the state,
and a PVM whose group implements time translation. The free net has one. The commutative two-point
net has none, for any mass.
-/

noncomputable section
open Set

namespace PhysProof.FredenhagenNet
open Fredenhagen FredenhagenFreeNet FreeScalarLocalityBoundaryMatching BoseFockSpace
open FreeScalarVacuumAlgebraNet FockAntiunitary

universe w x v

/-- Conjugating the commutation relation across the unitary group. -/
theorem commute_conj {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (E : BorelPVM H) (t : ℝ) {A B : H →L[ℂ] H}
    (h : Commute A ((E.expOp (-t)).comp (B.comp (E.expOp t)))) :
    Commute ((E.expOp t).comp (A.comp (E.expOp (-t)))) B := by
  have hUU : ∀ (s : ℝ) (y : H), E.expOp s (E.expOp (-s) y) = y := by
    intro s y
    change ((E.expOp s).comp (E.expOp (-s))) y = y
    rw [BorelPVM.expOp_comp, add_neg_cancel, BorelPVM.expOp_zero]
    rfl
  apply ContinuousLinearMap.ext
  intro Ψ
  change E.expOp t (A (E.expOp (-t) (B Ψ))) = B (E.expOp t (A (E.expOp (-t) Ψ)))
  have h1 := congrArg (fun T : H →L[ℂ] H => T (E.expOp (-t) Ψ)) h.eq
  change A (E.expOp (-t) (B (E.expOp t (E.expOp (-t) Ψ)))) =
    E.expOp (-t) (B (E.expOp t (A (E.expOp (-t) Ψ)))) at h1
  rw [hUU t Ψ] at h1
  rw [h1, hUU t]

/-- A representation of the global algebra in which `hk.vacuum` is the vector state of a gapped,
nondegenerate zero eigenvector, and time translation is implemented by the group of the PVM. -/
structure GappedRepresentation (hk : HKTheory.{w, x}) (H : Type v) [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] [CompleteSpace H] where
  pvm : BorelPVM H
  mass : ℝ
  vector : H
  gapped : GappedVacuum pvm mass vector
  rep : hk.net.globalAlgebra →⋆ₐ[ℂ] (H →L[ℂ] H)
  state_eq : ∀ a, hk.vacuum a = inner ℂ vector (rep a vector)
  time_covariant : ∀ (t : ℝ) (a : hk.net.globalAlgebra),
    rep (hk.poincareAction (timeElement t) a) =
      (pvm.expOp t).comp ((rep a).comp (pvm.expOp (-t)))

variable {hk : HKTheory.{w, x}} {H : Type v} [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] [CompleteSpace H]

/-- A time collar gives the commutation premise in any gapped representation. -/
theorem GappedRepresentation.commutes (R : GappedRepresentation hk H) (O V : Set MinkowskiSpace)
    (r : ℝ) (hcollar : ∀ t : ℝ, |t| < r →
      poincareActOnRegion (timeElement t) V ⊆ causalComplement O)
    (a : hk.net.algebra O) (b : hk.net.algebra V) :
    CommutesOnCollar R.pvm r (R.rep (hk.net.embed O a)) (R.rep (hk.net.embed V b)) := by
  intro t ht
  apply commute_conj
  have hc : Commute (hk.net.embed O a) (hk.poincareAction (timeElement (-t)) (hk.net.embed V b)) := by
    obtain ⟨b', hb'⟩ := hk.action_compatible (timeElement (-t)) V b
    rw [hb']
    exact hk.locality O _ (hcollar (-t) (by rwa [abs_neg])) a b'
  have hm := hc.map R.rep
  rw [R.time_covariant, neg_neg] at hm
  exact hm

/-- **Fredenhagen for a net with a gapped representation, lab frame, exact prefactor.** -/
theorem GappedRepresentation.covariance_le (R : GappedRepresentation hk H)
    (O V : Set MinkowskiSpace) {r : ℝ} (hr : 0 < r)
    (hcollar : ∀ t : ℝ, |t| < r →
      poincareActOnRegion (timeElement t) V ⊆ causalComplement O)
    (a : hk.net.algebra O) (b : hk.net.algebra V) :
    ‖hk.vacuum (hk.net.embed O a * hk.net.embed V b) -
        hk.vacuum (hk.net.embed O a) * hk.vacuum (hk.net.embed V b)‖ ≤
      Real.exp (-R.mass * r) * Real.sqrt
        (‖(R.rep (hk.net.embed O a)).adjoint R.vector‖ * ‖R.rep (hk.net.embed V b) R.vector‖ *
          ‖R.rep (hk.net.embed O a) R.vector‖ *
          ‖(R.rep (hk.net.embed V b)).adjoint R.vector‖) := by
  have h := fredenhagen_open R.gapped hr (R.commutes O V r hcollar a b)
  have he : hk.vacuum (hk.net.embed O a * hk.net.embed V b) -
      hk.vacuum (hk.net.embed O a) * hk.vacuum (hk.net.embed V b) =
      covariance R.vector (R.rep (hk.net.embed O a)) (R.rep (hk.net.embed V b)) := by
    rw [R.state_eq, R.state_eq, R.state_eq, map_mul]
    rfl
  rw [he]
  exact h

/-- **The free net has a gapped representation**, with the mass `2 π m`. -/
def freeRepresentation (m : ℝ) (hm : 0 < m) :
    GappedRepresentation (theory m hm) (BoseFockSpace (OneParticleSpace m hm)) where
  pvm := energyPVM m hm
  mass := 2 * Real.pi * m
  vector := vacuum (OneParticleSpace m hm)
  gapped := free_gappedVacuum m hm
  rep := (globalAlgebra m hm).subtype
  state_eq := fun _ => rfl
  time_covariant := by
    intro t (a : globalAlgebra m hm)
    apply ContinuousLinearMap.ext
    intro Ψ
    have hinv : (timeElement t)⁻¹ = timeElement (-t) := (timeElement_neg t).symm
    change poincare m hm (timeElement t)
        ((a : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)
          (poincare m hm (timeElement t)⁻¹ Ψ)) =
      (energyPVM m hm).expOp t ((a : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)
        ((energyPVM m hm).expOp (-t) Ψ))
    rw [hinv, expOp_eq_poincare, expOp_eq_poincare]
    rfl

/-! ## Negated control: the two-point net of the review (`audit/L4Control.lean`). -/

abbrev Two : Type := Bool → ℂ

def twoNet : LocalAlgebraNet.{0, 0} where
  algebra := fun _ => Two
  algebraInst := fun _ => inferInstance
  inclusion := fun _ _ _ => StarAlgHom.id ℂ Two
  globalAlgebra := Two
  globalInst := inferInstance
  embed := fun _ => StarAlgHom.id ℂ Two
  embed_compatible := fun _ _ _ _ => rfl

def avg : Two →L[ℂ] ℂ :=
  (1 / 2 : ℂ) • (ContinuousLinearMap.proj (R := ℂ) (φ := fun _ : Bool => ℂ) true
    + ContinuousLinearMap.proj (R := ℂ) (φ := fun _ : Bool => ℂ) false)

theorem avg_apply (a : Two) : avg a = (1 / 2 : ℂ) * (a true + a false) := rfl

theorem avg_star_mul_nonneg (a : Two) : 0 ≤ (avg (star a * a)).re := by
  have h (b : Bool) : (star a * a) b = ((Complex.normSq (a b) : ℝ) : ℂ) := by
    rw [Complex.normSq_eq_conj_mul_self]; rfl
  rw [avg_apply, h, h]
  have hA := Complex.normSq_nonneg (a true)
  have hB := Complex.normSq_nonneg (a false)
  have : ((1 / 2 : ℂ) * (((Complex.normSq (a true) : ℝ) : ℂ)
      + ((Complex.normSq (a false) : ℝ) : ℂ))).re
      = (1 / 2 : ℝ) * (Complex.normSq (a true) + Complex.normSq (a false)) := by
    simp [Complex.mul_re, Complex.add_re, Complex.ofReal_re, Complex.add_im, Complex.ofReal_im]
  rw [this]
  positivity

def twoHK : HKTheory.{0, 0} where
  net := twoNet
  locality := fun _ _ _ a₁ a₂ => @Commute.all Two _ _ _
  poincareAction := fun _ => StarAlgHom.id ℂ Two
  action_compatible := fun _ _ a => ⟨a, rfl⟩
  vacuum := avg
  vacuum_positive := fun a => avg_star_mul_nonneg a
  vacuum_normalized := by
    show avg (1 : Two) = 1
    rw [avg_apply]
    simp
    norm_num
  vacuum_invariant := fun _ _ => rfl
  spectralCondition := fun _ _ => rfl

def sgn : Two := fun b => if b then 1 else -1

theorem collar_empty (r : ℝ) (t : ℝ) (_ : |t| < r) :
    poincareActOnRegion (timeElement t) (∅ : Set MinkowskiSpace) ⊆ causalComplement ∅ := by
  rw [timeElement, translation_region]
  simp

/-- **The two-point net has no gapped representation.** Its sign observable has covariance `1` at
every collar radius. So `GappedRepresentation` is a real restriction. -/
theorem two_no_gappedRepresentation (R : GappedRepresentation twoHK H) : False := by
  have hm := R.gapped.mass_pos
  have hb := R.covariance_le ∅ ∅ (r := 1) one_pos (collar_empty 1) sgn sgn
  have hl : twoHK.vacuum (twoHK.net.embed ∅ sgn * twoHK.net.embed ∅ sgn) -
      twoHK.vacuum (twoHK.net.embed ∅ sgn) * twoHK.vacuum (twoHK.net.embed ∅ sgn) = 1 := by
    show avg (sgn * sgn) - avg sgn * avg sgn = 1
    simp only [avg_apply, Pi.mul_apply, sgn]
    norm_num
  rw [hl, norm_one] at hb
  -- the four vacuum legs are bounded through the representation norm
  have hsgn : ‖sgn‖ ≤ 1 := by
    rw [pi_norm_le_iff_of_nonneg (by norm_num)]
    intro b
    cases b <;> simp [sgn]
  have hrep : ‖R.rep (twoHK.net.embed ∅ sgn)‖ ≤ 1 :=
    (NonUnitalStarAlgHom.norm_apply_le R.rep (twoHK.net.embed ∅ sgn)).trans hsgn
  have hs := sqrt_legs_le_norms R.gapped.unit (R.rep (twoHK.net.embed ∅ sgn))
    (R.rep (twoHK.net.embed ∅ sgn))
  have hs1 : ‖R.rep (twoHK.net.embed ∅ sgn)‖ * ‖R.rep (twoHK.net.embed ∅ sgn)‖ ≤ 1 := by
    nlinarith [norm_nonneg (R.rep (twoHK.net.embed ∅ sgn))]
  have hexp : Real.exp (-R.mass * 1) < 1 := Real.exp_lt_one_iff.mpr (by linarith)
  have hle := hb.trans (mul_le_mul_of_nonneg_left (hs.trans hs1) (Real.exp_pos _).le)
  linarith

/-- The free net's energy is unbounded, a consequence of the theorem and non-vacuity. Negated control
for the bounded-energy premise of `bounded_generator_forces_zero`. -/
theorem free_energy_unbounded (m : ℝ) (hm : 0 < m) (M : ℝ) :
    (energyPVM m hm).proj (Ioi M) measurableSet_Ioi ≠ OrthogonalProjection.zero := by
  intro h
  obtain ⟨A, B, hg, hc, hne, _⟩ := free_net_nonvacuous m hm 1 one_pos
  exact hne (FredenhagenBounded.bounded_generator_forces_zero hg h one_pos hc)

/-- Positive control for the same premise on `ℂ²`, where it fires. -/
theorem twoLevel_energy_bounded :
    SpectralCorrelationDecay.TwoLevel.pvm.proj (Ioi 1) measurableSet_Ioi =
      OrthogonalProjection.zero := by
  apply SpectralCorrelationDecay.TwoLevel.proj_eq_zero
  intro i
  fin_cases i <;> norm_num [SpectralCorrelationDecay.TwoLevel.energy]

#print axioms commute_conj
#print axioms GappedRepresentation.commutes
#print axioms GappedRepresentation.covariance_le
#print axioms freeRepresentation
#print axioms two_no_gappedRepresentation
#print axioms free_energy_unbounded
#print axioms twoLevel_energy_bounded

end PhysProof.FredenhagenNet
