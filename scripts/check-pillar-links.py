#!/usr/bin/env python3
"""check-pillar-links.py — reconcile the dashboard's PILLAR_LINKS surfacing set
against docs/pillar-criteria.json scope_paths.

The node-inspect panel surfaces a pillar-paper link when a node's file matches a
pillar's `prefixes` (defined in dashboard/src/html/shell.js as PILLAR_LINKS).
That set is INTENTIONALLY distinct from docs/pillar-criteria.json `scope_paths`
(the release-audit scope consumed by scripts/release-audit.py): the panel exists
to point a reader at the right paper, the criteria file exists to bound a release
audit. They legitimately diverge — but unmanaged drift between them is a smell.

This script is a drift ALARM, not a merge enforcer. For each pillar present in
both, it checks that every UI prefix reconciles with a criteria scope_path
(modulo the leading `PhysProof/`), allowing a documented set of intentional
UI-only additions. Unrecognised drift is reported; with --gate it exits 1.

Usage:
    python3 scripts/check-pillar-links.py            # advisory report (exit 0)
    python3 scripts/check-pillar-links.py --gate     # exit 1 on unexpected drift
"""
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
# Session 789: the graph client was extracted from shell.js into client-app.js
# on 2026-07-29, taking PILLAR_LINKS with it. graph-audit.py was repaired for
# this at the time (see its header note); THIS script was missed and had been
# exiting 1 with "FATAL: could not locate ..." ever since — a drift alarm that
# ran zero checks. Read BOTH files and concatenate, so a future re-merge or
# second extraction keeps the check alive either way.
SHELL = ROOT / "dashboard" / "src" / "html" / "shell.js"
CLIENT_APP = ROOT / "dashboard" / "src" / "html" / "client-app.js"
CRITERIA = ROOT / "docs" / "pillar-criteria.json"


def _read_text(path: Path) -> str:
    try:
        return path.read_text()
    except FileNotFoundError:
        return ""


def ui_source() -> str:
    """Concatenated dashboard client source that may carry PILLAR_LINKS."""
    return _read_text(CLIENT_APP) + "\n" + _read_text(SHELL)

# UI pillar id -> pillar-criteria.json key (None = no criteria entry by design).
PILLAR_MAP = {
    "yang-mills": "yang-mills",
    "bootstrap": "bootstrap",
    "gup": "gup",
    "riemann": "riemann",
    "signed-riesz": None,   # theorem-short, deliberately has no pillar entry
}

# UI prefixes that intentionally do NOT appear in criteria scope_paths.
# Each is a deliberate surfacing choice; document the reason when adding one.
ALLOWED_UI_ONLY = {
    "yang-mills": {"Axioms/MathLibDebt"},                       # Clay axiom lives inline here
    "bootstrap": {                                              # boundary / bridge modules
        "Targets/SpectralGapUndecidability",
        "Foundations/Metatheory/Soundness",
        "Foundations/ComputableAnalysis/NeuralGapDetection",
        "Physics/Quantum/BellTheorem",
    },
    "gup": {"Algebra/LieGroup/SOConnectivity"},                 # SO connectivity feeds GUT
    "riemann": {                                                # spectral stack the bridge reuses
        "Analysis/UnboundedOperator/",
        "Analysis/PVMIntegration",
        "Axioms/MathLibDebt",
    },
    "signed-riesz": {"Analysis/Measure/SignedRiesz"},
}


def extract_pillar_links(text: str):
    """Pull {id -> [prefixes]} out of the PILLAR_LINKS array in the client source."""
    m = re.search(r"var PILLAR_LINKS = \[(.*?)\n\];", text, re.DOTALL)
    if not m:
        raise SystemExit(
            "FATAL: could not locate `var PILLAR_LINKS = [...]` in "
            "client-app.js or shell.js — if the array moved again, add its new "
            "home to ui_source()."
        )
    block = m.group(1)
    out = {}
    # Each entry: { id: 'x', ... prefixes: ['a', 'b', ...] }
    for entry in re.finditer(
        r"id:\s*'([^']+)'.*?prefixes:\s*\[([^\]]*)\]", block, re.DOTALL
    ):
        pid = entry.group(1)
        prefixes = re.findall(r"'([^']+)'", entry.group(2))
        out[pid] = prefixes
    return out


def norm(path: str) -> str:
    p = path[len("PhysProof/"):] if path.startswith("PhysProof/") else path
    return p.rstrip("/")


def reconciles(ui_prefix: str, scope_norm) -> bool:
    u = norm(ui_prefix)
    for s in scope_norm:
        if u == s or u.startswith(s) or s.startswith(u):
            return True
    return False


def main() -> int:
    gate = "--gate" in sys.argv
    ui = extract_pillar_links(ui_source())
    criteria = json.loads(CRITERIA.read_text()).get("pillars", {})

    problems = []
    print("Pillar-link reconciliation (UI PILLAR_LINKS  vs  pillar-criteria.json)\n")
    for pid, prefixes in ui.items():
        ckey = PILLAR_MAP.get(pid, "?")
        if ckey == "?":
            problems.append(f"[{pid}] UI pillar has no entry in PILLAR_MAP — add a mapping (or None).")
            continue
        if ckey is None:
            print(f"  {pid}: no criteria entry by design (theorem-short) — {len(prefixes)} prefix(es) OK")
            continue
        scope = criteria.get(ckey, {}).get("scope_paths", [])
        scope_norm = [norm(s) for s in scope]
        allowed = ALLOWED_UI_ONLY.get(pid, set())
        unrec = []
        for pre in prefixes:
            if reconciles(pre, scope_norm):
                continue
            if pre in allowed:
                continue
            unrec.append(pre)
        status = "OK" if not unrec else "DRIFT"
        print(f"  {pid}: {len(prefixes)} UI prefix(es), {len(scope)} criteria scope_path(s) — {status}")
        for u in unrec:
            print(f"      ! unrecognised UI prefix (not in criteria, not allow-listed): {u}")
            problems.append(f"[{pid}] unrecognised UI prefix: {u}")

    print()
    if problems:
        print(f"{len(problems)} reconciliation issue(s).")
        if gate:
            print("FAIL (--gate): resolve drift, or add the prefix to ALLOWED_UI_ONLY with a reason.")
            return 1
        print("(advisory — run with --gate to enforce)")
        return 0
    print("All pillar links reconcile with criteria (or are documented UI-only). ✓")
    return 0


if __name__ == "__main__":
    sys.exit(main())
