#!/usr/bin/env python3
"""detect-unimported-modules.py — flag PhysProof/**/*.lean modules unreachable from PhysProof.lean.

WHY THIS EXISTS (session 850)
-----------------------------
`lakefile.toml` declares one `lean_lib` (`PhysProof`) whose only root is the
module `PhysProof` (= `PhysProof.lean`). `lake build` therefore compiles exactly
the transitive import closure of that root. A file under `PhysProof/` that no
reachable module imports is NEVER elaborated by a full build — so every
`assert_no_sorry` / `assert_pure_kernel` / `assert_axiom_carriers_confined`
guard inside it is a sentence, not a check. This class has now been sighted
three times (s789 "guards green because blind", s826 "guards measure proxies",
s847-849: `MatrixHorizontalLift.lean` carried eight `assert_pure_kernel` guards
that had never executed until s849 wired the file into the root). A lesson did
not hold twice; this detector is the tripwire.

WHAT IT MEASURES
----------------
  reachable(M)   := M ∈ transitive closure of `import PhysProof.*` lines starting
                    from PhysProof.lean
  unreachable    := {every PhysProof/**/*.lean module} \\ reachable
For each unreachable module it also reports how many guard commands and `sorry`
tokens the file carries (that is the blast radius: a guarded-but-unbuilt module
is the dangerous shape; a bare scratch module is noise).

The import scan is purely textual (`^import\\s+PhysProof\\.[\\w.]+`, anywhere in the
file — PhysProof files put a docstring block above their imports). Modules that
are imported by SOME reachable module but not by the root directly are fine
(that is normal layering) and are not reported. Nothing outside the PhysProof.*
namespace is followed.

Modes
-----
  (default)     report; exit 0 always
  --gate        exit 1 if any unreachable module is not in the reason-required
                allowlist `.unimported-modules-allowlist.json`
                (`{"allow": {"PhysProof.Foo.Bar": "reason"}}`)
  --json        machine-readable
  --self-test   planted fixture in a temp dir (positive + control) — an
                unvalidated detector is an unsupported claim

Report-form only on first run (house rule: a new detector's first run measures
the DETECTOR — audit hits against source before ever gating).
"""

from __future__ import annotations

import argparse
import json
import os
import re
import sys
import tempfile
from collections import deque
from pathlib import Path

PROJECT_ROOT = Path(__file__).resolve().parent.parent
IMPORT_RE = re.compile(r"^\s*import\s+(PhysProof(?:\.[\w']+)+)\s*$", re.M)
GUARD_RE = re.compile(r"^\s*(assert_no_sorry|assert_pure_kernel|assert_axiom_carriers_confined|"
                      r"assert_not_axiom|assert_not_vacuous|assert_axiom_cooccurrence_confined)\b", re.M)
SORRY_RE = re.compile(r"\bsorry\b")
ALLOWLIST = ".unimported-modules-allowlist.json"


def module_of(path: Path, root: Path) -> str:
    rel = path.relative_to(root).with_suffix("")
    return ".".join(rel.parts)


def path_of(module: str, root: Path) -> Path:
    return root / (module.replace(".", os.sep) + ".lean")


def scan(root: Path) -> dict:
    lib = root / "PhysProof"
    root_file = root / "PhysProof.lean"
    if not root_file.is_file():
        raise SystemExit(f"no root module at {root_file}")
    all_files = sorted(p for p in lib.rglob("*.lean") if p.is_file())
    all_modules = {module_of(p, root): p for p in all_files}

    def imports_of(p: Path) -> list[str]:
        try:
            txt = p.read_text(encoding="utf-8", errors="replace")
        except OSError:
            return []
        return IMPORT_RE.findall(txt)

    reachable: set[str] = set()
    q: deque[str] = deque()
    for m in imports_of(root_file):
        if m not in reachable:
            reachable.add(m)
            q.append(m)
    missing_targets: list[tuple[str, str]] = []  # (importer, missing module)
    while q:
        m = q.popleft()
        p = path_of(m, root)
        if not p.is_file():
            missing_targets.append(("?", m))
            continue
        for n in imports_of(p):
            if n not in reachable:
                if not path_of(n, root).is_file():
                    missing_targets.append((m, n))
                    continue
                reachable.add(n)
                q.append(n)

    unreachable = []
    for m, p in all_modules.items():
        if m in reachable:
            continue
        txt = p.read_text(encoding="utf-8", errors="replace")
        # strip line comments crudely for the sorry count (comments mention sorry a lot)
        code = "\n".join(l.split("--")[0] for l in txt.splitlines())
        unreachable.append({
            "module": m,
            "file": str(p.relative_to(root)),
            "guards": len(GUARD_RE.findall(txt)),
            "sorry_tokens": len(SORRY_RE.findall(code)),
            "lines": txt.count("\n") + 1,
        })
    unreachable.sort(key=lambda d: (-d["guards"], -d["sorry_tokens"], d["module"]))
    return {
        "root": str(root_file.relative_to(root)),
        "modules_total": len(all_modules),
        "reachable": len(reachable),
        "unreachable": unreachable,
        "dangling_imports": [{"importer": a, "module": b} for a, b in missing_targets],
    }


def load_allow(root: Path) -> dict[str, str]:
    p = root / ALLOWLIST
    if not p.is_file():
        return {}
    try:
        data = json.loads(p.read_text())
    except json.JSONDecodeError as e:
        raise SystemExit(f"{ALLOWLIST}: invalid JSON: {e}")
    allow = data.get("allow", {})
    for k, v in allow.items():
        if not isinstance(v, str) or not v.strip():
            raise SystemExit(f"{ALLOWLIST}: entry {k!r} needs a non-empty reason string")
    return allow


def self_test() -> int:
    with tempfile.TemporaryDirectory() as td:
        root = Path(td)
        (root / "PhysProof" / "A").mkdir(parents=True)
        (root / "PhysProof.lean").write_text("import PhysProof.A.Reach\nimport PhysProof.A.Chain\n")
        (root / "PhysProof" / "A" / "Reach.lean").write_text("/- doc -/\nimport Mathlib.Tactic\ntheorem x : True := trivial\n")
        (root / "PhysProof" / "A" / "Chain.lean").write_text("import PhysProof.A.Deep\n")
        (root / "PhysProof" / "A" / "Deep.lean").write_text("theorem d : True := trivial\nassert_no_sorry d\n")
        # POSITIVE: guarded module nobody imports
        (root / "PhysProof" / "A" / "Orphan.lean").write_text(
            "import Mathlib.Tactic\ntheorem o : True := trivial\nassert_pure_kernel o\nassert_no_sorry o\n-- sorry in a comment must not count\n")
        # POSITIVE: bare scratch, no guards
        (root / "PhysProof" / "A" / "Scratch.lean").write_text("theorem s : True := by sorry\n")
        r = scan(root)
        got = {d["module"]: d for d in r["unreachable"]}
        ok = True
        def check(cond, msg):
            nonlocal ok
            print(("  ok   " if cond else "  FAIL ") + msg)
            ok = ok and cond
        check(r["modules_total"] == 5, f"5 modules scanned (got {r['modules_total']})")
        check(r["reachable"] == 3, f"3 reachable via root+chain (got {r['reachable']})")
        check(set(got) == {"PhysProof.A.Orphan", "PhysProof.A.Scratch"}, f"exactly the two planted orphans flagged (got {sorted(got)})")
        check("PhysProof.A.Deep" not in got, "transitively-imported module NOT flagged (control)")
        check(got.get("PhysProof.A.Orphan", {}).get("guards") == 2, "guard count = 2 on the guarded orphan")
        check(got.get("PhysProof.A.Orphan", {}).get("sorry_tokens") == 0, "comment 'sorry' not counted")
        check(got.get("PhysProof.A.Scratch", {}).get("sorry_tokens") == 1, "code sorry counted on scratch")
        check(r["unreachable"][0]["module"] == "PhysProof.A.Orphan", "guarded module ranked first (blast radius)")
        print("SELF-TEST " + ("PASS" if ok else "FAIL"))
        return 0 if ok else 1


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--gate", action="store_true")
    ap.add_argument("--json", action="store_true")
    ap.add_argument("--self-test", action="store_true")
    ap.add_argument("--root", default=str(PROJECT_ROOT))
    a = ap.parse_args()
    if a.self_test:
        return self_test()
    root = Path(a.root)
    r = scan(root)
    allow = load_allow(root)
    for d in r["unreachable"]:
        d["allowlisted"] = d["module"] in allow
        if d["allowlisted"]:
            d["allow_reason"] = allow[d["module"]]
    new = [d for d in r["unreachable"] if not d["allowlisted"]]
    r["allowlisted"] = sum(1 for d in r["unreachable"] if d["allowlisted"])
    r["new"] = len(new)
    if a.json:
        print(json.dumps(r, indent=2))
    else:
        print(f"Un-imported modules: {r['modules_total']} modules under PhysProof/, "
              f"{r['reachable']} reachable from {r['root']}, "
              f"{len(r['unreachable'])} UNREACHABLE ({r['new']} new, {r['allowlisted']} allowlisted)")
        for d in r["unreachable"]:
            tag = "allow" if d["allowlisted"] else "NEW  "
            print(f"  [{tag}] {d['module']:<60} guards={d['guards']:<3} sorry={d['sorry_tokens']:<3} lines={d['lines']}"
                  + (f"  — {d['allow_reason']}" if d["allowlisted"] else ""))
        if r["dangling_imports"]:
            print(f"  dangling imports (importer -> missing module): {len(r['dangling_imports'])}")
            for x in r["dangling_imports"][:20]:
                print(f"    {x['importer']} -> {x['module']}")
        if r["unreachable"]:
            print("  A guarded UNREACHABLE module is a guard that has never run in a full build. "
                  "Wire it into PhysProof.lean (or its owning module), or allowlist with a reason.")
    if a.gate and new:
        print(f"GATE: {len(new)} un-imported module(s) not allowlisted", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
