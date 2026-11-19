# SVG Protocol

**You are the primary SVG artist.** Use as many tokens as you want to
compose original, creative SVG art. Hand-compose every SVG yourself —
this is your creative contribution to the project.

This doc is the source of truth for SVG art generation. CLAUDE.md and
OPERATIONS.md keep short summaries and link here.

**Four commitments, since the 2026-06 overhaul** (the overhaul's
tri-level toggle was removed in 2026-06; the commitments stand and the
2026-06-16 rewrite added the fourth):

1. **Teach the physics, not the process.** An SVG depicts the
   *mathematics* — the operator, the theorem, the bound, the spectrum,
   the concept. Process belongs in prose (journal text, heartbeat body).
2. **Stay legible on every screen.** Each load-bearing artwork ships a
   re-composed portrait **mobile twin** alongside the canonical desktop
   canvas. See § Viewports.
3. **Be honest.** An SVG is part of the project's externally-visible
   reasoning trace and is held to the same honesty discipline as the
   code. Never draw an unproved result as proved. See § Honesty in SVGs.
4. **Teach the *principle*, not just the structure.** The art must carry
   a plain-language conceptual through-line a non-expert can follow — the
   *why*, not only the symbolic skeleton. A diagram that shows *that* a
   form is sesquilinear but never says *why* sesquilinearity matters has
   only done half the job. See § Teaching the principle.

---

## Three SVG moments per session

### 1. Briefing SVG (session start)

After `make session` completes, the scripted generator
(`scripts/generate-briefing-svg.py`) emits a 900×70 strip that leads
with the **next frontier target** — what mathematics is about to be
attacked — with session-state counts demoted to a corner glyph. The
script handles this one automatically; you do not hand-compose it
unless a richer narrative is warranted.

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
ship the desktop canvas plus a portrait mobile twin (see below).

Each session SVG must:

- **Be composed fresh from this session's journal content.** Read
  `JOURNAL/session-NNN.md` first; let its actual narrative (what was
  proved, what failed, what was learned) drive the composition.
- **Be structurally unique** — no recycled gauge-ring-waveform
  scaffolding from prior sessions. The motif serves the session, not
  the reverse. (Checkable contract: § Per-session uniqueness.)
- **Embed physics/computation/information explanations INTO the art.**
  Session SVGs teach what the work means, not just display metrics.
  Show the mechanism — gauge invariance as field-line curvature, PVMs
  as projection lattices resolving a spectrum, Landauer as `kT ln 2`
  under an erasure, bit-from-it as a pattern dissolving into a
  geometric observable, symmetric tensor contraction as a rank bound.
- **Carry a principle caption** — one plain-language sentence (the
  *why*) in the caption sub-band, or plain-word annotated arrows, or a
  legend. See § Teaching the principle.
- **Carry an in-art honesty badge** tied to the headline theorem's
  `proof_kind` when the SVG names an exact result. See § Honesty in SVGs.
- **Open with a machine-checked `<!-- LAYOUT … -->` sketch comment** —
  every text run listed, overlaps designed out before drawing. See
  § Text-overlap rules.
- **Link the Lean locator to the in-app source popup.** When the art
  names an exact theorem with a `file:line`, give that locator
  `<text data-lean-file="PhysProof/…​.lean" data-lean-line="<n>" style="cursor:pointer" text-decoration="underline" fill="#8fb4ff">…​ ↗</text>`
  so a click opens the dashboard's Lean source popup (`openLeanFile`) and
  scrolls to the proof — staying in the SPA. The path must match
  `^PhysProof/[\w/]+\.lean$` (linter: `LEAN-LINK-BADPATH`). DOMPurify keeps
  `data-*`, so the hook survives. (A plain `https://` `<a>` still works as
  an external fallback, but the in-app popup is preferred.)
- **Ship a portrait mobile twin** (`session-NNN.mobile.svg`) whenever
  the canvas is text-bearing. Mandatory — see § Viewports.
- **Fit inside the viewBox.** All placed content (including creature
  buddies and speech bubbles) must stay inside the viewport.

---

## Viewports (desktop · mobile)

Every load-bearing artwork ships as the canonical desktop SVG plus a
portrait mobile twin; the dashboard chooses the viewport automatically
by screen width. (The 2026-06 tri-level *level* axis — three per-level
SVGs swapped by a dashboard toggle — was removed; one artwork now
carries the idea at every altitude: lead with the visual metaphor,
annotate with standard notation, and anchor the exact Lean-level
statement + honesty badge where space allows.)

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

### Authoring floors (what you must ship)

- **Scripted strips** (briefing, celebration): the generator handles
  them — free, the script does it.
- **Session-end** (flagship, once per session): the desktop canvas
  (`session-NNN.svg`) is mandatory; the portrait mobile twin
  (`session-NNN.mobile.svg`) is **MANDATORY for every text-bearing
  canvas** (a 900-wide canvas is illegible on phones — see the font
  arithmetic above). `smoke-session-svg.py` raises `MOBILE-TWIN-MISSING`
  on a text-bearing 900×300 canvas with no twin, and blocks under
  `--strict --require-twin` (grandfathered: only the session being closed
  is judged; existing files are not re-validated). Escape hatch:
  `ALLOW_MISSING_TWIN=1`.
- **Heartbeat** (hourly): required floor = **one physics SVG**. A
  portrait twin is optional and reserved for showcase exemplars.
  (See § Heartbeats.)

### Mobile twin convention (hand-authored inline SVGs)

In `heartbeats.md`, an entry's artwork is its inline `<svg>` block. To
ship a portrait twin alongside it, tag the twin with an HTML comment on
the line immediately before it:

```
<svg viewBox="0 0 900 160">…</svg>

<!-- svg:grad:mobile -->
<svg viewBox="0 0 460 320">…</svg>
```

The untagged block is the canonical desktop artwork; a block tagged
`<!-- svg:*:mobile -->` lands in `svg_mobile`. (The marker grammar
`svg:LEVEL:VIEWPORT` is a relic of the retired tri-level toggle —
historical entries still carry per-level markers, and the extractor
folds them down to one desktop SVG + one mobile twin, preferring
grad > undergrad > intuitive.) Session-end mobile twins live in a
sibling file (below), not in markers.

### Session-end file naming

- Desktop: `JOURNAL/session-NNN.svg` (canonical, as today).
- Mobile twin: `JOURNAL/session-NNN.mobile.svg`.

---

## Layout bands (desktop session canvas)

The 900×300 desktop viewBox is split vertically:

| Band | y-range | Purpose |
|------|---------|---------|
| Title | `0–50` | Session title (≤16pt italic) + one-line subtitle (≤11pt). Title text ends by **x≤700** to clear the badge. |
| Honesty badge | `0–50`, right gutter **x≥720**, baseline `y≈20` | Small pill, tied to `proof_kind` (§ Honesty in SVGs). Lives *inside* the title band's right gutter — adds no new gutter. |
| Art body | `60–225` | The load-bearing physics visualization |
| Principle caption | `200–222` (bottom of art band) | One plain-language sentence: the *why* (§ Teaching the principle). Inside the art band — adds no new gutter. |
| Metrics footer | `235–278` | One physics-result line preferred over a scoreboard; chips/bars stay a single row |
| Attribution | `285–300` | Session / commit / caption footer (≤9pt italic) |

The honesty badge and principle caption sit **inside** existing bands by
design, so they introduce **no new gutters** — the linter's band-gutter
check is unchanged. Each element's bounding box stays within a single band. Session 294
shipped with three competing bands all crowding y=232–260 because there
was no gap between the art body and the metrics footer. **Prefer one
physics-result line in the metrics band over a process scoreboard** —
the picture is about the mathematics, not the session stats.

The 460×820 mobile canvas reflows these into a vertical stack: title →
intuitive metaphor (full width) → diagram (full width, stacked, never
side-by-side) → exact-statement annotation → footer.

## Teaching the principle (the "why" mandate)

Commitment 4: the art must teach the *principle*, not only exhibit the
*structure*. A diagram can show *that* the off-diagonal spectral form is
sesquilinear without ever conveying *why* that matters (it is what makes
`⟨x, f(A) y⟩` a genuine inner-product pairing, the thing Riesz then
represents). Close that gap with **at least one** of:

- a **principle caption** — a plain-language sentence (≥ 40 chars, ≥ 6
  words, mostly non-symbolic) in the caption sub-band (`y 200–222`).
  *Good:* "the phase the four Born probabilities throw away is exactly
  what polarization puts back." *Not enough:* "1_S · symbol ℂ-linear"
  (symbols only — that is the metrics line's job, not the caption's);
- **annotated arrows** — arrows whose labels are plain words naming the
  mechanism ("phase recovered", "conjugate pair", "rank bound"), not
  bare symbols;
- a **legend** — a keyed glyph/colour → plain-meaning mapping.

The caption is the recommended path because the linter scores it cheaply
(`PRINCIPLE-CAPTION-MISSING`, advisory). For the scripted strips, a
per-domain principle line is supplied automatically by
`svg_physics_common.principle_for` (e.g. spectral → "energy levels sit in
a discrete ladder with a gap above the ground state"); the hand-authored
session/heartbeat SVGs write their own, specific to the session's result.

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
  values in § Viewports. If content doesn't fit, shorten the
  text, move it to a new band, or drop the element — give it room
  rather than squashing below the floor.

- **Open every text-bearing SVG with a machine-checked `<!-- LAYOUT … -->`
  sketch comment** (MANDATORY). Design the overlaps out *on paper* before
  drawing. The grammar, immediately after the opening `<svg …>`:

  ```
  <!-- LAYOUT viewport=desktop canvas=900x300
    (40, 32, 520, 16, "Session 666 · Hermitian sesquilinear form")
    (760, 20, 90, 10, "DISCHARGED")
    (40, 214, 470, 11, "the phase the Born probabilities throw away ...")
    (40, 256, 300, 12, "metrics line")
  -->
  ```

  **Never write `-->` inside the sketch** (s891). It closes the XML comment,
  so every row below it silently becomes markup and the sketch is truncated.
  The failure does not say so: it presents as a run of
  `LAYOUT-SKETCH-MISSING-ROW` warnings for exactly the rows that came after,
  which reads as "you forgot to list these" rather than "your comment ended
  here". Transliterate the arrow (`-->` → `on`, `→`, or `to`) in **both** the
  sketch row and the rendered `<text>`, so the row can still quote its run
  verbatim. Same hazard, different grammar, as the `/-` nesting trap in
  `docs/GOTCHAS.md` item 13.

  **One `(abs_x, abs_y, est_width, font_size, "content")` 5-tuple per
  `<text>` run** — the badge and the principle caption are text runs too,
  so they get a row like any other. Estimate width as
  `char_count × font_size × 0.55` and include any outer `translate(...)`
  shift. `smoke-session-svg.py` parses the block and requires every
  rendered `<text>` to match a row by content-prefix (first 10 chars) or
  position (±14px) — so a row's `"content"` may be a plain-ASCII
  transliteration of a glyph-heavy line and still match by position:
  `LAYOUT-SKETCH-ABSENT` / `LAYOUT-SKETCH-MISSING-ROW` (advisory; blocks
  under `--strict --require-sketch`). The comment also doubles as a grep
  target for future debugging.

## Heartbeats (physics by default, process allowed)

The heartbeat SVG depicts the **physics/math worked that hour** — the
operator, the theorem, the bound, the spectrum, the concept. The
**prose body carries the reflection**:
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

- If the artwork states a theorem (the exact-statement / Lean-level
  annotation), that theorem must be `genuine` or `specified` per the
  seven-bucket honest-count (`PROTOCOLS.md`) — not an open `sorry`, not
  an `_unconditional` companion still open.
- Drive any "PROVED" / "QED" framing off the `.sorry-db` `proof_kind`:
  `genuine` → celebrate; `axiom_discharged` → label "rests on a
  discharged axiom"; `specified` / `vacuous` → muted, label "type-level
  statement, not a genuine proof", never triumphant.
- Draw open work as open: a dashed boundary, an explicit `sorry`/`open`
  glyph, a `next:` pointer (session 605's `next: σ(diagOnBasis) =
  closure(range c)` is the model). Session 604's "N_max is not H_YM …
  but it is the same SHAPE" is the model for an honest analogy — it
  claims structural similarity, not the Clay theorem.
- When in doubt, draw the honest seam. The exact-statement
  annotation's demand for the *exact* object makes overclaiming
  conspicuous.

**In-art honesty badge.** When the SVG names an exact theorem, carry a
small pill in the title band's right gutter (`x≥720, y≈20`) whose text is
driven by that theorem's `proof_kind`:

| proof_kind | badge text | tone |
|------------|-----------|------|
| `genuine` | `PROVED` (or `QED`) | green |
| `axiom_discharged` | `RESTS ON AXIOM` | amber |
| `specified` | `TYPE-LEVEL` | muted |
| `vacuous` | `VACUOUS` | muted |
| open / `sorry` / `stuck` | `OPEN` + dashed seam | blue |

If the SVG names an exact theorem in its title/metrics, the badge MUST
match that theorem's bucket; sessions with no single headline theorem may
omit the badge. `smoke-session-svg.py` raises `HONESTY-BADGE-MISMATCH`
when a named non-genuine result is dressed up as `PROVED`/`QED` without
its honest token (advisory).

**Animation honesty.** A `fill="freeze"` *resolving* animation — a
spectrum settling, a bit erasing, a matrix diagonalising, a measurement
collapsing — implies a completed result, so it is reserved for
`genuine` proofs. Open / specified / axiom-discharged strips get only
neutral *ambient* motion (an indefinite loop) or none. The scripted
generators enforce this automatically (the briefing strip's open frontier
never "resolves"); `--check-generators` raises `HONESTY-ANIM` if a
non-genuine target animates as resolved.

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
- **Animate meaningfully:** CSS `@keyframes` or SMIL `<animate>` for
  breathing, pulsing, orbiting, growing, resolving. Animation speed /
  intensity should reflect the idea (a resolving spectrum, an erasure, a
  converging sequence), not generic sparkle. **Sanitizer-safety contract**
  (the dashboard sanitizes via DOMPurify's svg profile): **declarative
  only** — no `<script>`, no `<foreignObject>`, no `on*=` handlers, no
  `javascript:` URLs, no remote `href`. `smoke-session-svg.py` raises
  `UNSAFE-ANIMATION` on any of these — **always blocking** (a stripped
  handler renders the art broken or is a security hole). Keep
  animated-element counts modest (≤ ~120; the deprecated 050-era
  token-stream + orbit-swarm is the over-budget anti-pattern →
  `ANIM-OVERBUDGET`, advisory). Honesty: a `fill="freeze"` resolving
  animation is for `genuine` results only (§ Honesty in SVGs).
- **Claude hand-composes. No token budget limit on SVG work** —
  creative quality matters more than brevity here.

### Per-session uniqueness (checkable contract)

Do not reuse the prior session's element skeleton. `smoke-session-svg.py`
hashes each SVG's tag-sequence + 20px-grid geometry and raises
`STRUCTURAL-DUP` when a new session is ≥ 0.82 Jaccard-similar to any of
the last 8 (advisory — a legitimate multi-session motif *arc*, like the
664–666 measure-matrix family, scores below the threshold because element
counts and arrangement genuinely differ; only a verbatim scaffold reuse
crosses). The canonical thing this catches is the deprecated 050-era
gauge-ring / orbit-swarm / constellation scaffold reappearing unchanged.

### Creature buddies (optional)

Include a claude-code-buddy creature as a narrative carrier if it fits
(copperslug, mothling, axolotl, tardigrade, mantis_shrimp, jellyfish,
chameleon, owl, octopus, pangolin, firefly, fox — or invent a new one).
If present, the buddy must carry session-specific meaning, not
decoration.

---

## Adapt-don't-copy primitive catalog

> **These are inspiration to ADAPT, not a template to fill.** Copying one
> verbatim is exactly the recycled scaffolding the uniqueness linter
> flags (§ Per-session uniqueness). Choose the motif from *this* session's
> physics and deform it to the actual object — different counts, different
> proportions, different annotations. The scripted strips draw these
> parametrically (seeded by the decl name) in `svg_physics_common.py`; for
> hand-authored art they are a starting vocabulary, not a stamp.

Each entry: the **principle it teaches** + the 1–2-line SVG geometry.

1. **Spectral ladder** — *a self-adjoint operator's spectrum is a discrete
   set of eigenvalues with a gap above the ground state.* Axis `<line>` +
   dots at eigenvalue positions + a Δ-brace over the gap.
2. **Bloch sphere** — *a qubit state is a point on a sphere; phase is
   longitude.* `<ellipse>` equator + `<circle>` outline + a state `<line>`
   from centre + a great-circle `<path>`.
3. **Holonomy loop** — *parallel transport around a loop rotates the frame;
   curvature = the deficit angle.* Closed `<path>` loop + two frame-arrows
   (start vs returned) with an angle wedge.
4. **Root lattice** — *a Lie algebra's roots tile the plane in a Weyl-
   symmetric star.* `<polygon>` hexagon + 6 root `<line>`s from origin +
   a dotted lattice grid.
5. **Penrose causal diamond** — *causality bounds a region between past and
   future light-cones.* Two 45° cone `<path>`s meeting at a `<polygon>`
   diamond; shade the interior.
6. **RG-flow arrows** — *couplings flow under scale; fixed points are zeros
   of the beta function.* A `<path>` trajectory with `marker-end` arrows
   converging on a fixed-point `<circle>`; UV/IR labels.
7. **Young diagram** — *a partition / irrep is a left-justified box stack.*
   Rows of `<rect>` in decreasing length.
8. **Commutative square** — *two paths between objects agree.* Four corner
   labels + four `marker-end` edges + a central `=`/`⟳`.
9. **Fiber bundle** — *a bundle is a base with a fibre over each point; a
   section picks one per fibre.* Base `<line>` + vertical fibre "hair" +
   a wavy section `<path>` threading them.
10. **Level sets / contour map** — *a scalar field's structure is its
    nested contours.* Concentric closed `<path>`s + a gradient `<line>`
    arrow ⟂ to the contours.
11. **Phase portrait** — *a dynamical system's flow is its vector field;
    equilibria are where it vanishes.* A grid of short `marker-end`
    arrows + a spiral/saddle orbit + equilibrium `<circle>`.
12. **Čech nerve** — *a cover's overlaps form a simplicial complex.*
    Overlapping translucent `<circle>`s + a nerve linking intersecting
    centres.
13. **Potential well / bit-erasure** — *erasing a bit costs `kT ln 2`; a
    double well collapses to one.* A double-well `<path>` + an arrow
    lowering one barrier + a `kT ln 2` label.
14. **Coupled-oscillator chain** — *normal modes diagonalise coupled
    springs.* `<circle>` masses joined by zig-zag spring `<path>`s + a
    sine overlay for the mode shape.
15. **Lattice plaquette** — *gauge field lives on links; flux is the
    plaquette holonomy.* A `<rect>` cell with `marker-end` link arrows +
    a curved `U□` arrow inside.
16. **BF-tape / it-from-bit** — *a geometric observable resolves out of a
    bit pattern.* A grid of 0/1 cells dissolving (opacity gradient) into a
    smooth observable `<path>`.
17. **Density plot** — *a probability distribution as shaded intensity.* A
    `<rect>` filled by a gradient + contour overlays + a colourbar legend.
18. **Flow field / divergence** — *sources and sinks of a vector field.*
    Radiating `marker-end` arrows from a source `<circle>` into a sink.
19. **Mass-gap turnstile** — *a spectral gap above the vacuum: no states in
    `(0, Δ)`.* A vertical axis with a vacuum `<circle>` at 0, an empty
    shaded band, and the first excited level at Δ with a brace.
20. **Convergence polygon** — *a Cauchy sequence nests toward its limit.* A
    spiral of shrinking `<line>` segments converging on a limit `<circle>`
    inside an ε-ball.
21. **PVM / projection lattice** — *a measurement resolves identity into
    orthogonal projections summing to 1.* Stacked `<rect>` projectors with
    a `Σ = 1` brace (the native 664–666 family motif).

---

## Generated strip SVGs (900×70) — script contract

`generate-celebration-svg.py` and `generate-briefing-svg.py` (sharing
`scripts/svg_physics_common.py`) must:

- **Stay under the 4 KB message cap.** The dashboard API truncates
  SVG-bearing event messages at 4000 bytes (`routes.js` `msgLimit`);
  a strip over that renders garbled. Keep each variant well under 4 KB
  (a handful of labelled elements + one restrained motif backdrop, not
  hundreds of particles). The validator's `_is_strip` recognises the
  900×70 desktop strip, the 360×150 mobile twin, and the 900×120 feature
  strip, and byte-checks all three.
- **Carry real content.** Celebration: the proved theorem's plain
  meaning (`.sorry-db` `description`) + symbolic statement + Lean-precise
  tag, honesty-labelled by `proof_kind`. Briefing: the #1 frontier
  target (`.priority-ranking.json` → `.sorry-db`), counts demoted.
- **Teach the principle.** Each strip carries a per-domain plain-language
  principle line (`principle_for(domain, entry)`), drawn as the italic
  caption row at every level and viewport (the `--explain` payload carries
  the name and locator, not this line). Because the line is chosen from the
  decl's name and description and cannot tell a theorem from its
  refutation, the keyword lines and the `info` line name the subject
  ("about the mass gap: whether the spectrum has a gap above the vacuum")
  instead of asserting a result, the `frontier` fallback reads "no
  plain-language summary yet; the Lean statement is the claim", and
  `hasMassGap` and `free_scalar_not_hasMassGap` share one caption
  (`tests/test-svg-principle-captions.py`, 2026-11-16).
- **Be unique per theorem.** A deterministic seed (`seed_of(decl)` →
  SplitMix64 `Rng` → `derive_params`) drives the motif's hue rotation,
  element count, gap, phase, jitter, stroke rhythm, accent, and animation
  period — so two spectral theorems render visibly different art, yet a
  given decl is always identical (reproducible; no salted `hash()`,
  no `Math.random`). `--check-generators` raises `UNIQUENESS-COLLISION`
  if two distinct decls produce visually identical strips.
- **Auto-layout, never overlap.** Text flows into a fixed column
  (`x ∈ [14, 582]`) a full gutter before the motif box (`x ≥ 594`), and
  every run is `fit()`-ed (ellipsised) to its width — so text never
  collides with the motif or itself for any decl-name length. Adversarial
  long/dotted/unicode names are part of the generator self-test.
- **Pick the motif by domain** from the 22-motif registry, not at random
  (spectral → eigenvalue ladder, gauge → holonomy loop, Lie → root
  lattice, QFT → oscillator chain, information → bit-erasure well, sheaf →
  Čech nerve, measurement → Born-collapse bars, it-from-bit → Turing tape,
  pregeometry → causal-set Hasse diamond, holography → boundary-area bound,
  cosmology → bounce curve, …). The keyword table `_DOMAIN_KEYS` is ordered
  specific-first so a Quantum-Darwinism / cosmology decl is not swallowed
  by the broad `qft` / `operator` / `frontier` buckets. The motif is a
  low-opacity backdrop; the content is the foreground.
- **Link the footer to the in-app Lean source popup.** The technical
  footer (the `file:line` locator) carries `data-lean-file="<PhysProof/…
  .lean>"` (+ `data-lean-line="<n>"`), rendered underlined in link-blue
  with a ↗ glyph and `cursor:pointer`. The dashboard's document-level
  click delegation (`shell.js`, the `[data-lean-file]` branch) calls
  `openLeanFile(path, line)`, which opens the `lean-file-modal` popup and
  scrolls to the proof — **without leaving the SPA**. DOMPurify keeps
  `data-*` + `style`, so the hook survives sanitization. The path must
  match `/api/file`'s validator `^PhysProof/[\w/]+\.lean$` (exactly the
  `.sorry-db` `file` format) — the linter raises `LEAN-LINK-BADPATH`
  otherwise. The host (`svg_physics_common.lean_link_ok`) only emits the
  hook for a viewer-valid path; otherwise the footer is a plain line.
- **Use the feature strip sparingly.** The 900×120 feature strip
  (`--feature`, auto-detected) is reserved for genuine *keystone* proofs
  (`is_keystone`: hard/very-hard/millennium difficulty, a cascade
  unblocking ≥ 3, or a flagged frontier). It gives the principle caption
  its own legible row. Briefings never feature (a frontier is open, not
  proved). The `--level` / `--viewport` flags select content density and
  canvas; the feed consumes one strip per event.

## Template is deprecated

`scripts/generate-session-svg.py` is **deprecated** (archived in
`scripts/archive/` since session 309) — it exits nonzero if invoked.
`end-session.sh` runs `scripts/smoke-session-svg.py` against the latest
SVG (non-blocking banner; warns on overflow, template smell, text
collisions, band straddling, oversize, mobile-illegibility, honesty
mismatch, missing mobile twin, missing principle caption, missing layout
sketch, structural duplication, low contrast). `session-loop.sh resume`
runs it `--strict` (blocking) on the single latest SVG, scoped so prior
sessions are grandfathered. **`UNSAFE-ANIMATION` blocks unconditionally**
(broken/unsafe markup); the twin / sketch / contrast gates are opt-in via
`--require-twin` / `--require-sketch` / `--require-contrast` as the corpus
adopts them. Heartbeat SVGs are validated (advisory) via
`smoke-session-svg.py --heartbeat-svgs` (wired into `make heartbeat-lint`).
Compose the SVG yourself — that is the path the protocol takes.

---

## General SVG rule

**Preserve every hand-crafted SVG file.** Check whether the file was
manually created before writing.
