#!/usr/bin/env python3
"""lei_lib.py — shared primitives for the LEI audit (legibility · educational
value · interestingness).

Session 889. This module holds the PURE functions the collectors in
`lei-audit.py` share: the insider-vocabulary tokenizer, a Lean prose-region
state machine, sentence statistics, the declared normalization maps, the
seeded samplers, a stdlib rank correlation, the mutation table the self-test
runs, and the importlib loader for hyphenated scripts.

Design rules (docs/AUDIT-PROTOCOL.md trust-factor row; memory
`new_detector_first_run`, `mutation_beats_coverage`):

  * a score that does not decompose is itself an overclaim — every mechanical
    sub-score stores {raw, score, map} and an axis is `null` unless every
    sub-score is present;
  * every normalization map is a DECLARED linear clamp, flagged
    `calibrated: false` until a judged overlap sample says otherwise;
  * mechanical and judged axes are stored separately and never blended;
  * this instrument ships report-form; nothing here gates anything.

`grep` on this machine is aliased to ugrep and silently drops `--include`, so
every count is Python `glob` + `re`. Stdlib only.
"""
from __future__ import annotations

import glob
import hashlib
import importlib.util
import json
import math
import os
import random
import re
import sys
from pathlib import Path
from typing import Dict, Iterable, List, Optional, Sequence, Tuple

ROOT = Path(__file__).resolve().parent.parent
SCRIPTS = ROOT / "scripts"

RUBRIC_VERSION = "lei-1"
SEED = 20260826
SURFACES = ("lean", "docs", "web", "papers", "prose", "svg")
AXES = ("legibility", "educational", "interestingness")

# ── Insider vocabulary ────────────────────────────────────────────────────
# Tokens that mean nothing to a reader outside the project. `unit` is the
# weakest pattern (road-unit ids like `U4b` collide with nothing common in
# prose but are short); it is counted, and reported separately so a reader of
# the numbers can discount it.
INSIDER_PATTERNS: Dict[str, "re.Pattern[str]"] = {
    "session_id": re.compile(r"\bs\d{3}\b"),
    "session_word": re.compile(r"\b[Ss]ession\s+\d{2,4}\b"),
    "proposal": re.compile(r"\bprop-20\d\d-\d\d-\d\d-\d{3}\b"),
    "road": re.compile(r"\broad-(?:0\d\d|20\d\d-\d\d-\d\d-\d{3})\b"),
    "pexp": re.compile(r"\bpexp-\d{3}(?:-\d+)?\b"),
    "unit": re.compile(r"\bU\d{1,2}[ab]?\b"),
}
# Bare heartbeat references ("hb 621", "heartbeat 621") count as session-ish
# insider vocabulary too — an outsider cannot follow them.
INSIDER_PATTERNS["heartbeat"] = re.compile(r"\b(?:hb|heartbeat)\s+\d{2,4}\b", re.I)

# A "word" is any letter-initial token — `s888` and `U4b` are words a reader
# must parse, so they count in the denominator as well as the numerator.
WORD_RE = re.compile(r"[A-Za-z][\w'’-]*")


def word_count(text: str) -> int:
    return len(WORD_RE.findall(text or ""))


def insider_tokens(text: str) -> Dict:
    """Count insider tokens in `text`. Returns {total, by_kind, words, per_1000}."""
    text = text or ""
    by_kind = {k: len(p.findall(text)) for k, p in INSIDER_PATTERNS.items()}
    total = sum(by_kind.values())
    words = word_count(text)
    per_1000 = (1000.0 * total / words) if words else 0.0
    return {"total": total, "by_kind": by_kind, "words": words,
            "per_1000": round(per_1000, 3)}


# ── Sentence statistics ───────────────────────────────────────────────────
FENCE_RE = re.compile(r"```.*?```", re.S)
INLINE_CODE_RE = re.compile(r"`[^`\n]*`")
HTML_TAG_RE = re.compile(r"<[^>]+>")
SENT_SPLIT_RE = re.compile(r"(?<=[.!?])\s+(?=[A-Z“\"(])")

LONG_SENTENCE_WORDS = 35


def strip_markdown_code(text: str) -> str:
    text = FENCE_RE.sub(" ", text or "")
    return INLINE_CODE_RE.sub(" x ", text)


def strip_html(text: str) -> str:
    return HTML_TAG_RE.sub(" ", text or "")


# ── Journal insider density (s905, prop-2026-09-11-002) ───────────────────
# The one journal-density computation, shared by the `prose` collector in
# lei-audit.py, by `make lei`, and by the briefing's LEI capsule. pexp-889-01
# (s889→s903, verdict "regressed") found that the number the experiment
# assumed would change behaviour by being visible was never printed anywhere a
# session reads; these helpers are what `make lei` and the briefing now print.
# `session-(\d+)` unanchored: sub-agent journals (`session-738-spectral-stage1a.md`)
# are in the prose collector's `session-*.md` population, so they count here too;
# they sort before the session's main journal (`-` < `.`), which stays "last".
JOURNAL_RE = re.compile(r"session-(\d+)")


def journal_insider_tokens(text: str) -> Dict:
    """Insider-token stats for one journal: fenced + inline code stripped,
    then `insider_tokens` over what remains. Same call sequence as the
    prose collector, so the per-journal `insider_density` raw in
    `.lei-audit.json` and the live figure agree by construction."""
    return insider_tokens(strip_markdown_code(text or ""))


def journal_paths(root: Path = ROOT) -> List[Tuple[int, Path]]:
    """[(session, path)] for JOURNAL/session-N*.md, sorted numerically."""
    out: List[Tuple[int, Path]] = []
    for p in (root / "JOURNAL").glob("session-*.md"):
        m = JOURNAL_RE.search(p.name)
        if m:
            out.append((int(m.group(1)), p))
    return sorted(out)


def journal_density_figures(root: Path = ROOT, out_json: Optional[Path] = None,
                            current_session: Optional[int] = None) -> Dict:
    """The last completed journal's insider density and the corpus baseline.

    Returns {"last": {...} | None, "baseline": {...} | None}, tokens per
    1000 prose words throughout.

      last      the newest journal whose session number is below
                `current_session` (the current session's stub is not a
                finished journal; with no current session, the newest file),
                computed live with `journal_insider_tokens`.
      baseline  read from the LEI report at `out_json` (default
                `.lei-audit.json`): `surfaces.prose.stats.journals
                .insider_per_1000_words`, the figure pexp-889-01 was logged
                against, labelled with the audit date, session and journal
                count (`source: "lei-audit-json"`). When the report is absent
                or unreadable the corpus is computed live over every completed
                journal instead (`source: "computed-live"`).

    Nothing is fabricated: a missing input yields None, never a number."""
    paths = journal_paths(root)
    if current_session is not None:
        paths = [(s, p) for s, p in paths if s < current_session]
    last: Optional[Dict] = None
    if paths:
        s, p = paths[-1]
        try:
            ins = journal_insider_tokens(p.read_text(encoding="utf-8", errors="replace"))
            if ins["words"]:
                last = {"path": str(p.relative_to(root)) if str(p).startswith(str(root)) else str(p),
                        "session": s, "per_1000": ins["per_1000"],
                        "total": ins["total"], "words": ins["words"],
                        "by_kind": ins["by_kind"]}
        except OSError:
            last = None
    baseline: Optional[Dict] = None
    out_json = out_json if out_json is not None else root / ".lei-audit.json"
    try:
        doc = json.loads(Path(out_json).read_text(encoding="utf-8", errors="replace"))
        js = ((doc.get("surfaces") or {}).get("prose") or {}).get("stats", {}).get("journals") or {}
        v = js.get("insider_per_1000_words")
        if isinstance(v, (int, float)):
            baseline = {"per_1000": float(v), "n_journals": js.get("journals"),
                        "source": "lei-audit-json", "audit_date": doc.get("audit_date"),
                        "audit_session": doc.get("audit_session")}
    except (OSError, ValueError, AttributeError):
        baseline = None
    if baseline is None and paths:
        tok = words = 0
        for _, p in paths:
            try:
                ins = journal_insider_tokens(p.read_text(encoding="utf-8", errors="replace"))
            except OSError:
                continue
            tok += ins["total"]
            words += ins["words"]
        if words:
            baseline = {"per_1000": round(1000.0 * tok / words, 3), "n_journals": len(paths),
                        "source": "computed-live", "tokens": tok, "words": words}
    return {"last": last, "baseline": baseline}


def sentence_stats(text: str) -> Dict:
    """Mean sentence length and long-sentence share over prose `text`.

    Markdown headings, table rows and list markers are dropped first so a
    table does not read as one 400-word sentence.
    """
    lines = []
    for ln in (text or "").splitlines():
        s = ln.strip()
        if not s or s.startswith("#") or s.startswith("|") or s.startswith("<!--"):
            continue
        s = re.sub(r"^[-*>]+\s*", "", s)
        s = re.sub(r"^\d+\.\s+", "", s)
        lines.append(s)
    prose = " ".join(lines)
    sents = [s for s in SENT_SPLIT_RE.split(prose) if word_count(s) >= 3]
    if not sents:
        return {"sentences": 0, "mean_len": 0.0, "long_share": 0.0, "words": 0}
    lens = [word_count(s) for s in sents]
    long = sum(1 for n in lens if n > LONG_SENTENCE_WORDS)
    return {"sentences": len(sents),
            "mean_len": round(sum(lens) / len(lens), 2),
            "long_share": round(long / len(sents), 3),
            "words": sum(lens)}


# ── Lean prose regions ────────────────────────────────────────────────────
# Lean block comments NEST (docs/GOTCHAS.md §13). The state machine tracks a
# depth counter and classifies the OUTERMOST opener: `/--` docstring,
# `/-!` module doc, `/- PLAIN|NARRATIVE|REFERENCES|@dashboard|...` block
# comment; `--` line comments outside blocks; everything else is code.
_OPEN_RE = re.compile(r"/-[!-]?")


def lean_prose_regions(text: str) -> Dict:
    """Classify every line of a Lean file into a prose region.

    Returns {
      "docstring": str, "moduledoc": str, "block": str, "linecomment": str,
      "first_moduledoc_line": int|None (1-based), "n_lines": int,
      "block_kinds": {"PLAIN": bool, "NARRATIVE": bool, "REFERENCES": bool,
                      "@dashboard": bool},
    }
    """
    out = {"docstring": [], "moduledoc": [], "block": [], "linecomment": []}
    kinds = {"PLAIN": False, "NARRATIVE": False, "REFERENCES": False,
             "@dashboard": False}
    first_moduledoc = None
    dashboard_body = None   # a `---` line inside the @dashboard block opens a markdown body
    in_dashboard = False
    depth = 0
    region = None  # region of the outermost open comment
    lines = (text or "").split("\n")
    for idx, line in enumerate(lines):
        i = 0
        n = len(line)
        # s894 (LEI-B verification must-fix, repaired at the SHARED library
        # rather than at one consumer). A TRULY EMPTY line inside an open
        # comment never enters the walk below — `n == 0`, so the `while i < n`
        # body does not run even once — so it contributed no segment and the
        # `"\n".join(...)` at the bottom erased every paragraph break. The
        # commonest docstring form in this corpus is
        # `/-- **Bold title.**\n\n<paragraph> -/`, so the break that mattered
        # most was the one always lost: it made `first_sentence`'s `PARA_RE`
        # split dead in `check-insider-density`, which is where the bug was
        # first seen. Indenting the blank line by one space restored it, which
        # is why every fixture that used an indented blank passed.
        #
        # MEASURED before shipping, over all 405 files, both directions:
        # every SCALAR this function returns is invariant —
        # `first_moduledoc_line` 0 changes, `dashboard_body_line` 0,
        # `first_exposition_line` 0, `n_lines` 0, `block_kinds` 0 — because
        # they are computed from line indices and the depth machine, neither of
        # which this branch touches. Only the four text blobs change
        # (docstring 350 files, moduledoc 283, block 361, linecomment 0), and
        # the docstring WORD count is bit-identical at 445,736, so no density
        # figure moves. `lift-module-header.py`'s `header_zone_has_moduledoc`
        # scans raw lines and never calls this function, so it is immune by
        # construction. That is the s892 open question, answered.
        if n == 0 and depth > 0 and region:
            out[region].append("")
            continue
        # walk the line character-wise to find comment openers/closers
        while i < n:
            if depth == 0:
                j = line.find("/-", i)
                k = line.find("--", i)
                if k != -1 and (j == -1 or k < j):
                    # line comment — but `--` inside a string literal is rare
                    # enough in this corpus to ignore (measured proxy).
                    out["linecomment"].append(line[k + 2:])
                    break
                if j == -1:
                    break
                # opener
                if line.startswith("/--", j):
                    region = "docstring"
                elif line.startswith("/-!", j):
                    region = "moduledoc"
                    if first_moduledoc is None:
                        first_moduledoc = idx + 1
                else:
                    region = "block"
                    head = line[j + 2:j + 24]
                    for kname in kinds:
                        if kname in head:
                            kinds[kname] = True
                    in_dashboard = "@dashboard" in head
                depth = 1
                i = j + 2
                # content after the opener on this line
                seg_start = i
            else:
                # inside a comment: look for nested opener or closer
                j = line.find("/-", i)
                c = line.find("-/", i)
                if c != -1 and (j == -1 or c < j):
                    out[region].append(line[i:c])
                    depth -= 1
                    i = c + 2
                    if depth == 0:
                        region = None
                        in_dashboard = False
                    continue
                if j != -1:
                    out[region].append(line[i:j])
                    depth += 1
                    i = j + 2
                    continue
                if in_dashboard and dashboard_body is None and line.strip() == "---":
                    dashboard_body = idx + 1
                out[region].append(line[i:])
                break
    return {
        "docstring": "\n".join(out["docstring"]),
        "moduledoc": "\n".join(out["moduledoc"]),
        "block": "\n".join(out["block"]),
        "linecomment": "\n".join(out["linecomment"]),
        "first_moduledoc_line": first_moduledoc,
        "dashboard_body_line": dashboard_body,
        # the earliest line where a reader meets prose exposition: a Lean-native
        # `/-!` OR the markdown body many files carry inside `@dashboard` after
        # a `---` line (270 of 399 files at the first run — first-run bug #7:
        # the /-! proxy alone overstated the "no module doc" defect).
        "first_exposition_line": min(x for x in (first_moduledoc, dashboard_body) if x) if (first_moduledoc or dashboard_body) else None,
        "n_lines": len(lines),
        "block_kinds": kinds,
    }


# ── Normalization maps (declared, uncalibrated linear clamps) ─────────────
# name: (raw_at_0, raw_at_100). Direction is implied by the order; a map is
# a straight line clamped to [0, 100]. `calibrated` flips per surface/axis
# only when the judged overlap says the proxy tracks the judgement
# (Spearman >= CALIBRATION_RHO). Until then these are v1 guesses, and the
# report says so.
NORMALIZERS: Dict[str, Tuple[float, float]] = {
    # legibility
    "exposition_line": (400.0, 40.0),      # first exposition (/-! or @dashboard --- body) line <=40 → 100; >=400 → 0
    "moduledoc_line": (400.0, 40.0),       # Lean-native /-! only (what doc-gen/hover shows); raw-reported
    "docstring_coverage": (0.0, 100.0),    # percent of decls with /-- docstring
    "insider_density": (20.0, 0.0),        # tokens per 1000 prose words
    "est_tokens": (40000.0, 8000.0),       # bytes/4; a 40k-token doc scores 0
    "first_heading_line": (150.0, 15.0),   # first ## heading line
    "mean_sentence_len": (40.0, 18.0),     # words per sentence
    "long_sentence_share": (0.40, 0.0),    # share of sentences > 35 words
    "stale_findings": (5.0, 0.0),          # check-doc-staleness hits
    "min_font_px": (7.0, 12.0),            # mobile-audit min font
    "plain_words": (0.0, 60.0),            # glossary plain paragraph words
    "cross_links": (0.0, 3.0),             # in-glossary links per entry
    "abstract_sentence_len": (45.0, 20.0),
    "readme_listed": (0.0, 1.0),
    "template_share": (0.5, 0.0),          # journal placeholder share
    "plg_valid": (0.0, 1.0),
    # educational
    "plain_block": (0.0, 1.0),             # 1 present+valid, 0.5 present, 0 absent
    "example_density": (0.0, 10.0),        # example+#eval per 100 decls
    "exposition_signal": (-0.3, 0.5),      # nats/step, null if unmeasured
    "has_svg": (0.0, 1.0),
    "where_breaks": (0.0, 1.0),
    "plain_terms_boxes": (0.0, 6.0),       # per paper
    "lean_anchor_links": (0.0, 20.0),
    "figures": (0.0, 6.0),
    "surprise_section": (0.0, 1.0),
    "hypothesis_falsifier": (0.0, 1.0),
    "principle_caption": (0.0, 1.0),
    "layout_sketch": (0.0, 1.0),
    # interestingness
    "refutation_share": (0.0, 0.15),       # share of decl names naming a refutation
    "surprise_markers": (0.0, 5.0),        # per doc
    "explain_share": (0.0, 0.25),          # explain / cognitive events
    "surprise_deadend_share": (0.0, 0.25), # (surprise+deadend+counterexample)/cognitive
    "structural_dup_free": (0.0, 1.0),
    # svg legibility
    "text_overlap_free": (0.0, 1.0),
    "contrast_ok": (0.0, 1.0),
    "font_floor_ok": (0.0, 1.0),
}

CALIBRATION_RHO = 0.4


def normalize(name: str, raw) -> Optional[int]:
    """Linear clamp of `raw` through NORMALIZERS[name]; None passes through."""
    if raw is None:
        return None
    lo, hi = NORMALIZERS[name]
    try:
        x = float(raw)
    except (TypeError, ValueError):
        return None
    if hi == lo:
        return 100
    t = (x - lo) / (hi - lo)
    t = max(0.0, min(1.0, t))
    return int(round(100 * t))


def sub(name: str, raw, note: str = "") -> Dict:
    lo, hi = NORMALIZERS[name]
    d = {"raw": raw, "score": normalize(name, raw),
         "map": "lin(%s→0, %s→100)" % (_fmt(lo), _fmt(hi))}
    if note:
        d["note"] = note
    return d


def _fmt(x: float) -> str:
    return ("%d" % x) if float(x).is_integer() else ("%g" % x)


def axis(subs: Dict[str, Dict]) -> Dict:
    """Aggregate sub-scores into an axis. `score` is null unless every
    sub-score has a score; `missing` names the gaps."""
    missing = [k for k, v in subs.items() if v.get("score") is None]
    if missing or not subs:
        return {"score": None, "missing": missing, "sub": subs}
    vals = [v["score"] for v in subs.values()]
    return {"score": int(round(sum(vals) / len(vals))), "missing": [], "sub": subs}


# ── Samplers and statistics ───────────────────────────────────────────────
def seeded_sample(items: Sequence, k: int, seed: int = SEED, salt: str = "") -> List:
    rng = random.Random("%d:%s" % (seed, salt))
    items = list(items)
    if k >= len(items):
        return items
    return sorted(rng.sample(items, k))


def stratified_sample(items: Sequence[str], key, k: int, seed: int = SEED,
                      salt: str = "") -> List[str]:
    """Proportional stratified sample by `key(item)`; each stratum gets at
    least one pick when k allows."""
    strata: Dict[str, List[str]] = {}
    for it in items:
        strata.setdefault(key(it), []).append(it)
    total = len(items)
    if k >= total:
        return sorted(items)
    picks: List[str] = []
    rng = random.Random("%d:%s" % (seed, salt))
    # largest-remainder allocation
    alloc = {}
    rema = []
    for s, members in strata.items():
        exact = k * len(members) / total
        alloc[s] = int(exact)
        rema.append((exact - int(exact), s))
    left = k - sum(alloc.values())
    for _, s in sorted(rema, reverse=True)[:left]:
        alloc[s] += 1
    for s, members in sorted(strata.items()):
        n = min(alloc[s], len(members))
        if n:
            picks.extend(sorted(rng.sample(members, n)))
    return sorted(picks)


def _ranks(xs: Sequence[float]) -> List[float]:
    order = sorted(range(len(xs)), key=lambda i: xs[i])
    ranks = [0.0] * len(xs)
    i = 0
    while i < len(order):
        j = i
        while j + 1 < len(order) and xs[order[j + 1]] == xs[order[i]]:
            j += 1
        r = (i + j) / 2.0 + 1.0
        for t in range(i, j + 1):
            ranks[order[t]] = r
        i = j + 1
    return ranks


def spearman(xs: Sequence[float], ys: Sequence[float]) -> Optional[float]:
    pairs = [(x, y) for x, y in zip(xs, ys) if x is not None and y is not None]
    if len(pairs) < 4:
        return None
    rx = _ranks([p[0] for p in pairs])
    ry = _ranks([p[1] for p in pairs])
    mx = sum(rx) / len(rx)
    my = sum(ry) / len(ry)
    num = sum((a - mx) * (b - my) for a, b in zip(rx, ry))
    den = math.sqrt(sum((a - mx) ** 2 for a in rx) * sum((b - my) ** 2 for b in ry))
    if den == 0:
        return None
    return round(num / den, 3)


def mad(xs: Sequence[float]) -> Optional[float]:
    xs = [x for x in xs if x is not None]
    if not xs:
        return None
    m = sum(xs) / len(xs)
    return round(sum(abs(x - m) for x in xs) / len(xs), 2)


# ── Loading hyphenated scripts ────────────────────────────────────────────
_LOADED: Dict[str, object] = {}


def load_script(basename: str):
    """Import `scripts/<basename>.py` even when the name carries a hyphen
    (precedent: scripts/effort-rot.py loading attempt-log.py)."""
    if basename in _LOADED:
        return _LOADED[basename]
    path = SCRIPTS / (basename + ".py")
    spec = importlib.util.spec_from_file_location("_lei_" + basename.replace("-", "_"), str(path))
    mod = importlib.util.module_from_spec(spec)
    sys.path.insert(0, str(SCRIPTS))
    spec.loader.exec_module(mod)  # type: ignore[union-attr]
    _LOADED[basename] = mod
    return mod


# ── Schema ────────────────────────────────────────────────────────────────
def validate_mechanical_item(item: Dict) -> List[str]:
    """Structural check of one item's mechanical block. Returns reasons."""
    reasons = []
    mech = item.get("mechanical")
    if not isinstance(mech, dict):
        return ["mechanical block missing"]
    for ax in AXES:
        a = mech.get(ax)
        if not isinstance(a, dict) or "score" not in a or "sub" not in a:
            reasons.append("axis %s malformed" % ax)
            continue
        for name, s in a["sub"].items():
            if not isinstance(s, dict) or "raw" not in s or "score" not in s or "map" not in s:
                reasons.append("sub-score %s.%s lacks raw/score/map" % (ax, name))
            if name not in NORMALIZERS:
                reasons.append("sub-score %s.%s has no declared normalizer" % (ax, name))
    return reasons


def validate_judged_item(j: Dict) -> List[str]:
    reasons = []
    if not isinstance(j, dict):
        return ["judged block missing"]
    if j.get("status") == "UNCHECKABLE":
        if not j.get("blocker"):
            reasons.append("UNCHECKABLE without a blocker")
        return reasons
    for ax in AXES:
        a = j.get(ax)
        if not isinstance(a, dict) or not isinstance(a.get("score"), int):
            reasons.append("judged axis %s missing integer score" % ax)
            continue
        if not (0 <= a["score"] <= 100):
            reasons.append("judged axis %s out of range" % ax)
        for name, s in (a.get("sub") or {}).items():
            if not isinstance(s, dict) or not isinstance(s.get("score"), int) or not s.get("why"):
                reasons.append("judged sub %s.%s lacks score/why" % (ax, name))
    if not j.get("persona"):
        reasons.append("persona missing")
    return reasons


def content_hash(obj, drop_keys: Iterable[str] = ("generated", "content_sha1")) -> str:
    def scrub(o):
        if isinstance(o, dict):
            return {k: scrub(v) for k, v in o.items() if k not in drop_keys}
        if isinstance(o, list):
            return [scrub(v) for v in o]
        return o
    s = json.dumps(scrub(obj), sort_keys=True, separators=(",", ":"))
    return hashlib.sha1(s.encode("utf-8")).hexdigest()


# ── Mutation table (the self-test proves each certified verdict flips) ────
# Each entry: name → (apply(module) -> undo callable, description). The
# self-test in lei-audit.py applies the mutation, re-runs the fixture, and
# FAILS if the verdict the mutation targets does NOT flip (pexp-861-01: a
# fixture that never fails when its code is removed certifies nothing).
def _mutate_drop_session_pattern():
    saved = INSIDER_PATTERNS["session_id"]
    INSIDER_PATTERNS["session_id"] = re.compile(r"(?!x)x")  # matches nothing

    def undo():
        INSIDER_PATTERNS["session_id"] = saved
    return undo


def _mutate_breaks_floor_zero():
    plg = load_script("plg_lib")
    saved = plg.BREAKS_FLOOR
    plg.BREAKS_FLOOR = 0

    def undo():
        plg.BREAKS_FLOOR = saved
    return undo


def _mutate_principle_caption_blind():
    svg = load_script("smoke-session-svg")
    saved = svg.check_principle_caption
    svg.check_principle_caption = lambda *a, **k: []

    def undo():
        svg.check_principle_caption = saved
    return undo


def _mutate_moduledoc_blind():
    saved = globals()["lean_prose_regions"]

    def blind(text):
        r = saved(text)
        r["first_exposition_line"] = 1
        return r
    globals()["lean_prose_regions"] = blind

    def undo():
        globals()["lean_prose_regions"] = saved
    return undo


MUTANTS = {
    "insider_density": (_mutate_drop_session_pattern,
                        "drop the s### alternative → bad.lean insider density must collapse"),
    "plg_valid": (_mutate_breaks_floor_zero,
                  "BREAKS_FLOOR=0 → bad-journal.md low-confidence PLG must flip to valid"),
    "principle_caption": (_mutate_principle_caption_blind,
                          "stub check_principle_caption → bad.svg caption verdict must flip"),
    "exposition_line": (_mutate_moduledoc_blind,
                        "blind the exposition finder → bad.lean exposition_line must flip to top"),
}


if __name__ == "__main__":
    # tiny smoke: exercise the tokenizer and the state machine on this file
    me = Path(__file__).read_text()
    print(json.dumps(insider_tokens(me)["by_kind"]))
    r = lean_prose_regions("/-! # T -/\n/-- doc s888 -/\ntheorem x : True := trivial -- s889\n")
    print(r["first_moduledoc_line"], len(r["docstring"]), r["linecomment"].strip())
