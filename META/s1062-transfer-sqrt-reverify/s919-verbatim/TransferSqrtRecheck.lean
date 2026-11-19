import PhysProof.Physics.QFT.Constructive.TransferMatrix
import Mathlib.Analysis.Complex.Cardinality
import Mathlib.SetTheory.Cardinal.Arithmetic

set_option autoImplicit false

/-!
# s919 sweep: `transferMatrix_spectral_square_root_exists` is provable as stated

The axiom asks only for a bare FUNCTION `A` with `T ψ = A (A ψ)`.  The transfer
matrix `T` (a Bochner integral, zero on non-integrable inputs) is always
ℂ-homogeneous: `T (c • ψ) = c • T ψ` (`integral_const_mul` needs no
integrability).  Every ℂ-homogeneous self-map of a ℂ-module has a functional
square root (choice + uncountability of ℂ); proof below.
-/

namespace S919LatticeTransfer

open Function

/-! ## Part A: a fixed-point-free involution inside infinite classes -/

section Pairing

variable {α : Type*} (s : Setoid α)

/-- the fibre of the quotient map over `q` -/
def Fib (q : Quotient s) : Type _ := {a : α // Quotient.mk s a = q}

theorem fib_infinite (hinf : ∀ a : α, Set.Infinite {b : α | s.r a b}) (q : Quotient s) :
    Infinite (Fib s q) := by
  induction q using Quotient.inductionOn with
  | h a =>
    haveI : Infinite {b : α | s.r a b} := (hinf a).to_subtype
    refine Infinite.of_injective
      (fun b : {b : α | s.r a b} =>
        (⟨b.1, Quotient.sound (s := s) (s.iseqv.symm b.2)⟩ : Fib s (Quotient.mk s a))) ?_
    intro x y hxy
    apply Subtype.ext
    have := congrArg Subtype.val hxy
    exact this

theorem swap_isRight {β : Type*} (z : β ⊕ β) : (Sum.swap z).isRight = !z.isRight := by
  cases z <;> rfl

theorem exists_pairing (hinf : ∀ a : α, Set.Infinite {b : α | s.r a b}) :
    ∃ (σ : α → α) (side : α → Bool),
      ∀ a, σ (σ a) = a ∧ s.r (σ a) a ∧ side (σ a) = !side a := by
  classical
  have he : ∀ q : Quotient s, Nonempty (Fib s q ⊕ Fib s q ≃ Fib s q) := by
    intro q
    haveI := fib_infinite s hinf q
    apply Cardinal.eq.1
    rw [Cardinal.mk_sum, Cardinal.lift_id,
      Cardinal.add_eq_self (Cardinal.infinite_iff.1 inferInstance)]
  let e : ∀ q, Fib s q ⊕ Fib s q ≃ Fib s q := fun q => Classical.choice (he q)
  let σ : α → α := fun a =>
    (e (Quotient.mk s a) (Sum.swap ((e (Quotient.mk s a)).symm ⟨a, rfl⟩))).1
  let side : α → Bool := fun a =>
    ((e (Quotient.mk s a)).symm (⟨a, rfl⟩ : Fib s (Quotient.mk s a))).isRight
  have key : ∀ (q : Quotient s) (w : Fib s q),
      σ w.1 = (e q (Sum.swap ((e q).symm w))).1 ∧ side w.1 = ((e q).symm w).isRight := by
    intro q w
    obtain ⟨b, hb⟩ := w
    subst hb
    exact ⟨rfl, rfl⟩
  refine ⟨σ, side, fun a => ?_⟩
  have hσa : σ a = (e (Quotient.mk s a) (Sum.swap ((e (Quotient.mk s a)).symm ⟨a, rfl⟩))).1 :=
    rfl
  have hside : side a = ((e (Quotient.mk s a)).symm (⟨a, rfl⟩ : Fib s (Quotient.mk s a))).isRight :=
    rfl
  obtain ⟨k1, k2⟩ := key (Quotient.mk s a)
    (e (Quotient.mk s a) (Sum.swap ((e (Quotient.mk s a)).symm ⟨a, rfl⟩)))
  refine ⟨?_, ?_, ?_⟩
  · rw [hσa, k1, Equiv.symm_apply_apply, Sum.swap_swap, Equiv.apply_symm_apply]
  · rw [hσa]
    exact Quotient.exact
      (e (Quotient.mk s a) (Sum.swap ((e (Quotient.mk s a)).symm ⟨a, rfl⟩))).2
  · rw [hσa, k2, Equiv.symm_apply_apply, swap_isRight, hside]

end Pairing

/-! ## Part B: homogeneous self-maps of a ℂ-module -/

section Homog

variable {V : Type*} [AddCommGroup V] [Module ℂ V]

theorem unit_smul_ne_zero (u : ℂˣ) {v : V} (hv : v ≠ 0) : (u : ℂ) • v ≠ 0 := by
  intro h
  apply hv
  have : ((u⁻¹ : ℂˣ) : ℂ) • ((u : ℂ) • v) = v := by
    rw [smul_smul, ← Units.val_mul, inv_mul_cancel, Units.val_one, one_smul]
  rw [← this, h, smul_zero]

theorem smul_left_cancel_of_ne {v : V} (hv : v ≠ 0) {c c' : ℂ} (h : c • v = c' • v) :
    c = c' := by
  by_contra hne
  have h1 : (c - c') • v = 0 := by rw [sub_smul, h, sub_self]
  have h2 : (c - c')⁻¹ • ((c - c') • v) = v := by
    rw [smul_smul, inv_mul_cancel₀ (sub_ne_zero.2 hne), one_smul]
  apply hv
  rw [← h2, h1, smul_zero]

variable (f : V → V)

/-- `x` and `y` lie in the same component of the functional graph of `f`
    with the zero vector deleted. -/
def R (x y : V) : Prop := ∃ j k : ℕ, f^[j] x = f^[k] y ∧ f^[j] x ≠ 0

omit [Module ℂ V] in
theorem R_trans {x y z : V} : R f x y → R f y z → R f x z := by
  rintro ⟨j, k, h1, h1n⟩ ⟨a, b, h2, h2n⟩
  rcases le_total k a with hka | hak
  · obtain ⟨m, rfl⟩ := Nat.exists_eq_add_of_le hka
    refine ⟨m + j, b, ?_, ?_⟩
    · rw [iterate_add_apply, h1, ← iterate_add_apply, add_comm m k]
      exact h2
    · rw [iterate_add_apply, h1, ← iterate_add_apply, add_comm m k]
      exact h2n
  · obtain ⟨m, rfl⟩ := Nat.exists_eq_add_of_le hak
    refine ⟨j, m + b, ?_, h1n⟩
    rw [h1, add_comm a m, iterate_add_apply, h2, ← iterate_add_apply]

/-- components of the graph on the nonzero vectors -/
def compSetoid : Setoid {v : V // v ≠ 0} where
  r x y := R f x.1 y.1
  iseqv :=
    { refl := fun x => ⟨0, 0, rfl, x.2⟩
      symm := fun {x y} h => by
        obtain ⟨j, k, h, hn⟩ := h
        exact ⟨k, j, h.symm, by rw [← h]; exact hn⟩
      trans := fun h1 h2 => R_trans f h1 h2 }

/-- the type of components -/
def Comp : Type _ := Quotient (compSetoid f)

variable {f}

theorem f_zero (hf : ∀ (c : ℂ) (v : V), f (c • v) = c • f v) : f 0 = 0 := by
  have := hf 0 0
  simpa using this

theorem iterate_smul (hf : ∀ (c : ℂ) (v : V), f (c • v) = c • f v) (n : ℕ) (c : ℂ) (v : V) :
    f^[n] (c • v) = c • f^[n] v := by
  induction n with
  | zero => rfl
  | succ n ih => rw [iterate_succ_apply', ih, hf, ← iterate_succ_apply' f n v]

/-- scaling a nonzero vector by a unit -/
def usmul (u : ℂˣ) (x : {v : V // v ≠ 0}) : {v : V // v ≠ 0} :=
  ⟨(u : ℂ) • x.1, unit_smul_ne_zero u x.2⟩

theorem R_usmul (hf : ∀ (c : ℂ) (v : V), f (c • v) = c • f v) (u : ℂˣ) {x y : V}
    (h : R f x y) : R f ((u : ℂ) • x) ((u : ℂ) • y) := by
  obtain ⟨j, k, h, hn⟩ := h
  refine ⟨j, k, ?_, ?_⟩
  · rw [iterate_smul hf, iterate_smul hf, h]
  · rw [iterate_smul hf]
    exact unit_smul_ne_zero u hn

/-- the induced action of `ℂˣ` on components -/
def cact (hf : ∀ (c : ℂ) (v : V), f (c • v) = c • f v) (u : ℂˣ) : Comp f → Comp f :=
  Quotient.map (usmul u) (fun _ _ h => R_usmul hf u h)

theorem cact_mk (hf : ∀ (c : ℂ) (v : V), f (c • v) = c • f v) (u : ℂˣ)
    (x : {v : V // v ≠ 0}) :
    cact hf u (Quotient.mk (compSetoid f) x) = Quotient.mk (compSetoid f) (usmul u x) := rfl

theorem cact_mul (hf : ∀ (c : ℂ) (v : V), f (c • v) = c • f v) (u w : ℂˣ) (C : Comp f) :
    cact hf u (cact hf w C) = cact hf (u * w) C := by
  induction C using Quotient.inductionOn with
  | h x =>
    show Quotient.mk (compSetoid f) (usmul u (usmul w x)) =
      Quotient.mk (compSetoid f) (usmul (u * w) x)
    congr 1
    apply Subtype.ext
    show (u : ℂ) • (w : ℂ) • x.1 = ((u * w : ℂˣ) : ℂ) • x.1
    rw [Units.val_mul, mul_smul]

theorem cact_one (hf : ∀ (c : ℂ) (v : V), f (c • v) = c • f v) (C : Comp f) :
    cact hf 1 C = C := by
  induction C using Quotient.inductionOn with
  | h x =>
    show Quotient.mk (compSetoid f) (usmul 1 x) = Quotient.mk (compSetoid f) x
    congr 1
    apply Subtype.ext
    show ((1 : ℂˣ) : ℂ) • x.1 = x.1
    rw [Units.val_one, one_smul]

/-- orbits of the `ℂˣ`-action on components -/
def orbSetoid (hf : ∀ (c : ℂ) (v : V), f (c • v) = c • f v) : Setoid (Comp f) where
  r C D := ∃ u : ℂˣ, cact hf u C = D
  iseqv :=
    { refl := fun C => ⟨1, cact_one hf C⟩
      symm := fun {C D} h => by
        obtain ⟨u, hu⟩ := h
        exact ⟨u⁻¹, by rw [← hu, cact_mul, inv_mul_cancel, cact_one]⟩
      trans := fun {C D E} h1 h2 => by
        obtain ⟨u, hu⟩ := h1
        obtain ⟨w, hw⟩ := h2
        exact ⟨w * u, by rw [← cact_mul, hu, hw]⟩ }

theorem stab_countable (hf : ∀ (c : ℂ) (v : V), f (c • v) = c • f v)
    (x : {v : V // v ≠ 0}) :
    {u : ℂˣ | cact hf u (Quotient.mk (compSetoid f) x) = Quotient.mk (compSetoid f) x}.Countable := by
  have hsub : {u : ℂˣ | cact hf u (Quotient.mk (compSetoid f) x) = Quotient.mk (compSetoid f) x}
      ⊆ ⋃ p : ℕ × ℕ, {u : ℂˣ | (u : ℂ) • f^[p.1] x.1 = f^[p.2] x.1 ∧ f^[p.1] x.1 ≠ 0} := by
    intro u hu
    have hR : R f ((u : ℂ) • x.1) x.1 := Quotient.exact hu
    obtain ⟨j, k, h, hn⟩ := hR
    rw [iterate_smul hf] at h hn
    refine Set.mem_iUnion.2 ⟨(j, k), h, ?_⟩
    intro h0
    apply hn
    rw [h0, smul_zero]
  refine Set.Countable.mono hsub (Set.countable_iUnion (fun p => Set.Subsingleton.countable ?_))
  intro u hu u' hu'
  exact Units.ext (smul_left_cancel_of_ne hu.2 (hu.1.trans hu'.1.symm))

theorem units_complex_not_countable : ¬ (Set.univ : Set ℂˣ).Countable := by
  intro h
  apply not_countable_complex
  haveI : Countable ℂˣ := Set.countable_univ_iff.1 h
  have hsub : (Set.univ : Set ℂ) ⊆ insert 0 (Set.range (fun u : ℂˣ => (u : ℂ))) := by
    intro z _
    by_cases hz : z = 0
    · exact Or.inl hz
    · exact Or.inr ⟨Units.mk0 z hz, rfl⟩
  exact Set.Countable.mono hsub ((Set.countable_range _).insert 0)

theorem orbit_infinite (hf : ∀ (c : ℂ) (v : V), f (c • v) = c • f v) (C : Comp f) :
    Set.Infinite {D : Comp f | (orbSetoid hf).r C D} := by
  induction C using Quotient.inductionOn with
  | h x =>
    intro hfin
    apply units_complex_not_countable
    have hcov : (Set.univ : Set ℂˣ) ⊆
        ⋃ D ∈ {D : Comp f | (orbSetoid hf).r (Quotient.mk (compSetoid f) x) D},
          {u : ℂˣ | cact hf u (Quotient.mk (compSetoid f) x) = D} := by
      intro u _
      exact Set.mem_biUnion (x := cact hf u (Quotient.mk (compSetoid f) x)) ⟨u, rfl⟩ rfl
    refine Set.Countable.mono hcov (hfin.countable.biUnion (fun D hD => ?_))
    obtain ⟨u0, hu0⟩ := hD
    refine Set.Countable.mono ?_ ((stab_countable hf x).image (fun s => u0 * s))
    intro u hu
    refine ⟨u0⁻¹ * u, ?_, by simp⟩
    show cact hf (u0⁻¹ * u) (Quotient.mk (compSetoid f) x) = Quotient.mk (compSetoid f) x
    have hu' : cact hf u (Quotient.mk (compSetoid f) x) = D := hu
    rw [← cact_mul, hu', ← hu0, cact_mul, inv_mul_cancel, cact_one]

variable (f)

open Classical in
/-- the explicit square root, given a pairing of components -/
noncomputable def sqrtFun (σ : Comp f → Comp f) (side : Comp f → Bool) (u : Comp f → ℂˣ)
    (v : V) : V :=
  if hv : v = 0 then 0 else
    if side (Quotient.mk (compSetoid f) ⟨v, hv⟩) = false then
      ((u (Quotient.mk (compSetoid f) ⟨v, hv⟩) : ℂˣ) : ℂ) • v
    else f ((((u (σ (Quotient.mk (compSetoid f) ⟨v, hv⟩)))⁻¹ : ℂˣ) : ℂ) • v)

variable {f}

theorem homogeneous_has_sqrt (hf : ∀ (c : ℂ) (v : V), f (c • v) = c • f v) :
    ∃ g : V → V, ∀ v, f v = g (g v) := by
  classical
  obtain ⟨σ, side, hσ⟩ := exists_pairing (orbSetoid hf) (orbit_infinite hf)
  have hex : ∀ C : Comp f, ∃ u : ℂˣ, cact hf u C = σ C := by
    intro C
    obtain ⟨w, hw⟩ := (hσ C).2.1
    refine ⟨w⁻¹, ?_⟩
    conv_lhs => rw [← hw]
    rw [cact_mul, inv_mul_cancel, cact_one]
  choose u hu using hex
  have h0 : f 0 = 0 := f_zero hf
  have g0 : sqrtFun f σ side u 0 = 0 := by
    unfold sqrtFun
    rw [dif_pos rfl]
  refine ⟨sqrtFun f σ side u, fun v => ?_⟩
  by_cases hv : v = 0
  · subst hv
    rw [g0, g0, h0]
  · -- the component of `v`
    have hsF : ∀ (w : V) (hw : w ≠ 0), side (Quotient.mk (compSetoid f) ⟨w, hw⟩) = false →
        sqrtFun f σ side u w = ((u (Quotient.mk (compSetoid f) ⟨w, hw⟩) : ℂˣ) : ℂ) • w := by
      intro w hw hs
      unfold sqrtFun
      rw [dif_neg hw, if_pos hs]
    have hsT : ∀ (w : V) (hw : w ≠ 0), side (Quotient.mk (compSetoid f) ⟨w, hw⟩) = true →
        sqrtFun f σ side u w =
          f ((((u (σ (Quotient.mk (compSetoid f) ⟨w, hw⟩)))⁻¹ : ℂˣ) : ℂ) • w) := by
      intro w hw hs
      unfold sqrtFun
      rw [dif_neg hw, if_neg (by rw [hs]; decide)]
    cases hs : side (Quotient.mk (compSetoid f) ⟨v, hv⟩) with
    | false =>
      set C := Quotient.mk (compSetoid f) (⟨v, hv⟩ : {v : V // v ≠ 0}) with hC
      have hw : ((u C : ℂˣ) : ℂ) • v ≠ 0 := unit_smul_ne_zero _ hv
      have hCw : Quotient.mk (compSetoid f) (⟨((u C : ℂˣ) : ℂ) • v, hw⟩ : {v : V // v ≠ 0}) =
          σ C := hu C
      have hsw : side (σ C) = true := by rw [(hσ C).2.2, hs]; rfl
      rw [hsF v hv hs, hsT _ hw (by rw [hCw]; exact hsw), hCw, (hσ C).1, smul_smul,
        ← Units.val_mul, inv_mul_cancel, Units.val_one, one_smul]
    | true =>
      set C := Quotient.mk (compSetoid f) (⟨v, hv⟩ : {v : V // v ≠ 0}) with hC
      have hC0 : σ (σ C) = C := (hσ C).1
      have hside0 : side (σ C) = false := by rw [(hσ C).2.2, hs]; rfl
      rw [hsT v hv hs, hf]
      by_cases hfv : f v = 0
      · rw [hfv, smul_zero, g0]
      · have hw : (((u (σ C))⁻¹ : ℂˣ) : ℂ) • f v ≠ 0 := unit_smul_ne_zero _ hfv
        have hfvC : Quotient.mk (compSetoid f) (⟨f v, hfv⟩ : {v : V // v ≠ 0}) = C :=
          Quotient.sound ⟨0, 1, rfl, hfv⟩
        have hwC : Quotient.mk (compSetoid f)
            (⟨(((u (σ C))⁻¹ : ℂˣ) : ℂ) • f v, hw⟩ : {v : V // v ≠ 0}) = σ C := by
          have e1 : Quotient.mk (compSetoid f)
              (⟨(((u (σ C))⁻¹ : ℂˣ) : ℂ) • f v, hw⟩ : {v : V // v ≠ 0}) =
              cact hf (u (σ C))⁻¹ (Quotient.mk (compSetoid f) ⟨f v, hfv⟩) := rfl
          have h1 : C = cact hf (u (σ C)) (σ C) := by rw [hu (σ C), hC0]
          rw [e1, hfvC]
          calc cact hf (u (σ C))⁻¹ C
              = cact hf (u (σ C))⁻¹ (cact hf (u (σ C)) (σ C)) := by rw [← h1]
            _ = σ C := by rw [cact_mul, inv_mul_cancel, cact_one]
        rw [hsF _ hw (by rw [hwC]; exact hside0), hwC, smul_smul, ← Units.val_mul,
          mul_inv_cancel, Units.val_one, one_smul]

end Homog

/-! ## Part C: the transfer matrix is homogeneous, so the axiom is a theorem -/

section Transfer

open PhysProof.Constructive

/-- `transferMatrix` viewed on the underlying function type (defeq). -/
noncomputable def Tf (d : ℕ) (G : Type*) [Group G] [TopologicalSpace G]
    [CompactSpace G] [MeasurableSpace G] (L : ℕ) (β : ℝ) (μ : MeasureTheory.Measure G)
    (S : (Fin ((d - 1) * L ^ (d - 1)) → G) → (Fin ((d - 1) * L ^ (d - 1)) → G) → ℝ) :
    ((Fin ((d - 1) * L ^ (d - 1)) → G) → ℂ) → ((Fin ((d - 1) * L ^ (d - 1)) → G) → ℂ) :=
  transferMatrix G d L β μ S

theorem transferMatrix_homogeneous (d : ℕ) (G : Type*) [Group G] [TopologicalSpace G]
    [CompactSpace G] [MeasurableSpace G] (L : ℕ) (β : ℝ) (μ : MeasureTheory.Measure G)
    (S : (Fin ((d - 1) * L ^ (d - 1)) → G) → (Fin ((d - 1) * L ^ (d - 1)) → G) → ℝ)
    (c : ℂ) (ψ : (Fin ((d - 1) * L ^ (d - 1)) → G) → ℂ) :
    Tf d G L β μ S (c • ψ) = c • Tf d G L β μ S ψ := by
  funext U
  simp only [Tf, transferMatrix, Pi.smul_apply, smul_eq_mul]
  have hpt : ∀ V : Fin ((d - 1) * L ^ (d - 1)) → G,
      Complex.exp (-(β : ℂ) * (S U V : ℂ)) * (c * ψ V) =
        c * (Complex.exp (-(β : ℂ) * (S U V : ℂ)) * ψ V) := fun V => by ring
  simp_rw [hpt]
  exact MeasureTheory.integral_const_mul c _

/-- The square-root property holds for EVERY `d L β μ temporalAction`
    (no `0 < β`, `1 ≤ L`, `2 ≤ d` needed). -/
theorem transferMatrixSquareRootProperty_always (d : ℕ) (G : Type*) [Group G]
    [TopologicalSpace G] [CompactSpace G] [MeasurableSpace G] (L : ℕ) (β : ℝ)
    (μ : MeasureTheory.Measure G)
    (S : (Fin ((d - 1) * L ^ (d - 1)) → G) → (Fin ((d - 1) * L ^ (d - 1)) → G) → ℝ) :
    TransferMatrixSquareRootProperty d G L β μ S := by
  obtain ⟨g, hg⟩ := homogeneous_has_sqrt (V := (Fin ((d - 1) * L ^ (d - 1)) → G) → ℂ)
    (f := Tf d G L β μ S) (transferMatrix_homogeneous d G L β μ S)
  exact ⟨g, hg⟩

/-- The exact elaborated type of the axiom, proved without it. -/
theorem transferMatrix_spectral_square_root_exists_proved.{u} :
    type_of% @PhysProof.Constructive.transferMatrix_spectral_square_root_exists.{u} := by
  intro d G _ _ _ _ L β _ _ _ μ S
  exact transferMatrixSquareRootProperty_always d G L β μ S

end Transfer

end S919LatticeTransfer

#print axioms S919LatticeTransfer.homogeneous_has_sqrt
#print axioms S919LatticeTransfer.transferMatrixSquareRootProperty_always
#print axioms S919LatticeTransfer.transferMatrix_spectral_square_root_exists_proved

/-! ## Adversarial verifier additions (s919, lattice-transfer-verify) -/

-- The axiom's elaborated signature, and the definitions it mentions.
#check @PhysProof.Constructive.transferMatrix_spectral_square_root_exists
#print PhysProof.Constructive.transferMatrix_spectral_square_root_exists
#check @PhysProof.Constructive.TransferMatrixSquareRootProperty
#check @PhysProof.Constructive.transferMatrix
#print PhysProof.Constructive.SpatialLatticeHilbert
#check @S919LatticeTransfer.transferMatrix_spectral_square_root_exists_proved

universe uVer

-- Re-check the scout's theorem against type_of% independently (kernel compares the types).
example : type_of% @PhysProof.Constructive.transferMatrix_spectral_square_root_exists.{uVer} :=
  @S919LatticeTransfer.transferMatrix_spectral_square_root_exists_proved.{uVer}

-- Conversely: the axiom inhabits the scout theorem's declared type (so the two types agree both ways).
example : type_of% @S919LatticeTransfer.transferMatrix_spectral_square_root_exists_proved.{uVer} :=
  @PhysProof.Constructive.transferMatrix_spectral_square_root_exists.{uVer}

-- Hand-written verbatim copy of the axiom, with `TransferMatrixSquareRootProperty` UNFOLDED
-- (so the def cannot hide anything), proved without the axiom.
theorem verbatim_unfolded_proved.{w} :
    ∀ (d : ℕ) (G : Type w) [Group G] [TopologicalSpace G] [CompactSpace G] [MeasurableSpace G]
      (L : ℕ) (β : ℝ), 0 < β → 1 ≤ L → 2 ≤ d →
      ∀ (μ : MeasureTheory.Measure G)
        (temporalAction : (Fin ((d - 1) * L ^ (d - 1)) → G) → (Fin ((d - 1) * L ^ (d - 1)) → G) → ℝ),
        ∃ (A : PhysProof.Constructive.SpatialLatticeHilbert d L G →
               PhysProof.Constructive.SpatialLatticeHilbert d L G),
          ∀ (ψ : PhysProof.Constructive.SpatialLatticeHilbert d L G),
            PhysProof.Constructive.transferMatrix G d L β μ temporalAction ψ = A (A ψ) := by
  intro d G _ _ _ _ L β _ _ _ μ S
  exact S919LatticeTransfer.transferMatrixSquareRootProperty_always d G L β μ S

-- the verbatim copy is checked against the original axiom (both directions)
example : type_of% @verbatim_unfolded_proved.{uVer} :=
  @PhysProof.Constructive.transferMatrix_spectral_square_root_exists.{uVer}
example : type_of% @PhysProof.Constructive.transferMatrix_spectral_square_root_exists.{uVer} :=
  @verbatim_unfolded_proved.{uVer}

-- universe instances 0 and 1 (no hidden universe constraint)
example : type_of% @PhysProof.Constructive.transferMatrix_spectral_square_root_exists.{0} :=
  @S919LatticeTransfer.transferMatrix_spectral_square_root_exists_proved.{0}
example : type_of% @PhysProof.Constructive.transferMatrix_spectral_square_root_exists.{1} :=
  @S919LatticeTransfer.transferMatrix_spectral_square_root_exists_proved.{1}

#print axioms verbatim_unfolded_proved

-- Degeneracy witness: the property holds with NONE of the axiom's side conditions, e.g. β = -1, L = 0,
-- d = 0, any measure, any action (so `0 < β`, `1 ≤ L`, `2 ≤ d` carry no load).
example (G : Type) [Group G] [TopologicalSpace G] [CompactSpace G] [MeasurableSpace G]
    (μ : MeasureTheory.Measure G) (S : (Fin ((0 - 1) * 0 ^ (0 - 1)) → G) → (Fin ((0 - 1) * 0 ^ (0 - 1)) → G) → ℝ) :
    PhysProof.Constructive.TransferMatrixSquareRootProperty 0 G 0 (-1) μ S :=
  S919LatticeTransfer.transferMatrixSquareRootProperty_always 0 G 0 (-1) μ S
