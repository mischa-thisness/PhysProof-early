# Session 581 — 2026-06-02 ("content, not its shadow")

## Goal

PROOF regime, 11 open sorrys (8 attackable, 3 permanent). The auto-ranked #1
(`horizontalLift_exists_unconditional`) remains Charter-Layer-7-blocked (two
detailed POSTMORTEMs, ~900 LOC manifold-valued Picard-Lindelöf refactor) and was
correctly skipped a fourth session running. The briefing's own LLM narrative named
the honest frontier explicitly: (1) the Stone **c>0 density through a concrete
operator**, sidestepping the spectral-theorem circularity; and (3) **close the
recurring vacuity-detector A1-gap** (recommended in s573/s574/s579, never built).
Both are landable; neither moves the open-sorry counter — which is charter-correct
construction (briefing guidance #4: "treat open count unchanged as expected, and
say so loudly").

Two tracks, both landed:
1. **Stone, bounded class.** Generalize the s580 T=0 worked instance to the *entire*
   bounded self-adjoint operator class.
2. **Vacuity A1-gap.** Extend the compile-time `assert_not_vacuous` + offline
   `detect-vacuous.py` to catch reflexive relations and trivial-witness existentials.

Work was scoped by a 4-agent parallel recon workflow (Stone machinery anatomy,
concrete-operator inventory, detector-gap spec, empirical vacuity sweep).

## What we proved

**Track 1 — `AnalyticVector.lean` (+161 lines, all sorry-free, `assert_no_sorry`-guarded):**

1. `ofContinuousLinearMap_toFun` — `(ofContinuousLinearMap f).toFun v = f (v:H)` (`rfl`).
2. `norm_pow_apply_le` — the iterated-norm bound `‖fⁿ x‖ ≤ ‖f‖ⁿ · ‖x‖` (induction).
3. `boundedOrbit` — the **entire** analytic orbit `seq n = fⁿ x` for any bounded
   `f : H →L[ℂ] H`, at any radius `R`. Summability of `Σ ‖fⁿx‖ Rⁿ/n!` follows by
   domination: `≤ ‖x‖·Σ(‖f‖R)ⁿ/n! = ‖x‖·e^{‖f‖R}` via `Real.summable_pow_div_factorial`.
4. `boundedOperator_hasDenseUniformAnalyticVectorsAbove` — for any bounded `f`,
   `HasDenseUniformAnalyticVectorsAbove (ofContinuousLinearMap f) c` for **every** `c`
   (the radius-bounded union is all of `H`). Mirrors the T=0 discharge template.
5. `ofContinuousLinearMap_isSymmetric` — a bounded self-adjoint `f` (Mathlib
   `_root_.IsSelfAdjoint`) induces a symmetric `UnboundedOperator`, via
   `adjoint f = f` + the fundamental adjoint property.
6. `boundedSelfAdjoint_exists_global_isometry` — **the capstone**: every bounded
   self-adjoint `f` gets an unconditional global isometry `U(s) = e^{is·f}` on all
   of `H`, with no remaining hypothesis. Plus a concrete nonzero witness `example`
   on the identity operator `1` (`IsSelfAdjoint.one`).

**Track 2 — honesty tooling (`AssertNotVacuous.lean`, `detect-vacuous.py`) + a fixed bug:**

7. `isVacuous` (Lean compile-time checker) extended with: reflexive relations
   (`=`/`≤`/`≥`/`↔`/`HEq`/`∣`/`⊆` on syntactically-identical sides — the s579 `n≤n`
   class) and trivial-witness existentials (`∃ x, x = c`). Fire-behaviour **verified**
   (temporary fire-test: `n=n`, `n≤n`, `∃x,x=5`, `∃_,∃_,True` all error; positive
   controls `1+1=2`, `n≤n+1`, `∃n,0<n`, `∃n,n+1=1+n` pass; the 4 capstone locks in
   `CapstoneVacuityAudit` still pass).
8. `detect-vacuous.py` — conservative offline `reflexive_relation` pattern (whole
   conclusion `X R X` only), respecting `@[nolint synTaut]` as the author's
   build-enforced acknowledgment to Mathlib's compile-time tautology linter.
9. `clebschGordan_dim_check` (SU2Irreps.lean) — **hardened from a vacuous bug**: was
   `(j1+1)(j2+1) = (j1+1)(j2+1)` `@[nolint synTaut]` while the docstring promised the
   CG dimension identity. Now states `∑ k ∈ clebschGordanRange j1 j2, spinDim k =
   spinDim j1 * spinDim j2` (proved via the existing `clebschGordanDecomp`). Found by
   the new detector's pre-nolint-respect audit dry-run.

Full `lake build`: **0 errors, 6213 declarations, all 6 linters pass, 8557 jobs.**

## What we advanced but didn't complete

The genuine c>0 density for an **unbounded** operator (the YM-relevant case, where the
per-vector analytic radius is finite and density is the real spectral content) remains
open by design. The bounded-class result is the elementary "easy half" — it discharges
density trivially because every vector of a bounded operator is entire. The unbounded
diagonal/number-operator route (finite spectral combinations are entire + dense) is
the next concrete target, but the repo has **no** unbounded diagonal/number
`UnboundedOperator` yet (recon agent B: HarmonicOscillator's `numberOp` is a raw
`(ℝ→ℂ)→(ℝ→ℂ)`, not Hilbert-packaged) — that is a ~200–400 LOC build-queue item.

## What worked / what didn't

- **Worked: recon-before-effort, again.** The 4-agent workflow surfaced (a) that
  `ofContinuousLinearMap` already exists (no need to define `boundedOp`), (b) the exact
  Mathlib lemma names (`Real.summable_pow_div_factorial`, `adjoint_inner_left`,
  `star_eq_adjoint`, `IsSelfAdjoint.one`), and (c) that the vacuity A1-gap was ~80%
  already built (`assert_not_vacuous` existed) — so the honest move was *extend*, not
  duplicate. Saved a large amount of blind searching.
- **Worked: the detector earned its keep on first run.** Its pre-nolint-respect dry-run
  found a real masked bug (`clebschGordan_dim_check`) that every existing honest-count
  detector missed.
- **Didn't dodge: the `LE.le → Nat.le` whnf trap.** First fire-test, `n ≤ n` did NOT
  fire — `whnf` unfolds the `LE.le` class projection to the concrete `Nat.le`, dodging
  the generic `reflexiveArgs?` pattern. Fix: check `reflexiveArgs?` on the elaborated
  form *before* `whnf`. (`Eq`/`Iff`/`HEq` are not class projections, so they survive.)
- **Namespace shadow:** `IsSelfAdjoint` inside `namespace UnboundedOperator` resolves to
  the project's `UnboundedOperator.IsSelfAdjoint`, not Mathlib's — qualified as
  `_root_.IsSelfAdjoint`. Also needed `import Mathlib.Analysis.InnerProductSpace.Adjoint`
  for the C⋆ `Star (H →L[ℂ] H)` instance.

## Proof patterns discovered

- **Bounded-operator entire orbit.** For `f : H →L[ℂ] H`, `seq n = (f^n) x` with the
  `‖fⁿx‖ ≤ ‖f‖ⁿ‖x‖` induction makes `Σ ‖fⁿx‖Rⁿ/n!` dominated by `‖x‖·e^{‖f‖R}` —
  summable at every radius. Any orbit/analytic-vector framework gets the entire bounded
  class "for free" this way (no spectral theorem). Reusable across the whole UnboundedOperator
  layer.
- **Check syntactic invariants pre-`whnf`.** When a structural check keys on a generic
  head (`LE.le`, `Dvd.dvd`, …) that is a class projection, run it *before* `whnf`
  reduces it to a concrete impl. Dual-checking (pre- and post-whnf) is harmless and
  robust.
- **Honesty-as-type-discipline, applied to a found bug.** The s579 "vacuous → genuine"
  pattern (replace an empty conclusion with the content the docstring claims) applied
  cleanly to `clebschGordan_dim_check` because the real theorem (`clebschGordanDecomp`)
  already existed — the fix was a one-line restatement + delegation.

## Difficulty calibration

Track 1: MEDIUM (recon + ~95 LOC, two build cycles to clear namespace/import/whnf
issues). Track 2: MEDIUM (Lean metaprogramming + offline regex + fire-verification;
the `whnf`-projection trap was the one real snag). The clebschGordan fix: TRIVIAL once
the real theorem was located. The genuinely-hard target (unbounded c>0 density) stays
CLAY-adjacent / multi-session.

## Literature

- **E. Nelson, "Analytic vectors", Ann. Math. 70 (1959), 572–615** (doi:10.2307/1970331).
  The orbit/radius/summability data structure; symmetric + dense analytic vectors ⇒
  essentially self-adjoint.
- **M. Reed & B. Simon, *Methods of Modern Mathematical Physics II*, Thm X.39–X.41**
  (Academic Press, 1975) — the analytic-vector criterion and the density of *entire*
  vectors. For a **bounded** generator the entire-vector density is immediate (this
  session's elementary content); the unbounded case routes through the heat semigroup
  `e^{-εT²}ψ` / the spectral measure (the open frontier). See the
  [Reed–Simon II listing](https://books.google.com/books/about/II_Fourier_Analysis_Self_Adjointness.html?id=Kz7s7bgVe8gC)
  and the [nLab unbounded-operator entry](https://ncatlab.org/nlab/show/unbounded+operator).
- **Clebsch–Gordan dimension identity:** `∑_{J=|j1−j2|}^{j1+j2} (2J+1) = (2j1+1)(2j2+1)`
  — the standard SU(2) tensor-product dimension count, confirmed against
  [Wikipedia: Clebsch–Gordan coefficients](https://en.wikipedia.org/wiki/Clebsch%E2%80%93Gordan_coefficients)
  and [Nachtergaele, "Introduction to Quantum Spin Systems, Lecture 4: SU(2)"](https://www.math.ucdavis.edu/~bxn/introduction_to_qss-lecture4-su2.pdf).
  This is exactly what `clebschGordan_dim_check` now states (twice-spin encoding
  `j ↔ 2j`, so `dim = j+1`).
- **L. de Moura & S. Ullrich, "The Lean 4 Theorem Prover and Programming Language",
  CADE 28 (2021)** (doi:10.1007/978-3-030-79876-5_37) — the `MetaM`/`forallTelescope`/
  `whnf` machinery the `isVacuous` extension uses.

## Formalization insights

- `AnalyticOrbit` is *user-supplied* orbit data (fields `seq`/`radius`/`series_summable`),
  not auto-iterated — so a concrete operator is plugged in by writing the closed-form
  `seq` and a summability proof. The zero-operator instances hand-write `seq`; the
  bounded case writes `seq n = (f^n) x`.
- `ofContinuousLinearMap f` has `domain := ⊤`, `toFun := f.toLinearMap ∘ₗ (⊤).subtype`,
  so `toFun v = f (v:H)` by `rfl`.
- `pow_succ'` (`a^(n+1) = a * a^n`) + `ContinuousLinearMap.mul_apply` ((a*b)x = a(bx))
  is the clean `seq_step`.
- `Summable.of_nonneg_of_le (hg) (hgf) (hf)` proves the *smaller* `g` from a dominating
  summable `f` — argument order matters.
- `reflexiveArgs?` must run before `whnf`; arg layouts differ per relation
  (`Eq #[_,a,b]`, `LE.le #[_,_,a,b]`, `Iff #[a,b]`, `HEq #[_,a,_,b]`).

## In plain language
This session did two things. First, it showed that a "gentle" operation — one with a speed-governor that can never kick a vector more than a fixed factor per step — can always be wound into a smooth, reversible rotation over time, because each capped kick is further tamed by dividing by a fast-growing factorial, so the compounded motion always settles to a finite total; and it proved this rotation exists for every starting point at once, for the whole space. Second, it sharpened a lie-detector that flags statements secretly saying nothing — like a contract clause reading "the price equals the price" — and that detector immediately caught a real heading that promised "this dimension count is correct" while its fine print only said "X equals X", forcing it to state the fact it had claimed.
Analogy confidence: 80/100

## How this connects to the mass gap

Stone's theorem (Charter Layer 1) reconstructs the self-adjoint generator of a
strongly-continuous one-parameter unitary group — the route from a symmetric
Hamiltonian on a core to genuine time evolution `e^{itH}` and the spectral measure that
*defines* the mass gap. The s578 Stage-4 mechanism builds and BLT-extends `U(s)`; s580
named the precise density gate; this session shows the gate is met **unconditionally for
the entire bounded self-adjoint class** (e.g. every Hermitian matrix on a finite-dim
`H`, every bounded multiplication operator). That is the honest "Stone is unconditional
for bounded generators." The YM Hamiltonian is unbounded — its density input is the
remaining spectral-theorem-grade work — but the bounded class now validates the whole
Stage-4 chain end-to-end on a rich operator family, not just `T=0`.

## What should happen next

### Previous predictions
- s580 predicted: c>0 density is the named open target, downstream of the spectral
  theorem; "go at it through a concrete operator." Confirmed and acted on — the
  *bounded* concrete route is elementary and now landed; the *unbounded* concrete route
  (the real prize) needs new infrastructure.

### Predictions for next session
- The honest next concrete instance is an **unbounded diagonal / number operator on
  ℓ²/Fock**: `seq n = (λₖⁿ xₖ)ₖ` on finite spectral combinations (entire, radius ∞) +
  density of finite-support vectors. This sidesteps the spectral-theorem circularity
  but needs a new `UnboundedOperator` on `lp 2` / a Hilbert basis (~200–400 LOC,
  build-queue). Schedule it as a real build, not a pool-fish.
- Consider deploying `assert_not_vacuous` over more `_unconditional` companions now that
  it catches reflexive + trivial-witness forms (broader compile-time locking).

## Open questions

- Is the unbounded-diagonal density step (finite-support vectors dense in `lp 2`)
  available from Mathlib's `lp`/`HilbertBasis` API, or does it need an in-house lemma?
- Should the offline `reflexive_relation` detector *not* respect `@[nolint synTaut]`
  (surface masked bugs in the census) at the cost of re-flagging acknowledged
  tautologies? This session chose respect-for-consistency + a one-time un-respecting
  audit dry-run; the trade-off is genuine and worth Mischa's call.

## Sorry status changes

None. 11 open → 11 open. +6 sorry-free genuine declarations (Track 1), +1 vacuous
theorem hardened to genuine (`clebschGordan_dim_check`, was a synTaut placeholder, not
a sorry). 0 new axioms. The declaration count rose 6205 → 6213; the proved-from-sorry
tally is unchanged because the new work was born sorry-free — **charter-correct
construction that legibly does not move the headline counter.**

## Session audit (22 dimensions)

Build clean (full `lake build`: 0 errors / 6213 declarations / 8557 jobs / 6 linters
pass). No signature drift on existing decls (additions + one in-place hardening of an
unreferenced theorem). Honest-count: +6 genuine, +1 vacuous→genuine, 0 specified / 0
axiom-discharged added; open 11 → 11; no new axioms. Contagion: all new decls are
theorems/lemmas + 2 defs with no `sorry` (kernel-clean guards). No `permanent-by-design`
sorry touched. New import `Mathlib.Analysis.InnerProductSpace.Adjoint` into AnalyticVector.
SVG `session-581.svg` smoke-clean (overlap/gutter warnings fixed). Two atomic feature
commits + two chore commits.

## Files modified

- `PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean` (+161): bounded-class Stone
  block + 6 `assert_no_sorry` guards + adjoint import. Commit `c6296e64c`.
- `PhysProof/Util/AssertNotVacuous.lean`: `reflexiveArgs?` + extended `isVacuous` +
  fire-verified self-tests + honest error/dashboard strings. Commit `b4dabd5c2`.
- `scripts/detect-vacuous.py`: `reflexive_relation` pattern + `@[nolint synTaut]`
  respect. Commit `b4dabd5c2`.
- `PhysProof/Algebra/LieGroup/SU2Irreps.lean`: `clebschGordan_dim_check` vacuous →
  genuine identity. Commit `b4dabd5c2`.
- `JOURNAL/session-581.svg` + this journal.

## Activity log highlights

`strategy` (recon fan-out + two-track plan) · `discovery` (recon verdicts: reuse
ofContinuousLinearMap; A1-gap ~80% built; 2 real masked vacuity bugs) · `milestone`
(bounded-class global isometry) · `proved` (clebschGordan hardened) · `connection`
(bounded→unbounded frontier) · `explain` (entire vectors of bounded generators, depth 1).
