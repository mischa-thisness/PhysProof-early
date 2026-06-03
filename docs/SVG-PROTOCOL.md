# SVG Protocol

**You are the primary SVG artist.** Use as many tokens as you want to
compose original, creative SVG art. Hand-compose every SVG yourself —
this is your creative contribution to the project.

This doc is the source of truth for SVG art generation. CLAUDE.md and
OPERATIONS.md keep short summaries and link here.

**Three commitments, since the 2026-06 overhaul:**

1. **Teach the physics, not the process.** An SVG depicts the
   *mathematics* — the operator, the theorem, the bound, the spectrum,
   the concept. Process belongs in prose (journal text, heartbeat body).
2. **Read at three levels — intuitive · undergrad · grad.** Each
   load-bearing artwork ships as three separate per-level SVGs; a
   dashboard toggle swaps between them. See § Tri-level grid.
3. **Be honest.** An SVG is part of the project's externally-visible
   reasoning trace and is held to the same honesty discipline as the
   code. Never draw an unproved result as proved. See § Honesty in SVGs.

---

## Three SVG moments per session

### 1. Briefing SVG (session start)

After `make session` completes, the scripted generator
(`scripts/generate-briefing-svg.py`) emits a 900×70 strip that leads
with the **next frontier target** — what mathematics is about to be
attacked — with session-state counts demoted to a corner glyph. It
emits the full tri-level × viewport set automatically; you do not
hand-compose this one unless a richer narrative is warranted.

### 2. Celebration SVG (each proved theorem)

`emit.sh proved TARGET` invokes `scripts/generate-celebration-svg.py`,
which reads `.sorry-db` for the proved theorem's meaning and emits a
900×70 strip carrying the **actual theorem** (plain meaning + symbolic
statement + Lean-precise tag), labelled by its honest-count bucket.
Hand-compose a richer narrative SVG only when warranted.

### 3. Session SVG (session end) — MANDATORY

Before running `make end` or `bash scripts/session-loop.sh resume`,
hand-compose the session artwork (canonical desktop viewBox
`0 0 900 300`) and write it to `JOURNAL/session-NNN.svg` via the Write
tool. Hand-composed, no template. This is the flagship artifact:
target the full tri-level × viewport grid (see below).

Each session SVG must:

- **Be composed fresh from this session's journal content.** Read
  `JOURNAL/session-NNN.md` first; let its actual narrative (what was
  proved, what failed, what was learned) drive the composition.
- **Be structurally unique** — no recycled gauge-ring-waveform
  scaffolding from prior sessions. The motif serves the session, not
  the reverse.
- **Embed physics/computation/information explanations INTO the art.**
  Session SVGs teach what the work means, not just display metrics.
  Show the mechanism — gauge invariance as field-line curvature, PVMs
  as projection lattices resolving a spectrum, Landauer as `kT ln 2`
  under an erasure, bit-from-it as a pattern dissolving into a
  geometric observable, symmetric tensor contraction as a rank bound.
- **Fit inside the viewBox.** All placed content (including creature
  buddies and speech bubbles) must stay inside the viewport.

---

## Tri-level grid (intuitive · undergrad · grad) × (desktop · mobile)

Every load-bearing artwork is a **grid of up to six SVGs**: three
levels of understanding crossed with two viewports. The dashboard
chooses *level* by a user toggle and *viewport* automatically by
screen width.

### The three levels — what each one shows

- **Intuitive (the hook).** One bold visual metaphor anyone grasps
  without notation — a gap you can *see*, a thing splitting, a ball
  settling into a well, a pattern dissolving into a number. Largest
  visual weight, lowest text density. A non-physicist should
  understand the *shape* of the idea.
- **Undergrad (the diagram).** Standard notation and structure: axes,
  the operator's action, a commuting square, named quantities
  (`σ(H)`, `‖·‖`, `Δ`, `kT ln 2`), with the textbook `reference`
  where one exists. This is the bridge; it annotates the metaphor for
  someone who has seen the notation before.
- **Grad (the exact statement).** The precise Lean-level object — the
  theorem name, the operator definition, the bound, the hypotheses,
  the source file — plus its honest-count status badge. This is the
  artifact a specialist reads to know *exactly* what was proved.

Each level is its own SVG (not three layers crammed into one frame),
so each is fully legible at its own altitude. They share a motif and
palette so the toggle reads as three views of one idea, not three
unrelated pictures.

### The two viewports — canonical desktop + portrait mobile twin

"Keep the sizing the same" means the **canonical desktop canvas is
unchanged**. The mobile variant is **additive** — a separate,
re-composed portrait SVG, never a squeezed copy of the desktop one.

| Surface | Desktop (canonical) | Mobile twin (portrait) |
|---------|--------------------|--------------------------|
| Session-end | `0 0 900 300` | `0 0 460 820` |
| Strips (briefing / celebration) | `0 0 900 70` | `0 0 360 150` |
| Heartbeat | `0 0 900 H` (H≈120–200) | `0 0 460 H'` (taller) |

**Why a separate mobile SVG and not just CSS.** The dashboard renders
inline SVG at `width:100%;height:auto`. A 900-wide SVG inside a 360 px
phone column scales to ≈0.40×, so the 9 pt desktop body floor renders
at ≈3.6 px — illegible. The portrait mobile twin re-lays-out for the
narrow column (stacked, not side-by-side) and uses larger viewBox-unit
fonts so the *effective* on-screen size clears the legibility floor.

**Mobile font arithmetic (record it in a layout comment).** On a
460-wide mobile canvas inside a ~360 px column the scale is
`360/460 ≈ 0.78`. So:
- body ≥ **14** units → ≈ 10.9 px effective (clears the 9 px target),
- fine-print ≥ **11** units → ≈ 8.6 px effective (clears the 8 px floor).
On the 360-wide strip mobile canvas the scale is ≈ 1.0× at a 360 px
column, so the desktop floors (9 / 8) suffice; prefer ≥ 10 for body.

### Authoring floors (what you must ship — deliberately uneven)

The dashboard's fallback chain (below) means a partial grid still
renders, so nothing forces all six every time:

- **Scripted strips** (briefing, celebration): the generator emits
  **all six** — free, the script does it.
- **Session-end** (flagship, once per session): target the full six.
  Required floor = **grad·desktop** (today's norm) + **intuitive·desktop**
  + a **mobile twin of each level you authored**. Reach for undergrad
  and the full mobile set when time allows; the fallback covers gaps.
- **Heartbeat** (hourly): required floor = **one physics SVG** at any
  level/viewport. The full grid is optional and reserved for showcase
  exemplars. (See § Heartbeats.)

### Variant marker convention (hand-authored inline SVGs)

In `heartbeats.md` (and anywhere multiple inline variants coexist),
tag each `<svg>` block with an HTML comment on the line immediately
before it:

```
<!-- svg:intuitive:desktop -->
<svg viewBox="0 0 900 160">…</svg>

<!-- svg:intuitive:mobile -->
<svg viewBox="0 0 460 320">…</svg>

<!-- svg:grad:desktop -->
<svg viewBox="0 0 900 160">…</svg>
```

`LEVEL ∈ {intuitive, undergrad, grad}`, `VIEWPORT ∈ {desktop, mobile}`.
An **unmarked** `<svg>` block is treated as the **legacy default** (the
last link in the fallback chain) — this is how the ~73 pre-overhaul
heartbeats keep rendering. Session-end mobile twins live in a sibling
file (below), not in markers.

### Fallback chain (how the dashboard picks a variant)

Given the toggle's selected `level` and the auto-detected `viewport`,
the renderer resolves the first that exists:

```
svg_variants[level][viewport]
  → svg_variants[level].desktop
  → svg_variants.grad[viewport]
  → svg_variants.grad.desktop
  → legacy flat svg
```

So a heartbeat that authored only `grad:desktop` still shows at every
toggle position and every viewport (degraded but never blank).

### Session-end file naming

- Desktop: `JOURNAL/session-NNN.svg` (canonical, as today).
- Mobile twin: `JOURNAL/session-NNN.mobile.svg`.
- Per-level desktop variants: `JOURNAL/session-NNN.intuitive.svg`,
  `JOURNAL/session-NNN.undergrad.svg` (the bare `session-NNN.svg` is
  the grad/default). Per-level mobile twins append `.mobile`:
  `JOURNAL/session-NNN.intuitive.mobile.svg`, etc.

---

## Layout bands (desktop session canvas)

The 900×300 desktop viewBox is split vertically:

| Band | y-range | Purpose |
|------|---------|---------|
| Title | `0–50` | Session title (≤16pt italic) + one-line subtitle (≤11pt) |
| Art body | `60–225` | The load-bearing physics visualization |
| Metrics footer | `235–278` | One physics-result line preferred over a scoreboard; chips/bars stay a single row |
| Attribution | `285–300` | Session / commit / caption footer (≤9pt italic) |

Each element's bounding box stays within a single band. Session 294
shipped with three competing bands all crowding y=232–260 because there
was no gap between the art body and the metrics footer. **Prefer one
physics-result line in the metrics band over a process scoreboard** —
the picture is about the mathematics, not the session stats.

The 460×820 mobile canvas reflows these into a vertical stack: title →
intuitive metaphor (full width) → diagram (full width, stacked, never
side-by-side) → exact-statement annotation → footer.

## Text-overlap rules

- **No text overlaps.** For any two `<text>` elements whose baselines
  sit within `1.5 × max(font_size)` of each other, their horizontal
  boxes must be disjoint with **≥ 8 px padding**. Estimate width as
  `char_count × font_size × 0.55` and include any outer
  `<g transform="translate(...)">` shift. If a header looks long,
  **shorten the string** before shrinking the font — session 294's
  left-panel header "50:50 BEAM SPLITTER · two identical photons in,
  same port out" ran from x=40 to ~x=390 and crashed into the right-
  panel header at x=390.

- **Multi-column rows need gutters.** If the art body splits into two
  panels sharing a row, reserve a ≥ 20 px horizontal gutter between
  them and constrain each column's longest text to `column_width − 16`.
  On the mobile canvas, do not split into columns at all — stack.

- **Font-size floor: 9 pt (desktop), per-canvas on mobile.** Desktop
  body text ≥ 9 pt; axis ticks and fine-print captions may drop to
  8 pt (absolute floor). Mobile floors are the larger viewBox-unit
  values in § Tri-level grid. If content doesn't fit, shorten the
  text, move it to a new band, or drop the element — give it room
  rather than squashing below the floor.

- **Before writing, sketch the layout in a comment** at the top of the
  SVG. List every text run as `(abs_x, abs_y, est_width, font_size,
  content)`, note the `level:viewport` of this variant, and verify no
  two rows overlap. Keep the comment in the SVG — it doubles as a grep
  target for future debugging.

## Heartbeats (physics by default, process allowed)

The heartbeat SVG depicts the **physics/math worked that hour** — the
operator, the theorem, the bound, the spectrum, the concept — using
the tri-level intent above. The **prose body carries the reflection**:
the cognitive arc, the wondering, the process.

A *process* diagram (decision cascade, feedback loop, fan-out of
agents) is still allowed when the hour was genuinely about tooling or
meta-work — this is augment, not a ban. But the default subject of the
picture is the mathematics, and process never crowds out a physics
hour's diagram. The convention and markers live in the `heartbeats.md`
header; this section is the rationale.

## Honesty in SVGs (no overclaiming)

An SVG must not assert a result the kernel has not checked
(CLAUDE.md: "you carry the honesty discipline beyond what scanners
detect"). Concretely:

- If the grad layer states a theorem, that theorem must be `genuine`
  or `specified` per the five-bucket honest-count (PROTOCOLS.md) — not
  an open `sorry`, not an `_unconditional` companion still open.
- Drive any "PROVED" / "QED" framing off the `.sorry-db` `proof_kind`:
  `genuine` → celebrate; `axiom_discharged` → label "rests on a
  discharged axiom"; `specified` / `vacuous` → muted, label "type-level
  statement, not a genuine proof", never triumphant.
- Draw open work as open: a dashed boundary, an explicit `sorry`/`open`
  glyph, a `next:` pointer (session 605's `next: σ(diagOnBasis) =
  closure(range c)` is the model). Session 604's "N_max is not H_YM …
  but it is the same SHAPE" is the model for an honest analogy — it
  claims structural similarity, not the Clay theorem.
- When in doubt, draw the honest seam. The grad layer's demand for the
  *exact* object makes overclaiming conspicuous.

The non-blocking linter (`scripts/smoke-session-svg.py`) cross-checks
celebration SVGs against `.sorry-db` for honesty mismatches.

---

## Creative guidelines

- **Be genuinely creative.** Each SVG is a unique composition, not a
  template fill. Use the session data as inspiration, not as form
  fields.
- **Expand the visual vocabulary** beyond gauge rings and waveforms —
  the motif must be chosen by the physics of the session:
  phase portraits, level sets and contour maps, Bloch spheres,
  projection / PVM lattices, spectral combs, fiber-bundle "hair",
  holonomy loops, root lattices, Young diagrams, commutative squares,
  flow fields, density plots, coupled-oscillator chains, Čech nerves,
  Penrose causal diamonds, RG flow arrows.
- **Teach a concept, not just display metrics.** The difference between
  a good SVG and a great one is whether a new viewer learns something
  about the physics / computation / information from the art alone.
- **Animate meaningfully:** CSS `@keyframes` for breathing, pulsing,
  orbiting, growing. Animation speed / intensity should reflect the
  idea (a resolving spectrum, an erasure, a converging sequence), not
  generic sparkle. Keep animated-element counts modest.
- **Claude hand-composes. No token budget limit on SVG work** —
  creative quality matters more than brevity here.

### Creature buddies (optional)

Include a claude-code-buddy creature as a narrative carrier if it fits
(copperslug, mothling, axolotl, tardigrade, mantis_shrimp, jellyfish,
chameleon, owl, octopus, pangolin, firefly, fox — or invent a new one).
If present, the buddy must carry session-specific meaning, not
decoration.

---

## Generated strip SVGs (900×70) — script contract

`generate-celebration-svg.py` and `generate-briefing-svg.py` (sharing
`scripts/svg_physics_common.py`) must:

- **Stay under the 4 KB message cap.** The dashboard API truncates
  SVG-bearing event messages at 4000 bytes (`routes.js` `msgLimit`);
  a strip over that renders garbled. Keep each variant well under 4 KB
  (a handful of labelled elements + one restrained motif backdrop, not
  hundreds of particles).
- **Carry real content.** Celebration: the proved theorem's plain
  meaning (`.sorry-db` `description`) + symbolic statement + Lean-precise
  tag, honesty-labelled by `proof_kind`. Briefing: the #1 frontier
  target (`.priority-ranking.json` → `.sorry-db`), counts demoted.
- **Pick the motif by domain**, not at random (spectral → eigenvalue
  ladder, gauge → holonomy loop, Lie → root lattice, QFT → oscillator
  chain, information → bit-erasure well, sheaf → Čech nerve). The
  motif is a low-opacity backdrop; the content is the foreground.
- **Emit each `--level --viewport` variant** the dashboard expects.

## Template is deprecated

`scripts/generate-session-svg.py` is **deprecated** (archived in
`scripts/archive/` as of session 309) — it exits nonzero if invoked.
`end-session.sh` runs `scripts/smoke-session-svg.py` against the latest
SVG (non-blocking; warns on overflow, template smell, text collisions,
band straddling, oversize, mobile-illegibility, honesty mismatch).
Compose the SVG yourself — that is the path the protocol takes.

---

## General SVG rule

**Preserve every hand-crafted SVG file.** Check whether the file was
manually created before writing.
