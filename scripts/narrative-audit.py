#!/usr/bin/env python3
"""narrative-audit.py — coverage + drift audit for dashboard node narratives.

Born from the s611 node-graph narrative audit. A node's narrative (the prose the
dashboard inspection panel renders) is a *photograph*: true the day it is written,
and quietly aging the moment a sorry closes or an axiom is added underneath it.
This tool turns the same scanner discipline the proofs already get onto the prose
that describes them.

Two checks:

  COVERAGE — every node in the graph (.sorry-db `nodes`) should have a narrative,
    via either a Lean /- NARRATIVE -/ block (surfaced through .references-db) or a
    .narratives-db entry. A node with neither renders a bare status with no account
    of what it formalizes. (This is the gap the s611 audit closed: 241 → 270/270.)

  DRIFT — a narrative that makes an explicit formalization-status claim ("zero
    sorrys", "5-axiom skeleton", "fully proved", "three permanent sorrys") is
    checked against the file's ACTUAL counts. Two directions:
      OVERCLAIM (high): the narrative hides reality — says fewer/zero sorrys or
        axioms than the file actually has. The dashboard is asserting something is
        proved when it is not. This is the honesty-critical case.
      UNDERCLAIM (medium): the narrative is pessimistic — claims more open sorrys
        than remain (work closed underneath it). Stale, worth refreshing.

The narrative checked is the EFFECTIVE one the dashboard shows: .narratives-db
(primary /api/narratives) takes precedence over .references-db (the Lean-block
fallback), matching shell.js renderDetail().

Counts are read from the file with comments stripped, so a `sorry`/`axiom` inside a
docstring (e.g. Wheeler/Thermodynamics naming the inherited margolus_levitin axiom)
does not register as a real proof-term — the s611 audit's own cross-check tripped
on exactly that, so the lesson is baked in here.

Usage:
  python3 scripts/narrative-audit.py            # full report (exit 0)
  python3 scripts/narrative-audit.py --check     # terse one-line summary
  python3 scripts/narrative-audit.py --strict    # exit 1 on coverage gap OR overclaim
  python3 scripts/narrative-audit.py --drift-only # skip coverage, show drift only
"""
from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path
from typing import Dict, List, Optional, Tuple

ROOT = Path(__file__).resolve().parent.parent
SORRY_DB = ROOT / ".sorry-db"
NARRATIVES_DB = ROOT / ".narratives-db"
REFERENCES_DB = ROOT / ".references-db"

sys.path.insert(0, str(Path(__file__).resolve().parent))
from _lean_comments import strip_comments_and_strings  # noqa: E402

NUM_WORDS = {
    "zero": 0, "no": 0, "single": 1, "one": 1, "two": 2, "three": 3, "four": 4, "five": 5,
    "six": 6, "seven": 7, "eight": 8, "nine": 9, "ten": 10, "eleven": 11, "twelve": 12,
}
_NUM_ALT = r"\d+|" + "|".join(k for k in NUM_WORDS if k != "no")

# A number that DIRECTLY quantifies the target word — at most 2 short words
# between them. A word-window (not a char-window) is what makes "zero axioms and
# three sorrys" bind "three" to "sorrys" (the "zero…sorr" path has 3 intervening
# words and is rejected) rather than the nearest-leftmost number. `\baxioms?\b`
# (not bare "axiom") excludes "axiomatic" / "axiomatized" prose.
_SORRY_N = re.compile(rf"\b({_NUM_ALT})\s+(?:[\w'\-]+\s+){{0,2}}?[`'\"*_]?sorr(?:y|ies|ys)\b", re.I)
_AXIOM_N = re.compile(rf"\b({_NUM_ALT})\s+(?:[\w'\-]+\s+){{0,2}}?[`'\"*_]?axioms?\b", re.I)
# (optional ``[`'"*_]?`` before the target word: lets the count bind through
# markdown/code punctuation — "three `sorry`s", "two **axioms**" — so the real
# count is read instead of falling through to a zero-phrase, 2026-06-29.)
# Zero-ish phrasings without a leading number word.
# "axiom-clean"/"sorry-clean" are the project's OWN preferred phrasing for a
# zero-local-axiom / zero-sorry file (4+ live narratives use "axiom-clean"). They
# must trigger the same zero-claim → OVERCLAIM check as "axiom-free", else a file
# that loses axiom-free status while keeping an "axiom-clean" narrative publishes
# a false zero-axiom claim straight past the deploy gate. Safe because
# actual_counts() counts only LOCAL `^axiom` decls, so "axiom-clean over the three
# standard logical axioms" correctly maps to zero local axioms (audit 2026-06-16, #4).
_SORRY_ZERO = re.compile(r"sorry-free|sorry-clean|free of[\w\s]{0,18}?sorr(?:y|ies|ys)|without[\w\s]{0,15}?sorr(?:y|ies|ys)", re.I)
_AXIOM_ZERO = re.compile(r"axiom-free|axiom-clean|free of[\w\s]{0,18}?axioms?\b|without[\w\s]{0,15}?axioms?\b", re.I)
_FULLY_PROVED = re.compile(r"\b(fully|completely)\s+(proved|proven|formali[sz]ed)\b", re.I)


def strip_comments(txt: str) -> str:
    """Remove /- ... -/ block comments, -- line comments, AND string literals,
    so only real code tokens remain — via the shared nested-aware scanner in
    `_lean_comments` (Lean block comments NEST; the old `/-.*?-/` regex stripped
    only to the first `-/`, and stripping comments before strings let a string
    containing `/-` open a phantom comment). The string strip matters:
    ProofStatus display labels like \"sorry'd\" and the `sorryD` constructor
    would otherwise be miscounted as real proof-term sorrys
    (ConstructiveProofChain tripped exactly this)."""
    return strip_comments_and_strings(txt)


def actual_counts(path: Path) -> Tuple[int, int]:
    body = strip_comments(path.read_text(encoding="utf-8", errors="replace"))
    sorrys = len(re.findall(r"\bsorr(?:y|ies|ys)\b", body))
    # `axiom` may carry modifiers: private/protected/noncomputable/scoped/local.
    # Missing them undercounts (a `private axiom` blind spot would let a "zero
    # axioms" narrative escape the overclaim check).
    axioms = len(re.findall(
        r"(?m)^\s*(?:(?:private|protected|noncomputable|scoped|local)\s+)*axiom\s+", body))
    return sorrys, axioms


def _num(tok: str) -> Optional[int]:
    tok = tok.lower()
    return int(tok) if tok.isdigit() else NUM_WORDS.get(tok)


# A count in a HISTORICAL / contrastive clause is not a current-status claim —
# "the now-stale narrative claiming four sorrys", "previously carried 6", etc.
_PAST_CTX = re.compile(
    r"\b(stale|previously|formerly|outdated|no longer|used to|contrary|"
    r"claim(?:ed|ing)|retir(?:ed|es|ing)|once (?:carried|had|held)|"
    r"prior|old narrative|earlier (?:narrative|version)|was|were)\b", re.I)
# "All N declarations carrying `sorry` are marked done / now discharged" is a
# RESOLVED-count claim: it asserts 0 open sorrys, not N open. Mapping it to 0
# (rather than skipping it) keeps both directions checked — a clean file reads
# clean, while "all done" prose over a file that still carries tokens is an
# OVERCLAIM. Anchored right after the sorry token so "N sorrys remain; work is
# done elsewhere" cannot bind. (2026-07-03)
_RESOLVED_POST = re.compile(
    r"^[`'\"\)\]\s]*(?:are|is|were|was|have\s+been|has\s+been)?\s*(?:all\s+)?"
    r"(?:now\s+|already\s+)?(?:marked\s+|being\s+)?"
    r"(?:done|discharged|proved|proven|closed|resolved|retired)\b", re.I)
# "axiom" is overloaded in physics/math prose: the WIGHTMAN axioms, LEAN's
# standard axioms, the FIELD/GROUP axioms — none are local `axiom` declarations.
_DOMAIN_WORDS = {
    "standard", "wightman", "haag", "kastler", "peano", "zfc", "euclid",
    "kolmogorov", "osterwalder", "os", "group", "field", "ring", "probability",
    "order", "lean", "lean's", "kernel", "dirac", "eilenberg",
}


def _excluded(narr: str, m: "re.Match", kind: str) -> bool:
    pre = narr[max(0, m.start() - 45):m.start()].lower()
    if _PAST_CTX.search(pre):
        return True
    if kind == "sorry":
        # "five are sorry-free": the count binds to DECLARATIONS, not sorrys —
        # the sorry-status claim is the "-free" suffix (0 open), which the
        # _SORRY_ZERO fallback then reads correctly. (2026-07-03)
        if re.match(r"-\s*(?:free|clean)\b", narr[m.end():m.end() + 8], re.I):
            return True
    if kind == "axiom":
        # "rules out / checks against / locks against N axioms" — meta-tooling
        # prose describing what a guard REJECTS, not axioms the file declares.
        # (2026-07-03; AssertPureKernel tripped this)
        if re.search(r"\b(rul\w*|forbid\w*|exclud\w*|check\w*|lock\w*|permit\w*|"
                     r"allow\w*|reject\w*)\s+(?:[\w'\-]+\s+){0,3}?$", pre):
            return True
        seg = narr[m.start():m.end()].lower()
        wb = re.search(r"(\w+'?s?)\s+axioms?\b", seg)        # word right before "axiom"
        if wb and wb.group(1) in _DOMAIN_WORDS:
            return True
        if re.match(r"\s+[A-Z0-9]", narr[m.end():m.end() + 5]):  # "axioms W0-W7"
            return True
        # "satisfying/obeying/defining N axioms" = the mathematical defining
        # CONDITIONS of a structure (e.g. a connection form's two axioms), not
        # local `axiom` declarations. You satisfy a math axiom; you don't satisfy
        # a Lean `axiom` decl. (2026-06-29)
        if re.search(r"\b(satisf|obey|defin|fulfil|impos)\w*\s+(?:[\w'\-]+\s+){0,3}?$", pre):
            return True
        # "N axioms constraining/governing/characterizing X" — axioms as the
        # mathematical CONDITIONS a structure obeys (e.g. Rideout–Sorkin's two
        # physical axioms), not local `axiom` declarations; a Lean-decl claim
        # says "declares/carries/introduces N axioms". (2026-07-03)
        if re.match(r"[`'\"*_]?\s*(?:constrain|govern|characteri[sz]|specif|"
                    r"pin(?:ning|s)?\s+down|restrict)\w*",
                    narr[m.end():m.end() + 30], re.I):
            return True
    return False


def _first_claim(regex: "re.Pattern", narr: str, kind: str) -> Optional[int]:
    for m in regex.finditer(narr):
        if _excluded(narr, m, kind):
            continue
        if kind == "sorry" and _RESOLVED_POST.match(narr[m.end():m.end() + 60]):
            return 0  # "all N sorrys are done/discharged" claims 0 open
        return _num(m.group(1))
    return None


def claimed_counts(narr: str) -> Tuple[Optional[int], Optional[int]]:
    """Best-effort extraction of explicit sorry / local-axiom status claims.
    Returns (claimed_sorry, claimed_axiom); None where the prose makes no claim.
    Skips counts that are historical ("the stale narrative claimed N") or refer
    to a named axiom SYSTEM ("seven Wightman axioms") rather than declarations."""
    cs = _first_claim(_SORRY_N, narr, "sorry")
    if cs is None:
        if _SORRY_ZERO.search(narr):
            cs = 0
        elif _FULLY_PROVED.search(narr):
            cs = 0  # "fully proved" implies no open sorrys
    ca = _first_claim(_AXIOM_N, narr, "axiom")
    if ca is None and _AXIOM_ZERO.search(narr):
        ca = 0
    return cs, ca


def load_narratives() -> Tuple[Dict, Dict]:
    ndb = json.loads(NARRATIVES_DB.read_text()) if NARRATIVES_DB.exists() else {"files": {}}
    rdb = json.loads(REFERENCES_DB.read_text()) if REFERENCES_DB.exists() else {"files": {}}
    return ndb.get("files", {}), rdb.get("files", {})


def effective_narrative(f: str, ndb: Dict, rdb: Dict) -> Tuple[Optional[str], str]:
    """Dashboard precedence: .narratives-db primary, .references-db (Lean) fallback."""
    e = ndb.get(f, {})
    if e.get("narrative"):
        return e["narrative"], "narratives-db"
    e = rdb.get(f, {})
    if e.get("narrative"):
        return e["narrative"], "references-db(lean)"
    return None, "none"


def effective_plain(f: str, ndb: Dict, rdb: Dict) -> Tuple[Optional[str], bool, str]:
    """The Plain-Language Gloss the node card shows. Source precedence matches
    sec_plain in shell.js: a hand-authored Lean /- PLAIN -/ block (refData;
    carries the metaphor SVG) wins; an LLM-drafted narrative `plain` field is the
    fallback. Returns (analogy_text|None, has_svg, source)."""
    e = rdb.get(f, {})
    rp = e.get("plain")
    if isinstance(rp, dict) and rp.get("text"):
        return rp["text"], bool(rp.get("svg")), "references-db(lean)"
    e = ndb.get(f, {})
    if e.get("plain"):
        return e["plain"], False, "narratives-db"
    return None, False, "none"


def audit() -> Dict:
    sdb = json.loads(SORRY_DB.read_text())
    nodes = sdb.get("nodes", [])
    ndb, rdb = load_narratives()

    coverage_gaps: List[Tuple[str, str]] = []
    plain_gaps: List[Tuple[str, str]] = []   # node files with NO plain-language gloss
    svg_gaps: List[Tuple[str, str]] = []     # files WITH a gloss but NO metaphor SVG
    drift: List[Dict] = []
    checked = 0
    seen_files: set = set()        # dedupe coverage / checks across multi-node files
    seen_plain: set = set()        # dedupe PLG coverage across multi-node files
    seen_drift: set = set()        # dedupe drift rows by (file, kind)

    for n in nodes:
        f = n.get("file", "")
        if not f:
            continue
        # Plain-Language Gloss coverage — independent of narrative coverage.
        if f not in seen_plain:
            seen_plain.add(f)
            ptext, psvg, _psrc = effective_plain(f, ndb, rdb)
            if not ptext:
                plain_gaps.append((n.get("id", ""), f))
            elif not psvg:
                svg_gaps.append((n.get("id", ""), f))
        narr, src = effective_narrative(f, ndb, rdb)
        if not narr:
            if f not in seen_files:
                coverage_gaps.append((n.get("id", ""), f))
                seen_files.add(f)
            continue
        path = ROOT / f
        if not path.exists():
            continue  # node points at a moved/deleted file; coverage tool's job
        if f in seen_files:
            continue  # same file via another node — already checked
        seen_files.add(f)
        checked += 1
        a_sorry, a_axiom = actual_counts(path)
        c_sorry, c_axiom = claimed_counts(narr)

        for kind, claimed, actual in (("sorry", c_sorry, a_sorry), ("axiom", c_axiom, a_axiom)):
            if claimed is None or claimed == actual:
                continue
            if (f, kind) in seen_drift:
                continue
            seen_drift.add((f, kind))
            overclaim = claimed < actual  # narrative hides reality
            drift.append({
                "id": n.get("id", ""),
                "file": f,
                "kind": kind,
                "claimed": claimed,
                "actual": actual,
                "severity": "OVERCLAIM" if overclaim else "underclaim",
                "source": src,
            })

    drift.sort(key=lambda d: (d["severity"] != "OVERCLAIM", d["file"]))
    return {
        "total_nodes": len(nodes),
        "checked": checked,
        "coverage_gaps": coverage_gaps,
        "plain_gaps": plain_gaps,
        "svg_gaps": svg_gaps,
        "plain_total": len(seen_plain),
        "drift": drift,
        "overclaims": [d for d in drift if d["severity"] == "OVERCLAIM"],
    }


def report(a: Dict, drift_only: bool) -> List[str]:
    L: List[str] = []
    L.append(f"Narrative audit — {a['total_nodes']} nodes, {a['checked']} with a "
             f"narrative carrying a checkable status claim.")
    L.append("")
    if not drift_only:
        if a["coverage_gaps"]:
            L.append(f"COVERAGE — {len(a['coverage_gaps'])} node(s) with NO narrative:")
            for gid, f in a["coverage_gaps"]:
                L.append(f"  ✗ {gid}  {f}")
        else:
            L.append(f"COVERAGE — every node has a narrative ✓ ({a['total_nodes']}/{a['total_nodes']})")
        L.append("")
    if a["drift"]:
        L.append(f"DRIFT — {len(a['drift'])} narrative claim(s) disagree with the file "
                 f"({len(a['overclaims'])} OVERCLAIM):")
        for d in a["drift"]:
            arrow = "says"
            tag = "⚠ OVERCLAIM" if d["severity"] == "OVERCLAIM" else "· stale"
            L.append(f"  {tag}: {d['file']}")
            L.append(f"      narrative {arrow} {d['claimed']} {d['kind']}(s), file has {d['actual']}"
                     f"   [{d['source']}]")
    else:
        L.append("DRIFT — no narrative contradicts its file ✓")
    # Plain-Language Gloss coverage. TEXT is the hard target (--plg-gate); the
    # metaphor SVG ramps to hard once backfill reaches 100% (advisory until then).
    if not drift_only:
        ptot = a.get("plain_total", 0)
        pg, sg = len(a.get("plain_gaps", [])), len(a.get("svg_gaps", []))
        L.append("")
        if pg:
            L.append(f"PLAIN LANGUAGE — {ptot - pg}/{ptot} node files carry an analogy; "
                     f"{pg} missing:")
            for gid, f in a["plain_gaps"][:20]:
                L.append(f"  ✗ {gid}  {f}")
            if pg > 20:
                L.append(f"  … (+{pg - 20} more)")
        else:
            L.append(f"PLAIN LANGUAGE — every node file has an analogy ✓ ({ptot}/{ptot})")
        L.append(f"  metaphor SVG (advisory ramp): {ptot - pg - sg}/{ptot} have a "
                 f"theme-aware SVG; {sg} text-only "
                 f"(hand-author a /- PLAIN -/ <svg> to close)")
    return L


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--check", action="store_true", help="terse one-line summary")
    ap.add_argument("--strict", action="store_true", help="exit 1 on coverage gap or OVERCLAIM")
    ap.add_argument("--gate", action="store_true",
                    help="deploy gate: exit 1 on OVERCLAIM only (coverage gaps + "
                         "stale underclaims are non-blocking)")
    ap.add_argument("--plg-gate", action="store_true",
                    help="exit 1 if any node file lacks a plain-language analogy "
                         "(text). For make integrity post-backfill; the metaphor "
                         "SVG stays advisory-ramp. See docs/PLAIN-LANGUAGE-PROTOCOL.md")
    ap.add_argument("--plg-summary", action="store_true",
                    help="one-line PLG coverage for regime-detect (always exit 0)")
    ap.add_argument("--drift-only", action="store_true", help="skip the coverage section")
    args = ap.parse_args()

    if not SORRY_DB.exists():
        print("narrative-audit: .sorry-db not found", file=sys.stderr)
        if args.gate or args.strict:
            # Fail CLOSED: a gate that cannot read its data source must block,
            # not wave the deploy through with zero narrative verification.
            print("narrative-audit: GATE FAIL — cannot verify narratives without "
                  ".sorry-db (run `make scan` first)", file=sys.stderr)
            return 2
        return 0
    a = audit()

    # Deploy gate: only a genuine OVERCLAIM (a narrative asserting fewer
    # sorrys/axioms than the file actually has — a false claim about to be
    # published) blocks. A missing narrative or a pessimistic stale one does not.
    if args.gate:
        oc = a["overclaims"]
        if oc:
            print(f"narrative-audit GATE: {len(oc)} OVERCLAIM(s) — a node narrative "
                  f"would publish a false proof-status claim:")
            for d in oc:
                print(f"  ⚠ {d['file']}: narrative says {d['claimed']} {d['kind']}(s), "
                      f"file has {d['actual']}")
            return 1
        cov, und = len(a["coverage_gaps"]), len(a["drift"])
        notes = [f"{n} {label}" for n, label in ((cov, "coverage gap(s)"), (und, "stale underclaim(s)")) if n]
        extra = f"  (non-blocking: {', '.join(notes)})" if notes else ""
        print(f"narrative-audit GATE: no overclaims ✓{extra}")
        return 0

    # Plain-Language Gloss gate (text). HARD: every node file must carry an
    # analogy. The metaphor SVG is reported but NOT gated here (advisory ramp).
    if args.plg_gate:
        pg = a.get("plain_gaps", [])
        ptot = a.get("plain_total", 0)
        if pg:
            print(f"narrative-audit PLG GATE: {len(pg)}/{ptot} node files lack a "
                  f"plain-language analogy:")
            for gid, f in pg[:30]:
                print(f"  ✗ {gid}  {f}")
            if len(pg) > 30:
                print(f"  … (+{len(pg) - 30} more)")
            print("  Author a /- PLAIN -/ block or regenerate narratives; "
                  "see docs/PLAIN-LANGUAGE-PROTOCOL.md")
            return 1
        print(f"narrative-audit PLG GATE: every node file has an analogy ✓ ({ptot}/{ptot})")
        return 0

    if args.plg_summary:
        ptot = a.get("plain_total", 0)
        pg, sg = len(a.get("plain_gaps", [])), len(a.get("svg_gaps", []))
        if pg:
            print(f"  PLG: {ptot - pg}/{ptot} node files have a plain-language analogy "
                  f"— {pg} gap(s); {sg} text-only (no metaphor SVG)")
        else:
            print(f"  PLG: full analogy coverage ✓ ({ptot}/{ptot}); "
                  f"{sg} text-only (metaphor SVG ramp)")
        return 0

    if args.check:
        cov = "full" if not a["coverage_gaps"] else f"{len(a['coverage_gaps'])} gap"
        print(f"narrative-audit: {a['total_nodes']} nodes, coverage {cov}, "
              f"{len(a['drift'])} drift ({len(a['overclaims'])} overclaim)")
    else:
        print("\n".join(report(a, args.drift_only)))

    if args.strict and (a["coverage_gaps"] or a["overclaims"]):
        print("\nnarrative-audit: STRICT FAIL — coverage gap or overclaim above", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
