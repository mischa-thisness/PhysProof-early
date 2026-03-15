/- @dashboard
id: wightman
label: Wightman Axioms
phase: 3
difficulty: very-hard
blocks: free_field, mass_gap_def, os_recon, ym_mass_gap
blockedBy: ovd, poincare
milestone: true
desc: The 7 Wightman axioms defining a rigorous quantum field theory on Minkowski spacetime
relevance: THE axioms. A solution to the Yang-Mills mass gap problem IS a Wightman theory satisfying specific properties. Every other module exists to make these axioms expressible and to construct theories satisfying them.
diffRationale: Requires: Poincaré group with unitary representations, operator-valued tempered distributions, spectral condition for energy-momentum, locality/microcausality. Each axiom requires substantial infrastructure. Very hard — no complete formalization exists in any proof assistant.
ref: Streater & Wightman, PCT, Spin and Statistics, and All That
url: https://en.wikipedia.org/wiki/Wightman_axioms
links:
  - Wightman axioms (Wikipedia) | https://en.wikipedia.org/wiki/Wightman_axioms | wiki
  - Streater & Wightman (book) | https://press.princeton.edu/books/paperback/9780691070629/pct-spin-and-statistics-and-all-that | paper
-/

/- @dashboard
id: mass_gap_def
label: Mass Gap Definition
phase: 3
difficulty: medium
blocks: ym_mass_gap
blockedBy: spectral_thm, wightman
desc: Δ > 0 such that spectrum(H) = {0} ∪ [Δ,∞) — the precise spectral condition for a mass gap
relevance: This IS the target: define what it means for a QFT to have a mass gap. The definition requires the Hamiltonian (from Wightman axioms) and the spectral theorem (to define the spectrum).
diffRationale: The definition itself is simple once the spectral theorem and Wightman axioms exist. The difficulty is in the prerequisites, not in this definition.
ref: Jaffe & Witten, Clay Millennium Problem Statement
url: https://www.claymath.org/millennium/yang-mills-the-maths-gap/
links:
  - Clay: Yang-Mills and Mass Gap | https://www.claymath.org/millennium/yang-mills-the-maths-gap/ | wiki
-/

import Mathlib
import PhysProof.Foundations.Convention
import PhysProof.Physics.Quantum.HilbertSpaceQM

/-!
# Wightman Axioms

The Wightman axioms are the rigorous mathematical definition of a
relativistic quantum field theory.  They were formulated by Arthur
Wightman in the 1950s and underpin the Yang-Mills mass gap problem.

## The 7 Wightman axioms

**W0 -- Hilbert space:** There is a separable complex Hilbert space H.
**W1 -- Vacuum:** There is a unique unit vector Omega in H invariant under Poincare.
**W2 -- Poincare covariance:** Strongly-continuous unitary representation on H.
**W3 -- Spectral condition:** Energy-momentum in the forward light cone.
**W4 -- Field operators:** Operator-valued distributions.
**W5 -- Regularity:** Fields defined on a common dense invariant domain.
**W6 -- Covariance:** Fields transform under Poincare by spin representation.
**W7 -- Locality (microcausality):** Spacelike fields commute/anticommute.

## Main definitions

- `WightmanTheory`   : a structure packaging all 7 axioms
- `hasMassGap`       : the Hamiltonian has a gap Delta > 0 above the vacuum
- `isNontrivial`     : the theory is not just the Fock vacuum
- `hasClassicalLimit`: the theory arises from a classical action

## Sorry status

All axiom instances are `sorry`-filled; the structures are the contribution.

## References

- Streater & Wightman, *PCT, Spin and Statistics, and All That* (1964)
- Wightman (1956), *Quantum Field Theory in Terms of Vacuum Expectation Values*
- Haag, *Local Quantum Physics*, Ch. II
-/

namespace PhysProof

-- ============================================================
-- Prerequisites: Minkowski space, Poincare group
-- ============================================================

/-- Minkowski spacetime R^4 with the (-,+,+,+) metric. -/
abbrev MinkowskiSpace := Fin 4 → ℝ

/-- The restricted Lorentz group SO⁺(1,3): real 4×4 matrices Λ satisfying
    Λᵀ η Λ = η (preserves Minkowski metric), det Λ = 1 (proper),
    Λ₀₀ > 0 (orthochronous).

    This is the connected component of the identity in O(1,3).
    `minkowskiMetric` is defined in `Convention.lean`. -/
def RestrictedLorentzGroup : Type :=
  { Λ : Matrix (Fin 4) (Fin 4) ℝ //
    Λ.transpose * minkowskiMetric * Λ = minkowskiMetric ∧
    Λ.det = 1 ∧
    0 < Λ 0 0 }

/-- The Poincare group: semidirect product ℝ⁴ ⋊ SO+(1,3).

The group law is (a, Λ) · (b, Λ') = (a + Λ·b, Λ·Λ'), NOT a direct product.
The translation component transforms under the Lorentz factor, making this
a semidirect product rather than a direct product.

NOTE: RestrictedLorentzGroup is defined as a subtype of matrices but does not
yet have a Group instance, so the Lorentz action on MinkowskiSpace cannot yet
be expressed. The semidirect structure is represented by the fields; the group
instance with the correct multiplication law is TODO. -/
structure PoincareGroup where
  /-- Translation component a ∈ ℝ⁴ -/
  translation : MinkowskiSpace
  /-- Lorentz transformation Λ ∈ SO+(1,3) -/
  lorentz : RestrictedLorentzGroup
  -- TODO: Group instance with semidirect product law
  -- (a, Λ) · (b, Λ') = (a + Λ·b, Λ·Λ')
  -- Requires: RestrictedLorentzGroup to have Group instance and an action on MinkowskiSpace

/-- The universal cover of the Poincare group.
    TODO: Build as SL(2,ℂ) ⋊ ℝ⁴ once RestrictedLorentzGroup has Group instance. -/
opaque PoincareCover : Type := sorry

-- ============================================================
-- Operator-valued distributions
-- ============================================================

/-- The Schwartz space S(R^4) of rapidly-decreasing smooth functions.
    SchwartzMap takes (domain, codomain) both with NormedAddCommGroup + NormedSpace R. -/
noncomputable abbrev SchwartzSpace4 : Type :=
  SchwartzMap (EuclideanSpace ℝ (Fin 4)) ℝ

-- ============================================================
-- The Wightman Theory structure
-- ============================================================

/-- A Wightman theory with a fixed Hilbert space H.
    `FieldIndex` is the type of field components.

    We take H as a parameter with its instances, rather than bundling them,
    to avoid explicit @-application of typeclasses inside the structure. -/
structure WightmanTheory (FieldIndex : Type*)
    (H : Type*) [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H] where
  /-- W0: H is separable -/
  separable : TopologicalSpace.SeparableSpace H
  /-- W1: The vacuum vector Omega in H. -/
  vacuum : H
  /-- The vacuum is a unit vector. -/
  vacuum_norm : ‖vacuum‖ = 1
  /-- W2: The Poincare representation on H (placeholder). -/
  poincareRep : PoincareCover → (H →L[ℂ] H)
  /-- The vacuum is Poincare-invariant. -/
  vacuum_invariant : ∀ g : PoincareCover, poincareRep g vacuum = vacuum
  /-- W3: Energy-momentum operators. -/
  energyMomentumOp : Fin 4 → (H →L[ℂ] H)
  /-- Spectral condition: joint spectrum in forward light cone. -/
  spectralCondition :
    ∀ lam : Fin 4 → ℝ,
      (∃ psi : H, psi ≠ 0 ∧ ∀ mu : Fin 4,
        energyMomentumOp mu psi = (lam mu : ℂ) • psi) →
      lam 0 ≥ 0 ∧ lam 0 ^ 2 ≥ ∑ i : Fin 3, lam i.succ ^ 2
  /-- W4 & W5: Field operators (as maps from test functions to bounded operators). -/
  fieldOps : FieldIndex → SchwartzSpace4 → (H →L[ℂ] H)
  /-- W6: Covariance (placeholder). -/
  covariance : True
  /-- W7: Locality / microcausality (placeholder). -/
  locality : True

-- ============================================================
-- Mass gap
-- ============================================================

/-- A Wightman theory has a mass gap Delta > 0 if the energy-momentum spectrum
    has an isolated zero (the vacuum) and the next eigenvalue is at least Delta. -/
noncomputable def WightmanTheory.hasMassGap {FI : Type*}
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (qft : WightmanTheory FI H)
    (Delta : ℝ) : Prop :=
  0 < Delta ∧
  qft.energyMomentumOp 0 qft.vacuum = 0 ∧
  ∀ psi : H, psi ≠ 0 →
    ∀ E : ℝ, 0 < E → E < Delta →
      ¬ (qft.energyMomentumOp 0 psi = (E : ℂ) • psi)

-- ============================================================
-- Nontriviality
-- ============================================================

/-- A Wightman theory is nontrivial if the fields create states from
    the vacuum that are not proportional to the vacuum. -/
noncomputable def WightmanTheory.isNontrivial {FI : Type*}
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (qft : WightmanTheory FI H) :
    Prop :=
  ∃ (alpha : FI) (f : SchwartzSpace4),
    ¬ ∃ (c : ℂ), qft.fieldOps alpha f qft.vacuum = c • qft.vacuum

-- ============================================================
-- Classical limit
-- ============================================================

/-- A Wightman theory has a given classical action as its classical limit (placeholder). -/
noncomputable def WightmanTheory.hasClassicalLimit {FI : Type*}
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (qft : WightmanTheory FI H)
    (_classicalAction : (MinkowskiSpace → ℝ) → ℝ) : Prop :=
  sorry

-- ============================================================
-- Wightman functions (n-point functions)
-- ============================================================

/-- The Wightman n-point function (vacuum expectation value):
    W(x1, ..., xn) = <Omega, phi(x1) ... phi(xn) Omega>. -/
noncomputable def wightmanFunction {FI : Type*}
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (qft : WightmanTheory FI H)
    (n : ℕ) (_alpha : Fin n → FI) :
    (Fin n → MinkowskiSpace) → ℂ :=
  sorry

end PhysProof
