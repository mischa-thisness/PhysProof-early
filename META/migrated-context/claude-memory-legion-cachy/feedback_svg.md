---
name: SVG art — Claude is the primary artist; circle stats fill viewport
description: Hand-compose all SVG art (briefing, celebration, session). Three mandatory moments per session. Circle stats fill the viewport. Consolidated session 356.
type: feedback
originSessionId: bdd585fd-ca63-445d-af7a-7f092148107b
---
Claude is the primary SVG artist. Use as many tokens as needed to compose original, creative SVG art. Algorithmic randomization from Python scripts is a fallback for autonomous loops; the goal is unique compositions per moment.

**Why:** The live feed at physproof.thisness.us/live showcases the project's reasoning. Repeated template fills read as a checkmark factory; hand-composed SVGs read as scientific investigation. Mischa flagged the circle-fill issue 2026-03-28 with a screenshot showing wasted canvas space; the SVGs the project values most are the ones that occupy their viewport meaningfully.

**How to apply:**

### Three mandatory SVG moments per session

1. **Briefing SVG** after `make session` — viewBox `0 0 900 70`, emit via `emit.sh insight session_NNN "<svg ...>"`.
2. **Celebration SVG** per proved theorem — viewBox `0 0 900 70`, emit via `emit.sh insight TARGET_NAME "<svg ...>"`.
3. **Session SVG** before `make end` — viewBox `0 0 900 300`, write to `JOURNAL/session-NNN.svg` via the Write tool, hand-composed (no template fill).

### Composition rules

- Compose directly in conversation. Use session metrics as visual metaphor (stars, particles, waves, crystals, gauge fields, projection lattices).
- Animate with CSS `@keyframes` — breathing, pulsing, orbiting. Animation intensity reflects session energy.
- No size limit on SVG payloads.
- Embed physics/computation/information explanations INTO the art, not just metrics.

### Circle stats fill the viewport

Phase topology rings, proof constellations, completion rings should be ~60%+ of canvas area. The ring is the dominant visual element; constellation stars inside scale with proof count, but the ring itself stays viewport-filling.

### Buddy creatures (optional narrative carriers)

12 claude-code-buddies: copperslug, mothling, axolotl, tardigrade, mantis_shrimp, jellyfish, chameleon, owl, octopus, pangolin, firefly, fox. If included, the buddy carries session-specific meaning rather than decoration.

### Fallback scripts (autonomous loops only)

- `scripts/generate-celebration-svg.py` — auto-emits on every `proved` event.
- `scripts/generate-briefing-svg.py` — auto-emits at `mark-briefing-ingested.sh`.
- `scripts/archive/generate-session-svg.py` — deprecated session 309. Hand-compose to `JOURNAL/session-NNN.svg` instead.

**s875/s879 — the LAYOUT comment cannot contain `--`.** An XML comment must not
contain a double hyphen, and the LAYOUT sketch block is an XML comment. Writing
an em-dash as `--` inside a quoted layout string makes `ElementTree.parse` fail
with `not well-formed (invalid token)` at that line, and
`smoke-session-svg.py` reports it as `PARSE-ERROR` (always-blocking, even
without `--strict`). Bitten twice in one run. Use a comma, the word "and", or a
real `—` in the *rendered* `<text>` (which is fine) but never `--` inside the
comment. Cheap check before the smoke test:
`python3 -c "import xml.etree.ElementTree as ET; ET.parse('JOURNAL/session-NNN.svg')"`.
