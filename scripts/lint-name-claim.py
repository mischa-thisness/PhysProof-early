#!/usr/bin/env python3
"""lint-name-claim.py — advisory name-vs-statement contradiction lint.

The hb-428 / session-710 m87 class: a theorem whose *identifier* makes a
claim ("..._consistent", "..._below_...", "..._within_window") that the
*statement* contradicts. Such a defect typechecks perfectly — the kernel
verifies the statement, not the name — and it is not an attempt-count
event, so only a reader (or this lint) catches it. A compiled false
identifier is a distinct fraud class from vacuity, conditional form,
axiom discharge, and exfalso: the proof is genuine, the *label* lies.

Three checks
------------
[POLARITY] (medium)
    A name whose tokens carry a positive claim word (consistent / within /
    encloses / contains / matches / agrees / bounded / inside / below /
    above / under / over) but whose conclusion head is negative
    (`¬` / `Not` / `Disjoint` / `∉`) — or a negated name (not /
    inconsistent / excludes / outside / disjoint) whose conclusion is a
    bare positive membership (`∈` / un-negated `.consistentWith`).
    Direction words below/under and above/over get the relaxed rule: an
    honest `<`/`≤` (resp. `>`/`≥`) conclusion satisfies "below" (resp.
    "above"), and so does the `¬ ≥` (resp. `¬ ≤`) shape — e.g.
    `sun_radiated_below_biosphere_realtime : ... < ...` never flags.

[NUMERIC-INTERVAL] (high — would have caught m87 mechanically)
    When a positively-claiming name's conclusion/body carries the
    Validation idiom `<m>.consistentWith (Set.Icc a b)` with rational
    literals, AND the same file defines `<m>` as a `Measurement` literal
    with parseable `value := v` / `uncertainty := σ` fields, the lint
    recomputes `a ≤ v−σ ∧ v+σ ≤ b` in exact `fractions.Fraction`
    arithmetic. A consistency-claiming name whose interval arithmetic
    FAILS is a finding: the theorem (or the `change` line inside its
    proof) asserts containment the numbers refute.

[DOC-CONTRADICTION] (info — noisy by design)
    The docstring immediately preceding the declaration contains a
    contradiction phrase ("excludes", "lies below", "lies above",
    "NOT ...-derived") that opposes a claim token in the name.

False-positive profile (documented honestly — this lint is ADVISORY)
---------------------------------------------------------------------
- POLARITY reads names *morphologically*, not semantically. A name like
  `x_not_excluded` is a double negation that MEANS inclusion, yet it is
  flagged when the statement is a bare membership — by spec, since a
  reader scanning names sees "not" and expects a negative statement.
  Rename to `x_included` / `x_in_window` to clear it honestly.
- Direction-word tokens are common in non-claim roles: `over` in ratio
  names (`lloyd_over_coldSink_decomposition`), `under` in
  `under_approximation`, `contains` in datatype names. These only flag
  when the conclusion head is ALSO negative, which is rare — but a
  negative theorem about a ratio (`x_over_y_ne_zero` without `ne` being
  a recognized negator) can false-positive.
- Three precision rules learned from the first live run (2026-07-11)
  suppress otherwise-systematic FP classes: (1) tokens after `_of_`
  describe hypotheses (Mathlib convention) and never participate;
  (2) `↔` statements carry both polarities and are skipped; (3) `¬`
  over the Disjoint/disjointFrom family is a double negation and reads
  as positive (`lamb_shift_consistent_with_qed : ¬ disjointFrom` is
  honest). Custom negative-flavored predicates OUTSIDE that family
  (e.g. an in-house `excludes` def) still read as negative and can
  false-positive under a positive-claim name.
- The `¬ ≤` shape for a below-name is flagged even though operand order
  could make it honest (`¬ (b ≤ a)` ⟺ `a < b`): the lint cannot resolve
  which operand the name's subject is. Per spec only `≤`/`<` and `¬ ≥`
  count as honest "below" shapes.
- DOC-CONTRADICTION fires on docstrings that *discuss* exclusion
  ("the falsifier excludes...") next to a claim-named theorem. It is
  info-severity precisely because prose context is beyond a scanner.
- NUMERIC-INTERVAL false-negatives (misses, never false flags): the
  measurement defined in another file, non-literal `value :=` fields
  (e.g. `Real.sqrt 27`), the idiom hidden behind `isConsistent` with no
  `change`/`show` line, or non-`Icc` bounds (`Set.Ici`, `Set.Iio`).
  Occurrences prefixed by `¬` are skipped (falsifier theorems
  legitimately state failing arithmetic under a negation).

Exit codes
----------
0 always (advisory), except:
  --strict → 1 when polarity/numeric (non-info) findings exist,
             2 fail-closed when zero .lean files were scanned.

Usage
-----
    python3 scripts/lint-name-claim.py                # scan + report
    python3 scripts/lint-name-claim.py --json         # machine-readable
    python3 scripts/lint-name-claim.py --summary      # counts only
    python3 scripts/lint-name-claim.py --strict       # exit 1 on findings
    python3 scripts/lint-name-claim.py --root tests/honesty-fraud-corpus

Output: `.name-claim-report.json` (skipped under --root: corpus mode
never overwrites the production report).
"""

import argparse
import json
import os
import re
import sys
from datetime import datetime, timezone
from fractions import Fraction
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from _lean_decl_re import DECL_RE, decl_re  # noqa: E402

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LEAN_DIR = os.path.join(PROJECT_DIR, "PhysProof")
REPORT_PATH = os.path.join(PROJECT_DIR, ".name-claim-report.json")

THEOREM_RE = decl_re("theorem", "lemma")
MEASUREMENT_DEF_RE = decl_re("def", "abbrev")

# ── Token vocabulary ─────────────────────────────────────────────
CLAIM_WORDS = {
    "consistent", "within", "encloses", "contains", "below", "above",
    "under", "over", "matches", "agrees", "bounded", "inside",
}
DIRECTION_DOWN = {"below", "under"}
DIRECTION_UP = {"above", "over"}
NEGATORS = {
    "not", "inconsistent", "excludes", "excluded", "outside", "disjoint",
}

SEVERITY = {
    "polarity": "medium",
    "numeric-interval": "high",
    "doc-contradiction": "info",
}


# ── Comment stripping (house style: shape-preserving) ────────────

def strip_comments(s):
    """Strip nested block (/- -/) and line (--) comments, whitespace-shaped."""
    out = []
    depth = 0
    i = 0
    while i < len(s):
        if depth == 0 and s[i:i + 2] == "/-":
            depth = 1
            i += 2
            continue
        if depth > 0 and s[i:i + 2] == "/-":
            depth += 1
            i += 2
            continue
        if depth > 0 and s[i:i + 2] == "-/":
            depth -= 1
            i += 2
            continue
        if depth == 0:
            out.append(s[i])
        else:
            out.append("\n" if s[i] == "\n" else " ")
        i += 1
    s = "".join(out)
    return re.sub(r"--.*$", "", s, flags=re.MULTILINE)


# ── Rational-literal parsing ─────────────────────────────────────

def parse_lean_rational(expr):
    """Parse a Lean rational literal into a Fraction, or None.

    Handles: `42`, `-3`, `518/10`, `3.5`, `3.5e9`, `1e-6`,
    `(97/100 : ℝ)`, `((-1)/10 : ℚ)`. Anything with identifiers,
    `*`, `^`, `Real.sqrt`, … returns None (graceful degradation:
    the numeric check simply does not apply).
    """
    if expr is None:
        return None
    s = expr.strip()
    # Strip balanced outer parens repeatedly.
    while s.startswith("(") and s.endswith(")"):
        depth = 0
        ok = True
        for j, ch in enumerate(s):
            if ch == "(":
                depth += 1
            elif ch == ")":
                depth -= 1
                if depth == 0 and j != len(s) - 1:
                    ok = False
                    break
        if not ok:
            break
        s = s[1:-1].strip()
    # Drop a type ascription `: ℝ` / `: ℚ` (the last top-level colon).
    depth = 0
    for j, ch in enumerate(s):
        if ch == "(":
            depth += 1
        elif ch == ")":
            depth -= 1
        elif ch == ":" and depth == 0:
            s = s[:j].strip()
            break
    if not s:
        return None
    # Division form a/b (top-level, single slash).
    if s.count("/") == 1:
        num, den = s.split("/")
        n = parse_lean_rational(num)
        d = parse_lean_rational(den)
        if n is None or d is None or d == 0:
            return None
        return n / d
    # Bare numeric literal (decimal / scientific).
    if re.fullmatch(r"[+-]?\d+(\.\d+)?([eE][+-]?\d+)?", s):
        try:
            return Fraction(s)
        except (ValueError, ZeroDivisionError):
            return None
    return None


def fmt_frac(fr):
    """Human-readable Fraction."""
    if fr.denominator == 1:
        return str(fr.numerator)
    return f"{fr.numerator}/{fr.denominator} (= {float(fr):g})"


# ── Balanced-token reader for `Set.Icc a b` arguments ────────────

def take_balanced_token(s, i):
    """Read one argument token starting at s[i]: either a balanced
    parenthesized group or a run of non-space, non-paren chars.
    Returns (token, next_index) or (None, i)."""
    n = len(s)
    while i < n and s[i].isspace():
        i += 1
    if i >= n:
        return None, i
    if s[i] == "(":
        depth = 0
        j = i
        while j < n:
            if s[j] == "(":
                depth += 1
            elif s[j] == ")":
                depth -= 1
                if depth == 0:
                    return s[i:j + 1], j + 1
            j += 1
        return None, i
    j = i
    while j < n and not s[j].isspace() and s[j] not in "()":
        j += 1
    return s[i:j], j


# ── Measurement literal collection ───────────────────────────────

def collect_measurements(clean_lines):
    """Return {short_name: (value_expr, uncertainty_expr)} for every
    `def <name> ... : Measurement where/:= { ... }` literal in the file."""
    out = {}
    for i, line in enumerate(clean_lines):
        m = MEASUREMENT_DEF_RE.match(line)
        if not m:
            continue
        head = line
        # Allow the `: Measurement` to sit on the def line or the next one.
        if ": Measurement" not in head and i + 1 < len(clean_lines):
            head = head + " " + clean_lines[i + 1]
        if ": Measurement" not in head:
            continue
        name = m.group("name").split(".")[-1]
        value = unc = None
        for j in range(i, min(i + 40, len(clean_lines))):
            ln = clean_lines[j]
            if j > i and DECL_RE.match(ln):
                break
            vm = re.search(r"\bvalue\s*:=\s*(.+?)\s*$", ln)
            if vm:
                value = vm.group(1)
            um = re.search(r"\buncertainty\s*:=\s*(.+?)\s*$", ln)
            if um:
                unc = um.group(1)
            if value is not None and unc is not None:
                break
        if value is not None and unc is not None:
            out[name] = (value, unc)
    return out


# ── Declaration region carving ───────────────────────────────────

def carve_decl_region(clean_lines, start):
    """Return (sig_text, body_text, end_idx) for the declaration at
    `start`. sig = up to the first top-level `:=`; body = the rest,
    until the next declaration header (any kind) or a 200-line cap."""
    region = []
    end = min(start + 200, len(clean_lines))
    for j in range(start, end):
        if j > start and DECL_RE.match(clean_lines[j]):
            end = j
            break
        region.append(clean_lines[j])
    text = "\n".join(region)
    # Split at the first `:=` that is at bracket depth 0 (binders like
    # `(h : a := b)` don't occur in this codebase's theorem headers, but
    # instance-implicit brackets and parens do — track them).
    depth = 0
    split_at = None
    k = 0
    while k < len(text) - 1:
        ch = text[k]
        if ch in "([{⟨":
            depth += 1
        elif ch in ")]}⟩":
            depth -= 1
        elif depth == 0 and text[k:k + 2] == ":=":
            split_at = k
            break
        k += 1
    if split_at is None:
        return text, "", end
    return text[:split_at], text[split_at + 2:], end


def extract_conclusion(sig_text):
    """The type after the FIRST depth-0 `:` of the signature.

    Binders (`(T : Prop)`, `{α : Type*}`, `[inst : Foo]`) keep their
    colons at depth > 0, so the first depth-0 colon is the main type
    separator. (Using the LAST depth-0 colon would mis-split on binder
    colons inside the conclusion itself, e.g. `¬ ∃ x : ℝ, ...`.)"""
    depth = 0
    k = 0
    while k < len(sig_text):
        ch = sig_text[k]
        if ch in "([{⟨":
            depth += 1
        elif ch in ")]}⟩":
            depth -= 1
        elif ch == ":" and depth == 0 and sig_text[k:k + 2] != ":=":
            return re.sub(r"\s+", " ", sig_text[k + 1:]).strip()
        k += 1
    return ""


# Predicates that are themselves negative-flavored: negating one is a
# double negation, i.e. an effectively POSITIVE statement
# (`¬ disjointFrom` = overlap = "consistent" is honest).
NEG_PREDICATE_RE = re.compile(
    r"^(?:@?[\w'.]+\.)?(?:disjointFrom\b|Disjoint\b)|^Disjoint\b|^≠|^\S+\s*≠")


def head_is_negative(conclusion):
    c = conclusion.lstrip("( ").strip()
    negated = False
    if c.startswith("¬"):
        negated = True
        c = c[1:].lstrip("( ").strip()
    elif c.startswith("Not ") or c.startswith("Not("):
        negated = True
        c = c[3:].lstrip("( ").strip()
    if negated:
        # Double negation over a negative-flavored predicate → positive.
        return not NEG_PREDICATE_RE.match(c)
    return c.startswith("Disjoint") or " ∉ " in conclusion


# ── The three checks ─────────────────────────────────────────────

def tokenize_name(name):
    return [t.lower() for t in re.split(r"[._]", name) if t]


def claim_tokens(tokens):
    """Tokens that participate in claim analysis.

    Mathlib naming convention: everything after `_of_` describes the
    HYPOTHESES, not the conclusion (`all_zero_of_not_any_bne` concludes
    positively; the `not` names its premise). Only tokens before the
    first `of` participate."""
    if "of" in tokens:
        tokens = tokens[:tokens.index("of")]
    return tokens


def check_polarity(name, tokens, conclusion):
    tokens = claim_tokens(tokens)
    pos = [t for t in tokens if t in CLAIM_WORDS]
    neg = [t for t in tokens if t in NEGATORS]
    if not pos and not neg:
        return None
    # Biconditionals carry both polarities by nature — a name naming one
    # side (`overlap_iff_not_disjointFrom`) is honest. Skip.
    if "↔" in conclusion or "Iff" in conclusion.split(" ", 1)[0] \
            or "iff" in tokens:
        return None
    negative_head = head_is_negative(conclusion)

    if pos and not neg:
        if not negative_head:
            return None  # positive name, positive statement — honest
        inner = conclusion.lstrip("¬ (").strip()
        dirs_down = [t for t in pos if t in DIRECTION_DOWN]
        dirs_up = [t for t in pos if t in DIRECTION_UP]
        nondir = [t for t in pos if t not in DIRECTION_DOWN | DIRECTION_UP]
        if nondir:
            return (f"positive-claim name token(s) {nondir} but the "
                    f"conclusion head is negative: `{conclusion[:100]}`")
        # Direction words: relaxed rule.
        if dirs_down:
            if "≥" in inner or ">" in inner:
                return None  # ¬ ≥ shape IS an honest 'below'
            if "≤" in inner or "<" in inner or "∈" in inner:
                return (f"'below/under' name but conclusion negates a "
                        f"≤/</∈ shape: `{conclusion[:100]}`")
            return None  # unknown negated prop — conservative, no flag
        if dirs_up:
            if "≤" in inner or "<" in inner:
                return None  # ¬ ≤ shape IS an honest 'above'
            if "≥" in inner or ">" in inner or "∈" in inner:
                return (f"'above/over' name but conclusion negates a "
                        f"≥/>/∈ shape: `{conclusion[:100]}`")
            return None
        return None

    if neg:
        # Negated name: a bare positive membership contradicts it.
        if negative_head:
            return None
        bare_membership = (" ∈ " in conclusion
                           or re.search(r"(?<!¬)(?<!¬ )\.consistentWith",
                                        conclusion))
        if bare_membership:
            return (f"negated name token(s) {neg} but the statement is a "
                    f"bare positive membership: `{conclusion[:100]}`")
    return None


CONSISTENT_WITH_RE = re.compile(
    r"([\w'.]+)\.consistentWith\s*\(\s*Set\.Icc\b")


def check_numeric_interval(tokens, conclusion, body, measurements):
    """Return list of detail strings for failing interval arithmetic."""
    tokens = claim_tokens(tokens)
    pos = any(t in CLAIM_WORDS for t in tokens)
    neg = any(t in NEGATORS for t in tokens)
    if not pos or neg:
        return []
    details = []
    scan = conclusion + "\n" + body  # skip binders: conclusion + proof body
    for m in CONSISTENT_WITH_RE.finditer(scan):
        # Skip occurrences under a `¬` (falsifiers legitimately fail).
        prefix = scan[max(0, m.start() - 16):m.start()]
        if "¬" in prefix:
            continue
        mname = m.group(1).split(".")[-1]
        if mname not in measurements:
            continue
        # Parse the two Icc arguments after `Set.Icc`.
        icc_at = scan.index("Set.Icc", m.start()) + len("Set.Icc")
        a_tok, nxt = take_balanced_token(scan, icc_at)
        b_tok, _ = take_balanced_token(scan, nxt)
        lo = parse_lean_rational(a_tok)
        hi = parse_lean_rational(b_tok)
        v = parse_lean_rational(measurements[mname][0])
        s = parse_lean_rational(measurements[mname][1])
        if None in (lo, hi, v, s):
            continue  # non-literal — graceful degradation, no claim made
        lo_ok = v - s >= lo
        hi_ok = v + s <= hi
        if not (lo_ok and hi_ok):
            side = []
            if not lo_ok:
                side.append(f"v−σ = {fmt_frac(v - s)} < lo = {fmt_frac(lo)}")
            if not hi_ok:
                side.append(f"v+σ = {fmt_frac(v + s)} > hi = {fmt_frac(hi)}")
            details.append(
                f"name claims consistency but `{mname}` "
                f"(value {fmt_frac(v)} ± {fmt_frac(s)}) fails "
                f"Icc[{fmt_frac(lo)}, {fmt_frac(hi)}]: " + "; ".join(side))
    return details


DOC_PHRASES = [
    # (regex on docstring, set of contradicted name tokens)
    (re.compile(r"\bexcludes\b", re.IGNORECASE),
     {"consistent", "within", "contains", "encloses", "inside",
      "matches", "agrees", "bounded"}),
    (re.compile(r"\blies below\b", re.IGNORECASE), {"above", "over"}),
    (re.compile(r"\blies above\b", re.IGNORECASE), {"below", "under"}),
    (re.compile(r"\bNOT\s+\w+[- ]derived\b"), {"derived"}),
]


def check_doc_contradiction(tokens, docstring):
    if not docstring:
        return []
    details = []
    tset = set(claim_tokens(tokens))
    for rx, contradicted in DOC_PHRASES:
        m = rx.search(docstring)
        if m and (tset & contradicted):
            details.append(
                f"docstring says '{m.group(0)}' while the name carries "
                f"token(s) {sorted(tset & contradicted)}")
    return details


# ── File scanner ─────────────────────────────────────────────────

def preceding_docstring(raw_lines, decl_idx):
    """The `/-- ... -/` block immediately above the declaration."""
    j = decl_idx - 1
    skipped = 0
    while j >= 0 and skipped < 3:
        s = raw_lines[j].strip()
        if s == "" or s.startswith("@[") or s.startswith("--"):
            j -= 1
            skipped += 1
            continue
        break
    if j < 0 or not raw_lines[j].rstrip().endswith("-/"):
        return ""
    end = j
    k = j
    while k >= 0 and k > j - 60:
        if "/--" in raw_lines[k]:
            return "\n".join(raw_lines[k:end + 1])
        if "/-!" in raw_lines[k] or ("/-" in raw_lines[k]
                                     and "/--" not in raw_lines[k]):
            return ""  # module comment, not a docstring
        k -= 1
    return ""


def scan_file(filepath, root_dir):
    findings = []
    try:
        with open(filepath, "r", encoding="utf-8", errors="replace") as fh:
            content = fh.read()
    except OSError as e:
        rel = os.path.relpath(filepath, PROJECT_DIR)
        print(f"WARNING: skipped unreadable file {rel}: {e}", file=sys.stderr)
        return findings

    raw_lines = content.split("\n")
    clean_lines = strip_comments(content).split("\n")
    rel_path = os.path.relpath(filepath, PROJECT_DIR)
    measurements = collect_measurements(clean_lines)

    i = 0
    while i < len(clean_lines):
        m = THEOREM_RE.match(clean_lines[i])
        if not m:
            i += 1
            continue
        name = m.group("name")
        tokens = tokenize_name(name)
        if not any(t in CLAIM_WORDS or t in NEGATORS for t in tokens):
            i += 1
            continue

        sig, body, end = carve_decl_region(clean_lines, i)
        conclusion = extract_conclusion(sig)
        doc = preceding_docstring(raw_lines, i)

        def emit(check, detail):
            findings.append({
                "file": rel_path,
                "line": i + 1,
                "decl_name": name,
                "check": check,
                "severity": SEVERITY[check],
                "detail": detail,
                "conclusion_preview": conclusion[:120],
            })

        pol = check_polarity(name, tokens, conclusion)
        if pol:
            emit("polarity", pol)
        for d in check_numeric_interval(tokens, conclusion, body,
                                        measurements):
            emit("numeric-interval", d)
        for d in check_doc_contradiction(tokens, doc):
            emit("doc-contradiction", d)

        i = end if end > i else i + 1
    return findings


def find_lean_files(root):
    result = []
    for dirpath, _dirs, files in os.walk(root):
        for f in files:
            if f.endswith(".lean"):
                result.append(os.path.join(dirpath, f))
    return sorted(result)


# ── Main ─────────────────────────────────────────────────────────

def main():
    ap = argparse.ArgumentParser(
        description="Advisory name-vs-statement contradiction lint "
                    "(the hb-428 m87 class: compiled false identifiers)")
    ap.add_argument("--json", action="store_true",
                    help="Machine-readable JSON to stdout")
    ap.add_argument("--summary", action="store_true",
                    help="Counts only")
    ap.add_argument("--strict", action="store_true",
                    help="Exit 1 on non-info findings; exit 2 fail-closed "
                         "when zero .lean files were scanned")
    ap.add_argument("--root", type=str, default=None,
                    help="Override Lean source root (skips writing the "
                         "production report file; use for adversarial "
                         "self-test against tests/honesty-fraud-corpus/)")
    args = ap.parse_args()

    scan_root = args.root if args.root else LEAN_DIR
    files = find_lean_files(scan_root)
    findings = []
    for fp in files:
        findings.extend(scan_file(fp, scan_root))
    findings.sort(key=lambda f: (f["file"], f["line"]))

    by_check, by_severity = {}, {}
    for f in findings:
        by_check[f["check"]] = by_check.get(f["check"], 0) + 1
        by_severity[f["severity"]] = by_severity.get(f["severity"], 0) + 1

    report = {
        "generated": datetime.now(timezone.utc).isoformat(),
        "advisory": True,
        "files_scanned": len(files),
        "total_findings": len(findings),
        "by_check": by_check,
        "by_severity": by_severity,
        "findings": findings,
    }
    if args.root is None:
        with open(REPORT_PATH, "w") as fh:
            json.dump(report, fh, indent=2)

    # Exit-code policy: advisory 0; --strict gates on non-info findings
    # and fails CLOSED when nothing was scanned.
    exit_code = 0
    if args.strict:
        if not files:
            print("STRICT FAIL (closed): no Lean files scanned — missing "
                  "or unreadable source tree", file=sys.stderr)
            exit_code = 2
        elif any(f["severity"] != "info" for f in findings):
            exit_code = 1

    if args.json:
        print(json.dumps(report, indent=2))
        return exit_code
    if args.summary:
        print(f"Name-claim findings: {len(findings)} "
              f"({by_severity.get('high', 0)} high / "
              f"{by_severity.get('medium', 0)} medium / "
              f"{by_severity.get('info', 0)} info) "
              f"over {len(files)} files")
        return exit_code

    print("=" * 70)
    print(f"NAME-CLAIM LINT (advisory) — {len(findings)} findings "
          f"over {len(files)} files")
    print("=" * 70)
    for f in findings:
        print(f"\n  [{f['severity'].upper():6s}] {f['file']}:{f['line']}  "
              f"{f['decl_name']}")
        print(f"    {f['check']}: {f['detail']}")
    if not findings:
        print("\n  No name-vs-statement contradictions detected.")
    print()
    print("=" * 70)
    return exit_code


if __name__ == "__main__":
    sys.exit(main())
