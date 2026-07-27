#!/usr/bin/env python3
"""
detect-phantom-enforcement.py — Detector for DECORATIVE TYPE-LEVEL
ENFORCEMENT: prose that claims "the type system enforces this" sitting on
top of a type whose parameter is a phantom, so the type system enforces
nothing at all.

Why this detector exists
------------------------
PhysProof's `Physical Realism Principle` (PROTOCOLS.md) says a definition
that typechecks but does not match the physics is worse than a `sorry`
with the right signature. The sharpest instance of that failure is a
*decorative index*: a type former that takes a physics parameter and then
ignores it.

The motivating pair — two files, near-identical prose, opposite reality:

  * `PhysProof/Geometry/FiberBundle/GaugeQuotient.lean`
        "the Lean type system enforces this ... an observable that
         accidentally depends on the gauge choice simply won't typecheck"
    Backing type: `noncomputable def GaugeQuotientSpace PB := Quotient (gaugeSetoid PB)`
    Verdict: RIGID. A `Quotient` really does force well-definedness on
    every function out of it. The claim is EARNED.

  * `PhysProof/Foundations/PhysicalConstants.lean` — the founding finding,
    now CLOSED, kept here because it is what the detector is calibrated on.
        "typed Quantity values carrying their SI dimensions at the type
         level, so that dimensional errors are caught at compile time"
    Backing type as of session 738: `abbrev Quantity (_d : Dimension) : Type := ℝ`
    Verdict then: DECORATIVE. The index `_d` never appeared in the body, so
    `Quantity energy` and `Quantity length_` were the SAME type (`ℝ`).
    The claim was FALSE — verified false by direct elaboration probes
    (see `--emit-probes`): adding an energy to a length, coercing an energy
    to a length, feeding a bare real where a dimensioned quantity is
    expected, and even the *guarded* `Quantity.add` on mismatched
    dimensions ALL elaborated without error.
    Session 739 made `Quantity` a `structure`, which rejects all four
    probes, and corrected both overstated claims. This detector reported
    2 CRITICAL before that change and 0 after — the closure is the
    detector's own regression test on the live tree.

Prose cannot distinguish these two cases. A parser can. That is the whole
detector.

The phantom test
----------------
For a type former `abbrev/def T (p₁ : A₁) ... : Type := body`, parameter
`pᵢ` is PHANTOM when it cannot influence the resulting type:

  (S1) DECLARED PHANTOM — the binder name begins with `_`. In Lean that is
       the author's own statement that the binder is unused. `Quantity
       (_d : Dimension)` announces its own phantomhood.
  (S2) UNREACHABLE FROM THE BODY — the binder does not occur in `body`, AND
       does not occur in the TYPE of any binder that does. The transitive
       step matters: in
           def f {os : OSTheory} (h : Prop os) : Type := h.choose
       `os` never appears in the body, yet `h.choose` depends on it through
       `h`'s type. Without the closure this reports a false positive (it
       did, on `OSReconstructionWithMassGapProperty.hilbertSpace`, before
       the closure was added). The reachable set is grown to a fixpoint.

DISCLOSURE TIERING. A decorative type whose own docstring already calls
itself a placeholder / stand-in / TODO is honest scaffolding, and this
project uses that idiom deliberately (`ymLieAlgebra`, `AssocTotalSpace`,
`RiemannianMetricPlaceholder`). Those drop to informational. Only the
contiguous comment block belonging to the declaration is read — a fixed
line window bleeds into the previous declaration's docstring and turns an
undisclosed type into a disclosed one, which is exactly the difference
between a finding and a non-finding. Disclosure does NOT rescue a type
whose file also asserts compile-time enforcement: "this is a placeholder"
and "the type system enforces this" cannot both be true.

A type former with at least one phantom parameter whose body is a plain
base type (`ℝ`, `ℕ`, `Prop`, ...) is DECORATIVE: every instantiation of
the parameter yields a definitionally equal type. `abbrev` makes this
strictly worse than `def`, because `@[reducible]` lets unification see
through the index during elaboration, so even hand-guarded operations
like `Quantity.add {d} (q r : Quantity d)` stop guarding.

Rigidity classification of a claimed backing type
-------------------------------------------------
  RIGID       `structure` · `inductive` · `class` · `Quotient _` ·
              `Subtype _` / `{x // p x}` · a body that genuinely mentions
              every parameter
  DECORATIVE  phantom parameter + base-type body
  UNRESOLVED  defined in Mathlib/core, or not found in this repo

Findings
--------
  CRITICAL  an enforcement claim whose named backing type is DECORATIVE.
            The prose asserts a guarantee the elaborator does not provide.
  HIGH      a DECORATIVE type former with no enforcement claim and no
            disclosure — latent decorative typing; nothing is being
            over-claimed yet, but the type is not doing the job its
            signature advertises.
  MEDIUM    an enforcement claim naming no resolvable type — unverifiable
            as written; name the type or drop the claim.
  INFO      an enforcement claim whose backing type is RIGID. Reported on
            purpose: the corroborated claims are the standard the flagged
            ones are being held to, and a detector that only ever prints
            bad news gives no way to check its own calibration.

Executable witnesses
--------------------
`--emit-probes DIR` writes, for every DECORATIVE type former, a standalone
Lean file whose `example`s SHOULD fail to elaborate if the index were
load-bearing. Run them with `lake env lean <file>`; a clean exit is the
falsification of the enforcement claim. The detector therefore hands over
a reproducible witness instead of asking to be believed.

False-positive profile (honest)
-------------------------------
  * PHANTOM-BY-DESIGN IS REAL. Phantom types are a legitimate technique —
    units-of-measure tags, state machines in the type, and above all the
    TYPE-SYNONYM-FOR-INSTANCES pattern, where the phantom parameter exists
    so that `v.Carrier` can carry a different `Bracket`/`Module` instance
    per `v` (live example: `ValidSC.Carrier` in Curvature.lean). That
    pattern is sound and intentional, though it does carry a real instance-
    diamond hazard, since two `v.Carrier`s are definitionally equal types
    with different instances. This detector cannot tell a deliberate tag
    from a failed safety mechanism. It flags the STRUCTURE; the
    `phantom-by-design` suppression comment records the human verdict.
  * CLAIM/TYPE PAIRING IS HEURISTIC. Claims are paired to types by
    capitalised identifiers appearing in the same comment block or defined
    in the same file. A claim about type A in a file that also defines a
    decorative type B can mis-pair. Every finding carries the claim text
    and the resolved definition site so the pairing is auditable by eye.
  * PHRASE MATCHING IS LEXICAL. "at the type level" appears in plenty of
    prose that is not asserting a compile-time guarantee (e.g. describing
    where something is *recorded*). Expect informational noise; severity
    is driven by the backing type, not by the phrase.
  * A RIGID VERDICT IS NOT A PROOF OF SAFETY. `structure` and `Quotient`
    are checked structurally, not semantically. A rigid type can still be
    escaped (`Quotient.out`, `unsafe`, casts). INFO means "the claim has a
    plausible mechanism", never "the claim is verified".
  * BODY LOCATION CAN FAIL. Declarations written with `where` syntax have
    no `:=`, so no body is located. `parse_failures` counts every such
    declaration and `parse_failures_typelike` counts the subset whose
    header mentions `Type`/`Sort` — i.e. the only ones that could be hiding
    a decorative type former. On the live corpus that is 58 and 2
    respectively, and hand-inspection of the 2 found neither to be a type
    former. Coverage is stated this way so it can be re-checked rather than
    taken on trust.

Scope boundary — what this does NOT do
--------------------------------------
It does not touch `sorry`/axiom accounting (`axiom-contagion.py`), the
four honest-count kinds (`classify-proof-kind.py`), or narrative-vs-code
drift in general (`narrative-audit.py`). Its single axis is: does a
compile-time guarantee asserted in prose have a type-level mechanism
behind it?

Usage
-----
    python3 scripts/detect-phantom-enforcement.py            # human report
    python3 scripts/detect-phantom-enforcement.py --summary  # counts only
    python3 scripts/detect-phantom-enforcement.py --json
    python3 scripts/detect-phantom-enforcement.py --gate     # exit 1 on CRITICAL
    python3 scripts/detect-phantom-enforcement.py --self-test
    python3 scripts/detect-phantom-enforcement.py --emit-probes /tmp/probes

Writes `.phantom-enforcement-report.json`. Exit 0 clean, 1 on `--gate`
with CRITICAL findings, 2 fail-closed when nothing was scanned.
"""

import argparse
import json
import os
import re
import sys
from datetime import datetime, timezone

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LEAN_DIR = os.path.join(PROJECT_DIR, "PhysProof")
REPORT_PATH = os.path.join(PROJECT_DIR, ".phantom-enforcement-report.json")
FIXTURE_DIR = os.path.join(PROJECT_DIR, "tests", "honesty-fraud-corpus")
FIXTURE = os.path.join(FIXTURE_DIR, "phantom_enforcement_fixture.lean")

SUPPRESSION = "phantom-by-design"

# Base types whose use as a body makes a parameterised type former
# definitionally constant in that parameter.
BASE_TYPES = {
    "ℝ", "ℕ", "ℤ", "ℚ", "ℂ", "Real", "Nat", "Int", "Rat", "Complex",
    "Prop", "Bool", "String", "Char", "Unit", "Type", "Type*", "Sort",
    "Float", "UInt8", "UInt32", "UInt64", "PUnit", "PEmpty", "Empty",
}

# Prose that asserts a compile-time / type-level guarantee.
CLAIM_PATTERNS = [
    (r"\btype\s+system\s+enforces?\b", "type system enforces"),
    (r"\benforced\s+by\s+the\s+type\s+system\b", "enforced by the type system"),
    (r"\benforced\s+by\s+typing\b", "enforced by typing"),
    (r"\b(?:won'?t|will\s+not|fails?\s+to|cannot|can'?t|doesn'?t)\s+typecheck\b",
     "won't typecheck"),
    (r"\bcaught\s+at\s+compile[\s-]time\b", "caught at compile time"),
    (r"\bat\s+compile[\s-]time\b", "at compile time"),
    (r"\bcannot\s+even\s+be\s+written\s+down\b", "cannot be written down"),
    (r"\b(?:impossible|cannot\s+be)\s+(?:to\s+)?express(?:ed)?\b", "cannot be expressed"),
    (r"\bat\s+the\s+type\s+level\b", "at the type level"),
    (r"\btype[\s-]level\s+(?:guarantee|safety|enforcement|check)\b", "type-level guarantee"),
    (r"\bdimensional\s+(?:errors?|safety|mismatch(?:es)?)\b.{0,60}\b(?:caught|prevented|impossible|rejected)\b",
     "dimensional errors caught"),
    (r"\btype[\s-]safe\b", "type-safe"),
    (r"\bcompiler[\s-]checked\s+law\b", "compiler-checked law"),
]

# Phrases indicating the surrounding prose is describing a LIMITATION rather
# than asserting a guarantee — these de-escalate a claim to informational.
HEDGE_PATTERNS = [
    r"\bdoes\s+not\s+enforce\b", r"\bis\s+not\s+enforced\b", r"\bphantom\b",
    r"\bdecorative\b", r"\bwould\s+enforce\b", r"\bcannot\s+enforce\b",
    r"\bno\s+type[\s-]level\b", r"\bonly\s+documentation\b",
]

RIGID_BODY_HEADS = ("Quotient", "Subtype", "Sigma", "Σ", "PSigma", "Setoid")

# Prose disclosing that a type is a stand-in rather than the real construction.
# A disclosed placeholder is honest scaffolding, not a hidden defect — this
# project uses it deliberately — so disclosure de-escalates severity. It does
# NOT de-escalate a type whose file also asserts compile-time enforcement:
# "this is a placeholder" and "the type system enforces this" cannot both hold.
DISCLOSURE_PATTERNS = [
    r"\bplaceholder\b", r"\bTODO\b", r"\bstub\b", r"\bfor\s+now\b",
    r"\bcarrier\s+type\b", r"\bnot\s+enforced\b", r"\bdoes\s+not\s+enforce\b",
    r"\bsimplif(?:ied|ication|ying)\b",
    # Deliberately NOT a bare `\bphantom\b`: the word occurs in filenames,
    # tool references, and this detector's own prose. Only a description of
    # the TYPE counts as a disclosure.
    r"\bphantom\s+(?:type|parameter|param|index|tag|argument)\b",
    r"\bis\s+(?:a\s+)?phantom\b",
    r"\bdocumentation\s+only\b", r"\bapproximat(?:ed|ion)\b",
    r"\bfuture\s+work\b", r"\breplace\s+with\b", r"\bstand[\s-]in\b",
    r"\bwe\s+use\s+[^.]{0,50}?\bas\s+(?:a|the)\b",
]

DECL_RE = re.compile(
    r"^\s*(?:@\[[^\]]*\]\s*)*"
    r"(?:private\s+|protected\s+|noncomputable\s+|unsafe\s+|partial\s+)*"
    r"(abbrev|def|structure|inductive|class)\s+"
    r"([A-Za-z_][A-Za-z0-9_.'!?]*)",
)

# A binder group: (a b : T) / {a : T} / [Inst] / ⦃a : T⦄
BINDER_RE = re.compile(r"[\(\{\[⦃]\s*([^:\)\}\]⦄]*?)\s*:\s*[^\)\}\]⦄]*[\)\}\]⦄]")


# ---------------------------------------------------------------------------
# Lean source handling
# ---------------------------------------------------------------------------

def strip_comments(text):
    """Remove -- line comments and /- -/ block comments, preserving line count."""
    out = []
    i, n = 0, len(text)
    depth = 0
    while i < n:
        if text.startswith("/-", i):
            depth += 1
            i += 2
            continue
        if text.startswith("-/", i) and depth > 0:
            depth -= 1
            i += 2
            continue
        if depth > 0:
            out.append("\n" if text[i] == "\n" else " ")
            i += 1
            continue
        if text.startswith("--", i):
            while i < n and text[i] != "\n":
                out.append(" ")
                i += 1
            continue
        out.append(text[i])
        i += 1
    return "".join(out)


def find_lean_files(root):
    found = []
    for dirpath, dirnames, filenames in os.walk(root):
        dirnames[:] = [d for d in dirnames if d not in (".lake", "build", ".git")]
        for fn in sorted(filenames):
            if fn.endswith(".lean"):
                found.append(os.path.join(dirpath, fn))
    return sorted(found)


def read_file(path):
    try:
        with open(path, "r", encoding="utf-8") as fh:
            return fh.read()
    except (OSError, UnicodeDecodeError):
        return None


def rel(path):
    try:
        return os.path.relpath(path, PROJECT_DIR)
    except ValueError:
        return path


# ---------------------------------------------------------------------------
# Type-former extraction
# ---------------------------------------------------------------------------

def declaration_span(lines, start_idx):
    """Return the text of the declaration beginning at start_idx.

    Ends at the first subsequent line that starts a new top-level
    declaration or command, so multi-line bodies are captured whole.
    """
    stop = re.compile(
        r"^\s*(?:@\[[^\]]*\]\s*)*"
        r"(?:private\s+|protected\s+|noncomputable\s+|unsafe\s+|partial\s+)*"
        r"(?:abbrev|def|structure|inductive|class|theorem|lemma|example|"
        r"instance|axiom|opaque|namespace|end|open|section|variable|"
        r"import|#check|#eval|#print|/-)"
    )
    chunk = [lines[start_idx]]
    for j in range(start_idx + 1, min(len(lines), start_idx + 60)):
        if stop.match(lines[j]):
            break
        chunk.append(lines[j])
    return "\n".join(chunk)


OPENERS = {"(": ")", "{": "}", "[": "]", "⦃": "⦄"}


def parse_binder_groups(header):
    """Extract binder groups as (names, type_text) with bracket balance.

    Balance-aware so that nested parentheses inside a binder's TYPE
    (`(h : Foo (Bar x) y)`) do not truncate the group.
    """
    groups = []
    i, n = 0, len(header)
    while i < n:
        ch = header[i]
        if ch not in OPENERS:
            i += 1
            continue
        close = OPENERS[ch]
        depth, j = 1, i + 1
        while j < n and depth > 0:
            if header[j] in OPENERS:
                depth += 1
            elif header[j] in OPENERS.values():
                depth -= 1
            j += 1
        inner = header[i + 1:j - 1]
        i = j
        if ":" not in inner:
            # `[Group G]`-style anonymous instance binder: no names bound,
            # but the mentioned identifiers still count as occurrences.
            groups.append(([], inner))
            continue
        lhs, _, rhs = inner.partition(":")
        names = [nm for nm in lhs.split()
                 if re.match(r"^_?[A-Za-z][A-Za-z0-9_'!?]*$", nm)]
        groups.append((names, rhs))
    return groups


def _idents(text):
    return set(re.findall(r"(?<![A-Za-z0-9_'])([_A-Za-z][A-Za-z0-9_']*)", text))


def phantom_parameters(groups, body):
    """Parameters that cannot influence the resulting type.

    A parameter is NOT phantom if it occurs in the body, or if it occurs in
    the TYPE of any binder that itself reaches the body. Without this
    transitive step, `def f {os : OSTheory} (h : Prop os) : Type := h.choose`
    would be misreported as ignoring `os` — `h.choose` depends on `os`
    through `h`'s type. That closure is computed to a fixpoint below.
    """
    body_ids = _idents(body)
    reaching = {nm for names, _ in groups for nm in names if nm in body_ids}
    changed = True
    while changed:
        changed = False
        for names, ty in groups:
            if not names or not any(nm in reaching for nm in names):
                continue
            for ident in _idents(ty):
                for names2, _ in groups:
                    if ident in names2 and ident not in reaching:
                        reaching.add(ident)
                        changed = True
    phantom = []
    for names, _ in groups:
        for nm in names:
            if nm in reaching:
                continue
            phantom.append({
                "param": nm,
                "signal": ("declared-unused (leading underscore)"
                           if nm.startswith("_") else
                           "absent from body and from the type of every "
                           "binder reaching the body"),
            })
    return phantom


DECL_START_RE = re.compile(
    r"^\s*(?:@\[[^\]]*\]\s*)*"
    r"(?:private\s+|protected\s+|noncomputable\s+|unsafe\s+|partial\s+)*"
    r"(?:abbrev|def|structure|inductive|class|theorem|lemma|example|instance|"
    r"axiom|opaque|namespace|end|section|variable|import)\b"
)


def disclosure_near(raw_lines, idx, max_up=30, window_after=6):
    """True when THIS declaration's own prose discloses the stand-in.

    Only the contiguous comment block immediately above the declaration is
    read (plus the declaration's own first lines). A fixed line window bleeds
    into the PREVIOUS declaration's docstring and mislabels an undisclosed
    type as disclosed — which is the difference between a finding and a
    non-finding, so the boundary is walked rather than guessed.
    """
    lo = idx
    for k in range(idx - 1, max(-1, idx - max_up) - 1, -1):
        line = raw_lines[k]
        if DECL_START_RE.match(line):
            break
        lo = k
        if line.strip().startswith("/-"):
            break        # reached the top of the docstring block
    hi = min(len(raw_lines), idx + window_after)
    blob = " ".join(raw_lines[lo:hi])
    return any(re.search(pat, blob, re.I) for pat in DISCLOSURE_PATTERNS)


def extract_type_formers(path, content):
    """Find parameterised type formers and classify their parameters."""
    code = strip_comments(content)
    lines = code.split("\n")
    raw_lines = content.split("\n")
    formers, parse_failures = [], [0, 0]

    for idx, line in enumerate(lines):
        m = DECL_RE.match(line)
        if not m:
            continue
        kind, name = m.group(1), m.group(2)

        if kind in ("structure", "inductive", "class"):
            formers.append({
                "name": name, "kind": kind, "file": rel(path), "line": idx + 1,
                "rigidity": "rigid", "phantom_params": [], "body": "",
                "reason": f"`{kind}` introduces a genuinely new type; its "
                          f"parameters cannot be erased by unification",
            })
            continue

        span = declaration_span(lines, idx)
        if ":=" not in span:
            # No locatable body — almost always `where`-syntax VALUE defs, not
            # type formers. Counted separately so the coverage claim is checkable
            # rather than asserted: `parse_failures_typelike` is the number that
            # could actually hide a decorative type.
            parse_failures[0] += 1
            if re.search(r":\s*(?:Type|Sort)\b", span):
                parse_failures[1] += 1
            continue
        header, _, body = span.partition(":=")

        # Only interested in TYPE formers: result type is Type/Sort.
        result_ty = header.rsplit(":", 1)[-1] if ":" in header else ""
        if not re.search(r"\b(?:Type|Sort)\b", result_ty):
            continue

        groups = parse_binder_groups(header)
        if not any(names for names, _ in groups):
            continue

        body_clean = body.strip()
        phantom = phantom_parameters(groups, body_clean)

        body_head = body_clean.split()[0] if body_clean.split() else ""
        body_is_base = body_head in BASE_TYPES
        body_is_rigid = any(body_head.startswith(h) for h in RIGID_BODY_HEADS) \
            or body_clean.startswith("{") and "//" in body_clean

        if phantom and body_is_base:
            rigidity, reason = "decorative", (
                f"parameter(s) {', '.join(p['param'] for p in phantom)} do not "
                f"occur in the body `{body_clean[:40]}`, so every instantiation "
                f"is the same type"
            )
        elif body_is_rigid:
            rigidity, reason = "rigid", f"body head `{body_head}` is a rigid former"
        elif phantom:
            rigidity, reason = "decorative", (
                f"parameter(s) {', '.join(p['param'] for p in phantom)} do not "
                f"occur in the body"
            )
        else:
            rigidity, reason = "rigid", "every parameter occurs in the body"

        suppressed = any(
            SUPPRESSION in raw_lines[k]
            for k in range(max(0, idx - 4), min(len(raw_lines), idx + 1))
        )

        formers.append({
            "name": name, "kind": kind, "file": rel(path), "line": idx + 1,
            "rigidity": rigidity, "phantom_params": phantom,
            "body": re.sub(r"\s+", " ", body_clean)[:100],
            "reason": reason, "suppressed": suppressed,
            "reducible": kind == "abbrev",
            "disclosed": disclosure_near(raw_lines, idx),
        })

    return formers, tuple(parse_failures)


# ---------------------------------------------------------------------------
# Enforcement-claim extraction
# ---------------------------------------------------------------------------

def comment_blocks(content):
    """Yield (line_number, text) for every comment / docstring block."""
    blocks = []
    lines = content.split("\n")
    i = 0
    while i < len(lines):
        line = lines[i]
        if "/-" in line:
            start = i
            buf, depth = [], 0
            j = i
            while j < len(lines):
                depth += lines[j].count("/-") - lines[j].count("-/")
                buf.append(lines[j])
                if depth <= 0:
                    break
                j += 1
            blocks.append((start + 1, "\n".join(buf)))
            i = j + 1
            continue
        if "--" in line:
            blocks.append((i + 1, line))
        i += 1
    return blocks


def find_claims(path, content):
    claims = []
    for lineno, text in comment_blocks(content):
        flat = re.sub(r"\s+", " ", text)
        hedged = any(re.search(h, flat, re.I) for h in HEDGE_PATTERNS)
        for pat, label in CLAIM_PATTERNS:
            m = re.search(pat, flat, re.I)
            if not m:
                continue
            lo, hi = max(0, m.start() - 200), min(len(flat), m.end() + 200)
            excerpt = flat[lo:hi].strip()
            subjects = sorted(set(
                re.findall(r"\b([A-Z][A-Za-z0-9_]{2,})\b", excerpt)
            ))
            claims.append({
                "file": rel(path), "line": lineno, "phrase": label,
                "hedged": hedged, "excerpt": excerpt[:320],
                "candidate_subjects": subjects[:12],
            })
            break  # one claim per comment block is enough
    return claims


# ---------------------------------------------------------------------------
# Analysis
# ---------------------------------------------------------------------------

def analyse(scan_root):
    files = find_lean_files(scan_root)
    all_formers, all_claims = [], []
    parse_failures = parse_failures_typelike = 0

    for fp in files:
        content = read_file(fp)
        if content is None:
            continue
        formers, (pf, pft) = extract_type_formers(fp, content)
        parse_failures += pf
        parse_failures_typelike += pft
        all_formers.extend(formers)
        all_claims.extend(find_claims(fp, content))

    by_name = {}
    for f in all_formers:
        by_name.setdefault(f["name"], []).append(f)

    decorative = [f for f in all_formers
                  if f["rigidity"] == "decorative" and not f.get("suppressed")]
    decorative_names = {f["name"] for f in decorative}
    decorative_by_file = {}
    for f in decorative:
        decorative_by_file.setdefault(f["file"], []).append(f)

    findings = []
    claims_corroborated, claims_unresolved = 0, 0

    for c in all_claims:
        # Resolve the claim's subject: a named decorative type wins; then a
        # decorative type defined in the same file; then any rigid match.
        hit = None
        for s in c["candidate_subjects"]:
            if s in decorative_names:
                hit = next(f for f in decorative if f["name"] == s)
                break
        if hit is None and c["file"] in decorative_by_file:
            hit = decorative_by_file[c["file"]][0]

        if hit is not None:
            findings.append({
                "severity": "informational" if c["hedged"] else "critical",
                "kind": "claim_over_decorative_type",
                "file": c["file"], "line": c["line"],
                "claim_phrase": c["phrase"], "claim_excerpt": c["excerpt"],
                "backing_type": hit["name"],
                "backing_type_site": f"{hit['file']}:{hit['line']}",
                "backing_kind": hit["kind"],
                "backing_body": hit["body"],
                "why": (
                    f"the prose asserts a compile-time guarantee, but "
                    f"`{hit['name']}` is {hit['kind']} with "
                    f"{hit['reason']}"
                    + (" — and `abbrev` is @[reducible], so unification sees "
                       "through the index even in hand-guarded operations"
                       if hit.get("reducible") else "")
                ),
                "hedged": c["hedged"],
            })
            continue

        resolved_rigid = [s for s in c["candidate_subjects"] if s in by_name]
        if resolved_rigid:
            claims_corroborated += 1
            findings.append({
                "severity": "informational",
                "kind": "claim_over_rigid_type",
                "file": c["file"], "line": c["line"],
                "claim_phrase": c["phrase"], "claim_excerpt": c["excerpt"],
                "backing_type": resolved_rigid[0],
                "backing_type_site": (
                    f"{by_name[resolved_rigid[0]][0]['file']}:"
                    f"{by_name[resolved_rigid[0]][0]['line']}"),
                "backing_kind": by_name[resolved_rigid[0]][0]["kind"],
                "backing_body": by_name[resolved_rigid[0]][0]["body"],
                "why": "backing type has a plausible enforcement mechanism "
                       "(structural check only — not a proof of safety)",
                "hedged": c["hedged"],
            })
        else:
            claims_unresolved += 1
            findings.append({
                "severity": "medium",
                "kind": "claim_without_resolvable_type",
                "file": c["file"], "line": c["line"],
                "claim_phrase": c["phrase"], "claim_excerpt": c["excerpt"],
                "backing_type": None, "backing_type_site": None,
                "backing_kind": None, "backing_body": None,
                "why": "no type defined in this repo could be matched to the "
                       "claim; as written it is unverifiable",
                "hedged": c["hedged"],
            })

    claimed_types = {f["backing_type"] for f in findings
                     if f["kind"] == "claim_over_decorative_type"}
    for f in decorative:
        if f["name"] in claimed_types:
            continue
        disclosed = f.get("disclosed", False)
        findings.append({
            "severity": "informational" if disclosed else "high",
            "kind": ("disclosed_placeholder_type" if disclosed
                     else "latent_decorative_type"),
            "file": f["file"], "line": f["line"],
            "claim_phrase": None, "claim_excerpt": None,
            "backing_type": f["name"], "backing_type_site": f"{f['file']}:{f['line']}",
            "backing_kind": f["kind"], "backing_body": f["body"],
            "why": f["reason"] + (
                " — `abbrev` additionally makes the alias reducible, so even "
                "explicitly guarded operations on it stop guarding"
                if f.get("reducible") else "")
            + (" (DISCLOSED: nearby prose already names this a placeholder / "
               "stand-in, so it is honest scaffolding, not a hidden defect)"
               if disclosed else ""),
            "hedged": False,
            "disclosed": disclosed,
        })

    order = {"critical": 0, "high": 1, "medium": 2, "informational": 3}
    findings.sort(key=lambda f: (order[f["severity"]], f["file"], f["line"]))

    stats = {
        "files_scanned": len(files),
        "type_formers_found": len(all_formers),
        "decorative_type_formers": len(decorative),
        "enforcement_claims_found": len(all_claims),
        "claims_corroborated_by_rigid_type": claims_corroborated,
        "claims_unresolvable": claims_unresolved,
        "parse_failures": parse_failures,
        "parse_failures_typelike": parse_failures_typelike,
        "critical": sum(1 for f in findings if f["severity"] == "critical"),
        "high": sum(1 for f in findings if f["severity"] == "high"),
        "medium": sum(1 for f in findings if f["severity"] == "medium"),
        "informational": sum(1 for f in findings if f["severity"] == "informational"),
    }
    return findings, stats, decorative


# ---------------------------------------------------------------------------
# Executable witnesses
# ---------------------------------------------------------------------------

def module_of(relpath):
    return relpath[:-len(".lean")].replace("/", ".")


def emit_probes(decorative, outdir):
    """Write Lean files that FAIL to error iff the index is decorative."""
    os.makedirs(outdir, exist_ok=True)
    written = []
    for f in decorative:
        if not f["phantom_params"]:
            continue
        mod = module_of(f["file"])
        param = f["phantom_params"][0]["param"]
        probe = f"""-- AUTO-GENERATED probe for a suspected decorative type index.
-- Type: `{f['name']}` ({f['kind']}) at {f['file']}:{f['line']}
-- Phantom parameter: `{param}` ({f['phantom_params'][0]['signal']})
--
-- If the index were load-bearing these `example`s would FAIL to elaborate.
-- Run:  lake env lean {os.path.join(outdir, f["name"] + "_probe.lean")}
-- A CLEAN EXIT (no errors) FALSIFIES any "the type system enforces this"
-- claim attached to `{f['name']}`.

import {mod}

-- Instantiate `{f['name']}` at two DIFFERENT arguments and check whether the
-- results are interchangeable. Fill in the two arguments for this type:
--
--   example (x : {f['name']} ARG1) : {f['name']} ARG2 := x
--
-- and whether raw arithmetic crosses the index:
--
--   example (x : {f['name']} ARG1) (y : {f['name']} ARG2) := x + y
"""
        path = os.path.join(outdir, f["name"] + "_probe.lean")
        with open(path, "w", encoding="utf-8") as fh:
            fh.write(probe)
        written.append(path)
    return written


# ---------------------------------------------------------------------------
# Self-test
# ---------------------------------------------------------------------------

FIXTURE_TEXT = '''-- Planted fixture for detect-phantom-enforcement.py.
-- Positives must be flagged; negative controls must NOT be.

namespace FraudCorpus

structure Dim where
  n : Int

/-- POSITIVE (critical): claim + decorative backing type.
    Values carry their dimension at the type level, so dimensional errors
    are caught at compile time. -/
abbrev Decorated (_d : Dim) : Type := Nat

/-- POSITIVE (high): decorative, no claim attached. -/
abbrev SilentlyDecorated (_d : Dim) : Type := Nat

/-- NEGATIVE control: the parameter genuinely occurs in the body. -/
def Honest (d : Dim) : Type := { n : Nat // n = d.n.toNat }

/-- NEGATIVE control: a real structure. The type system enforces this. -/
structure RigidQty (d : Dim) where
  val : Nat

/-- NEGATIVE control: phantom but disclosed.
    phantom-by-design -- documentation tag only, enforces nothing. -/
abbrev Tagged (_t : Dim) : Type := Nat

end FraudCorpus
'''


def self_test():
    os.makedirs(FIXTURE_DIR, exist_ok=True)
    if not os.path.isfile(FIXTURE):
        with open(FIXTURE, "w", encoding="utf-8") as fh:
            fh.write(FIXTURE_TEXT)

    import tempfile
    with tempfile.TemporaryDirectory() as td:
        with open(os.path.join(td, "fixture.lean"), "w", encoding="utf-8") as fh:
            fh.write(read_file(FIXTURE) or FIXTURE_TEXT)
        findings, stats, _ = analyse(td)

    flagged = {f["backing_type"] for f in findings
               if f["severity"] in ("critical", "high")}
    expect_pos = {"Decorated", "SilentlyDecorated"}
    expect_neg = {"Honest", "RigidQty", "Tagged"}

    missed = expect_pos - flagged
    leaked = expect_neg & flagged
    ok = not missed and not leaked

    print("detect-phantom-enforcement self-test")
    print(f"  fixture              : {rel(FIXTURE)}")
    print(f"  flagged (crit/high)  : {sorted(flagged) or '—'}")
    print(f"  expected positives   : {sorted(expect_pos)}")
    print(f"  negative controls    : {sorted(expect_neg)}")
    if missed:
        print(f"  MISSED positives     : {sorted(missed)}")
    if leaked:
        print(f"  FALSE POSITIVES      : {sorted(leaked)}")
    print(f"  RESULT               : {'PASS' if ok else 'FAIL'}")
    return 0 if ok else 1


# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------

def main():
    ap = argparse.ArgumentParser(
        description="Detect prose claiming type-level enforcement that is "
                    "backed by a phantom (decorative) type index")
    ap.add_argument("--json", action="store_true", help="Print report JSON")
    ap.add_argument("--summary", action="store_true", help="Counts only")
    ap.add_argument("--gate", action="store_true",
                    help="Exit 1 on CRITICAL findings; 2 if nothing scanned")
    ap.add_argument("--root", type=str, default=None,
                    help="Override Lean source root (skips writing the report)")
    ap.add_argument("--self-test", action="store_true",
                    help="Run against the planted fixture and check both "
                         "positives and negative controls")
    ap.add_argument("--emit-probes", type=str, default=None, metavar="DIR",
                    help="Write executable Lean witnesses for each decorative "
                         "type into DIR")
    args = ap.parse_args()

    if args.self_test:
        return self_test()

    scan_root = args.root or LEAN_DIR
    corpus_mode = args.root is not None

    findings, stats, decorative = analyse(scan_root)

    report = {
        "generated": datetime.now(timezone.utc).isoformat(),
        "root": rel(scan_root),
        "findings": findings,
        "decorative_type_formers": decorative,
        "stats": stats,
    }

    if args.emit_probes:
        written = emit_probes(decorative, args.emit_probes)
        report["probes_written"] = [rel(p) for p in written]

    if not corpus_mode:
        with open(REPORT_PATH, "w", encoding="utf-8") as fh:
            json.dump(report, fh, indent=2)

    if args.json:
        print(json.dumps(report, indent=2))
    elif args.summary:
        print(f"Phantom-enforcement: {stats['critical']} critical · "
              f"{stats['high']} high · {stats['medium']} medium · "
              f"{stats['informational']} info  "
              f"({stats['decorative_type_formers']} decorative type formers / "
              f"{stats['type_formers_found']} formers, "
              f"{stats['enforcement_claims_found']} enforcement claims, "
              f"{stats['files_scanned']} files, "
              f"{stats['parse_failures']} unparsed bodies, of which "
              f"{stats['parse_failures_typelike']} could be type formers)")
    else:
        print("=" * 78)
        print("DECORATIVE TYPE-LEVEL ENFORCEMENT")
        print("=" * 78)
        for f in findings:
            if f["severity"] == "informational":
                continue
            loc = f"{f['file']}:{f['line']}"
            print(f"\n[{f['severity'].upper()}] {f['kind']}  {loc}")
            if f["backing_type"]:
                print(f"  backing type : {f['backing_kind']} {f['backing_type']}"
                      f"  ({f['backing_type_site']})")
                print(f"  body         : {f['backing_body']}")
            if f["claim_excerpt"]:
                print(f"  claim        : \"…{f['claim_excerpt'][:200]}…\"")
            print(f"  why          : {f['why']}")
        print("\n" + "-" * 78)
        print(f"{stats['critical']} critical · {stats['high']} high · "
              f"{stats['medium']} medium · {stats['informational']} info "
              f"(corroborated claims: {stats['claims_corroborated_by_rigid_type']})")
        print(f"report: {rel(REPORT_PATH)}")

    if args.gate:
        if stats["files_scanned"] == 0 or stats["type_formers_found"] == 0:
            print("FAIL-CLOSED: nothing scanned", file=sys.stderr)
            return 2
        if stats["critical"] > 0:
            return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
