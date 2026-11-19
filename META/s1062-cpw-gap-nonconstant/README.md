# s1062: the in-tree spectral-gap predicate takes both values, and the CPW orientation flip keeps undecidability

**Task:** `claude-cpw-spectral-gap-nonconstant-2026-11-16` (session 1062, Claude Code worker (Opus 5.5)).
**Informs:**
- the orientation question on the axiom `PhysProof.cubitt_perez_wolf_encoding_halting`. It
  was raised as proposal `prop-2026-08-09-001` ("Flip the CPW halting axiom to match
  Theorem 1"), which auto-expired unanswered on 2026-09-09.
- the UNDETERMINED verdict on that axiom in `META/s919-scope/axiom-sweep/DIGEST.md`, whose
  non-constancy check was "checked by hand, not by the kernel".
- the wave-2 queue decision `s1061-loop-wave2` (open), under which this item ran.

No open continuity decision names this axiom directly. A re-raised flip proposal would be
the decision this evidence serves.

**Kind:** META evidence. No in-tree statement, axiom, sorry or count changes. Root import: none.

## The question

The in-tree axiom says

    (eval c 0).Dom ↔ ¬ (cubitt_perez_wolf_encoding c).hasSpectralGap      -- halting ↔ gapless

CPW's Theorem 1, quoted verbatim in the file's own s803 note, says halting ⇒ gapped. Two
things had been argued only in prose:

1. A halting correspondence can only hold if `hasSpectralGap` is non-constant. If the
   predicate were always true or always false, no encoding could track halting. s919 checked
   by hand that it is non-constant. That check had no kernel proof.
2. Flipping the axiom to CPW's orientation "costs nothing downstream": the s803 note says
   `spectral_gap_undecidable` "runs on either orientation".

This directory makes both kernel-checked, through the in-tree definitions themselves
(`embedBondInteraction`, `latticeBonds`, `finiteVolumeHamiltonian`, `finiteVolumeGap`,
`hasSpectralGap`). It never uses the CPW axioms.

## What is proved

File `CPWGapNonconstant.lean` (namespace `PhysProof.S1062CPWGap`). All 62 declarations
carry an `assert_pure_kernel` guard and a `#print axioms` line. Every closure is within
{propext, Classical.choice, Quot.sound}, and `exists_halting_code` uses no axioms at all.
The file imports `PhysProof.Util.AssertPureKernel`, not `AxiomCarriers` or
`AssertNativeCount`.

| Declaration | Statement |
|---|---|
| `zeroDesc_finiteVolumeGap` | For every local dimension `d ≥ 2` and every `L`, the all-zero interaction has `finiteVolumeGap L = 0`. |
| `zeroDesc_not_hasSpectralGap` | **Target 1.** The all-zero interaction is not gapped, at every `d ≥ 2`. Its interaction is Hermitian (`zeroDesc_interaction_isHermitian`). So for `L ≥ 1` the verdict comes from ground-space degeneracy, not from `finiteVolumeGap`'s non-Hermitian fallback. |
| `penaltyDesc_interaction` | The `d = 2` data with 1s at row-major indices 10 and 15 decode to `diag(0,0,1,1)` on the two-site index `v₁·2 + v₂`, i.e. `\|1⟩⟨1\| ⊗ I`. It is Hermitian (`penaltyDesc_interaction_isHermitian`). |
| `penalty_embed` | The in-tree `embedBondInteraction` of one bond `(a, b)` is the diagonal matrix `[digit a of s = 1]`. This is where the `d^(L²)` index arithmetic is done (`eq_of_digits_eq`: base-`d` digits determine a number below `d^n`). |
| `penaltyDesc_finiteVolumeHamiltonian` | `H_L = diagonal (penaltyCount L)`, where `penaltyCount L s` is the number of torus bonds whose first site carries digit 1 in `s`. |
| `one_le_penaltyCount`, `penaltyCount_zero` | Only the all-0 configuration costs 0. Every other configuration costs `≥ 1`, because each site starts its own horizontal bond (`exists_bond_fst`). |
| `diagonal_unique_zero_gap` | Counting lemma. Let a Hermitian `A` equal `diagonal g` with `g : Fin N → ℕ`, a unique zero, and all other entries `≥ m ≥ 1`. Then `eigenvalues₀ (N-1) = 0` and `eigenvalues₀ (N-2) ≥ m`. Proof: `eigenvalues₀` and `g` are the same multiset of charpoly roots, and 0 occurs once. |
| `penaltyDesc_finiteVolumeGap_ge_one` | **Target 2.** `1 ≤ finiteVolumeGap L` for **every** `L ≥ 1`. This is the general case, not the fallback `L = 1, 2`. |
| `penaltyDesc_hasSpectralGap` | **Target 2.** `hasSpectralGap` with `Δ = 1`, `L₀ = 1`. |
| `penaltyDesc_finiteVolumeGap_one`, `penaltyDesc_finiteVolumeGap_eq_two` | Exact values: the gap is 1 at `L = 1` and exactly 2 for every `L ≥ 2`. Every site starts two distinct bonds (`two_bonds_fst`), and the single excitation at site 0 starts at most two (`penaltyCount_one_le_two`, with the upper-bound lemma `diagonal_second_le`). This kernel-checks the s919 digest's hand value "gap = 2 for all L ≥ 2". |
| `hasSpectralGap_takes_both_values` | **Targets 1+2.** `(∃ D, D.hasSpectralGap) ∧ (∃ D, ¬ D.hasSpectralGap)`. |
| `both_values_of_halting_correspondence` | For ANY predicate `P` and ANY `encode`, `(∀ c, Dom ↔ P (encode c))` forces `P` to take both values. It uses `Code.zero` (halts) and a non-halting code, which exists by `ComputablePred.halting_problem`. |
| `tree_orientation_forces_both_values`, `published_orientation_forces_both_values` | Specialisations to the in-tree and the CPW orientation. Hypotheses only, no axiom. |
| `constant_encoding_not_halting_correspondence` | A constant encoding, which is s919's model of the (data, computability) axiom pair, satisfies NEITHER orientation. |
| `not_computablePred_of_halting_reduction` | For any `P` on a `Primcodable` type: a computable `encode` with `Dom ↔ P (encode c)` gives `¬ ComputablePred P`. |
| `spectral_gap_undecidable_published_orientation` | **Target 3.** CPW's orientation `Dom ↔ hasSpectralGap` gives `¬ ComputablePred hasSpectralGap`. |
| `spectral_gap_undecidable_tree_orientation` | The in-tree orientation from the same generic lemma via `ComputablePred.not`. Its type is `rfl`-equal to the in-tree `spectral_gap_undecidable`. |
| `CPWPublishedOrientationProperty` (+ `.spectral_gap_undecidable`, `.gap_detector_correct_but_not_universal`) | The flipped form of `CubittPerezWolfEncodingProperty` (a definition; nothing asserts it). It yields the in-tree consumers' conclusions. The types are checked against `CubittPerezWolfEncodingProperty.spectral_gap_undecidable`, `.gap_detector_correct_but_not_universal`, and the second conjunct of `hierarchy_meets_undecidability` (`SpectralGapHierarchy.lean`) by `type_of%` examples. |
| `undecidable_of_either_orientation` | `CubittPerezWolfEncodingProperty ∨ CPWPublishedOrientationProperty → ¬ ComputablePred hasSpectralGap`. |
| `CPWPublishedOrientationProperty.halts_implies_gapped`, `.gapped_implies_halts`, `.gapless_implies_loops` | Flipped counterparts of the orientation-specific path-β projections. |
| `not_all_hermitian_gapped`, `not_all_hermitian_gapless`, `penaltyDesc_gap_one_not_ge_two`, `zeroDesc_gap_not_ge_one`, `penaltyDesc_finiteVolumeGap_zero`, `counting_without_uniqueness_false` | Refuted naive variants and hypotheses that do work. Not every Hermitian interaction is gapped, and not every one is gapless. The `≥ 1` bound cannot be raised to 2 at `L = 1`. `L ≥ 1` is needed (the gap is 0 at `L = 0`). Ground-state uniqueness is needed: with `N = 2`, `g ≡ 0`, `A = 0` the second eigenvalue is 0. |

## Controls (`controls/`)

Each mutant must fail on a false claim. Each twin runs the same script on a true claim and
must pass. Outputs are in `receipt.json`.

| Mutant | Change | Observed |
|---|---|---|
| `M1ZeroClaimedGapped` | zero interaction claimed gapped with `Δ = 1` | exit 1, residual goal `False` (from `0 ≥ 1`). The twin (`gap ≥ -1`) exits 0. |
| `M2KeepNegation` | the in-tree `spectral_gap_undecidable` script, `!` included, on CPW's orientation | exit 1, both Bool cases leave `False`. The twin (in-tree orientation) exits 0. So the orientations differ by exactly that one negation. |
| `M3DataLayout` | first 1 moved from row-major index 10 to 9 (entry `(2,1)`) | exit 1 at entries `(2,1)` and `(2,2)`. The twin (index 10) exits 0. So the index decoding is checked, not assumed. |

## How to check

    /home/mischa/projects/PhysProof-scratch/loop-2026-11-15/lean-check.sh <worktree> META/s1062-cpw-gap-nonconstant/CPWGapNonconstant.lean --olean
    /home/mischa/projects/PhysProof-scratch/loop-2026-11-15/lean-check.sh <worktree> META/s1062-cpw-gap-nonconstant/controls/<file>.lean

The module compiles in about 4 s against main's build at base `d1e7780fc`.

## What is NOT proved

- **Nothing about the truth or consistency of `cubitt_perez_wolf_encoding_halting`, in
  either orientation.** It stays UNDETERMINED. Taking both values is a necessary condition
  for the axiom's statement, and it now holds by a kernel proof. It is not sufficient.
  Whether a computable encoding with this correspondence exists for `LatticeHamiltonianDesc`
  (ℚ(i) entries, periodic torus) is untouched.
- **The flip is neutral only for the undecidability conclusions.** The in-tree path-β
  projections `halts_implies_gapless`, `gapless_implies_halts` and `gapped_implies_loops`,
  and the first conjunct of `hierarchy_meets_undecidability`, change direction under a flip.
  Their flipped counterparts are proved here; they do not carry over verbatim. The consumer
  list (in-file, plus `SpectralGapHierarchy.lean`; the other hits under `PhysProof/` are
  docstrings and the `MathLibDebt.lean` name list) comes from a grep of `PhysProof/`, not
  from a kernel census.
- **Toy models.** Both are classical. The Hamiltonians are diagonal and commuting, the
  penalty model is frustration-free, and its ground state is a product state.
  `¬ hasSpectralGap` here is the negation of CPW Definition 1. It is not CPW Definition 2
  ("gapless" with low spectrum becoming dense): the zero model's spectrum is one degenerate
  point. Nothing here touches the CPW construction (Wang tilings, phase estimation).
- The s919 digest's formula `H_L = 2 · (number of excited sites)` is not proved. Only the
  exact gap values (1 at `L = 1`, 2 for `L ≥ 2`) and the formula `H_L = diagonal (penaltyCount L)`
  are.

## What it means

The in-tree gap predicate is a real switch. A harmless interaction (`|1⟩⟨1|` on each bond's
first site) leaves a unique ground state and an energy step of exactly 2 on every torus
`L ≥ 2`. The silent interaction (`0`) has every state as a ground state and no step. A
halting correspondence, in either orientation, needs exactly this two-valuedness, and now has
it by a kernel proof. CPW's published orientation gives the same "no algorithm decides the
gap" conclusion that every in-tree consumer uses, by a proof one Boolean negation shorter. What
the flip changes is the direction of the arrows in the path-β projection theorems, nothing else
the tree consumes. Whether any computable encoding achieves the correspondence for these ℚ(i)
torus Hamiltonians, in either orientation, is still CPW's 146-page question and stays open.
