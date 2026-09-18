#!/usr/bin/env python3
"""detect-unwitnessed-structure.py — the witness census (session 845).

Finds structures/classes that many theorems QUANTIFY OVER while the tree
contains NO term-level witness of them — the latent-vacuity smell that
`QDarwinismSetup` carried for 600+ sessions (first witness s841) and
`CausalSet` carried until s842. A hypothesis-bearing structure with zero
instances means the joint satisfiability of its hypothesis set is
unwitnessed: every theorem taking it as a binder could be vacuously
true, and no detector fires (docs/WITNESS-DEPTH.md names the class; the
s841 discovery was by hand, hb 557 asked whether it deserves a detector).

What it measures, per `structure`/`class` declared under PhysProof/:

* binder_sites — parenthesized/bracketed binder occurrences `(x : S …)`,
  `[inst : S …]`, `{x : S …}` across the tree: how often declarations
  quantify over S.
* witnesses — `def`/`instance`/`abbrev` declarations whose type
  ascription's FINAL arrow-segment mentions S: term-level producers of
  S values. `example : S` counts separately (anonymous-witness-only is
  the s826 wall class — inhabitation shown, unnameable). For a
  Prop-valued structure (`structure S … : Prop where`) the idiomatic
  producer is a `theorem`/`lemma`, so those count too (s904: the
  `IsCausalSymmetry` row was a detector blind spot — three named theorem
  producers, zero `def`s — and the census fleet's first instinct was to
  add a `def` wrapping a proof so the regex would see it; the instrument
  is repaired instead).

A FINDING is binder_sites ≥ threshold (default 3) with zero witnesses.

REPORT-FORM ONLY — never a gate (per the standing rule: report-form
first, never gate on a first run). Known false-negative surfaces,
disclosed: witnesses minted via anonymous constructors `⟨…⟩` inside
proofs, via `S.mk` applications, or under lambdas are not seen; pi-type
consumers `S → T` outside parenthesized binders are not counted as
binder sites. Overlap disclosure: `detect-orphan-premise.py` asks the
per-THEOREM question (can anything supply this hypothesis?); this
census asks the per-TYPE question (does anything inhabit this
structure at all?) — the s841/s842 instances were visible to neither.

Suppression idiom (suite convention): a comment containing
`unwitnessed-by-design` within 4 lines above the structure declaration
records a human verdict (deliberately abstract interface) and moves the
row to the suppressed list.

Usage:
    python3 scripts/detect-unwitnessed-structure.py             # full report
    python3 scripts/detect-unwitnessed-structure.py --summary   # one-screen
    python3 scripts/detect-unwitnessed-structure.py --threshold 5
    python3 scripts/detect-unwitnessed-structure.py --self-test # fixture run
Writes .unwitnessed-structure-report.json. Exit 0 always (report-form);
--self-test exits nonzero on fixture mismatch.
"""

import json
import os
import re
import sys
from datetime import datetime, timezone

REPORT_PATH = ".unwitnessed-structure-report.json"
SOURCE_ROOT = "PhysProof"
FIXTURE = os.path.join("tests", "honesty-fraud-corpus",
                       "unwitnessed_structure_fixture.lean")
DEFAULT_THRESHOLD = 3

# NOTE: indent is [ \t]* not \s* — in MULTILINE mode \s* crosses
# newlines, which shifts m.start() onto earlier blank lines and breaks
# line numbers (caught by the fixture self-test on first run). Line
# numbers are computed from the keyword group start for the same reason.
DECL_RE = re.compile(
    r"^[ \t]*(?:@\[[^\]]*\][ \t\n]*)*(?:private\s+|protected\s+)?"
    r"(?:noncomputable\s+)?"
    r"(structure|class)\s+([A-Za-z_][A-Za-z0-9_']*)",
    re.MULTILINE)

WITNESS_KIND_RE = re.compile(
    r"^[ \t]*(?:@\[[^\]]*\][ \t\n]*)*(?:private\s+|protected\s+)?"
    r"(?:noncomputable\s+)?"
    r"(def|instance|abbrev|example)\b([^\n]*)",
    re.MULTILINE)
# Prop-valued structures: a proof IS the witness, and proofs are stated as
# theorems. Only consulted for structures whose declaration reads `: Prop`.
PROP_WITNESS_KIND_RE = re.compile(
    r"^[ \t]*(?:@\[[^\]]*\][ \t\n]*)*(?:private\s+|protected\s+)?"
    r"(?:noncomputable\s+)?"
    r"(def|instance|abbrev|example|theorem|lemma)\b([^\n]*)",
    re.MULTILINE)


def strip_comments(text):
    """Remove nested block comments and line comments (house detector
    convention — prose in NARRATIVE/docstring blocks must not look like
    declarations)."""
    out = []
    i, n, depth = 0, len(text), 0
    while i < n:
        two = text[i:i + 2]
        if two == "/-":
            depth += 1
            i += 2
            continue
        if two == "-/" and depth > 0:
            depth -= 1
            i += 2
            continue
        if depth > 0:
            # Preserve newlines so line numbers survive stripping.
            if text[i] == "\n":
                out.append("\n")
            i += 1
            continue
        if two == "--":
            j = text.find("\n", i)
            i = n if j == -1 else j
            continue
        out.append(text[i])
        i += 1
    return "".join(out)


def lean_files(root):
    for dirpath, _dirnames, filenames in os.walk(root):
        for fn in sorted(filenames):
            if fn.endswith(".lean"):
                yield os.path.join(dirpath, fn)


def line_of(text, pos):
    return text.count("\n", 0, pos) + 1


def collect(files):
    """One pass: read + strip each file once; return per-file stripped text."""
    stripped = {}
    raw = {}
    for path in files:
        try:
            with open(path, encoding="utf-8") as f:
                txt = f.read()
        except (OSError, UnicodeDecodeError):
            continue
        raw[path] = txt
        stripped[path] = strip_comments(txt)
    return raw, stripped


def find_structures(raw, stripped):
    """name -> list of {file, line, kind, suppressed}."""
    structures = {}
    for path, text in stripped.items():
        for m in DECL_RE.finditer(text):
            kind, name = m.group(1), m.group(2)
            ln = line_of(text, m.start(1))
            # Suppression: comment verdict within 4 raw lines above.
            raw_lines = raw[path].split("\n")
            lo = max(0, ln - 5)
            context = "\n".join(raw_lines[lo:ln])
            suppressed = "unwitnessed-by-design" in context
            # Prop-valued? The header runs from the keyword to `where` /
            # `:=` / a blank line; a top-level `: Prop` there marks it.
            head = text[m.start(1):m.start(1) + 400]
            stop = len(head)
            for tok in ("\nwhere", " where", ":=", "\n\n"):
                k = head.find(tok)
                if k != -1:
                    stop = min(stop, k)
            is_prop = re.search(r":\s*Prop\b", head[:stop]) is not None
            structures.setdefault(name, []).append(
                {"file": path, "line": ln, "kind": kind,
                 "suppressed": suppressed, "prop": is_prop})
    return structures


def top_level_colon(window):
    """Index of the first ':' at bracket depth 0 that is not part of
    ':=', or -1. The first colon in `def f {γ : Type*} [C γ] : ℝ` is a
    BINDER colon — taking it as the type ascription made binder-classes
    look witnessed (caught by the PolymerType ground-truth audit on the
    first live run)."""
    depth = 0
    for i, c in enumerate(window):
        if c in "([{⦃":
            depth += 1
        elif c in ")]}⦄":
            depth -= 1
        elif c == ":" and depth == 0:
            if window[i:i + 2] == ":=":
                return -1  # body starts before any ascription
            return i
        elif c == "\n" and window[i:i + 2] == "\n\n":
            return -1  # declaration ended without ascription
    return -1


def final_segment(ascription):
    """Last top-level arrow segment of a type ascription (paren-depth
    aware, so `(S -> T) -> U` splits at the outer arrow only)."""
    depth = 0
    last_cut = 0
    segs = []
    i = 0
    n = len(ascription)
    while i < n:
        c = ascription[i]
        if c in "([{⦃":
            depth += 1
        elif c in ")]}⦄":
            depth -= 1
        elif depth == 0 and ascription.startswith("→", i):
            segs.append(ascription[last_cut:i])
            last_cut = i + 1
        i += 1
    segs.append(ascription[last_cut:])
    return segs[-1]


def census(structures, stripped):
    rows = []
    for name, decls in structures.items():
        name_re = re.compile(r"(?<![A-Za-z0-9_'.])" + re.escape(name)
                             + r"(?![A-Za-z0-9_'])")
        binder_re = re.compile(
            r"[(\[{⦃][^()\[\]{}⦃⦄:]*:\s*(?:@\s*)?"
            + re.escape(name) + r"(?![A-Za-z0-9_'])")
        # Anonymous instance binders `[Name args]` carry no colon — the
        # dominant style for class premises (`[PolymerType γ]`, the
        # known-positive the first run missed).
        anon_inst_re = re.compile(
            r"\[\s*" + re.escape(name) + r"(?![A-Za-z0-9_'])[^\]]*\]")
        binder_sites = 0
        binder_files = set()
        witnesses = []
        example_witnesses = 0
        is_prop = any(d.get("prop") for d in decls)
        kind_re = PROP_WITNESS_KIND_RE if is_prop else WITNESS_KIND_RE
        for path, text in stripped.items():
            if not name_re.search(text):
                continue
            hits = len(binder_re.findall(text)) + len(anon_inst_re.findall(text))
            if hits:
                binder_sites += hits
                binder_files.add(path)
            # Witness pass: def/instance/abbrev/example whose ascription's
            # final arrow-segment mentions the name — plus theorem/lemma
            # when the structure is Prop-valued (a proof is the witness).
            for m in kind_re.finditer(text):
                kind = m.group(1)
                # Take the declaration head + a lookahead window; the
                # ascription runs from the first top-level ':' to ':=' /
                # 'where' / end-of-window.
                window = text[m.start(1):m.start(1) + 500]
                colon = top_level_colon(window)
                if colon == -1:
                    continue
                stop = len(window)
                for tok in (":=", "\nwhere", " where"):
                    k = window.find(tok, colon + 1)
                    if k != -1:
                        stop = min(stop, k)
                ascription = window[colon + 1:stop]
                if name_re.search(final_segment(ascription)):
                    if kind == "example":
                        example_witnesses += 1
                    else:
                        witnesses.append({
                            "file": path,
                            "line": line_of(text, m.start()),
                            "kind": kind})
        rows.append({
            "name": name,
            "decls": decls,
            "kind": decls[0]["kind"],
            "prop": is_prop,
            "ambiguous_name": len(decls) > 1,
            "suppressed": any(d["suppressed"] for d in decls),
            "binder_sites": binder_sites,
            "binder_files": len(binder_files),
            "witnesses": witnesses,
            "witness_count": len(witnesses),
            "example_witnesses": example_witnesses,
        })
    return rows


def run(root, threshold):
    files = list(lean_files(root))
    raw, stripped = collect(files)
    structures = find_structures(raw, stripped)
    rows = census(structures, stripped)

    findings = [r for r in rows
                if r["binder_sites"] >= threshold
                and r["witness_count"] == 0
                and r["example_witnesses"] == 0
                and not r["suppressed"]]
    anonymous_only = [r for r in rows
                      if r["binder_sites"] >= threshold
                      and r["witness_count"] == 0
                      and r["example_witnesses"] > 0
                      and not r["suppressed"]]
    suppressed = [r for r in rows
                  if r["suppressed"] and r["binder_sites"] >= threshold
                  and r["witness_count"] == 0]
    findings.sort(key=lambda r: -r["binder_sites"])
    anonymous_only.sort(key=lambda r: -r["binder_sites"])
    return {
        "generated": datetime.now(timezone.utc).isoformat(),
        "root": root,
        "threshold": threshold,
        "files_scanned": len(raw),
        "structures_total": len(structures),
        "findings": findings,
        "anonymous_witness_only": anonymous_only,
        "suppressed": suppressed,
    }


def print_report(report, summary):
    fs = report["findings"]
    an = report["anonymous_witness_only"]
    head = (f"Witness census  {len(fs)} unwitnessed / "
            f"{report['structures_total']} structures "
            f"(threshold ≥{report['threshold']} binder sites, "
            f"{report['files_scanned']} files)")
    print(head)
    shown = fs[:10] if summary else fs
    for r in shown:
        d = r["decls"][0]
        amb = " [AMBIGUOUS NAME]" if r["ambiguous_name"] else ""
        print(f"  {r['binder_sites']:4d} binder sites in "
              f"{r['binder_files']:3d} files  {r['kind']:9s} "
              f"{r['name']}  ({d['file']}:{d['line']}){amb}")
    if summary and len(fs) > 10:
        print(f"  … {len(fs) - 10} more (full: make witness-census-full)")
    if an:
        print(f"  + {len(an)} anonymous-witness-only (inhabited, "
              "unnameable — the s826 wall class):")
        for r in (an[:5] if summary else an):
            d = r["decls"][0]
            print(f"      {r['binder_sites']:4d} sites  {r['name']}  "
                  f"({d['file']}:{d['line']})")
    if report["suppressed"]:
        print(f"  + {len(report['suppressed'])} suppressed "
              "(unwitnessed-by-design)")
    print(f"  Report: {REPORT_PATH}  [report-form; not a gate]")


def self_test():
    """Fixture must yield: UnwitnessedGadget flagged; WitnessedGadget,
    InstanceGadget, SuppressedGadget NOT flagged; AnonGadget in the
    anonymous-only tier."""
    if not os.path.isfile(FIXTURE):
        print(f"self-test: fixture missing: {FIXTURE}", file=sys.stderr)
        return 1
    raw, stripped = collect([FIXTURE])
    structures = find_structures(raw, stripped)
    rows = census(structures, stripped)
    by = {r["name"]: r for r in rows}
    failures = []

    def check(cond, msg):
        if not cond:
            failures.append(msg)

    check("UnwitnessedGadget" in by, "UnwitnessedGadget not found")
    if "UnwitnessedGadget" in by:
        r = by["UnwitnessedGadget"]
        check(r["binder_sites"] >= 3 and r["witness_count"] == 0,
              f"UnwitnessedGadget should be a finding, got {r['binder_sites']}"
              f" sites / {r['witness_count']} witnesses")
    if "WitnessedGadget" in by:
        check(by["WitnessedGadget"]["witness_count"] >= 1,
              "WitnessedGadget's def witness missed")
    if "InstanceGadget" in by:
        check(by["InstanceGadget"]["witness_count"] >= 1,
              "InstanceGadget's instance witness missed")
    if "SuppressedGadget" in by:
        check(by["SuppressedGadget"]["suppressed"],
              "SuppressedGadget's unwitnessed-by-design verdict missed")
    if "AnonGadget" in by:
        r = by["AnonGadget"]
        check(r["witness_count"] == 0 and r["example_witnesses"] >= 1,
              "AnonGadget should be anonymous-witness-only")
    check("AnonBinderGadget" in by, "AnonBinderGadget not found")
    if "AnonBinderGadget" in by:
        r = by["AnonBinderGadget"]
        check(r["binder_sites"] >= 3 and r["witness_count"] == 0,
              "AnonBinderGadget: anonymous instance binders "
              f"[Name α] must count as binder sites, got {r['binder_sites']}")
    if "ConsumerGadget" in by:
        check(by["ConsumerGadget"]["witness_count"] == 0,
              "ConsumerGadget: a consumer def (S → Nat) must NOT count "
              "as a witness")
    # s904: Prop-valued structures — a theorem producer counts, and ONLY
    # for Prop-valued structures (the theorem-typed consumer of a Type-valued
    # structure in the fixture must still not count).
    check("PropGadget" in by, "PropGadget not found")
    if "PropGadget" in by:
        r = by["PropGadget"]
        check(r["prop"], "PropGadget: `: Prop` header not detected")
        check(r["witness_count"] >= 1,
              "PropGadget: theorem producer of a Prop-valued structure missed")
    check("PropUnwitnessedGadget" in by, "PropUnwitnessedGadget not found")
    if "PropUnwitnessedGadget" in by:
        r = by["PropUnwitnessedGadget"]
        check(r["prop"] and r["binder_sites"] >= 3 and r["witness_count"] == 0,
              "PropUnwitnessedGadget: a Prop-valued structure with only "
              f"consumers must stay a finding, got {r['witness_count']} witnesses")
    if "WitnessedGadget" in by:
        check(by["WitnessedGadget"]["prop"] is False,
              "WitnessedGadget wrongly classified Prop-valued")
    check("NonemptyOnlyGadget" in by, "NonemptyOnlyGadget not found")
    if "NonemptyOnlyGadget" in by:
        r = by["NonemptyOnlyGadget"]
        check((not r["prop"]) and r["witness_count"] == 0,
              "NonemptyOnlyGadget: a theorem must NOT witness a Type-valued "
              f"structure, got {r['witness_count']} witnesses")
    if failures:
        for f in failures:
            print(f"  SELF-TEST FAIL: {f}", file=sys.stderr)
        return 1
    print("self-test: all fixture checks pass "
          f"({len(rows)} structures in fixture)")
    return 0


def main():
    args = sys.argv[1:]
    if any(a in ("--help", "-h") for a in args):
        print(__doc__)
        return 0
    if "--self-test" in args:
        return self_test()
    summary = "--summary" in args
    threshold = DEFAULT_THRESHOLD
    if "--threshold" in args:
        i = args.index("--threshold")
        if i + 1 >= len(args):
            print("ERROR: --threshold needs an integer", file=sys.stderr)
            return 2
        try:
            threshold = int(args[i + 1])
        except ValueError:
            print("ERROR: --threshold needs an integer", file=sys.stderr)
            return 2
    known = {"--summary", "--threshold", "--self-test"}
    unknown = [a for a in args
               if a not in known and not a.lstrip("-").isdigit()]
    if unknown:
        print(f"ERROR: unknown argument(s): {' '.join(unknown)}",
              file=sys.stderr)
        return 2

    report = run(SOURCE_ROOT, threshold)
    tmp = REPORT_PATH + ".tmp"
    with open(tmp, "w") as f:
        json.dump(report, f, indent=2)
    os.replace(tmp, REPORT_PATH)
    print_report(report, summary)
    return 0


if __name__ == "__main__":
    sys.exit(main())
