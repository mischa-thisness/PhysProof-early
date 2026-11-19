# s1063 RQ-1 controls: tying `HasDynkinType` to the Lie algebra's dimension stops the s919 A₁ witness at SU(3) and E₈ and picks A₁, A₂, E₈ at SU(2), SU(3), E₈

**Task:** `claude-rq1-dimension-tie-controls-2026-11-19` (session 1062 loop, wave 3; Claude Code
worker (Opus 5.5)). Base `1b787c6a04d9279f7cc454d5af729be79507563d`.
**Informs decision:** `s919-degenerate-restatement-queue` (open;
`JOURNAL/continuity/97d8d920-3dd5-4d50-acb9-94a030043a1a.json`), item **RQ-1**
`s919-restate-compact-simple-classification` in
`META/s919-scope/repair/degenerate-relabel/FOLLOWUPS.md` §5.
**Kind:** META evidence. No in-tree statement, axiom, sorry or count changes. Root import: none.

## The question

`HasDynkinType G τ` (`PhysProof/Algebra/LieGroup/CompactSimple.lean`) asks only for an
irreducible root system in `EuclideanSpace ℝ (Fin τ.rank)` with `τ.dim − τ.rank` roots. `G`
never occurs in the body. So the A₁ root system in `ℝ¹` proves `HasDynkinType G (A 1)` for
every `G`, and `compact_simple_classification` is provable as typed (s918/s919;
`META/s1062-degenerate-witness-reverify/` re-checked this on Lean 4.36). RQ-1 proposes tying
the root system to `G`'s Lie algebra and comparing Cartan matrices.

`CompactSimpleLieGroup` has no Lie-algebra field, so a tie cannot be stated for a general `G`
today. This package asks a narrower question at the in-tree instances where an actual Lie
algebra exists: **if `HasDynkinType` is tied to just one number of that Lie algebra, its real
dimension, does the s919 witness stop fitting, and does the tie pick the right type?**

## The tie (a worker's probe, not the owner's RQ-1 text)

| Predicate | Definition | Lie algebra and its link to the group |
|---|---|---|
| `TiedSU n hn τ` | `HasDynkinType (SpecialUnitaryGroup n) τ ∧ finrank ℝ (suLie n) = τ.dim`, under the in-tree instance `instCompactSimpleLieGroupSU n hn` | `suLie n` (`SpecialUnitaryRealKilling.lean`): skew-Hermitian, trace-zero complex matrices as a real Lie subalgebra. It is SU(n)'s Lie algebra through `toLieAlg` (identity carrier into `SpecialUnitaryGroup.LieAlg n`), the adjoint action of `SpecialUnitaryAdjoint.lean`, and the matrix exponential, which maps it onto the group (`su_exp_surjective`, from `SpecialUnitaryGroup.expMap_surjective`). **It does not come from `CompactSimpleLieGroup`.** No charted-space or Lie-group structure on `SpecialUnitaryGroup n` was found in tree, so it is not a Mathlib `GroupLieAlgebra`. |
| `TiedE8 τ` | `HasDynkinType E8GeckCompactSimple.Carrier τ ∧ finrank ℝ Compact = τ.dim` | `Compact = E8GeckCompactDual.Compact`, the constructed compact real E₈ algebra. |
| `TiedE8Tangent τ` | the same with `E8GeckCompactTangent.Tangent` | `Tangent` is Mathlib's `GroupLieAlgebra 𝓘(ℝ, Model) Carrier` for the Lie-group structure of `E8GeckCompactManifold`; `compactEquiv : Tangent ≃ₗ⁅ℝ⁆ Compact` is a Lie isomorphism. `tiedE8_iff_tangent`: the two E₈ ties are equivalent. |

At `n = 2, 3` the instance is, by proof irrelevance, the named `SU2_is_compact_simple` /
`SU3_is_compact_simple` (`tiedSU_two_instance`, `tiedSU_three_instance`, both `Iff.rfl`).
`HasDynkinType E₈ τ` under the `SOConnectivity` name `E₈` is the same proposition.

## What is proved (sorry-free; `#print axioms` = propext, Classical.choice, Quot.sound or fewer)

88 declarations, each with an `assert_pure_kernel` guard and each printed in the receipt's
`axioms` map. Files import `PhysProof.Util.AssertPureKernel`, never `AxiomCarriers` or
`AssertNativeCount`.

**`A2RootSystem.lean`** (namespace `PhysProof.S1063RQ1.A2Roots`): the A₂ root system as a
*project* `RootSystem` on `EuclideanSpace ℝ (Fin 2)`: roots `±a, ±b, ±(a+b)`, `a = (2,0)`,
`b = (−1,√3)`. `A2_irreducible` holds because no two roots are orthogonal (all 36 ordered
pairs, `root_inner_ne_zero`); `rootSet_card = 6 = 8 − 2`; `hasDynkinType_A2 G` for every `G`.

**`E8ProjectRootSystem.lean`** (namespace `PhysProof.S1063RQ1.E8Roots`): the in-tree 240-root
Finset `E8FiniteRoots.realRoots` moved by `toLp` into `EuclideanSpace ℝ (Fin 8)`, where the
inner product is the dot product. The reflection and Cartan-integer fields come from the in-tree
`all_reflections_closed` and `all_pairings_integral`. `E8_irreducible` proves the project's
irreducibility predicate directly: the span of one part of an orthogonal split is stable under
the eight simple reflections, so the in-tree `invariant_root_membership` puts every root in it,
including a root of the other part, whose squared length would then be `0`, not `2`.
`hasDynkinType_E8 G` for every `G`.

**`DynkinDimensionTie.lean`** (namespace `PhysProof.S1063RQ1`):

| Declaration | Statement (informal) |
|---|---|
| `s919_A1_hasDynkinType` | The s919 witness: `HasDynkinType G (A 1)` for every `G` (copy of the s919 A₁ proof). |
| `s919_A1_untied_SU3`, `s919_A1_untied_E8` | The untied conjunct alone still accepts A₁ at SU(3) and at E₈. |
| **`s919_A1_fails_tie_SU3`** | `¬ TiedSU 3 _ (A 1)`: `dim su(3) = 8 ≠ 3`. |
| **`s919_A1_fails_tie_E8`** | `¬ TiedE8 (A 1)`: `dim Compact = 248 ≠ 3`. |
| `s919_A1_fails_tie_SU` | `¬ TiedSU n _ (A 1)` for **every** `n ≥ 3`. |
| `s919_A1_tied_SU2` | At SU(2) the witness is right: `TiedSU 2 _ (A 1)`. |
| **`eq_A1_of_dim_three`, `eq_A2_of_dim_eight`, `eq_E8_of_dim_248`** | For every `τ : DynkinType`: `τ.dim = 3 → τ = A₁`, `τ.dim = 8 → τ = A₂`, `τ.dim = 248 → τ = E₈`. One script, cases on `DynkinType` with bounds on `n`. |
| **`tiedSU_two_iff`, `tiedSU_three_iff`, `tiedE8_iff`** | `TiedSU 2 _ τ ↔ τ = A₁`, `TiedSU 3 _ τ ↔ τ = A₂`, `TiedE8 τ ↔ τ = E₈`. |
| `existsUnique_tiedSU_two`, `existsUnique_tiedSU_three`, `existsUnique_tiedE8`, `existsUnique_tiedE8Tangent` | The tied classification statement has exactly one solution at each of the three instances. |
| `tiedSU_dim` | `TiedSU n hn τ → τ.dim = n² − 1`. |
| `su_exp_surjective` | `X ↦ exp X` maps `suLie n` onto `SpecialUnitaryGroup n`. |
| `killing_neg_su` | `κ(X,X) < 0` for nonzero `X ∈ su(n)`, every `n` (vacuous for `n ≤ 1`). |
| `killing_neg_compactE8` | `κ(x,x) < 0` for nonzero `x` in the compact E₈ algebra. |
| `killing_neg_tangentE8` | `κ(v,v) < 0` for nonzero `v` in Mathlib's `GroupLieAlgebra` of the E₈ carrier (transported along `compactEquiv` by `LieAlgebra.killingForm_of_equiv_apply`). |
| `rank_tie_not_separate_BC` | For every `n ≥ 3`: `B n`, `C n` have equal rank **and** equal dimension, and differ. |
| `rank_two_not_unique`, `rank_two_B2` | Rank 2 also carries `G₂` and `B₂`: a rank-only tie cannot pick A₂ at SU(3). |
| `dim_120_not_unique`, `finrank_suLie_eleven`, `tiedSU_eleven_dim_accepts_A10_D8`, `tiedSU_eleven_D8_iff` | `dim su(11) = dim A₁₀ = dim D₈ = 120`; the tied form at `D 8` is exactly the untied conjunct at `D 8`. |
| `dim_528_not_unique`, `finrank_suLie_twentythree` | `dim su(23) = dim A₂₂ = dim B₁₆ = dim C₁₆ = 528`. |

The **Killing sub-control** does not touch the opaque `KillingFormNegativeDefinite` or its
axiom `KillingFormNegativeDefinite.placeholder`. It checks only that the placeholder's intended
reading (negative definite Killing form on the group's Lie algebra) is true at these instances.
If the opaque Prop is later unfolded to the Killing form of these Lie algebras, that content is
already proved (here and in the cited in-tree theorems).

## Controls (mutants must fail, twins run the same script at a true value and compile)

All in `controls/`, each importing `DynkinDimensionTie`. Observed outputs are in `receipt.json`.

| Mutant (exit 1) | False claim | Observed failure | Twin (exit 0) |
|---|---|---|---|
| `M1A1TiedSU3` | A₁ is tied at SU(3) | `unsolved goals ⊢ False` in the dimension conjunct (`3² − 1 = (A 1).dim`) | `M1A1TiedSU2Twin`: same script at `n = 2` |
| `M2A1TiedE8` | A₁ is tied at E₈ | `unsolved goals ⊢ False` in the dimension conjunct (`248 = 3`) | `M2E8TiedE8Twin`: same dimension script, E₈ witness |
| `M3RankOnlyBC` | equal rank forces `B n = C n` | `unsolved goals n h₁ h₂ ⊢ False` (constructor mismatch) | `M3RankOnlyBBTwin`: same script, `B n` vs `B m` |
| `M4RankDimBC` | equal rank and dimension force `B n = C n` | `unsolved goals n h₁ h₂ ⊢ False` | `M4RankDimBBTwin`: same script, `B` vs `B` |
| `M5RankOnlySU3` | `τ.rank = 2 → τ = A₂` | two open cases: `B 2 hn = A 2 ⋯` and `G₂ = A 2 ⋯` | `M5RankOneTwin`: same script at rank 1 |
| `M6DimOnly120` | `τ.dim = 120 → τ = A₁₀` | exactly one open case: `D 8 hn = A 10 ⋯` with `h : 8 * (2 * 8 − 1) = 120` | `M6DimEightTwin`: same script at dimension 8 |

M6 runs the very script that proves the three uniqueness lemmas, so the failure is the false
claim at 120, not the script. Every mutant fails on a goal that states the false claim (or its
reduction to `False`), not on a type error.

## What it means for RQ-1

1. **One number of the actual Lie algebra already stops one fixed answer from fitting every
   group.** With the dimension tie, the s919 A₁ witness fails at SU(n) for every `n ≥ 3` and at
   E₈, while the untied conjunct alone still accepts it there. The degeneracy s919 found is
   the absence of any `G`-dependent conjunct; one such conjunct removes it at these instances.
2. **At SU(2), SU(3) and E₈ the tied form has exactly one solution, the type `DynkinType`'s
   docstring assigns** (A₁ = SU(2), A₂ = SU(3), E₈). No other Dynkin type has dimension 3, 8
   or 248 (the three uniqueness lemmas), so these instances avoid the collisions that exist
   elsewhere: the `B_n/C_n` pairs, the rank-6 triple `{B₆, C₆, E₆}` (in-tree
   `dynkinType_rank6_dim78_triple`), and cross-family coincidences such as `A₁₀/D₈`.
3. **Dimension is not a substitute for the Cartan-matrix comparison RQ-1 asks for.** It fails
   to separate `B_n` from `C_n` for every `n ≥ 3` (rank does not either, M3/M4), and at SU(11)
   and SU(23) it admits a second type. A Python enumeration (not kernel-checked) of
   `n = 2 … 59` found `n² − 1` shared with another type only at `n = 11` (D₈) and `n = 23`
   (B₁₆, C₁₆); those two are kernel-checked here.
4. **The tie is only available where the tree has a Lie algebra.** `CompactSimpleLieGroup`
   carries none, which is FOLLOWUPS RQ-1's stated prerequisite. At SU(n) the Lie algebra is
   attached by name (`suLie n`, linked to the group by `toLieAlg` and the surjective matrix
   exponential); at E₈ it is Mathlib's `GroupLieAlgebra` of the carrier. A restatement for a
   general `G` needs the Lie-algebra datum first.

## What is NOT proved

* No restatement of `HasDynkinType` or `compact_simple_classification`, and nothing for a
  general `CompactSimpleLieGroup`. This is evidence for RQ-1, not RQ-1.
* The root systems used for existence (A₁, A₂, E₈) are still G-independent. Nothing here
  extracts a root system from `suLie n` or `Compact` via a maximal torus; the tie checks one
  number, not the root decomposition.
* No other in-tree compact simple instance is covered (SO(n), `G₂ = Octonion.Aut`, Spin(10),
  SU(n) for `n ≥ 4` beyond `tiedSU_dim`). For SU(n), `n ≥ 4`, only `τ.dim = n² − 1` is proved;
  existence of an Aₙ₋₁ root system in the project format is not constructed for general `n`.
* `TiedSU 11 _ (D 8)` is not proved; only its reduction to the untied conjunct is
  (`tiedSU_eleven_D8_iff`). A D₈ root system in the project format is not constructed.
* That A₁, A₂, E₈ are the classical Dynkin types of SU(2), SU(3), E₈ is cited (the
  `DynkinType` docstring, Knapp Ch. VI), not derived here.
* The opaque `KillingFormNegativeDefinite` and its axiom are unchanged.

## Reproduce

From the worktree root, in order (the second and third files import the first two; the
controls import the third):

```
LC=/home/mischa/projects/PhysProof-scratch/loop-2026-11-15/lean-check.sh
W=/home/mischa/projects/PhysProof-worktrees/claude-rq1-dimension-tie-controls-2026-11-19
D=META/s1063-rq1-dimension-tie-controls
$LC $W $D/A2RootSystem.lean --olean
$LC $W $D/E8ProjectRootSystem.lean --olean
$LC $W $D/DynkinDimensionTie.lean --olean
for f in $D/controls/*.lean; do $LC $W $f; echo "$f rc=$?"; done
```

Checked against main's build at `32349eeb4` (= base `1b787c6a0` plus one glossary-records commit
that touches no `PhysProof/` file).
