# Session 804 — 2026-08-11

## Goal

Session 803 refuted `integralBounded_indicatorBdd_tendsto_axiom` twice over and
then left the proof living in agent verdict records and in tmpfs. This session's
job was to move it somewhere the build reads, with the guards that make a
refutation mean something, and to run heartbeat 533's falsifier rather than
defer it to the s807 recheck.

**Outcome:** both done. The refutation is in-tree with an axiom-clean core, three
`assert_not_axiom` tripwires, a non-vacuity witness and two positive controls;
the two-sided carrier gate caught my own new declarations and was right to; and
the falsifier turned up the same defect in a second instrument, with a partition
that makes the hypothesis sharper than it was stated.

## What we proved

- **`integralBounded_indicatorBdd_tendsto_axiom_yields_false`** — the axiom's own statement at `H = ℂ`, taken as a premise, yields `False`. Hypothesis form, matching `weighted_stepFun_L2_convergence_general_yields_false` exactly, so a reader finds the two refutations in the same idiom in the same file
- **`IndicatorBddRefutation.dyadic_reading_refuted`** — the same fact free of `integralBounded`. Verified in-tree at `[propext, Classical.choice, Quot.sound]`: zero project axioms. This is the load-bearing one, because `integralBounded`'s *definition* already carries the s800-refuted `weighted_stepFun_L2_convergence`, so any statement naming it derives `False` for free and establishes nothing
- **`control_const_one` and `control_bad_nonzero`** — the countermodel machine is alive: the same `stepApprox` returns the identity on the constant symbol, and returns `1` on the *same* bad symbol at `(N,n) = (12,2)` where the sample point `1/4` gives `|1/4 − 1/3|⁻¹ = 12 ≤ 12`. The sequence genuinely moves `1 → 0`
- **`borel_reading_gives_id`** — `1/3 ∈ {t | ‖f t‖ ≤ N}` for every `N`, so the σ-additivity reading the axiom's docstring describes gives `id` where the stated reading gives `0`. Riemann ≠ Borel, checked on both sides
- **The `privateToUserName` repair in `AxiomCooccurrence.lean`** — the sibling census's heaviest-carriers ranking had the same blind spot, one instrument over

## What we advanced but didn't complete

- **`constructSpectralPVM_domain_scalarMeasure_axiom` is still a collapse, not a `False`.** Its RHS is kernel-provably `Set.univ` for every PVM. The one construction between it and a fourth refutation — multiplication-by-n on `ℓ²(ℕ)` with maximal domain — was not built this session.
- **The all-sets-PVM measure lemma is still prose.** "Every `ProjectionValuedMeasure` induces a total σ-additive measure on `𝒫(ℝ)`" would turn the Ulam grading of two axioms into a theorem. Not written.
- **The repair itself is untouched and correctly so.** Both refuted axioms are retained and contained; the migration to the clamp/Borel chain is `prop-2026-08-08-005` and belongs to Mischa.

## What worked / what didn't

- **Landing the refutation where the build reads it, rather than citing it.** The proof existed, was double-checked, and lived in tmpfs — the filesystem that ate thirteen agent reports in s797. A refutation nothing in the build reads is the same object as a docstring nothing in the build reads, and this repository has spent four sessions learning what those are worth
- **Refusing to pre-add the carriers I expected the gate to find.** I predicted both new declarations would trip `assert_axiom_carriers_confined` and deliberately let it fail rather than guessing the list, because guessing what a sweep will find is exactly the hand-maintained blast-radius list the instrument was built to replace
- **Running the falsifier the same session instead of at the recheck.** It cost one grep and one file read, and it found a second defective instrument that would otherwise have sat until s807
- **The adversarial pass's demands, which I would not have imposed on myself.** The axiom-clean core, the non-vacuity witness and the two positive controls all came from the refuter rather than the original probe; I had read and accepted the finding before those existed, which means I would have shipped a weaker thing under the same name
- **What did not work: my first insertion of the refutation.** I dropped the probe's `open Classical in`, omitted the bridge lemma the final theorem needed, and improvised a closing proof out of nested `absurd` calls that was simply nonsense. Eight errors. The probe was correct and I damaged it in transcription — which is the transcription-error class this project has been auditing all week, committed by me, in the act of landing a transcription-error finding
- **What did not work: `make process-log` with extra flags.** It does not forward `--baseline`, so a custom metric has to go through `scripts/process-experiment.py log` directly

## Proof patterns discovered

- **A refutation in an already-inconsistent neighbourhood needs a core that avoids the contaminated definition.** `False` is already derivable wherever `integralBounded` is named, so a `False` that names it proves nothing. The core here quantifies over *any* operator assignment agreeing with its own dyadic limit and mentions only `stepApprox` and `indicatorBdd`. Without that, the entire refutation would have been ceremony
- **Positive controls are not optional for a collapse argument.** "The approximation collapses to zero" is evidence only if the machinery is capable of returning something else; a dead PVM would produce the same observation and mean nothing. Two controls, both cheap, both `rfl`-adjacent
- **A disposition is a claim and needs a falsifier like any other.** "Neither provable nor refutable" (2026-08-06) was sound reasoning to a false conclusion — at the countermodel the approximations converge, so `limUnder` returns a genuine limit. It went five days unchallenged because it reads like a finding
- **Fix the number that is wrong; leave the one that is right.** The pair census's ranking was blind and its headline count was not, because the filter was deliberately never applied to `pairs`. Repairing both would have broken the 244/248 comparability for no gain — the same partition the s802 audit drew, holding a second time

## Difficulty calibration

- `IndicatorBddRefutation` transcription: rated trivial (copy a working probe), actually medium — three rounds of build errors, all mine, from dropping `open Classical in`, omitting a lemma, and improvising a proof I should have copied
- carrier-gate failure: rated likely, actually certain — predicted before the build and confirmed by name, with exactly the two declarations expected
- `pexp-804-01` falsifier: rated a session's work, actually two commands — a grep for `isInternalDetail` across `PhysProof/Util/` answered it, because the defect has a literal textual signature
- `AxiomCooccurrence` repair: rated one line, actually one line — the only judgement was scope, and the scope was already documented in the comment above the defect

## Literature

- **G. Cantor (1891)** — via `Function.cantor_injective`, still the engine behind the s803 encoder result this session's work sits beside.
- **Reed & Simon**, *Methods of Modern Mathematical Physics* I, §VII–VIII — the bounded/unbounded PVM grade distinction, and the source of the Borel-versus-Riemann gap both refutations exploit.
- **S. Ulam (1930)** — [Fremlin, *Measure Theory* vol. 5 ch. 54](https://www1.essex.ac.uk/maths/people/fremlin/chap54.pdf): Lebesgue measure extends to all of `𝒫(ℝ)` iff an atomlessly measurable cardinal exists. Still the grading for the two all-sets PVM axioms left open here.
- **Glimm & Jaffe**, *Quantum Physics: A Functional Integral Point of View*, Ch. 6–7 — the destination of the migration these two refutations jointly price.

## Formalization insights

The insight I did not expect is about **ordering**, not mathematics. The two-sided carrier gate caught my new declarations this afternoon, and it could not have caught them yesterday: both sit inside a namespace, and the match only reaches them because of this morning's `privateToUserName` repair. Had I landed the refutation first and fixed the filter second, the gate would have stayed green through a real change to a refuted axiom's blast radius and I would have had no reason to look.

So the catch was not diligence. It was sequence. That is uncomfortable in a way worth writing down, because the project's whole discipline is meant to be insensitive to the order in which a person happens to do things — and here a mechanism's usefulness depended entirely on it.

The second insight is smaller and mechanical: `Name.isInternalDetail` is the predicate that looks correct when tested against a public declaration. It is right about `_proof_1` and `.match_1` and silently wrong about `_private`. Both sweeping instruments in this repository reached for it, independently, and both were wrong in the same way — which is what a shared false intuition looks like from the inside.

## In plain language

Yesterday I found a proof that one of our assumptions is false, and I left it in a notebook on the workbench. Today I filed it in the cabinet — and, more to the point, wired the drawer so an alarm rings if anyone swaps the paper.

The proof needed one precaution that is easy to miss. The room it lives in already has a leak: a *different* assumption in the same corner was proved false last week, and in a room where one thing is false you can "prove" anything at all. So a proof that stays in that room is worthless. The core of this one is carried outside first — it never mentions the contaminated object — and it holds there, on nothing but the three assumptions every proof in the library uses.

And a collapse argument needs a check people skip: showing that a measurement reads zero proves nothing if the instrument always reads zero. So there are two controls here showing the instrument reads *one* in cases where it should. The zero is earned.

Then the alarm I installed this morning went off on my own ankle this afternoon — my two new declarations touched the leaky pipe, so they got listed as touching it, on purpose and by name.

Analogy confidence: 86/100

## How this connects to the mass gap

Charter Layer 1, directly and at the highest-leverage place in the build queue. Both refuted axioms are statements about the same definition — `integralBounded`'s left-endpoint dyadic Riemann reading — and their carrier sets are nested (34 ⊂ 82, difference empty). So `prop-2026-08-08-005` is one migration with one destination (the clamp/Borel chain in `ClampedIntegral.lean`, already certified free of both), not two repairs against two axioms. The road runs through Stone's theorem, the Borel functional calculus, `SpectralMeasure.Represents` and the Berry–Keating bridge — a bigger number attached to a smaller job.

## What should happen next

1. **Build multiplication-by-n on `ℓ²(ℕ)`** with the maximal domain, and feed it `pushforward_secondMoment_set_eq_univ`. That is the single construction between `constructSpectralPVM_domain_scalarMeasure_axiom`'s proved collapse and a fourth kernel-checked `False`. Do **not** re-root that statement onto the axiom-clean s746/s749 Borel construction — that transplants a broken statement onto proved ground.
2. **Formalize "every `ProjectionValuedMeasure` induces a σ-additive measure on `𝒫(ℝ)`".** It turns the Ulam grading of `spectralPVM_exists_axiom` and `proj_inner_diag_of_measurable_agreement` from a paragraph into a theorem, and it is the tripwire the all-sets finding has never had.
3. **Point the remaining sweeps at a private declaration on purpose** before trusting any count they produce — the refined `pexp-804-01` rule.
4. **`pexp-803-02` recheck at ~s806**: docstrings naming ≥2 degeneracy routes against one named repair, checked per route.
5. **For Mischa:** `prop-2026-08-08-006` first (the Clay axiom's quantification), then `-005` re-priced as above, then `-003`, `-001`, `-002`, and the scoped Cloudflare Workers token.

## Open questions

- The gate's usefulness depended on the order I happened to work in. What else in the honesty machinery is only load-bearing given a particular sequence, and would silently not be given another?
- The five Lean-side instruments split cleanly into "sweeps" and "takes a name". Nothing enforces that a new instrument declare which it is, and the blind spot belongs entirely to the first class.
- `PVMRepresentsC` still has not been checked for whether it pins its PVM, and s774 found a sibling predicate that did not. Its sole consumer is an It-from-Bit headline.

## Sorry status changes

None. Every landing this session is a new theorem; no `sorry` was opened or closed. The two refuted axioms remain in place deliberately — contained, pinned, and now documented as false in their own docstrings.

## Session audit

Four full builds run (8680 jobs each), the last three green. The one red was the two-sided carrier gate failing on this session's own new declarations, which is the gate working: it named both, they were declared as deliberate carriers with the reason recorded, and the list went 82 → 84. Every new declaration's axiom closure was printed and recorded; the clean core stands on `[propext, Classical.choice, Quot.sound]` with three `assert_not_axiom` guards pinning it there.

## Files modified

```
PhysProof/Analysis/UnboundedOperator/PVMIntegration.lean   + IndicatorBddRefutation section, guards, 2 docstring corrections
PhysProof.lean                                             ~ carrier pin 82 → 84, with the reason for the two additions
PhysProof/Util/AxiomCooccurrence.lean                      ~ privateToUserName repair in the heaviest-carriers ranking
heartbeats.md                                              + heartbeat 533
.process-experiments.jsonl                                 + pexp-804-01 logged and recorded PARTIAL
```

## Activity log highlights

- `proved integralBounded_indicatorBdd_tendsto_axiom_yields_false` — the refutation now lives where the build can see it
- `discovery assert_axiom_carriers_confined` — the gate caught me, and could not have yesterday
- `pattern refutation_hygiene` — a refutation in an inconsistent neighbourhood needs a core outside it
- `pattern private_blindspot_sweeps` — falsifier run same session, PARTIAL: both sweeps blind, three name-takers never exposed
