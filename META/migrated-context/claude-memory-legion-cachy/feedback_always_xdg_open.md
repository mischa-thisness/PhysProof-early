---
name: Don't auto-open SVG files in native OS
description: After generating or regenerating an SVG, do not run xdg-open (or any native-OS opener) on it. Just report the path. Reverses the earlier "always auto-open" directive.
type: feedback
originSessionId: c6ba36f7-bf53-4596-878d-f0f0c26d4160
---
Do not auto-open SVG files in the native OS.

**Why:** Mischa explicitly reversed the prior "always xdg-open" directive on 2026-05-07: *"stop opening SVG files in native os"*. The earlier rule (stated 2026-04-20) made every SVG generation pop a viewer, which became disruptive — especially during autonomous-loop iterations and parallel sessions where SVGs are emitted frequently (briefing + per-proved + session-end at minimum, plus celebration SVGs).

**How to apply:**
- After writing/regenerating an SVG (`JOURNAL/session-NNN.svg`, briefing SVGs, celebration SVGs, comparison panels, anything `*.svg`): **report the path in text and stop.** Do not invoke `xdg-open`, `open`, `feh`, or any other launcher.
- Mischa will open the file themselves when they want to look at it. The dashboard (`physproof.thisness.us`) is the canonical viewing surface for session SVGs anyway.
- This applies specifically to SVGs. For HTML previews, dashboards on a local server, or other artifacts where a URL must be opened to view it, ask first rather than auto-opening — the safe default after this reversal is "don't auto-open".
- The `xdg-open` reflex is most likely to trigger right after `Write` of an SVG file or after `python3 scripts/generate-celebration-svg.py` — guard those moments specifically.
