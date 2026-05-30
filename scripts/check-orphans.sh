#!/bin/bash
# check-orphans.sh — fail if any PhysProof/ module is unreachable by `import` from PhysProof.lean.
#
# WHY: the `lean_lib PhysProof` target has no globs, so `lake build` compiles only the modules
# reachable from the root PhysProof.lean import graph. An *orphaned* module (imported by nothing)
# is therefore never compiled by CI: its `assert_no_sorry` / `#print axioms` footers never run, its
# declarations escape the root `#lint`, and regressions in it are invisible to `lake build`. This
# guard makes silent orphaning impossible — it enforces the stronger property than a lakefile glob
# would (glob = "compiled"; this = "imported, hence compiled AND linted AND footer-checked").
#
# Born from the 2026-05-29 orphan-integrity audit (META/orphaned-modules-audit-2026-05-29.md),
# which found 8 orphans incl. the flagship CPTTheorem and the YM-road AnalyticVector.
#
# Intentional standalone modules may be exempted in scripts/orphan-allowlist.txt (one module per
# line, `#` comments allowed). As of the audit, that file is empty — every module is wired.
#
# Usage:  bash scripts/check-orphans.sh    (or:  make orphan-check)
# Exit 0 if no non-allowlisted orphans; exit 1 (with a list + fix hint) otherwise.
set -euo pipefail
cd "$(dirname "$0")/.."
python3 - "scripts/orphan-allowlist.txt" <<'PY'
import os, re, sys

allow = set()
if len(sys.argv) > 1 and os.path.exists(sys.argv[1]):
    for line in open(sys.argv[1]):
        m = line.split("#", 1)[0].strip()
        if m:
            allow.add(m)

all_mods = set()
for dp, _, fn in os.walk("PhysProof"):
    for f in fn:
        if f.endswith(".lean"):
            all_mods.add(os.path.join(dp, f)[:-5].replace("/", "."))

def imports_of(path):
    out = []
    try:
        for line in open(path):
            m = re.match(r"\s*import\s+(PhysProof[\w.]*)", line)
            if m:
                out.append(m.group(1))
    except FileNotFoundError:
        pass
    return out

seen, stack = set(), ["PhysProof"]   # "PhysProof" is the root PhysProof.lean
while stack:
    mod = stack.pop()
    if mod in seen:
        continue
    seen.add(mod)
    path = "PhysProof.lean" if mod == "PhysProof" else mod.replace(".", "/") + ".lean"
    for imp in imports_of(path):
        if imp not in seen:
            stack.append(imp)

reachable = seen & all_mods
unreachable = all_mods - reachable
orphans = sorted(unreachable - allow)
allowed_present = sorted(unreachable & allow)

print(f"modules under PhysProof/: {len(all_mods)}")
print(f"reachable from root:      {len(reachable)}")
if allowed_present:
    print(f"allowlisted standalone ({len(allowed_present)}): " + ", ".join(allowed_present))

if orphans:
    print(f"\n✖ ORPHANED ({len(orphans)}) — unreachable from PhysProof.lean, so never built/linted by CI:")
    for o in orphans:
        print("   -", o)
    print("\nFix: add `import <Module>` to PhysProof.lean, or, if it is a deliberate standalone,")
    print("add it to scripts/orphan-allowlist.txt with a one-line reason.")
    sys.exit(1)

print("\n✓ no orphaned modules — every module is reachable from the root build.")
PY
