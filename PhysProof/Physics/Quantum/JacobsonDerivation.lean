/- @dashboard
id: jacobson_derivation
label: Jacobson Derivation
phase: 6
difficulty: hard
blocks: pregeometry_target
blockedBy: bekenstein_bound, lcqft
desc: Einstein's field equations derived from thermodynamics — Clausius + Bekenstein + Raychaudhuri → G_μν = 8πG T_μν
relevance: Jacobson (1995) showed Einstein's equations are an EQUATION OF STATE — they follow from applying dQ = TdS to every local Rindler horizon with the Bekenstein entropy-area law. This is the most stunning "It from Bit" result in gravity: GR emerges from information-theoretic assumptions. PhysProof already has the Bekenstein bound (BekensteinBound.lean) and Landauer's principle (DigitalPhysicsBootstrap.lean) — Jacobson's derivation is the missing link connecting them to gravity.
diffRationale: Hard. The logical chain (Clausius + Unruh + Bekenstein + Raychaudhuri → Einstein) is beautiful but requires Lorentzian geometry objects not in Mathlib.
ref: Jacobson, Phys. Rev. Lett. 75 (1995) 1260
url: https://en.wikipedia.org/wiki/Jacobson%27s_thermodynamic_derivation
links:
  - Jacobson (1995) | https://doi.org/10.1103/PhysRevLett.75.1260 | paper
  - Padmanabhan, Thermodynamical aspects of gravity (2010) | https://arxiv.org/abs/0911.5004 | paper
  - Verlinde, On the origin of gravity (2011) | https://arxiv.org/abs/1001.0785 | paper
  - Unruh effect (Wikipedia) | https://en.wikipedia.org/wiki/Unruh_effect | wiki
  - Raychaudhuri equation (Wikipedia) | https://en.wikipedia.org/wiki/Raychaudhuri_equation | wiki
-/
/- NARRATIVE
Jacobson (1995) showed that Einstein's field equations are an equation of state: they
follow from applying the Clausius relation dQ = TdS to every local Rindler horizon, using
the Unruh temperature T = hbar*a/(2*pi*c) and the Bekenstein entropy-area law dS = eta*dA.
Combined with the Raychaudhuri equation for area change under null congruences, the
Clausius relation on ALL null vectors forces R_mu_nu = 8*pi*G*T_mu_nu + f*g_mu_nu. This
file formalizes the argument in three layers: Lorentzian bilinear forms with the Minkowski
metric, the polarization identity and null-determines-tensor lemma (if B vanishes on all
null vectors then B = f*eta), and Jacobson's main theorem reducing the Einstein equations
to thermodynamics. All three layers are proved sorry-free: the null-orthogonal-vanish
lemma, the full null-determines-tensor lemma (a ~250-line coordinate proof using
Pythagorean-triple null vectors, session 166), and Jacobson's main theorem
jacobson_einstein_from_thermodynamics. Session 613 retired the GravityIsEquationOfStateHolds
axiom by defining it as the genuine universally-quantified Jacobson statement and proving it
from that theorem; the only remaining axiom is VerlindeEntropicGravityHolds (no in-house
proven counterpart — it needs holographic-screen surface integrals absent from Mathlib).
-/

/- PLAIN
Imagine a stretchy sheet laid over a plain background grid (the metric), and you only ever test how much it gives along the two special slanted directions where a forward push and a sideways pull exactly cancel — the light-cone diagonals. The proved core here shows that if the sheet never budges along any of those balanced directions (each diagonal reads a clean zero), then it can only be stretching like the plain grid itself, scaled by **one overall number**. That single algebraic fact is what lets you squeeze Einstein's gravity equation out of nothing but heat-and-entropy bookkeeping on tiny horizons. The file calls that step **null-determines-tensor**.
confidence: 65
breaks: The X reads as a flat 2D light cone, but the real null set is a 3D cone in 4D Lorentzian spacetime, and the drawing shows only the algebraic core — the assumed Clausius/Unruh/Bekenstein thermodynamic chain (the hypothesis, not a derived fact) is not depicted.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="20" y="20" width="40" height="40" stroke="var(--text2)"/>
  <line x1="40" y1="20" x2="40" y2="60" stroke="var(--text2)"/>
  <line x1="20" y1="40" x2="60" y2="40" stroke="var(--text2)"/>
  <line x1="20" y1="20" x2="60" y2="60" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="60" y1="20" x2="20" y2="60" stroke="var(--green)" stroke-width="2.4"/>
  <circle cx="20" cy="20" r="2.8" stroke="var(--green)"/>
  <circle cx="60" cy="60" r="2.8" stroke="var(--green)"/>
  <circle cx="60" cy="20" r="2.8" stroke="var(--green)"/>
  <circle cx="20" cy="60" r="2.8" stroke="var(--green)"/>
  <circle cx="40" cy="40" r="4" stroke="var(--amber)"/>
</svg>
-/
/- REFERENCES
PAPER: Padmanabhan, Rep. Prog. Phys. 73 (2010) 046901, Section 3.2
  url: https://doi.org/10.1088/0034-4885/73/4/046901
  doi: 10.1088/0034-4885/73/4/046901
  arxiv: 0911.5004v2
  abstract: The fact that one can associate thermodynamic properties with horizons brings together principles of quantum theory, gravitation and thermodynamics and possibly offers a window to the nature of quantum geometry. This review discusses certain aspec...
  cited_by: 748
  open_access: https://doi.org/10.1088/0034-4885/73/4/046901

PAPER: Jacobson, Phys. Rev. Lett. 75 (1995) 1260
  url: https://doi.org/10.1103/physrevlett.103.209903
  doi: 10.1103/physrevlett.103.209903
  cited_by: 48
-/

import PhysProof.Linter
import PhysProof.Physics.Quantum.BekensteinBound
import PhysProof.Util.AssertPureKernel
import Mathlib.Util.AssertNoSorry
/-!
# Jacobson's Derivation: Einstein Equations from Thermodynamics

Jacobson (1995) showed that Einstein's field equations can be derived from
thermodynamic principles applied to local causal horizons:

**The logical chain:**
1. **Clausius relation**: δQ = T δS (first law of thermodynamics)
2. **Unruh temperature**: T = ℏa/(2πc) (accelerated observers see thermal radiation)
3. **Bekenstein entropy**: δS = η δA (entropy proportional to horizon area)
4. **Raychaudhuri equation**: δA = -R_μν k^μ k^ν dλ dA (area change from curvature)
5. **Combine 1-4**: R_μν k^μ k^ν = 8πG T_μν k^μ k^ν for all null k^μ
6. **Since this holds for ALL null vectors**: G_μν = 8πG T_μν (Einstein equations!)

**The deep meaning**: gravity is NOT a fundamental force. It is an emergent
thermodynamic phenomenon — the "equation of state" of spacetime, analogous
to PV = NkT for an ideal gas.

## Connection to It from Bit

Jacobson's derivation is the most concrete realization of "It from Bit" for gravity:
- The "bits" are the Bekenstein entropy S = A/(4ℏG) on local horizons
- The "it" is the Einstein tensor G_μν (the geometry of spacetime)
- The derivation shows: bits (horizon entropy) → it (spacetime curvature)

Combined with the Bekenstein bound (BekensteinBound.lean), this gives a complete
"It from Bit" picture: information content determines geometry, and geometry
constrains information content.

## Mathematical structure

The file formalizes three layers:

1. **Lorentzian bilinear forms** — symmetric bilinear forms on ℝ⁴ with a
   distinguished Lorentzian metric η = diag(-1,1,1,1). Null vectors are
   vectors with η(k,k) = 0.

2. **The null-determines-tensor lemma** — if two symmetric bilinear forms
   agree on all null vectors (B₁(k,k) = B₂(k,k) for all k with η(k,k) = 0),
   then they differ by a scalar multiple of the metric: B₁ - B₂ = f·η.
   This is the KEY algebraic step in Jacobson's argument.

3. **Jacobson's theorem** — the Clausius relation δQ = TδS applied to all
   local Rindler horizons (encoded as "for all null k") forces the Ricci
   tensor to satisfy R_μν = 8πG T_μν + f g_μν, which by the Bianchi
   identity yields the full Einstein equations.
-/

set_option autoImplicit false

namespace PhysProof.Jacobson

-- ============================================================
-- LORENTZIAN GEOMETRY AXIOMATICS
-- ============================================================

/-- A symmetric bilinear form on ℝ⁴.

Represents a rank-2 symmetric tensor in 4D spacetime.
Used for the metric g_μν, Ricci tensor R_μν, and stress-energy T_μν. -/
structure SymBilinForm where
  /-- The bilinear form as a function of two vectors. -/
  toFun : (Fin 4 → ℝ) → (Fin 4 → ℝ) → ℝ
  /-- Symmetry: B(u,v) = B(v,u). -/
  symm : ∀ u v, toFun u v = toFun v u
  /-- Bilinearity in the first argument. -/
  bilin_left : ∀ (a : ℝ) (u v w : Fin 4 → ℝ),
    toFun (a • u + v) w = a * toFun u w + toFun v w
  /-- Bilinearity in the second argument (follows from symm + bilin_left,
  but stated for convenience). -/
  bilin_right : ∀ (a : ℝ) (u v w : Fin 4 → ℝ),
    toFun u (a • v + w) = a * toFun u v + toFun u w

/-- Evaluate a symmetric bilinear form on a single vector: B(v,v). -/
def SymBilinForm.eval (B : SymBilinForm) (v : Fin 4 → ℝ) : ℝ :=
  B.toFun v v

/-- The Minkowski metric η = diag(-1, 1, 1, 1).

This is the flat-spacetime metric. In Jacobson's argument, we work
at a point p where the metric is locally Minkowski (equivalence principle).
The null condition η(k,k) = 0 defines local light cones. -/
noncomputable def minkowskiMetric : SymBilinForm where
  toFun u v := -u 0 * v 0 + u 1 * v 1 + u 2 * v 2 + u 3 * v 3
  symm := by intro u v; ring
  bilin_left := by intro a u v w; simp [Pi.smul_apply, Pi.add_apply, smul_eq_mul]; ring
  bilin_right := by intro a u v w; simp [Pi.smul_apply, Pi.add_apply, smul_eq_mul]; ring

/-- A vector is null if η(k,k) = 0. -/
def isNull (k : Fin 4 → ℝ) : Prop :=
  minkowskiMetric.eval k = 0

/-- Scale a SymBilinForm by a scalar. -/
noncomputable def SymBilinForm.smul (c : ℝ) (B : SymBilinForm) : SymBilinForm where
  toFun u v := c * B.toFun u v
  symm := by intro u v; simp [B.symm]
  bilin_left := by intro a u v w; simp [B.bilin_left]; ring
  bilin_right := by intro a u v w; simp [B.bilin_right]; ring

/-- Add two SymBilinForms. -/
noncomputable def SymBilinForm.add (B₁ B₂ : SymBilinForm) : SymBilinForm where
  toFun u v := B₁.toFun u v + B₂.toFun u v
  symm := by intro u v; simp [B₁.symm, B₂.symm]
  bilin_left := by intro a u v w; simp [B₁.bilin_left, B₂.bilin_left]; ring
  bilin_right := by intro a u v w; simp [B₁.bilin_right, B₂.bilin_right]; ring

/-- Subtract two SymBilinForms. -/
noncomputable def SymBilinForm.sub (B₁ B₂ : SymBilinForm) : SymBilinForm where
  toFun u v := B₁.toFun u v - B₂.toFun u v
  symm := by intro u v; simp [B₁.symm, B₂.symm]
  bilin_left := by intro a u v w; simp [B₁.bilin_left, B₂.bilin_left]; ring
  bilin_right := by intro a u v w; simp [B₁.bilin_right, B₂.bilin_right]; ring

-- ============================================================
-- THE KEY ALGEBRAIC LEMMA
-- ============================================================

/-! ### Bilinearity helpers and polarization

These lemmas extract individual bilinearity properties from the
axioms of `SymBilinForm`, enabling clean proofs of the polarization
identity and the null-determines-tensor lemma. -/

/-- Bilinearity helper: B(u + v, w) = B(u, w) + B(v, w). -/
theorem SymBilinForm.add_left (B : SymBilinForm) (u v w : Fin 4 → ℝ) :
    B.toFun (u + v) w = B.toFun u w + B.toFun v w := by
  have := B.bilin_left 1 u v w
  simp only [one_smul, one_mul] at this
  exact this

/-- Bilinearity helper: B(u, v + w) = B(u, v) + B(u, w). -/
theorem SymBilinForm.add_right (B : SymBilinForm) (u v w : Fin 4 → ℝ) :
    B.toFun u (v + w) = B.toFun u v + B.toFun u w := by
  have := B.bilin_right 1 u v w
  simp only [one_smul, one_mul] at this
  exact this

/-- B(0, w) = 0 for any bilinear form. -/
theorem SymBilinForm.zero_left (B : SymBilinForm) (w : Fin 4 → ℝ) :
    B.toFun 0 w = 0 := by
  -- Use bilin_left with a=1, u=0, v=0:
  -- B(1 • 0 + 0, w) = 1 * B(0, w) + B(0, w)
  -- i.e., B(0, w) = 2 * B(0, w), so B(0, w) = 0
  have h := B.bilin_left 1 0 0 w
  simp only [one_smul, add_zero, one_mul] at h
  -- h : B.toFun 0 w = B.toFun 0 w + B.toFun 0 w
  linarith

/-- B(u, 0) = 0 for any bilinear form. -/
theorem SymBilinForm.zero_right (B : SymBilinForm) (u : Fin 4 → ℝ) :
    B.toFun u 0 = 0 := by
  rw [B.symm]; exact B.zero_left u

/-- Bilinearity helper: B(a • u, w) = a * B(u, w). -/
theorem SymBilinForm.smul_left (B : SymBilinForm) (a : ℝ) (u w : Fin 4 → ℝ) :
    B.toFun (a • u) w = a * B.toFun u w := by
  have h := B.bilin_left a u 0 w
  simp only [add_zero] at h
  rw [B.zero_left] at h
  linarith

/-- Bilinearity helper: B(u, a • v) = a * B(u, v). -/
theorem SymBilinForm.smul_right (B : SymBilinForm) (a : ℝ) (u v : Fin 4 → ℝ) :
    B.toFun u (a • v) = a * B.toFun u v := by
  have h := B.bilin_right a u v 0
  simp only [add_zero] at h
  rw [B.zero_right] at h
  linarith

/-- B(u - v, w) = B(u, w) - B(v, w). -/
theorem SymBilinForm.sub_left (B : SymBilinForm) (u v w : Fin 4 → ℝ) :
    B.toFun (u - v) w = B.toFun u w - B.toFun v w := by
  have : u - v = u + (-1 : ℝ) • v := by ext i; simp [sub_eq_add_neg]
  rw [this, B.add_left, B.smul_left]
  ring

/-- B(u, v - w) = B(u, v) - B(u, w). -/
theorem SymBilinForm.sub_right (B : SymBilinForm) (u v w : Fin 4 → ℝ) :
    B.toFun u (v - w) = B.toFun u v - B.toFun u w := by
  have : v - w = v + (-1 : ℝ) • w := by ext i; simp [sub_eq_add_neg]
  rw [this, B.add_right, B.smul_right]
  ring

/-- Polarization identity for symmetric bilinear forms:
4 * B(u,v) = B(u+v, u+v) - B(u-v, u-v). -/
theorem SymBilinForm.polarization (B : SymBilinForm) (u v : Fin 4 → ℝ) :
    4 * B.toFun u v = B.eval (u + v) - B.eval (u - v) := by
  unfold SymBilinForm.eval
  rw [B.add_left u v (u + v), B.add_right u u v, B.add_right v u v,
      B.sub_left u v (u - v), B.sub_right u u v, B.sub_right v u v]
  have hsymm := B.symm u v
  linarith

/-- If B vanishes on all null vectors then B(u,v) = 0 whenever u, v are
both null and η-orthogonal (η(u,v) = 0). This is the first step of the
null-determines-tensor proof. -/
theorem null_orthogonal_vanish (B : SymBilinForm)
    (hB : ∀ k : Fin 4 → ℝ, isNull k → B.eval k = 0)
    (u v : Fin 4 → ℝ) (hu : isNull u) (hv : isNull v)
    (horth : minkowskiMetric.toFun u v = 0) :
    B.toFun u v = 0 := by
  -- u + v is null since η(u+v, u+v) = η(u,u) + 2η(u,v) + η(v,v) = 0+0+0
  have huv_null : isNull (u + v) := by
    unfold isNull SymBilinForm.eval at hu hv ⊢
    rw [minkowskiMetric.add_left u v (u + v), minkowskiMetric.add_right u u v,
        minkowskiMetric.add_right v u v]
    have hsymm := minkowskiMetric.symm v u
    linarith
  -- Similarly u - v is null
  have umv_null : isNull (u - v) := by
    unfold isNull SymBilinForm.eval at hu hv ⊢
    rw [minkowskiMetric.sub_left u v (u - v), minkowskiMetric.sub_right u u v,
        minkowskiMetric.sub_right v u v]
    have hsymm := minkowskiMetric.symm v u
    linarith
  -- By polarization: 4*B(u,v) = B(u+v, u+v) - B(u-v, u-v)
  have hpol := B.polarization u v
  -- Both B(u+v, u+v) and B(u-v, u-v) vanish by hypothesis
  rw [hB (u + v) huv_null, hB (u - v) umv_null] at hpol
  linarith

/-- **The Null-Determines-Tensor Lemma.**

If a symmetric bilinear form B vanishes on all null vectors
(B(k,k) = 0 whenever η(k,k) = 0), then B is proportional to the
metric: B = f · η for some scalar f.

This is the mathematical heart of Jacobson's argument.

**Reference:** Jacobson (1995), Eq. (6)-(7);
Padmanabhan, Rep. Prog. Phys. 73 (2010) 046901, Section 3.2. -/
theorem null_determines_tensor (B : SymBilinForm)
    (hB : ∀ k : Fin 4 → ℝ, isNull k → B.eval k = 0) :
    ∃ f : ℝ, ∀ u v : Fin 4 → ℝ,
      B.toFun u v = f * minkowskiMetric.toFun u v := by
  -- Abbreviations for basis vectors
  let e : Fin 4 → (Fin 4 → ℝ) := fun i => Pi.single i 1
  -- Define f = -B(e₀, e₀) so that B(e₀,e₀) = -f = f * η(e₀,e₀)
  set f := -(B.toFun (e 0) (e 0))
  -- ================================================================
  -- Step 1: Extract all B(eᵢ, eⱼ) using null vector evaluations
  -- ================================================================
  -- Helper: evaluate B on a specific vector via hB
  -- First, establish B(eᵢ,eᵢ) values and off-diagonal vanishing
  -- Null vector (1,1,0,0): isNull, B.eval = 0
  have null_1100 : isNull (fun | 0 => 1 | 1 => 1 | 2 => 0 | 3 => 0) := by
    unfold isNull SymBilinForm.eval minkowskiMetric; norm_num
  have hB_1100 := hB _ null_1100
  -- Null vector (1,-1,0,0)
  have null_1m100 : isNull (fun | 0 => 1 | 1 => -1 | 2 => 0 | 3 => 0) := by
    unfold isNull SymBilinForm.eval minkowskiMetric; norm_num
  have hB_1m100 := hB _ null_1m100
  -- Null vector (1,0,1,0)
  have null_1010 : isNull (fun | 0 => 1 | 1 => 0 | 2 => 1 | 3 => 0) := by
    unfold isNull SymBilinForm.eval minkowskiMetric; norm_num
  have hB_1010 := hB _ null_1010
  -- Null vector (1,0,-1,0)
  have null_10m10 : isNull (fun | 0 => 1 | 1 => 0 | 2 => -1 | 3 => 0) := by
    unfold isNull SymBilinForm.eval minkowskiMetric; norm_num
  have hB_10m10 := hB _ null_10m10
  -- Null vector (1,0,0,1)
  have null_1001 : isNull (fun | 0 => 1 | 1 => 0 | 2 => 0 | 3 => 1) := by
    unfold isNull SymBilinForm.eval minkowskiMetric; norm_num
  have hB_1001 := hB _ null_1001
  -- Null vector (1,0,0,-1)
  have null_100m1 : isNull (fun | 0 => 1 | 1 => 0 | 2 => 0 | 3 => -1) := by
    unfold isNull SymBilinForm.eval minkowskiMetric; norm_num
  have hB_100m1 := hB _ null_100m1
  -- Null vector (0,1,0,0): isNull since η = -0+1+0+0 = 1 ≠ 0 -- NOT null
  -- We need (1,1,0,0) and (1,-1,0,0) to get B₀₁ and B₀₀+B₁₁
  -- Expand B.eval on these vectors using bilinearity
  -- B((1,1,0,0)) = B(e₀+e₁, e₀+e₁) = B(e₀,e₀) + 2*B(e₀,e₁) + B(e₁,e₁)
  -- First, show (1,1,0,0) = e 0 + e 1
  have vec_1100 : (fun | (0 : Fin 4) => (1 : ℝ) | 1 => 1 | 2 => 0 | 3 => 0) = e 0 + e 1 := by
    ext i; fin_cases i <;> simp [e, Pi.single_apply, Pi.add_apply]
  have vec_1m100 : (fun | (0 : Fin 4) => (1 : ℝ) | 1 => -1 | 2 => 0 | 3 => 0) = e 0 - e 1 := by
    ext i; fin_cases i <;> simp [e, Pi.single_apply, Pi.sub_apply]
  have vec_1010 : (fun | (0 : Fin 4) => (1 : ℝ) | 1 => 0 | 2 => 1 | 3 => 0) = e 0 + e 2 := by
    ext i; fin_cases i <;> simp [e, Pi.single_apply, Pi.add_apply]
  have vec_10m10 : (fun | (0 : Fin 4) => (1 : ℝ) | 1 => 0 | 2 => -1 | 3 => 0) = e 0 - e 2 := by
    ext i; fin_cases i <;> simp [e, Pi.single_apply, Pi.sub_apply]
  have vec_1001 : (fun | (0 : Fin 4) => (1 : ℝ) | 1 => 0 | 2 => 0 | 3 => 1) = e 0 + e 3 := by
    ext i; fin_cases i <;> simp [e, Pi.single_apply, Pi.add_apply]
  have vec_100m1 : (fun | (0 : Fin 4) => (1 : ℝ) | 1 => 0 | 2 => 0 | 3 => -1) = e 0 - e 3 := by
    ext i; fin_cases i <;> simp [e, Pi.single_apply, Pi.sub_apply]
  -- Expand B.eval using add_left/add_right and sub_left/sub_right
  simp only [SymBilinForm.eval] at hB_1100 hB_1m100 hB_1010 hB_10m10 hB_1001 hB_100m1
  rw [vec_1100] at hB_1100
  rw [vec_1m100] at hB_1m100
  rw [vec_1010] at hB_1010
  rw [vec_10m10] at hB_10m10
  rw [vec_1001] at hB_1001
  rw [vec_100m1] at hB_100m1
  -- Expand bilinear form on sums/differences
  rw [B.add_left, B.add_right (e 0) (e 0) (e 1), B.add_right (e 1) (e 0) (e 1)] at hB_1100
  rw [B.sub_left, B.sub_right (e 0) (e 0) (e 1), B.sub_right (e 1) (e 0) (e 1)] at hB_1m100
  rw [B.add_left, B.add_right (e 0) (e 0) (e 2), B.add_right (e 2) (e 0) (e 2)] at hB_1010
  rw [B.sub_left, B.sub_right (e 0) (e 0) (e 2), B.sub_right (e 2) (e 0) (e 2)] at hB_10m10
  rw [B.add_left, B.add_right (e 0) (e 0) (e 3), B.add_right (e 3) (e 0) (e 3)] at hB_1001
  rw [B.sub_left, B.sub_right (e 0) (e 0) (e 3), B.sub_right (e 3) (e 0) (e 3)] at hB_100m1
  -- Now use symmetry: B(eⱼ, eᵢ) = B(eᵢ, eⱼ)
  have s01 := B.symm (e 0) (e 1)
  have s02 := B.symm (e 0) (e 2)
  have s03 := B.symm (e 0) (e 3)
  -- From (1,1,0,0): B₀₀ + B₀₁ + B₁₀ + B₁₁ = 0
  -- From (1,-1,0,0): B₀₀ - B₀₁ - B₁₀ + B₁₁ = 0
  -- Adding: 2*(B₀₀ + B₁₁) = 0, so B₁₁ = -B₀₀ = f
  -- Subtracting: 4*B₀₁ = 0, so B₀₁ = 0
  have hB01 : B.toFun (e 0) (e 1) = 0 := by linarith
  have hB11 : B.toFun (e 1) (e 1) = f := by linarith
  -- Similarly from (1,0,1,0) and (1,0,-1,0)
  have hB02 : B.toFun (e 0) (e 2) = 0 := by linarith
  have hB22 : B.toFun (e 2) (e 2) = f := by linarith
  -- Similarly from (1,0,0,1) and (1,0,0,-1)
  have hB03 : B.toFun (e 0) (e 3) = 0 := by linarith
  have hB33 : B.toFun (e 3) (e 3) = f := by linarith
  -- Now for off-diagonal spatial: use Pythagorean-triple null vectors
  -- Use polarization: 4*B(u,v) = B(u+v,u+v) - B(u-v,u-v)
  -- For B₁₂: use null vectors (1,1,0,0) and (0,0,1,0)
  -- Wait -- (0,0,1,0) is not null. Instead use null_orthogonal_vanish.
  -- Actually, use null vectors where the cross-term isolates B₁₂.
  -- Cleanest: use (1,1,0,0) null, (1,0,1,0) null, η-orthogonal check
  -- η((1,1,0,0),(0,0,1,0)) = 0+0+1*0+0 ≠ need to check
  -- Alternative: directly compute using the Pythagorean vectors with lambda form
  -- For B₁₂: use (5,3,4,0) which is null (5^2=3^2+4^2)
  -- Rewrite as basis sum BEFORE applying hB, then expand
  have vec_5340_eq : (fun | (0 : Fin 4) => (5 : ℝ) | 1 => 3 | 2 => 4 | 3 => 0) =
      (5 : ℝ) • e 0 + ((3 : ℝ) • e 1 + (4 : ℝ) • e 2) := by
    ext i; fin_cases i <;> simp [e, Pi.single_apply, Pi.add_apply, Pi.smul_apply, smul_eq_mul]
  -- Abbreviations for Pythagorean scaled basis vectors
  let a₀ := (5 : ℝ) • e 0
  let b₁₂ := (3 : ℝ) • e 1 + (4 : ℝ) • e 2
  have null_5340 : isNull (a₀ + b₁₂) := by
    rw [← vec_5340_eq]; unfold isNull SymBilinForm.eval minkowskiMetric; norm_num
  have hB_5340 := hB _ null_5340
  unfold SymBilinForm.eval at hB_5340
  -- Expand: first split second arg, then first arg
  rw [B.add_right (a₀ + b₁₂) a₀ b₁₂] at hB_5340
  rw [B.add_left a₀ b₁₂ a₀] at hB_5340
  rw [B.add_left a₀ b₁₂ b₁₂] at hB_5340
  rw [B.add_right a₀ ((3 : ℝ) • e 1) ((4 : ℝ) • e 2)] at hB_5340
  rw [B.add_right b₁₂ ((3 : ℝ) • e 1) ((4 : ℝ) • e 2)] at hB_5340
  rw [B.add_left ((3 : ℝ) • e 1) ((4 : ℝ) • e 2) ((3 : ℝ) • e 1),
      B.add_left ((3 : ℝ) • e 1) ((4 : ℝ) • e 2) ((4 : ℝ) • e 2),
      B.add_left ((3 : ℝ) • e 1) ((4 : ℝ) • e 2) a₀] at hB_5340
  -- Extract all scalars: each term is B(a•eᵢ, b•eⱼ) = a*b*B(eᵢ,eⱼ)
  rw [B.smul_left 5, B.smul_right 5, B.smul_left 5, B.smul_right 3,
      B.smul_left 5, B.smul_right 4, B.smul_left 3, B.smul_right 5,
      B.smul_left 3, B.smul_right 3, B.smul_left 3, B.smul_right 4,
      B.smul_left 4, B.smul_right 5, B.smul_left 4, B.smul_right 3,
      B.smul_left 4, B.smul_right 4] at hB_5340
  rw [B.symm (e 1) (e 0), B.symm (e 2) (e 0), B.symm (e 2) (e 1)] at hB_5340
  have hB12 : B.toFun (e 1) (e 2) = 0 := by
    have hf_eq : B.toFun (e 0) (e 0) = -f := by simp [f]
    nlinarith
  -- For B₁₃: use (5,3,0,4) which is null
  have vec_5304_eq : (fun | (0 : Fin 4) => (5 : ℝ) | 1 => 3 | 2 => 0 | 3 => 4) =
      (5 : ℝ) • e 0 + ((3 : ℝ) • e 1 + (4 : ℝ) • e 3) := by
    ext i; fin_cases i <;> simp [e, Pi.single_apply, Pi.add_apply, Pi.smul_apply, smul_eq_mul]
  let b₁₃ := (3 : ℝ) • e 1 + (4 : ℝ) • e 3
  have null_5304 : isNull (a₀ + b₁₃) := by
    rw [← vec_5304_eq]; unfold isNull SymBilinForm.eval minkowskiMetric; norm_num
  have hB_5304 := hB _ null_5304
  unfold SymBilinForm.eval at hB_5304
  rw [B.add_right (a₀ + b₁₃) a₀ b₁₃] at hB_5304
  rw [B.add_left a₀ b₁₃ a₀, B.add_left a₀ b₁₃ b₁₃] at hB_5304
  rw [B.add_right a₀ ((3 : ℝ) • e 1) ((4 : ℝ) • e 3)] at hB_5304
  rw [B.add_right b₁₃ ((3 : ℝ) • e 1) ((4 : ℝ) • e 3)] at hB_5304
  rw [B.add_left ((3 : ℝ) • e 1) ((4 : ℝ) • e 3) ((3 : ℝ) • e 1),
      B.add_left ((3 : ℝ) • e 1) ((4 : ℝ) • e 3) ((4 : ℝ) • e 3),
      B.add_left ((3 : ℝ) • e 1) ((4 : ℝ) • e 3) a₀] at hB_5304
  rw [B.smul_left 5, B.smul_right 5, B.smul_left 5, B.smul_right 3,
      B.smul_left 5, B.smul_right 4, B.smul_left 3, B.smul_right 5,
      B.smul_left 3, B.smul_right 3, B.smul_left 3, B.smul_right 4,
      B.smul_left 4, B.smul_right 5, B.smul_left 4, B.smul_right 3,
      B.smul_left 4, B.smul_right 4] at hB_5304
  rw [B.symm (e 1) (e 0), B.symm (e 3) (e 0), B.symm (e 3) (e 1)] at hB_5304
  have hB13 : B.toFun (e 1) (e 3) = 0 := by
    have hf_eq : B.toFun (e 0) (e 0) = -f := by simp [f]
    nlinarith
  -- For B₂₃: use (5,0,3,4) which is null
  have vec_5034_eq : (fun | (0 : Fin 4) => (5 : ℝ) | 1 => 0 | 2 => 3 | 3 => 4) =
      (5 : ℝ) • e 0 + ((3 : ℝ) • e 2 + (4 : ℝ) • e 3) := by
    ext i; fin_cases i <;> simp [e, Pi.single_apply, Pi.add_apply, Pi.smul_apply, smul_eq_mul]
  let b₂₃ := (3 : ℝ) • e 2 + (4 : ℝ) • e 3
  have null_5034 : isNull (a₀ + b₂₃) := by
    rw [← vec_5034_eq]; unfold isNull SymBilinForm.eval minkowskiMetric; norm_num
  have hB_5034 := hB _ null_5034
  unfold SymBilinForm.eval at hB_5034
  rw [B.add_right (a₀ + b₂₃) a₀ b₂₃] at hB_5034
  rw [B.add_left a₀ b₂₃ a₀, B.add_left a₀ b₂₃ b₂₃] at hB_5034
  rw [B.add_right a₀ ((3 : ℝ) • e 2) ((4 : ℝ) • e 3)] at hB_5034
  rw [B.add_right b₂₃ ((3 : ℝ) • e 2) ((4 : ℝ) • e 3)] at hB_5034
  rw [B.add_left ((3 : ℝ) • e 2) ((4 : ℝ) • e 3) ((3 : ℝ) • e 2),
      B.add_left ((3 : ℝ) • e 2) ((4 : ℝ) • e 3) ((4 : ℝ) • e 3),
      B.add_left ((3 : ℝ) • e 2) ((4 : ℝ) • e 3) a₀] at hB_5034
  rw [B.smul_left 5, B.smul_right 5, B.smul_left 5, B.smul_right 3,
      B.smul_left 5, B.smul_right 4, B.smul_left 3, B.smul_right 5,
      B.smul_left 3, B.smul_right 3, B.smul_left 3, B.smul_right 4,
      B.smul_left 4, B.smul_right 5, B.smul_left 4, B.smul_right 3,
      B.smul_left 4, B.smul_right 4] at hB_5034
  rw [B.symm (e 2) (e 0), B.symm (e 3) (e 0), B.symm (e 3) (e 2)] at hB_5034
  have hB23 : B.toFun (e 2) (e 3) = 0 := by
    have hf_eq : B.toFun (e 0) (e 0) = -f := by simp [f]
    nlinarith
  -- ================================================================
  -- Step 2: Show B(eᵢ, eⱼ) = f * η(eᵢ, eⱼ) for all i, j
  -- ================================================================
  -- We have all 10 components:
  -- B₀₀ = -f = f * (-1) = f * η₀₀
  -- B₁₁ = f = f * 1 = f * η₁₁ (same for B₂₂, B₃₃)
  -- B₀₁ = B₀₂ = B₀₃ = B₁₂ = B₁₃ = B₂₃ = 0 = f * 0 = f * η_{ij} for i≠j
  -- Establish B(eᵢ, eⱼ) = f * η(eᵢ, eⱼ) for all i, j
  -- Also record B₀₀ = -f
  have hB00 : B.toFun (e 0) (e 0) = -f := by simp [f]
  -- Symmetry for the remaining off-diagonals
  have hB10 := B.symm (e 1) (e 0)
  have hB20 := B.symm (e 2) (e 0)
  have hB30 := B.symm (e 3) (e 0)
  have hB21 := B.symm (e 2) (e 1)
  have hB31 := B.symm (e 3) (e 1)
  have hB32 := B.symm (e 3) (e 2)
  have hBij : ∀ i j : Fin 4, B.toFun (e i) (e j) = f * minkowskiMetric.toFun (e i) (e j) := by
    intro i j
    fin_cases i <;> fin_cases j <;> simp [e, minkowskiMetric, Pi.single_apply] <;>
      linarith
  -- ================================================================
  -- Step 3: Decompose arbitrary vectors via bilinearity
  -- ================================================================
  -- Show that any v : Fin 4 → ℝ can be written as v 0 • e 0 + v 1 • e 1 + v 2 • e 2 + v 3 • e 3
  have decomp : ∀ v : Fin 4 → ℝ,
      v = v 0 • e 0 + (v 1 • e 1 + (v 2 • e 2 + v 3 • e 3)) := by
    intro v
    ext i; fin_cases i <;> simp [e, Pi.single_apply, Pi.add_apply, Pi.smul_apply, smul_eq_mul]
  -- Now use bilinearity to expand B(u,v) in terms of B(eᵢ, eⱼ)
  refine ⟨f, fun u v => ?_⟩
  -- Rewrite u in terms of basis vectors on LHS
  conv_lhs => rw [decomp u]
  -- Split first argument: (u0•e0 + rest) v → B(u0•e0, v) + B(rest, v)
  rw [B.add_left (u 0 • e 0) (u 1 • e 1 + (u 2 • e 2 + u 3 • e 3))]
  rw [B.add_left (u 1 • e 1) (u 2 • e 2 + u 3 • e 3)]
  rw [B.add_left (u 2 • e 2) (u 3 • e 3)]
  -- Now rewrite v in the second argument of each term
  conv_lhs => rw [decomp v]
  -- Split second argument for each of the 4 terms
  rw [B.add_right (u 0 • e 0) (v 0 • e 0) (v 1 • e 1 + (v 2 • e 2 + v 3 • e 3)),
      B.add_right (u 0 • e 0) (v 1 • e 1) (v 2 • e 2 + v 3 • e 3),
      B.add_right (u 0 • e 0) (v 2 • e 2) (v 3 • e 3)]
  rw [B.add_right (u 1 • e 1) (v 0 • e 0) (v 1 • e 1 + (v 2 • e 2 + v 3 • e 3)),
      B.add_right (u 1 • e 1) (v 1 • e 1) (v 2 • e 2 + v 3 • e 3),
      B.add_right (u 1 • e 1) (v 2 • e 2) (v 3 • e 3)]
  rw [B.add_right (u 2 • e 2) (v 0 • e 0) (v 1 • e 1 + (v 2 • e 2 + v 3 • e 3)),
      B.add_right (u 2 • e 2) (v 1 • e 1) (v 2 • e 2 + v 3 • e 3),
      B.add_right (u 2 • e 2) (v 2 • e 2) (v 3 • e 3)]
  rw [B.add_right (u 3 • e 3) (v 0 • e 0) (v 1 • e 1 + (v 2 • e 2 + v 3 • e 3)),
      B.add_right (u 3 • e 3) (v 1 • e 1) (v 2 • e 2 + v 3 • e 3),
      B.add_right (u 3 • e 3) (v 2 • e 2) (v 3 • e 3)]
  -- Extract scalars
  simp only [B.smul_left, B.smul_right]
  -- Similarly expand η(u,v) on RHS
  conv_rhs => rw [decomp u]
  rw [minkowskiMetric.add_left (u 0 • e 0) (u 1 • e 1 + (u 2 • e 2 + u 3 • e 3))]
  rw [minkowskiMetric.add_left (u 1 • e 1) (u 2 • e 2 + u 3 • e 3)]
  rw [minkowskiMetric.add_left (u 2 • e 2) (u 3 • e 3)]
  conv_rhs => rw [decomp v]
  rw [minkowskiMetric.add_right (u 0 • e 0) (v 0 • e 0) (v 1 • e 1 + (v 2 • e 2 + v 3 • e 3)),
      minkowskiMetric.add_right (u 0 • e 0) (v 1 • e 1) (v 2 • e 2 + v 3 • e 3),
      minkowskiMetric.add_right (u 0 • e 0) (v 2 • e 2) (v 3 • e 3)]
  rw [minkowskiMetric.add_right (u 1 • e 1) (v 0 • e 0) (v 1 • e 1 + (v 2 • e 2 + v 3 • e 3)),
      minkowskiMetric.add_right (u 1 • e 1) (v 1 • e 1) (v 2 • e 2 + v 3 • e 3),
      minkowskiMetric.add_right (u 1 • e 1) (v 2 • e 2) (v 3 • e 3)]
  rw [minkowskiMetric.add_right (u 2 • e 2) (v 0 • e 0) (v 1 • e 1 + (v 2 • e 2 + v 3 • e 3)),
      minkowskiMetric.add_right (u 2 • e 2) (v 1 • e 1) (v 2 • e 2 + v 3 • e 3),
      minkowskiMetric.add_right (u 2 • e 2) (v 2 • e 2) (v 3 • e 3)]
  rw [minkowskiMetric.add_right (u 3 • e 3) (v 0 • e 0) (v 1 • e 1 + (v 2 • e 2 + v 3 • e 3)),
      minkowskiMetric.add_right (u 3 • e 3) (v 1 • e 1) (v 2 • e 2 + v 3 • e 3),
      minkowskiMetric.add_right (u 3 • e 3) (v 2 • e 2) (v 3 • e 3)]
  simp only [minkowskiMetric.smul_left, minkowskiMetric.smul_right]
  -- Replace all B(eᵢ, eⱼ) with f * η(eᵢ, eⱼ)
  simp only [hBij]
  ring

-- ============================================================
-- PHYSICAL INGREDIENTS (with mathematical content)
-- ============================================================

/-- The physical data at a spacetime point for Jacobson's argument.

Unlike the previous bare-Prop formulation, this structure carries
actual mathematical content: the Ricci curvature, stress-energy,
and the proportionality constants from thermodynamics. -/
structure JacobsonData where
  /-- The Ricci tensor R_μν (curvature of spacetime). -/
  ricci : SymBilinForm
  /-- The stress-energy tensor T_μν (matter content). -/
  stressEnergy : SymBilinForm
  /-- Newton's gravitational constant G > 0. -/
  G_newton : ℝ
  /-- G is positive. -/
  G_pos : 0 < G_newton

/-- **The Clausius-on-all-horizons condition.**

This is the mathematical content of Jacobson's thermodynamic argument:
for EVERY null vector k (representing a local Rindler horizon generator),
the Clausius relation δQ = TδS combined with the Unruh temperature
and Bekenstein entropy-area law yields:

  R_μν k^μ k^ν = 8πG · T_μν k^μ k^ν

The fact that this holds for ALL null vectors is what makes the
argument powerful — it constrains R_μν far beyond what a single
horizon would give. -/
def ClausiusOnAllHorizons (data : JacobsonData) : Prop :=
  ∀ k : Fin 4 → ℝ, isNull k →
    data.ricci.eval k = 8 * Real.pi * data.G_newton * data.stressEnergy.eval k

-- ============================================================
-- THE MAIN THEOREM
-- ============================================================

/-- **Jacobson's theorem: thermodynamics implies Einstein equations.**

Given that the Clausius relation δQ = TδS holds on ALL local Rindler
horizons (encoded as `ClausiusOnAllHorizons`), the Einstein field
equations follow:

  R_μν + f · g_μν = 8πG · T_μν

for some scalar f (which physically is related to the cosmological
constant Λ via the Bianchi identity ∇^μ G_μν = 0).

**The proof:**
1. Define D_μν := R_μν - 8πG · T_μν
2. The Clausius-on-all-horizons condition says D(k,k) = 0 for all null k
3. By `null_determines_tensor`: D = f · η for some f
4. Therefore: R_μν = 8πG · T_μν + f · g_μν ∎

**Physical meaning:**
- f is NOT determined by the local argument — it's an integration constant
- The Bianchi identity ∇^μ(R_μν - ½R g_μν) = 0 combined with ∇^μ T_μν = 0
  implies f = -(R/2 + Λ) for cosmological constant Λ
- So the full Einstein equation G_μν + Λg_μν = 8πG T_μν follows

**Reference:** Jacobson, Phys. Rev. Lett. 75 (1995) 1260, Eqs. (6)-(8). -/
theorem jacobson_einstein_from_thermodynamics
    (data : JacobsonData)
    (hClausius : ClausiusOnAllHorizons data) :
    ∃ f : ℝ, ∀ u v : Fin 4 → ℝ,
      data.ricci.toFun u v =
        8 * Real.pi * data.G_newton * data.stressEnergy.toFun u v +
        f * minkowskiMetric.toFun u v := by
  -- Define the difference tensor D := R - 8πG · T
  -- The Clausius condition says D(k,k) = 0 for all null k
  have hD : ∀ k : Fin 4 → ℝ, isNull k →
      (data.ricci.sub (data.stressEnergy.smul (8 * Real.pi * data.G_newton))).eval k = 0 := by
    intro k hk
    simp only [SymBilinForm.eval, SymBilinForm.sub, SymBilinForm.smul]
    have := hClausius k hk
    simp only [SymBilinForm.eval] at this
    linarith
  -- Apply the null-determines-tensor lemma to D
  obtain ⟨f, hf⟩ := null_determines_tensor _ hD
  -- Rearrange: R = 8πG·T + f·η
  exact ⟨f, fun u v => by
    have := hf u v
    simp only [SymBilinForm.sub, SymBilinForm.smul] at this
    linarith⟩
  -- SORRY STATUS: Proved modulo null_determines_tensor
  -- DIFFICULTY: The theorem itself is easy once the lemma is available
  -- STRATEGY: Direct application of null_determines_tensor to the difference R - 8πG·T
  -- REFERENCE: Jacobson, Phys. Rev. Lett. 75 (1995) 1260

-- ============================================================
-- SUPPORTING RESULTS
-- ============================================================

/-- The Clausius-on-all-horizons condition is well-posed:
if the stress-energy is zero (vacuum), it reduces to
R(k,k) = 0 for all null k, which gives the vacuum Einstein equations. -/
theorem clausius_vacuum_implies_ricci_proportional
    (data : JacobsonData)
    (hVacuum : ∀ u v, data.stressEnergy.toFun u v = 0)
    (hClausius : ClausiusOnAllHorizons data) :
    ∃ f : ℝ, ∀ u v : Fin 4 → ℝ,
      data.ricci.toFun u v = f * minkowskiMetric.toFun u v := by
  obtain ⟨f, hf⟩ := jacobson_einstein_from_thermodynamics data hClausius
  exact ⟨f, fun u v => by
    have := hf u v
    rw [hVacuum u v] at this
    linarith⟩

/-- **The Minkowski metric is symmetric.** -/
theorem minkowski_symmetric (u v : Fin 4 → ℝ) :
    minkowskiMetric.toFun u v = minkowskiMetric.toFun v u :=
  minkowskiMetric.symm u v

/-- **Standard null vectors exist.** The vector (1,1,0,0) is null
(a photon moving in the x-direction). -/
theorem exists_null_vector :
    ∃ k : Fin 4 → ℝ, isNull k ∧ k ≠ 0 := by
  -- The vector (1,1,0,0) is null: η(k,k) = -1*1 + 1*1 + 0*0 + 0*0 = 0
  -- Define directly as a function to avoid matrix notation issues
  let k : Fin 4 → ℝ := fun i => if i = 0 then 1 else if i = 1 then 1 else 0
  refine ⟨k, ?_, ?_⟩
  · -- Show it's null: η(k,k) = -1 + 1 + 0 + 0 = 0
    unfold isNull SymBilinForm.eval minkowskiMetric
    simp only [k, ite_true, show ¬(1 : Fin 4) = 0 from by decide,
               show ¬(2 : Fin 4) = 0 from by decide,
               show ¬(2 : Fin 4) = 1 from by decide, show ¬(3 : Fin 4) = 0 from by decide,
               show ¬(3 : Fin 4) = 1 from by decide]
    norm_num
  · -- Show it's nonzero
    intro h
    have h0 : k 0 = (0 : Fin 4 → ℝ) 0 := congr_fun h 0
    simp only [k, Pi.zero_apply] at h0
    norm_num at h0

/-- **Gravity is not fundamental**: it is an emergent thermodynamic
phenomenon. Jacobson's derivation shows that GR has the same status
as fluid dynamics — both are effective theories that arise from
coarse-graining a more fundamental description.

The analogy:
| Thermodynamics     | Gravity (Jacobson)        |
|--------------------|---------------------------|
| PV = NkT           | G_μν = 8πG T_μν          |
| Equation of state  | Einstein equations        |
| Temperature        | Unruh temperature         |
| Entropy            | Bekenstein horizon entropy |
| First law (δQ=TδS) | Clausius relation          |

Session 244 made this an opaque `Prop` discharged by an `axiom` placeholder.
Session 613 **retires that axiom**: `GravityIsEquationOfStateHolds` is now
*defined* as the genuine, universally-quantified Jacobson statement — for every
data configuration on which the Clausius relation holds across all local Rindler
horizons, the Einstein field equations follow — and is proved from the already-
genuine `jacobson_einstein_from_thermodynamics`. The proof body is a real
theorem application, not a re-export of the axiom, so this is an honest
axiom-discharge → genuine retirement (no smuggling; cf. docs/AXIOM-DISCHARGE-PROTOCOL.md). -/
def GravityIsEquationOfStateHolds : Prop :=
  ∀ data : JacobsonData, ClausiusOnAllHorizons data →
    ∃ f : ℝ, ∀ u v : Fin 4 → ℝ,
      data.ricci.toFun u v =
        8 * Real.pi * data.G_newton * data.stressEnergy.toFun u v +
        f * minkowskiMetric.toFun u v

theorem gravity_is_equation_of_state : GravityIsEquationOfStateHolds :=
  fun data hClausius => jacobson_einstein_from_thermodynamics data hClausius

/-- Honest axiom for Verlinde's entropic gravity. Unlike
`GravityIsEquationOfStateHolds` (retired to a genuine theorem in session 613),
this proposition has **no in-house proven counterpart**: deriving Newton's
`F = ma` from an entropic force requires the holographic-screen apparatus —
equipartition of microstates on a closed screen, the screen's surface-gravity
integral, and the Unruh-temperature/entropy-gradient identity — none of which
exist in Mathlib or in PhysProof. Session 613 reviewed it and deliberately kept
it as an honest axiom (the right idiom for "stated, not yet proved"). -/
opaque VerlindeEntropicGravityHolds : Prop
axiom VerlindeEntropicGravityHolds.placeholder : VerlindeEntropicGravityHolds

/-- **Verlinde's entropic gravity** (2011): Newton's law F = ma
can be derived from entropic force on a holographic screen.

This extends Jacobson's idea: not just Einstein equations, but
even Newton's second law is thermodynamic in origin.

Held as an honest axiom (see `VerlindeEntropicGravityHolds` above): the
holographic-screen surface integral it needs is not yet built in-house. -/
theorem verlinde_entropic_gravity : VerlindeEntropicGravityHolds :=
  VerlindeEntropicGravityHolds.placeholder
  -- AXIOM STATUS: honest axiom — body discharges the named axiom because the
  -- holographic-screen derivation is genuinely not yet formalized (in-house
  -- build-queue item, not a Mathlib blocker per the s397 charter).
  -- DIFFICULTY: needs holographic-screen surface-integral apparatus
  -- REFERENCE: Verlinde, JHEP 1104 (2011) 029

-- ============================================================
-- NON-DEGENERATE JACOBSON DATA (session 859)
-- ============================================================

/-! ### Clausius on a horizon that carries something

`ClausiusOnAllHorizons data` says `R_kk = 8πG · T_kk` for every null `k`.
The condition is satisfied by `ricci = stressEnergy = 0`, where it reads
`0 = 8πG·0` — the witness `geometry_to_gravity_unconditional`
(`Targets/PregeometryTarget.lean`) used at s440 and disclosed in a
docstring warning at s647.

That witness is honest but empty: `jacobson_einstein_from_thermodynamics`
applied to it derives the Einstein equation between two zero tensors.
The definitions below exhibit an instance where the Clausius relation is
a *non-trivial equation on a real horizon generator*, and prove the zero
witness fails that strengthening. -/

/-- The **energy-density form** `T = dt ⊗ dt`.

`T(u,v) = u⁰v⁰`, so `T(k,k) = (k⁰)²` is the energy density a static
observer measures along `k`. Unlike `minkowskiMetric`, it does **not**
vanish on the null cone: for `k = (1,1,0,0)`, `η(k,k) = 0` while
`T(k,k) = 1`. That is what makes it usable as a non-degenerate Clausius
source — the null condition annihilates the pure-trace direction, so a
witness proportional to `η` would be invisible to the constraint. -/
noncomputable def energyDensityForm : SymBilinForm where
  toFun u v := u 0 * v 0
  symm := by intro u v; ring
  bilin_left := by
    intro a u v w; simp [Pi.smul_apply, Pi.add_apply, smul_eq_mul]; ring
  bilin_right := by
    intro a u v w; simp [Pi.smul_apply, Pi.add_apply, smul_eq_mul]; ring

/-- A canonical null generator: `k = (1,1,0,0)`, with `η(k,k) = -1+1 = 0`. -/
def nullGenerator : Fin 4 → ℝ := ![1, 1, 0, 0]

theorem nullGenerator_isNull : isNull nullGenerator := by
  unfold isNull SymBilinForm.eval nullGenerator minkowskiMetric
  simp

/-- The **s440 floor witness**, named: `ricci = stressEnergy = 0`. -/
noncomputable def zeroJacobsonData : JacobsonData where
  ricci := SymBilinForm.smul 0 minkowskiMetric
  stressEnergy := SymBilinForm.smul 0 minkowskiMetric
  G_newton := 1
  G_pos := one_pos

/-- **Null dust**: Ricci focusing sourced by a genuine energy density.

`R = T_dust`, `T = (8π)⁻¹ T_dust`, `G = 1`, so the Clausius relation
`R_kk = 8πG·T_kk` holds identically — and on the null generator
`k = (1,1,0,0)` both sides equal 1 rather than 0. This is the
pressureless null-fluid case of Jacobson's argument: a real horizon
generator along which a real energy flux produces a real focusing. -/
noncomputable def nullDustJacobsonData : JacobsonData where
  ricci := energyDensityForm
  stressEnergy := SymBilinForm.smul (1 / (8 * Real.pi)) energyDensityForm
  G_newton := 1
  G_pos := one_pos

theorem nullDust_clausius : ClausiusOnAllHorizons nullDustJacobsonData := by
  intro k _
  show energyDensityForm.eval k
      = 8 * Real.pi * 1 * (SymBilinForm.smul (1 / (8 * Real.pi)) energyDensityForm).eval k
  unfold SymBilinForm.eval SymBilinForm.smul
  have hpi : (8 : ℝ) * Real.pi ≠ 0 := by positivity
  field_simp

/-- The null-dust instance is **non-degenerate**: the Clausius relation is
a genuine equation between nonzero quantities on a real null generator. -/
theorem nullDust_nondegenerate :
    isNull nullGenerator ∧
    nullDustJacobsonData.ricci.eval nullGenerator ≠ 0 ∧
    nullDustJacobsonData.stressEnergy.eval nullGenerator ≠ 0 := by
  refine ⟨nullGenerator_isNull, ?_, ?_⟩
  · show energyDensityForm.eval nullGenerator ≠ 0
    unfold SymBilinForm.eval energyDensityForm nullGenerator
    norm_num
  · show (SymBilinForm.smul (1 / (8 * Real.pi)) energyDensityForm).eval nullGenerator ≠ 0
    unfold SymBilinForm.eval SymBilinForm.smul energyDensityForm nullGenerator
    have : (0 : ℝ) < Real.pi := Real.pi_pos
    simp

/-- **The zero witness satisfies Clausius vacuously.** Both sides are 0
on every vector, null or not — the s647 vacuity note as a theorem. -/
theorem zeroJacobsonData_clausius_is_vacuous :
    ClausiusOnAllHorizons zeroJacobsonData ∧
    (∀ v, zeroJacobsonData.ricci.eval v = 0) ∧
    (∀ v, zeroJacobsonData.stressEnergy.eval v = 0) := by
  refine ⟨?_, ?_, ?_⟩
  · intro k _
    show (SymBilinForm.smul 0 minkowskiMetric).eval k
        = 8 * Real.pi * 1 * (SymBilinForm.smul 0 minkowskiMetric).eval k
    unfold SymBilinForm.eval SymBilinForm.smul
    ring
  · intro v
    show (SymBilinForm.smul 0 minkowskiMetric).eval v = 0
    unfold SymBilinForm.eval SymBilinForm.smul; ring
  · intro v
    show (SymBilinForm.smul 0 minkowskiMetric).eval v = 0
    unfold SymBilinForm.eval SymBilinForm.smul; ring

/-- The separation: the zero witness provably **fails** the
non-degeneracy the null-dust witness satisfies. -/
theorem zeroJacobsonData_not_nondegenerate :
    ¬ ∃ k, isNull k ∧
        zeroJacobsonData.ricci.eval k ≠ 0 ∧
        zeroJacobsonData.stressEnergy.eval k ≠ 0 := by
  rintro ⟨k, -, hr, -⟩
  exact hr (zeroJacobsonData_clausius_is_vacuous.2.1 k)

end PhysProof.Jacobson

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof.Jacobson
assert_no_sorry null_determines_tensor
assert_no_sorry jacobson_einstein_from_thermodynamics
assert_no_sorry gravity_is_equation_of_state
assert_no_sorry verlinde_entropic_gravity
-- s859: non-degenerate Clausius data + the zero-witness separation.
assert_pure_kernel nullGenerator_isNull
assert_pure_kernel nullDust_clausius
assert_pure_kernel nullDust_nondegenerate
assert_pure_kernel zeroJacobsonData_clausius_is_vacuous
assert_pure_kernel zeroJacobsonData_not_nondegenerate
end PhysProof.Jacobson
-- ============================================================
