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
- `integrity-checks` — $(words $(INTEGRITY_CHECKS)), parsed from the Makefile
- `dashboard-nodes`  — live dashboard node total
- `heartbeats`       — heartbeats.json count
- `lean-files`       — PhysProof/**/*.lean file count
- `lean-loc`         — total lines of Lean
- `axioms:coverage-pct` — % of axioms with experimental coverage
- `axioms:levels`    — "L2 66 · L3 28 · L4 68 · L5 1" trust histogram
- `axioms:trust-avg` — average per-node trust level
- `narrative-files`  — files carrying a `/- NARRATIVE` block
- `reference-files`  — files carrying a `/- REFERENCES` block
- `nolint-entries`   — .nolint-registry entry count
- `sorrys:open-tokens` — raw sorry tokens (includes orphaned DB records)
- `sorrys:permanent` — permanent-by-design admissions

Markers whose current inner content is single-line are refilled inline
(no newline padding), so they can sit mid-sentence in prose; markers
with multi-line content keep the original block style.

Add a new key by extending `RENDERERS` at the bottom of this file.

Usage:
    python3 scripts/update-doc-state.py                 # DEFAULT_TARGETS + docs/*.md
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
    wemp = counts.get("warrant_empty", 0)
    inhab = counts.get("inhabitation_only", 0)
    sorryt = counts.get("sorry_transitive", 0)
    headline = c.get("headline_done", genuine + specified + axd)
    excl = []
    if vac:
        excl.append(f"{vac} vacuous")
    if wemp:
        excl.append(f"{wemp} warrant-empty")
    if inhab:
        excl.append(f"{inhab} inhabitation-only")
    if sorryt:
        # 2026-09-07 bucket: kernel closure carries `sorryAx`, so the
        # declaration is not proved at all. Listed with the other exclusions
        # so the published headline states every discount it applied.
        excl.append(f"{sorryt} sorry-transitive")
    excl_s = f" (excl. {' + '.join(excl)})" if excl else ""
    return (
        f"{headline} = {genuine} genuine + {specified} specified + "
        f"{axd} axiom-discharged{excl_s}"
    )


def render_counts_open() -> str:
    return str(load_counts().get("counts", {}).get("open", "?"))


# ── Session 789 additions ────────────────────────────────────────────────
# Every key below retires a literal that had gone stale in a prose surface.
# Six of them read the filesystem or the Makefile rather than a JSON report;
# that is deliberate — `integrity-checks` in particular must come from the
# same expression `Makefile`'s own closing line prints, or a doc literal and
# the suite can disagree, which is exactly how six surfaces drifted to
# 22/23/24/27/33/34 against a live 37.


def _load_json(name: str) -> dict:
    path = PROJECT_DIR / name
    if not path.exists():
        return {}
    try:
        return json.loads(path.read_text())
    except (json.JSONDecodeError, OSError):
        return {}


def _lean_files() -> list[Path]:
    return sorted((PROJECT_DIR / "PhysProof").rglob("*.lean"))


def render_integrity_checks() -> str:
    """$(words $(INTEGRITY_CHECKS)) — parsed from the Makefile itself."""
    try:
        text = (PROJECT_DIR / "Makefile").read_text()
    except OSError:
        return "(integrity-check count unavailable)"
    m = re.search(r"^INTEGRITY_CHECKS\s*:?=\s*((?:.*\\\n)*.*)$", text, re.M)
    if not m:
        return "(integrity-check count unavailable)"
    return str(len(m.group(1).replace("\\\n", " ").split()))


def render_dashboard_nodes() -> str:
    n = _load_json(".axiom-stratification.json").get("stats", {}).get("nodes_total")
    if n is None:
        n = len(_load_json(".sorry-db").get("nodes", [])) or None
    return str(n) if n else "(node count unavailable)"


def render_heartbeats() -> str:
    n = _load_json("heartbeats.json").get("count")
    if n:
        return str(n)
    hb_md = PROJECT_DIR / "heartbeats.md"
    if hb_md.exists():
        try:
            sys.path.insert(0, str(PROJECT_DIR / "scripts"))
            from _heartbeat_re import HB_HEADER_RE  # noqa: PLC0415
            count = len(HB_HEADER_RE.findall(hb_md.read_text(errors="replace")))
            if count:
                return str(count)
        except Exception:
            pass
    return "(heartbeat count unavailable)"


def render_lean_files() -> str:
    n = len(_lean_files())
    return str(n) if n else "(file count unavailable)"


def render_lean_loc() -> str:
    total = 0
    for p in _lean_files():
        try:
            total += p.read_text(errors="replace").count("\n")
        except OSError:
            continue
    return str(total) if total else "(LOC unavailable)"


def render_axiom_coverage_pct() -> str:
    pct = _load_json(".axiom-dependency-matrix.json").get("stats", {}).get("coverage_pct")
    if pct is None:
        pct = _load_json(".axiom-dependency-matrix.json").get("coverage_pct")
    return f"{pct}%" if pct is not None else "(axiom coverage unavailable)"


def render_axiom_levels() -> str:
    by = load_axioms().get("stats", {}).get("by_level") or {}
    if not by:
        return "(axiom levels unavailable)"
    return " · ".join(f"L{lvl} {by[lvl]}" for lvl in sorted(by, key=int))


def render_axiom_trust_avg() -> str:
    avg = load_axioms().get("stats", {}).get("avg_trust_level")
    return str(avg) if avg is not None else "(trust average unavailable)"


def _count_block_files(tag: str) -> int:
    needle = f"/- {tag}"
    n = 0
    for p in _lean_files():
        try:
            if needle in p.read_text(errors="replace"):
                n += 1
        except OSError:
            continue
    return n


def render_narrative_files() -> str:
    n = _count_block_files("NARRATIVE")
    return str(n) if n else "(NARRATIVE count unavailable)"


def render_reference_files() -> str:
    n = _count_block_files("REFERENCES")
    return str(n) if n else "(REFERENCES count unavailable)"


def render_nolint_entries() -> str:
    path = PROJECT_DIR / ".nolint-registry"
    if not path.exists():
        return "(nolint registry unavailable)"
    lines = [
        ln for ln in path.read_text().splitlines()
        if ln.strip() and not ln.lstrip().startswith("#")
    ]
    return str(len(lines))


def render_sorrys_open_tokens() -> str:
    n = _load_json(".sorry-db").get("stats", {}).get("total_sorry_tokens")
    return str(n) if n is not None else "?"


def render_sorrys_permanent() -> str:
    n = _load_json(".sorry-db").get("stats", {}).get("permanent")
    return str(n) if n is not None else "?"


# ── s890, LEI-B item A1 — the counts that rot ────────────────────────────
# The s889 LEI audit found five reader-facing counts with no renderer, so
# `check-doc-staleness.py` (which knows only session numbers and sorry/axiom
# counts) could not fire on any of them. Evidence at the time: QUICKSTART's
# door read "176 benchmark theorems / 20 focused reference docs / 306 session
# journals / Two paper sources" against a live 282 / 36 / 816 / 12, and the
# glossary's TestablePrediction entry said "56 files, 198 predictions" one
# line above the AUTO-STATE 282/76. Each renderer below names ONE mechanical
# source; where the quantity is genuinely ambiguous the source is the
# reader-facing one, because that is the number a reader can check.


def render_journals() -> str:
    n = len(list((PROJECT_DIR / "JOURNAL").glob("session-*.md")))
    return str(n) if n else "(journal count unavailable)"


def render_papers() -> str:
    """Companion papers, counted from the dashboard's nav array + runtime pushes.

    `PP_PAPERS` in client-app.js is initialized with the static companion list,
    and `dashboard/src/html/papers.js` registers additional companion routes at
    runtime via `PP_PAPERS.push(...)`. Unioning both by `href` matches the
    exact runtime `PP_PAPERS` companion count a reader sees in the UI.
    """
    client_path = PROJECT_DIR / "dashboard" / "src" / "html" / "client-app.js"
    papers_path = PROJECT_DIR / "dashboard" / "src" / "html" / "papers.js"
    try:
        src = client_path.read_text(errors="replace")
    except OSError:
        return "(paper count unavailable)"
    m = re.search(r"PP_PAPERS\s*=\s*\[(.*?)\n\s*\];", src, re.S)
    if not m:
        return "(paper count unavailable)"
    hrefs = set(re.findall(r"""href\s*:\s*['"](/[^'"]+)['"]""", m.group(1)))
    if papers_path.exists():
        try:
            psrc = papers_path.read_text(errors="replace")
            for push_m in re.finditer(r"PP_PAPERS\.push\(\{(.*?)\}\)", psrc, re.S):
                for h in re.findall(r"""['"]?href['"]?\s*:\s*['"](/[^'"]+)['"]""", push_m.group(1)):
                    hrefs.add(h)
        except OSError:
            pass
    n = len(hrefs)
    return str(n) if n else "(paper count unavailable)"


def render_briefing_sections() -> str:
    """Rendered `##` sections in the session briefing, from `.briefing-section-manifest.json`."""
    n = _load_json(".briefing-section-manifest.json").get("count")
    return str(n) if n else "(briefing section count unavailable)"


def render_docs_mandated() -> str:
    """Docs the session contract requires reading, per `mandatory_docs.py`."""
    try:
        sys.path.insert(0, str(PROJECT_DIR / "scripts"))
        import mandatory_docs  # noqa: PLC0415
        n = len(mandatory_docs.CORE)
    except Exception:
        return "(mandated-doc count unavailable)"
    return str(n) if n else "(mandated-doc count unavailable)"


def render_docs_files() -> str:
    """Top-level `docs/*.md` reference documents (not the mandated tier)."""
    n = len(list((PROJECT_DIR / "docs").glob("*.md")))
    return str(n) if n else "(docs count unavailable)"


def render_glossary_entries() -> str:
    path = PROJECT_DIR / "dashboard" / "src" / "html" / "glossary.js"
    try:
        n = len(re.findall(r"<h3 id=", path.read_text(errors="replace")))
    except OSError:
        return "(glossary count unavailable)"
    return str(n) if n else "(glossary count unavailable)"


# The seven structurally distinct kinds of "done" (PROTOCOLS.md § Honest-Count
# Framework). There is no single KINDS constant in classify-proof-kind.py —
# the buckets are built inline — so this list is the doc-side mirror, and the
# renderer VERIFIES it against the live summary rather than asserting a
# literal. A kind added to the classifier without being added here reports
# drift instead of silently publishing a stale count.
_PROOF_KIND_KEYS = (
    "genuine", "specified", "axiom_discharged",
    "vacuous", "warrant_empty", "inhabitation_only",
    "sorry_transitive",
)
_LIFECYCLE_COUNT_KEYS = (
    "stale", "stuck", "ready", "blocked", "open", "other",
)


def render_proof_kinds() -> str:
    counts = _load_json(".proof-kind-summary.json").get("counts") or {}
    if not counts:
        return "(proof-kind taxonomy unavailable)"
    missing = [k for k in _PROOF_KIND_KEYS if k not in counts]
    if missing:
        return f"(proof-kind taxonomy drift: {', '.join(missing)} absent)"
    unexpected = sorted(set(counts) - set(_PROOF_KIND_KEYS) - set(_LIFECYCLE_COUNT_KEYS))
    if unexpected:
        return f"(proof-kind taxonomy drift: {', '.join(unexpected)} unclassified)"
    return str(len(_PROOF_KIND_KEYS))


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
    # s789
    "integrity-checks": render_integrity_checks,
    "dashboard-nodes": render_dashboard_nodes,
    "heartbeats": render_heartbeats,
    "lean-files": render_lean_files,
    "lean-loc": render_lean_loc,
    "axioms:coverage-pct": render_axiom_coverage_pct,
    "axioms:levels": render_axiom_levels,
    "axioms:trust-avg": render_axiom_trust_avg,
    "narrative-files": render_narrative_files,
    "reference-files": render_reference_files,
    "nolint-entries": render_nolint_entries,
    "sorrys:open-tokens": render_sorrys_open_tokens,
    "sorrys:permanent": render_sorrys_permanent,
    # s890 (LEI-B A1) — the five counts the s889 audit found unrendered,
    # plus docs-files, which QUICKSTART's "20 focused reference docs" needs.
    "journals": render_journals,
    "papers": render_papers,
    "briefing-sections": render_briefing_sections,
    "docs-mandated": render_docs_mandated,
    "docs-files": render_docs_files,
    "glossary-entries": render_glossary_entries,
    "proof-kinds": render_proof_kinds,
}

# Files that may host markers. Callers used to pass explicit target lists, so
# OPERATIONS.md / CONTRIBUTING.md / ROADMAP.md could not host a marker at all —
# one placed there would sit unfilled forever. Bare invocation now covers the
# root manuals as well as docs/*.md.
DEFAULT_TARGETS = [
    "README.md",
    "CLAUDE.md",
    "ROADMAP.md",
    "OPERATIONS.md",
    "PROTOCOLS.md",
    "CONTRIBUTING.md",
    "AUTONOMY.md",
    "DIRECTIVES.md",
]


def _is_unavailable(val: str) -> bool:
    s = val.strip()
    return s == "?" or (s.startswith("(") and s.endswith(")") and (
        "unavailable" in s or "drift" in s or "missing" in s
    ))


def process_file(
    path: Path,
    read_only: bool,
) -> tuple[list[tuple[str, str, str]], list[str], list[tuple[str, str]], list[tuple[str, str]]]:
    """Return (updates, unknown_keys, unavailable_markers, observed_key_values)."""
    text = path.read_text()
    unknown: list[str] = []
    updates: list[tuple[str, str, str]] = []
    unavailable: list[tuple[str, str]] = []
    observed: list[tuple[str, str]] = []

    def replace(m: re.Match) -> str:
        key = m.group(1)
        inner = m.group(2)
        observed.append((key, inner.strip()))
        if key not in RENDERERS:
            unknown.append(key)
            return m.group(0)
        rendered = RENDERERS[key]()
        if _is_unavailable(rendered):
            unavailable.append((key, rendered))
            return m.group(0)
        # Inline markers (single-line inner content) stay inline so they
        # can sit mid-sentence; block markers keep their newline padding.
        if "\n" in inner:
            new_inner = "\n" + rendered + "\n"
        else:
            new_inner = rendered
        if new_inner != inner:
            updates.append((key, inner.strip(), new_inner.strip()))
        return f"<!-- AUTO-STATE:{key} -->{new_inner}<!-- /AUTO-STATE:{key} -->"

    new_text = MARKER_RE.sub(replace, text)

    if updates and not read_only:
        path.write_text(new_text)

    return updates, unknown, unavailable, observed


def main() -> int:
    flags = {"--dry-run", "-n", "--check"}
    args = [a for a in sys.argv[1:] if a not in flags]
    check_mode = "--check" in sys.argv
    dry_run = "--dry-run" in sys.argv or "-n" in sys.argv
    read_only = check_mode or dry_run

    if args:
        targets = [Path(a).resolve() for a in args]
        explicit_targets = True
    else:
        targets = [PROJECT_DIR / n for n in DEFAULT_TARGETS]
        targets += sorted((PROJECT_DIR / "docs").glob("*.md"))
        explicit_targets = False

    total_updates = 0
    all_unknown: list[tuple[Path, str]] = []
    all_unavailable: list[tuple[Path, str, str]] = []
    missing_targets: list[Path] = []
    by_key_observed: dict[str, dict[str, list[str]]] = {}

    for t in targets:
        if not t.exists():
            print(f"skip: {t} does not exist", file=sys.stderr)
            if explicit_targets or check_mode:
                missing_targets.append(t)
            continue
        updates, unknown, unavailable, observed = process_file(t, read_only)
        total_updates += len(updates)
        all_unknown.extend((t, k) for k in unknown)
        all_unavailable.extend((t, k, r) for k, r in unavailable)
        rel = str(t.relative_to(PROJECT_DIR)) if t.is_relative_to(PROJECT_DIR) else str(t)
        for k, val in observed:
            by_key_observed.setdefault(k, {}).setdefault(val, []).append(rel)
        if updates:
            if check_mode:
                for key, old_val, new_val in updates:
                    print(f"stale AUTO-STATE:{key} in {rel}: {old_val!r} -> {new_val!r}")
            else:
                tag = "(dry-run) would update" if dry_run else "updated"
                print(f"{tag} {len(updates)} marker(s) in {rel}")

    if missing_targets:
        return 2

    if all_unavailable:
        for path, key, reason in all_unavailable:
            rel = path.relative_to(PROJECT_DIR) if path.is_relative_to(PROJECT_DIR) else path
            print(f"unavailable AUTO-STATE:{key} in {rel}: {reason}", file=sys.stderr)
        if check_mode:
            return 2

    if all_unknown:
        print("", file=sys.stderr)
        print("Unknown AUTO-STATE keys:", file=sys.stderr)
        for path, key in all_unknown:
            rel = path.relative_to(PROJECT_DIR) if path.is_relative_to(PROJECT_DIR) else path
            print(f"  {rel}: {key}", file=sys.stderr)
        print(
            "\nAdd a renderer to scripts/update-doc-state.py RENDERERS map, "
            "or fix the key in the doc.",
            file=sys.stderr,
        )
        return 1

    cross_file_disagreements = {
        k: vals for k, vals in by_key_observed.items() if len(vals) > 1
    }
    if check_mode and cross_file_disagreements:
        for k, vals in sorted(cross_file_disagreements.items()):
            summary = "; ".join(f"{v!r} in {', '.join(files)}" for v, files in vals.items())
            print(f"cross-file AUTO-STATE:{k} disagreement: {summary}")

    if total_updates == 0 and not (check_mode and cross_file_disagreements):
        print("No AUTO-STATE markers needed updating.")
        return 0

    if check_mode:
        print(f"FAIL: {total_updates} stale AUTO-STATE marker(s) detected.")
        return 1

    verb = "Would update" if dry_run else "Updated"
    print(f"{verb} {total_updates} marker(s) total.")
    return 0


if __name__ == "__main__":
    sys.exit(main())

