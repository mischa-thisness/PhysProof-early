#!/usr/bin/env python3
"""pexp-739-01 measurement: structures with an explicit parameter that occurs
in no field type ("rigid phantom parameter sites").

Definition (matches the s739 baseline of 2 = SpectralMeasure +
JointSpectralMeasure in PVMIntegration.lean): a *site* is one `structure`
declaration having at least one EXPLICIT `(name : Type)` binder whose name
appears in none of that declaration's field types.

v2 fixes two bugs found by reading v1's output against the source:
  * identifier matching was ASCII-only, so every Greek/fraktur parameter
    (𝔤, α, γ, ω, δ, ε, ι, Δ₀) read as unused — 8 of v1's 25 hits;
  * `structure` appearing as an English word inside a comment or docstring
    was parsed as a declaration ("structure on", "structure used").

Declared limits: regex parse, not elaboration; `extends` clauses approximated;
old-style `structure X := ...` (no `where`) skipped.

v3 (2026-07-29) adds DISPOSITIONS, which is what the proposal to wire this
into `make rigor` (prop-2026-07-29-003) named as the precondition: "the
detector needs an allowlist before it can be a gate rather than a report."
An unclassified count of 12 is not actionable — a reader cannot tell which
sites are defects. Output is now split three ways:

  by-design  a phantom parameter that is the POINT of the declaration
  gated      a real defect already owned by an open proposal
  NEW        needs one design decision per site

Only two things are encoded, both verified against the source rather than
assumed:

  * the UNDERSCORE RULE, which is mechanical, not a judgement: Lean's own
    convention is that a binder named `_x` is deliberately unused. Encoding
    the convention is not an allowlist entry, so it applies everywhere.
  * a disposition table with exactly three entries, each checked by reading
    the declaration (see the notes in DISPOSITIONS).

Everything else stays NEW. Eight sites are NEW today, and several of them
look like the same phantom-type-index pattern as `Quantity` — but "looks
like" is not a disposition, and guessing here would be the exact failure the
2026-07-28 audit found in the other detectors: a plausible classification
that nobody verified.
"""
import argparse
import json
import re
import pathlib
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent / "PhysProof"
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
from _lean_comments import strip_comments_and_strings  # noqa: E402

# (structure name) -> (disposition, note). Keyed by name because these
# declarations are stable; a rename should re-surface the site as NEW rather
# than silently inherit a disposition.
DISPOSITIONS = {
    # Units.lean's docstring is an extended argument that `d` exists precisely
    # to make dimensional typing rigid: there is deliberately no
    # `Field (Quantity d)` and no coercion to ℝ, and multiplication is graded
    # `Quantity d → Quantity e → Quantity (d + e)`. The parameter being absent
    # from the single field's type IS the design — it is a type-level index.
    "Quantity": ("by-design",
                 "phantom type index; graded mul + no Field instance depend on it"),
    # Both parameters are underscore-prefixed, so the underscore rule already
    # covers this; kept as an explicit entry so the site reads as decided
    # rather than as an artefact of a general rule.
    "AssocSection": ("by-design",
                     "_PB / _rho underscore-marked as intentionally unused"),
    # The s739 baseline pair. Already owned: prop-2026-07-27-001 proposes
    # adding a `represents` field precisely because the operator parameter is
    # currently decorative. Not a new finding; a tracked one.
    "SpectralMeasure": ("gated",
                        "prop-2026-07-27-001 — add `represents`; operator param decorative"),
    "JointSpectralMeasure": ("gated",
                             "prop-2026-07-27-001 — same decorative-operator defect"),
    # ── 2026-07-30 triage (Mischa-directed) — each note names the EVIDENCE,
    # per the standing rule that "resembles a known pattern" is not a
    # disposition. Every declaration and its consumers were read.
    "SimplicialMesh": ("by-design",
                       "dimension index; consumed one decl later by Hinge.card_eq"
                       " (= d − 1) via the shared parameter, and threaded through"
                       " reggeAction / CDT's FoliatedMesh"),
    "LieAlgebraOf": ("by-design",
                     "placeholder-tier index: the docstring's own TODO retargets"
                     " the type to TangentSpace I (1 : G), which consumes G;"
                     " the parameter IS the type's identity (𝔤 = Lie(G))"),
    "BlockSpinTransformation": ("by-design",
                                "dimension index (blockFactor^d blocking, Balaban"
                                " d=4 program); threaded via RG data fields"
                                " typed `BlockSpinTransformation d`"
                                " (RenormalizationGroup.lean:176)"),
    "FiniteVolumeSchwingerFamily": ("by-design",
                                    "dimension index consumed by theorem HYPOTHESES"
                                    " (2 ≤ d) across the whole file. Recorded wart:"
                                    " SchwingerFunction is globally 4-D-pinned"
                                    " (Fin (4*n) in OsterwalderSchrader.lean), so a"
                                    " d ≠ 4 family is typeable while its Schwinger"
                                    " functions remain 4-D objects"),
    "BandStructure": ("gated",
                      "prop-2026-07-30-002 — lattice param L is load-bearing"
                      " INTENT: sibling BlochFunction.periodic consumes its L;"
                      " the missing field is reciprocal-lattice periodicity of"
                      " `energy`"),
}

BINDER = re.compile(r"\(([^():]+?)\s*:\s*((?:[^()]|\([^()]*\))*)\)")
# Unicode-aware: \w covers Greek, fraktur, subscripts; add Lean's ' ! ?
IDENT = re.compile(r"[\w'!?]+", re.UNICODE)
# The parent-structure application in an `extends` clause, up to `where` or the
# end of the header. Multiple parents are comma-separated and all are captured
# by the single run to end-of-header.
EXTENDS = re.compile(r"\bextends\b(.*)", re.DOTALL)

def scan_source(text, relpath):
    """Scan ONE Lean source. Returns (sites, structures_scanned).

    Extracted from the module-level loop in v5 (s790) so the three mechanical
    rules — underscore, sibling-binder, extends — can be regression-tested.
    Each was added after a live false positive, and nothing failed when the
    earlier two were written, so a future refactor could silently drop one and
    the detector would just start reporting phantom defects that are not.
    """
    sites = []
    scanned = 0
    lines = text.split("\n")
    depth = 0  # block-comment nesting
    for i, line in enumerate(lines):
        raw = line
        in_comment_at_start = depth > 0
        depth += raw.count("/-") - raw.count("-/")
        if depth < 0:
            depth = 0
        if in_comment_at_start:
            continue
        m = re.match(
            r"\s*(?:@\[[^\]]*\]\s*)?(?:private\s+|protected\s+)?structure\s+"
            r"([A-Za-z_][\w'.]*)(\s.*)?$", raw)
        if not m:
            continue
        header = m.group(2) or ""
        j = i
        while "where" not in header and j + 1 < len(lines) and j - i < 12:
            j += 1
            header += " " + lines[j]
        if "where" not in header:
            continue
        scanned += 1
        params_src = header.split("where")[0]
        binders = []
        for bm in BINDER.finditer(params_src):
            binders.extend(bm.group(1).split())
        if not binders:
            continue
        # Collect the whole indented body VERBATIM (comment lines included) and
        # strip comments once, on the blob. v2 skipped comment-interior lines
        # here AND stripped on the blob, which left dangling `/--` openers that
        # then swallowed the fields after them — 2 of v2's 13 hits.
        fields, k = [], j + 1
        while k < len(lines):
            ln = lines[k]
            if ln.strip() == "":
                k += 1
                continue
            if not (ln.startswith(" ") or ln.startswith("\t")):
                break
            fields.append(ln)
            k += 1
        # strip doc/line comments from the field block BEFORE reading names:
        # a docstring that mentions the parameter must not count as a use.
        blob = "\n".join(fields)
        blob = strip_comments_and_strings(blob)
        field_types = [fl.split(":", 1)[1] if ":" in fl else fl
                       for fl in blob.split("\n")]
        used = set(IDENT.findall(" ".join(field_types)))
        # Sibling-binder-type usage (v4, 2026-07-30 triage): a parameter that
        # appears in ANOTHER binder's TYPE is not phantom — it is structurally
        # required to state that binder. The two live false positives of this
        # class: ConnectionForm's `M`, consumed by `(PB : PrincipalBundle G P
        # M)`; and InfiniteVolumeLimitData's `d`, consumed by `(family :
        # FiniteVolumeSchwingerFamily d)`. v3 checked only FIELD types, so
        # both read as unused. Mechanical rule, like the underscore rule —
        # not an allowlist entry. (Binder-name occurrences on the left of `:`
        # are already what `binders` collects; here we take the idents of the
        # right-hand TYPE side of every `(… : …)` group in the header.)
        for bm in BINDER.finditer(params_src):
            used |= set(IDENT.findall(bm.group(2)))
        # EXTENDS rule (v5, s790). Same shape as the sibling-binder rule above,
        # and the third mechanical rule rather than an allowlist entry. A
        # parameter consumed by the parent-structure application in an
        # `extends` clause is structurally required — you cannot state the
        # parent without it — even though it appears in no field of the CHILD's
        # own `where` block. The module docstring listed "`extends` clauses
        # approximated" as a declared limit and then never implemented any
        # handling, so the clause sat inside `params_src` and was scanned only
        # for binders, never for uses.
        #
        # The live false positive this closes: LocallyTrivialPrincipalBundle
        # (`extends PrincipalBundle G P M`), whose G and P read as phantom
        # while the parent's every field consumes them. It was the sole NEW
        # site, so the gate was red on a defect that did not exist.
        for em in EXTENDS.finditer(params_src):
            used |= set(IDENT.findall(em.group(1)))
        # The underscore rule: `_x` is Lean's own marker for a binder that is
        # deliberately unused, so an underscore-prefixed phantom is not a
        # finding. Mechanical convention, applied everywhere, not an allowlist.
        phantom = [b for b in binders
                   if b not in used and not b.startswith("_")]
        if phantom:
            sites.append((relpath, i + 1, m.group(1), phantom))
    return sites, scanned


# ── Self-test (v5, s790) ─────────────────────────────────────────────────
# Each mechanical rule was added after a live false positive, and each time
# NOTHING FAILED to say the previous rule was still needed. A refactor could
# silently drop one and the detector would quietly start reporting phantom
# defects that are not defects — which is how the gate went red on
# LocallyTrivialPrincipalBundle. These fixtures are the tripwire: remove a
# rule and the corresponding case flips to a finding.
SELF_TEST_CASES = [
    # (name, source, expected phantom binder names)
    ("extends-consumes-params",
     "structure Child (G : Type*) (P : Type*) (M : Type*) (i : Type*)\n"
     "    extends Parent G P M where\n"
     "  sel : i -> Set M\n",
     []),  # G, P consumed by `extends`; M and i by the field
    ("extends-rule-removed-would-flag",
     "structure Child2 (G : Type*) (M : Type*)\n"
     "    extends Parent G where\n"
     "  sel : Set M\n",
     []),  # G ONLY reachable through `extends` — the load-bearing case
    ("sibling-binder-consumes",
     # Faithful to ConnectionForm, the live case the v4 rule was written for:
     # M appears ONLY inside the sibling binder PB's type, never in a field.
     "structure Conn (G : Type*) (P : Type*) (M : Type*)\n"
     "    (PB : PrincipalBundle G P M) where\n"
     "  form : P -> G\n"
     "  compat : PB.proj = PB.proj\n",
     []),
    ("underscore-marked-unused",
     "structure Assoc (_PB : Type*) (_rho : Type*) (X : Type*) where\n"
     "  car : X\n",
     []),
    ("genuine-phantom-still-caught",
     "structure Quantity2 (d : Dim) where\n"
     "  val : Real\n",
     ["d"]),  # the POSITIVE control — a real phantom must still fire
    ("docstring-mention-is-not-a-use",
     "structure Doc (d : Dim) where\n"
     "  /-- mentions d in prose only -/\n"
     "  val : Real\n",
     ["d"]),
]


def self_test() -> int:
    failures = []
    for name, src, expected in SELF_TEST_CASES:
        found, _ = scan_source(src, "fixture.lean")
        got = sorted(b for _f, _l, _n, ph in found for b in ph)
        if got != sorted(expected):
            failures.append(f"  {name}: expected {sorted(expected)}, got {got}")
    if failures:
        print("SELF-TEST FAILURES:")
        print("\n".join(failures))
        return 2
    print(f"SELF-TEST: {len(SELF_TEST_CASES)} fixtures PASS")
    return 0


ap = argparse.ArgumentParser(description=__doc__,
                             formatter_class=argparse.RawDescriptionHelpFormatter)
ap.add_argument("--summary", action="store_true", help="one line, for suites")
ap.add_argument("--self-test", action="store_true",
                help="regression-test the three mechanical rules; modifies nothing")
ap.add_argument("--json", action="store_true", help="machine-readable")
ap.add_argument("--gate", action="store_true",
                help="exit 1 if any NEW (undisposed) site exists")
args = ap.parse_args()

if args.self_test:
    raise SystemExit(self_test())

sites = []
scanned = 0
for path in sorted(ROOT.rglob("*.lean")):
    _s, _n = scan_source(
        path.read_text(encoding="utf-8", errors="replace"),
        str(path.relative_to(ROOT.parent)))
    sites.extend(_s)
    scanned += _n

buckets = {"by-design": [], "gated": [], "NEW": []}
for p, ln, nm, ph in sites:
    disp, note = DISPOSITIONS.get(nm, ("NEW", ""))
    buckets[disp].append({"file": p, "line": ln, "structure": nm,
                          "phantom": ph, "note": note})

n_new = len(buckets["NEW"])

if args.json:
    print(json.dumps({"scanned": scanned, "total": len(sites),
                      "buckets": buckets}, indent=2))
elif args.summary:
    print(f"phantom-params: {len(sites)} sites "
          f"[{n_new} NEW / {len(buckets['gated'])} gated / "
          f"{len(buckets['by-design'])} by-design] over {scanned} structures")
else:
    print(f"structures scanned (with `where` header): {scanned}")
    print(f"PHANTOM PARAMETER SITES: {len(sites)}  "
          f"({n_new} NEW / {len(buckets['gated'])} gated / "
          f"{len(buckets['by-design'])} by-design)")
    for label in ("NEW", "gated", "by-design"):
        if not buckets[label]:
            continue
        print(f"\n--- {label} ({len(buckets[label])}) ---")
        for s in buckets[label]:
            tail = f"   [{s['note']}]" if s["note"] else ""
            print(f"  {s['file']}:{s['line']}  structure {s['structure']}  "
                  f"phantom={s['phantom']}{tail}")
    if n_new:
        print(f"\n{n_new} site(s) need one design decision each: is the "
              f"parameter load-bearing (add a field that uses it) or "
              f"decorative (drop it, or underscore-mark it)?")

raise SystemExit(1 if (args.gate and n_new) else 0)
