---
name: more_audit_program
description: "The s873-s884 MORE-menu program (plan audit-and-propose-how-melodic-whistle) — what shipped, what was deliberately deferred"
metadata: 
  node_type: memory
  type: project
  originSessionId: 46b13904-2d90-4e74-89c4-1aa74ff46f27
  modified: 2026-08-24T17:42:35.922Z
---

**s873–s884 (2026-08-21 → 2026-08-24).** The approved MORE-menu program
(plan file `~/.claude/plans/audit-and-propose-how-melodic-whistle.md`) is
essentially complete. Shipped: Stage 1 truth fixes A–H + ghost tripwire;
Stage 2 satellite chrome (`dashboard/src/lib/satellite-chrome.js` +
`site-registry.js`) + papers fonts/dark/TOC; Stage 3 rich grouped More menu,
derived Cmd-K, /papers gallery, pill retirement, /story SSR; Stage 4 all six
showpieces (honest-history descent chart, sorrys dossier wall, axiom-sim
what-if + graveyard, falsifiers risk board, awareness instrument panel with
Landauer/Bekenstein bracket + thermostat 2×2, chsh dial + S(θ) curve with
Storz 2023); Stage 5 /lessons v2 over the `lessons-index` KV store
(`/api/lessons`, 5053 entries) + glossary registration of einselection.

**Deliberately deferred, not forgotten:** shared PLG/trust-chip CSS
extraction into `styles/components.js` (three inline variants exist:
falsifiers, awareness/live, chsh — consistent enough; extract when a fourth
appears); registry-driven sibling cross-link footers (masthead siblings +
papers prev/next cover the need).

**Operational facts learned:** mobile-audit `--local-shell` serves the SPA
shell ONLY to SPA_PATHS since s884 — satellite routes pass through to the
BASE URL, i.e. the deployed page, so satellite findings in local-shell mode
are about production, not the working tree. deploy-dashboard.sh's atlas sync
writes blobs-then-manifest but does NOT gate the manifest on blob success —
a transient blob-put failure left `/api/atlas/bin/<hash>` 404 while the
manifest pointed at it (fixed by hand re-PUT; heartbeat 615; the gate fix
is still unwritten). The `emit.sh` flush loop over a big queue is the real
close-out wedge (peer's prop-2026-08-24-001), not a missing curl timeout.
