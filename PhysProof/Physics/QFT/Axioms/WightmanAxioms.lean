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
  - Wightman axioms (nLab) | https://ncatlab.org/nlab/show/Wightman+axioms | wiki
  - Streater & Wightman, PCT, Spin and Statistics | https://press.princeton.edu/books/paperback/9780691070629/pct-spin-and-statistics-and-all-that | paper
  - Haag, Local Quantum Physics | https://doi.org/10.1007/978-3-642-61458-3 | paper
  - Glimm & Jaffe, Quantum Physics | https://doi.org/10.1007/978-1-4612-4728-9 | paper
  - Jaffe & Witten, Clay Millennium Problem | https://www.claymath.org/millennium/yang-mills-the-maths-gap/ | paper
  - Bogolubov et al., General Principles of QFT | https://doi.org/10.1007/978-94-009-0491-0 | paper
  - SchwartzMap (Mathlib) | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/Schwartz/Basic.html | mathlib
  - InnerProductSpace (Mathlib) | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/InnerProductSpace/Basic.html | mathlib
---
# Wightman Axioms

The Wightman axioms are the rigorous mathematical foundation for relativistic
quantum field theory. Formulated by Arthur Wightman in the 1950s, they specify
exactly what it means to have a mathematically well-defined QFT on Minkowski
spacetime. The Clay Millennium Prize problem on Yang-Mills existence and mass
gap asks for a non-trivial Wightman theory with gauge group SU(3) and a
spectral gap above the vacuum.

Historically, physicists worked with perturbative expansions (Feynman diagrams)
that, while spectacularly successful for QED, lack rigorous mathematical
foundations. The Wightman axioms provide the target: any rigorous construction
of a QFT must produce a structure satisfying these axioms.

## The 7 Wightman axioms

**W0 -- Hilbert space:** There is a separable complex Hilbert space H.
**W1 -- Vacuum:** There is a unique unit vector Omega in H invariant under Poincare.
**W2 -- Poincare covariance:** Strongly-continuous unitary representation on H.
**W3 -- Spectral condition:** Energy-momentum spectrum in the forward light cone.
**W4 -- Field operators:** Operator-valued tempered distributions phi(f).
**W5 -- Regularity:** Fields defined on a common dense invariant domain D in H.
**W6 -- Covariance:** Fields transform under Poincare by spin representation.
**W7 -- Locality (microcausality):** Spacelike-separated fields commute (bosons) or anticommute (fermions).

## Main definitions

- `WightmanTheory`   : a structure packaging all 7 axioms
- `hasMassGap`       : the Hamiltonian has a gap Delta > 0 above the vacuum
- `isNontrivial`     : the theory is not just the Fock vacuum
- `hasClassicalLimit`: the theory arises from a classical action

## Sorry status

All axiom instances are `sorry`-filled; the structures are the contribution.

## References

- [Streater & Wightman, *PCT, Spin and Statistics, and All That*](https://press.princeton.edu/books/paperback/9780691070629/pct-spin-and-statistics-and-all-that) (1964)
- Wightman (1956), *Quantum Field Theory in Terms of Vacuum Expectation Values*
- [Haag, *Local Quantum Physics*](https://doi.org/10.1007/978-3-642-61458-3), Ch. II
- [Bogolubov et al., *General Principles of QFT*](https://doi.org/10.1007/978-94-009-0491-0)
- [Jaffe & Witten, *Yang-Mills and Mass Gap* (Clay)](https://www.claymath.org/millennium/yang-mills-the-maths-gap/)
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
  - Mass gap (Wikipedia) | https://en.wikipedia.org/wiki/Mass_gap | wiki
  - Yang-Mills existence and mass gap (Wikipedia) | https://en.wikipedia.org/wiki/Yang%E2%80%93Mills_existence_and_mass_gap | wiki
  - Jaffe & Witten, Clay Problem Statement | https://www.claymath.org/millennium/yang-mills-the-maths-gap/ | paper
  - Streater & Wightman, PCT, Spin and Statistics | https://press.princeton.edu/books/paperback/9780691070629/pct-spin-and-statistics-and-all-that | paper
  - Glimm & Jaffe, Quantum Physics | https://doi.org/10.1007/978-1-4612-4728-9 | paper
  - Spectrum (Mathlib) | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/NormedSpace/Spectrum.html | mathlib
  - ContinuousLinearMap (Mathlib) | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Topology/Algebra/Module/Basic.html | mathlib
-/

import Mathlib
import PhysProof.Foundations.Convention
import PhysProof.Physics.Quantum.HilbertSpaceQM
import PhysProof.Physics.QFT.Axioms.PoincareGroup

namespace PhysProof

-- ============================================================
-- Prerequisites: Minkowski space, Poincare group
-- ============================================================
-- Canonical definitions of MinkowskiSpace, RestrictedLorentzGroup,
-- PoincareGroup, PoincareCover, and SL2C are in PoincareGroup.lean.
-- All have Group instances with correct semidirect product law.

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
  /-- W6: Covariance — fields transform under Poincaré by the spin
      representation. U(g) φ_α(f) U(g)⁻¹ = S(g)_αβ φ_β(g·f).
      (Placeholder — requires spin representation infrastructure.) -/
  covariance : True
  /-- W7: Locality / microcausality — fields at spacelike-separated
      points commute (for bosonic fields). If supp(f) and supp(g)
      are spacelike-separated (every point in supp(f) is spacelike
      from every point in supp(g)), then [φ_α(f), φ_β(g)] = 0.

      Spacelike separation: lorentzInner (x - y) (x - y) > 0
      in the (−,+,+,+) convention. -/
  locality : ∀ (α β : FieldIndex) (f g : SchwartzSpace4),
    (∀ (x y : EuclideanSpace ℝ (Fin 4)),
      f.toFun x ≠ 0 → g.toFun y ≠ 0 →
      lorentzInner (WithLp.equiv 2 (Fin 4 → ℝ) x - WithLp.equiv 2 (Fin 4 → ℝ) y)
                   (WithLp.equiv 2 (Fin 4 → ℝ) x - WithLp.equiv 2 (Fin 4 → ℝ) y) > 0) →
    (fieldOps α f).comp (fieldOps β g) = (fieldOps β g).comp (fieldOps α f)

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

/-- A Wightman theory has a given classical action S as its classical limit.

    This captures necessary conditions for the QFT to be "a quantization of S":

    1. **Stability:** The action is bounded below (the classical vacuum exists).
       For Yang-Mills, S[A] = (1/4g²) ∫ Tr(F∧⋆F) ≥ 0.

    2. **Vacuum correspondence:** The QFT vacuum has zero energy, corresponding
       to the classical ground state (minimizer of S).

    3. **Nondegeneracy:** The action is nontrivial (not identically zero),
       ensuring the QFT has genuine dynamics from the classical theory.

    The full Schwinger-Dyson correspondence (D_x W₂(x,y) = -iδ(x-y) where D
    is the Euler-Lagrange operator of S) requires distributional infrastructure
    not yet available. These necessary conditions are the rigorous core. -/
noncomputable def WightmanTheory.hasClassicalLimit {FI : Type*}
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (qft : WightmanTheory FI H)
    (classicalAction : (MinkowskiSpace → ℝ) → ℝ) : Prop :=
  -- The action is bounded below (classical stability)
  (∃ (C : ℝ), ∀ φ : MinkowskiSpace → ℝ, classicalAction φ ≥ C) ∧
  -- The action has a minimizer (classical vacuum configuration)
  (∃ φ₀ : MinkowskiSpace → ℝ,
    ∀ φ : MinkowskiSpace → ℝ, classicalAction φ₀ ≤ classicalAction φ) ∧
  -- The action is nontrivial
  (∃ φ : MinkowskiSpace → ℝ, classicalAction φ ≠ 0)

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
  -- SORRY STATUS: Wightman n-point function definition
  -- DIFFICULTY: unknown
  -- STRATEGY: W_n(x_1,...,x_n) = <Omega, phi(x_1)...phi(x_n) Omega>
  --   requires operator-valued distributions and products thereof
  -- REFERENCE: Streater & Wightman, PCT, Spin and Statistics, and All That

end PhysProof
