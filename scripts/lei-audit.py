#!/usr/bin/env python3
"""lei-audit.py — the LEI audit instrument (legibility · educational value ·
interestingness) over every human-read surface of PhysProof.

Session 889. REPORT-FORM ONLY. This script never gates anything: it measures,
writes `.lei-audit.json` + `reports/lei-audit-<date>.md`, prepares rater
shards, and merges judged ratings back. Promotion into INTEGRITY_CHECKS is a
separate decision after three clean runs (docs/ARC-289-299-RETROSPECTIVE.md
§ three-clean-run graduation).

Six collectors, one per surface family:

    lean     PhysProof/**/*.lean — module-doc position, docstring coverage,
             insider density, PLAIN block, worked examples, exposition signal,
             refutation share
    docs     the mandated docs contract (scripts/mandatory_docs.py) + README,
             CLAUDE.md, CONTRIBUTING.md, ROADMAP.md — size, heading position,
             sentence stats, insider density, staleness, surprise markers
    web      dashboard routes (declared list) + the 531 glossary entries +
             the live feed (explain / surprise / deadend / counterexample)
    papers   Papers/<slug>/index.html for the published papers
    prose    JOURNAL/session-*.md, heartbeats.md
    svg      JOURNAL/session-*.svg via smoke-session-svg's own checks

Every mechanical sub-score is {raw, score, map}; an axis is `null` unless all
its sub-scores are present; mechanical and judged layers never blend. The
normalization maps are declared v1 guesses (lei_lib.NORMALIZERS) and stay
`calibrated: false` until the judged overlap says otherwise.

Usage:
    python3 scripts/lei-audit.py                  # all surfaces → .lei-audit.json + report
    python3 scripts/lei-audit.py --surface lean   # one surface
    python3 scripts/lei-audit.py --summary        # one line per surface + journal insider density (make lei)
    python3 scripts/lei-audit.py --self-test      # fixtures + negative control + mutations
    python3 scripts/lei-audit.py --shards --date 2026-08-29 [--sizes lean=80,...]
    python3 scripts/lei-audit.py --merge .lei-audit-shards/2026-08-29-*.json
    python3 scripts/lei-audit.py --hash
"""
from __future__ import annotations

import argparse
import datetime as _dt
import glob
import json
import os
import re
import subprocess
import sys
from pathlib import Path
from typing import Dict, List, Optional

sys.path.insert(0, str(Path(__file__).resolve().parent))
import lei_lib as L  # noqa: E402
from lei_lib import ROOT, sub, axis, normalize  # noqa: E402

plg = L.load_script("plg_lib")
_atomic = L.load_script("_atomic_json")

OUT_JSON = ROOT / ".lei-audit.json"
SHARD_DIR = ROOT / ".lei-audit-shards"
REPORTS = ROOT / "reports"
FIXTURES = ROOT / "tests" / "fixtures" / "lei"

# ── Declared frames ───────────────────────────────────────────────────────
ROOT_MANUALS_EXTRA = ["README.md", "CLAUDE.md", "CONTRIBUTING.md", "ROADMAP.md"]

# The published papers (the papers-index skill; predrafts are out of frame).
PAPERS = ["awareness", "in-verse-elephant", "chiang-reply", "validation-as-proof",
          "quantum-cyclic-universe", "compression-intelligence", "proof-indigestion",
          "language-of-thought", "common-model", "aware-sun", "objectivity-geometry",
          "einselection-coarse-grained", "extractable-fraction", "p-vs-np", "learning-curve",
          "math-2-0"]

# Visitor-facing routes. Declared rather than parsed: the SPA view ids live in
# dashboard/src/html/client-app.js (VIEW_IDS) and the server routes in
# dashboard/src/index.js:264-754; parsing either is brittle and the audit
# needs a stable frame. Update alongside PP_MORE_ROUTES.
ROUTES = ["/", "/live", "/sorrys", "/awareness/live", "/falsifiers", "/lessons",
          "/honest-history", "/axiom-simulator", "/papers", "/glossary", "/atlas",
          "/chsh", "/darwinism", "/growth", "/story/wheeler",
          "/the-field-that-wants-me", "/wheeler-universe",
          "/read-me-against-the-evidence", "/the-words-i-think-with",
          "/awareness", "/in-verse", "/chiang-reply", "/validation-as-proof",
          "/cyclic-universe", "/compression-intelligence", "/proof-indigestion",
          "/language-of-thought", "/common-model", "/aware-sun",
          "/objectivity-geometry", "/einselection-coarse-grained",
          "/extractable-fraction", "/p-vs-np", "/learning-curve", "/math-2-0"]

# Anchors (targets withheld from raters; ordering constraints are the stronger
# check). Filled by the orchestrator before `--shards`; these are the plan's
# provisional values.
ANCHORS = {
    "lean": {
        "PhysProof/Foundations/Awareness/Core.lean": (80, 85, 80),
        "PhysProof/Foundations/Metatheory/HonestGaps.lean": (75, 80, 85),
        "PhysProof/Foundations/ItFromBit/ItFromBit.lean": (70, 75, 85),
        "PhysProof/Physics/QFT/Constructive/WilsonGibbsMeasure.lean": (60, 60, 65),  # raised after re-read: real exposition in the @dashboard --- body, but desc opens with road-003 U3
        "PhysProof/Analysis/UnboundedOperator/PVMIntegration.lean": (45, 50, 35),
    },
    "docs": {
        "docs/QUANTUM-GRAVITY-ROADMAP.md": (80, 85, 85),
        "docs/PILLAR-COMPLETION-CRITERIA.md": (40, 35, 25),
    },
    "web": {
        "route:/glossary": (75, 80, 60), "route:/falsifiers": (70, 75, 85), "route:/": (35, 50, 70),
        "route:/live": (30, 40, 65), "route:/lessons": (20, 30, 25),
    },
    "prose": {
        "JOURNAL/session-860.md": (70, 80, 85),
        "JOURNAL/session-819.md": (25, 5, 5),
        "heartbeat:621": (60, 70, 80),
    },
    "svg": {
        "JOURNAL/session-294.svg": (30, 20, 30),
    },
}
ORDERING = [
    ("lean", "PhysProof/Foundations/Awareness/Core.lean", "educational", ">=",
     "PhysProof/Foundations/Metatheory/HonestGaps.lean"),
    ("lean", "PhysProof/Foundations/Metatheory/HonestGaps.lean", "interestingness", ">=",
     "PhysProof/Foundations/Awareness/Core.lean"),
    ("docs", "docs/QUANTUM-GRAVITY-ROADMAP.md", "legibility", ">=30+",
     "docs/PILLAR-COMPLETION-CRITERIA.md"),
    ("web", "route:/glossary", "legibility", ">=30+", "route:/"),
    ("web", "route:/falsifiers", "interestingness", ">", "route:/lessons"),
    ("prose", "JOURNAL/session-860.md", "educational", ">=30+", "JOURNAL/session-819.md"),
]

TODAY = _dt.date.today().isoformat()


def _read(p: Path) -> str:
    try:
        return p.read_text(encoding="utf-8", errors="replace")
    except OSError:
        return ""


def _rel(p: Path) -> str:
    return str(p.relative_to(ROOT)) if str(p).startswith(str(ROOT)) else str(p)


def _git_sha() -> str:
    try:
        return subprocess.run(["git", "rev-parse", "--short", "HEAD"], cwd=str(ROOT),
                              capture_output=True, text=True, timeout=10).stdout.strip()
    except Exception:
        return "unknown"


def _session() -> Optional[int]:
    try:
        return int(_read(ROOT / ".session-number").strip())
    except ValueError:
        return None


# ═════════════════════════════════════════════════════════════════════════
# Lean
# ═════════════════════════════════════════════════════════════════════════
EXAMPLE_RE = re.compile(r"^\s*example\b", re.M)
EVAL_RE = re.compile(r"^\s*#eval\b", re.M)
CHECK_RE = re.compile(r"^\s*#check\b", re.M)
REFUTE_NAME_RE = re.compile(r"counterexample|_not_|refut|_false\b|_fails\b|_impossible|dichotom|countermodel", re.I)


def _exposition_signal_by_file() -> Dict[str, float]:
    p = ROOT / ".exposition-channel.json"
    out: Dict[str, float] = {}
    if not p.is_file():
        return out
    try:
        d = json.loads(_read(p))
    except json.JSONDecodeError:
        return out
    m = (d.get("measurements") or {}).get("attempts") or {}
    for row in m.get("files") or []:
        if row.get("degenerate"):
            continue
        obs, null = row.get("kl_observed"), row.get("kl_null_mean", row.get("kl_null"))
        if obs is None or null is None:
            continue
        out[row["file"]] = round(float(null) - float(obs), 4)
    return out


def collect_lean(lean_dir: Path = ROOT / "PhysProof") -> Dict:
    ec = L.load_script("exposition-channel")
    scanref = L.load_script("scan-references")
    signal = _exposition_signal_by_file() if lean_dir == ROOT / "PhysProof" else {}
    items: Dict[str, Dict] = {}
    files = sorted(glob.glob(str(lean_dir / "**" / "*.lean"), recursive=True))
    for f in files:
        text = _read(Path(f))
        rel = _rel(Path(f)) if str(f).startswith(str(ROOT)) else f
        lines = text.split("\n")
        regions = L.lean_prose_regions(text)
        decls = 0
        documented = 0
        refut = 0
        for idx, line in enumerate(lines):
            m = ec.DECL_RE.match(line)
            if not m:
                continue
            decls += 1
            if ec._docstring_chars_before(lines, idx) > 0:
                documented += 1
            if REFUTE_NAME_RE.search(m.group(2) or ""):
                refut += 1
        prose = "\n".join([regions["docstring"], regions["moduledoc"], regions["block"],
                           regions["linecomment"]])
        ins = L.insider_tokens(prose)
        ins_doc = L.insider_tokens(regions["docstring"])
        pm = scanref.PLAIN_BLOCK_RE.search(text)
        plain_raw = 0.0
        plain_conf = None
        plain_breaks = False
        if pm:
            pl = plg.parse_lean_plg(pm.group(1))
            ok, _ = plg.validate_plg(pl) if pl else (False, ["unparsable"])
            plain_conf = pl.get("confidence") if pl else None
            plain_breaks = bool(pl and pl.get("breaks"))
            plain_raw = 1.0 if ok else 0.5
        n_ex, n_ev, n_ch = len(EXAMPLE_RE.findall(text)), len(EVAL_RE.findall(text)), len(CHECK_RE.findall(text))
        ex_density = (100.0 * (n_ex + n_ev) / decls) if decls else 0.0
        cov = (100.0 * documented / decls) if decls else 0.0
        exl = regions["first_exposition_line"]
        leg = {
            "exposition_line": sub("exposition_line", exl if exl else None,
                                   "" if exl else "no /-! and no @dashboard --- body anywhere → 0"),
            "docstring_coverage": sub("docstring_coverage", round(cov, 1)),
            "insider_density": sub("insider_density", ins["per_1000"]),
        }
        if leg["exposition_line"]["raw"] is None:
            leg["exposition_line"]["score"] = 0
        edu = {
            "plain_block": sub("plain_block", plain_raw),
            "example_density": sub("example_density", round(ex_density, 2)),
        }
        # exposition_signal (exposition-channel D_KL) exists for only 27 files —
        # inside the axis it nulled 372/399 educational scores (first-run bug #9);
        # reported raw instead.
        expo_signal = signal.get(rel)
        inter = {"refutation_share": sub("refutation_share", round(refut / decls, 4) if decls else 0.0)}
        items[rel] = {
            "mechanical": {"legibility": axis(leg), "educational": axis(edu),
                           "interestingness": axis(inter)},
            "raw": {"lines": regions["n_lines"], "decls": decls, "documented": documented,
                    "first_moduledoc_line": regions["first_moduledoc_line"],
                    "dashboard_body_line": regions["dashboard_body_line"],
                    "exposition_signal_nats": expo_signal,
                    "insider_total": ins["total"], "insider_in_docstrings": ins_doc["total"],
                    "insider_by_kind": ins["by_kind"], "prose_words": ins["words"],
                    "blocks": regions["block_kinds"], "plain_confidence": plain_conf,
                    "plain_breaks": plain_breaks, "examples": n_ex, "evals": n_ev,
                    "checks": n_ch, "refutation_names": refut},
        }
    stats = _lean_stats(items)
    return {"frame": {"population": len(items), "mechanical": len(items), "judged": 0,
                      "sampling": "all files mechanical; judged sample by --shards"},
            "items": items, "stats": stats,
            "not_measured": ["exposition_signal (exposition-channel D_KL) is raw-only: measured for the 27 files with ≥3 attempted declarations",
                             "exposition_line credits a markdown body inside the @dashboard block (`---`) as exposition, though Lean doc tooling and hover show only `/-!` and `/--` — moduledoc_line is reported raw for that reading",
                             "insider_density counts tokens, not whether they are explained",
                             "example_density credits `example` and `#eval` only; `#check` is reported raw"]}


def _lean_stats(items: Dict) -> Dict:
    n = len(items) or 1
    first = [v["raw"] for v in items.values()]
    md = [v["raw"]["first_moduledoc_line"] for v in items.values()]
    md_present = [x for x in md if x]
    ex = [v["mechanical"]["legibility"]["sub"]["exposition_line"]["raw"] for v in items.values()]
    ex_present = [x for x in ex if x]
    db_body = [v["raw"]["dashboard_body_line"] for v in items.values() if v["raw"]["dashboard_body_line"]]
    ins = sum(v["raw"]["insider_total"] for v in items.values())
    ins_doc = sum(v["raw"]["insider_in_docstrings"] for v in items.values())
    no_ex = sum(1 for v in items.values() if v["raw"]["examples"] + v["raw"]["evals"] + v["raw"]["checks"] == 0)
    decls = sum(v["raw"]["decls"] for v in items.values())
    documented = sum(v["raw"]["documented"] for v in items.values())
    confs = [v["raw"]["plain_confidence"] for v in items.values() if v["raw"]["plain_confidence"] is not None]
    bands = {}
    for c in confs:
        b = plg.band_for(c)["key"]
        bands[b] = bands.get(b, 0) + 1
    return {
        "files": len(items), "decls": decls,
        "docstring_coverage_pct": round(100.0 * documented / decls, 1) if decls else None,
        "moduledoc_within_40": sum(1 for x in md_present if x <= 40),
        "moduledoc_missing": len(md) - len(md_present),
        "moduledoc_median_line": sorted(md_present)[len(md_present) // 2] if md_present else None,
        "dashboard_body_files": len(db_body),
        "dashboard_body_median_line": sorted(db_body)[len(db_body) // 2] if db_body else None,
        "exposition_within_40": sum(1 for x in ex_present if x <= 40),
        "exposition_missing": len(ex) - len(ex_present),
        "exposition_median_line": sorted(ex_present)[len(ex_present) // 2] if ex_present else None,
        "exposition_signal_measured": sum(1 for v in items.values() if v["raw"]["exposition_signal_nats"] is not None),
        "insider_tokens": ins, "insider_in_docstrings": ins_doc,
        "insider_in_docstrings_pct": round(100.0 * ins_doc / ins, 1) if ins else None,
        "files_without_any_illustration": no_ex,
        "plain_blocks": len(confs), "plain_confidence_bands": bands,
        "plain_confidence_min": min(confs) if confs else None,
        "plain_confidence_max": max(confs) if confs else None,
        "axis_means": _axis_means(items),
    }


def _axis_means(items: Dict) -> Dict:
    out = {}
    for ax in L.AXES:
        vals = [v["mechanical"][ax]["score"] for v in items.values()
                if v.get("mechanical") and v["mechanical"][ax]["score"] is not None]
        out[ax] = {"n": len(vals), "mean": round(sum(vals) / len(vals), 1) if vals else None}
    return out


# ═════════════════════════════════════════════════════════════════════════
# Docs
# ═════════════════════════════════════════════════════════════════════════
SURPRISE_RE = re.compile(r"\b(surpris\w*|counterintuitive|unexpected\w*|refuted|reversal|turned out|contrary to)\b", re.I)
H2_RE = re.compile(r"^##\s+", re.M)


def _staleness_by_file() -> Dict[str, int]:
    """check-doc-staleness.py --json → findings per file (0 if absent)."""
    try:
        r = subprocess.run([sys.executable, str(L.SCRIPTS / "check-doc-staleness.py"), "--json"],
                           cwd=str(ROOT), capture_output=True, text=True, timeout=120)
        d = json.loads(r.stdout or "{}")
    except Exception:
        return {}
    out: Dict[str, int] = {}
    rows = d.get("findings") or d.get("drift") or []
    if isinstance(rows, dict):
        for f, v in rows.items():
            out[f] = len(v) if isinstance(v, list) else int(v or 0)
        return out
    for row in rows:
        f = row.get("file") or row.get("path")
        if f:
            out[f] = out.get(f, 0) + 1
    return out


def collect_docs(files: Optional[List[str]] = None) -> Dict:
    if files is None:
        md = L.load_script("mandatory_docs")
        files = list(md.all_docs())
        for extra in ROOT_MANUALS_EXTRA:
            if extra not in files:
                files.append(extra)
    stale = _staleness_by_file() if files and files[0].startswith("docs/") else {}
    glossary_titles = _glossary_titles()
    items: Dict[str, Dict] = {}
    for rel in files:
        p = ROOT / rel
        text = _read(p)
        if not text:
            continue
        body = L.strip_markdown_code(text)
        ss = L.sentence_stats(body)
        ins = L.insider_tokens(body)
        h2 = H2_RE.search(text)
        first_h2_line = text[:h2.start()].count("\n") + 1 if h2 else None
        code_lines = sum(1 for m in L.FENCE_RE.finditer(text) for _ in m.group(0).split("\n"))
        n_lines = text.count("\n") + 1
        used_terms = [t for t in glossary_titles if t and t.lower() in body.lower()]
        leg = {
            "est_tokens": sub("est_tokens", len(text.encode("utf-8")) // 4),
            "first_heading_line": sub("first_heading_line", first_h2_line if first_h2_line else 150,
                                      "" if first_h2_line else "no ## heading → floor"),
            "mean_sentence_len": sub("mean_sentence_len", ss["mean_len"]),
            "long_sentence_share": sub("long_sentence_share", ss["long_share"]),
            "insider_density": sub("insider_density", ins["per_1000"]),
            "stale_findings": sub("stale_findings", stale.get(rel, 0),
                                  "" if rel.startswith("docs/") else "check-doc-staleness scans docs/*.md only"),
        }
        inter = {"surprise_markers": sub("surprise_markers", len(SURPRISE_RE.findall(body)))}
        items[rel] = {
            "mechanical": {"legibility": axis(leg),
                           "educational": {"score": None, "missing": ["judged-only in v1"], "sub": {}},
                           "interestingness": axis(inter)},
            "raw": {"bytes": len(text.encode("utf-8")), "lines": n_lines,
                    "code_block_line_share": round(code_lines / n_lines, 3) if n_lines else 0,
                    "sentences": ss["sentences"], "insider_by_kind": ins["by_kind"],
                    "insider_total": ins["total"], "words": ins["words"],
                    "glossary_terms_used": len(used_terms)},
        }
    total_bytes = sum(v["raw"]["bytes"] for v in items.values())
    return {"frame": {"population": len(items), "mechanical": len(items), "judged": 0,
                      "sampling": "all mandated docs + 4 root manuals"},
            "items": items,
            "stats": {"files": len(items), "bytes": total_bytes, "est_tokens": total_bytes // 4,
                      "insider_tokens": sum(v["raw"]["insider_total"] for v in items.values()),
                      "axis_means": _axis_means(items)},
            "not_measured": ["educational value of a doc is judged-only in v1 (no honest mechanical proxy)",
                             "glossary_terms_used counts titles that appear, not whether they are linked or defined",
                             "stale_findings covers docs/*.md only (check-doc-staleness scope)"]}


# ═════════════════════════════════════════════════════════════════════════
# Web: routes, glossary, live feed
# ═════════════════════════════════════════════════════════════════════════
GLOSSARY = ROOT / "dashboard" / "src" / "html" / "glossary.js"
H3_RE = re.compile(r'<h3 id="([a-z0-9][a-z0-9-]*)">(.*?)</h3>', re.S)
PLAIN_DIV_RE = re.compile(r'<!--P:([a-z0-9-]+)-->(.*?)<!--/P-->', re.S)
BREAKS_RE = re.compile(r"(breaks down|stops working|not quite|the analogy (fails|leaks)|where this breaks|honest caveat|leaks where)", re.I)


def _glossary_titles() -> List[str]:
    text = _read(GLOSSARY)
    out = []
    for m in H3_RE.finditer(text):
        t = L.strip_html(m.group(2))
        t = re.sub(r"\s*¶\s*$", "", t).strip()
        if len(t) >= 4:
            out.append(t)
    return out


def collect_glossary(text: Optional[str] = None) -> Dict:
    text = _read(GLOSSARY) if text is None else text
    plains = {m.group(1): m.group(2) for m in PLAIN_DIV_RE.finditer(text)}
    heads = list(H3_RE.finditer(text))
    items: Dict[str, Dict] = {}
    for i, m in enumerate(heads):
        slug = m.group(1)
        end = heads[i + 1].start() if i + 1 < len(heads) else len(text)
        block = text[m.end():end]
        tech_html = PLAIN_DIV_RE.sub("", block)
        tech = L.strip_html(tech_html)
        plain_html = plains.get(slug, "")
        plain = L.strip_html(re.sub(r"<svg.*?</svg>", " ", plain_html, flags=re.S))
        ss = L.sentence_stats(plain + " " + tech)
        ins = L.insider_tokens(plain + " " + tech)
        leg = {
            "plain_words": sub("plain_words", L.word_count(plain)),
            "mean_sentence_len": sub("mean_sentence_len", ss["mean_len"]),
            "insider_density": sub("insider_density", ins["per_1000"]),
            "cross_links": sub("cross_links", len(re.findall(r'href="#', block))),
        }
        edu = {
            "has_svg": sub("has_svg", 1.0 if "<svg" in plain_html else 0.0),
            "where_breaks": sub("where_breaks", 1.0 if BREAKS_RE.search(plain + " " + tech) else 0.0),
        }
        items["glossary#" + slug] = {
            "mechanical": {"legibility": axis(leg), "educational": axis(edu),
                           "interestingness": {"score": None, "missing": ["judged-only in v1"], "sub": {}}},
            "raw": {"title": L.strip_html(m.group(2)).replace("¶", "").strip(),
                    "plain_present": slug in plains, "insider_total": ins["total"],
                    "insider_by_kind": ins["by_kind"]},
        }
    n = len(items)
    return {"items": items,
            "stats": {"entries": n,
                      "plain_present": sum(1 for v in items.values() if v["raw"]["plain_present"]),
                      "with_svg": sum(1 for v in items.values() if v["mechanical"]["educational"]["sub"]["has_svg"]["raw"]),
                      "with_breaks": sum(1 for v in items.values() if v["mechanical"]["educational"]["sub"]["where_breaks"]["raw"]),
                      "insider_tokens": sum(v["raw"]["insider_total"] for v in items.values()),
                      "axis_means": _axis_means(items)}}


FEED_LINE_RE = re.compile(r"^\[(\d{2}:\d{2}:\d{2})\]\s+(\S+)\s*\|\s*([^|]*)\s*\|\s*(.*)$")
COGNITIVE = {"strategy", "discovery", "pivot", "stuck", "counterexample", "surprise", "deadend",
             "calibration", "connection", "insight", "pattern", "explain", "milestone", "proved"}


def collect_feed(paths: Optional[List[Path]] = None) -> Dict:
    if paths is None:
        paths = [ROOT / "JOURNAL" / "activity.log"] + sorted(
            (ROOT / "JOURNAL" / "activity-archive").glob("*.log"))
    counts: Dict[str, int] = {}
    total = 0
    for p in paths:
        for line in _read(p).splitlines():
            m = FEED_LINE_RE.match(line)
            if not m:
                continue
            total += 1
            t = m.group(2)
            counts[t] = counts.get(t, 0) + 1
    cog = sum(counts.get(t, 0) for t in COGNITIVE)
    explain = counts.get("explain", 0)
    sdc = counts.get("surprise", 0) + counts.get("deadend", 0) + counts.get("counterexample", 0)
    # the two-literal regression probe: does the emitter's default depth agree
    # with the renderer's documented default?
    emit = _read(ROOT / "scripts" / "emit.sh")
    client = _read(ROOT / "dashboard" / "src" / "html" / "client-app.js")
    m1 = re.search(r'DEPTH="\$\{4:-(\d)\}"', emit)
    m2 = re.search(r"explain defaults to general audience \(depth (\d)\)", client)
    mismatch = None
    if m1 and m2:
        mismatch = int(m1.group(1)) != int(m2.group(1))
    inter = {
        "explain_share": sub("explain_share", round(explain / cog, 4) if cog else 0.0),
        "surprise_deadend_share": sub("surprise_deadend_share", round(sdc / cog, 4) if cog else 0.0),
    }
    return {"items": {"feed": {"mechanical": {
                "legibility": {"score": None, "missing": ["judged-only"], "sub": {}},
                "educational": {"score": None, "missing": ["explain_depth_share unmeasurable offline"], "sub": {}},
                "interestingness": axis(inter)},
                "raw": {"events": total, "cognitive": cog, "explain": explain,
                        "surprise": counts.get("surprise", 0), "deadend": counts.get("deadend", 0),
                        "counterexample": counts.get("counterexample", 0),
                        "explain_default_emit": int(m1.group(1)) if m1 else None,
                        "explain_default_render": int(m2.group(1)) if m2 else None,
                        "explain_default_mismatch": mismatch}}},
            "not_measured": ["explain depth is not serialized in activity.log (only in the POST payload) — explain_depth_share is unmeasurable offline"]}


def _mobile_audit_by_route() -> Dict[str, Dict]:
    p = ROOT / "tests" / "mobile-audit" / "report.json"
    out: Dict[str, Dict] = {}
    if not p.is_file():
        return out
    try:
        d = json.loads(_read(p))
    except json.JSONDecodeError:
        return out
    for row in d.get("results") or []:
        r = row.get("route")
        if not r:
            continue
        cur = out.setdefault(r, {"min_font_px": None, "tiny_fonts": 0, "overflow_px": 0, "widths": 0})
        cur["widths"] += 1
        mf = row.get("minFontPx")
        if mf is not None:
            cur["min_font_px"] = mf if cur["min_font_px"] is None else min(cur["min_font_px"], mf)
        cur["tiny_fonts"] += int(row.get("tinyFontsCount") or 0)
        cur["overflow_px"] = max(cur["overflow_px"], int(row.get("overflowPx") or 0))
    out["_generated"] = {"generatedAt": d.get("generatedAt")}
    return out


def collect_web() -> Dict:
    mob = _mobile_audit_by_route()
    items: Dict[str, Dict] = {}
    for r in ROUTES:
        m = mob.get(r)
        leg = {"min_font_px": sub("min_font_px", m["min_font_px"] if m else None,
                                  "" if m and m["min_font_px"] is not None else "no mobile-audit row for this route (audit not re-run here)")}
        items["route:" + r] = {
            "mechanical": {"legibility": axis(leg),
                           "educational": {"score": None, "missing": ["judged-only in v1"], "sub": {}},
                           "interestingness": {"score": None, "missing": ["judged-only in v1"], "sub": {}}},
            "raw": {"mobile_audit": m},
        }
    g = collect_glossary()
    items.update(g["items"])
    f = collect_feed()
    items.update(f["items"])
    # bundle-level insider exposure in reader-facing HTML text of the SPA client
    client = _read(ROOT / "dashboard" / "src" / "html" / "client-app.js")
    visible = " ".join(re.findall(r">([^<>{}]{12,})<", client))
    bundle_ins = L.insider_tokens(visible)
    return {"frame": {"population": len(ROUTES) + g["stats"]["entries"] + 1,
                      "mechanical": len(items), "judged": 0,
                      "sampling": "all routes (mechanical: mobile floors only) + all glossary entries + the feed"},
            "items": items,
            "stats": {"routes": len(ROUTES), "glossary": g["stats"],
                      "feed": f["items"]["feed"]["raw"],
                      "client_visible_text_insider": bundle_ins["by_kind"],
                      "mobile_audit_generated": (mob.get("_generated") or {}).get("generatedAt"),
                      "axis_means": _axis_means(items)},
            "not_measured": ["per-route insider tokens cannot be attributed to a view mechanically; reported at bundle level (client_visible_text_insider)",
                             "route educational/interestingness are judged-only"] + f["not_measured"]}


# ═════════════════════════════════════════════════════════════════════════
# Papers
# ═════════════════════════════════════════════════════════════════════════
def collect_papers(slugs: Optional[List[str]] = None, base: Path = ROOT / "Papers") -> Dict:
    slugs = slugs or PAPERS
    readme = _read(base / "README.md")
    items: Dict[str, Dict] = {}
    for s in slugs:
        p = base / s / "index.html"
        html = _read(p)
        if not html:
            continue
        body = L.strip_html(re.sub(r"<(script|style)\b.*?</\1>", " ", html, flags=re.S | re.I))
        boxes = len(re.findall(r"in plain terms|class=\"plain", html, flags=re.I))
        ins = L.insider_tokens(body)
        # abstract: first paragraph after a heading containing "Abstract", else the first long <p>
        am = re.search(r"Abstract.*?<p[^>]*>(.*?)</p>", html, flags=re.S | re.I)
        abstract = L.strip_html(am.group(1)) if am else ""
        if not abstract:
            pm = re.search(r"<p[^>]*>(.{200,}?)</p>", html, flags=re.S)
            abstract = L.strip_html(pm.group(1)) if pm else ""
        ass = L.sentence_stats(abstract)
        leg = {
            "plain_terms_boxes": sub("plain_terms_boxes", boxes),
            "abstract_sentence_len": sub("abstract_sentence_len", ass["mean_len"] or 45.0),
            "insider_density": sub("insider_density", ins["per_1000"]),
            "readme_listed": sub("readme_listed", 1.0 if s in readme else 0.0),
        }
        edu = {
            "lean_anchor_links": sub("lean_anchor_links", len(re.findall(r"PhysProof/[A-Za-z0-9_/]+\.lean", html))),
            "figures": sub("figures", len(re.findall(r"<figure\b|<img\b", html))),
        }
        items["paper:" + s] = {
            "mechanical": {"legibility": axis(leg), "educational": axis(edu),
                           "interestingness": {"score": None, "missing": ["judged-only in v1"], "sub": {}}},
            "raw": {"h2": len(re.findall(r"<h2\b", html)), "words": ins["words"],
                    "insider_by_kind": ins["by_kind"], "abstract_words": ass["words"]},
        }
    return {"frame": {"population": len(slugs), "mechanical": len(items), "judged": 0,
                      "sampling": "all published papers (predrafts out of frame)"},
            "items": items,
            "stats": {"papers": len(items),
                      "with_plain_boxes": sum(1 for v in items.values() if v["mechanical"]["legibility"]["sub"]["plain_terms_boxes"]["raw"]),
                      "unlisted_in_readme": [k for k, v in items.items() if not v["mechanical"]["legibility"]["sub"]["readme_listed"]["raw"]],
                      "axis_means": _axis_means(items)},
            "not_measured": ["plain_terms_boxes counts markup, not whether the box is faithful — the rater assigns plain_box_honest",
                             "paper interestingness is judged-only"]}


# ═════════════════════════════════════════════════════════════════════════
# Prose: journals + heartbeats
# ═════════════════════════════════════════════════════════════════════════
SURPRISE_HEAD_RE = re.compile(r"^##+\s*.*(surpris|open questions|what didn.t|didn.t work|what we got wrong)", re.I | re.M)


def collect_journals(paths: Optional[List[Path]] = None) -> Dict:
    jq = L.load_script("journal-quality")
    paths = paths if paths is not None else sorted((ROOT / "JOURNAL").glob("session-*.md"))
    items: Dict[str, Dict] = {}
    for p in paths:
        text = _read(p)
        if not text:
            continue
        rel = _rel(p) if str(p).startswith(str(ROOT)) else str(p)
        try:
            sc = jq.score_journal(p)
            excluded = bool(sc.get("excluded"))
        except Exception:
            excluded = False
        sections = jq.extract_sections(text)
        plg_sec = None
        for name, body_ in sections.items():
            if plg.JOURNAL_HEADING.lower() in name.lower():
                plg_sec = body_
                break
        plg_valid = None
        plg_conf = None
        if plg_sec is not None:
            parsed = plg.parse_journal_plg(plg_sec)
            ok, _ = plg.validate_plg(parsed)
            plg_valid = 1.0 if ok else 0.0
            plg_conf = parsed.get("confidence")
        body = L.strip_markdown_code(text)
        ss = L.sentence_stats(body)
        # s905: the shared helper (strip code, then count) — the same call
        # `make lei` and the briefing's LEI capsule make, so the figures agree.
        ins = L.journal_insider_tokens(text)
        placeholders = sum(len(re.findall(pat, text, re.I)) for pat in jq.PLACEHOLDER_PATTERNS)
        n_sections = max(1, len(sections))
        leg = {
            "plg_valid": sub("plg_valid", plg_valid, "" if plg_sec is not None else "no In-plain-language section"),
            "insider_density": sub("insider_density", ins["per_1000"]),
            "mean_sentence_len": sub("mean_sentence_len", ss["mean_len"]),
            "template_share": sub("template_share", round(min(1.0, placeholders / n_sections), 3)),
        }
        if plg_sec is None:
            leg["plg_valid"]["score"] = 0
        edu = {"surprise_section": sub("surprise_section", 1.0 if SURPRISE_HEAD_RE.search(text) else 0.0)}
        items[rel] = {
            "mechanical": {"legibility": axis(leg), "educational": axis(edu),
                           "interestingness": {"score": None, "missing": ["judged-only in v1"], "sub": {}}},
            "raw": {"bytes": len(text.encode("utf-8")), "excluded_by_scorer": excluded,
                    "plg_present": plg_sec is not None, "plg_confidence": plg_conf,
                    "insider_by_kind": ins["by_kind"], "insider_total": ins["total"],
                    "words": ins["words"], "sections": len(sections)},
        }
    return {"items": items, "stats": _journal_stats(items)}


def _journal_stats(items: Dict) -> Dict:
    n = len(items)
    words = sum(v["raw"]["words"] for v in items.values())
    tok = sum(v["raw"]["insider_total"] for v in items.values())
    with_plg = [v for v in items.values() if v["raw"]["plg_present"]]
    valid = sum(1 for v in with_plg if v["mechanical"]["legibility"]["sub"]["plg_valid"]["raw"] == 1.0)
    confs = [v["raw"]["plg_confidence"] for v in with_plg if v["raw"]["plg_confidence"] is not None]
    return {"journals": n, "excluded_by_scorer": sum(1 for v in items.values() if v["raw"]["excluded_by_scorer"]),
            "insider_per_1000_words": round(1000.0 * tok / words, 2) if words else None,
            "plg_present": len(with_plg), "plg_valid": valid,
            "plg_confidence_mean": round(sum(confs) / len(confs), 1) if confs else None,
            "axis_means": _axis_means(items)}


def collect_heartbeats(text: Optional[str] = None) -> Dict:
    hl = L.load_script("heartbeat-lint")
    text = _read(ROOT / "heartbeats.md") if text is None else text
    items: Dict[str, Dict] = {}
    for e in hl._entries(text):
        body = hl._prose_body(e["block"])
        p = plg.heartbeat_plg(e["block"])
        ok = None
        if p is not None:
            okb, _ = plg.validate_plg(p)
            ok = 1.0 if okb else 0.0
        ins = L.insider_tokens(body)
        ss = L.sentence_stats(body)
        hyp = 1.0 if (re.search(r"\*\*Hypothesis", e["block"]) and re.search(r"\*\*Falsifier", e["block"])) else 0.0
        leg = {
            "plg_valid": sub("plg_valid", ok, "" if p is not None else "no PLG marker"),
            "insider_density": sub("insider_density", ins["per_1000"]),
            "mean_sentence_len": sub("mean_sentence_len", ss["mean_len"]),
        }
        if p is None:
            leg["plg_valid"]["score"] = 0
        edu = {"hypothesis_falsifier": sub("hypothesis_falsifier", hyp)}
        items["heartbeat:%d" % e["n"]] = {
            "mechanical": {"legibility": axis(leg), "educational": axis(edu),
                           "interestingness": {"score": None, "missing": ["judged-only in v1"], "sub": {}}},
            "raw": {"words": ins["words"], "insider_total": ins["total"],
                    "plg_confidence": p.get("confidence") if p else None,
                    "plg_marker_form": ("comment" if "<!-- plg:" in e["block"] else ("inline" if p else None)),
                    "has_svg": "<svg" in e["block"]},
        }
    n = len(items)
    confs = [v["raw"]["plg_confidence"] for v in items.values() if v["raw"]["plg_confidence"] is not None]
    return {"items": items,
            "stats": {"heartbeats": n, "with_plg": len(confs),
                      "plg_confidence_mean": round(sum(confs) / len(confs), 1) if confs else None,
                      "marker_forms": {(k or "none"): sum(1 for v in items.values() if v["raw"]["plg_marker_form"] == k)
                                       for k in ("comment", "inline", None)},
                      "with_hypothesis_falsifier": sum(1 for v in items.values() if v["mechanical"]["educational"]["sub"]["hypothesis_falsifier"]["raw"]),
                      "axis_means": _axis_means(items)}}


def collect_prose() -> Dict:
    j = collect_journals()
    h = collect_heartbeats()
    items = dict(j["items"])
    items.update(h["items"])
    return {"frame": {"population": len(items), "mechanical": len(items), "judged": 0,
                      "sampling": "all journals + all heartbeats mechanical; judged sample by --shards"},
            "items": items,
            "stats": {"journals": j["stats"], "heartbeats": h["stats"], "axis_means": _axis_means(items)},
            "not_measured": ["plg_valid is the disclosure rule (text + confidence + breaks below 60), never analogy quality",
                             "journal/heartbeat interestingness is judged-only"]}


# ═════════════════════════════════════════════════════════════════════════
# SVG
# ═════════════════════════════════════════════════════════════════════════
def collect_svg(paths: Optional[List[Path]] = None) -> Dict:
    svg = L.load_script("smoke-session-svg")
    paths = paths if paths is not None else sorted(
        p for p in (ROOT / "JOURNAL").glob("session-*.svg") if not p.name.endswith(".mobile.svg"))
    items: Dict[str, Dict] = {}
    for p in paths:
        text = _read(p)
        if not text:
            continue
        rel = _rel(p) if str(p).startswith(str(ROOT)) else str(p)
        try:
            findings = list(svg.check_svg_text(text))
            # check_svg_text runs the text-layout / animation / contrast checks;
            # the principle-caption and layout-sketch checks live in the
            # file-level check_svg(path) (smoke-session-svg.py:646), so call
            # them explicitly — first-run bug class #3.
            vb = svg.parse_viewbox(text)
            if vb is not None:
                findings += svg.check_principle_caption(text, vb)
                findings += svg.check_layout_sketch(text, vb)
                findings += svg.check_contrast(text, vb)
        except Exception as ex:  # a broken SVG is a finding, not a crash
            findings = ["  PARSE-ERROR: %s" % ex]
        joined = "\n".join(findings)
        has_caption = "PRINCIPLE-CAPTION-MISSING" not in joined
        has_sketch = "LAYOUT-SKETCH-ABSENT" not in joined
        badge_ok = "HONESTY-BADGE-MISMATCH" not in joined
        overlap_free = not re.search(r"OVERLAP|COLLI", joined)
        contrast_ok = "LOW-CONTRAST" not in joined
        font_ok = not re.search(r"FONT|ILLEGIB|too small", joined, re.I)
        dup_free = "STRUCTURAL-DUP" not in joined
        twin = (p.parent / (p.stem + ".mobile.svg")).is_file()
        leg = {"text_overlap_free": sub("text_overlap_free", 1.0 if overlap_free else 0.0),
               "contrast_ok": sub("contrast_ok", 1.0 if contrast_ok else 0.0),
               "font_floor_ok": sub("font_floor_ok", 1.0 if font_ok else 0.0)}
        edu = {"principle_caption": sub("principle_caption", 1.0 if has_caption else 0.0),
               "layout_sketch": sub("layout_sketch", 1.0 if has_sketch else 0.0)}
        items[rel] = {"mechanical": {"legibility": axis(leg), "educational": axis(edu),
                                     "interestingness": {"score": None, "missing": ["judged-only in v1 (structural_dup needs the uniqueness pass; a constant is not a score)"], "sub": {}}},
                      "raw": {"findings": findings[:12], "mobile_twin": twin,
                              "honesty_badge_text_pass": badge_ok,
                              "bytes": len(text.encode("utf-8"))}}
    n = len(items)
    return {"frame": {"population": n, "mechanical": n, "judged": 0,
                      "sampling": "all desktop session SVGs; judged sample by --shards"},
            "items": items,
            "stats": {"svgs": n,
                      "with_principle_caption": sum(1 for v in items.values() if v["mechanical"]["educational"]["sub"]["principle_caption"]["raw"]),
                      "with_layout_sketch": sum(1 for v in items.values() if v["mechanical"]["educational"]["sub"]["layout_sketch"]["raw"]),
                      "with_mobile_twin": sum(1 for v in items.values() if v["raw"]["mobile_twin"]),
                      "axis_means": _axis_means(items)},
            "not_measured": ["the checks are smoke-session-svg's own (geometry heuristics), not rendered pixels",
                             "svg interestingness is judged-only (first-run bug #8: structural_dup_free was a constant 1 → an unfailable axis)",
                             "honesty_badge is a file-level check needing the sorry-db name index; not scored here (a sub-score that cannot fail would be an overclaim)"]}


COLLECTORS = {"lean": collect_lean, "docs": collect_docs, "web": collect_web,
              "papers": collect_papers, "prose": collect_prose, "svg": collect_svg}


# ═════════════════════════════════════════════════════════════════════════
# Run / report / summary
# ═════════════════════════════════════════════════════════════════════════
def run(surfaces: List[str], first_run_bug_classes: Optional[List[str]] = None) -> Dict:
    prev = {}
    if OUT_JSON.is_file():
        try:
            prev = json.loads(_read(OUT_JSON))
        except json.JSONDecodeError:
            prev = {}
    doc = {
        "audit_session": _session(), "audit_date": TODAY, "rubric_version": L.RUBRIC_VERSION,
        "protocol": "mechanical layer report-form (first run); judged layer via --shards/--merge (s438 anchored dispatch)",
        "instrument": {"script": "scripts/lei-audit.py", "git_sha": _git_sha(), "seed": L.SEED,
                       "self_test": (prev.get("instrument") or {}).get("self_test", "not run"),
                       "first_run_bug_classes": first_run_bug_classes or (prev.get("instrument") or {}).get("first_run_bug_classes", [])},
        "shard_count": (prev.get("shard_count") or 0),
        "surfaces": dict(prev.get("surfaces") or {}),
        "calibration": prev.get("calibration") or {"tolerance": 8, "anchors": [], "held": 0, "missed": 0,
                                                    "interrater": {}, "proxy_vs_judged": {}},
        "not_measured": [],
        "stats": {},
    }
    for s in surfaces:
        res = COLLECTORS[s]()
        # keep any judged layer already merged for this surface
        old_items = ((prev.get("surfaces") or {}).get(s) or {}).get("items") or {}
        for k, v in res["items"].items():
            if k in old_items and old_items[k].get("judged"):
                v["judged"] = old_items[k]["judged"]
            if k in old_items and old_items[k].get("anchor"):
                v["anchor"] = old_items[k]["anchor"]
        doc["surfaces"][s] = res
    nm = []
    for s, res in doc["surfaces"].items():
        for line in res.get("not_measured") or []:
            nm.append("%s: %s" % (s, line))
    nm.append("all: judged scores are model raters wearing one persona hat each, not human readers of any persona")
    nm.append("all: normalization maps are declared v1 clamps (lei_lib.NORMALIZERS), uncalibrated until the judged overlap says otherwise")
    nm.append("all: sample means are not population means; coverage lines say which is which")
    doc["not_measured"] = nm
    doc["stats"]["content_sha1"] = L.content_hash(doc)
    doc["generated"] = _dt.datetime.now(_dt.timezone.utc).isoformat(timespec="seconds")
    return doc


def stamp_surface_hashes(doc: Dict) -> None:
    """Per-surface content hashes: reproducibility is a per-surface claim,
    because one input (the live feed under `web`) moves during a session."""
    for s, res in doc["surfaces"].items():
        # measurements only: the frame's judged count is dispatch bookkeeping
        res.setdefault("stats", {})["surface_sha1"] = L.content_hash(
            {k: v.get("mechanical") for k, v in res["items"].items()})


def write_outputs(doc: Dict) -> None:
    stamp_surface_hashes(doc)
    doc["stats"]["content_sha1"] = L.content_hash(doc)
    _atomic.write_json(str(OUT_JSON), doc, indent=1)
    REPORTS.mkdir(exist_ok=True)
    (REPORTS / ("lei-audit-%s.md" % doc["audit_date"])).write_text(render_report(doc), encoding="utf-8")


def _top(items: Dict, ax: str, n: int, worst: bool) -> List:
    rows = [(k, v["mechanical"][ax]["score"]) for k, v in items.items()
            if v.get("mechanical") and v["mechanical"][ax]["score"] is not None]
    rows.sort(key=lambda kv: (kv[1], kv[0]), reverse=not worst)
    return rows[:n]


def render_report(doc: Dict) -> str:
    out = ["# LEI audit — mechanical layer (%s, rubric %s)" % (doc["audit_date"], doc["rubric_version"]),
           "",
           "Session %s · git `%s` · seed %d · self-test: %s · content sha1 `%s`" % (
               doc["audit_session"], doc["instrument"]["git_sha"], doc["instrument"]["seed"],
               doc["instrument"]["self_test"], doc["stats"]["content_sha1"]),
           "",
           "REPORT-FORM. Every sub-score is `{raw, score, map}`; an axis is null unless all its",
           "sub-scores are present; mechanical and judged layers are never blended. The maps are",
           "declared v1 clamps (`scripts/lei_lib.py` NORMALIZERS) and stay uncalibrated until the",
           "judged overlap (`--merge`) says the proxy tracks the judgement.", ""]
    if doc["instrument"].get("first_run_bug_classes"):
        out += ["## Detector bugs fixed on first run", ""]
        out += ["- " + b for b in doc["instrument"]["first_run_bug_classes"]]
        out.append("")
    for s, res in doc["surfaces"].items():
        fr = res["frame"]
        out += ["## %s — population %s · mechanical %s · judged %s" % (s, fr["population"], fr["mechanical"], fr["judged"]),
                "", "_%s_" % fr["sampling"], ""]
        st = dict(res.get("stats") or {})
        am = st.pop("axis_means", None)
        out.append("```")
        out.append(json.dumps(st, indent=1, ensure_ascii=False)[:3500])
        out.append("```")
        if am:
            out.append("")
            out.append("| axis | n scored | mean |")
            out.append("|---|---|---|")
            for ax_, v in am.items():
                out.append("| %s | %s | %s |" % (ax_, v["n"], v["mean"]))
        for ax_ in L.AXES:
            worst = _top(res["items"], ax_, 10, worst=True)
            best = _top(res["items"], ax_, 5, worst=False)
            if not worst:
                continue
            out += ["", "### %s / %s — lowest 10" % (s, ax_), ""]
            out += ["- `%s` %s" % (k, sc) for k, sc in worst]
            out += ["", "### %s / %s — highest 5" % (s, ax_), ""]
            out += ["- `%s` %s" % (k, sc) for k, sc in best]
        out.append("")
    out += ["## What this does not measure", ""]
    out += ["- " + x for x in doc["not_measured"]]
    out.append("")
    cal = doc.get("calibration") or {}
    if cal.get("anchors"):
        out += ["## Calibration (judged layer)", "", "```", json.dumps(cal, indent=1)[:4000], "```", ""]
    return "\n".join(out)


def summary_lines(doc: Dict) -> List[str]:
    lines = []
    for s, res in doc["surfaces"].items():
        am = (res.get("stats") or {}).get("axis_means") or {}
        parts = []
        for ax_ in L.AXES:
            v = am.get(ax_) or {}
            parts.append("%s %s (n=%s)" % (ax_[:3].upper(), v.get("mean"), v.get("n", 0)))
        fr = res["frame"]
        lines.append("  lei/%-6s %s · judged %s/%s" % (s, " · ".join(parts), fr["judged"], fr["population"]))
    return lines


def density_lines(current_session: Optional[int] = None) -> List[str]:
    """`make lei` prints the journal insider-density figure (s905,
    prop-2026-09-11-002). pexp-889-01 hypothesised that visibility alone
    would lower it and measured "regressed" at s903 — the number had never
    been printed anywhere a session reads. One line for the last completed
    journal, one for the corpus baseline, both from
    lei_lib.journal_density_figures (the prose collector's computation).
    Honest-empty (`— none`) when an input is missing; never a made-up number."""
    fig = L.journal_density_figures(ROOT, OUT_JSON, current_session)
    last, base = fig.get("last"), fig.get("baseline")
    out: List[str] = []
    if last:
        out.append("  lei/prose insider density · last completed journal %s (s%d): %.2f tokens / 1000 prose words"
                   " (%d tok / %d words; lower is more legible)"
                   % (last["path"], last["session"], last["per_1000"], last["total"], last["words"]))
    else:
        out.append("  lei/prose insider density · last completed journal: — none (no completed JOURNAL/session-*.md)")
    if base and base.get("source") == "lei-audit-json":
        out.append("  lei/prose insider density · corpus baseline: %.2f (%s journals, .lei-audit.json audit %s s%s)"
                   % (base["per_1000"], base.get("n_journals"), base.get("audit_date"), base.get("audit_session")))
    elif base:
        out.append("  lei/prose insider density · corpus baseline: %.2f (%s journals, computed live — no .lei-audit.json)"
                   % (base["per_1000"], base.get("n_journals")))
    else:
        out.append("  lei/prose insider density · corpus baseline: — none")
    return out


# ═════════════════════════════════════════════════════════════════════════
# Shards (anchored, seeded, persona-hatted) and merge
# ═════════════════════════════════════════════════════════════════════════
DEFAULT_SIZES = {"lean": 80, "docs": 44, "routes": 31, "glossary": 60, "papers": 12,
                 "journals": 50, "heartbeats": 50, "feed": 60, "svg": 40}

PERSONA = {"lean": "peer (physicist / Lean developer)", "docs": "the project's own agent reader",
           "web": "curious visitor (a bright physics/CS sophomore who has not read CLAUDE.md)",
           "papers": "peer (physicist / mathematician)", "prose": "Mischa (learning through the project)",
           "svg": "curious visitor"}


def make_shards(doc: Dict, date: str, sizes: Dict[str, int]) -> Dict:
    base = REPORTS / ("lei-audit-%s" % date)
    (base / "shards").mkdir(parents=True, exist_ok=True)
    SHARD_DIR.mkdir(exist_ok=True)
    S = doc["surfaces"]
    plan: Dict[str, List[str]] = {}
    # lean: anchors + stratified by top-level dir
    lean_keys = sorted(S["lean"]["items"])
    anchors = list(ANCHORS["lean"])
    rest = [k for k in lean_keys if k not in anchors]
    picked = anchors + L.stratified_sample(rest, lambda k: k.split("/")[1] if "/" in k else k,
                                          max(0, sizes["lean"] - len(anchors)), salt="lean")
    for i in range(4):
        plan["L%d" % (i + 1)] = [k for j, k in enumerate(picked) if j % 4 == i]
    docs_keys = sorted(S["docs"]["items"])
    for i in range(4):
        plan["D%d" % (i + 1)] = [k for j, k in enumerate(docs_keys) if j % 4 == i]
    routes = [k for k in S["web"]["items"] if k.startswith("route:")]
    plan["W1"] = routes
    gl = sorted(k for k in S["web"]["items"] if k.startswith("glossary#"))
    ganch = ["glossary#" + x for x in ("sorry-db", "honest-count", "witness-depth") if "glossary#" + x in gl]
    plan["W2"] = ganch + L.seeded_sample([k for k in gl if k not in ganch], sizes["glossary"] - len(ganch), salt="glossary")
    papers = sorted(k for k in S["papers"]["items"])
    for i in range(3):
        plan["P%d" % (i + 1)] = [k for j, k in enumerate(papers) if j % 3 == i]
    journals = sorted(k for k in S["prose"]["items"] if k.startswith("JOURNAL/"))
    last30 = journals[-30:]
    earlier = [k for k in journals[:-30]]
    jpick = last30 + L.seeded_sample(earlier, max(0, sizes["journals"] - 30), salt="journals")
    for a in ANCHORS["prose"]:
        if a.startswith("JOURNAL/") and a not in jpick and a in S["prose"]["items"]:
            jpick.append(a)
    jpick.append("FIXTURE:tests/fixtures/lei/illegible-journal.md")  # blind negative control
    plan["J1"] = [k for j, k in enumerate(jpick) if j % 2 == 0]
    plan["J2"] = [k for j, k in enumerate(jpick) if j % 2 == 1]
    hbs = sorted((k for k in S["prose"]["items"] if k.startswith("heartbeat:")),
                 key=lambda k: int(k.split(":")[1]))
    hpick = hbs[-30:] + L.seeded_sample(hbs[:-30], max(0, sizes["heartbeats"] - 30), salt="heartbeats")
    if "heartbeat:621" in S["prose"]["items"] and "heartbeat:621" not in hpick:
        hpick.append("heartbeat:621")
    plan["H1"] = hpick
    plan["H2"] = ["feed:sample(%d explain + %d cognitive events, drawn by the rater with seed %d)" % (40, 20, L.SEED)]
    svgs = sorted(S["svg"]["items"])
    spick = svgs[-20:] + L.seeded_sample(svgs[:-20], max(0, sizes["svg"] - 30), salt="svg")
    if "JOURNAL/session-294.svg" in S["svg"]["items"] and "JOURNAL/session-294.svg" not in spick:
        spick.append("JOURNAL/session-294.svg")
    spick += ["heartbeat-svg:%d" % n for n in [621, 623, 600, 580, 560, 540, 520, 500, 480, 460]]
    plan["S1"] = spick
    surface_of = {"L": "lean", "D": "docs", "W": "web", "P": "papers", "J": "prose", "H": "prose", "S": "svg"}
    # shared items for inter-rater agreement: 2 anchors per surface + up to 6 shared non-anchors
    shared = {}
    for s, table in ANCHORS.items():
        shared[s] = list(table)[:2]
    for x, keys in plan.items():
        s = surface_of[x[0]]
        extra = shared.get(s, [])
        for e in extra:
            if e not in keys and e in S.get(s, {}).get("items", {}):
                keys.append(e)
        (base / "shards" / ("%s.txt" % x)).write_text("\n".join(keys) + "\n", encoding="utf-8")
    anchors_json = {"date": date, "git_sha": _git_sha(), "tolerance": 8,
                    "targets": {s: {k: {"legibility": v[0], "educational": v[1], "interestingness": v[2]}
                                    for k, v in t.items()} for s, t in ANCHORS.items()},
                    "ordering": ORDERING,
                    "blind_negative_controls": ["JOURNAL/session-819.md", "FIXTURE:tests/fixtures/lei/illegible-journal.md"]}
    (base / "anchors.json").write_text(json.dumps(anchors_json, indent=1) + "\n", encoding="utf-8")
    (base / "RUBRIC.md").write_text(render_rubric(date, plan, surface_of), encoding="utf-8")
    doc["shard_count"] = len(plan)
    for s in S:
        distinct = set()
        for x, v in plan.items():
            if surface_of[x[0]] == s:
                distinct.update(k for k in v if k in S[s]["items"])
        S[s]["frame"]["judged"] = len(distinct)   # distinct items (shared anchors counted once)
    return plan


def render_rubric(date: str, plan: Dict, surface_of: Dict) -> str:
    lines = ["# LEI rubric lei-1 — rater instructions (%s)" % date, "",
             "Three axes, 0–100 each, JUDGED by you for the surface's PRIMARY persona. Every axis carries",
             "named sub-scores; every sub-score carries a one-line `why`. Rules:", "",
             "1. Integrity-conservative default: when unsure, justify the LOWER score.",
             "2. A high interestingness score must name the specific surprise, stake, or reversal.",
             "3. A low score with a stated reason is the honest answer — never inflate to be kind.",
             "4. You may consult the mechanical pre-scores in `.lei-audit.json`; you must judge the SOURCE.",
             "5. Never edit any file under audit. Never edit `.lei-audit.json`.",
             "6. WRITE INCREMENTALLY: append each item's section to `reports/lei-audit-%s/shard-<X>.md` as you" % date,
             "   finish it, and rewrite `.lei-audit-shards/%s-<X>.json` every 10 items." % date,
             "7. A REPORTED SKIP BEATS A STALL: an unreadable or unreachable item is `status: UNCHECKABLE` with a",
             "   `blocker`; at most two retries; move on.",
             "8. Final message: a self-contained executive summary — five lowest, five highest, three patterns,",
             "   and your scores for every anchor item in your shard.", "",
             "## Personas", ""]
    for s, p in PERSONA.items():
        lines.append("- %s → %s" % (s, p))
    lines += ["", "## Judged sub-scores per surface", "",
              "- lean: legibility {statement_readability, orientation} · educational {plg_fidelity_honest (your own confidence for the PLAIN analogy vs the stated one; flag |Δ|>20), why_present} · interestingness {stakes, surprise}",
              "- docs: legibility {orientation_first, navigability} · educational {teaches_transferable_rule, example_present} · interestingness {stakes, would_reread}",
              "- web routes: legibility {orientation_text, first_60s_comprehension} · educational {teaches_one_idea, progressive_depth} · interestingness {curiosity_hook, would_click_next}",
              "- glossary entries: legibility {plain_reads_alone} · educational {analogy_fidelity_honest (assign rater_confidence 0–100), technical_para_correct_enough} · interestingness {curiosity_hook}",
              "- papers (by section): legibility {section_orientation} · educational {nonspecialist_takeaway, plain_box_honest} · interestingness {stakes, surprise, tension_resolved}",
              "- journals/heartbeats: legibility {narrative_thread} · educational {plg_fidelity_honest, lesson_transferable} · interestingness {surprise, stakes}",
              "- feed events: legibility {reads_alone} · educational {teaches_one_idea} · interestingness {surprise}",
              "- svg: legibility {readable_without_journal} · educational {teaches_why} · interestingness {visual_surprise} (you read the XML and the LAYOUT sketch; you cannot render — say so when it matters)",
              "", "## JSON schema for `.lei-audit-shards/<date>-<X>.json`", "",
              "```json", json.dumps({"shard": "L1", "surface": "lean", "rater": "L1", "date": date,
                                     "items": {"<item key>": {
                                         "persona": "<primary persona>", "secondary_persona_delta": None,
                                         "status": "rated", "legibility": {"score": 0, "sub": {"<name>": {"score": 0, "why": "..."}}},
                                         "educational": {"score": 0, "sub": {}}, "interestingness": {"score": 0, "sub": {}},
                                         "summary": "one line", "justification": "2–4 sentences citing lines"}}}, indent=1),
              "```", "", "An `UNCHECKABLE` item: `{\"status\": \"UNCHECKABLE\", \"blocker\": \"...\"}`.", "",
              "## Anchor items (targets withheld)", ""]
    for s, t in ANCHORS.items():
        for k in t:
            lines.append("- %s: `%s`" % (s, k))
    lines += ["", "## Shards", ""]
    for x, keys in plan.items():
        lines.append("- %s (%s, %d items): `reports/lei-audit-%s/shards/%s.txt`" % (x, surface_of[x[0]], len(keys), date, x))
    return "\n".join(lines) + "\n"


def merge(doc: Dict, shard_paths: List[str]) -> Dict:
    S = doc["surfaces"]
    problems = []
    per_rater: Dict[str, Dict[str, Dict]] = {}
    for sp in shard_paths:
        try:
            sh = json.loads(_read(Path(sp)))
        except json.JSONDecodeError as ex:
            problems.append("%s: invalid JSON (%s)" % (sp, ex))
            continue
        rater = sh.get("rater") or Path(sp).stem.split("-")[-1]
        surface = sh.get("surface")
        for key, j in (sh.get("items") or {}).items():
            reasons = L.validate_judged_item(j)
            if reasons:
                problems.append("%s/%s: %s" % (rater, key, "; ".join(reasons)))
                continue
            per_rater.setdefault(rater, {})[key] = j
            s = surface if surface in S else _surface_of_key(key, S)
            if s and key in S[s]["items"]:
                item = S[s]["items"][key]
                item.setdefault("judged", {})
                item["judged"][rater] = j
    # anchors
    cal = {"tolerance": 8, "anchors": [], "held": 0, "missed": 0, "excluded_raters": [],
           "interrater": {}, "proxy_vs_judged": {}, "ordering": [], "problems": problems}
    misses: Dict[str, int] = {}
    # pass 1: every (anchor, rater) delta
    raw_rows: List[Dict] = []
    for s, table in ANCHORS.items():
        for key, tgt in table.items():
            item = (S.get(s) or {}).get("items", {}).get(key)
            if item is None:
                # first-run bug class: an anchor key that matches no item was skipped
                # silently (web anchors were spelled "/x" while items are "route:/x")
                problems.append("anchor key %r not found among %s items" % (key, s))
                continue
            if not item.get("judged"):
                continue
            for rater, j in item["judged"].items():
                if j.get("status") == "UNCHECKABLE":
                    continue
                deltas = {ax_: j[ax_]["score"] - tgt[i] for i, ax_ in enumerate(L.AXES)}
                raw_rows.append({"surface": s, "item": key, "rater": rater, "delta": deltas,
                                 "scores": {ax_: j[ax_]["score"] for ax_ in L.AXES}})
            item["anchor"] = {"target": {ax_: tgt[i] for i, ax_ in enumerate(L.AXES)}, "delta": {}}
    # pass 2: consensus-vs-target. When EVERY rater (>= 2) who rated an anchor misses the
    # same axis in the same direction, the anchor TARGET is the outlier, not the raters:
    # the s438 exclusion rule exists to catch a rater who disagrees with the anchors, not
    # anchors that disagree with every rater. The axis is marked revised (target kept,
    # consensus mean recorded) and does not count against any rater. A single-rater
    # anchor cannot trigger this rule; its miss stands as recorded.
    revised: Dict = {}
    by_anchor: Dict = {}
    for r in raw_rows:
        by_anchor.setdefault((r["surface"], r["item"]), []).append(r)
    for (s, key), rows in by_anchor.items():
        n = len(rows)
        if n < 2:
            continue
        for ax_ in L.AXES:
            ds = [r["delta"][ax_] for r in rows]
            over = sum(1 for d in ds if d > 8)
            under = sum(1 for d in ds if d < -8)
            if over and under:
                continue  # raters disagree in direction: the target stands
            k = max(over, under)
            # at least two raters and at least 75 % of them (ceil) beyond tolerance the
            # same way, none the other way. Chosen on the first run after seeing that a
            # unanimity rule let one rater sitting exactly at +8 keep a target three
            # others had moved past — recorded as a first-run instrument decision.
            if k >= 2 and k >= (3 * n + 3) // 4:
                cons = round(sum(r["scores"][ax_] for r in rows) / n, 1)
                revised.setdefault((s, key), {})[ax_] = {
                    "target": ANCHORS[s][key][L.AXES.index(ax_)], "consensus_mean": cons,
                    "n_raters": n, "n_beyond": k,
                    "direction": "target too low" if over else "target too high"}
    for r in raw_rows:
        rev = revised.get((r["surface"], r["item"]), {})
        live = {ax_: d for ax_, d in r["delta"].items() if ax_ not in rev}
        held = all(abs(d) <= 8 for d in live.values())
        r["held"] = held
        r["revised_axes"] = sorted(rev)
        cal["anchors"].append(r)
        cal["held" if held else "missed"] += 1
        if not held:
            misses[r["rater"]] = misses.get(r["rater"], 0) + 1
        S[r["surface"]]["items"][r["item"]]["anchor"]["delta"][r["rater"]] = r["delta"]
    cal["revised_targets"] = [{"surface": s, "item": key, "axes": axes}
                              for (s, key), axes in sorted(revised.items())]
    cal["excluded_raters"] = sorted(r for r, n in misses.items() if n >= 2)
    for s_ in S:
        for item in S[s_]["items"].values():
            for rater, j in (item.get("judged") or {}).items():
                j["excluded"] = rater in cal["excluded_raters"]
    # ordering constraints, evaluated on the mean judged score across non-excluded raters
    def mean_judged(s, key, ax_):
        item = (S.get(s) or {}).get("items", {}).get(key) or {}
        vals = [j[ax_]["score"] for r, j in (item.get("judged") or {}).items()
                if r not in cal["excluded_raters"] and j.get("status") != "UNCHECKABLE"]
        return (sum(vals) / len(vals)) if vals else None
    for s, a, ax_, op, b in ORDERING:
        va, vb = mean_judged(s, a, ax_), mean_judged(s, b, ax_)
        ok = None
        if va is not None and vb is not None:
            ok = (va >= vb) if op == ">=" else (va > vb) if op == ">" else (va - vb >= 30)
        cal["ordering"].append({"surface": s, "a": a, "b": b, "axis": ax_, "op": op, "a_mean": va, "b_mean": vb, "ok": ok})
    # inter-rater agreement on shared items
    shared_scores: Dict[str, Dict[str, List[int]]] = {}
    for rater, items_ in per_rater.items():
        if rater in cal["excluded_raters"]:
            continue
        for key, j in items_.items():
            if j.get("status") == "UNCHECKABLE":
                continue
            for ax_ in L.AXES:
                shared_scores.setdefault(key, {}).setdefault(ax_, []).append(j[ax_]["score"])
    for ax_ in L.AXES:
        spreads = [max(v[ax_]) - min(v[ax_]) for v in shared_scores.values() if len(v.get(ax_, [])) >= 2]
        cal["interrater"][ax_] = {"shared_items": len(spreads), "mean_spread": round(sum(spreads) / len(spreads), 1) if spreads else None,
                                   "mad": L.mad(spreads)}
    # proxy vs judged
    for s in S:
        for ax_ in L.AXES:
            xs, ys = [], []
            for key, item in S[s]["items"].items():
                m = item["mechanical"][ax_]["score"]
                jv = mean_judged(s, key, ax_)
                if m is not None and jv is not None:
                    xs.append(m)
                    ys.append(jv)
            rho = L.spearman(xs, ys)
            cal["proxy_vs_judged"]["%s.%s" % (s, ax_)] = {"spearman": rho, "n": len(xs),
                                                          "calibrated": bool(rho is not None and rho >= L.CALIBRATION_RHO)}
    for s in S:
        S[s]["frame"]["judged"] = sum(1 for v in S[s]["items"].values() if v.get("judged"))
    doc["calibration"] = cal
    doc["stats"]["content_sha1"] = L.content_hash(doc)
    return doc


def _surface_of_key(key: str, S: Dict) -> Optional[str]:
    for s, res in S.items():
        if key in res["items"]:
            return s
    return None


# ═════════════════════════════════════════════════════════════════════════
# Self-test: fixtures (two-sided), negative control, mutation table, determinism
# ═════════════════════════════════════════════════════════════════════════
def _fx(name: str) -> Path:
    return FIXTURES / name


def _lean_item(path: Path) -> Dict:
    res = collect_lean(lean_dir=path.parent)
    key = str(path) if not str(path).startswith(str(ROOT)) else _rel(path)
    return res["items"][key]


def _journal_item(path: Path) -> Dict:
    res = collect_journals([path])
    return next(iter(res["items"].values()))


def _svg_item(path: Path) -> Dict:
    res = collect_svg([path])
    return next(iter(res["items"].values()))


def self_test() -> int:
    fails: List[str] = []

    def check(cond, msg):
        if not cond:
            fails.append(msg)

    # ── Lean fixtures ──
    good = _lean_item(_fx("good.lean"))
    bad = _lean_item(_fx("bad.lean"))
    illeg = _lean_item(_fx("illegible.lean"))
    gL, bL = good["mechanical"]["legibility"]["sub"], bad["mechanical"]["legibility"]["sub"]
    check(gL["exposition_line"]["raw"] == 1 and gL["exposition_line"]["score"] == 100, "good.lean: /-! on line 1 → 100")
    check(bL["exposition_line"]["score"] == 0, "bad.lean: no /-! and no --- body → 0 (got %s)" % bL["exposition_line"]["score"])
    check(gL["insider_density"]["raw"] < 2.0, "good.lean: insider density near zero (got %s)" % gL["insider_density"]["raw"])
    check(bL["insider_density"]["raw"] >= 20.0, "bad.lean: insider density ≥ 20/1000 (got %s)" % bL["insider_density"]["raw"])
    check(gL["docstring_coverage"]["raw"] == 100.0, "good.lean: every decl docstringed")
    check(bL["docstring_coverage"]["raw"] < 50.0, "bad.lean: under half docstringed (got %s)" % bL["docstring_coverage"]["raw"])
    gE, bE = good["mechanical"]["educational"]["sub"], bad["mechanical"]["educational"]["sub"]
    check(gE["plain_block"]["raw"] == 1.0 and good["raw"]["plain_confidence"] == 72 and good["raw"]["plain_breaks"],
          "good.lean: PLAIN parsed (conf 72, breaks present)")
    check(bE["plain_block"]["raw"] == 0.0, "bad.lean: no PLAIN block")
    check(gE["example_density"]["raw"] > 0 and bE["example_density"]["raw"] == 0, "example density good>0, bad=0")
    check(illeg["mechanical"]["legibility"]["sub"]["insider_density"]["score"] < 20
          and illeg["mechanical"]["legibility"]["sub"]["exposition_line"]["score"] < 20,
          "illegible.lean negative control scores < 20 on legibility sub-scores")
    check(good["mechanical"]["interestingness"]["sub"]["refutation_share"]["raw"] > 0, "good.lean names a refutation")

    # ── Journal fixtures ──
    gj = _journal_item(_fx("good-journal.md"))
    bj = _journal_item(_fx("bad-journal.md"))
    ij = _journal_item(_fx("illegible-journal.md"))
    check(gj["mechanical"]["legibility"]["sub"]["plg_valid"]["raw"] == 1.0 and gj["raw"]["plg_confidence"] == 78,
          "good-journal: PLG valid at 78")
    check(bj["mechanical"]["legibility"]["sub"]["plg_valid"]["raw"] == 0.0 and bj["raw"]["plg_confidence"] == 35,
          "bad-journal: PLG at 35 without breaks is INVALID")
    check(bj["mechanical"]["legibility"]["sub"]["insider_density"]["raw"] >= 20, "bad-journal: dense insider vocabulary")
    check(all(v["score"] is not None and v["score"] < 20 for k, v in ij["mechanical"]["legibility"]["sub"].items()
              if k in ("insider_density", "plg_valid")),
          "illegible-journal negative control < 20 on insider_density and plg_valid")
    check(gj["mechanical"]["educational"]["sub"]["surprise_section"]["raw"] == 1.0, "good-journal has a surprise/open-questions section")

    # ── Heartbeat fixture ──
    hb = collect_heartbeats(_read(_fx("heartbeat-good.md")))
    hitem = next(iter(hb["items"].values()))
    check(hitem["mechanical"]["legibility"]["sub"]["plg_valid"]["raw"] == 1.0 and hitem["raw"]["plg_marker_form"] == "comment",
          "heartbeat-good: comment-form PLG marker parsed")
    check(hitem["mechanical"]["educational"]["sub"]["hypothesis_falsifier"]["raw"] == 1.0, "heartbeat-good: hypothesis + falsifier")

    # ── Docs fixtures ──
    d = collect_docs(["tests/fixtures/lei/doc-good.md", "tests/fixtures/lei/doc-bad.md"])
    dg, db = d["items"]["tests/fixtures/lei/doc-good.md"], d["items"]["tests/fixtures/lei/doc-bad.md"]
    check(dg["mechanical"]["legibility"]["sub"]["first_heading_line"]["raw"] <= 15, "doc-good: early ## heading")
    check(db["mechanical"]["legibility"]["sub"]["first_heading_line"]["raw"] >= 100,
          "doc-bad: no early heading (got %s) — plant #1 guard" % db["mechanical"]["legibility"]["sub"]["first_heading_line"]["raw"])
    check(db["mechanical"]["legibility"]["sub"]["insider_density"]["raw"] > dg["mechanical"]["legibility"]["sub"]["insider_density"]["raw"] + 10,
          "doc-bad: denser insider vocabulary than doc-good")
    check(db["mechanical"]["legibility"]["sub"]["long_sentence_share"]["raw"] > 0.3, "doc-bad: long sentences (got %s)" % db["mechanical"]["legibility"]["sub"]["long_sentence_share"]["raw"])
    check(dg["mechanical"]["interestingness"]["sub"]["surprise_markers"]["raw"] >= 2, "doc-good carries surprise markers")

    # ── Glossary fixture ──
    g = collect_glossary(_read(_fx("glossary-fixture.html")))
    gi = g["items"]
    check(g["stats"]["entries"] == 2 and gi["glossary#good-term"]["mechanical"]["educational"]["sub"]["where_breaks"]["raw"] == 1.0
          and gi["glossary#bad-term"]["mechanical"]["educational"]["sub"]["where_breaks"]["raw"] == 0.0,
          "glossary fixture: 2 entries; breaks clause detected only on good-term")
    check(gi["glossary#bad-term"]["mechanical"]["legibility"]["sub"]["insider_density"]["raw"] > 20, "glossary bad-term leaks session ids")

    # ── Papers fixture ──
    pp = collect_papers(["paper-fixture"], base=FIXTURES)
    pi = pp["items"]["paper:paper-fixture"]
    check(pi["mechanical"]["legibility"]["sub"]["plain_terms_boxes"]["raw"] == 2, "paper fixture: two plain-terms boxes")
    check(pi["mechanical"]["educational"]["sub"]["lean_anchor_links"]["raw"] == 2, "paper fixture: two Lean anchors")

    # ── SVG fixtures ──
    gs, bs = _svg_item(_fx("good.svg")), _svg_item(_fx("bad.svg"))
    check(gs["mechanical"]["educational"]["sub"]["principle_caption"]["raw"] == 1.0, "good.svg has a principle caption")
    check(bs["mechanical"]["educational"]["sub"]["principle_caption"]["raw"] == 0.0, "bad.svg lacks a principle caption")

    # ── Feed fixture ──
    fd = collect_feed([_fx("activity-fixture.log")])
    fr = fd["items"]["feed"]["raw"]
    check(fr["cognitive"] == 8 and fr["explain"] == 2 and fr["surprise"] == 1, "feed fixture counts (got %s)" % fr)

    # ── Determinism ──
    a1 = json.dumps(_lean_item(_fx("good.lean")), sort_keys=True)
    a2 = json.dumps(_lean_item(_fx("good.lean")), sort_keys=True)
    check(a1 == a2, "determinism: identical dicts across two runs")

    # ── Mutation table: every certified verdict must FLIP when its code is removed ──
    for name, (mut, desc) in L.MUTANTS.items():
        undo = mut()
        try:
            if name == "insider_density":
                v = _lean_item(_fx("bad.lean"))["mechanical"]["legibility"]["sub"]["insider_density"]["raw"]
                flipped = v < 20.0
            elif name == "plg_valid":
                v = _journal_item(_fx("bad-journal.md"))["mechanical"]["legibility"]["sub"]["plg_valid"]["raw"]
                flipped = v == 1.0
            elif name == "principle_caption":
                v = _svg_item(_fx("bad.svg"))["mechanical"]["educational"]["sub"]["principle_caption"]["raw"]
                flipped = v == 1.0
            elif name == "exposition_line":
                v = _lean_item(_fx("bad.lean"))["mechanical"]["legibility"]["sub"]["exposition_line"]["score"]
                flipped = v == 100
            else:
                flipped = False
        finally:
            undo()
        check(flipped, "MUTANT %s did not flip the verdict — the fixture certifies nothing (%s)" % (name, desc))

    # ── Schema ──
    for it in (good, bad, gj, bj, gs):
        rs = L.validate_mechanical_item(it)
        check(not rs, "schema: %s" % rs)

    if fails:
        print("lei-audit self-test FAILED (%d):" % len(fails))
        for f in fails:
            print("  - " + f)
        return 2
    print("lei-audit self-test: OK (%d fixture families, %d mutants, determinism, schema)" % (7, len(L.MUTANTS)))
    return 0


# ═════════════════════════════════════════════════════════════════════════
def main(argv: List[str]) -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--surface", choices=list(COLLECTORS), action="append")
    ap.add_argument("--summary", action="store_true")
    ap.add_argument("--self-test", action="store_true")
    ap.add_argument("--shards", action="store_true")
    ap.add_argument("--date", default=TODAY)
    ap.add_argument("--sizes", default="")
    ap.add_argument("--merge", nargs="+")
    ap.add_argument("--hash", action="store_true")
    ap.add_argument("--bug-class", action="append", default=[],
                    help="record a detector bug class fixed on the first run (repeatable)")
    ap.add_argument("--no-write", action="store_true")
    a = ap.parse_args(argv)

    if a.self_test:
        rc = self_test()
        if rc == 0 and OUT_JSON.is_file() and not a.no_write:
            try:
                d = json.loads(_read(OUT_JSON))
                d["instrument"]["self_test"] = "pass (%s)" % TODAY
                _atomic.write_json(str(OUT_JSON), d, indent=1)
            except Exception:
                pass
        return rc
    if a.hash:
        if not OUT_JSON.is_file():
            print("no .lei-audit.json yet")
            return 1
        d = json.loads(_read(OUT_JSON))
        print("all       %s" % L.content_hash(d))
        for s_, res in d["surfaces"].items():
            print("%-9s %s" % (s_, (res.get("stats") or {}).get("surface_sha1")))
        return 0
    if a.summary:
        if not OUT_JSON.is_file():
            print("  lei: no .lei-audit.json yet — run `python3 scripts/lei-audit.py`")
            for ln in density_lines(_session()):   # live-computed fallback
                print(ln)
            return 0
        d = json.loads(_read(OUT_JSON))
        print("  lei (%s, %s, self-test %s):" % (d.get("audit_date"), d.get("rubric_version"), d["instrument"].get("self_test")))
        for ln in summary_lines(d):
            print(ln)
        cal = d.get("calibration") or {}
        if cal.get("anchors"):
            print("  lei calibration: anchors held %s / missed %s · excluded raters %s" % (
                cal.get("held"), cal.get("missed"), cal.get("excluded_raters")))
        for ln in density_lines(_session()):
            print(ln)
        return 0
    if a.shards:
        if not OUT_JSON.is_file():
            print("run the mechanical layer first")
            return 1
        d = json.loads(_read(OUT_JSON))
        sizes = dict(DEFAULT_SIZES)
        for kv in [x for x in a.sizes.split(",") if x]:
            k, v = kv.split("=")
            sizes[k] = int(v)
        plan = make_shards(d, a.date, sizes)
        d["stats"]["content_sha1"] = L.content_hash(d)
        _atomic.write_json(str(OUT_JSON), d, indent=1)
        for x, keys in plan.items():
            print("  %s: %d items" % (x, len(keys)))
        print("  → reports/lei-audit-%s/{RUBRIC.md, anchors.json, shards/}" % a.date)
        return 0
    if a.merge:
        d = json.loads(_read(OUT_JSON))
        d = merge(d, a.merge)
        write_outputs(d)
        cal = d["calibration"]
        print("merged %d shard files; anchors held %d / missed %d; excluded raters %s; problems %d" % (
            len(a.merge), cal["held"], cal["missed"], cal["excluded_raters"], len(cal["problems"])))
        for p in cal["problems"][:20]:
            print("  ! " + p)
        for k, v in cal["proxy_vs_judged"].items():
            print("  %s: spearman %s (n=%s) calibrated=%s" % (k, v["spearman"], v["n"], v["calibrated"]))
        return 0
    surfaces = a.surface or list(COLLECTORS)
    d = run(surfaces, first_run_bug_classes=a.bug_class or None)
    stamp_surface_hashes(d)
    if not a.no_write:
        write_outputs(d)
    for ln in summary_lines(d):
        print(ln)
    for ln in density_lines(_session()):
        print(ln)
    for s_ in surfaces:
        print("  sha1 %-8s %s" % (s_, d["surfaces"][s_]["stats"]["surface_sha1"]))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
