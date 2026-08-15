# Session 842 — 2026-08-15

## Goal

Iterations B + C of the Mischa-directed objectivity arc (plan:
`~/.claude/plans/how-do-we-use-scalable-meerkat.md`; iteration A = s841's
Objectivity Bound). B: the discrete causal-set twin (`CausalRecords.lean`)
and the compiled emergence chain to Jacobson (`EmergenceChain.lean`). C: the
V0.1 draft of the tenth companion paper, *Objectivity Costs Geometry*.

**Outcome:** B landed genuine — 7 new theorems + 2 structures + 3 instances
across two modules, both green (`8343` jobs; full tree `8685/8685`, all
linting passed), 7 `assert_no_sorry` + 6 `assert_pure_kernel` passing, zero
new axioms/sorrys. C drafted (`Papers/objectivity-geometry/index.html`,
V0.1, local-only; route/glossary registration deferred by design).

## What we proved

`PhysProof/Foundations/QuantumDarwinism/CausalRecords.lean` (~200 lines):

- `HoldsRecordOf s e := e ≤ s` — the modeling definition (records require
  causal contact), stated openly as a definition, with a decidability
  instance.
- `records_in_causalFuture` — record-holders are members of
  `causalFuture e`.
- **`recordHolders_card_le_causalFuture_card`** — any set of record-holding
  sites injects into the causal future: |holders| ≤ |causalFuture e|. The
  discrete twin of s841's Bekenstein cap (order-theoretic budget instead of
  4πRE). The antichain condition is deliberately NOT a hypothesis here —
  it would be cosmetic (the unused-hyp detector's exact target class);
  it earns its keep in:
- **`spacelike_records_strict_common_cause`** — two INCOMPARABLE
  (spacelike) record-holders of e force e STRICTLY below both; the
  incomparability hypotheses do real work (they upgrade ≤ to <: were
  e = s, the record e ≤ t would read s ≤ t against spacelikeness).
  Reichenbach's common-cause principle as causal-set order theory.
- Probe: the four-point diamond `Fin 2 × Fin 2` (product order;
  `Prod.instLocallyFiniteOrder` verified at Mathlib
  `Order/Interval/Finset/Defs.lean:834`) — a new `CausalSet` instance +
  decidable-≤ instance, every hypothesis of both theorems discharged by
  `decide`.

`PhysProof/Foundations/QuantumDarwinism/EmergenceChain.lean` (~230 lines):

- `ClassicalityToGravityChain` — bundles a `QDarwinismSetup` with
  `HasQuantumDarwinism` (the repo's formal objectivity) + `JacobsonData` +
  `ClausiusOnAllHorizons`. The `hClausius` field is the honest seam: the
  open middle of the emergence road held as an INPUT, with the adjacent
  in-repo honest axiom (`VerlindeEntropicGravityHolds.placeholder`) cited.
- `chain_has_objectivity` (self-flagged projection),
  **`chain_yields_einstein`** (routes into the sorry-free
  `jacobson_einstein_from_thermodynamics`), `classicality_and_gravity`
  (both ends as one citable declaration — a composition and exactly that,
  per the non-claims block).
- Probe: `flatChainProbe` — flat vacuum (`zeroForm` Ricci/stress, G = 1,
  Clausius trivially) + the s841 GHZ objectivity witness: the chain type
  is inhabited by real data.

Iteration C: `Papers/objectivity-geometry/index.html` V0.1 — abstract, the
graded theorem table, the inequality chain with named premises, the
first-witness story (satisfiable-vs-realizable), five non-claims, the
experimental anchors with the fabrication-refusal note, the physical
reading, and the V1.0 queue (figures, route registration, literature sweep,
sharp-constant question). Local draft only; arXiv/announce remain level-4
Mischa-gated.

## What we advanced but didn't complete

- Paper polish iteration: hand-authored SVG figures, dashboard route +
  `KNOWN_PAPER_*` + glossary registration (deferred deliberately — no
  rushed template-literal edits; `memory/feedback_dashboard.md` class of
  breakage), V1.0 literature sweep.
- The sharp-constant question (is the factor 2 tight for δ-sufficient
  fragments?) — natural iteration-D candidate, noted in the paper's
  version queue.
- `pexp-838-01` remains unrecorded (still can't operationalize the metric
  from the ledger line alone; carried forward).

## What worked / what didn't

- **Worked: pre-drafting against surveyed APIs.** Both B modules were
  written against the gravity-anchor survey's verbatim signatures while
  the s841 cycle published; CausalRecords needed only instance plumbing
  (below), EmergenceChain compiled with a single style-lint fix
  (`show` → `change` for a goal-changing conversion).
- **Didn't (2 cycles): instance availability assumptions.** `CausalSet`
  has NO instances anywhere in the tree (same witness-gap pattern as
  `QDarwinismSetup` before s841!) — the probe needed a declared
  `instance : CausalSet (Fin 2 × Fin 2)` plus a `DecidableLE` transport,
  and `decide` needed a `Decidable (HoldsRecordOf ..)` instance through
  the definition. s841's calibration prediction ("CausalRecords lands in
  ≤ 2 cycles — no coercions") — actual 3 cycles; the misses were
  INSTANCES, not coercions, but the "concrete witnesses are the expensive
  half" reading held again.

## Proof patterns discovered

- **Instance-transport for definitional predicates**: a `def P := e ≤ s`
  breaks `decide` until `instance : Decidable (P ..) :=
  inferInstanceAs (Decidable (e ≤ s))` transports decidability through
  the definition. Ten seconds to write, two build cycles to discover
  missing. Pair with the s841 lesson: every new probe touches raw
  instance territory.
- The `{ countable := inferInstance }` structure-literal idiom fills an
  `extends`-class instance whose parents all synthesize.

## Difficulty calibration

- `CausalRecords` rated easy: held (3 quick cycles, all instance
  plumbing). `EmergenceChain` rated easy: held (1 cycle + style lint).
- Prediction for the polish iteration: dashboard route registration is
  the riskiest remaining step of the arc (template-literal country);
  budget a smoke-test cycle.

## Literature

- Bombelli, Lee, Meyer & Sorkin, "Space-time as a causal set," PRL 59,
  521 (1987) — the causal-set substrate.
- Reichenbach, *The Direction of Time* (1956) — the common-cause
  principle the spacelike-records theorem discretizes.
- Jacobson, "Thermodynamics of spacetime: the Einstein equation of
  state," PRL 75, 1260 (1995) — the chain's gravity end.
- Verlinde, JHEP 04 (2011) 029; Padmanabhan, Rep. Prog. Phys. 73 (2010)
  046901 — the entropic-gravity program adjacent to the chain's open
  middle.
- Zurek, Nature Physics 5, 181 (2009) — objectivity as redundancy.

## Formalization insights

- The witness-gap pattern from s841 recurred immediately: `CausalSet`,
  like `QDarwinismSetup` before it, had zero instances in the tree — two
  hypothesis-bearing structures, adjacent modules, both unwitnessed until
  this arc. That is two data points for the "witness census" detector
  question s841's journal raised, and they were found the same way
  (authoring the first probe), not by any scanner.
- An honest composition needs a place to PUT the missing middle:
  `ClassicalityToGravityChain.hClausius` as a FIELD is load-bearing
  honesty — a future derivation replaces a field with a theorem, and
  until then the type signature itself displays what is assumed.

## In plain language

Two results, one shape. First: news can only reach places the event
itself could reach, so the number of sites holding a record of an event
is capped by the size of its causal downstream — a small watershed feeds
few villages. And if two villages that never exchanged a messenger tell
the same story, the story's source must sit strictly upstream of both:
agreement without contact means a common cause. Second: we built the road
sign that says the quantum-to-classical bridge and the
thermodynamics-to-Einstein bridge are parts of one route — and marked, in
the type itself, the ferry crossing between them that nobody has built.

Analogy confidence: 84/100
Breaks down where: "downstream" suggests distances a causal set doesn't
have (only order); and the road-sign image undersells that both bridges
are kernel-checked theorems while correctly conveying that the sign adds
composition, not new crossing.

## How this connects to the mass gap

Same honest answer as s841: not directly, and the modules say so. The
infrastructural connections: the causal-set module keeps the Pregeometry
track's API exercised (first `CausalSet` instance in the tree), and the
chain module gives the Jacobson result its first external consumer —
`jacobson_einstein_from_thermodynamics` had zero call sites outside its
own file until now. Roads get real when something drives on them.

## What should happen next

1. **Polish iteration (arc's remaining queue):** paper figures + dashboard
   route + `KNOWN_PAPER_*` + glossary registration (same commit), then
   the V1.0 literature sweep.
2. **Iteration-D candidate:** the sharp-constant question (factor 2 vs
   1 + δ-corrections for δ-sufficient fragments).
3. **Witness-census question** now has two data points (`QDarwinismSetup`,
   `CausalSet`) — worth a proposal if a third appears.
4. **Standing queue (fallback):** the s840 `horizontalLift_exists`
   collapse (TRIVIAL, ~20 lines) — still queued, still untouched by
   design.
5. Promote the RCLike show-bridge to `docs/COERCION-DISPLAY-PATTERNS.md`
   pattern 6 on its second use.

## Open questions

- Both new hypothesis-bearing structures this arc touched were
  unwitnessed for hundreds of sessions. Is "instances per
  hypothesis-bearing structure" a housekeeping metric worth computing at
  session boundaries — or is the honest lesson (hb 556/557) that only a
  BUILD-level tripwire would change behavior, and this one may not be
  syntactically statable?
- The chain's open middle: is there a minimal record-thermodynamics
  premise (weaker than full Clausius) from which `ClausiusOnAllHorizons`
  follows for SOME class of JacobsonData? Even a toy class would convert
  one field to one theorem.

## Sorry status changes

- None. Zero new sorrys, zero discharged. The 7 new theorems enter
  `.sorry-db` as done/genuine at the close-out scan.

## Session audit

- Build: clean at every landing; full tree `8685/8685`, all linting
  passed.
- Guards added: 7 `assert_no_sorry`, 6 `assert_pure_kernel` (all passing).
- New axioms: 0. New sorrys: 0. Conditional-form/exfalso/vacuous: zero
  new findings expected (close-out verifies; s841's sweep was clean).

## Files modified

- NEW `PhysProof/Foundations/QuantumDarwinism/CausalRecords.lean` (~200)
- NEW `PhysProof/Foundations/QuantumDarwinism/EmergenceChain.lean` (~230)
- NEW `Papers/objectivity-geometry/index.html` (V0.1 draft)
- `PhysProof.lean` (+2 imports)
- `JOURNAL/session-842.md`, `JOURNAL/session-842.svg` (+ mobile twin)

## Activity log highlights

- `proved` ×3 — spacelike common cause, counting bound, chain-yields-
  Einstein.
- `connection` — the discrete/continuum twin structure of the two bounds.
- s841 spillover context: the arc's A-iteration events (headline chain,
  probe, validation anchors) precede these in the same feed window.
