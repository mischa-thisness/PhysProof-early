# PhysProof Makefile — Continuous Learning Tooling
#
# Usage: make help

# Recipes run under bash with pipefail (audit 2026-06): many recipe lines
# have the shape `cmd 2>&1 | tail -N | sed ...`; under the default /bin/sh
# the line's exit status was the last pipe stage's (always 0), so a crashed
# generator or a Linter.lean compile error scrolled past without failing
# the target. With pipefail the first failing stage's exit code propagates.
# Deliberately advisory lines keep their explicit `|| true`.
SHELL := /bin/bash
.SHELLFLAGS := -o pipefail -c

.PHONY: help session supersession parallel build check scan targets stats end superend sorry deploy sync-srht integrity guards calibrate regenerate docs emit monitor lint vacuous clean status quick backfill struct-fields tautologies instance-sorrys vacuous-axioms citation-lint dashboard-yaml-lint proof-chain-lint glossary-semantic glossary-coverage doc-freshness knowledge query-history reclassify strategies metrics loop loop-start loop-start-bg loop-end envcheck-force compliance freshness analytics analytics-audit journal-quality journal-lint retro knowledge-query auto-calibrate axiom-matrix conditional-form atlas atlas-force atlas-check atlas-render
# Aliases (backward compat)
.PHONY: sorry-list sorry-ready scan-references narratives papers diagrams vacuous-update audit contagion deps sig-drift sorry-docs csimp imports axioms envcheck proof-metrics noncomputable monitor validate-statements mathlib-gaps nolint-audit triage sketches priority obligations axiom-debt prove watch benchmark module-graph module-graph-md orphan-check build-queue papers-coverage papers-render-check papers-audit mobile-audit mobile-audit-prod
# Session 247 honest-count tooling
.PHONY: honesty honest proof-kind unused-hyp axiom-discharge exfalso lei lei-run lei-selftest module-header module-header-selftest insider-density insider-density-selftest module-header-lift-plan module-header-lift-selftest
# Session 248 effort protocol
.PHONY: effort effort-report effort-briefing effort-audit
# Session 308 structural-audit tooling
.PHONY: audit-scripts audit-state-paths
# Session 310+ autonomous governance layer
.PHONY: governance governance-full proposals directive-audit meta-review heartbeat-signals
# Validation bound-widening guard (validation-as-proof methodology)
.PHONY: check-bounds
# Audit 2026-06-10 wiring: test umbrella + gate self-tests + hooks installer
.PHONY: test test-dashboard test-bound-widening honesty-self-test install-hooks test-proof-evidence proof-evidence-prepare
.PHONY: audit-session test-session
# Audit 2026-06: recipe-only targets that were missing from .PHONY. A root
# `research/` directory (hyperresearch tooling) made `make research` a silent
# "up to date" no-op; the rest are latent versions of the same bug. Every new
# recipe-only target must join a .PHONY line.
.PHONY: research research-stats archive briefing-doctor crash-log-rotate daemons-list daemons-restart daemons-status daemons-stop doc-stale doc-state heartbeat orphans push register-axiom-discharge stratification sync-nature trust-weighted witness-depth degenerate-witness degenerate-witness-gate name-claim-lint trust-factor
# Wired 2026-07-29 resolving prop-2026-07-24-001 / prop-2026-07-29-003.
.PHONY: phantom-params phantom-params-full phantom-params-gate phantom-params-self-test allsets-lint allsets-lint-full witness-census witness-census-full axiom-carriers axiom-carriers-force axiom-census-selftest genuine-closure-check genuine-closure-summary
# Gate joined the suite 2026-07-29 after the 22-high disclosure queue cleared.
.PHONY: construction-tautology-gate
# conditional-form-gate (s849, Grok-review Phase 1.3): fires only on done-counted
# conditional-form/tautological theorems that are NEITHER self-annotated in
# source ('conditional form' / 'CONDITIONAL' — the _unconditional-companion
# convention) NOR in .conditional-form-allowlist.json (reason-required). Green
# at wiring: 21 done-counted = 20 self-annotated + 1 allowlisted + 0 undisclosed.
.PHONY: conditional-form-gate
.PHONY: lean-linter-test lint-self-test

help:
	@echo "  test-proof-evidence  Offline evidence controls (no Lean builds)"
	@echo "  proof-evidence-prepare PROOF_EVIDENCE_OUTPUT=/absolute/new/path"
	@echo "PhysProof Commands"
	@echo "════════════════════════════════════════════════════════════════"
	@echo ""
	@echo "  Session lifecycle"
	@echo "  ─────────────────────────────────────────────────────────────"
	@echo "  make session           Prepare new Claude Code session"
	@echo "  make audit-session     Read-only syntax/inventory audit of all scripts"
	@echo "  make test-session      Isolated lifecycle, briefing and governance regressions"
	@echo "  make supersession      EVERYTHING: session + calibrate + guards + regenerate"
	@echo "  make end               Wrap up session (scan + commit + push)"
	@echo "  make superend          EVERYTHING: end + full integrity + calibrate + regen + deploy"
	@echo "  make parallel          Prepare parallel session (N sub-agents)"
	@echo "  make quick             Quick session: build + prove + commit (no full scan)"
	@echo "  make loop-start        Start autonomous proof loop (cold start)"
	@echo "  make loop-start-bg     Same, detached + logged (use from an agent)"
	@echo "  make loop-end          End proof loop (final teardown)"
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
	@echo "  make integrity         Run ALL $(words $(INTEGRITY_CHECKS)) standalone checks"
	@echo "  make test              Fail-fast umbrella: gate self-tests plus lifecycle,"
	@echo "                         coordination and dashboard regressions; builds the"
	@echo "                         dashboard, needs Chromium + dashboard/node_modules"
	@echo "  make test-dashboard    Fast offline dashboard tests, also run by make test"
	@echo "                         (no build, browser or network)"
	@echo "  make install-hooks     git config core.hooksPath .githooks (once per clone)"
	@echo "  make check-bounds      Fail if a validation bound widened across a commit"
	@echo "  make vacuous           Detect vacuous declarations (UPDATE=1 to tag DB)"
	@echo "  make lint              Run env_linters + compile custom linter"
	@echo "    Individual: audit contagion deps sig-drift sorry-docs csimp"
	@echo "                imports axioms envcheck proof-metrics noncomputable"
	@echo "                struct-fields tautologies instance-sorrys vacuous-axioms"
	@echo "                citation-lint dashboard-yaml-lint proof-chain-lint"
	@echo "                glossary-semantic glossary-coverage doc-freshness"
	@echo "  make validate-statements  Validate theorem statements for plausibility"
	@echo "  make mathlib-gaps         Track Mathlib features blocking PhysProof"
	@echo ""
	@echo "  Continuous learning"
	@echo "  ─────────────────────────────────────────────────────────────"
	@echo "  make calibrate         Deadends + difficulty calibration from journals"
	@echo "  make auto-calibrate    Auto-calibrate difficulty from attempt signals"
	@echo "  make guards            Generate assert_no_sorry guards (CHECK=1 for report)"
	@echo "  make knowledge         Per-target knowledge bundles from prior sessions"
	@echo "  make knowledge-query   Unified query: ARGS='--target X'"
	@echo "  make query-history     Query activity log (ARGS='--target X' or --stats)"
	@echo "  make reclassify        Auto-unblock sorrys whose blockers are done"
	@echo "  make strategies        Show strategy index summary"
	@echo ""
	@echo "  Intelligence"
	@echo "  ─────────────────────────────────────────────────────────────"
	@echo "  make compliance        Emission compliance report (live feed quality)"
	@echo "  make freshness         Freshness watchdog (REPAIR=1 to auto-fix)"
	@echo "  make analytics         Emission analytics (trends, anomalies)"
	@echo "  make journal-quality   Score journal quality (ALL=1 for all)"
	@echo "  make journal-lint      Actionable per-dimension gap report (FILE=...)"
	@echo "  make retro             Retrospective learning loop"
	@echo ""
	@echo "  Autonomous governance (session 310+)"
	@echo "  ─────────────────────────────────────────────────────────────"
	@echo "  make governance        Temporal + state (fast)"
	@echo "  make governance-full   All 6 layer checks in parallel (session open/close)"
	@echo "  make proposals         List proposal queue"
	@echo "  make directive-audit   Did the session honour DIRECTIVES.md?"
	@echo "  make meta-review       Drift detection (self-gates on cadence)"
	@echo "  make heartbeat-signals Carry heartbeat directives forward"
	@echo ""
	@echo "  Dashboard & publishing"
	@echo "  ─────────────────────────────────────────────────────────────"
	@echo "  make regenerate        Refresh all: references + narratives + metrics + sync"
	@echo "  make deploy            Deploy dashboard to physproof.thisness.us"
	@echo "  make docs              Fetch Hypothesis annotations + push reports"
	@echo "  make emit              Emit stats (STREAM=1 for continuous monitoring)"
	@echo "  make metrics           Start metric daemons (sysmetrics + inverter)"
	@echo "  make sync-srht         Sync to SourceHut"
	@echo ""
	@echo "  Innovation tooling"
	@echo "  ─────────────────────────────────────────────────────────────"
	@echo "  make triage            Automated statement triage (vacuity, contagion, fatigue)"
	@echo "  make sketches          Proof sketch progress report (partial proofs)"
	@echo "  make priority          Contagion-aware priority ranking"
	@echo "  make obligations       Proof obligations (TARGET=name for single)"
	@echo "  make axiom-debt        Track Mathlib axiom debt"
	@echo "  make build-queue       Show Yang-Mills construction charter (in-house build queue)"
	@echo "                            ARGS=--priority --layer N --axioms --json"
	@echo "  make prove             Parallel prove (TARGET=name or auto)"
	@echo "  make watch F=...       File watcher + incremental build"
	@echo ""
	@echo "  AXLE (advisory 2nd oracle; local build is THE gate; fail-soft no key)"
	@echo "  ─────────────────────────────────────────────────────────────"
	@echo "  make axle              Selftest: live env probe + key status"
	@echo "  make axle-env          List AXLE stock environments"
	@echo "  make axle-smoke        Phase-0 smoke test (TARGET=file optional)"
	@echo "  make axle-audit TARGET=f.lean [APPLY=1]  extract_decls audit → sidecars"
	@echo "  make axle-disprove FILE=f.lean [NAMES=a,b]  statement pre-flight → live feed"
	@echo ""
	@echo "  Effort Protocol (session 248)"
	@echo "  ─────────────────────────────────────────────────────────────"
	@echo "  make effort            One-line effort summary (or per-target with TARGET=)"
	@echo "  make effort TARGET=X   Per-target verdict (GREEN/YELLOW/RED) + next actions"
	@echo "  make effort-report     All open sorrys ranked by investment"
	@echo "  make effort-briefing   Markdown block for session briefing"
	@echo "  make effort-audit      Under-invested targets only (RED/YELLOW)"
	@echo "                         Protocol: docs/EFFORT-PROTOCOL.md"
	@echo ""
	@echo "  Honest-count tooling (session 247)"
	@echo "  ─────────────────────────────────────────────────────────────"
	@echo "  make honest            Print honest proof-kind breakdown (markdown table)"
	@echo "  make honesty           Run all honesty detectors + classifier"
	@echo "  make proof-kind        Classify every done entry as genuine/specified/"
	@echo "                         axiom_discharged/vacuous. Writes .proof-kind-summary.json"
	@echo "  make unused-hyp        Detect theorems with cosmetic hypothesis binders"
	@echo "  make axiom-discharge   Detect theorems whose body is one axiom invocation"
	@echo "  make exfalso           Detect exfalso-on-false-hypothesis proofs"
	@echo "  make conditional-form  Detect conditional-form tautology capstones"
	@echo "  make conditional-form-gate  Gate: fail on UNDISCLOSED done-counted conditional-form (s849)"
	@echo "  make axiom-carriers    axiom → carrier census (collectAxioms sweep, .axiom-closure-census.json)"
	@echo "  make genuine-closure-check  genuine-classified decls whose kernel closure has a non-kernel axiom (report)"
	@echo ""
	@echo "  Housekeeping"
	@echo "  ─────────────────────────────────────────────────────────────"
	@echo "  make clean             Clean build artifacts"

# ── Session lifecycle ────────────────────────────────────────

# These recipes span separate shells. The shared script guard sanitizes its own
# shell only, so refuse inherited Git overrides before a later recipe can use
# them to stage/commit in a different repository or index.
LIFECYCLE_MAKE_GUARD = if env | grep -E '^GIT_(DIR|WORK_TREE|COMMON_DIR|INDEX_FILE|OBJECT_DIRECTORY|ALTERNATE_OBJECT_DIRECTORIES|NAMESPACE|CONFIG(_.*)?|REPLACE_REF_BASE)=' >/dev/null; then echo "ERROR: unset inherited GIT_* repository overrides before running lifecycle Make targets" >&2; exit 1; fi; . scripts/_session-lib.sh; require_canonical_lifecycle

session:
	@bash scripts/start-session.sh
	@echo "-> Starting metric daemons..."
	@bash scripts/start-daemons.sh

metrics:
	@bash scripts/start-daemons.sh

# Unified daemon supervisor (QW-1, s469). Single PID registry, single status
# surface across the metric daemons (sysmetrics / inverter).
daemons-status:
	@python3 scripts/daemon-supervisor.py status

daemons-stop:
	@python3 scripts/daemon-supervisor.py stop $(NAME)

daemons-restart:
	@python3 scripts/daemon-supervisor.py restart $(NAME)

daemons-list:
	@python3 scripts/daemon-supervisor.py list

# Briefing crash diagnostic (QW-6, s469). Inspect .composer-crash.log,
# classify the failure mode, suggest a fix.
briefing-doctor:
	@python3 scripts/compose-briefing-doctor.py $(ARGS)

# Crash log rotation (QW-7, s469). Extract tracebacks from
# .composer-crash.log to JSONL records, dedup, retain last N. Run
# periodically (or wire into make end Phase E) to keep the raw log
# bounded.
crash-log-rotate:
	@python3 scripts/rotate-crash-log.py $(ARGS)

loop:
	@bash scripts/session-loop.sh $(ACTION) "$(MSG)"

# Launch loop-start detached, with a log to follow.
#
# s803: `make loop-start 2>&1 | tail -200` under a Bash tool call is a trap in
# two ways — `tail` buffers all eight `-> [n/10]` step markers until exit, so
# the caller sees nothing for the whole run, and the harness's 600 s ceiling
# cannot cover it (s803 finished in 548 s, s798 took 1,168 s). Same rule the
# project already follows for `session-loop.sh resume` and for long builds:
# detach, then follow the log in a SEPARATE call.
loop-start-bg:
	@$(LIFECYCLE_MAKE_GUARD) "make loop-start-bg" || exit 1
	@rm -f .loop-start-ok .loop-start.log
	@MAKEFLAGS= nohup setsid $(MAKE) loop-start > .loop-start.log 2>&1 < /dev/null &
	@echo "loop-start launched detached."
	@echo "  follow:   tail -f .loop-start.log"
	@echo "  done when: test -f .loop-start-ok  (absent + process gone = it failed)"

loop-start:
	@$(LIFECYCLE_MAKE_GUARD) "make loop-start" || exit 1
	@rm -f .loop-start-ok
	@bash scripts/session-loop.sh start
	@if [ ! -f .loop-start-ok ]; then \
		echo ""; \
		echo "════════════════════════════════════════════════════════════════"; \
		echo "LOOP NOT STARTED — session-loop.sh did not complete a cold start"; \
		echo "════════════════════════════════════════════════════════════════"; \
		echo ""; \
		echo "The most likely cause is a contended .session-loop.lock: the lock is"; \
		echo "non-blocking, so a second iteration exits 0 after one line. Check:"; \
		echo "  fuser -v .session-loop.lock"; \
		echo "  ps -eo args | grep '[s]ession-loop.sh'"; \
		echo "If nothing holds it, an outlived child leaked fd 8 (the s786 wedge)."; \
		echo ""; \
		exit 1; \
	fi
	@echo ""
	@echo "════════════════════════════════════════════════════════════════"
	@echo "AUTONOMOUS PROOF LOOP — ACTIVE"
	@echo "════════════════════════════════════════════════════════════════"
	@echo ""
	@echo "You are now in an autonomous proof loop. No human is available."
	@echo "Your full operating protocol is in .session-loop-protocol.md"
	@echo "Your session context and ranked targets are in .session-briefing.md"
	@echo ""
	@echo "BEGIN NOW: Read .session-loop-protocol.md, then .session-briefing.md,"
	@echo "then execute the protocol. Pick the top-ranked target, prove it,"
	@echo "emit events throughout (15-25 per iteration), and when done or stuck"
	@echo "cycle with 'bash scripts/session-loop.sh resume \"summary of work\"'."
	@echo "'bash scripts/session-loop.sh budget' is TELEMETRY ONLY — it never"
	@echo "stops the loop. The only stops are: the regime gate (regime_error,"
	@echo "fail-closed), the SVG smoke gate, a failed lifecycle step, a genuine"
	@echo "rate-limit, or the user running 'make loop-end'. Keep working until"
	@echo "one of those fires (s397 charter: never stop early on budget %)."
	@echo ""
	@echo "Key rules: NEVER fake a proof. Emit often. Trust the target ranking."
	@echo "When stuck, classify why and move to the next target."
	@echo "════════════════════════════════════════════════════════════════"

loop-end:
	@bash scripts/session-loop.sh end "$(MSG)"

supersession:
	@$(LIFECYCLE_MAKE_GUARD) "make supersession" || exit 1
	@echo "╔══════════════════════════════════════════════════════════════╗"
	@echo "║  SUPER SESSION START — comprehensive audit + refresh       ║"
	@echo "╚══════════════════════════════════════════════════════════════╝"
	@echo ""
	@echo "Phase 1/5: Difficulty calibration from journals..."
	@python3 scripts/calibrate-difficulty.py --apply 2>&1 | sed 's/^/  /'
	@echo ""
	@echo "Phase 2/5: Core session (build + scan + integrity waves + briefing)..."
	@bash scripts/start-session.sh
	@echo ""
	@echo "Phase 3/5: Guards + deadend analysis..."
	@python3 scripts/generate-guards.py 2>&1 | tail -3 | sed 's/^/  /'
	@python3 scripts/attempt-log.py --deadends 2>&1 | sed 's/^/  /'
	@echo ""
	@echo "Phase 4/5: Dashboard regeneration (references + narratives + metrics)..."
	@python3 scripts/scan-references.py 2>&1 | tail -1 | sed 's/^/  /'
	@echo "  Regenerating experiment benchmark + heartbeats..."
	@python3 scripts/extract-experiment-benchmark.py 2>&1 | tail -1 | sed 's/^/  /' || true
	@python3 scripts/extract-heartbeats.py 2>&1 | tail -1 | sed 's/^/  /' || true
	@echo "  Generating AI narratives (this takes a few minutes)..."
	@python3 scripts/generate-narratives.py 2>&1 | tail -3 | sed 's/^/  /'
	@echo "  Generating mathematical papers (this takes a while)..."
	@python3 scripts/generate-papers.py 2>&1 | tail -3 | sed 's/^/  /'
	@echo "  Exporting papers to Papers/..."
	@python3 scripts/export-papers-html.py --clean 2>&1 | sed 's/^/  /'
	@echo "  Universe metrics ship with the push below (s920 L1: no standalone POST)."
	@bash scripts/push-diagrams.sh 2>/dev/null | sed 's/^/  /' || true
	@bash scripts/push-dashboard.sh 2>&1 | sed 's/^/  /'
	@echo ""
	@echo "╔══════════════════════════════════════════════════════════════╗"
	@echo "║  SUPER SESSION READY                                       ║"
	@echo "║  Ran: build, scan, integrity waves, calibration,           ║"
	@echo "║       guards, references, narratives, papers,              ║"
	@echo "║       universe metrics, diagrams, dashboard sync           ║"
	@echo "╚══════════════════════════════════════════════════════════════╝"

end:
	@bash scripts/end-session.sh "$(or $(MSG),session update)"

superend:
	@bash scripts/superend-session.sh "$(or $(MSG),session update)"

parallel:
	@bash scripts/start-parallel-session.sh $(or $(AGENTS),6)

# Stages ONLY the named paths and prints the staged stat before committing.
# (Audit 2026-06: the previous `git diff --name-only | xargs git add` sweep
# staged every modified file repo-wide — the exact concurrent-committer
# hazard of s575, where a shared index swept a 17-file deletion into an
# unrelated commit. See memory: project_concurrent_committer_main.)
quick:
	@$(LIFECYCLE_MAKE_GUARD) "make quick" || exit 1
	@echo "Quick session: build → scan → commit"
	@bash scripts/lake-build.sh
	@bash scripts/sorry-scan.sh 2>/dev/null
	@python3 -c "import json; s=json.load(open('.sorry-db')).get('stats',{}); print(f\"  Sorrys: {s.get('total',0)} open, {s.get('done',0)} done\")"
	@git add PhysProof/ .sorry-db JOURNAL/
	@git diff --cached --stat | sed 's/^/  /'
	@git diff --cached --quiet; rc=$$?; \
	case $$rc in \
	  0) echo "  (nothing to commit)" ;; \
	  1) git commit -m "$(or $(MSG),quick session update)" || exit $$? ;; \
	  *) echo "ERROR: staged changes could not be inspected; refusing commit/push" >&2; exit $$rc ;; \
	esac
	@if [ "$${PHYSPROOF_COORDINATION_ROLE:-}" = "integrator" ]; then \
	  git push origin main || exit $$?; \
	  git push sourcehut main 2>/dev/null && echo "  Pushed (sourcehut)" || echo "  (sourcehut push failed)"; \
	else \
	  echo "  Not pushed: pushing main needs PHYSPROOF_COORDINATION_ROLE=integrator (SEC-7)."; \
	  echo "  Push a branch and open a pull request instead (docs/COORDINATION.md)."; \
	fi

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

# ── Integrity ────────────────────────────────────────────────

INTEGRITY_CHECKS := omnibus-check audit vacuous-update contagion contagion-gate deps csimp-gate sig-drift sorry-docs csimp lint imports architecture-layers axioms envcheck proof-metrics noncomputable struct-fields tautologies instance-sorrys vacuous-axioms citation-lint dashboard-yaml-lint proof-chain-lint glossary-semantic glossary-coverage doc-freshness doc-stale pillar-links nolint-audit check-bounds honesty-self-test test-bound-widening plg-coverage admission-tags axiom-gate degenerate-witness name-claim-lint trust-factor name-exists-lint allsets-lint construction-tautology-gate phantom-params-gate kernel-trust-gate rigor-gate-advisory conclusion-defeq-gate conditional-form-gate orphan-check docstring-kind-lint

integrity:
	@$(MAKE) -j8 $(INTEGRITY_CHECKS) --no-print-directory 2>&1
	@echo ""
	@echo "Full integrity suite complete ($(words $(INTEGRITY_CHECKS)) standalone checks + axiom trace in session)."

nolint-audit:
	@bash scripts/nolint-audit.sh --check

# Plain-Language Gloss coverage (docs/PLAIN-LANGUAGE-PROTOCOL.md). ADVISORY
# RAMP: reports analogy coverage across node narratives / heartbeats / emissions
# / the latest journal without blocking, so `make integrity` surfaces backfill
# progress. The HARD gates fire at their natural points — heartbeat-lint
# --strict (#400+), narrative-audit/journal-quality/emission-compliance
# --plg-gate. Run `make plg-gate` (post-backfill) to enforce them all at once.
# s890 (LEI-B A16): this ran `--summary`, which computes and prints but does
# NOT write. `.plg-confidence.json` was therefore last written 2026-06-23 —
# the day it was created — and rides the dashboard sync, so the public PLG
# stat showed mean 45.2 with 619 of 623 analogies "lossy" while the live
# computation said 78.9 with 21. The package diagnosed a parse default; there
# is no parse bug. The script was right from the start and its only caller
# used the read-only flag, so the number was never written down. The bare
# form writes and prints, so one word fixes it.
plg-coverage:
	@python3 scripts/plg-confidence-metric.py 2>/dev/null || true
	@python3 scripts/narrative-audit.py --plg-summary 2>/dev/null || true
	@python3 scripts/heartbeat-lint.py --check 2>/dev/null | grep -oE '[0-9]+ PLG-missing|clean' | head -1 | sed 's/^/  heartbeats: PLG /' || true
	@python3 scripts/emission-compliance.py --summary 2>/dev/null | grep -oE 'cognitive events missing[^|]*' | sed 's/^/  emissions: /' || true
	@LATEST=$$(ls -t JOURNAL/session-*.md 2>/dev/null | head -1); \
	  if python3 scripts/journal-quality.py --plg-gate "$$LATEST" >/dev/null 2>&1; then \
	    echo "  journal: $$(basename $$LATEST) — In-plain-language gloss ✓"; \
	  else \
	    echo "  journal: $$(basename $$LATEST) — In-plain-language gloss missing (backfill pending)"; \
	  fi

# HARD Plain-Language Gloss gate — all surfaces, exit non-zero on any gap.
# For CI / post-backfill enforcement (the per-node metaphor SVG stays advisory
# until SVG backfill reaches 100%, per docs/PLAIN-LANGUAGE-PROTOCOL.md).
plg-gate:
	@python3 scripts/narrative-audit.py --plg-gate
	@python3 scripts/heartbeat-lint.py --strict >/dev/null && echo "  heartbeats: PLG gate ✓"
	@python3 scripts/emission-compliance.py --plg-gate
	@LATEST=$$(ls -t JOURNAL/session-*.md 2>/dev/null | head -1); python3 scripts/journal-quality.py --plg-gate "$$LATEST"

# LEI audit — legibility · educational value · interestingness (session 889).
# REPORT-FORM ONLY: standalone, NOT in INTEGRITY_CHECKS. A new detector's first
# run measures the detector (memory `new_detector_first_run`); promotion into the
# suite is a separate decision after three clean runs (docs/ARC-289-299-RETROSPECTIVE.md
# § three-clean-run graduation). `make lei` prints the per-surface summary from
# .lei-audit.json; `make lei-run` recomputes the mechanical layer; `make lei-selftest`
# runs the two-sided fixtures + negative controls + the mutation table.
lei:
	@python3 scripts/lei-audit.py --summary 2>/dev/null || true

lei-run:
	@python3 scripts/lei-audit.py

lei-selftest:
	@python3 scripts/lei-audit.py --self-test

# LEI-B linter half (s891, prop-2026-08-30-002 items A5/A6). All REPORT-ONLY and
# deliberately NOT in INTEGRITY_CHECKS: each ships with a `--gate` that is not
# wired, and promotion is a separate decision after three clean runs (the s290
# three-clean-run rule). Each was mutation-proved before its first number was
# recorded, and each carries a `not_measured` section in its JSON naming what it
# is blind to.
#
#   module-header    — does a file open with a Lean-native `/-!`, where, and
#                      which of the A5 template's sections does it carry?
#   insider-density  — session/proposal/road ids in reader-facing prose, with
#                      NARRATIVE / REFERENCES / -- NOTE: / journals exempt.
#   module-header-lift — the A5 transformer. DRY-RUN BY DEFAULT and deliberately
#                      unapplied: its own dry run found that a `move` empties
#                      `.sorry-db` node.body, which the dashboard node-inspect
#                      panel renders, and that A5's template ordering is
#                      ungrammatical (a `/-!` cannot precede an `import`).
#                      Do not pass --apply until prop-2026-08-30-001 A5 is amended.
module-header:             ; @python3 scripts/check-module-header.py
module-header-selftest:    ; @python3 scripts/check-module-header.py --self-test
insider-density:           ; @python3 scripts/check-insider-density.py
insider-density-selftest:  ; @python3 scripts/check-insider-density.py --self-test
module-header-lift-plan:   ; @python3 scripts/lift-module-header.py
module-header-lift-selftest: ; @python3 scripts/lift-module-header.py --self-test

# Bound-widening guard: fails when a Validation TestablePrediction interval
# bound is relaxed across a commit (validation-as-proof methodology, §2.B).
# Compares HEAD against the staged index; also wired into .git/hooks/pre-commit.
check-bounds:
	@python3 scripts/check-bound-widening.py

# Admission-tag binding (prop-2026-07-05-003, executed s711 under Mischa's
# in-session honesty-detectors directive): in-file HONEST_OPEN_GAP /
# permanent-by-design markers and .sorry-db permanent tags must stay bound in
# BOTH directions (hb 423: paired in-file/out-of-file conventions drift unless
# linted; the s707 misroute is the incident this prevents). Gate: exit 1 on
# any unbound marker/tag.
admission-tags:
	@python3 scripts/check-admission-tags.py

# Pre-attempt axiom gate (prop-2026-06-15-001, executed s711): fails the suite
# when a SUSPECT totalised-operator-identity axiom exists (the s650/s651
# creation_adjoint_axiom / ccr_axiom false-axiom class — universal identities
# over dite/Memlp extended-by-zero operators). SUSPECT-only gating per the
# proposal; REVIEW findings warn without failing. Fail-closed exit 2 when
# nothing was scanned.
axiom-gate:
	@python3 scripts/detect-totalised-operator-axiom.py --gate

# Regression tests for the gates themselves (wired audit 2026-06-10).
# Both are fast and isolated (bound-widening builds its fixture repo under
# mktemp; the honesty self-test runs against tests/honesty-fraud-corpus/),
# so they sit inside INTEGRITY_CHECKS. No `|| true` — these are gates:
# a red self-test must fail the suite, not scroll past in -j8 output.

# Standalone package; does not contribute to the PhysProof census.
.PHONY: test-coordination-proofs
test-coordination-proofs:
	@python3 tests/run-coordination-proofs.py

test-bound-widening:
	@bash scripts/test-bound-widening.sh

# Fail-fast umbrella: the single fail-able entry point for the wired test
# corpus (audit 2026-06-10 found 12/15 tests/ files orphaned). Stops at
# the first red test; honesty-self-test is defined under Honest-count.
# test-dashboard runs after the gate self-tests and before the end-session,
# emission, build and browser steps; it needs no build or network (its
# validator also scans dashboard/dist when one exists).
test: test-bound-widening honesty-self-test test-proof-evidence
	@python3 tests/test-session-daemons.py
	@python3 tests/test-session-make-boundaries.py
	@python3 tests/test-session-process-audit.py
	@python3 tests/test-doc-freshness-selftest.py
	@python3 tests/test-governance-make-ordering.py
	@python3 tests/test-briefing-composition.py
	@python3 tests/test-briefing-pipeline.py
	@python3 tests/test-briefing-dispatch.py
	@python3 scripts/tests/test-session-governance.py
	@python3 scripts/tests/test-session-lifecycle.py
	@python3 scripts/check-glossary-coverage.py --self-test
	@python3 scripts/check-glossary-semantic.py --self-test
	@python3 scripts/check-doc-freshness.py --self-test
	@python3 scripts/detect-phantom-params.py --self-test
	@python3 scripts/verify-docs-read.py --self-test
	@python3 scripts/brute-prove.py --self-test
	@python3 scripts/detect-refuted-called-debt.py --self-test > /dev/null && echo "refuted-debt-prose self-test: all fixtures pass" || { python3 scripts/detect-refuted-called-debt.py --self-test | grep FAIL; exit 1; }
	@python3 scripts/signature-registry.py --self-test
	@python3 scripts/_ledger_lists.py --self-test
	@bash .claude/hooks/plg-emit-guard.sh --self-test
	@$(MAKE) docs-gate-selftest --no-print-directory
	@$(MAKE) test-dashboard --no-print-directory
	@bash tests/end-session-proof-delta.sh
	@bash tests/end-session-deploy-notice.sh
	@bash tests/emission-compliance-record-guard.sh
	@python3 tests/test-release-audit.py
	@python3 tests/test-atlas-freshness.py
	@python3 tests/test-atlas-bundle-identity.py
	@bash tests/deploy-atlas-freshness.sh
	@python3 tests/deploy-browser-gate.py
	@python3 tests/deploy-smoke-teardown.py
	@node tests/dashboard-browser-selection.js
	@node tests/svg-style-isolation.js
	@node tests/spa-header-browser.mjs
	@node tests/spa-a11y-browser.mjs
	@python3 tests/test-backup-offsite.py
	@python3 tests/header-producers-regression.py
	@python3 tests/session-vitals-regression.py
	@python3 tests/test-budget-capsule.py
	@node tests/session-vitals-ui.mjs
	@bash tests/envcheck-wrapper-regression.sh
	@python3 tests/push-dashboard-prerequisites.py
	@python3 tests/push-dashboard-journals.py
	@python3 tests/dashboard-freshness-check.py
	@python3 tests/test-census-contract-root-module.py
	@python3 tests/test-root-module-lifecycle.py
	@python3 tests/test-unified-build-receipts.py
	@python3 tests/validation-axiom-evidence.py
	@python3 tests/test-deploy-ordering-guard.py
	@python3 tests/test-gitleaks-config.py
	@python3 tests/test-prune-worktrees-safety.py
	@python3 tests/test-seats.py
	@python3 tests/test-end-session-commit-refusal.py
	@python3 tests/test-coordination.py
	@python3 tests/test-agent-mailbox.py
	@python3 tests/test-coordination-dispositions.py
	@python3 tests/test-coordination-cleanup.py
	@python3 tests/test-lake-build-concurrency.py
	@python3 tests/test-proof-claims-concurrency.py
	@python3 tests/test-worker-harness-boundaries.py
	@python3 tests/test-freshness-producer-keys.py
	@node tests/sync-universe-metrics.mjs
	@node tests/progress-api.mjs
	@node tests/progress-rendering.js
	@node tests/roadmap-api.mjs
	@node tests/roadmap-rendering.js
	@python3 tests/test-progress-observatory.py
	@python3 tests/test-session-continuity.py
	@python3 tests/test-emission-identity.py
	@python3 tests/test-emission-header-currency.py
	@python3 tests/test-heartbeat-publication.py
	@python3 tests/test-heartbeat-labels.py
	@python3 tests/test-session-publication.py
	@python3 tests/test-continuity-staging.py
	@python3 tests/test-session-workflow.py
	@python3 tests/test-next-priority.py
	@python3 tests/end-session-assigned-artifacts.py
	@python3 tests/narrative-journal-prose.py
	@node tests/session-continuity-api.mjs
	@node tests/session-continuity-rendering.js
	@node tests/session-continuity-browser.js
	@node tests/dashboard-worker-memos.mjs
	@node tests/search-index-shards.mjs
	@node tests/header-stats-regression.mjs
	@node tests/import-overlay-regression.js
	@python3 tests/test-unified-validation.py
	@python3 scripts/generate-validation-omnibus.py --self-test
	@python3 tests/test-infra-audit-fixes.py
	@python3 scripts/lint-name-existence.py --self-test
	@python3 tests/test-lint-records-namespaces.py
	@$(MAKE) lean-linter-test --no-print-directory
	@echo ""
	@echo "Test umbrella green (gate, lifecycle, release-planning and dashboard checks)"

# Fast offline proof-evidence controls. Compiled Lean mutation controls run
# separately in the explicit disposable-checkout preparation pipeline below.
test-proof-evidence:
	@python3 -B tests/test-honesty-evidence.py
	@python3 -B tests/test-axiom-census-cache.py
	@python3 -B tests/test-census-contract-root-module.py
	@python3 -B tests/test-proof-declaration-audit.py
	@python3 -B tests/test-compiled-honesty.py
	@python3 -B tests/test-validate-proof-release.py
	@python3 -B tests/test-proof-evidence-wiring.py

# Full verification in a clean disposable clone, with external retained outputs.
# Exit 3 means evidence is available but explicit review/admission remains pending.
proof-evidence-prepare:
	@test -n "$(PROOF_EVIDENCE_OUTPUT)" || { echo "Set PROOF_EVIDENCE_OUTPUT to a new directory outside this clone" >&2; exit 2; }
	@python3 -B scripts/verify-checkout.py --output "$(PROOF_EVIDENCE_OUTPUT)" \
	  --kernel-manifest verification/selected-theorems.json --proof-evidence

# Fast offline dashboard regressions: Worker routes, revalidation and write
# guards, the Atlas contract and Argon's reading of it, budget and publication,
# heartbeats, the SPA client, the push and deploy scripts, papers, validation
# and metrics views.
# Nothing here needs network (publication checks use loopback fixtures), a
# browser, a build or dashboard/dist; the validator scans dist only if one
# exists. The round-trip's per-check ok lines are dropped, its FAIL lines and
# verdict are not. Browser, Worker and build tests stay in `test`.
test-dashboard:
	@node scripts/validate-dashboard-js.js
	@node tests/atlas-budget-agreement.mjs
	@node tests/atlas-format-roundtrip.mjs | grep -v '^  ok '
	@node tests/atlas-api-compat.mjs
	@node tests/render-md-escaping.mjs
	@node tests/atlas-camera.mjs
	@node tests/atlas-spatial.mjs
	@node tests/atlas-state.mjs
	@node tests/atlas-gloss-terms.mjs
	@node tests/argon-decode.mjs
	@node tests/atlas-verdict.mjs
	@python3 tests/test-atlas-publication.py
	@python3 scripts/tests/test_atlas_compression.py
	@node tests/dashboard-etag-revalidation.mjs
	@node tests/dashboard-write-guards.mjs
	@node tests/dashboard-api-headers.mjs
	@node tests/heartbeats-post-cap.mjs
	@python3 tests/push-dashboard-doc-cuts.py
	@python3 tests/push-sync-key-stdin.py
	@python3 tests/test-hypothesis-trust.py
	@python3 tests/test-private-path-guard.py
	@python3 tests/test-evidence-dedupe.py
	@python3 tests/test-repo-size-guard.py
	@python3 tests/test-lint-ratchet.py
	@python3 tests/deploy-verdict.py
	@node tests/heartbeats-summary.mjs
	@node tests/heartbeat-loading.mjs
	@node tests/spa-client-regressions.mjs
	@node tests/shiki-self-hosted.mjs
	@node tests/lean-refs-resolution.mjs
	@node tests/dashboard-reader-freshness.mjs
	@node tests/paper-currentness.mjs
	@python3 tests/paper-currentness.py
	@node tests/validation-report-test.mjs
	@node tests/physics-metrics-ui.mjs
	@python3 tests/physics-metrics.py
	@node tests/dashboard-surfaces.mjs
	@node tests/validation-as-proof-test.js
	@python3 tests/search-index-upload.py
	@python3 tests/test-unified-validation.py
	@node tests/glossary-generation.mjs
	@echo "Dashboard tests green"

# Safe audit entrypoints: neither reserves sessions nor runs production lifecycle.
audit-session:
	@python3 scripts/audit-session-process.py

test-session: audit-session
	@python3 tests/test-session-daemons.py
	@python3 tests/test-session-make-boundaries.py
	@python3 tests/test-session-process-audit.py
	@python3 tests/test-doc-freshness-selftest.py
	@python3 tests/test-governance-make-ordering.py
	@python3 tests/test-briefing-composition.py
	@python3 tests/test-briefing-pipeline.py
	@python3 tests/test-briefing-dispatch.py
	@python3 scripts/tests/test-session-governance.py
	@python3 tests/test-effort-audit-closeout.py
	@python3 scripts/tests/test-session-lifecycle.py
	@python3 tests/test-session-workflow.py
	@python3 tests/test-session-continuity.py
	@python3 tests/test-root-module-lifecycle.py
	@python3 tests/test-end-session-commit-refusal.py
	@python3 tests/end-session-assigned-artifacts.py
	@python3 tests/test-worker-harness-boundaries.py
	@python3 tests/test-emission-identity.py
	@python3 tests/test-heartbeat-publication.py
	@python3 tests/test-continuity-staging.py
	@python3 tests/session-vitals-regression.py
	@python3 tests/test-budget-capsule.py
	@node tests/session-vitals-ui.mjs
	@python3 tests/test-next-priority.py
	@bash tests/end-session-proof-delta.sh
	@bash tests/end-session-deploy-notice.sh
	@echo "Session fixture suites passed; production build/publication remain separate checks."

vacuous:
ifdef UPDATE
	@python3 scripts/detect-vacuous.py --update-db || true
else
	@python3 scripts/detect-vacuous.py || true
endif

# Compiles the custom linter. Gate semantics (s648 calibration): a
# Linter.lean compile/elaboration failure must fail the integrity suite,
# but the 19-linter ADVISORY suite's pre-existing findings must not —
# the documented build gate is the 6-linter in-build set (session 146);
# the expanded suite has ~340 historical findings (docBlame etc.) that
# the old `| tail -3` masked. A nonzero lean exit whose output carries
# the `error: -- Found N errors` #lint report is the advisory case;
# any other nonzero exit (genuine compile error, flock 600s timeout)
# fails loud. Serialized against concurrent builds via the same lockfile
# scripts/lake-build.sh uses (sessions 187/251/253 stampede).
lint:
	@flock -w 600 .lake-build.lock lake env lean PhysProof/Linter.lean > .lint-report.txt 2>&1; \
	rc=$$?; tail -3 .lint-report.txt; \
	if [ $$rc -ne 0 ]; then \
	  if grep -q "error: -- Found" .lint-report.txt; then \
	    echo "lint: advisory 19-linter suite has findings (see .lint-report.txt) — not a gate"; \
	  else \
	    echo "lint: Linter.lean failed to compile/run (exit $$rc)"; exit $$rc; \
	  fi; \
	fi
	@bash scripts/run-lint.sh

lean-linter-test:
	@LAKE_NO_EMIT=1 lake env lean tests/test-lean-linter-robustness.lean

lint-self-test: lean-linter-test

# Individual checks (usable standalone, not in help)
# Depends on orphan-check: a module unreachable from PhysProof.lean is never
# built/linted by CI, so the audit must fail loudly if one appears (2026-05-29).
audit: orphan-check
	@bash scripts/audit-scan.sh
	@echo ""
	@bash scripts/audit-scan.sh --stats

# Scripts-directory inventory: classify each script by how it's invoked.
# Writes .state/audits/current/script-inventory.json + markdown report.
audit-scripts:
	@python3 scripts/audit-scripts.py --out .state/audits/current/script-inventory.md
	@echo ""
	@python3 scripts/audit-scripts.py --json-only

# State-paths dry-run: enumerate hardcoded root-dotfile references so a
# future migration into .state/{memory,audits,cache}/ can be planned.
# Regenerates .state/MIGRATION-SURFACE.md with current counts.
audit-state-paths:
	@python3 scripts/audit-state-paths.py --out .state/MIGRATION-SURFACE.md
	@echo ""
	@echo "  See .state/MIGRATION-SURFACE.md for the full rewrite surface."

contagion:
	@python3 scripts/axiom-contagion.py

# contagion-gate (s853): the failure path `make contagion` never had. Fires on
# a non-allowlisted sorry'd DEFINITION (invisible at every use site, unlike a
# theorem sorry) or a poisoned milestone. Ships with its own two-sided positive
# control -- the s852 audit found six checks that read as gates and could not
# fail; adding a seventh without a control would have been the same defect.
contagion-gate: ; @python3 scripts/axiom-contagion.py --gate
contagion-selftest: ; @python3 scripts/axiom-contagion.py --self-test

# ── Autonomous Governance Layer (session 310+) ──────────────
# See AUTONOMY.md + docs/AUTONOMOUS-GOVERNANCE.md for the framework.

governance:
	@bash scripts/temporal-check.sh
	@python3 scripts/governance-state.py

proposals:
	@python3 scripts/proposal-queue.py list

directive-audit:
	@python3 scripts/directive-audit.py

meta-review:
	@python3 scripts/meta-review.py $(ARGS)

heartbeat-signals:
	@python3 scripts/extract-heartbeat-signals.py

# Process experiments — the MEASURE step of the self-improvement loop
# (audit 2026-06-18, META/heartbeat-rsi-audit-2026-06-18.md). `log` snapshots a
# process change + baseline metric; `check` (run at make end) reads the
# before/after N sessions later and assigns a verdict; `list` shows the ledger.
.PHONY: process-log process-check process-list
process-log:
ifndef CHANGE
	@echo "Usage: make process-log CHANGE=\"what changed\" METRIC=<honest_open|honest_done|honest_vacuous|honest_stuck|proposals_open|drift_severity|...> [HORIZON=3] [HB=N] [BASELINE=V] [DIRECTION=lower|higher|neutral] [NOTE=...]"
	@echo "  Built-in metrics auto-read their baseline; a custom METRIC needs BASELINE=."
else
	@python3 scripts/process-experiment.py log --change "$(CHANGE)" --metric "$(METRIC)" \
		$(if $(HORIZON),--horizon $(HORIZON),) $(if $(HB),--heartbeat $(HB),) \
		$(if $(BASELINE),--baseline $(BASELINE),) $(if $(DIRECTION),--direction $(DIRECTION),) \
		$(if $(NOTE),--note "$(NOTE)",)
endif

process-check:
	@python3 scripts/process-experiment.py check $(ARGS)

process-list:
	@python3 scripts/process-experiment.py list $(if $(ALL),--all,)

# Aggregator: run the full session-310 governance layer in parallel.
# Writes .temporal-state.json, .governance-state, proposal queue report,
# .directive-audit.json, meta-review check, heartbeat signals index.
# Standalone aggregator; lifecycle scripts orchestrate their own phases.
# Explicit dependencies keep snapshots behind their producers even under -j.
GOVERNANCE_FULL := temporal-check-run governance-state-run proposals directive-audit heartbeat-signals meta-review-silent

.PHONY: governance-full temporal-check-run governance-state-run meta-review-silent

governance-full:
	@$(MAKE) -j6 $(GOVERNANCE_FULL) --no-print-directory 2>&1
	@echo ""
	@echo "Governance layer complete (6 checks: temporal, state, proposals, directives, heartbeats, meta-review)."

temporal-check-run:
	@bash scripts/temporal-check.sh

governance-state-run: temporal-check-run meta-review-silent
	@python3 scripts/governance-state.py 2>&1

# meta-review self-gates on due-session cadence; keep stdout quiet when not due.
meta-review-silent: directive-audit
	@python3 scripts/meta-review.py $(ARGS) 2>&1 | sed '/^meta-review not due:/d'

deps:
	@python3 scripts/validate-deps.py

sig-drift:
	@python3 scripts/signature-registry.py

# GATE since s856 (prop-2026-08-19-004): report, then the bare-sorry gate.
# The convention decision behind it: `-- NOTE:` is the enforced standard
# (CLAUDE.md's own prescription; all 7 live non-exempt sorrys comply);
# the SORRY STATUS block still counts; HONEST_OPEN_GAP exempts.
sorry-docs:
	@python3 scripts/sorry-doc-audit.py
	@python3 scripts/sorry-doc-audit.py --gate

# sorry-docs was a report through s855; since s856 (prop-2026-08-19-004) its
# recipe also runs the bare-sorry gate. The self-tests below pin both
# documentation conventions (so the s854 headline bug -- the EXEMPT fraction
# wearing the word "documented" -- cannot come back) and both gate arms.
sorry-docs-selftest: ; @python3 scripts/sorry-doc-audit.py --self-test
imports-selftest: ; @bash scripts/check-imports.sh --self-test
# s859: the reaper that ate another seat's live worktrees. The fixture
# EXTRACTS the loop body from end-session.sh, so it tests shipped code.
worktree-reaper-selftest: ; @bash scripts/worktree-reaper-selftest.sh
proof-metrics-gate-selftest: ; @python3 scripts/proof-metrics-gate.py --self-test

csimp:
	@bash scripts/csimp-scan.sh

# compiler-trust-gate (s853): the failure path `make csimp` never had. Fires on
# an escape site (@[csimp] / @[implemented_by] / @[extern]) with no
# reason-carrying entry in .compiler-trust-registry.json. These bypass
# `#print axioms` entirely (lean4#7463), so a NEW one appearing silently is the
# worst case the honesty machinery can have.
csimp-gate: ; @python3 scripts/compiler-trust-scan.py --gate
csimp-selftest: ; @python3 scripts/compiler-trust-scan.py --self-test

# GATE since s856 (prop-2026-08-19-004): the full report (heavyweight, Lean
# env), then the nuclear-import ratchet (pure grep vs .imports-baseline).
imports:
	@bash scripts/check-imports.sh
	@bash scripts/check-imports.sh --gate

# GATE since s879: import direction between top-level directories must go
# down the layer model (registered-debt ratchet vs .architecture-layers-
# baseline.json; Validation exempt by design — empirical crosscut).
architecture-layers:
	@python3 scripts/check-architecture-layers.py --gate

axioms:
	@bash scripts/axiom-audit.sh

envcheck:
	@bash scripts/envcheck.sh

# Ignore the fingerprint cache and re-run the real replay. Use when you want
# the kernel to actually re-verify, not when you merely want a verdict.
# ENVCHECK_TIMEOUT=0 disables the 900 s bound for a deliberately long run.
envcheck-force:
	@bash scripts/envcheck.sh --force

# GATE since s856 (prop-2026-08-19-004): the metrics run appends a fresh
# .proof-metrics-db entry; the gate then reconciles its kernel-side
# theorems_with_sorry against .sorry-db's source-side open+permanent.
# Freshness is structural: the gate always compares the entry just written.
proof-metrics:
	@bash scripts/proof-metrics.sh
	@python3 scripts/proof-metrics-gate.py

noncomputable:
	@python3 scripts/noncomputable-audit.py || true

struct-fields:
	@python3 scripts/structure-field-audit.py || true

tautologies:
	@python3 scripts/tautology-audit.py || true

instance-sorrys:
	@python3 scripts/instance-sorry-audit.py || true

vacuous-axioms:
	@python3 scripts/vacuous-axiom-audit.py || true

citation-lint:
	@bash scripts/citation-lint.sh || true

# GATE since 2026-10-31, when every header passed: a schema error or a crashed
# run now fails `make integrity` instead of scrolling past behind `|| true`.
dashboard-yaml-lint:
	@bash scripts/dashboard-yaml-lint.sh

proof-chain-lint:
	@python3 scripts/proof-chain-lint.py || true

glossary-semantic:
	@python3 scripts/check-glossary-semantic.py

# Glossary coverage: malformed entries, broken links, ambiguous automatic
# phrases, missing mapped concepts and new unmapped papers/domains fail.
# Pending source review, new modules/manuals and changelog age stay advisory.
# Contract: docs/DASHBOARD-GUIDE.md. Historical source prose is read, not edited.
glossary-coverage:
	@python3 scripts/check-glossary-coverage.py --gate

# Run after the dashboard build: generation, guard regressions and real readers.
.PHONY: glossary-test
glossary-test:
	@python3 scripts/check-glossary-coverage.py --self-test
	@python3 scripts/check-glossary-semantic.py --self-test
	@python3 scripts/check-glossary-coverage.py --gate
	@python3 scripts/check-glossary-semantic.py
	@node tests/glossary-generation.mjs
	@node tests/glossary-tooltips.mjs
	@node tests/glossary-tooltips-pages.mjs

# Drift findings (rc=1) stay advisory; a BROKEN scan (rc=2: zero files
# scanned) fails the target — `|| true` used to make this entry unfailable
# even when the guard was green-because-blind (2026-08-06 audit).
# AUTO-STATE marker parity (`update-doc-state.py --check`) is enforced directly.
doc-freshness:
	@python3 scripts/check-doc-freshness.py; rc=$$?; [ $$rc -ne 2 ] || exit $$rc
	@python3 scripts/update-doc-state.py --check

validate-statements:
	@python3 scripts/validate-statements.py

mathlib-gaps:
	@python3 scripts/mathlib-gaps.py

# ── Continuous learning ──────────────────────────────────────

calibrate:
	@python3 scripts/attempt-log.py --deadends
	@echo ""
	@python3 scripts/calibrate-difficulty.py --apply
	@python3 scripts/calibrate-difficulty.py --auto --apply
	@python3 scripts/strategy-index.py --rebuild --summary 2>/dev/null || true

knowledge:
	@python3 scripts/target-knowledge.py --top 9

query-history:
	@python3 scripts/query-history.py $(ARGS)

reclassify:
	@python3 scripts/reclassify-unblocked.py

strategies:
	@python3 scripts/strategy-index.py --summary 2>/dev/null || echo "(strategy index not yet built — run make calibrate)"

auto-calibrate:
	@python3 scripts/calibrate-difficulty.py --auto --apply

# ── Intelligence ────────────────────────────────────────────

compliance:
	@python3 scripts/emission-compliance.py

freshness:
ifdef REPAIR
	@python3 scripts/freshness-watchdog.py --repair
else
	@python3 scripts/freshness-watchdog.py
endif

analytics:
	@python3 scripts/emission-analytics.py

analytics-audit:
	@bash scripts/analytics-audit.sh

journal-quality:
ifdef ALL
	@python3 scripts/journal-quality.py --all
else
	@python3 scripts/journal-quality.py --summary
endif

# journal-lint: actionable per-dimension gap report for the latest journal
# (or FILE=JOURNAL/session-NNN.md). Run before `make end` / cycling — it names
# exactly which dimensions are short and how to fix them, honestly, toward the
# ≥95 floor. No fabrication: only add entries that correspond to real work.
journal-lint:
	@python3 scripts/journal-quality.py --diagnose $(FILE)

retro:
	@python3 scripts/retrospective.py

knowledge-query:
	@python3 scripts/knowledge-query.py $(ARGS)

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
	@bash scripts/push-diagrams.sh 2>/dev/null || true
	@echo "Syncing to dashboard (universe metrics ship with it; s920 L1)..."
	@bash scripts/push-dashboard.sh
	@echo ""
	@echo "Dashboard regenerated (references + narratives + metrics + diagrams + sync)."

sync-nature:
	@bash scripts/sync-nature.sh

deploy:
	@bash scripts/deploy-dashboard.sh

# Data-only dashboard refresh (no code rebuild). `make deploy` pushes code
# + data; `make sync` pushes only the regenerated state / journals / db
# files. Added 2026-05-20 audit — there was no one-liner for a data resync.
.PHONY: sync
sync:
	@bash scripts/push-dashboard.sh

# Post-publish freshness check (s920 design §3, META/s920-header-freshness/).
# Compares every header stat live vs shipped vs freshly re-derived in a
# sandbox; exit 0 OK, 1 FIDELITY/STALE/REGRESSED, 2 instrument failure,
# 3 inconclusive only. Writes .dashboard-freshness.json.
.PHONY: dashboard-freshness dashboard-freshness-selftest
dashboard-freshness:
	@python3 scripts/check-dashboard-freshness.py --tier full

# Planted-stale drill (design §4.2): slow, real-shape, needs a quiet window
# (no concurrent build or publish; memory integrity_needs_a_quiet_window).
# The drill is not built yet; this target stays as its open admission.
dashboard-freshness-selftest:
	@if [ -f tests/dashboard-freshness-drill.py ]; then \
		python3 tests/dashboard-freshness-drill.py; \
	else \
		echo "dashboard-freshness-selftest: tests/dashboard-freshness-drill.py is not installed (design §4.2)" >&2; exit 2; \
	fi

docs:
	@python3 scripts/fetch-hypothesis-docs.py
	@bash scripts/push-reports.sh

emit:
ifdef STREAM
	@echo "Starting system metrics monitor (Ctrl+C to stop)..."
	@python3 scripts/emit-sysmetrics.py --interval 5
else
	@bash scripts/emit.sh --stats
endif

sync-srht:
	@bash scripts/sync-sourcehut.sh

# ── Innovation tooling (session 192) ─────────────────────────

triage:
	@python3 scripts/triage-statements.py

sketches:
	@python3 scripts/extract-sketches.py --summary

priority:
	@python3 scripts/contagion-priority.py

obligations:
ifndef TARGET
	@python3 scripts/proof-obligations.py --top 5
else
	@python3 scripts/proof-obligations.py $(TARGET)
endif

benchmark:
	@python3 scripts/extract-experiment-benchmark.py

# Validation omnibus (session 921): regenerate PhysProof/Validation/Omnibus.lean +
# data/validation-omnibus.json from every closed isConsistent / refutation theorem
# in Validation/, and the sync gate that fails when a theorem exists that the
# registry omits. Owner approved integrity-gate promotion on 2026-10-09.
# `omnibus` runs the benchmark extractor on
# both sides of the generator: the generator reads the benchmark for its row
# coverage, and the benchmark embeds the generator's counts as stats.omnibus.
omnibus:
	@python3 scripts/extract-experiment-benchmark.py > /dev/null
	@python3 scripts/generate-validation-omnibus.py
	@python3 scripts/extract-experiment-benchmark.py > /dev/null
omnibus-check:
	@python3 scripts/generate-validation-omnibus.py --check

axiom-debt:
	@python3 scripts/axiom-debt.py

stratification:
	@python3 scripts/axiom-stratification.py

build-queue:
	@python3 scripts/build-queue.py $(ARGS)

# AXLE (Axiom Lean Engine) — advisory second oracle; local build stays THE gate.
# All fail-soft: no AXLE_API_KEY => clean skip, exit 0. See
# META/axle-integration-proposal-2026-06-08.md.
.PHONY: axle axle-env axle-smoke axle-audit axle-disprove
axle:
	@python3 scripts/axle.py selftest
axle-env:
	@python3 scripts/axle.py environments
axle-smoke:
	@bash scripts/axle-smoke.sh $(TARGET)
axle-audit:
ifndef TARGET
	@echo "usage: make axle-audit TARGET=PhysProof/Path/To/File.lean [APPLY=1]"
else
	@python3 scripts/axle-audit.py $(TARGET) $(if $(APPLY),--apply,)
endif
# Statement pre-flight that emits to the live feed (counterexample on a hit).
axle-disprove:
ifndef FILE
	@echo "usage: make axle-disprove FILE=x.lean [NAMES=a,b]"
else
	@python3 scripts/axle.py disprove $(FILE) $(if $(NAMES),--names $(NAMES),) --emit
endif

prove:
ifndef TARGET
	@bash scripts/parallel-prove.sh --auto --dry-run
else
	@bash scripts/parallel-prove.sh $(TARGET)
endif

# Real brute-force engine (R5b): in-process Lean tactic sweep + AXLE + parallel.
# `make brute TARGET=X` sweeps closing tactics (reverts); add APPLY=1 to keep a win.
brute:
ifndef TARGET
	@echo "Usage: make brute TARGET=<name> [APPLY=1] [ONLY=rfl,simp,decide] [AXLE=1] [PAR=1]"
	@echo "  Most-neglected target (run this):"
	@python3 scripts/effort-rot.py --briefing 2>/dev/null | head -2
else
	@python3 scripts/brute-prove.py "$(TARGET)" \
		$(if $(APPLY),--apply,) $(if $(ONLY),--only $(ONLY),) \
		$(if $(AXLE),--axle,) $(if $(PAR),--parallel,)
endif

# The most-neglected attackable RED target (never-give-up rot detector, R2).
rot:
	@python3 scripts/effort-rot.py $(if $(JSON),--json,)

watch:
ifndef F
	$(error Usage: make watch F=Analysis.UnboundedOperator.PVMIntegration)
endif
	@bash scripts/watch-build.sh $(F)

# ── Effort Protocol (session 248) ────────────────────────────
# Enforces per-target investment minimums before any `sorry` fallback.
# See docs/EFFORT-PROTOCOL.md for the full protocol.

effort:
ifndef TARGET
	@python3 scripts/effort-check.py --summary
	@echo ""
	@echo "Usage: make effort TARGET=<name>      # per-target verdict + next actions"
	@echo "       make effort-report             # all open sorrys ranked by investment"
	@echo "       make effort-briefing           # markdown block for session briefing"
	@echo "       make effort-audit              # this-session audit (touched but not invested)"
else
	@python3 scripts/effort-check.py --target "$(TARGET)"
endif

effort-report:
	@python3 scripts/effort-check.py --report

effort-briefing:
	@python3 scripts/effort-check.py --briefing

effort-audit:
	@python3 scripts/effort-check.py --report --under-invested

# ── Housekeeping ─────────────────────────────────────────────

clean:
	@lake clean 2>/dev/null || true
	@rm -f .last-build-output .sorry-db.tmp .session-briefing.md

# Point git at the tracked hooks dir (.githooks/: gitleaks secret gate,
# bound-widening blocker, sorry-db guard). .git/hooks is untracked, so a
# re-clone or fresh machine silently drops every pre-commit guard until
# this runs. Worktrees inherit core.hooksPath from the shared repo config.
install-hooks:
	@git config core.hooksPath .githooks
	@echo "core.hooksPath -> .githooks (tracked pre-commit guards active)."
	@echo "Run once per clone; existing worktrees pick it up automatically."

# Find scripts with no callers anywhere in the project.
# Multi-source checker: scans *.py *.sh *.md *.json *.js *.ts *.toml
# *.yaml *.bib *.tex *.html + Makefile + .githooks/. Added session 309
# after the audit exposed naive grep as 8-of-13 unreliable.
orphans: ; @python3 scripts/check-orphans.py $(if $(VERBOSE),--verbose,)

# Doc state — pair of scripts for auto-fill and drift-detection.
# Added session 310 after audit caught 3 docs drifted 15-37 sessions.
#   doc-state   — refill <!-- AUTO-STATE:KEY --> markers in docs/
#   doc-stale   — complain about hardcoded values outside AUTO-STATE
doc-state: ; @python3 scripts/update-doc-state.py $(if $(DRY),--dry-run,)
doc-stale: ; @python3 scripts/check-doc-staleness.py

# Pillar-links UI guard — was wired to NOTHING for its whole life (2026-08-06
# audit): it exited FATAL for 7 days once and nobody could notice. Fails
# closed on a regex/structure break by design; that is the point.
pillar-links: ; @python3 scripts/check-pillar-links.py

# Conclusion-defeq-to-axiom semantic detector (s797, Bundle B): catches
# axiom discharge that dodges the first-token pattern (obtain-rebuild /
# axiom-chain / transitive laundering — the route the millennium closures
# used and self-documented). Gate = red iff a HIGH finding's theorem is
# still classified genuine in .sorry-db.
conclusion-defeq:      ; @python3 scripts/detect-conclusion-defeq-axiom.py
conclusion-defeq-gate: ; @python3 scripts/detect-conclusion-defeq-axiom.py --gate --summary

# Axiom-cooccurrence confinement (s797, Bundle C) — RETIRED s850. The guard's
# subject, the jointly-inconsistent horizontalLift_ode_{existence,uniqueness}
# pair, was DELETED in s840 (DIRECTIVES.md s840: "retire
# assert_axiom_cooccurrence_confined with the pair, which is its designed end
# state"). The build-time twin in PhysProof.lean was retired then; this
# standalone twin (scripts/lean/CooccurrenceGuard.lean) was not, so it named a
# constant that no longer exists and `make integrity` had been RED on it since
# s840 — unseen for ten sessions because no lifecycle command runs
# `make integrity` (the same blindness that hid the orphan-check gap). The
# reusable primitive `assert_axiom_cooccurrence_confined`
# (PhysProof/Util/AxiomCooccurrence.lean) stays for the next inconsistent pair.

# Unified dispatcher for the 6 push-* scripts. Session 311 (Tier 5 of
# audit) added this so the distinct-purpose scripts have one discoverable
# front door. Existing callers keep invoking the underlying scripts
# directly — no backward-compat change. `make push` = show list.
# Usage: make push TARGET=dashboard | deploy | diagrams | inverter | reports | annotations
push: ; @bash scripts/push.sh $(if $(TARGET),$(TARGET),list)

# Append a heartbeat entry to Claude.Nature.md and trigger sync.
# Label is free-form (numbering is intentionally non-monotonic).
# Usage: make heartbeat LABEL=90 TEXT="body"
heartbeat:
	@bash scripts/emit-heartbeat.sh "$(LABEL)" $(if $(TITLE),--title "$(TITLE)",) $(if $(SESSION),--session "$(SESSION)",) "$(TEXT)"

# Heartbeat corpus health (s611 audit): template fatigue, bodyless guard,
# 00:00 backfill, duplicate n / sequence gaps / cross-path count, koan backlog.
# Standalone (NOT folded into INTEGRITY_CHECKS — that list's size is asserted
# in docs; see memory project_doc_count_traps). Advisory by default; STRICT=1
# fails on a NEW structural problem.
.PHONY: heartbeat-lint
heartbeat-lint:
	@python3 scripts/heartbeat-lint.py $(if $(STRICT),--strict,)
	@# Validate the heartbeat SVGs themselves (svg + svg_mobile). Refresh
	@# heartbeats.json first so the check sees the latest entries. Advisory:
	@# only UNSAFE-ANIMATION blocks under STRICT=1 (legacy heartbeats carry
	@# overlap/font debt that is grandfathered, forward-only). 2026-06-16.
	@python3 scripts/extract-heartbeats.py >/dev/null 2>&1 || true
	@python3 scripts/smoke-session-svg.py --heartbeat-svgs $(if $(STRICT),--strict,) || true

# Narrative health (s611): coverage (every node has a narrative) + DRIFT (a
# narrative's status claim — "zero sorrys", "5-axiom skeleton" — checked against
# the file's actual counts). A narrative is a photograph; this catches the ones
# that have gone false as proofs closed underneath them. Standalone (not in
# INTEGRITY_CHECKS; see memory project_doc_count_traps). STRICT=1 fails on a
# coverage gap or an OVERCLAIM (a narrative hiding real sorrys/axioms).
.PHONY: narrative-audit
narrative-audit:
	@python3 scripts/narrative-audit.py $(if $(STRICT),--strict,)

# Graph structural audit (s612): the dashboard graph view's *structure* —
# hardcoded CRITICAL_PATH* ids still resolving, Recency "now" wired to a live
# source (not the old stale 253), curated-vs-real edge provenance, empty-overlay
# detection, and import-mapping coverage for the Imports overlay. Complements
# narrative-audit (prose) + check-doc-freshness (counts). Standalone (not in
# INTEGRITY_CHECKS; see memory project_doc_count_traps). STRICT=1 fails on a
# coverage regression; errors (dangling milestone, regressed Recency) fail always.
.PHONY: graph-audit
graph-audit:
	@python3 scripts/graph-audit.py $(if $(STRICT),--strict,)

# Modesty audit (s648): the INVERSE of the four honest-count detectors.
# They catch overclaims; this catches UNDER-claiming staleness — prose
# narrating the formal state as weaker than it is (retired axioms
# described as live, closed sorrys advertised as open, stale
# "axiom-discharged" capstone stories). Born from the 2026-06-10
# all-papers audit, where every drift instance ran this direction.
# Standalone (not in INTEGRITY_CHECKS; see memory
# project_doc_count_traps). Advisory by default; STRICT=1 fails on any
# non-allowlisted finding. Allowlist: .modesty-allowlist.json
# (reason-required entries; reviewed at paper version bumps).
.PHONY: modesty-audit
modesty-audit:
	@python3 scripts/detect-modesty-drift.py $(if $(STRICT),--strict,)

# Session 311 (O3): parallel-dispatch outcomes matrix.
# Shows which strategies land / stall per target; identifies hot targets
# (≥ 2 fails, 0 successes). Writes .parallel-outcomes.json for briefing
# helpers. Usage: make parallel-outcomes [LAST=10]
.PHONY: parallel-outcomes
parallel-outcomes:
	@python3 scripts/parallel-outcomes.py $(if $(LAST),--last $(LAST),)

# Move a stale file to an archive directory and log why.
# Usage: make archive FILE=scripts/foo.py REASON="orphan: no callers"
#        make archive FILE=docs/X.md REASON="resolved" DEST=docs/audit-archive
archive:
	@bash scripts/archive-stale.sh "$(FILE)" "$(REASON)" $(if $(DEST),--dest=$(DEST),)

# ── Backward-compat aliases ──────────────────────────────────

sorry-list: ; @python3 scripts/update-sorry.py --list
sorry-ready: ; @python3 scripts/update-sorry.py --list-ready
scan-references: ; @python3 scripts/scan-references.py
# DISABLED by default (s797, 2026-08-06 audit): batch enrichment grafted
# wrong papers onto 12 flagship files (solar tilt angles on Wilson 1974,
# Saturn's rings on Seiler 1982, LHCb charm on Simon's P(phi)_2, an RSV
# vaccine abstract, ...) — scrubbed s797. The s738 title-check guard blocks
# the known false-match shapes, but re-enabling batch writes to Lean source
# requires the explicit opt-in below.
research:
	@if [ "$${PHYSPROOF_ALLOW_ENRICHMENT:-0}" = "1" ]; then \
	  echo "Enriching references from scholarly APIs..." && python3 scripts/enrich-references.py; \
	else \
	  echo "make research is DISABLED (s797 citation-graft scrub — 12 files had wrong abstracts)."; \
	  echo "Re-enable one run with: PHYSPROOF_ALLOW_ENRICHMENT=1 make research"; \
	fi
research-stats: ; @python3 scripts/enrich-references.py --stats

# Citation-graft audit (s738). The pre-s738 enricher could accept a scholarly
# match on an author surname alone, grafting real-but-wrong DOIs onto label
# citations ("Born 1926" -> a Who's Who entry). `research-guard` pins the fix;
# `research-audit` lists the blast radius offline; add VERIFY=1 to resolve each
# suspect against Crossref, and STRIP=1 to delete the false enrichment.
.PHONY: research-guard research-audit
research-guard: ; @python3 scripts/enrich-references.py --self-test

# Exposition-channel measurement (s738, Papers/proof-indigestion section 7.1).
# Estimates where a file's difficulty was (attempts / proof length) against
# where its docstrings spend words, versus a per-file permutation null.
.PHONY: exposition-channel exposition-channel-test
exposition-channel: ; @python3 scripts/exposition-channel.py --top $(if $(TOP),$(TOP),12)
exposition-channel-test: ; @python3 scripts/exposition-channel.py --self-test

# Random 3-SAT hardness experiment (session 904, Papers/p-vs-np): seeded DPLL
# sweep over (model, n, α); writes .sat-hardness.json + reports/sat-hardness-YYYYMMDD.md.
# Deterministic: the same seed reproduces summary_pins byte for byte. ~10 min on 6 cores.
.PHONY: sat-hardness sat-hardness-test
sat-hardness: ; @python3 scripts/sat-hardness.py --workers $(if $(WORKERS),$(WORKERS),6) --report reports/sat-hardness-$(shell date +%Y%m%d).md
sat-hardness-test: ; @python3 scripts/sat-hardness.py --self-test
research-audit:
	@python3 scripts/enrich-references.py --audit-untitled \
	  $(if $(VERIFY),--verify-suspects,) $(if $(STRIP),--verify-suspects --strip-bad,)
narratives: ; @echo "Generating AI narratives..." && python3 scripts/generate-narratives.py
papers: ; @echo "Generating mathematical papers..." && python3 scripts/generate-papers.py
papers-coverage: ; @python3 scripts/papers-coverage-audit.py
papers-render-check: ; @echo "Running KaTeX render audit (~12-17 min)..." && node tests/papers-render-audit.js
node-inspect-test: ; @echo "Rendering every node's inspect panel (renderDetail regression)..." && node tests/node-inspect-regression.js
# Responsive audit (s851). mobile-audit renders the WORKING TREE shell against
# live production data (document request intercepted, /api passes through), so a
# CSS or layout change is measurable in seconds without a deploy -- and a green
# build does NOT prove a stylesheet survived, only a render does. mobile-audit-prod
# measures what is actually live and gates on it. Widths span phone/tablet/desktop
# because the tablet tier is the one that historically broke unwatched.
MOBILE_AUDIT_WIDTHS ?= 320,390,600,768,834,1024,1280,1440
MOBILE_AUDIT_ROUTES ?= /,/live,/sorrys,/lessons
mobile-audit: ; @cd tests && node dashboard-mobile-audit.js --local-shell \
	  --widths $(MOBILE_AUDIT_WIDTHS) --routes $(MOBILE_AUDIT_ROUTES) \
	  --out mobile-audit/local $(MOBILE_AUDIT_ARGS)
mobile-audit-prod: ; @cd tests && node dashboard-mobile-audit.js \
	  --url https://physproof.thisness.us --skip-server \
	  --widths $(MOBILE_AUDIT_WIDTHS) --routes $(MOBILE_AUDIT_ROUTES) \
	  --out mobile-audit/prod --gate $(MOBILE_AUDIT_ARGS)
papers-audit: papers-coverage papers-render-check
	@python3 scripts/papers-coverage-audit.py   # re-run to merge render results into JSON
diagrams: ; @bash scripts/push-diagrams.sh
vacuous-update: ; @python3 scripts/detect-vacuous.py --update-db || true
monitor: ; @python3 scripts/emit-sysmetrics.py --interval 5
axiom-matrix: ; @python3 scripts/axiom-dependency-matrix.py
conditional-form: ; @python3 scripts/detect-conditional-form.py
conditional-form-gate: ; @python3 scripts/detect-conditional-form.py --gate --summary
module-graph: ; @python3 scripts/export-module-import-graph.py
module-graph-md: ; @python3 scripts/export-module-import-graph.py --markdown
# Proof Atlas (s851): the declaration-level GPU graph at /atlas. `atlas` builds
# .proof-atlas/ (gitignored) from the .ilean files Lean wrote on the last build
# plus the honesty databases (see docs/DASHBOARD-GUIDE.md "Proof Atlas");
# --allow-stale degrades modules whose ilean is older than the source instead
# of failing (run scripts/lake-build.sh first for a clean report). `atlas-check`
# validates the artefact against the frozen binary contract (failing the target
# when it does not hold) and prints the self-report thresholds, which stay
# informational; `atlas-render` runs the offline headless render harness.
# make deploy runs the build + KV sync itself (scripts/deploy-dashboard.sh).
atlas: ; @python3 scripts/build-proof-atlas.py --out .proof-atlas --allow-stale --summary
atlas-force: ; @python3 scripts/build-proof-atlas.py --out .proof-atlas --allow-stale --summary --force
atlas-check: ; @node tests/atlas-format-roundtrip.mjs .proof-atlas && { python3 scripts/graph-audit.py | grep -E '^\s*[·⚠✗] atlas' || true; }
atlas-render: ; @node tests/atlas-render.mjs
# orphan-check (2026-05-29; joined INTEGRITY_CHECKS s850): a module unreachable from
# PhysProof.lean is never built, so its assert_* guards never run. It had been wired
# ONLY as `audit: orphan-check`, a Makefile prerequisite the lifecycle scripts bypass
# (start-session/end-session call audit-scan.sh directly) — which is how
# MatrixHorizontalLift.lean sat unwired for two sessions (s847-848) with 18 dead
# guards while integrity read green. Now an explicit suite member AND run in
# start-session Wave 1 (folded into audit.out). Gate: exit 1 on any non-allowlisted
# orphan (scripts/orphan-allowlist.txt, one module per line with a reason comment).
orphan-check: ; @bash scripts/check-orphans.sh   # fail if any module is unreachable from PhysProof.lean

# docstring-kind-lint (s814 script, joined INTEGRITY_CHECKS s903 per prop-2026-08-12-008):
# a docstring that ASSERTS its own proof-kind ("genuine") must agree with the
# classify-proof-kind ledger. s813/s814 found four declarations — including the
# Clay headline yang_mills_existence_and_mass_gap_unconditional — whose docstring
# said genuine while the in-body CLASSIFICATION comment said axiom_discharged,
# for 15–17 sessions; the ledger was right, the prose unchecked. ADVISORY
# (report-only): wired after the three-clean-run graduation (0 hits at s814,
# 0/0/0 on three runs at s903). Run `--strict` by hand to make it a gate.
docstring-kind-lint: ; @python3 scripts/detect-docstring-kind-mismatch.py || true

# ── Honest-count tooling (session 247) ───────────────────────
# These detectors expose structured fraud that the token-counting
# `vacuous` scanner cannot see. The `honest` target is the headline
# one-line answer: how many of the "done" proofs are actually genuine?

unused-hyp: ; @python3 scripts/detect-unused-hypothesis.py
axiom-discharge: ; @python3 scripts/detect-axiom-discharge.py
register-axiom-discharge: axiom-discharge
	@python3 scripts/register-axiom-discharged.py
exfalso: ; @python3 scripts/detect-exfalso-vacuous.py
proof-kind: ; @python3 scripts/classify-proof-kind.py
honest: ; @python3 scripts/classify-proof-kind.py --markdown
# Also runs the twelve rigor-detector fixtures, so they gate `make integrity`
# without changing the asserted INTEGRITY_CHECKS count.
honesty-self-test: ; @python3 scripts/test-honesty-detectors.py && $(MAKE) --no-print-directory rigor-selftest

# The audit of the audits (s852, hb 573's missing instrument). For each
# INTEGRITY_CHECKS target: is it a gate, and does any positive control exist
# that makes it FAIL? Report-form only and deliberately NOT in
# INTEGRITY_CHECKS -- a new detector's first run measures the detector.
audit-the-audits: ; @python3 scripts/audit-the-audits.py
audit-the-audits-selftest: ; @python3 scripts/audit-the-audits.py --self-test
witness-depth: ; @python3 scripts/detect-witness-depth.py
trust-weighted: ; @python3 scripts/compute-trust-weighted.py

# s711 detectors (Mischa's honesty-detectors directive; specs from the s711
# audit fleet). degenerate-witness: dual-mode — mode (a) advisory realism_risk
# on OPEN sorries; mode (b) flags DONE theorems whose proofs used degenerate
# witnesses (PEmpty/constant-lambda/stub-structure/registry-refused escapes;
# registry: .refused-escapes.json). The --gate form is NOT wired into CI yet:
# 8 disclosed live mode-b sites need author triage (acknowledge with
# `degenerate-by-design` or reopen) first — the gate is honest and WILL fail
# red today. name-claim-lint: advisory name-vs-statement contradiction lint
# (the hb-428 m87 compiled-false-identifier class). trust-factor:
# per-declaration composite trust score 0-100, every factor recorded.
degenerate-witness: ; @python3 scripts/detect-degenerate-witness.py --summary
degenerate-witness-gate: ; @python3 scripts/detect-degenerate-witness.py --gate --summary
name-claim-lint: ; @python3 scripts/lint-name-claim.py --summary
name-exists-lint: ; @python3 scripts/lint-name-existence.py --summary
name-exists-lint-full: ; @python3 scripts/lint-name-existence.py
name-exists-selftest: ; @python3 scripts/lint-name-existence.py --self-test
trust-factor: ; @python3 scripts/trust-factor.py --summary
# warrant-empty (s887, reform R2): declarations whose axiom closure contains a
# KERNEL-REFUTED axiom (.refuted-axioms.json registry). Report-form only —
# never a gate until the D3 taxonomy decision lands (never-gate-on-first-run).
warrant-empty: ; @python3 scripts/detect-warrant-empty.py
warrant-empty-selftest: ; @python3 scripts/detect-warrant-empty.py --self-test
# refuted-debt-prose (s905, prop-2026-08-12-012): prose that calls a KERNEL-REFUTED
# axiom "debt". Report-form only, not in INTEGRITY_CHECKS (three-clean-runs rule).
# s911: runs the mirror pass too — docs/*.md, root *.md and docs/*.json planning
# surfaces, where a refuted axiom was once listed as a Mathlib-PR candidate and
# as a charter build target without any debt phrase for the .lean rule to see.
refuted-debt-prose: ; @python3 scripts/detect-refuted-called-debt.py --mirrors
refuted-debt-prose-selftest: ; @python3 scripts/detect-refuted-called-debt.py --self-test
# statement-audit (s887, reform R2): scaffold the four s852/s855 obligations
# for a hard target BEFORE attempts. Usage: make statement-audit TARGET=<name>
statement-audit:
ifndef TARGET
	@echo "Usage: make statement-audit TARGET=<sorry-db name>  (or --file via the script)"
else
	@python3 scripts/statement-audit-scaffold.py --target "$(TARGET)"
endif
.PHONY: warrant-empty warrant-empty-selftest statement-audit refuted-debt-prose refuted-debt-prose-selftest
# roads (s887, reform R1): construction-shaped work objects with salvage units.
roads: ; @python3 scripts/road.py list
road-next: ; @python3 scripts/road.py next
.PHONY: roads road-next
# lemma-search (un-archived s887, reform R3-P0): Loogle + LeanSearch premise
# discovery — attempt-ladder step 1. Usage: make lemma-search Q="natural language"
lemma-search:
ifndef Q
	@echo "Usage: make lemma-search Q=\"natural-language query\"  (or scripts/lemma-search.py --loogle/--goal directly)"
else
	@python3 scripts/lemma-search.py --leansearch "$(Q)" --max 6
endif
.PHONY: lemma-search

# Aggregate: all four cheat detectors + classifier, for session-end auditing
honesty:
	@echo "── Conditional-form capstones ──────────────────────────────"
	@python3 scripts/detect-conditional-form.py --summary 2>&1 | tail -4
	@echo ""
	@echo "── Axiom-discharged theorems ──────────────────────────────"
	@python3 scripts/detect-axiom-discharge.py --summary
	@echo ""
	@echo "── Unused (cosmetic) hypotheses ───────────────────────────"
	@python3 scripts/detect-unused-hypothesis.py --summary
	@echo ""
	@echo "── Exfalso-on-false-hypothesis ────────────────────────────"
	@python3 scripts/detect-exfalso-vacuous.py --summary
	@echo ""
	@echo "── Honest proof-kind breakdown ────────────────────────────"
	@python3 scripts/classify-proof-kind.py --markdown
	@echo ""
	@echo "── Honesty machinery self-test ────────────────────────────"
	@# The || echo used to swallow a red self-test into exit 0, and the
	@# success line claimed "5 detectors" while the harness runs 10+1
	@# (2026-08-06 audit). A red self-test now fails this target.
	@python3 scripts/test-honesty-detectors.py --quiet \
	  && echo "  All detectors pass against tests/honesty-fraud-corpus/ (see .honesty-self-test.json for the roster)" \
	  || { echo "  FAIL: see .honesty-self-test.json"; exit 1; }
	@echo ""
	@bash scripts/emit-honesty-events.sh 2>/dev/null || true

# ============================================================
# RIGOR SUITE (session 739) — nine new detectors
#
# Two families that the pre-existing honesty machinery did not cover.
#
#   PHYSICS RIGOR — Lean typechecks everything but checks no physics.
#     dimension-lint      units homogeneity: named-Dimension tuples vs the
#                         SI table, Measurement tags vs their own prose,
#                         cross-dimension comparisons
#     measurement-hygiene metrology of the 257 Measurement records: sig-fig
#                         coherence, the 2019-SI exact-constant allowlist for
#                         `uncertainty := 0`, citation/DOI coherence,
#                         duplicate-quantity drift
#     empirical-slack     discrimination index — how many decades of room a
#                         consistency proof had before it would have failed.
#                         A bound 44 OOM wider than the data cannot fail.
#     falsifier-lint      Popper gate — TestablePrediction instances whose
#                         bound admits no reachable violator
#
#   HONESTY —
#     construction-tautology  rfl/decide-closed theorems over same-file defs:
#                             the correspondence was stipulated, not proved.
#                             Split disclosed (the project's honest idiom) vs
#                             undisclosed (actionable).
#     kernel-trust        `native_decide` discharges via the COMPILED
#                         evaluator and adds `Lean.ofReduceBool` — machine-
#                         checked, not kernel-checked. Census + blast radius.
#     conjunct-independence  predicates advertised by arity (IsAware = A1∧A2∧
#                         A3∧A4) whose conjuncts have no independence witness
#     orphan-premise      automates Statement-Verification check #1: premises
#                         no declaration in the corpus can supply
#     phantom-enforcement prose claiming "the type system enforces this" over
#                         a type whose index is a phantom
#
# NOT folded into INTEGRITY_CHECKS: that list's size is asserted elsewhere
# (memory project_doc_count_traps), and several of these are advisory or
# still need author triage. `make rigor` runs them all; `make rigor-selftest`
# runs every planted-fraud fixture; the `-gate` forms are opt-in.
# ============================================================
.PHONY: rigor rigor-selftest rigor-gate \
	unrealized-clause unrealized-clause-selftest \
        dimension-lint dimension-lint-full dimension-lint-gate \
        measurement-hygiene measurement-hygiene-full measurement-hygiene-gate \
        empirical-slack empirical-slack-full \
        falsifier-lint falsifier-lint-full falsifier-lint-gate \
        construction-tautology construction-tautology-full construction-tautology-gate \
        kernel-trust kernel-trust-full kernel-trust-gate \
        conjunct-independence conjunct-independence-full \
        orphan-premise orphan-premise-full \
        phantom-enforcement phantom-enforcement-full phantom-enforcement-gate

dimension-lint:            ; @python3 scripts/detect-dimensional-inconsistency.py --summary
dimension-lint-full:       ; @python3 scripts/detect-dimensional-inconsistency.py
dimension-lint-gate:       ; @python3 scripts/detect-dimensional-inconsistency.py --gate --summary

measurement-hygiene:       ; @python3 scripts/detect-measurement-hygiene.py --summary
measurement-hygiene-full:  ; @python3 scripts/detect-measurement-hygiene.py
measurement-hygiene-gate:  ; @python3 scripts/detect-measurement-hygiene.py --gate --summary

empirical-slack:           ; @python3 scripts/detect-empirical-slack.py --summary
empirical-slack-full:      ; @python3 scripts/detect-empirical-slack.py

falsifier-lint:            ; @python3 scripts/detect-unfalsifiable-prediction.py --summary
falsifier-lint-full:       ; @python3 scripts/detect-unfalsifiable-prediction.py
falsifier-lint-gate:       ; @python3 scripts/detect-unfalsifiable-prediction.py --gate --summary

construction-tautology:      ; @python3 scripts/detect-construction-tautology.py --summary
construction-tautology-full: ; @python3 scripts/detect-construction-tautology.py
# The only detector of its family that had no -gate target, though the script
# has supported --gate --gate-severity all along (compare kernel-trust-gate,
# phantom-enforcement-gate, degenerate-witness-gate). Added 2026-07-29.
#
# This is the RIGHT wiring for this class, and it is deliberately NOT a
# reclassification of the honest count. The 2026-07-28 audit recommended moving
# placeholder-backed definitional closures out of `genuine`; reading this
# detector's own module docstring shows that would override a documented,
# deliberate decision — "the honesty requirement is DISCLOSURE, not
# elimination … Never a deletion, never a `sorry`", with four published papers
# leaning on the idiom. A DISCLOSED construction tautology is, by project
# policy, correctly counted. What the policy does imply is that the UNDISCLOSED
# set should trend to zero, and nothing gave those findings a home. Now they
# have one.
#
# 2026-07-29, later the same arc: the queue is CLEARED — 22 undisclosed-high
# -> 0, each with a closer-aware sentence (commit c0c6a3867) — so the gate is
# green and joins INTEGRITY_CHECKS (the axiom-gate precedent: a --gate script
# in the suite). From here, a new undisclosed-high finding fails integrity,
# and the fix is one honest sentence in the docstring. Severity is
# span-sensitive, so in principle an unrelated LINE DELETION between a def
# and its theorem could promote a medium finding to high; if that fires, the
# sentence is still the right response — the theorem was already leaning on
# a same-file definition, deletion just moved them closer.
construction-tautology-gate: ; @python3 scripts/detect-construction-tautology.py --gate --summary

kernel-trust:              ; @python3 scripts/detect-kernel-trust-extension.py --summary
kernel-trust-full:         ; @python3 scripts/detect-kernel-trust-extension.py
kernel-trust-gate:         ; @python3 scripts/detect-kernel-trust-extension.py --gate --summary

conjunct-independence:      ; @python3 scripts/detect-conjunct-dependence.py --summary
conjunct-independence-full: ; @python3 scripts/detect-conjunct-dependence.py

orphan-premise:            ; @python3 scripts/detect-orphan-premise.py --summary
orphan-premise-full:       ; @python3 scripts/detect-orphan-premise.py

phantom-enforcement:       ; @python3 scripts/detect-phantom-enforcement.py --summary
phantom-enforcement-full:  ; @python3 scripts/detect-phantom-enforcement.py
phantom-enforcement-gate:  ; @python3 scripts/detect-phantom-enforcement.py --gate --summary

# Rigid phantom parameters (pexp-739-01). Wired 2026-07-29 resolving
# prop-2026-07-29-003, whose own precondition was "the detector needs an
# allowlist before it can be a gate rather than a report" — v3 supplies that
# (by-design / gated / NEW), so the number in `make rigor` is actionable
# instead of a bare 12. Advisory here; `-gate` fails only on NEW sites.
phantom-params:            ; @python3 scripts/detect-phantom-params.py --summary
phantom-params-full:       ; @python3 scripts/detect-phantom-params.py
phantom-params-gate:       ; @python3 scripts/detect-phantom-params.py --gate --summary
# s790: the gate's three mechanical rules (underscore / sibling-binder /
# extends) each landed after a live false positive, and nothing ever failed to
# say a rule was still needed. Regression-tests them, incl. a positive control
# so a rule that swallows EVERYTHING also fails.
phantom-params-self-test:  ; @python3 scripts/detect-phantom-params.py --self-test

# All-sets quantification. Wired 2026-07-29 resolving prop-2026-07-24-001,
# whose precondition ("--gate flip only after the 11 NEW findings are each
# triaged") is SATISFIED: the live run now reports 0 NEW / 4 structures + 7
# axioms triaged with dispositions recorded. Advisory in INTEGRITY_CHECKS.
allsets-lint:              ; @python3 scripts/detect-allsets-quantification.py | grep -E 'ALL-SETS|known|triaged|NEW findings'
allsets-lint-full:         ; @python3 scripts/detect-allsets-quantification.py

# Witness census (session 845): structures many theorems quantify over
# with zero in-tree term-level witnesses — the latent-vacuity class
# QDarwinismSetup carried for 600+ sessions (hb 557). Report-form only;
# never a gate.
witness-census:            ; @python3 scripts/detect-unwitnessed-structure.py --summary
## unrealized-clause — s859. Does every enumerated clause in a structure's
## docstring have a field behind it? Report-form only, never a gate: the
## signal is lexical, so a clause realised under different vocabulary reads
## as missing. Calibration on the first live run is in the script docstring.
unrealized-clause:         ; @python3 scripts/detect-unrealized-clause.py
unrealized-clause-selftest: ; @python3 scripts/detect-unrealized-clause.py --self-test
witness-census-full:       ; @python3 scripts/detect-unwitnessed-structure.py

# axiom-closure census (s849, Grok-review Phase 1.1/1.2). ONE collectAxioms
# sweep, cached on Lean mtime, feeding two questions: axiom → carriers (the
# batch/JSON form of #axiom_carriers, shipped to /axiom-simulator by
# push-dashboard.sh) and genuine-classified decls with a NON-kernel closure
# (the kernel-truth side of the proof-kind join; report-form only per the
# never-gate-on-a-first-run rule).
axiom-carriers:            ; @python3 scripts/axiom-closure-census.py --summary
axiom-carriers-force:      ; @python3 scripts/axiom-closure-census.py --force --summary
axiom-census-selftest:     ; @python3 scripts/axiom-closure-census.py --self-test
genuine-closure-check:     ; @python3 scripts/axiom-closure-census.py --summary >/dev/null && python3 scripts/genuine-closure-check.py
genuine-closure-summary:   ; @python3 scripts/axiom-closure-census.py --summary >/dev/null && python3 scripts/genuine-closure-check.py --summary

rigor:
	@echo "── Physics rigor ──────────────────────────────────────────"
	@$(MAKE) --no-print-directory dimension-lint
	@$(MAKE) --no-print-directory measurement-hygiene
	@$(MAKE) --no-print-directory empirical-slack
	@$(MAKE) --no-print-directory falsifier-lint
	@echo ""
	@echo "── Honesty (new axes) ─────────────────────────────────────"
	@$(MAKE) --no-print-directory construction-tautology
	@$(MAKE) --no-print-directory kernel-trust
	@$(MAKE) --no-print-directory conjunct-independence
	@$(MAKE) --no-print-directory orphan-premise
	@$(MAKE) --no-print-directory phantom-enforcement
	@$(MAKE) --no-print-directory phantom-params
	@$(MAKE) --no-print-directory witness-census
	@$(MAKE) --no-print-directory unrealized-clause
	@$(MAKE) --no-print-directory warrant-empty

# Every new detector ships a planted-fraud fixture with BOTH positives and
# negative controls. An unvalidated detector is an unsupported claim, so this
# is the gate that protects the nine claims above.
# The gate must block unmet contracts and approve verified reads from the
# calling transcript. These fixtures also check unknown evidence and stats-only
# isolation; they never substitute HOME discovery for caller identity.
docs-gate-selftest:
	@python3 tests/test-briefing-dispatch.py

rigor-selftest:
	@fail=0; count=0; for s in detect-dimensional-inconsistency detect-measurement-hygiene \
	    detect-empirical-slack detect-unfalsifiable-prediction \
	    detect-construction-tautology detect-kernel-trust-extension \
	    detect-conjunct-dependence detect-orphan-premise \
	    detect-phantom-enforcement detect-unwitnessed-structure \
	    detect-unrealized-clause detect-warrant-empty; do \
	  count=$$((count + 1)); \
	  if python3 scripts/$$s.py --self-test >/dev/null 2>&1; then \
	    printf "  PASS  %s\n" "$$s"; \
	  else printf "  FAIL  %s\n" "$$s"; fail=1; fi; done; \
	  [ $$fail -eq 0 ] && echo "  All $$count rigor detectors pass their fixtures." || exit 1

# Opt-in gate. Reports red today by design — see docs/RIGOR-DETECTORS.md
# for the triage state of each family.
#
# s920 (design L7 side fix): every gate runs even when an earlier one is red.
# As five separate recipe lines, the dimensional gate's 16 pre-existing highs
# aborted the recipe, so measurement-hygiene, unfalsifiable, kernel-trust and
# phantom-enforcement never ran (or refreshed their reports) from
# rigor-gate-advisory. A `-` prefix on each line would run them all but make
# this strict gate always exit 0; collecting the status keeps it strict.
rigor-gate:
	@fail=0; \
	python3 scripts/detect-dimensional-inconsistency.py --gate --summary || fail=1; \
	python3 scripts/detect-measurement-hygiene.py --gate --summary || fail=1; \
	python3 scripts/detect-unfalsifiable-prediction.py --gate --summary || fail=1; \
	python3 scripts/detect-kernel-trust-extension.py --gate --summary || fail=1; \
	python3 scripts/detect-phantom-enforcement.py --gate --summary || fail=1; \
	exit $$fail

# Advisory form for INTEGRITY_CHECKS (prop-2026-08-04-002, approved): the
# rigor gates must be RUN by the lifecycle — "measured only when a human
# types the target" is how s787 found 88 undisclosed native_decide sites —
# but the dimensional gate carries 16 pre-existing high findings, so strict
# wiring would go red on day one. Advisory = every finding printed at every
# `make integrity`, exit always 0. Promote to strict by moving `rigor-gate`
# itself into INTEGRITY_CHECKS once the high queue is cleared.
# (kernel-trust-gate is wired STRICT — its queue was cleared in the s787
# disclosure arc and it has been green since; a regression should fail.)
rigor-gate-advisory:
	@$(MAKE) rigor-gate --no-print-directory || echo "  (rigor-gate ADVISORY: findings above do not fail integrity yet — clear the high queue, then wire strict)"
