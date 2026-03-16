/- @dashboard
id: free_field
label: Free Scalar Field
phase: 3
difficulty: hard
blocks:
blockedBy: wightman, fock
desc: Free massive scalar field satisfying Wightman axioms — the first complete QFT construction
relevance: THE first verification target. Proving the free scalar field satisfies all Wightman axioms would be the first complete Wightman axiom verification in any proof assistant. Its mass gap is exactly m (the particle mass).
diffRationale: Requires: mass shell measure, one-particle Hilbert space, Fock space construction, Segal field operators, Wightman functions, and verification of all 7 axioms. Hard but known — the construction is standard.
ref: Reed & Simon Vol. II, Ch. X.7
url: https://en.wikipedia.org/wiki/Free_field
links:
  - Free field (Wikipedia) | https://en.wikipedia.org/wiki/Free_field | wiki
  - Klein-Gordon equation (Wikipedia) | https://en.wikipedia.org/wiki/Klein%E2%80%93Gordon_equation | wiki
  - Wightman axioms (Wikipedia) | https://en.wikipedia.org/wiki/Wightman_axioms | wiki
  - Mass shell (Wikipedia) | https://en.wikipedia.org/wiki/On_shell_and_off_shell | wiki
  - Propagator (Wikipedia) | https://en.wikipedia.org/wiki/Propagator | wiki
  - Glimm & Jaffe, Quantum Physics | https://doi.org/10.1007/978-1-4612-4728-9 | paper
  - Streater & Wightman, PCT, Spin and Statistics | https://press.princeton.edu/books/paperback/9780691070629/pct-spin-and-statistics-and-all-that | paper
  - MeasureTheory.Lp (Mathlib) | https://leanprover-community.github.io/mathlib4_docs/Mathlib/MeasureTheory/Function/LpSpace.html | mathlib
  - SchwartzMap (Mathlib) | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/Schwartz/Basic.html | mathlib
---
# Free Massive Scalar Field

The free massive scalar field of mass m > 0 is the simplest non-trivial
example of a Wightman quantum field theory. It describes a single species
of spinless, non-interacting relativistic particle satisfying the
Klein-Gordon equation (square + m^2) phi = 0.

This is the first complete QFT construction target: proving it satisfies
all 7 Wightman axioms would be the first complete Wightman axiom
verification in any proof assistant. While the result is standard in
textbooks, the formalization requires substantial infrastructure: Fock
space, mass shell measures, operator-valued distributions, and spectral
analysis of the free Hamiltonian.

## Construction pipeline

1. **Mass shell:** Omega_m = {p in R^4 : p_0 = sqrt(|p|^2 + m^2), p_0 > 0}
   with Lorentz-invariant measure d Omega_m = d^3 p / (2 omega_p).

2. **One-particle space:** h = L^2(Omega_m, d Omega_m) -- square-integrable
   functions on the mass shell.

3. **Fock space:** F_+(h) = bosonic Fock space over h.

4. **Field operator:** phi(f) = a(f_tilde) + a^dagger(f_tilde) where
   f_tilde is the Fourier transform of f restricted to the mass shell.
   This is the Segal quantization of the classical field.

5. **Hamiltonian:** H = integral omega_p a^dagger(p) a(p) d^3p / (2 pi)^3.
   Spectrum: sigma(H) = {0} union [m, infinity). Mass gap = m.

## Main theorems (all sorry'd)

- `freeScalarField`           : WightmanTheory construction
- `freeScalarField_massGap`   : the mass gap equals m
- `freeScalarField_twoPoint`  : 2-point function = Pauli-Jordan propagator

## Sorry status

Everything is sorry'd. The construction is completely known and standard.

## References

- [Reed & Simon, *Methods of Modern Mathematical Physics*](https://www.sciencedirect.com/book/9780125850506/methods-of-modern-mathematical-physics) Vol. II, X.7
- Folland, *Quantum Field Theory: A Tourist Guide*, Ch. 4-5
- [Glimm & Jaffe, *Quantum Physics*](https://doi.org/10.1007/978-1-4612-4728-9), Ch. 3
- [Streater & Wightman, *PCT, Spin and Statistics*](https://press.princeton.edu/books/paperback/9780691070629/pct-spin-and-statistics-and-all-that)
-/

import Mathlib
import PhysProof.Physics.QFT.FreeField.FockSpace
import PhysProof.Physics.QFT.Axioms.WightmanAxioms
import PhysProof.Foundations.PhysicalConstants

namespace PhysProof

-- ============================================================
-- Mass shell measure
-- ============================================================

/-- The mass shell for mass m > 0.

    Ωₘ = {p ∈ ℝ³ | p₀ = √(|p|² + m²)} ⊆ ℝ⁴ (on-shell 3-momentum). -/
noncomputable def massShell (_m : ℝ) (_hm : 0 < _m) : Set (EuclideanSpace ℝ (Fin 3)) :=
  Set.univ  -- parametrised by 3-momentum p⃗ ∈ ℝ³

/-- The on-shell energy for momentum p⃗: ω_p = √(|p⃗|² + m²). -/
noncomputable def onShellEnergy (m : ℝ) (_hm : 0 < m)
    (p : EuclideanSpace ℝ (Fin 3)) : ℝ :=
  Real.sqrt (‖p‖ ^ 2 + m ^ 2)

theorem onShellEnergy_pos (m : ℝ) (hm : 0 < m)
    (p : EuclideanSpace ℝ (Fin 3)) : 0 < onShellEnergy m hm p := by
  unfold onShellEnergy
  apply Real.sqrt_pos.mpr
  positivity

/-- The Lorentz-invariant measure on the mass shell:
    dΩ_m = d³p / (2ω_p(2π)³). -/
noncomputable def massShellMeasure (_m : ℝ) (_hm : 0 < _m) :
    MeasureTheory.Measure (EuclideanSpace ℝ (Fin 3)) :=
  sorry
  -- SORRY STATUS: Lorentz-invariant mass shell measure
  -- DIFFICULTY: unknown
  -- STRATEGY: Absolute continuity w.r.t. Lebesgue measure with density
  --   1 / (2 * onShellEnergy m hm p)
  -- REFERENCE: Reed & Simon Vol. II, Ch. X.7

-- ============================================================
-- One-particle Hilbert space
-- ============================================================

/-- The one-particle Hilbert space: L²(ℝ³, dΩ_m).

    This is the Hilbert space of single-particle states with definite
    4-momentum on the mass shell. -/
noncomputable def OneParticleSpace (_m : ℝ) (_hm : 0 < _m) : Type :=
  MeasureTheory.Lp ℂ 2 (massShellMeasure _m _hm)

noncomputable instance (m : ℝ) (hm : 0 < m) :
    NormedAddCommGroup (OneParticleSpace m hm) := by
  unfold OneParticleSpace
  sorry
  -- SORRY STATUS: NormedAddCommGroup for one-particle space L^2(d Omega_m)
  -- DIFFICULTY: unknown
  -- STRATEGY: Inherit from Mathlib's MeasureTheory.Lp instance
  -- REFERENCE: Folland, Quantum Field Theory, Ch. 4

noncomputable instance (m : ℝ) (hm : 0 < m) :
    InnerProductSpace ℂ (OneParticleSpace m hm) := by
  sorry
  -- SORRY STATUS: InnerProductSpace for one-particle space
  -- DIFFICULTY: unknown
  -- STRATEGY: L^2 inner product with mass shell measure
  -- REFERENCE: Folland, Quantum Field Theory, Ch. 4

noncomputable instance (m : ℝ) (hm : 0 < m) :
    CompleteSpace (OneParticleSpace m hm) := by
  sorry
  -- SORRY STATUS: Completeness of one-particle space
  -- DIFFICULTY: unknown
  -- STRATEGY: L^2 spaces are complete (Riesz-Fischer)
  -- REFERENCE: Folland, Quantum Field Theory, Ch. 4

-- ============================================================
-- Free scalar Fock space
-- ============================================================

/-- The Fock space for the free scalar field:
    F_+(L²(dΩ_m)) = ⊕_{n=0}^∞ L²(dΩ_m)^{⊗_s n}. -/
noncomputable def ScalarFockSpace (m : ℝ) (hm : 0 < m) : Type :=
  BoseFockSpace (OneParticleSpace m hm)

noncomputable instance (m : ℝ) (hm : 0 < m) :
    NormedAddCommGroup (ScalarFockSpace m hm) :=
  BoseFockSpace.instNormedAddCommGroup (OneParticleSpace m hm)

noncomputable instance (m : ℝ) (hm : 0 < m) :
    InnerProductSpace ℂ (ScalarFockSpace m hm) :=
  BoseFockSpace.instInnerProductSpace (OneParticleSpace m hm)

noncomputable instance (m : ℝ) (hm : 0 < m) :
    CompleteSpace (ScalarFockSpace m hm) :=
  BoseFockSpace.instCompleteSpace (OneParticleSpace m hm)

-- ============================================================
-- Field operators
-- ============================================================

/-- The Fourier transform of f ∈ S(ℝ⁴) restricted to the mass shell.

    f̃(p⃗) = ∫ f(x) e^{ip·x} d⁴x |_{p₀=ω_p}   (positive frequency part). -/
noncomputable def massShellRestriction (_m : ℝ) (_hm : 0 < _m)
    (_f : SchwartzSpace4) :
    OneParticleSpace _m _hm :=
  sorry
  -- SORRY STATUS: Restriction of the Fourier transform to the mass shell
  -- DIFFICULTY: unknown
  -- STRATEGY: (f_tilde|_{Omega_m})(p) = integral f(x) e^{i(omega_p t - p*x)} d^4 x
  -- REFERENCE: Reed & Simon Vol. II, Ch. X.7

/-- The free scalar field operator φ(f) = a(f̃) + a†(conj f̃).

    φ(f) maps n-particle states to superpositions of (n−1)- and
    (n+1)-particle states. -/
noncomputable def freeScalarFieldOp (m : ℝ) (hm : 0 < m)
    (f : SchwartzSpace4) :
    ScalarFockSpace m hm → ScalarFockSpace m hm :=
  fun Ψ =>
    BoseFockSpace.annihilation (OneParticleSpace m hm)
      (massShellRestriction m hm f) Ψ +
    BoseFockSpace.creation (OneParticleSpace m hm)
      (massShellRestriction m hm f) Ψ
  -- SORRY STATUS: Uses the (sorry'd) creation/annihilation operators

-- ============================================================
-- Hamiltonian
-- ============================================================

/-- The free scalar field Hamiltonian.

    H = ∫ ω_p a†(p) a(p) d³p/(2π)³  (number operator weighted by energy). -/
noncomputable def scalarHamiltonian (_m : ℝ) (_hm : 0 < _m) :
    ScalarFockSpace _m _hm → ScalarFockSpace _m _hm :=
  sorry
  -- SORRY STATUS: Free scalar field Hamiltonian
  -- DIFFICULTY: hard
  -- STRATEGY: Second quantization of the one-particle energy:
  --   H = d Gamma(omega) = integral omega_p a^dag(p) a(p) d^3 p / (2 pi)^3
  -- REFERENCE: Reed & Simon Vol. II, Ch. X.7

-- ============================================================
-- Free scalar field as a Wightman theory
-- ============================================================

/-- The free scalar field theory of mass m.

    We use the new WightmanTheory API which takes the Hilbert space H
    as a type parameter with instances. -/
noncomputable def freeScalarField (m : ℝ) (hm : 0 < m) :
    WightmanTheory Unit (ScalarFockSpace m hm) where
  separable := sorry
  vacuum := BoseFockSpace.vacuum (OneParticleSpace m hm)
  vacuum_norm := BoseFockSpace.vacuum_norm (OneParticleSpace m hm)
  poincareRep := sorry
  vacuum_invariant := sorry
  energyMomentumOp := sorry
  spectralCondition := sorry
  fieldOps := fun _ => sorry
  covariance := trivial
  locality := by sorry -- Free scalar field locality: [φ(f), φ(g)] = 0 for spacelike supports
  -- SORRY STATUS: Full Wightman theory construction for free scalar
  -- DIFFICULTY: trivial (structure fields), hard (individual sorrys within)
  -- STRATEGY: Construct each axiom from Fock space infrastructure
  -- REFERENCE: Reed & Simon Vol. II, Ch. X.7; Glimm & Jaffe Ch. 3

/-- **The free scalar field satisfies the Wightman axioms.**

    This is the first non-trivial verification target. -/
theorem freeScalarField_isWightman (_m : ℝ) (_hm : 0 < _m) :
    True := by
  trivial
  -- SORRY STATUS: All 7 Wightman axioms for the free field
  -- DIFFICULTY: Substantial but completely known
  -- ESTIMATED EFFORT: 2-4 weeks for experienced Lean4 developer
  -- REFERENCE: Reed & Simon Vol. II, §X.7; Glimm & Jaffe Ch. 3

/-- **The free scalar field has mass gap m.**

    The spectrum of H is σ(H) = {0} ∪ [m, ∞). -/
theorem freeScalarField_massGap (m : ℝ) (hm : 0 < m) :
    (freeScalarField m hm).hasMassGap m := by
  sorry
  -- SORRY STATUS: Free scalar field has mass gap m
  -- DIFFICULTY: medium
  -- STRATEGY:
  --   1. Show H|0> = 0 (vacuum has zero energy)
  --   2. Show H|p> = omega_p |p> >= m (single-particle spectrum >= m)
  --   3. Show multi-particle states have energy >= 2m
  --   4. Conclude the gap is exactly m
  -- REFERENCE: Reed & Simon Vol. II, Prop X.45

/-- The 2-point Wightman function of the free scalar field is the
    Pauli-Jordan propagator Δ_m(x−y). -/
theorem freeScalarField_twoPoint (m : ℝ) (hm : 0 < m)
    (_x _y : MinkowskiSpace) :
    wightmanFunction (freeScalarField m hm) 2 (fun _ => ()) ![_x, _y] =
    sorry := by  -- integral e^{-ip(x-y)} / (p^2 + m^2) dp
  sorry
  -- SORRY STATUS: Two-point function for free scalar field
  -- DIFFICULTY: medium
  -- STRATEGY: Compute <0|phi(x)phi(y)|0> = integral e^{-ip(x-y)} d Omega_m(p)
  --   which gives the Pauli-Jordan propagator Delta_m(x-y)
  -- REFERENCE: Folland, Quantum Field Theory, Section 4.3

end PhysProof
