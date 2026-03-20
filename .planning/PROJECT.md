# PhysProof Dashboard

## What This Is

The PhysProof live dashboard (physproof.thisness.us) — a modular Cloudflare Worker serving a dependency graph, live activity feed, session journals, and analytics for the PhysProof formal proof project. Built with vanilla JS + esbuild, responsive from 375px to 2560px, with dark/light theming, keyboard accessibility, and OpenGraph previews.

## Core Value

Fast, readable, and usable on any device — it's the public face of PhysProof and the primary way observers follow proof progress.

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
- ✓ Code architecture: split monolithic 5400-line file into 23 ES modules with esbuild pipeline — v2.0
- ✓ Dark/light mode theme with system preference detection and 3-state toggle — v2.0
- ✓ Fix SVG animation CPU spike (GPU-composited opacity-only animations) — v2.0
- ✓ Optimize font loading (async), CDN dependencies (deferred), caching headers — v2.0
- ✓ Mobile-responsive layout across all views (graph, live, learn) — v2.0
- ✓ Accessibility: ARIA labels, keyboard navigation, focus trapping, skip-nav — v2.0
- ✓ SEO: OpenGraph meta tags with dynamic stats, Cache-Control headers — v2.0

### Active

- [ ] Research documentation: structured REFERENCES blocks in lean files, parsed and displayed in node detail panel
- [ ] AI-generated narratives connecting formalizations to empirical research (generated at build/sync time, cached)
- [ ] Reference scanner script integrated into `make end` pipeline
- [ ] Fix layout blank space on left side of graph view
- [ ] Dynamic OG image showing current proof stats
- [ ] Self-host critical fonts (eliminate Google Fonts CDN dependency)
- [ ] Touch pan/zoom on SVG graph

### Out of Scope

- Rewriting the dashboard in a framework (React, Svelte, etc.) — vanilla JS Worker is simpler
- Adding new data sources or API endpoints beyond what exists
- Changing the Lean codebase or proof pipeline
- Redesigning the visual identity — refine, don't reinvent

## Context

**Current architecture (v2.0):** 23 ES module files in `dashboard/src/` bundled by esbuild into a single Cloudflare Worker.
- `api/` — route handlers (sync, session, events, analytics, RSS, reports, diagrams, OG image)
- `html/` — SPA HTML template with inline CSS/JS
- `styles/` — 7 CSS modules (theme.js with `light-dark()`, base.js, components.js, animations.js, graph.js, live.js, learn.js)
- `views/` — graph, live, learn view renderers
- `lib/` — state, helpers, markdown, search, analytics, graph-layout, SVG assets
- 6,314 LOC total

**Tech stack:** Vanilla JS (ES5 in browser), esbuild bundler, Cloudflare Worker + KV, CSS custom properties with `light-dark()`, WAI-ARIA listbox pattern.

**Deploy:** `make deploy` via Cloudflare API + 1Password auth (unchanged since v1.0).

## Constraints

- **Platform**: Cloudflare Worker — must stay within Worker size limits and APIs
- **No framework**: Vanilla JS, esbuild for module bundling
- **Backward compatible**: All existing API endpoints must continue working
- **Deploy process**: `make deploy` must continue to work unchanged

## Key Decisions

| Decision | Rationale | Outcome |
|----------|-----------|---------|
| Audit every file, not just critical path | Comprehensive integrity matters more than speed | ✓ Good — found issues in unexpected places |
| Strict standard: non-trivial or honest sorry | Physics-honest alone allows too much wiggle room | ✓ Good — caught 11 "done" entries that were vacuous |
| Automated checks as deliverable | Prevent regression — one-time audits decay | ✓ Good — env_linter + assert_no_sorry + make end pipeline |
| Keep vanilla JS Worker architecture | No build step complexity, Worker-native | ✓ Good — esbuild added minimal complexity, no framework needed |
| `light-dark()` CSS function for theming | Single declaration per variable, no duplicate :root blocks | ✓ Good — 96%+ browser support, clean maintenance |
| CSS as JS string exports | Keeps build simple, no separate CSS pipeline | ✓ Good — esbuild bundles naturally |
| 2 canonical breakpoints (600px, 1024px) | Consolidate 6 scattered queries into phone/tablet/desktop | ✓ Good — predictable layout behavior |
| List view fallback on phone (<600px) | SVG graph unusable at small widths | ✓ Good — better UX than pan/zoom |
| Bottom tab bar on phone | Thumb-friendly navigation, standard mobile pattern | ✓ Good — replaces hidden nav links |
| WAI-ARIA listbox pattern for graph keyboard nav | Composite widget avoids 55 tab stops | ✓ Good — clean keyboard UX |

---
## Current Milestone: v3.0 Research Documentation

**Goal:** Link formal Lean proofs to their scientific foundations — papers, experiments, textbooks, and open problems — with AI-generated narratives explaining the connection.

**Target features:**
- Structured REFERENCES comment blocks in lean files (PAPER, EXPERIMENT, TEXTBOOK, OPEN)
- Reference scanner extracts and caches references during `make end`
- Node detail panel displays references with one-click links and AI-generated narrative
- Carryover polish: graph blank space fix, dynamic OG image, self-host fonts, touch pan/zoom

---
*Last updated: 2026-03-20 after v3.0 milestone start*
