---
name: feedback_workflow_synthesis_fail_closed
description: Workflow verification synthesis must be fail-closed — a null/rate-limited agent silently passes a holes===0 check
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 85a314a4-70b0-4904-bec6-b0123c885533
---

**s673** — When a Workflow `agent()` hits a terminal/rate-limit error it returns
`null`. If the stage does `.then(v => ({...v, lens: l.key}))`, that becomes
`{lens}` (a truthy object with **no verdict field**), which **survives
`.filter(Boolean)`**. A synthesis that then computes `holes = results.filter(r =>
r.attack_succeeded || badVerdicts.includes(r.verdict))` returns `holes.length === 0`
*vacuously* — so the workflow reports `all_genuine: true` / GENUINE while having
verified **nothing**. This actually happened: the abelian-lift adversarial verify's
first run came back GENUINE with all three agents rate-limited to null; only the
`<failures>` block in the task-notification revealed it.

**Why:** absence and success look identical to a naive aggregator — the exact
"green light that means *nothing happened*, not *all clear*" trap (cf. the s664
provenance recount). Schema-validated structured output does NOT save you: validation
only fires when an agent *returns*; a dead agent returns null, never reaching the
schema.

**How to apply:** make every verification-workflow synthesis **fail-closed**:
- Filter on a *real verdict field*, not `Boolean`: `const real = results.filter(r => r && typeof r.verdict === 'string')`.
- Require completeness: `const complete = real.length === expected.length` and only emit a pass when `complete && holes.length === 0`; otherwise return `verdict: 'UNVERIFIED'`.
- Treat the task-notification `<failures>` list as load-bearing — if agents died, re-run (transient rate-limits clear in ~30–60s) before trusting any green.

Related: [[project_honesty_validation_audit_2026_06_16]] (suspect-the-green thread),
heartbeat 381.
