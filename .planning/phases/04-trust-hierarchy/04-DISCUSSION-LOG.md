# Phase 4: Trust Hierarchy - Discussion Log

> **Audit trail only.**

**Date:** 2026-04-03
**Phase:** 04-trust-hierarchy
**Areas discussed:** Level display, Drill-down UX

---

## Level Display

### Visual rendering

| Option | Description | Selected |
|--------|-------------|----------|
| Stacked bars | Horizontal bars, width proportional to count | |
| Vertical pyramid | Inverted funnel, L0 at bottom | ✓ |
| Card stack | One card per level | |

**User's choice:** Vertical pyramid

### Count display

| Option | Description | Selected |
|--------|-------------|----------|
| Count only | "247 declarations" | |
| Count + status split | "247 (189 proved, 42 open, 16 poisoned)" | |
| Count + mini bar | Count plus inline progress bar | ✓ |

**User's choice:** Count + mini bar

---

## Drill-Down UX

### Click behavior

| Option | Description | Selected |
|--------|-------------|----------|
| Inline expand | Expands below in-place | |
| Slide panel | Panel slides in from right | ✓ |
| Accordion | One level at a time | |

**User's choice:** Slide panel

### Depth

| Option | Description | Selected |
|--------|-------------|----------|
| Two levels | Level → flat declarations list | |
| Three levels | Level → phase groups → declarations | ✓ |
| You decide | | |

**User's choice:** Three levels

---

## Claude's Discretion

- Pyramid CSS implementation
- Slide panel animation/width
- Phase group collapse behavior
- Mini bar dimensions

## Deferred Ideas

None
