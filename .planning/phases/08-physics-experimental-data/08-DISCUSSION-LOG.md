# Phase 8: Physics & Experimental Data - Discussion Log

> **Audit trail only.** Do not use as input to planning, research, or execution agents.

**Date:** 2026-04-10
**Phase:** 08-physics-experimental-data
**Areas discussed:** Experimental Data Sources, Literate Proof Rendering, Kolmogorov Density, Panel Placement

---

## Experimental Data Sources

| Option | Description | Selected |
|--------|-------------|----------|
| Static JSON in repo | Curated JSON with PDG/CODATA values | |
| Lean source annotations | @[experimental] attributes on declarations | |
| Hybrid | Static JSON for reference data + Lean annotations for links | ✓ |
| You decide | | |

**User's choice:** Hybrid

| Option | Description | Selected |
|--------|-------------|----------|
| Numeric comparison | Auto-check formal bounds against PDG values | |
| Manual curation | Hand-written PASS/FAIL tags | |
| Both | Auto numeric + manual qualitative | ✓ |
| You decide | | |

**User's choice:** Both

---

## Literate Proof Rendering

| Option | Description | Selected |
|--------|-------------|----------|
| Doc comments with markers | /-- NARRATIVE ... -/ with markdown inside | ✓ |
| Custom attribute + string | @[narrative] attribute | |
| Separate .md files | Standalone markdown files | |
| You decide | | |

**User's choice:** Doc comments with markers

| Option | Description | Selected |
|--------|-------------|----------|
| Dedicated Narratives tab | New top-level tab | |
| Dashboard section | Integrated with proof metrics | ✓ |
| Right panel reader | Documentation reader in right panel | |
| You decide | | |

**User's choice:** Dashboard section

---

## Kolmogorov Density Metrics

| Option | Description | Selected |
|--------|-------------|----------|
| gzip compression ratio | Simple, deterministic upper bound | |
| zstd with dictionary | Better approximation with Lean4 dictionary | |
| You decide | Claude picks best approach | ✓ |

**User's choice:** You decide (Claude's discretion)

| Option | Description | Selected |
|--------|-------------|----------|
| Color gradient | Green→red on node borders | |
| Numeric badge | bits/line text on each node | |
| Both + toggle | Color always, numeric toggled | ✓ |
| You decide | | |

**User's choice:** Both + toggle

---

## Panel Placement

| Option | Description | Selected |
|--------|-------------|----------|
| Dashboard section | Browse all data in Dashboard tab | |
| Graph overlay | Per-node data in graph detail panel | |
| Both | Dashboard browse + graph detail per-node | ✓ |
| You decide | | |

**User's choice:** Both

---

## Claude's Discretion

- Compression algorithm for Kolmogorov density
- Lean annotation format for theorem-measurement links
- NARRATIVE parsing implementation
- Uncertainty bar rendering
- Dashboard section layout ordering
- Citation formatting

## Deferred Ideas

None
