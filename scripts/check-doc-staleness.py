#!/usr/bin/env python3
"""check-doc-staleness.py — flag stale session numbers / counts in docs.

Scans `docs/*.md` for hardcoded values that drift over time — session
numbers, open/done/stuck counts, axiom counts — and compares them to
current project state. Flags any drift above a threshold.

This addresses the session-309 audit finding that `docs/STRATEGY.md`
cited "session 273, 765 done" 35 sessions after the fact, and
`docs/DASHBOARD-GLOSSARY.md` had no vintage marker at all. The pair
of tools for this class of drift:

- `scripts/update-doc-state.py` — auto-fill AUTO-STATE regions.
- `scripts/check-doc-staleness.py` — complain when hardcoded values
  outside AUTO-STATE regions drift.

Drift thresholds:
- Session numbers: flag if > 10 sessions behind current.
- Sorry counts (open, genuine, done, stuck): flag if absolute deviation
  > 5 OR relative deviation > 5% (whichever is larger — small counts
  should tolerate some wobble).

Exclusions:
- Regions inside `<!-- AUTO-STATE:... -->` marks (they're self-healing).
- `docs/audit-archive/` (intentionally historical).
- `docs/milestones/` (historical by design).
- Lines that explicitly say "session 123 saw X" or similar past-tense
  references about a specific past event (detected by the word "saw" /
  "was" / "wrote" / "added" near the number — opt-in allowlist).

Usage:
    python3 scripts/check-doc-staleness.py               # full report
    python3 scripts/check-doc-staleness.py --summary     # count only
    python3 scripts/check-doc-staleness.py --json        # machine-readable

Exit codes:
    0 — no drift found (or all drift is inside an AUTO-STATE / archive)
    1 — drift found
"""

from __future__ import annotations

import json
import re
import sys
from pathlib import Path

PROJECT_DIR = Path(__file__).resolve().parent.parent

SESSION_DRIFT_THRESHOLD = 10   # sessions behind current
COUNT_DRIFT_ABS = 5             # allow ±5 absolute
COUNT_DRIFT_REL = 0.05          # allow ±5% relative

# Patterns we look for. Each entry: (regex, kind, value-extractor, context-kind).
# `kind` is how we compare — "session", "genuine", "stuck", "done", "total".
PATTERNS = [
    (re.compile(r"\bsession\s+(\d{2,4})\b", re.IGNORECASE), "session"),
    (re.compile(r"\b(\d+)\s+(?:genuine|genuine proofs?)\b"), "genuine"),
    (re.compile(r"\b(\d+)\s+stuck\b"), "stuck"),
    (re.compile(r"\b(\d+)\s+(?:headline\s+done|done)\b"), "done"),
    (re.compile(r"\b(\d+)\s+open\s+sorrys?\b"), "open"),
    # s890 (LEI-B A1) — the five count classes the s889 audit found
    # undetectable outside AUTO-STATE, plus the two benchmark counts that
    # actually rotted. Phrasings are the ones the corpus really uses
    # (QUICKSTART's door, the glossary's TestablePrediction entry); kept
    # narrow on purpose — a missed drift is cheaper than a cried wolf, per
    # the PAST_TENSE_HINTS note above.
    (re.compile(r"\b(\d+)\s+session\s+journals?\b"), "journals"),
    # `papers` MUST carry a qualifier. The unqualified `(\d+) papers?` form
    # was written first and its whole first run was false positives: it hit
    # "3 paper-§8 admissions" (a sorry class), "2022 papers" (a year), and
    # Eriksson's "68 papers" (someone else's corpus) — 6 findings, 0 real.
    # The project calls its own set "companion papers" / "published papers";
    # requiring that word is what makes the pattern about us.
    (re.compile(r"\b(\d+)\s+(?:companion|published)\s+papers?\b"), "papers"),
    (re.compile(r"\b(\d+)\s+(?:focused\s+)?reference\s+docs?\b"), "docs-files"),
    (re.compile(r"\b(\d+)\s+glossary\s+entries\b"), "glossary-entries"),
    (re.compile(r"\b(\d+)\s+benchmark\s+(?:theorems?|experiments?)\b"), "experiments"),
    (re.compile(r"\b(\d+)\s+such\s+predictions\b"), "experiments"),
    (re.compile(r"\b(\d+)\s+`?Validation/?`?\s+files?\b"), "validation-files"),
]

# Lines that contain these markers/phrases are past-tense or provenance
# and exempt. Generous list — false negatives (missed drift) are cheaper
# than false positives (cried wolf), because a dedicated driftchecker
# only helps if its output is trustworthy.
PAST_TENSE_HINTS = re.compile(
    r"\b(?:added|proved|retired|landed|found|closed|saw|was|were|fixed|"
    r"shipped|opened|wrote|merged|deprecated|archived|resolved|introduced|"
    r"since|prior|historical|legacy|previous|before|retrospective|"
    r"established|migrated|catalogued|cataloged|promoted|reformulated|refactored|retired|renamed|"
    r"replaced|began|started|completed|ran|built|created|dropped|"
    r"scaled|observed|detected|exposed|discovered|unblocked|blocked|"
    r"added in|from session|through session|across sessions|pre-arc|mid-arc|"
    r"version|v\d+|Phase \d+|phase \d+|pillar \d+)\b",
    re.IGNORECASE,
)

# Current-state claim patterns — ONLY flag a session citation that looks
# like a present-tense "how we stand" statement. Everything else is
# treated as provenance and skipped.
CURRENT_STATE_PREFIXES = re.compile(
    r"(?:current state\s*\(?|as of\s+session|updated[:\s]+session|"
    r"last updated[:\s]+session|status[:\s]+session|"
    r"(?:session|as of)\s+\d+\s+(?:snapshot|status|state)|"
    r"\*\*current\s+state\*\*)",
    re.IGNORECASE,
)

AUTO_STATE_OPEN = re.compile(r"<!-- AUTO-STATE:[A-Za-z0-9:_-]+ -->")
AUTO_STATE_CLOSE = re.compile(r"<!-- /AUTO-STATE:[A-Za-z0-9:_-]+ -->")
# Inline pair (open + close on ONE line) — the dominant marker style in
# README/STRATEGY/PITCHES. Stripped up front because the line-walk below
# handles only the block form; see strip_auto_state.
AUTO_STATE_INLINE = re.compile(
    r"<!-- AUTO-STATE:([A-Za-z0-9:_-]+) -->.*?<!-- /AUTO-STATE:\1 -->"
)

EXCLUDED_DIRS = ("docs/audit-archive/", "docs/archive/", "docs/milestones/")

# Files whose first page self-declares as a historical / last-generated
# snapshot. They have a "Generated:" header, an explicit update banner,
# or equivalent past-tense framing at the top. Regenerate via the
# appropriate per-file mechanism when we need fresh numbers.
SELF_DECLARED_HISTORICAL = (
    "docs/MATHLIB-BLOCKERS-REPORT.md",  # has "Generated: session 234" banner
    "docs/ARC-289-299-RETROSPECTIVE.md",  # whole-file retrospective ("Metrics at arc-close")
)


def load_current_state() -> dict:
    state: dict = {}
    # Session number
    snum_path = PROJECT_DIR / ".session-number"
    if snum_path.exists():
        try:
            state["session"] = int(snum_path.read_text().strip())
        except ValueError:
            state["session"] = None

    # Proof-kind summary
    pks = PROJECT_DIR / ".proof-kind-summary.json"
    if pks.exists():
        try:
            data = json.loads(pks.read_text())
            counts = data.get("counts", {})
            state["genuine"] = counts.get("genuine")
            state["stuck"] = counts.get("stuck")
            state["open"] = counts.get("open")
            state["done"] = data.get("headline_done")
            state["total"] = data.get("total_declarations")
        except json.JSONDecodeError:
            pass

    # s890 (LEI-B A1) — the counts that rot. These are read from
    # `update-doc-state.py`'s RENDERERS rather than re-derived here, so the
    # healer and the checker can never disagree about what the live value is;
    # duplicating the derivation is how the two halves drift apart. A renderer
    # that returns a "(… unavailable)" string leaves its kind absent from
    # `state`, and `count_drifted` already reports "(no current data for X)"
    # rather than inventing a comparison.
    for kind, key in (
        ("journals", "journals"),
        ("papers", "papers"),
        ("docs-files", "docs-files"),
        ("docs-mandated", "docs-mandated"),
        ("glossary-entries", "glossary-entries"),
        ("experiments", "experiments"),
        ("validation-files", "validation-files"),
    ):
        try:
            state[kind] = int(_renderers()[key]())
        except (KeyError, ValueError, TypeError):
            pass
    return state


_RENDERERS_CACHE: dict | None = None


def _renderers() -> dict:
    """RENDERERS from `update-doc-state.py` (hyphenated name → importlib)."""
    global _RENDERERS_CACHE
    if _RENDERERS_CACHE is None:
        import importlib.util
        spec = importlib.util.spec_from_file_location(
            "_update_doc_state", PROJECT_DIR / "scripts" / "update-doc-state.py")
        mod = importlib.util.module_from_spec(spec)
        try:
            spec.loader.exec_module(mod)
            _RENDERERS_CACHE = mod.RENDERERS
        except Exception:
            _RENDERERS_CACHE = {}
    return _RENDERERS_CACHE


def strip_auto_state(text: str) -> str:
    """Replace everything between AUTO-STATE marks with blanks (line-preserving).

    Inline pairs are removed FIRST. Without that pass the line-walk below
    latched: the OPEN branch `continue`d before the CLOSE branch could run,
    so a marker that opened and closed on the same line set `inside = True`
    forever and blanked the rest of the file. Measured before the fix:
    339 of README's 433 non-blank lines (78%) were invisible to this
    scanner, including the whole Project-status table.
    """
    text = AUTO_STATE_INLINE.sub("", text)
    lines = text.splitlines(keepends=True)
    inside = False
    out = []
    for line in lines:
        if AUTO_STATE_OPEN.search(line):
            inside = True
            out.append("\n")
            continue
        if AUTO_STATE_CLOSE.search(line):
            inside = False
            out.append("\n")
            continue
        if inside:
            out.append("\n")
        else:
            out.append(line)
    return "".join(out)


def count_drifted(current: int | None, value: int, kind: str) -> tuple[bool, str]:
    """Is `value` stale compared to `current`?"""
    if current is None:
        return False, f"(no current data for {kind})"

    diff = abs(value - current)
    rel = diff / max(current, 1)

    if kind == "session":
        if diff > SESSION_DRIFT_THRESHOLD:
            return True, f"doc cites session {value}, current is {current} ({diff} behind)"
        return False, ""
    else:
        # count-like. The absolute floor scales down for small counts (s890,
        # LEI-B A1): a flat ±5 is right for `done` (657) or `journals` (816)
        # but blinds the checker entirely on the small counts A1 added — at
        # `papers` = 12 it let a doc claim 7, a 42 % error, because 5 > 5 is
        # false. Every pre-existing kind sits above 20, where min(5, ¼·n) is
        # still 5, so this tightens nothing that was already being checked.
        abs_tol = min(COUNT_DRIFT_ABS, max(1, round(current * 0.25)))
        if diff > abs_tol and rel > COUNT_DRIFT_REL:
            return True, f"doc cites {value} {kind}, current is {current} ({diff:+d}, {rel:.0%})"
        return False, ""


def scan_file(path: Path, state: dict) -> list[dict]:
    """Return list of findings."""
    raw = path.read_text()
    cleaned = strip_auto_state(raw)
    findings: list[dict] = []

    for lineno, line in enumerate(cleaned.splitlines(), start=1):
        stripped = line.strip()
        # Skip section headers (provenance usually lives here).
        if stripped.startswith("#"):
            continue
        # Markdown table rows ARE scanned (2026-08-06 audit): the blanket
        # skip here made the entire README Project-status table invisible —
        # the exact surface the s789 incident blamed, un-blanked by the
        # strip_auto_state fix at :147 and then discarded again one screen
        # later. Provenance-shaped table rows are still filtered by the
        # PAST_TENSE_HINTS and "(session N)" skips below, which apply
        # per-line regardless of table membership.
        # Skip past-tense / provenance phrases.
        if PAST_TENSE_HINTS.search(line):
            continue
        # Skip lines where session number appears in parens like
        # "(session 214)" — that's a provenance tag, not a state claim.
        if re.search(r"\(session\s+\d+\)", line, re.IGNORECASE):
            continue

        for regex, kind in PATTERNS:
            for m in regex.finditer(line):
                try:
                    val = int(m.group(1))
                except (ValueError, IndexError):
                    continue

                # Session-number drift: require a "current-state" claim
                # pattern. Without one, the citation is almost certainly
                # provenance.
                if kind == "session" and not CURRENT_STATE_PREFIXES.search(line):
                    continue

                stale, msg = count_drifted(state.get(kind), val, kind)
                if stale:
                    findings.append({
                        "file": str(path.relative_to(PROJECT_DIR)),
                        "line": lineno,
                        "kind": kind,
                        "doc_value": val,
                        "current_value": state.get(kind),
                        "message": msg,
                        "snippet": line.strip()[:120],
                    })
    return findings


def main() -> int:
    summary = "--summary" in sys.argv
    as_json = "--json" in sys.argv

    state = load_current_state()
    if state.get("session") is None or state.get("genuine") is None:
        print("warning: .session-number or .proof-kind-summary.json missing — "
              "results incomplete", file=sys.stderr)

    # Session 789: scan the root manuals too. This scanner covered `docs/`
    # only, so README, CLAUDE.md, OPERATIONS.md, ROADMAP.md, CONTRIBUTING.md,
    # PROTOCOLS.md, AUTONOMY.md and DIRECTIVES.md were entirely out of reach —
    # and those root manuals are exactly where the drift had concentrated
    # (ROADMAP's current-state block sat frozen at session 307 for 480+
    # sessions). Pointless before the strip_auto_state latch fix above: with
    # the latch bug, 78% of README was blanked before any pattern ran.
    ROOT_DOCS = (
        "README.md", "CLAUDE.md", "ROADMAP.md", "OPERATIONS.md",
        "CONTRIBUTING.md", "PROTOCOLS.md", "AUTONOMY.md", "DIRECTIVES.md",
    )
    docs_dir = PROJECT_DIR / "docs"
    targets = [PROJECT_DIR / n for n in ROOT_DOCS if (PROJECT_DIR / n).exists()]
    targets += sorted(docs_dir.rglob("*.md"))

    all_findings: list[dict] = []
    for path in targets:
        rel = str(path.relative_to(PROJECT_DIR))
        if any(rel.startswith(excl) for excl in EXCLUDED_DIRS):
            continue
        if rel in SELF_DECLARED_HISTORICAL:
            continue
        all_findings.extend(scan_file(path, state))

    if as_json:
        print(json.dumps({
            "current_state": state,
            "findings": all_findings,
            "count": len(all_findings),
        }, indent=2))
        return 1 if all_findings else 0

    if summary:
        print(f"Doc staleness: {len(all_findings)} drift finding(s)")
        return 1 if all_findings else 0

    print(f"Current state: session={state.get('session')}, "
          f"genuine={state.get('genuine')}, stuck={state.get('stuck')}, "
          f"done={state.get('done')}")
    print()
    if not all_findings:
        print("No doc staleness detected — all cited values within tolerance.")
        return 0

    print(f"{len(all_findings)} stale citation(s) found:")
    print()
    for f in all_findings:
        print(f"  {f['file']}:{f['line']}  [{f['kind']}]  {f['message']}")
        print(f"    └─ {f['snippet']}")
    print()
    print("Remediation options:")
    print("  1. Wrap the region in <!-- AUTO-STATE:counts --> ... <!-- /AUTO-STATE:counts --> "
          "and run `python3 scripts/update-doc-state.py`.")
    print("  2. Edit the doc manually to the current value.")
    print("  3. If the citation is intentionally historical, rephrase with "
          "past-tense language ('session 273 saw ...' / 'was X as of ...').")
    return 1


if __name__ == "__main__":
    sys.exit(main())
