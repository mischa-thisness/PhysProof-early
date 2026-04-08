# Phase 3: Core Dependency Graph - Discussion Log

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions are captured in CONTEXT.md — this log preserves the alternatives considered.

**Date:** 2026-04-07
**Phase:** 03-core-dependency-graph
**Areas discussed:** Node granularity, Graph navigation, Node inspect panel, Initial view, Edge rendering style, Node shape/size, Live update behavior, Accessibility

---

## Node Granularity

### What should each node represent?

| Option | Description | Selected |
|--------|-------------|----------|
| Declaration-level | Every theorem/def/lemma/instance is a node (~650). Matches sorry-db granularity. | ✓ |
| Hybrid clusters | Module-level clusters containing declaration-level nodes. Expand to see declarations. | |
| Module-level only | One node per .lean file (142 nodes). Loses per-theorem detail. | |

**User's choice:** Declaration-level
**Notes:** Maximum detail, aligns with sorry-db data model

### How should dependency data be extracted?

| Option | Description | Selected |
|--------|-------------|----------|
| Parse import + sorry-db | Rust parser scans .lean files + merges sorry-db. Self-contained, no Lean toolchain needed. | ✓ |
| Lean importGraph tool | Use Lean's built-in import_graph. Exact deps but requires `lake` in Docker. | |
| You decide | Claude picks. | |

**User's choice:** Parse import + sorry-db
**Notes:** Self-contained approach, no dependency on lake for graph generation

### Edge depth?

| Option | Description | Selected |
|--------|-------------|----------|
| Cross-file imports only | Edges based on import statements. Simpler, cleaner. | |
| Full declaration deps | Edges represent actual usage via sorry-db blocks/blockedBy. Richer. | ✓ |
| You decide | Claude picks. | |

**User's choice:** Full declaration deps
**Notes:** Rich graph showing actual usage relationships

---

## Graph Navigation

### How should users find specific nodes?

| Option | Description | Selected |
|--------|-------------|----------|
| Search bar + filter chips | Text search + filter chips (module, status, blocker, difficulty). Matches Phase 2 pattern. | ✓ |
| Sidebar tree + search | Module tree in sidebar + search bar on graph. Two navigation modes. | |
| Search only | Just a search bar, no filters. | |

**User's choice:** Search bar + filter chips
**Notes:** Consistent with Phase 2's sorry table filter chip pattern

### What happens when you click a node?

| Option | Description | Selected |
|--------|-------------|----------|
| Highlight neighborhood | Selected + direct deps/dependents highlighted, rest dimmed to 20%. | ✓ |
| Zoom to subgraph | Camera zooms to show only the dependency tree. | |
| Highlight only, no dim | Selected gets border/glow, nothing else changes. | |

**User's choice:** Highlight neighborhood
**Notes:** Shows local context without losing the big picture

### Minimap?

| Option | Description | Selected |
|--------|-------------|----------|
| Yes, corner minimap | Bottom-right thumbnail with viewport indicator. Click/drag to navigate. | ✓ |
| No minimap | Rely on search + fit-to-screen + zoom controls. | |
| You decide | Claude decides based on graph density. | |

**User's choice:** Yes, corner minimap

### Pan/zoom controls?

| Option | Description | Selected |
|--------|-------------|----------|
| Mouse + keyboard | Scroll zoom, drag pan, +/- zoom, arrows pan, Home fit-all, F focus. | ✓ |
| Mouse only | Scroll + drag only. | |
| You decide | Claude picks. | |

**User's choice:** Mouse + keyboard

---

## Node Inspect Panel

### How should it relate to Phase 2's attempt history panel?

| Option | Description | Selected |
|--------|-------------|----------|
| Unified detail panel | Same right panel for both graph and sorry table. One component, two entry points. | ✓ |
| Graph-specific panel | Separate panel from Phase 2. Two right-panel modes. | |
| You decide | Claude maximizes code reuse. | |

**User's choice:** Unified detail panel
**Notes:** Click a graph node or sorry table row → same panel

### Should clicking dependencies navigate the graph?

| Option | Description | Selected |
|--------|-------------|----------|
| Yes, click to navigate | Clicking a dep name pans graph to that node, selects it, updates panel. | ✓ |
| Click to select only | Updates panel but doesn't move graph camera. | |
| You decide | Claude picks. | |

**User's choice:** Yes, click to navigate
**Notes:** Enables walking the dependency chain

---

## Initial View

### What do users see on first load?

| Option | Description | Selected |
|--------|-------------|----------|
| Full project, fit-to-screen | All 650 nodes, color-coded, fit to viewport. Zoom in for detail. | ✓ |
| Module-level overview | Simplified 142-cluster view, expand on click. | |
| Critical path view | Zoomed into path from open sorrys to YangMillsMassGap. | |

**User's choice:** Full project, fit-to-screen
**Notes:** True mission control overview

### What do nodes look like when too small to read?

| Option | Description | Selected |
|--------|-------------|----------|
| Colored dots, labels on hover | Three zoom levels: dots → truncated labels → full labels. Smooth transition. | ✓ |
| Module cluster labels | Module names at overview, individual labels on zoom. | |
| You decide | Claude picks. | |

**User's choice:** Colored dots, labels on hover

---

## Edge Rendering Style

### How should dependency edges be rendered?

| Option | Description | Selected |
|--------|-------------|----------|
| Curved beziers | Smooth curves from d3-dag Sugiyama. Subtle gray, selected path cyan. | ✓ |
| Straight lines | Direct lines. Simpler but more edge crossings. | |
| Orthogonal routing | Right-angle edges. Clean but space-hungry. | |

**User's choice:** Curved beziers

### Edge density management?

| Option | Description | Selected |
|--------|-------------|----------|
| Hide edges at overview, show on zoom | Dots only at overview, edges fade in at mid-zoom. Clean overview. | ✓ |
| Edge bundling | Group parallel edges into thicker bundles. | |
| Always show edges | Very thin/transparent at overview. | |

**User's choice:** Hide edges at overview, show on zoom

---

## Node Shape/Size

### Should shape encode declaration type?

| Option | Description | Selected |
|--------|-------------|----------|
| Shape encodes type | Circle=theorem/lemma, rectangle=def, diamond=instance, hexagon=axiom. | ✓ |
| Uniform circles, badge for type | All circles, tiny letter badge (T/D/L/I). | |
| You decide | Claude picks. | |

**User's choice:** Shape encodes type

### Should node size vary?

| Option | Description | Selected |
|--------|-------------|----------|
| Size by dependent count | More dependents = larger node. YangMillsMassGap biggest. | ✓ |
| Uniform size | All same size. Importance from DAG position. | |
| You decide | Claude picks. | |

**User's choice:** Size by dependent count

---

## Live Update Behavior

### How should the graph react to sorry-db changes?

| Option | Description | Selected |
|--------|-------------|----------|
| Animate color change | Node pulses, color fades (~0.5s). No re-layout. Structural changes trigger re-layout. | ✓ |
| Full re-layout | Recalculate entire Sugiyama layout on change. | |
| You decide | Claude decides. | |

**User's choice:** Animate color change
**Notes:** Status changes are color-only, structural changes trigger re-layout

---

## Accessibility

### How should proof-state colors handle color blindness?

| Option | Description | Selected |
|--------|-------------|----------|
| Dual encoding: color + pattern | Each state has color AND pattern/border. All distinguishable in grayscale. | ✓ |
| Color-blind safe palette only | 5 colors distinguishable under all color blindness types. No patterns. | |
| You decide | Claude picks. | |

**User's choice:** Dual encoding: color + pattern

---

## Claude's Discretion

- d3-dag Sugiyama layout parameters
- Exact zoom thresholds for label/edge appearance
- Minimap rendering implementation
- Edge animation easing curves
- Tooltip styling and hover delay
- Search debounce timing
- Filter chip color scheme

## Deferred Ideas

None — discussion stayed within phase scope
