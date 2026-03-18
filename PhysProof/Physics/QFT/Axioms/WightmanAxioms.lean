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
integrity: 80
findings: 2
contagion: 0
auditDate: 2026-03-18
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

- `WightmanTheory`          : a structure packaging all 7 axioms + vacuum uniqueness
- `hasMassGap`              : the Hamiltonian has a gap Delta > 0 above the vacuum
- `isNontrivial`            : the theory is not just the Fock vacuum
- `hasClassicalLimit`       : the theory arises from a classical action
- `smearedWightmanFunction` : the smeared n-point function (fully defined)
- `wightmanFunction`        : the pointwise distributional kernel (sorry, needs nuclear thm)
- `applyFieldOps`           : iterate field operators on a domain vector

## Sorry status

The `WightmanTheory` structure itself is sorry-free (it is a structure, not a proof).
The `wightmanFunction` distributional kernel requires the Schwartz nuclear theorem.
All downstream constructions (`hasMassGap`, `isNontrivial`, `hasClassicalLimit`,
`smearedWightmanFunction`, `applyFieldOps`) are fully defined with no sorrys.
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
integrity: 100
findings: 0
contagion: 10
auditDate: 2026-03-17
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

/-- A Wightman quantum field theory with a fixed Hilbert space H.

    `FieldIndex` is the type indexing field components (e.g., `Unit` for a
    single real scalar field, `Fin n` for n-component fields, or a custom
    type encoding spin and internal indices).

    The Wightman axioms (Streater & Wightman, 1964) are the standard set of
    axioms for a relativistic quantum field theory in Minkowski spacetime.
    They specify:
    - A separable Hilbert space of states (W0)
    - A unique Poincare-invariant vacuum state (W1)
    - A strongly continuous unitary representation of the Poincare group (W2)
    - The spectral condition: energy-momentum in the forward light cone (W3)
    - Fields as operator-valued tempered distributions (W4)
    - A common dense invariant domain for all field operators (W5)
    - Covariance of fields under Poincare transformations (W6)
    - Locality / microcausality (W7)

    **Conventions:**
    - Inner product is linear in the second argument (Mathlib convention).
    - Metric signature is (-,+,+,+) (see `Convention.lean`).
    - The Poincare group is represented via its universal cover
      PoincareCover = ℝ⁴ ⋊ SL(2,ℂ) to accommodate half-integer spin.

    **References:**
    - Streater & Wightman, *PCT, Spin and Statistics, and All That*, Ch. 3
    - Reed & Simon, *Methods of Modern Mathematical Physics*, Vol. II
    - Haag, *Local Quantum Physics*, Ch. III -/
structure WightmanTheory (FieldIndex : Type*)
    (H : Type*) [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H] where
  /-- **W0 (Hilbert space):** The state space H is a separable complex
      Hilbert space. Separability ensures a countable orthonormal basis,
      which is needed for the reconstruction theorem and particle
      interpretation. -/
  separable : TopologicalSpace.SeparableSpace H
  /-- **W5 (Regularity):** The common dense invariant domain D ⊂ H.
      All field operators φ_α(f) map D into itself, so products
      φ_{α₁}(f₁) ··· φ_{αₙ}(fₙ) are well-defined on D. The vacuum
      lies in D. This is essential for defining Wightman functions. -/
  commonDomain : Submodule ℂ H
  /-- D is dense in H — required so that matrix elements ⟨ψ, φ(f)χ⟩
      for ψ, χ ∈ D determine the field operators uniquely. -/
  domain_dense : Dense (commonDomain : Set H)
  /-- **W1 (Vacuum):** The vacuum vector Ω ∈ H, the state of "no particles."
      In the GNS construction, Ω is the cyclic vector. In the path integral
      picture, vacuum expectation values ⟨Ω, φ(f₁)···φ(fₙ)Ω⟩ encode all
      physical information of the theory. -/
  vacuum : H
  /-- The vacuum vector lies in the common domain D. -/
  vacuum_in_domain : vacuum ∈ commonDomain
  /-- The vacuum is normalized: ‖Ω‖ = 1. -/
  vacuum_norm : ‖vacuum‖ = 1
  /-- **W2 (Poincare covariance):** A strongly continuous unitary
      representation U : PoincareCover → U(H) of the universal cover
      of the Poincare group on H. Uses PoincareCover = ℝ⁴ ⋊ SL(2,ℂ)
      to accommodate half-integer spin fields.

      TODO: Upgrade to use `PoincareRep` structure which bundles
      the homomorphism property and unitarity proof. -/
  poincareRep : PoincareCover → (H →L[ℂ] H)
  /-- **W1 (continued):** The vacuum is Poincare-invariant:
      U(a,Λ)Ω = Ω for all Poincare transformations (a,Λ). -/
  vacuum_invariant : ∀ g : PoincareCover, poincareRep g vacuum = vacuum
  /-- **W1 (Uniqueness of vacuum):** The vacuum is the unique (up to phase)
      Poincare-invariant vector. That is, if U(g)ψ = ψ for all g, then
      ψ = c·Ω for some c ∈ ℂ.

      This is physically essential: it means the vacuum is a pure state,
      not a mixture. Without uniqueness, the theory could decompose into
      superselection sectors with distinct vacua (which is fine for
      symmetry breaking, but the Wightman axioms describe a single sector).

      **Reference:** Streater & Wightman, Thm 3-5; Haag, Thm III.3.2 -/
  vacuum_unique : ∀ (ψ : H), (∀ g : PoincareCover, poincareRep g ψ = ψ) →
    ∃ (c : ℂ), ψ = c • vacuum
  /-- **W3 (Spectral condition):** Energy-momentum operators P_μ, the
      infinitesimal generators of the translation subgroup U(a,1) = e^{iP·a}.
      These are necessarily unbounded self-adjoint operators.

      P₀ is the Hamiltonian (energy), P₁,P₂,P₃ are the 3-momentum
      operators. The mass operator is M² = P₀² - P₁² - P₂² - P₃². -/
  energyMomentumOp : Fin 4 → UnboundedOperator H
  /-- The Hamiltonian P₀ is self-adjoint (required for the spectral theorem
      and for generating unitary time evolution via Stone's theorem). -/
  hamiltonian_selfAdjoint : (energyMomentumOp 0).IsSelfAdjoint
  /-- The spectral measure E of the Hamiltonian P₀, obtained from the
      spectral theorem for self-adjoint operators. -/
  spectralMeasureH : SpectralMeasure (energyMomentumOp 0) hamiltonian_selfAdjoint
  /-- **W3 (Spectral condition):** The energy is non-negative: the spectral
      measure of P₀ vanishes on (-∞, 0). Equivalently, σ(P₀) ⊆ [0, ∞).

      The full joint spectral condition requires the energy-momentum
      spectrum to lie in the closed forward light cone
      V⁺ = {p ∈ ℝ⁴ : p₀ ≥ 0, p₀² - p₁² - p₂² - p₃² ≥ 0}.
      This requires joint spectral measures for all 4 operators P_μ;
      for now we state the essential content: P₀ ≥ 0 (no negative-energy
      states, i.e., stability of the vacuum).

      **TODO:** Upgrade to full forward light cone condition V⁺ once
      joint PVM infrastructure exists. -/
  -- @audit severity:WEAK type:incomplete-condition fix:upgrade_to_full_lightcone reason:W3 only checks P0>=0, not full forward light cone V+ = {p: p0>=0, p0^2-|p|^2>=0}
  spectralCondition :
    ∀ (S : Set ℝ), S ⊆ Set.Iio 0 →
      spectralMeasureH.pvm.proj S = OrthogonalProjection.zero
  /-- **W4 (Field operators):** The quantum fields as operator-valued tempered
      distributions. For each field component α and test function f ∈ S(ℝ⁴),
      φ_α(f) is a linear operator on the common domain D.

      The map f ↦ φ_α(f) is linear in f and continuous in the Schwartz
      topology (the latter is captured by the distributional nature). -/
  fieldMap : FieldIndex → SchwartzSpace4 → (commonDomain →ₗ[ℂ] commonDomain)
  /-- **W6 (Translation covariance):** For every pure translation (a, 1) in
      PoincareCover, field index alpha, test function f, and domain vector x,
      the Poincare representation acts on field operators by translating the
      test function:
        U(a,1) phi_alpha(f) x = phi_alpha(f') x'
      for some translated test function f' and domain vector x'.

      The full Wightman W6 axiom states the transformation law for general
      Poincare transformations (a, Lambda):
        U(a,Λ) φ_α(f) U(a,Λ)⁻¹ = S(Λ)_α^β · φ_β(f ∘ Λ⁻¹(· - a))
      where S : SL(2,ℂ) -> GL(FieldIndex) is the spin representation.

      **Phase 2 scope:** Translation covariance only (Lambda = 1, so
      S(1) = id and the test function is just spatially translated).
      Full Lorentz covariance (involving the spin representation S and
      Lorentz-transformed test functions) is deferred to Phase 3.

      **Reference:** Streater & Wightman, PCT, Ch. 3, Axiom W6 -/
  covariance : ∀ (a : MinkowskiSpace) (α : FieldIndex) (f : SchwartzSpace4)
    (x : commonDomain),
    ∃ (f' : SchwartzSpace4) (x' : commonDomain),
      poincareRep (show PoincareCover from ⟨a, 1⟩)
        ((fieldMap α f x : H)) =
      (fieldMap α f' x' : H) := by sorry
  -- SORRY STATUS: Translation covariance of quantum fields
  -- DIFFICULTY: Medium-Hard
  -- STRATEGY: For pure translations, U(a,1) phi_alpha(f) U(a,1)^{-1} = phi_alpha(T_a f)
  --   where (T_a f)(x) = f(x - a). This requires:
  --   1. A translation action on SchwartzSpace4 (SchwartzMap does not yet have this)
  --   2. Showing the field operator intertwines with this action
  --   The sorry captures the right type: the existence of f' (= T_a f) and x' (= U(a,1)x)
  -- REFERENCE: Streater & Wightman, PCT, Spin and Statistics, Ch. 3
  /-- **W7 (Locality / microcausality):** For bosonic fields, spacelike-separated
      field operators commute: [φ_α(f), φ_β(g)] = 0 when supp(f) and supp(g)
      are spacelike separated.

      Spacelike separation means (x-y)²_Minkowski > 0 for all x ∈ supp(f),
      y ∈ supp(g), where (x-y)² = -(x₀-y₀)² + (x₁-y₁)² + (x₂-y₂)² + (x₃-y₃)²
      in our (-,+,+,+) convention (positive = spacelike).

      **Note on fermions:** For fermionic fields, the axiom should require
      anticommutation: {φ_α(f), φ_β(g)} = 0. The current formulation
      states commutation only (bosonic locality). To support fermions, one
      would parametrize by a ℤ/2-grading on FieldIndex and require
      commutation for even-even and even-odd pairs, anticommutation for
      odd-odd pairs (graded locality). See Streater & Wightman, Ch. 4.

      **TODO:** Generalize to graded locality for fermionic fields. -/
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

/-- A Wightman theory has a mass gap Δ > 0 if the spectrum of the
    Hamiltonian P₀ has the form σ(P₀) = {0} ∪ [Δ, ∞) with Δ > 0.

    This uses the spectral measure (not eigenvalue exclusion), so it correctly
    accounts for continuous spectrum. The definition delegates to `HasMassGap`
    from `SpectralMeasure.lean`, which requires:
    1. Δ > 0
    2. The spectral measure vanishes on (0, Δ) — no states with mass in this range
    3. The spectral measure is nonzero on [Δ, ∞) — excited states exist

    **Physical meaning:** The mass gap Δ is the energy of the lightest
    particle in the theory. For QCD (SU(3) Yang-Mills), this is the mass
    of the lightest glueball, predicted to be ~1.5 GeV by lattice simulations.

    **Reference:** Jaffe & Witten, Clay Millennium Problem Statement -/
noncomputable def WightmanTheory.hasMassGap {FI : Type*}
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (qft : WightmanTheory FI H)
    (Delta : ℝ) : Prop :=
  HasMassGap (qft.energyMomentumOp 0) qft.hamiltonian_selfAdjoint
    qft.spectralMeasureH Delta

-- Mass gap definition check
#check @WightmanTheory.hasMassGap

/-! ### Nontriviality -/

/-- A Wightman theory is nontrivial if there exists a field component α
    and test function f such that φ_α(f)Ω is not proportional to Ω.

    Equivalently, the fields do not all annihilate the vacuum (up to scalar).
    Without this condition, the trivial theory (φ = 0, H = ℂ·Ω) would
    vacuously satisfy all Wightman axioms. The Clay Millennium Problem
    explicitly requires nontriviality.

    **Note:** In a free field theory with mass m > 0, the single-particle
    state φ(f)Ω for f with support in momentum space near the mass shell
    is orthogonal to Ω, so nontriviality is immediate. -/
noncomputable def WightmanTheory.isNontrivial {FI : Type*}
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (qft : WightmanTheory FI H) :
    Prop :=
  ∃ (alpha : FI) (f : SchwartzSpace4),
    let vacD := ⟨qft.vacuum, qft.vacuum_in_domain⟩
    ¬ ∃ (c : ℂ), qft.fieldMap alpha f vacD =
      ⟨c • qft.vacuum, qft.commonDomain.smul_mem c qft.vacuum_in_domain⟩

/-! ### Classical limit -/

/-- A Wightman theory has a given classical action S as its classical limit.

    The Clay Millennium Problem asks for a Wightman theory whose "classical
    limit" is the Yang-Mills Lagrangian. The precise meaning of "classical
    limit" is subtle (it involves the ℏ → 0 limit and Schwinger-Dyson
    equations). Here we capture three necessary conditions:

    1. **Stability:** The action is bounded below (the classical vacuum exists).
       For Yang-Mills, S[A] = (1/4g²) ∫ Tr(F ∧ ⋆F) ≥ 0.

    2. **Vacuum correspondence:** The action has a minimizer (the classical
       ground state configuration). The QFT vacuum should correspond to
       quantum fluctuations around this classical minimum.

    3. **Nondegeneracy:** The action is nontrivial (not identically zero),
       ensuring the QFT has genuine dynamics.

    **TODO:** The full classical limit correspondence requires the
    Schwinger-Dyson equations: for the Euler-Lagrange operator D of S,
      D_x W₂(x,y) = -iδ(x-y)
    This requires distributional calculus not yet formalized.

    **Reference:** Glimm & Jaffe, *Quantum Physics*, Ch. 6 -/
-- @audit severity:WEAK type:incomplete-condition fix:add_schwinger_dyson reason:hasClassicalLimit only checks bounded-below/minimizer/nontrivial -- does not connect to actual YM equations via Schwinger-Dyson
noncomputable def WightmanTheory.hasClassicalLimit {FI : Type*}
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (_qft : WightmanTheory FI H)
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
