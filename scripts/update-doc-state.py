#!/usr/bin/env python3
"""update-doc-state.py — fill `<!-- AUTO-STATE:key -->` markers in docs.

Scans `docs/*.md` (and optionally other files passed on the command line)
for self-closing auto-fill markers of the form:

    <!-- AUTO-STATE:KEY -->
    (content — overwritten on every run)
    <!-- /AUTO-STATE:KEY -->

and replaces the inner content from live project data:

- `.proof-kind-summary.json`   → counts.{genuine,specified,axiom_discharged,
                                          vacuous,stuck,open,ready,blocked}
                                 + total_declarations + headline_done
- `.session-number`            → current session
- `.axiom-stratification.json` → axiom counts + level histogram (if present)

Supported keys:

- `session`          — current session number (integer)
- `counts`           — one-line summary: "768 done (682 + 20 + 66 + 0),
                        5 stuck — session 310"
- `counts:genuine`   — just the genuine count
- `counts:stuck`     — just the stuck count
- `counts:total`     — total declarations
- `axioms`           — total axiom count from stratification (if present)
- `experiments`      — benchmark experiment count (data/experiment-benchmark.json)
- `validation-files` — benchmark Validation/ file count (same source)
- `experiments-passfail` — "211 pass / 2 fail" from the benchmark stats
- `experiments-domains`  — per-domain breakdown, descending by count
- `counts:headline`  — "814 = 726 genuine + 20 specified + 67 axiom-discharged
                        + 1 vacuous" breakdown
- `counts:open`      — non-stuck open count (the attackable pool)

Markers whose current inner content is single-line are refilled inline
(no newline padding), so they can sit mid-sentence in prose; markers
with multi-line content keep the original block style.

Add a new key by extending `RENDERERS` at the bottom of this file.

Usage:
    python3 scripts/update-doc-state.py                 # all docs/*.md
    python3 scripts/update-doc-state.py docs/STRATEGY.md
    python3 scripts/update-doc-state.py --dry-run       # report only

Exit codes:
    0 — success (with or without changes)
    1 — an unknown AUTO-STATE key was encountered
    2 — required data source missing
"""

from __future__ import annotations

import json
import re
import sys
from pathlib import Path

PROJECT_DIR = Path(__file__).resolve().parent.parent

MARKER_RE = re.compile(
    r"<!-- AUTO-STATE:([A-Za-z0-9:_-]+) -->"
    r"(.*?)"
    r"<!-- /AUTO-STATE:\1 -->",
    re.DOTALL,
)


def load_counts() -> dict:
    path = PROJECT_DIR / ".proof-kind-summary.json"
    if not path.exists():
        return {}
    return json.loads(path.read_text())


def load_session() -> str:
    path = PROJECT_DIR / ".session-number"
    if not path.exists():
        return "?"
    return path.read_text().strip() or "?"


def load_axioms() -> dict:
    path = PROJECT_DIR / ".axiom-stratification.json"
    if not path.exists():
        return {}
    try:
        return json.loads(path.read_text())
    except (json.JSONDecodeError, IOError):
        return {}


def render_session() -> str:
    return load_session()


def render_counts() -> str:
    c = load_counts()
    if not c:
        return "(counts unavailable — .proof-kind-summary.json missing)"
    counts = c.get("counts", {})
    session = load_session()
    genuine = counts.get("genuine", 0)
    specified = counts.get("specified", 0)
    axd = counts.get("axiom_discharged", 0)
    vac = counts.get("vacuous", 0)
    stuck = counts.get("stuck", 0)
    headline = c.get("headline_done", genuine + specified + axd + vac)
    return (
        f"**{headline} done** ({genuine} genuine + {specified} specified + "
        f"{axd} axiom-discharged + {vac} vacuous), {stuck} stuck — "
        f"session {session}"
    )


def render_counts_genuine() -> str:
    return str(load_counts().get("counts", {}).get("genuine", "?"))


def render_counts_stuck() -> str:
    return str(load_counts().get("counts", {}).get("stuck", "?"))


def render_counts_total() -> str:
    return str(load_counts().get("total_declarations", "?"))


def render_axioms() -> str:
    a = load_axioms()
    if not a:
        return "(axioms unavailable)"
    # The producer writes the count under `stats`, not at top level. Reading
    # the top-level key alone silently fell through to len(axioms) — which
    # happens to agree today, so this is behaviour-preserving, but it was
    # reading a different quantity than check-doc-freshness.py's
    # live_axiom_count() and would diverge the moment they stop matching.
    stats = a.get("stats", {})
    total = (
        stats.get("total_axioms")
        or a.get("total_axioms")
        or len(a.get("axioms", []))
    )
    return f"{total} axioms"


def load_benchmark() -> dict:
    path = PROJECT_DIR / "data" / "experiment-benchmark.json"
    if not path.exists():
        return {}
    try:
        return json.loads(path.read_text())
    except (json.JSONDecodeError, IOError):
        return {}


def render_experiments() -> str:
    return str(load_benchmark().get("stats", {}).get("total_experiments", "?"))


def render_validation_files() -> str:
    return str(load_benchmark().get("stats", {}).get("total_files", "?"))


def render_experiments_passfail() -> str:
    s = load_benchmark().get("stats", {})
    p, f = s.get("pass_count"), s.get("fail_count")
    if p is None or f is None:
        return "(pass/fail unavailable)"
    return f"{p} pass / {f} fail"


def render_experiments_domains() -> str:
    # Key is `domains`, not `by_domain`. The old spelling never matched, so
    # this renderer emitted "(domain breakdown unavailable)" into README from
    # the day it was written.
    domains = load_benchmark().get("stats", {}).get("domains") or {}
    if not domains:
        return "(domain breakdown unavailable)"
    ordered = sorted(domains.items(), key=lambda kv: (-kv[1], kv[0]))
    return " · ".join(f"{name} {n}" for name, n in ordered)


def render_counts_headline() -> str:
    c = load_counts()
    if not c:
        return "(counts unavailable)"
    counts = c.get("counts", {})
    genuine = counts.get("genuine", 0)
    specified = counts.get("specified", 0)
    axd = counts.get("axiom_discharged", 0)
    vac = counts.get("vacuous", 0)
    headline = c.get("headline_done", genuine + specified + axd + vac)
    return (
        f"{headline} = {genuine} genuine + {specified} specified + "
        f"{axd} axiom-discharged + {vac} vacuous"
    )


def render_counts_open() -> str:
    return str(load_counts().get("counts", {}).get("open", "?"))


RENDERERS = {
    "session": render_session,
    "counts": render_counts,
    "counts:genuine": render_counts_genuine,
    "counts:stuck": render_counts_stuck,
    "counts:total": render_counts_total,
    "counts:headline": render_counts_headline,
    "counts:open": render_counts_open,
    "axioms": render_axioms,
    "experiments": render_experiments,
    "validation-files": render_validation_files,
    "experiments-passfail": render_experiments_passfail,
    "experiments-domains": render_experiments_domains,
}


def process_file(path: Path, dry_run: bool) -> tuple[int, list[str]]:
    """Return (number of markers updated, list of unknown keys)."""
    text = path.read_text()
    unknown: list[str] = []
    updates: list[tuple[str, str, str]] = []

    def replace(m: re.Match) -> str:
        key = m.group(1)
        inner = m.group(2)
        if key not in RENDERERS:
            unknown.append(key)
            return m.group(0)
        # Inline markers (single-line inner content) stay inline so they
        # can sit mid-sentence; block markers keep their newline padding.
        if "\n" in inner:
            new_inner = "\n" + RENDERERS[key]() + "\n"
        else:
            new_inner = RENDERERS[key]()
        if new_inner != inner:
            updates.append((key, inner.strip(), new_inner.strip()))
        return f"<!-- AUTO-STATE:{key} -->{new_inner}<!-- /AUTO-STATE:{key} -->"

    new_text = MARKER_RE.sub(replace, text)

    if updates and not dry_run:
        path.write_text(new_text)

    return len(updates), unknown


def main() -> int:
    args = [a for a in sys.argv[1:] if a not in ("--dry-run", "-n")]
    dry_run = "--dry-run" in sys.argv or "-n" in sys.argv

    if args:
        targets = [Path(a).resolve() for a in args]
    else:
        targets = sorted((PROJECT_DIR / "docs").glob("*.md"))

    total_updates = 0
    all_unknown: list[tuple[Path, str]] = []
    for t in targets:
        if not t.exists():
            print(f"skip: {t} does not exist", file=sys.stderr)
            continue
        updates, unknown = process_file(t, dry_run)
        total_updates += updates
        all_unknown.extend((t, k) for k in unknown)
        rel = t.relative_to(PROJECT_DIR) if t.is_absolute() else t
        if updates:
            tag = "(dry-run) would update" if dry_run else "updated"
            print(f"{tag} {updates} marker(s) in {rel}")

    if all_unknown:
        print("", file=sys.stderr)
        print("Unknown AUTO-STATE keys:", file=sys.stderr)
        for path, key in all_unknown:
            rel = path.relative_to(PROJECT_DIR)
            print(f"  {rel}: {key}", file=sys.stderr)
        print(
            "\nAdd a renderer to scripts/update-doc-state.py RENDERERS map, "
            "or fix the key in the doc.",
            file=sys.stderr,
        )
        return 1

    if total_updates == 0:
        print("No AUTO-STATE markers needed updating.")
    else:
        verb = "Would update" if dry_run else "Updated"
        print(f"{verb} {total_updates} marker(s) total.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
