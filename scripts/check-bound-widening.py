#!/usr/bin/env python3
"""check-bound-widening.py — block commits that WIDEN a TestablePrediction bound.

A `PhysProof/Validation/*.lean` consistency bound — written either as a Lean
`consistentWith (Set.Icc lo hi)` interval or as a `theory_bound: "[lo, hi]"`
YAML field — is a *pre-registered claim*: the width PhysProof is willing to
defend for that measurement.

The validation-as-proof methodology report
(`research/notes/final_report_validation-as-proof.md`, Conclusion and §2.B)
names "compile-time bound-widening prevention" as the first of three
architectural enhancements that convert calibration-mode TestablePredictions
into validation-mode ones.  Without it, a new PDG/CODATA release that no
longer fits a committed bound can be silently accommodated by relaxing the
bound — calibration dressed as validation.  With it, a relaxation fails the
build, so a measurement drifting out of bounds becomes a genuine
falsification signal (the structural instantiation of Putnam's
verificationist exit).

This script compares every bound in the `Validation/*.lean` files that
changed between two git revisions.  A bound WIDENS when

    new_lo < old_lo   OR   new_hi > old_hi

Widening fails.  Tightening, additions, and removals all pass.  A bound
whose endpoints are unchanged is never re-examined (so an endpoint that is
not a plain rational literal — e.g. `2 * Real.sqrt 2` — is fine as long as
nobody edits it).  A bound that *did* change but whose old or new endpoint
cannot be reduced to a rational literal fails loudly: the widening cannot be
verified, so the check refuses to pass it silently.

Exit codes:
  0  no widenings (clean, or nothing changed)
  1  at least one bound widened
  2  a changed bound could not be parsed, or a usage error

Usage:
  python3 scripts/check-bound-widening.py                      # HEAD vs staged index
  python3 scripts/check-bound-widening.py --base HEAD~3        # vs an older commit
  python3 scripts/check-bound-widening.py --target worktree    # vs the working tree
  python3 scripts/check-bound-widening.py --base v1 --target v2
  python3 scripts/check-bound-widening.py --json               # machine-readable

Scope notes (deliberate, documented limitations):
  - Widening is judged on endpoint *values* only; an open/closed bracket
    flip at an equal value (`[a,b]` vs `(a,b]`) is not flagged.
  - The Lean scan is syntactic: any `consistentWith (Set.Icc ...)` interval
    is tracked, including those under `¬` (falsifier theorems).  Intentional
    changes to such intervals use the documented `SKIP_BOUND_CHECK` bypass.

Stdlib only (Python 3.14).  Follows the style of scripts/classify-proof-kind.py.
"""

import argparse
import json
import re
import subprocess
import sys
from collections import namedtuple
from fractions import Fraction
from pathlib import Path

# ── Constants ─────────────────────────────────────────────────
POS_INF = float("inf")
NEG_INF = float("-inf")
INF_TOKENS = {"inf", "+inf", "infinity", "+infinity"}
NEG_INF_TOKENS = {"-inf", "-infinity"}

VALIDATION_RE = re.compile(r"(?:^|/)PhysProof/Validation/.+\.lean$")

# A top-level Lean declaration header (the name is the bound's identifier).
DECL_RE = re.compile(
    r"^[ \t]*(?:(?:private|protected|noncomputable|scoped|local|partial|unsafe)[ \t]+)*"
    r"(theorem|lemma|def|abbrev|instance|example)\b[ \t]*([^\s:({\[\]=]*)",
    re.M,
)
# The Lean bound forms (audit 2026-06-16, #7). A pre-registered consistency
# interval is written three ways across Validation/:
#   1. `.consistentWith (Set.Icc lo hi)`     — the TestablePrediction method
#   2. `theoreticalBound := Set.Icc lo hi`   — a structure field (BoussoBoundTest,
#      CondensedMatterBenchmarks, UltimateLaptop, SpectralTest)
#   3. `<interval> ⊆ Set.Icc lo hi`          — a containment claim (BoussoBoundTest)
# All three end exactly at `Set.Icc`, so read_arg() reads (lo, hi) identically.
# DELIBERATELY NOT `∈ Set.Icc`: membership appears in 22 non-pre-registered
# contexts (derived-ratio sub-checks, falsifier HYPOTHESIS premises where the
# widen/tighten honesty is inverted, negated non-membership) and would
# false-positive this hard commit gate.
BOUND_RE = re.compile(
    r"(?:consistentWith\s*\(\s*|theoreticalBound\s*:=\s*|⊆\s*)Set\.Icc\b")
# A Lean type ascription inside an endpoint, e.g. `(0 : ℝ)` or `(137 : ℚ)`.
ASCRIPTION_RE = re.compile(r":\s*[^\s():/*^]+")

Bound = namedtuple("Bound", "kind ident line lo_raw hi_raw")


class BoundParseError(Exception):
    """A bound endpoint could not be reduced to a rational literal."""

    def __init__(self, raw, where):
        super().__init__(f"{where}: cannot parse bound endpoint {raw!r}")
        self.raw = raw
        self.where = where


class ArgReadError(Exception):
    """A `Set.Icc` application was malformed (unbalanced parentheses / EOF)."""


# ── Endpoint parsing ──────────────────────────────────────────
def parse_endpoint(raw, where):
    """Reduce a bound-endpoint string to a Fraction or ±infinity.

    Handles bare integers, decimals, `N/D` ratios, scientific notation, and
    the `inf` / `infinity` tokens.  Strips Lean type ascriptions (`: ℝ`) and
    grouping parentheses.  Raises BoundParseError on anything else (e.g. an
    expression such as `2 * Real.sqrt 2`) so the caller can fail loudly.
    """
    s = raw.strip()
    if s.lower() in INF_TOKENS:
        return POS_INF
    if s.lower() in NEG_INF_TOKENS:
        return NEG_INF
    cleaned = ASCRIPTION_RE.sub("", s)
    cleaned = re.sub(r"[\s()]", "", cleaned)
    low = cleaned.lower()
    if low in INF_TOKENS:
        return POS_INF
    if low in NEG_INF_TOKENS:
        return NEG_INF
    if not cleaned:
        raise BoundParseError(raw, where)
    try:
        return Fraction(cleaned)
    except (ValueError, ZeroDivisionError):
        raise BoundParseError(raw, where) from None


# ── Lean source scanning ──────────────────────────────────────
def blank_lean_comments(text):
    """Return `text` with comment bodies replaced by spaces.

    Newlines are preserved, so character offsets and line numbers are
    unchanged.  Handles nested `/- -/` blocks and `--` line comments.
    String literals are kept intact and never start a comment — this
    matters because Validation files embed long YAML metadata inside a
    `/- @experiment ... -/` block (which the Lean scan must ignore) while
    `source := "..."` strings must not be misread as comments.
    """
    out = []
    i, n = 0, len(text)
    depth = 0           # /- -/ nesting level
    line_comment = False
    in_string = False
    while i < n:
        c = text[i]
        nxt = text[i + 1] if i + 1 < n else ""
        if line_comment:
            out.append("\n" if c == "\n" else " ")
            if c == "\n":
                line_comment = False
            i += 1
        elif depth > 0:
            if c == "/" and nxt == "-":
                depth += 1
                out.append("  ")
                i += 2
            elif c == "-" and nxt == "/":
                depth -= 1
                out.append("  ")
                i += 2
            else:
                out.append("\n" if c == "\n" else " ")
                i += 1
        elif in_string:
            out.append(c)
            if c == "\\" and i + 1 < n:
                out.append(nxt)
                i += 2
            else:
                if c == '"':
                    in_string = False
                i += 1
        else:
            if c == '"':
                in_string = True
                out.append(c)
                i += 1
            elif c == "-" and nxt == "-":
                line_comment = True
                out.append("  ")
                i += 2
            elif c == "/" and nxt == "-":
                depth += 1
                out.append("  ")
                i += 2
            else:
                out.append(c)
                i += 1
    return "".join(out)


def read_arg(text, pos):
    """Read one `Set.Icc` argument starting at/after `pos`.

    Returns (arg_text, next_pos).  An argument is either a balanced
    parenthesised group or a bare token.  Raises ArgReadError on EOF or
    unbalanced parentheses.
    """
    n = len(text)
    while pos < n and text[pos] in " \t\r\n":
        pos += 1
    if pos >= n:
        raise ArgReadError("unexpected end of input inside Set.Icc")
    if text[pos] == "(":
        depth, start = 0, pos
        while pos < n:
            if text[pos] == "(":
                depth += 1
            elif text[pos] == ")":
                depth -= 1
                if depth == 0:
                    return text[start:pos + 1], pos + 1
            pos += 1
        raise ArgReadError("unbalanced parentheses inside Set.Icc")
    start = pos
    while pos < n and text[pos] not in " \t\r\n()":
        pos += 1
    return text[start:pos], pos


def extract_lean_bounds(raw):
    """Extract `consistentWith (Set.Icc lo hi)` bounds from one .lean file.

    Each bound is keyed by ("lean", <enclosing declaration name>); a second
    bound under the same declaration gets a `#2` suffix, and so on.
    """
    code = blank_lean_comments(raw)
    decls = []  # (offset, name) in ascending offset order
    n_ex = 0
    anon_sig_counts = {}
    for m in DECL_RE.finditer(code):
        kind, name = m.group(1), m.group(2)
        if not name:
            if kind == "example":
                n_ex += 1
                name = f"example#{n_ex}"
            elif kind == "instance":
                # s721 fix (queue carry-forward since s711): anonymous
                # instances were keyed POSITIONALLY (`instance#N`), so
                # inserting one shifted every later key and the comparator
                # diffed an untouched bound against its neighbour — a false
                # WIDENING (hit on CasimirQHETest, bypassed with a documented
                # SKIP_BOUND_CHECK). Key them by their TYPE SIGNATURE instead
                # (the text after `instance :` up to `:=`/`where`/EOL, ~120
                # chars, whitespace-normalized) — stable under insertion of
                # OTHER instances; positional suffixing only within identical
                # signatures (which genuinely are order-distinguished).
                sig_start = code.find(":", m.end())
                if sig_start == -1:
                    sig = "«no-sig»"
                else:
                    tail = code[sig_start + 1: sig_start + 400]
                    for stop in (":=", "\nwhere", " where"):
                        cut = tail.find(stop)
                        if cut != -1:
                            tail = tail[:cut]
                    sig = re.sub(r"\s+", " ", tail).strip()[:120] or "«no-sig»"
                anon_sig_counts[sig] = anon_sig_counts.get(sig, 0) + 1
                name = (f"instance:{sig}" if anon_sig_counts[sig] == 1
                        else f"instance:{sig}#{anon_sig_counts[sig]}")
            else:
                continue
        decls.append((m.start(), name))
    bounds = {}
    counts = {}
    for m in BOUND_RE.finditer(code):
        off = m.start()
        ident = "«file-scope»"
        for doff, dname in decls:
            if doff <= off:
                ident = dname
            else:
                break
        line = code.count("\n", 0, off) + 1
        try:
            lo_raw, after = read_arg(code, m.end())
            hi_raw, _ = read_arg(code, after)
        except ArgReadError:
            lo_raw = hi_raw = "<unreadable>"
        counts[ident] = counts.get(ident, 0) + 1
        disp = ident if counts[ident] == 1 else f"{ident}#{counts[ident]}"
        bounds[("lean", disp)] = Bound("lean", disp, line,
                                       lo_raw.strip(), hi_raw.strip())
    return bounds


# ── YAML metadata scanning ────────────────────────────────────
def split_interval(s):
    """Split a `theory_bound` interval string like `[88, 95]` or `(0, inf)`
    into (lo_raw, hi_raw).  Brackets are dropped; values keep their text."""
    s = s.strip()
    if len(s) >= 2 and s[0] in "[(" and s[-1] in "])":
        inner = s[1:-1]
    else:
        inner = s
    if "," not in inner:
        # Malformed — surfaces as a parse error only if the bound changed.
        return s, ""
    lo, hi = inner.split(",", 1)
    return lo.strip(), hi.strip()


def extract_yaml_bounds(raw):
    """Extract `theory_bound: "[lo, hi]"` bounds from the `/- @experiment -/`
    YAML block of one .lean file, keyed by ("yaml", <experiment name>)."""
    bounds = {}
    counts = {}
    in_block = False
    current = None
    for lineno, line in enumerate(raw.splitlines(), 1):
        if not in_block:
            if re.search(r"/-\s*@experiment\b", line):
                in_block, current = True, None
            continue
        if "-/" in line:
            in_block, current = False, None
            continue
        m = re.match(r"\s*-\s+name:\s*(.+?)\s*$", line)
        if m:
            current = m.group(1).strip().strip('"')
            continue
        m = re.match(r'\s*theory_bound:\s*"(.*)"\s*$', line)
        if m:
            ident = current or f"«unnamed@{lineno}»"
            counts[ident] = counts.get(ident, 0) + 1
            disp = ident if counts[ident] == 1 else f"{ident}#{counts[ident]}"
            lo_raw, hi_raw = split_interval(m.group(1))
            bounds[("yaml", disp)] = Bound("yaml", disp, lineno, lo_raw, hi_raw)
    return bounds


def extract_bounds(raw):
    """All bounds (YAML + Lean) in one .lean file, keyed by (kind, ident)."""
    return {**extract_yaml_bounds(raw), **extract_lean_bounds(raw)}


# ── Comparison ────────────────────────────────────────────────
def _nows(s):
    return re.sub(r"\s", "", s)


def compare(base_bounds, tgt_bounds, relpath):
    """Compare paired bounds.  Returns (widenings, parse_errors, n_compared)."""
    widenings, parse_errors = [], []
    n_compared = 0
    for key in sorted(set(base_bounds) & set(tgt_bounds)):
        b, t = base_bounds[key], tgt_bounds[key]
        if _nows(b.lo_raw) == _nows(t.lo_raw) and _nows(b.hi_raw) == _nows(t.hi_raw):
            continue  # endpoints unchanged — nothing to verify
        n_compared += 1
        base_where = f"{relpath}:{b.line}"
        tgt_where = f"{relpath}:{t.line}"
        try:
            old_lo = parse_endpoint(b.lo_raw, base_where)
            old_hi = parse_endpoint(b.hi_raw, base_where)
            new_lo = parse_endpoint(t.lo_raw, tgt_where)
            new_hi = parse_endpoint(t.hi_raw, tgt_where)
        except BoundParseError as e:
            revision = "new" if e.where == tgt_where else "base"
            parse_errors.append({
                "file": relpath, "line": t.line, "kind": t.kind,
                "identifier": t.ident, "endpoint": e.raw, "revision": revision,
            })
            continue
        lo_widened = new_lo < old_lo
        hi_widened = new_hi > old_hi
        if lo_widened or hi_widened:
            widenings.append({
                "file": relpath, "line": t.line, "kind": t.kind,
                "identifier": t.ident,
                "lo": {"old": b.lo_raw, "new": t.lo_raw, "widened": lo_widened},
                "hi": {"old": b.hi_raw, "new": t.hi_raw, "widened": hi_widened},
            })
    return widenings, parse_errors, n_compared


# ── Git plumbing ──────────────────────────────────────────────
def git(args, cwd, check=False):
    """Run a git command; return the CompletedProcess."""
    proc = subprocess.run(["git"] + args, cwd=str(cwd),
                          capture_output=True, text=True)
    if check and proc.returncode != 0:
        sys.stderr.write(proc.stderr or f"git {' '.join(args)} failed\n")
        sys.exit(2)
    return proc


def resolves(ref, repo):
    """True if `ref` resolves to a commit."""
    return git(["rev-parse", "--verify", "--quiet", ref + "^{commit}"],
               repo).returncode == 0


def changed_validation_files(repo, base, target):
    """Validation/*.lean paths that differ between `base` and `target`."""
    if target == "index":
        cmd = ["diff", "--cached", "--name-only", base]
    elif target == "worktree":
        cmd = ["diff", "--name-only", base]
    else:
        cmd = ["diff", "--name-only", base, target]
    out = git(cmd, repo, check=True).stdout
    files = {ln.strip() for ln in out.splitlines()
             if ln.strip() and VALIDATION_RE.search(ln.strip())}
    return sorted(files)


def read_revision(repo, spec, relpath):
    """File content of `relpath` at `spec` ('worktree' / 'index' / a git ref).
    Returns "" when the file is absent at that revision."""
    if spec == "worktree":
        try:
            return (repo / relpath).read_text(encoding="utf-8", errors="replace")
        except (FileNotFoundError, IsADirectoryError):
            return ""
    target = f":{relpath}" if spec == "index" else f"{spec}:{relpath}"
    proc = git(["show", target], repo)
    return proc.stdout if proc.returncode == 0 else ""


# ── Reporting ─────────────────────────────────────────────────
def report_human(result):
    print(f"Bound-widening check  ({result['base']} → {result['target']})")
    print(f"  examined {result['files_examined']} validation file(s), "
          f"compared {result['bounds_compared']} changed bound(s)")
    parse_errors = result["parse_errors"]
    widenings = result["widenings"]
    if parse_errors:
        print()
        print(f"PARSE ERROR — {len(parse_errors)} changed bound(s) could not "
              f"be verified:")
        for e in parse_errors:
            print(f"  {e['file']}:{e['line']}  [{e['kind']}] {e['identifier']}")
            print(f"    cannot parse {e['revision']} endpoint: {e['endpoint']!r}")
        print()
        print("  A changed bound whose endpoint is not a rational literal cannot")
        print("  be checked for widening.  Express the endpoint as a rational")
        print("  literal, or bypass with:  SKIP_BOUND_CHECK=1 git commit ...")
    if widenings:
        print()
        noun = "bound" if len(widenings) == 1 else "bounds"
        print(f"WIDENING DETECTED — {len(widenings)} {noun} relaxed:")
        for w in widenings:
            print()
            print(f"  {w['file']}:{w['line']}  [{w['kind']}] {w['identifier']}")
            if w["lo"]["widened"]:
                print(f"    lower bound widened:  {w['lo']['old']}  →  "
                      f"{w['lo']['new']}")
            if w["hi"]["widened"]:
                print(f"    upper bound widened:  {w['hi']['old']}  →  "
                      f"{w['hi']['new']}")
        print()
        print("  A widened bound relaxes a pre-registered empirical claim")
        print("  (validation-as-proof methodology, §2.B).  Tighten the bound, or")
        print("  — if the relaxation is intentional — bypass with:")
        print("      SKIP_BOUND_CHECK=1 git commit ...")
    if not parse_errors and not widenings:
        print("  no bound widenings ✓")


def main():
    ap = argparse.ArgumentParser(
        description="Fail when a TestablePrediction bound widens across a commit.")
    ap.add_argument("--base", default="HEAD",
                    help="baseline git ref (default: HEAD)")
    ap.add_argument("--target", default="index",
                    help="revision to check: 'index' (staged, default), "
                         "'worktree', or a git ref")
    ap.add_argument("--json", action="store_true",
                    help="emit machine-readable JSON instead of text")
    args = ap.parse_args()

    here = Path.cwd()
    toplevel = git(["rev-parse", "--show-toplevel"], here)
    if toplevel.returncode != 0:
        sys.stderr.write("check-bound-widening: not inside a git repository\n")
        return 2
    repo = Path(toplevel.stdout.strip())

    base_empty = False
    if not resolves(args.base, repo):
        if args.base == "HEAD":
            base_empty = True   # fresh repository / first commit
        else:
            sys.stderr.write(
                f"check-bound-widening: base ref '{args.base}' does not resolve\n")
            return 2
    if args.target not in ("index", "worktree") and not resolves(args.target, repo):
        sys.stderr.write(
            f"check-bound-widening: target ref '{args.target}' does not resolve\n")
        return 2

    result = {
        "base": args.base, "target": args.target,
        "files_examined": 0, "bounds_compared": 0,
        "widenings": [], "parse_errors": [], "status": "clean",
    }

    if base_empty:
        # No prior revision: every bound is new, nothing can have widened.
        result["note"] = "no base revision to compare against"
    else:
        files = changed_validation_files(repo, args.base, args.target)
        result["files_examined"] = len(files)
        for relpath in files:
            base_bounds = extract_bounds(read_revision(repo, args.base, relpath))
            tgt_bounds = extract_bounds(read_revision(repo, args.target, relpath))
            widenings, parse_errors, n = compare(base_bounds, tgt_bounds, relpath)
            result["widenings"].extend(widenings)
            result["parse_errors"].extend(parse_errors)
            result["bounds_compared"] += n

    if result["parse_errors"]:
        result["status"] = "parse_error"
        exit_code = 2
    elif result["widenings"]:
        result["status"] = "widening_detected"
        exit_code = 1
    else:
        result["status"] = "clean"
        exit_code = 0

    if args.json:
        print(json.dumps(result, indent=2, ensure_ascii=False))
    else:
        report_human(result)
    return exit_code


if __name__ == "__main__":
    sys.exit(main())
