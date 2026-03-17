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

/-! ### Regions of Minkowski space -/

/-- A double cone (diamond region) in Minkowski space: the intersection of the
causal future of x with the causal past of y.

O(x, y) = {z in M : x ≪ z ≪ y}

where ≪ denotes the causal ordering. Concretely, z is in the double cone if
the Lorentz interval from x to z is timelike or null with z in the future
of x, and similarly z is in the past of y. Double cones form a base for the
topology of causally convex open sets in Minkowski space.

In algebraic QFT, double cones are the standard indexing regions for local
algebras of observables. Any bounded causally convex open region can be
expressed as a union of double cones.

Reference: Haag, Local Quantum Physics, Ch. III.1. -/
noncomputable def DoubleCone (x y : MinkowskiSpace) : Set MinkowskiSpace :=
  -- z is in the causal future of x and causal past of y:
  -- (z - x) is future-pointing causal: z₀ ≥ x₀ and η(z-x, z-x) ≤ 0
  -- (y - z) is future-pointing causal: y₀ ≥ z₀ and η(y-z, y-z) ≤ 0
  { z | x 0 ≤ z 0 ∧ lorentzInner (z - x) (z - x) ≤ 0 ∧
        z 0 ≤ y 0 ∧ lorentzInner (y - z) (y - z) ≤ 0 }

/-- The causal complement of a spacetime region O.

O' = {x in M : x is spacelike separated from every y in O}

A point x is in the causal complement if the Lorentz interval (x - y)^2 > 0
(spacelike) for every y in O. The causal complement plays a central role in
the Haag-Kastler locality axiom: observables localized in O must commute with
observables localized in O'. This encodes Einstein causality -- measurements
in spacelike-separated regions cannot influence each other.

Reference: Haag, Local Quantum Physics, Ch. III.1. -/
noncomputable def causalComplement (O : Set MinkowskiSpace) : Set MinkowskiSpace :=
  -- x is spacelike-separated from every point in O: η(x-y, x-y) > 0
  { x | ∀ y ∈ O, lorentzInner (x - y) (x - y) > 0 }

/-! ### Net of algebras -/

/-- A local algebra net: a covariant functor from open subsets of Minkowski
space to C*-algebras, with injective star-homomorphisms on inclusions.

The net O |-> A(O) assigns to each open region O of Minkowski space a
C*-algebra A(O) of "observables measurable within O". The inclusion maps
express that an observable measurable in a smaller region is also measurable
in any larger region containing it (isotony). The inductive limit of all
local algebras is the quasilocal algebra A, which carries the global
structure of the theory.

This is the fundamental data of algebraic quantum field theory (AQFT).

Reference: Haag, Local Quantum Physics, Ch. III.1. -/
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

/-! ### Haag-Kastler theory -/

/-- A quantum field theory satisfying the Haag-Kastler axioms (AQFT).

The Haag-Kastler axioms package five requirements on a local algebra net:
- HK1 (Isotony): Encoded in `net.inclusion` -- region inclusions induce
  algebra embeddings.
- HK2 (Locality/Einstein causality): Observables in spacelike-separated
  regions commute.
- HK3 (Poincare covariance): The Poincare group acts by automorphisms on
  the net, compatible with its geometric action on spacetime.
- HK4 (Vacuum): A distinguished Poincare-invariant state omega on the
  quasilocal algebra.
- HK5 (Spectrum condition): In the GNS representation of omega, the
  energy-momentum spectrum lies in the closed forward light cone.

This framework, introduced by Haag and Kastler (1964), provides an
alternative to the Wightman axioms that emphasizes observables over fields.
It naturally handles gauge invariance (only gauge-invariant observables
appear) and superselection sectors (via inequivalent representations of
the net, studied by Doplicher-Haag-Roberts).

Reference: Haag, Local Quantum Physics, Ch. III. -/
structure HKTheory where
  /-- The local algebra net. -/
  net : LocalAlgebraNet

  -- HK1: Isotony — encoded in `net.inclusion`

  /-- HK2: Locality (Einstein causality) — Spacelike-separated algebras commute. -/
  locality :
    ∀ (O₁ O₂ : Set MinkowskiSpace),
      O₂ ⊆ causalComplement O₁ →
      ∀ (_A₁ : net.algebra O₁) (_A₂ : net.algebra O₂),
        True := fun _ _ _ _ _ => trivial  -- TODO: [ι₁(A₁), ι₂(A₂)] = 0 in global algebra (needs commutator in global algebra)

  /-- HK3: Poincare covariance -- The Poincare group acts by automorphisms. -/
  poincareAction : PoincareCover → net.globalAlgebra → net.globalAlgebra

  /-- The action is compatible with isotony. -/
  action_compatible :
    ∀ (_g : PoincareCover) (_O : Set MinkowskiSpace),
      True := fun _ _ => trivial  -- TODO: alpha_g maps A(O) to A(gO)

  /-- HK4: Vacuum state -- The vacuum state omega on the global algebra. -/
  vacuum : net.globalAlgebra → ℂ

  /-- omega is a state (linear, positive, normalised). -/
  vacuum_state : True := trivial -- TODO: ω is a state: linear, positive, normalized

  /-- omega is Poincare-invariant. -/
  vacuum_invariant :
    ∀ (g : PoincareCover) (A : net.globalAlgebra),
      vacuum (poincareAction g A) = vacuum A

  /-- HK5: Spectrum condition — In the GNS representation of ω, the
      energy-momentum generators have spectrum in the forward light cone. -/
  spectralCondition : True := trivial -- TODO: Joint spectrum in forward light cone

/-! ### GNS construction -/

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

/-! ### Mass gap in algebraic QFT -/

/-- A Haag-Kastler theory has a mass gap Delta > 0 if the Hamiltonian in the
GNS representation (obtained from the vacuum state omega) has spectrum
sigma(H) = {0} union [Delta, infinity).

Equivalently, in the AQFT framework, the mass gap can be characterized by
exponential decay of truncated vacuum correlation functions: for local
observables A, B in spacelike-separated regions at distance d,
|<omega, A B omega> - <omega, A omega><omega, B omega>| <= C exp(-Delta d).

Reference: Haag, Local Quantum Physics, Ch. V. -/
noncomputable def HKTheory.hasMassGap (_hk : HKTheory) (_Δ : ℝ) : Prop :=
  sorry
  -- SORRY STATUS: Spectral gap of the GNS Hamiltonian
  -- DIFFICULTY: unknown
  -- STRATEGY: Same as Wightman mass gap, applied to the GNS Hilbert space
  -- REFERENCE: Haag, Local Quantum Physics, Ch. V

/-! ### Equivalence of Haag-Kastler and Wightman frameworks -/

/-- Under suitable regularity conditions, every Wightman theory gives rise
to a net of local algebras satisfying the Haag-Kastler axioms.

The construction proceeds by defining A(O) as the C*-algebra generated by
bounded functions of smeared field operators {phi(f) : supp f is in O}.
The Wightman axioms (locality, covariance, spectrum condition) transfer
directly to the Haag-Kastler axioms on the resulting net.

The converse (Haag-Kastler to Wightman) requires additional regularity
conditions and is more delicate: one must extract point-like fields from
the algebraic data using the Fredenhagen-Hertel construction.

Reference: Haag, Local Quantum Physics, Ch. III.4;
Borchers, On the structure of the algebra of field operators (1962). -/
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
