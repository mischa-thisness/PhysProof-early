#!/usr/bin/env python3
"""Tests for scripts/owner-decisions.py (read-only owner decision page).

Run: python3 tests/test-owner-decisions.py
Covers the pending rule, the owner filter with negative controls, ordering,
rendering, and a smoke run on the real continuity records.
"""
import importlib.util
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SCRIPT = ROOT / "scripts" / "owner-decisions.py"
spec = importlib.util.spec_from_file_location("owner_decisions", SCRIPT)
od = importlib.util.module_from_spec(spec)
spec.loader.exec_module(od)

failures = []


def check(name, condition):
    if not condition:
        failures.append(name)
    print(("ok   " if condition else "FAIL ") + name)


def decision(ident, text, status="open", session="917", recorded="2026-10-06T00:00:00Z", **extra):
    base = {"decision_id": ident, "text": text, "status": status, "session_id": session,
            "recorded_at": recorded, "author": "Test"}
    base.update(extra)
    return base


owner_open = decision("d-owner", "Should the count change? This is Mischa's call.")
agent_open = decision("d-agent", "Does one graph inclusion establish the full domain?")
owner_answered = decision("d-done", "Mischa decides the licence header.", status="open",
                          effective_status="answered")
owner_conflict = decision("d-conflict", "The owner decision on the budget.", status="answered",
                          conflict=True, recorded="2026-10-04T00:00:00Z", session="915")
level3 = decision("d-l3", "Retire the axiom (level 3).", recorded="2026-10-05T00:00:00Z", session="916")
everything = [owner_open, agent_open, owner_answered, owner_conflict, level3]

# The pending rule: answered leaves the queue, a conflict stays in it.
check("answered decision is not pending", not od.is_pending(owner_answered))
check("conflict stays pending even when a status says answered", od.is_pending(owner_conflict))
check("open decision is pending", od.is_pending(agent_open))

# The owner filter, with negative controls.
check("text naming Mischa addresses the owner", od.addresses_owner(owner_open))
check("an agent question does not address the owner", not od.addresses_owner(agent_open))
check("'level 3' addresses the owner", od.addresses_owner(level3))
check("'ownership' alone does not match", not od.addresses_owner(decision("x", "Registry ownership of the path.")))

chosen = od.select(everything)
ids = [d["decision_id"] for d in chosen]
check("owner page lists exactly the pending owner items", set(ids) == {"d-owner", "d-conflict", "d-l3"})
check("owner page is oldest first", ids == ["d-conflict", "d-l3", "d-owner"])
check("--all lists every pending decision", len(od.select(everything, include_all=True)) == 4)

page = od.render(chosen, False, 4, "2026-11-12")
check("page numbers the items", "1. **d-conflict** (conflict;" in page and "3. **d-owner**" in page)
check("page states how many are pending and listed", "4 recorded decisions are pending; 3 are listed" in page)
check("page omits the agent question", "graph inclusion" not in page)
empty = od.render([], False, 2, "2026-11-12")
check("an empty page says nothing is listed and points to --all", "Nothing is listed" in empty and "--all" in empty)
long_text = od.one_line("word " * 400)
check("long text is cut to one line", len(long_text) <= 420 and "\n" not in long_text)

# Smoke run on the real records: read-only, exit 0, a header, and no writes.
before = subprocess.run(["git", "status", "--porcelain"], cwd=ROOT, capture_output=True, text=True).stdout
run = subprocess.run([sys.executable, str(SCRIPT), "--date", "2026-11-12"], cwd=ROOT,
                     capture_output=True, text=True)
after = subprocess.run(["git", "status", "--porcelain"], cwd=ROOT, capture_output=True, text=True).stdout
check("real run exits 0", run.returncode == 0)
check("real run prints the owner page header", run.stdout.startswith("# Decisions that wait on the owner"))
check("real run changes no file", before == after)
run_all = subprocess.run([sys.executable, str(SCRIPT), "--all", "--date", "2026-11-12"], cwd=ROOT,
                         capture_output=True, text=True)
check("--all lists at least as many items as the owner page",
      run_all.returncode == 0 and run_all.stdout.count("\n   ") >= run.stdout.count("\n   "))

print(f"\n{len(failures)} failure(s)")
sys.exit(1 if failures else 0)
