---
name: project_spectral_mixed_law_and_prediction_kinds
description: s741 — mixed law E(S∩U)=E(S)E(U) proved on the π-system; λ-system ingredients; and the calibration finding that separates two KINDS of prediction
metadata: 
  node_type: memory
  type: project
  originSessionId: 84623faf-a62d-46e2-91c5-eb1de96f3588
  modified: 2026-07-27T16:35:13.320Z
---

**s741 (2026-07-27, autonomous loop)** — three commits, +213 code LOC,
sorry-free, axiom closure propext/Classical.choice/Quot.sound.
`f9f30f048` (correction), `f72538843` (§10.6), `fc6d6729d` (§10.7).

## §10.6 — the mixed law

**`specProj_inter_Icc : E(S ∩ U) = E(S) ∘ E(U)`** for two closed bounded
intervals — `proj_inter` of the `BorelPVM` interface IN FULL, not just s740's
`S = U` diagonal.

**The enabling move was a TYPE, not an argument.** §10.2's transport had its
limit hard-wired to an indicator; the two-family argument feeds it products of a
test symbol WITH an indicator — neither continuous nor an indicator. New
`formIntegralOf T φ x y` (polarization of four diagonal integrals of an
arbitrary measurable φ) made both steps instances of one lemma, and the s740
nesting then ran **unchanged** with `h` for the second `g`. Lesson: *when a
two-family generalization of a one-family argument fails, suspect the limit
OBJECT was typed too narrowly, not the argument.*

**Hypotheses on a DCT limit are usually the sequence's.** My first
`tendsto_formIntegralOf` carried `‖φ t‖ ≤ 1` and `Measurable φ`; both unused.
DCT constrains the sequence; the limit inherits. (Same shape as s740's
`diagMeasure_integral_congr_ball`, which needed no `Integrable` args.) Check
this on every DCT-shaped lemma.

## §10.7 — the two λ-system ingredients (for the coming Dynkin step)

- `specProj_compl : E(Sᶜ) = I − E(S)` — free from s739 finite additivity + E(ℝ)=I.
- `diagMass_iUnion` / `polarRe_iUnion` — σ-additivity on disjoint measurable
  families. **The work was SUMMABILITY, not additivity**, and the bound was
  already in the file: every finite partial sum is the mass of a sub-union,
  hence ≤ `μ_v(ℝ) = ‖v‖²` — s739's total-mass lemma, proved for
  `IsFiniteMeasure`, is the uniform bound. *A finiteness lemma is often a
  summability lemma.*

## THE CALIBRATION FINDING (the durable one)

s740 predicted the mixed law at ≤1 session / 150–250 LOC. **Actual 166 LOC, hit
— after FOUR consecutive risk-term misses.** The difference is not skill:

> **Predictions about a method ALREADY EXECUTED hold. Predictions about where an
> UNEXPLORED argument will hurt do not.** Same grammar, different acts.

State forward predictions of the second kind in conditional form, or decline to
name a risk term at all.

## The published-wrong-diagnosis incident (pexp-741-01)

I wrote into `.session-loop-stops.log` that `session-loop.sh resume` had been
"killed externally, twice". **Wrong.** Harness-TRACKED background tasks get
reaped near ~10 min; a plain shell `&` detached process survives. All three
"kills" were of the *monitoring wrapper*; at s740 the resume kept running and
finished while I reported it stopped. Appended a correction, did not edit.

**Shape of the error:** observed 3 failures → found a shared surface feature →
wrote it down as the CAUSE, without running the one-command distinguishing
experiment. **Hypothesis (falsifier stated):** my surviving errors are *causal
claims about infrastructure* — neither kernel-checked nor build-checked. Cf.
[[project_spectral_stage1b_and_decorative_param]] (a provenance claim a type did
not make).

**Loop operational rule:** launch `session-loop.sh resume` with a plain `&`,
poll with SHORT bounded waits, never a long-lived harness-tracked waiter.

## Traps

- `Pairwise (Disjoint on f)` needs `open Function` (copied notation carries
  invisible context).
- `Summable.tsum_sub` is `h₁.tsum_sub h₂`; `tsum_div_const` is unconditional.
- **`⇑(f * g)` vs `fun t => f t * g t` has cost a build in s739, s740 AND s741.**
  Fix it with a `@[simp]` bridging lemma in the module — the fourth occurrence
  should be the one that gets fixed, not worked around.

## State / next

Stage 1 at ~1,731 LOC over 4 sessions vs bank (i) 1,200–1,800 / (ii) 700–1,100 →
still tracking **(i)**. 67 `assert_no_sorry` in the module; build 0 errors /
9218 decls. **Still open:** Dynkin π-system → all Borel (first question: does the
good-set predicate need `U` fixed measurable, i.e. a two-stage induction?);
σ-additivity of the PROJECTIONS in the strong topology (should follow from
orthogonality + Pythagoras given multiplicativity); the dyadic tie. **No
supersession claimed; control pair still withheld.** See
[[project_spectral_stage1c_idempotence]].

**Open question worth carrying:** we reached multiplicativity WITHOUT building
the Borel functional calculus — the reverse of the textbook order. If the dyadic
tie turns out to need it, the saving is smaller than it currently looks.
