#!/usr/bin/env python3
"""Classify tracked root state without deleting or relocating research records."""
from __future__ import annotations
import argparse
import hashlib
import json
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
# Explicit allowlist: locks, process IDs, caches and local validation stamps.
# Historical logs, admissions and decision records are deliberately absent.
LOCAL = {
    ".auto-emit-state.json", ".build-clean-stamp", ".daemon-registry.json",
    ".emit-stats-done", ".last-build-emit", ".lean4checker-stamp",
    ".push-inverter.lock", ".sysmetrics.lock", ".file-confidence.prev-briefing.json",
    ".proof-kind-summary.prev.json", ".sorry-db.prev-briefing", ".trust-factors.prev.json",
}
CONFIG = {".build.yml", ".gitignore", ".gitleaks.toml", ".gitleaksignore", ".env.example"}
# These reports are derived, but their legacy paths are dashboard/lifecycle APIs.
# Keep them until each producer/consumer is migrated; receipts snapshot their bytes.
REPORTS = {
    ".allsets-quantification-report.json", ".audit-the-audits.json",
    ".axiom-closure-census.json", ".axiom-discharge-report.json", ".axiom-impact.json",
    ".blocker-reverify-report.json", ".briefing-section-manifest.json",
    ".build-deploy-report.md", ".calibration-delta.json", ".conclusion-defeq-report.json",
    ".conditional-form-report.json", ".conjunct-independence-report.json",
    ".construction-tautology-report.json", ".contagion-heatmap.json", ".contagion-report.txt",
    ".degenerate-witness-report.json", ".dimensional-consistency-report.json",
    ".directive-audit.json", ".edge-provenance-diff.json", ".effort-summary.json",
    ".emission-analytics.json", ".emission-compliance.json", ".empirical-slack-report.json",
    ".enrich-suspect-verify.json", ".enrich-untitled-audit.json", ".exfalso-vacuous-report.json",
    ".exposition-channel.json", ".genuine-closure-report.json", ".governance-state.json",
    ".graph-capacity.json", ".heartbeat-signals.json", ".hoisted-constant-report.json",
    ".honesty-self-test.json", ".insider-density-report.json", ".journal-quality.json",
    ".kernel-trust-report.json", ".lei-audit.json", ".measurement-hygiene-report.json",
    ".modesty-audit-report.json", ".module-header-report.json", ".module-import-graph.json",
    ".name-claim-report.json", ".name-existence-report.json", ".orphan-premise-report.json",
    ".paper-manifests.json", ".papers-coverage-audit.json", ".papers-render-audit.json",
    ".phantom-enforcement-report.json", ".play-retro.json", ".plg-confidence.json",
    ".priority-ranking.json", ".progress-observatory.json", ".proof-kind-summary.json",
    ".prose-restriction-report.json", ".retrospective.json", ".rigor-suite.json",
    ".sat-hardness.json", ".scope-creep.json", ".selftest-coverage.json",
    ".session-circle.svg", ".session-continuity.json", ".session-heatmap.svg",
    ".signature-drift.json", ".statement-validation.json", ".temporal-state.json",
    ".totalised-operator-axiom-report.json", ".triage-report.json", ".trust-factors.json",
    ".trust-weighted.json", ".unfalsifiable-prediction-report.json",
    ".unrealized-clause-report.json", ".unused-hypothesis-report.json",
    ".unwitnessed-structure-report.json", ".warrant-empty-report.json",
    ".witness-depth-report.json",
}


def classify(path):
    if path in LOCAL:
        return "local"
    if path in CONFIG:
        return "configuration"
    if path in REPORTS:
        return "report"
    if path.startswith(".") and "/" not in path:
        # Curated registries and mixed generated/authored databases are retained.
        # New unknown files never become disposable through a suffix heuristic.
        return "research-state"
    return "source"


def tracked(root=ROOT):
    return subprocess.check_output(["git", "ls-files", "-z"], cwd=root).decode().split("\0")[:-1]


def inventory(root=ROOT):
    return [{"path": p, "kind": classify(p),
             "sha256": hashlib.sha256((root / p).read_bytes()).hexdigest()
             if (root / p).is_file() else None}
            for p in tracked(root) if p.startswith(".") and "/" not in p]


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--check", action="store_true")
    args = ap.parse_args()
    rows = inventory()
    if args.check:
        bad = [r["path"] for r in rows if r["kind"] == "local"]
        print("Local state still tracked: " + ", ".join(bad) if bad else "State policy: no allowlisted local state tracked")
        return bool(bad)
    print(json.dumps({"schema_version": 1, "files": rows}, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
