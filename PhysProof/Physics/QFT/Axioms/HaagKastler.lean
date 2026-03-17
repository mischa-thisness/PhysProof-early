/- @dashboard
id: haag_kastler
label: Haag-Kastler AQFT
phase: 3
difficulty: hard
blocks:
blockedBy:
desc: Algebraic QFT: local net of C*-algebras indexed by spacetime regions
relevance: Alternative axiomatic framework emphasizing observables rather than fields. Has advantages for gauge theories where fields are not observable. Connects to the mass gap via the split property and nuclearity conditions.
diffRationale: Mathlib has C*-algebras and von Neumann algebras. Need to formalize: net of local algebras, Haag-Kastler axioms, and connection to Wightman framework.
ref: Haag: Local Quantum Physics
url: https://en.wikipedia.org/wiki/Local_quantum_field_theory
links:
  - Local quantum field theory (Wikipedia) | https://en.wikipedia.org/wiki/Local_quantum_field_theory | wiki
  - Haag-Kastler axioms (nLab) | https://ncatlab.org/nlab/show/Haag-Kastler+axioms | wiki
  - Haag's theorem (Wikipedia) | https://en.wikipedia.org/wiki/Haag%27s_theorem | wiki
  - Haag, Local Quantum Physics | https://doi.org/10.1007/978-3-642-61458-3 | paper
  - Streater & Wightman, PCT, Spin and Statistics | https://press.princeton.edu/books/paperback/9780691070629/pct-spin-and-statistics-and-all-that | paper
  - Glimm & Jaffe, Quantum Physics | https://doi.org/10.1007/978-1-4612-4728-9 | paper
  - CStarAlgebra (Mathlib) | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/CStarAlgebra/Basic.html | mathlib
  - StarAlgHom (Mathlib) | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Algebra/Star/StarAlgHom.html | mathlib
  - GNS construction (Wikipedia) | https://en.wikipedia.org/wiki/Gelfand%E2%80%93Naimark%E2%80%93Segal_construction | wiki
---
# Haag-Kastler Axioms (Algebraic Quantum Field Theory)

## Research by Gemini

**What it is:** Focuses entirely on the *algebras* of local observables assigned to different regions of spacetime, bypassing operator-valued distributions altogether. 

**Role in PhysProof:** While Wightman takes an analytic approach, Haag-Kastler takes an algebraic category-theory approach. Lean 4's strong algebraic systems (like nets of von Neumann algebras) might make aspects of Haag-Kastler easier to formulate.

The Haag-Kastler axioms (also called AQFT) reformulate quantum field theory
in purely algebraic terms: instead of field operators phi(x) acting on a
Hilbert space, one assigns a C*-algebra A(O) of observables to each open
region O of Minkowski spacetime. The net O -> A(O) encodes both the causal
structure and the quantum nature of the theory.

This framework has several advantages over the Wightman approach:
- **Gauge invariance** is built in: only gauge-invariant observables appear.
- **Superselection sectors** emerge naturally from inequivalent representations
  of the net (the DHR theory of Doplicher, Haag, and Roberts).
- **Haag's theorem** shows that the interaction picture fails for relativistic
  QFT -- AQFT avoids this by never relying on a fixed Fock representation.

The Haag-Kastler and Wightman frameworks are related but not equivalent:
under suitable regularity conditions (Wightman -> Borchers -> Haag-Kastler),
a Wightman theory gives rise to a local net, and conversely a net with
sufficiently nice properties yields Wightman fields.

## The Haag-Kastler axioms

**HK1 -- Isotony:** If O_1 c O_2 then A(O_1) embeds into A(O_2).
**HK2 -- Locality (Einstein causality):** Spacelike-separated algebras commute.
**HK3 -- Covariance:** The Poincare group acts by automorphisms on the net.
**HK4 -- Vacuum:** A Poincare-invariant state omega on the quasilocal algebra.
**HK5 -- Spectrum condition:** Positive energy in the GNS representation of omega.

## Main definitions

- `LocalAlgebraNet`  : a net of C*-algebras indexed by open regions
- `HKTheory`         : structure packaging all 5 HK axioms
- `GNS_Hilbert`      : GNS Hilbert space from a state on a C*-algebra
- `HKTheory.hasMassGap` : mass gap via spectral gap in the GNS representation

## Sorry status

All definitions are stubs. C*-algebra machinery uses Mathlib's `CStarAlgebra`.
-/

import Mathlib
import PhysProof.Physics.QFT.Axioms.WightmanAxioms

namespace PhysProof

-- ============================================================
-- Regions of Minkowski space
-- ============================================================

/-- A double cone (or diamond region) in Minkowski space.

    O(x, y) = {z : x ≪ z ≪ y} where ≪ is the causal order. -/
noncomputable def DoubleCone (x y : MinkowskiSpace) : Set MinkowskiSpace :=
  -- z is in the causal future of x and causal past of y:
  -- (z - x) is future-pointing causal: z₀ ≥ x₀ and η(z-x, z-x) ≤ 0
  -- (y - z) is future-pointing causal: y₀ ≥ z₀ and η(y-z, y-z) ≤ 0
  { z | x 0 ≤ z 0 ∧ lorentzInner (z - x) (z - x) ≤ 0 ∧
        z 0 ≤ y 0 ∧ lorentzInner (y - z) (y - z) ≤ 0 }

/-- Causal complement of a region: O' = {x | x spacelike from all y ∈ O}. -/
noncomputable def causalComplement (O : Set MinkowskiSpace) : Set MinkowskiSpace :=
  -- x is spacelike-separated from every point in O: η(x-y, x-y) > 0
  { x | ∀ y ∈ O, lorentzInner (x - y) (x - y) > 0 }

-- ============================================================
-- Net of algebras
-- ============================================================

/-- A local algebra net: a functor from open subsets of Minkowski space
    to C*-algebras (with injective *-homomorphisms on inclusions). -/
structure LocalAlgebraNet where
  /-- The C*-algebra associated to each open region. -/
  algebra : Set MinkowskiSpace → Type*
  [algebraInst : ∀ O, CStarAlgebra (algebra O)]
  /-- Isotony: inclusions induce injective *-homomorphisms. -/
  inclusion : ∀ (O₁ O₂ : Set MinkowskiSpace), O₁ ⊆ O₂ →
    algebra O₁ →⋆ₐ[ℂ] algebra O₂
  /-- The global observable algebra (inductive limit). -/
  globalAlgebra : Type*
  [globalInst : CStarAlgebra globalAlgebra]

-- ============================================================
-- Haag-Kastler theory
-- ============================================================

/-- A theory satisfying the Haag-Kastler axioms. -/
structure HKTheory where
  /-- The local algebra net. -/
  net : LocalAlgebraNet

  -- HK1: Isotony — encoded in `net.inclusion`

  /-- HK2: Locality (Einstein causality) — Spacelike-separated algebras commute. -/
  locality :
    ∀ (O₁ O₂ : Set MinkowskiSpace),
      O₂ ⊆ causalComplement O₁ →
      ∀ (_A₁ : net.algebra O₁) (_A₂ : net.algebra O₂),
        True  -- [ι₁(A₁), ι₂(A₂)] = 0 in global algebra (placeholder)
    -- SORRY STATUS: Needs the commutator in the global algebra

  /-- HK3: Poincare covariance -- The Poincare group acts by automorphisms. -/
  poincareAction : PoincareCover → net.globalAlgebra → net.globalAlgebra

  /-- The action is compatible with isotony. -/
  action_compatible :
    ∀ (_g : PoincareCover) (_O : Set MinkowskiSpace),
      True  -- alpha_g maps A(O) to A(gO) (placeholder)

  /-- HK4: Vacuum state -- The vacuum state omega on the global algebra. -/
  vacuum : net.globalAlgebra → ℂ

  /-- omega is a state (linear, positive, normalised). -/
  vacuum_state : True  -- placeholder for IsState vacuum

  /-- omega is Poincare-invariant. -/
  vacuum_invariant :
    ∀ (g : PoincareCover) (A : net.globalAlgebra),
      vacuum (poincareAction g A) = vacuum A

  /-- HK5: Spectrum condition — In the GNS representation of ω, the
      energy-momentum generators have spectrum in the forward light cone. -/
  spectralCondition : True  -- placeholder

-- ============================================================
-- GNS construction
-- ============================================================

/-- The GNS (Gelfand-Naimark-Segal) construction produces a Hilbert space
    representation from a state ω on a C*-algebra 𝒜.

    Given a state ω : 𝒜 → ℂ, the GNS triple (ℋ, π, Ω) consists of:
    - ℋ : the completion of 𝒜 / (ker ω)
    - π : 𝒜 → B(ℋ) : the representation
    - Ω : the vacuum vector (image of 1 in ℋ) -/
noncomputable def GNS_Hilbert (𝒜 : Type*) [CStarAlgebra 𝒜]
    (_ω : 𝒜 → ℂ) : Type* :=
  sorry
  -- SORRY STATUS: GNS Hilbert space construction
  -- DIFFICULTY: hard
  -- STRATEGY: Quotient A by the left ideal {a : omega(a*a) = 0}, complete
  --   the resulting pre-Hilbert space to obtain H_omega
  -- REFERENCE: Haag, Local Quantum Physics, Ch. III

-- ============================================================
-- Mass gap in algebraic QFT
-- ============================================================

/-- A Haag-Kastler theory has a mass gap if the Hamiltonian in the
    GNS representation has a spectral gap above zero. -/
noncomputable def HKTheory.hasMassGap (_hk : HKTheory) (_Δ : ℝ) : Prop :=
  sorry
  -- SORRY STATUS: Spectral gap of the GNS Hamiltonian
  -- DIFFICULTY: unknown
  -- STRATEGY: Same as Wightman mass gap, applied to the GNS Hilbert space
  -- REFERENCE: Haag, Local Quantum Physics, Ch. V

-- ============================================================
-- Equivalence of Haag-Kastler and Wightman frameworks
-- ============================================================

/-- Under suitable regularity conditions, every Wightman theory gives rise
    to a net of local algebras satisfying the Haag-Kastler axioms. -/
theorem wightman_to_haagKastler {FI : Type*}
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (_qft : WightmanTheory FI H) :
    ∃ _hk : HKTheory, True := by
  sorry
  -- SORRY STATUS: Wightman → Haag-Kastler construction
  -- STRATEGY: 𝒜(O) = C*-algebra generated by {φ(f) : supp f ⊆ O}
  -- DIFFICULTY: Hard — requires showing the axioms are inherited
  -- REFERENCE: Haag, *Local Quantum Physics*, Ch. III

end PhysProof
