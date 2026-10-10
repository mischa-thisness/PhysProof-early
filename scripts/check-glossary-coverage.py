#!/usr/bin/env python3
"""check-glossary-coverage.py — glossary COVERAGE drift guard.

Companion to ``check-glossary-semantic.py``. That script checks link
*targets* (visible-text-vs-anchor drift). This one checks that the
glossary stays *complete* as the project grows — the gap that let the
glossary changelog drift in sporadic batches (s257, 290, 320, 574, 605…)
instead of tracking every session.

Two layers, by increasing strength:

  HARD GATE (with --gate, exit 1):
    Every ``glossary#SLUG`` anchor the dashboard UI links to MUST resolve
    to an ``<h3 id="SLUG">`` in glossary.js. A pill/modal that links a
    term with no entry is exactly the bug the glossary footer promises
    never happens ("If a term on a stat modal isn't here, that's a bug").
    Wired into the INTEGRITY_CHECKS battery with --gate so it runs at
    session start AND end and blocks a clean close on a broken link.

  ADVISORY (exit 0 always):
    * NEW-PAPER DETECTOR — a published Papers/<slug>/ directory or a
      dashboard *-paper.js / *-essay.js asset that is NOT in the known
      set below. Shipping a paper is the #1 occasion new glossary terms
      are needed; an unknown paper means "decide its glossary terms, then
      register it here." (The check-pillar-links.py known-set idiom.)
    * CHANGELOG STALENESS — how many sessions since the most recent
      glossary changelog card, reported as a nudge to sweep for new
      concepts. Informational; never a gate.

regime-detect.py consumes ``--summary`` and turns any finding into a
HOUSEKEEPING signal, so the autonomous loop won't LAND while a real gap
is open.

Usage:
  python3 scripts/check-glossary-coverage.py            # advisory report (exit 0)
  python3 scripts/check-glossary-coverage.py --gate     # exit 1 on unresolved UI links
  python3 scripts/check-glossary-coverage.py --summary  # one line, for regime-detect
  python3 scripts/check-glossary-coverage.py --json
  python3 scripts/check-glossary-coverage.py --self-test

Exit codes:
  0 — no HARD findings (advisory items may still be reported)
  1 — one or more unresolved UI->glossary links (only meaningful with --gate)
  2 — self-test failure
"""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
GLOSSARY = ROOT / "dashboard" / "src" / "html" / "glossary.js"
DASH_SRC = ROOT / "dashboard" / "src"
JOURNAL = ROOT / "JOURNAL"

# Anchors that appear in the literal text "glossary#word" but are NOT real
# slugs (e.g. a code comment "/glossary or /glossary#anchor"). Document each.
KNOWN_NON_SLUGS = {
    "anchor",  # shell.js comment placeholder: "/glossary or /glossary#anchor"
}

# Known published papers/essays. A Papers/<dir> or a dashboard
# *-paper.js / *-essay.js asset NOT listed here is flagged as a NEW paper
# whose glossary terms have not been decided. When you ship a paper:
#   1. add its concept(s) to dashboard/src/html/glossary.js, then
#   2. register the paper here (Papers dir name and/or asset basename).
# Infra dirs (modules/, theorem-shorts/) carry no single concept term.
KNOWN_PAPER_DIRS = {
    "awareness", "aware-sun", "bootstrap", "chiang-reply",
    "common-model", "compression-intelligence",
    # einselection-coarse-grained (s859): glossary term
    # einselection-pointer-states (landed with the QD/CAS arc).
    "einselection-coarse-grained",
    # extractable-fraction (s902): glossary terms extractable-fraction +
    # vericoding (landed with the Tegmark IPAM arc).
    "extractable-fraction",
    "gup", "in-verse-elephant",
    # p-vs-np (s904): glossary terms p-vs-np + np-completeness +
    # phase-transition (landed with the Polynomial Haystack arc).
    "p-vs-np",
    # learning-curve (s917): glossary terms compression-progress +
    # bayesian-surprise (landed with the Schmidhuber 2009 arc).
    "learning-curve",
    # heritable-whole: symbiogenesis glossary entry distinguishes contact from inheritance.
    "heritable-whole",
    # compassionate-intelligence: value-of-information and functional-care.
    "compassionate-intelligence",
    # materials-technology: Josephson metrology plus existing Landauer, CHSH,
    # Schmidt decomposition, tight-binding and falsifier entries.
    "materials-technology",
    "modules",
    "language-of-thought", "objectivity-geometry", "proof-indigestion",
    "quantum-cyclic-universe",
    "riemann", "theorem-shorts",
    "validation-as-proof", "yang-mills",
}
KNOWN_PAPER_ASSETS = {
    "awareness-paper", "aware-sun-paper", "bootstrap-paper",
    "cardreader-essay", "chiang-reply-paper", "common-model-paper",
    "compression-intelligence-paper",
    "cyclic-universe-paper",
    "einselection-coarse-grained-paper",
    "extractable-fraction-paper",
    "field-essay", "gup-paper", "in-verse-paper",
    "language-of-thought-paper", "learning-curve-paper",
    "objectivity-geometry-paper",
    "p-vs-np-paper", "proof-indigestion-paper", "riemann-paper",
    "signed-riesz-paper",
    "validation-as-proof-paper",
    "wheeler-essay", "workspace-essay", "yang-mills-paper",
}

# Sessions-behind threshold above which the changelog staleness is called out.
STALENESS_SESSIONS = 60

H3_ID_RE = re.compile(r'<h3\s+id="([^"]+)"')
UI_REF_RE = re.compile(r'glossary#([a-z0-9][a-z0-9-]*)')
# Changelog session numbers live in the card tags, e.g.
#   <span class="cl-tag">Session 605</span>
#   <span class="cl-tag">Sessions 272 / 276 / 280</span>   (take the max)
CL_TAG_RE = re.compile(r'<span class="cl-tag">([^<]+)</span>')
INT_RE = re.compile(r'\d+')
JOURNAL_SESSION_RE = re.compile(r'session-(\d+)\.md$')


def glossary_ids(text: str | None = None) -> set[str]:
    """Set of <h3 id="..."> slugs defined in the glossary."""
    if text is None:
        text = GLOSSARY.read_text(encoding="utf-8", errors="replace")
    return set(H3_ID_RE.findall(text))


def ui_anchor_refs() -> dict[str, list[str]]:
    """slug -> [relative files] for every glossary#SLUG referenced by the
    dashboard UI (everything under dashboard/src except glossary.js itself).
    Known-non-slug tokens are dropped."""
    refs: dict[str, list[str]] = {}
    for p in sorted(DASH_SRC.rglob("*.js")):
        if p.resolve() == GLOSSARY.resolve():
            continue
        try:
            txt = p.read_text(encoding="utf-8", errors="replace")
        except Exception:
            continue
        for slug in UI_REF_RE.findall(txt):
            if slug in KNOWN_NON_SLUGS:
                continue
            refs.setdefault(slug, [])
            rel = str(p.relative_to(ROOT))
            if rel not in refs[slug]:
                refs[slug].append(rel)
    return refs


def new_papers() -> list[str]:
    """Papers dirs / assets not in the known set — candidates needing
    glossary terms."""
    found: list[str] = []
    papers_dir = ROOT / "Papers"
    if papers_dir.is_dir():
        for d in sorted(papers_dir.iterdir()):
            if d.is_dir() and d.name not in KNOWN_PAPER_DIRS:
                found.append(f"Papers/{d.name}/")
    assets_dir = DASH_SRC / "assets"
    if assets_dir.is_dir():
        for f in sorted(assets_dir.glob("*.js")):
            base = f.stem
            if (base.endswith("-paper") or base.endswith("-essay")) and base not in KNOWN_PAPER_ASSETS:
                found.append(f"dashboard/src/assets/{f.name}")
    return found


def latest_changelog_session(text: str | None = None) -> int | None:
    """Max session number across all changelog card tags. A multi-session
    tag ("Sessions 272 / 276 / 280") contributes its largest number; a
    text-only tag ("Initial cut") contributes none."""
    if text is None:
        text = GLOSSARY.read_text(encoding="utf-8", errors="replace")
    nums: list[int] = []
    for tag in CL_TAG_RE.findall(text):
        nums.extend(int(n) for n in INT_RE.findall(tag))
    return max(nums) if nums else None


def current_session() -> int | None:
    """Best-effort latest session number from JOURNAL/session-NNN.md."""
    if not JOURNAL.is_dir():
        return None
    nums = []
    for p in JOURNAL.glob("session-*.md"):
        m = JOURNAL_SESSION_RE.search(p.name)
        if m:
            nums.append(int(m.group(1)))
    return max(nums) if nums else None


def analyze() -> dict:
    ids = glossary_ids()
    refs = ui_anchor_refs()
    missing_links = {s: f for s, f in sorted(refs.items()) if s not in ids}
    papers = new_papers()
    last_cl = latest_changelog_session()
    cur = current_session()
    behind = (cur - last_cl) if (cur is not None and last_cl is not None) else None
    stale = behind is not None and behind > STALENESS_SESSIONS
    return {
        "glossary_entries": len(ids),
        "ui_anchor_refs": len(refs),
        "missing_ui_links": missing_links,        # slug -> [files] (HARD)
        "new_papers": papers,                     # advisory
        "last_changelog_session": last_cl,
        "current_session": cur,
        "sessions_behind": behind,
        "changelog_stale": stale,                 # advisory
        "hard_findings": len(missing_links),
        "advisory_findings": len(papers) + (1 if stale else 0),
    }


def render_report(a: dict) -> str:
    lines: list[str] = []
    lines.append("Glossary coverage:")
    lines.append(f"  entries: {a['glossary_entries']} | UI anchor refs: {a['ui_anchor_refs']}")
    if a["missing_ui_links"]:
        lines.append("")
        lines.append(f"  HARD — {len(a['missing_ui_links'])} UI link(s) point at a glossary anchor that does NOT exist:")
        for slug, files in a["missing_ui_links"].items():
            lines.append(f"    #{slug}  <- {', '.join(files)}")
        lines.append("    -> add an <h3 id=\"SLUG\"> entry in dashboard/src/html/glossary.js")
    else:
        lines.append("  HARD — every UI->glossary link resolves. clean.")
    if a["new_papers"]:
        lines.append("")
        lines.append(f"  ADVISORY — {len(a['new_papers'])} unregistered paper/essay (decide glossary terms, then add to KNOWN_PAPER_* in this script):")
        for p in a["new_papers"]:
            lines.append(f"    {p}")
    if a["changelog_stale"]:
        lines.append("")
        lines.append(
            f"  ADVISORY — glossary changelog is {a['sessions_behind']} sessions behind "
            f"(last card: s{a['last_changelog_session']}, now ~s{a['current_session']}). "
            "Sweep for new concepts (e.g. `make` the coverage workflow)."
        )
    return "\n".join(lines)


def render_summary(a: dict) -> str:
    """One line for regime-detect.py. Includes the word 'gap'/'drift' so a
    word-match consumer also catches it."""
    parts = []
    if a["missing_ui_links"]:
        parts.append(f"{len(a['missing_ui_links'])} UI link gap(s)")
    if a["new_papers"]:
        parts.append(f"{len(a['new_papers'])} unregistered paper(s)")
    if a["changelog_stale"]:
        parts.append(f"changelog drift ({a['sessions_behind']} sessions behind)")
    if not parts:
        return "glossary coverage: clean"
    return "glossary coverage gap: " + "; ".join(parts)


def self_test() -> int:
    """Synthetic glossary + reference text exercising each finding class."""
    ok = True

    gloss = '<h3 id="alpha">Alpha</h3>\n<h3 id="beta">Beta</h3>\n' \
            '<div id="changelog">\n<span class="cl-tag">Session 100</span>\n</div>'
    ids = glossary_ids(gloss)
    if ids != {"alpha", "beta"}:
        print(f"  FAIL: glossary_ids -> {ids}"); ok = False

    refs = {"alpha": ["a.js"], "gamma": ["b.js"], "anchor": ["c.js"]}
    # simulate the missing-link computation against ids
    missing = {s: f for s, f in refs.items() if s not in ids and s not in KNOWN_NON_SLUGS}
    if set(missing) != {"gamma"}:
        print(f"  FAIL: missing-link calc -> {set(missing)} (expected {{'gamma'}}; 'anchor' must be excluded)"); ok = False

    if latest_changelog_session(gloss) != 100:
        print(f"  FAIL: latest_changelog_session -> {latest_changelog_session(gloss)}"); ok = False

    # multi-number card ("Sessions 272 / 276 / 280") must take the max
    gloss2 = '<div id="changelog"><span class="cl-tag">Sessions 272 / 276 / 280</span>' \
             '<span class="cl-tag">Session 100</span></div>'
    if latest_changelog_session(gloss2) != 280:
        print(f"  FAIL: multi-session card max -> {latest_changelog_session(gloss2)}"); ok = False

    if ok:
        print("  self-test OK")
        return 0
    return 2


def main(argv: list[str]) -> int:
    args = set(argv[1:])
    if "--self-test" in args:
        return self_test()

    a = analyze()

    if "--json" in args:
        print(json.dumps(a, indent=2))
    elif "--summary" in args:
        print(render_summary(a))
    else:
        print(render_report(a))

    # --gate: only the HARD class (unresolved UI links) fails the build.
    if "--gate" in args and a["hard_findings"] > 0:
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
