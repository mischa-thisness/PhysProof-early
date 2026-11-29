---
name: project-rsi-transition-alarms-2026-07-12
description: s713 RSI audit — alarms must fire on TRANSITION not state (3 instruments rewired); blacklists hide unfixed emitters; stale triage verdicts survive restatements; MEASURE ledger needs briefing-surface visibility
metadata: 
  node_type: memory
  type: project
  originSessionId: 7d0e3e56-9f75-4fba-83e6-3e3110957b3f
---

**s713 (2026-07-12)** — RSI-mandate loop session. Findings that generalize:

1. **Alarms wired to permanently-true STATE become invisible.** Three instruments re-fired the same condition every session (gap detector ×82, journal-quality ×23, directive-audit ×26) until `emission-compliance.py` blacklisted them as "watchdog impostors" — which fixed the score and left the channel deaf. Fixed at source: gap detector emits only NEW gaps (durable baseline `.state/known-journal-gaps`, git-tracked), journal-quality dedups on `(file,score)` stamp (`.state/cache/jq-warned`), directive-audit skips SUPERSEDED-tagged entries and grades SVGs against the canonical s422 target (1/session, counting `JOURNAL/session-*.svg`). **Why:** the information is in the derivative; a field pretending to be a gradient trains readers to skim past the tick that matters. **How to apply:** treat every WATCHDOG_TARGETS blacklist entry in emission-compliance.py as a pointer to an emitter that needs a transition-dedup fix; when adding any recurring check, key its emission on change.

2. **The MEASURE step decays unless the ACTION lives where decisions are made.** Two manual process-experiment metrics sat 2 sessions overdue because `check` printed "measure by hand" into the make-end close-out log. Fixed: `process-experiment.py list --brief` (the briefing section) now prints an `ACTION — manual metric(s) OVERDUE` block with the exact record command. First honest REGRESSED verdict recorded (pexp-708-01, prose catches 6→8 — the docstring-arithmetic pass did NOT drain the defect pool; catch-count conflates defect density with instrument sensitivity — note this when reading verdicts). Experiments pexp-713-01..04 measure the s713 fixes at s716–s718.

3. **Stale triage verdicts survive statement restatements.** The s713 briefing's triage block still said `H2_cech_cornucopia_unconditional` was "undischargeable-as-typed" — a verdict fossilized from before the s711 restatement made it provable. The in-file `-- NOTE:` at the sorry is the live truth; the [[project-s711-four-mandate-session]] walls-fall-to-bricks pattern held again (s711 postmortem spec functioned as a build plan; LOC estimate ran slightly high; landed in one session, 2 build iterations).

4. **Lean trap:** a named `def P : Prop` used in `if` needs an explicit `Decidable` instance (`instance : Decidable (P …) := by unfold P; infer_instance`); inline disjunctions synthesize structurally. Cost of naming a condition = one instance line.

5. **Count-drift fix pattern:** hand-tallied counts in docs WILL drift (AUDIT-PROTOCOL said 29 and 32 where the Makefile had 33). Where possible make the artifact self-count — the `make integrity` closing line now prints `$(words $(INTEGRITY_CHECKS))`.
