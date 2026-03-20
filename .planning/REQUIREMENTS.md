# Requirements: PhysProof Dashboard Overhaul

**Defined:** 2026-03-19
**Core Value:** Fast, readable, usable dashboard on any device

## v2.0 Requirements

### Theming

- [x] **THEME-01**: Dashboard detects system color scheme preference (prefers-color-scheme) on load
- [x] **THEME-02**: User can toggle between dark and light mode via visible UI control
- [x] **THEME-03**: Theme preference persists across sessions via localStorage
- [x] **THEME-04**: All views (graph, live, learn) render correctly in both themes
- [x] **THEME-05**: SVG graph nodes and edges use theme-aware colors (not hardcoded hex)

### Mobile

- [x] **MOBILE-01**: All views are usable on screens down to 375px width (iPhone SE)
- [x] **MOBILE-02**: Graph view adapts layout for mobile (stacked or drawer-based detail panel)
- [x] **MOBILE-03**: Navigation is accessible on mobile (no hidden-by-default critical controls)
- [x] **MOBILE-04**: Touch targets are at least 44x44px on interactive elements
- [x] **MOBILE-05**: Layout has no blank space or overflow issues on any viewport width

### Performance

- [x] **PERF-01**: SVG animations do not cause >5% CPU usage when idle (fix rainbow-flow, node-spin-color)
- [x] **PERF-02**: Dashboard respects prefers-reduced-motion (disables non-essential animations)
- [x] **PERF-03**: Font loading does not block first paint (async or swap strategy)
- [x] **PERF-04**: Ant swarm animations use GPU-composited properties only (transform/opacity, not left)

### Accessibility

- [x] **A11Y-01**: All interactive elements have ARIA labels or accessible names
- [x] **A11Y-02**: Modals trap focus and restore focus on close
- [x] **A11Y-03**: User can navigate graph nodes via keyboard (arrow keys or tab)
- [x] **A11Y-04**: Skip-navigation link allows jumping past header to main content

### Architecture

- [x] **ARCH-01**: Inline hardcoded colors (246+) extracted to CSS custom properties
- [x] **ARCH-02**: Monolithic file split into logical modules (API, views, data, CSS)
- [x] **ARCH-03**: Build pipeline produces single deployable Worker from modules (esbuild)
- [x] **ARCH-04**: `make deploy` continues to work with new file structure

### SEO

- [x] **SEO-01**: OpenGraph meta tags (og:title, og:description, og:image) present on all pages
- [x] **SEO-02**: Caching headers set appropriately (Cache-Control for static assets, no-cache for API)

## Future Requirements

### Performance (v2.1+)

- **PERF-05**: Self-host critical fonts (eliminate Google Fonts CDN dependency)
- **PERF-06**: Inline DOMPurify to eliminate CDN script dependency

### SEO (v2.1+)

- **SEO-03**: Dynamic OG image showing current proof stats

### Mobile (v2.1+)

- **MOBILE-06**: Touch pan/zoom on SVG graph

## Out of Scope

| Feature | Reason |
|---------|--------|
| Framework migration (React/Svelte) | Vanilla JS Worker is simpler, no build complexity, instant deploy |
| New API endpoints | Existing API is sufficient; sync scripts depend on current contracts |
| Lean codebase changes | This milestone is dashboard-only |
| Visual redesign | Refine existing design language, don't reinvent |
| Wrangler deploy migration | Keep `make deploy` via Cloudflare API; esbuild output is compatible |

## Traceability

| Requirement | Phase | Status |
|-------------|-------|--------|
| ARCH-01 | Phase 05 | Complete |
| ARCH-02 | Phase 05 | Complete |
| ARCH-03 | Phase 05 | Complete |
| ARCH-04 | Phase 05 | Complete |
| PERF-02 | Phase 05 | Complete |
| THEME-01 | Phase 06 | Complete |
| THEME-02 | Phase 06 | Complete |
| THEME-03 | Phase 06 | Complete |
| THEME-04 | Phase 06 | Complete |
| THEME-05 | Phase 06 | Complete |
| PERF-01 | Phase 06 | Complete |
| PERF-03 | Phase 06 | Complete |
| PERF-04 | Phase 06 | Complete |
| MOBILE-01 | Phase 07 | Complete |
| MOBILE-02 | Phase 07 | Complete |
| MOBILE-03 | Phase 07 | Complete |
| MOBILE-04 | Phase 07 | Complete |
| MOBILE-05 | Phase 07 | Complete |
| A11Y-01 | Phase 08 | Complete |
| A11Y-02 | Phase 08 | Complete |
| A11Y-03 | Phase 08 | Complete |
| A11Y-04 | Phase 08 | Complete |
| SEO-01 | Phase 08 | Complete |
| SEO-02 | Phase 08 | Complete |

**Coverage:**
- v2.0 requirements: 24 total
- Mapped to phases: 24
- Unmapped: 0

---
*Requirements defined: 2026-03-19*
*Last updated: 2026-03-19 after roadmap creation*
