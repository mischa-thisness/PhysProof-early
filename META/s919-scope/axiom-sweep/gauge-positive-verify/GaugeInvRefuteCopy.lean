import PhysProof.Geometry.FiberBundle.GaugeTransformation
set_option autoImplicit false

/-!
# Scratch (s919): `gaugeElement_inv_continuous_axiom` is false as stated

`PrincipalBundle` (PrincipalBundle.lean:172) asks for a continuous projection, a
continuous action, freeness and fibrewise transitivity. It does not ask for the
division map `(p, q) ↦ g` (with `g • p = q`) to be continuous, and it has no local
triviality. Without that, the gauge element of a continuous gauge transformation
need not be continuous, and neither need its inverse.

Counter-model.
* Structure group `G = Perm ℚ` with the discrete topology (a topological group).
* Total space `P = Perm ℚ`, `G` acting by left multiplication, base `Unit`.
* Topology on `P`: `U` is open iff it is closed under right multiplication by the
  integer translations `Htr = {x ↦ x + n}`. Every left translation preserves this,
  so the action is continuous.
* `σ x = 2 x`. Conjugation `h ↦ σ h σ⁻¹` maps `Htr` into itself (`x + n ↦ x + 2n`),
  `h ↦ σ⁻¹ h σ` does not (`x + 1 ↦ x + 1/2`).
* `f p = p σ⁻¹` is a gauge transformation: continuous (first fact), covers the
  identity, equivariant. Its gauge element is `p σ⁻¹ p⁻¹`, so the axiom's map
  `p ↦ (gaugeElement p)⁻¹ • p` is `p ↦ p σ`, which is not continuous: the preimage
  of the open set `Htr` contains `σ⁻¹` but not `σ⁻¹ τ` (second fact).

The axiom is private, so this file reaches it through the public
`GaugeTransformation.inv'`, whose `continuous_toFun` field is the axiom.
-/

open PhysProof

namespace GaugeInvRefuteCopy

/-- Structure group: permutations of `ℚ`. -/
def G : Type := Equiv.Perm ℚ
instance : Group G := inferInstanceAs (Group (Equiv.Perm ℚ))
instance : TopologicalSpace G := ⊥
instance : DiscreteTopology G := ⟨rfl⟩

/-- Total space: a second copy of `Perm ℚ`. -/
def P : Type := Equiv.Perm ℚ

/-- The integer translations `x ↦ x + n`. -/
def Htr : Set (Equiv.Perm ℚ) := {h | ∃ n : ℤ, ∀ x, h x = x + n}

/-- Right multiplication of a point of `P` by a permutation. -/
def rmul (p : P) (h : Equiv.Perm ℚ) : P := (show Equiv.Perm ℚ from p) * h

instance : MulAction G P where
  smul g p := (show Equiv.Perm ℚ from g) * (show Equiv.Perm ℚ from p)
  one_smul p := one_mul (show Equiv.Perm ℚ from p)
  mul_smul g h p := mul_assoc (show Equiv.Perm ℚ from g) h p

/-- `U` is open iff it is closed under right multiplication by `Htr`. -/
instance topP : TopologicalSpace P where
  IsOpen U := ∀ x ∈ U, ∀ h ∈ Htr, rmul x h ∈ U
  isOpen_univ := fun _ _ _ _ => Set.mem_univ _
  isOpen_inter := fun _ _ hU hV x hx h hh => ⟨hU x hx.1 h hh, hV x hx.2 h hh⟩
  isOpen_sUnion := fun S hS x hx h hh => by
    obtain ⟨U, hUS, hxU⟩ := hx
    exact ⟨U, hUS, hS U hUS x hxU h hh⟩

theorem isOpen_P {U : Set P} : IsOpen U ↔ ∀ x ∈ U, ∀ h ∈ Htr, rmul x h ∈ U := Iff.rfl

/-- Doubling. -/
def σ : Equiv.Perm ℚ where
  toFun x := 2 * x
  invFun x := x / 2
  left_inv x := by simp
  right_inv x := by simp only; ring

/-- Unit translation. -/
def τ : Equiv.Perm ℚ := Equiv.addRight 1

theorem σ_apply (x : ℚ) : σ x = 2 * x := rfl
theorem σ_inv_apply (x : ℚ) : σ⁻¹ x = x / 2 := rfl
theorem τ_apply (x : ℚ) : τ x = x + 1 := rfl

theorem τ_mem : τ ∈ Htr := ⟨1, fun x => by simp [τ_apply]⟩
theorem one_mem : (1 : Equiv.Perm ℚ) ∈ Htr := ⟨0, fun x => by simp⟩

/-- `σ h σ⁻¹ ∈ Htr` for `h ∈ Htr`: `x + n ↦ x + 2n`. -/
theorem conj_mem {h : Equiv.Perm ℚ} (hh : h ∈ Htr) : σ * h * σ⁻¹ ∈ Htr := by
  obtain ⟨n, hn⟩ := hh
  refine ⟨2 * n, fun x => ?_⟩
  simp only [Equiv.Perm.mul_apply, σ_inv_apply, hn, σ_apply]
  push_cast; ring

/-- `σ⁻¹ τ σ ∉ Htr`: it is `x ↦ x + 1/2`. -/
theorem conj_not_mem : σ⁻¹ * τ * σ ∉ Htr := by
  rintro ⟨n, hn⟩
  have h0 := hn 0
  simp only [Equiv.Perm.mul_apply, σ_apply, τ_apply, σ_inv_apply] at h0
  norm_num at h0
  -- h0 : 1/2 = n
  have h2 : ((2 * n : ℤ) : ℚ) = 1 := by push_cast; linarith
  have : 2 * n = 1 := by exact_mod_cast h2
  omega

/-- The bundle over a point. -/
noncomputable def PB : PrincipalBundle G P Unit where
  proj := fun _ => ()
  proj_continuous := continuous_const
  proj_surjective := fun _ => ⟨(1 : Equiv.Perm ℚ), rfl⟩
  action_continuous := by
    refine continuous_prod_of_discrete_left.mpr fun g => ?_
    refine continuous_def.mpr fun U hU => ?_
    rw [isOpen_P] at hU ⊢
    intro x hx h hh
    have := hU _ hx h hh
    simp only [Set.mem_preimage] at hx ⊢
    change (show Equiv.Perm ℚ from g) * ((show Equiv.Perm ℚ from x) * h) ∈ U
    change (show Equiv.Perm ℚ from g) * (show Equiv.Perm ℚ from x) * h ∈ U at this
    rwa [mul_assoc] at this
  action_preserves_fiber := fun _ _ => rfl
  action_free := fun p g hg => by
    change (show Equiv.Perm ℚ from g) * (show Equiv.Perm ℚ from p) = p at hg
    exact mul_eq_right.mp hg
  action_transitive := fun p q _ =>
    ⟨(show Equiv.Perm ℚ from q) * (show Equiv.Perm ℚ from p)⁻¹, by
      change (show Equiv.Perm ℚ from q) * (show Equiv.Perm ℚ from p)⁻¹ *
        (show Equiv.Perm ℚ from p) = q
      group⟩

/-- `f p = p σ⁻¹`: a continuous, fibre-preserving, equivariant automorphism. -/
noncomputable def f : GaugeTransformation PB where
  toFun p := rmul p σ⁻¹
  continuous_toFun := by
    refine continuous_def.mpr fun U hU => ?_
    rw [isOpen_P] at hU ⊢
    intro x hx h hh
    simp only [Set.mem_preimage] at hx ⊢
    have := hU _ hx _ (conj_mem hh)
    change (show Equiv.Perm ℚ from x) * σ⁻¹ * (σ * h * σ⁻¹) ∈ U at this
    change (show Equiv.Perm ℚ from x) * h * σ⁻¹ ∈ U
    convert this using 1
    group
  covers_id := fun _ => rfl
  equivariant := fun p g => by
    change (show Equiv.Perm ℚ from g) * (show Equiv.Perm ℚ from p) * σ⁻¹ =
      (show Equiv.Perm ℚ from g) * ((show Equiv.Perm ℚ from p) * σ⁻¹)
    exact mul_assoc _ _ _

/-- The gauge element of `f` at `p` is `p σ⁻¹ p⁻¹`. -/
theorem gaugeElement_f (p : P) :
    f.gaugeElement p = (show Equiv.Perm ℚ from p) * σ⁻¹ * (show Equiv.Perm ℚ from p)⁻¹ := by
  symm
  apply GaugeTransformation.gaugeElement_unique
  change (show Equiv.Perm ℚ from p) * σ⁻¹ * (show Equiv.Perm ℚ from p)⁻¹ *
    (show Equiv.Perm ℚ from p) = (show Equiv.Perm ℚ from p) * σ⁻¹
  group

/-- The map the axiom asserts continuous is `p ↦ p σ`. -/
theorem inv'_toFun : (GaugeTransformation.inv' f).toFun = fun p => rmul p σ := by
  funext p
  change (f.gaugeElement p)⁻¹ • p = rmul p σ
  rw [gaugeElement_f]
  change ((show Equiv.Perm ℚ from p) * σ⁻¹ * (show Equiv.Perm ℚ from p)⁻¹)⁻¹ *
    (show Equiv.Perm ℚ from p) = (show Equiv.Perm ℚ from p) * σ
  group

/-- `p ↦ p σ` is not continuous for `topP`. -/
theorem rmul_σ_not_continuous : ¬ Continuous (fun p : P => rmul p σ) := by
  intro hc
  have hopen : IsOpen (show Set P from Htr) := by
    rw [isOpen_P]
    rintro x ⟨m, hm⟩ h ⟨n, hn⟩
    refine ⟨m + n, fun y => ?_⟩
    change (show Equiv.Perm ℚ from x) (h y) = y + ((m + n : ℤ) : ℚ)
    rw [hn, hm]; push_cast; ring
  have hpre := hc.isOpen_preimage _ hopen
  rw [isOpen_P] at hpre
  have hmem : (show P from (σ⁻¹ : Equiv.Perm ℚ)) ∈ (fun p : P => rmul p σ) ⁻¹' (show Set P from Htr) := by
    simp only [Set.mem_preimage]
    change σ⁻¹ * σ ∈ Htr
    rw [inv_mul_cancel]; exact one_mem
  have := hpre _ hmem τ τ_mem
  simp only [Set.mem_preimage] at this
  exact conj_not_mem this

/-- **`gaugeElement_inv_continuous_axiom` derives `False`.** -/
theorem gaugeElement_inv_continuous_axiom_yields_false : False := by
  have hc := (GaugeTransformation.inv' f).continuous_toFun
  rw [inv'_toFun] at hc
  exact rmul_σ_not_continuous hc

#print axioms gaugeElement_inv_continuous_axiom_yields_false
#print axioms rmul_σ_not_continuous
#print axioms f

end GaugeInvRefuteCopy
