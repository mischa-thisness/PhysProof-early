# Session 456 — 2026-05-22: the generic Jacobi capstone

## Goal

Autonomous-loop iteration 4. Regime **PROOF** (riemann pillar). Target: the
carry-forward from session 455 — the generic capstone
`bracketSC_jacobi_of_satisfiesJacobi`, the theorem that `bracketSC f` obeys the
Lie-algebra Jacobi identity for *any* structure constants `f` satisfying the
`SatisfiesJacobi` predicate. Session 455 built the predicate and one witness
(`su(2)`); this iteration builds the implementation that makes the predicate
load-bearing.

## What we proved

Three declarations in `Curvature.lean` (`GaugeLieAlgebra` namespace), all
sorry-free, all axiom-clean (`#print axioms` shows only `propext`,
`Classical.choice`, `Quot.sound` — the three standard Lean/Mathlib axioms; no
`sorryAx`, no PhysProof axioms):

- **`sum_reindex4`** (private) — a quadruple-nested `Finset.sum` reindexing
  lemma: `∑q∑k∑i∑j A q k i j = ∑i∑j∑k∑q A q k i j`. The contraction index `q`
  moves from outermost to innermost. Proved by walking `∑ q` inward one binder
  at a time (`Finset.sum_comm`), then cycling the remaining three
  (`Finset.sum_comm_cycle`).
- **`bracketSC_double_expand`** — the double-bracket expansion:
  `[[U,V],W]ₐ = ∑ᵢⱼₖ Uᵢ Vⱼ Wₖ · (∑ₚ f a p k · f p i j)`. The algebraic core of
  the Jacobi reduction — each cyclic term of the Jacobi sum becomes such a
  triple sum.
- **`bracketSC_jacobi_of_satisfiesJacobi`** — the generic capstone:
  `SatisfiesJacobi f ⟹ [[X,Y],Z] + [[Y,Z],X] + [[Z,X],Y] = 0` for `bracketSC f`.

This **closes the `GaugeLieAlgebra` arc**: the framework now has all three
pieces — predicate (`SatisfiesJacobi`, s455), generic theorem (this iteration),
and witness (`su2_satisfiesJacobi`, s455). Any valid structure-constant table
now mints a verified Lie-algebra bracket.

## What worked / what didn't

**Worked.** A single `grep` of Mathlib found `Finset.sum_comm_cycle` — a
ready-made 3-fold cyclic reindex `∑x∑y∑z f x y z = ∑z∑x∑y f x y z`. Session
455's proof plan named the obstacle as "the nested `Finset.sum_comm`
reindexing" and assumed it would be hand-rolled. It already existed upstream.
The main theorem then needed only two `sum_comm_cycle` applications (one for the
Y-Z-X term, two for the Z-X-Y term) to bring all three cyclic terms onto the
common monomial `Xᵢ Yⱼ Zₖ`.

**Didn't.** First build attempt used `conv_lhs => ext k; rw [...]` to rewrite
under a `Finset.sum` binder. It failed: `invalid 'ext' conv tactic, function or
arrow expected` — `Finset.sum univ f` is an application, not a lambda, so
`conv`'s `ext` has nothing to enter. The fix (`rw [show LHS = RHS from
Finset.sum_congr rfl (fun _ _ => Finset.sum_comm)]`, with the `show` ascription
pinning the otherwise-metavariable `Finset.sum_comm`) worked first try.

## Proof patterns discovered

- **`Finset.sum_comm_cycle` is the 3-fold cyclic reindex.** As an equation on
  the summand it reads `∑a∑b∑c g a b c = ∑a∑b∑c g b c a`. Apply once to shift
  `(i,j,k)→(j,k,i)`, twice for `(i,j,k)→(k,i,j)`. This is the workhorse for any
  cyclically-symmetric algebraic identity over a finite basis.
- **4-fold reindex pattern** (`sum_reindex4`): to permute a quadruple sum, move
  one index to its target depth with `Finset.sum_comm` (one binder per step),
  then `Finset.sum_comm_cycle` the remaining triple. Avoids enumerating an
  adjacent-transposition sequence.
- **Rewriting under a `Finset.sum` binder without `conv`:**
  `rw [show (∑ x, F x) = (∑ x, G x) from Finset.sum_congr rfl fun x _ => h x]`.
  The `show` makes the equality type concrete so the inner lemma's metavariables
  resolve. More robust than `conv => ext` (which does not enter `Finset.sum`).
- **`linear_combination (monomial) * hjac`** closes the per-`(i,j,k)` summand
  goal: the three `∑q`-coefficient sums are treated as opaque ring atoms, and
  `linear_combination` discharges `monomial·S₁ + monomial·S₂ + monomial·S₃ = 0`
  from `S₁+S₂+S₃ = 0` by `ring`.

## Difficulty calibration

Session 455 predicted HARD, ~120 LOC; actual ~64 LOC, recalibrated to MEDIUM.
The new declarations were `sum_reindex4` 12, `bracketSC_double_expand` 16, the
main theorem 33, plus 3 guards. The estimate was honest given
what was known; it was wrong given what Mathlib held. The HARD rating assumed
the reindexing would be hand-built; `Finset.sum_comm_cycle` collapsed that cost.
The lesson is the Mathlib-eager principle applied to *small structural
primitives*, not just headline theorems — search before building, even for the
plumbing.

## Literature

The structure-constant Jacobi identity: for a Lie algebra presented by
`[Tᵦ,T_c] = f_{bc}^a Tₐ`, the Jacobi identity `[[Tᵦ,T_c],T_d] + cyclic = 0`
forces the quadratic constraint on the structure constants
`∑ₑ (f_{bc}^e f_{ed}^a + f_{cd}^e f_{eb}^a + f_{db}^e f_{ec}^a) = 0`. This is
the condition `SatisfiesJacobi` captures (in the index form the bracket-Jacobi
reduction directly produces). Reference: standard — e.g. Georgi, *Lie Algebras
in Particle Physics* §1; Kobayashi & Nomizu Vol. I Ch. II for the geometric
origin in the curvature structure equation.

## Formalization insights

A predicate plus its generic theorem is a *closed interface*. Session 455
called `SatisfiesJacobi` "the contract between structure constants and Lie
algebra." This iteration proved the contract is sufficient: `bracketSC f`
together with `bracketSC_add_left`/`_right`, `bracketSC_smul_*`,
`bracketSC_self`, `bracketSC_skew`, and now
`bracketSC_jacobi_of_satisfiesJacobi` discharges every Lie-algebra axiom from
the structure constants alone. The witness `su2_satisfiesJacobi` is no longer a
special case proved in isolation — it is one instantiation of a generic
machine. Adding `su(3)` is now reduced to supplying the Gell-Mann table and one
`SatisfiesJacobi` proof.

## In plain language
Think of a fixed exchange chart for a set of tokens: for any two tokens it tells you the net token you get by combining them, and swapping the order flips the sign (B-then-C is the opposite of C-then-B). The Lie-algebra Jacobi identity is the rule that if you pick any three tokens, combine two and then combine that result with the third, and add up all three cyclic rotations, the total cancels to exactly nothing. This session built a general machine: check one arithmetic balance condition on the chart itself, and that single check guarantees the three-way cancellation for every possible triple — the su(2) chart is then just one entry you can feed in. Most of the labor was re-stacking a four-deep pile of summation tallies so the matching terms line up to cancel.
Analogy confidence: 80/100

## How this connects to the mass gap

The gauge group of Yang-Mills is compact and simple; its Lie algebra is
presented by structure constants obeying exactly the Jacobi condition
formalized here. A verified framework that mints a Lie algebra from any valid
structure-constant table is reusable infrastructure for the gauge-group layer
(charter Layer 6) — the `su(N)` algebras that the YM connection and curvature
take values in.

## What should happen next

- **su(3)** — instantiate `bracketSC` with the Gell-Mann structure constants
  `f^{abc}` and prove `SatisfiesJacobi`. See Open questions for the case-count
  concern.
- The Layer-1 unbounded-operator spectral theorem (build-queue #1).
- The `dω` exterior derivative on 𝔤-valued forms — the brick that, with the
  genuine bracket, would let `CurvatureForm` carry real content.

### Predictions for next session

- **su(3) `SatisfiesJacobi`**: the `su2_satisfiesJacobi` route was an 81-case
  `fin_cases ×4` over `Fin 3`. For `Fin 8` that is `8⁴ = 4096` cases — likely
  too slow for `fin_cases <;> simp <;> norm_num`. Predict MEDIUM-HARD: needs
  either a `decide`-based route on a `DecidableEq` table, or a structural proof
  of the Jacobi constraint from the Gell-Mann antisymmetry, not brute force.

## Open questions

`su(3)`'s structure constants are an `8×8×8` table. `su2_satisfiesJacobi`
exhausted `3⁴` index quadruples; `8⁴ = 4096` may exceed what `fin_cases`-based
exhaustion handles in reasonable time. Is there a `Finset`-level proof of the
quadratic Jacobi constraint that avoids enumeration — e.g. deriving it from the
total antisymmetry of `f^{abc}` plus the `su(3)` completeness relation? Worth a
probe before committing to brute force.

## Sorry status changes

None. All three new declarations sorry-free. Open sorrys remain **3** (the
`HonestGaps` paper-§8 permanent admissions). Headline genuine-proof count rises
by 3 (`sum_reindex4`, `bracketSC_double_expand`,
`bracketSC_jacobi_of_satisfiesJacobi`).

## Session audit (23 dimensions)

- **Build:** clean — full `lake build`, 8534 jobs, 0 errors in 5660
  declarations, all 6 linters pass.
- **Contagion:** clean — 0 sorry'd definitions, 0 downstream poisoned.
- **Honest-count:** the main theorem is **genuine** — not conditional-form (it
  takes `SatisfiesJacobi f` as a genuine premise, distinct from the conclusion),
  not axiom-discharged, not vacuous. Conditional-form detector count unchanged
  at 21.
- **Axioms:** `#print axioms` clean — only `propext`, `Classical.choice`,
  `Quot.sound`.
- **Guards:** `sum_reindex4`, `bracketSC_double_expand`,
  `bracketSC_jacobi_of_satisfiesJacobi` added to the manual `assert_no_sorry`
  block.

## Files modified

- `PhysProof/Geometry/FiberBundle/Curvature.lean` (+~67) — `sum_reindex4`,
  `bracketSC_double_expand`, `bracketSC_jacobi_of_satisfiesJacobi`, 3 guards.
- `JOURNAL/session-456.md`, `JOURNAL/session-456.svg` (new).
- `Claude.Nature.md` — Heartbeat 194.

## Activity log highlights

`strategy` (iteration-4 plan: helper + reindex), `proved`
(`bracketSC_jacobi_of_satisfiesJacobi`), `insight` (Heartbeat 194). The reusable
lesson: search Mathlib for the *small* structural primitive before hand-rolling
it — `Finset.sum_comm_cycle` was the difference between a HARD estimate and a
MEDIUM result.
