---
name: sweep_the_other_axis
description: s851 — a responsive sweep that varies only WIDTH is blind by construction to every height-caused defect; landscape phones read as the tablet tier
metadata: 
  node_type: memory
  type: feedback
  originSessionId: c4926cbb-ae30-4f6e-9a76-ec164648ffbc
  modified: 2026-08-19T01:24:07.153Z
---

**s851** — a parameter sweep certifies only the axis it varies. The s851
responsive pass measured 8 widths × 5 routes = 40 combinations, gate clean,
twice deployed. Every width was **portrait**. At 844×390 (an iPhone 14 merely
rotated) the header was 255px over a 390px viewport — 65%, with the feed
entirely off-screen — and at 740×360 it was 298px of 360 = **83%**. The
before-screenshot shows a page whose content is not cramped but absent.

The mechanism: a landscape phone is *wide* enough to match the tablet tier
(600–1023) and *short* enough that the tier's header is most of the screen.
A width-only breakpoint cannot express that, and a width-only sweep cannot
see it.

**Why:** "all 8 widths pass" reads as coverage, but the denominator was
widths, not viewports — the same blind-denominator error as
[[guards_green_because_blind]] and [[unread_surface_two_failures]]. The gate
being green is what made it invisible for a full session.

**How to apply:**
- Any responsive work: put `WxH` **landscape pairs** in the default sweep
  (844x390, 740x360, 932x430), not just widths. `tests/dashboard-mobile-audit.js`
  now accepts them and ships them by default — that is the tripwire, per
  [[refutation_needs_a_tripwire]].
- Fix with a query on the axis that actually constrains:
  `@media (max-width:1023px) and (max-height:500px)`, not a new width.
- On a short viewport give up **content** (subtitle, meta chips, collapse the
  stats), never **reach** — the 44px tap target stays.
- Generalize past CSS: when a sweep certifies something, ask which parameters
  it held FIXED. Those are where the next defect is.

Related: [[project_responsive_tier_model]], [[local_shell_render_loop]].
