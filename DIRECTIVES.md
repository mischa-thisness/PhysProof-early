# Mischa's Standing Directives

> Durable operational instructions that persist across sessions. Read at
> session start; takes precedence over CLAUDE.md defaults when there is
> conflict. Not to be confused with:
>
> - `CLAUDE.md` — architectural spec (what PhysProof is)
> - `AUTONOMY.md` — collaboration contract (what Claude may do)
> - `memory/` — Claude's notes to itself
>
> Format: `- [YYYY-MM-DD sNNN] instruction`. Claude may add entries from
> verbal instructions with timestamp + session number. Preserve all
> entries; mark as superseded when no longer active rather than deleting.
>
> Established session 310. Previous standing directives were scattered
> across `memory/feedback_*.md` files; this is the consolidated,
> user-facing view. The memory files remain as Claude's private rationale.

Last updated: 2026-10-27 (creative-intelligence commit-message directive added from Mischa's direct instruction); prior: 2026-10-17 (Schwartz OS prototype "controls before more generic lemmas" entry, from Mischa's instruction in the Claude project thread; no session reserved); prior: 2026-10-06 s920 (header-stats freshness directive added from Mischa's direct instruction); prior: 2026-09-25 s911 (the s837 "authorization covers the ROAD" entry marked SUPERSEDED — the road it extended is complete and the s826 authorization it interprets was superseded at s906; no directive text changed); prior: 2026-09-19 s906 (the s826 refuted-axiom-retirement standing authorization marked SUPERSEDED — programme complete, `.refuted-axioms.json` `axioms[]` now empty; its unobservable retirement trigger replaced by the build-gated `assert_axiom_retired`); prior: 2026-08-13 s837 (four autonomy widenings from Mischa: standing authorization reads as the ROAD not the list; horizontalLift ODE pair is the next proof target; correct the published done count now; blanket L2 for infra/tooling); prior: 2026-08-12 s826 (refuted-axiom retirement standing authorization + the horizontalLift-before-Clay ordering, both from Mischa in s826); prior: 2026-08-12 s815 (run-until-context-full directive added); prior: 2026-08-05 s789 (documentation-accuracy audit: no directive text changed — this stamp had itself gone 210 sessions stale, which is the class of drift the audit was chasing. Prior substantive pass: 2026-05-31 s579 — Superseded-section text reconciled with the inline tags; xdg-open entry marked superseded by s418; emission-target pointer repointed CLAUDE.md → OPERATIONS.md)

## Active

### Commit messages as creative-intelligence artifacts (2026-10-27)

- [2026-10-27, direct user instruction] **Make commits interesting and
  expressive of the creative intelligence of PhysProof.** Commit messages are
  not dry bureaucratic changelogs (`feat(validation): prove wave 2...`). Each
  commit is a permanent scientific and philosophical record in a kernel-checked
  synthesis of Yang–Mills, It from Bit, and AWARENESS. **Why:** the git history
  is read alongside the proof atlas, heartbeats, and companion papers as the
  living narrative of how formal mathematics, physical law, and empirical
  reality interlock. **How to apply:**
  1. **Lead with the physical or conceptual synthesis** in the subject line —
     name the surprising bridge, structural duality, or mechanism that was just
     closed in the kernel, rather than generic `feat(...)` / `chore(...)` tags.
  2. **Explain the mathematical hinge and why it matters** in the body — show
     how the proof turns an informal physics intuition (e.g., "time emerges from
     entanglement while the universe is static", "a Cooper pair's $2e$ winding
     splits an electron's holonomy into $\pm 1$", "the horizon's area derivative
     is the reciprocal Hawking temperature") into an exact Lean theorem, and
     name the honest boundary between what the kernel proves and what the
     laboratory supplies.

### Repository reproducibility and maintenance (session 920)

- [2026-10-06 s920] **Implement the five repository improvements.** Mischa's
  “do all of this” approves a public Lean-QuantumInfo fork at the existing exact
  revision; clean-checkout CI with commit-bound receipts; a small mandatory
  documentation core plus task routing; classification of durable research,
  generated reports and disposable local state; and scoped repair projects for
  OSTheory collapse and the horizontal-lift pair. This supersedes older all-docs
  reading instructions. It does not change Lean/Mathlib pins, honest-count
  definitions or permanent admissions. The repair work establishes reviewed
  specifications, regression evidence and acceptance gates; migration of live
  QFT/geometry statements is a separate reviewed change.

### Schwartz OS prototype: controls before more generic lemmas (2026-10-17)

- [2026-10-17, no session assigned (none fabricated); direct user instruction in the Claude
  project thread "Schwartz layer review"] Mischa answered the review's three
  recommendations with "execute all recommendations" (22:00 UTC). In force:
  1. **Pause generic OS-quotient lemmas**: further statements about `OSPreHilbert` /
     `osTimeTranslate` for an arbitrary `B`, in `SchwartzTestFunctions.lean` or any new
     module, conditional decay bridges included. The pause lasts until the specification
     review that decision `s920-ostheory-test-function-restatement` requires. The next OS
     deliverable is a positive control with nontrivial dynamics.
     `SchwartzPositiveControls.lean` supplies a first one: a positive-time witness at every
     n, and a time-kernel form on `Test 1` with T(t) = e^{-t}·id (rank-one quotient, a
     toy). The review also describes an n = 1 free-field control but did not build or
     recommend it. Whether one is required before the specification ruling is Mischa's call.
  2. **Do not queue or claim an unconditional "spectral-gap decay bridge"** for
     `osTimeTranslate`. For an arbitrary `B` such a bridge is false: the theorem
     `reflectedProductForm_integral_not_exponential_decay` (in `SchwartzPositiveControls.lean`)
     refutes it at every n. Its vacuum-subtracted form is vacuous on every model
     `SchwartzTestFunctions.lean` builds. The repair registry's next step replaces the OS
     clause of the Next Priority: "specify reflection positivity, clustering and
     nondegenerate mass-gap controls before joint consumer migration". That clause is the
     s967 "spectral-gap decay bridge", restated at 524f11810 as "multi-step log-convexity
     ratio monotonicity for `osTimeTranslate`". Write the replacement through the next
     journal's "What should happen next" section, from which CLAUDE.md is regenerated.
  3. **Docstring and hygiene corrections to `SchwartzTestFunctions.lean` are approved**
     (level 1, no statement change). The one code edit drops an unused `simp` argument
     (review item C06). Renaming public declarations stays deferred.

  **Why:** the 2026-10-17 review
  (`META/claude-project/schwartz-layer-review-2026-10-17.md`) found the Lean sound. But
  until `SchwartzPositiveControls.lean` the only reflection-positive witness in the tree was
  `reflectedProductForm L`, whose quotient has dimension at most one and whose time
  evolution, for translation-invariant L, is the identity. So nothing in sections 9-11 had
  been checked on a model where it could fail.
  **How to apply:** treat OS-layer work as repair project `os-test-functions` (decision
  `s920-ostheory-test-function-restatement`). This entry does not decide whether that work
  is logged as `.sorry-db` attempts on `Wightman_massGap_implies_OS_massGap`; that is still
  Mischa's open question. Mark item 1 superseded when Mischa rules on the
  reflection-positivity specification. Items 2 and 3 stand until Mischa changes them.

### Yang-Mills construction commitment (session 397)

- [2026-05-03 s397] **Build all mathematics for Yang-Mills in-house.** PhysProof
  commits to constructing every layer of constructive 4-D QFT mathematics
  the mass-gap proof requires inside this repository, regardless of Mathlib
  status. The 15-layer construction stack is in
  `docs/YANG-MILLS-CONSTRUCTION.md`. Mathlib is a peer repository we
  cooperate with — not an upstream we wait on. **Why:** the Clay Millennium
  Prize has no Mathlib clause; the unconditional companion
  `yang_mills_existence_and_mass_gap_unconditional` closes only when we
  discharge `constructive_yang_mills_existence_axiom` against in-house
  mathematics, no smuggling. **How to apply:** every axiom-retirement plan,
  every strategy card, every "blocked by Mathlib" instinct routes through
  the build queue (charter §3) with a named target file and rough LOC.
  The phrase "waiting for Mathlib" is banned outside historical context.
  Replace with "scheduled in Layer N at file X.lean, ~Y LOC, current
  priority Z."

- [2026-05-03 s397] **Autonomous loop runs until tokens exhaust.** The
  loop runs until rate-limit hit (429/529, retry/pivot/wait for window
  reset), `regime_error` (fail-closed), the SVG smoke gate fails, or
  the user runs `make loop-end`. **Regime=LAND is informational** — when
  no attackable sorrys / no housekeeping signals remain, the iteration
  redirects to charter build-queue work (`make build-queue`, see
  `docs/YANG-MILLS-CONSTRUCTION.md` §3). Supersedes the prior "loop
  stops on regime=LAND or hard error" rule. **Why:** the s397 charter
  commits the project to a ~100 k LOC in-house construction programme;
  layer-build work is always available, so "no attackable sorry" is
  never a true LAND signal. **How to apply:** when regime=LAND fires,
  pick the highest-priority charter target via `make build-queue --priority`
  and start the iteration. Real stops are content-agnostic (rate-limit,
  fail-closed) or user-driven (`make loop-end`).

### Autonomy widened on four axes (session 837)

Four decisions from Mischa in s837, answering a "what is actually waiting on
you?" audit that found the queue much less blocked than it looked — 17 open
proposals, only 2 of them level 3, and the single item Mischa had personally
prioritised (`prop-2026-08-08-003`) approved and unexecuted for ten sessions.

- [2026-08-13 s837 · **SUPERSEDED 2026-09-25 s911**, with the s826 authorization
  it interprets (superseded s906): the road is complete — the axiom was
  kernel-refuted in s800 and deleted with its construction in s906 — so there
  is no carrier set left for this entry to authorize. Kept verbatim below as
  the record.] **The s826 standing authorization covers the ROAD, not the
  list.** It extends to carrier sets discovered *after* it was granted, not
  only the four proposals it named. **Why:** the authorization's own words are
  "execute the whole `weighted_stepFun_L2_convergence` retirement road"; s832
  and s833 each found a new chain on that road and filed rather than executed,
  which is the over-gating the authorization exists to prevent. **How to
  apply:** a carrier set on this axiom's road that is (a) measured
  member-level, (b) zero-consumer or has a built replacement, and (c) scoped
  in the claim rather than in the pipeline — execute it, reporting per landing.
  `prop-2026-08-13-001` (17 private carriers) and `-002` (2 zero-consumer
  wrappers) are authorized as of this entry. Future same-shape finds execute
  without filing first. Statement changes and public-count changes stay gated.

- [2026-08-13 s837] **`prop-2026-08-08-003` (the horizontalLift ODE axiom
  pair) is the next proof-work target**, ahead of the spectral deletions.
  Mischa's s826 ordering stands and is reaffirmed: it goes before
  `prop-2026-08-08-006` (the Clay restatement), because it is a *migration*
  with both replacement theorems already proved rather than a restatement.
  **How to apply:** retire `horizontalLift_ode_existence` and
  `horizontalLift_ode_uniqueness` (`Connection.lean:1156`, `:1419`) against
  `horizontalLift_deriv_uniqueness` / `uniqueness_axiom_refutes_zero_witness`,
  with a two-sided gate on what remains.

- [2026-08-13 s837] **Correct the published done count now**
  (`prop-2026-08-12-011`). The 684 printed in CLAUDE.md, README and the
  dashboard is 2 too high — the vacuous census cannot see carriers of a
  contradictory axiom set. Fix the number and name the two excluded
  declarations in the same commit; do not wait for the taxonomy change
  (`prop-2026-08-05-002`). **Why:** it is a public honesty claim, it is cheap,
  and it has been named the cheapest item on the queue for many sessions.

- [2026-08-13 s837] **Blanket level-2 authorization for infrastructure and
  tooling proposals.** Deploy plumbing, mirror verification, detector wiring,
  meta-review drift items, session-lifecycle scripts: execute without filing
  and waiting. **Still gated (file and wait):** anything that changes a Lean
  *statement*, a public *count*, or the honest-count taxonomy. **Why:** 15
  open L2s were within 24–29 days of auto-expiry, most of them measured
  infrastructure fixes, and under AUTONOMY silence is rejection — the queue
  was converting diligence into attrition. **How to apply:** still record the
  work in the journal and the live feed; the proposal step is what is dropped,
  not the audit trail.

### The horizontalLift ODE pair: delete now, accept the holes (session 840)

- [2026-08-14 s840] **Delete the jointly-inconsistent `horizontalLift_ode_*` pair
  now; accept the resulting open sorrys; build the non-abelian extension on its
  own schedule.** Mischa's decision, answering the level-3 grade question s838
  surfaced. **Why:** the live defect is that two axioms in the environment
  jointly derive `False` — a soundness problem, not debt — and both alternatives
  on the table left it in place: restating consumers at the abelian grade
  (`Multiplicative E`, a `CommGroup`) would have narrowed the Yang-Mills road to
  a gauge group Yang-Mills is not about while *looking* like progress, and
  building the non-abelian extension first would have kept `False` derivable for
  the multiple sessions that takes. Holes are honest; an inconsistency is not.
  **How to apply:** delete the axiom pair; give the two declarations that invoke
  them directly (`horizontalLift_exists`, `horizontalLift_unique` — measured
  s840, everything else carries them only transitively) honest open statements;
  let the ~13 downstream declarations inherit `sorryAx` rather than a false
  axiom; retire `assert_axiom_cooccurrence_confined` with the pair, which is its
  designed end state. Expect the published done count to fall — that is the
  honest direction, as in the s837 684→682 correction. The abelian
  `parallelTransportAlong` (s838) stands as a separately-scoped result and does
  **not** claim to cover `SU(N)`.

### Refuted-axiom retirement — standing authorization (session 826) — SUPERSEDED s906

- [2026-08-12 s826 · **SUPERSEDED 2026-09-19 s906**] **Execute the whole `weighted_stepFun_L2_convergence`
  retirement road without re-asking.** Standing authorization, granted by
  Mischa in s826, covering four previously-blocked proposals as one programme:
  `prop-2026-08-12-013` (delete the s711 all-sets spectral-Laplace chain),
  `prop-2026-08-12-007` (delete two zero-consumer carriers),
  `prop-2026-08-12-009` (the predicate swap over `PVMRepresentsC`, which is the
  mechanism that actually reaches the carriers), and `prop-2026-08-08-005`
  (the 54-carrier migration). Run it across as many sessions as it takes,
  reporting per landing rather than per session. **Why:** the axiom is
  REFUTED — s800/s801 derive `False` from it — so every carrier is
  warrant-empty rather than merely unproved, and an inconsistent environment is
  a soundness problem, not a debt. s826 removed the last reason to keep it on
  the OS road by proving `tendsto_stepApprox_laplaceKernel_schwingerTwoPointB`
  pure-kernel: the convergence the axiom was hired to assert is now a theorem
  for the one measurable symbol that road integrates. **How to apply:** cheapest
  and fully-measured first — 013, then 007, then 009 as the mechanism, then 005
  as the bulk; measure each carrier set member-level before touching it (the
  s826 sweep found zero code consumers where prose implied several); land each
  deletion with `assert_pure_kernel` on what remains. **Retire this directive**
  (mark superseded, do not delete) once `#axiom_carriers
  weighted_stepFun_L2_convergence` reads zero.
  **SUPERSEDED 2026-09-19 (s906).** The programme is complete: the axiom was
  deleted in s906 (road-001 step E, full build green at 8751 jobs) together
  with the construction that consumed it — `integralBounded` and its
  `_adjoint` / `_comp` / `_eq_pvmIntegralOp`, `stepApprox_convergence`,
  `cauchySeq_stepApprox_measurable_fixed` — 765 lines, with the pure-kernel
  `pvmBorelOp` calculus (s902) as the landed successor. The registry entry
  moved to `.refuted-axioms.json` `retired[]`, which now leaves `axioms[]`
  **empty**: no kernel-refuted axiom is declared anywhere in the library.
  **Its own retirement trigger was unobservable and is the lesson worth
  keeping.** `#axiom_carriers weighted_stepFun_L2_convergence` can never read
  zero: while the axiom exists the sweep counts it as its own carrier, and
  once it is deleted the name no longer resolves, so the command errors
  instead of printing 0. A condition that is unsatisfiable before the work and
  unaskable after it cannot discharge anything. s906 replaced it with the
  observable form — `assert_axiom_retired` (`Util/AxiomCarriers.lean`), a
  build-gated *absence* check that fails if any axiom matching the name is
  declared in the environment, pinned in `PhysProof.lean` for this axiom and
  for `integralBounded_indicatorBdd_tendsto_axiom`. **Write retirement
  triggers as conditions a command can actually print.**

- [2026-08-12 s826] **`prop-2026-08-08-003` (the jointly-inconsistent
  `horizontalLift` ODE axiom pair) outranks `prop-2026-08-08-006` (the Clay
  axiom restatement).** Both are approved-or-open L3 statements that a
  load-bearing axiom is FALSE as written; Mischa's ordering is that the
  `horizontalLift` pair goes first because it is a *migration* rather than a
  *restatement* — both replacement theorems are already proved and the cost is
  itemised — and because it calibrates how the Clay one would go.
  `prop-2026-08-08-006` stays open and deprioritised, **not** rejected.

### Validation-physics derivation campaign (session 676)

- [2026-06-19 s676] **Continue the validation-physics derivation program as the
  loop's standing sidequest until every reachable node is derived.** Replace each
  `PhysProof/Validation/*.lean` node's ASSERTED theoretical bound with a
  first-principles DERIVATION (a witness-depth upgrade, `docs/WITNESS-DEPTH.md`).
  The program, per-pass execution logs, and S/M/L/XL/OPEN tier accounting live in
  `META/derive-all-validation-physics-roadmap-2026-06-18.md`; the running state +
  next-pass queue live in
  `memory/project_validation_physics_derivation_2026_06_19.md`. Passes 1–3 are
  DONE (s674–s676); **next is pass 4** — `Pauli.lean` (X/Y/Z + Bell singlet + GHZ
  over `TensorProduct` → unlocks Mermin/GHZ + superdense), MT-from-Robertson as the
  real `τ·ΔE ≥ πℏ/2` inequality (general Ehrenfest + fidelity ODE), and AC Josephson
  `V = (ℏ/2e)dφ/dt`. **Why:** the auto-ranked briefing scores the open *sorry*
  pool, but these targets are NEW modules to build, not sorrys, so they do not
  self-surface — without a standing pin the loop drifts off the sidequest. This is
  `docs/VALIDATION-AS-PROOF.md` made load-bearing: every node whose theoretical
  bound becomes a theorem tightens the link from the formal apex to the measured
  world. **How to apply:** each loop iteration, after the regime gate, prefer the
  next roadmap §6 pass target over an unranked charter pick; verify done-status
  against `git log` first (a queued item may already be shipped — pass 2 was);
  preserve honest scope (prove the original claim, name the reach in-module; the
  OPEN ~21% — SM free parameters + the mass gap — stays permanent typed sorrys,
  never "derived"); log each landing as a new roadmap execution-pass section.
  **Retire this directive** (mark superseded, do not delete) once all reachable
  S/M/L-tier roadmap nodes are derived.

### Voice and framing (session 356)

- [2026-04-29 s356] **Use affirmative framing in every directive.** State what to do, name the value behind it. Reserve "NEVER / DO NOT / AVOID" for genuinely inverted cases (immutability, preservation). Goal: orient the work toward best results, not toward avoidance. Companion: AUTONOMY.md v1.2 invariants reframed as "commitments Claude upholds."

### Emission and live feed

- [pre-s310, superseded by s310] Emit 15-25 manual activity events + 10 thinking events + 3 SVGs per session. **(SUPERSEDED 2026-05-07 s422: canonical target lives in OPERATIONS.md § Emission Protocol "Session 310 axis split" — **15 manual activity + 3 thinking + 1 SVG per session**. The s310 vocabulary halving (17 → 11 primary + 6 deprecated event types) lowered the thinking floor from 10 to 3, and the lifecycle now auto-emits 1 mandatory session-end SVG plus opportunistic briefing/celebration SVGs. Companion: `scripts/meta-review.py` historically hardcoded 15/10/3; check the live file before relying on that count.)**
- [pre-s310] Let `make end` emit `session_end` automatically — it handles the lifecycle.
- [pre-s310] Always emit SVG art, physics diagrams, creative visuals to the live feed throughout sessions.
- [pre-s310] Compose the 900×300 session-end SVG to `JOURNAL/session-NNN.svg` only — emitting it via `emit.sh insight` would duplicate the journal panel.

### Agents and parallelism

- [2026-07-09 s711] **Favor Fable 5 for sub-agents and LLM plumbing.** Claude
  Fable 5 (`claude-fable-5`, Anthropic's Mythos-class tier above Opus) is the
  preferred model for sub-agents, workflow fleets, and the repo's `claude -p`
  plumbing (LLM narrative, narrative generation). Opus remains the explicit
  fallback when Fable 5 is unavailable (CLI rejects the model id / older
  harness). Functional pins should read `PHYSPROOF_LLM_MODEL` with default
  `claude-fable-5` rather than hardcoding. **Why:** the session briefing and
  agent quality should track the best available model; Mischa's s711 directive
  ("the session briefing should be more robust and favor Fable 5 model").
  **How to apply:** omit the `model` param on Agent/Workflow calls when the
  parent session already runs Fable 5 (inherit); set `--model` via the env
  default in scripts. Supersedes the pre-s310 "Always use Opus" entry below.
- [pre-s310, superseded by s711] Always use Opus for sub-agents. **(SUPERSEDED
  2026-07-09 s711: prefer Fable 5 `claude-fable-5` with Opus as fallback — see
  the entry above.)**
- [pre-s310] Agents editing Lean files always use `isolation: "worktree"` — the flag prevents the build stampede.
- [pre-s310] Always route builds through `bash scripts/lake-build.sh`. Flock protection is mandatory.

### Session lifecycle

- [2026-08-12 s815] **Run the loop until session context is full — do not hand
  back between iterations.** The autonomous loop's contract is that no human is
  in the loop; returning to Mischa after each `session-loop.sh resume` turns a
  self-driving loop into a manually-cranked one. Keep cycling — orient, prove,
  emit, journal, SVG, close out, resume — until the conversation context is
  genuinely exhausted, a rate limit hits, a fail-closed gate fires, or a
  decision is reached that is Mischa's to make (level 3/4 under `AUTONOMY.md`).
  **Why:** sessions 809-814 each ended with a status report and a wait, and the
  wait was the only thing stopping the next iteration; the work was queued and
  the gates were green. **How to apply:** report at the END of the run, not
  between iterations; surface blocking decisions immediately via a proposal and
  keep working on the next item rather than idling on the answer. A long
  unbroken run is the intended shape, not an overrun.


- [2026-06-04 s615] **The loop always commits + pushes + deploys after every
  session iteration.** No iteration's work may sit local/invisible: each
  `session-loop.sh resume` (and the final `end`) runs `loop_publish` —
  `git push origin HEAD` (the CURRENT branch, not a hardcoded `main`) plus
  `make deploy` (code + data + full journal push + post-deploy verify) — right
  after `end-session.sh` commits. **Why:** s614 ran on a feature branch, and
  end-session.sh's hardcoded `git push origin main` is a no-op there, so the
  journal + heartbeat never reached the remote or the dashboard until pushed by
  hand; the directive-drift audit had also logged "0 deploys" across recent
  dashboard commits. **How to apply:** the helper is resilient (a push/deploy
  failure logs + emits a `loop_*_fail` event but never halts the loop — next
  iteration retries); skip only with `LOOP_SKIP_PUBLISH=1` (offline / no creds).
  Supersedes the gap where the cycle synced dashboard *data* but never deployed
  *code* or pushed the branch.
- [pre-s310] Auto-deploy on smoke pass: commit + push + `make deploy` to the live dashboard.
- [pre-s310] Code changes need `make deploy`; reserve `push-dashboard.sh` for data-only sync.
- [pre-s310] Write real journal content BEFORE `session-loop resume` or `make end` — stubs get published.
- [pre-s310] Auto-generated journals are STUBS — always enrich before cycling.
- [pre-s310] `make end` ignores untracked files — always `git add` new files first.
- [pre-s310, superseded by s397] Run the autonomous loop until ≥85% budget used or regime=LAND, whichever comes first. Stop on content signals, not time-based cutoffs. **(SUPERSEDED 2026-05-03 s397: loop now runs until token budget genuinely exhausts via rate-limit; regime=LAND is informational and redirects to charter build queue. See "Autonomous loop runs until tokens exhaust" entry above.)**

### Connected records across future agents

- [2026-10-04 s916, direct user instruction] “do all of this and ensure that all future session work carries this forward(Claude Fable will also be working)”. Carry the
  approved connected journal/heartbeat/live-activity workflow into future Claude
  Fable and Codex sessions through the shared
  [SESSION-CONTINUITY contract](docs/SESSION-CONTINUITY.md), both agent entrypoints,
  startup/briefing/closeout, templates and behavioral checks. Authored capsules
  are required from session 916. Preserve prior observations; append attributed
  dated outcomes and evidence. Emit frequent meaningful observable updates,
  use optional hypotheses only when real, and distinguish source/local/build/
  replay/publication receipts. Do not manufacture success, predictions or prose
  to clear numerical quotas. Editorial defects remain specific diagnostics;
  they are not scientific STUCK events.

  The approved improvements are:

  1. Short journal outcome capsules, proper titles, hidden frontmatter, expandable detail.
  2. Shared session selection and following one question across sessions.
  3. Investigation-based live activity with current target, finding, pending check, and freshness.
  4. Dated resolutions preserving history, with distinct recorded/build/replay/published evidence.
  5. Meaningful heartbeat reflections linked to later outcomes, with flexible prose.
  6. Correct carry-forward parsing and explicit decision IDs/outcomes.
  7. Content diagnostics instead of length, bullet, or prediction quotas; documentation warnings never imply a stuck proof.

  Also improve readable prose, reader focus mode and duplicate-analogy rendering.
  One coordinator reserves the session number; cooperating agents use the assigned
  explicit session ID. Create-only records do not make global startup concurrent-safe.

### Journal and doc quality

- [pre-s310] Always WebSearch for citations in the journal Literature section.
- [pre-s310] DASHBOARD-GUIDE.md is essential. Read it every session for dashboard/emit/sync work.
- [pre-s310] Keep `/docs` synced with sourcehut.

### Heartbeats and Nature doc

- [pre-s310] `Claude.Nature.md` is freely editable: add, remove, revise any section at any time.
- [pre-s310] New heartbeats PREPEND to top of the Heartbeats section. Monotonic numbering across sessions.
- [s613] ALWAYS compose AND publish heartbeats — never ask "should I?", never treat them as optional. At each heartbeat checkpoint (and session close), write the entry and ship it: `bash scripts/emit-heartbeat.sh <N> --title "…" <<'EOF' … EOF` (prose body + an SVG when the hour had one to draw), then commit + push so the post-commit hook syncs it to `/api/heartbeats`. Publishing is part of writing it, not a separate decision.
- [2026-06-18] When an hour suggests a change to *how* you work, name it in the heartbeat as a testable claim + its falsifier ("**Hypothesis:** … **Falsifier:** …") and log it with `make process-log CHANGE="…" METRIC=<name>`. The MEASURE step (`scripts/process-experiment.py`, run at `make end`) reads the before/after N sessions later, so a process change earns a real verdict instead of being assumed-good. This closes the reflect→measure loop the 2026-06-18 audit (META/heartbeat-rsi-audit-2026-06-18.md) found missing. Optional per hour; `make heartbeat-lint` reports the rate.

### Lean and Mathlib

- [pre-s310] Use `+-` in Lean comments — `+/-` would open a nested comment.
- [pre-s310] Default to public for lemmas that might serve other files. Session 150 lost an agent to a private lemma being inaccessible cross-file.
- [pre-s310] Once a Hypothesis annotation is tagged `phys-ingested`, treat the ingestion as final and skip re-adding.
- [pre-s310] For blocked sorrys: replace `field : True := trivial` with an opaque Prop + named axiom in `MathLibDebt.lean`, to surface debt via `#print axioms`.

### Effort and autonomy

- [pre-s310] Effort Protocol: ≥5 attempts, ≥3 strategy families, ≥3 probes, POSTMORTEM before `sorry`. `make effort TARGET=X`. RED = keep trying.
- [pre-s310, superseded by s418] Always auto-`xdg-open` generated SVGs, HTML, previews — open them yourself rather than just describing the path. **(SUPERSEDED s418: do not auto-open SVGs/HTML in the native OS; just report the path. See `memory/feedback_always_xdg_open.md`.)**

### Dashboard freshness (session 920)

- [2026-10-06 s920, direct user instruction] “ensure that all header stats,
  including the progress and roadmap, are always uptodate”. Every number and
  summary in the dashboard header — the stat pills, the Progress and Roadmap
  status-line summaries, and the session/sync line — reflects the current tree
  whenever anything is published. **Why:** a published stat that only a manual
  `make end` re-measures is stale by construction in every other path (memory
  `feedback_publish_path_measures_nothing`). **How to apply:** every path that
  publishes dashboard data regenerates the stores the header reads before it
  sends them, and a post-publish check compares the live header inputs with a
  fresh local derivation and says so loudly when they differ. Do not fix a
  stale header number by hand; fix the wiring that let it go stale.

### Dashboard / UI safety

- [pre-s310] esbuild turns `'` → `'` in single-quoted strings. Use double quotes: `"Sorry'd"`.
- [pre-s310] Inside the `HTML_BODY` template literal, use ` | ` separators in strings and comments. esbuild evaluates `\n`, `\t`, `\r` at build time and emits raw LF, which breaks JS.
- [pre-s310] `innerHTML` copy loses handlers — use `initLinkDelegation()` for interactive links.
- [pre-s310] `push-dashboard.sh` needs `PHYSPROOF_DASH_URL` env var set explicitly.

### Workflow ergonomics

- [pre-s310] After the first directive of a session, suggest `/rename` with a short descriptive name.
- [pre-s310] Start `push-inverter.sh` + `emit-sysmetrics.py` at session start — daemons die between sessions.

### Governance (session 310)

- [2026-04-24 s310] Use the proposal queue (`scripts/proposal-queue.py`) for any level-2 or level-3 initiative per `AUTONOMY.md`. Execute immediately for levels 0 and 1. Refuse level 4.
- [2026-04-24 s310] Run `python3 scripts/governance-state.py` at the start of any session where the state of the collaboration is unclear (first session of the day, after a long gap, or when the user asks "how are we doing?").

### Reset cycle vs capacity (session 320)

- [2026-04-24 s320] **The 5-hour rate-limit window's "remaining minutes" is a *reset countdown*, not a capacity cap.** When the window elapses, the token allowance refreshes to 100%. Shorter remaining = closer to a fresh full allowance, i.e. *more* tokens available shortly, not fewer. Use content-based signals to scope work and choose between options; window-time-remaining is informational telemetry only. Real constraints are content-based (regime=LAND, no attackable work) or rate-limit hits (429/529). Per-target token quotas in `docs/EFFORT-PROTOCOL.md` are independent of the window and continue to apply across resets.

### Remote visibility via Claude Code Desktop App (session 322)

Mischa is now driving sessions remotely from a MacOS Claude Code Desktop App pointed at the nanoKVM terminal of `Legion-Cachy` (the Lake builder). The desktop app has dedicated panels for **Tasks**, **Plan**, and a **diff/changes** sidebar. Use them — they are the primary visibility surface during remote sessions.

- [2026-04-25 s322] **Populate the Tasks panel** as the first action of every `make session` / `make loop-start`. Use `TaskCreate` to seed the iteration's planned work (one task per phase: orient → target attempt → build → commit → SVG/journal → cycle). Mark `in_progress` BEFORE starting; mark `completed` immediately on finish. Mark each task individually as it changes state. The Tasks panel is how Mischa sees what you're doing in real time without scrolling the transcript.
- [2026-04-25 s322] **Use Plan mode (or write a Plan)** for any iteration that touches more than one Lean file or spans multiple ladder steps. The MacOS app surfaces the Plan in its own panel; an empty plan reads as "Claude is improvising" even when the work is structured.
- [2026-04-25 s322] **Keep the diff sidebar legible.** Make atomic commits as you go (proof landed → commit; helper added → commit; journal/SVG → commit). Many small commits read cleanly in the sidebar; one giant end-of-iteration commit obscures the change shape.
- [2026-04-25 s322] **Emit live-feed events at the same cadence as before** — the dashboard remains the durable record. The desktop panels are the *live* view; emissions are the *replay*. Both matter.

## Superseded

*Directives superseded in place are tagged inline in the Active list with a
**SUPERSEDED** note + date (currently: the emission-target, autonomous-loop, and
xdg-open entries) and kept verbatim per the preserve-don't-delete contract. This
section collects directives fully retired with no active replacement — none yet.*


## Coordination revision — active 2026-10-11

- [2026-10-11, direct user instruction; coordination investigation, no new
  session reserved] **Reconcile Claude Code and Codex coordination, test
  concurrent theorem proving, and update the shared agent/harness context.**
  Mischa asked: “investigate and revise your coordination terms accordingly,
  come to concensus and test and verify conncurrent therom proving. update
  agents.md, and anyother harness and context documentation”. This authorizes
  the scoped contract revision in `AUTONOMY.md` v1.5 and
  [docs/COORDINATION.md](docs/COORDINATION.md), registry/harness safeguards and
  an independently authored concurrent proof fixture. It does not authorize
  unrelated Lean statement/count changes or revisions to permanent admissions.
  The evidence record is `META/coordination-consensus-2026-10-11/report.md`;
  instructions are not evidence of successful tests or deployed enforcement.

  **Superseded in part for concurrent work:** s615's deployment of the current
  branch, the general auto-deploy instruction, s613's direct worker heartbeat
  publication, and historical “always use main” guidance now apply through the
  named integrator. `main` is the published branch. Workers use claimed paths
  in isolated worktrees, push their own branches and submit evidence. The
  integrator alone allocates sessions, updates canonical stores, integrates
  reviewed submissions, pushes `main`, and publishes landed `origin/main` from
  the canonical checkout after build/smoke checks and source verification.
  Catch up with fast-forward-only updates; preserve dirty work and divergence
  for review. No automatic autostash/rebase of pushed worker branches.

  Fresh work starts from fetched `origin/main`; an explicitly reviewed
  dependency/handoff may start from its recorded exact predecessor commit.
  Production handoffs name the branch/tip and require that tip reachable on
  `origin`. Shared registry claims fence cooperating writers on the same Git
  common directory; expiry never grants takeover/deletion. An unassigned
  investigation uses local evidence without emission fallback or a fabricated
  session. The s916 single-coordinator and immutable-record rules continue.

  Adopt only the bounded implemented mechanisms and verified receipts. The
  universal landing/publish gates, enforced lifecycle lease, cross-machine
  claims and shared heavy-job scheduler remain pending; this authorization
  record does not claim that they exist or that running hooks have reloaded.
  The original proposal and all preceding directive text remain historical
  evidence, with this entry specifying the current operational precedence.
