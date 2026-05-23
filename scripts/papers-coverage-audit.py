#!/usr/bin/env python3
"""
papers-coverage-audit.py — Cross-surface audit of node-to-paper coverage.

Three surfaces are jointly audited:

  Surface 1 — LITERATURE CITATIONS. Per-node citation presence across the
    dashboard's effective union (`node.ref` ∪ `node.links` ∪ `.references-db`
    ∪ in-file `/- REFERENCES -/` blocks). Scored *narrow* (only
    `links[type=paper]`) and *wide* (any literature signal). They answer
    different questions: narrow measures curated arXiv/DOI anchoring;
    wide measures "does the dashboard's *References (N)* card render
    anything at all."

  Surface 2 — MODAL PAPER POPUP. Whether the `#paper-modal` can load a
    paper for the node, either from `.papers-db` (auto-generated per-Lean-
    file HTML) or because the node's file is in a bespoke pillar paper's
    `scope_paths` (yang-mills, awareness, gup, bootstrap, riemann).

  Surface 3 — HTML KaTeX RENDERED. Static well-formedness check of
    `Papers/modules/*.html` (delimiter balance + tag closure). Dynamic
    render check (KaTeX `.katex-error` detection) is opt-in via
    `tests/papers-render-audit.js` — its results, if present in
    `.papers-render-audit.json`, are merged into the report.

The audit is READ-ONLY on source data. It produces a JSON + Markdown
report; remediation is a separate pass.

Outputs:
  .papers-coverage-audit.json — per-node × per-surface scores + missing
                                arrays for fast scanning
  reports/papers-coverage-YYYYMMDD.md — human-readable, grouped by dir

Usage:
  python3 scripts/papers-coverage-audit.py              # full audit
  python3 scripts/papers-coverage-audit.py --summary    # briefing helper
  python3 scripts/papers-coverage-audit.py --node ID    # spot-check
"""
from __future__ import annotations

import argparse
import datetime as dt
import html.parser
import json
import re
import sys
from collections import defaultdict
from pathlib import Path
from typing import Any

PROJECT_ROOT = Path(__file__).resolve().parent.parent
SORRY_DB = PROJECT_ROOT / ".sorry-db"
PAPERS_DB = PROJECT_ROOT / ".papers-db"
REFERENCES_DB = PROJECT_ROOT / ".references-db"
PILLAR_CRITERIA = PROJECT_ROOT / "docs" / "pillar-criteria.json"
PAPERS_MODULES_DIR = PROJECT_ROOT / "Papers" / "modules"
RENDER_AUDIT = PROJECT_ROOT / ".papers-render-audit.json"
OUTPUT_JSON = PROJECT_ROOT / ".papers-coverage-audit.json"
REPORTS_DIR = PROJECT_ROOT / "reports"

# ---------------------------------------------------------------------------
# Loaders
# ---------------------------------------------------------------------------

def load_json(path: Path, default=None):
    if not path.exists():
        return default
    try:
        with path.open() as f:
            return json.load(f)
    except (OSError, json.JSONDecodeError):
        return default


def load_nodes() -> list[dict]:
    db = load_json(SORRY_DB) or {}
    return db.get("nodes", [])


def load_papers_db_files() -> set[str]:
    db = load_json(PAPERS_DB) or {}
    return set(db.get("files", {}).keys())


def load_references_db() -> dict[str, list]:
    db = load_json(REFERENCES_DB) or {}
    out: dict[str, list] = {}
    for path, entry in db.get("files", {}).items():
        refs = entry.get("references", []) if isinstance(entry, dict) else []
        if refs:
            out[path] = refs
    return out


def load_pillar_scopes() -> list[tuple[str, str]]:
    """List of (pillar_name, scope_prefix). A node's file is bespoke-covered
    if it starts with any scope_prefix, or equals a `.lean`-suffixed scope."""
    data = load_json(PILLAR_CRITERIA) or {}
    out: list[tuple[str, str]] = []
    for name, info in data.get("pillars", {}).items():
        for scope in info.get("scope_paths", []):
            out.append((name, scope))
    return out


def load_static_html_index() -> dict[str, Path]:
    """`PhysProof/Foundations/Awareness/Core.lean`
       ↔ `Papers/modules/PhysProof_Foundations_Awareness_Core.html`."""
    out: dict[str, Path] = {}
    if not PAPERS_MODULES_DIR.exists():
        return out
    for path in PAPERS_MODULES_DIR.glob("*.html"):
        stem = path.stem
        if not stem.startswith("PhysProof_"):
            continue
        lean = stem.replace("_", "/") + ".lean"
        out[lean] = path
    return out


def load_render_results() -> dict[str, dict]:
    data = load_json(RENDER_AUDIT) or {}
    return data.get("files", {}) if isinstance(data, dict) else {}


# ---------------------------------------------------------------------------
# Surface 2 — pillar fallback
# ---------------------------------------------------------------------------

def bespoke_pillar_for(file: str, scopes: list[tuple[str, str]]) -> str | None:
    """First-match scan. A scope is either a directory prefix (slash-suffixed)
    or an explicit `.lean` filename — `pillar-criteria.json` uses both."""
    for pillar, scope in scopes:
        if scope.endswith(".lean") and file == scope:
            return pillar
        if scope.endswith("/") and file.startswith(scope):
            return pillar
    return None


# ---------------------------------------------------------------------------
# Surface 3 — static well-formedness
# ---------------------------------------------------------------------------

_BLOCK_DOLLAR = re.compile(r"\$\$")
_INLINE_DOLLAR = re.compile(r"(?<!\\)\$")  # not escaped
_PAREN_OPEN = re.compile(r"\\\(")
_PAREN_CLOSE = re.compile(r"\\\)")
# \\[ as a display-math delimiter is `\[` NOT immediately followed by a
# length spec like `6pt]` / `0.5em]` / `2ex]` — those are vertical-spacing
# tokens used inside aligned/cases environments, valid LaTeX with no
# corresponding `\]`. Same for `\\]` — its mate counterpart.
_BRACKET_OPEN = re.compile(r"\\\[(?![0-9.]+(?:pt|em|ex|in|cm|mm|pc|px)\])")
_BRACKET_CLOSE = re.compile(r"\\\]")
_STRIP_INLINE_HTML = re.compile(
    r"<(code|pre|script|style)\b[^>]*>.*?</\1>",
    re.IGNORECASE | re.DOTALL,
)


class _TagBalanceChecker(html.parser.HTMLParser):
    """Loose tag-balance check. Void elements skipped; <code>/<pre>/<script>
    content not parsed for tag balance (already stripped upstream for math)."""
    VOID = {
        "area", "base", "br", "col", "embed", "hr", "img", "input", "link",
        "meta", "param", "source", "track", "wbr",
    }

    def __init__(self) -> None:
        super().__init__(convert_charrefs=False)
        self.stack: list[str] = []
        self.unmatched_close: int = 0

    def handle_starttag(self, tag: str, attrs: list) -> None:
        if tag not in self.VOID:
            self.stack.append(tag)

    def handle_endtag(self, tag: str) -> None:
        if tag in self.stack:
            while self.stack and self.stack[-1] != tag:
                self.stack.pop()
            if self.stack:
                self.stack.pop()
        else:
            self.unmatched_close += 1

    def imbalance(self) -> int:
        return len(self.stack) + self.unmatched_close


def static_html_wellformed(path: Path) -> tuple[bool, list[str]]:
    """(passed, [issue_messages]). Cheap; ~10-30 ms per file."""
    try:
        text = path.read_text(encoding="utf-8", errors="replace")
    except OSError as e:
        return False, [f"unreadable: {e}"]
    issues: list[str] = []

    # Strip <code>/<pre>/<script>/<style> — dollar signs inside don't count.
    stripped = _STRIP_INLINE_HTML.sub(" ", text)

    n_block = len(_BLOCK_DOLLAR.findall(stripped))
    inline_src = _BLOCK_DOLLAR.sub("  ", stripped)
    n_inline = len(_INLINE_DOLLAR.findall(inline_src))
    n_po = len(_PAREN_OPEN.findall(stripped))
    n_pc = len(_PAREN_CLOSE.findall(stripped))
    n_bo = len(_BRACKET_OPEN.findall(stripped))
    n_bc = len(_BRACKET_CLOSE.findall(stripped))

    if n_block % 2:
        issues.append(f"odd $$ count: {n_block}")
    if n_inline % 2:
        issues.append(f"odd $ count (after $$ strip): {n_inline}")
    if n_po != n_pc:
        issues.append(f"\\( ≠ \\): {n_po} vs {n_pc}")
    if n_bo != n_bc:
        issues.append(f"\\[ ≠ \\]: {n_bo} vs {n_bc}")

    checker = _TagBalanceChecker()
    try:
        checker.feed(text)
        checker.close()
    except Exception as e:  # noqa: BLE001 — parser failures are themselves a finding
        issues.append(f"parser error: {e}")
    imbal = checker.imbalance()
    # Tolerate small imbalance — KaTeX output and auto-generated headings can
    # legitimately leave a few open spans by the time we hit EOF.
    if imbal > 8:
        issues.append(f"tag imbalance: {imbal} unclosed/dangling")

    return (not issues, issues)


# ---------------------------------------------------------------------------
# Per-node classifier
# ---------------------------------------------------------------------------

def classify_node(node: dict, ctx: dict) -> dict:
    file = node.get("file", "")
    links = node.get("links", []) or []

    # SURFACE 1 — literature
    has_paper_link = any(l.get("type") == "paper" for l in links)
    has_textbook_link = any(l.get("type") in ("textbook", "book") for l in links)
    has_arxiv_link = any(
        "arxiv.org" in str(l.get("url", "")).lower() for l in links
    )
    has_ref_string = bool((node.get("ref") or "").strip())
    has_references_db = bool(ctx["refs"].get(file))
    any_literature = (
        has_paper_link or has_textbook_link or has_arxiv_link
        or has_ref_string or has_references_db
    )

    # SURFACE 2 — modal
    has_papers_db_entry = file in ctx["papers_db_files"]
    has_static_html = file in ctx["static_html"]
    pillar = bespoke_pillar_for(file, ctx["pillar_scopes"])
    modal_loadable = has_papers_db_entry or (pillar is not None)

    # SURFACE 3 — render
    s3: dict[str, Any] = {
        "static_wellformed": None,
        "static_issues": [],
        "render_status": "unknown",
        "render_katex_count": None,
        "render_errors": [],
    }
    if has_static_html:
        ok, issues = static_html_wellformed(ctx["static_html"][file])
        s3["static_wellformed"] = ok
        s3["static_issues"] = issues
    if file in ctx["render_results"]:
        r = ctx["render_results"][file]
        s3["render_status"] = "pass" if r.get("ok") else "fail"
        s3["render_katex_count"] = r.get("katex_count")
        s3["render_errors"] = r.get("error_samples", [])

    return {
        "id": node.get("id"),
        "file": file,
        "label": node.get("label", ""),
        "pillar": pillar,
        "surface1": {
            "has_paper_link": has_paper_link,
            "has_textbook_link": has_textbook_link,
            "has_arxiv_link": has_arxiv_link,
            "has_ref_string": has_ref_string,
            "has_references_db": has_references_db,
            "any_literature": any_literature,
        },
        "surface2": {
            "has_papers_db_entry": has_papers_db_entry,
            "has_static_html": has_static_html,
            "bespoke_pillar": pillar,
            "modal_loadable": modal_loadable,
        },
        "surface3": s3,
    }


# ---------------------------------------------------------------------------
# Aggregation
# ---------------------------------------------------------------------------

def aggregate_stats(records: list[dict]) -> dict:
    n = len(records)

    def c1(k: str) -> int:
        return sum(1 for r in records if r["surface1"][k])

    s1 = {
        "with_paper_link": c1("has_paper_link"),
        "with_textbook_link": c1("has_textbook_link"),
        "with_arxiv_link": c1("has_arxiv_link"),
        "with_ref_string": c1("has_ref_string"),
        "with_references_db": c1("has_references_db"),
        "with_any_literature": c1("any_literature"),
    }
    s1["missing_paper_link_only"] = n - s1["with_paper_link"]
    s1["missing_all_literature"] = n - s1["with_any_literature"]

    s2 = {
        "with_papers_db_entry": sum(1 for r in records
                                     if r["surface2"]["has_papers_db_entry"]),
        "with_static_html": sum(1 for r in records
                                 if r["surface2"]["has_static_html"]),
        "covered_by_bespoke_pillar": sum(1 for r in records
                                          if r["surface2"]["bespoke_pillar"]),
        "modal_loadable": sum(1 for r in records
                               if r["surface2"]["modal_loadable"]),
    }
    s2["not_loadable"] = n - s2["modal_loadable"]

    s3 = {
        "static_wellformed_pass": sum(
            1 for r in records if r["surface3"]["static_wellformed"] is True),
        "static_wellformed_fail": sum(
            1 for r in records if r["surface3"]["static_wellformed"] is False),
        "static_not_applicable": sum(
            1 for r in records if r["surface3"]["static_wellformed"] is None),
        "render_pass": sum(
            1 for r in records if r["surface3"]["render_status"] == "pass"),
        "render_fail": sum(
            1 for r in records if r["surface3"]["render_status"] == "fail"),
        "render_unknown": sum(
            1 for r in records if r["surface3"]["render_status"] == "unknown"),
    }
    return {"surface1": s1, "surface2": s2, "surface3": s3}


def build_missing_view(records: list[dict]) -> dict:
    return {
        "no_paper_link": [r["id"] for r in records
                          if not r["surface1"]["has_paper_link"]],
        "no_any_literature": [r["id"] for r in records
                               if not r["surface1"]["any_literature"]],
        "no_modal_paper": [r["id"] for r in records
                            if not r["surface2"]["modal_loadable"]],
        "static_fail": [r["id"] for r in records
                         if r["surface3"]["static_wellformed"] is False],
        "render_failures": [r["id"] for r in records
                             if r["surface3"]["render_status"] == "fail"],
    }


# ---------------------------------------------------------------------------
# Renderers
# ---------------------------------------------------------------------------

def _dir_group(file: str) -> str:
    parts = file.split("/")
    return "/".join(parts[:3]) + "/" if len(parts) >= 3 else file


def render_markdown(records: list[dict], stats: dict, missing: dict,
                    orphans: list[str]) -> str:
    today = dt.date.today().isoformat()
    n = len(records)
    L: list[str] = []
    L.append(f"# Papers coverage audit — {today}")
    L.append("")
    L.append(f"**{n} nodes** audited across three surfaces. Source data:")
    L.append("`.sorry-db`, `.papers-db`, `.references-db`, `docs/pillar-criteria.json`,")
    L.append("`Papers/modules/*.html`, `.papers-render-audit.json` (if present).")
    L.append("")
    L.append("---")
    L.append("")
    L.append("## Surface 1 — literature citations")
    L.append("")
    s1 = stats["surface1"]
    L.append(f"- **Wide (any literature signal)**: {s1['with_any_literature']} / {n}")
    L.append(f"- **Narrow (`links[type=paper]` only)**: {s1['with_paper_link']} / {n}")
    L.append(f"- has textbook/book link: {s1['with_textbook_link']}")
    L.append(f"- has arxiv URL anywhere: {s1['with_arxiv_link']}")
    L.append(f"- has `ref` string: {s1['with_ref_string']}")
    L.append(f"- has `.references-db` entry: {s1['with_references_db']}")
    L.append(f"- **missing paper link (narrow)**: {s1['missing_paper_link_only']}")
    L.append(f"- **missing all literature (wide)**: {s1['missing_all_literature']}")
    L.append("")
    L.append("## Surface 2 — modal paper popup")
    L.append("")
    s2 = stats["surface2"]
    L.append(f"- has `.papers-db` entry: {s2['with_papers_db_entry']} / {n}")
    L.append(f"- has rendered `Papers/modules/*.html`: {s2['with_static_html']} / {n}")
    L.append(f"- covered by bespoke pillar paper: {s2['covered_by_bespoke_pillar']} / {n}")
    L.append(f"- **modal loadable** (papers-db OR bespoke): {s2['modal_loadable']} / {n}")
    L.append(f"- **not loadable**: {s2['not_loadable']}")
    L.append("")
    L.append("## Surface 3 — KaTeX render correctness")
    L.append("")
    s3 = stats["surface3"]
    L.append(
        f"- static well-formedness: {s3['static_wellformed_pass']} pass · "
        f"{s3['static_wellformed_fail']} fail · {s3['static_not_applicable']} n/a"
    )
    L.append(
        f"- dynamic render (Puppeteer): {s3['render_pass']} pass · "
        f"{s3['render_fail']} fail · {s3['render_unknown']} unknown"
    )
    if s3["render_unknown"] > 0:
        L.append("")
        L.append("_Run `make papers-render-check` to populate dynamic render status._")
    L.append("")

    if orphans:
        L.append("## Orphan papers (no node)")
        L.append("")
        L.append(
            f"{len(orphans)} `.papers-db` entries for Lean files no longer in "
            f"`.sorry-db`. Housekeeping candidates — auto-generator never "
            f"garbage-collected them."
        )
        L.append("")
        for o in sorted(orphans):
            L.append(f"- `{o}`")
        L.append("")

    L.append("## Missing modal paper (no `.papers-db`, not in pillar scope)")
    L.append("")
    no_modal = [r for r in records if not r["surface2"]["modal_loadable"]]
    if not no_modal:
        L.append("_(none)_")
    else:
        by_dir: dict[str, list] = defaultdict(list)
        for r in no_modal:
            by_dir[_dir_group(r["file"])].append(r)
        for d in sorted(by_dir):
            L.append(f"### {d} — {len(by_dir[d])}")
            L.append("")
            for r in sorted(by_dir[d], key=lambda x: x["file"]):
                L.append(f"- **{r['id']}** — `{r['file']}` — {r['label']}")
            L.append("")

    L.append("## Static well-formedness failures")
    L.append("")
    s_fail = [r for r in records if r["surface3"]["static_wellformed"] is False]
    if not s_fail:
        L.append("_(none)_")
    else:
        for r in sorted(s_fail, key=lambda x: x["file"]):
            issues = "; ".join(r["surface3"]["static_issues"])
            L.append(f"- **{r['id']}** — `{r['file']}` — {issues}")
    L.append("")

    L.append("## Missing paper-link citation (narrow Surface 1)")
    L.append("")
    no_pl = [r for r in records if not r["surface1"]["has_paper_link"]]
    L.append(
        f"{len(no_pl)} nodes have no `links[type=paper]`. Many have textbook / "
        f"wiki / mathlib links instead — the dashboard References card still "
        f"renders. This list is the remediation target for **primary-literature** "
        f"anchoring (arXiv / DOI), not the broader 'any reference' question."
    )
    L.append("")
    by_dir2: dict[str, list] = defaultdict(list)
    for r in no_pl:
        by_dir2[_dir_group(r["file"])].append(r)
    for d in sorted(by_dir2):
        L.append(f"### {d} — {len(by_dir2[d])}")
        L.append("")
        for r in sorted(by_dir2[d], key=lambda x: x["file"])[:10]:
            tags = []
            if r["surface1"]["has_textbook_link"]:
                tags.append("textbook")
            if r["surface1"]["has_arxiv_link"]:
                tags.append("arxiv-elsewhere")
            if r["surface1"]["has_references_db"]:
                tags.append("refs-db")
            t = f" ({', '.join(tags)})" if tags else ""
            L.append(f"- **{r['id']}** — `{r['file']}`{t}")
        if len(by_dir2[d]) > 10:
            L.append(f"- _… and {len(by_dir2[d])-10} more in this directory_")
        L.append("")

    return "\n".join(L) + "\n"


def render_summary(stats: dict, missing: dict, orphan_count: int, n: int) -> str:
    """Compact ~1.5 KB summary for briefing helper."""
    s1, s2, s3 = stats["surface1"], stats["surface2"], stats["surface3"]
    L = []
    L.append(
        f"**Papers coverage** across {n} nodes "
        f"(audit produced by `make papers-coverage`)."
    )
    L.append("")
    L.append("| Surface | Covered | Missing |")
    L.append("|---|---:|---:|")
    L.append(
        f"| 1 — literature (wide union) | {s1['with_any_literature']} | "
        f"{s1['missing_all_literature']} |"
    )
    L.append(
        f"| 1 — paper-link (narrow) | {s1['with_paper_link']} | "
        f"{s1['missing_paper_link_only']} |"
    )
    L.append(
        f"| 2 — modal loadable | {s2['modal_loadable']} | {s2['not_loadable']} |"
    )
    L.append(
        f"| 3 — static wellformed | {s3['static_wellformed_pass']} | "
        f"{s3['static_wellformed_fail']} |"
    )
    L.append(
        f"| 3 — dynamic render | {s3['render_pass']} pass / "
        f"{s3['render_fail']} fail | {s3['render_unknown']} unknown |"
    )
    L.append("")
    if orphan_count:
        L.append(
            f"_{orphan_count} orphan `.papers-db` entries (Lean files no "
            f"longer exist) — housekeeping candidate._"
        )
        L.append("")
    if missing["no_modal_paper"]:
        L.append(
            f"**Top missing modal papers** (first 10 of "
            f"{len(missing['no_modal_paper'])}): "
            + ", ".join(f"`{x}`" for x in missing["no_modal_paper"][:10])
        )
        L.append("")
    if missing["no_paper_link"]:
        L.append(
            f"**Top missing paper-link citation** (first 10 of "
            f"{len(missing['no_paper_link'])}): "
            + ", ".join(f"`{x}`" for x in missing["no_paper_link"][:10])
        )
        L.append("")
    if s3["render_unknown"] > 0:
        L.append(
            f"_{s3['render_unknown']} nodes have unknown render status — "
            f"run `make papers-render-check` (~12-17 min) to populate._"
        )
    return "\n".join(L)


# ---------------------------------------------------------------------------
# main
# ---------------------------------------------------------------------------

def main() -> int:
    ap = argparse.ArgumentParser(
        description=__doc__.split("\n\n")[0].strip()
    )
    ap.add_argument(
        "--summary", action="store_true",
        help="Print compact ~1.5 KB summary (for briefing helper)",
    )
    ap.add_argument(
        "--node", default=None,
        help="Spot-check a single node by ID (JSON to stdout)",
    )
    ap.add_argument(
        "--no-md", action="store_true",
        help="Skip writing the markdown report",
    )
    ap.add_argument(
        "--no-json", action="store_true",
        help="Skip writing the JSON output",
    )
    args = ap.parse_args()

    nodes = load_nodes()
    if not nodes:
        print("ERROR: .sorry-db has no nodes (or file missing)", file=sys.stderr)
        return 2

    ctx = {
        "papers_db_files": load_papers_db_files(),
        "refs": load_references_db(),
        "pillar_scopes": load_pillar_scopes(),
        "static_html": load_static_html_index(),
        "render_results": load_render_results(),
    }

    records = [classify_node(n, ctx) for n in nodes]
    stats = aggregate_stats(records)
    missing = build_missing_view(records)

    node_files = {n.get("file") for n in nodes}
    orphans = sorted(ctx["papers_db_files"] - node_files)

    if args.node:
        rec = next((r for r in records if r["id"] == args.node), None)
        if not rec:
            print(f"node not found: {args.node}", file=sys.stderr)
            return 2
        print(json.dumps(rec, indent=2))
        return 0

    if args.summary:
        print(render_summary(stats, missing, len(orphans), len(records)))
        return 0

    out = {
        "generated": dt.datetime.now().isoformat(timespec="seconds"),
        "node_count": len(records),
        "stats": stats,
        "missing": missing,
        "orphan_papers": orphans,
        "nodes": records,
    }
    if not args.no_json:
        OUTPUT_JSON.write_text(json.dumps(out, indent=2) + "\n")

    if not args.no_md:
        REPORTS_DIR.mkdir(exist_ok=True)
        today = dt.date.today().isoformat().replace("-", "")
        md_path = REPORTS_DIR / f"papers-coverage-{today}.md"
        md_path.write_text(render_markdown(records, stats, missing, orphans))

    # Stdout banner
    s1 = stats["surface1"]; s2 = stats["surface2"]; s3 = stats["surface3"]
    n = len(records)
    print(f"papers-coverage-audit ({n} nodes):")
    print(
        f"  Surface 1 (literature):  wide {s1['with_any_literature']}/{n}  "
        f"narrow {s1['with_paper_link']}/{n}"
    )
    print(
        f"  Surface 2 (modal):       {s2['modal_loadable']}/{n} loadable  "
        f"({s2['not_loadable']} missing)"
    )
    print(
        f"  Surface 3 (render):      {s3['static_wellformed_pass']} static-pass  "
        f"{s3['render_pass']}/{n} dynamic-pass  ({s3['render_unknown']} unknown)"
    )
    print(f"  orphan papers-db entries: {len(orphans)}")
    if not args.no_json:
        print(f"  → wrote {OUTPUT_JSON.relative_to(PROJECT_ROOT)}")
    if not args.no_md:
        today = dt.date.today().isoformat().replace("-", "")
        print(f"  → wrote reports/papers-coverage-{today}.md")
    return 0


if __name__ == "__main__":
    sys.exit(main())
