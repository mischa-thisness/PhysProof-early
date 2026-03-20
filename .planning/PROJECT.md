# PhysProof Dashboard Overhaul

## What This Is

A comprehensive audit, optimization, and feature expansion of the PhysProof live dashboard (physproof.thisness.us). The dashboard is a single Cloudflare Worker (~5400 lines) serving a dependency graph, live activity feed, session journals, and analytics for the PhysProof formal proof project. This milestone modernizes it: responsive mobile layout, dark/light theming, performance fixes, code architecture improvements, and accessibility.

## Core Value

The dashboard must be fast, readable, and usable on any device — it's the public face of PhysProof and the primary way observers follow proof progress.

## Requirements

### Validated

- ✓ Complete audit of all 61 `.lean` files for dishonesty categories — v1.0
- ✓ Severity-ranked issue list (CRITICAL/HIGH/MEDIUM/WEAK/LOW) for 39 findings — v1.0
- ✓ `#print axioms` sweep on every milestone theorem — v1.0
- ✓ Fix all CRITICAL issues (sorry'd types, sorry'd instances, poisoned morphisms) — v1.0
- ✓ Fix all HIGH issues (vacuous theorems strengthened to real statements) — v1.0
- ✓ Strengthen MEDIUM/WEAK issues (W6 Poincare covariance, W3 forward light cone, hasClassicalLimit Schwinger-Dyson) — v1.0
- ✓ Automated env_linter catches vacuous proofs at build time — v1.0
- ✓ 145 assert_no_sorry guards protect resolved theorems — v1.0
- ✓ make end pipeline warns on new True conclusions — v1.0

### Active

- [x] Mobile-responsive layout across all views (graph, live, learn) — Validated in Phase 07
- [x] Dark/light mode theme with system preference detection and manual toggle — Validated in Phase 06
- [ ] Fix layout blank space on left side of graph view
- [x] Fix SVG animation CPU spike (rainbow-flow, node-spin-color, ant swarm) — Validated in Phase 06
- [x] Code architecture: split monolithic 5400-line file into logical modules — Validated in Phase 05
- [x] Accessibility: ARIA labels, keyboard navigation, focus management — Validated in Phase 08
- [x] Performance: optimize font loading, CDN dependencies, caching headers — Validated in Phase 06
- [x] SEO/sharing: OpenGraph meta tags for link previews — Validated in Phase 08

### Out of Scope

- Rewriting the dashboard in a framework (React, Svelte, etc.) — keep it as vanilla JS Cloudflare Worker
- Adding new data sources or API endpoints beyond what exists
- Changing the Lean codebase or proof pipeline
- Redesigning the visual identity (colors, typography choices) — refine, don't reinvent

## Context

**Current architecture:** Single `dashboard/src/index.js` Cloudflare Worker containing:
- ~160 lines of embedded essays (Fun-100-Done, Crazy-200-Done)
- API route handlers (sync, session, events, analytics, RSS, reports, diagrams)
- Full SPA HTML/CSS/JS inline as template literals
- Graph layout coordinates, fallback node data
- Markdown renderer, semantic search, analytics modal
- Privacy policy page

**Known issues:**
- Only 4 `@media` queries, mostly hiding elements rather than reflowing
- ~~No light theme~~ — Phase 06: dark/light/auto with system detection and 3-state toggle
- ~~`rainbow-flow` animates `stroke-dashoffset`~~ — Phase 06: rewritten to opacity-only GPU-composited
- ~~`node-spin-color` cycles fill colors~~ — Phase 06: rewritten to opacity pulse
- ~~3 elaborate ant swarm animations with `will-change`~~ — Phase 06: `will-change: left` removed
- ~~External CDN loads blocking first paint~~ — Phase 06: font async, DOMPurify deferred
- No OG meta tags, no ARIA attributes

**Deploy:** `make deploy` via Cloudflare API + 1Password auth

## Constraints

- **Platform**: Cloudflare Worker — must stay within Worker size limits and APIs
- **No framework**: Vanilla JS, esbuild for module bundling (Phase 05)
- **Backward compatible**: All existing API endpoints must continue working (sync scripts depend on them)
- **Deploy process**: `make deploy` must continue to work unchanged

## Key Decisions

| Decision | Rationale | Outcome |
|----------|-----------|---------|
| Audit every file, not just critical path | Comprehensive integrity matters more than speed | ✓ Good — found issues in unexpected places |
| Strict standard: non-trivial or honest sorry | Physics-honest alone allows too much wiggle room | ✓ Good — caught 11 "done" entries that were vacuous |
| Automated checks as deliverable | Prevent regression — one-time audits decay | ✓ Good — env_linter + assert_no_sorry + make end pipeline |
| Keep vanilla JS Worker architecture | No build step, instant deploy, Worker-native | — Pending |

---
*Last updated: 2026-03-20 after Phase 08 completion — v2.0 milestone complete*
