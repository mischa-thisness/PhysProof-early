# wiring_apply checkpoint (paper wiring implementer, s917)

started 2026-10-05

## CP1 edits applied
- created Papers/learning-curve/{index.html,README.md,refs.bib} (copied from staging; README Reproduction bundler sentence updated; status left STAGED)
- created scripts/bundle-learning-curve-paper.js (sed + hand header), generated dashboard/src/assets/learning-curve-paper.js (0 fonts.googleapis)
- edited index.js, site-registry.js, client-app.js, glossary.js (+compression-progress, +bayesian-surprise, Session 917 card), check-glossary-coverage.py, lei-audit.py, paper-manifests.py, tests/dashboard-mobile-audit.js, Papers/README.md, papers-index SKILL.md x2, CLAUDE.md, AGENTS.md, docs/POST-PUBLICATION-PLAN.md, docs/ARCHITECTURE.md
- status decision: LIVE markers written as STAGED (Papers/learning-curve/README.md, Papers/README.md bullet + ledger row, POST-PUBLICATION row) per paper_fix.md D25
## CP2 checks (all run 2026-10-05, working tree, wrangler dev :8791 local)
- bundle: wrote 144781 bytes; fonts.googleapis count 0
- node --check: 8/8 OK; py_compile 3/3 OK
- check-glossary-coverage --gate exit 0 (539 entries, clean); --summary "glossary coverage: clean"; --self-test OK
- check-glossary-semantic: 115 findings (baseline 115, unchanged)
- check-doc-freshness on client-app.js, glossary.js, bundled-data.js: exit 0, all fresh
- export-module-import-graph: 456 nodes; paper-manifests --self-test all pass; --emit-asset learning-curve closure 23 · axioms 0 · sorrys 0 · missing SchmidhuberCompiled (not landed yet; expected)
- npm run build OK; validate-dashboard-js: V8 syntax OK (1,892,228 chars), All pre-deploy validation checks passed
- local /learning-curve 200 (+ trailing slash 200); title, #pp-sat-mast, og:title, prev sib /p-vs-np, lean-ref-scan present, 0 fonts.googleapis; abstract phrase count 1; /p-vs-np now has sib /learning-curve; SPA PP_PAPERS count 1; glossary ids + Session 917 card present; /paper-manifests mentions learning-curve; headers text/html, public max-age=300, CSP with cdn.jsdelivr.net
- puppeteer @390: 121 mjx, 0 merror, scrollWidth 390, TOC present; only 404s favicon + /api/decl-index (KV; p-vs-np same)
- node tests/dashboard-smoke.js: exit 0, all hard assertions passed, 1 soft warn VIZ-D3-02
- mobile audit local paper routes: overflow 0 all 6 rows, chrome #pp-sat-mast found; gate 4 findings "font 10px < 11px" at 390 and 844x390 on BOTH /learning-curve and /p-vs-np
- make mobile-audit / /papers: papers 16 (prod baseline 15); 4 header-height gate findings identical on prod baseline (pre-existing)
- lei-audit --surface papers --summary --no-write: ran; .lei-audit.json md5 unchanged
DONE
