---
name: papers-render-audit-stale-red
description: "papers-render-check re-run after 3 months stale shows 225/250 — 21 kv_populate_failed (harness KV class) + 3 no_katex + 1 katex_errors on LieGroup/Distribution/FunctionalIntegral module pages; `make papers-audit | tail` masks the exit code"
metadata: 
  node_type: memory
  type: project
  originSessionId: 5837aa1e-a5bd-44c7-93eb-27bbb737cfc3
  modified: 2026-08-17T02:26:13.109Z
---

**2026-08-16 (post-s848 interactive).** Re-running `make papers-audit` for the
objectivity-geometry V1.1 revision surfaced that `.papers-render-audit.json`
had last been generated **2026-05-24** (232/233 pass). The fresh run: **225/250
pass, 25 fail** — none related to the paper edit (all checked QuantumDarwinism
pages OK, all 5 pillars OK; the paper route was separately verified live).
Failure classes: 21× `kv_populate_failed` (LieGroup/, Analysis/Distribution/,
Analysis/FunctionalIntegral/ module pages — smells like the audit harness's
local wrangler KV population failing, not content), 3× `no_katex`
(incl. `hbt_coherence_test`), 1× `katex_errors`. Red artifact committed
fail-loud (post-6ceed1655 commit).

**Why:** a detector 3 months stale measures drift + its own health on re-run
(the [[new_detector_first_run]] discipline applies to stale detectors too);
21/25 sharing one infra-smelling reason means "audit the audit first" before
chasing 21 content fixes.

**How to apply:** (1) a future pass should reproduce ONE `kv_populate_failed`
page interactively (offline SPA harness, [[offline_spa_render_harness]])
to split harness-bug vs real regression before touching content; (2) NEVER run
`make papers-audit 2>&1 | tail -30` — the pipe masks make's exit 1 and the
output file keeps only 30 lines; run it bare or tee to a file. Related:
[[guards_measure_proxies]], [[project_guards_green_because_blind]].

Also queued from the same session (Mischa's "what demonstrates QD significance"
question): the top follow-up is formalizing **SBS ⇒ hHolevo** — the tree already
has `SpectrumBroadcast.lean` and `ObjectivitySharpness.lean`; the implication is
currently cited prose (Korbicz–Horodecki–Horodecki 2014) and would turn §4's
"the regime objectivity actually lives in" into a theorem.
