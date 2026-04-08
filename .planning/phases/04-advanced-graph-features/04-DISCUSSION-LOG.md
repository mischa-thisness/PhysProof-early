# Phase 4: Advanced Graph Features - Discussion Log

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions are captured in CONTEXT.md — this log preserves the alternatives considered.

**Date:** 2026-04-08
**Phase:** 04-advanced-graph-features
**Areas discussed:** 3D view interaction, Mathlib dep chaining, Critical path & contagion, Performance at scale

---

## 3D View Interaction

### How should 2D and 3D views coexist?

| Option | Description | Selected |
|--------|-------------|----------|
| Toggle button | 2D/3D toggle in toolbar. Same data, different renderer. Preserves selection + filters. | ✓ |
| Separate tabs | Two distinct tabs. Independent state. | |
| You decide | Claude picks. | |

**User's choice:** Toggle button

### Camera controls for 3D?

| Option | Description | Selected |
|--------|-------------|----------|
| Orbit + fly-through | Orbit default + Shift for WASD fly-through. Double-click to fly to node. | ✓ |
| Orbit only | Just rotate/zoom/pan. Simpler. | |
| You decide | Claude picks. | |

**User's choice:** Orbit + fly-through

---

## Mathlib Dependency Chaining

### How deep should Mathlib tracking go?

| Option | Description | Selected |
|--------|-------------|----------|
| Direct imports only | Mathlib lemmas PhysProof directly references. ~200-500 nodes. | ✓ |
| Two-level deep | Direct + their deps. ~2000+ nodes. | |
| On-demand expansion | Click to expand deeper. Progressive disclosure. | |

**User's choice:** Direct imports only

### How should Mathlib nodes look?

| Option | Description | Selected |
|--------|-------------|----------|
| Muted style + toggle | Smaller, 40% opacity, all circles, toolbar toggle to show/hide. | ✓ |
| Different color family | Distinct color (dim purple). Same size/shape. | |
| You decide | Claude picks. | |

**User's choice:** Muted style + toggle

---

## Critical Path & Contagion

### Critical path highlighting?

| Option | Description | Selected |
|--------|-------------|----------|
| Right-click context menu | Right-click → 'Show path to Yang-Mills'. On-demand. | |
| Always-on layer | Toggle that permanently highlights shortest path from open sorrys to targets. | ✓ |
| You decide | Claude picks. | |

**User's choice:** Always-on critical path layer

### Contagion overlay?

| Option | Description | Selected |
|--------|-------------|----------|
| Toggle overlay | Toolbar toggle. Sorry'd defs get red glow, infected nodes orange. | |
| Always visible badges | Contagion-poisoned nodes always have ⚠ badge. Click to highlight chain. | ✓ |
| You decide | Claude picks. | |

**User's choice:** Always visible badges

---

## Performance at Scale

### How to handle 500+ nodes at 30fps in 3D?

| Option | Description | Selected |
|--------|-------------|----------|
| Hierarchical clustering | Module-level clusters at overview (~50), expand on zoom. 60fps overview, 30fps expanded. | ✓ |
| LOD (level of detail) | Far nodes as simple spheres, near nodes get labels. No clustering. | |
| You decide | Claude picks. | |

**User's choice:** Hierarchical clustering

---

## Claude's Discretion

- 3D node geometry, force parameters, cluster thresholds
- Critical path BFS algorithm details
- Contagion badge styling
- 3D edge rendering style
- Fly-through speed/sensitivity

## Deferred Ideas

None — discussion stayed within phase scope
