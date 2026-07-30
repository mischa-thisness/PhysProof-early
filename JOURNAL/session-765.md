# Session 765 — The spring closes on assembly alone

**Date:** 2026-07-30 · **Mode:** loop iteration (resumed on Mischa's "finish
the open items then resume the loop") · **Regime:** PROOF, pillar riemann
(overridden by the briefing's own synthesis toward the standing YM item) ·
**Commits:** `07c669491` (open items), `fd10959d1` (§13).

## Goal

Two-part, per the directive: (1) finish session 764's open items — the two
missing phase narratives, the planned-nodes decision, the 34 text-only PLAIN
glosses, the stale SheafOfSorries narrative; (2) resume the autonomous loop
and take up its primary — which the briefing synthesis named as the Stage-2
spectral identification `√S y = x`, plan-recheck first.

## What we proved

**Section §13 of `BoundedTransformLift.lean` — six theorems, first-compile
clean (one probe-namespace typo), full build 8,663 jobs:**

- `continuous_sqrt_one_sub_mul_truncGram` — the companion symbol is continuous.
- `gramSqrt_cfcApply_truncGram` — `√S ∘ fₙ(B) = (√(1−t²)·fₙ)(B)`, by
  `cfcApply_mul` through `gramSqrt_eq_cfcApply`.
- `norm_gramSqrt_cfcApply_truncGram_sub_sq` — the defect isometry
  `‖√S vₙ − x‖² = ∫ (gₙ − 1)² dμₓ`, by `cfcApply_sub`/`cfcApply_one` + the
  §12 isometry.
- `tendsto_integral_companion_defect` — the defect integral vanishes:
  dominated convergence with the **constant 1** as dominator, because s757's
  radicand-padding keeps the companion in `[0,1]` on the open window, the
  window carries full measure (§3 junk hygiene), and §8's eventual exactness
  makes the pointwise limit eventually constant.
- `tendsto_gramSqrt_cfcApply_truncGram` — **`√S vₙ → x` for every `x`,
  hypothesis-free.**
- `exists_gramSqrt_eq_of_integrable` — **THE CONVERSE, identified**: finite
  transported energy puts `x` in `range (gramSqrt)`; the §12 Cauchy limit is
  the witness and `√S` of it is `x`.

Certificates §13 (six `assert_no_sorry` pins) and an inline probe added.

## What we advanced but didn't complete

- **The `↔` and supersession — deliberately untouched.** The forward side
  (`energy_identity`, §7) lives over `scalarPVMMeasureB` of the lifted PVM in
  the symbol `λ²`; the new converse consumes `diagMeasure B` in the symbol
  `fwd(t)²`. The bridge is the scalar change of variables (measure map +
  integrability transport — the s747–750 carried item), plus a
  statement-design decision (Integrable vs the `∫⁻ = ∞` contrapositive;
  `H`-level vs domain-level). A genuine brick, queued as the next iteration's
  opening swing. Supersession of
  `constructSpectralPVM_domain_scalarMeasureaxiom` stays honestly unclaimed —
  ninth session of the s746 withholding discipline.

## What worked / what didn't

**Worked.** (1) The plan-recheck before writing — now five-for-five this arc —
caught the carried sentence overclaiming its own hypotheses (see Formalization
insights). (2) Vocabulary-first paid in full: eight sessions of committed
lemmas made today's section pure assembly; the only new analytic content was
choosing the constant 1 as the DCT dominator. (3) The in-file junk-null idiom
(line 941) transplanted verbatim. (4) For the open items: reading the
narrative-audit matcher's regex before rewording turned three potential blind
iterations into one (`pexp-747` held).

**Didn't.** (1) My first metric-recording batch used a zsh variable as a
command — nine no-ops read as failures; trivial, but it cost a round trip.
(2) My earlier `tail -5` had clipped the drift list to one entry when there
were four — the s763 denominator lesson recommitted while cleaning up after
it (recorded honestly in heartbeat 488). (3) The first PLAIN-block insertion
run asserted out half-way because four spectral-program files already carried
text-only glosses — the split (insert vs append-svg) should have been probed
before the batch, not discovered by it.

## Proof patterns discovered

- **Pad the radicand, collect the dominator.** s757's design choice (truncate
  `(1−t²)^{-1/2}` by padding the radicand, keeping continuity) is exactly why
  today's dominated convergence needs only the constant 1: the companion
  `√(1−t²)·fₙ` lands in `[0,1]` by construction. A truncation designed for
  continuity turned out to be a truncation designed for domination — the
  right cutoff pays twice.
- **Eventually-exact beats convergent.** Because the companion is *eventually
  exactly* 1 at every window point, the a.e. pointwise limit is
  eventually-constant (`tendsto_atTop_of_eventually_const`) — no epsilon
  management anywhere in §13.
- **Hypothesis-splitting as a recheck yield.** Re-deriving a carried plan
  doesn't just validate it; it can *sharpen* it — here the identification
  detached entirely from the integrability input.

## Difficulty calibration

The carried sentence rated the step "shape-only, every ingredient proved" —
and for once the plan was exactly right about the mathematics while slightly
wrong about the *statement* (see insights). Cost: ~230 lines including
docstrings and certs, one compile error (namespace, not mathematics). The
open-items half was estimated "a follow-up hour" and took about that, with
the 34 drawings dominating.

## Literature

No new external literature. The §13 argument is the standard bounded-transform
converse (Schmüdgen, *Unbounded Self-adjoint Operators on Hilbert Space*,
Thm 5.8 environs; Reed & Simon I, VIII.3), executed over the in-house RMK/CFC
stack; both sources already carried by the file's `@dashboard` links from
prior sessions. No citation added, none needed verification beyond that reuse.

## Formalization insights

**The statement finding (the recheck's fifth catch this arc): the
identification is hypothesis-free.** The s762 sentence read "so `√S vₙ → x`;
continuity of `√S` then gives `√S y = x`" as one conditional chain under the
finite-energy hypothesis. In fact junk hygiene and eventual exactness are
properties of the *window*, not of `x`: `tendsto_gramSqrt_cfcApply_truncGram`
holds for every vector in the space. The hypothesis is consumed exactly once
— by §12's Cauchy argument, to make the limit *exist*. The lesson now has a
5/5 record: a carried plan describes the strongest hypotheses you imagined
needing, not the weakest that suffice.

Also: `cfcApply_one` returns the CLM identity (`.toClm = 1`), so the defect
rewrite needs `ContinuousLinearMap.one_apply`, not a vector-level lemma — the
wrapper family's design (operator-level equalities, vector-level corollaries
by `_apply`) held up with zero friction at assembly time.

## In plain language

To prove a vector belongs to the operator's domain, we build a staircase of
approximations, show the staircase settles somewhere (that needed the
finite-energy assumption), and then check that the settling point, pushed
through the square-root machine, gives back exactly the vector we started
with. Today's discovery: that last checking step works for **every** vector,
assumption or not — like finding that your key-cutting template fits every
blank, and the assumption was only ever needed to make sure a blank comes out
of the machine at all. **Confidence: 84.** The staircase image hides that
"settling" is norm-convergence in an infinite-dimensional space, and the
key/template picture has no analogue of the measure-zero junk set where the
template is meaningless but harmless.

## How this connects to the mass gap

Directly: this is charter Layer 1–2 road work. The Stage-2 program exists to
replace `constructSpectralPVM_domain_scalarMeasure_axiom` — the last
axiom standing between the in-house spectral construction and the honest
domain characterization `x ∈ D(T) ↔ ∫ λ² dμₓ < ∞` that the Yang-Mills
Hamiltonian's mass-gap statement reads through. After today, both directions
exist as theorems on their native measures; what remains is one
change-of-variables bridge and the supersession ceremony with its
`assert_uses_axiom_matching` control pair.

## What should happen next

1. **The scalar change of variables**: relate
   `scalarPVMMeasureB (spectralBorelPVMUnbounded T hsa) x` to
   `(diagMeasure B x).map fwdBoundedTransformFun` (or prove the integral
   transport directly), with `measurable_fwdBoundedTransformFun` doing the
   side conditions.
2. **The `↔`** at whichever level the bridge makes native — then, and only
   then, **the supersession claim** with the `assert_uses_axiom_matching`
   control pair and the Stage-2 close-out report against the bank's pricing.
3. The remaining overdue metric (`pexp-758-01`, duplicate-argument shapes)
   still needs its indexing sweep — it was the one metric NOT recorded today
   because it genuinely wasn't measured.

## Open questions

- Should the `↔` land `H`-level (`x ∈ range gramSqrt ↔ Integrable …`) or
  domain-level via `range_gramSqrt_eq_domain`? The consumer
  (`BerryKeatingOperator.represents`, prop-2026-07-23-002) may decide.
- Is `Integrable (fwd²)` or `∫⁻ λ² < ∞` the honest converse hypothesis? They
  should be equivalent over the finite measure, but the *stated* form is what
  the supersession will be judged against.

## Sorry status changes

None. Open 7 · permanent 26 unchanged. §13's six theorems are new
declarations (no sorry was opened or closed); one orphan attempt-log stub was
added for `spectral_general_case_stage2` to carry the arc's attempt history.

## Session audit (22 dimensions)

Full `lake build` clean twice (8,663 jobs each: after the 35-file PLAIN batch;
after §13). Module build for §13 clean (2,896 jobs). Dashboard: validate +
esbuild green ×2, smoke green ×2, node-inspect regression untouched today
(client changes were data-additive: FALLBACK planned nodes + PHASE_NARRATIVES
entries). `graph-audit.py` 0 errors / 0 warnings. Narrative audit: coverage
352/352 with analogy AND metaphor SVG; **drift zero**. Nine process metrics
recorded with honest non-zeros (747/749/750 at 1). Deploy of the open-items
commit verified live (Layers 2/3/4) before the loop resumed.

## Files modified

`07c669491`: client-app.js (PHASE_NARRATIVES 10/11, 4 planned FALLBACK_NODES),
35 Lean files (34 PLAIN blocks + harness label retirement), narratives fixes.
`fd10959d1`: `BoundedTransformLift.lean` §13 (+230/−34 with certs + probe),
`.sorry-db` (orphan attempt stub), `heartbeats.md` (488, 489).

## Activity log highlights

strategy (spring-close plan + iff scoping verdict) · calibration
(planned-nodes contradiction resolved by looking; briefing tension 2) ·
milestone ×2 (PLAIN ramp closed 352/352 · §13 lands, spring closes) · insight
(identification hypothesis-free — the recheck's fifth catch) · discovery
(4-vs-1 planned-nodes split; a curated edge can outlive its own fulfillment) ·
connection (prose gauge-fixing under the count-matcher) · heartbeats 488, 489.
