# Roadmap: PhysProof Dashboard Overhaul

## Milestones

- ✅ **v1.0 Proof Integrity Audit** - Phases 01-04 (shipped 2026-03-18)
- 🚧 **v2.0 Dashboard Overhaul** - Phases 05-08 (in progress)

## Phases

<details>
<summary>v1.0 Proof Integrity Audit (Phases 01-04) - SHIPPED 2026-03-18</summary>

Phases 01-04 completed. 4 phases, 11 plans.

</details>

### v2.0 Dashboard Overhaul

- [x] **Phase 05: Architecture + Performance Foundation** - Split monolith, set up build pipeline, extract hardcoded colors to CSS vars, add reduced-motion support (completed 2026-03-19)
- [x] **Phase 06: Theming + Animation Performance** - Dark/light theme with system detection and toggle, fix CPU-heavy SVG animations, optimize font loading (completed 2026-03-20)
- [x] **Phase 07: Mobile Responsiveness** - Responsive layout across all views down to 375px, adaptive graph, touch-friendly controls (completed 2026-03-20)
- [x] **Phase 08: Accessibility + SEO** - ARIA labels, keyboard navigation, focus management, OpenGraph tags, caching headers (completed 2026-03-20)

## Phase Details

### Phase 05: Architecture + Performance Foundation
**Goal**: The codebase is modular, builds via esbuild, deploys correctly, and all colors are CSS custom properties ready for theming
**Depends on**: Nothing (first phase of v2.0)
**Requirements**: ARCH-01, ARCH-02, ARCH-03, ARCH-04, PERF-02
**Success Criteria** (what must be TRUE):
  1. Dashboard source is split into multiple files in `dashboard/src/` with clear module boundaries (API, views, styles, data)
  2. Running `make deploy` produces a working production dashboard from the new file structure with zero behavior change
  3. All hardcoded hex color values in JS-generated HTML/SVG are replaced with CSS custom properties (grep for inline hex returns fewer than 10 matches)
  4. Users with `prefers-reduced-motion: reduce` see a static dashboard with no continuous animations
**Plans:** 2/2 plans complete

Plans:
- [ ] 05-01-PLAN.md -- Split monolith into ES modules, set up esbuild pipeline, update deploy
- [ ] 05-02-PLAN.md -- Extract hex colors to CSS custom properties, add reduced-motion kill switch

### Phase 06: Theming + Animation Performance
**Goal**: Users can view the dashboard in dark or light mode, and animations run efficiently on all devices
**Depends on**: Phase 05 (colors must be CSS vars before theming can work)
**Requirements**: THEME-01, THEME-02, THEME-03, THEME-04, THEME-05, PERF-01, PERF-03, PERF-04
**Success Criteria** (what must be TRUE):
  1. Dashboard loads in the user's system-preferred color scheme (dark or light) without flash of wrong theme
  2. User can toggle between dark and light mode via a visible control, and the preference persists across browser sessions
  3. All three views (graph, live, learn) render correctly in both themes -- no hardcoded dark-only colors leaking through
  4. SVG graph idle CPU usage stays below 5% (rainbow-flow, node-spin-color, ant swarm fixed)
  5. Fonts load without blocking first paint (no layout shift from font swap)
**Plans:** 2/2 plans complete

Plans:
- [ ] 06-01-PLAN.md -- Theme infrastructure: light-dark() CSS vars, FOUC prevention, toggle button, async fonts
- [ ] 06-02-PLAN.md -- Color migration: hex-to-var() in base.js/shell.js, GPU animation rewrites, visual verification

### Phase 07: Mobile Responsiveness
**Goal**: The dashboard is fully usable on phones and tablets
**Depends on**: Phase 05 (modular CSS structure), benefits from Phase 06 (theme-aware colors)
**Requirements**: MOBILE-01, MOBILE-02, MOBILE-03, MOBILE-04, MOBILE-05
**Success Criteria** (what must be TRUE):
  1. All views are usable on a 375px-wide screen (iPhone SE) without horizontal scrolling or hidden content
  2. Graph view shows node details via a mobile-appropriate UI (drawer, stacked panel, or simplified view) instead of overlapping the graph
  3. All interactive elements (nav links, buttons, toggles, graph nodes) have at least 44x44px touch targets
  4. No blank space gaps or content overflow at any viewport width from 375px to 2560px
**Plans:** 2/2 plans complete

Plans:
- [x] 07-01-PLAN.md -- Consolidate breakpoints into 2 canonical tiers, add bottom tab bar for phone navigation
- [x] 07-02-PLAN.md -- List view for graph on phone, bottom drawer for details, stats collapse, search collapse, visual verification

### Phase 08: Accessibility + SEO
**Goal**: The dashboard is navigable by keyboard, screen-reader friendly, and produces rich link previews when shared
**Depends on**: Phase 06 (theme toggle needs ARIA), Phase 07 (mobile layout needs focus management)
**Requirements**: A11Y-01, A11Y-02, A11Y-03, A11Y-04, SEO-01, SEO-02
**Success Criteria** (what must be TRUE):
  1. Every interactive element (buttons, links, modals, graph nodes) has an accessible name (ARIA label or visible text)
  2. Opening a modal traps keyboard focus inside it; closing restores focus to the trigger element
  3. User can navigate graph nodes via keyboard (tab/arrow keys to move, Enter/Space to activate)
  4. Sharing a dashboard URL on Slack/Discord/Twitter shows a rich preview with title, description, and image
  5. SPA HTML responses include appropriate Cache-Control headers (API responses are not cached stale)
**Plans:** 2/2 plans complete

Plans:
- [x] 08-01-PLAN.md -- ARIA labels, landmark roles, focus trapping for modals/drawer, skip-nav link
- [x] 08-02-PLAN.md -- Keyboard navigation (listbox pattern), OpenGraph meta tags, Cache-Control headers

## Progress

**Execution Order:** Phase 05 -> 06 -> 07 -> 08

| Phase | Milestone | Plans Complete | Status | Completed |
|-------|-----------|----------------|--------|-----------|
| 05. Architecture + Performance Foundation | 2/2 | Complete   | 2026-03-19 | - |
| 06. Theming + Animation Performance | 2/2 | Complete    | 2026-03-20 | - |
| 07. Mobile Responsiveness | 2/2 | Complete    | 2026-03-20 | - |
| 08. Accessibility + SEO | 2/2 | Complete   | 2026-03-20 | - |

---
*Roadmap created: 2026-03-19*
*Last updated: 2026-03-20*
