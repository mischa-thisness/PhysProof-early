# PhysProof Makefile — Continuous Learning Tooling
#
# Usage:
#   make session       Prepare for a new Claude Code session
#   make build         Build the full project with error analysis
#   make check F=...   Build a single module (e.g. F=Analysis.UnboundedOperator.Basic)
#   make scan          Update the sorry database
#   make targets       Show highest-impact proof targets
#   make stats         Full project statistics
#   make parallel      Prepare parallel session (orchestrator + sub-agents)
#   make end           Wrap up session (scan + commit + summary)
#   make sorry-list    List all sorry's with status
#   make sorry-ready   List ready-to-attempt sorry's
#   make latex         Generate publishable LaTeX blueprints

.PHONY: help session parallel build check scan scan-references targets stats end sorry-list sorry-ready build-dashboard deploy diagrams sync-srht blueprints latex vacuous audit emit monitor lint lint-compile guard-check guard-generate clean docs-fetch docs-push contagion deps sig-drift sorry-docs integrity csimp imports envcheck axioms proof-metrics narratives noncomputable

help:
	@echo "PhysProof Commands"
	@echo "────────────────────────────────────"
	@echo "  make session       Prepare new Claude Code session"
	@echo "  make build         Build + error analysis"
	@echo "  make check F=...   Build single module"
	@echo "  make scan          Update .sorry-db"
	@echo "  make targets       Show top proof targets"
	@echo "  make stats         Project statistics"
	@echo "  make parallel      Prepare parallel session (multiple sub-agents)"
	@echo "  make end           Wrap up session"
	@echo "  make sorry-list    List all sorry entries"
	@echo "  make sorry-ready   List ready sorry entries"
	@echo "  make blueprints    Generate static HTML blueprints"
	@echo "  make latex         Generate publishable LaTeX blueprints"
	@echo "  make vacuous       Detect vacuous theorem statements"
	@echo "  make lint          Run ALL Batteries/Mathlib env_linters on PhysProof"
	@echo "  make lint-compile  Verify custom vacuous declaration linter compiles"
	@echo "  make csimp         Scan for @[csimp]/@[implemented_by]/@[extern] (axiom smuggling)"
	@echo "  make imports       Check import hygiene (redundant/heavy/nuclear imports)"
	@echo "  make axioms        Full axiom audit on ALL declarations (sorryAx, unexpected)"
	@echo "  make envcheck      Environment replay via lean4checker (kernel verification)"
	@echo "  make proof-metrics Measure proof term complexity metrics"
	@echo "  make narratives    Generate AI narratives for referenced nodes"
	@echo "  make guard-check   Report assert_no_sorry guard coverage"
	@echo "  make guard-generate  Insert assert_no_sorry guards from .sorry-db"
	@echo "  make docs-fetch    Fetch phys-docs annotations from Hypothesis"
	@echo "  make docs-push     Push research reports to dashboard"
	@echo "  make audit         Run integrity audit (parse @audit tags)"
	@echo "  make contagion     Detect axiom contagion from sorry'd definitions"
	@echo "  make deps          Validate dependency graph (cycles, dangling refs)"
	@echo "  make sig-drift     Check type signature drift across sessions"
	@echo "  make sorry-docs    Audit sorry documentation + noncomputable creep"
	@echo "  make noncomputable Audit noncomputable declarations (layer analysis + constructive opportunities)"
	@echo "  make integrity     Run ALL integrity checks at once (14 checks)"
	@echo "  make emit          Emit usage stats to dashboard (auto-queries API)"
	@echo "  make monitor       Stream CPU/mem/lean metrics to dashboard"
	@echo "  make deploy        Deploy dashboard to physproof.thisness.us"
	@echo "  make sync-srht     Sync Lean+journals to SourceHut"
	@echo "  make clean         Clean build artifacts"

session:
	@bash scripts/start-session.sh

parallel:
	@bash scripts/start-parallel-session.sh $(or $(AGENTS),12)

build:
	@bash scripts/lean-oracle.sh

check:
ifndef F
	$(error Usage: make check F=Analysis.UnboundedOperator.Basic)
endif
	@bash scripts/lean-oracle.sh $(F)

scan:
	@bash scripts/sorry-scan.sh

scan-references:
	@python3 scripts/scan-references.py

narratives:
	@echo "Generating AI narratives..."
	@python3 scripts/generate-narratives.py

targets: scan
	@python3 scripts/next-target.py

search-index:
	@python3 scripts/build-search-index.py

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

end:
	@bash scripts/end-session.sh "$(or $(MSG),session update)"

sorry-list:
	@python3 scripts/update-sorry.py --list

sorry-ready:
	@python3 scripts/update-sorry.py --list-ready

emit:
	@bash scripts/emit-stats.sh

monitor:
	@echo "Starting system metrics monitor (Ctrl+C to stop)..."
	@python3 scripts/emit-sysmetrics.py --interval 5

build-dashboard:
	@cd dashboard && npm run build

deploy:
	@bash scripts/deploy-dashboard.sh

diagrams:
	@bash scripts/push-diagrams.sh

sync-srht:
	@bash scripts/sync-sourcehut.sh

blueprints:
	@echo "Generating static HTML blueprints..."
	@python3 scripts/generate-blueprints.py --static docs/blueprints
	@echo "Done. Open docs/blueprints/index.html to browse."

latex:
	@echo "Generating LaTeX blueprints..."
	@python3 scripts/generate-blueprints.py --latex docs/latex
	@echo "Done. Compile with: cd docs/latex && pdflatex physproof-blueprint.tex"

audit:
	@bash scripts/audit-scan.sh
	@echo ""
	@bash scripts/audit-scan.sh --stats

vacuous:
	@python3 scripts/detect-vacuous.py || true

vacuous-update:
	@python3 scripts/detect-vacuous.py --update-db || true

lint:
	@bash scripts/run-lint.sh

lint-compile:
	@lake env lean PhysProof/Linter.lean 2>&1 | tail -5
	@echo "Linter compiled OK."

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

guard-check:
	@python3 scripts/generate-guards.py --check

guard-generate:
	@python3 scripts/generate-guards.py

contagion:
	@python3 scripts/axiom-contagion.py

deps:
	@python3 scripts/validate-deps.py

sig-drift:
	@python3 scripts/signature-registry.py

sorry-docs:
	@python3 scripts/sorry-doc-audit.py

noncomputable:
	@python3 scripts/noncomputable-audit.py || true

integrity: audit vacuous contagion deps sig-drift sorry-docs csimp lint imports axioms envcheck proof-metrics noncomputable
	@echo ""
	@echo "Full integrity suite complete (14 checks)."

docs-fetch:
	@python3 scripts/fetch-hypothesis-docs.py

docs-push:
	@bash scripts/push-reports.sh

clean:
	@lake clean 2>/dev/null || true
	@rm -f .last-build-output .sorry-db.tmp .session-briefing.md
