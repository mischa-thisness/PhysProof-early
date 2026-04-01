# PhysProof Makefile — Continuous Learning Tooling
#
# Usage: make help

.PHONY: help session supersession parallel build check scan targets stats end superend sorry deploy sync-srht blueprints integrity guards calibrate regenerate docs emit monitor lint vacuous clean status quick backfill pantograph-scan pantograph-index pantograph-inspect pantograph-search pantograph-audit pantograph-calibrate pantograph-trace
# Aliases (backward compat)
.PHONY: sorry-list sorry-ready scan-references narratives diagrams latex vacuous-update lint-compile guard-check guard-generate docs-fetch docs-push audit contagion deps sig-drift sorry-docs csimp imports axioms envcheck proof-metrics noncomputable deadends search-index build-dashboard validate-statements mathlib-gaps

help:
	@echo "PhysProof Commands"
	@echo "════════════════════════════════════════════════════════════════"
	@echo ""
	@echo "  Session lifecycle"
	@echo "  ─────────────────────────────────────────────────────────────"
	@echo "  make session           Prepare new Claude Code session"
	@echo "  make supersession      EVERYTHING: session + calibrate + guards + regenerate + blueprints"
	@echo "  make end               Wrap up session (scan + commit + push)"
	@echo "  make superend          EVERYTHING: end + full integrity + calibrate + regen + deploy"
	@echo "  make parallel          Prepare parallel session (N sub-agents)"
	@echo "  make quick             Quick session: build + prove + commit (no full scan)"
	@echo "  make status            Project status at a glance (2s)"
	@echo "  make backfill          Backfill sorry-db from journal history"
	@echo ""
	@echo "  Build & query"
	@echo "  ─────────────────────────────────────────────────────────────"
	@echo "  make build             Build + error analysis"
	@echo "  make check F=...       Build single module"
	@echo "  make scan              Update .sorry-db + references"
	@echo "  make targets           Show top proof targets"
	@echo "  make stats             Project statistics"
	@echo "  make sorry             List sorry entries (ALL=1 for all)"
	@echo ""
	@echo "  Integrity"
	@echo "  ─────────────────────────────────────────────────────────────"
	@echo "  make integrity         Run ALL 13 standalone checks"
	@echo "  make vacuous           Detect vacuous declarations (UPDATE=1 to tag DB)"
	@echo "  make lint              Run env_linters + compile custom linter"
	@echo "    Individual: audit contagion deps sig-drift sorry-docs csimp"
	@echo "                imports axioms envcheck proof-metrics noncomputable"
	@echo "  make validate-statements  Validate theorem statements for plausibility"
	@echo "  make mathlib-gaps         Track Mathlib features blocking PhysProof"
	@echo ""
	@echo "  Continuous learning"
	@echo "  ─────────────────────────────────────────────────────────────"
	@echo "  make calibrate         Deadends + difficulty calibration from journals"
	@echo "  make guards            Generate assert_no_sorry guards (CHECK=1 for report)"
	@echo ""
	@echo "  Pantograph (proof intelligence)"
	@echo "  ─────────────────────────────────────────────────────────────"
	@echo "  make pantograph-scan   Extract goal states for all open sorrys"
	@echo "  make pantograph-index  Build tactic recommendation index"
	@echo "  make pantograph-inspect Resolve symbols for top sorrys"
	@echo "  make pantograph-search NAME=x  Tree search for a specific sorry"
	@echo "  make pantograph-audit  Sweep ALL open sorrys with exact? (~100 min)"
	@echo "  make pantograph-calibrate      Empirical difficulty from proof traces"
	@echo "  make pantograph-trace  Analyze proof traces, generate journal sections"
	@echo ""
	@echo "  Dashboard & publishing"
	@echo "  ─────────────────────────────────────────────────────────────"
	@echo "  make regenerate        Refresh all: references + narratives + metrics + sync"
	@echo "  make deploy            Deploy dashboard to physproof.thisness.us"
	@echo "  make blueprints        Generate blueprints (FORMAT=latex for LaTeX)"
	@echo "  make docs              Fetch Hypothesis annotations + push reports"
	@echo "  make emit              Emit stats (STREAM=1 for continuous monitoring)"
	@echo "  make sync-srht         Sync to SourceHut"
	@echo ""
	@echo "  Housekeeping"
	@echo "  ─────────────────────────────────────────────────────────────"
	@echo "  make clean             Clean build artifacts"

# ── Session lifecycle ────────────────────────────────────────

session:
	@bash scripts/start-session.sh

supersession:
	@echo "╔══════════════════════════════════════════════════════════════╗"
	@echo "║  SUPER SESSION START — comprehensive audit + refresh       ║"
	@echo "╚══════════════════════════════════════════════════════════════╝"
	@echo ""
	@echo "Phase 1/5: Difficulty calibration from journals..."
	@python3 scripts/calibrate-difficulty.py --apply 2>&1 | sed 's/^/  /'
	@echo ""
	@echo "Phase 2/5: Core session (build + scan + 14 integrity + briefing)..."
	@bash scripts/start-session.sh
	@echo ""
	@echo "Phase 3/5: Guards + deadend analysis..."
	@python3 scripts/generate-guards.py 2>&1 | tail -3 | sed 's/^/  /'
	@python3 scripts/attempt-log.py --deadends 2>&1 | sed 's/^/  /'
	@echo ""
	@echo "Phase 4/5: Dashboard regeneration (references + narratives + metrics)..."
	@python3 scripts/scan-references.py 2>&1 | tail -1 | sed 's/^/  /'
	@echo "  Generating AI narratives (this takes a few minutes)..."
	@python3 scripts/generate-narratives.py 2>&1 | tail -3 | sed 's/^/  /'
	@echo "  Generating mathematical papers (this takes a while)..."
	@python3 scripts/generate-papers.py 2>&1 | tail -3 | sed 's/^/  /'
	@echo "  Exporting papers to Papers/..."
	@python3 scripts/export-papers-html.py --clean 2>&1 | sed 's/^/  /'
	@echo "  Computing universe metrics..."
	@python3 scripts/compute-universe-metrics.py > /dev/null 2>&1
	@bash scripts/push-diagrams.sh 2>/dev/null | sed 's/^/  /' || true
	@bash scripts/push-dashboard.sh 2>&1 | sed 's/^/  /'
	@echo ""
	@echo "Phase 5/5: Blueprints..."
	@python3 scripts/generate-blueprints.py --static docs/blueprints 2>&1 | tail -1 | sed 's/^/  /'
	@echo ""
	@echo "╔══════════════════════════════════════════════════════════════╗"
	@echo "║  SUPER SESSION READY                                       ║"
	@echo "║  Ran: build, scan, 14 integrity checks, calibration,       ║"
	@echo "║       guards, references, narratives, papers,              ║"
	@echo "║       universe metrics,                                    ║"
	@echo "║       diagrams, dashboard sync, blueprints                 ║"
	@echo "╚══════════════════════════════════════════════════════════════╝"

end:
	@bash scripts/end-session.sh "$(or $(MSG),session update)"

superend:
	@bash scripts/superend-session.sh "$(or $(MSG),session update)"

parallel:
	@bash scripts/start-parallel-session.sh $(or $(AGENTS),12)

quick:
	@echo "Quick session: build → scan → commit"
	@bash scripts/lake-build.sh
	@bash scripts/sorry-scan.sh 2>/dev/null
	@python3 -c "import json; s=json.load(open('.sorry-db')).get('stats',{}); print(f\"  Sorrys: {s.get('total',0)} open, {s.get('done',0)} done\")"
	@git add PhysProof/ .sorry-db JOURNAL/ 2>/dev/null || true
	@git diff --name-only | xargs -r git add 2>/dev/null || true
	@git commit -m "$(or $(MSG),quick session update)" 2>/dev/null && echo "  Committed" || echo "  (nothing to commit)"
	@git push origin main 2>/dev/null && echo "  Pushed" || echo "  (push failed)"

status:
	@bash scripts/status.sh

backfill:
	@python3 scripts/backfill-sorry-from-journals.py

# ── Build & query ────────────────────────────────────────────

build:
	@bash scripts/lean-oracle.sh

check:
ifndef F
	$(error Usage: make check F=Analysis.UnboundedOperator.Basic)
endif
	@bash scripts/lean-oracle.sh $(F)

scan:
	@bash scripts/sorry-scan.sh
	@python3 scripts/scan-references.py

targets: scan
	@python3 scripts/next-target.py

stats: scan
	@echo ""
	@echo "═══ PhysProof Statistics ═══"
	@echo ""
	@echo "  Files:       $$(find PhysProof -name '*.lean' 2>/dev/null | wc -l || echo '?')"
	@echo "  Lines:       $$(find PhysProof -name '*.lean' -exec cat {} + 2>/dev/null | wc -l || echo '?')"
	@echo "  Definitions: $$(grep -rcE '^\s*(def|noncomputable def|structure|class) ' --include='*.lean' PhysProof/ 2>/dev/null | awk -F: '{s+=$$2}END{print s}' || echo '?')"
	@echo "  Theorems:    $$(grep -rcE '^\s*(theorem|lemma) ' --include='*.lean' PhysProof/ 2>/dev/null | awk -F: '{s+=$$2}END{print s}' || echo '?')"
	@echo "  Sessions:    $$(ls JOURNAL/session-*.md 2>/dev/null | wc -l || echo 0)"
	@echo ""
	@python3 -c "\
import json; \
f=open('.sorry-db'); db=json.load(f); s=db.get('stats',{}); \
print('  Sorry breakdown:'); \
for k in ['total','done','ready','blocked','stuck','in_progress']: \
    v=s.get(k,0); bar='█'*v+'░'*(max(s.values())-v) if s.values() else ''; \
    print(f'    {k:14s} {v:3d}  {bar}') \
" 2>/dev/null || echo "  (run make scan)"
	@echo ""

sorry:
ifdef ALL
	@python3 scripts/update-sorry.py --list
else
	@python3 scripts/update-sorry.py --list-ready
endif

# ── Pantograph (proof intelligence) ──────────────────────────

pantograph-scan: scan
	@python3 scripts/pantograph-scan.py

pantograph-index:
	@python3 scripts/pantograph-index.py

pantograph-inspect:
	@python3 scripts/pantograph-inspect.py

pantograph-search:
ifndef NAME
	$(error Usage: make pantograph-search NAME=sorry_name)
endif
	@python3 scripts/pantograph-search.py --name $(NAME) --save-trace --emit --verbose

pantograph-audit:
	@echo "Pantograph audit: sweeping all open sorrys with exact?..."
	@python3 scripts/pantograph-audit.py --timeout 60 --emit 2>&1 | sed 's/^/  /'
	@echo "Audit complete. Results in .pantograph-audit.json"

pantograph-calibrate:
	@python3 scripts/pantograph-calibrate.py

pantograph-trace:
	@python3 scripts/pantograph-trace.py --markdown --update-patterns

# ── Integrity ────────────────────────────────────────────────

integrity: audit vacuous-update contagion deps sig-drift sorry-docs csimp lint imports axioms envcheck proof-metrics noncomputable
	@echo ""
	@echo "Full integrity suite complete (13 standalone checks)."

vacuous:
ifdef UPDATE
	@python3 scripts/detect-vacuous.py --update-db || true
else
	@python3 scripts/detect-vacuous.py || true
endif

lint:
	@lake env lean PhysProof/Linter.lean 2>&1 | tail -3
	@bash scripts/run-lint.sh

# Individual checks (usable standalone, not in help)
audit:
	@bash scripts/audit-scan.sh
	@echo ""
	@bash scripts/audit-scan.sh --stats

contagion:
	@python3 scripts/axiom-contagion.py

deps:
	@python3 scripts/validate-deps.py

sig-drift:
	@python3 scripts/signature-registry.py

sorry-docs:
	@python3 scripts/sorry-doc-audit.py

csimp:
	@bash scripts/csimp-scan.sh

imports:
	@bash scripts/check-imports.sh

axioms:
	@bash scripts/axiom-audit.sh

envcheck:
	@bash scripts/envcheck.sh

proof-metrics:
	@bash scripts/proof-metrics.sh

noncomputable:
	@python3 scripts/noncomputable-audit.py || true

validate-statements:
	@python3 scripts/validate-statements.py

mathlib-gaps:
	@python3 scripts/mathlib-gaps.py

# ── Continuous learning ──────────────────────────────────────

calibrate:
	@python3 scripts/attempt-log.py --deadends
	@echo ""
	@python3 scripts/calibrate-difficulty.py --apply

guards:
ifdef CHECK
	@python3 scripts/generate-guards.py --check
else
	@python3 scripts/generate-guards.py
endif

# ── Dashboard & publishing ───────────────────────────────────

regenerate:
	@python3 scripts/scan-references.py
	@echo "Generating AI narratives..."
	@python3 scripts/generate-narratives.py
	@echo "Generating mathematical papers..."
	@python3 scripts/generate-papers.py
	@echo "Exporting papers to Papers/..."
	@python3 scripts/export-papers-html.py --clean
	@echo "Computing universe metrics..."
	@python3 scripts/compute-universe-metrics.py
	@bash scripts/push-diagrams.sh 2>/dev/null || true
	@echo "Syncing to dashboard..."
	@bash scripts/push-dashboard.sh
	@echo ""
	@echo "Dashboard regenerated (references + narratives + metrics + diagrams + sync)."

deploy:
	@bash scripts/deploy-dashboard.sh

blueprints:
ifdef FORMAT
	@echo "Generating LaTeX blueprints..."
	@python3 scripts/generate-blueprints.py --latex docs/latex
	@echo "Done. Compile with: cd docs/latex && pdflatex physproof-blueprint.tex"
else
	@echo "Generating static HTML blueprints..."
	@python3 scripts/generate-blueprints.py --static docs/blueprints
	@echo "Done. Open docs/blueprints/index.html to browse."
endif

docs:
	@python3 scripts/fetch-hypothesis-docs.py
	@bash scripts/push-reports.sh

emit:
ifdef STREAM
	@echo "Starting system metrics monitor (Ctrl+C to stop)..."
	@python3 scripts/emit-sysmetrics.py --interval 5
else
	@bash scripts/emit-stats.sh
endif

sync-srht:
	@bash scripts/sync-sourcehut.sh

# ── Housekeeping ─────────────────────────────────────────────

clean:
	@lake clean 2>/dev/null || true
	@rm -f .last-build-output .sorry-db.tmp .session-briefing.md

# ── Backward-compat aliases ──────────────────────────────────

sorry-list: ; @python3 scripts/update-sorry.py --list
sorry-ready: ; @python3 scripts/update-sorry.py --list-ready
scan-references: ; @python3 scripts/scan-references.py
narratives: ; @echo "Generating AI narratives..." && python3 scripts/generate-narratives.py
papers: ; @echo "Generating mathematical papers..." && python3 scripts/generate-papers.py
diagrams: ; @bash scripts/push-diagrams.sh
latex: ; @python3 scripts/generate-blueprints.py --latex docs/latex
vacuous-update: ; @python3 scripts/detect-vacuous.py --update-db || true
lint-compile: ; @lake env lean PhysProof/Linter.lean 2>&1 | tail -5 && echo "Linter compiled OK."
guard-check: ; @python3 scripts/generate-guards.py --check
guard-generate: ; @python3 scripts/generate-guards.py
docs-fetch: ; @python3 scripts/fetch-hypothesis-docs.py
docs-push: ; @bash scripts/push-reports.sh
deadends: ; @python3 scripts/attempt-log.py --deadends
search-index: ; @python3 scripts/build-search-index.py
monitor: ; @python3 scripts/emit-sysmetrics.py --interval 5
build-dashboard: ; @cd dashboard && npm run build
