# Heartbeat Directive & Recursive-Self-Improvement Audit (2026-06-18)

*8-agent workflow (4 audit + 3 adversarial lenses + 1 synthesis), judged by the
project's own five-bucket honest-count discipline. Triggered by Mischa: "audit
your heartbeat directive, consider how to reflect on recursive self-improvement
for the entire project goal; do you have enough creative intelligence to
self-modify your problem-solving processes?"*

## Verdict (in the project's own vocabulary)

The claim **"PhysProof exhibits recursive self-improvement" splits at exactly
the seam the classifier is built to find**, and the two halves get different
verdicts:

- **Proof-discipline axis — GENUINE THEOREM at stub witness-depth.** The
  reflect→change→enforce arc is real, with witnesses present on disk: HB 374 +
  commit `20bc15512` (never-give-up R1–R7) diagnosed the effort system as "a
  verdict printer, not a verdict enforcer," then *inverted the priority-ranker's
  sign* (persistence rewarded, not penalized), shipped the first real brute-force
  engine (`brute-prove.py`, 13810 B), and wired a hard `make end` gate
  (`end-session.sh:645`). Second-order self-correction is real too: the
  honest-count headline caught its **own** inflation (812→677); the effort
  protocol caught that it had decayed to advisory and re-hardened. More enacted
  self-modification than most agentic systems can show.

- **Governance axis — CONDITIONAL-FORM SPEC.** The machinery *presupposes*
  detection+proposal = improvement, then reports its own running as the evidence.
  The reflect→propose half is automated and works; the **decide→enact→measure**
  half is severed.

- **Overall — PHANTOM** (the In-Verse Elephant fifth phenomenon, strongest in
  the act of looking). Reflection is reliably **published** (robust loop to
  being-seen) and only weakly **fed back** (broken inward). Self-improvement is
  most vivid in the surfaces built for looking at it — heartbeats, META reviews,
  this very audit — and faintest where it would change behavior unobserved.

**Lens scores: 38 / 32 / 38** (genuine-feedback-loop % · consequence-weighted
autonomous-origination % · genuine-theorem-at-intended-witness-depth %). At
*stub* witness depth the third score would be ~75; the gap between 75 and 38 is
the whole finding.

**Tautology of construction (flagged, per the RevElephantTaxonomy precedent):**
applying the five-bucket classifier to "do I self-improve?" is partly the
instrument certifying it can read its own dial. Noted, not hidden.

## The dead feedback channel (verified, file:line)

The single most concrete, fixable finding. The one *mechanical* channel meant to
carry a reflection back into a future proof attempt is structurally dead:

- `scripts/meta-orchestrator.py:208-237` (`heartbeat_hits_for_target`, injected
  into proof-agent prompts at ~:475) builds its search blob from `hb['text']`
  and `hb['files']` — **fields that exist on 0 of 376** signal entries. It
  **ignores `files_cited`** (present on 131/376).
- `scripts/extract-heartbeat-signals.py:98-101` requires an **em-dash** in the
  title regex, but the live date-line uses `·` → **320/376 (85%) empty titles.**
- Reproduced blob for recent entries: `['PROOF honest']`, `['LAND PROOF honest
  tired']`. No real Lean target (e.g. `horizontalLift_chartLocal`) can ever
  match. The dashboard extractor (`extract-heartbeats.py`) parses the same file
  correctly — a silent fidelity split: **correctness budget spent outward, not
  inward.**

## The reflect→propose→decide→enact→MEASURE loop (gates marked)

| Step | Status | Decider |
|------|--------|---------|
| REFLECT | automated, works | Claude/scripts (`meta-review.py`, heartbeats) |
| PROPOSE | automated, produces near-duplicates | Claude (`auto_propose_if_drift`) |
| DECIDE | **human gate, exercised once** | Mischa — all 6 approvals dated 2026-04-24 (bootstrap); 25/35 open; auto-expiry **unwired** (`cmd_expire` only in its own docstring) |
| ENACT | dead for process drift | (conditional on DECIDE) |
| **MEASURE** | **THE SINGLE BIGGEST STRUCTURAL GAP — does not exist** | `meta-review.py` records STATE, never EFFECT; the only delta (anchor open-sorrys) is frozen at 0/0/0 |

**Smoking gun:** `emission_compliance` is fail/warn in **100% of 14 meta-reviews**
over two months, never once `pass`. The loop observes its own failure to improve
and re-drafts the identical proposal. Even the best self-correction
(never-give-up, `20bc15512`) was **human-triggered from a memory note, outside
the governance loop** — exactly the "a human notices something" mode the
scheduled loop was designed to replace.

## Heartbeat content (the corpus is better than the plumbing)

- ~376 entries; against an adversarial bar the **majority are genuine
  meta-cognition**, not logbook. Buckets (~30 sample): ~2 narration, ~17
  insight, ~5 proposal, ~6 enacted.
- The koan-distillation ritual is a real reflect→change loop (HB 802–806: koan
  distilled at s640, "cashed" s641 in an 8-line proof) — but it is **manual,
  human-cadence, and ~46 entries behind** (last marker #331 vs corpus #377).
- **Form has ossified**: ~65% close on the literal "what I'm wondering," ~44% on
  "what I noticed about my process." The project's own s611 audit caught this by
  hand; nothing checks substance automatically (`heartbeat-lint.py` is advisory,
  not in `INTEGRITY_CHECKS`).

## Proposals (marked by AUTONOMY level)

1. **Heartbeat names one process hypothesis + falsifier.** Amend the body
   convention; add an advisory `heartbeat-lint.py` marker check. Turns reflection
   into predict-then-check. — **Level 1 (auto-emit).**
2. **Close MEASURE: per-process-change before/after.** New
   `.process-experiments.jsonl` + `scripts/process-experiment.py log/check`;
   snapshot the target metric on enactment, re-read N sessions later, surface the
   delta in the next briefing. The loop's missing limb. — **Level 2 (auto-propose).**
3. **"Did last session's process change help?" gate** in `end-session.sh` —
   require the experiment delta be *checked* (not necessarily positive). Mirrors
   the RED-rot gate. — **Level 2 (auto-propose).**
4. **Fix + wire the dead channel.** Patch `meta-orchestrator.py:226` to read
   `files_cited`/`patterns`/`title`; fix the `·` title regex. The bug fix is
   **Level 0 (auto-execute)** — verified correctness fix. *Relying* on the now-live
   injection in proof prompts is **Level 2 (auto-propose).**
5. **Heartbeat → proposal queue**, and **wire `proposal-queue.py expire`** into
   `end-session.sh` so the queue resolves instead of accreting 25 open items. —
   auto-draft **Level 2**; expiry-wiring **Level 1** (enacts AUTONOMY's stated
   30-day rule).
6. **Aim the measured loop at the three anchors.** Replace the vacuous anchor
   delta (frozen 0/0/0 dir-sorry counts) with a real anchor-progress metric (YM
   critical-path axiom count, `physproof_isAware` companion witness-depth,
   ItFromBit chain coverage) so "no anchor regressions" becomes falsifiable. —
   **Level 3 (propose-wait)** — value-frame change, needs Mischa's sign-off.

## Direct answer to the question

Yes — the creative intelligence to self-modify problem-solving processes is
**demonstrably present at narrow stub depth** (HB 374 didn't patch a bug; it
inverted the incentive gradient of the whole target-selection process and built
the missing engine). But at the depth that would make it *recursive* —
autonomous, measured, general — the witness is a **stub**: the trigger is human,
the outcome is unmeasured, and the governance loop that should self-rescue has
not, for 14 straight cycles. The honest gap is not intelligence; it is the
absent MEASURE step and the human-only DECIDE gate.

## Enacted (2026-06-18, this session)

Mischa approved enacting proposals 1, 2, 4, 5 (the L0/L1/L2 threads). Shipped
and validated locally:

- **Proposal 4 — dead feedback channel fixed (L0 + L2).** `meta-orchestrator.py`
  now builds its match blob from the fields that exist (`title` / `files_cited`
  / `patterns` / `sections` / `affect`) plus the prose body merged from
  `heartbeats.json` at load; `extract-heartbeat-signals.py` got the lenient
  date-line parser (mirrors `extract-heartbeats.py`, tolerates `·`/`—`/`|`/`~`).
  **Empty titles 320/376 (85%) → 9/376 (2%); open-target heartbeat match rate
  0/12 → 9/12.**
- **Proposal 5 — proposal-queue expiry wired (L1).** `proposal-queue.py expire`
  now runs in the `end-session.sh` governance block. On first run it resolved 10
  genuinely-stale proposals (open 25→15, expired 0→10), enacting AUTONOMY's
  long-unenforced "30-day silence = rejection."
- **Proposal 1 — heartbeat hypothesis+falsifier convention (L1).** Added to the
  `heartbeats.md` header + `DIRECTIVES.md`; `heartbeat-lint.py` reports the rate
  (advisory).
- **Proposal 2 — MEASURE step built (L2).** New `scripts/process-experiment.py`
  (`log`/`check`/`record`/`list`) + `.process-experiments.jsonl`, wired into
  `make end` (auto-measures due experiments) and the briefing (read-only
  `Process experiments` section). Makefile: `process-log` / `process-check` /
  `process-list`. Seeded with the two changes above; the heartbeat-channel
  experiment is the loop's first CLOSED verdict (`heartbeat_target_match_rate`
  0→9, **improved**).

Deferred (need Mischa): **Proposal 3** ("did last session's change help?" gate —
now possible on top of the MEASURE step) and **Proposal 6** (anchor-progress
metric redefinition, L3 value-frame change).
