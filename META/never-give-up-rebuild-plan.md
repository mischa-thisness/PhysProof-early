# Never-Give-Up Rebuild — implementation plan (2026-06-18)

**Origin.** Audit of effort/attempt procedures (session: proof-target-exhaustion-strategy).
Mischa directive: *"keep trying on the hard problems, never give up, try numerous
variations, brute force if need be."* Approved scope: **full rebuild R1–R7** + all three
brute-force engines (Lean tactic sweep + AXLE tools + real parallel dispatch).

## Root cause (audit verdict)
The effort system is **descriptive, not prescriptive**: it computes a RED "keep trying"
verdict and nothing acts on it. The loop's ranker actively *buries* hard targets. Result:
all 12 attackable open targets frozen byte-for-byte across 30+ commits, max 3 attempts vs a
5-attempt floor, 0 probes.

### Five confirmed anti-persistence mechanisms (file:line)
- **M1** RED discarded at make end — `end-session.sh:351` (`effort-check … > /dev/null 2>&1`);
  only gate is `effort-session-audit.py --strict` (`:645` / `audit.py:328`), which checks
  "touched-but-unlogged" → rewards NOT touching hard targets. `EFFORT_AUDIT_SKIP=1` bypass.
- **M2** No rot detector. `.sorry-db` has no `last_attempt_session`.
- **M3** Priority ranker penalizes persistence — `next-target.py:160` /
  `contagion-priority.py:111`: `base = blocks*10 - diff*3 - attempts*2 - stuck*5`
  ("diminishing returns"). Every attempt + difficulty point lowers rank.
- **M4** Exhausted-target gate is one-way — `meta-orchestrator.py:295-313` (≥3 empty
  dispatches → skip "until manually revisited"); "5-session cooldown" (`:770`) is prose only.
- **M5** Brute-force is theater — `parallel-prove.sh:375-405` launches nothing, writes prompt
  files, prints manual instructions, *still logs a `parallel:dispatch` ladder-5 credit*. AXLE
  (disprove/sorry2lemma/repair_proofs) dormant. No tactic sweep exists.

### Refuted (do NOT "fix" — they're fine)
LAND/HOUSEKEEPING regime is not a giving-up hatch; token bail-table does not override the
5-attempt floor (floors are conjunctive); "marginal return dropped" doesn't override RED;
inv-#11 pivot is behavior not an encoded rule. Verdict-engine + classifier logic are sound.

## STATUS: ALL COMPLETE (2026-06-18) — verified, working tree dirty, NOT yet committed

R1–R7 all implemented + tested end-to-end. Headline: honest open count 23→**12**
(11 permanent admissions de-conflated); all 12 attackable now show **0 real
attempts** (every prior "attempt" was a `verification:`/POSTMORTEM bail) and are
forced RED; ranker + rot detector + briefing + PROOF-regime all point at the
most-neglected target (`horizontalLift`); `make brute` runs a real tactic sweep
(live-tested: edit→build→detect→revert, byte-identical revert confirmed);
`make end` now blocks on RED-rot (this tooling session correctly exempt).
New files: `scripts/_persistence_score.py`, `scripts/effort-rot.py`,
`scripts/brute-prove.py`. New make targets: `brute`, `rot`.

## Build order (each = its own tested commit)

- [x] **R6 data hygiene** (safest, foundational)
  - Add `permanent` to status vocabulary: `update-sorry.py` choices, `_sorry_stats.py`,
    `sorry-scan.sh` stats block, any `status in (...)` active-target filters.
  - Reclassify the 11 `permanent-by-design`-tagged entries: `status: stuck → permanent`.
    (They are: sun_alphabetization_closure_open, sun_honest_classifier_absent,
    sun_empirical_self_coupling_open, first_person_voice_tension, structural_weightiness_gap,
    compression_is_not_understanding, optimal_compressor_unrealizable,
    loss_minimization_is_not_agency, is_implies_ought_gap, predicate_extension_gap,
    vagueness_ontological_gap.)
  - `effort-check.py cmd_write_json`: set `raw_verdict='N/A'` for permanents (no latent RED).
  - Test: `make scan` preserves `permanent`; effort summary clean; stuck count → genuine.
- [ ] **R5a stop fake-dispatch credit** — `parallel-prove.sh`: don't log a `parallel:dispatch`
  attempt when no agent actually ran.
- [ ] **R3 flip priority sign** — `next-target.py` + `contagion-priority.py`: replace
  `- attempts*2` with a *below-floor boost* (targets under 5 attempts ranked UP, proportional
  to deficit) + *staleness boost* (sessions since last real attempt); difficulty neutral, not
  a penalty. Keep contagion/blocks. Test ranking puts the frozen 12 at the TOP.
- [ ] **R2 rot detector** — `attempt-log.py` records `last_attempt_session` into `.sorry-db`;
  new `scripts/effort-rot.py` computes sessions-since-last-real-attempt per attackable RED
  target, names the single most-neglected as mandatory next pickup; wire into briefing +
  regime-detect.
- [ ] **R1 hard RED gate** — `effort-session-audit.py`: new check "attackable RED target
  exists and session advanced zero RED targets with a real (non-bail) attempt" → exit 1;
  wire in `end-session.sh` alongside the existing touched-but-unlogged check. Keep
  `EFFORT_AUDIT_SKIP=1` emergency bypass (logs a feed event).
- [ ] **R4 exhausted→escalate** — `meta-orchestrator.py`: ≥3 empty dispatches no longer skips;
  it escalates strategy (brute sweep / AXLE / decomposition / statement re-verify). True dead
  end requires a real postmortem + named decomposition, never silent exclusion.
- [ ] **R5b real brute-force engines**
  - `scripts/brute-sweep.py` (or lean-driver): auto-try exact?/apply?/aesop/omega/simp_all/
    decide/polyrith on a target's goal, in-process, log real outcomes.
  - Wire AXLE: actually call sorry2lemma/disprove/repair_proofs on RED targets (not just the
    "oracle ACTIVE" banner).
  - Real parallel dispatch: the loop spawns N agents w/ distinct strategies via Agent/Workflow.
- [ ] **R7 close self-service exits + docs**
  - "STATEMENT/VACUOUS-blocked" reason requires a committed counterexample/`example` to exempt.
  - One POSTMORTEM ≠ permanent GREEN; re-attempt obligation resets after N sessions.
  - `EFFORT-PROTOCOL.md`: encode never-give-up + brute-force + rot-pickup as **binding rules**.

## Invariants to preserve
- Never break `make end` / `make scan` / the autonomous loop.
- Honesty: a logged attempt must reflect real work; bail must be earned.
- Permanents (paper admissions) stay permanent — they are NOT targets.
