---
name: project_process_ledger_direction_bug
description: "s746 — process-experiment.py silently defaults every unregistered metric to \"lower is better\"; three experiments carried inverted directions and one had already published a false verdict"
metadata: 
  node_type: memory
  type: project
  originSessionId: 8c886c31-f862-48d7-908a-b17e87004a5a
  modified: 2026-07-27T22:59:35.502Z
---

**s746 — the process-experiment ledger was inverting verdicts.**
`scripts/process-experiment.py log` defaults `direction` to `"lower"` for any
metric with no built-in reader in `METRICS`, and never consults the metric's
name. Three of 26 logged experiments carried an inverted polarity:

- `pexp-742-01 withheld_certificates_that_held` — **had already fired a false
  verdict.** The seven-session certificate-withholding discipline worked, and
  the ledger recorded `0.0 → 1.0` as *regressed*.
- `pexp-705-01`, `pexp-707-01` (`proved_count`) — latent; each would have read
  a rise in proved count as a regression at measure time.

Data corrected for all three (`direction := higher`, verdicts recomputed).
The silent default is kept — changing it would break the established
log-without-direction habit — but `log` now prints a warning naming its own
assumption and the flag that overrides it. Tracked as `pexp-746-01`
(`direction_inverted_experiments`, baseline 3, recheck s752).

**How to avoid re-introducing it:** always pass `--direction higher` when the
metric name describes something you want MORE of (`*_that_held`, `*_count`,
`*_rate` where the rate is a success rate). The `log` warning is the backstop,
not the discipline.

**The generalizable shape.** [[heartbeats-data-source]]'s hb 463 worried about
alarms that cannot stop firing and therefore go unread. This is the mirror
case: an alarm that IS read, IS legible, and is *wrong*. It surfaced only
because the six overdue manual metrics were finally read rather than a seventh
added — using an instrument on a case where you already know the answer is how
you find out it is lying. Related: [[project_teardown_gate_prose_grep_2026_07_13]]
(truth-critical gates must key on structured findings, not prose).
