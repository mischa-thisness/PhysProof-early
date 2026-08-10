#!/usr/bin/env python3
"""sample-selfcertifying.py — build the two pre-registered samples for pexp-803-01.

THE EXPERIMENT (heartbeat 531)
------------------------------
Three of the four false axioms found in the s800-s803 arc carried a sentence
asserting that the transcription had ALREADY been checked. The sharpest was
session 648's, on the CPW halting axiom:

    "The axiom now states exactly the paper's Theorem 1 reduction."

That sentence was right about the definition it had just repaired and wrong
about the direction, and it carried the error for 155 sessions — because an
audit stamp is load-bearing prose that nothing in the build reads, and the next
reader sees the stamp and stops.

HYPOTHESIS: sentences of that shape are MORE often false than ordinary
citation-bearing prose, because writing one is the moment you stop looking.

FALSIFIER: if the two rates are comparable, the shape is not special and s648
was ordinary bad luck rather than a class.

WHY THIS SCRIPT EXISTS SEPARATELY FROM THE AUDIT
------------------------------------------------
The sampling rule is fixed HERE, before any hit is read, and it is
deterministic — no randomness, no judgement, no re-rolling. A defect-rate
comparison whose samples were chosen after looking at them measures the
chooser. That failure mode is the entire subject of the experiment, so running
it sloppily would be self-refuting.

SAMPLING RULE (pre-registered, s803)
------------------------------------
  TREATMENT pool: any docstring/comment block containing a self-certifying
    phrase — "now states exactly", "now matches", "verified against",
    "corrected to match", "now correctly", "confirmed against",
    "re-verified", "audited and", "now exactly", "checked against".
  CONTROL pool:  any docstring/comment block that bears a CITATION marker
    (arXiv id, doi, "Thm"/"Theorem" + numeral, "Prop." + numeral, "§" +
    numeral, or Author-Year) and contains NO self-certifying phrase.
  SAMPLE from each pool: sort by (file, line); take evenly spaced indices
    round(i * (N-1) / 9) for i in 0..9, deduplicated. Ten or fewer, spread
    across the tree rather than clustered in whichever file happens to sort
    first.

Usage:
    python3 scripts/sample-selfcertifying.py --json META/pexp-803-01-sample.json
"""

from __future__ import annotations

import argparse
import json
import re
from pathlib import Path

SELF_CERT_PATTERNS = [
    r"now states exactly",
    r"now matches",
    r"now exactly",
    r"now correctly",
    r"verified against",
    r"re-?verified",
    r"confirmed against",
    r"checked against",
    r"corrected to match",
    r"audited and (?:found|confirmed|verified)",
    r"now agrees with",
    r"matches the (?:paper|source|literature|reference)",
]
SELF_CERT_RE = re.compile("|".join(SELF_CERT_PATTERNS), re.IGNORECASE)

CITATION_PATTERNS = [
    r"arXiv:\s*\d{4}\.\d{4,5}",
    r"doi:\s*10\.\d{4,}",
    r"\bThm\.?\s*[IVXLC0-9]",
    r"\bTheorem\s+[IVXLC0-9]",
    r"\bProp(?:osition)?\.?\s*[IVXLC0-9]",
    r"§\s*[0-9IVXLC]",
    r"\b[A-Z][a-zA-Z\-]+ (?:&|and) [A-Z][a-zA-Z\-]+,?\s*(?:\*)?[A-Z]",
    r"\b(?:Reed|Simon|Rudin|Glimm|Jaffe|Streater|Wightman|Schm[uü]dgen|Parlett|Golub|Cubitt|Nelson|Balaban)\b",
]
CITATION_RE = re.compile("|".join(CITATION_PATTERNS))

BLOCK_RE = re.compile(r"/--(.*?)-/", re.DOTALL)


def sentences_matching(body: str, rx: re.Pattern) -> list[str]:
    """The sentence(s) carrying the match, trimmed for a report."""
    out = []
    for raw in re.split(r"(?<=[.!?])\s+", body):
        s = " ".join(raw.split())
        if rx.search(s):
            out.append(s[:400])
    return out


def scan(root: Path) -> tuple[list[dict], list[dict]]:
    treatment: list[dict] = []
    control: list[dict] = []
    for path in sorted(root.rglob("*.lean")):
        text = path.read_text(encoding="utf-8", errors="replace")
        for m in BLOCK_RE.finditer(text):
            body = m.group(1)
            line = text[: m.start()].count("\n") + 1
            has_self = bool(SELF_CERT_RE.search(body))
            has_cite = bool(CITATION_RE.search(body))
            rec = {"file": str(path), "line": line}
            if has_self:
                rec = dict(rec, claims=sentences_matching(body, SELF_CERT_RE))
                treatment.append(rec)
            elif has_cite:
                rec = dict(rec, claims=sentences_matching(body, CITATION_RE)[:2])
                control.append(rec)
    return treatment, control


def spread(pool: list[dict], k: int = 10) -> list[dict]:
    """Evenly spaced deterministic sample — no randomness, no re-rolling."""
    n = len(pool)
    if n <= k:
        return pool
    idxs = sorted({round(i * (n - 1) / (k - 1)) for i in range(k)})
    return [pool[i] for i in idxs]


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--root", default="PhysProof")
    ap.add_argument("--json", default=None)
    args = ap.parse_args()

    treatment, control = scan(Path(args.root))
    t_sample, c_sample = spread(treatment), spread(control)

    print("pexp-803-01 — PRE-REGISTERED SAMPLES")
    print(f"  treatment pool (self-certifying): {len(treatment)}  → sampled {len(t_sample)}")
    print(f"  control pool   (citation, no stamp): {len(control)}  → sampled {len(c_sample)}")
    print()
    for label, sample in (("TREATMENT", t_sample), ("CONTROL", c_sample)):
        print(f"  ── {label} ──")
        for r in sample:
            print(f"    {r['file']}:{r['line']}")
            for c in r["claims"][:1]:
                print(f"        {c[:150]}")
        print()

    if args.json:
        Path(args.json).write_text(
            json.dumps(
                {
                    "experiment": "pexp-803-01",
                    "pool_sizes": {"treatment": len(treatment), "control": len(control)},
                    "treatment": t_sample,
                    "control": c_sample,
                },
                indent=2,
            ),
            encoding="utf-8",
        )
        print(f"  wrote {args.json}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
