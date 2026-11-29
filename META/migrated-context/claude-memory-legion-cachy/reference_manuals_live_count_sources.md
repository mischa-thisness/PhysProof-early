---
name: reference_manuals_live_count_sources
description: "Source-of-truth JSON files for live counts; the 4 operating manuals were de-hardcoded in s579 — don't re-hardcode counts in them"
metadata: 
  node_type: memory
  type: reference
  originSessionId: 9e96bf61-b6f9-4b60-96a1-e06c9c30f52c
---

s579 audit & optimize of AUTONOMY/DIRECTIVES/PROTOCOLS/OPERATIONS.md replaced
every drift-prone hardcoded live count with a pointer to its source-of-truth
file. **Do not re-hardcode these counts in the manuals** (they were stale within
~130 sessions: OPERATIONS claimed done=803/genuine=714/axioms=123/nodes=240 when
live was 811/723/122/253, and a self-contradictory "≈1.86 exceeding the 2.20
target"). Metric → source-of-truth:

- headline done / genuine / specified / axiom-discharged / vacuous → `.proof-kind-summary.json` (`make honesty`); also mirrored into CLAUDE.md § Current Project State
- axiom total + L2/L3/L4/L5 stratification + per-node trust avg (target ≥ 2.20) → `.axiom-stratification.json` (`make stratification`)
- conditional-form ("specified") count → `.conditional-form-report.json` (`make conditional-form`)
- dashboard node total → `.paradigm-data.json` / `.axiom-stratification.json` `stats.nodes_total`
- papers coverage (narrow 225/242) → `.papers-coverage-audit.json` `surface1.with_paper_link`
- experiment benchmark + Validation file count → `data/experiment-benchmark.json` (`make benchmark`); `find PhysProof/Validation -name '*.lean'` = 61 at s579 (recursive, not top-level glob which gives 18)

AUTONOMY.md is now at contract **v1.4** (was stale-headed "1.0" since v1.1). It
lists **eleven** invariants (#11 added v1.1/s320), not ten. See [[project_concurrent_committer_main]]
before committing manual edits (shared git index).

## Former index line (preserved verbatim at the s646 trim)

- [reference_manuals_live_count_sources.md](reference_manuals_live_count_sources.md) — **s579** — the 4 operating manuals were de-hardcoded (counts → source-of-truth JSON); metric→file map; AUTONOMY now v1.4 / eleven invariants. Don't re-hardcode live counts in the manuals.
