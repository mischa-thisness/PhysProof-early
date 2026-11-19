import PhysProof.Physics.QFT.Constructive.TransferMatrix
import Mathlib.Analysis.Complex.Cardinality
import Mathlib.SetTheory.Cardinal.Arithmetic
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false

/-!
# s1062: the bare-function square-root witness, ported to Lean 4.36, and its consumer

META evidence for the open decision `s919-degenerate-restatement-queue`
(`JOURNAL/continuity/97d8d920-3dd5-4d50-acb9-94a030043a1a.json`), item RQ-4
`s919-restate-transfer-sqrt` (`META/s919-scope/repair/degenerate-relabel/FOLLOWUPS.md`),
and its sub-question whether the s919 META witnesses should land in-tree.

The s919 sweep proved, in
`META/s919-scope/axiom-sweep/lattice-transfer/TransferSqrtProvable.lean`, that the axiom
`PhysProof.Constructive.transferMatrix_spectral_square_root_exists` is provable as typed.
That file, and its verifier copy and mutant, were last compiled on 2026-10-06, before the
Lean 4.36.0-rc2 upgrade. Recompiled verbatim against main `d1e7780fc` (copies in
`s919-verbatim/`), all three now FAIL: two `rw` steps (lines 75 and 250) are rejected
because the goals mention `def Fib` / `def Comp`: Lean reports the rewritten target as not
type-correct at the `implicit` transparency level, so the closure picks up `sorryAx`. The proof idea is unaffected; the text
no longer checks.

This file is the port. The mathematics is the s919 argument; the changes are listed below.

## What is proved (all sorry-free; closures within propext, Classical.choice, Quot.sound)

* `homogeneous_has_sqrt`: every ℂ-homogeneous self-map `f` of a ℂ-module
  (`f (c • v) = c • f v` for all `c : ℂ`, `v`) has a functional square root: a bare
  function `g` with `f v = g (g v)` for all `v`. No linearity, continuity or positivity of
  `g` is claimed, and a linear root need not exist (see the nilpotent control below).
* `transferMatrix_homogeneous`: the in-tree `transferMatrix G d L β μ S` is ℂ-homogeneous
  for every `d L β μ S` (`integral_const_mul` needs no integrability hypothesis).
* `transferMatrixSquareRootProperty_always`: `TransferMatrixSquareRootProperty d G L β μ S`
  holds for EVERY input, with no `0 < β`, `1 ≤ L` or `2 ≤ d`.
* `transferMatrix_spectral_square_root_exists_proved :
  type_of% @PhysProof.Constructive.transferMatrix_spectral_square_root_exists`: the exact
  elaborated type of the axiom, without the axiom.
* `transferMatrix_positive_unconditional_proved :
  type_of% @PhysProof.Constructive.transferMatrix_positive_unconditional`: the exact
  elaborated type of the theorem whose closure holds the axiom
  (`.axiom-closure-census.json` at `d1e7780fc`; `.sorry-db` at `d1e7780fc` labels it
  `proof_kind: genuine`), here without the axiom. Its `0 < β` binder is unused.
* `linearMap_has_setSqrt`: every ℂ-linear endomorphism of a ℂ-module has a bare-function
  square root (`homogeneous_has_sqrt` at a linear map). Complex scalars only; nothing is
  claimed over other fields.
* Controls that bracket `homogeneous_has_sqrt` (both kernel-checked):
  - `swap01_not_homogeneous` and `swap01_no_sqrt`: the transposition of `0` and `1` on
    `ℂ` is not ℂ-homogeneous and has NO functional square root. So the homogeneity
    hypothesis is load-bearing: "every self-map has a functional square root" is false.
  - `nilShift_has_sqrt` and `nilShift_no_linear_sqrt`: the nilpotent shift
    `(x, y) ↦ (y, 0)` on `ℂ × ℂ` is ℂ-linear, has a functional square root, and has NO
    ℂ-linear square root. So the theorem's conclusion is strictly about bare functions: a
    statement asking for a linear `A` would not follow from homogeneity alone.

## What is NOT proved

* Nothing about a linear, positive or self-adjoint square root of the transfer matrix on
  L². That is the RQ-4 restatement, and `META/s1061-rq4-psd-necessity` shows its
  positivity hypothesis is necessary (a symmetric, nonnegative action with no symmetric
  root). The bare-function root proved here exists for that action too
  (`s1061_action_squareRootProperty`). At s1061's instance it cannot be pairing-symmetric,
  since s1061 shows no such root exists there; that follows from s1061 and is not
  re-proved here.
* No in-tree statement, axiom, `.sorry-db` label or count is changed. The `genuine`
  proof-kind label on `transferMatrix_positive_unconditional` is reported, not changed.
* The witness `g` is built by choice (a fixed-point-free pairing of orbits of components,
  `Cardinal.add_eq_self`); it is not computable and carries no physical content.

## Changes relative to the s919 file (port notes)

* `Fib` and `Comp` are `abbrev`s instead of `def`s, so `rw` goals stay type-correct at
  the `implicit` transparency level under 4.36 (the two s919 failures).
* Deprecated `dif_pos`/`dif_neg`/`if_pos`/`if_neg` replaced by
  `dite_eq_left`/`dite_eq_right`/`ite_eq_left`/`ite_eq_right`; `haveI` on `Prop` by `have`.
* New namespace `PhysProof.S1062TransferSqrt`; new declarations: the consumer's
  `type_of%` proof, hand-written copies of both statements, the s1061-action instance, the
  two bracket controls, `#print axioms` lines and `assert_pure_kernel` guards.
-/

namespace PhysProof.S1062TransferSqrt

open Function

/-! ## Part A: a fixed-point-free involution inside infinite classes -/

section Pairing

variable {α : Type*} (s : Setoid α)

/-- The fibre of the quotient map over `q`. An `abbrev` (the s919 `def` broke `rw` under
    4.36's type-correctness check at `implicit` transparency). -/
abbrev Fib (q : Quotient s) : Type _ := {a : α // Quotient.mk s a = q}

/-- If every class is infinite, every fibre is an infinite type. -/
theorem fib_infinite (hinf : ∀ a : α, Set.Infinite {b : α | s.r a b}) (q : Quotient s) :
    Infinite (Fib s q) := by
  induction q using Quotient.inductionOn with
  | h a =>
    have : Infinite {b : α | s.r a b} := (hinf a).to_subtype
    refine Infinite.of_injective
      (fun b : {b : α | s.r a b} =>
        (⟨b.1, Quotient.sound (s := s) (s.iseqv.symm b.2)⟩ : Fib s (Quotient.mk s a))) ?_
    intro x y hxy
    apply Subtype.ext
    have := congrArg Subtype.val hxy
    exact this

theorem swap_isRight {β : Type*} (z : β ⊕ β) : (Sum.swap z).isRight = !z.isRight := by
  cases z <;> rfl

/-- In a setoid whose classes are all infinite there is an involution `σ` that stays in
    each class and a two-colouring `side` that `σ` flips (so `σ` has no fixed point). -/
theorem exists_pairing (hinf : ∀ a : α, Set.Infinite {b : α | s.r a b}) :
    ∃ (σ : α → α) (side : α → Bool),
      ∀ a, σ (σ a) = a ∧ s.r (σ a) a ∧ side (σ a) = !side a := by
  classical
  have he : ∀ q : Quotient s, Nonempty (Fib s q ⊕ Fib s q ≃ Fib s q) := by
    intro q
    have := fib_infinite s hinf q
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

/-- Components of the graph on the nonzero vectors. -/
def compSetoid : Setoid {v : V // v ≠ 0} where
  r x y := R f x.1 y.1
  iseqv :=
    { refl := fun x => ⟨0, 0, rfl, x.2⟩
      symm := fun {x y} h => by
        obtain ⟨j, k, h, hn⟩ := h
        exact ⟨k, j, h.symm, by rw [← h]; exact hn⟩
      trans := fun h1 h2 => R_trans f h1 h2 }

/-- The type of components. An `abbrev` (see `Fib`). -/
abbrev Comp : Type _ := Quotient (compSetoid f)

variable {f}

theorem f_zero (hf : ∀ (c : ℂ) (v : V), f (c • v) = c • f v) : f 0 = 0 := by
  have := hf 0 0
  simpa using this

theorem iterate_smul (hf : ∀ (c : ℂ) (v : V), f (c • v) = c • f v) (n : ℕ) (c : ℂ) (v : V) :
    f^[n] (c • v) = c • f^[n] v := by
  induction n with
  | zero => rfl
  | succ n ih => rw [iterate_succ_apply', ih, hf, ← iterate_succ_apply' f n v]

/-- Scaling a nonzero vector by a unit. -/
def usmul (u : ℂˣ) (x : {v : V // v ≠ 0}) : {v : V // v ≠ 0} :=
  ⟨(u : ℂ) • x.1, unit_smul_ne_zero u x.2⟩

theorem R_usmul (hf : ∀ (c : ℂ) (v : V), f (c • v) = c • f v) (u : ℂˣ) {x y : V}
    (h : R f x y) : R f ((u : ℂ) • x) ((u : ℂ) • y) := by
  obtain ⟨j, k, h, hn⟩ := h
  refine ⟨j, k, ?_, ?_⟩
  · rw [iterate_smul hf, iterate_smul hf, h]
  · rw [iterate_smul hf]
    exact unit_smul_ne_zero u hn

/-- The induced action of `ℂˣ` on components. -/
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

/-- Orbits of the `ℂˣ`-action on components. -/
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

/-- The stabiliser of a component is countable: it injects into `ℕ × ℕ`. -/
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
  have : Countable ℂˣ := Set.countable_univ_iff.1 h
  have hsub : (Set.univ : Set ℂ) ⊆ insert 0 (Set.range (fun u : ℂˣ => (u : ℂ))) := by
    intro z _
    by_cases hz : z = 0
    · exact Or.inl hz
    · exact Or.inr ⟨Units.mk0 z hz, rfl⟩
  exact Set.Countable.mono hsub ((Set.countable_range _).insert 0)

/-- Every `ℂˣ`-orbit of components is infinite (countable stabilisers, uncountable `ℂˣ`). -/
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
/-- The explicit square root, given a pairing of components: `0 ↦ 0`; on a component `C`
    with `side C = false`, scale by the unit `u C` (landing in the partner `σ C`); on the
    partner side, undo the scaling and apply `f`. -/
noncomputable def sqrtFun (σ : Comp f → Comp f) (side : Comp f → Bool) (u : Comp f → ℂˣ)
    (v : V) : V :=
  if hv : v = 0 then 0 else
    if side (Quotient.mk (compSetoid f) ⟨v, hv⟩) = false then
      ((u (Quotient.mk (compSetoid f) ⟨v, hv⟩) : ℂˣ) : ℂ) • v
    else f ((((u (σ (Quotient.mk (compSetoid f) ⟨v, hv⟩)))⁻¹ : ℂˣ) : ℂ) • v)

variable {f}

/-- **Every ℂ-homogeneous self-map of a ℂ-module has a functional square root.**
    `g` is a bare function: no linearity is claimed (see `nilShift_no_linear_sqrt`), and
    the homogeneity hypothesis cannot be dropped (see `swap01_no_sqrt`). -/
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
    rw [dite_eq_left rfl]
  refine ⟨sqrtFun f σ side u, fun v => ?_⟩
  by_cases hv : v = 0
  · subst hv
    rw [g0, g0, h0]
  · -- the component of `v`
    have hsF : ∀ (w : V) (hw : w ≠ 0), side (Quotient.mk (compSetoid f) ⟨w, hw⟩) = false →
        sqrtFun f σ side u w = ((u (Quotient.mk (compSetoid f) ⟨w, hw⟩) : ℂˣ) : ℂ) • w := by
      intro w hw hs
      unfold sqrtFun
      rw [dite_eq_right hw, ite_eq_left hs]
    have hsT : ∀ (w : V) (hw : w ≠ 0), side (Quotient.mk (compSetoid f) ⟨w, hw⟩) = true →
        sqrtFun f σ side u w =
          f ((((u (σ (Quotient.mk (compSetoid f) ⟨w, hw⟩)))⁻¹ : ℂˣ) : ℂ) • w) := by
      intro w hw hs
      unfold sqrtFun
      rw [dite_eq_right hw, ite_eq_right (by rw [hs]; decide)]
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

/-! ## Part C: the transfer matrix is homogeneous, so the axiom's type is a theorem -/

section Transfer

open PhysProof.Constructive

/-- `transferMatrix` viewed on the underlying function type (definitionally equal). -/
noncomputable def Tf (d : ℕ) (G : Type*) [Group G] [TopologicalSpace G]
    [CompactSpace G] [MeasurableSpace G] (L : ℕ) (β : ℝ) (μ : MeasureTheory.Measure G)
    (S : (Fin ((d - 1) * L ^ (d - 1)) → G) → (Fin ((d - 1) * L ^ (d - 1)) → G) → ℝ) :
    ((Fin ((d - 1) * L ^ (d - 1)) → G) → ℂ) → ((Fin ((d - 1) * L ^ (d - 1)) → G) → ℂ) :=
  transferMatrix G d L β μ S

/-- The transfer matrix is ℂ-homogeneous for every `d L β μ S`: `T (c • ψ) = c • T ψ`.
    `integral_const_mul` holds without integrability (both sides are `0` when the
    integrand is not integrable and `c ≠ 0`; the `c = 0` case is direct). -/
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
    (no `0 < β`, `1 ≤ L`, `2 ≤ d` needed). The root is a bare function. -/
theorem transferMatrixSquareRootProperty_always (d : ℕ) (G : Type*) [Group G]
    [TopologicalSpace G] [CompactSpace G] [MeasurableSpace G] (L : ℕ) (β : ℝ)
    (μ : MeasureTheory.Measure G)
    (S : (Fin ((d - 1) * L ^ (d - 1)) → G) → (Fin ((d - 1) * L ^ (d - 1)) → G) → ℝ) :
    TransferMatrixSquareRootProperty d G L β μ S := by
  obtain ⟨g, hg⟩ := homogeneous_has_sqrt (V := (Fin ((d - 1) * L ^ (d - 1)) → G) → ℂ)
    (f := Tf d G L β μ S) (transferMatrix_homogeneous d G L β μ S)
  exact ⟨g, hg⟩

/-- The exact elaborated type of the axiom
    `PhysProof.Constructive.transferMatrix_spectral_square_root_exists`, proved without it.
    Its hypotheses `0 < β`, `1 ≤ L`, `2 ≤ d` are unused. -/
theorem transferMatrix_spectral_square_root_exists_proved.{u} :
    type_of% @PhysProof.Constructive.transferMatrix_spectral_square_root_exists.{u} := by
  intro d G _ _ _ _ L β _ _ _ μ S
  exact transferMatrixSquareRootProperty_always d G L β μ S

/-- The exact elaborated type of `PhysProof.Constructive.transferMatrix_positive_unconditional`
    (labelled `proof_kind: genuine` in `.sorry-db` at `d1e7780fc`; its closure holds the
    square-root axiom per `.axiom-closure-census.json` there), proved without the axiom.
    Like the theorem it copies, the conclusion is a bare-function square root, so
    "positivity" names intended content that the type does not carry; the `0 < β` binder
    is unused. -/
theorem transferMatrix_positive_unconditional_proved.{u} :
    type_of% @PhysProof.Constructive.transferMatrix_positive_unconditional.{u} := by
  intro d G _ _ _ _ _ L β _ μ S
  exact transferMatrixSquareRootProperty_always d G L β μ S

/-- Hand-written copy of the consumer's statement with every binder spelled out (so no
    `type_of%` or section-variable inclusion can hide anything), proved without the axiom.
    Checked against the in-tree theorem in both directions below. -/
theorem transferMatrix_positive_unconditional_verbatim.{w} :
    ∀ (d : ℕ) (G : Type w) [Group G] [TopologicalSpace G] [CompactSpace G]
      [IsTopologicalGroup G] [MeasurableSpace G] (L : ℕ) (β : ℝ), 0 < β →
      ∀ (μ : MeasureTheory.Measure G)
        (temporalAction : (Fin ((d - 1) * L ^ (d - 1)) → G) →
          (Fin ((d - 1) * L ^ (d - 1)) → G) → ℝ),
        ∃ (A : SpatialLatticeHilbert d L G → SpatialLatticeHilbert d L G),
          ∀ (ψ : SpatialLatticeHilbert d L G),
            transferMatrix G d L β μ temporalAction ψ = A (A ψ) := by
  intro d G _ _ _ _ _ L β _ μ S
  exact transferMatrixSquareRootProperty_always d G L β μ S

/-- Hand-written copy of the axiom's statement with `TransferMatrixSquareRootProperty`
    unfolded, proved without the axiom (the s919 verifier's check, redone on 4.36). -/
theorem transferMatrix_spectral_square_root_exists_verbatim.{w} :
    ∀ (d : ℕ) (G : Type w) [Group G] [TopologicalSpace G] [CompactSpace G]
      [MeasurableSpace G] (L : ℕ) (β : ℝ), 0 < β → 1 ≤ L → 2 ≤ d →
      ∀ (μ : MeasureTheory.Measure G)
        (temporalAction : (Fin ((d - 1) * L ^ (d - 1)) → G) →
          (Fin ((d - 1) * L ^ (d - 1)) → G) → ℝ),
        ∃ (A : SpatialLatticeHilbert d L G → SpatialLatticeHilbert d L G),
          ∀ (ψ : SpatialLatticeHilbert d L G),
            transferMatrix G d L β μ temporalAction ψ = A (A ψ) := by
  intro d G _ _ _ _ L β _ _ _ μ S
  exact transferMatrixSquareRootProperty_always d G L β μ S

open Classical in
/-- Contrast with `META/s1061-rq4-psd-necessity`: at its action
    `S(U,V) = if U = V then 1 else 0` (symmetric and nonnegative), s1061 proves that on
    `G = Multiplicative (ZMod 2)`, `d = 2`, `L = 1`, `β = 1` and the uniform measure the
    transfer matrix has NO pairing-symmetric square root. The bare-function property still
    holds there, and for every `G`, `d`, `L`, `β`, `μ`. This theorem claims nothing about
    symmetry of the root. -/
theorem s1061_action_squareRootProperty (d : ℕ) (G : Type*) [Group G]
    [TopologicalSpace G] [CompactSpace G] [MeasurableSpace G] (L : ℕ) (β : ℝ)
    (μ : MeasureTheory.Measure G) :
    TransferMatrixSquareRootProperty d G L β μ (fun U V => if U = V then 1 else 0) :=
  transferMatrixSquareRootProperty_always d G L β μ _

end Transfer

/-! ## Part D: controls that bracket `homogeneous_has_sqrt`

Two kernel-checked counterexamples to naive variants of the general theorem:
dropping homogeneity makes it false (`swap01_no_sqrt`), and asking for a LINEAR root makes
it false (`nilShift_no_linear_sqrt`). Together they locate the degeneracy: the axiom's
statement is a theorem because the transfer matrix is homogeneous AND the root is a bare
function. The section ends with `linearMap_has_setSqrt`, the general theorem specialised to
ℂ-linear maps (added in the repair round). -/

section Controls

/-- The transposition of `0` and `1` on `ℂ`, fixing every other point. -/
noncomputable def swap01 : ℂ → ℂ := ⇑(Equiv.swap (0 : ℂ) 1)

theorem swap01_zero : swap01 0 = 1 := by simp [swap01]

theorem swap01_one : swap01 1 = 0 := by simp [swap01]

/-- `swap01` is not ℂ-homogeneous: at `c = 0`, `v = 0` it would give `1 = 0`. -/
theorem swap01_not_homogeneous : ¬ ∀ (c : ℂ) (v : ℂ), swap01 (c • v) = c • swap01 v := by
  intro h
  have h00 := h 0 0
  rw [zero_smul, zero_smul, swap01_zero] at h00
  exact one_ne_zero h00

/-- **Homogeneity is load-bearing.** `swap01` has no functional square root: a root `g`
    commutes with `swap01`, so `g 0 ∈ {0, 1}` forces `g (g 0) ≠ 1`, and `g 0 ∉ {0, 1}`
    forces `g 1 = g 0`, hence `0 = g (g 1) = g (g 0) = 1`. -/
theorem swap01_no_sqrt : ¬ ∃ g : ℂ → ℂ, ∀ v, swap01 v = g (g v) := by
  rintro ⟨g, hg⟩
  have h0 : g (g 0) = 1 := by rw [← hg, swap01_zero]
  have h1 : g (g 1) = 0 := by rw [← hg, swap01_one]
  have hcomm : ∀ v, g (swap01 v) = swap01 (g v) := fun v => by rw [hg v, hg (g v)]
  have hg1 : g 1 = swap01 (g 0) := by rw [← swap01_zero, hcomm]
  by_cases ha0 : g 0 = 0
  · rw [ha0, ha0] at h0
    exact zero_ne_one h0
  · by_cases ha1 : g 0 = 1
    · rw [ha1, swap01_one] at hg1
      rw [ha1, hg1] at h0
      exact zero_ne_one h0
    · have hfix : swap01 (g 0) = g 0 := by
        simp only [swap01]
        exact Equiv.swap_apply_of_ne_of_ne ha0 ha1
      rw [hfix] at hg1
      rw [hg1, h0] at h1
      exact one_ne_zero h1

/-- The naive generalisation "every self-map of a ℂ-module has a functional square root"
    is false. -/
theorem not_every_selfMap_has_sqrt :
    ¬ ∀ f : ℂ → ℂ, ∃ g : ℂ → ℂ, ∀ v, f v = g (g v) :=
  fun h => swap01_no_sqrt (h swap01)

/-- The nilpotent shift `(x, y) ↦ (y, 0)` on `ℂ × ℂ`, a ℂ-linear map. -/
def nilShift : (ℂ × ℂ) →ₗ[ℂ] (ℂ × ℂ) where
  toFun v := (v.2, 0)
  map_add' _ _ := by ext <;> simp
  map_smul' _ _ := by ext <;> simp

theorem nilShift_apply (v : ℂ × ℂ) : nilShift v = (v.2, 0) := rfl

/-- `homogeneous_has_sqrt` on a concrete map: the nilpotent shift has a functional square
    root (by choice; nothing is claimed about its form). -/
theorem nilShift_has_sqrt : ∃ g : ℂ × ℂ → ℂ × ℂ, ∀ v, nilShift v = g (g v) :=
  homogeneous_has_sqrt (fun c v => nilShift.map_smul c v)

/-- **The root is necessarily a bare function.** The nilpotent shift has no ℂ-linear square
    root: writing `A = [[a, b], [c, d]]`, `A ∘ A = nilShift` forces `b (a + d) = 1`, hence
    `c = 0`, hence `a = d = 0`, contradicting `b (a + d) = 1`. -/
theorem nilShift_no_linear_sqrt :
    ¬ ∃ A : (ℂ × ℂ) →ₗ[ℂ] (ℂ × ℂ), ∀ v, nilShift v = A (A v) := by
  rintro ⟨A, hA⟩
  obtain ⟨⟨a, c⟩, hp⟩ : ∃ p, A (1, 0) = p := ⟨_, rfl⟩
  obtain ⟨⟨b, d⟩, hq⟩ : ∃ q, A (0, 1) = q := ⟨_, rfl⟩
  have hlin : ∀ x y : ℂ, A (x, y) = (x * a + y * b, x * c + y * d) := by
    intro x y
    have hxy : ((x, y) : ℂ × ℂ) = x • ((1 : ℂ), (0 : ℂ)) + y • ((0 : ℂ), (1 : ℂ)) := by
      ext <;> simp
    rw [hxy, map_add, map_smul, map_smul, hp, hq]
    ext <;> simp
  have h10 := hA (1, 0)
  have h01 := hA (0, 1)
  rw [hp, hlin] at h10
  rw [hq, hlin] at h01
  simp only [nilShift_apply, Prod.mk.injEq] at h10 h01
  obtain ⟨e1, e2⟩ := h10
  obtain ⟨e3, e4⟩ := h01
  have h3 : b * (a + d) = 1 := by linear_combination -e3
  have hc : c = 0 := by
    have h2 : c * (a + d) = 0 := by linear_combination -e2
    rcases mul_eq_zero.1 h2 with h | h
    · exact h
    · rw [h, mul_zero] at h3
      exact absurd h3 zero_ne_one
  subst hc
  have ha : a = 0 := by
    have : a * a = 0 := by linear_combination -e1
    exact mul_self_eq_zero.1 this
  have hd : d = 0 := by
    have : d * d = 0 := by linear_combination -e4
    exact mul_self_eq_zero.1 this
  subst ha
  subst hd
  have : (1 : ℂ) = 0 := by linear_combination -h3
  exact one_ne_zero this

/-- **Every ℂ-linear endomorphism has a set-theoretic square root.** For any ℂ-module `V`
    and any `A : V →ₗ[ℂ] V` there is a bare function `g : V → V` with `A v = g (g v)` for
    all `v`: `homogeneous_has_sqrt` applied to a linear map. Scope: complex scalars only
    (the proof uses that `ℂˣ` is uncountable); nothing is claimed over other fields, and
    `g` need not be linear (`nilShift_no_linear_sqrt`). -/
theorem linearMap_has_setSqrt {V : Type*} [AddCommGroup V] [Module ℂ V] (A : V →ₗ[ℂ] V) :
    ∃ g : V → V, ∀ v, A v = g (g v) :=
  homogeneous_has_sqrt (fun c v => A.map_smul c v)

end Controls

end PhysProof.S1062TransferSqrt

/-! ## Exact-type checks (the kernel compares the types) -/

section TypeChecks

universe uChk

-- the ported witness against the axiom, both directions
example : type_of% @PhysProof.Constructive.transferMatrix_spectral_square_root_exists.{uChk} :=
  @PhysProof.S1062TransferSqrt.transferMatrix_spectral_square_root_exists_proved.{uChk}
example : type_of% @PhysProof.S1062TransferSqrt.transferMatrix_spectral_square_root_exists_proved.{uChk} :=
  @PhysProof.Constructive.transferMatrix_spectral_square_root_exists.{uChk}
example : type_of% @PhysProof.Constructive.transferMatrix_spectral_square_root_exists.{uChk} :=
  @PhysProof.S1062TransferSqrt.transferMatrix_spectral_square_root_exists_verbatim.{uChk}
example : type_of% @PhysProof.S1062TransferSqrt.transferMatrix_spectral_square_root_exists_verbatim.{uChk} :=
  @PhysProof.Constructive.transferMatrix_spectral_square_root_exists.{uChk}

-- the consumer, both directions, and its hand-written copy
example : type_of% @PhysProof.Constructive.transferMatrix_positive_unconditional.{uChk} :=
  @PhysProof.S1062TransferSqrt.transferMatrix_positive_unconditional_proved.{uChk}
example : type_of% @PhysProof.S1062TransferSqrt.transferMatrix_positive_unconditional_proved.{uChk} :=
  @PhysProof.Constructive.transferMatrix_positive_unconditional.{uChk}
example : type_of% @PhysProof.Constructive.transferMatrix_positive_unconditional.{uChk} :=
  @PhysProof.S1062TransferSqrt.transferMatrix_positive_unconditional_verbatim.{uChk}
example : type_of% @PhysProof.S1062TransferSqrt.transferMatrix_positive_unconditional_verbatim.{uChk} :=
  @PhysProof.Constructive.transferMatrix_positive_unconditional.{uChk}

-- universe instances 0 and 1
example : type_of% @PhysProof.Constructive.transferMatrix_spectral_square_root_exists.{0} :=
  @PhysProof.S1062TransferSqrt.transferMatrix_spectral_square_root_exists_proved.{0}
example : type_of% @PhysProof.Constructive.transferMatrix_spectral_square_root_exists.{1} :=
  @PhysProof.S1062TransferSqrt.transferMatrix_spectral_square_root_exists_proved.{1}
example : type_of% @PhysProof.Constructive.transferMatrix_positive_unconditional.{0} :=
  @PhysProof.S1062TransferSqrt.transferMatrix_positive_unconditional_proved.{0}
example : type_of% @PhysProof.Constructive.transferMatrix_positive_unconditional.{1} :=
  @PhysProof.S1062TransferSqrt.transferMatrix_positive_unconditional_proved.{1}

end TypeChecks

/-! ## Concrete instances -/

-- The axiom's side conditions carry no load: `d = 0`, `L = 0`, `β = -1`, any `μ`, any action.
example (G : Type) [Group G] [TopologicalSpace G] [CompactSpace G] [MeasurableSpace G]
    (μ : MeasureTheory.Measure G)
    (S : (Fin ((0 - 1) * 0 ^ (0 - 1)) → G) → (Fin ((0 - 1) * 0 ^ (0 - 1)) → G) → ℝ) :
    PhysProof.Constructive.TransferMatrixSquareRootProperty 0 G 0 (-1) μ S :=
  PhysProof.S1062TransferSqrt.transferMatrixSquareRootProperty_always 0 G 0 (-1) μ S

-- A concrete group in the non-trivial branch of the consumer (`d = 2`, `L = 1`, one link):
-- `G = Unit`, `β = 1`, the Dirac measure, the zero action.
example : ∃ A : PhysProof.Constructive.SpatialLatticeHilbert 2 1 Unit →
      PhysProof.Constructive.SpatialLatticeHilbert 2 1 Unit,
    ∀ ψ, PhysProof.Constructive.transferMatrix Unit 2 1 1
      (MeasureTheory.Measure.dirac ()) (fun _ _ => 0) ψ = A (A ψ) :=
  PhysProof.S1062TransferSqrt.transferMatrix_positive_unconditional_proved 2 Unit 1 1 one_pos
    (MeasureTheory.Measure.dirac ()) (fun _ _ => 0)

-- The same instance through the general theorem, with `β = -1` (outside the consumer's
-- `0 < β`) and the constant action `S ≡ 7`.
example : PhysProof.Constructive.TransferMatrixSquareRootProperty 2 Unit 1 (-1)
    (MeasureTheory.Measure.dirac ()) (fun _ _ => 7) :=
  PhysProof.S1062TransferSqrt.transferMatrixSquareRootProperty_always 2 Unit 1 (-1) _ _

#check (PhysProof.S1062TransferSqrt.homogeneous_has_sqrt :
  (∀ (c : ℂ) (v : ℂ × ℂ), PhysProof.S1062TransferSqrt.nilShift (c • v) =
      c • PhysProof.S1062TransferSqrt.nilShift v) →
    ∃ g : ℂ × ℂ → ℂ × ℂ, ∀ v, PhysProof.S1062TransferSqrt.nilShift v = g (g v))
#check PhysProof.S1062TransferSqrt.swap01_no_sqrt
#check PhysProof.S1062TransferSqrt.nilShift_no_linear_sqrt
#check PhysProof.S1062TransferSqrt.linearMap_has_setSqrt
example : ∃ g : ℂ × ℂ → ℂ × ℂ, ∀ v, PhysProof.S1062TransferSqrt.nilShift v = g (g v) :=
  PhysProof.S1062TransferSqrt.linearMap_has_setSqrt PhysProof.S1062TransferSqrt.nilShift

/-! ## Elaborated signatures (for the receipt) -/

#check @PhysProof.Constructive.transferMatrix_spectral_square_root_exists
#check @PhysProof.Constructive.transferMatrix_positive_unconditional
#check @PhysProof.S1062TransferSqrt.transferMatrix_spectral_square_root_exists_proved
#check @PhysProof.S1062TransferSqrt.transferMatrix_positive_unconditional_proved

/-! ## Kernel evidence -/

#print axioms PhysProof.S1062TransferSqrt.fib_infinite
#print axioms PhysProof.S1062TransferSqrt.swap_isRight
#print axioms PhysProof.S1062TransferSqrt.exists_pairing
#print axioms PhysProof.S1062TransferSqrt.unit_smul_ne_zero
#print axioms PhysProof.S1062TransferSqrt.smul_left_cancel_of_ne
#print axioms PhysProof.S1062TransferSqrt.R_trans
#print axioms PhysProof.S1062TransferSqrt.compSetoid
#print axioms PhysProof.S1062TransferSqrt.f_zero
#print axioms PhysProof.S1062TransferSqrt.iterate_smul
#print axioms PhysProof.S1062TransferSqrt.usmul
#print axioms PhysProof.S1062TransferSqrt.R_usmul
#print axioms PhysProof.S1062TransferSqrt.cact
#print axioms PhysProof.S1062TransferSqrt.cact_mk
#print axioms PhysProof.S1062TransferSqrt.cact_mul
#print axioms PhysProof.S1062TransferSqrt.cact_one
#print axioms PhysProof.S1062TransferSqrt.orbSetoid
#print axioms PhysProof.S1062TransferSqrt.stab_countable
#print axioms PhysProof.S1062TransferSqrt.units_complex_not_countable
#print axioms PhysProof.S1062TransferSqrt.orbit_infinite
#print axioms PhysProof.S1062TransferSqrt.sqrtFun
#print axioms PhysProof.S1062TransferSqrt.homogeneous_has_sqrt
#print axioms PhysProof.S1062TransferSqrt.Tf
#print axioms PhysProof.S1062TransferSqrt.transferMatrix_homogeneous
#print axioms PhysProof.S1062TransferSqrt.transferMatrixSquareRootProperty_always
#print axioms PhysProof.S1062TransferSqrt.transferMatrix_spectral_square_root_exists_proved
#print axioms PhysProof.S1062TransferSqrt.transferMatrix_positive_unconditional_proved
#print axioms PhysProof.S1062TransferSqrt.transferMatrix_positive_unconditional_verbatim
#print axioms PhysProof.S1062TransferSqrt.transferMatrix_spectral_square_root_exists_verbatim
#print axioms PhysProof.S1062TransferSqrt.s1061_action_squareRootProperty
#print axioms PhysProof.S1062TransferSqrt.swap01
#print axioms PhysProof.S1062TransferSqrt.swap01_zero
#print axioms PhysProof.S1062TransferSqrt.swap01_one
#print axioms PhysProof.S1062TransferSqrt.swap01_not_homogeneous
#print axioms PhysProof.S1062TransferSqrt.swap01_no_sqrt
#print axioms PhysProof.S1062TransferSqrt.not_every_selfMap_has_sqrt
#print axioms PhysProof.S1062TransferSqrt.nilShift
#print axioms PhysProof.S1062TransferSqrt.nilShift_apply
#print axioms PhysProof.S1062TransferSqrt.nilShift_has_sqrt
#print axioms PhysProof.S1062TransferSqrt.nilShift_no_linear_sqrt
#print axioms PhysProof.S1062TransferSqrt.linearMap_has_setSqrt

assert_pure_kernel PhysProof.S1062TransferSqrt.fib_infinite
assert_pure_kernel PhysProof.S1062TransferSqrt.swap_isRight
assert_pure_kernel PhysProof.S1062TransferSqrt.exists_pairing
assert_pure_kernel PhysProof.S1062TransferSqrt.unit_smul_ne_zero
assert_pure_kernel PhysProof.S1062TransferSqrt.smul_left_cancel_of_ne
assert_pure_kernel PhysProof.S1062TransferSqrt.R_trans
assert_pure_kernel PhysProof.S1062TransferSqrt.compSetoid
assert_pure_kernel PhysProof.S1062TransferSqrt.f_zero
assert_pure_kernel PhysProof.S1062TransferSqrt.iterate_smul
assert_pure_kernel PhysProof.S1062TransferSqrt.usmul
assert_pure_kernel PhysProof.S1062TransferSqrt.R_usmul
assert_pure_kernel PhysProof.S1062TransferSqrt.cact
assert_pure_kernel PhysProof.S1062TransferSqrt.cact_mk
assert_pure_kernel PhysProof.S1062TransferSqrt.cact_mul
assert_pure_kernel PhysProof.S1062TransferSqrt.cact_one
assert_pure_kernel PhysProof.S1062TransferSqrt.orbSetoid
assert_pure_kernel PhysProof.S1062TransferSqrt.stab_countable
assert_pure_kernel PhysProof.S1062TransferSqrt.units_complex_not_countable
assert_pure_kernel PhysProof.S1062TransferSqrt.orbit_infinite
assert_pure_kernel PhysProof.S1062TransferSqrt.sqrtFun
assert_pure_kernel PhysProof.S1062TransferSqrt.homogeneous_has_sqrt
assert_pure_kernel PhysProof.S1062TransferSqrt.Tf
assert_pure_kernel PhysProof.S1062TransferSqrt.transferMatrix_homogeneous
assert_pure_kernel PhysProof.S1062TransferSqrt.transferMatrixSquareRootProperty_always
assert_pure_kernel PhysProof.S1062TransferSqrt.transferMatrix_spectral_square_root_exists_proved
assert_pure_kernel PhysProof.S1062TransferSqrt.transferMatrix_positive_unconditional_proved
assert_pure_kernel PhysProof.S1062TransferSqrt.transferMatrix_positive_unconditional_verbatim
assert_pure_kernel PhysProof.S1062TransferSqrt.transferMatrix_spectral_square_root_exists_verbatim
assert_pure_kernel PhysProof.S1062TransferSqrt.s1061_action_squareRootProperty
assert_pure_kernel PhysProof.S1062TransferSqrt.swap01
assert_pure_kernel PhysProof.S1062TransferSqrt.swap01_zero
assert_pure_kernel PhysProof.S1062TransferSqrt.swap01_one
assert_pure_kernel PhysProof.S1062TransferSqrt.swap01_not_homogeneous
assert_pure_kernel PhysProof.S1062TransferSqrt.swap01_no_sqrt
assert_pure_kernel PhysProof.S1062TransferSqrt.not_every_selfMap_has_sqrt
assert_pure_kernel PhysProof.S1062TransferSqrt.nilShift
assert_pure_kernel PhysProof.S1062TransferSqrt.nilShift_apply
assert_pure_kernel PhysProof.S1062TransferSqrt.nilShift_has_sqrt
assert_pure_kernel PhysProof.S1062TransferSqrt.nilShift_no_linear_sqrt
assert_pure_kernel PhysProof.S1062TransferSqrt.linearMap_has_setSqrt
