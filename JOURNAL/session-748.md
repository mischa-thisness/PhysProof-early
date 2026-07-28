# Session 748 — The measure never charges the junk

**Date:** 2026-07-27
**Regime:** PROOF · active pillar `riemann`
**Auto-generated:** no

---

## 1. Goal

Third loop iteration. Session 747 left Stage 2 with a foundation
(`BorelPVM.pushforward`) and a named obstacle: `ψ(μ) = μ/√(1−μ²)` is *total*
in Lean, so image and preimage of the transform map come apart on the junk
set `|μ| ≥ 1`, and every textbook identifies the two silently. The obstacle
was to be met with a hygiene lemma.

**Outcome:** met, and by a better route than planned. Rather than formalize
the image/preimage identification with side conditions on the junk set, this
iteration proves the measure never charges it — `E(σ(T)) = I`, sharply, on
the spectrum rather than on the padded ball. Sorry-free, axiom closure
`{propext, Classical.choice, Quot.sound}`.

---

## 2. What we proved

§10.16, three theorems plus two helpers (~75 LOC):

- `diagMeasure_compl_spectrum` — `μ_v(σ(T)ᶜ) = 0`. The §2 inner-regularity + Urysohn argument, re-run against `σ(T)` itself: a compact `K ⊆ σ(T)ᶜ`, a plateau `g ≡ 1` on `K` supported off the spectrum, and the calculus killing `g` because it vanishes there.
- `specProj_eq_zero_of_disjoint_spectrum` — `E(S) = 0` whenever `S` is disjoint from `σ(T)`. Immediate from `norm_specProj_sq` once the mass is zero: `‖E(S)x‖² = μ_x(S) = 0`.
- `specProj_spectrum_eq_one` — **`E(σ(T)) = I`**. Via `specProj_compl` on the (closed, hence measurable) spectrum. This is the form the textbooks state and the form Stage 2's change of variables consumes: a resolution of the identity *carried by* the spectrum, not merely a PVM satisfying four laws.
- `cfcApply_eq_zero_of_spectrum_zero` — the sharp form of §2's `cfcApply_eq_zero_of_ball_zero`, asking vanishing on `σ(T)` rather than on the padded ball.
- `spectralBorelPVM_proj_eq_zero_of_disjoint_spectrum` — the same read off the constructed `BorelPVM`.

**Why the existing support lemma was useless here.** §2's
`diagMeasure_compl_closedBall` gives support in
`closedBall 0 (specRadius T)` — but `specRadius` is the *padded* radius
`‖T‖ + 1`. Applied to the bounded transform `B` that says only that `E_B` is
supported in `[−2,2]`, while the junk set Stage 2 must kill starts at `1`.
The padding is harmless everywhere in Stage 1 and fatal in Stage 2.

---

## 3. What we advanced but didn't complete

- **The Stage-2 spectral instance is not assembled**, and the reason is
  architectural rather than mathematical. `SpectralTheorem.lean` does not
  import `RMKSpectralConstruction.lean`, and its bounded-transform suite
  (`fwdBoundedTransformFun`, `invBoundedTransformFun`, and ~300 LOC around
  them) is `private`, so cross-module reuse is impossible as things stand.
  The program bank anticipated exactly this — D1 says "Stage 2 liberates" the
  private drawer — so the sanctioned next step is to de-privatize it and add
  a lift module. Named, not guessed at.
- **The scalar change of variables and the energy identity** (`x ∈ D(T) ↔
  ∫ λ² dμ_x < ∞`) remain untouched.
- **The legacy `pushforwardPVM` is still wrong** and still untouched, by the
  additive-only mandate. Its defect is exhibited (s747), not repaired.

---

## 4. What worked / what didn't

**Worked.**

- **Attacking the obstacle from the measure side instead of the map side.** The plan was to formalize "image = preimage" with side conditions on `|μ| ≥ 1`. Proving `μ_v(σ(T)ᶜ) = 0` instead makes the junk set invisible rather than handled — strictly less work and a strictly more useful lemma, since `specProj_spectrum_eq_one` is wanted independently.
- **Probing the three ingredients before writing the block.** One scratch file with three `example`s — is `spectrum ℝ T.toClm` closed at this instance, does `cfcApply_congr` kill a spectrum-vanishing symbol, does zero mass force `E(S)x = 0` — all passed, and the real proof then went in with a single error (`Set.disjoint_compl_left` should be `disjoint_compl_left`).
- **Reusing §2's proof shape verbatim.** `diagMeasure_compl_spectrum` is `diagMeasure_compl_closedBall` with the closed set swapped and one lemma substituted. Recognising that the *argument* transfers while the *constant* does not is what made a sharp result cheap.

**Didn't work.**

- **Nothing failed mathematically this iteration**, which is worth saying plainly rather than inventing a struggle. The one build error was a lemma-name guess, the fifth of the arc — `disjoint_compl_left` lives in the root namespace, not `Set`. The pinned-Mathlib grep habit that s740 flagged as "unchanged in frequency, which is itself the finding" remains unchanged in frequency.

**Rejected alternatives.**

- *Formalizing the image/preimage identification directly.* Rejected: it needs `ψ` restricted to `(−1,1)` as a bijection plus transport of measurability, and every downstream use would carry the side condition.
- *Using the padded-ball support lemma and shrinking later.* Rejected: `specRadius B = ‖B‖ + 1 ≥ 1` can never reach below the junk threshold.

---

## 5. Proof patterns discovered

**PATTERN — When a formalization gap sits on a junk set, prove the measure
never charges it.** A total function that is only meaningful on a subdomain
creates a gap between image and preimage exactly off that subdomain. The
expensive repair is to carry side conditions everywhere. The cheap one is a
support theorem: if the measure gives the junk set zero mass, every statement
that differs only there becomes equal a.e., and the gap stops existing.

**PATTERN — Check whether a constant in an existing lemma is padded before
reusing it.** `specRadius = ‖T‖ + 1` was chosen for convenience in §2 and is
invisible until a downstream consumer needs sharpness. The *argument* was
reusable verbatim; the *constant* was not. When a lemma is "already proved",
ask which of its constants were chosen for convenience.

---

## 6. Difficulty calibration

- `diagMeasure_compl_spectrum`: rated medium as a fresh inner-regularity argument, actually easy at ~28 lines — reason: §2's `diagMeasure_compl_closedBall` transfers verbatim with the closed set swapped; only `cfcApply_eq_zero_of_ball_zero` had to be replaced by a spectrum-flavoured twin.
- `specProj_spectrum_eq_one`: rated easy as a complement argument, actually easy at 10 lines — reason: `specProj_compl` (§10.7) plus `spectrum.isClosed` gives it directly; the only friction was closing `1 - E = 0 ⊢ E = 1` in a `ContinuousLinearMap`, done with `linear_combination (norm := module)`.
- `specProj_eq_zero_of_disjoint_spectrum`: rated medium as an operator-level vanishing claim, actually trivial at 7 lines — reason: `norm_specProj_sq` already equates `‖E(S)x‖²` with the mass, so zero mass gives zero norm pointwise and `ContinuousLinearMap.ext` finishes.

- `cfcApply_eq_zero_of_spectrum_zero`: rated trivial as a one-line restatement, actually trivial at 2 lines — reason: it is exactly `cfcApply_eq_zero_of_ball_zero` with the `spectrum_subset_closedBall` step deleted, which is the whole point — the padded version was strictly weaker for no reason but convenience.

Session 747's shape-only prediction ("Stage 2's next brick lands in one
iteration, no LOC figure") held again. Still declining to name LOC figures
until `pexp-746-02` reads at s750 — three shape-only predictions have now hit
in a row, which is itself weak evidence that the figures were never the
useful part of the estimate.

---

## 7. Literature

The result is the standard support statement for the spectral measure of a
bounded self-adjoint operator: `E` is concentrated on `σ(T)`, and
`E(σ(T)) = I`.

- Reed & Simon Vol. I, Thm VII.8 and the surrounding discussion of the
  support of the projection-valued measure —
  [doi:10.1016/B978-0-12-585001-8.X5001-6](https://doi.org/10.1016/B978-0-12-585001-8.X5001-6)
- Schmüdgen, *Unbounded Self-adjoint Operators on Hilbert Space*, Ch. 4–5 —
  [doi:10.1007/978-94-007-4753-1](https://doi.org/10.1007/978-94-007-4753-1)
- Rudin, *Real and Complex Analysis*, Ch. 2 — the inner-regularity and
  Urysohn machinery the proof runs on —
  [doi:10.1007/978-1-4612-0715-3](https://doi.org/10.1007/978-1-4612-0715-3)
- D. P. Williams, *Lecture notes on the spectral theorem* —
  [math.dartmouth.edu/~dana/bookspapers/ln-spec-thm.pdf](https://math.dartmouth.edu/~dana/bookspapers/ln-spec-thm.pdf)

**What the sources take for granted.** Every treatment states support on the
spectrum as an immediate consequence of the functional calculus, in a
sentence. It *is* immediate — but only once you have a lemma saying a symbol
vanishing on `σ(T)` is annihilated, and the version this development already
had asked for vanishing on a *padded ball*. The gap between "immediate" and
"available" is exactly one constant, and it does not show up in the prose.

---

## 8. Formalization insights

1. **Lean's totality is the whole difficulty, and the fix is measure-theoretic
   rather than type-theoretic.** `μ/√(1−μ²)` is a partial function that Lean
   makes total by convention (`√` of a negative is `0`; `x/0` is `0`). Every
   textbook step that treats `ψ` as a bijection is a step that quietly assumes
   the domain restriction. Rather than encode the restriction, this iteration
   removes its relevance.

2. **A padded constant is a latent obligation.** `specRadius = ‖T‖ + 1` made
   §2's proofs easier and cost nothing for eight sessions. It became a wall
   the first time a downstream consumer needed the sharp radius. Convenience
   constants are debt with a long fuse.

3. **`spectrum.isClosed` applies at this instance without any coaxing** — the
   real spectrum of a `ℂ`-linear bounded operator is closed via the standard
   `NormedAlgebra` path, so `.measurableSet` and `.isOpen_compl` come free.
   That was the one thing I probed first, because if it had failed the whole
   approach would have needed the padded ball after all.

---

## 9. How this connects to the mass gap

"There is a mass gap" is the statement that `σ(H)` has a gap above the vacuum
— a statement about *where the spectral measure lives*. A PVM that satisfies
the four laws but is not known to be concentrated on the spectrum cannot
express it: you could not rule out mass sitting in the gap, because nothing
would tie the projections to `σ(H)` at all.

`specProj_spectrum_eq_one` is the tie. Combined with session 746's
`boundedBorelPVM_tie` (which names the PVM as *the* spectral measure of `T`
rather than an arbitrary one), the bounded case now has both properties the
mass-gap statement needs: the measure is the operator's own, and it lives on
the operator's spectrum. Stage 2 carries both to the unbounded case, which is
where the Hamiltonian actually is.

---

## 10. What should happen next

1. **Liberate the D1 bounded-transform drawer.** `SpectralTheorem.lean:338-655`
   is ~300 LOC of `private`, axiom-free real analysis, and Stage 2 cannot
   reach it. The bank's D1 entry already sanctions this ("Stage 2
   liberates"). De-privatize, then add the lift module importing both
   `RMKSpectralConstruction` and `SpectralTheorem`. *Derived* from the bank.
2. **Assemble the spectral instance**: `pushforward (spectralBorelPVM B) ψ`
   with `B = boundedTransform T hsa`, using §10.16's hygiene to discharge the
   junk set. Then the scalar change of variables.
3. **Then the energy identity** `x ∈ D(T) ↔ ∫ λ² dμ_x < ∞` and
   `‖Tx‖² = ∫ λ² dμ_x` — the content of
   `constructSpectralPVM_domain_scalarMeasure_axiom`.
4. **Mischa — the proposal queue is at 8 open.** `prop-2026-07-27-002`
   (auto-drafted critical drift) contains one criterion I believe is
   mis-calibrated (`vacuous == 0`, see s747's journal) and two that are real.

**Prediction, shape-only again:** the D1 liberation plus the lift module is
one iteration; the energy identity is a separate one.

## 11. Open questions

- **Is `specRadius`'s padding load-bearing anywhere, or is it uniformly
  replaceable by `σ(T)`?** §10.16 now gives the sharp statement. If the
  padded version has no remaining consumer that needs padding, the ball-based
  lemmas are candidates for restatement — but "no remaining consumer" is a
  claim I have not checked, and checking it is cheap.

## 12. Sorry status changes

Unchanged: **8 open · 682 done**. ~75 lines of new sorry-free construction, 6
new `assert_no_sorry` guards. The s738–s748 arc has closed zero sorrys and
produced ~3,025 lines.

## 13. Session audit

- `lake build` (full): **clean**, 8652 jobs, all linting checks passed.
- `#print axioms specProj_spectrum_eq_one` and `diagMeasure_compl_spectrum` →
  `[propext, Classical.choice, Quot.sound]`.
- 6 new guards passing; scratch file deleted before the full build.
- The s747→s748 cycle was killed once as a harness-tracked task and relaunched
  detached; state was checkpointed first and found consistent (see §15).

## 14. Files modified

```
PhysProof/Analysis/SpectralTheory/RMKSpectralConstruction.lean | +122
.session-loop-stops.log                                        |  +1 entry
```

Commit: `bd64ce406`.

## 15. Activity log highlights

- `proved` — §10.16's three theorems and the axiom closure.
- `insight` — why the padded `specRadius` made the existing support lemma
  useless for Stage 2.
- `discovery` — attack the junk set from the measure side, not the map side.
- `stop_reason=lifecycle_step_killed` — the resume reaped at ~3 min as a
  harness-tracked task, which my *own* 16:22 stop-log entry had already
  diagnosed and prescribed against. State checkpointed per s714/s724/s727,
  found consistent (HEAD pushed, session number unmoved, Phase A idempotent),
  relaunched detached with `nohup setsid`. Saved as a memory.

---

## In plain language

An operator's "spectrum" is the set of values it can actually return —
everything else is a value it never takes. What today's work proves is that
the machine's probability bookkeeping agrees: ask it "how much weight sits on
values the operator never takes?" and the answer is exactly zero, and ask
"how much sits on the values it does take?" and the answer is all of it.

That sounds obvious, and in a textbook it is one sentence. It was not
available here, because the version this project already had was slightly
generous — it said the weight sits within a *padded* range, a bit wider than
the true one. Harmless for eight sessions. Then the next step needed to know
that a specific region just outside the true range was empty, and the padded
statement covered exactly that region. The padding had quietly become the
obstacle.

The reason this matters beyond bookkeeping: it is what lets the next step
ignore a genuine wrinkle. The map used to compress an unbounded operator into
a bounded one is only meaningful on part of the line, and Lean — which
insists every function be defined everywhere — fills in the rest with
arbitrary values. That junk could have needed careful handling at every
later step. Instead: prove nothing lives there, and it stops being a problem
rather than becoming a managed one.

Analogy confidence: 87/100

"Values the operator can return" is faithful for a self-adjoint operator —
the spectrum really is the set of possible measurement outcomes, and
`E(σ(T)) = I` really is "all the weight is there". Where it breaks: for a
continuous spectrum no individual value is ever "returned" with positive
probability, so the phrase suggests a discrete menu that does not exist; and
"probability bookkeeping" is loose, since `μ_x` is a quadratic form that only
becomes a probability measure after normalising `‖x‖ = 1`.
