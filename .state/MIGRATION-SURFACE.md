# State-Path Migration Audit

> **Historical audit snapshot (provenance preserved).** This file records the point-in-time state-path reference census captured when `.state/` buckets were designed. References below to `scripts/extract-paradigm-data.py` and `.paradigm-data.json` reflect the tree at capture time; both were subsequently retired and deleted when `/paradigm` was removed. See [`.state/README.md`](README.md) for the live state classification contract.

Total hardcoded references to root-dotfile state: **943**

## Per-bucket references

| Target bucket | Reference count |
|---------------|----------------:|
| `.state/memory/` | 603 |
| `.state/audits/` | 218 |
| `.state/cache/` | 122 |

## Per caller-category

| Caller | Reference count |
|--------|----------------:|
| scripts | 864 |
| Makefile | 10 |
| dashboard | 46 |
| planning | 3 |
| claude | 13 |
| other | 7 |

## Per dotfile (top 20 by reference count)

### `.sorry-db` → `.state/memory/sorry-db`
390 references

- `dashboard/src/html/shell.js:2176` — definition: '<p>The <strong>Yang&ndash;Mills mass gap</strong> problem &mdash; the $1M Mil
- `dashboard/src/html/shell.js:2323` — 'unblocked': '<p><code>status: ready</code> in <code>.sorry-db</code>: no unproved depende
- `dashboard/src/html/shell.js:2398` — { label: '.sorry-db', fileHint: 'sorrys[].status field' },
- `dashboard/src/html/shell.js:2540` — definition: '<p><code>push-dashboard.sh</code> bundles the latest <code>.sorry-db</code>, 
- `dashboard/src/html/shell.js:2697` — defHtml += '<p style="margin-top:12px"><strong>Silent findings:</strong> ' + silentTotal +
- … and 385 more

### `.contagion-db` → `.state/memory/contagion-db`
49 references

- `dashboard/src/html/shell.js:7884` — if (_ax.contagion) html += _fcAx('contagion', _ax.contagion, 'Sorry-in-def contagion via .
- `dashboard/src/assets/in-verse-paper.js:5` — export const IN_VERSE_PAPER_HTML = "<!doctype html>\n<html lang=\"en\">\n<head>\n<meta cha
- `dashboard/.planning/physproof-studio/js/tests/welcome-screen.test.js:135` — if (tier === 2) return "Add .contagion-db and .audit-db files to unlock contagion chains a
- `scripts/extract-paradigm-data.py:5` — Reads .sorry-db, .contagion-db, .audit-db, and PhysProof source files to produce
- `scripts/extract-paradigm-data.py:68` — contagion_db_path = os.path.join(PROJECT_DIR, '.contagion-db')
- … and 44 more

### `.axiom-stratification.json` → `.state/memory/axiom-stratification.json`
46 references

- `dashboard/src/html/shell.js:3086` — emHtml += '<h3 style="color:var(--text);margin:14px 0 6px;font-size:12px">Axiom debt (from
- `dashboard/src/assets/awareness-paper.js:5` — export const AWARENESS_PAPER_HTML = "<!DOCTYPE html>\n<html lang=\"en\">\n<head>\n<meta ch
- `dashboard/src/assets/in-verse-paper.js:5` — export const IN_VERSE_PAPER_HTML = "<!doctype html>\n<html lang=\"en\">\n<head>\n<meta cha
- `dashboard/src/assets/yang-mills-paper.js:5` — export const YANG_MILLS_PAPER_HTML = "<!DOCTYPE html>\n<html lang=\"en\">\n<head>\n<meta c
- `dashboard/src/assets/bootstrap-paper.js:5` — export const BOOTSTRAP_PAPER_HTML = "<!DOCTYPE html>\n<html lang=\"en\">\n<head>\n<meta ch
- … and 41 more

### `.proof-kind-summary.json` → `.state/audits/proof-kind-summary.json`
42 references

- `dashboard/src/html/shell.js:2682` — var defHtml = '<p>Lean&apos;s kernel checks proof terms; it cannot tell you which proofs d
- `dashboard/src/assets/awareness-paper.js:5` — export const AWARENESS_PAPER_HTML = "<!DOCTYPE html>\n<html lang=\"en\">\n<head>\n<meta ch
- `dashboard/src/assets/in-verse-paper.js:5` — export const IN_VERSE_PAPER_HTML = "<!doctype html>\n<html lang=\"en\">\n<head>\n<meta cha
- `dashboard/src/assets/yang-mills-paper.js:5` — export const YANG_MILLS_PAPER_HTML = "<!DOCTYPE html>\n<html lang=\"en\">\n<head>\n<meta c
- `dashboard/src/assets/bootstrap-paper.js:5` — export const BOOTSTRAP_PAPER_HTML = "<!DOCTYPE html>\n<html lang=\"en\">\n<head>\n<meta ch
- … and 37 more

### `.session-briefing.md` → `.state/cache/session-briefing.md`
42 references

- `.claude/hooks/mid-session-checkpoint.sh:5` — # Check session age from .session-briefing.md mtime
- `.claude/hooks/mid-session-checkpoint.sh:6` — BRIEFING=".session-briefing.md"
- `.claude/hooks/enforce-briefing-ingestion.js:42` — reason: "BLOCKED: You must fully ingest .session-briefing.md before launching agents.\n" +
- `scripts/retrospective.py:33` — BRIEFING = PROJECT_ROOT / ".session-briefing.md"
- `scripts/retrospective.py:63` — """Extract top targets from .session-briefing.md."""
- … and 37 more

### `.strategy-index.json` → `.state/memory/strategy-index.json`
20 references

- `scripts/knowledge-query.py:7` — - .strategy-index.json (strategies with effectiveness)
- `scripts/knowledge-query.py:65` — idx = load_json(PROJECT_ROOT / '.strategy-index.json')
- `scripts/strategy-index.py:11` — Persists to .strategy-index.json for cross-session learning.
- `scripts/strategy-index.py:31` — INDEX_PATH = '.strategy-index.json'
- `scripts/proof-obligations.py:37` — STRATEGY_IDX = os.path.join(PROJECT_DIR, ".strategy-index.json")
- … and 15 more

### `.references-db` → `.state/memory/references-db`
20 references

- `scripts/scan-references.py:5` — .references-db JSON with typed reference entries.
- `scripts/scan-references.py:18` — DB_FILE = ".references-db"
- `scripts/next-target.py:252` — ref_db_path = os.path.join(os.path.dirname(__file__), '..', '.references-db')
- `scripts/next-target.py:334` — # Show enriched data from .references-db if available
- `scripts/generate-narratives.py:5` — formalization file to its cited research. Reads .references-db and .sorry-db,
- … and 15 more

### `.papers-db` → `.state/memory/papers-db`
20 references

- `scripts/build-search-index.py:155` — PAPERS_DB = PROJECT_ROOT / ".papers-db"
- `scripts/build-search-index.py:159` — """Extract searchable chunks from .papers-db (generated HTML papers)."""
- `scripts/export-papers-html.py:2` — """export-papers-html.py -- Export .papers-db entries as self-contained HTML files in Pape
- `scripts/export-papers-html.py:18` — PAPERS_DB = ".papers-db"
- `scripts/export-papers-html.py:169` — print("No papers in .papers-db.")
- … and 15 more

### `.axiom-discharge-report.json` → `.state/audits/axiom-discharge-report.json`
20 references

- `scripts/register-axiom-discharged.py:10` — This post-processor closes that gap. It reads `.axiom-discharge-report.json`,
- `scripts/register-axiom-discharged.py:41` — REPORT = os.path.join(PROJECT_DIR, ".axiom-discharge-report.json")
- `scripts/audit-state-paths.py:60` — ".axiom-discharge-report.json": "audits",
- `scripts/superend-session.sh:502` — && echo "    Axiom-discharge: updated .axiom-discharge-report.json" \
- `scripts/detect-axiom-discharge.py:29` — Output: `.axiom-discharge-report.json`
- … and 15 more

### `.emission-compliance.json` → `.state/audits/emission-compliance.json`
19 references

- `scripts/knowledge-query.py:11` — - .emission-compliance.json (emission quality)
- `scripts/retrospective.py:34` — COMPLIANCE_DB = PROJECT_ROOT / ".emission-compliance.json"
- `scripts/analytics-audit.sh:170` — check_json emission-compliance.json .emission-compliance.json     sessions       20
- `scripts/freshness-watchdog.py:190` — """Check .emission-compliance.json existence."""
- `scripts/freshness-watchdog.py:191` — path = PROJECT_ROOT / '.emission-compliance.json'
- … and 14 more

### `.priority-ranking.json` → `.state/audits/priority-ranking.json`
19 references

- `scripts/proof-obligations.py:36` — PRIORITY_DB = os.path.join(PROJECT_DIR, ".priority-ranking.json")
- `scripts/contagion-priority.py:32` — OUTPUT_PATH = os.path.join(PROJECT_DIR, ".priority-ranking.json")
- `scripts/calibration-delta.py:98` — ap.add_argument("--priority", default=".priority-ranking.json")
- `scripts/plausible-plays.py:5` — Inputs: .sorry-db, .priority-ranking.json, data/experiment-benchmark.json (if present),
- `scripts/plausible-plays.py:128` — ap.add_argument("--priority", default=".priority-ranking.json")
- … and 14 more

### `.paradigm-data.json` → `.state/memory/paradigm-data.json`
17 references

- `dashboard/src/html/shell.js:2450` — { label: '.paradigm-data.json', fileHint: 'empirical_coverage key' },
- `scripts/extract-paradigm-data.py:6` — .paradigm-data.json with trust hierarchy, axiom health, and metadata. This JSON
- `scripts/extract-paradigm-data.py:1188` — """Write paradigm data to .paradigm-data.json."""
- `scripts/extract-paradigm-data.py:1190` — output_path = os.path.join(PROJECT_DIR, '.paradigm-data.json')
- `scripts/extract-paradigm-data.py:1262` — print(f"Wrote .paradigm-data.json ({os.path.getsize(output_path)} bytes)")
- … and 12 more

### `.proof-claims.json` → `.state/audits/proof-claims.json`
17 references

- `scripts/audit-state-paths.py:70` — ".proof-claims.json": "audits",
- `scripts/meta-orchestrator.py:9` — plan      — Scan sorrys, filter, assign to agents, write .proof-claims.json
- `scripts/meta-orchestrator.py:13` — update    — Update .proof-claims.json with agent results
- `scripts/meta-orchestrator.py:53` — if os.path.exists('.proof-claims.json'):
- `scripts/meta-orchestrator.py:54` — return load_json('.proof-claims.json')
- … and 12 more

### `.retrospective.json` → `.state/audits/retrospective.json`
16 references

- `scripts/play-retro-rank.py:5` — Reads: .retrospective.json, .sorry-db, JOURNAL/session-*.md (last 8).
- `scripts/play-retro-rank.py:194` — ap.add_argument("--retro", default=".retrospective.json")
- `scripts/predictive-prevention.py:7` — - .retrospective.json recent session stucks / pivots
- `scripts/retrospective.py:12` — Accumulates learning across sessions in .retrospective.json.
- `scripts/retrospective.py:31` — RETRO_DB = PROJECT_ROOT / ".retrospective.json"
- … and 11 more

### `.regime.json` → `.state/cache/regime.json`
14 references

- `dashboard/src/html/glossary.js:162` — <p>Session 308 introduced a three-state classifier — <code>scripts/regime-detect.py</code>
- `dashboard/src/html/glossary.js:306` — <p><strong>Session-classifier vocabulary</strong> — added <a href="#regime">session regime
- `scripts/audit-state-paths.py:75` — ".regime.json": "cache",
- `scripts/governance-state.py:6` — - Regime (.regime.json)
- `scripts/governance-state.py:35` — REGIME = ROOT / ".regime.json"
- … and 9 more

### `.conditional-form-report.json` → `.state/audits/conditional-form-report.json`
13 references

- `scripts/audit-state-paths.py:61` — ".conditional-form-report.json": "audits",
- `scripts/detect-witness-depth.py:52` — CONDITIONAL_REPORT = os.path.join(PROJECT_DIR, ".conditional-form-report.json")
- `scripts/detect-conditional-form.py:29` — .conditional-form-report.json
- `scripts/detect-conditional-form.py:42` — REPORT_PATH = os.path.join(PROJECT_DIR, ".conditional-form-report.json")
- `scripts/classify-proof-kind.py:6` — - .conditional-form-report.json  → specified
- … and 8 more

### `.daemon-registry.json` → `.state/cache/daemon-registry.json`
12 references

- `scripts/emit-sysmetrics.py:31` — REGISTRY_FILE = os.path.join(PROJECT_DIR, ".daemon-registry.json")
- `scripts/freshness-watchdog.py:120` — registry_path = PROJECT_ROOT / '.daemon-registry.json'
- `scripts/audit-state-paths.py:81` — ".daemon-registry.json": "cache",
- `scripts/push-inverter.sh:171` — # Writes the current time + our PID into .daemon-registry.json so the
- `scripts/push-inverter.sh:175` — local registry="$PROJECT_DIR/.daemon-registry.json"
- … and 7 more

### `.emit-stats` → `.state/cache/emit-stats`
12 references

- `.claude/hooks/mid-session-checkpoint.sh:18` — if [ -f ".emit-stats-done" ]; then
- `.claude/hooks/mid-session-checkpoint.sh:19` — emit_mtime=$(stat -c%Y ".emit-stats-done" 2>/dev/null || echo 0)
- `.claude/hooks/enforce-briefing-ingestion.js:11` — * Also blocks if emit-stats hasn't been called (checks .emit-stats-done flag,
- `.claude/hooks/enforce-briefing-ingestion.js:36` — const statsFlag = path.join(projectRoot, '.emit-stats-done');
- `.claude/hooks/enforce-briefing-ingestion.js:58` — "(Flag .emit-stats-done is created automatically by emit-stats.sh)"
- … and 7 more

### `.kernel-sorry-db` → `.state/memory/kernel-sorry-db`
11 references

- `dashboard/src/html/shell.js:7884` — if (_ax.contagion) html += _fcAx('contagion', _ax.contagion, 'Sorry-in-def contagion via .
- `dashboard/src/assets/in-verse-paper.js:5` — export const IN_VERSE_PAPER_HTML = "<!doctype html>\n<html lang=\"en\">\n<head>\n<meta cha
- `scripts/generate-guards.py:14` — 2. `.kernel-sorry-db` — authoritative collectAxioms query against the
- `scripts/generate-guards.py:19` — can't cause false skips. Cached in `.kernel-sorry-db`, keyed on the
- `scripts/generate-guards.py:55` — KERNEL_SORRY_DB = os.path.join(PROJECT_DIR, ".kernel-sorry-db")
- … and 6 more

### `.emit-stats-done` → `.state/cache/emit-stats-done`
11 references

- `.claude/hooks/mid-session-checkpoint.sh:18` — if [ -f ".emit-stats-done" ]; then
- `.claude/hooks/mid-session-checkpoint.sh:19` — emit_mtime=$(stat -c%Y ".emit-stats-done" 2>/dev/null || echo 0)
- `.claude/hooks/enforce-briefing-ingestion.js:11` — * Also blocks if emit-stats hasn't been called (checks .emit-stats-done flag,
- `.claude/hooks/enforce-briefing-ingestion.js:36` — const statsFlag = path.join(projectRoot, '.emit-stats-done');
- `.claude/hooks/enforce-briefing-ingestion.js:58` — "(Flag .emit-stats-done is created automatically by emit-stats.sh)"
- … and 6 more

## Migration assessment

**High risk**: over 200 references. Migrate in stages; consider symlink compatibility shim.