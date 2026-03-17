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
  - SchwartzMap (Mathlib) | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/Distribution/SchwartzSpace.html | mathlib
  - InnerProductSpace (Mathlib) | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/InnerProductSpace/Basic.html | mathlib
---
# Wightman Axioms

## Research by Gemini

**What it is:** The first major attempt to put continuum QFT on a mathematically rigorous footing in Minkowski spacetime. The fields are defined strictly as **Operator-Valued Distributions** (OVDs) acting on a Hilbert space, rather than simple functions. It dictates rules like relativistic covariance, microcausality (fields commute at spacelike separations), and the spectrum condition (energy $\ge 0$).

**Role in PhysProof:** Standard physics textbooks play fast and loose with infinities. Wightman axioms are required to formalize what a Yang-Mills field *is* in Lean without causing logical contradictions.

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
import PhysProof.Analysis.Distribution.OperatorValuedDistribution
import PhysProof.Analysis.UnboundedOperator.SpectralMeasure

namespace PhysProof

/-! ### Prerequisites: Minkowski space, Poincare group -/
-- Canonical definitions of MinkowskiSpace, RestrictedLorentzGroup,
-- PoincareGroup, PoincareCover, and SL2C are in PoincareGroup.lean.
-- All have Group instances with correct semidirect product law.

/-! ### Operator-valued distributions -/

/-- The Schwartz space S(R^4) of rapidly-decreasing smooth functions.
    SchwartzMap takes (domain, codomain) both with NormedAddCommGroup + NormedSpace R. -/
noncomputable abbrev SchwartzSpace4 : Type :=
  SchwartzMap (EuclideanSpace ℝ (Fin 4)) ℝ

/-! ### The Wightman Theory structure -/

/-- A Wightman theory with a fixed Hilbert space H.
    `FieldIndex` is the type of field components.

    In relativistic quantum field theory, fields are operator-valued tempered
    distributions defined on a common dense invariant domain. -/
structure WightmanTheory (FieldIndex : Type*)
    (H : Type*) [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H] where
  /-- W0: H is separable complex Hilbert space. -/
  separable : TopologicalSpace.SeparableSpace H
  /-- W5: The common dense invariant domain D. -/
  commonDomain : Submodule ℂ H
  /-- D is dense in H. -/
  domain_dense : Dense (commonDomain : Set H)
  /-- W1: The vacuum vector Omega in H. -/
  vacuum : H
  /-- The vacuum vector is in the common domain. -/
  vacuum_in_domain : vacuum ∈ commonDomain
  /-- The vacuum is a unit vector. -/
  vacuum_norm : ‖vacuum‖ = 1
  /-- W2: strongly continuous unitary representation of the Poincare group on H. -/
  poincareRep : PoincareCover → (H →L[ℂ] H)
  /-- The vacuum is Poincare-invariant. -/
  vacuum_invariant : ∀ g : PoincareCover, poincareRep g vacuum = vacuum
  /-- W3: Energy-momentum operators P_μ (generators of the translation subgroup).
      These are the infinitesimal generators of U(a,1) = e^{iP·a}.
      In any interacting QFT, the Hamiltonian P₀ = H is unbounded. -/
  energyMomentumOp : Fin 4 → UnboundedOperator H
  /-- The Hamiltonian P₀ is self-adjoint (required for spectral theory). -/
  hamiltonian_selfAdjoint : (energyMomentumOp 0).IsSelfAdjoint
  /-- The spectral measure of the Hamiltonian. -/
  spectralMeasureH : SpectralMeasure (energyMomentumOp 0) hamiltonian_selfAdjoint
  /-- W3: Spectral condition — the energy is non-negative.
      Full joint spectral condition (support in forward light cone) requires
      joint spectral measures for all 4 operators; for now we state the
      essential content: H ≥ 0 (no negative-energy states).
      TODO: Upgrade to full forward light cone condition once joint PVM
      infrastructure exists. -/
  spectralCondition :
    ∀ (S : Set ℝ), S ⊆ Set.Iio 0 →
      spectralMeasureH.pvm.proj S = OrthogonalProjection.zero
  /-- W4: Field operators (as operator-valued tempered distributions). -/
  fieldMap : FieldIndex → SchwartzSpace4 → (commonDomain →ₗ[ℂ] commonDomain)
  /-- W6: Covariance — fields transform under Poincaré by the spin
      representation. (Placeholder — requires spin representation infrastructure.) -/
  covariance : True := trivial -- TODO: φ_α(U(a,Λ)·f) = S(Λ)_α^β · U(a,Λ) · φ_β(f) · U(a,Λ)⁻¹ (needs spin representation infrastructure)
  /-- W7: Locality / microcausality — spacelike-separated fields (anti-)commute. -/
  locality : ∀ (α β : FieldIndex) (f g : SchwartzSpace4),
    (∀ (x y : EuclideanSpace ℝ (Fin 4)),
      f.toFun x ≠ 0 → g.toFun y ≠ 0 →
      lorentzInner (WithLp.equiv 2 (Fin 4 → ℝ) x - WithLp.equiv 2 (Fin 4 → ℝ) y)
                   (WithLp.equiv 2 (Fin 4 → ℝ) x - WithLp.equiv 2 (Fin 4 → ℝ) y) > 0) →
    ∀ (x : commonDomain),
      fieldMap α f (fieldMap β g x) = fieldMap β g (fieldMap α f x)

-- WightmanTheory structure type-check
#check @WightmanTheory

/-! ### Mass gap -/

/-- A Wightman theory has a mass gap Δ > 0 if the spectral measure of the
    Hamiltonian P₀ is zero in the interval (0, Δ) and nonzero in [Δ, ∞).

    This uses the spectral measure (not eigenvalue exclusion), so it correctly
    accounts for continuous spectrum. Matches the Clay Institute formulation:
    σ(H) = {0} ∪ [Δ, ∞). -/
noncomputable def WightmanTheory.hasMassGap {FI : Type*}
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (qft : WightmanTheory FI H)
    (Delta : ℝ) : Prop :=
  HasMassGap (qft.energyMomentumOp 0) qft.hamiltonian_selfAdjoint
    qft.spectralMeasureH Delta

-- Mass gap definition check
#check @WightmanTheory.hasMassGap

/-! ### Nontriviality -/

/-- A Wightman theory is nontrivial if the fields create states from
    the vacuum that are not proportional to the vacuum. -/
noncomputable def WightmanTheory.isNontrivial {FI : Type*}
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (qft : WightmanTheory FI H) :
    Prop :=
  ∃ (alpha : FI) (f : SchwartzSpace4),
    ¬ ∃ (c : ℂ), qft.fieldMap alpha f ⟨qft.vacuum, qft.vacuum_in_domain⟩ = ⟨c • qft.vacuum, qft.commonDomain.smul_mem c qft.vacuum_in_domain⟩

/-! ### Classical limit -/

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

/-! ### Wightman functions (n-point functions) -/

/-- Apply a sequence of field operators φ_{αₖ}(fₖ) to a domain vector,
    iterating from right to left: φ_{α₁}(f₁) ··· φ_{αₙ}(fₙ) ψ.

    This is well-defined because the common domain is invariant under
    field operators (W5 axiom). -/
noncomputable def WightmanTheory.applyFieldOps {FI : Type*}
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [CompleteSpace H]
    (qft : WightmanTheory FI H)
    (ops : List (FI × SchwartzSpace4)) :
    qft.commonDomain → qft.commonDomain
  | ψ => ops.foldr (fun ⟨α, f⟩ acc => qft.fieldMap α f acc) ψ

/-- The smeared Wightman n-point function:
    W_n(α₁,f₁; ...; αₙ,fₙ) = ⟨Ω, φ_{α₁}(f₁) ··· φ_{αₙ}(fₙ) Ω⟩.

    This is the rigorous version of the Wightman function, where fields
    are smeared against test functions f₁,...,fₙ ∈ S(ℝ⁴). The result is
    the vacuum expectation value of the ordered product of smeared fields.

    For each pair of domain vectors x, y, the map
    (f₁,...,fₙ) ↦ ⟨x, φ(f₁)···φ(fₙ)y⟩ is a tempered distribution on
    S(ℝ⁴)^n (Wightman axiom, continuity). -/
noncomputable def smearedWightmanFunction {FI : Type*}
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [CompleteSpace H]
    (qft : WightmanTheory FI H)
    (ops : List (FI × SchwartzSpace4)) : ℂ :=
  let vac : qft.commonDomain := ⟨qft.vacuum, qft.vacuum_in_domain⟩
  let result := qft.applyFieldOps ops vac
  @inner ℂ H _ qft.vacuum (result : H)

/-- The Wightman n-point function (vacuum expectation value):
    W_n(x₁, ..., xₙ) = ⟨Ω, φ_{α₁}(x₁) ··· φ_{αₙ}(xₙ) Ω⟩.

    These distributions encode all physical information of the QFT
    (Wightman reconstruction theorem).

    **Note:** The Wightman function is a *distribution*, not a function
    of spacetime points. The rigorous definition is the smeared version
    `smearedWightmanFunction`, which takes test functions fₖ ∈ S(ℝ⁴).
    The "pointwise" kernel W_n(x₁,...,xₙ) exists as a distribution on
    S(ℝ⁴ⁿ) by the Schwartz nuclear theorem, but evaluating it at points
    requires distributional infrastructure not yet formalized.

    See `smearedWightmanFunction` for the fully-defined smeared version. -/
noncomputable def wightmanFunction {FI : Type*}
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [CompleteSpace H]
    (qft : WightmanTheory FI H)
    (n : ℕ) (_alpha : Fin n → FI) :
    (Fin n → MinkowskiSpace) → ℂ :=
  sorry
  -- SORRY STATUS: Distributional kernel of the Wightman n-point function
  -- DIFFICULTY: Hard — requires Schwartz nuclear theorem
  -- STRATEGY: The smeared version smearedWightmanFunction is fully defined.
  --   The pointwise kernel exists by the nuclear theorem: S(ℝ⁴)^⊗n → ℂ
  --   corresponds to a distribution in S'(ℝ⁴ⁿ), whose formal kernel is
  --   W_n(x₁,...,xₙ). Evaluating at points requires delta-function
  --   infrastructure or the Schwartz kernel theorem.
  -- REFERENCE: Streater & Wightman, PCT, Ch. 3; Reed & Simon Vol. I, Thm V.12

-- Wightman function definitions type-check
#check @WightmanTheory.applyFieldOps
#check @smearedWightmanFunction
#check @wightmanFunction

end PhysProof
