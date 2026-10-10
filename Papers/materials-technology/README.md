# From Proof to Prototype

An applications guide to PhysProof's materials science and technology results.

Canonical inputs are `content.json` (claims and exact CHSH records), `template.html` (article and interactive calculations), and `build.py`. Run `python3 Papers/materials-technology/build.py` from the repository root. The standard dashboard build runs it automatically. Outputs are `index.html`, `claim-audit.json` and the Markdown text edition `paper.md`.

The generator resolves source declarations, verifies hashes against reviewed source revision `48ee95d0d`, and checks all ten CHSH values, uncertainties and DOIs against their Lean records. A changed source requires a new source review, not merely refreshing a timestamp. Existing physical laws are distinguished from project-specific formal compositions; no mathematical priority claim or new physical discovery is asserted. Browser arithmetic is illustrative and does not execute Lean.

Run `node tests/materials-technology.mjs` for the numerical boundaries, interactive controls, mobile geometry and static fallback. After building the dashboard, run `node tests/papers-reading-contract.mjs` and the usual dashboard smoke. The paper lives at `/materials-technology` and is permanently listed under Papers.
