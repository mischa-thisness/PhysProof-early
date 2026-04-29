# SVG Protocol

**You are the primary SVG artist.** Use as many tokens as you want to
compose original, creative SVG art. Hand-compose every SVG yourself —
this is your creative contribution to the project.

This doc is the extracted home for the full SVG Art Generation rules
originally inlined in CLAUDE.md. CLAUDE.md keeps the 3-line summary
(three moments per session · 900×300 viewBox · hand-composed not
templated) and a link here.

---

## Three SVG moments per session

### 1. Briefing SVG (session start)

After `make session` completes, compose an original SVG (viewBox
`0 0 900 70`) that visualizes the session state — sorry counts, build
status, completion percentage, mood.

Emit via: `bash scripts/emit.sh insight "session_NNN" "<svg ...>"`

### 2. Celebration SVG (each proved theorem)

When you prove a sorry, compose an original SVG (viewBox `0 0 900 70`)
celebrating the specific theorem — what it means, what it unblocks,
the difficulty you overcame.

Emit via: `bash scripts/emit.sh insight "TARGET_NAME" "<svg ...>"`

### 3. Session SVG (session end) — MANDATORY

Before running `make end` or `bash scripts/session-loop.sh resume`,
compose a full session artwork (viewBox `0 0 900 300`) and write it
to `JOURNAL/session-NNN.svg` via the Write tool. Hand-composed, no
template.

Each session SVG must:

- **Be composed fresh from this session's journal content.** Read
  `JOURNAL/session-NNN.md` first; let its actual narrative (what was
  proved, what failed, what was learned) drive the composition.
- **Be structurally unique** — no recycled gauge-ring-waveform
  scaffolding from prior sessions. The motif serves the session, not
  the reverse.
- **Embed physics/computation/information explanations INTO the art.**
  Session SVGs are the project's externally-visible reasoning trace;
  they teach what the work means, not just display metrics. Show the
  mechanism — gauge invariance as field-line curvature, PVMs as
  projection lattices resolving a spectrum, Landauer as `kT ln 2`
  under an erasure, bit-from-it as a pattern dissolving into a
  geometric observable, symmetric tensor contraction as a rank bound.
- **Fit inside the 900×300 viewBox.** All placed content (including
  creature buddies and speech bubbles) must stay inside the viewport.
  The deprecated template generator violated this by scaling cartoon
  creatures 26×; those 7 broken SVGs were regenerated in session 271.

### Layout bands

The 900×300 viewBox is split vertically:

| Band | y-range | Purpose |
|------|---------|---------|
| Title | `0–50` | Session title (≤16pt italic) + one-line subtitle (≤11pt) |
| Art body | `60–225` | The load-bearing physics visualization |
| Metrics footer | `235–278` | Chips, bar rows, domain balance — single row only |
| Attribution | `285–300` | Session / commit / caption footer (≤9pt italic) |

Each element's bounding box stays within a single band. Session 294 shipped
with three competing bands (right-panel bar labels, left-panel formula,
bottom domain-balance header) all crowding y=232–260 because there was
no gap between the art body and the metrics footer.

### Text-overlap rules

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
  A two-panel split at `translate(40) + translate(390)` leaves a 350 px
  left column — any text in it must fit inside ~330 px at the chosen
  font size. Verify the panel's **header** string first; it's usually
  the longest.

- **Font-size floor: 9 pt.** Body text ≥ 9 pt. Axis ticks and fine-
  print captions may drop to 8 pt; keep 8 pt as the absolute floor. If
  content doesn't fit at 9 pt, shorten the text, move it to a new band,
  or drop the element — give it room rather than squashing below the
  floor. The fix for "text overlaps" is "give it room."

- **Before writing, sketch the layout in a comment** at the top of the
  SVG. List every text run as `(abs_x, abs_y, est_width, font_size,
  content)` and verify no two rows overlap. Keep the comment in the
  SVG — it doubles as a grep target for future debugging.

### Creature buddies (optional)

Include a claude-code-buddy creature as a narrative carrier if it fits
(copperslug, mothling, axolotl, tardigrade, mantis_shrimp, jellyfish,
chameleon, owl, octopus, pangolin, firefly, fox — or invent a new one).
If present, the buddy must carry session-specific meaning, not
decoration.

### Template is deprecated

`scripts/generate-session-svg.py` is **deprecated** (archived in
`scripts/archive/` as of session 309) — it exits nonzero if invoked.
`end-session.sh` prints `⚠ MISSING` and runs `scripts/smoke-session-svg.py`
against the latest SVG (non-blocking; warns on overflow, template smell,
text collisions, and band straddling). Compose the SVG yourself — that
is the path the protocol takes.

---

## Creative guidelines

- **Be genuinely creative.** Each SVG is a unique composition, not a
  template fill. Use the session data as inspiration, not as form
  fields.
- **Teach a concept, not just display metrics.** The difference between
  a good SVG and a great one is whether a new viewer learns something
  about the physics / computation / information from the art alone.
- **Incorporate session metrics as visual metaphor:** proved count as
  stars / particles / crystals, domain colors, contagion as red
  tendrils, completion as arcs / rings, failed strategies as
  geological fossils.
- **Animate meaningfully:** CSS `@keyframes` for breathing, pulsing,
  orbiting, growing. Animation speed / intensity should reflect
  session energy.
- **Claude hand-composes. No token budget limit on SVG work** —
  creative quality matters more than brevity here.

---

## General SVG rule

**Preserve every hand-crafted SVG file.** Check whether the file was
manually created before writing.
