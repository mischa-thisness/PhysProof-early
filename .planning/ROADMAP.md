# Roadmap: PhysProof Dashboard

## Milestones

- ✅ **v1.0 Proof Integrity Audit** — Phases 01-04 (shipped 2026-03-18)
- ✅ **v2.0 Dashboard Overhaul** — Phases 05-08 (shipped 2026-03-20)
- 🚧 **v3.0 Research Documentation** — Phases 09-11 (in progress)

## Phases

<details>
<summary>v1.0 Proof Integrity Audit (Phases 01-04) — SHIPPED 2026-03-18</summary>

Phases 01-04 completed. 4 phases, 11 plans.

</details>

<details>
<summary>v2.0 Dashboard Overhaul (Phases 05-08) — SHIPPED 2026-03-20</summary>

- [x] Phase 05: Architecture + Performance Foundation (2/2 plans) — 2026-03-19
- [x] Phase 06: Theming + Animation Performance (2/2 plans) — 2026-03-20
- [x] Phase 07: Mobile Responsiveness (2/2 plans) — 2026-03-20
- [x] Phase 08: Accessibility + SEO (2/2 plans) — 2026-03-20

4 phases, 8 plans. Split monolith -> 23 modules, dark/light theme, GPU animations, responsive 375px-2560px, a11y + OG tags.

</details>

### v3.0 Research Documentation (In Progress)

**Milestone Goal:** Link formal Lean proofs to their scientific foundations -- papers, experiments, textbooks, and open problems -- with AI-generated narratives explaining the connection. Plus carryover polish.

- [x] **Phase 09: Reference Infrastructure** - Scanner, pipeline integration, and KV storage for structured reference data (completed 2026-03-20)
- [x] **Phase 10: Dashboard References + Polish** - Reference display in detail panel, graph fix, OG image, fonts, touch support (completed 2026-03-20)
- [x] **Phase 11: AI Narratives** - Claude Opus 4.6 narrative generation via `make narratives`, cached in KV (completed 2026-03-21)

## Phase Details

### Phase 09: Reference Infrastructure
**Goal**: Reference data flows from lean files to KV storage, available via API
**Depends on**: Nothing (first phase of v3.0)
**Requirements**: REF-01, REF-02, REF-03, REF-04
**Success Criteria** (what must be TRUE):
  1. Lean files contain `/- REFERENCES ... -/` blocks with typed entries (PAPER, EXPERIMENT, TEXTBOOK, OPEN) and at least 5 key files have populated blocks
  2. Running `python3 scripts/scan-references.py` produces a valid `.references-db` JSON file containing all references keyed by file path
  3. Running `make end` includes reference scanning and pushes reference data to the dashboard KV store
  4. Hitting `/api/references` on the live dashboard returns the stored reference JSON
**Plans**: 2 plans

Plans:
- [x] 09-01-PLAN.md — Scanner script + 10 lean files seeded with REFERENCES blocks
- [x] 09-02-PLAN.md — Pipeline integration (end-session.sh, push-dashboard.sh, routes.js, Makefile)

### Phase 10: Dashboard References + Polish
**Goal**: Users see structured references in node detail panels, and carryover polish items ship
**Depends on**: Phase 09
**Requirements**: REF-05, FIX-01, OG-01, FONT-01, TOUCH-01
**Success Criteria** (what must be TRUE):
  1. Clicking a node with references shows typed badges (paper/textbook/experiment/open) with clickable links and relevance text in the detail panel
  2. Graph view renders without blank space gap on the left side
  3. Sharing a dashboard link on social media shows an OG preview image with current proof stats (open/done counts)
  4. Dashboard loads fonts without any request to fonts.googleapis.com (self-hosted or Cloudflare Fonts)
  5. Users can pan and zoom the SVG graph using touch gestures on mobile and tablet
**Plans**: 2 plans

Plans:
- [x] 10-01-PLAN.md — Reference badge rendering in detail panel (CSS + renderDetail refData.files wiring)
- [ ] 10-02-PLAN.md — Graph blank space fix, dynamic OG image, font self-hosting, touch pan/zoom

### Phase 11: AI Narratives
**Goal**: Each node with references has an AI-generated narrative connecting the formalization to its scientific context
**Depends on**: Phase 09
**Requirements**: REF-06, REF-07, REF-08
**Success Criteria** (what must be TRUE):
  1. Running `make narratives` generates explanatory text for nodes with references using Claude Opus 4.6
  2. `make narratives` is a standalone command, fully independent of `make end` (does not slow the session-end pipeline)
  3. Generated narratives appear in the node detail panel alongside the structured references
**Plans**: 2 plans

Plans:
- [x] 11-01-PLAN.md — Narrative generation script (`generate-narratives.py`) and `make narratives` command
- [ ] 11-02-PLAN.md — Narrative KV storage, /api/narratives endpoint, and detail panel rendering

## Progress

**Execution Order:**
Phases execute in numeric order: 09 -> 10 -> 11
(Phase 10 and 11 both depend on 09 but are ordered sequentially for simplicity)

| Phase | Milestone | Plans Complete | Status | Completed |
|-------|-----------|----------------|--------|-----------|
| 01-04 | v1.0 | 11/11 | Complete | 2026-03-18 |
| 05-08 | v2.0 | 8/8 | Complete | 2026-03-20 |
| 09. Reference Infrastructure | v3.0 | 2/2 | Complete | 2026-03-20 |
| 10. Dashboard References + Polish | 2/2 | Complete    | 2026-03-20 | - |
| 11. AI Narratives | 2/2 | Complete    | 2026-03-21 | - |

---
*Roadmap created: 2026-03-19*
*Last updated: 2026-03-21*
