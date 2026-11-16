#!/bin/bash
# validate-patch.sh — check the proposed (unapplied) tautology-audit patch without touching the
# checkout. Usage: validate-patch.sh <checkout root> [<work dir>]
#
# Copies scripts/ and tests/ of the checkout into a temp work dir (four copies), applies the
# patches in this directory with GNU patch to the copies only, links the checkout's
# PhysProof/ read-only, then reports:
#   1. base vs patched detector summary and exit code on the live tree, and the findings diff;
#   2. each patch hunk alone (ablation) on the live tree;
#   3. the full honesty self-test (scripts/test-honesty-detectors.py) on base+fixtures and on
#      patched+fixtures, and on the patched detector with the ORIGINAL corpus;
#   4. a guard mutant (EQN_ARM_RE without the [^|] guard) on the extended corpus.
# The checkout is only read. Output goes to stdout.
set -uo pipefail
ROOT="$(cd "${1:?checkout root}" && pwd)"
HERE="$(cd "$(dirname "$0")" && pwd)"
WORK="${2:-$(mktemp -d)}"
mkdir -p "$WORK"
echo "checkout: $ROOT ($(git -C "$ROOT" rev-parse HEAD 2>/dev/null))"
echo "work dir: $WORK"

mk() {  # mk <name>: fresh copy of scripts/ and tests/ with PhysProof linked
    rm -rf "$WORK/$1"; mkdir -p "$WORK/$1"
    cp -r "$ROOT/scripts" "$ROOT/tests" "$WORK/$1/"
    ln -s "$ROOT/PhysProof" "$WORK/$1/PhysProof"
    [ -e "$ROOT/.sorry-db" ] && ln -s "$ROOT/.sorry-db" "$WORK/$1/.sorry-db"
    true
}
apply() {  # apply <name> <patch>: GNU patch, relative to the copy only (never the checkout)
    (cd "$WORK/$1" && patch -p1 -s --no-backup-if-mismatch < "$2") \
        || { echo "PATCH FAILED: $2 on $1"; exit 3; }
}
summary() {  # summary <name> [args...]
    local n="$1"; shift
    (cd "$WORK/$n" && python3 scripts/tautology-audit.py --summary "$@"; echo "  exit=$?")
}
highs() {  # highs <name>
    (cd "$WORK/$1" && python3 scripts/tautology-audit.py --json | python3 -c '
import json,sys
d=json.load(sys.stdin)
print("  by_severity", d["by_severity"], "by_pattern", d["by_pattern"])
for f in d["findings"]:
    if f["severity"] in ("high","critical"):
        print("  HIGH", f["file"]+":"+str(f["line"]), f["decl_name"], "--", f["detail"])')
}

mk base
mk patched;  apply patched "$HERE/tautology-audit.patch"; apply patched "$HERE/honesty-fixtures.patch"
mk basefix;  apply basefix "$HERE/honesty-fixtures.patch"
mk patchonly; apply patchonly "$HERE/tautology-audit.patch"

echo; echo "== 1. live tree: base detector"; summary base; highs base
echo; echo "== 1. live tree: patched detector"; summary patched; highs patched
echo; echo "== 1. findings diff (base minus patched / patched minus base)"
(cd "$WORK/base" && python3 scripts/tautology-audit.py --json) > "$WORK/base.json"
(cd "$WORK/patched" && python3 scripts/tautology-audit.py --json) > "$WORK/patched.json"
python3 - "$WORK/base.json" "$WORK/patched.json" <<'EOF'
import json, sys
k = lambda f: (f["file"], f["line"], f["decl_name"], f["pattern"], f["severity"])
a = {k(f) for f in json.load(open(sys.argv[1]))["findings"]}
b = {k(f) for f in json.load(open(sys.argv[2]))["findings"]}
print("  removed by patch:", len(a - b)); [print("   -", x) for x in sorted(a - b)]
print("  added by patch:", len(b - a)); [print("   +", x) for x in sorted(b - a)]
EOF

echo; echo "== 2. ablation: each hunk alone on the live tree"
python3 - "$WORK" <<'EOF'
import os, sys, shutil
W = sys.argv[1]
base = open(f"{W}/base/scripts/tautology-audit.py").read()
pat = open(f"{W}/patched/scripts/tautology-audit.py").read()
a0 = base.index("    # Check if conclusion is essentially identical")
a1 = base.index("                return True, f\"conclusion conjuncts")
b0 = pat.index("    # Check if conclusion is essentially identical")
b1 = pat.index("                return True, f\"conclusion conjuncts")
variants = {
    "case-fold hunk only": base[:a0] + pat[b0:b1] + base[a1:],
    "signature-stop hunk only": pat[:b0] + base[a0:a1] + pat[b1:],
    "mutant: EQN_ARM_RE without [^|] guard": pat.replace(
        'EQN_ARM_RE = re.compile(r"^\\s*\\|[^|]*=>")', 'EQN_ARM_RE = re.compile(r"^\\s*\\|")'),
}
assert variants["mutant: EQN_ARM_RE without [^|] guard"] != pat
for i, (name, src) in enumerate(variants.items()):
    d = f"{W}/variant{i}"
    shutil.rmtree(d, ignore_errors=True)
    os.makedirs(f"{d}/scripts")
    shutil.copy(f"{W}/base/scripts/_lean_decl_re.py", f"{d}/scripts/")
    open(f"{d}/scripts/tautology-audit.py", "w").write(src)
    os.symlink(os.path.realpath(f"{W}/base/PhysProof"), f"{d}/PhysProof")
    open(f"{W}/variant{i}.name", "w").write(name)
EOF
for i in 0 1 2; do
    echo "  -- $(cat "$WORK/variant$i.name")"; highs "variant$i"
done

echo; echo "== 3. honesty self-test (all detectors; the harness only fails on manifest names)"
for n in base basefix patched patchonly; do
    (cd "$WORK/$n" && timeout 900 python3 scripts/test-honesty-detectors.py --quiet; echo "  $n: harness exit=$?"
     python3 -c '
import json; d=json.load(open(".honesty-self-test.json"))
print("    all_pass", d["all_pass"], d["detectors_passed"], "/", d["detectors_total"])
for c in d["cases"]:
    if c["detector"] == "tautology" or not c["passed"]:
        print("    ", c["detector"], "passed=", c["passed"], "missing_positive=", c.get("missing_positive"),
              "false_positive=", c.get("false_positive"))')
done
echo "  (base = unpatched detector, original corpus; basefix = unpatched detector + proposed"
echo "   fixtures; patched = both patches; patchonly = patched detector, original corpus)"

echo; echo "== 4. extended corpus, per variant (names the manifest pins)"
for n in basefix patched variant0 variant1 variant2; do
    label="$n"; [ -f "$WORK/$n.name" ] && label="$(cat "$WORK/$n.name")"
    python3 "$WORK/$n/scripts/tautology-audit.py" --root "$WORK/patched/tests/honesty-fraud-corpus" --json \
      | python3 -c '
import json, sys
n = {f["decl_name"] for f in json.load(sys.stdin)["findings"]}
pos = ["fraud_def_rfl", "fraud_tautology_restates", "fraud_trivial_existence",
       "fraud_placeholder_dep", "fraud_abs_restates"]
neg = ["clean_real_arith", "clean_modus_ponens", "clean_case_distinct_threshold",
       "clean_equation_arms"]
print("  " + sys.argv[1] + ": missing_positive", [p for p in pos if p not in n],
      "false_positive", [q for q in neg if q in n])' "$label"
done

# The audit pipelines above can exit 1 on findings (that is their convention), so the exit
# status of this script is not a verdict. Read the report.
exit 0
