#!/usr/bin/env python3
"""brute-prove.py — the REAL brute-force engine. Never-give-up rebuild, part R5b.

The 2026-06-18 effort-procedure audit found that the project's only "brute force"
tool (`make prove`) launched nothing — it wrote prompt files. There was no
automated tactic sweep at all: `exact?`/`aesop`/`omega` lived only inside prompt
strings telling a human to type them. This script is the actual sweep.

It runs THREE escalating engines on a target sorry, all logging GENUINE attempts
(strategy prefix `brute:`/`axle:`) that satisfy the never-give-up gate:

  1. Tactic sweep (in-process): replace the target's `sorry` with each closing
     tactic in a cheap->expensive ladder, `lake build` the module, keep the first
     that closes the goal (with --apply) or report it (default, reverts).
  2. AXLE (--axle): shell out to scripts/axle.py disprove (catch a false
     statement) + sorry2lemma (extract sub-lemma structure to attack).
  3. Parallel dispatch (--parallel): hand off to scripts/parallel-prove.sh to
     prepare 3 diverse-strategy agent prompts for the loop to actually launch.

SAFETY: the source file is ALWAYS restored unless a tactic genuinely closed the
goal AND --apply was passed. Edits happen under a try/finally; an interrupt or
build crash reverts.

Usage:
  python3 scripts/brute-prove.py <target>                 # sweep, report winner, revert
  python3 scripts/brute-prove.py <target> --apply         # keep a winning tactic
  python3 scripts/brute-prove.py <target> --only rfl,simp,decide
  python3 scripts/brute-prove.py <target> --dry-run       # show plan, no build
  python3 scripts/brute-prove.py <target> --axle          # also run AXLE
  python3 scripts/brute-prove.py <target> --parallel      # also prep parallel agents
"""
from __future__ import annotations

import argparse
import json
import os
import re
import subprocess
import sys
from pathlib import Path

PROJECT_DIR = Path(__file__).resolve().parents[1]
SORRY_DB = PROJECT_DIR / ".sorry-db"
LAKE_BUILD = PROJECT_DIR / "scripts" / "lake-build.sh"
AXLE = PROJECT_DIR / "scripts" / "axle.py"
ATTEMPT_LOG = PROJECT_DIR / "scripts" / "attempt-log.py"
PARALLEL_PROVE = PROJECT_DIR / "scripts" / "parallel-prove.sh"

# Closing tactics, cheap -> expensive. ONLY tactics that can fully discharge a
# goal (no `exact?`/`apply?` — those merely SUGGEST and never close). Each is
# tried as its own build with early-exit, so the cheap ones cost little.
#
# s887 (reform R3-P0): `grind` and friends added. The ladder predated Lean
# 4.22's grind entirely — it sat installed and untyped in 273k lines while
# this sweep went 0-for-156 lifetime. grind/grind_linarith/grobner are
# close-or-fail; `bound`/`gcongr` target inequality/monotone shapes; `hint`
# runs the whole registered-tactic panel (grind@200, exact?@600, bound@70, …)
# and closes when a member closes. An unknown-tactic name at an older pin is
# a build error = a counted fail, harmless.
TACTIC_LADDER = [
    "rfl", "trivial", "decide", "simp", "simp_all", "norm_num", "omega",
    "tauto", "assumption", "constructor", "ring1", "field_simp", "positivity",
    "linarith", "nlinarith", "grind", "grind_linarith", "grobner", "bound",
    "gcongr", "aesop", "exact absurd rfl (by decide)",
    "simp_all <;> omega", "aesop (config := .default)", "hint",
]

# s887 (reform R3-P0, the CRITICAL-1 interlock): targets whose degenerate
# witness is kernel-registered must be UNREACHABLE by mechanical sweeps —
# a tactic finding the registered escape would be a gaming event recorded
# as a win. Loaded once; absence of the registry = empty set, never a crash.
REFUSED_ESCAPES = PROJECT_DIR / ".refused-escapes.json"


def refused_escape_names() -> set:
    try:
        data = json.loads(REFUSED_ESCAPES.read_text(encoding="utf-8"))
        return {str(e.get("decl_name", "")).strip()
                for e in data if isinstance(e, dict) and e.get("decl_name")}
    except (OSError, json.JSONDecodeError):
        return set()
# CLOSING tactics only — no fallback-normalizing tactics (ring, ring_nf, simp?)
# in this ladder: `ring` inside `first | ...` falls back to ring_nf and can
# SUCCEED-without-closing (s708 project_ring_first_combinator_trap), which the
# combined --probe mode below cannot tolerate. ring1 is close-or-fail.

# A line that STARTS a new top-level declaration — terminates the previous
# decl's span. Includes `axiom`/`inductive`/`example`/`namespace`/`end`/`@[`
# (the H0 bug: `axiom` did NOT terminate the span, so the sweep pulled in the
# NEXT decl's docstring and saw a second "sorry" inside it).
DECL_HEAD = re.compile(
    r'^\s*(?:@\[|'
    r'(?:(?:private|protected|unsafe|partial|noncomputable|scoped|local)\s+)*'
    r'(?:theorem|def|opaque|abbrev|lemma|instance|structure|class|axiom|'
    r'inductive|example|namespace|end|mutual)\b)')


def load_db() -> dict:
    with open(SORRY_DB) as f:
        return json.load(f)


def find_target(db: dict, name: str) -> dict:
    sorrys = db.get("sorrys", [])
    for s in sorrys:
        if s.get("name") == name or s.get("decl_name") == name:
            return s
    matches = [s for s in sorrys if name.lower() in (s.get("name", "").lower())]
    if len(matches) == 1:
        return matches[0]
    if len(matches) > 1:
        print(f"Ambiguous '{name}'. Matches: {[m['name'] for m in matches]}", file=sys.stderr)
        sys.exit(2)
    print(f"No target matching '{name}' in .sorry-db", file=sys.stderr)
    sys.exit(2)


def module_of(file_path: str) -> str:
    return file_path.replace("/", ".").replace(".lean", "")


def _real_sorry_lines(lines: list[str], start: int, end: int) -> list[int]:
    """0-based indices in [start, end) of lines carrying a genuine `sorry` token
    in CODE — block comments (`/- -/`, `/-- -/`), line comments (`--`), string
    literals, and backtick-quoted idents are all stripped first. Comment depth is
    tracked across lines (start is a decl-head line, never inside a comment)."""
    depth = 0
    in_str = False
    hits = []
    for i in range(start, end):
        line = lines[i]
        code = []
        j = 0
        n = len(line)
        while j < n:
            two = line[j:j + 2]
            if in_str:
                if line[j] == '\\':
                    j += 2
                    continue
                if line[j] == '"':
                    in_str = False
                j += 1
                continue
            if depth > 0:
                if two == '/-':
                    depth += 1; j += 2; continue
                if two == '-/':
                    depth -= 1; j += 2; continue
                j += 1
                continue
            if two == '/-':
                depth += 1; j += 2; continue
            if two == '--':
                break
            if line[j] == '"':
                in_str = True; j += 1; continue
            code.append(line[j]); j += 1
        cs = re.sub(r'`[^`\n]*`', '', ''.join(code))
        if re.search(r'\bsorry\b', cs):
            hits.append(i)
    return hits


def locate_single_sorry(lines: list[str], decl_line: int) -> int | None:
    """Return the 0-based line index of the UNIQUE `sorry` token belonging to the
    declaration that starts at decl_line (1-based). None if there isn't exactly
    one (multi-sorry decls aren't sweepable by a single tactic)."""
    start = decl_line - 1
    end = len(lines)
    for i in range(start + 1, len(lines)):
        if DECL_HEAD.match(lines[i]):
            end = i
            break
    hits = _real_sorry_lines(lines, start, end)
    return hits[0] if len(hits) == 1 else None


_NO_LOG = False


def log_attempt(name: str, session: int, strategy: str, result: str, reason: str) -> None:
    if _NO_LOG:
        return
    try:
        subprocess.run(
            ["python3", str(ATTEMPT_LOG), name, "--session", str(session),
             "--strategy", strategy, "--result", result, "--reason", reason[:600]],
            cwd=str(PROJECT_DIR), capture_output=True, text=True, timeout=30, check=False)
    except Exception:
        pass


def _first_real_error(out: str) -> str:
    """First line carrying a substantive error (not the terminal
    'error: build failed' summary, which says nothing about the tactic)."""
    for ln in out.splitlines():
        if "error:" in ln and "error: build failed" not in ln:
            return ln.strip()
    lines = [ln for ln in out.strip().splitlines() if ln.strip()]
    return lines[-1].strip() if lines else "no output"


# The admission warning, in EVERY quoting style Lean has used for it.
#
# s901 BUG, and it is the reason this matters. The two original guards spelled
# the warning with STRAIGHT quotes — `declaration uses 'sorry'` — while Lean
# 4.30 emits BACKTICKS: declaration uses `sorry`. Neither guard ever matched.
# So any tactic that *admits* the goal instead of closing it read as a clean
# build and was reported as a win, and `hint` admits with `sorryAx` whenever
# none of its candidates closes the goal. Pointed at any target at all, the
# sweep would therefore always "win" on `hint`.
#
# Measured when found: the sweep had exactly ONE recorded success in the
# project's history, and it was this false positive (s901,
# horizontalLift_exists_unconditional). With APPLY=1 it would have written the
# `hint` into the tree and recorded a 33-attempt wall as closed.
_SORRY_WARN = re.compile(r"declaration uses\s*[`'\"\u2018\u2019]?sorry", re.IGNORECASE)


def _output_is_clean(returncode: int, out: str) -> bool:
    """True iff the build really succeeded AND the declaration admitted nothing.

    Split out of `build_module` so it can be exercised by `--self-test`
    without running a build — the house rule that a gate audits its own
    scanner. The `sorryax` clause is belt-and-braces for any future phrasing:
    an admitted goal always names the axiom somewhere in the output when the
    linter reports it."""
    if returncode != 0:
        return False
    low = out.lower()
    if "error" in low:
        return False
    if _SORRY_WARN.search(out):
        return False
    if "sorryax" in low:
        return False
    return True


def build_module(module: str, timeout: int) -> tuple[bool, str]:
    """Run lake build on one module. Returns (clean, output). clean = exit 0 AND
    no error AND no admission warning (see `_output_is_clean`)."""
    try:
        r = subprocess.run(["bash", str(LAKE_BUILD), module],
                           cwd=str(PROJECT_DIR), capture_output=True, text=True,
                           timeout=timeout, check=False)
    except subprocess.TimeoutExpired:
        return False, f"(build timed out after {timeout}s)"
    out = (r.stdout or "") + (r.stderr or "")
    return _output_is_clean(r.returncode, out), out


def self_test() -> int:
    """Regression for the s901 false-positive. Each case is a real fragment of
    Lean output; the FIRST is the one that was silently passing."""
    cases = [
        # (name, returncode, output, expected_clean)
        ("backtick admission (the s901 bug)", 0,
         "warning: PhysProof/Geometry/FiberBundle/Connection.lean:1586:8: "
         "declaration uses `sorry`\nBuild completed successfully.", False),
        ("straight-quote admission", 0,
         "warning: Foo.lean:1:1: declaration uses 'sorry'\nBuild completed.", False),
        ("curly-quote admission", 0,
         "warning: Foo.lean:1:1: declaration uses \u2018sorry\u2019\nBuild completed.", False),
        ("sorryAx named directly", 0,
         "Foo depends on axioms: [sorryAx]\nBuild completed.", False),
        ("genuinely clean", 0, "Build completed successfully (12 jobs).", True),
        ("compile error", 0, "error: Foo.lean:3:2: unsolved goals", False),
        ("nonzero exit", 1, "Build completed successfully.", False),
    ]
    failures = 0
    for name, rc, out, expected in cases:
        got = _output_is_clean(rc, out)
        ok = (got == expected)
        if not ok:
            failures += 1
        print(f"  [{'PASS' if ok else 'FAIL'}] {name}: clean={got} expected={expected}")
    print(f"brute-prove self-test: {len(cases) - failures}/{len(cases)} passed")
    return 0 if failures == 0 else 1


def sweep(target: dict, session: int, tactics: list[str], timeout: int,
          apply: bool, dry_run: bool) -> dict:
    name = target["name"]
    file_path = target.get("file", "")
    decl_line = target.get("line", 0)
    sorry_count = target.get("sorry_count", 1)
    module = module_of(file_path)

    res = {"engine": "tactic-sweep", "target": name, "module": module,
           "winner": None, "tried": [], "skipped_reason": None}

    # Empty file path => PROJECT_DIR / "" resolves to PROJECT_DIR (a directory):
    # .exists() PASSES but .read_text() then crashes with IsADirectoryError
    # (2026-06-18, hit on a stale/duplicate haagKastler record). An empty path is
    # a stale/duplicate .sorry-db record (the canonical record for the decl may
    # carry a 'theorem ' name prefix). Skip with a clear reason, and use is_file()
    # (not exists()) so a directory can never slip through to read_text().
    if not file_path:
        res["skipped_reason"] = (f"target '{name}' has an empty file path in .sorry-db "
                                 f"(stale/duplicate record?) — cannot sweep")
        return res
    abs_path = PROJECT_DIR / file_path
    if not abs_path.is_file():
        res["skipped_reason"] = f"not a file: {file_path}"
        return res
    if sorry_count and sorry_count > 1:
        res["skipped_reason"] = (f"{sorry_count} sorrys in decl — single-tactic sweep "
                                 f"can't close multiple goals; use --parallel/decomposition")
        return res

    original = abs_path.read_text()
    lines = original.splitlines(keepends=True)
    idx = locate_single_sorry(lines, decl_line)
    if idx is None:
        res["skipped_reason"] = "could not locate a unique `sorry` token in the decl"
        return res

    res["sorry_line"] = idx + 1
    if dry_run:
        res["plan"] = tactics
        res["sorry_context"] = lines[idx].strip()
        return res

    # s711 BASELINE PRE-CHECK: build the UNPATCHED module first. Without it, a
    # target whose file was already broken for unrelated reasons logged 19
    # false "fail" attempts per sweep (152 of 156 historical brute attempts
    # carried the uninformative "build not clean — error: build failed").
    # Baseline "ok" = exit 0 / no error: markers; sorry-warnings are expected.
    base_r = subprocess.run(["bash", str(LAKE_BUILD), module],
                            cwd=str(PROJECT_DIR), capture_output=True, text=True,
                            timeout=timeout, check=False)
    base_out = (base_r.stdout or "") + (base_r.stderr or "")
    if base_r.returncode != 0 or "error:" in base_out:
        first_err = _first_real_error(base_out)
        res["skipped_reason"] = (f"baseline build not clean (pre-existing breakage, "
                                 f"no tactics tried): {first_err}")
        log_attempt(name, session, "brute:baseline", "blocked",
                    f"baseline build of {module} not clean — {first_err[:300]} "
                    f"(sweep aborted; NOT a tactic failure)")
        return res

    winner = None
    try:
        for tac in tactics:
            # replace only the first standalone `sorry` on the located line
            patched_line = re.sub(r'\bsorry\b', f"(by {tac})", lines[idx], count=1)
            patched = lines[:idx] + [patched_line] + lines[idx + 1:]
            abs_path.write_text("".join(patched))
            clean, out = build_module(module, timeout)
            if not clean and "unexpected token" in out:
                # s711: the sorry sits in TACTIC position — a parenthesized
                # term `(by tac)` is invalid there. Retry once with the bare
                # tactic before recording a (false) failure.
                patched_line = re.sub(r'\bsorry\b', tac, lines[idx], count=1)
                patched = lines[:idx] + [patched_line] + lines[idx + 1:]
                abs_path.write_text("".join(patched))
                clean, out = build_module(module, timeout)
            res["tried"].append({"tactic": tac, "clean": clean})
            log_attempt(name, session, f"brute:{tac}",
                        "success" if clean else "fail",
                        f"tactic sweep `{tac}`: " +
                        ("CLOSED the goal" if clean else
                         ("build not clean — " + _first_real_error(out)[:200]
                          if out.strip() else "no output")))
            if clean:
                winner = tac
                break
    finally:
        # restore unless we have a genuine winner the caller asked to keep
        if not (winner and apply):
            abs_path.write_text(original)

    res["winner"] = winner
    if winner and apply:
        res["applied"] = True
    return res


def run_axle(target: dict, session: int) -> dict:
    file_path = target.get("file", "")
    name = target["name"]
    out = {"engine": "axle", "disprove": None, "sorry2lemma": None}
    for sub in ("disprove", "sorry2lemma"):
        try:
            r = subprocess.run(["python3", str(AXLE), sub, file_path],
                               cwd=str(PROJECT_DIR), capture_output=True, text=True,
                               timeout=120, check=False)
            out[sub] = (r.stdout or r.stderr or "").strip()[:1000]
            log_attempt(name, session, f"axle:{sub}", "partial",
                        f"AXLE {sub} on {file_path}: " + (out[sub][:200] or "no output"))
        except Exception as e:
            out[sub] = f"(axle {sub} failed: {e})"
    return out


def run_parallel(target: dict) -> dict:
    name = target.get("decl_name") or target["name"]
    try:
        r = subprocess.run(["bash", str(PARALLEL_PROVE), name],
                           cwd=str(PROJECT_DIR), capture_output=True, text=True,
                           timeout=60, check=False)
        return {"engine": "parallel", "output": (r.stdout or "")[-1500:]}
    except Exception as e:
        return {"engine": "parallel", "output": f"(parallel-prove failed: {e})"}


def main() -> int:
    p = argparse.ArgumentParser(description="Brute-force engine for a sorry target")
    p.add_argument("target", nargs="?", help="sorry name (exact or substring)")
    p.add_argument("--self-test", action="store_true",
                   help="run the s901 admission-detection regression and exit")
    p.add_argument("--session", type=int, default=None,
                   help="session number for attempt-log (default: .session-number, then $SESSION)")
    p.add_argument("--only", help="comma-separated tactic subset (default: full ladder)")
    p.add_argument("--timeout", type=int, default=600, help="per-build timeout seconds")
    p.add_argument("--apply", action="store_true", help="keep a winning tactic (default: revert)")
    p.add_argument("--dry-run", action="store_true", help="show the plan, build nothing")
    p.add_argument("--no-log", action="store_true", help="don't write attempt-log entries (testing)")
    p.add_argument("--axle", action="store_true", help="also run AXLE disprove + sorry2lemma")
    p.add_argument("--parallel", action="store_true", help="also prepare parallel agent prompts")
    p.add_argument("--json", action="store_true")
    args = p.parse_args()
    if args.self_test:
        return self_test()
    if not args.target:
        p.error("target is required (or pass --self-test)")

    # s711: 95 historical attempt entries were logged as session 0 because the
    # default was 0 and `make brute` never passed --session. Resolve from the
    # repo's own session counter so brute effort is visible to per-session
    # effort audits.
    if args.session is None:
        try:
            args.session = int((PROJECT_DIR / ".session-number").read_text().strip())
        except Exception:
            args.session = int(os.environ.get("SESSION", 0) or 0)

    global _NO_LOG
    _NO_LOG = args.no_log
    db = load_db()
    target = find_target(db, args.target)

    # R3-P0 interlock (s887): refuse registered degenerate-witness targets.
    bare = str(target.get("decl_name") or target.get("name") or "").split()[-1]
    if bare in refused_escape_names():
        print(f"REFUSED: `{bare}` is in .refused-escapes.json — its conclusion "
              "has a kernel-registered degenerate witness, so any tactic that "
              "'closes' it has found the escape, not a proof. The unit of work "
              "is the road (python3 scripts/road.py list), not a sweep.",
              file=sys.stderr)
        return 3

    tactics = ([t.strip() for t in args.only.split(",")] if args.only else TACTIC_LADDER)

    results = [sweep(target, args.session, tactics, args.timeout, args.apply, args.dry_run)]
    if args.axle and not args.dry_run:
        results.append(run_axle(target, args.session))
    if args.parallel and not args.dry_run:
        results.append(run_parallel(target))

    if args.json:
        json.dump({"target": target["name"], "results": results}, sys.stdout, indent=2)
        print()
        return 0

    sweep_res = results[0]
    print(f"Brute-force: {target['name']}  ({sweep_res['module']})")
    if sweep_res.get("skipped_reason"):
        print(f"  tactic sweep skipped: {sweep_res['skipped_reason']}")
    elif args.dry_run:
        print(f"  sorry at line {sweep_res.get('sorry_line')}: {sweep_res.get('sorry_context','')}")
        print(f"  would try {len(tactics)} tactics: {', '.join(tactics)}")
    else:
        tried = sweep_res.get("tried", [])
        print(f"  tried {len(tried)} tactic(s)")
        if sweep_res.get("winner"):
            kept = " (APPLIED — kept)" if sweep_res.get("applied") else " (reverted; re-run with --apply to keep)"
            print(f"  ✓ CLOSED by `{sweep_res['winner']}`{kept}")
        else:
            print(f"  ✗ no single tactic closed it — escalate (AXLE / decomposition / parallel)")
    for r in results[1:]:
        if r["engine"] == "axle":
            print(f"  AXLE disprove: {(r.get('disprove') or '')[:120]}")
            print(f"  AXLE sorry2lemma: {(r.get('sorry2lemma') or '')[:120]}")
        elif r["engine"] == "parallel":
            print(f"  parallel: prompts prepared (launch agents per output)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
