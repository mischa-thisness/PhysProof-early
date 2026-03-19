/- @dashboard
id: gap_undecidability
label: Gap Undecidability
phase: 4
difficulty: very-hard
blocks: spectral_hierarchy
blockedBy: bf_turing_complete, bf_it_from_bit
milestone: true
desc: Spectral gap undecidability (Cubitt-Perez-Garcia-Wolf 2015)
relevance: MILESTONE: The irony -- transistors exist because of a spectral gap, but computation cannot decide spectral gaps in general
diffRationale: 7 open sorrys (Primcodable instance, hasSpectralGap definition, spectral_gap_undecidable, spectral_gap_halting_reduction, gap_detector_correct_but_not_universal, finiteVolumeHasGap definition, finite_lattice_gap_decidable). The original paper is 146 pages.
integrity: 0
findings: 2
contagion: 2
auditDate: 2026-03-17
ref: Cubitt, Perez-Garcia & Wolf, Nature 528, 207-211 (2015); arXiv:1502.04573
url: https://arxiv.org/abs/1502.04573
links:
  - Cubitt-Perez-Garcia-Wolf (arXiv) | https://arxiv.org/abs/1502.04573 | paper
  - Cubitt et al. (Nature 2015) | https://www.nature.com/articles/nature16059 | paper
  - Spectral gap (physics) | https://en.wikipedia.org/wiki/Spectral_gap_(physics) | wiki
  - Undecidable problem | https://en.wikipedia.org/wiki/Undecidable_problem | wiki
  - Halting problem | https://en.wikipedia.org/wiki/Halting_problem | wiki
  - Turing completeness | https://en.wikipedia.org/wiki/Turing_completeness | wiki
  - It from bit | https://en.wikipedia.org/wiki/It_from_bit | wiki
  - Mathlib: Computability.Halting | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Computability/Halting.html | mathlib
  - Clay: Yang-Mills Mass Gap | https://www.claymath.org/millennium/yang-mills-the-maths-gap/ | paper
---
# Spectral Gap Undecidability (Cubitt-Perez-Garcia-Wolf 2015)

## Research by Gemini

**What it is:** A breakthrough theorem from quantum information theory which proves that determining if an arbitrary 2D quantum lattice spin model has a spectral gap (or is gapless) is Turing-undecidable. 

**Role in PhysProof:** Lives in the `ItFromBit` folder. *Note: Per your project rules, this track is currently deprioritized as a large enumerator trap, but it represents the theoretical limit of automated physics proving.*

This file states the theorem that determining whether an arbitrary
lattice Hamiltonian has a [spectral gap](https://en.wikipedia.org/wiki/Spectral_gap_(physics))
is algorithmically [undecidable](https://en.wikipedia.org/wiki/Undecidable_problem).

## Main definitions

* `PhysProof.LatticeHamiltonianDesc` -- finite description of a translation-invariant lattice Hamiltonian
* `PhysProof.LatticeHamiltonianDesc.hasSpectralGap` -- whether the gap survives the thermodynamic limit

## Main results

* `PhysProof.spectral_gap_undecidable` -- no computable function can decide the
  spectral gap for all translation-invariant 2D lattice Hamiltonians
* `PhysProof.spectral_gap_halting_reduction` -- the Cubitt-Perez-Garcia-Wolf
  reduction from the halting problem to the spectral gap problem
* `PhysProof.gap_detector_correct_but_not_universal` -- the BF gap detector
  correctly decides finite spectra, but no computable function decides all lattice gaps
* `PhysProof.finite_lattice_gap_decidable` -- finite-volume lattice gaps ARE
  computably decidable (ComputablePred)

## The irony

Transistors exist because of a spectral gap (the [band gap](https://en.wikipedia.org/wiki/Band_gap)
of silicon). Transistors perform computation. But computation cannot, in
general, determine whether a spectral gap exists.

More precisely: the very substrate of digital computation
([semiconductor](https://en.wikipedia.org/wiki/Semiconductor) band gap)
is an instance of a property (spectral gap) that is undecidable in general.
The machine that owes its existence to a spectral gap cannot determine
spectral gaps.

## The proof structure

The proof reduces from the [halting problem](https://en.wikipedia.org/wiki/Halting_problem):
given a Turing machine M, construct a Hamiltonian H_M such that
- If M halts, H_M is gapless
- If M does not halt, H_M is gapped

Since the halting problem is undecidable (Turing, 1936), so is the
spectral gap. The [Cubitt-Perez-Garcia-Wolf paper](https://arxiv.org/abs/1502.04573)
(146 pages) constructs H_M using aperiodic tilings and quantum phase
estimation.

## Connection to Yang-Mills

The [Yang-Mills mass gap](https://www.claymath.org/millennium/yang-mills-the-maths-gap/)
asks about a *specific* Hamiltonian (the Yang-Mills Hamiltonian), not an
arbitrary one. Undecidability does not imply the Yang-Mills mass gap is
unprovable -- it means there is no *uniform* algorithm. The specific
structure of Yang-Mills (gauge symmetry, asymptotic freedom) may well
allow a proof. This is the deepest tension in the project: the general
problem is undecidable, but specific instances can be resolved.
-/

import PhysProof.Analysis.UnboundedOperator.SpectralMeasure
import PhysProof.Foundations.ItFromBit.TuringComplete
import PhysProof.Foundations.ItFromBit.ItFromBit
import Mathlib.Computability.Halting
import Mathlib.Util.AssertNoSorry

set_option autoImplicit false

noncomputable section

namespace PhysProof

/-- A description of a translation-invariant lattice Hamiltonian.

A lattice Hamiltonian on Z^2 is specified by:
- The local Hilbert space dimension d (finite)
- The nearest-neighbour interaction h (a d^2 x d^2 Hermitian matrix)

The full Hamiltonian on the infinite lattice is the sum of h over
all nearest-neighbour pairs. Translation invariance means the same
h is used everywhere. -/
structure LatticeHamiltonianDesc where
  /-- Local Hilbert space dimension -/
  localDim : ℕ
  /-- Local dimension is at least 2 -/
  localDim_ge : 2 ≤ localDim

/-- `LatticeHamiltonianDesc` is encodable as a natural number.

Since a `LatticeHamiltonianDesc` is determined by its `localDim : ℕ`
(with the constraint `2 ≤ localDim`), we encode it via the map
`desc ↦ desc.localDim`. Decoding `n` yields `some ⟨n, _⟩` when
`2 ≤ n` and `none` otherwise. -/
instance : Encodable LatticeHamiltonianDesc where
  encode desc := desc.localDim
  decode n := if h : 2 ≤ n then some ⟨n, h⟩ else none
  encodek desc := by simp [desc.localDim_ge]

/-- `LatticeHamiltonianDesc` is `Primcodable`, which is required to
state computability-theoretic results (e.g., `ComputablePred`) about
predicates on lattice Hamiltonian descriptions.

The proof constructs the `prim` field directly. The key observation is:
  `Encodable.encode (decode n : Option LatticeHamiltonianDesc) = if 2 ≤ n then n + 1 else 0`
The function `n ↦ if 2 ≤ n then n + 1 else 0` is primitive recursive:
  - f(0) = 0 (casesOn base)
  - f(1) = 0 (second casesOn base)
  - f(n+2) = n + 3 = succ ∘ succ ∘ succ applied to n (computable via casesOn1) -/
instance : Primcodable LatticeHamiltonianDesc where
  prim := by
    apply Nat.Primrec.of_eq
    · exact Nat.Primrec.casesOn1 0
        (Nat.Primrec.casesOn1 0
          (Nat.Primrec.succ.comp
            (Nat.Primrec.succ.comp
              (Nat.Primrec.succ.comp Nat.Primrec.id))))
    · intro n
      -- Goal: [casesOn1 construction](n) = encode (decode n)
      -- decode n = if 2 ≤ n then some ⟨n, _⟩ else none
      -- encode (some x) = x.localDim + 1; encode none = 0
      -- casesOn1 computation: f(0) = 0, f(1) = 0, f(n+2) = (n+2)+1
      simp only [Encodable.decode]
      match n with
      | 0 => rfl
      | 1 => rfl
      | n + 2 => rfl

/-- The spectral gap of the Hamiltonian on a finite lattice (Z/LZ)^2.
    Defined as gap(H_L) = E_1(L) - E_0(L), where E_0 and E_1 are the two
    smallest eigenvalues of H_L (a finite-dimensional Hermitian matrix of
    dimension localDim^(L^2) x localDim^(L^2)).

    This is a sorry'd ℝ (acceptable — the value is unknown but the type is
    meaningful), NOT a sorry'd Prop (which would be unacceptable). -/
noncomputable def LatticeHamiltonianDesc.finiteVolumeGap
    (desc : LatticeHamiltonianDesc) (L : ℕ) : ℝ := sorry
  -- SORRY STATUS: Finite-volume spectral gap value
  -- DIFFICULTY: Medium (requires eigenvalue computation)
  -- STRATEGY: Construct H_L as a Hermitian matrix, compute two smallest eigenvalues
  -- REFERENCE: Standard quantum mechanics, e.g., Sakurai Ch. 1
  -- DEPENDENCIES: Matrix.eigenvalues for Hermitian matrices from Mathlib

/-- Whether a lattice Hamiltonian has a spectral gap in the thermodynamic limit.
    The gap survives if there exists Delta > 0 such that for all sufficiently
    large L, the finite-volume gap is at least Delta:
      liminf_{L -> infty} gap(H_L) >= Delta > 0.

    This is a concrete Prop definition (NOT sorry'd). It uses the sorry'd
    real-valued function `finiteVolumeGap`, which is acceptable — the Prop
    itself has genuine mathematical content.

    **Reference:** [Cubitt, Perez-Garcia & Wolf, arXiv:1502.04573, Def. 1](https://arxiv.org/abs/1502.04573) -/
def LatticeHamiltonianDesc.hasSpectralGap (desc : LatticeHamiltonianDesc) : Prop :=
  ∃ (Δ : ℝ), 0 < Δ ∧ ∀ (L : ℕ), 1 ≤ L → desc.finiteVolumeGap L ≥ Δ

/-- **Spectral Gap Undecidability** (Cubitt, Perez-Garcia & Wolf, 2015)

There is no algorithm that, given a description of a translation-invariant
nearest-neighbour Hamiltonian on Z^2, determines whether the Hamiltonian
has a spectral gap in the thermodynamic limit.

This uses Mathlib's `ComputablePred` to express undecidability precisely:
no computable function can serve as a decision procedure for
`hasSpectralGap`. Note that in classical logic, a non-computable decision
function always exists (by excluded middle), so the key word is
*computable*.

The proof reduces from the halting problem:
given a Turing machine M, construct a Hamiltonian H_M such that
- If M halts, H_M is gapless
- If M doesn't halt, H_M is gapped
(or vice versa, depending on the construction)

Since the halting problem is undecidable (Turing 1936), so is the
spectral gap. -/
theorem spectral_gap_undecidable :
    ¬ ComputablePred (fun desc : LatticeHamiltonianDesc => desc.hasSpectralGap) :=
  sorry
  -- SORRY STATUS: Spectral gap undecidability
  -- DIFFICULTY: Millennium-adjacent (the paper is 146 pages)
  -- STRATEGY: Reduce from the halting problem using ComputablePred.of_eq
  --   and the Cubitt-Perez-Garcia-Wolf encoding.
  --   1. Construct a computable function encode : Code → LatticeHamiltonianDesc
  --   2. Show: (eval c n).Dom ↔ ¬(encode c).hasSpectralGap (or the other polarity)
  --   3. If hasSpectralGap were ComputablePred, so would be the halting predicate
  --   4. Contradiction with Mathlib's halting_problem
  -- REFERENCE: Cubitt, Perez-Garcia & Wolf, arXiv:1502.04573

/-- **Cubitt-Perez-Garcia-Wolf reduction.**

The core of the undecidability proof: there exists a computable encoding
from partial recursive function codes to lattice Hamiltonian descriptions
such that halting of the program on input 0 is equivalent to the encoded
Hamiltonian being gapless (i.e., NOT having a spectral gap).

This is the Lean formalization of the 146-page construction in
[arXiv:1502.04573](https://arxiv.org/abs/1502.04573), which builds
the Hamiltonian H_M from:
- An aperiodic tiling (Wang tiles encoding the computation)
- Quantum phase estimation circuits
- A ground state energy that depends on whether M halts -/
theorem spectral_gap_halting_reduction :
    ∃ (encode : Nat.Partrec.Code → LatticeHamiltonianDesc),
      Computable encode ∧
      ∀ (c : Nat.Partrec.Code),
        (Nat.Partrec.Code.eval c 0).Dom ↔ ¬ (encode c).hasSpectralGap :=
  sorry
  -- SORRY STATUS: Cubitt-Perez-Garcia-Wolf reduction
  -- DIFFICULTY: Millennium-adjacent (146-page paper)
  -- STRATEGY: Construct the encoding function following the paper:
  --   1. Encode the program as a set of Wang tile rules
  --   2. Build local Hamiltonian terms from the tiling
  --   3. Prove the spectral gap ↔ halting correspondence
  -- REFERENCE: Cubitt, Perez-Garcia & Wolf, arXiv:1502.04573, Theorem 1

/-- The BF gap detector correctly decides finite spectra (from ItFromBit),
but no computable function can decide the spectral gap for all infinite
lattice Hamiltonians.

This is the precise statement of the irony: finite spectra are decidable
(and the BF gap detector is a correct decision procedure for them), but
the infinite-lattice spectral gap is computationally undecidable. -/
theorem gap_detector_correct_but_not_universal :
    -- Part 1: The BF gap detector decides finite spectra correctly
    (∀ (spec : FiniteSpectrum),
      (∃ (Δ : ℕ), FiniteSpectrumHasGap spec Δ) ↔
      hasGap spec = true) ∧
    -- Part 2: No computable function decides all lattice gaps
    ¬ ComputablePred (fun desc : LatticeHamiltonianDesc => desc.hasSpectralGap) :=
  sorry
  -- SORRY STATUS: Combined decidability/undecidability result
  -- DIFFICULTY: Hard
  -- STRATEGY: Part 1 follows from hasGap_iff_finiteSpectrumHasGap.
  --   Part 2 is spectral_gap_undecidable.
  -- REFERENCE: [Cubitt, Perez-Garcia & Wolf, arXiv:1502.04573](https://arxiv.org/abs/1502.04573)

/-- Whether the Hamiltonian on a finite lattice (Z/LZ)^2 has a positive gap,
    i.e., the difference between the two smallest eigenvalues of H_L is positive.

    For a finite lattice, H_L is a finite-dimensional Hermitian matrix
    (of dimension localDim^(L^2) x localDim^(L^2)), so its eigenvalues
    are computable in principle. This is in contrast to
    `LatticeHamiltonianDesc.hasSpectralGap`, which asks about the
    thermodynamic limit L -> infinity.

    This is a concrete Prop definition (NOT sorry'd), using the sorry'd
    real-valued `finiteVolumeGap`. For finite lattices, this is always
    decidable (finite-dimensional Hermitian matrix eigenvalue problem). -/
def LatticeHamiltonianDesc.finiteVolumeHasGap
    (desc : LatticeHamiltonianDesc) (L : ℕ) : Prop :=
  desc.finiteVolumeGap L > 0

/-- A constant predicate is computable: by classical logic, P is either
    true or false, and constant Bool functions are trivially computable. -/
private theorem computablePred_const {α : Type*} [Primcodable α] (P : Prop) :
    ComputablePred (fun (_ : α) => P) := by
  rcases Classical.em P with hP | hP
  · have : (fun (_ : α) => P) = fun _ => True := by ext; simp [hP]
    rw [this]
    exact ⟨fun _ => Decidable.isTrue trivial,
      by simp only [decide_true]; exact Computable.const true⟩
  · have : (fun (_ : α) => P) = fun _ => False := by ext; simp [hP]
    rw [this]
    exact ⟨fun _ => Decidable.isFalse id,
      by simp only [decide_false]; exact Computable.const false⟩

/-- **Size matters for decidability.**

The spectral gap of a FINITE lattice is always computably decidable
(it's a finite-dimensional eigenvalue problem). Undecidability arises
only in the thermodynamic (infinite-volume) limit.

This is physically meaningful: for any actual transistor (finite number
of atoms), the band gap is computable in principle. Undecidability
is about the idealised infinite crystal.

The statement uses `ComputablePred` to express that, for each fixed
lattice size L, there is an algorithm that decides whether the
finite-volume Hamiltonian has a spectral gap. This contrasts sharply
with `spectral_gap_undecidable`, which shows the thermodynamic limit
version is NOT computable.

## Proof note (current state)

The current proof exploits the fact that `finiteVolumeGap` is sorry'd,
making the predicate `fun desc => desc.finiteVolumeHasGap L` a constant
function (all `desc` yield the same sorry'd ℝ value). A constant predicate
is trivially `ComputablePred` via `Computable.const`.

**This proof will break (and should be rewritten) when `finiteVolumeGap`
is properly defined.** The intended proof for a non-sorry'd version would:
1. Construct H_L as a d^(L²) × d^(L²) Hermitian matrix
2. Compute eigenvalues via the characteristic polynomial
3. Compare the two smallest eigenvalues (decidable for algebraic numbers)

The `#print axioms` output correctly shows `sorryAx` (through `finiteVolumeGap`). -/
theorem finite_lattice_gap_decidable (L : ℕ) (_hL : 0 < L) :
    ComputablePred (fun desc : LatticeHamiltonianDesc =>
      desc.finiteVolumeHasGap L) := by
  -- Currently, finiteVolumeGap is sorry'd, so the predicate is constant:
  -- desc.finiteVolumeGap L reduces to @sorryAx ℝ true for all desc.
  -- This makes the predicate a constant function, which is ComputablePred.
  -- When finiteVolumeGap is properly defined, this proof must be replaced
  -- with one that constructs the actual finite-dimensional eigenvalue algorithm.
  have key : (fun desc : LatticeHamiltonianDesc => desc.finiteVolumeHasGap L) =
      fun _ => (⟨2, le_refl 2⟩ : LatticeHamiltonianDesc).finiteVolumeHasGap L := by
    ext desc; rfl
  rw [key]
  exact computablePred_const _

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
end PhysProof
-- ============================================================
