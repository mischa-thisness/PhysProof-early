# Session 464 — 2026-05-22 (su(3) brick 3b: Jacobi transferred from the matrix algebra)

## Goal

Brick 3b of the su(3) matrix-commutator bridge: retire the case-bash proof
of `gellMann_satisfiesJacobi` (8 per-`a` slices, 512 cases each, eight
`maxHeartbeats 2000000` declarations) by transferring the matrix-algebra
Jacobi identity onto the structure constants. The bridge (brick 2,
session 462) and ℂ-linear independence of the eight Gell-Mann matrices
(brick 3a, session 463) were the two prerequisites; this iteration
composes them into the structural Jacobi identity, deletes the case-bash
machinery, and leaves `Curvature.lean` resting on a Jacobi derivation
whose underlying mathematics is one line of `Matrix.LieAlgebra.ofAssociativeAlgebra`
free Jacobi rather than 4 096 norm_num evaluations.

**Outcome:** 1/1 target completed. `gellMann_satisfiesJacobi` is now
proved by a four-step structural composition; `jacAt`, `jacAt0…jacAt7`,
and the old fin_cases-dispatch body are deleted. Net: +145 LOC structural,
-80 LOC case-bash. Full build green (8534 jobs), honest count unchanged
(714 genuine — replaced one genuine proof with a structurally cleaner one).

## What we proved

`gellMann_satisfiesJacobi : SatisfiesJacobi gellMann` via the matrix
commutator bridge. The proof is a four-step composition, each step a
short structural lemma:

- **`gMM_doubleBracket (b c d : Fin 8)`** — expand `⁅⁅λ_b, λ_c⁆, λ_d⁆` by
   applying the bridge `gellMannMatrix_bracket_eq` twice, finishing in
   `(2·i)² · ∑_a (∑_p (g a p d : ℂ) · (g p b c : ℂ)) • λ_a`. Pure scalar
   bookkeeping with `smul_lie`, `sum_lie`, `smul_comm`, `Finset.smul_sum`,
   `smul_smul`, and `Finset.sum_comm`.

- **`gMM_jacobi (i j k : Fin 8)`** — convert Mathlib's `lie_jacobi` from
   the `⁅·, ⁅·, ·⁆⁆` form into the `⁅⁅·, ·⁆, ·⁆ + cyc = 0` cyclic form via
   three applications of `lie_skew`. The closer is `linear_combination
   (norm := abel) -h` — `abel` is the right normalizer because Matrix is a
   Ring not a CommRing and the identity is purely additive (see § Proof
   patterns).

- **`jacSumC (a i j k : Fin 8) : ℂ`** — definition that names the
   inner coefficient `∑_p (g a p k · g p i j + g a p i · g p j k + g a p j
   · g p k i)` cast to ℂ. Cosmetic but lets `gMM_jacobi_expand` state its
   conclusion cleanly.

- **`gMM_jacobi_expand (i j k : Fin 8)`** — combine the three cyclic
   terms of `gMM_jacobi` (each via `gMM_doubleBracket`) into a single
   `(2·i)² · ∑_a (jacSumC a i j k) • λ_a = 0`. The three inner sums merge
   via `← Finset.sum_add_distrib` and the three coefficient triples
   collapse into `jacSumC`'s addend list by `convert hjac using 2 +
   Finset.sum_congr + ← add_smul + simp [jacSumC, Finset.sum_add_distrib]`.

The capstone `gellMann_satisfiesJacobi` then:

- pushes `(2·i)²` inside the outer sum via `Finset.smul_sum`+`smul_smul`,
- applies `Fintype.linearIndependent_iff.mp gellMannMatrix_linearIndependent`
  with coefficient function `λ a, (2·i)² * jacSumC a i j k` to extract per-`a`
  vanishing,
- divides out `(2·i)² ≠ 0` (proved by `simp [Complex.ext_iff]`) via
  `(mul_eq_zero.mp _).resolve_left`,
- casts the resulting ℂ-equation back to ℝ via `push_cast` + `convert`
  + `exact_mod_cast`.

`su3ValidSC` and the `LieAlgebra ℝ su3ValidSC.Carrier` instance witness
were moved to follow the new proof.

## What we advanced but didn't complete

Nothing was left half-finished in this iteration — brick 3b is the
named arc's final brick and it closed cleanly. The arc as a whole
(brick 1 s461 generators → brick 2 s462 bridge → brick 3a s463 linear
independence → brick 3b s464 transfer) is now complete; su(3) is a
Mathlib `LieAlgebra ℝ` whose Jacobi identity flows from the matrix
commutator's free Jacobi rather than from a heartbeat-budgeted case-bash.

The remaining build cost in `Curvature.lean` lives in brick 2's eight
`gmmBracketSlice` lemmas (each `maxHeartbeats 3000000`, 72 cases) —
those are the bridge theorem itself and can't be replaced by a
structural argument without changing what the bridge *is*.

## What worked / what didn't

**Worked: probe-first.** Before touching `Curvature.lean` (1847 lines,
~145 s rebuild), I wrote a scratch file `PhysProof/Scratch/Brick3b.lean`
that imported `Curvature` and iterated five times in 2-second probes
until every step compiled. The first probe used `linear_combination -h`
and hit `failed to synthesize CommSemiring (Matrix ...)` — Matrix is a
Ring not a CommRing. The fix was `(norm := abel)` and that became
H3 of the new encoding-hazards doc (session 465). The second through
fifth probes incrementally added `gMM_doubleBracket`, `gMM_jacobi`,
`jacSumC` / `gMM_jacobi_expand`, and the linear-independence-extraction
capstone — each probe under 3 seconds. The full file only got the
transplant once everything had already compiled in the probe.

**Didn't work, briefly: `linear_combination -h` and `linarith [h]`.**
Both expect a numeric or commutative-ring closer; both refused. The
ten-second fix was `linear_combination (norm := abel) -h`, which is
documented in Mathlib but invisible to me before I needed it. The
session-198 lesson held: when a lemma refuses to fire, ask *what
the normalizer assumes* and substitute one whose assumptions match
the structure you actually have.

**Didn't work, briefly: bare `mul_smul`.** `rw [mul_smul]` produced
"Ambiguous term: Matrix.mul_smul vs SemigroupAction.mul_smul". `←
mul_smul` produced the same. The fix was naming the instance:
`rw [← SemigroupAction.mul_smul (2 * Complex.I) (2 * Complex.I)]`.
This became H4 of the encoding-hazards doc.

**Rejected: keeping the case-bash alongside the structural proof.** I
considered leaving `jacAt0…jacAt7` in place as "alternative proof" and
adding the new structural route as a sibling theorem. Rejected because
(a) two proofs of the same theorem is honest-count noise; (b) the
build-time tax of the eight `maxHeartbeats 2000000` slices is the whole
reason to do brick 3b. The point of the matrix-bridge arc is not to
prove `gellMann_satisfiesJacobi` *twice* but to prove it *once
structurally* and retire the heavy route.

## Proof patterns discovered

**Bridge-then-extract for structure-constant Jacobi identities.** When a
concrete Lie algebra is presented in two ways — abstract structure
constants and a concrete realization (matrices, here) — and the
realization sits inside an algebra where Jacobi is free, the cleanest
proof of `SatisfiesJacobi` on the constants is:

1. State and prove a *bridge* identifying the realization's bracket with
   the structure-constant combination (brick 2 here).
2. Prove linear independence of the realization's image of the basis
   (brick 3a here).
3. Take Mathlib's `lie_jacobi` on the realization, apply the bridge to
   each double-bracket, and use linear independence to extract per-basis
   coefficient vanishing.
4. Cast back to the original field if needed.

This is the structural opposite of `fin_cases <;> ring`-style proofs and
scales: every step is `O(n)` rather than `O(n⁴)`. Worth recording as a
template for future Lie-algebra work (e.g., `so(4)`, `g₂`).

**`linear_combination (norm := abel)`.** The default `linear_combination`
expects `CommRing` because its normalizer is `ring`. For purely additive
identities on non-commutative additive groups (matrix sums, vector sums
in modules, Lie-bracket rearrangements), use `(norm := abel)` to swap
the normalizer. (Documented in session 465's docs/PROOF-PATTERNS.md
update.)

## Difficulty calibration

`gellMann_satisfiesJacobi` via matrix bridge: session 463 predicted
MEDIUM-HARD, ~100-180 LOC. **Actual: MEDIUM, ~145 LOC.** Risk was
correctly located (the index relabelling between what the Jacobi
expansion gives and what `SatisfiesJacobi` states). The fix turned out
to be cleaner than feared because `jacSumC` and `jacSumR` definitions
absorbed the relabelling into named entities — the proof never had to
manipulate raw index-permuted sums.

The honest comparison: this iteration ran ~2.5 hours wall-clock but only
~35 minutes of that was the proof itself. The rest was probe-then-decide
discipline (heartbeat 198) plus the SVG-smoke gate fix-up. The proof
itself was tractable; the surrounding hygiene took the time.

## Literature

- **Matrix Jacobi identity (free).** Inherited from
  `Mathlib.Algebra.Lie.OfAssociativeAlgebra`: every associative algebra
  is a Lie algebra under `⁅a, b⁆ = a*b - b*a`. The Jacobi identity is
  `theorem lie_jacobi` in `Mathlib/Algebra/Lie/Basic.lean:229`. Source:
  Bourbaki, *Lie Groups and Lie Algebras*, ch. I, §1.2.

- **Gell-Mann matrices as su(3) generators.** Murray Gell-Mann,
  *Symmetries of Baryons and Mesons*, Phys. Rev. **125**, 1067 (1962),
  DOI [10.1103/PhysRev.125.1067](https://doi.org/10.1103/PhysRev.125.1067).
  The eight λ matrices are the standard generators of su(3); the
  structure constants `f^{abc}` satisfy the Jacobi identity by virtue of
  su(3) being a Lie algebra.

- **Mathlib API used.** `lie_jacobi`, `lie_skew`, `smul_lie`, `sum_lie`,
  `Finset.smul_sum`, `Finset.sum_comm`, `Finset.sum_add_distrib`,
  `Fintype.linearIndependent_iff`, `Complex.ext_iff`, `Complex.ofReal_*`
  cast family, `SemigroupAction.mul_smul`. Standard fare; no novel
  library use.

## Formalization insights

**(a) What Lean forced precision on.** Mathlib distinguishes
`a • b • c = (a*b) • c` (the `mul_smul` lemma) from the same equation
with the scalar action coming from a different typeclass path. When
`a` and `b` are both `ℂ` and `c` is `Matrix _ _ ℂ`, *both* `Matrix.mul_smul`
and `SemigroupAction.mul_smul` are in scope and unify with the goal —
the elaborator cannot pick. In prose mathematics the scalar action's
provenance is invisible; in Lean it determines whether `rw` finds a
match. The fix is to name the instance explicitly. (See session 465's
encoding-hazards H4.)

**(b) What was revealing.** The case-bash proof and the structural proof
say the *same thing* — `SatisfiesJacobi gellMann` — and prove it from
the same axioms (kernel + Mathlib). They are equivalent kernel terms in
honest-count, both `genuine`. But they are not equivalent *as
constructions*: one evaluates the table 4 096 times; the other invokes
`lie_jacobi` once on a generic Lie algebra and pushes through the bridge.
The kernel checker doesn't care. The build-time profile and the human
reader do. This is the gap between "true" and "explanatory" that
formalization makes legible — a proof can be honest and yet not
mathematically illuminating. Brick 3b's structural form is what the
math actually *means*; the case-bash is what verification it survives.

## In plain language
There is a consistency rule (the Jacobi identity) that a multiplication table has to obey, and the old proof checked it the brute way — re-adding all 4,096 rows of the table by hand, like auditing a ledger line by line. This session noticed the same numbers already live in a set of eight distinct measuring blocks (the Gell-Mann matrices) whose own combine-and-subtract operation is guaranteed to satisfy that rule automatically. Because no block is just a stack of the others (they are independent), the guaranteed consistency copies straight back onto every entry of the abstract table, so the entire hand-checked ledger could be thrown out and replaced by one short structural argument.
Analogy confidence: 80/100

## How this connects to the mass gap

Charter Layer 6 (Lie-group / Lie-algebra foundations for gauge theory)
needs su(3) — the gauge algebra of the strong interaction — to land as
a Mathlib `LieAlgebra ℝ` with all the kernel-checked infrastructure
that brings (LieRing instance, Lie subalgebra closure, ad-representation,
Killing form, ...). The structure-constant route via `ValidSC` was the
*shortest path to typing*: define the table, prove antisymmetry, prove
Jacobi, get the Lie algebra for free. With the case-bash retired, that
path is also build-time-clean.

The downstream consumer is `Curvature.lean`'s `CurvatureForm`, which
currently uses a placeholder Lie bracket that returns zero (session
192's finding: the curvature `F = [A, A]` is vacuous). With both a
genuine su(2) bracket (session 453) and a genuine su(3) bracket via
matrix bridge (this session), the *next* brick is the exterior
derivative `dω` on 𝔤-valued forms, which together with `bracketSC`
lets `CurvatureForm` carry real content. That brick is multi-session
(charter Layer 7).

Pulling the thread further: real Yang-Mills lives on a smooth 4-manifold
with smooth differentiation. Our `Fin 4` index-set approximation captures
the gauge-bracket combinatorics but not the differential structure. The
matrix-commutator bridge demonstrated here for su(3) is the *algebraic*
half of the YM construction; the *analytic* half (smooth forms,
Sobolev completions, regularity theory) is the charter's Layer 1
spectral / Layer 7 differential geometry / Layer 11 OS-reconstruction
stack and remains multi-year work.

## What should happen next

### Previous predictions

Session 463 predicted brick 3b at MEDIUM-HARD, ~100-180 LOC, with risk
in "the index relabelling between what the Jacobi expansion gives and
what `SatisfiesJacobi` states is a Finset.sum manipulation that's
mechanical but easy to get wrong." **Both halves landed correctly:**
MEDIUM (slightly easier than the upper bound), 145 LOC (smack in the
middle of the predicted range), and the risk was real but absorbed by
naming `jacSumC` / `jacSumR` so the proof never manipulated raw
permutations.

### Predictions for next session

- **dω exterior derivative on 𝔤-valued forms** (`Curvature.lean` or new
  `PhysProof/Geometry/FiberBundle/ExteriorDerivative.lean`). Charter
  Layer 7. HARD, multi-iteration. With genuine su(2) and su(3) brackets
  in place, the next structural brick is to define `dω` so that the
  curvature `F = dω + [ω, ω]` carries real content (refuting the
  "bracket is always zero" finding from session 192). Discrete-index
  prototype is tractable (~200 LOC); the smooth-manifold version is
  multi-session.

- **Re-rate `Curvature.lean`'s confidence.** The s438 audit gave it 64
  (dragging axis: physical_realism, placeholder Lie bracket). After
  s453-s464 the file has a genuine su(2) bracket, a genuine su(3) bracket
  via matrix realization, the structural Jacobi transfer, and the
  case-bash retirement. The physical_realism axis should be substantially
  higher now. Re-rate as a small audit task (~30 min).

- **Layer 1 spectral theorem / Layer 6 Killing-Cartan.** Both remain the
  charter's named multi-session targets. Build-queue priority order via
  `make build-queue`.

## Open questions

The matrix-commutator bridge worked beautifully for su(3); a parallel
arc for so(N) — the rotation algebras — would use a different
realization (skew-symmetric matrices rather than skew-Hermitian
traceless) but the same structural template. Worth considering for the
next compact-simple-Lie-algebra arc.

The structural Jacobi route also exposes the *kernel cost* of brick 3b's
proof: linear_combination + abel + smul_smul + Finset.sum_comm chains
generate substantial elaborated terms. Build-time-wise the new proof is
much faster than the case-bash; *typecheck-time* in the kernel might be
comparable. Worth measuring if it ever matters.

---

## Sorry status changes
Scanner: 3 open, 802 done
(no sorrys changed status today — `gellMann_satisfiesJacobi` was already
proved by case-bash; this session replaced the proof method, not the
sorry status)

## Session audit (23 dimensions)
Run `make integrity` for the full automated integrity suite. The build
passed clean (8534 jobs, 0 errors, 6 linter warnings — all pre-existing
line-length advisories). Honest count breakdown unchanged: 714 genuine,
20 specified, 68 axiom-discharged, 1 vacuous, 3 stuck (the paper-§8
permanent admissions). Silent axiom-discharge count remains 0.

## Files modified
- `PhysProof/Geometry/FiberBundle/Curvature.lean` | +145 / -80 (net +65,
  but the structural payoff is the case-bash retirement)
- `JOURNAL/session-464.svg` | new (hand-composed 900×300, smoke-clean
  after a y-coordinate refit)
- `.session-loop-state.json`, `.briefing-meta.json`, dashboard state
  files (auto-maintained)

Total: 1 .lean file substantively modified, 1 SVG created.

## Activity log highlights

- `strategy gellMann_satisfiesJacobi`: brick 3b selected; path identified
  (matrix Jacobi via lie_jacobi + bridge × 2 + linear independence +
  Complex cast)
- `attempt gellMann_satisfiesJacobi`: probe-first per heartbeat 198 —
  scratch file `PhysProof/Scratch/Brick3b.lean` for fast iteration
- `discovery gellMann_satisfiesJacobi`: `linear_combination (norm :=
  abel) -h` closes Matrix Jacobi rearrangements (became H3 of session
  465's encoding hazards doc)
- `code gellMann_satisfiesJacobi`: probe validated double-bracket
  expansion in ~2s; transplant into `Curvature.lean` planned
- `strategy gellMann_satisfiesJacobi`: transplant plan recorded (delete
  jacAt + jacAt0..jacAt7 + old proof; add 4 helpers + new proof; move
  su3ValidSC + LieAlgebra example to follow)
- `proved gellMann_satisfiesJacobi`: structural transfer via matrix
  bridge; ~80 LOC structural added, ~50 LOC case-bash retired (counting
  the per-`a` slice bodies; the def + capstone account for the rest)
- `explain gellMann_satisfiesJacobi`: physics-side framing of what the
  bridge identifies (the abstract structure-constant table and the
  concrete 3×3 matrices are the *same algebra*; brick 3b makes that
  identification load-bearing)
