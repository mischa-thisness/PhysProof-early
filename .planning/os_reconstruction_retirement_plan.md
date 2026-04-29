# `os_reconstruction_with_mass_gap_and_nontriviality_axiom` Retirement Plan

**Target.** `os_reconstruction_with_mass_gap_and_nontriviality_axiom` at
`PhysProof/Physics/QFT/Axioms/Reconstruction.lean:1658` (pre-iter-11).

**Provenance.** Session 250 introduction. Encapsulates the full
Osterwalder-Schrader 1973/1975 / Glimm-Jaffe Ch. 6-7 reconstruction
theorem with mass-gap transfer + nontriviality.

**Mathlib retirement referent.** When Mathlib or PhysProof acquires:
* reflection-positivity Hilbert-space completion;
* Hille-Yosida for Euclidean time-shift semigroups;
* GNS-style Wightman reconstruction from temperate correlation sequences;
* Perron-Frobenius mass-gap transfer for positive semigroups,

replace this axiom with a direct proof. ~5,000-15,000 lines of analytic
infrastructure currently absent from Mathlib.

## Iter 11 surgery — structural typing (Path α partial)

**Outcome tier: 3 (partial Path α — structural upgrade without axiom
retirement).** Mirrors session 346 Stream D iter 6's treatment of
`WightmanReconstructionAntiunitaryProperty` in `CPTTheorem.lean`.

### What changed

1. **New named property def.** `OSReconstructionWithMassGapProperty FI os
   Δ hΔ hos` introduced — Prop-valued conjunction `∃ H, _ : NormedAddCommGroup H,
   _ : InnerProductSpace ℂ H, _ : CompleteSpace H, qft : WightmanTheory FI H,
   qft.isNontrivial ∧ qft.hasMassGap Δ`. This is the same five-binder
   existential the axiom previously used as its conclusion, but typed
   via a named def for structural consistency with iter-6's approach.

2. **Restated axiom.** `os_reconstruction_with_mass_gap_and_nontriviality_axiom`
   now produces an `OSReconstructionWithMassGapProperty FI os Δ hΔ hos`
   witness. Logically equivalent to the pre-iter-11 statement (the named
   property unfolds to the original existential), but the conclusion is
   now structurally typed.

3. **Path β projection theorems** (8 new declarations, all sorry-free,
   pure-kernel-axiom-only):
   - `OSReconstructionWithMassGapProperty.hilbertSpace` (extract `H`)
   - `OSReconstructionWithMassGapProperty.hilbertSpace_normedAddCommGroup`
     (instance for the extracted `H`)
   - `OSReconstructionWithMassGapProperty.hilbertSpace_innerProductSpace`
     (instance)
   - `OSReconstructionWithMassGapProperty.hilbertSpace_completeSpace`
     (instance)
   - `OSReconstructionWithMassGapProperty.qft` (extract the Wightman
     theory)
   - `OSReconstructionWithMassGapProperty.qft_isNontrivial` (project the
     property's first conjunct)
   - `OSReconstructionWithMassGapProperty.qft_hasMassGap` (project the
     property's second conjunct — the canonical mass-gap-transfer
     statement)
   - `OSReconstructionWithMassGapProperty.gap_pos` (extract `0 < Δ` from
     the `hΔ` parameter, packaged uniformly)
   - `OSReconstructionWithMassGapProperty.exists_pos_gap` (combine
     `qft_hasMassGap` with `gap_pos` into the existential form consumed
     by `os_reconstruction_with_mass_gap_unconditional`)
   - `OSReconstructionWithMassGapProperty.qft_isNontrivial_and_exists_pos_gap`
     (the exact shape consumed by the
     `os_reconstruction_with_mass_gap_unconditional` capstone)

4. **5 new `assert_no_sorry` guards** (one per Path β consequence
   theorem, excluding the `Type`-valued projection `qft` and the
   instance-class projections, none of which take `assert_no_sorry`).

### Verification — `#print axioms`

* `OSReconstructionWithMassGapProperty.qft_isNontrivial` →
  `[propext, Classical.choice, Quot.sound]`
* `OSReconstructionWithMassGapProperty.qft_hasMassGap` →
  `[propext, Classical.choice, Quot.sound]`
* `OSReconstructionWithMassGapProperty.gap_pos` →
  `[propext, Classical.choice, Quot.sound]`
* `OSReconstructionWithMassGapProperty.exists_pos_gap` →
  `[propext, Classical.choice, Quot.sound]`
* `OSReconstructionWithMassGapProperty.qft_isNontrivial_and_exists_pos_gap` →
  `[propext, Classical.choice, Quot.sound]`

All five Path β theorems with non-trivial bodies depend on **pure-kernel
axioms only** — they do NOT carry the OS-reconstruction axiom
transitively. They take an `OSReconstructionWithMassGapProperty` witness
as input and apply pure projection.

* `OS_massGap_implies_Wightman_massGap_unconditional` →
  `[propext, Classical.choice, os_reconstruction_with_mass_gap_and_nontriviality_axiom, Quot.sound]`
  (unchanged from pre-iter-11)

### Build verification

* Full project build clean: 8528/8528 jobs.
* All consumers (`MassGapFromOS.lean`, `MassGapFromLattice.lean`,
  `YangMillsMassGap.lean`) typecheck unmodified — the named property
  unfolds to the original five-binder existential, so existing `obtain`
  destructuring patterns (`obtain ⟨H, hnag, hips, hcs, qft, hnt, hgap⟩`)
  continue to work without modification.

### Why retirement was not possible (this iteration)

Iter-7 retired `bargmann_hall_wightman_extension_axiom` because B's
content reduced to a sorry-free path through Mathlib's tube-domain
analyticity machinery. The OS reconstruction axiom's content is a
multi-step GNS-style operator-algebraic construction (reflection-
positivity quotient + Hille-Yosida + analytic continuation + Perron-
Frobenius gap transfer). No sorry-free witness exists in Mathlib for
*any* of the four steps — non-C*-algebraic GNS for positive functionals
on the tensor algebra of Schwartz space is the same Mathlib gap that
blocked iter-6's Ingredient D retirement (see
`jost_cpt_retirement_plan.md` § "Session 346 Stream D iter 6").

### Net change

* Axiom count: unchanged at 124. The axiom remains; its conclusion is
  now structurally typed.
* Theorem count: +8 (the eight Path β projections / consequences).
* Def count: +1 (the named `OSReconstructionWithMassGapProperty`).
* Instance count: +3 (the three Hilbert-space typeclass instances on
  the extracted `hilbertSpace`).

### Honest framing

The structural upgrade is genuine but does not reduce content. The
axiom remains a Mathlib-debt axiom. What changed: the conclusion is now
a typed property with eight derived consequences, making future code
that consumes the property surface stable — when the Mathlib referent
eventually lands and the axiom retires, the eight Path β consequences
remain valid without modification. This is the "making the eventual
retirement smaller" pattern from iter-6.

The most useful Path β consequences are the existential-packaging
lemmas `exists_pos_gap` and `qft_isNontrivial_and_exists_pos_gap`,
which shape the property's content into the exact forms consumed by
`os_reconstruction_with_mass_gap_unconditional` in
`MassGapFromOS.lean`. These are not yet wired through the consumer
(would require co-modifying `MassGapFromOS.lean`, which is out of
scope for this iteration).

### References

* Osterwalder & Schrader, Commun. Math. Phys. 31 (1973), 83-112;
  42 (1975), 281-305.
* Glimm & Jaffe, *Quantum Physics*, Springer 1981, Ch. 6-7.
* Nelson, J. Math. Phys. 14 (1973), 1373-1378.
