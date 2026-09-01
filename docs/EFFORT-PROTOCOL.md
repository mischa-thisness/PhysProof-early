# Effort Protocol

Reference document for how Claude must invest in a proof target before declaring it blocked or falling back to `sorry`.

This protocol exists because Claude's default behavior under-invests. Self-reported introspection (session 247 conversation with Mischa): concision bias + first-strategy anchoring + "deliver progress" pressure cause abandonment at 2–5 attempts / ~100k tokens when the target is still tractable. The cost of premature abandonment is high — each unresolved sorry is a session 6+ months later re-reading the same file from scratch.

**The protocol is enforceable.** `scripts/effort-check.py` reads `.sorry-db` attempt history and reports GREEN / YELLOW / RED per target. Every open sorry with <5 attempts is listed in the session briefing as "under-invested."

## Core principle

> Tokens are abundant. The 5-hour rate-limit window's "remaining minutes" is a *reset countdown* — when the window elapses, the token allowance refreshes to 100 %. Window time stays informational; per-target spend is governed by the quotas below. The rare failure mode is "Claude burned 500k tokens on a sorry"; the common failure mode is "Claude touched 6 sorrys, abandoned each at attempt 2, shipped nothing."
>
> When in doubt: keep trying.

## Scope — which sorrys this protocol applies to (session 308)

This protocol applies only to sorrys classified as **`attackable`** by
`scripts/_sorry_classify.py` (tag-to-class mapping owned there; see
PROTOCOLS.md §Target classes). Two classes are explicitly out of scope:

- **`permanent` class**. Project policy (CLAUDE.md § Honest-Count
  Framework, `HonestGaps.lean`) preserves these as permanent admissions.
  `effort-check.py` carries an `N/A` verdict on them in the JSON output
  and surfaces them in a dedicated "Permanent admissions" briefing
  section. Attempting to discharge one falsifies the policy frame — the
  sorry IS the content of the admission.
- **`fatigued_blocker` class**. The named referent is stable across
  sessions; the resolution path runs through a **multi-session in-house
  build** (charter Layer 13-14 typically — cluster expansion, block-spin
  RG, or similarly large layers in `docs/YANG-MILLS-CONSTRUCTION.md`)
  rather than further per-target retry. Surfaced tersely in the
  briefing's effort section ("informational, well-invested"), kept off
  the RED ladder. The class name preserves the "mathlib-blocker" tag for
  tooling continuity, but the **resolution semantics are in-house**: when
  the charter layer that retires the named referent lands, the tag is
  removed and the target re-enters the `attackable` class. Mathlib
  shipping the result first is a happy accident, not the plan.

If a target you're considering is in either class, the Effort Protocol does
not apply — consult the session's regime (`scripts/regime-detect.py`) for
what the session SHOULD be doing instead. See `docs/LAND-CRITERIA.md` for
the three regimes and the size-floor rule.

## Per-target investment minimums

Before declaring a target blocked, or falling back to `sorry`, or writing "this needs infrastructure" in a journal:

| Minimum | Threshold | Rationale |
|---------|-----------|-----------|
| **Attempts logged** | ≥ 5 | Covers 5 structurally distinct strategies, not 5 tactic tweaks |
| **Strategy diversity** | ≥ 3 distinct families | E.g., "direct induction" + "Mathlib-search" + "decomposition via helper lemma" |
| **Experiments written** | ≥ 3 `example` / `#check` probes | Validate type behavior before committing to a 20+-line proof |
| **Mathlib search** | ≥ 1 documented `grep`/`exact?` session | Record what was searched and what was or wasn't found |
| **Counterexample search** | ≥ 1 `decide` / `norm_num` on concrete instance | Catches vacuity + false statements early |
| **Token investment** | ≥ the difficulty tier's *expected spend* (§ Per-target token quotas: TRIVIAL 10–30k · EASY 50–100k · MEDIUM 100–300k · HARD 300k–1M) | Per target, not session-wide. (s713 fix: the old blanket "≥ 200k" here contradicted the quota table's TRIVIAL bail-at-50k — the table governs.) |

Effort check verdict:

- **GREEN** (bail allowed): all minimums met, written post-mortem present
- **YELLOW** (bail discouraged): most minimums met, warning issued, proceed at your judgment
- **RED** (no bail): insufficient investment — **keep trying**

A RED verdict overrides any subjective sense that the target is blocked. If effort-check is RED, you have not earned the right to declare the sorry blocked. Spend the per-target token quota (see *Tokens-as-quota mindset* below) before bailing — the 5h reset countdown is irrelevant to the verdict.

## Enforcement — these rules are BINDING, not advisory (2026-06-18 rebuild)

The 2026-06-18 effort-procedure audit found the protocol was *descriptive*: it
computed RED and nothing acted on it; the priority ranker actively buried hard
targets; "brute force" launched nothing. Every attackable target had sat frozen
with **zero genuine proof attempts**. The rebuild makes the directive — *keep
trying the hard problems, never give up, try numerous variations, brute force if
need be* — enforceable:

1. **A genuine proof attempt is required to clear RED.** `verification:` /
   `POSTMORTEM` / `probe:` entries are diligence, NOT attacks — they no longer
   count toward the 5-attempt floor. A target with **0 real attempts is always
   RED** (`effort-check.py`, `real_attempts` override), regardless of how many
   bail entries it carries. Genuine families: `mathlib-lookup` · `direct` ·
   `decomposition` · `alt` · `parallel` · `brute` · `axle`.

2. **`make end` blocks on RED-rot** (`effort-session-audit.py`, R1). If a session
   touched proof work but advanced **zero** attackable RED targets with a genuine
   attempt, `make end` fails. Override only via `EFFORT_AUDIT_SKIP=1` (logs a feed
   event; use sparingly). Pure non-proof sessions are exempt.

3. **The most-neglected target is the default pickup** (`make rot` /
   `effort-rot.py`, R2). PROOF-regime sessions and the briefing name the target
   frozen longest since a *real* attempt. Attack it before opening new work.

4. **The priority ranker rewards persistence** (`_persistence_score.py`, R3).
   Under-invested + stale + hard targets rank UP, not down. (The old
   `- attempts*2 - diff*3` "diminishing returns" formula is gone — it buried
   exactly the targets we must grind.)

5. **Exhausted means escalate, never exclude** (`meta-orchestrator.py`, R4). ≥3
   dry dispatches no longer drops a target — it forces a DIFFERENT engine. A hard
   target is never silently abandoned.

6. **Brute force is real** (`scripts/brute-prove.py`, `make brute TARGET=X`, R5b).
   An in-process tactic sweep (`rfl`/`simp`/`decide`/`omega`/`aesop`/`nlinarith`/…
   each its own `lake build`, early-exit, always reverts; `APPLY=1` keeps a win),
   plus AXLE (`sorry2lemma`/`disprove`/`repair_proofs`) and real parallel dispatch.
   On a RED target that resists hand-proof, run `make brute` before bailing.

7. **Bail must be earned.** A `STATEMENT`/`VACUOUS`-blocked reason exempts a
   target from the pool ONLY with corroborating evidence (a committed
   counterexample, `false-statement` tag, or failed elaboration) — a bare
   self-authored reason string does not (`_sorry_classify.is_statement_finding`,
   R7).

## Pre-attempt checklist (5 checks, 2–5 minutes)

Run this before the first real proof attempt (expands CLAUDE.md §Statement Verification Protocol with the operational recipes below). It catches the 12% false-statement rate that killed sessions 148–153.

1. **Vacuity check.** Can the hypotheses be instantiated at all? Try `example : <hypotheses> := ...` with a concrete case. If you can't construct even one witness, the theorem is vacuously true and the statement is wrong.
2. **Circularity check.** Does your intended strategy's premises require the conclusion? Write the strategy as prose first: *"To prove P, I need Q. To prove Q, I need P."* — stop immediately if P appears on the right.
3. **Conditional-form check.** Does the theorem take the conclusion as a hypothesis and repackage it via tuple projection? Run `make conditional-form`; if listed, it's a specification not a proof — add an `*_unconditional` companion with `sorry` and move on.
4. **Type constraint scan.** Hidden constraints — ℕ vs ℚ, bounded vs unbounded, `MeasurableSet` vs `BorelMeasurable`, `HasCompactSupport` assumptions. Read the type signature character-by-character; half the stuck sessions are a missing instance, not a missing proof.
5. **Counterexample search.** Try `decide`, `norm_num`, or hand-pick 2–3 small instances. Find counterexamples before investing in a proof.

If any of 1–5 fails, **stop and verify the statement before proving**. Tag the sorry appropriately (`@audit false-statement` in-source, or run `python3 scripts/update-sorry.py <name> --tags false-statement`) and move on.

## Attempt ladder (what to try, in order)

Escalate through structurally distinct approaches; let multiple strategies prove or refute the target rather than anchoring on the first.

1. **Mathlib lookup.** `exact?`, `apply?`, `rw?`. Grep `.lake/packages/mathlib/` for keywords in the goal. Log what you searched for and what you found (or didn't).
2. **Direct approach.** Whatever the statement most naturally suggests — induction, case analysis, unfold the definition, `simp`.
3. **Decomposition.** Identify the 1–2 key lemmas your proof needs; stub them as `axiom` or `sorry`; check that the composition typechecks. If the decomposition works, now you have 1–2 easier sub-targets.
4. **Alternative strategy.** Fundamentally different approach. If #2 was induction, try #4 as a direct construction. If #2 was bare `simp`, try `push_neg` + contradiction.
5. **Brute-force sweep.** `make brute TARGET=<name>` — automated tactic sweep (`rfl`/`simp`/`decide`/`omega`/`aesop`/`nlinarith`/…), then AXLE (`sorry2lemma`/`disprove`) and parallel dispatch. This is the literal "brute force if need be" step. Cheap goals often fall here for free; `APPLY=1` keeps a winner.
6. **Parallel dispatch.** `make prove TARGET=<name>` → launch 3 agents on 3 distinct strategies. First-wins; kills single-strategy lock-in.
7. **Statement verification (re-run).** If 1–6 all fail, the most likely explanation is the statement itself. Re-run the pre-attempt checklist with extra scrutiny. Consider whether the theorem needs restructuring. NOTE: a verification re-run is NOT a proof attempt — it does not clear RED or reset the staleness clock. To exempt a target as a statement-finding you need corroborating evidence (a committed counterexample / `false-statement` tag), not just a `STATEMENT:` reason.
8. **Mathlib-gap classification.** Only after 1–7 fail and no counterexample is found: formally classify as Mathlib-blocked. This requires naming the specific missing lemma (not "we need more analysis infrastructure" — a specific lemma name or signature). Per the s397 charter, also name the in-house build-target file + rough LOC (`docs/YANG-MILLS-CONSTRUCTION.md` §3).

An attempt is logged **on the ladder step it belongs to**, not as a free-form narrative. Use:

```bash
python3 scripts/attempt-log.py <target> \
    --session $SESSION_NUM \
    --strategy "mathlib-lookup:densely-defined-operator-has-extension" \
    --result fail \
    --reason "Mathlib has `DenselyDefinedOperator.extend` but requires closed graph; ours isn't closed by hypothesis"
```

The `strategy` prefix (`mathlib-lookup:`, `direct:`, `decomposition:`, `alt:`, `parallel:`, `verification:`) documents which ladder step you were on.

## Vocabulary ban (concrete bailouts only)

The following phrases require the specified proof before use in journals, commits, or `.sorry-db` notes:

| Banned phrase | Required proof before use |
|---------------|---------------------------|
| "Mathlib-blocked" | **Two things, both named.** (1) The specific missing Mathlib lemma with signature sketch and `grep` output showing absence; AND (2) the in-house build target — file path inside PhysProof and rough LOC where we will construct it ourselves per `docs/YANG-MILLS-CONSTRUCTION.md`. "Wait for upstream" alone is no longer a sufficient bailout. |
| "Waiting for Mathlib" | Banned outside historical context. Replace with "scheduled in charter Layer N at file `X.lean`, ~Y LOC, current build-queue priority Z." |
| "Needs infrastructure" | Name the infrastructure — the specific definition, instance, or tactic that's missing — AND the PhysProof file we will build it in. |
| "Circular" | Show the circle: *"This proof step needs X; X currently unfolds to Y; Y depends on our target."* |
| "False statement" | Provide a counterexample (concrete instance making hypotheses true and conclusion false) |
| "Too hard" | Log ≥ 5 attempts first; reclassify as "blocked-by-X" with named blocker |
| "Stuck" | Cite the specific error message + line number that you cannot advance past |

These are operational, not rhetorical: bail-reasons without named referents force the diagnosis to be concrete and checkable.

**Session 397 charter extension.** The Yang-Mills construction charter
(`docs/YANG-MILLS-CONSTRUCTION.md` §6) extends the ban: "Mathlib-blocked"
without a named in-house build target is treated as resignation theater.
Every bailout now points at *our* construction queue, not someone
else's PR queue.

## Bail post-mortem format

Before falling back to `sorry` on a target, write a post-mortem. Format:

```bash
python3 scripts/attempt-log.py <target> \
    --session $SESSION_NUM \
    --strategy "POSTMORTEM" \
    --result fail \
    --reason "<150-word post-mortem, see structure below>"
```

Post-mortem structure (in the `--reason` string):

1. **What I tried** (one line per strategy, mapped to ladder steps 1–6)
2. **What specifically failed** (the Lean error message, not a paraphrase)
3. **What would unblock this** (named lemma / missing instance / restructured statement — *not* "more time" or "better approach")
4. **What the next session should try first** (the ladder step or strategy I did not reach)

A post-mortem of "couldn't figure it out, moving on" is not a post-mortem; it's resignation theater. Re-write it.

## Pivot rules (when to escalate vs persist)

- **Same strategy, 2 tactic tweaks, still failing:** escalate to the next ladder step rather than tuning further.
- **3 strategies exhausted, nothing promising:** `make prove TARGET=X` — get 3 parallel fresh attempts.
- **5 strategies exhausted, no counterexample found:** re-run pre-attempt checklist. Suspect the statement.
- **All ladder steps exhausted + post-mortem written:** tag as blocked with named referent, move to next target.

Pivot *fast* between strategies; persist *long* on the target.

## Session-wide effort audit

At the end of every session, `scripts/effort-session-audit.py --session N --strict` (run automatically by `make end` via `end-session.sh`) scans `JOURNAL/activity.log` for targets touched but not logged in `.sorry-db`. Touched-but-unlogged targets block `make end` unless `EFFORT_AUDIT_SKIP=1`.

The session journal must either:
- Account for each under-invested target (why it was set aside), or
- Log the missing attempts before `make end`

The audit is informational but surfaces the premature-abandonment pattern so it's visible across sessions.

## Tokens-as-quota mindset

The per-target token quotas below describe **how much should be spent on a
specific target before bailing**, not a session-wall-clock budget. They are
independent of the 5-hour rate-limit window — when the window elapses, the
allowance refreshes; the quotas continue to apply across windows.

A typical proof burns 50–150k tokens including reading, searching, writing,
and building. A session should prove 2–4 sorrys *or* deeply invest in 1–2
hard ones — not touch 8 and abandon 6.

**Per-target token quotas:**

| Target difficulty | Expected token spend | Bail threshold |
|-------------------|---------------------|----------------|
| TRIVIAL (mathlib one-liner) | 10–30k | Bail at 50k — either proved or mis-classified |
| EASY | 50–100k | Bail at 150k + post-mortem |
| MEDIUM | 100–300k | Bail at 400k + post-mortem + parallel-prove attempt |
| HARD | 300k–1M | Bail at 1.2M + post-mortem; expect 2–3 sessions |
| CLAY-CLASS | Multi-session | Decompose into smaller targets across sessions rather than bailing in one |

If you're under the expected spend and thinking about bailing, **keep going**. If you're over the bail threshold without a proof, **post-mortem and move on** (the marginal return has dropped). These quotas span rate-limit windows: if a HARD target is mid-attempt when the 5h window refreshes (reset countdown per Core principle), keep going on the fresh allowance.

## Integration with existing tooling

- **`make brute TARGET=X`** — the REAL brute-force engine (`scripts/brute-prove.py`, 2026-06-18). In-process tactic sweep (`rfl`/`simp`/`simp_all`/`decide`/`omega`/`norm_num`/`tauto`/`ring`/`linarith`/`nlinarith`/`aesop`/…), each its own `lake build`, early-exit on the first that closes the goal; always reverts unless `APPLY=1`. `AXLE=1` also runs `sorry2lemma`/`disprove`; `PAR=1` also prepares parallel agents. Logs genuine `brute:`/`axle:` attempts that count toward the floor. **Run this on any RED target before bailing.**
- **`make rot`** — the rot detector (`scripts/effort-rot.py`). Names the attackable target frozen longest since a *genuine* attempt. This is the default next pickup.
- **`make prove TARGET=X`** — prepares 3 diverse-strategy agent prompts (`scripts/parallel-prove.sh`). NOTE: it does not launch agents itself — the loop/you launch them via the Agent tool. Use at ladder step 5.
- **`make priority`** — contagion-aware target ranking (session 192). Use to choose what to invest in.
- **`make triage`** — statement-level triage (session 192). Run before attempt on suspect targets.
- **`make obligations TARGET=X`** — unified obligation extraction across 6 data stores. Use at ladder step 3.
- **`make knowledge-query ARGS="--target X"`** — prior-session knowledge. Use at ladder step 1.
- **`scripts/attempt-log.py`** — the canonical attempt log. Every attempt, every strategy, every failure.
- **`make effort TARGET=X`** — per-target effort verdict.
- **`make effort-report`** — under-invested targets across all open sorrys.
- **`make effort-audit`** — this-session targets touched but not invested in.
- **`make parallel-outcomes`** — strategy × target × result matrix (session 311 O3). Shows which strategies land per target and which targets are "hot" (≥ 2 fails, 0 successes).

## Parallel-dispatch prompt protocol (session 311)

Prompts emitted by `meta-orchestrator.py plan` (in `.proof-agents/*.md`) now
enforce a **6-stage effort ladder** at the agent level, not just at the session
level. Each stage requires an `attempt-log.py` entry before the agent may
advance. Every target accumulates ≥ 3 logged attempts or it is treated as
under-invested by `effort-session-audit.py`.

Stages 1–6 mirror the Attempt ladder above, enforced per-agent and logged with a `parallel:` strategy prefix (`parallel:mathlib-lookup:`, `parallel:direct:`, `parallel:decomposition:`, `parallel:alternative:`). What is new at the agent level:

- **Stage 0 — Statement verification gate.** Read `.statement-validation.json`
  for the target. If verdict is `LIKELY_BUG`, emit `stuck` and skip — spend
  effort on statements that can actually hold.
- **Stage 5 — Counterexample hunt.** Before declaring stuck, try to falsify
  the statement. A committed `example : ¬ <statement>` is a **positive
  outcome** (status=`counterexample`), not a failure.
- **Stage 6 — Classify and retire.** Named blocker (vocabulary ban applies),
  900×70 SVG of the proof tree explored, post-mortem attempt-log entry.

**Prompt context enrichment** (session 311 I1–I4): each target's prompt block
includes contagion cascade (what proving it unlocks), knowledge-bundle inline
(similar proved / mathlib hits / recent strategies), filtered heartbeat hits
(only HBs mentioning this target / file / module), and domain paper index hits.
Agents don't re-search for context the orchestrator already has.

**Exhausted-target gate** (session 311 O2): targets with ≥ 3 consecutive empty
`parallel:*` dispatches are auto-excluded from the plan. Reclassify or split
before re-admitting.

## Known failure modes this protocol addresses

From the session 247 introspection:

1. **Concision bias.** Defaults trend toward short responses. Counter: token-as-quota framing, per-target spend floors.
2. **First-strategy anchoring.** Commit to first natural approach, don't explore. Counter: attempt ladder requires ≥ 3 *distinct families*.
3. **"Deliver progress" pressure.** Documenting 3 failed strategies feels shippable; 500k tokens on one sorry feels like failure. Counter: effort-check reports 500k+ as GREEN, not red.
4. **Error-message fatigue.** After 4–5 unifier errors, start hunting for bail reasons. Counter: vocabulary ban — bail reasons must be concrete.
5. **No experiments before commitment.** Jump to 50-line proof without validating type behavior. Counter: ≥ 3 `example` probes minimum.
6. **Silent sorry fallback.** Drop a `sorry` in and move on. Counter: mandatory post-mortem before fallback.

## Amendments

This protocol is a living document. When a session reveals a new premature-abandonment pattern or a new effort mechanism that works, append to this doc and update `scripts/effort-check.py` accordingly. Proposed amendments should cite the specific session journal entry that motivated them.

### Amendment s887 — retrieval into step 1, `grind` into the sweep, the refused-escapes interlock

Motivated by the s887 process-reform investigation (JOURNAL/session-887.md): the
toolchain audit found `grind` (Lean 4.22+, present at our pin), `hint`, `aesop`,
`exact?`, `plausible`, and the `#leansearch`/`#loogle` commands **installed and
essentially unused** (0–1 uses each in 273k lines), while the brute sweep — which
predates all of them — stood at 0-for-156 lifetime. Three changes:

1. **Ladder step 1 (Mathlib lookup) now includes network retrieval.** Alongside
   `exact?`/`apply?`/grep: `#leansearch "<natural language>"` and `#loogle <type
   pattern>` in a scratch snippet, and `python3 scripts/lemma-search.py --goal
   "<goal>"` (the Loogle+LeanSearch CLI, un-archived s887 — it was archived in
   s309 as "orphan: no callers", which described the wiring, not the value).
   Log as `mathlib-lookup:` — retrieval is that family, not a new one.
2. **Step 5's sweep (`make brute`) now carries `grind` / `grind_linarith` /
   `grobner` / `bound` / `gcongr` / `hint`** (25 tactics). Honest expected value
   is *floor-raising, not wall-cracking*: the sweep went 0-for-156 with `aesop`
   and `nlinarith` aboard, and the open pool's walls are statement-shaped, not
   tactic-shaped. The yield is on ordinary lemma work and road leaf goals.
### Amendment s901 — the sweep could not tell a closed goal from an admitted one

The s887 amendment above put `hint` into the sweep. Session 901 ran the sweep
for the first time since, and it reported a win on a 33-attempt wall.

It was a false positive, and the mechanism is worth stating exactly because it
is the shape every "engine" in this repo can take. `hint` does not fail when
none of its candidates closes the goal — it **admits** the goal with `sorryAx`
and reports its suggestions. `brute-prove.py`'s cleanliness guard spelled the
resulting warning with STRAIGHT quotes (`declaration uses 'sorry'`) while Lean
4.30 emits BACKTICKS (``declaration uses `sorry` ``), so the guard never
matched, an admitted goal read as a clean build, and the sweep declared victory.
Pointed at *any* target, it would always have "won" on `hint`. With `APPLY=1`
it would have written the `hint` into the tree and recorded a `sorry` as a
proof.

Blast radius, measured when found: the sweep had exactly **one** recorded
success in the project's history and it was this one, logged the same session.
It is corrected in place (result flipped to `fail`, reason naming the bug)
rather than deleted, so the trail survives.

The guard now matches every quoting style plus a bare `sorryAx`, and
`python3 scripts/brute-prove.py --self-test` is a seven-case regression whose
first case is the exact Lean output that was passing. It is wired into
`make test`. The mutation control — restore the old straight-quote guard and
the first case flips to PASS-as-clean — was run before the fix shipped, per
the `pexp-861-01` standard that a fixture must fail when the code it certifies
is removed.

**The rule this leaves behind.** An engine that decides "did it work?" by
scanning build output is only as good as its string match, and a *missed*
match always fails open — toward reporting success. When adding such a check,
pin the exact bytes the tool emits with a fixture, and mutate it.

3. **The interlock**: `brute-prove.py` REFUSES any target registered in
   `.refused-escapes.json` — a tactic that "closes" a registered-gameable
   statement has found the escape, not a proof, and recording it as a win would
   be a gaming event. Those targets' unit of work is their road
   (`python3 scripts/road.py list`), never a sweep.
