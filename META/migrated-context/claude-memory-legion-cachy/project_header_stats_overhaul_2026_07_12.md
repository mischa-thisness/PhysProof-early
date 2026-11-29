---
name: header-stats-overhaul-mission-strips-stale-dist-trap
description: "s711 header-stats overhaul: all 22 pills+modals plain-English + mission strips (spec.mission API); axiom-ledger 105-invisible bug + pillars 5-vs-6 hardcode fixed; CRITICAL trap: wrangler dev serves dist/ — npm run build BEFORE any local render gate."
metadata: 
  node_type: memory
  type: project
  originSessionId: 9732048e-3127-4859-820d-46033d5c930c
---

**s711 (2026-07-12)** — Header-stats overhaul (commit 0cdd2a06d): all 22 header
pills + modals audited/rewritten plain-English-first by a 21-unit workflow fleet
+ 3 adversarial verifiers (122 hunks applied via strict batch applier).

**New mission-strip API** (in `renderMetricReport`, rendered right after the
hook; CSS `.mreport-mission*` in `styles/base.js`):
`spec.mission = { chips: [{label: 'Yang&ndash;Mills', color: 'var(--cyan)'}], note: '...' }`
Canonical chips: Yang–Mills→cyan, Riemann→coral, GUP→purple, Bootstrap→amber,
AWARENESS→green, Cyclic Universe→blue, Honest count→red, It from Bit→purple,
Validation-as-proof→cyan, Self-measurement→purple. Custom modals (axioms,
the-work) hand-roll the same classes. New `plain-lang` modal branch +
clickable pill. Pillars modal order/counts/copy now fully data-driven
(handles the Companion track quantum-cyclic-universe; verdicts SHAPED/BLOCKED
only). Axiom ledger renders the real 0–6 taxonomy from
`scripts/axiom-stratification.py` LEVEL_NAMES (was: stale 0–3 buckets hiding
105 of 166 axioms, wrong names).

**Why:** the modals are the project's public self-explanation; stale copy and
invisible data are honesty defects even when every number is computed correctly.

**How to apply:**
- **CRITICAL local-gate trap:** `wrangler dev` serves the prebuilt
  `dashboard/dist/index.js` (`main` in wrangler.toml). After editing
  `src/`, run `cd dashboard && npm run build` BEFORE tests/dashboard-smoke.js,
  mobile-audit, or any local render probe — otherwise all gates pass green
  against the STALE build. Truth-check: `curl localhost:8788 | grep <new-string>`.
  (`make deploy` builds itself, so prod was never at risk; only local
  verification lies.) See [[feedback_dashboard]] for the other trap classes.
- Modal functional probe pattern: puppeteer + intercept `/api/*` → proxy to
  https://physproof.thisness.us (local CODE + prod DATA), stub external CDN
  scripts empty (else goto hangs on d3), `openModal` uses inline
  `style.display='flex'` — detect/close via that, not classes. Probe script:
  scratchpad probe-modals.js pattern (22/22 modals, mission strips, pageerrors).
- Verifier lesson (echoes [[project_verifier_audits_author_2026_07_06]]): the
  accuracy verifier corrected the ORCHESTRATOR's own brief (I glossed the GUP
  pillar as Generalized Uncertainty Principle; it is Grand Unified Proof per
  STRATEGY.md) — briefs are part of the audit surface.
- Rate-limit fleet shape (echoes [[project_workflow_completion_is_salvage_unit]]):
  8 big clusters died twice to session limits banking nothing; 21 per-stat
  units + workflow resume banked everything in one pass.
