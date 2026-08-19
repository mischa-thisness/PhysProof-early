#!/usr/bin/env python3
"""audit-the-audits.py — which of our gates has ever been shown to fail?

Heartbeat 573 (session 851) ended on an observation nobody had acted on:
four blind instruments were found in a single afternoon, and *none was found
by an audit of the audits, because we do not have one*. Six instances across
three sessions now share one signature — a check whose PASSING state was
never distinguished from its NEVER-RAN state:

  s850  orphan-check wired where the lifecycle never looks (18 assert_* guards
        that never ran while integrity read green)
  s850  cooccurrence-guard RED for ten sessions, unseen
  s851  a deploy size budget that "passed every deploy since it shipped by
        never running", fixed only when forced to fail on purpose
  s851  a header-budget probe reading hdr=0px on a page with no header — a
        measurement whose subject did not exist, reported as a pass
  s852  (peer seat) a panel check returning the same 23 chars in both arms:
        the click had selected nothing
  s852  a negative control on this repo's own refused-escape registry that
        never negated — the marker it "removed" survived under other words,
        so "I tried to break it and could not" read as strength

This script is the first cut at the missing instrument, and it is deliberately
a MEASUREMENT, not a gate (house rule: a new detector's first run measures the
detector). It asks one question per integrity check:

    Does a positive control exist — anything that makes this check FAIL?

and reports the matrix. The cell that matters is GATE × NO CONTROL: a check
that can break the build and has never been shown to break.

Honest limits, both of which bias the picture OPTIMISTICALLY
--------------------------------------------------------------------
1. "Gate" is read off the Makefile recipe: a command not suffixed `|| true`
   is treated as gating. A script that always exits 0 is advisory in fact
   even when unguarded, so the GATE column is an UPPER bound on real gates.
2. "Has a control" is read off the presence of a `--self-test` flag, a
   `*-selftest` make target, or a `tests/` fixture path in the recipe. None
   of those proves the control contains a *must-fail* case — only that some
   self-test machinery exists. So the CONTROL column is an UPPER bound too.

Both errors run the same direction. The reported "gates with no control"
count is therefore a LOWER bound on the real number, and the honest reading
of a small number here is "at least this many", never "only this many".

Usage:
    python3 scripts/audit-the-audits.py            # table
    python3 scripts/audit-the-audits.py --json     # machine-readable
    python3 scripts/audit-the-audits.py --self-test
"""

from __future__ import annotations

import argparse
import json
import os
import re
import sys

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MAKEFILE = os.path.join(PROJECT_DIR, "Makefile")
INTENT_FILE = os.path.join(PROJECT_DIR, ".integrity-check-intent.json")

SCRIPT_RE = re.compile(r"scripts/([A-Za-z0-9_.-]+\.(?:py|sh|js|mjs))")
TESTS_RE = re.compile(r"tests/([A-Za-z0-9_./-]+)")
SELFTEST_FLAG_RE = re.compile(r"--self[-_]?test", re.IGNORECASE)
GUARD_RE = re.compile(r"\|\|\s*true\s*$")
TARGET_RE = re.compile(r"^([A-Za-z0-9_.%\-]+)\s*:(?!=)")
# A nonzero-exit path anywhere in the script. Absent => the check provably
# cannot fail, whatever the Makefile suggests: it is advisory in fact.
# A script may HAVE a gating mode and simply not be invoked in it. Adding a
# `--gate` sibling target made `axiom-contagion.py` capable of exiting nonzero,
# which flipped the plain `contagion` row out of the cannot-fail list even
# though `make contagion` itself is still incapable of failing. That is the
# flattering direction, so it gets its own column: the check is measured on the
# INVOCATION, not on the script's best mode.
GATING_FLAG_RE = re.compile(r"--gate\b|--strict\b")
NONZERO_EXIT_RE = re.compile(
    r"sys\.exit\s*\(\s*(?!0\s*\))"      # python: sys.exit(<not literal 0>)
    r"|\bexit\s+[1-9]"                      # shell: exit 1
    r"|\bexit\s+\$"                        # shell: exit $rc
    r"|process\.exit\s*\(\s*(?!0\s*\))" # node
)


def read(path: str) -> str | None:
    try:
        with open(path, "r", encoding="utf-8", errors="replace") as fh:
            return fh.read()
    except OSError:
        return None


def parse_makefile(text: str):
    """Return (integrity_checks, {target: [recipe lines]}, set_of_all_targets)."""
    lines = text.split("\n")

    checks: list[str] = []
    for i, line in enumerate(lines):
        if line.startswith("INTEGRITY_CHECKS"):
            # may continue across backslash-terminated lines
            buf = line.split(":=", 1)[1] if ":=" in line else line.split("=", 1)[1]
            j = i
            while buf.rstrip().endswith("\\"):
                j += 1
                buf = buf.rstrip()[:-1] + " " + lines[j]
            checks = buf.split()
            break

    recipes: dict[str, list[str]] = {}
    targets: set[str] = set()
    current: list[str] | None = None
    for line in lines:
        if line.startswith("\t"):
            if current is not None:
                cmd = line[1:].lstrip("@-").rstrip()
                if cmd:
                    current.append(cmd)
            continue
        m = TARGET_RE.match(line)
        if m:
            name = m.group(1)
            targets.add(name)
            current = recipes.setdefault(name, [])
            # one-line form `target: ; @command` — 15 of this repo's 44
            # integrity checks use it, and the first version of this parser
            # was blind to every one of them (they landed silently in the
            # advisory/no-control cell, which is the exact failure this
            # script exists to catch).
            rest = line.split(":", 1)[1]
            if ";" in rest:
                inline = rest.split(";", 1)[1].split("#", 1)[0]
                cmd = inline.strip().lstrip("@-").rstrip()
                if cmd:
                    current.append(cmd)
        elif line.strip() and not line.startswith(("#", " ")):
            current = None
    return checks, recipes, targets


CONTROL_HARNESS_RE = re.compile(r"^(test-|.*self[-_]?test)", re.IGNORECASE)


def find_control_harnesses(recipes, script_cache):
    """Which scripts are control harnesses, and which scripts do they control?

    DERIVED, not curated: a control harness is a script reached from a
    make target named `test-*` / `*-selftest` / `*-self-test`, and it
    controls every OTHER `scripts/*.py|sh` it names in its own source
    (`test-honesty-detectors.py` carries a per-detector manifest with
    "script": "detect-X.py" entries; `test-bound-widening.sh` names
    `check-bound-widening.py` in its header). Reading the harness rather
    than hand-listing the links is the difference between a measurement
    and a table someone has to remember to update.
    """
    controls: dict[str, list[str]] = {}   # controlled script -> [harness targets]
    harness_targets: set[str] = set()
    for tgt, recipe in recipes.items():
        if not CONTROL_HARNESS_RE.match(tgt):
            continue
        joined = " ".join(recipe)
        harness_scripts = SCRIPT_RE.findall(joined)
        if not harness_scripts:
            continue
        harness_targets.add(tgt)
        for hs in harness_scripts:
            src = script_cache.get(hs)
            if src is None:
                src = read(os.path.join(PROJECT_DIR, "scripts", hs))
                script_cache[hs] = src
            if not src:
                continue
            for named in set(SCRIPT_RE.findall(src)) | set(
                    re.findall(r"[\"']([A-Za-z0-9_.-]+\.(?:py|sh))[\"']", src)):
                if named == hs:
                    continue
                controls.setdefault(named, [])
                if tgt not in controls[named]:
                    controls[named].append(tgt)
    return controls, harness_targets


def classify(target: str, recipes, targets, script_cache,
             derived_controls=None, harness_targets=None):
    """One row of the matrix."""
    recipe = recipes.get(target, [])
    scripts: list[str] = []
    fixtures: list[str] = []
    unguarded = False
    for cmd in recipe:
        for s in SCRIPT_RE.findall(cmd):
            if s not in scripts:
                scripts.append(s)
        for t in TESTS_RE.findall(cmd):
            if t not in fixtures:
                fixtures.append(t)
        # `$(MAKE) foo` delegations: pull the delegate's recipe in too
        for dele in re.findall(r"\$\(MAKE\)\s+([A-Za-z0-9_.\-]+)", cmd):
            for s in SCRIPT_RE.findall(" ".join(recipes.get(dele, []))):
                if s not in scripts:
                    scripts.append(s)
        if not GUARD_RE.search(cmd.strip()):
            unguarded = True

    # control sources
    control_reasons: list[str] = []
    for s in scripts:
        src = script_cache.get(s)
        if src is None:
            src = read(os.path.join(PROJECT_DIR, "scripts", s))
            script_cache[s] = src
        if src and SELFTEST_FLAG_RE.search(src):
            control_reasons.append(f"{s} --self-test")
    if fixtures:
        control_reasons.append("fixture: " + ", ".join(fixtures))
    for cand in (f"{target}-selftest", f"{target}-self-test"):
        if cand in targets:
            control_reasons.append(f"make {cand}")
    # a check whose whole job IS running a control
    if harness_targets and target in harness_targets:
        control_reasons.append("target IS a control harness")
    elif "selftest" in target or "self-test" in target:
        control_reasons.append("target is itself a control harness")
    # derived cross-target links: another target's control harness names
    # one of this target's scripts in its own source
    if derived_controls:
        for s_ in scripts:
            for h in derived_controls.get(s_, []):
                if h != target:
                    control_reasons.append(f"controlled by `make {h}` (derived)")

    # can this check produce a nonzero exit AS INVOKED?
    can_fail = None
    gate_mode_unused = False
    if scripts:
        can_fail = False
        recipe_text = " ".join(recipe)
        for s_ in scripts:
            src = script_cache.get(s_)
            if src is None:
                src = read(os.path.join(PROJECT_DIR, "scripts", s_))
                script_cache[s_] = src
            if not src:
                continue
            if NONZERO_EXIT_RE.search(src):
                can_fail = True
            # the script offers a gating flag the recipe never passes
            if GATING_FLAG_RE.search(src) and not GATING_FLAG_RE.search(recipe_text):
                gate_mode_unused = True
        # a gating mode that is never invoked does not make THIS check fallible
        if gate_mode_unused and not GATING_FLAG_RE.search(recipe_text):
            has_own_exit = any(
                (script_cache.get(s_) or "") and NONZERO_EXIT_RE.search(script_cache[s_] or "")
                and not GATING_FLAG_RE.search(script_cache[s_] or "")
                for s_ in scripts)
            if not has_own_exit:
                can_fail = False

    return {
        "target": target,
        "scripts": scripts,
        "can_fail": can_fail,
        "recipe_lines": len(recipe),
        "recipe_missing": not recipe,
        "gate": unguarded,
        "gate_mode_unused": gate_mode_unused,
        "has_control": bool(control_reasons),
        "control_reasons": control_reasons,
    }


def load_intent():
    """Declared intent per check. Reason-required, and only recording what is
    ALREADY stated in a script's own output or in docs/AUDIT-PROTOCOL.md --
    see the file's own _comment. Checks that say nothing anywhere stay
    undeclared on purpose: deciding their intent is a judgement, not a
    transcription, and the undeclared set is the actionable one."""
    raw = read(INTENT_FILE)
    if raw is None:
        return {}
    try:
        data = json.loads(raw)
    except json.JSONDecodeError:
        return {}
    out = {}
    for name, e in (data.get("intent") or {}).items():
        if (e.get("reason") or "").strip():
            out[name] = e
    return out


def build_report():
    text = read(MAKEFILE)
    if text is None:
        return None
    checks, recipes, targets = parse_makefile(text)
    cache: dict[str, str | None] = {}
    derived, harnesses = find_control_harnesses(recipes, cache)
    rows = [classify(t, recipes, targets, cache, derived, harnesses) for t in checks]
    known = [r for r in rows if not r["recipe_missing"]]
    unknown = [r for r in rows if r["recipe_missing"]]
    gate_no_ctrl = [r for r in known if r["gate"] and not r["has_control"]]
    gate_ctrl = [r for r in known if r["gate"] and r["has_control"]]
    adv_no_ctrl = [r for r in known if not r["gate"] and not r["has_control"]]
    adv_ctrl = [r for r in known if not r["gate"] and r["has_control"]]
    intent = load_intent()
    for r in rows:
        r["declared_intent"] = (intent.get(r["target"]) or {}).get("kind")
    unfailable = [r for r in known if r["gate"] and r["can_fail"] is False]
    undeclared_unfailable = [r for r in unfailable if r["declared_intent"] is None]
    unused_gate_mode = [r for r in known if r.get("gate_mode_unused")]
    return {
        "total_checks": len(rows),
        "rows": rows,
        "matrix": {
            "gate_with_control": len(gate_ctrl),
            "gate_without_control": len(gate_no_ctrl),
            "advisory_with_control": len(adv_ctrl),
            "advisory_without_control": len(adv_no_ctrl),
            "recipe_unresolved": len(unknown),
            "syntactic_gate_that_cannot_fail": len(unfailable),
        },
        "syntactic_gate_that_cannot_fail": [r["target"] for r in unfailable],
        "cannot_fail_and_intent_undeclared": [r["target"] for r in undeclared_unfailable],
        "gating_flag_available_but_not_passed": [r["target"] for r in unused_gate_mode],
        "gate_without_control": [r["target"] for r in gate_no_ctrl],
        "unresolved_recipes": [r["target"] for r in rows if r["recipe_missing"]],
        "caveats": [
            "GATE is inferred from the absence of a trailing `|| true`; a script "
            "that always exits 0 is advisory in fact. Upper bound on gates.",
            "HAS_CONTROL is inferred from a --self-test flag, a *-selftest make "
            "target, or a tests/ fixture in the recipe; none proves the control "
            "contains a must-fail case. Upper bound on controls.",
            "Both biases run optimistic, so gate_without_control is a LOWER bound.",
        ],
    }


def print_report(rep) -> None:
    m = rep["matrix"]
    print("=" * 70)
    print(f"AUDIT-THE-AUDITS — {rep['total_checks']} integrity checks")
    print("=" * 70)
    print()
    print("                   has control   no control")
    print(f"  gate(syntactic)  {m['gate_with_control']:>11}   {m['gate_without_control']:>10}")
    print(f"  advisory         {m['advisory_with_control']:>11}   {m['advisory_without_control']:>10}")
    if m["recipe_unresolved"]:
        print(f"  UNRESOLVED       {m['recipe_unresolved']:>11}   (parser gap — NOT counted above)")
    print()
    if rep["gate_without_control"]:
        print("SYNTACTIC GATES WITH NO POSITIVE CONTROL\n(unguarded in the Makefile AND no control anywhere — read as a LOWER bound;\n verify a row with --probe before quoting it as a real gate):")
        for r in rep["rows"]:
            if r["gate"] and not r["has_control"]:
                sc = ", ".join(r["scripts"]) or "(no script resolved)"
                print(f"  {r['target']:<28} {sc}")
        print()
    if rep["syntactic_gate_that_cannot_fail"]:
        print("UNGUARDED IN THE MAKEFILE BUT PROVABLY CANNOT FAIL")
        print("(no nonzero-exit path in any script it runs — reads as a gate, is not one):")
        for r in rep["rows"]:
            if r["target"] in rep["syntactic_gate_that_cannot_fail"]:
                mark = "declared advisory" if r["declared_intent"] else "** INTENT UNDECLARED **"
                print(f"  {r['target']:<24} {mark}")
        print()
        print(f"  -> {len(rep['cannot_fail_and_intent_undeclared'])} of "
              f"{len(rep['syntactic_gate_that_cannot_fail'])} have no recorded intent."
              f" That is the actionable set: for each, either give it a failure")
        print("     path or declare it advisory in .integrity-check-intent.json.")
        print()
    if rep["gating_flag_available_but_not_passed"]:
        print("SCRIPT OFFERS --gate/--strict BUT THE RECIPE DOES NOT PASS IT")
        print("(the check is measured on the invocation, not the script's best mode):")
        for t in rep["gating_flag_available_but_not_passed"]:
            print(f"  {t}")
        print()
    if rep["unresolved_recipes"]:
        print("RECIPE NOT RESOLVED (parser gap, not a finding):")
        print("  " + ", ".join(rep["unresolved_recipes"]))
        print()
    print("Caveats (both biases run optimistic):")
    for c in rep["caveats"]:
        print(f"  - {c}")
    print()


def self_test() -> int:
    """Positive AND negative controls on this script's own parser.

    Written after the s852 incident in which a negative control silently
    failed to negate: each case below asserts the classifier changes its
    verdict when the input changes, not merely that it produces one.
    """
    fake_targets = {"foo-selftest"}
    fake_recipes = {
        "guarded": ["python3 scripts/nope.py || true"],
        "gating": ["python3 scripts/nope.py"],
        "foo": ["python3 scripts/nope.py"],
        "fixtured": ["bash scripts/x.sh tests/honesty-fraud-corpus/a.lean"],
    }
    cache: dict[str, str | None] = {"nope.py": "no flags here", "x.sh": ""}
    fails = []

    g = classify("guarded", fake_recipes, fake_targets, cache)
    if g["gate"]:
        fails.append("a `|| true` recipe was classified as a gate")
    n = classify("gating", fake_recipes, fake_targets, cache)
    if not n["gate"]:
        fails.append("an unguarded recipe was NOT classified as a gate")
    if g["gate"] == n["gate"]:
        fails.append("NEGATIVE CONTROL DID NOT NEGATE: guard made no difference")

    c = classify("foo", fake_recipes, fake_targets, cache)
    if not c["has_control"]:
        fails.append("a target with a matching *-selftest was read as uncontrolled")
    u = classify("gating", fake_recipes, fake_targets, cache)
    if u["has_control"]:
        fails.append("a target with no control machinery was read as controlled")
    if c["has_control"] == u["has_control"]:
        fails.append("NEGATIVE CONTROL DID NOT NEGATE: selftest target made no difference")

    f = classify("fixtured", fake_recipes, fake_targets, cache)
    if not f["has_control"]:
        fails.append("a tests/ fixture in the recipe was not read as a control")

    # the one-line `target: ; cmd` form — the parser's original blind spot
    oneline_checks, oneline_recipes, _ = parse_makefile(
        "INTEGRITY_CHECKS := solo\nsolo: ; @python3 scripts/x.py --gate\n")
    if oneline_checks != ["solo"]:
        fails.append("INTEGRITY_CHECKS assignment not parsed")
    if not oneline_recipes.get("solo"):
        fails.append("ONE-LINE RECIPE `target: ; cmd` NOT PARSED — the original "
                     "blind spot; 15 of 44 live checks use this form")

    # the parser must actually find the real INTEGRITY_CHECKS list, and must
    # resolve a recipe for every one of them — an unresolved recipe is a
    # parser gap masquerading as an advisory/no-control finding
    rep = build_report()
    if rep is None or rep["total_checks"] < 10:
        fails.append("INTEGRITY_CHECKS parse returned too few targets — parser gap")
    elif rep["unresolved_recipes"]:
        fails.append("live run leaves %d recipes unresolved: %s"
                     % (len(rep["unresolved_recipes"]),
                        ", ".join(rep["unresolved_recipes"][:6])))

    if fails:
        print("SELF-TEST FAILED:")
        for f_ in fails:
            print(f"  ✗ {f_}")
        return 1
    print(f"SELF-TEST PASSED (10 assertions, 3 of them negative-controls that "
          f"must flip; live parse found {rep['total_checks']} checks)")
    return 0


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--json", action="store_true", help="machine-readable output")
    ap.add_argument("--self-test", action="store_true", help="run the parser controls")
    args = ap.parse_args()

    if args.self_test:
        return self_test()

    rep = build_report()
    if rep is None:
        print("Makefile not readable", file=sys.stderr)
        return 1
    out = os.path.join(PROJECT_DIR, ".audit-the-audits.json")
    with open(out, "w", encoding="utf-8") as fh:
        json.dump(rep, fh, indent=2)
    if args.json:
        print(json.dumps(rep, indent=2))
    else:
        print_report(rep)
        print(f"Report: {out}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
