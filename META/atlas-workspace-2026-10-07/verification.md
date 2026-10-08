# Atlas workspace verification — 2026-10-07

Author: Codex. Session: 923.

- The full WebGL suite passed 95 of 96 checks; the remaining check is a soft, unchanged-pixel diagnostic for an animated evidence flood in SwiftShader. All hard checks passed.
- Current test atlas: manifest `446603b12e5c`, 15,351 nodes. The same close-up reported 0 idle frames, one picking pass reused through hover, a second pass after a camera move, zero invisible hull rebuilds, and 1,506 label candidates. This is about 90.2% fewer candidates than the complete node array; it is not an FPS claim.
- Camera, spatial-index, history-store, and binary-format checks passed. JavaScript syntax checked across the Atlas source and tests.
- Dashboard smoke passed all hard assertions with its existing D3 soft warning. Full local Lean integration completed successfully (8,884 jobs). No Lean source was changed by this work.
- Desktop (1440 × 900), phone (390 × 844), and landscape (844 × 390) controls were exercised. Desktop and phone screenshots were visually reviewed.

The first baseline browser run ended with exit 143 before completion. Its partial timings are not a reliable before/after benchmark. The saved source hashes identify the Atlas implementation tested here. These checks are local integration evidence, not an exact-commit independent kernel-replay receipt. Live deployment is recorded separately after publication.
