# PhysProof-Argon 3D Live Experience — Architecture & Implementation Plan

- **Investigation ID**: `physproof-argon-3d-2026-10-22`
- **Agent**: `Gemini 4 Argon`
- **Target Domain**: `https://physproof-argon.thisness.us` (`PhysProof-Argon.thisness.us`)
- **Cloudflare Service**: `physproof-argon` (bound to production KV namespace `PHYSPROOF` `3997ceb3dec04d4b87bfbaaa20262a23` on zone `thisness.us` `dbaf460d96c4a0c00fe34e3729de2e2d`)

## 1. Unified 3D Proof Cosmos Architecture

PhysProof-Argon unifies the **21,747-node Proof Atlas** (`.ilean` compiler declarations in `PATL` v1 binary format) and the **431-node Milestone Dependency Graph** (`.sorry-db` + `.module-import-graph.json` across Phases 0–11) into a single hardware-accelerated **WebGL2 + WebAssembly** 3D observatory with live cognitive activity emissions, live Lean 4 source code synchronization, interactive Header Stats lenses, a 631-entry Glossary Constellation, and a 24+ Paper & Pillar 3D Studio.

### Core Modules (`dashboard/src/argon/`)
1. `wasm-kernel.js` — Embedded WebAssembly binary kernel (`WebAssembly.instantiate` with `'wasm-unsafe-eval'` enabled in CSP) providing 60 fps 3D spring-damper morphing, ray-sphere spatial picking across 22,200+ bodies, and CSR cascade wavefront propagation.
2. `gl3d.js` — Custom WebGL2 multi-pass 3D renderer:
   - Instanced PBR/rim-lit spheres & polyhedra for 21,747 Atlas declarations, 1,024 Mathlib bedrock stars, and 431 Dependency Graph milestone Citadels.
   - 3D curved dependency filaments, live activity telemetry beams, shockwave rings, and Paper/Glossary-to-Lean anchor tethers.
   - 4 spatial geometries (`3D Proof Cosmos`, `3D Stratigraphic Towers`, `3D Force-Directed Dependency Nebula`, `Dual-Layer Helix Bridge`).
   - 6 shader lenses (`Honesty & Proof Kind`, `Axiom Trust L0–L5`, `Empirical World-Coupling`, `Frontier & Contagion Heat`, `Pillar Architecture`, `Temporal Session Time-Lapse`).
3. `catalog-data.js` — Generated compact index of the 631 Glossary entries (`glossary-entries.json`), concept coverage (`glossary-coverage.json`), and all Companion + Pillar Papers (`PP_PAPERS`, `PP_PILLARS`, `PP_FIRST_PERSON`, `PP_ESSAYS`, `PAPER_GUIDES`, `READING_PATHS`).
4. `app.js` — Full interactive client orchestrating:
   - Dual-graph Atlas + Milestone Dependency Graph fusion (`parseAtlasBin` + `buildAtlas` + `/api/state` + `/api/intelligence` + `/api/atlas/detail`).
   - Live Activity Emission Stream & Replay/Probe Studio (`/api/events`, `/api/state?lite=1&include=events,sysmetrics`, inline SVGs, Plain-Language Glosses `PLG`, 3D shockwave animations).
   - Live-Updated Lean 4 Source Inspector (`/api/file`, `/api/decl-index`, syntax highlighting, clickable declaration tokens, honesty gutter badges, live diff pulse).
   - Interactive Header Stats Bar (13 dual-action stat lenses that filter the 3D cosmos and open deep analytical drawers).
   - Interactive 631-term Glossary Constellation + hover tooltips (`/glossary-tooltips.js`).
   - Interactive Companion & Pillar Papers Studio with 3D Lean anchor filaments and split-screen paper/code reader.
5. `shell.js` — Self-contained HTML/CSS shell served at `/` on `physproof-argon.thisness.us` (and `/argon` on any host).
