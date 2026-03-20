# Phase 07: Mobile Responsiveness - Context

**Gathered:** 2026-03-20
**Status:** Ready for planning

<domain>
## Phase Boundary

Make the dashboard fully usable on phones (375px+) and tablets. Three layout tiers: phone (<600px), tablet (600-1024px), desktop (1024px+). Consolidate existing scattered breakpoints. Add bottom tab bar, list view fallback for graph, bottom drawer for node details, and compact feed cards. No new features — purely layout adaptation of existing views.

</domain>

<decisions>
## Implementation Decisions

### Graph view on mobile (<600px)
- Replace SVG graph with a categorized list view grouped by phase (e.g. "Phase 1: Unbounded Operators" → tappable node items)
- Each list item shows node name and status (sorry count or "done")
- Tapping a list item opens a bottom drawer with full node details (same drawer used for SVG graph taps on tablet/desktop)
- Bottom drawer slides up as half-screen panel, graph/list visible above, swipe down to dismiss
- Threshold: list view below 600px, SVG graph at 600px+

### Graph view on tablet (600-1024px)
- SVG graph with pan/scroll in overflow:auto container (already works, just needs touch refinement)
- Detail panel stacks below graph (single column) instead of side-by-side
- Bottom drawer for node details (same component as phone)

### Navigation on mobile (<600px)
- Bottom tab bar: fixed at bottom, 3 tabs (Graph, Live, Learn) + theme toggle icon as 4th item
- Tab bar height: 44px+ for touch targets
- Theme toggle FAB hidden on mobile (moved into tab bar)
- On desktop/tablet: keep current horizontal top nav

### Header on mobile
- PhysProof title + search icon stay visible
- Stats bar collapses: show 2 key stats (Open, Done) with "tap to expand" for full 6-column grid
- Full stats bar visible on tablet and desktop

### Live feed on mobile
- Event cards go full-width with reduced padding, slightly smaller font
- Event type icons stay inline
- All info visible, just tighter layout
- System metrics widget: hidden on mobile (already hidden at 800px, consolidate to <600px rule)
- Session journal list: stays visible, goes full-width with compact items
- Stickbug and decorative elements: hidden on mobile

### Breakpoint strategy
- Consolidate ALL existing breakpoints (600/640/700/800/900px) into two canonical breakpoints:
  - `@media (max-width: 599px)` — phone tier
  - `@media (max-width: 1023px)` — tablet tier
  - Everything above 1024px — desktop (current layout, no media query needed)
- Move existing rules from 640/700/800/900 to nearest canonical tier
- No 375px-specific breakpoint — phone tier covers 375px-599px as one range

### Touch targets
- All interactive elements (nav links, buttons, toggles, graph nodes/list items) must have at least 44x44px touch targets
- Bottom tab bar items: 44px+ height
- List view items: 44px+ row height

### Claude's Discretion
- Bottom drawer implementation details (CSS transform, JS, animation timing)
- How to generate the list view from existing graph data (reuse node data structure)
- Exact compact card padding/font sizes
- How to handle the search box on mobile (icon that expands, or always-visible input)
- Stats collapse/expand interaction (accordion, modal, or inline toggle)
- Touch scrolling refinements for SVG graph on tablet

</decisions>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### Dashboard source (post Phase 06)
- `dashboard/src/styles/base.js` — Current CSS with existing @media queries at lines 68, 123, 249, 288, 447-448, 509, 577, 632-648. These are the rules to consolidate into 600/1024 tiers.
- `dashboard/src/html/shell.js` — Graph rendering code, detail panel DOM, navigation structure, event feed rendering
- `dashboard/src/styles/animations.js` — Theme toggle FAB CSS (position:fixed bottom:8px right:20px) — needs mobile override to hide FAB and show in tab bar
- `dashboard/src/styles/theme.js` — CSS custom properties (used by all tiers, no changes needed)

### Layout structure
- `dashboard/src/styles/base.js` line 173: `.main-3col` grid layout (1fr 386px) — needs tablet single-column and phone list-view overrides
- `dashboard/src/styles/base.js` line 174: `.right-sidebar` — needs tablet/phone repositioning
- `dashboard/src/styles/base.js` line 182: `.detail-panel` — becomes bottom drawer on phone/tablet
- `dashboard/src/styles/base.js` line 168: `.stats` grid (repeat(6, 1fr)) — needs phone collapse

### Phase 05/06 context
- `.planning/phases/05-architecture-performance-foundation/05-CONTEXT.md` — File split strategy, CSS as JS string exports
- `.planning/phases/06-theming-animation-performance/06-CONTEXT.md` — Theme toggle FAB decisions, reduced-motion behavior

### Requirements
- `.planning/REQUIREMENTS.md` — MOBILE-01 through MOBILE-05 mapped to this phase

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- Graph node data structure in `lib/state.js` — can be reused to generate list view items grouped by phase
- `.detail-panel` and `.right-sidebar` DOM already exist — can be restyled as bottom drawer
- Existing `@media (max-width: 600px)` block (base.js line 577) already has phone-specific rules that can be extended

### Established Patterns
- CSS as JS string exports concatenated at build time — new responsive CSS follows this pattern
- `color-mix(in srgb)` for semi-transparent backgrounds — use for bottom drawer/tab bar backdrop
- `light-dark()` for all colors — new mobile elements automatically support both themes

### Integration Points
- `html/shell.js`: Navigation DOM (add bottom tab bar, hide on desktop)
- `html/shell.js`: Graph view (add list view alternative, toggle based on viewport)
- `styles/base.js`: All responsive CSS (consolidate breakpoints, add new mobile rules)
- `styles/animations.js`: Theme toggle FAB (hide on mobile, show in tab bar)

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

*Phase: 07-mobile-responsiveness*
*Context gathered: 2026-03-20*
