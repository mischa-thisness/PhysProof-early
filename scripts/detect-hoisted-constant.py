#!/usr/bin/env python3
"""detect-hoisted-constant.py — find bounds whose constant is quantified outside
the argument it must depend on.

WHY
---
Three defects found by hand in one week share one shape, and it is not the shape
anyone was looking for:

  * `constructive_yang_mills_existence_axiom` (s801) — `classicalAction` is
    universally quantified, and the admissibility conditions that should
    restrict it sit in the CONCLUSION. Result: the axiom promises a QFT for
    actions no QFT can have. FALSE.

  * `OSTheory.hasMassGap` (s803) — `∃ C K, ∀ f, S₂ f = ∫ K·f`, over every
    function rather than test functions, against a junk-totalised integral.
    Result: a hidden integrability side-condition nobody states.

  * `mathlib_debt_limit_kernel_weak_star`'s `hdec` (s803) — `|S_L(f) −
    S_{L+1}(f)| ≤ C·exp(−m·L)` with `C` bound OUTSIDE the `∀ f`. Glimm & Jaffe's
    constant is `C_n(f)`. Result: a linear functional bounded uniformly over the
    whole function space is zero, the family collapses to a constant, and the
    axiom became provable — which is how it was caught.

**A CONSTANT QUANTIFIED OUTSIDE THE ARGUMENT IT MUST DEPEND ON.** In analysis
that is the difference between a decay estimate and a collapse, and Lean will
not complain: both quantifier orders typecheck, and the wrong one is usually the
shorter to write.

WHAT IT DOES
------------
Flags declarations that bind a real constant (`(C : ℝ)`, `∃ C : ℝ`, `∀ C : ℝ`,
and common names — `C`, `M`, `K`, `B`, `Cinf`, `C₀`) and then, INSIDE that
scope, universally quantify a function argument that appears in an inequality
with the constant. That is the syntactic signature of the hoisted-constant
shape.

LIMITS (read before believing any hit)
--------------------------------------
* A uniform constant is often exactly right — uniform boundedness, equicontinuity
  and operator norms are all genuinely `∃ C, ∀ f` statements. **Expect a high
  false-positive rate; that is inherent, not a bug.** The scanner cannot know
  which side of the quantifier the mathematics wants.
* It reads source text, not elaborated terms, so it sees the binder order as
  written and can be fooled by `variable`-hoisted binders.
* Per this project's rule (a new detector's first run measures the detector),
  audit every hit against source before recording any as a finding.

Usage:
    python3 scripts/detect-hoisted-constant.py [--root PhysProof] [--json OUT]
"""

from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path

DECL_RE = re.compile(
    r"^\s*(?:private\s+|protected\s+|noncomputable\s+)*"
    r"(axiom|theorem|lemma|def|structure)\s+([A-Za-z_][\w'.₀-₉]*)",
    re.MULTILINE,
)

# NOTE (s803): the first draft of these two patterns used nested quantifiers
# `(?:[A-Za-z_]*\s*)*`, which backtracks catastrophically on long binder lists —
# the scan hung past 120 s on this tree. Both are now single-pass character
# classes. A scanner that cannot finish is not a lenient scanner, it is no
# scanner, and the failure mode looks identical to "no hits".
CONST_BINDER_RE = re.compile(
    r"[(\{][^)\}:]{0,40}?\b(C|M|B|K|Cinf|C₀|C0|Cbound|const)\b[^)\}:]{0,40}?:\s*ℝ\s*[)\}]"
    r"|∃[^,]{0,60}?\b(C|M|B|K|Cinf|C₀|C0)\b[^,]{0,40}?:\s*ℝ"
)

# A binder whose TYPE is a function into ℝ, e.g. `(f : EuclideanSpace ℝ (Fin 8) → ℝ)`.
# Matched independently of the `∀` that precedes it: the first draft tried to do
# both in one regex with a `[^,:]` run, which could not cross an intervening
# binder group like `(L : ℕ) (n : ℕ)` — and so missed every case that motivated
# the scanner. See `--self-test`.
# Two failures the positive control caught in the first two drafts:
#   1. `[^)]` for the binder TYPE cannot cross the parentheses in
#      `(f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ)`, so every realistic binder was
#      skipped.
#   2. Requiring surrounding parens missed the unparenthesised form
#      `∀ f : … → ℝ,` used inside `hasMassGap`.
# Both are now accepted, with a bounded lazy run so the pattern cannot blow up.
FN_BINDER_RE = re.compile(r"[(∀]\s*([a-z][\w'₀-₉]{0,20})[^:]{0,30}:[\s\S]{0,140}?→\s*ℝ")

INEQ_RE = re.compile(r"[≤<≥>]")


def decl_body(text: str, start: int, max_lines: int = 45) -> str:
    lines = text[start:].split("\n")
    out = [lines[0]]
    for ln in lines[1:]:
        if ln and not ln[0].isspace():
            break
        out.append(ln)
        if len(out) > max_lines:
            break
    return "\n".join(out)


def scan_file(path: Path) -> list[dict]:
    text = path.read_text(encoding="utf-8", errors="replace")
    hits: list[dict] = []
    for m in DECL_RE.finditer(text):
        kind, name = m.group(1), m.group(2)
        body = decl_body(text, m.start())
        cm = CONST_BINDER_RE.search(body)
        if not cm:
            continue
        # the ∀-quantified function binder must come AFTER the constant binder
        tail = body[cm.end():]
        fm = FN_BINDER_RE.search(tail)
        if not fm:
            continue
        # Third control-caught bug: this check originally demanded a `∀` BEFORE
        # the matched binder. But in `(hdec : ∀ (L : ℕ) (n : ℕ) (f : … → ℝ), …)`
        # the `∀` sits INSIDE the matched span, so the check rejected every real
        # instance. What matters is only that some `∀` follows the constant.
        if "∀" not in tail:
            continue
        if not INEQ_RE.search(tail):
            continue
        hits.append(
            {
                "decl": name,
                "kind": kind,
                "file": str(path),
                "line": text[: m.start()].count("\n") + 1,
                "constant": (cm.group(1) or cm.group(2) or "?"),
                "quantified_fn": fm.group(1),
            }
        )
    return hits


# The three declarations whose shape motivated this scanner. If the scanner
# stops flagging them it has rotted, and a rotted scanner reports "no hits" —
# indistinguishable from a clean tree. The first draft of this file failed this
# control silently, which is why the control exists.
POSITIVE_CONTROLS = [
    "limit_kernel_weak_star",          # hdec: C outside ∀ f  (ThermodynamicLimit)
    "OSTheory.hasMassGap",             # ∃ C K, ∀ f          (OsterwalderSchrader)
    "OSTheory.hasMassGapWithConstant", # same, explicit C
    # Names are as DECL_RE reports them (fully qualified). A fourth
    # control-caught bug: the first list used bare names, so two green
    # controls read as failures — a control that is wrong about its own
    # target is worse than none, because it cries wolf at a working tool.
]


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--root", default="PhysProof")
    ap.add_argument("--json", default=None)
    ap.add_argument("--self-test", action="store_true",
                    help="fail unless every POSITIVE_CONTROL is flagged")
    args = ap.parse_args()
    root = Path(args.root)
    if not root.exists():
        print(f"error: {root} not found", file=sys.stderr)
        return 2

    hits: list[dict] = []
    for p in sorted(root.rglob("*.lean")):
        hits.extend(scan_file(p))

    axioms = [h for h in hits if h["kind"] == "axiom"]
    print("HOISTED-CONSTANT SCAN")
    print(f"  {len(hits)} declaration(s) bind a real constant OUTSIDE a ∀ over a")
    print(f"  function argument that then appears in an inequality.")
    print(f"  Of these, {len(axioms)} are axioms — the higher-stakes subset, since")
    print("  an axiom with the wrong quantifier order is asserted, not derived.")
    print()
    print("  CANDIDATES, not findings. `∃ C, ∀ f` is correct for uniform")
    print("  boundedness, equicontinuity and operator norms — the scanner cannot")
    print("  know which side the mathematics wants. Audit before recording.")
    print()
    for h in axioms:
        print(f"  [axiom] {h['decl']}")
        print(f"          {h['file']}:{h['line']}  ·  constant {h['constant']} outside ∀ {h['quantified_fn']}")
    found = {h["decl"] for h in hits}
    missing = [c for c in POSITIVE_CONTROLS if c not in found]
    if missing:
        print()
        print(f"  !! POSITIVE CONTROL FAILED: {len(missing)}/{len(POSITIVE_CONTROLS)} known")
        print(f"     instances of this shape were NOT flagged: {', '.join(missing)}")
        print("     The scanner is not detecting what it was written to detect.")
        print("     Treat every count above as unreliable until this is green.")
    else:
        print()
        print(f"  positive control: {len(POSITIVE_CONTROLS)}/{len(POSITIVE_CONTROLS)} known")
        print("  instances flagged — the scanner still sees the shape it was built for.")

    if args.json:
        Path(args.json).write_text(json.dumps(hits, indent=2), encoding="utf-8")
        print(f"\n  wrote {args.json}  ({len(hits)} total, {len(axioms)} axioms)")
    if args.self_test and missing:
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
