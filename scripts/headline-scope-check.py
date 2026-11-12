#!/usr/bin/env python3
"""Check the headline scope ledger against the pillar criteria and the proof-kind store.

The Lean build already checks, for every `headline_scope` line in
PhysProof/Validation/HeadlineScopeLedger.lean, that the declaration exists and that the
non-standard axioms in its kernel closure are exactly the ones written (see
PhysProof/Util/HeadlineScope.lean). Lean cannot read JSON stores, so three things are left
to this script:

  C1  coverage   every name under `headline_theorems` in docs/pillar-criteria.json has
                 exactly one ledger line with the same pillar key, and every ledger line
                 is a listed headline.
  C2  grade gate a line graded `whole` or `more_general` must not have a `.sorry-db` row
                 whose proof kind is specified, vacuous, inhabitation_only,
                 axiom_discharged, sorry_transitive or warrant_empty.
  I1  info only  lines with a non-empty axiom list whose proof kind is `genuine`. The
                 proof-kind classifier reads proof form and never calls Lean
                 (docs/RIGOR-DETECTORS.md, session 849), so this is a known difference
                 between two instruments, listed so a reader sees both.

Lines that follow `#guard_msgs ... in` are negative controls: they must fail in Lean and
are not ledger entries. They are counted and left out of C1 and C2.

Report-form. Nothing gates on this script and it writes no tracked store; a report is
written only to an explicit --out path. Exit status: 0 clean, 1 findings in C1 or C2,
2 unreadable input.

    python3 -I -B scripts/headline-scope-check.py
    python3 -I -B scripts/headline-scope-check.py --json
    python3 -I -B scripts/headline-scope-check.py --self-test
"""
from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DEFAULT_LEDGER = ROOT / "PhysProof" / "Validation" / "HeadlineScopeLedger.lean"
DEFAULT_CRITERIA = ROOT / "docs" / "pillar-criteria.json"
DEFAULT_SORRY_DB = ROOT / ".sorry-db"

GRADES = (
    "whole", "more_general", "clauses", "special_case", "conditional_on", "toy_model",
    "statement_only", "refutes",
)
FULL_RESULT_GRADES = ("whole", "more_general")
KINDS_BARRED_FROM_FULL = (
    "specified", "vacuous", "inhabitation_only", "axiom_discharged", "sorry_transitive",
    "warrant_empty",
)


class LedgerError(Exception):
    """The ledger text could not be read as a sequence of headline_scope lines."""


def tokenize(text: str) -> list[tuple[str, str]]:
    """Split Lean source into (kind, value) tokens, dropping comments.

    Kinds: 'str' (value is the decoded string), 'word' (identifiers, keywords and
    `#commands`), 'punct'. Block comments nest. A `--` inside a string is not a comment.
    """
    tokens: list[tuple[str, str]] = []
    i, n = 0, len(text)
    while i < n:
        c = text[i]
        if c.isspace():
            i += 1
        elif text.startswith("/-", i):
            depth, i = 1, i + 2
            while i < n and depth:
                if text.startswith("/-", i):
                    depth, i = depth + 1, i + 2
                elif text.startswith("-/", i):
                    depth, i = depth - 1, i + 2
                else:
                    i += 1
            if depth:
                raise LedgerError("unterminated block comment")
        elif text.startswith("--", i):
            while i < n and text[i] != "\n":
                i += 1
        elif c == '"':
            i += 1
            out = []
            while i < n and text[i] != '"':
                if text[i] == "\\" and i + 1 < n:
                    nxt = text[i + 1]
                    if nxt == "\n":
                        # Lean string gap: backslash, newline, then leading whitespace.
                        i += 2
                        while i < n and text[i] in " \t":
                            i += 1
                        continue
                    out.append({"n": "\n", "t": "\t"}.get(nxt, nxt))
                    i += 2
                else:
                    out.append(text[i])
                    i += 1
            if i >= n:
                raise LedgerError("unterminated string literal")
            i += 1
            tokens.append(("str", "".join(out)))
        elif c.isalpha() or c in "_#":
            j = i + 1
            while j < n and (text[j].isalnum() or text[j] in "_.'?!"):
                j += 1
            tokens.append(("word", text[i:j]))
            i = j
        elif text.startswith(":=", i):
            tokens.append(("punct", ":="))
            i += 2
        else:
            tokens.append(("punct", c))
            i += 1
    return tokens


def parse_ledger(text: str) -> tuple[list[dict], list[dict]]:
    """Return (entries, controls). Each is a dict with name, pillar, source, grade,
    detail and axioms. A line that follows `#guard_msgs ... in` is a control."""
    toks = tokenize(text)
    entries: list[dict] = []
    controls: list[dict] = []
    i, n = 0, len(toks)
    pending_control = False
    while i < n:
        kind, val = toks[i]
        if kind == "word" and val == "#guard_msgs":
            # `#guard_msgs (options)? in <command>`: the next command is a control.
            j = i + 1
            while j < n and toks[j] != ("word", "in"):
                if toks[j][0] == "word" and toks[j][1] == "headline_scope":
                    break
                j += 1
            if j < n and toks[j] == ("word", "in"):
                pending_control = True
                i = j + 1
                continue
            i += 1
            continue
        if not (kind == "word" and val == "headline_scope"):
            if kind == "word" and pending_control:
                # Some other command consumed the #guard_msgs.
                pending_control = False
            i += 1
            continue
        i += 1
        if i >= n or toks[i][0] != "word":
            raise LedgerError("headline_scope is not followed by a declaration name")
        rec = {"name": toks[i][1], "pillar": None, "source": None, "grade": None,
               "detail": "", "axioms": None}
        i += 1
        while i < n and toks[i] == ("punct", "("):
            if i + 2 >= n or toks[i + 1][0] != "word" or toks[i + 2] != ("punct", ":="):
                raise LedgerError(f"{rec['name']}: malformed argument")
            key = toks[i + 1][1]
            i += 3
            if key in ("pillar", "source"):
                if i >= n or toks[i][0] != "str":
                    raise LedgerError(f"{rec['name']}: {key} is not a string")
                rec[key] = toks[i][1]
                i += 1
            elif key == "grade":
                if i >= n or toks[i][0] != "word":
                    raise LedgerError(f"{rec['name']}: grade is not a keyword")
                rec["grade"] = toks[i][1]
                i += 1
                if i < n and toks[i][0] == "str":
                    rec["detail"] = toks[i][1]
                    i += 1
            elif key == "axioms":
                if i >= n or toks[i] != ("punct", "["):
                    raise LedgerError(f"{rec['name']}: axioms is not a list")
                i += 1
                axioms: list[str] = []
                while i < n and toks[i] != ("punct", "]"):
                    if toks[i][0] == "str":
                        axioms.append(toks[i][1])
                    elif toks[i] != ("punct", ","):
                        raise LedgerError(f"{rec['name']}: unexpected token in axioms")
                    i += 1
                if i >= n:
                    raise LedgerError(f"{rec['name']}: unterminated axioms list")
                i += 1
                rec["axioms"] = axioms
            else:
                raise LedgerError(f"{rec['name']}: unknown argument '{key}'")
            if i >= n or toks[i] != ("punct", ")"):
                raise LedgerError(f"{rec['name']}: argument '{key}' is not closed")
            i += 1
        (controls if pending_control else entries).append(rec)
        pending_control = False
    return entries, controls


def short(name: str) -> str:
    return name.rsplit(".", 1)[-1]


def proof_kinds(sorry_db: dict) -> dict[str, dict]:
    """Map a declaration's short name to its `.sorry-db` row. Rows are named
    'theorem <name>', 'lemma <name>' or 'def <name>'."""
    out: dict[str, dict] = {}
    for row in sorry_db.get("sorrys", []):
        name = row.get("name") or ""
        parts = name.split(" ", 1)
        if len(parts) == 2 and parts[0] in ("theorem", "lemma", "def", "instance", "abbrev"):
            out.setdefault(parts[1], row)
    return out


def check(ledger_text: str, criteria: dict, sorry_db: dict) -> dict:
    entries, controls = parse_ledger(ledger_text)
    findings: list[dict] = []
    info: list[dict] = []

    # Well-formedness that the Lean elaborator also enforces; repeated here so a ledger
    # that has not been built yet is still read correctly.
    for e in entries:
        for field in ("pillar", "source", "grade", "axioms"):
            if e[field] is None:
                findings.append({"check": "C0", "name": e["name"],
                                 "finding": f"line has no {field}"})
        if e["grade"] is not None and e["grade"] not in GRADES:
            findings.append({"check": "C0", "name": e["name"],
                             "finding": f"unknown grade '{e['grade']}'"})

    # C1 coverage, per pillar.
    wanted: dict[tuple[str, str], int] = {}
    for key, pillar in criteria.get("pillars", {}).items():
        for name in pillar.get("headline_theorems", []):
            wanted[(key, name)] = 0
    by_short: dict[str, list[dict]] = {}
    for e in entries:
        by_short.setdefault(short(e["name"]), []).append(e)
        k = (e["pillar"], short(e["name"]))
        if k in wanted:
            wanted[k] += 1
        else:
            other = [p for (p, nm) in wanted if nm == short(e["name"])]
            findings.append({
                "check": "C1", "name": e["name"],
                "finding": (f"ledger line has pillar '{e['pillar']}' but the criteria list it "
                            f"under {other}" if other else
                            "ledger line is not a headline theorem in docs/pillar-criteria.json"),
            })
    for (key, name), count in sorted(wanted.items()):
        if count == 0 and not any(e["pillar"] == key for e in by_short.get(name, [])):
            findings.append({"check": "C1", "name": name,
                             "finding": f"headline theorem of pillar '{key}' has no ledger line"})
        elif count > 1:
            findings.append({"check": "C1", "name": name,
                             "finding": f"headline theorem has {count} ledger lines"})

    # C2 grade gate against the proof-kind store; I1 information.
    kinds = proof_kinds(sorry_db)
    rows_joined = 0
    for e in entries:
        row = kinds.get(short(e["name"]))
        kind = row.get("proof_kind") if row else None
        e["proof_kind"] = kind
        if row:
            rows_joined += 1
        if e["grade"] in FULL_RESULT_GRADES and kind in KINDS_BARRED_FROM_FULL:
            findings.append({
                "check": "C2", "name": e["name"],
                "finding": f"graded '{e['grade']}' but .sorry-db classes it '{kind}'",
            })
        if e["axioms"] and kind == "genuine":
            info.append({
                "check": "I1", "name": e["name"],
                "note": (f"proof kind 'genuine' (a proof-form verdict) with "
                         f"{len(e['axioms'])} non-standard axiom(s) in the kernel closure"),
                "axioms": e["axioms"],
            })

    grades: dict[str, int] = {}
    for e in entries:
        key = e["grade"] or "(none)"
        grades[key] = grades.get(key, 0) + 1
    return {
        "entries": len(entries),
        "controls": len(controls),
        "headline_theorems_in_criteria": len(wanted),
        "sorry_db_rows_joined": rows_joined,
        "entries_with_empty_axiom_list": sum(1 for e in entries if e["axioms"] == []),
        "entries_with_axioms": sum(1 for e in entries if e["axioms"]),
        "grades": dict(sorted(grades.items())),
        "findings": findings,
        "info": info,
        "lines": [{k: e[k] for k in ("name", "pillar", "grade", "detail", "axioms",
                                     "proof_kind")} for e in entries],
    }


# ---------------------------------------------------------------------------------------
# Self-test: fixtures for every branch, each with a control that must change the verdict.
# ---------------------------------------------------------------------------------------

_FIX_CRITERIA = {"pillars": {
    "p1": {"headline_theorems": ["alpha", "beta"]},
    "p2": {"headline_theorems": ["gamma"]},
}}
_FIX_DB = {"sorrys": [
    {"name": "theorem alpha", "proof_kind": "genuine"},
    {"name": "theorem beta", "proof_kind": "inhabitation_only"},
    {"name": "theorem gamma", "proof_kind": "genuine"},
]}
_FIX_GOOD = r'''
/- A block comment with headline_scope Fake.one (pillar := "p1") inside /- nested -/ it. -/
-- headline_scope Fake.two (pillar := "p1")
namespace X
headline_scope NS.alpha
  (pillar := "p1") (source := "A -- not a comment (1999)")
  (grade := whole) (axioms := [])
headline_scope NS.beta (pillar := "p1") (source := "B")
  (grade := special_case "finite case") (axioms := [])
headline_scope NS.Deep.gamma (pillar := "p2") (source := "C, a long \
    source") (grade := conditional_on "NS.ax") (axioms := ["NS.ax", "NS.ax2"])
/-- error: headline_scope failed -/
#guard_msgs (whitespace := lax) in
headline_scope NS.alpha (pillar := "p1") (source := "A") (grade := whole) (axioms := ["NS.ax"])
assert_headline_scope_count 3
end X
'''


def _self_test() -> int:
    failures: list[str] = []

    def expect(label: str, cond: bool) -> None:
        print(("ok   " if cond else "FAIL ") + label)
        if not cond:
            failures.append(label)

    good = check(_FIX_GOOD, _FIX_CRITERIA, _FIX_DB)
    expect("good ledger: 3 entries, 1 control", good["entries"] == 3 and good["controls"] == 1)
    expect("good ledger: no findings", good["findings"] == [])
    expect("good ledger: comment text is not parsed as entries",
           all(not ln["name"].startswith("Fake.") for ln in good["lines"]))
    expect("good ledger: '--' inside a string is kept",
           parse_ledger(_FIX_GOOD)[0][0]["source"] == "A -- not a comment (1999)")
    expect("good ledger: string gap is joined",
           parse_ledger(_FIX_GOOD)[0][2]["source"] == "C, a long source")
    expect("good ledger: I1 lists the genuine line with axioms",
           [i["name"] for i in good["info"]] == ["NS.Deep.gamma"])

    # Negated control for coverage: drop one line, a C1 finding must appear.
    missing = _FIX_GOOD.replace('headline_scope NS.beta (pillar := "p1") (source := "B")\n'
                                '  (grade := special_case "finite case") (axioms := [])\n', "")
    r = check(missing, _FIX_CRITERIA, _FIX_DB)
    expect("missing line: C1 finding names beta",
           any(f["check"] == "C1" and f["name"] == "beta" for f in r["findings"]))

    # A line that is not a headline.
    extra = _FIX_GOOD.replace("assert_headline_scope_count 3",
                              'headline_scope NS.delta (pillar := "p1") (source := "D") '
                              "(grade := whole) (axioms := [])")
    r = check(extra, _FIX_CRITERIA, _FIX_DB)
    expect("extra line: C1 finding names NS.delta",
           any(f["check"] == "C1" and f["name"] == "NS.delta" for f in r["findings"]))

    # Wrong pillar key.
    wrong = _FIX_GOOD.replace('headline_scope NS.Deep.gamma (pillar := "p2")',
                              'headline_scope NS.Deep.gamma (pillar := "p1")')
    r = check(wrong, _FIX_CRITERIA, _FIX_DB)
    expect("wrong pillar: C1 findings for the line and for the uncovered headline",
           sum(1 for f in r["findings"] if f["check"] == "C1") == 2)

    # Duplicate line.
    dup = _FIX_GOOD.replace("assert_headline_scope_count 3",
                            'headline_scope NS.alpha (pillar := "p1") (source := "A") '
                            "(grade := whole) (axioms := [])")
    r = check(dup, _FIX_CRITERIA, _FIX_DB)
    expect("duplicate line: C1 finding says 2 ledger lines",
           any(f["check"] == "C1" and "2 ledger lines" in f["finding"] for f in r["findings"]))

    # C2: `whole` on a declaration the store classes inhabitation_only.
    gate = _FIX_GOOD.replace('(grade := special_case "finite case")', "(grade := whole)")
    r = check(gate, _FIX_CRITERIA, _FIX_DB)
    expect("grade gate: C2 finding for beta",
           any(f["check"] == "C2" and f["name"] == "NS.beta" for f in r["findings"]))
    # Negated control for C2: the same grade is clean once the store says genuine.
    db_ok = {"sorrys": [dict(r_, proof_kind="genuine") for r_ in _FIX_DB["sorrys"]]}
    r = check(gate, _FIX_CRITERIA, db_ok)
    expect("grade gate control: no C2 finding when the store says genuine",
           not any(f["check"] == "C2" for f in r["findings"]))

    # The control line must not be read as an entry: without #guard_msgs it becomes one.
    unguarded = _FIX_GOOD.replace("#guard_msgs (whitespace := lax) in\n", "")
    r = check(unguarded, _FIX_CRITERIA, _FIX_DB)
    expect("control detection: removing #guard_msgs turns the control into a duplicate",
           r["controls"] == 0 and any("2 ledger lines" in f["finding"] for f in r["findings"]))

    # Unknown grade and malformed input.
    r = check(_FIX_GOOD.replace("(grade := whole) (axioms := [])\nheadline_scope NS.beta",
                                "(grade := entire) (axioms := [])\nheadline_scope NS.beta"),
              _FIX_CRITERIA, _FIX_DB)
    expect("unknown grade: C0 finding", any(f["check"] == "C0" for f in r["findings"]))
    try:
        parse_ledger('headline_scope NS.alpha (pillar := "p1"')
        expect("malformed line raises", False)
    except LedgerError:
        expect("malformed line raises", True)
    r = check('headline_scope NS.alpha (pillar := "p1") (source := "A") (axioms := [])',
              _FIX_CRITERIA, _FIX_DB)
    expect("line without a grade: C0 finding, no crash",
           any(f["check"] == "C0" and "no grade" in f["finding"] for f in r["findings"]))
    try:
        parse_ledger('/- never closed\nheadline_scope NS.alpha')
        expect("unterminated comment raises", False)
    except LedgerError:
        expect("unterminated comment raises", True)

    print(f"\nself-test: {'PASS' if not failures else 'FAIL'} "
          f"({len(failures)} failure(s))")
    return 0 if not failures else 1


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n", 1)[0])
    ap.add_argument("--ledger", type=Path, default=DEFAULT_LEDGER)
    ap.add_argument("--criteria", type=Path, default=DEFAULT_CRITERIA)
    ap.add_argument("--sorry-db", type=Path, default=DEFAULT_SORRY_DB)
    ap.add_argument("--json", action="store_true", help="print the full report as JSON")
    ap.add_argument("--out", type=Path, help="also write the JSON report to this path")
    ap.add_argument("--self-test", action="store_true")
    args = ap.parse_args()

    if args.self_test:
        return _self_test()

    try:
        ledger_text = args.ledger.read_text(encoding="utf-8")
        criteria = json.loads(args.criteria.read_text(encoding="utf-8"))
        sorry_db = json.loads(args.sorry_db.read_text(encoding="utf-8"))
        report = check(ledger_text, criteria, sorry_db)
    except (OSError, json.JSONDecodeError, LedgerError) as exc:
        print(f"headline-scope-check: cannot read input: {exc}", file=sys.stderr)
        return 2

    def shown(path: Path) -> str:
        try:
            return str(path.resolve().relative_to(ROOT))
        except ValueError:
            return str(path)

    report["inputs"] = {"ledger": shown(args.ledger), "criteria": shown(args.criteria),
                        "sorry_db": shown(args.sorry_db)}
    if args.out:
        args.out.write_text(json.dumps(report, indent=1, ensure_ascii=False) + "\n",
                            encoding="utf-8")
    if args.json:
        print(json.dumps(report, indent=1, ensure_ascii=False))
    else:
        print(f"ledger lines: {report['entries']}  (negative controls: {report['controls']})")
        print(f"headline theorems in docs/pillar-criteria.json: "
              f"{report['headline_theorems_in_criteria']}")
        print(f"kernel-pure lines (empty axiom list): {report['entries_with_empty_axiom_list']}; "
              f"lines with project axioms: {report['entries_with_axioms']}")
        print("grades: " + ", ".join(f"{g} {c}" for g, c in report["grades"].items()))
        print(f".sorry-db rows joined: {report['sorry_db_rows_joined']}")
        for f in report["findings"]:
            print(f"FINDING {f['check']} {f['name']}: {f['finding']}")
        for i in report["info"]:
            print(f"info    {i['check']} {i['name']}: {i['note']}")
        print("result: " + ("clean" if not report["findings"] else
                            f"{len(report['findings'])} finding(s)"))
    return 0 if not report["findings"] else 1


if __name__ == "__main__":
    sys.exit(main())
