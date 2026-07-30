# Session 769 — No general test: the side-by-side claim lands

**Date:** 2026-07-30 · **Mode:** loop iteration · **Regime:** PROOF ·
**Commit:** `e52fc6a7b`.

## Goal

The briefing partition, run verbatim: all three gating proposals checked
(23-002, 27-001, 29-004 — still OPEN), so the primary is the CMCB queue's
next named item — `cogarch_bisim_undecidable`, s763's "shape derived, not
attempted" — executed under the pexp-763 probe-first discipline the same
briefing demanded as the regression's structural answer.

## What we proved

**`Foundations/Cognition/BisimUndecidable.lean` — new module (811 jobs),
zero axioms, zero sorrys:**

- `ADLProgram := Nat.Partrec.Code`; `Bisimilar a b := a.eval = b.eval`
  (+ refl/symm/trans) — the code-level model of behavioral equivalence.
- **`cogarch_bisim_undecidable (a₀) : ¬ComputablePred (Bisimilar · a₀)`** —
  Rice's theorem (Mathlib `rice₂`) on the extensional class
  `{c | c.eval = a₀.eval}`: nonempty at `a₀`, non-universal via
  `const 0`/`const 1` at input 0.
- **`architectural_reduction_no_general_test`** — the positive phrasing: no
  total computable classifier `f` satisfies `Bisimilar a a₀ ↔ f a = true`.

Scope honest in-module: unconditional at the model level; application to
CogArch-ADL rides Romero's *cited, not proved* Turing-completeness claim.
This is the s763 side-by-side finding neither CMCB paper states.

## What we advanced but didn't complete

Supersession + pushforward repair: all three gating proposals verified still
open (thirteenth session of withholding). One stale briefing line
(s764 leftovers offered as housekeeping) resolved by looking — the
PHASE_NARRATIVES entries and 34 PLAIN SVGs were completed in `07c669491`;
calibration event emitted rather than work redone.

## What worked / what didn't

**Worked — the probe discipline answering its own regression.** The core
theorem was proved COMPLETE in a scratchpad file (never touching the repo)
before any integration: the scratch pass pinned `rice₂`'s exact dichotomy
shape and the `Part.some` extraction. Integration then cost exactly one
wasted attempt — a missing `Mathlib.Util.AssertNoSorry` import, because a
Mathlib-only closure doesn't carry the project's assert commands. Compare
s766's four round-trips: the discipline priced itself within two sessions.

**Didn't.** The probe's final line used `norm_num` outside its import
closure — even scratch files teach import hygiene.

## Proof patterns discovered

- **`rice₂` as the bisimilarity hammer**: any extensional equivalence-to-
  fixed-target predicate over `Nat.Partrec.Code` dies to the same three-step
  (extensionality by rewrite, nonempty at the target, non-universal via two
  constants disagreeing at a point). Reusable for any future "no general
  equivalence test" claim.
- **Project-command imports are part of a file's closure design**: a module
  built Mathlib-only must import `Mathlib.Util.AssertNoSorry` explicitly to
  carry its own certificates.

## Difficulty calibration

s763 priced it "shape derived, not attempted"; actual: probe 20 minutes
(one tactic-name fix), integration one import fix, ~150 lines total with
docstrings. Correctly priced as buildable; the probe converted the one real
unknown into a signature printout instead of a failed integration.

## Literature

Rice (1953), Romero (2020), Kralik et al. (2018) — the first newly cited
in-repo (Trans. AMS 74, DOI in the `@dashboard` block); the CMCB pair reused
from the s763 vetted menu. Mathlib's `Computability.Halting` credited as the
mechanized source.

## Formalization insights

`ComputablePred.computable_iff` made the positive phrasing nearly free: a
hypothetical total classifier assembles directly into a `ComputablePred`
witness via `funext` + `by_cases`, so "no general test" is a two-step
corollary of the Rice core rather than a separate argument.

**pushforwardPVM ledger line:** still wrong, nineteenth session by the s762
count; repair held under prop-2026-07-29-004 (unchanged reason: the rename
ripples through the two-name unification that proposal owns).

## In plain language

Two sealed machines, one question: "do these behave identically on every
input, forever?" We proved no testing program can answer that question in
general — not because testing is expensive, but because a perfect tester
cannot exist, the same way no list can contain every list. So a science of
minds that hopes to certify "these two architectures have converged" by
watching behavior can spot-check forever but can never possess a
certificate. **Confidence: 87.** The machine picture suggests finite
observation; the theorem is about all inputs and ideal unbounded programs,
and "cannot exist" is Church-Turing-relative.

## How this connects to the mass gap

Same lineage as the spectral-gap undecidability wing (Cubitt-Perez-Garcia-
Wolf, `Targets/SpectralGapUndecidability`): a decision-problem boundary
drawn so the pillar's positive claims sit visibly on the decidable side.
Here the boundary is drawn for the AWARENESS anchor's cognitive-architecture
corpus: convergence claims about architectures are spot-checkable, not
certifiable — which is precisely the epistemic status the honest-count
framework already assigns to benchmark validation.

## What should happen next

1. Mischa: the three proposals (23-002, 27-001, 29-004) — everything
   ceremonial queues behind them.
2. CMCB queue's remaining named item: Sigma's appraisal-as-surprisal.
3. Wall rotation unchanged.

## Open questions

- Does the Π₂-hardness refinement (equivalence is Π₂-complete, not merely
  undecidable) earn its keep here, or is that speculative family-building
  without a consumer? Held under the one-consumer rule.

## Sorry status changes

None. Open 7 · permanent 26 unchanged; the module adds theorems only.

## Session audit (22 dimensions)

Probe file: scratchpad-only, never entered the tree (pexp-755 clean by
construction). Module build clean (811 jobs); full tree build detached at
close (`.build-769.log`, verified before cycling). Node 364; scan clean.
Proposals checked by queue state. One stale briefing line resolved by
calibration event, not rework.

## Files modified

`e52fc6a7b`: `BisimUndecidable.lean` (new), `PhysProof.lean`,
`.sorry-db`/`.references-db`. Plus this journal, `session-769{,.mobile}.svg`,
heartbeat 493.

## Activity log highlights

calibration (stale leftovers line — resolved by looking) · milestone (bisim
undecidability lands; probed-before-integrated) · heartbeat 493 ("the probe
answers its own regression") · pushforwardPVM counter kept alive.
