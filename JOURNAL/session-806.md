# Session 806 — 2026-08-11

## Goal

One item, top of the next-list two sessions running and deferred both times:
turn `constructSpectralPVM_domain_scalarMeasure_axiom`'s proved collapse into a
fourth kernel-checked `False`. The s803 fleet had established the collapse in a
scratch file and priced the remainder at "one named construction".

**Outcome:** the collapse is in the tree, axiom-free and guarded — and the price
was wrong. It is **two** ingredients, not one, and the second is the cheaper of
the pair. Both are now named in the file at the place a reader looks for them,
rather than in a scratch file on tmpfs.

## What we proved

- **`pushforward_secondMoment_set_eq_univ`** — for *every* projection-valued measure, the integer-grid second-moment set the axiom uses as its right-hand side is all of `H`. That set is what the axiom claims characterises `D(T)`, so the axiom carries no information about the domain at all
- **`psi_abs_lt_one`** — `ψ(t) = t/√(1+t²)` lands strictly inside `(-1,1)`, which is the whole mechanism: the pushforward can only charge two of the integer bands
- **`preimage_band_empty`** — every band `[k, k+1)` with `k ∉ {-1, 0}` has empty ψ-preimage, so its term is the zero projection; `k = 0` dies on its own `k²` coefficient and `k = -1` does not depend on `n`
- All three print `[propext, Classical.choice, Quot.sound]` and carry `assert_no_sorry` guards

## What we advanced but didn't complete

- **The axiom is NOT proved false, and the section says so twice.** What is proved is that its right-hand side is `Set.univ`; the step from there to `False` needs the two ingredients below, and neither is in hand.
- **Ingredient 1 — the reduction of `constructSpectralPVM T hsa` to the ψ-pushforward.** The s803 audit recorded this as *definitional*. It is not free: stating the composite and closing it by `exact` hits a `whnf` heartbeat timeout, measured today. Whether a larger `maxRecDepth`, a `simp` lemma, or nothing at all closes it is genuinely open.
- **Ingredient 2 — a self-adjoint operator with proper domain.** Closer than ingredient 1. `diagOpMax_isSelfAdjoint` is already proved for *every* `lam`, and `maxDomain lam = {x ∈ ℓ² | (lam·x) ∈ ℓ²}`; for `lam k = k` the witness is `x k = 1/(k+1)`, square-summable while `‖k/(k+1)‖² → 1 ≠ 0`. Three lines on paper. I did not find the `Memℓp` API route and `exact?` failed on the characterisation `Memℓp f 2 → Summable (fun k => ‖f k‖ ^ (2:ℝ))`.

## What worked / what didn't

- **Working the deferred item instead of deferring it a third time.** It had been top of the list since s804 and would have stayed there; attacking it is what surfaced that the remaining price was mis-stated, which is worth more than the third deferral would have been
- **Refusing to inherit "definitionally" from an audit.** The s803 synthesis said `constructSpectralPVM` is definitionally the ψ-pushforward. Trying it produced a heartbeat timeout — so the word was doing work nobody had checked, which is the exact class this arc has been auditing all week, found this time in a report I relayed myself
- **Discovering `constructSpectralPVM` is `private`.** The composite statement can only be made inside `SpectralTheorem.lean`, so the agent's probe *could not* have caught ingredient 1 no matter how careful it was. A scratch-file audit has a visibility ceiling, and this is the second time this week that `private` has been the thing hiding a fact
- **What did not work: the `Memℓp` route.** `exact?` found nothing for the summability characterisation at `p = 2`, and I stopped rather than guess at an API in context I did not have. Naming the gap beats a half-proof with a plausible shape
- **What did not work: assuming the collapse lemma would transplant unchanged.** It did — but only because I checked its axiom closure in-tree after landing rather than trusting the probe's own `#print axioms`, which had been run against a different olean generation

## Proof patterns discovered

- **A squeezing map makes an integer grid collapse to two cells.** Any pushforward along a map into `(-1,1)` annihilates every integer band but two, and one of those two is killed by a `k²` coefficient. Wherever an integer-grid sum meets a bounded-transform pushforward, expect the sum to be constant — this is the third distinct place the integer grid has been the defect on this road
- **"Definitionally" is a claim about elaboration cost, not just about equality.** Two terms can be definitionally equal and still not close by `exact`, because `whnf` runs out of heartbeats first. An audit that writes "definitional" without elaborating the composite has recorded a hypothesis
- **`private` bounds what an external audit can even state.** A probe in a scratch file cannot form a proposition about a private constant, so any finding of the shape "X reduces to Y" is unreachable from outside the declaring module. Audits of private surfaces need in-file probes, and the s803 private-name blind spot in `#axiom_carriers` was the same fact one layer down

## Difficulty calibration

- `pushforward_secondMoment_set_eq_univ`: rated free (transplant a working probe), actually free — it compiled unchanged and its axiom closure held in-tree
- the composite `axiom + collapse → False`: rated one `rw` plus one `exact`, actually **not achieved** — `whnf` heartbeat timeout, and the underlying reduction is now an open question rather than a step
- `maxDomain (fun k => (k:ℝ)) ≠ ⊤`: rated three lines, actually unknown — the mathematics is three lines and the Mathlib route was not found, which is a different kind of hard than I predicted
- `diagOpMax_isSelfAdjoint`: rated a blocker to build, actually already proved in `DiagonalOperatorSpectrum.lean` for every `lam` — the session's one pleasant surprise, found by grepping before writing

## Literature

- **M. Reed & B. Simon (1980)**, *Methods of Modern Mathematical Physics I: Functional Analysis*, rev. ed., Academic Press. ISBN 0-12-585050-6. Thm VIII.4 is the energy identity this axiom is a transcription of — and the reason the *intended* statement is true even though the stated one is empty. §VIII.3 carries the bounded transform `B = T(I+T²)^{-1/2}`, whose defining map is exactly the ψ that squeezes `ℝ` into `(-1,1)` and makes the integer grid collapse.
- **K. Schmüdgen (2012)**, *Unbounded Self-adjoint Operators on Hilbert Space*, Graduate Texts in Mathematics 265, Springer. [doi:10.1007/978-94-007-4753-1](https://doi.org/10.1007/978-94-007-4753-1). Thm 5.8 is the second-moment characterisation of `D(T)` the axiom's own docstring cites.
- **J. von Neumann (1932)**, *Mathematische Grundlagen der Quantenmechanik*, Springer — the origin of the maximal-domain convention that `maxDomain lam = {x ∈ ℓ² | (lam·x) ∈ ℓ²}` instantiates, and the reason `diagOpMax` is self-adjoint rather than merely symmetric.
- **M. Carneiro (2024)**, *Lean4Lean*, [arXiv:2403.14064](https://arxiv.org/abs/2403.14064) — not cited for the mathematics but for the elaboration point: `whnf` heartbeat limits are why "definitionally equal" and "closes by `exact`" are different claims, which is this session's methodological finding.

## Formalization insights

The instructive thing was ingredient 1. An audit wrote "definitionally", I relayed it, and the word survived two sessions and a hand-off before anyone typed the composite into Lean. When I did, it did not fail — it *timed out*, which is a third state I had not been carrying: not true, not false, too expensive to decide by the route attempted. A defeq claim has a cost as well as a truth value, and only one of those is visible from reading the definitions.

The second insight is about the shape of external audits. `constructSpectralPVM` is `private`, so no scratch file outside `SpectralTheorem.lean` can even state a proposition about it. That is a hard ceiling on what an audit run from probes can find, and it is exactly the same fact that made `#axiom_carriers` blind last week — private declarations are systematically under-audited here, not because anyone decided to skip them, but because the tools that look at them are the ones that cannot see them.

## In plain language

An assumption in the library claims to describe *which vectors an operator can act on*. It does that by adding up contributions from a row of bins labelled by whole numbers.

But the bins are filled through a squashing function that maps the entire number line into the stretch between −1 and 1. So only two bins can ever receive anything, one of those is multiplied by zero, and the other never changes as you widen the sum. The total is the same for every vector. The description describes nothing.

That much is now a theorem. What is *not* yet a theorem is the last step — "therefore the assumption is false" — which needs two more things: that the machine in the assumption really is the squashing one (surprisingly, the check for this ran out of time rather than answering), and one concrete operator that genuinely cannot act on everything. Both are written down in the file, with sizes.

Analogy confidence: 87/100

## How this connects to the mass gap

Charter Layer 1. This axiom sits in the spectral-theorem construction that the whole unbounded-operator road rests on, and it is the third defect found in the same place — after `weighted_stepFun_L2_convergence` and `integralBounded_indicatorBdd_tendsto_axiom`. All three share a mechanism: an **integer grid** used where a genuine measure-theoretic object was meant. That is now a pattern with three instances rather than a coincidence with two, and it is an argument for the clamp/Borel migration being structural rather than a cleanup.

## What should happen next

1. **Resolve ingredient 1** — is `constructSpectralPVM T hsa` reducible to the ψ-pushforward? Try `set_option maxRecDepth`, then a `simp`-lemma bridge, then accept it may not hold cheaply. The answer changes whether the fourth `False` is close or not.
2. **Close ingredient 2** — `maxDomain (fun k => (k:ℝ)) ≠ ⊤` with witness `x k = 1/(k+1)`. The obstacle is finding the right `Memℓp`/summability lemma, not the mathematics.
3. **`pexp-803-02` recheck** (was due ~s806, not run — say so rather than let it slide silently) and **`pexp-804-01`** (~s807).
4. **For Mischa:** `prop-2026-08-08-006`, then `-005` (116 carriers, two axioms, one migration), `-003`, `-001`, `-002`, `prop-2026-08-12-002`, and the Cloudflare Workers token.

## Open questions

- Three defects on this road now share the integer grid. Is there a fourth site using it that nobody has looked at?
- How much else of the private surface is under-audited for the structural reason found today — that external probes cannot state propositions about it?

## Sorry status changes

None. Three new theorems, no `sorry` opened or closed, and the axiom left in place because it is not yet shown false.

## Session audit

Module build clean (2885 jobs) twice, then a full-tree build. All three new declarations' axiom closures verified in-tree at `[propext, Classical.choice, Quot.sound]`, with `assert_no_sorry` guards on each.

## Files modified

```
PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean   + SecondMomentCollapse section (3 theorems, 3 guards) and the two named gaps
```

## Activity log highlights

- `proved pushforward_secondMoment_set_eq_univ` — the right-hand side is `Set.univ` for every PVM
- `stuck constructSpectralPVM_domain_scalarMeasure_axiom` — two named ingredients short, both recorded with sizes
