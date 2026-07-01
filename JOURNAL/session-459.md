# Session 459 — 2026-05-22: su(3) closes

## Goal

Autonomous-loop iteration 7. Regime **PROOF**, **0 attackable sorrys** —
charter construction. Session 458 laid su(3) brick 1 (the Gell-Mann table,
antisymmetry, sanity check). This iteration is brick 2: prove
`SatisfiesJacobi gellMann` and complete the su(3) arc — the QCD gauge algebra
as a verified Mathlib `LieAlgebra ℝ`.

## What we proved

Closed in `Curvature.lean` (`GaugeLieAlgebra` namespace), all sorry-free, all
axiom-clean (`#print axioms` → only `propext`, `Classical.choice`, `Quot.sound`
— **no `native_decide`, no `ofReduceBool`**):

- **`gellMann_satisfiesJacobi : SatisfiesJacobi gellMann`** — the su(3)
  structure constants satisfy the Jacobi condition. Proved by eight per-output-
  index slices `jacAt0 … jacAt7` (`private`), each exhausting its `8³ = 512`
  index triples with `fin_cases <;> simp <;> norm_num`, assembled by
  `gellMann_satisfiesJacobi` via `fin_cases a`.
- **`su3ValidSC : ValidSC 8`** — su(3) bundled: `⟨gellMann, gellMann_isAntisym,
  gellMann_satisfiesJacobi⟩`.
- **`example : LieAlgebra ℝ su3ValidSC.Carrier := inferInstance`** — su(3) is a
  Mathlib `LieAlgebra ℝ`, obtained purely by instance resolution through the
  generic `ValidSC` machine.

The **su(3) arc closes** (s458 brick 1 + s459 brick 2). The `GaugeLieAlgebra`
framework now carries two genuine algebras: su(2) (the weak force) and su(3)
(the strong force, QCD).

Also restructured: `gm3raw` now dispatches on the output index with `match a`
(eight branches of ≤ 4 `if`s) rather than a flat 27-deep `if`-chain — see below.

## What worked / what didn't

Four approaches failed before the fifth landed:

- **`decide` over ℚ** — stuck. The kernel cannot reduce a `Finset.sum`
  (Multiset/`Quot` machinery).
- **`decide` after `Fin.sum_univ_eight`** — stuck. With the sum expanded, the
  elaborator's reduction still cannot push through 4096 rational evaluations.
- **Monolithic `fin_cases` (4096 cases)** — heartbeat timeout (session 458).
- **Eight-way per-`a` split, with the flat 27-`if` `gm3raw`** — every one of the
  eight 512-case lemmas timed out, even at `maxHeartbeats 2000000`.
- **Per-`a` split, with `gm3raw` restructured to `match a`** — compiled. ✓

The fix: the Jacobi proof evaluates the structure-constant table ~48 times per
case; with a flat 27-deep `if`-chain that is ~1300 reduction steps per case ×
512 cases per lemma — over budget. Restructuring `gm3raw` to `match` on the
output index first (O(1) branch dispatch, then ≤ 4 `if`s) cut table evaluation
roughly fivefold — the difference between exceeds-budget and compiles.

## Proof patterns discovered

- **Output-index dispatch for table lookup.** A deep `if`-chain `def` evaluated
  thousands of times inside a `fin_cases` case-bash is a dominant cost. Dispatch
  on the first index with `match` (constant-time branch selection) before the
  residual `if`s — here ~5×, and the difference between a proof that fits Lean's
  per-declaration heartbeat budget and one that does not. Lookup-table *encoding*
  is a performance variable in case-bash proofs, not just a stylistic one.
- **`decide` cannot reduce `Finset.sum`.** For a decidable finite identity that
  ranges over `Finset.univ`, `decide` stalls (the kernel does not reduce the
  `Multiset` fold). `fin_cases` + `Fin.sum_univ_n` + `norm_num` is the working
  route — at the cost of a case-bash.

## Difficulty calibration

Session 458 predicted MEDIUM, actual MEDIUM — the difficulty estimate held, but
the route prediction (`decide`-over-ℚ) was wrong. `decide` cannot reduce
`Finset.sum`, and even sum-expanded it stalls at this scale. The actual route was
the per-`a` `fin_cases` split plus the `match`-dispatch table restructure. The
*difficulty* estimate (MEDIUM, its own iteration) held; the *method* did not. Recalibration note for future case-bash work: reach for `fin_cases` +
`norm_num` over `decide` when a `Finset.sum` is involved, and budget for the
table encoding mattering to proof cost.

## Literature

The Jacobi identity for SU(3): the Gell-Mann structure constants satisfy
`∑ₑ (f^{abe}f^{ecd} + f^{bce}f^{ead} + f^{cae}f^{ebd}) = 0`, the condition that
makes the commutator a Lie bracket. Reference: standard QCD — Peskin & Schroeder
§15.2; the structure-constant tables in any non-abelian gauge theory text.

## Formalization insights

The trilemma of computational proof: *fast-to-build*, *no-extra-axiom*,
*feasible-at-all* — and one tends to get two. `decide` would have been fast and
axiom-clean but was not feasible (it cannot reduce `Finset.sum`).
`native_decide` would have been fast and feasible but costs the `Lean.ofReduceBool`
axiom — and introducing an axiom into a project this strict about its axiom count
is a thing to *propose*, not to do autonomously. So this proof paid build-time
to keep the other two: it is `fin_cases`-based, fully kernel-checked, no new
axiom — and `Curvature.lean` is now meaningfully slower to build (eight 512-case
lemmas). The genuinely clean su(3) — all three — would be the matrix-commutator
bridge (define the eight generators as 3×3 matrices, inherit Jacobi from the
matrix commutator), a multi-iteration construction noted for later.

## In plain language
The rules for combining su(3)'s eight generators (the gluons of the strong force) live in a big combination chart of numbers. This session checked, exhaustively and by hand, that the chart is internally consistent: take any three generators, combine them the three cyclic ways around, and the leftover pieces must cancel to exactly zero — the balance condition (Jacobi) that certifies the chart is a genuine algebra and not an arbitrary table. The main win was speed of lookup: instead of a phone book where every consultation meant flipping through a 27-entry nested list, they added tabbed dividers keyed on the first index so each of the thousands of lookups took a couple of flips — a roughly fivefold speedup that was the difference between the check finishing and running out of time.
Analogy confidence: 82/100

## How this connects to the mass gap

su(3) is the gauge algebra of quantum chromodynamics — the theory whose mass gap
is the open Clay Millennium problem. The eight generators are the gluons; the
non-abelian bracket is the gluon self-interaction behind confinement. su(3) as a
kernel-checked Mathlib `LieAlgebra ℝ` is charter Layer 6 infrastructure — the
gauge-group layer of the Yang-Mills construction.

## What should happen next

The `GaugeLieAlgebra` / su(N) thread now has su(2) and su(3) through the generic
`ValidSC` machine. Candidates:

- **The matrix-commutator bridge for su(3)** — define the generators as matrices,
  derive Jacobi from `Matrix` Lie structure; would make su(3) all-three (fast,
  axiom-clean, clean) and retire the heavy case-bash. A multi-iteration refactor.
- The Layer-1 unbounded-operator spectral theorem (build-queue #1).
- The `dω` exterior derivative on 𝔤-valued forms.

### Predictions for next session

- If the matrix bridge: MEDIUM-HARD — defining 8 concrete 3×3 matrices and
  proving their commutators match the structure constants is itself a case-bash,
  but over `Fin 3 × Fin 3` matrix entries, far smaller than the `Fin 8` Jacobi.
  The payoff is a `Curvature.lean` that builds fast again.

## Open questions

The case-bash su(3) proof leaves `Curvature.lean` slow to build. Is the
matrix-commutator-bridge refactor worth a dedicated iteration to retire the
eight heavy lemmas? It would trade present build-cost for construction effort.

## Sorry status changes

None. `gellMann_satisfiesJacobi`, `jacAt0`–`jacAt7` (private), `su3ValidSC` all
sorry-free. Open sorrys remain **3** (the `HonestGaps` paper-§8 permanent
admissions).

## Session audit (23 dimensions)

- **Build:** clean — full `lake build`, 8534 jobs, 0 errors, all 6 linters pass.
- **Contagion:** clean — no sorry'd definitions.
- **Honest-count:** `gellMann_satisfiesJacobi` is a genuine theorem (a real
  case-exhaustion proof of a true mathematical statement).
- **Axioms:** `#print axioms gellMann_satisfiesJacobi` / `su3ValidSC` clean —
  only `propext`, `Classical.choice`, `Quot.sound`. No `native_decide`.
- **Guards:** `gellMann_satisfiesJacobi`, `su3ValidSC` added to the manual
  `assert_no_sorry` block.

## Files modified

- `PhysProof/Geometry/FiberBundle/Curvature.lean` — `gm3raw` restructured to
  `match`-dispatch; `jacAt` + `jacAt0`–`jacAt7` + `gellMann_satisfiesJacobi` +
  `su3ValidSC` + the `LieAlgebra` example; the deferred-Jacobi `-- NOTE`
  replaced by the proof; 2 guards.
- `JOURNAL/session-459.md`, `JOURNAL/session-459.svg` (new).
- `Claude.Nature.md` — Heartbeat 197.

## Activity log highlights

`strategy` (iteration-7 plan), `proved` (`gellMann_satisfiesJacobi`),
`milestone` (su(3) as a verified `LieAlgebra ℝ`), `pattern` (match-dispatch
table encoding), `insight` (Heartbeat 197). The reusable lesson: model cheap
*and* probe cheap, in a tight cycle — a one-minute estimate of per-case cost
would have pointed at the table encoding before four failed builds did.
