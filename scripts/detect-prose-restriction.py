#!/usr/bin/env python3
"""detect-prose-restriction.py — find axioms whose docstring restricts what
their type does not.

WHY
---
Sessions 801-802 found three false axioms in this repository. Two of the three
failed the same way, and it was not a subtle way:

  * `margolus_levitin_action_lower_bound_axiom` — `OrthogonalizingEvolution`
    carried two positive reals and nothing else, while its docstring said "the
    structure existence is the physical premise (some unitary evolution exists
    with these parameters)". Every pair of positive reals inhabited it.

  * `constructive_yang_mills_existence_axiom` — quantified over an arbitrary
    `classicalAction`, while its docstring said "the bounded-below / minimizer /
    non-triviality conditions on `classicalAction` must hold for the input to be
    physically meaningful".

In both, a hypothesis the mathematics needs was stated in prose and absent from
the type. The slogan, from the s801 journal: **anything a docstring has to
restrict, the type does not restrict.**

This scanner turns that observation into a candidate list. It is deliberately a
CANDIDATE list and not a verdict — see LIMITS.

WHAT IT DOES
------------
For each `axiom` declaration in PhysProof/, it takes the preceding docstring and
looks for restrictive phrasing ("only when", "provided that", "for admissible",
"physically meaningful", "assuming", "must hold", "for suitable", ...). If the
phrasing is present, it reports the axiom together with the binders its
signature actually carries, so a reader can compare the two in one place.

LIMITS (read before believing any hit)
--------------------------------------
* It cannot tell whether a restriction in prose IS discharged by a binder — that
  needs elaboration, not text. A hit means "these two things are worth reading
  side by side", nothing more.
* A restrictive docstring on a *correctly* hypothesised axiom is good writing,
  not a defect. Expect a high false-positive rate by construction.
* Per the project's own rule (memory: a new detector's first run measures the
  detector), audit every hit against source before recording any of them as
  findings.

Logged as process experiment pexp-801-01 (heartbeat 529): does this shape
predict FALSITY, or merely weakness? Falsifier: if every hit turns out honestly
weak rather than false, the pattern is a style and not a signal.

FIRST RUN (s803) — 6 hits, audited against source, NO NEW FALSE AXIOM
--------------------------------------------------------------------
Recording the deflating version, because the first run of a detector measures
the detector and a scanner that only ever reports wins is not being read.

  POSITIVE CONTROL — 2/6 are the two axioms already kernel-refuted by other
  means, recovered without being told:
    * `constructive_yang_mills_existence_axiom`   (false, s801)
    * `weighted_stepFun_L2_convergence`           (false, s800/s801)

  CORROBORATION — 2/6 independently reach findings the s801 citation-audit
  fleet had reported from a different direction, neither yet kernel-checked:
    * `cubitt_perez_wolf_encoding_halting`        (claimed: halting direction
      reversed vs CPW Thm 3)
    * `os_reconstruction_with_mass_gap_and_nontriviality_axiom`  (claimed:
      overstrong)

  ALREADY DISCLOSED — 1/6: `integralBounded_indicatorBdd_tendsto_axiom`,
  carrying its JUNK-ENTANGLED marking since s797.

  AUDITED CLEAN — 1/6, the only hit nobody had seen:
  `proj_inner_diag_of_measurable_agreement` (SpectralTheorem.lean). It asserts
  Borel-determinacy of an all-sets PVM, and its docstring is candid that the
  structure does not force it. Refuting it needs two all-sets PVMs agreeing on
  every measurable set and differing off them. Over `H = ℂ` a PVM is a
  σ-additive two-valued measure on all of `P(ℝ)`; absent large-cardinal
  exotica those are exactly the Dirac PVMs, and two Diracs already differ on
  the *measurable* singleton. So no countermodel is available at the small end,
  and the pathological end is the known ZFC-tension regime (cf. s733). Honest
  debt.

VERDICT SO FAR: the shape is a genuine *recall* signal — it found both known
false axioms unprompted — and so far zero *precision* beyond them. One session
is not a measurement; recheck is s804.

KNOWN GAP, found by the same run: `margolus_levitin_action_lower_bound_axiom`,
the third false axiom of the arc, is NOT reported — its restrictive prose lived
on the `structure OrthogonalizingEvolution` docstring, not on the axiom's. This
scanner reads axiom docstrings only, so it misses defects whose prose sits on a
carrier type. That is one of three known false axioms invisible to it.

Usage:
    python3 scripts/detect-prose-restriction.py [--root PhysProof] [--json OUT]
"""

from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path

# Phrases that assert a restriction on which inputs the statement is meant for.
# Kept narrow on purpose: generic hedging ("typically", "in practice") is not a
# restriction claim, and including it drowns the signal.
RESTRICTION_PATTERNS = [
    r"\bonly (?:when|if|for|holds)\b",
    r"\bprovided (?:that|the)\b",
    r"\bfor admissible\b",
    r"\bphysically meaningful\b",
    r"\bphysically reasonable\b",
    r"\bfor suitable\b",
    r"\bfor appropriate\b",
    r"\bmust (?:hold|satisfy|be)\b",
    r"\bis assumed to\b",
    r"\bwe assume\b",
    r"\bassuming (?:that|the)\b",
    r"\bis the physical premise\b",
    r"\bimplicitly assum\w+\b",
    r"\bwhen the .{0,40} is (?:bounded|finite|nonzero|nondegenerate)\b",
    r"\bfor well-behaved\b",
    r"\bnondegenerate case\b",
    r"\bgeneric(?:ally)? (?:case|position)\b",
]
RESTRICTION_RE = re.compile("|".join(RESTRICTION_PATTERNS), re.IGNORECASE)

# A docstring immediately preceding a declaration.
DOC_RE = re.compile(r"/--(.*?)-/", re.DOTALL)
AXIOM_RE = re.compile(r"^\s*(?:private\s+|protected\s+)?axiom\s+([A-Za-z_][\w'.₀-₉ᵢⱼₖ]*)", re.MULTILINE)


def signature_of(text: str, start: int) -> str:
    """Crude signature slice: from the `axiom` keyword to the first line whose
    indentation returns to column 0 after the declaration began."""
    tail = text[start:]
    lines = tail.split("\n")
    out = [lines[0]]
    for ln in lines[1:]:
        if ln and not ln[0].isspace():
            break
        out.append(ln)
        if len(out) > 40:
            break
    return "\n".join(out).rstrip()


def binder_summary(sig: str) -> list[str]:
    """Every parenthesised/bracketed binder in the signature, flattened."""
    return re.findall(r"[(\[]\s*([^)\]]{1,90}?)\s*[)\]]", sig)


def scan_file(path: Path) -> list[dict]:
    text = path.read_text(encoding="utf-8", errors="replace")
    hits: list[dict] = []
    # Pair each axiom with the docstring that ends nearest above it.
    docs = [(m.start(), m.end(), m.group(1)) for m in DOC_RE.finditer(text)]
    for am in AXIOM_RE.finditer(text):
        name = am.group(1)
        astart = am.start()
        preceding = [d for d in docs if d[1] <= astart]
        if not preceding:
            continue
        dstart, dend, body = preceding[-1]
        # Only count the docstring if nothing but whitespace/attributes sit
        # between it and the declaration.
        between = text[dend:astart]
        if between.strip() and not re.fullmatch(r"[\s@\[\]\w]*", between.strip()):
            continue
        matches = sorted({m.group(0).lower() for m in RESTRICTION_RE.finditer(body)})
        if not matches:
            continue
        sig = signature_of(text, astart)
        hits.append(
            {
                "axiom": name,
                "file": str(path),
                "line": text[:astart].count("\n") + 1,
                "phrases": matches,
                "binders": binder_summary(sig),
                "binder_count": len(binder_summary(sig)),
            }
        )
    return hits


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--root", default="PhysProof")
    ap.add_argument("--json", default=None)
    args = ap.parse_args()

    root = Path(args.root)
    if not root.exists():
        print(f"error: {root} not found", file=sys.stderr)
        return 2

    hits: list[dict] = []
    for p in sorted(root.rglob("*.lean")):
        hits.extend(scan_file(p))

    hits.sort(key=lambda h: (-len(h["phrases"]), h["axiom"]))

    print("PROSE-RESTRICTION SCAN (pexp-801-01)")
    print(f"  {len(hits)} axiom(s) whose docstring restricts, out of the axioms scanned in {root}/")
    print()
    print("  CANDIDATES, not findings. A restriction in prose may be perfectly")
    print("  well discharged by a binder — this scanner cannot tell, and saying")
    print("  so is the point. Read each pair side by side before recording anything.")
    print()
    for h in hits:
        print(f"  {h['axiom']}")
        print(f"      {h['file']}:{h['line']}  ·  {h['binder_count']} binder(s)")
        print(f"      prose: {', '.join(h['phrases'])}")
    if args.json:
        Path(args.json).write_text(json.dumps(hits, indent=2), encoding="utf-8")
        print(f"\n  wrote {args.json}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
