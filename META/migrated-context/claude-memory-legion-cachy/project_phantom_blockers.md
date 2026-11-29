---
name: Sorry-db phantom blockers
description: All blocked_by tags are category labels (spectral_measure, bf_syntax, matrix_lie) not actual sorry names. DB reports 0 blocked which is technically correct but conceptual deps are untracked.
type: project
originSessionId: e684a80a-989a-4fcb-8a43-e103a3d4ef02
---
**Discovery (maintenance session 2026-04-10):**

Every `blocked_by` field in the sorry-db references category labels like `spectral_measure`, `bf_syntax`, `kolmogorov_complexity`, `matrix_lie` — NOT actual sorry entry names. The DB correctly reports 0 blocked / 106 ready, but 14+ sorrys have conceptual dependencies the tooling cannot track.

Examples:
- 14 sorrys blocked by `spectral_measure` (conceptual, not a sorry entry)
- 5 blocked by `bf_syntax`
- Various blocked by `kolmogorov_complexity`, `matrix_lie`

**Why:** The sorry-scan.sh creates blocked_by from `@dashboard` block metadata, which uses these category tags. When a category-level blocker resolves (e.g., the spectral measure architecture is fixed), there's no automated way to mark all 14 as unblocked.

**How to apply:** Don't trust blocked_by to determine if a sorry is actually workable. All 106 "ready" sorrys ARE ready in the DB sense, but some have deeper conceptual prerequisites. Check the sorry's actual file context before assigning to an agent. Consider creating sentinel entries for major conceptual blockers or a separate `conceptual_blockers` field.
