# Phase 08: Accessibility + SEO - Context

**Gathered:** 2026-03-20
**Status:** Ready for planning

<domain>
## Phase Boundary

Add ARIA labels to all interactive elements, implement keyboard navigation for the graph/list view (composite widget pattern), add focus trapping to modals and drawers, add skip-navigation link, add OpenGraph meta tags with live stats, and set appropriate Cache-Control headers. This is the final phase of v2.0.

</domain>

<decisions>
## Implementation Decisions

### Graph/list keyboard navigation
- Composite widget pattern: Tab into graph/list region, arrow keys to move between nodes/items, Enter/Space to activate (open detail/drawer), Escape to close, Tab to exit region
- Same pattern for both SVG graph (desktop/tablet) and list view (phone) — consistent regardless of viewport
- Graph region announced as "Graph, N nodes. Use arrow keys to navigate."
- List region announced as "Node list, N items. Use arrow keys to navigate."
- Individual nodes/items are NOT tab stops — only the container is

### ARIA labels
- Every interactive element (buttons, links, modals, graph nodes, list items, toggles) gets an accessible name via `aria-label` or visible text
- Theme toggle already has `aria-label="Toggle color theme"` (Phase 06)
- Bottom tab bar already has `aria-label="Main navigation"` (Phase 07)
- Extend to: modal close buttons, drawer handle, search toggle, stats toggle, journal expand/collapse, graph nodes, list items

### Focus management
- Modals: focus trap inside modal when open, restore focus to trigger on close
- Bottom drawer: focus trap inside drawer when open, restore focus on close
- Skip-navigation link: first focusable element, jumps to `#content`

### OpenGraph meta tags
- Title: "PhysProof — Formal Physics in Lean4"
- Description: dynamic with live stats — "{done} proofs done, {open} open — Formalizing Yang-Mills from first principles."
- Image: static PNG of U-loop logo on dark background, 1200x630px, served at `/og-image.png`
- Stats in description update on each server-side request (Worker has access to KV state)

### Cache-Control headers
- HTML pages: `no-cache` (always fresh for dynamic OG tags and stats)
- API responses (`/api/*`): `no-cache, no-store` (real-time data)
- Static assets (OG image): `public, max-age=86400` (cache 24h)

### Claude's Discretion
- Exact ARIA role attributes for graph nodes (e.g., `role="treeitem"` vs `role="option"`)
- Focus trap implementation technique (sentinel elements vs. JS keydown handler)
- Skip-nav link visibility (visible on focus, or always hidden)
- OG image generation approach (inline SVG converted to PNG, or pre-baked base64 PNG)
- Which elements get `tabindex` attributes and what values
- Cache-Control header values for non-API, non-HTML responses

</decisions>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### Dashboard source (post Phase 07)
- `dashboard/src/html/shell.js` — All interactive elements: modals, drawer, tab bar, graph nodes, list items, search, stats toggle, journal entries. This is where ARIA attributes and keyboard handlers go.
- `dashboard/src/styles/base.js` — Existing CSS including modal styles, skip-nav link styles to add
- `dashboard/src/styles/components.js` — Bottom tab bar, drawer, list view, stats collapse CSS
- `dashboard/src/styles/animations.js` — Theme toggle FAB (already has aria-label)

### Phase 06/07 context
- `.planning/phases/06-theming-animation-performance/06-CONTEXT.md` — Theme toggle with existing aria-label
- `.planning/phases/07-mobile-responsiveness/07-CONTEXT.md` — Bottom tab bar, drawer, list view decisions

### Requirements
- `.planning/REQUIREMENTS.md` — A11Y-01 through A11Y-04, SEO-01, SEO-02 mapped to this phase

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- Theme toggle already has `aria-label` — pattern to extend to other elements
- Tab bar has `aria-label="Main navigation"` — accessible nav pattern exists
- Modal close buttons exist but lack ARIA — add `aria-label="Close"`
- Drawer has handle area — needs `role="dialog"` and focus trap

### Established Patterns
- All colors via CSS custom properties (`light-dark()`) — high contrast themes support a11y inherently
- `prefers-reduced-motion` kill switch already implemented — a11y motion preference respected
- Cloudflare Worker serves HTML server-side — OG meta tags can be injected dynamically per request

### Integration Points
- `html/shell.js`: All DOM rendering (add ARIA attrs, keyboard handlers, focus traps)
- Worker `fetch` handler in `api/` or `index.js`: Add OG meta tags to HTML response, set Cache-Control headers
- New `/og-image.png` route: serve static OG image

</code_context>

<specifics>
## Specific Ideas

No specific requirements — open to standard approaches.

</specifics>

<deferred>
## Deferred Ideas

None — discussion stayed within phase scope

</deferred>

---

*Phase: 08-accessibility-seo*
*Context gathered: 2026-03-20*
