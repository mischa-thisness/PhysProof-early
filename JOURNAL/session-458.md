# Session 458 — 2026-05-22: su(3), brick one

## Goal

Autonomous-loop iteration 6. Regime **PROOF** but **0 attackable sorrys** —
charter construction. Sessions 455–457 closed the `GaugeLieAlgebra` arc and the
generic `ValidSC` machine; this iteration begins the **su(3) arc** — the QCD
gauge algebra, charter Layer 6. Brick 1: the Gell-Mann structure-constant table,
its antisymmetry, and a correctness sanity check.

## What we built

Five new declarations in `Curvature.lean` (`GaugeLieAlgebra` namespace), all
sorry-free, all compiling:

- **`gm3raw`** — the upper-triangular half of the su(3) structure-constant table
  (27 entries, one per bracket-slot pair). Built in a **rational basis**: the
  eighth generator `e₇` (the `T₈` direction) is rescaled by `√3`, which clears
  every irrational entry (`√3/2` becomes `1/2` where `7` is the output index,
  `3/2` where `7` is a bracket-slot index). A basis rescaling — the Lie algebra
  `su(3)` is unchanged.
- **`gellMann : StructureConstants 8`** — the full su(3) table, recovered by
  antisymmetrising: `gellMann a b c = gm3raw a b c - gm3raw a c b`.
- **`gellMann_isAntisym`** — `IsAntisym gellMann`. A one-line `ring` identity:
  the `g - gᵀ` form is antisymmetric in the bracket slots by construction.
- **`e8`** — basis vectors of the su(3) coordinate space (`Fin 8`).
- **`gellMann_bracket_e0_e1`** — `bracketSC gellMann (e8 0) (e8 1) = e8 2`, a
  concrete check that the table reproduces the Gell-Mann commutator `[T₁,T₂]=T₃`
  and so is correctly transcribed.

## What we advanced but did not complete

**`SatisfiesJacobi gellMann`** — the second brick of the su(3) arc. The obvious
proof, `fin_cases` over all `8⁴ = 4096` index quadruples (the approach
`su2_satisfiesJacobi` used for su(2)'s `3⁴ = 81`), **exceeds Lean's
per-declaration heartbeat budget** — a deterministic `whnf` timeout at 500000
heartbeats. su(2)'s 81-case exhaustion does not scale by a factor of fifty.
Deferred to iteration 7, with a named plan recorded in a `-- NOTE` in the file:
prove a ℚ-valued Jacobi identity by `decide` (a single kernel computation, no
case explosion) on a ℚ-cast of the table, then transfer to ℝ via the `Rat.cast`
ring homomorphism; fallback is an 8-way per-`a` split (512 cases each, within
budget). The rational rescaled basis was chosen precisely to make that proof
pure rational arithmetic.

## What worked / what didn't

- **Worked.** The `g - gᵀ` antisymmetrisation — defining `gellMann` from a half
  table makes `IsAntisym` free (`ring`), and only the `b < c` entries of the half
  table need transcribing. The basis rescaling — scaling `e₇` by `√3` rationalises
  every structure constant without changing the algebra.
- **Didn't.** The monolithic `SatisfiesJacobi` proof. The heartbeat limit is a
  hard per-declaration ceiling; a 4096-case `fin_cases` cascade does not fit under
  it.

## Proof patterns discovered

- **`g - gᵀ` antisymmetrisation.** To define a bracket-antisymmetric table,
  define `f a b c := g a b c - g a c b` for any `g`. Then `IsAntisym f` is a
  one-line `ring` identity, and only the `b < c` half of `g` carries entries —
  half the transcription, and no hand-checked antisymmetry.
- **Basis rescaling to rationalise structure constants.** Scaling a single basis
  vector by a constant `c` rescales exactly the structure constants that index
  it (`/c` where it is the output, `·c` where it is a bracket slot). Choosing
  `c = √3` for su(3)'s `e₇` clears every `√3` — the formalised table is rational,
  the Lie algebra unchanged.

## Difficulty calibration

Session 457 predicted su(3) MEDIUM-HARD, actual MEDIUM-HARD — confirmed exactly.
A 2–3 iteration arc, with the 4096-case Jacobi proof as the named risk; the
monolithic approach fails on the heartbeat limit. The prediction was
accurate: the Jacobi proof is the hard brick.

The honest calibration note is about *process*, not difficulty: this iteration's
delivered content (a table and two theorems) was modest relative to the time
spent — I over-deliberated the approach, modelling five strategies before the
compiler saw a line of code. See Heartbeat 196. The lesson, sharpened: for a
case-bash obstacle, strategy selection is cheap to settle empirically — write
the obvious proof, build it, let the failure mode redirect — and expensive to
settle by forecast.

## Literature

The SU(3) structure constants in the Gell-Mann basis: totally antisymmetric
`f^{abc}` with `f¹²³ = 1`, `f¹⁴⁷ = f²⁴⁶ = f²⁵⁷ = f³⁴⁵ = ½`,
`f¹⁵⁶ = f³⁶⁷ = -½`, `f⁴⁵⁸ = f⁶⁷⁸ = √3/2`. Reference: standard — Gell-Mann's
*Symmetries of Baryons and Mesons* (Phys. Rev. 125, 1962) for the basis; the
structure-constant table is in any QCD text (e.g. Peskin & Schroeder §15.2).
The rescaled-`e₇` rational basis used here is a presentational choice, not from
the literature — it is the standard algebra in a non-orthonormal basis.

## Formalization insights

A formalisation gets to choose its basis. The textbook Gell-Mann constants carry
`√3` because the Gell-Mann matrices are orthonormalised (`Tr(TₐTᵦ) = ½δₐᵦ`).
Orthonormality is irrelevant to the structure-constant Jacobi condition — only
the bracket matters — so rescaling away the irrationality costs nothing
mathematically and buys a decidable-arithmetic Jacobi proof. The honest move is
to document the rescaling plainly (the section docstring does) so a reader is
not misled into expecting the textbook numerals.

## In plain language
This session writes down the combination chart for the eight basic 'directions' of the strong force (the gluons) — a table saying which direction you get when you pair up any two of them. Two everyday tricks keep the chart clean: they fill in only the top half and get the bottom half for free by flipping every sign (if pairing A-then-B gives +C, then B-then-A must give −C), and they re-measure one of the eight rulers in units √3 longer so all the ugly √3 fractions turn into tidy halves and whole numbers — the same object on a friendlier scale, like relabelling a recipe from '0.87 cups' to 'half a bigger scoop' so the arithmetic stays clean. Finally they spot-check one cell — pair direction 1 with direction 2, get direction 3 — to confirm the whole table was copied down correctly.
Analogy confidence: 84/100

## How this connects to the mass gap

su(3) is the gauge algebra of quantum chromodynamics — the strong interaction,
the theory in which the Yang-Mills mass gap is the open Clay problem. The eight
generators are the gluons. Building su(3) as a verified `ValidSC` (once brick 2
lands) puts the QCD gauge algebra into the `GaugeLieAlgebra` framework — charter
Layer 6 infrastructure.

## What should happen next

- **Iteration 7 — su(3) brick 2.** Prove `SatisfiesJacobi gellMann`. First
  attempt: `decide`-over-ℚ (define a ℚ-valued cast of the table, decide the
  rational Jacobi identity by one kernel computation, transfer to ℝ). Then
  `su3ValidSC : ValidSC 8 := ⟨gellMann, gellMann_isAntisym, gellMann_satisfiesJacobi⟩`
  — and `su3ValidSC.Carrier` is the QCD gauge algebra as a Mathlib `LieAlgebra ℝ`,
  by instance resolution.

### Predictions for next session

- `SatisfiesJacobi gellMann` via `decide`-over-ℚ: the kernel must evaluate 4096
  rational Jacobi sums. Predict this either works in one declaration (likely —
  `decide` on `Fin 8`-quantified ℚ-arithmetic is squarely what `decide` is for)
  or hits a `maxRecDepth`/heartbeat wall, in which case the per-`a` split (8
  lemmas) is the fallback. MEDIUM. The transfer ℚ→ℝ via `Rat.cast` is routine
  `push_cast`.

## Open questions

Will `decide` evaluate the 4096-case ℚ-Jacobi within the kernel's reduction
budget? `decide` does closed kernel computation — no goal explosion, no `simp` —
which is structurally the right tool, but `Rat` arithmetic in the kernel
(gcd-normalised) is not free. If `decide` stalls, the per-`a` split is the known
fallback.

## Sorry status changes

None. All five new declarations sorry-free. Open sorrys remain **3** (the
`HonestGaps` paper-§8 permanent admissions). `SatisfiesJacobi gellMann` is not
written — it is deferred (documented in a `-- NOTE`), not a `sorry`.

## Session audit (23 dimensions)

- **Build:** clean — full `lake build`, 8534 jobs, 0 errors, all 6 linters pass.
- **Contagion:** clean — no sorry'd definitions.
- **Honest-count:** `gellMann_isAntisym` and `gellMann_bracket_e0_e1` are
  genuine theorems; `gm3raw`/`gellMann`/`e8` are honest definitions.
- **Guards:** `gellMann_isAntisym`, `gellMann_bracket_e0_e1` added to the manual
  `assert_no_sorry` block.

## Files modified

- `PhysProof/Geometry/FiberBundle/Curvature.lean` (+~75) — `gm3raw`, `gellMann`,
  `gellMann_isAntisym`, `e8`, `gellMann_bracket_e0_e1`, the deferred-Jacobi
  `-- NOTE`, 2 guards.
- `JOURNAL/session-458.md`, `JOURNAL/session-458.svg` (new).
- `Claude.Nature.md` — Heartbeat 196.

## Activity log highlights

`strategy` (iteration-6 plan), `discovery` (`gellMann` table built +
sanity-verified), `pivot` (monolithic Jacobi → heartbeat limit → deferred with
named plan), `insight` (Heartbeat 196). The reusable lesson: for a case-bash
obstacle, probe before you plan — the heartbeat-limit fact is cheap to obtain
empirically and expensive to forecast.
