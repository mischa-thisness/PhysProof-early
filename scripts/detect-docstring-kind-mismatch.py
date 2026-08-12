#!/usr/bin/env python3
"""
detect-docstring-kind-mismatch.py — a docstring that claims a proof-kind the
ledger disagrees with.

WHY THIS EXISTS (s814). Session 797's audit corrected the proof-kind of four
declarations by writing `-- CLASSIFICATION (corrected s797): axiom_discharged`
in an in-body comment. On all four it left the DOCSTRING above saying
`genuine`. A reader meets the docstring first, so the correction lost to the
claim it was correcting — for fifteen sessions on `jost_cpt_theorem` (found
s813) and seventeen on `yang_mills_existence_and_mass_gap_unconditional`, the
Clay Millennium headline (found s814).

The ledger was right the whole time. `classify-proof-kind.py` counted all four
as axiom-discharged. What went unchecked was the prose, and nothing in this
repository checks prose (`docstring_is_a_proposition`, s763).

WHAT IT CHECKS. For every declaration classified in `.proof-kind-summary.json`,
if the docstring makes an ASSERTIVE proof-kind claim about *itself*, that claim
must match the classified kind.

WHAT IT DELIBERATELY DOES NOT FLAG — these are the false positives that made
the s814 prototype 3-real-out-of-8, and skipping them is the whole difference
between a detector and noise:

  * "Companion to the conditional-form `X`" — the `_unconditional` companion
    idiom naming its sibling. Not a claim about itself.
  * "the genuine Yang-Mills vacuum", "genuine YM Schwinger functions" — the
    ordinary English word, not the bucket name.
  * A comment quoting a retracted claim in order to reject it ("the prior
    comment argued `genuine` … escaping a syntactic scanner is not a
    classification"). s797's own corrections read this way.
  * Disclosures that use a detector's silence as a reason to DISTRUST a pin
    (`casimir_zero` in SU2Irreps.lean) — the opposite of evasion.

Usage:
    python3 scripts/detect-docstring-kind-mismatch.py            # report
    python3 scripts/detect-docstring-kind-mismatch.py --self-test
    python3 scripts/detect-docstring-kind-mismatch.py --strict   # exit 1 on hits
"""
import argparse
import json
import os
import re
import sys

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SUMMARY = os.path.join(PROJECT_DIR, ".proof-kind-summary.json")

# An ASSERTIVE claim about this declaration's own kind.
CLAIM_RE = re.compile(
    r"(?:"
    r"STATUS:\s*[`*\s]*(?P<k1>genuine|axiom[_-]discharged|specified|vacuous)"
    r"|proof[-_ ]kind:\s*[`*\s]*(?P<k2>genuine|axiom[_-]discharged|specified|vacuous)"
    r"|[Tt]he proof (?:does|is) (?:a )?(?P<k3>genuine)\b"
    r"|this is a (?P<k4>genuine) (?:theorem|proof)\b"
    r"|(?P<k5>genuine)[`*\s]*proof[-_ ]kind"
    r")", re.M | re.I)

# A kind word is NOT a self-claim when it is being QUOTED from a retracted
# paragraph. Checked only in the text BEFORE the match, because a correction
# states the true kind first and the retraction second — suppressing on text
# that FOLLOWS would silence exactly the corrected docstrings we want to read
# as correct. (s814: this is what made the first draft's self-test fail.)
RETRACTION_BEFORE = [
    r"paragraph this replaces",
    r"prior comment argued",
    r"replaces claimed",
    r"had said",
    r"formerly claimed",
    r"used to (?:say|claim|read)",
]
# The companion idiom and ordinary-English uses of "genuine" are excluded by
# CLAIM_RE itself, which requires an assertive framing (STATUS: / proof-kind: /
# "the proof does genuine"). "Companion to the conditional-form X" and "the
# genuine Yang-Mills vacuum" do not match it at all — verified by self-test.

DECL_RE = re.compile(
    r"^\s*(?:private\s+|protected\s+|noncomputable\s+)*"
    r"(?:theorem|lemma)\s+([A-Za-z_][A-Za-z_0-9'.]*)")


def normalise(k):
    return (k or "").replace("-", "_").lower()


def docstring_claim(doc):
    """Return the docstring's assertive claim about its OWN proof-kind, or
    None. A claim quoted from a retracted paragraph does not count."""
    for m in CLAIM_RE.finditer(doc):
        before = doc[max(0, m.start() - 160):m.start()]
        if any(re.search(pat, before, re.I) for pat in RETRACTION_BEFORE):
            continue
        return normalise(next(v for v in m.groupdict().values() if v))
    return None


def kind_index():
    """decl_name -> classified kind.

    Built from the DETECTOR REPORTS rather than from
    `.proof-kind-summary.json`, which carries counts and not members — the
    same shape of gap this detector exists to catch, one level up. Reading
    the reports directly also means the index cannot drift from what the
    classifier actually unions (the s813 one-sided-wiring failure)."""
    idx = {}

    def load(name):
        p = os.path.join(PROJECT_DIR, name)
        try:
            return json.load(open(p))
        except Exception:
            return {}

    cond = load(".conditional-form-report.json")
    for e in cond.get("conditional_form", []) + cond.get("tautological", []):
        if e.get("name"):
            idx[e["name"].split()[-1]] = "specified"
    exf = load(".exfalso-vacuous-report.json")
    for e in exf.get("findings", []):
        if e.get("theorem"):
            idx[e["theorem"]] = "vacuous"
    # axiom_discharged last: it is the union the classifier uses and wins ties.
    for e in load(".axiom-discharge-report.json").get("findings", []):
        if e.get("theorem"):
            idx[e["theorem"]] = "axiom_discharged"
    for e in load(".conclusion-defeq-report.json").get("findings", []):
        if e.get("severity") == "high" and e.get("theorem"):
            idx[e["theorem"]] = "axiom_discharged"
    return idx


def scan_tree(kinds):
    hits = []
    for root, _dirs, files in os.walk(os.path.join(PROJECT_DIR, "PhysProof")):
        for fn in files:
            if not fn.endswith(".lean"):
                continue
            path = os.path.join(root, fn)
            rel = os.path.relpath(path, PROJECT_DIR)
            try:
                lines = open(path, encoding="utf-8", errors="replace").read().split("\n")
            except Exception:
                continue
            for i, ln in enumerate(lines):
                m = DECL_RE.match(ln)
                if not m:
                    continue
                decl = m.group(1)
                j = i - 1
                while j >= 0 and lines[j].strip() == "":
                    j -= 1
                if j < 0 or not lines[j].rstrip().endswith("-/"):
                    continue
                k = j
                while k >= 0 and not lines[k].lstrip().startswith("/--"):
                    k -= 1
                if k < 0:
                    continue
                doc = "\n".join(lines[k:j + 1])
                claimed = docstring_claim(doc)
                if not claimed:
                    continue
                actual = kinds.get(decl)
                if actual and normalise(actual) != claimed:
                    hits.append((rel, i + 1, decl, claimed, normalise(actual)))
    return hits


FIXTURE_BAD = """/-- **Foo.**
    **STATUS: `genuine` proof-kind — closes it at the axiom level.** -/
theorem fixture_bad : True := trivial
"""
FIXTURE_OK = """/-- **Foo.**
    Companion to the conditional-form `fixture_sibling` above. -/
theorem fixture_ok : True := trivial
"""
FIXTURE_CORRECTED = """/-- **Foo.**
    **Proof-kind: `axiom_discharged`** (corrected s814). The paragraph this
    replaces claimed `genuine` proof-kind. -/
theorem fixture_corrected : True := trivial
"""


def self_test():
    ok = True
    got = docstring_claim(FIXTURE_BAD)
    if got != "genuine":
        print(f"FAIL: assertive claim not detected (got {got!r})"); ok = False
    got = docstring_claim(FIXTURE_OK)
    if got is not None:
        print(f"FAIL: companion idiom flagged (got {got!r})"); ok = False
    got = docstring_claim(FIXTURE_CORRECTED)
    if got != "axiom_discharged":
        print(f"FAIL: corrected docstring misread (got {got!r})"); ok = False
    print("self-test: PASS" if ok else "self-test: FAIL")
    return 0 if ok else 1


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--self-test", action="store_true")
    ap.add_argument("--strict", action="store_true", help="exit 1 on any hit")
    args = ap.parse_args()
    if args.self_test:
        return self_test()

    kinds = kind_index()
    print(f"kind index built from detector reports: {len(kinds)} classified "
          f"declaration(s)")
    if not kinds:
        print("NOTE: no detector reports found — run `make honesty` first. "
              "Reporting nothing is NOT evidence of cleanliness.")
    hits = scan_tree(kinds)
    print("=" * 70)
    print(f"docstring proof-kind claims disagreeing with the ledger: {len(hits)}")
    print("=" * 70)
    for rel, ln, decl, claimed, actual in hits:
        print(f"  {rel}:{ln}  {decl}")
        print(f"      docstring claims: {claimed}")
        print(f"      ledger says:      {actual}")
    if not hits:
        print("  (none)")
    return 1 if (args.strict and hits) else 0


if __name__ == "__main__":
    sys.exit(main())
