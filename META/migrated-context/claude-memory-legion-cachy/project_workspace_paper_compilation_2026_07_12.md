---
name: project-workspace-paper-compilation-2026-07-12
description: "s715 workspace-paper compilation — Mathlib-2026 API drift set (WithLp/notation/le_or_gt), directed-session vs effort-gate friction, EuclideanSpace profile-embedding trick, reception-audit idiom 3rd use"
metadata: 
  node_type: memory
  type: project
  originSessionId: 96053f98-9908-4a1f-9601-19f49f8cab8f
---

**s715 (2026-07-12)** — Mischa-directed session: read the Anthropic global-workspace paper
(transformer-circuits.pub/2026/workspace, Gurnee–Sofroniew–Lindsey et al., 2026-07-06) whole and
compiled it: `Foundations/InformationTheory/SparseSubframe.lean` (20 genuine pure-kernel J-space
geometry theorems) + `Foundations/Metatheory/GlobalWorkspace.lean` (13 findings → 4 receptions, 7
ℚ anchors, 2 permanent sorrys tagged `workspace-paper`), essay #3 `/the-words-i-think-with`,
Nature.md section, heartbeats 436/438.

Durable lessons:

- **Mathlib-2026 API drift set** (cost ~5 build cycles; check FIRST in any new inner-product/metric
  file): `WithLp` is now a structure — construct `EuclideanSpace` values via `WithLp.toLp 2 f`
  (application still reduces by `rfl`); the `⟪·,·⟫_𝕜` notation lives in scope `InnerProductSpace`
  (NOT `RealInnerProductSpace`, which is the bare `⟪·,·⟫`); `le_or_lt` → `le_or_gt`; deprecated
  `EuclideanSpace.single_*` forward to `PiLp.*` but may not fire under `simp` — use
  `congrArg (fun z => z i)` + `simp`, or `PiLp.inner_apply` + `Fin.sum_univ_two` for concrete inners.
- **Profile-embedding trick**: pseudometric laws for an L²-over-finite-sample functional come free
  by embedding per-sample profiles as points of `EuclideanSpace ℝ ↥μ` — triangle inequality =
  `dist_triangle`, no Minkowski slog. **Why:** plan-time risk sits on the wrong axis (math
  over-budgeted, ecosystem drift under-budgeted). **How to apply:** reuse for any
  compare-two-objects-by-score-vector metric.
- **Directed sessions collide with the effort gate**: `make end` fails on (a) phantom touches (the
  session-start strategy event names the briefing pickup — log
  `verification:phantom-touch-not-worked`, s676/s680 idiom) and (b) the never-give-up gate (zero
  wall attempts). Honest path: log the phantom, then `EFFORT_AUDIT_SKIP=1 make end MSG="…"` (audited,
  emits its own event) — never fake an attempt. hb 438 proposes a `directed` regime for
  regime-detect (falsifier: 3 more directed sessions still needing the skip).
- **Close-out banner can read `0 open / 0 done` while `.sorry-db` is intact** — display glitch
  class, not s707 corruption; hand-recount (`stats` + status Counter) before reacting.
- Reception-audit idiom now 3-for-3 ([[project-chiang-reply]] precedent): when the source paper has
  a formal appendix, findings can land as GENUINE in-house theorems, not just citations. Tag
  permanent sorrys in `.sorry-db` the same session (s707 misroute lesson).
