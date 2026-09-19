#!/usr/bin/env python3
"""detect-refuted-called-debt.py — kernel-refuted axioms still described as debt
(prop-2026-08-12-012, landed s905).

THE DEFECT. "Mathlib debt" and "kernel-refuted" are different states, and the
difference is the honest count. A theorem resting on DEBT is unproved: the
axiom is believed true and awaits construction. A theorem resting on a
REFUTED axiom is warrant-empty: `False` is derivable from its premise, so it
establishes nothing. `weighted_stepFun_L2_convergence` was refuted in s800 and
s801, but docstrings written before then still call it a "Mathlib-debt axiom".
Nothing in a build checks a docstring (feedback_docstring_is_a_proposition).
Deleting the axiom does not make the prose moot, either. Road-001 step D (s905)
rewrote ClampedIntegral.lean to say "Mathlib-debt axiom
`integralBounded_indicatorBdd_tendsto_axiom` (deleted s905)", which recreated
the defect for a RETIRED member. That is why the retired class is scanned too.

WHAT IT DOES. It loads the refuted set from `.refuted-axioms.json` directly:
`axioms[]` as live-refuted and `retired[]` as retired-refuted. It
deliberately does NOT use `_warrant_lib.registry_axiom_names`, which reads
`axioms[]` only and feeds the honest-count classifier; the registry itself
says `retired[]` must not feed the warrant-empty join. It then scans the raw
lines of PhysProof/**/*.lean for two classes of hit:

  NAMED    a line matching  (?i)mathlib[- ]debt|debt axiom|documented debt
           with a registry name, on an identifier boundary, within +-2 lines.
  UNNAMED  (advisory) (?i)PVM(-integration)?\\s+(mathlib[- ])?debt\\b, matched
           over each line joined to the next, so a phrase broken across the
           line break is caught. It runs on every file, whether or not the file
           names a refuted axiom. A phrase that is already on a NAMED hit line
           is not repeated here.

SUPPRESSION IS SAME-LINE ONLY. A hit is suppressed when every debt phrase on the
line is inside quotes (a correction note quoting the old wording), or when the
SAME line carries (?i)refut|yields_false|warrant-empty|corrected|not
(mathlib[- ])?debt. A window rule would mask mixed-vocabulary passages like
RiemannHypothesis.lean, where "kernel-refuted" sits a few lines below a live
"Mathlib-debt axioms" line. The +-2 window is used for NAME proximity only.

The debt regex needs a separator before "debt", so code identifiers such as
`mathlibDebtItems` and `MathLibDebt` never match it.

--mirrors adds a read-only advisory pass over the non-Lean copies of the same
defect: docs/*.md and root *.md under the NAMED rule; `.axiom-stratification.json`
entries that name a registry member at level_name 'Mathlib Debt'; and
`.mathlib-contributions.json` entries that link a registry member. JOURNAL/,
heartbeats.md (historical records) and Papers/ (published; they have their own
revision process) are excluded.

REPORT-FORM. Exits 0 in report mode, and 2 when the registry is missing,
unparseable or yields zero names (cannot-tell is never compliant: a missing
registry must not print "0 hits"). --gate exits 1 on any unsuppressed NAMED
hit. Nothing wires --gate yet; it waits for three clean runs
(project_gates_that_cannot_fail).

This is the prose half of prop-2026-08-12-014. Its closure half was superseded
by `.refuted-axioms.json` + `detect-warrant-empty.py` (s887/s888).

Usage:
  python3 scripts/detect-refuted-called-debt.py              # report table
  python3 scripts/detect-refuted-called-debt.py --mirrors    # + non-Lean mirrors
  python3 scripts/detect-refuted-called-debt.py --json       # JSON to stdout
  python3 scripts/detect-refuted-called-debt.py --out PATH   # JSON to PATH too
  python3 scripts/detect-refuted-called-debt.py --gate       # exit 1 on named hits
  python3 scripts/detect-refuted-called-debt.py --self-test
"""

from __future__ import annotations

import argparse
import datetime
import json
import os
import re
import sys
import tempfile
from pathlib import Path
from typing import Dict, Iterable, List, Optional, Sequence, Tuple

REPO_ROOT = Path(__file__).resolve().parent.parent
REGISTRY_PATH = REPO_ROOT / ".refuted-axioms.json"
LEAN_ROOT = REPO_ROOT / "PhysProof"
STRAT_PATH = REPO_ROOT / ".axiom-stratification.json"
CONTRIB_PATH = REPO_ROOT / ".mathlib-contributions.json"

# Historical records: rewriting them would falsify the record.
MIRROR_EXCLUDED_ROOT_MD = {"heartbeats.md"}

DEBT_RE = re.compile(r"mathlib[- ]debt|debt axiom|documented debt", re.I)
UNNAMED_RE = re.compile(r"PVM(-integration)?\s+(mathlib[- ])?debt\b", re.I)
CORRECTION_RE = re.compile(
    r"refut|yields_false|warrant-empty|corrected|not (mathlib[- ])?debt", re.I)
# Quoted spans on one line. An ASCII single quote counts only when it is not
# glued to a word character, so Lean primes (`f'`, `x'`) are not quotes.
QUOTED_RE = re.compile(r"\"[^\"\n]*\"|“[^”\n]*”|‘[^’\n]*’|(?<![\w'])'[^'\n]*'(?![\w'])")
# The leader stripped from the NEXT line before joining (UNNAMED class): a
# `--` line comment, a docstring or comment opener or closer, or a bullet.
LEADER_RE = re.compile(r"^\s*(?:/--|/-!|/-|-/|--+|\*+)?\s*")

NAME_WINDOW = 2


class RegistryError(Exception):
    """The registry cannot be read or names nothing. It is fatal: exit 2."""


# ── registry ────────────────────────────────────────────────────────────────
def load_registry(path: Path) -> List[Dict]:
    """[{name, status, refuted_session}] from axioms[] (live-refuted) and
    retired[] (retired-refuted). Raises RegistryError when the file is missing,
    is unparseable, or yields zero names."""
    try:
        with open(path, encoding="utf-8") as fh:
            data = json.load(fh)
    except OSError as e:
        raise RegistryError(f"cannot read {path}: {e}") from e
    except json.JSONDecodeError as e:
        raise RegistryError(f"cannot parse {path}: {e}") from e
    if not isinstance(data, dict):
        raise RegistryError(f"{path}: top level is not an object")
    out: List[Dict] = []
    seen = set()
    for key, status in (("axioms", "live-refuted"), ("retired", "retired-refuted")):
        for entry in data.get(key) or []:
            if not isinstance(entry, dict):
                continue
            name = str(entry.get("name") or "").strip()
            if not name or name in seen:
                continue
            seen.add(name)
            out.append({"name": name, "status": status,
                        "refuted_session": entry.get("refuted_session")})
    if not out:
        raise RegistryError(f"{path}: registry yields zero names")
    return out


def _name_patterns(entries: Sequence[Dict]) -> List[Tuple[Dict, re.Pattern]]:
    # Identifier boundary: not glued to a word character or a prime on either
    # side. A leading `.` is allowed (a qualified mention names the same axiom),
    # so `X_refuted` and `notX` never count as naming X.
    return [(e, re.compile(r"(?<![\w'])" + re.escape(e["name"]) + r"(?![\w'])"))
            for e in entries]


# ── suppression (same line only) ───────────────────────────────────────────
def _quoted_spans(text: str) -> List[Tuple[int, int]]:
    return [(m.start(), m.end()) for m in QUOTED_RE.finditer(text)]


def _inside(span: Tuple[int, int], spans: Iterable[Tuple[int, int]]) -> bool:
    return any(a <= span[0] and span[1] <= b for a, b in spans)


def suppression_reason(line: str, phrase_spans: Sequence[Tuple[int, int]],
                       quote_text: Optional[str] = None) -> Optional[str]:
    """'correction-marker' or 'quoted' or None. `phrase_spans` index into
    `quote_text` (defaults to `line`); the correction marker is read off `line`."""
    if CORRECTION_RE.search(line):
        return "correction-marker"
    qspans = _quoted_spans(quote_text if quote_text is not None else line)
    if phrase_spans and all(_inside(s, qspans) for s in phrase_spans):
        return "quoted"
    return None


# ── the production scan ────────────────────────────────────────────────────
def scan_text(relpath: str, text: str, entries: Sequence[Dict],
              suppress: bool = True) -> List[Dict]:
    """Every NAMED and UNNAMED hit in one file. `suppress=False` is the
    self-test's runtime mutant: it disables suppression without editing code."""
    lines = text.splitlines()
    pats = _name_patterns(entries)
    hits: List[Dict] = []
    named_lines = set()

    for i, line in enumerate(lines):
        spans = [(m.start(), m.end()) for m in DEBT_RE.finditer(line)]
        if not spans:
            continue
        lo, hi = max(0, i - NAME_WINDOW), min(len(lines), i + NAME_WINDOW + 1)
        found: List[Dict] = []
        for entry, pat in pats:
            if any(pat.search(lines[j]) for j in range(lo, hi)):
                found.append(entry)
        if not found:
            continue
        named_lines.add(i)
        reason = suppression_reason(line, spans) if suppress else None
        hits.append({
            "file": relpath, "line": i + 1, "end_line": i + 1, "class": "named",
            "names": [e["name"] for e in found],
            "status": {e["name"]: e["status"] for e in found},
            "suppressed": reason is not None, "suppress_reason": reason,
            "text": line.strip()[:240],
        })

    for i, line in enumerate(lines):
        nxt = LEADER_RE.sub("", lines[i + 1], count=1) if i + 1 < len(lines) else ""
        joined = line + " " + nxt
        matches = [m for m in UNNAMED_RE.finditer(joined) if m.start() < len(line)]
        if not matches:
            continue
        spans_break = any(m.end() > len(line) for m in matches)
        end = i + 1 if spans_break else i
        if any(k in named_lines for k in range(i, end + 1)):
            continue  # the same phrase is already a NAMED hit
        reason = None
        if suppress:
            marker_text = line + (" " + nxt if spans_break else "")
            reason = suppression_reason(marker_text,
                                        [(m.start(), m.end()) for m in matches],
                                        quote_text=joined)
        hits.append({
            "file": relpath, "line": i + 1, "end_line": end + 1, "class": "unnamed",
            "names": [], "status": {},
            "suppressed": reason is not None, "suppress_reason": reason,
            "text": (line.strip() + (" / " + nxt.strip() if spans_break else ""))[:240],
        })

    hits.sort(key=lambda h: (h["line"], h["class"]))
    return hits


def scan_files(files: Iterable[Tuple[str, str]], entries: Sequence[Dict],
               suppress: bool = True) -> List[Dict]:
    out: List[Dict] = []
    for rel, text in files:
        out.extend(scan_text(rel, text, entries, suppress=suppress))
    return out


def lean_files(root: Path = LEAN_ROOT) -> List[Tuple[str, str]]:
    out = []
    for p in sorted(root.rglob("*.lean")):
        try:
            out.append((str(p.relative_to(REPO_ROOT)), p.read_text(encoding="utf-8")))
        except (OSError, UnicodeDecodeError):
            continue
    return out


# ── mirrors (advisory, read-only) ─────────────────────────────────────────
def mirror_markdown_files(root: Path = REPO_ROOT) -> List[Tuple[str, str]]:
    paths = sorted((root / "docs").glob("*.md")) + sorted(
        p for p in root.glob("*.md") if p.name not in MIRROR_EXCLUDED_ROOT_MD)
    out = []
    for p in paths:
        try:
            out.append((str(p.relative_to(root)), p.read_text(encoding="utf-8")))
        except (OSError, UnicodeDecodeError):
            continue
    return out


def stratification_mirrors(strat: Optional[Dict], entries: Sequence[Dict]) -> List[Dict]:
    status = {e["name"]: e["status"] for e in entries}
    out = []
    for a in (strat or {}).get("axioms") or []:
        name = str(a.get("name") or "")
        if name in status and a.get("level_name") == "Mathlib Debt":
            out.append({"surface": ".axiom-stratification.json", "name": name,
                        "registry_status": status[name], "level": a.get("level"),
                        "level_name": a.get("level_name"), "reason": a.get("reason")})
    return out


def contribution_mirrors(contrib: Optional[Dict], entries: Sequence[Dict]) -> List[Dict]:
    status = {e["name"]: e["status"] for e in entries}
    out = []
    for c in (contrib or {}).get("entries") or []:
        linked = [str(x) for x in (c.get("linked_axioms") or [])]
        members = sorted({n for n in [str(c.get("name") or "")] + linked if n in status})
        if members:
            out.append({"surface": ".mathlib-contributions.json",
                        "entry": c.get("name"), "members": members,
                        "registry_status": {n: status[n] for n in members},
                        "status": c.get("status"), "pr": c.get("pr")})
    return out


def _load_optional_json(path: Path) -> Optional[Dict]:
    try:
        with open(path, encoding="utf-8") as fh:
            return json.load(fh)
    except (OSError, json.JSONDecodeError):
        return None


# ── report ─────────────────────────────────────────────────────────────────
def summarize(hits: Sequence[Dict]) -> Dict:
    named = [h for h in hits if h["class"] == "named"]
    unnamed = [h for h in hits if h["class"] == "unnamed"]
    return {
        "named_line_hits": len(named),
        "named_name_hits": sum(len(h["names"]) for h in named),
        "named_unsuppressed": sum(1 for h in named if not h["suppressed"]),
        "named_suppressed": sum(1 for h in named if h["suppressed"]),
        "named_files": len({h["file"] for h in named}),
        "unnamed_hits": len(unnamed),
        "unnamed_unsuppressed": sum(1 for h in unnamed if not h["suppressed"]),
        "unnamed_files": len({h["file"] for h in unnamed if not h["suppressed"]}),
    }


def gate_code(hits: Sequence[Dict]) -> int:
    """1 when any NAMED hit is unsuppressed. UNNAMED hits are advisory."""
    return 1 if any(h["class"] == "named" and not h["suppressed"] for h in hits) else 0


def _print_table(report: Dict) -> None:
    s = report["summary"]
    reg = report["registry"]
    live = sum(1 for e in reg if e["status"] == "live-refuted")
    print(f"refuted-called-debt: registry {live} live + {len(reg) - live} retired "
          f"= {len(reg)} name(s) · {report['lean_files_scanned']} .lean files scanned")
    print(f"NAMED (debt phrase + registry name within ±{NAME_WINDOW} lines): "
          f"{s['named_line_hits']} line-hits ({s['named_name_hits']} name-hits) in "
          f"{s['named_files']} files — {s['named_unsuppressed']} unsuppressed, "
          f"{s['named_suppressed']} suppressed")
    for h in report["hits"]:
        if h["class"] != "named":
            continue
        tag = "FLAG" if not h["suppressed"] else "ok  "
        names = ", ".join(f"{n} [{h['status'][n].split('-')[0]}]" for n in h["names"])
        why = f"  (suppressed: {h['suppress_reason']})" if h["suppressed"] else ""
        print(f"  {tag}  {h['file']}:{h['line']}  {names}{why}")
    print(f"UNNAMED advisory (PVM(-integration) (Mathlib-)debt, no registry name "
          f"in window): {s['unnamed_unsuppressed']} unsuppressed in "
          f"{s['unnamed_files']} files ({s['unnamed_hits'] - s['unnamed_unsuppressed']} "
          f"suppressed)")
    for h in report["hits"]:
        if h["class"] != "unnamed":
            continue
        tag = "FLAG" if not h["suppressed"] else "ok  "
        ln = f"{h['line']}" + (f"-{h['end_line']}" if h["end_line"] != h["line"] else "")
        why = f"  (suppressed: {h['suppress_reason']})" if h["suppressed"] else ""
        print(f"  {tag}  {h['file']}:{ln}{why}")
    if "mirrors" in report:
        m = report["mirrors"]
        print("MIRRORS (advisory; JOURNAL/, heartbeats.md, Papers/ excluded):")
        for h in m["markdown"]:
            tag = "FLAG" if not h["suppressed"] else "ok  "
            print(f"  {tag}  {h['file']}:{h['line']}  {', '.join(h['names'])}")
        for r in m["stratification"]:
            print(f"  FLAG  {r['surface']}  {r['name']} [{r['registry_status']}] "
                  f"at level {r['level']} '{r['level_name']}'")
        for r in m["contributions"]:
            print(f"  FLAG  {r['surface']}  entry {r['entry']} links "
                  f"{', '.join(r['members'])} (status {r['status']})")
        for note in m["absent"]:
            print(f"  (absent: {note})")


def build_report(entries: List[Dict], files: List[Tuple[str, str]],
                 mirrors: bool) -> Dict:
    hits = scan_files(files, entries)
    report = {
        "generated": datetime.datetime.now(datetime.timezone.utc)
                     .strftime("%Y-%m-%dT%H:%M:%SZ"),
        "registry": entries,
        "lean_files_scanned": len(files),
        "summary": summarize(hits),
        "hits": hits,
    }
    if mirrors:
        strat = _load_optional_json(STRAT_PATH)
        contrib = _load_optional_json(CONTRIB_PATH)
        md_hits = [h for h in scan_files(mirror_markdown_files(), entries)
                   if h["class"] == "named"]
        report["mirrors"] = {
            "markdown": md_hits,
            "stratification": stratification_mirrors(strat, entries),
            "contributions": contribution_mirrors(contrib, entries),
            "absent": [p.name for p, d in ((STRAT_PATH, strat), (CONTRIB_PATH, contrib))
                       if d is None],
        }
    return report


def run(registry_path: Path, json_out: bool, out_path: Optional[str],
        gate: bool, mirrors: bool, files: Optional[List[Tuple[str, str]]] = None) -> int:
    try:
        entries = load_registry(registry_path)
    except RegistryError as e:
        print(f"refuted-called-debt: {e} — cannot-tell is not compliant", file=sys.stderr)
        return 2
    if files is None:
        files = lean_files()
    if not files:
        print(f"refuted-called-debt: no .lean files under {LEAN_ROOT} — the "
              "instrument has no subject", file=sys.stderr)
        return 2
    report = build_report(entries, files, mirrors)
    if out_path:
        with open(out_path, "w", encoding="utf-8") as fh:
            json.dump(report, fh, indent=2)
            fh.write("\n")
    if json_out:
        print(json.dumps(report, indent=2))
    else:
        _print_table(report)
    return gate_code(report["hits"]) if gate else 0


# ── self-test: fixture registry + in-memory files, production scan ─────────
FIXTURE_REGISTRY = {
    "axioms": [{"name": "live_bad_axiom", "refuted_session": 800}],
    "retired": [{"name": "gone_axiom", "refuted_session": 803, "deleted_session": 905}],
}

# (label, file text, expected (class, line, suppressed) tuples). Every fixture is
# its own file, so windows never interact across fixtures.
FIXTURES = [
    ("same-line", "-- `live_bad_axiom` is a Mathlib-debt axiom.\n",
     [("named", 1, False)]),
    ("name-next-line", "/-- the documented debt of this chain\nis `live_bad_axiom`. -/\n",
     [("named", 1, False)]),
    ("retired-name", "-- Mathlib-debt axiom `gone_axiom` (deleted s905)\n",
     [("named", 1, False)]),
    ("refuted-4-lines-away",
     "both Mathlib-debt axioms (`live_bad_axiom`) in the\nstatement.\nfiller\nfiller\n"
     "its statement carried both kernel-refuted PVM axioms\n",
     [("named", 1, False)]),
    ("refuted-next-line",
     "the Mathlib-debt axiom `live_bad_axiom` stays in the closure\n"
     "and was kernel-refuted in s800\n",
     [("named", 1, False)]),
    ("unnamed-split",
     "-- every link pinned against BOTH PVM\n-- Mathlib-debt axioms. The chain\n",
     [("unnamed", 1, False)]),
    ("unnamed-inline", "the PVM debt axiom is retired here\n",
     [("unnamed", 1, False)]),
    ("unnamed-second-line", "an unrelated first line\nthe PVM debt axiom is retired here\n",
     [("unnamed", 2, False)]),
    ("suppress-quoted-refuted",
     "This note called `live_bad_axiom` a\n\"Mathlib-debt axiom\"; sessions 800-801 REFUTED it\n",
     [("named", 2, True)]),
    ("suppress-not-debt",
     "through the `live_bad_axiom` axiom, and that axiom is\n"
     "KERNEL-REFUTED, not Mathlib debt: see the countermodel\n",
     [("named", 2, True)]),
    ("suppress-quoted-only",
     "`live_bad_axiom` was once filed as a \"documented debt\" item\n",
     [("named", 1, True)]),
    ("partly-quoted",
     "`live_bad_axiom`: once a \"documented debt\" item, still a Mathlib-debt axiom\n",
     [("named", 1, False)]),
    ("name-3-lines-away",
     "a Mathlib-debt axiom\nfiller\nfiller\n`live_bad_axiom`\n",
     []),
    ("identifier-boundary",
     "-- Mathlib-debt: `notlive_bad_axiom` and `live_bad_axiomX` and live_bad_axiom'\n",
     []),
    ("code-identifier",
     "def mathlibDebtItems : List String := [\"live_bad_axiom\"]  -- MathLibDebt\n",
     []),
    ("unnamed-suppressed", "the \"PVM Mathlib-debt axioms\" (CORRECTED s830)\n",
     [("unnamed", 1, True)]),
    ("unnamed-dedup-named",
     "the two PVM-integration Mathlib-debt axioms (`live_bad_axiom`)\n",
     [("named", 1, False)]),
]
MUTANT_FLIPS = ("suppress-quoted-refuted", "suppress-not-debt",
                "suppress-quoted-only", "unnamed-suppressed")


def self_test() -> int:
    failures = 0

    def check(label: str, cond: bool, why: str) -> None:
        nonlocal failures
        failures += 0 if cond else 1
        print(f"  {'PASS' if cond else 'FAIL'}  {label:26s} ({why})")

    with tempfile.TemporaryDirectory() as td:
        reg_path = Path(td) / "registry.json"
        reg_path.write_text(json.dumps(FIXTURE_REGISTRY), encoding="utf-8")
        entries = load_registry(reg_path)
        check("fixture-registry", [e["status"] for e in entries]
              == ["live-refuted", "retired-refuted"],
              "axioms[] loads live, retired[] loads retired")

        by_label: Dict[str, List[Dict]] = {}
        for label, text, expected in FIXTURES:
            got = scan_text(label, text, entries)
            by_label[label] = got
            shape = [(h["class"], h["line"], h["suppressed"]) for h in got]
            check(label, shape == expected, f"expected {expected}, got {shape}")

        def first(label: str) -> Dict:
            return (by_label.get(label) or [{}])[0]

        check("retired-status", first("retired-name").get("status")
              == {"gone_axiom": "retired-refuted"},
              "a retired member is reported as retired-refuted")
        check("split-span", first("unnamed-split").get("end_line") == 2,
              "a phrase broken across the line break reports both lines")
        check("reason-quoted",
              first("suppress-quoted-only").get("suppress_reason") == "quoted",
              "a quote alone suppresses, and says so")
        check("reason-marker",
              first("suppress-not-debt").get("suppress_reason") == "correction-marker",
              "'not Mathlib debt' is a same-line correction marker")

        # --gate: 1 on an unsuppressed NAMED hit; 0 when only suppressed NAMED
        # and UNNAMED hits remain (UNNAMED is advisory).
        check("gate-fires", gate_code(by_label["same-line"]) == 1,
              "an unsuppressed named hit fails the gate")
        check("gate-quiet", gate_code(by_label["suppress-not-debt"]
                                      + by_label["unnamed-inline"]) == 0,
              "suppressed named + unnamed advisory do not fail the gate")

        # Mutant: suppression OFF at runtime. The suppress fixtures must flip.
        flipped = all(
            any(not h["suppressed"] for h in scan_text(label, text, entries, suppress=False))
            for label, text, _ in FIXTURES if label in MUTANT_FLIPS)
        check("mutant-no-suppression", flipped,
              "with suppression disabled every suppress fixture flips to FLAG")

        # Must-error: missing, unparseable, empty, and nameless registries.
        empty = Path(td) / "empty.json"
        empty.write_text(json.dumps({"axioms": [], "retired": []}), encoding="utf-8")
        nameless = Path(td) / "nameless.json"
        nameless.write_text(json.dumps({"axioms": [{"file": "x"}]}), encoding="utf-8")
        broken = Path(td) / "broken.json"
        broken.write_text("{not json", encoding="utf-8")
        missing = Path(td) / "absent.json"
        sink = open(os.devnull, "w")
        old_err, sys.stderr = sys.stderr, sink
        try:
            codes = {p.name: run(p, json_out=False, out_path=None, gate=False,
                                 mirrors=False, files=[("f.lean", "")])
                     for p in (empty, nameless, broken, missing)}
        finally:
            sys.stderr = old_err
            sink.close()
        check("must-error", all(c == 2 for c in codes.values()),
              f"empty/nameless/unparseable/missing registry exits 2: {codes}")

        # Mirrors: registry members at 'Mathlib Debt' and linked PR entries only.
        strat = {"axioms": [
            {"name": "live_bad_axiom", "level": 2, "level_name": "Mathlib Debt"},
            {"name": "gone_axiom", "level": 3, "level_name": "Physics Standard"},
            {"name": "honest_axiom", "level": 2, "level_name": "Mathlib Debt"}]}
        contrib = {"entries": [
            {"name": "some_pr", "linked_axioms": ["gone_axiom", "other"], "status": "drafted"},
            {"name": "unrelated_pr", "linked_axioms": ["honest_axiom"], "status": "drafted"}]}
        sm = stratification_mirrors(strat, entries)
        cm = contribution_mirrors(contrib, entries)
        check("mirror-stratification", [r["name"] for r in sm] == ["live_bad_axiom"],
              "only a registry member at level_name 'Mathlib Debt' is a mirror hit")
        check("mirror-contributions", [r["entry"] for r in cm] == ["some_pr"]
              and cm[0]["members"] == ["gone_axiom"],
              "an entry linking a registry member is a mirror hit; others are not")

    # Real-subject guard: the instrument must see its real inputs.
    try:
        real = load_registry(REGISTRY_PATH)
        check("real-registry", len(real) >= 1, f"{len(real)} name(s) in the live registry")
    except RegistryError as e:
        check("real-registry", False, str(e))
    check("real-tree", any(LEAN_ROOT.rglob("*.lean")),
          f"at least one .lean file under {LEAN_ROOT.name}/")

    print(f"  {'all fixtures pass' if not failures else str(failures) + ' fixture(s) FAILED'}")
    return 1 if failures else 0


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--json", action="store_true", help="JSON report to stdout")
    ap.add_argument("--out", help="also write the JSON report to this path")
    ap.add_argument("--gate", action="store_true",
                    help="exit 1 on any unsuppressed NAMED hit")
    ap.add_argument("--mirrors", action="store_true",
                    help="advisory pass over docs/*.md, root *.md, "
                         ".axiom-stratification.json, .mathlib-contributions.json")
    ap.add_argument("--registry", default=str(REGISTRY_PATH), help=argparse.SUPPRESS)
    ap.add_argument("--self-test", action="store_true")
    args = ap.parse_args()
    if args.self_test:
        return self_test()
    return run(Path(args.registry), args.json, args.out, args.gate, args.mirrors)


if __name__ == "__main__":
    sys.exit(main())
