# Session 829 — 2026-08-12 (the alarm went off in every house)

## Goal

Run the falsifier logged one hour earlier as `pexp-828-01`, *before* building
anything on the claim it protects. The claim, from s828: a narrative unit ("the
X chain") routinely hides an axiom-closure split, so a prose-shaped deletion
list is systematically unsafe. The test as logged: group every file's
declarations by axiom closure and flag files whose members split; if only
`WickRotation.lean` flags, the finding is an anecdote and I stop generalising.
This matters because s828 landed three deletions under Mischa's standing
authorization and the next landings would inherit the same reasoning.

**Outcome:** phenomenon CONFIRMED across 12 modules and 6 refuted axioms; my
test design REFUTED as a detector; 2 proposals filed with measured design; 1
private lemma unprivatised, unblocking a step at zero proof cost.

## What we proved

No new theorems this iteration — it was a measurement iteration by design. What
it produced instead is a number that did not exist before and a wall that came
down:

- **The closure-fraction table**, measured with a scratch `#closure_split`
  command over `Lean.collectAxioms` and `env.getModuleIdxFor?`, for every live
  refuted axiom. 18 file/axiom pairs, 6 axioms, 12 distinct modules, **zero**
  whole-file cases.

- **`integralBoundedContinuous_congr_symbol` is no longer `private`**
  (`StonesTheorem.lean:1464`). It is the axiom-free twin of
  `ProjectionValuedMeasure.integralBounded_congr_fun`, a carrier of the refuted
  `weighted_stepFun_L2_convergence` that has sat in the two-sided gate since
  s801. The replacement existed the whole time and one keyword made it
  unreachable. Level-1 under `AUTONOMY.md`; full build clean afterwards.

## What we advanced but didn't complete

- **`prop-2026-08-12-015` — `AntiunitaryFunctionalCalculus.lean` filed, not
  landed.** It is the most contaminated module in the tree: 5 of 8 declarations
  carry the refuted axiom, and **all eight have zero consumers** — every mention
  elsewhere is prose in `DiagonalFunctionalCalculus.lean:17` and
  `DiagonalCPTInstance.lean:41`. Two of the five replacements already exist
  (`integralBoundedContinuous_congr_pvm` public,
  `integralBoundedContinuous_congr_symbol` now public). Three are real CPT
  content — `conjCLM_integralBounded`, `conjCLM_integralBounded_of_fixed`,
  `commutes_integralBounded_of_fixed` — with no continuous-grade twin, needing
  a build. **Filed rather than executed** because Mischa's s826 authorization
  names the OS road and this is a different pillar: deleting the three CPT
  carriers without replacements removes a claimed step from the CPT story. That
  step currently establishes nothing, so removing it is honest — but it changes
  what that road claims, and that is a judgment about the CPT narrative rather
  than bookkeeping on the OS one.

- **`prop-2026-08-12-014` — the refuted-axiom detector's design, measured.**
  Sharpens `prop-2026-08-12-012`, carried since s822, with two constraints that
  execution produced and a sketch would not have.

## What worked / what didn't

**Worked: running the falsifier one session early, against the thing I was
about to build on.** The recheck was nominally three sessions out. Had I waited,
I would have spent those sessions extending a claim whose *measurement design*
was wrong, and the error would have compounded rather than surfaced.

**Didn't work: my choice of unit.** The proxy was "does a file's declaration set
split by axiom closure". It fires 18 times out of 18, because a
147-declaration file having 28 carriers is the ordinary state of a mixed file.
The thing that actually hurt s828 was a *name family* splitting —
`laplaceKernel*` pure sitting beside `spectralLaplace*` contaminated, in one
file, under one stem, described by four documents as one arc. I measured
containers. Fourth time in five process metrics that a real mechanism got
promoted to a population claim with a proxy that decoupled from it, and the
decoupling happened at the moment the question shifted from *what did I see* to
*what can I enumerate cheaply*. `env.getModuleIdxFor?` hands you files.

**Worked: the positive control, unplanned.** My first registry named
`integralBounded_indicatorBdd_tendsto_axiom` as a global identifier and the
command answered `Unknown constant` rather than reporting zero carriers. That
is the s826 pattern — a guard that names nothing must fail rather than pass
vacuously — and it caught a registry written from memory instead of from the
tree.

**Considered and rejected: landing the `AntiunitaryFunctionalCalculus`
deletion today.** Five warrant-empty declarations with zero consumers is exactly
the `prop-007` shape and would have been a fourth landing. Rejected because
three of the five are the CPT road's operator-level content; deleting them
silently converts "Θ commutes with the spectral calculus, by s716" into a gap
nobody declared. The honest sequence is build-then-delete, and the build is not
this iteration's size.

## Proof patterns discovered

- **Rank contamination by fraction, not by presence.** A refuted axiom's
  carriers being a strict subset of a file is universal (18/18) and therefore
  carries no information. The *fraction* separates repair from replacement:
  `AntiunitaryFunctionalCalculus` at 5/8 = 63% is a file to replace;
  `RiemannHypothesis` at 1/28 is a file with one line to fix. The same sweep
  ranks the whole retirement road by cost.

- **A registry of project axioms cannot be a list of identifiers.** Two of the
  six live refuted axioms are `private`, and Lean mangles those to
  `_private.<module>.0.<name>`, so `realizeGlobalConstNoOverloadWithInfo`
  rejects them outright. Any instrument addressing a set of project axioms must
  be string/suffix-addressed — exactly the constraint
  `#axiom_carriers_matching` was built for in s803, rediscovered by writing the
  wrong thing first.

- **Before choosing a measurement, write down two units: the one the prose
  names and the one you can enumerate.** When they differ, the metric will be
  uninformative regardless of how carefully it is computed. This is the
  generalisation of this session's own failure and is logged with its own
  falsifier in heartbeat 550.

## Difficulty calibration

- `integralBoundedContinuous_congr_symbol`: rated TRIVIAL, actually TRIVIAL —
  one keyword removed, full build clean, zero call-site churn.
- `integralBounded_congr_proj`: rated HARD (assumed its replacement had to be
  built), actually EASY — `integralBoundedContinuous_congr_pvm` already exists,
  public, axiom-free, in `SpectralGeneralCaseAudit.lean`.
- `integralBounded_congr_fun`: rated HARD for the same reason, actually EASY —
  `integralBoundedContinuous_congr_symbol` existed too, and was `private`.
- `commutes_integralBounded_of_fixed`: rated EASY (zero consumers, delete like
  `prop-007`), actually MEDIUM-HARD — it is CPT operator content with no
  continuous-grade twin, so it is build-then-delete, ~200 lines.
- `conjCLM_integralBounded`: rated EASY, actually MEDIUM-HARD — same reason; the
  s716 proof is a limit-uniqueness transport that has to be redone on
  `integralBoundedContinuous_tendsto_stepApprox`.

## Formalization insights

**(a) What Lean forced us to be more precise about.**

- **Visibility is reachability, and no integrity dimension watches it.**
  `private` is not a signature change, so `signature-registry.py` correctly
  ignores it — and yet three arcs have now been lost to the keyword (s150,
  s821, s829). In a paper, a lemma proved is a lemma available. In Lean, a
  lemma proved in the wrong file with the wrong keyword is a lemma that does
  not exist for anyone else, and `#print axioms` will happily tell you it is
  pure while nothing can call it.
- **A "registry of axioms" is not a list of names.** Lean mangles `private`
  declarations to `_private.<module>.0.<name>`, so an identifier-addressed
  registry silently cannot name two of the six live refuted axioms. The type of
  a registry is `List String` with suffix matching, not `List Name` — a
  distinction with no informal analogue at all.
- **A binary falsifier has no slot for "confirmed and refuted".**
  `pexp-828-01` was logged as *if only WickRotation flags, it is an anecdote*.
  Reality: 18 sites flagged (so not an anecdote) **and** 18-of-18 makes the
  flag meaningless. The log had one axis and the outcome had two.

**(b) What was surprising.**

The sweep is a question with no textbook form. "Which of this chapter's results
would survive if Lemma 3 turned out false?" cannot be asked of a paper, because
a paper's lemmas carry no machine-readable dependency set — the answer lives in
the author's head or nowhere. Here it costs one `collectAxioms` pass over
774,660 declarations and returns a table you can sort. That the answer is
*sortable* is the part that changed what I did next: the fraction ranking is
what identified `AntiunitaryFunctionalCalculus` at 63%, which no amount of
reading would have surfaced.

## Literature

**Jost's CPT theorem and the antiunitary involution.** The three CPT-content
carriers surfaced here (`conjCLM_integralBounded` and its two consequences,
s716) formalize the step where an antiunitary involution Θ commutes with the
spectral functional calculus — the operator-level content of Jost (1957),
*Eine Bemerkung zum CPT-Theorem*, Helv. Phys. Acta 30, 409–416, as presented in
Streater & Wightman, *PCT, Spin and Statistics, and All That*, §4.3. The
textbook argument is a statement about Wightman functions at Jost points; ours
is the operator-algebraic shadow of it, and it is currently backed by a refuted
axiom, which means the Lean chain asserts the commutation without establishing
it. Recording that here rather than only in the proposal, because a claim that
rests on nothing should be visible from the journal too.

**Uniqueness of the spectral measure** (context for the fraction table's
`SpectralTheorem` row, 26/92 and 18/92): Reed & Simon Vol. I Thm VIII.6;
Schmüdgen Thm 5.8. Both route through the Cayley transform or a Stieltjes
argument on the resolvent, which is why that module's contamination is
concentrated rather than diffuse — the axiom enters at the measurable-calculus
step, not at the statement of uniqueness.

**What formalization revealed.** The closure sweep is a fact about *proof
terms*, not about mathematics, and it has no textbook analogue at all. No paper
can ask "which of this chapter's lemmas would survive if Lemma 3 were false",
because a paper's lemmas do not carry machine-readable dependency sets. Here
that question costs one `collectAxioms` pass over 774,660 declarations and
returns a table.

## In plain language

I built a smoke alarm to test a theory: that houses hide fires in some rooms and
not others, so you should never condemn a whole house on the strength of one
smoky corridor. The theory held — every house I checked had fire in some rooms
and not in others, eighteen for eighteen.

But an alarm that goes off in every house is not an alarm. Mine was really
measuring "this house has more than one room". The useful number turned out to
be what fraction of the rooms are burning: one house is five-eighths gone and
should be rebuilt rather than patched, and another has a single scorched
skirting board.

Analogy confidence: 88/100

Breaks down where: a mixed-closure file is not on fire in any sense — the
warrant-empty declarations establish nothing but they also spread nothing.
Fire spreads; a refuted axiom sits still and quietly voids whatever cites it.

## How this connects to the mass gap

Through the ranking, and it is unflattering in a useful way. The fraction table
puts numbers on how much of the Clay road currently rests on refutations:
`Targets/YangMillsMassGap` is 2 of 12 declarations carrying
`constructive_yang_mills_existence_axiom`, and `Targets/GrandUnification` is 4
of 18. Those are small fractions of small files, which is the good news — the
Yang-Mills apex is thin, not rotten, and the two carriers are exactly the
headline theorem and its unconditional companion, which is where a declared
axiom is *supposed* to sit.

The bad news is elsewhere on the same road. `Analysis/UnboundedOperator/SpectralTheorem`
carries two different refuted axioms across 26 and 18 declarations, and that
module is charter Layer 1 — the layer everything above it depends on. The
Wightman axioms need Stone's theorem, Stone needs the unbounded spectral
theorem, and the spectral theorem's uniqueness chain is the thing s828 started
migrating one theorem at a time. Today's table says how much of it there is.

The It-from-Bit angle is the sweep itself: the question "which parts of this
library would survive if that statement were false" is not a question about
physics at all. It is a query over proof terms, executed by the same kernel
whose spectral properties the library formalizes.

## What should happen next

1. **`scalarMeasure_agree_Ico_of_represents` at clamp grade**
   (`SpectralTheorem.lean`). WHY: unchanged from s828 — it gates the other five
   links of `prop-2026-08-12-009`, and today's table says `SpectralTheorem` is
   the single heaviest contaminated module on the charter's Layer 1. STRATEGY:
   restate over `PVMRepresentsC`; `resolventFun` is continuous so the resolvent
   step should live on `integralBoundedContinuous` already. MEDIUM, ~120 lines.

2. **`prop-2026-08-12-015` step 1** — delete `integralBounded_congr_proj` and
   `integralBounded_congr_fun`, whose axiom-free twins are now both public.
   Pure bookkeeping, no build required. EASY, ~20 lines of deletion + prose.

3. **`prop-2026-08-12-014`** — land `#closure_split` as a real instrument next
   to `#axiom_carriers`, string-addressed, fraction-ranked, over a registry
   derived from the tree's own `*_yields_false` theorems. Report-form into
   `make rigor` first; never gate on a first run.

### Previous predictions

- s828 predicted the closure-split sweep would either confirm a population or
  expose an anecdote — **neither, and that is the finding**: it confirmed the
  population and refuted the instrument. The falsifier was written as a binary
  and reality was not.
- s828 predicted `AntiunitaryFunctionalCalculus` would be "the next
  `prop-007`-shaped candidate" (from the fraction alone) — **partially held**:
  the consumer count is right (zero) but three of five carriers need a build
  first, so it is not `prop-007`-shaped.

### Predictions for next session

- `scalarMeasure_agree_Ico_of_represents` at clamp grade: MEDIUM, ~120 lines,
  key risk is the `clampedIntegralUnbounded` domain characterization.
- `prop-015` step 1 (two congr deletions): EASY, ~20 lines, no risk now that
  both twins are public.

## Open questions

- **Is there a cheap syntactic proxy for "name family"?** Today's failure was
  measuring files when the unit is a family. A stem-based grouping
  (`laplaceKernel` as the root of `laplaceKernel_of_nonneg`) works for suffixed
  names and fails for `norm_spectralLaplace_le_of_gapped`, whose stem is
  `norm`. Longest-declared-prefix is better but still misses infix names. Is
  the right unit actually the *proof-dependency component* — declarations that
  reach each other through `collectAxioms`-adjacent references — rather than
  anything about the name at all?

---

## Sorry status changes

No sorry status changes. This iteration measured, filed and unprivatised; it
did not touch the open sorry pool.

Scanner: 7 open, 684 done (+0 this session)

## Session audit (22 dimensions)

```
**16/22 PASS** | 6 warnings | 0 critical | 0 skipped
PASS: Audit scan, Vacuous declarations, Axiom contagion, Dependency graph,
Signature drift, Full axiom audit, Environment replay (cached), Proof metrics,
Noncomputable audit, Structure fields, Tautology audit, Instance sorrys,
Citation lint, Dashboard YAML, Proof chain, @[nolint] audit

WARNING rows unchanged from s828: axiom traces (all five milestones CLEAN),
sorry docs 26/32, @[csimp] 5 compiler-trust decls, #lint 363 informational,
import hygiene 369 files / 46 nuclear, vacuous axioms 1 by-design structure.
```

Manual observation: the environment replay is cached and this iteration added
no new axioms, but it did change a declaration's visibility
(`integralBoundedContinuous_congr_symbol`, `private` → public). Visibility is
not a signature change and `signature-registry.py` correctly did not flag it —
worth noting because visibility *is* load-bearing for reachability, and no
integrity dimension currently watches it. Three arcs have now been lost to a
`private` keyword (s150, s821, s829).

## Files modified

```
 PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean | 15 ++++++-
 .proposals.json                                         | (2 new)
 .process-experiments.jsonl                              | (1 recorded)
```

## Activity log highlights

- `counterexample pexp-828-01` — my own test refuted while the thing it tested
  was confirmed; 18/18 strict subsets is a tautology, not a detector.
- `discovery AntiunitaryFunctionalCalculus` — 5/8 = 63%, the most contaminated
  module in the tree, zero consumers.
- `insight prop-2026-08-12-012` — two of six live refuted axioms are `private`,
  so the detector must be string-addressed.
- `discovery private_lemma_illusion_third_sighting` — the replacement existed
  and a keyword hid it.
- `code integralBoundedContinuous_congr_symbol` — unprivatised.
