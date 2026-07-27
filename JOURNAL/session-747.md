# Session 747 — The measurable pushforward, and a wrong reason published

**Date:** 2026-07-27
**Regime:** PROOF · active pillar `riemann`
**Auto-generated:** no

---

## 1. Goal

Second iteration of the autonomous loop after session 746 closed spectral
Stage 1. Two things on the board: the meta-review's freshly auto-drafted
critical-drift proposal (`prop-2026-07-27-002`), and the first Stage-2 brick
named by my own carry-forward — the corrected bounded-transform pushforward.

**Outcome:** both landed. `BorelPVM.pushforward` exists with all four PVM
laws and, more importantly, with the direction as a *parameter* plus two
theorems that make choosing it wrongly a machine-checkable failure. The
drift proposal's `vacuous count non-zero` FAIL was traced to a reporting
mislabel and fixed, with the gate's own criterion left alone and referred to
Mischa. And I published a wrong mechanism claim mid-iteration, caught it,
corrected it publicly, and re-recorded the metric that measures exactly that.

---

## 2. What we proved

### `BorelPVM.pushforward` — the Stage-2 foundation (~75 LOC)

```lean
def pushforward (E : BorelPVM H) (f : ℝ → ℝ) (hf : Measurable f) : BorelPVM H where
  proj S hS := E.proj (f ⁻¹' S) (hf hS)
```

All four laws (`proj_empty`, `proj_univ`, `proj_inter`,
`proj_iUnion_disjoint`) discharge from the corresponding preimage identities
plus `proj_congr` for the dependent measurability witness. Sorry-free.

**The design choice is the content.** The legacy all-sets `pushforwardPVM`
(`SpectralTheorem.lean`) hard-wires which map it pushes along, and picked the
wrong one — the program bank names this (§1(d)) as the root of the s095/s148
"mass concentrates in (−1,1)" false-statement history. Making the map a
parameter forces the caller to name it. Two theorems then make the
consequence checkable rather than commented:

- `pushforward_collapses_outside_bound` — if `∀ t, |f t| < r`, then every
  measurable `S` with `∀ s ∈ S, r ≤ |s|` gets the **zero** projection.
- `pushforward_boundedTransformSymbol_collapses` — the same at the actual
  symbol `t ↦ t/√(1+t²)`, via `abs_boundedTransformSymbol_lt_one`.

So the live defect is now a kernel-checked witness rather than three sessions
of prose diagnosis.

### `classify-proof-kind.py` — the vacuous bucket reports by source

Meta-review's `FAIL: vacuous count non-zero: 1 (should always be 0)` traced
to `gluonRep_dim` — `DynkinType.dim (.A 2) = 8`, a definitional `rfl` tagged
`tautological` / `definitional-rfl` / `tracked-tautology`, carrying a full
s647 honesty note naming the statement (`Module.finrank ℝ (LieAlgebraOf
(SpecialUnitaryGroup 3)) = 8`) that should replace it once `LieAlgebraOf`
stops being a placeholder.

It reaches the bucket through the `.sorry-db` `vacuous` **flag**, not through
`.exfalso-vacuous-report.json` — but the classifier hardcoded `"N exfalso"`
for the whole bucket. A disclosed tautology was being reported as an
exfalso-on-a-false-hypothesis. Now split by source:

```
(20 repackage hypotheses, 73 invoke an axiom,
 1 tagged-tautology (disclosed, not exfalso))
```

Counts unchanged — 589 / 20 / 73 / 1 / 134, headline 682. Reporting only.

---

## 3. What we advanced but didn't complete

- **Stage 2 proper is not done.** What landed is the foundation. Still open:
  the spectral-transform instance (`pushforward E_B fwdBoundedTransformFun`,
  which lives in `SpectralTheorem.lean` where the private maps are), the
  junk-point hygiene `E_B({t : 1 ≤ |t|}) = 0`, the scalar change of
  variables, and the energy identity `x ∈ D(T) ↔ ∫ λ² dμ_x < ∞`.
- **The legacy `pushforwardPVM` is untouched and still wrong.** I built the
  replacement rather than editing the all-sets original, per the bank's
  additive-only mandate. Its defect is now exhibited, not repaired.
- **The meta-review gate was NOT relaxed.** On my reading `vacuous == 0` is
  mis-calibrated: the documented policy tracks disclosed tautologies rather
  than deleting them, so a hard zero creates pressure to delete an honest
  disclosure. Relaxing an *honesty* gate autonomously is precisely the move
  this project should distrust, so it is recorded against
  `prop-2026-07-27-002` for Mischa rather than filed as a 9th queue item.

---

## 4. What worked / what didn't

**Worked.**

- **Making the direction a parameter instead of fixing the constant.** The obvious repair was to flip one symbol at the legacy `pushforwardPVM` site. Turning the map into an argument of `BorelPVM.pushforward` and stating the failure mode as `pushforward_collapses_outside_bound` costs ~20 extra lines and closes the bug *class*, not the instance.
- **Using an instrument on a case where I already knew the answer.** Both tooling findings of this arc — the `process-experiment.py` direction default and today's `classify-proof-kind.py` vacuous mislabel — surfaced because I ran a report whose correct output I could predict. That is the cheapest available audit and I should schedule it rather than stumble into it.
- **`proj_congr` earned its keep two stages later.** Every one of the four laws (`proj_empty`, `proj_univ`, `proj_inter`, `proj_iUnion_disjoint`) routes through it, because a set equality cannot be `rw`-ed under the dependent `proj` argument without an ill-typed motive.

**Didn't work.**

- **I published a wrong mechanism claim.** Mid-iteration I emitted that `invBoundedTransformFun` and `fwdBoundedTransformFun` are "named for the opposite of their roles" and that the docstring "compounds" the direction bug — without reading either docstring. Both are false: the names follow a coherent B-centric convention their own docstrings declare, and the docstring's formula `E_T(S) = E_B(ψ(S))` (the **image**) is correct. Only the code's **preimage** `ψ ⁻¹' S` is wrong. Corrected on the feed and in the `BorelPVM.pushforward` module docstring.

**Rejected alternatives.**

- *Editing the legacy `pushforwardPVM` in place.* Rejected: additive-only
  mandate (bank §0), and the all-sets grade is the one that cannot exist.
- *Deleting or weakening `gluonRep_dim` to make `vacuous` read 0.* Rejected
  outright — that is deleting an honest disclosure to satisfy a counter.

---

## 5. Proof patterns discovered

**PATTERN — Turn a diagnosed bug into a theorem about its mechanism, not a
comment about its site.** The s095/s148 defect had been diagnosed in prose
three times across sessions and stayed live each time.
`pushforward_collapses_outside_bound` states the general mechanism
(bounded-range map ⇒ everything outside the window dies) and the
specialization exhibits it at the exact symbol. A comment describing a bug
ages; a theorem about why the bug happens is re-checked at every build and
transfers to the next site with the same shape.

**PATTERN — Make the trap-prone choice an explicit parameter.** When a
construction depends on a direction, an orientation, or a convention that has
historically been gotten wrong, lift it into the signature. The caller then
cannot get it wrong silently, and the wrong choice becomes a statement you
can refute rather than a value you have to inspect.

---

## 6. Difficulty calibration

- `BorelPVM.pushforward`: rated medium as a four-law port with dependent measurability witnesses, actually easy at ~75 LOC over two build attempts — reason: `proj_congr` already existed (s736, built precisely to transport the `MeasurableSet` witness under the dependent `proj`), so every law reduced to a `Set.preimage_*` identity. The only error in the iteration was `Disjoint on f` needing `Function.onFun` explicitly.
- `pushforward_collapses_outside_bound`: rated easy as a corollary, actually trivial at 6 lines — reason: `Set.disjoint_left` on the range does all the work; the bound hypothesis never needs unfolding.
- `classify-proof-kind.py` vacuous split: rated trivial as a string change, actually easy at ~35 lines — reason: the bucket had no per-source bookkeeping at all, so reporting by source meant threading a `vacuous_by_source` set through the classifier closure, not editing a format string.

- `abs_boundedTransformSymbol_lt_one`: rated easy as a `Real.sqrt` inequality, actually trivial at 4 lines — reason: `Real.lt_sqrt` plus `sq_abs` reduces `|t| < √(1+t²)` to `t² < 1 + t²`, which `linarith` closes; no `nlinarith`, no positivity juggling.

Session 746's prediction for this iteration was *shape-only, deliberately*:
"Stage 2's first brick lands in one session, no LOC figure attached." The
shape held. Declining to name a number was the right call given that the
previous five LOC estimates missed, and I am keeping that discipline until
`pexp-746-02` (`unpriced_vocabulary_lines`) reads at s750.

---

## 7. Literature

The bounded transform is the standard route from the bounded spectral theorem
to the unbounded one: for self-adjoint `T`, `B = T(I+T²)^{-1/2}` is bounded
self-adjoint with `σ(B) ⊆ [−1,1]`, and the spectral measure of `T` is the
pushforward of the spectral measure of `B` along the inverse of
`λ ↦ λ/√(1+λ²)`.

- Schmüdgen, *Unbounded Self-adjoint Operators on Hilbert Space*, Prop. 5.9
  and Ch. 5 — [doi:10.1007/978-94-007-4753-1](https://doi.org/10.1007/978-94-007-4753-1).
  The in-file reference at the legacy site, and the source of the transform
  identity used here.
- Reed & Simon Vol. I, Thm VIII.4 — the unbounded spectral theorem proved via
  the bounded transform — [doi:10.1016/B978-0-12-585001-8.X5001-6](https://doi.org/10.1016/B978-0-12-585001-8.X5001-6).
- E. Kowalski, *Spectral theory in Hilbert spaces* (ETH Zürich) —
  [people.math.ethz.ch/~kowalski/spectral-theory.pdf](https://people.math.ethz.ch/~kowalski/spectral-theory.pdf) —
  pushforward of a PVM along a Borel map.

**What the sources assume that the formalization must supply.** Every text
writes the pushforward as `E_T(S) = E_B(φ(S))` with `φ` a bijection
`ℝ → (−1,1)`, and treats "image under a bijection" and "preimage under the
inverse" as interchangeable — which they are, *for the bijection*. In Lean
`ψ(μ) = μ/√(1−μ²)` is total: `Real.sqrt` of a negative is `0` and division by
zero is `0`, so `ψ` sends every `|μ| ≥ 1` to `0`. The two readings then come
apart on the junk set, which is exactly why Stage 2 pairs the pushforward
with the hygiene lemma `E_B({t : 1 ≤ |t|}) = 0`. The interchangeability the
textbooks rely on is a theorem here, not a convention.

---

## 8. Formalization insights

1. **Lean's totality turns a textbook identification into a proof
   obligation.** "Image under `φ`" = "preimage under `φ⁻¹`" holds for a
   bijection between `ℝ` and `(−1,1)`; Lean's `ψ` is a total function on `ℝ`
   that is only the inverse on `(−1,1)`. The junk set is invisible on paper
   and load-bearing in the formalization.

2. **A dependent measurability witness is a real design constraint, and s736
   already paid for it.** `BorelPVM.proj : ∀ S, MeasurableSet S → …` means a
   set equality cannot be `rw`-ed under `proj` (ill-typed motive).
   `proj_congr` was built in Stage 0 for exactly this, and every one of the
   four pushforward laws routes through it. The port would have been
   unpleasant without it — Stage 0's interface work paying out two stages
   later.

3. **What made the wrong claim easy to believe.** A naming inversion is a
   *better story* than an image/preimage slip: it has a villain, it explains
   why three investigations missed it, and it generalizes. The true
   explanation is duller and more specific. I should treat "this explanation
   is satisfying" as a reason to check the primary source, not as evidence.

---

## 9. How this connects to the mass gap

The Hamiltonian of a quantum field theory is unbounded; "there is a mass gap
above the vacuum" is a claim about the spectral projections of an unbounded
self-adjoint operator. Session 746 built those projections for the *bounded*
case. Stage 2 is the lift, and the lift is a pushforward — so a pushforward
that is correct by construction, with its direction exhibited rather than
asserted, is the first load-bearing piece.

The concrete Clay-road consequence is the one the s739 triage found and
`prop-2026-07-27-001` records: `SpectralMeasure T hsa`'s operator parameter
is *decorative*, so `HasMassGap` is currently a statement about whatever PVM
a `WightmanTheory` happens to carry, not about the energy-momentum operator's
spectrum. Closing that needs a canonical `E` for the operator plus a tie
naming it — Stage 1 supplied both for bounded operators, and Stage 2 is what
extends them to the operator the physics actually cares about.

---

## 10. What should happen next

1. **Stage 2's spectral instance.** `pushforward E_B fwdBoundedTransformFun`
   in `SpectralTheorem.lean` (where the private maps live), paired with the
   junk-point hygiene `E_B({t : 1 ≤ |t|}) = 0` — the two are only meaningful
   together, since the hygiene lemma is what makes image and preimage agree.
   *Derived* from the bank; no LOC figure attached, deliberately.
2. **Then the energy identity** `x ∈ D(T) ↔ ∫ λ² dμ_x < ∞` and
   `‖Tx‖² = ∫ λ² dμ_x` — the content of
   `constructSpectralPVM_domain_scalarMeasure_axiom`, re-proved at the honest
   home.
3. **Mischa — `prop-2026-07-27-002` (auto-drafted critical drift).** Its
   `vacuous count non-zero: 1` FAIL is, on my reading, a mis-calibrated
   criterion rather than a defect; the entry is disclosed three ways and
   carries an in-source honesty note. Its other two FAILs are real: the
   20-session emission average (dragged by earlier sessions; s746 and s747
   both scored 100/100) and 10 vocabulary-ban violations needing concrete
   referents.
4. **Schedule the known-answer audit.** Both tooling defects found in this
   arc came from running a report whose correct output I could predict. That
   is cheap and it works; it should be a habit, not an accident.

## 11. Open questions

- **How many other detectors have a right verdict and a wrong stated
  reason?** Three instances in two sessions: the s739 all-sets lint, the
  process-ledger direction default, the vacuous-bucket label. Each was found
  by accident. Is there a cheap sweep — every detector run against one input
  whose classification is known — that would surface the rest?

## 12. Sorry status changes

Unchanged: **8 open · 682 done**. No sorrys closed; ~110 lines of new
sorry-free construction (75 Lean + ~35 tooling). The s738–s747 arc has now
closed zero sorrys and produced ~2,950 lines.

## 13. Session audit

- `lake build` (full): **clean**, 8652 jobs, all linting checks passed.
- 6 new `assert_no_sorry` guards on the pushforward layer, all passing.
- `classify-proof-kind.py`: counts identical before and after the fix
  (589/20/73/1/134, headline 682) — verified in all three output modes.
- Heartbeat 474 lints clean (SVG overlap-free, PLG confidence 86).

## 14. Files modified

```
PhysProof/Analysis/UnboundedOperator/BorelPVM.lean | +112
scripts/classify-proof-kind.py                     |  +47 / -6
heartbeats.md                                      |  +1 entry (474)
.process-experiments.jsonl                         |  +1 (pexp-747-01), 1 re-recorded
```

Commits: `ac16374e9` (vacuous bucket by source), `25adb8ea2` (the
pushforward), `a6ed4a181` (heartbeat 474).

## 15. Activity log highlights

- `discovery` — the vacuous FAIL traced to a reporting mislabel, third
  "right verdict, wrong stated reason" of the arc.
- `note` — the meta-review gate criterion questioned but deliberately not
  edited.
- `calibration` — **the public correction** of my own wrong mechanism claim.
- `proved` — `BorelPVM.pushforward` and the two collapse theorems.
- `pattern` — turn a diagnosed bug into a theorem about its mechanism.

---

## In plain language

Picture a lens that squeezes an infinitely long road down onto a one-metre
strip. Every point of the road lands somewhere on the strip, and no point
lands off it. Now ask the lens a question about a signpost far down the road:
*"which points of the road land exactly on that signpost?"* The answer is
**none** — the lens cannot reach that far. If you then conclude the signpost
is empty, you have just erased everything beyond one metre of road.

That is the bug that has been sitting in this project since session 95. The
code asked the question in the direction where the answer is always nothing.
The right question is the mirror image: *"where on the strip does that
far-away stretch of road end up?"* — same lens, opposite direction, and the
answer is a real place.

Today's work builds the lens-application as a tool that makes you *say which
direction you meant*, and adds a proof that asking it the wrong way really
does return nothing — so the mistake now trips the build instead of sitting
in a comment.

The other half of the day is less flattering and more useful. I announced
that the lens had been mislabelled. It had not: the label was fine, and I had
not looked at it before saying so. What I noticed afterwards is that I skipped
the check *because* I had just done one successfully — carefulness had become
a feeling rather than a step.

Analogy confidence: 88/100

The lens-and-road picture is faithful: the map really does compress all of ℝ
into (−1,1), the preimage of a far set really is empty, and the correct
operation really is the mirror-image question. Where it breaks: a lens
suggests something continuous and reversible everywhere, but the formal map
is *total* in Lean and sends the entire junk region `|μ| ≥ 1` to a single
point (0), which the picture has no analogue for — and that junk region is
precisely what the next brick's hygiene lemma exists to kill. The metaphor
also makes the fix sound like a relabelling, when it is a genuine theorem
about ranges.
