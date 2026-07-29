# Session 751 — The junk set was cleared by the point spectrum, not the spectrum

**Date:** 2026-07-28 · **Regime:** PROOF · **Active pillar:** riemann
**HEAD at start:** `c1a002947` · **Commits:** `9a16ef574`, ledger commit
**Build:** clean (8653 jobs) · **Open sorrys:** 8, unchanged (this was charter build-queue work, not sorry work)

## Goal

Land the brick that five consecutive journals (s747 → s750) have named as the
next thing: the junk-set hygiene `E_B({t : 1 ≤ |t|}) = 0` for the bounded
transform `B = T(I+T²)^{-1/2}`, which the Stage-2 lift
`spectralBorelPVMUnbounded` consumes and which is the difference between
having constructed an object and having constructed a *representation of `T`*.

Every one of those five journals named the brick the same way:

> **`±1 ∉ σ(B)`** — injectivity of `I − B²`, the lever being `gramResolvent`
> and `gramSqrt` from `PVMBridge.lean`.

Secondary objective, carried by three consecutive briefing narratives and
ACTION-flagged OVERDUE for five sessions: record the four manual
process-experiment metrics, or formally retire them.

## What we proved

The brick landed. It needed a correction first, and the correction is the more
interesting half.

### The statement finding, before any code

**`±1 ∉ σ(B)` is false for exactly the operators Stage 2 exists to handle.**
The two clauses of the carried sentence — "`±1 ∉ σ(B)`" and "injectivity of
`I − B²`" — were written as though they were the same statement. They are not.
`±1 ∉ σ(B)` says `I ∓ B` has a bounded inverse; `ker(I − B²) = 0` says `±1`
are not eigenvalues. Over a Hilbert space the second is strictly weaker, and
only the second is true here.

Counterexample, checked before writing anything: take `T` = multiplication by
`x` on `L²(ℝ)`. Then `B` is multiplication by `g(x) = x/√(1+x²)`. The spectrum
of a multiplication operator is the essential range of its symbol; `g` is
continuous and strictly increasing with image `(−1,1)`, so its essential range
is the *closure* `[−1,1]` and `1 ∈ σ(B)`. And `1` is not an eigenvalue, because
`g(x) = 1` has no solution.

That is one example. The sharp version is a theorem, and it is in the file:

```lean
theorem domain_eq_top_of_notMem_spectrum (hsa : T.IsSelfAdjoint)
    (h1 : (1 : ℝ) ∉ spectrum ℝ (boundedTransformClm T hsa))
    (h2 : (-1 : ℝ) ∉ spectrum ℝ (boundedTransformClm T hsa)) :
    T.domain = ⊤
```

If both endpoints missed the spectrum, `I − B` and `I + B` would be units,
hence `I − B² = (I−B)(I+B)` a unit, hence — by the operator identity below —
the Gram operator `S = (I+T²)⁻¹` a unit; and `S` maps `H` into `D(T)`, so a
surjective `S` forces `D(T) = H`. Contrapositive, also in the file: **for
every self-adjoint `T` whose domain is a proper subspace, at least one of `±1`
is in `σ(B)`.** The endpoints are not removable. Only the point spectrum at
them is empty.

### `PVMBridge` §11 — the operator identity

```lean
theorem one_sub_boundedTransformClm_sq (hsa : T.IsSelfAdjoint) :
    1 - boundedTransformClm T hsa * boundedTransformClm T hsa
      = gramResolvent T hsa
```

`I − B² = (I+T²)⁻¹`, the identity every textbook writes as
`B² = T²(I+T²)⁻¹` and proves by commuting `T` past `(I+T²)^{-1/2}`. Going
through the quadratic form avoids the commutation entirely, which matters
because `T` is unbounded and the commutation lemmas this repository has
(`gramSqrt_comm_T_on_domain`) hold only on `D(T)`:

- `⟨(I − B²)y, y⟩ = ‖y‖² − ‖By‖²` by self-adjointness of `B`;
- `⟨Sy, y⟩ = ‖√S y‖²` by `inner_gramSqrt_self`;
- those agree by the energy identity;
- over `ℂ`, equal quadratic forms means equal operators — Mathlib's
  `ext_inner_map`, which needs no self-adjointness because polarisation
  recovers the full sesquilinear form from the diagonal.

Nine declarations in §11, sorry-free: `boundedTransformClm_apply`,
`norm_sq_energy`, `boundedTransformClm_norm_le_one`,
`abs_le_one_of_mem_spectrum_boundedTransform`, `gramResolvent_injective`,
`one_sub_boundedTransformClm_sq`, `one_sub_boundedTransformClm_sq_injective`,
`boundedTransformClm_eq_self_imp_zero`,
`boundedTransformClm_eq_neg_self_imp_zero`, plus the two sharpness theorems.

`norm_sq_energy` is worth naming on its own: `norm_sq_energy_on_domain` has
proved `‖By‖² + ‖√S y‖² = ‖y‖²` for `y ∈ D(T)` since long before this session,
and the *inequality* half of it is what `boundedTransformClm` already used to
get `‖B‖ ≤ 1`. All three terms are continuous and `D(T)` is dense, so
`Continuous.ext_on` extends the equality to all of `H` in five lines. Nothing
was hard about it; nobody had needed the equality globally before.

### `RMKSpectralConstruction` §10.17 — atoms are eigenvectors

```lean
theorem T_specProj_singleton (lam : ℝ) (y : H) :
    T.toClm ((specProj T ({lam} : Set ℝ)) y)
      = (lam : ℂ) • (specProj T ({lam} : Set ℝ)) y
```

`E({λ})` projects onto the `λ`-eigenspace, for **every** real `λ` — off the
spectrum both sides vanish by §10.16. The proof is §10.14's cross term
`⟨Tx, E(S)y⟩ = ∫_S t·χ(t) dμ_{x,y}` read at a singleton: the integrand is
supported on one point, so the symbol collapses to the *constant* `λ·χ(λ)`
times an indicator, `χ ≡ 1` on the spectrum makes that constant `λ`, and
real-homogeneity of the polarisation pulls it out.

With it, `specProj_singleton_eq_zero_of_no_eigenvector`: no `λ`-eigenvector,
no spectral mass at `λ`. Plus `specProj_eq_zero_of_subset` — a null set's
measurable subsets are null, proved purely additively from
`E(U) = E(S) + E(U\S)` with both summands positive.

### `BoundedTransformLift` §3 — the hygiene

```lean
theorem specProj_junk_eq_zero :
    RMKSpectral.specProj (boundedTransform T hsa) {t : ℝ | 1 ≤ |t|} = 0
```

Three facts of different kinds, glued by additivity:

| piece | what kills it | which fact |
|---|---|---|
| `{t : 1 < abs t}` | nothing there is in `σ(B)` at all | `σ(B) ⊆ [−1,1]`, §10.16 |
| `{1}` | `1` is not an eigenvalue of `B` | §11 + §10.17 |
| `{−1}` | `−1` is not an eigenvalue of `B` | §11 + §10.17 |

And the consumer-facing form, `specProj_preimage_eq_restrict`: every preimage
under Lean's total lifting map agrees, *as a projection*, with its restriction
to the window `|t| < 1` where the map is the genuine inverse squash. That is
the identification every textbook performs silently between the image under
`ψ` and the preimage under `φ`.

25 declarations across three files, sorry-free, every one under
`assert_no_sorry`. Full build clean at 8653 jobs.

## What we advanced but didn't complete

**The lift still does not claim to represent `T`,** and the module docstring
still says so. What remains, unchanged from s749's list minus the item that
landed today: the scalar change of variables through `fwdBoundedTransformFun`,
and the energy identity `x ∈ D(T) ↔ ∫ λ² dμ_x < ∞` together with
`‖Tx‖² = ∫ λ² dμ_x` — the content of
`constructSpectralPVM_domain_scalarMeasure_axiom`, to be re-proved at its
honest home.

**The legacy `pushforwardPVM` is still wrong, five sessions running.** Exhibited
and not repaired, by the bank's additive-only mandate. Today's work makes the
correct object strictly more complete beside it, which widens rather than
narrows the gap between what is importable and what is right.

**`pexp-743-01` was not measured as designed.** It counts a kind of episode
that leaves no mechanical trace, and reconstructing s744–s750 from journals
would have produced a guess wearing a measurement's clothes. Recorded as a
this-session-only count of 0 with that stated in the note, and a recommendation
to re-log with a per-session horizon or retire it.

## What worked

- **Verifying the statement before the code, on a brick five journals had agreed on.** The check cost one counterexample and about ten minutes. Had I taken the sentence at face value I would have spent the session trying to prove something false, and — worse — the natural failure mode would have been to weaken `σ` to `σ_p` silently and call it done.
- **Scratch-file probing: six probes, five compiling first try.** The one failure was `linear_combination` over a coercion mismatch between `RCLike.ofReal` and `Complex.ofReal`, fixed by `norm_cast; linarith`. The real content — the quadratic-form computation and the polarisation step — was right on the first attempt in both cases. Then the whole verified chain moved into the real files and `PVMBridge` compiled clean first try.
- **Going through the quadratic form instead of the commutator.** The textbook route to `I − B² = S` commutes `T` past `(I+T²)^{-1/2}`, which in Lean means domain bookkeeping at every step. The form route needs one Mathlib lemma (`ext_inner_map`) and no domain reasoning at all.
- **Auditing my own detector before recording its number.** Three rounds of self-audit on the phantom-parameter sweep: v1 said 25 sites, and 12 of those 25 were the detector's own bugs rather than findings about the repository.
- **Refusing to fabricate one metric while recording the other three.** `pexp-743-01` counts an episode type that leaves no mechanical trace; recording a reconstructed number would have been a guess wearing a measurement's clothes, so it went in as a this-session-only count with that stated.

## Proof patterns discovered

- **1. WHEN A NAMED BRICK HAS TWO READINGS, CHECK WHICH ONE THE CONSUMER NEEDS
BEFORE PROVING EITHER.** "`±1` not in the spectrum" and "`±1` not eigenvalues"
are the same sentence in casual speech and different theorems in Lean. Five
journals carried the conjunction "`±1 ∉ σ(B)`, i.e. injectivity of `I − B²`"
without anyone asking which clause the hygiene actually eats. The answer is the
second, and the first is false. Cost of the check: one counterexample, before
any code.

- **2. EQUAL QUADRATIC FORMS BEAT COMMUTING UNBOUNDED OPERATORS.** Over `ℂ`,
`ext_inner_map` turns `∀ y, ⟨Ay, y⟩ = ⟨Cy, y⟩` into `A = C` with no
self-adjointness hypothesis. When both sides of a wanted operator identity have
a computable diagonal and the direct route needs an unbounded commutation, the
form route is shorter and has no side conditions.

- **3. A DENSE-DOMAIN EQUALITY WITH CONTINUOUS TERMS IS A GLOBAL EQUALITY, AND
THE INEQUALITY VERSION ALREADY IN THE FILE IS THE TELL.** `boundedTransformClm`
had been carrying `‖T(√Sy)‖ ≤ ‖y‖` by a bespoke density argument since it was
written. The *equality* it came from was one `Continuous.ext_on` away and
nobody had gone the extra five lines, because nothing had needed it. When a
file proves an inequality by density, check whether the identity it came from
is available globally by the same argument.

- **4. WHEN A REWRITE FAILS ON A SET-BUILDER, PIN THE SHAPE IN A NAMED LEMMA.**
`measurableSet_le measurable_const measurable_norm` elaborates to
`MeasurableSet {a | 1 ≤ ‖a‖}`. `‖t‖ = |t|` is `rfl` for reals, so it typechecks
wherever the expected type is given — and fails `rw` wherever the expected type
is inferred *from it*. Three one-line lemmas
(`measurableSet_one_le_abs` and friends) whose declared statements use `|t|`
fixed it. The general move: a term whose type is inferred carries the shape of
its *proof*, not the shape you want.

## Difficulty calibration

- `specProj_junk_eq_zero`: rated medium (a hygiene corollary of one named lever), actually hard — reason: the lever named in five journals was the wrong statement, so the session's first real cost was a statement re-verification, and the endpoint half then needed a general eigenvalue↔atom theorem that did not exist.
- `T_specProj_singleton`: rated unknown (invisible — I had planned "the ±1 hygiene" as one item), actually medium and in a third file — reason: the atom↔eigenvector tie belongs next to `inner_specProj_T` in `RMKSpectralConstruction`, not next to the transform, and nothing had needed it before.
- `one_sub_boundedTransformClm_sq`: rated hard (the textbook proof commutes an unbounded `T` past `(I+T²)^{-1/2}`), actually easy — reason: matching quadratic forms and letting complex polarisation close it skips the commutation entirely; `ext_inner_map` needs no self-adjointness.
- `norm_sq_energy`: rated unknown, actually trivial — reason: `norm_sq_energy_on_domain` had been in the file for many sessions and all three terms are continuous, so `Continuous.ext_on` against the dense domain is five lines.

Predicted, shape-only and deliberately without a LOC figure (the sixth
consecutive shape-only prediction, which `pexp-746-02` instruments): a chain of
global energy identity → operator identity → injectivity → `±1` not
eigenvalues → the hygiene, split across `PVMBridge` and
`BoundedTransformLift`.

Actual: that chain, plus an entire new section in a *third* file. Session
count: right (one). Structure: right except for the file split. What I
mispriced is the same thing s746's post-mortem named — **the argument gets
priced, the vocabulary does not** — and this time it took the specific form of
underestimating how many *files* an argument would touch, which is a shape
error, not only a length error.

## Literature

- **Kaufman, R.** (1978/1984), *Representing a closed operator as a quotient of
  continuous operators* / *A stronger metric for closed operators in Hilbert
  space*. The characterisation this session's finding lands on: `Γ(A) =
  A(I − A*A)^{-1/2}` maps the **pure contractions** bijectively onto the closed
  densely-defined operators. "Pure contraction" — `‖Ax‖ < ‖x‖` for every
  `x ≠ 0` — is exactly `ker(I − A*A) = 0` for self-adjoint `A`, and is exactly
  *not* the condition `±1 ∉ σ(A)`. The literature has never asked for the
  spectral condition; the repository's carried sentence invented it.
  [Sebestyén & Stochel, *On Kaufman's theorem*, J. Math. Anal. Appl. 2013](https://www.sciencedirect.com/science/article/pii/S0022247X13009323)
  and [Sebestyén & Tarcsay, *A symmetric operator and its Kaufman's
  representation*, Period. Math. Hungar. 2004](https://link.springer.com/article/10.1023/B:MAHU.0000040538.77157.56).
- **Schmüdgen, K.** (2012), *Unbounded Self-adjoint Operators on Hilbert Space*,
  GTM 265, Prop. 5.9 and Prop. 10.2 (the bounded transform via von Neumann's
  theorem). [doi:10.1007/978-94-007-4753-1](https://doi.org/10.1007/978-94-007-4753-1)
- **Reed, M. & Simon, B.** (1980), *Methods of Modern Mathematical Physics I*,
  Thm VIII.4. [doi:10.1016/B978-0-12-585001-8.X5001-6](https://doi.org/10.1016/B978-0-12-585001-8.X5001-6)
- **Kobayashi & Nomizu** is not relevant here and is named only to record that
  I checked: the `HorizontalPath` structure that the phantom-parameter sweep
  did *not* flag is the one whose parameters are genuinely used.

## Formalization insights

**1. Lean's totality turns a domain condition into a measure-theoretic
obligation.** On paper `φ(t) = t/√(1−t²)` is a function `(−1,1) → ℝ` and the
question "what does it do at `t = 1`?" does not arise. In Lean it is a total
`ℝ → ℝ` that returns `0` there, so image and preimage genuinely come apart on
`{t : 1 ≤ |t|}` and something has to be *proved* rather than assumed. The
proof obligation the formalisation creates is real mathematics — it is the
statement that the spectral measure has no atom at the endpoints — and no
source states it because no source has the obligation.

**2. `spectrum ℝ` of an operator on a complex Hilbert space needs
`[Nontrivial H]`, and the error says `NormOneClass`.** `spectrum.norm_le_norm_of_mem`
wants `‖1‖ = 1`, which fails on the zero space. The fix is one instance
argument; the diagnostic distance between "I forgot `Nontrivial`" and "failed
to synthesize `NormOneClass (H →L[ℂ] H)`" is the kind of gap worth writing down.

**3. `noncomm_ring` for `(1−B)(1+B) = 1−B²`, `abel` for `−1−B = −(1+B)`.**
`ring` fails on both — the CLM algebra is noncommutative — and per the s708
memo, `ring` inside a `first | …` combinator degrades to `ring_nf` and reports
"made no progress" rather than failing cleanly. Reaching for the right one
first is cheaper than reading that message.

**4. Sixth lemma-name miss of the arc, and the first that was a *shape* miss
rather than a *name* miss.** The five previous were "the lemma is in the root
namespace, not `Set`". This one was: the lemma exists, the name is right, and
the term it produces has the wrong set-builder shape for a subsequent `rw`.
The standing cheap fix — grep the pinned Mathlib before typing a name — would
not have caught it. The new one is: when a rewrite fails on a set you wrote by
hand, suspect the *inferred* shape of the measurability proof.

## In plain language

An operator like the energy of a field has no largest value, and the machinery
that builds spectral measures only works for operators that do. The standard
trick is to squash: `B = T(I+T²)^{-1/2}` compresses everything into the range
between −1 and 1, you build the measure there, then undo the compression.

Undoing it means dividing by `√(1−t²)`, which is nonsense at exactly `t = ±1`.
Lean does not refuse — it quietly returns zero — so the formalisation has to
show the nonsense is invisible, i.e. that no spectral weight ever sits at those
two edges.

Five sessions of notes said the way to show that was "the edges aren't in the
spectrum." They are. A thermometer whose readings approach 100° without ever
reaching it *does* have 100° in its spectrum — the spectrum is closed, it
contains the limit. What is true is the weaker thing: no single direction in
the space is held exactly at the edge. And that weaker thing is all the
argument needs, because a spectral measure can put a lump of weight on one
number only when some direction is held exactly there.

*Confidence: 88.* The thermometer analogy is faithful about closure and about
the difference between "approaches" and "attains". Where it breaks: a
thermometer has one reading and a spectral measure is a whole family of
yes/no projections; and "no direction held exactly at the edge" is doing real
work that the metaphor makes sound like a technicality.

## How this connects to the mass gap

The Yang–Mills mass gap is a statement about the spectrum of the Hamiltonian:
there is a `Δ > 0` with no spectrum in `(0, Δ)` above the vacuum. Hamiltonians
of field theories are unbounded, so that statement lives on the unbounded side
of the spectral theorem, and the repository's route there is the bounded
transform: build the spectral measure for the bounded `B`, carry it back to
`T`.

Today's work is the hygiene that makes "carry it back" a legal move rather
than a hand-wave. It is also, incidentally, a small caution about the mass-gap
statement itself: the same closure phenomenon that puts `±1` in `σ(B)` without
any eigenvector is what makes "the spectrum has a gap" a strictly stronger
claim than "there is no eigenvalue in the gap". A construction that proved only
the second would look like a mass gap and not be one.

## Sorry status changes

None. Open sorrys unchanged at 8, done unchanged at 682. This was charter
build-queue construction per `docs/YANG-MILLS-CONSTRUCTION.md`, not sorry work
— the whole Stage-2 arc has been sorry-neutral by design, and saying so each
session is more honest than letting the flat count read as a flat session.

25 new declarations, all sorry-free, all guarded by `assert_no_sorry`.

## Session audit

- **Build:** clean, full `lake build`, 8653 jobs, `--all linting checks passed`.
- **Statement verification:** ran, and it fired. One counterexample found
  before code; the wrong statement was never written into Lean.
- **Effort protocol:** N/A for sorry targets — no attackable sorry was touched.
  All six FATIGUED walls left alone per the briefing's explicit instruction
  ("A wall stays visible here by design — visibility is the rotation, not an
  instruction to attack").
- **Process-experiment ledger:** all four OVERDUE metrics recorded. The ACTION
  flag three consecutive narratives raised is cleared. `pexp-739-01` recorded
  at 12 with a re-baseline note (the baseline of 2 was a hand-count; the sweep
  had never been run). `pexp-744-01` at 1.67. `pexp-746-02` at 147 with a note
  saying why "improved" flatters it. `pexp-743-01` at 0 for this session only,
  with a recommendation to re-log or retire.
- **New instrument:** `scripts/detect-phantom-params.py`, shipped unwired.
  `prop-2026-07-29-003` asks about wiring it into `make rigor` behind an
  allowlist — 3 of its 12 hits are legitimate by design.
- **Autonomy:** no level-3 or level-4 actions. One level-2 proposal filed
  rather than executed.
- **Emissions:** 12 events, all with plain-language glosses and confidence
  ratings.
- **Open for Mischa, unchanged from s750 plus one:** `prop-2026-07-27-002`'s
  `vacuous == 0` criterion; the s749 Level-4 violation (reflog holds
  `b2d63e94e`), still reported and not remediated; the cold-path/`λ₂` question
  from s750; and now `prop-2026-07-29-003`. `prop-2026-07-23-002` and
  `prop-2026-07-27-001` remain jointly decidable and are now *more* so — the
  `represents` field they turn on has both a canonical object and, as of today,
  a junk-set-clean lift to point at.

## What should happen next

1. **The scalar change of variables**, through `fwdBoundedTransformFun`, now
   that `specProj_preimage_eq_restrict` says the lift is blind to the
   degenerate window. *Derived* — every ingredient it needs is proved. No LOC
   figure, deliberately; and per this session's own calibration note, expect it
   to touch more files than the argument suggests.

2. **Then the energy identity** `x ∈ D(T) ↔ ∫ λ² dμ_x < ∞` and
   `‖Tx‖² = ∫ λ² dμ_x` — the content of
   `constructSpectralPVM_domain_scalarMeasure_axiom`, re-proved at its honest
   home. *Assumed* to be the larger of the two. Note that `norm_sq_energy`
   (this session) is the `B`-side shadow of it and may transport.

3. **Re-read the other four carried "next brick" sentences for the same
   defect.** This session's finding was that a phrase five journals agreed on
   contained two non-equivalent clauses joined by "i.e.". That is a cheap grep:
   any carry-forward item containing "i.e." or "equivalently" is a candidate.
   *Checked* — the pattern is real and I found it by accident, not by looking.

4. **Mischa — four open items**, all decisions rather than work:
   `prop-2026-07-27-002`'s `vacuous == 0` criterion; the s749 Level-4
   violation, reported and unremediated (reflog `b2d63e94e`); s750's cold-path
   question; and the new `prop-2026-07-29-003` on wiring the phantom-parameter
   sweep into `make rigor`.
