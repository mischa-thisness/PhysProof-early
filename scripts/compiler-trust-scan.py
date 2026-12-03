#!/usr/bin/env python3
"""compiler-trust-scan.py — the escape sites that bypass `#print axioms`.

`@[csimp]`, `@[implemented_by]` and `@[extern]` replace a definition's
COMPILED implementation. `native_decide` runs the compiled code, so a proof
closed that way trusts the replacement rather than the kernel — and the
substitution does not show up in `#print axioms`
(https://github.com/leanprover/lean4/issues/7463). These are the sites where
"machine-checked" stops meaning "kernel-checked".

The native result itself DOES appear in the axiom closure: Lean 4.36 uses
generated per-use `<declaration>._native.<tactic>.ax...` axioms; older Lean
used `Lean.ofReduceBool`. This scanner's `native_decide_uses` is a lexical
count of that spelling only, as a tactic call: comments (nested), strings, raw
strings, char literals and `Name` literals are excluded by the same single-pass
lexer `detect-kernel-trust-extension.py` uses. The companion `detect-kernel-trust-extension.py`
covers `decide +native`, `bv_decide` and generated-axiom references. Neither
source scan establishes a theorem's compiled transitive axiom dependencies.
The authoritative count is the environment's: the generated `_native` axioms
in `.axiom-closure-census.json`, whose table-free cross-check also audits
the per-declaration closures.

Why this replaced the shell version (session 853)
-------------------------------------------------
`csimp-scan.sh` was wrong in both directions simultaneously, and could not
fail, so nobody reconciled it:

* It grepped RAW source, so every docstring that *mentions* `@[csimp]` or
  `@[implemented_by]` counted as an escape site. Four or five of the "5
  compiler-trust declarations" the briefing reported were prose — including
  `VExpr.lean:57`, a sentence about validating a `@[csimp]` lemma, and four
  lines of `Interpreter.lean` explaining what `@[implemented_by]` does.
* It matched only the `@[implemented_by ...]` attribute-block syntax, so it
  could not see the two REAL escape sites in the tree, which use the
  standalone form:

      attribute [implemented_by bfRunImplFast]        bfRun
      attribute [implemented_by bfRunOnInputImplFast] bfRunOnInput

  Those two are exactly the sites `docs/RIGOR-DETECTORS.md` names as the
  undisclosed second link in the trust chain: every `native_decide` in the
  ItFromBit subtree evaluates `bfRunImplFast`, a hand-written ByteArray
  reimplementation, not `bfRun`, the interpreter the theorems are about.
  `@[implemented_by]` carries no proof obligation (`@[csimp]` would), and no
  theorem anywhere establishes that the two agree.

The script's own header still read "This check is preemptive — PhysProof
currently has no @[csimp] declarations."

What this does
--------------
Comments and docstrings are blanked before scanning (position-preserving), and
both attribute syntaxes are recognised. `--gate` fires on any escape site not
carried by a reason-required entry in `.compiler-trust-registry.json`, so the
known-and-disclosed ones stay green and a NEW one turns the suite red.

The vendored Lean-QuantumInfo libraries (source roots from
scripts/_lean_sources.py) are compiled into the same package, so they are
scanned too and reported in a separate "vendored" bucket. The gate covers
them: a vendored escape site needs a registry entry like any other.

Usage:
    python3 scripts/compiler-trust-scan.py            # full report
    python3 scripts/compiler-trust-scan.py --summary  # one line
    python3 scripts/compiler-trust-scan.py --json
    python3 scripts/compiler-trust-scan.py --gate     # exit 1 on an unregistered site
    python3 scripts/compiler-trust-scan.py --self-test
"""

from __future__ import annotations

import argparse
import json
import os
import re
import sys

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LEAN_DIR = os.path.join(PROJECT_DIR, "PhysProof")


def _load_lean_sources():
    import importlib.util
    spec = importlib.util.spec_from_file_location(
        "_lean_sources", os.path.join(os.path.dirname(os.path.abspath(__file__)), "_lean_sources.py"))
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


VENDORED_DIRS = [os.path.join(PROJECT_DIR, *d.split("/"))
                 for d in _load_lean_sources().vendored_dirs()]
REGISTRY = os.path.join(PROJECT_DIR, ".compiler-trust-registry.json")

# Both syntaxes. `@[attr ...]` on a declaration, and the standalone
# `attribute [attr ...] name` form — the second is the one the shell version
# could not see, and the only one the live tree actually uses.
ATTR_INLINE_RE = re.compile(r"@\[\s*([a-zA-Z_]+)[^\]]*\]")
# `[ \t]*`, NOT `\s*`: `\s` includes newlines, so with MULTILINE the match
# could start at the ^ of a PRECEDING blank line and consume the newline,
# putting m.start() one line early. s853 caught this on the live tree —
# Interpreter.lean:459 was reported as 458 while its neighbour at 460 was
# right, which is the off-by-one signature of a leading `\s*`.
ATTR_STANDALONE_RE = re.compile(r"^[ \t]*attribute\s*\[\s*([a-zA-Z_]+)[^\]]*\]", re.MULTILINE)
TRUST_ATTRS = {"csimp", "implemented_by", "extern"}
# A tactic call, not a `Name` literal (`` `native_decide ``) or a dotted
# generated-axiom name; string literals are blanked before this runs. Until
# 2026-11-09 this was a bare word match, which counted three Name literals and
# one string literal in PhysProof/Util and reported 38 where the environment
# had 34 generated axioms.
NATIVE_DECIDE_RE = re.compile(r"(?<![\w.'`])native_decide(?![\w.'])")


def _lean_code_view():
    """The single-pass Lean lexer of detect-kernel-trust-extension.py: nested block
    comments, line comments, strings, raw strings and char literals blanked in one
    left-to-right pass, as Lean reads them. Blanking comments with a regex and
    strings with another let a `--` inside a string, or a `/-` inside a comment,
    hide a real use (adversarial review, 2026-11-09)."""
    import importlib.util
    spec = importlib.util.spec_from_file_location(
        "kernel_trust_lexer", os.path.join(os.path.dirname(os.path.abspath(__file__)),
                                           "detect-kernel-trust-extension.py"))
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return lambda text: module.split_code_and_prose(text)[0]


LEAN_CODE_VIEW = _lean_code_view()


def read(path):
    try:
        with open(path, "r", encoding="utf-8", errors="replace") as fh:
            return fh.read()
    except OSError:
        return None


def _blank_keep_lines(m) -> str:
    """Replace every character with a space EXCEPT newlines.

    s853, caught on this script's own first run: the obvious
    `" " * len(m.group(0))` preserves BYTE offsets but destroys LINE
    structure — a multi-line docstring collapses to one line of spaces, so
    every line number computed after it is wrong. The two real escape sites
    in Interpreter.lean were reported at 285/287 instead of 459/460, and the
    only reason it surfaced is that the report prints the SOURCE line beside
    the number and the printed text was a docstring. A count can be right
    while every location is wrong; printing the thing the number points at
    is what makes that visible.

    (`axiom-contagion.py` uses the byte-only form and is correct to — it
    indexes with offsets and never derives a line number from the blanked
    copy.)"""
    return re.sub(r"[^\n]", " ", m.group(0))


def blank_comments(text: str) -> str:
    """Blank block comments (incl. `/-! -/` and `/-- -/`) and line comments,
    preserving BOTH byte positions and line structure."""
    out = re.sub(r"/-.*?-/", _blank_keep_lines, text, flags=re.DOTALL)
    out = re.sub(r"--[^\n]*", _blank_keep_lines, out)
    return out


def scan(root: str):
    sites, native = [], []
    for dirpath, _dirs, files in os.walk(root):
        for fn in sorted(files):
            if not fn.endswith(".lean"):
                continue
            fp = os.path.join(dirpath, fn)
            raw = read(fp)
            if raw is None:
                continue
            rel = os.path.relpath(fp, PROJECT_DIR)
            code = blank_comments(raw)
            for rx in (ATTR_INLINE_RE, ATTR_STANDALONE_RE):
                for m in rx.finditer(code):
                    if m.group(1) not in TRUST_ATTRS:
                        continue
                    line = code[: m.start()].count("\n") + 1
                    sites.append({
                        "attr": m.group(1),
                        "file": rel,
                        "line": line,
                        "text": raw.split("\n")[line - 1].strip()[:160],
                    })
            lexed = LEAN_CODE_VIEW(raw)
            for m in NATIVE_DECIDE_RE.finditer(lexed):
                native.append({"file": rel, "line": lexed[: m.start()].count("\n") + 1})
    sites.sort(key=lambda s: (s["file"], s["line"]))
    return sites, native


def load_registry():
    raw = read(REGISTRY)
    if raw is None:
        return {}
    try:
        data = json.loads(raw)
    except json.JSONDecodeError:
        return {}
    out = {}
    for e in data.get("known", []):
        key = (e.get("file"), e.get("attr"), e.get("name"))
        if all(key) and (e.get("reason") or "").strip():
            out[key] = e
    return out


def unregistered(sites, reg):
    out = []
    for s in sites:
        if any(k[0] == s["file"] and k[1] == s["attr"] and k[2] in s["text"]
               for k in reg):
            continue
        out.append(s)
    return out


def self_test() -> int:
    """Two-sided. The prose decoys are the load-bearing half — they are the
    exact shape of the shell version's false positives — and the standalone
    `attribute [...]` case is the shape it was blind to."""
    import shutil
    import tempfile
    fails = []
    tmp = tempfile.mkdtemp(prefix="compiler-trust-selftest-")
    try:
        root = os.path.join(tmp, "src")
        os.makedirs(root)
        # FRAUD A: the standalone form — invisible to the old shell scanner.
        with open(os.path.join(root, "Standalone.lean"), "w") as f:
            # blank line before the attribute on purpose: with a leading `\s*`
            # the match starts on the BLANK line and the reported number is one
            # early (s853, seen live at Interpreter.lean:459 -> 458).
            f.write("namespace Fx\ndef slow : Nat := 1\ndef fast : Nat := 1\n\n"
                    "attribute [implemented_by fast] slow\nend Fx\n")
        # FRAUD B: the inline attribute form.
        with open(os.path.join(root, "Inline.lean"), "w") as f:
            f.write("namespace Fx\n@[csimp]\ntheorem swap : True := trivial\nend Fx\n")
        # DECOY: prose that MENTIONS the attributes — must not fire. Verbatim
        # shape of the s853 false positives in VExpr.lean and Interpreter.lean.
        with open(os.path.join(root, "Prose.lean"), "w") as f:
            f.write("/-!\nThis was discovered through formal verification, validating our\n"
                    "`@[csimp]` lemma. The fast interpreter is used via `@[implemented_by]`,\n"
                    "and `@[extern]` is not used here.\n-/\n"
                    "namespace Fx\n-- @[csimp] would go here, but does not\n"
                    "def documented : Nat := 2\nend Fx\n")
        sites, _ = scan(root)
        by_file = {s["file"].split(os.sep)[-1] for s in sites}
        # s853 line-number pin: the reported line must actually contain the
        # attribute. A count can be right while every location is wrong.
        for s_ in sites:
            if s_["attr"] not in s_["text"]:
                fails.append(
                    f"LINE-NUMBER REGRESSION: {s_['file']}:{s_['line']} reported as "
                    f"@[{s_['attr']}] but that source line reads {s_['text']!r} "
                    "(comment blanking must preserve newlines)")
        if not any(s["attr"] == "implemented_by" and "Standalone" in s["file"] for s in sites):
            fails.append("BLIND SPOT REGRESSION: `attribute [implemented_by f] g` "
                         "not detected (the s853 shell-scanner bug)")
        if not any(s["attr"] == "csimp" and "Inline" in s["file"] for s in sites):
            fails.append("POSITIVE CONTROL DID NOT FIRE: inline @[csimp] not detected")
        if "Prose.lean" in by_file:
            fails.append("FALSE-POSITIVE REGRESSION: prose mentioning the attributes "
                         "was counted as an escape site (the s853 shell-scanner bug)")
        # the arms must separate
        prose_only = os.path.join(tmp, "prose")
        os.makedirs(prose_only)
        with open(os.path.join(prose_only, "Prose.lean"), "w") as f:
            f.write("/-! mentions `@[csimp]` and `@[implemented_by]` only -/\n"
                    "def ok : Nat := 1\n")
        sites_b, _ = scan(prose_only)
        if bool(sites) == bool(sites_b):
            fails.append("ARMS DID NOT SEPARATE: fraud and prose-only corpora agreed")
        # native count (2026-11-09): real tactic calls count, on the `by` line and
        # on their own line; a Name literal, strings (with a `--`, a `/-` and a
        # `\`-newline gap inside), a comment holding `/-`, a char literal and a
        # generated-axiom name do not. The exact line set is asserted.
        native_dir = os.path.join(tmp, "native")
        os.makedirs(native_dir)
        with open(os.path.join(native_dir, "Native.lean"), "w") as f:
            f.write("namespace Fx\ntheorem t : 2 + 2 = 4 := by native_decide\n"
                    "def n : Lean.Name := `native_decide\n"
                    "def m : String := \"a -- b /- c native_decide \\\n  native_decide\"\n"
                    "-- a comment with /- in it\n"
                    "def q : Char := '\"'\n"
                    "theorem u : 3 + 3 = 6 := by\n  native_decide\n"
                    "#check t._native.native_decide.ax_1_1\nend Fx\n")
        _, native_uses = scan(native_dir)
        lines_seen = sorted(u["line"] for u in native_uses)
        if lines_seen != [2, 9]:
            fails.append(f"NATIVE COUNT: expected tactic uses on lines [2, 9], got {lines_seen} "
                         "(Name literals, strings, comments, char literals and generated-axiom "
                         "names must not count; a use on its own line must)")
        # registry must silence, and only with a reason
        reg = {(sites[0]["file"], sites[0]["attr"], sites[0]["text"].split()[0]): {"reason": "x"}}
        if len(unregistered(sites, reg)) >= len(sites):
            fails.append("REGISTRY MADE NO DIFFERENCE")
    finally:
        shutil.rmtree(tmp, ignore_errors=True)

    if fails:
        print("compiler-trust self-test FAILED:")
        for f in fails:
            print(f"  ✗ {f}")
        return 1
    print("compiler-trust self-test PASSED (7 assertions: 2 positive controls "
          "incl. the standalone-syntax blind spot, 1 prose-decoy negative "
          "control, 1 line-number pin, 1 separation check, 1 native-count check, "
          "1 registry check)")
    return 0


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--summary", action="store_true")
    ap.add_argument("--json", action="store_true")
    ap.add_argument("--gate", action="store_true",
                    help="exit 1 on an escape site with no reason-carrying registry entry")
    ap.add_argument("--self-test", action="store_true")
    ap.add_argument("--root", default=None)
    args = ap.parse_args()

    if args.self_test:
        return self_test()

    sites, native = scan(args.root or LEAN_DIR)
    # Vendored libraries: only in the default (whole-package) run, never mixed
    # into the project's own numbers.
    vsites, vnative = [], []
    if args.root is None:
        for d in VENDORED_DIRS:
            if os.path.isdir(d):
                s_, n_ = scan(d)
                vsites += s_
                vnative += n_
    reg = load_registry()
    new = unregistered(sites, reg)
    vnew = unregistered(vsites, reg)

    if args.json:
        json.dump({"sites": sites, "native_decide_uses": len(native),
                   "registered": len(reg), "unregistered": new,
                   "vendored": {"sites": vsites, "native_decide_uses": len(vnative),
                                "unregistered": vnew}},
                  sys.stdout, indent=2)
        return 0

    new = new + vnew
    if args.gate:
        if not new:
            print(f"compiler-trust-gate: clean ({len(sites)} escape site(s), all "
                  f"registered with a reason; {len(native)} native_decide uses; "
                  f"vendored: {len(vsites)} site(s), {len(vnative)} native_decide uses)")
            return 0
        print("compiler-trust-gate: FAILED")
        for s in new:
            print(f"  ✗ @[{s['attr']}] {s['file']}:{s['line']}")
            print(f"      {s['text']}")
        print("\n  These replace COMPILED behaviour and do not appear in "
              "`#print axioms`.")
        print("  Register each in .compiler-trust-registry.json with a reason, "
              "or remove it.")
        return 1

    if args.summary:
        by_attr = {}
        for s in sites:
            by_attr[s["attr"]] = by_attr.get(s["attr"], 0) + 1
        parts = ", ".join(f"{v} @[{k}]" for k, v in sorted(by_attr.items())) or "none"
        print(f"Compiler trust: {len(sites)} escape site(s) ({parts}); "
              f"{len(new)} unregistered. native_decide uses: {len(native)}. "
              f"Vendored (separate): {len(vsites)} escape site(s), "
              f"{len(vnative)} native_decide uses.")
        return 0

    print("=" * 62)
    print("  Compiler-Trust Scan — where machine-checked stops meaning")
    print("  kernel-checked")
    print("=" * 62)
    print()
    if not sites:
        print("  No @[csimp] / @[implemented_by] / @[extern] escape sites. ✓")
    for s in sites + vsites:
        mark = " " if any(k[0] == s["file"] and k[1] == s["attr"] and k[2] in s["text"]
                          for k in reg) else "!"
        print(f"  {mark} @[{s['attr']}]  {s['file']}:{s['line']}")
        print(f"      {s['text']}")
    print()
    print(f"  vendored (counted apart) : {len(vsites)} escape site(s), "
          f"{len(vnative)} native_decide uses")
    print(f"  registered with a reason : {len(reg)}")
    print(f"  UNREGISTERED             : {len(new)}")
    print(f"  native_decide uses       : {len(native)}")
    print()
    print("  Comments and docstrings are blanked before scanning, and both")
    print("  `@[attr ...]` and `attribute [attr ...] name` are recognised —")
    print("  the shell version this replaced did neither (session 853).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
