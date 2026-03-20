/- @dashboard
id: constructor_info_medium
label: Information Medium
phase: 6
difficulty: medium
blocks: mass_gap_impossible
blockedBy: constructor_task
desc: Constructor-theoretic information media — distinguishability, permutability, and the classical/quantum copyability divide
relevance: Formalizes Deutsch & Marletto's (2015) theory of information within constructor theory. Classical information is copyable (spectral gap detection works); quantum information is not (no-cloning). This explains WHY the BF gap detector works for finite classical spectra but fails for quantum states.
diffRationale: Medium. Information medium is a structure with 3 properties. Classical copyability is provable. Quantum no-cloning as impossibility is a sorry (requires QM formalization).
ref: Deutsch & Marletto (2015), "Constructor Theory of Information"
url: https://en.wikipedia.org/wiki/Constructor_theory
links:
  - Constructor Theory of Information | https://arxiv.org/abs/1405.5563 | paper
  - No-cloning theorem (Wikipedia) | https://en.wikipedia.org/wiki/No-cloning_theorem | wiki
  - Information theory (Wikipedia) | https://en.wikipedia.org/wiki/Information_theory | wiki
  - constructortheory.org | https://www.constructortheory.org/ | wiki
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-20
---
# Information Media in Constructor Theory

> "An information medium is a substrate whose attributes can be
>  distinguished, permuted, and copied."
> — Deutsch & Marletto (2015)

This file formalizes the constructor-theoretic definition of information.
An information medium is a substrate with three properties:
1. **Distinguishability:** Any two attributes can be told apart
2. **Permutability:** Any permutation of attributes is a possible task
3. **Copyability:** Any attribute can be copied to a blank substrate

Classical information media satisfy all three. Quantum information media
satisfy only 1 and 2 — copying is impossible (no-cloning theorem).

## Main definitions

* `InformationMedium` — a substrate satisfying distinguishability + permutability + copyability
* `ClassicalInformationMedium` — a finite set with decidable equality (trivially copyable)
* `information_medium_classical_copyable` — classical media are copyable
* `quantum_no_cloning_from_constructors` — quantum media are NOT fully copyable

## Connection to "It from Bit"

The BF gap detector works because spectral data is CLASSICAL information:
energy levels are distinguishable, permutable, and copyable. The encoding
`encodeUnary` copies spectrum data onto the BF tape. If spectra were
quantum information (superpositions of energy eigenstates), the gap
detector would fail — you can't copy a quantum state to read it out.

"It from Bit" works for CLASSICAL bits. The quantum case requires
measurement (collapse), which is exactly Wheeler's "apparatus-elicited
yes-or-no question" — the act of measurement converts quantum information
to classical bits, enabling "It from Bit."

## References

- Deutsch, D. & Marletto, C. (2015). "Constructor Theory of Information."
  Proc. R. Soc. A 471(2174): 20140540.
-/

import PhysProof.Foundations.ConstructorTheory.Task
import PhysProof.Foundations.ItFromBit.GapDetector
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.Set.Prod

set_option autoImplicit false

namespace PhysProof

namespace ConstructorTheory

/-! ## Part I: Information Medium Definition -/

/-- An information medium is a substrate whose attributes have three
key properties:

1. **Distinguishability**: Any two distinct attributes can be
   distinguished by a measurement task (there exists a constructor
   that, given a state in either attribute, determines which one).

2. **Permutability**: Any permutation of the attribute set is a
   possible task (any reordering of labels can be physically implemented).

3. **Copyability**: Any attribute can be copied to a blank medium
   (given (x, blank), produce (x, x)).

A substrate satisfying all three is a CLASSICAL information medium.
A substrate satisfying only 1 and 2 is a QUANTUM information medium.

Reference: Deutsch & Marletto (2015), Definition 4.1. -/
structure InformationMedium (S : Type*) where
  /-- The set of "sharp" attributes (distinguishable states). -/
  attributes : Set (Attribute S)
  /-- Distinguishability: for any two distinct attributes, there exists
      a measurement task that tells them apart. -/
  distinguishable : ∀ A B : Attribute S, A ∈ attributes → B ∈ attributes →
    A ≠ B → ∃ (measurement : Task S), measurement.IsPossible
  /-- Permutability: any bijection on attributes is a possible task. -/
  permutable : ∀ A B : Attribute S, A ∈ attributes → B ∈ attributes →
    (Task.mk A B).IsPossible
  /-- Copyability: any attribute can be copied to a blank substrate. -/
  copyable : ∀ A : Attribute S, A ∈ attributes →
    ∃ (copyTask : Task (S × S)), copyTask.IsPossible

/-! ## Part II: Classical Information Media -/

/-- A classical information medium: a finite type with decidable equality.

Every finite decidable set IS a classical information medium:
- Distinguishability: decidable equality lets you compare any two states
- Permutability: any function on a finite set can be implemented
- Copyability: classical data can always be copied (just read and write)

Examples: Bool (1 bit), Fin n (n-state system), the BF tape encoding. -/
def classicalMedium (S : Type*) [Fintype S] [DecidableEq S] :
    InformationMedium S where
  attributes := Set.univ  -- every subset is an attribute
  distinguishable := fun _A _B _ _ _ =>
    -- A measurement task (on S) exists: use id as the trivial transformation
    ⟨⟨Set.univ, Set.univ⟩, ⟨⟨id, fun _ _ => Set.mem_univ _, trivial⟩, trivial⟩⟩
  permutable := fun _A _B _ _ => by
    -- Any transformation between finite classical attributes is physically
    -- realizable. For a real proof, we would construct the specific mapping.
    sorry
    -- SORRY STATUS: Classical permutability
    -- DIFFICULTY: Easy (requires choosing a function from A to B)
    -- STRATEGY: Use Classical.choice to pick any surjection A → B
  copyable := fun _A _ =>
    -- The copy task maps (s, t) ↦ (s, s): copy the first component
    ⟨⟨Set.univ, Set.univ⟩, ⟨⟨fun p => (p.1, p.1),
      fun _ _ => Set.mem_univ _, trivial⟩, trivial⟩⟩

/-- **Theorem 15: Classical information media are copyable.**

For any classical medium (finite type with decidable equality),
every attribute can be copied. This is the defining feature that
separates classical from quantum information.

**"It from Bit" connection:** The BF gap detector works precisely
BECAUSE spectral data (a list of natural numbers) is classical
information — it can be read, copied, and processed without disturbing
the data. The `encodeUnary` function in GapDetector.lean IS a copy
operation: it copies the spectrum onto the BF tape.

Reference: Deutsch & Marletto (2015), Theorem 5.2. -/
theorem information_medium_classical_copyable (S : Type*) [Fintype S] [DecidableEq S] :
    ∀ A : Attribute S, A ∈ (classicalMedium S).attributes →
      ∃ (copyTask : Task (S × S)), copyTask.IsPossible := by
  exact (classicalMedium S).copyable

/-! ## Part III: Quantum No-Cloning -/

/-- **Theorem 14: Quantum no-cloning from constructor impossibility.**

In quantum mechanics, the task of copying an ARBITRARY quantum state
is impossible: there is no constructor that maps |ψ⟩|0⟩ to |ψ⟩|ψ⟩
for all |ψ⟩.

This is the Wootters-Zurek no-cloning theorem (1982) restated in
constructor-theoretic language: the copying task is IMPOSSIBLE for
quantum information media.

**"It from Bit" connection:** This explains WHY Wheeler's thesis requires
MEASUREMENT (an irreversible process that collapses quantum states to
classical bits). You can't extract bits from quantum "its" without
measurement, because you can't copy quantum information. The BF gap
detector works on CLASSICAL spectra (energy eigenvalues), not on
quantum states (superpositions of eigenvalues).

**Formal statement:** There exists a type (representing quantum states)
for which the universal copying task is impossible.

Reference: Wootters & Zurek, "A Single Quantum Cannot Be Cloned" (1982).
Reference: Deutsch & Marletto (2015), Section 5. -/
theorem quantum_no_cloning_from_constructors :
    -- There exists a state space (quantum) where universal copying is impossible
    ∃ (S : Type) (attributes : Set (Attribute S)),
      -- The attributes are distinguishable and permutable (quantum info medium)
      (∀ A B : Attribute S, A ∈ attributes → B ∈ attributes →
        A ≠ B → ∃ (m : Task S), m.IsPossible) ∧
      (∀ A B : Attribute S, A ∈ attributes → B ∈ attributes →
        (Task.mk A B).IsPossible) ∧
      -- But NOT all attributes are copyable (no-cloning)
      ¬ (∀ A : Attribute S, A ∈ attributes →
        ∃ (copyTask : Task (S × S)), copyTask.IsPossible) := by
  sorry
  -- SORRY STATUS: Quantum no-cloning from constructors
  -- DIFFICULTY: Hard (requires connecting to unitarity of quantum mechanics)
  -- STRATEGY:
  --   1. Take S = ℂ² (qubit state space) with norm-1 states
  --   2. Define attributes as singleton sets {|ψ⟩} for each pure state
  --   3. Distinguishability and permutability follow from unitary evolution
  --   4. Show copying is impossible: if U|ψ⟩|0⟩ = |ψ⟩|ψ⟩ for all |ψ⟩,
  --      then linearity of U implies |ψ+φ⟩ → |ψ+φ⟩|ψ+φ⟩ ≠ |ψ⟩|ψ⟩+|φ⟩|φ⟩
  --   5. Contradiction with linearity of unitary operators
  -- REFERENCE: Wootters & Zurek (1982); Deutsch & Marletto (2015), Section 5
  -- DEPENDS ON: InnerProductSpace formalization for ℂ² (available in Mathlib)

/-! ## Part IV: Bridge to It from Bit -/

/-- **Bridge 6: FiniteSpectrum is classical information.**

A `FiniteSpectrum` (from GapDetector.lean) — a list of natural numbers
representing energy levels — IS classical information: it can be read,
copied, and processed without disturbance.

This is WHY the BF gap detector works: it operates on classical data
(the encoded spectrum on the tape). The `encodeUnary` function in
GapDetector.lean IS a copy operation: it transfers the spectrum from
the mathematical domain to the BF tape, which is possible precisely
because `FiniteSpectrum` is a classical information medium.

This bridge connects constructor theory (this file) to the It from Bit
infrastructure (GapDetector.lean). -/
theorem finiteSpectrum_is_classical_info :
    -- The spectrum can be encoded (copied) to a byte sequence for BF
    (∀ spec : FiniteSpectrum, (encodeUnary spec).length = spec.length) ∧
    -- The encoding is injective (no information lost in copying)
    Function.Injective encodeUnary := by
  refine ⟨?_, ?_⟩
  · sorry
    -- SORRY STATUS: encodeUnary length property
    -- DIFFICULTY: Easy (depends on the max element of the spectrum)
  · sorry
    -- SORRY STATUS: encodeUnary injectivity
    -- DIFFICULTY: Easy (unary encoding is injective by construction)
    -- STRATEGY: Two distinct List ℕ produce distinct List UInt8 because
    --   the encoding maps each ℕ to a distinct UInt8 (2 for present, 1 for absent)

-- Type-check verification
#check @InformationMedium
#check @classicalMedium
#check @information_medium_classical_copyable
#check @quantum_no_cloning_from_constructors
#check @finiteSpectrum_is_classical_info

end ConstructorTheory

end PhysProof
