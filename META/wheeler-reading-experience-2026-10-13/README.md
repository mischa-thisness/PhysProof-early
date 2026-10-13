# Wheeler reading edition

Task: `wheeler-reading-experience-2026-10-13`  
Author: Codex, with an independent read-only Codex review  
Branch: `codex/wheeler-reading-experience`  
Base: `f965fdf8438e21d9178a0a6d2ea298c49b904fdf` (fetched origin/main)  
Session: unassigned; worker investigation only

## Result

A more readable and explorable edition of `/wheeler-universe`: a new opening with generated Rule 110 artwork, larger prose and shorter lines, three reading depths, collapsible proof code, question-led chapter links, a controllable Rule 110 experiment, and a searchable 48-entry catalogue with independent formal-status and epistemic-tier filters. Includes narrow-screen layouts, light/dark themes, keyboard focus treatment, static citation links, reduced-motion handling, and useful no-JavaScript content.

All seven embedded Lean snippets are unchanged. No Lean source, theorem signature, shared chrome, registry schema, or paper history was edited. Source-backed corrections repair the async-network catalogue entry and tally, mistaken reference numbers, and prose that overstated finite encoding or exact simulation results. The Gunkel provenance caveat remains visible and its full explanation is preserved in a disclosure. Proof meaning and limitations stay visible at every depth.

## Owned paths

- `Wheeler-UniverseAsComputer.html`
- `dashboard/src/assets/wheeler-essay.js` (generated from the standalone HTML)
- `META/wheeler-reading-experience-2026-10-13/`

## Verification

- `python3 META/wheeler-reading-experience-2026-10-13/validate.py`: source/bundle identity, unchanged Lean snippets, 48 rows with counts 17/9/11/11, unique IDs and all fragment links, inline JavaScript parsing, independently specified Rule 110 generations and wraparound cases. Receipt: `source-validation.json`.
- `node --check dashboard/src/assets/wheeler-essay.js` and `git diff --check`.
- `npm run build --prefix dashboard`: full dashboard bundle. Log: `dashboard-build.log`.
- `node tests/dashboard-smoke.js --url https://physproof.thisness.us --skip-server`: public baseline. Log: `smoke-before.log`.
- `node tests/dashboard-smoke.js --url http://127.0.0.1:8794 --skip-server`: local built worker. Log: `smoke-after.log`. Both smoke runs passed all hard assertions; both have the same soft D3-blocked fallback warning.
- Interactive checks on the built route with shared site chrome, at 1280-pixel desktop and 390-pixel phone widths: no document overflow, legible independent diagram/table scroll regions, dark/light theme, all three depth buttons, seven proof disclosures, combined text/tier filters, exact row-number lookup, empty results, filter reset, seed changes, generation slider, and experiment reset.
- The generation slider was located and operated by its accessible name after an independent reviewer identified and we repaired its implicit-label association.
- Reduced-motion emulation yields `scroll-behavior: auto`. With JavaScript disabled, controls are hidden, 48 catalogue rows and seven native proof disclosures remain, and 35 static citation links remain usable. Emulation was restored afterward.
- Shared glossary emitted one transient TreeWalker callback error when JavaScript execution was disabled during the emulation test; ordinary interactions and subsequent reload produced no new error. Local Lean-reference index is unavailable in the unpopulated worker KV, so references remain text; no shared lookup code changed.
- Independent final source review found no further substantive scientific or semantic regression. Its accessibility finding was repaired.

The screenshots are browser captures of the local rendered edition. `desktop-light.jpg` and `mobile-light.jpg` show the opening; `mobile-experiment-dark.jpg` shows the experiment with two seeds and 24 updates.

## Scope of evidence and integration

No new Lean build is claimed: mathematical sources and displayed proof snippets are unchanged. Dashboard build output includes unavailable local trust/Lean-cache data in this isolated checkout, and is not a proof-build receipt. Historical proof-build statements in the essay are preserved rather than re-certified here.

The shared task registry submission pins the exact final commit and evidence blob hashes; consult that record for the submission SHA. Worker push, registry submission, integration, and publication are separate stages. The designated integrator must inspect the scoped commit, run the required integration checks, land it, publish, and verify `/wheeler-universe` publicly. No production deployment, main-branch merge, or canonical report write was performed by this worker. Keep the worktree until integration is verified.
