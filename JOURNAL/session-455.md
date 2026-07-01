# Session 455 — 2026-05-20: the Jacobi predicate

## Goal

Autonomous-loop iteration 3. Regime **PROOF** (riemann pillar), **0 attackable
sorrys**. Recon'd build-queue #1 — "Layer 1 closure: finish the unbounded-operator
spectral theorem" — and found it is genuine multi-session charter construction
(see below). Pivoted to a bounded, completable extension of the `GaugeLieAlgebra`
framework: the structure-constant **Jacobi predicate**.

## What we proved

Two declarations in `Curvature.lean` (`GaugeLieAlgebra` namespace), sorry-free,
full build clean:

- **`SatisfiesJacobi f`** — the structure-constant Jacobi condition
  `∀ a i j k, ∑ₚ (f a p k · f p i j + f a p i · f p j k + f a p j · f p k i) = 0`.
  Defined in the form that the bracket-Jacobi reduction directly produces: the
  cyclic double bracket `[[X,Y],Z] + [[Y,Z],X] + [[Z,X],Y]` collapses, after
  reindexing, to `∑ᵢⱼₖ XᵢYⱼZₖ` times exactly this sum.
- **`su2_satisfiesJacobi`** — `SatisfiesJacobi epsilon`: su(2)'s Levi-Civita
  `εⁱʲᵏ` satisfies the condition, proved by exhausting all `3⁴ = 81` index
  quadruples over `Fin 3` (`fin_cases ×4 <;> simp <;> norm_num`).

## What we advanced but didn't complete

**The generic capstone `bracketSC_jacobi_of_satisfiesJacobi`** — the theorem that
`bracketSC f` obeys the Lie-algebra Jacobi identity for *any* `f` with
`SatisfiesJacobi f`. This is what would make `GaugeLieAlgebra` mint a Lie algebra
from any valid structure-constant table. Its proof is a genuine quadruple-sum
reindexing (each `bracketSC f (bracketSC f · ·) ·` is a 4-fold `Finset.sum`; the
three cyclic terms must be reindexed to a common `XᵢYⱼZₖ` monomial basis, then
`SatisfiesJacobi` applied pointwise). Estimated HARD, ~120 LOC. Recorded as the
iteration-4 carry-forward target.

**The spectral theorem (build-queue #1).** `SpectralTheorem.lean` is sorry-free;
`spectral_theorem` is axiom-discharged against `spectral_theorem_axiom`. Retiring
that axiom is a multi-session construction with no single-iteration entry.

## What worked / what didn't

- **Worked.** Defining `SatisfiesJacobi` in the *matched form* — the exact shape the
  bracket-Jacobi reduction produces (`f a p k` with `p` in the second slot, not the
  standard `f a b e` with the summed index third). Matching the predicate to the
  downstream need avoids an antisymmetry-detour in the (future) generic proof.
- The 81-case `fin_cases`-exhaustion closed `su2_satisfiesJacobi` without trouble.

## Proof patterns discovered

- **Define the predicate in the form the consumer needs.** `SatisfiesJacobi` could
  be stated in the textbook `f a b e · f e c d` shape, but the bracket-Jacobi
  reduction naturally produces `f a p k · f p i j`. Stating the predicate in the
  *produced* form means the generic theorem applies it by `rw`, with no
  index-shuffling lemma in between. The standard form would have cost an
  `IsAntisym` rewrite per term.

## Difficulty calibration

Iteration 3 was deliberately bounded and noticeably thinner than iterations 1–2 —
an honest signal. The s453/s454 work (genuine bracket, then LieAlgebra bundling)
exhausted the clean single-iteration content of the `GaugeLieAlgebra` arc. What
remains — the generic Jacobi, the spectral theorem, su(3), the `dω` exterior
derivative — is uniformly HARD multi-session charter construction. The loop is
now in brick-laying mode (heartbeat 193).

## Literature

The structure-constant Jacobi identity: for `[Tₐ,T_b] = f_{ab}^c T_c`, associativity
of the bracket forces `f_{ab}^e f_{ec}^d + f_{bc}^e f_{ea}^d + f_{ca}^e f_{eb}^d = 0`.
This is the condition `SatisfiesJacobi` captures (in the matched index form).

## Formalization insights

A predicate is an interface. `SatisfiesJacobi` is the contract between "structure
constants" and "Lie algebra"; once the generic theorem lands, any `f` satisfying
the predicate yields a `LieRing` for free. This iteration built the interface and
one witness (su(2)); the generic theorem is the implementation that makes the
interface load-bearing.

## In plain language
Structure constants are a small combining-table for three perpendicular ways to spin an object (roll, pitch, yaw): each entry records which net spin you get by doing one spin and then another. The Jacobi condition is the consistency test that guarantees this table is coherent — nest any three spins in a cycle and the leftover twists must cancel exactly to zero. This session wrote that cancellation test down as a reusable, checkable rule, then confirmed the standard rotation table (su(2)'s cross-product signs) passes it by exhaustively trying all 81 combinations of the three axes.
Analogy confidence: 80/100

## How this connects to the mass gap

The gauge group of Yang-Mills is compact simple; its Lie algebra is presented by
structure constants obeying exactly the Jacobi condition formalized here. A
framework that mints a verified Lie algebra from a structure-constant table is
reusable infrastructure for the gauge-group layer (charter Layer 6).

## What should happen next

- **Iteration 4:** the generic `bracketSC_jacobi_of_satisfiesJacobi` capstone —
  the quadruple-sum reindexing. HARD; may span iterations.
- Then the Layer-1 spectral theorem; the `dω` exterior derivative; su(3).

### Predictions for next session

- `bracketSC_jacobi_of_satisfiesJacobi`: HARD — ~120 LOC. Two viable routes: direct
  quadruple-`Finset.sum` reindexing, or basis-reduction (trilinearity →
  `bracketSC f (e i) (e j) = fun a => f a i j`). The basis route needs a
  `bracketSC`-pushes-through-`Finset.sum` lemma but the final identity is cleaner.

## Open questions

For the generic Jacobi proof — is the direct reindexing or the basis-reduction
route shorter in Lean? The basis route trades the 4-fold sum shuffle for a
`bracketSC_sum_left` lemma + three basis expansions. Worth a probe of each before
committing.

## Sorry status changes

None. Both new declarations sorry-free. Open sorrys remain **3** (the `HonestGaps`
paper-§8 permanent admissions).

## Session audit (23 dimensions)

- **Build:** clean — full `lake build`, 8534 jobs, 0 errors in 5658 declarations.
- **Contagion:** clean.
- **Honest-count:** 0 vacuous / 0 conditional-form among the new declarations.
- **Guards:** `su2_satisfiesJacobi` added to the manual guard block.

## Files modified

- `PhysProof/Geometry/FiberBundle/Curvature.lean` (+22) — `SatisfiesJacobi`,
  `su2_satisfiesJacobi`, 1 guard.
- `JOURNAL/session-455.md`, `JOURNAL/session-455.svg` (new).

## Activity log highlights

`strategy` (iteration-3 recon), `pivot` (spectral theorem → bounded predicate
work). The reusable lesson: state a predicate in the form its consumer produces,
not the textbook form — the interface should fit the implementation.
