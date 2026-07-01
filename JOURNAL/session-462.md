# Session 462 — 2026-05-22 (the bridge theorem: i² is not a ring identity)

## Goal

Brick 2 of the su(3) matrix-commutator bridge. Session 461 (brick 1) realised
the eight Gell-Mann generators as concrete `3×3` complex matrices. Brick 2 is
the **bridge theorem** — the verified statement that the matrix commutator
reproduces the `gellMann` structure-constant table from session 458:
`⁅gellMannMatrix b, gellMannMatrix c⁆ = 2i · ∑ₐ (gellMann a b c) · gellMannMatrix a`.
This is the load-bearing identification of the project's two su(3)
presentations; brick 3 will use it to re-derive `gellMann_satisfiesJacobi`
from the matrix commutator's free Jacobi identity.

**Outcome:** brick 2 landed — `gellMannMatrix_bracket_eq` + `gmmBracketSlice`
def + 8 per-`b` slices, 10 sorry-free axiom-clean declarations. Full build
green. The arc to it ran through a real debugging detour (the i² problem).

## What we proved

In `PhysProof/Geometry/FiberBundle/Curvature.lean`, `GaugeLieAlgebra` namespace,
after the brick-1 matrix section:

- `gmmBracketSlice : Fin 8 → Prop` — a `Prop`-valued def: `gmmBracketSlice b`
  is `∀ c, ⁅gellMannMatrix b, gellMannMatrix c⁆ = 2i · ∑ₐ (gellMann a b c)·λ_a`.
  Mirrors the `jacAt` def pattern.

- `gmmBracketSlice0 … gmmBracketSlice7` — the eight per-`b` slices. Each is an
  `8 × 9`-case entrywise exhaustion (`fin_cases c`, then `ext i j` + `fin_cases`
  over the `3×3` positions). 72 leaf goals per slice; `set_option
  maxHeartbeats 3000000`. ~9 lines each.

- `gellMannMatrix_bracket_eq (b c : Fin 8)` — the headline bridge theorem,
  assembled from the eight slices by `fin_cases b` + `exact gmmBracketSliceN c`.
  Sorry-free, axiom-clean, `assert_no_sorry`-guarded. The key tactical move is
  the leaf closer (see *What worked* below).

## What we advanced but didn't complete

**Brick 3** — the payoff. With the bridge theorem in hand, `gellMann_satisfiesJacobi`
becomes derivable: expand each `⁅⁅λ_i,λ_j⁆,λ_k⁆` of the matrix Jacobi via the
bridge, and the structure-constant Jacobi sum drops out by linear independence
of the eight `gellMannMatrix`. That needs two things not yet built: (1) linear
independence of `gellMannMatrix` over ℝ (the eight matrices are a basis of the
traceless Hermitian `3×3` matrices — provable, but a real lemma), and (2) the
index-algebra connecting the matrix Jacobi expansion to `SatisfiesJacobi`'s
exact form. Once brick 3 lands, the eight 512-case `jacAt` slices can be
deleted — a net build-time win, since the bridge's 576 leaves are ~7× smaller
than `jacAt`'s 4096.

## What worked / what didn't

**The i² problem — what didn't work, twice.** The bridge proof reduces, per
leaf, to a concrete ℂ-equality. The natural closer `simp [matrix-unfolds] <;>
ring` fails: `ring` proves identities in a commutative ring treating
`Complex.I` as an **opaque indeterminate** — so `i² = -1` is invisible to it,
and leaves like `1 = -Complex.I^2` survive unsolved. First fix attempt: add
`Complex.I_sq` (`i² = -1`) to the simp set. It did not work either — the
linter flagged `Complex.I_sq` as an *unused* simp argument. The reason is
subtle: `simp` never produces a bare `Complex.I ^ 2` subterm for `I_sq` to
match. `simp` leaves `Complex.I * Complex.I` (or `I` in non-adjacent factors);
it is `ring`/`ring_nf`, running *after* `simp`, that collects the `i` factors
into `I^2` — by which point the simp pass with `I_sq` is over. The lemma was
correct and in scope and still never fired.

**What worked: re/im decomposition.** The fix that landed: close each leaf
with `simp [matrix-unfolds, Complex.ext_iff] <;> norm_num`. `Complex.ext_iff`
rewrites a ℂ-equality `z = w` into `z.re = w.re ∧ z.im = w.im`; simp's default
`@[simp]` set then computes the real and imaginary parts of every product, sum,
and coercion (`Complex.mul_re`, `Complex.I_im`, `Complex.ofReal_re`, …). In the
re/im world `Complex.I` is just the pair `(0, 1)` — it never squares, there is
no `i²` to discharge — and what is left is rational arithmetic that `norm_num`
closes.

**Monolith vs per-`b` — what didn't work.** I first wrote the bridge as one
64-pair declaration. It built in a standalone probe file but hit `unsolved
goals` when transplanted into `Curvature.lean`. The proof's heartbeat cost is
context-sensitive: `4000000` was enough in the probe's elaboration context and
not in `Curvature.lean`'s. The per-`b` split (eight slices, each well inside
`3000000`) is robust to this — and it mirrors the existing `jacAt0 … jacAt7`.
Heartbeat 198 had *just* flagged me for over-deliberating this exact choice and
then picking the monolith anyway; the per-`b` split was the right call from the
start and the file's own precedent said so.

**A process bug worth naming.** I twice misread a probe build as passing when
it had failed. Cause: `bash scripts/lake-build.sh … 2>&1 | grep …` — a
pipeline's exit code is the *last* command's (`grep`'s), not `lake`'s, and a
tight grep filter can hide the absence of "Build completed". The fix, adopted
mid-session: redirect the build to a file (`> /tmp/x.log`), capture `lake`'s
own exit code with `echo $?`, and grep the file explicitly for both "Build
completed" and the error patterns. Once I did that, the iteration became
reliable.

## Proof patterns discovered

- **Re/im decomposition closes concrete ℂ-equalities.** When a goal is an
  equality of two concrete complex numbers built from `0, 1, Complex.I, +, -, *`
  and `ring` stalls on `i² = -1`: close it with `simp […, Complex.ext_iff] <;>
  norm_num`. `Complex.ext_iff` splits the goal into real and imaginary parts;
  the default simp set evaluates them; `Complex.I` contributes only `I.re = 0`
  and `I.im = 1`, so no power of `i` ever forms. This is strictly more robust
  than feeding `ring` a `Complex.I_sq` lemma, which `ring` cannot use and `simp`
  cannot place. Reusable for any concrete-`ℂ` matrix or polynomial identity.
- **Per-slice splitting for context-sensitive heartbeat budgets.** A large
  `fin_cases`-exhaustion proof's heartbeat cost depends on the elaboration
  context, so a budget that passes in a probe file can fail in the destination
  file. Split the exhaustion into independent per-index slices (one `Prop`-valued
  def parameterised by the index, then per-index theorems, then an assembling
  `fin_cases` + `exact`). Each slice carries a generous per-declaration budget;
  none rides the edge. This is the `jacAt` pattern, and it is the right default
  for any case-bash above a few hundred leaves.

## Difficulty calibration

- su(3) matrix-commutator bridge **brick 2** (`gellMannMatrix_bracket_eq`):
  session-461 predicted MEDIUM, ~150-250 LOC; actual MEDIUM, but the
  LOC came in lower (~110, the eight slices are compact and uniform) and the
  difficulty was *not* in the line count. It was in the leaf closer: the i²
  problem cost two failed approaches (`ring`, then `Complex.I_sq`) before the
  re/im decomposition. Difficulty in formal work is often a single tactic, not
  a line count.

## Literature

**Gell-Mann structure constants and su(3)** — Gell-Mann, *Symmetries of Baryons
and Mesons*, Phys. Rev. **125**, 1067 (1962),
[doi:10.1103/PhysRev.125.1067](https://doi.org/10.1103/PhysRev.125.1067). The
bridge theorem is the formal statement that the fundamental-representation
commutators `[λ_b, λ_c] = 2i ∑ f^{abc} λ_a` hold for our concrete matrices with
*our* `gellMann` table — i.e. that the table was transcribed correctly. The
factor `2i` is the standard fundamental-representation normalisation (the
generators `λ_a` are Hermitian, not the skew-Hermitian `T_a = λ_a/2` of the
physics convention; the `2` is the `1/2` cleared, the `i` is Hermitian → skew).

**Complex numbers as ℝ²** — the `Complex.ext_iff` route is, mathematically,
the construction of ℂ as ℝ[X]/(X²+1) ≅ ℝ² with `i = (0,1)`. `ring` works over
a commutative ring with `Complex.I` adjoined as a free indeterminate — it
proves identities true in *every* ring extension, and `i² = -1` is not such an
identity. Decomposing to re/im is passing to the *quotient* where the relation
`i² = -1` holds by construction. Mathlib's `Complex` API (`Complex.ext_iff`,
`Complex.mul_re`, `Complex.I_im`, …) is exactly that quotient made executable.

## Formalization insights

**(a) What Lean forced precision on.** `ring` and `i² = -1` is a clean example
of formalisation exposing a distinction prose elides. A physicist computing
`[λ₂, λ₅]` uses `i² = -1` without a second thought — it is "just arithmetic."
But it is *not* ring arithmetic: it is the defining relation of a specific
quotient. `ring` is honest about this — it refuses, because `i² = -1` is false
in `ℝ[i]` the free extension. The proof has to either name the relation
(`Complex.I_sq`, which then has to actually fire) or pass to the model where
it holds (re/im). The textbook's "just arithmetic" hides which of ℂ's two
faces — free algebra or concrete ℝ² — is being used.

**(b) What was revealing.** The bridge theorem is, in the honest-count sense,
not a discovery — it is a *verification*: it confirms `gellMann` was
transcribed correctly by checking it against an independent realisation (the
matrices). Its value is exactly that: two independent encodings of su(3), now
provably equal, so neither can carry a transcription error the other lacks.
The information-theoretic reading: redundancy as error-detection. `gellMann`
(the table) and `gellMannMatrix` (the matrices) are two codes for the same
object; the bridge theorem is the proof that the codes agree, which is what
makes a transcription bug in either one impossible to hide.

## In plain language
Imagine two independently made descriptions of the same set of building blocks: one is a printed lookup table of numbers, the other is a box of eight physical tiles. This session proved that combining any two tiles by a fixed rule always produces exactly the mix the lookup table predicts, checked tile-pair by tile-pair across every combination. Because the table and the tiles were drawn up separately, showing they agree everywhere means a copying typo can't hide in either one, the way cross-checking a receipt against a handwritten ledger catches a slipped digit.
Analogy confidence: 78/100

## How this connects to the mass gap

su(3) is the gauge algebra of QCD and the physically central case of the
compact-simple-Lie-algebra class the Yang-Mills problem is stated over (charter
Layer 6). Brick 2 completes the *identification* half of the matrix route:
su(3) can now be carried either as the abstract `gellMann` structure-constant
table or as concrete `3×3` matrices, with a verified equality between the two.
The matrix form is the one in which Layer 6's remaining targets — the adjoint
representation, the Killing form, `Ad`-invariance — are naturally expressed, so
the bridge is the hinge that lets later Layer-6 work choose the convenient
presentation without losing rigour.

## What should happen next

### Previous predictions

Session 461 predicted brick 2 as MEDIUM ~150-250 LOC, with the key risk named
as "the rescaled-basis bookkeeping." That risk did *not* materialise — the
rescaling cancels cleanly (both `gellMann` and `gellMannMatrix` use the same
`#7 = √3·λ₈`). The unforeseen cost was the i² leaf closer. Prediction
directionally correct, risk mis-located.

### Predictions for next session

- **Brick 3** (`Curvature.lean`, new): re-derive `gellMann_satisfiesJacobi`
  from the matrix Jacobi via the bridge. Two sub-targets: (a)
  `gellMannMatrix_linearIndependent` — the eight matrices are ℝ-linearly
  independent (MEDIUM, ~60-120 LOC; they are a basis of traceless Hermitian
  `3×3`, provable by exhibiting the dual functionals or by `Matrix` entry
  extraction); (b) the Jacobi transfer itself (MEDIUM-HARD, ~100-150 LOC; the
  index algebra relating `⁅⁅·,·⁆,·⁆` expanded twice via the bridge to
  `SatisfiesJacobi gellMann`). On success, delete `jacAt0…jacAt7` — a net
  build-time reduction. Key risk: the linear-independence proof may want a
  basis-of-a-known-space argument that is itself a small case-bash.

## Open questions

Is a standalone probe file a *reliable* predictor of how a proof behaves in its
destination file? This session showed one case where it was not — the
monolith's heartbeat cost differed enough between the probe and `Curvature.lean`
to flip pass/fail. The per-`b` slices have so much budget headroom that the
question is moot for them, but the general answer matters for the probe-first
discipline: a probe validates *tactics and API*, reliably; it does *not*
reliably validate *resource budgets* near the edge. The discipline should be:
probe for correctness, but size budgets generously and confirm in-destination.

---

## Sorry status changes

No open sorrys changed status — charter build-queue construction, regime had
zero attackable sorrys. 10 new sorry-free declarations added (1 def + 8 slices
+ the bridge theorem).

Scanner (pre-cycle): 3 open (permanent paper-§8 admissions), 802 done. The
post-cycle scan registers the new genuine declarations.

## Session audit (22 dimensions)

Full integrity audit runs in the cycle's warm-end. In-session: full `lake
build` green — `Found 0 errors in 5689 declarations`, all 6 linters passed.
The bridge section is axiom-clean (no new axioms — pure Mathlib + the brick-1
matrices) and sorry-free (`assert_no_sorry gellMannMatrix_bracket_eq` passes).
Additive change — no existing declaration touched, no downstream regression.

## Files modified

- `PhysProof/Geometry/FiberBundle/Curvature.lean` (+~115 lines) — the bridge
  theorem section. Committed as `d6c007f7`.

## Activity log highlights

- Brick 2 first written as a 64-pair monolith; passed a probe, failed in
  `Curvature.lean` on heartbeat context-sensitivity → split into 8 per-`b`
  slices (jacAt-style).
- Leaf closer: `ring` cannot use i²=-1 (treats `Complex.I` as opaque);
  `Complex.I_sq` never fires (`simp` forms no bare i²); fix is `Complex.ext_iff`
  re/im decomposition.
- Process bug found + fixed mid-session: pipeline exit codes hid probe build
  failures; switched to file-capture + explicit `lake` exit check.
- Full build green; committed `d6c007f7`; session SVG (the Argand i²-rotation)
  composed and smoke-validated clean.
