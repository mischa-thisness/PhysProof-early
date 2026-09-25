#!/usr/bin/env python3
"""
trust-factor.py — Per-DECLARATION composite trust score (0-100).

DISTINCT from compute-trust-weighted.py: that script produces ONE
project-level trust-weighted aggregate from bucket counts. This script
scores EVERY declaration tracked in `.sorry-db` individually, joining
every honesty signal the project produces into a single decomposable
number per declaration, written to `.trust-factors.json` (previous run
rotated to `.trust-factors.prev.json`, with a delta block).

Model
-----
MULTIPLICATIVE penalty model — a single fraud signal must not be
averaged away by many clean signals:

    score = min(100, base × Π(penalty factors) + bonus)

Base by proof_kind (status 'done'):
    genuine            100
    specified           30
    axiom_discharged   100 × level-weight of the discharged axiom
                       (compute-trust-weighted's table; unknown level
                       defaults to the L4 weight 0.40)
    vacuous              0
    warrant_empty        0   (s888 D3a: closure carries a kernel-refuted axiom)
    inhabitation_only    0   (s888 D3b: constant witness, unfalsifiable statement)
Base by status (not done): open / ready / blocked / stuck / permanent
    / in_progress → 0. Entries with proof_kind 'stale' (provenance says
    the declaration no longer exists) are EXCLUDED from scoring and
    counted in stats.excluded_stale.

Multiplicative penalty factors (each recorded with evidence):
    × min level-weight over axioms-in-closure   (floor 0.15; closure is
      REUSED from .axiom-stratification.json trust_scores — node-level
      granularity, see false-positive profile; closure_source recorded
      as exact | approx | none)
    × 0.5  contagion-poisoned (.contagion-db chain direct users)
    × 0.6  proof body contains `native_decide` (grep of the Lean tree)
    × 0.7  unused-hypothesis-flagged (.unused-hypothesis-report.json)
    × 0.2  degenerate-witness mode-b flagged (.degenerate-witness-report.json)
    × 0.0  refused-escape violation (.refused-escapes.json)
    × 0.8  name-claim NUMERIC-INTERVAL finding (.name-claim-report.json)
    × 0.9  witness-depth declared-grade flag (.witness-depth-report.json
           pair conditionals + orphan specified)

Bounded additive bonus (score capped at 100):
    +5  Validation-anchored (file under PhysProof/Validation/)
    +5  stable ≥ 20 sessions (last successful attempt ≥ 20 sessions ago)

Every factor is recorded per-declaration as
    {base, base_reason, factors: [{name, value, evidence}], bonus, score}
so the score decomposes exactly — an undecomposable score would itself
be an overclaim.

False-positive / overclaim profile (READ BEFORE TRUSTING A LOW SCORE)
---------------------------------------------------------------------
This detector aggregates other detectors; it inherits their profiles
and adds four of its own:

1. CLOSURE IS NODE-GRANULAR. `.axiom-stratification.json` records
   axioms-in-closure per dashboard NODE (file-level), not per
   declaration. A genuine declaration is penalized by the weakest axiom
   anywhere in its node's closure even if its own proof never touches
   that axiom. closure_source 'exact' means "exactly one node matched
   the file", never "per-declaration closure". This factor
   OVER-penalizes; it never under-penalizes.
2. native_decide ATTRIBUTION IS POSITIONAL. A `native_decide` token is
   attributed to the nearest preceding declaration header in the same
   file. Occurrences inside `where` clauses, mutual blocks, or string
   literals can attribute to the wrong declaration. Block and line
   comments ARE stripped first.
3. NAME MATCHING IS BY BARE DECLARATION NAME. Two declarations sharing
   a name across namespaces merge their penalty evidence (rare in this
   repo; recorded evidence lets a reader disambiguate).
4. UNUSED-HYPOTHESIS FINDINGS INCLUDE ALL CONFIDENCE TIERS. The 0.7
   factor applies to medium/low-confidence findings too; the finding's
   confidence is recorded in the factor evidence.

A LOW score is therefore a prompt to read the recorded evidence, not a
verdict. A HIGH score claims only "no tracked honesty signal fired".

Inputs (all optional; each absence is recorded in `inputs_absent` and
scoring degrades gracefully):
    .sorry-db                          (proof_kind, status, attempt_history)
    .axiom-discharge-report.json       (which axiom a theorem discharges)
    .axiom-stratification.json         (axiom→level, per-node closures — REUSED)
    .conditional-form-report.json      (cross-check only; recorded as evidence)
    .exfalso-vacuous-report.json       (cross-check only; recorded as evidence)
    .witness-depth-report.json         (declared-grade flags)
    .contagion-db                      (poisoned declarations)
    .unused-hypothesis-report.json
    .degenerate-witness-report.json    (may not exist yet)
    .refused-escapes.json              (may not exist yet)
    .name-claim-report.json            (may not exist yet)
    PhysProof/**/*.lean                (native_decide grep)
    .session-number                    (stability bonus)

Output: .trust-factors.json
    {generated, schema: 1, weights, inputs_absent, declarations: [...],
     stats: {decile_histogram, mean, median, count_below_50,
             ten_lowest, excluded_stale, count}, delta_vs_prev,
     methodology}

Usage:
    python3 scripts/trust-factor.py                # full report + rotate prev
    python3 scripts/trust-factor.py --summary      # stats block only
    python3 scripts/trust-factor.py --json         # report JSON to stdout
    python3 scripts/trust-factor.py --gate         # exit 1 if any done decl <50,
                                                   # exit 2 if nothing scanned
    # Testability overrides (corpus mode — reads AND writes in --reports-dir):
    python3 scripts/trust-factor.py \
        --reports-dir tests/honesty-fraud-corpus/trust-factor-fixture \
        --sorry-db tests/honesty-fraud-corpus/trust-factor-fixture/sorry-db.json \
        --root tests/honesty-fraud-corpus/trust-factor-fixture \
        --out /tmp/trust-factors.json --summary

Exit codes: 0 clean / 1 findings when --gate / 2 fail-closed empty scan
(with --gate). Never raises: any unexpected exception is caught, printed
to stderr, and the script exits 0 (2 under --gate — fail closed).
"""

import argparse
import json
import os
import re
import shutil
import statistics
import sys
from datetime import datetime, timezone
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
try:
    from _lean_decl_re import DECL_RE  # noqa: E402
except Exception:  # pragma: no cover — degraded mode, native_decide grep off
    DECL_RE = None

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SCHEMA_VERSION = 1

# ---------------------------------------------------------------------------
# Weight tables (level weights mirror compute-trust-weighted.py — keep synced)
# ---------------------------------------------------------------------------
LEVEL_WEIGHTS = {0: 1.00, 1: 1.00, 2: 0.85, 3: 0.60, 4: 0.40, 5: 0.15}
LEVEL_WEIGHT_DEFAULT = 0.40   # unknown axiom level → L4 default
CLOSURE_FLOOR = 0.15

BASE_BY_KIND = {
    "genuine": 100.0,
    "specified": 30.0,
    "vacuous": 0.0,
    # s888 D3 (prop-2026-08-26-001): both new buckets score 0 — a void
    # warrant (kernel-refuted axiom in closure) and an inhabitation-only
    # close (constant witness, unfalsifiable statement) carry no trust,
    # exactly like vacuous. Explicit entries, not the unrecognized→0
    # fallback, so the reason string names the verdict.
    "warrant_empty": 0.0,
    "inhabitation_only": 0.0,
    # 2026-09-07 bucket (classify-proof-kind.py, read off the kernel census):
    # `sorryAx` in the transitive closure, so the declaration is unfinished
    # however clean its own body. Scored 0 like the others, but named: until
    # s911 it fell through to the unrecognized→0 fallback, and the s911
    # briefing narrative read that label as the scorer not knowing what the
    # declarations were.
    "sorry_transitive": 0.0,
    # axiom_discharged handled dynamically: 100 × level-weight
}

PENALTIES = {
    "contagion_poisoned": 0.5,
    "native_decide": 0.6,
    "unused_hypothesis": 0.7,
    "degenerate_witness_mode_b": 0.2,
    "refused_escape_violation": 0.0,
    "name_claim_numeric_interval": 0.8,
    "witness_depth_declared_grade": 0.9,
}

BONUSES = {
    "validation_anchored": 5.0,
    "stable_20_sessions": 5.0,
}
STABILITY_SESSIONS = 20


def load_json(path, default=None):
    """Load JSON; return default on any failure (missing, unreadable, bad)."""
    try:
        with open(path, "r", encoding="utf-8") as fh:
            return json.load(fh)
    except Exception:
        return default


def strip_comments(s):
    """Strip Lean block (/- -/) and line (--) comments (nesting-aware)."""
    out = []
    depth = 0
    i = 0
    while i < len(s):
        if s[i:i + 2] == "/-":
            depth += 1
            i += 2
            continue
        if depth > 0 and s[i:i + 2] == "-/":
            depth -= 1
            i += 2
            continue
        if depth == 0:
            out.append(s[i])
        else:
            out.append("\n" if s[i] == "\n" else " ")
        i += 1
    return re.sub(r"--.*$", "", "".join(out), flags=re.MULTILINE)


def scan_native_decide(root):
    """Return {decl_name: 'file:line'} for declarations whose body region
    contains `native_decide`. Positional attribution (see FP profile #2)."""
    hits = {}
    if DECL_RE is None or not root or not os.path.isdir(root):
        return hits
    for dirpath, _dirs, files in os.walk(root):
        for f in files:
            if not f.endswith(".lean"):
                continue
            fp = os.path.join(dirpath, f)
            try:
                with open(fp, "r", encoding="utf-8") as fh:
                    content = fh.read()
            except (OSError, UnicodeDecodeError):
                continue
            if "native_decide" not in content:
                continue
            clean = strip_comments(content)
            if "native_decide" not in clean:
                continue
            current = None
            rel = os.path.relpath(fp, root)
            for lineno, line in enumerate(clean.split("\n"), 1):
                m = DECL_RE.match(line)
                if m:
                    current = m.group("name")
                if "native_decide" in line and current:
                    hits.setdefault(current, f"{rel}:{lineno}")
    return hits


def collect_name_set(report, list_keys, name_keys=("name", "theorem"),
                     predicate=None):
    """Extract {bare_name: evidence_dict} from a report's finding lists."""
    out = {}
    if not isinstance(report, dict):
        return out
    for lk in list_keys:
        for f in report.get(lk) or []:
            if not isinstance(f, dict):
                continue
            if predicate and not predicate(f):
                continue
            name = None
            for nk in name_keys:
                if f.get(nk):
                    name = str(f[nk])
                    break
            if name:
                out[bare(name)] = f
    return out


def bare(name):
    """Bare declaration name: last dotted component of the last token."""
    return str(name).split()[-1]


def build_closure_lookup(strat, nodes):
    """file → (closure_source, min_weight, evidence).

    REUSES .axiom-stratification.json per-node trust_scores /
    axioms_in_closure (never recomputes closures). Node-granular — see
    FP profile #1.
    """
    axiom_level = {}
    for a in (strat or {}).get("axioms", []) or []:
        try:
            axiom_level[a["name"]] = a["level"]
            if "." in a["name"]:
                axiom_level.setdefault(a["name"].split(".")[-1], a["level"])
        except (KeyError, TypeError):
            continue

    node_closure = {}
    for t in (strat or {}).get("trust_scores", []) or []:
        if isinstance(t, dict) and t.get("node_id") is not None:
            node_closure[t["node_id"]] = t.get("axioms_in_closure") or []

    file_nodes = {}
    for n in nodes or []:
        if isinstance(n, dict) and n.get("file") and n.get("id") in node_closure:
            file_nodes.setdefault(n["file"], []).append(n["id"])

    lookup = {}
    for fpath, nids in file_nodes.items():
        source = "exact" if len(nids) == 1 else "approx"
        min_w, min_ax = 1.0, None
        for nid in nids:
            for ax_name in node_closure[nid]:
                lvl = axiom_level.get(ax_name)
                if lvl is None and "." in str(ax_name):
                    lvl = axiom_level.get(str(ax_name).split(".")[-1])
                if lvl is None:
                    # unresolvable closure entry (e.g. "[open sorry in X]")
                    w = CLOSURE_FLOOR
                else:
                    w = LEVEL_WEIGHTS.get(lvl, LEVEL_WEIGHT_DEFAULT)
                if w < min_w:
                    min_w, min_ax = w, str(ax_name)
        min_w = max(min_w, CLOSURE_FLOOR)
        lookup[fpath] = (source, min_w, min_ax)
    return lookup


def last_success_session(entry):
    best = None
    for a in entry.get("attempt_history") or []:
        if isinstance(a, dict) and a.get("result") == "success":
            s = a.get("session")
            if isinstance(s, int) and (best is None or s > best):
                best = s
    return best


def sparkline(hist):
    blocks = " ▁▂▃▄▅▆▇█"
    top = max(hist) if hist and max(hist) > 0 else 1
    return "".join(blocks[min(8, round(8 * h / top))] for h in hist)


def compute(args):
    reports_dir = args.reports_dir or PROJECT_DIR
    sorry_db_path = args.sorry_db or os.path.join(reports_dir, ".sorry-db")
    root = args.root or os.path.join(PROJECT_DIR, "PhysProof")
    out_path = args.out or os.path.join(reports_dir, ".trust-factors.json")
    prev_path = os.path.splitext(out_path)[0] + ".prev.json"

    def rp(name):
        return os.path.join(reports_dir, name)

    inputs_absent = []

    def load_report(fname, default):
        d = load_json(rp(fname))
        if d is None:
            inputs_absent.append(fname)
            return default
        return d

    db = load_json(sorry_db_path)
    if db is None:
        inputs_absent.append(os.path.basename(sorry_db_path))
        db = {}
    entries = db.get("sorrys") or []
    nodes = db.get("nodes") or []

    strat = load_report(".axiom-stratification.json", {})
    discharge = load_report(".axiom-discharge-report.json", {})
    conditional = load_report(".conditional-form-report.json", {})
    exfalso = load_report(".exfalso-vacuous-report.json", {})
    witness = load_report(".witness-depth-report.json", {})
    contagion = load_report(".contagion-db", {})
    unused = load_report(".unused-hypothesis-report.json", {})
    degenerate = load_report(".degenerate-witness-report.json", {})
    refused = load_report(".refused-escapes.json", {})
    nameclaim = load_report(".name-claim-report.json", {})

    session_now = args.session
    if session_now is None:
        for cand in (rp(".session-number"),
                     os.path.join(PROJECT_DIR, ".session-number")):
            try:
                session_now = int(open(cand).read().strip())
                break
            except Exception:
                continue
    if session_now is None:
        inputs_absent.append(".session-number")

    # --- axiom name → level (for discharged base) ---
    axiom_level = {}
    for a in strat.get("axioms", []) or []:
        try:
            axiom_level[a["name"]] = a["level"]
            if "." in a["name"]:
                axiom_level.setdefault(a["name"].split(".")[-1], a["level"])
        except (KeyError, TypeError):
            continue

    # --- per-signal name sets ---
    discharged_axiom = {}   # theorem → axiom name
    for f in discharge.get("findings") or []:
        if isinstance(f, dict) and f.get("theorem"):
            discharged_axiom[bare(f["theorem"])] = f.get("axiom", "")

    poisoned = {}
    for ch in contagion.get("chains") or []:
        if not isinstance(ch, dict):
            continue
        for user in ch.get("direct_user_names") or []:
            poisoned[bare(user)] = ch.get("name", "?")

    unused_flag = collect_name_set(unused, ["findings"])
    degen_flag = collect_name_set(
        degenerate, ["findings", "violations"],
        predicate=lambda f: (str(f.get("mode", "")).lower().replace("_", "-")
                             in ("b", "mode-b"))
        or f.get("mode_b") is True)
    refused_flag = collect_name_set(
        refused, ["violations", "findings"],
        predicate=lambda f: ("violations" in (refused or {})
                             or f.get("violation") is True
                             or str(f.get("status", "")).lower() == "violation"))
    nameclaim_flag = collect_name_set(
        nameclaim, ["findings"],
        predicate=lambda f: "NUMERIC-INTERVAL" in
        str(f.get("classification", "") or f.get("kind", "")).upper())
    conditional_names = collect_name_set(conditional,
                                         ["conditional_form", "tautological"])
    exfalso_names = collect_name_set(exfalso, ["findings"])

    witness_flag = {}
    for p in witness.get("pairs") or []:
        c = (p or {}).get("conditional") or {}
        if c.get("name"):
            witness_flag[bare(c["name"])] = p.get("pair_name", c["name"])
    for o in witness.get("orphan_specified") or []:
        if isinstance(o, dict) and o.get("conditional_name"):
            witness_flag[bare(o["conditional_name"])] = "orphan-specified"

    native_hits = scan_native_decide(root)
    closure_lookup = build_closure_lookup(strat, nodes)

    # --- score every declaration ---
    declarations = []
    excluded_stale = 0
    for e in entries:
        if not isinstance(e, dict):
            continue
        name = bare(e.get("decl_name") or e.get("name") or "")
        if not name:
            continue
        kind = e.get("proof_kind")
        status = e.get("status", "")
        if kind == "stale":
            excluded_stale += 1
            continue

        factors = []
        bonus_parts = []

        # -- base --
        if status != "done":
            base = 0.0
            base_reason = f"status={status or 'unknown'}"
        elif kind == "axiom_discharged":
            ax = discharged_axiom.get(name, "")
            lvl = axiom_level.get(ax)
            if lvl is None and "." in ax:
                lvl = axiom_level.get(ax.split(".")[-1])
            w = (LEVEL_WEIGHTS.get(lvl, LEVEL_WEIGHT_DEFAULT)
                 if lvl is not None else LEVEL_WEIGHT_DEFAULT)
            base = 100.0 * w
            base_reason = (f"axiom_discharged→{ax or '?'}"
                           f"@L{lvl if lvl is not None else '?'}")
        elif kind in BASE_BY_KIND:
            base = BASE_BY_KIND[kind]
            base_reason = f"proof_kind={kind}"
        else:
            base = 0.0
            base_reason = f"proof_kind={kind or 'unknown'} (unrecognized→0)"

        # -- closure factor (always recorded when a node closure exists) --
        cl = closure_lookup.get(e.get("file", ""))
        if cl:
            source, w, worst = cl
            factors.append({
                "name": "axiom_closure_min_level",
                "value": w,
                "evidence": (f"closure_source={source}; weakest axiom in "
                             f"node closure: {worst or '(none — clean)'}"),
            })
        else:
            factors.append({
                "name": "axiom_closure_min_level",
                "value": 1.0,
                "evidence": "closure_source=none; no stratified node for file",
            })

        def flag(fname, table, ev_fmt):
            if name in table:
                factors.append({
                    "name": fname,
                    "value": PENALTIES[fname],
                    "evidence": ev_fmt(table[name]),
                })

        flag("contagion_poisoned", poisoned,
             lambda v: f"poisoned via sorry-def '{v}' (.contagion-db)")
        if name in native_hits:
            factors.append({
                "name": "native_decide",
                "value": PENALTIES["native_decide"],
                "evidence": f"native_decide at {native_hits[name]}",
            })
        flag("unused_hypothesis", unused_flag,
             lambda v: (f"unused: {', '.join(v.get('unused') or [])} "
                        f"(confidence={v.get('confidence', '?')})"))
        flag("degenerate_witness_mode_b", degen_flag,
             lambda v: f"mode-b degenerate witness: {v.get('detail', v)}")
        flag("refused_escape_violation", refused_flag,
             lambda v: f"refused-escape violation: {v.get('reason', v)}")
        flag("name_claim_numeric_interval", nameclaim_flag,
             lambda v: f"name-claim: {v.get('classification', 'NUMERIC-INTERVAL')}")
        flag("witness_depth_declared_grade", witness_flag,
             lambda v: f"proved at declared witness grade (pair: {v})")

        # -- bonuses --
        fpath = e.get("file", "") or ""
        if status == "done" and fpath.startswith("PhysProof/Validation/"):
            bonus_parts.append(("validation_anchored",
                                BONUSES["validation_anchored"]))
        if status == "done" and session_now is not None:
            ls = last_success_session(e)
            if ls is not None and session_now - ls >= STABILITY_SESSIONS:
                bonus_parts.append(("stable_20_sessions",
                                    BONUSES["stable_20_sessions"]))

        product = 1.0
        for f in factors:
            product *= f["value"]
        bonus = sum(b for _n, b in bonus_parts)
        score = min(100.0, max(0.0, base * product + bonus))
        score = round(score, 1)

        # dominant factor: smallest multiplier vs. base deficit
        candidates = [(f["value"], f["name"]) for f in factors
                      if f["value"] < 1.0]
        if base < 100.0:
            candidates.append((base / 100.0, f"base({base_reason})"))
        dominant = min(candidates)[1] if candidates else "none"

        cross = []
        if name in conditional_names:
            cross.append("conditional-form")
        if name in exfalso_names:
            cross.append("exfalso-vacuous")

        declarations.append({
            "name": name,
            "file": fpath,
            "status": status,
            "proof_kind": kind,
            "base": base,
            "base_reason": base_reason,
            "factors": factors,
            "bonus": [{"name": n, "value": v} for n, v in bonus_parts],
            "score": score,
            "dominant_factor": dominant,
            "cross_reports": cross,
        })

    # --- stats ---
    scores = [d["score"] for d in declarations]
    done_decls = sorted((d for d in declarations if d["status"] == "done"),
                        key=lambda d: (d["score"], d["name"]))
    hist = [0] * 10
    for s in scores:
        hist[min(9, int(s // 10))] += 1
    stats = {
        "count": len(scores),
        "excluded_stale": excluded_stale,
        "decile_histogram": hist,
        "decile_sparkline": sparkline(hist),
        "mean": round(statistics.fmean(scores), 2) if scores else 0.0,
        "median": round(statistics.median(scores), 2) if scores else 0.0,
        "count_below_50": sum(1 for s in scores if s < 50),
        "done_count_below_50": sum(1 for d in done_decls if d["score"] < 50),
        "ten_lowest": [
            {"name": d["name"], "score": d["score"],
             "dominant_factor": d["dominant_factor"]}
            for d in done_decls[:10]
        ],
    }

    # --- prev rotation + delta ---
    delta = None
    prev = load_json(out_path)
    if prev is not None:
        try:
            shutil.copyfile(out_path, prev_path)
        except OSError:
            pass
        prev_scores = {f"{d.get('name')}|{d.get('file', '')}": d.get("score", 0.0)
                       for d in prev.get("declarations", [])
                       if isinstance(d, dict)}
        now_scores = {f"{d['name']}|{d['file']}": d["score"]
                      for d in declarations}
        movers = sorted(
            ((n, prev_scores[n], s) for n, s in now_scores.items()
             if n in prev_scores and abs(s - prev_scores[n]) > 1e-9),
            key=lambda t: -abs(t[2] - t[1]))
        delta = {
            "prev_generated": prev.get("generated"),
            "prev_mean": (prev.get("stats") or {}).get("mean"),
            "mean_delta": round(
                stats["mean"] - ((prev.get("stats") or {}).get("mean") or 0.0), 2),
            "changed": len(movers),
            "new_declarations": sorted(set(now_scores) - set(prev_scores))[:20],
            "removed_declarations": sorted(set(prev_scores) - set(now_scores))[:20],
            "top_movers": [
                {"name": n, "prev": p, "now": s, "delta": round(s - p, 1)}
                for n, p, s in movers[:5]
            ],
        }

    report = {
        "generated": datetime.now(timezone.utc).isoformat(),
        "schema": SCHEMA_VERSION,
        "weights": {
            "base_by_kind": BASE_BY_KIND,
            "axiom_level_weights": LEVEL_WEIGHTS,
            "axiom_level_weight_default": LEVEL_WEIGHT_DEFAULT,
            "closure_floor": CLOSURE_FLOOR,
            "penalties": PENALTIES,
            "bonuses": BONUSES,
            "stability_sessions": STABILITY_SESSIONS,
        },
        "inputs_absent": inputs_absent,
        "declarations": declarations,
        "stats": stats,
        "delta_vs_prev": delta,
        "methodology": (
            "Per-declaration composite trust: score = min(100, base × "
            "Π(penalty factors) + bonus). Multiplicative so a single fraud "
            "signal cannot be averaged away. Base from proof_kind "
            "(axiom_discharged scaled by the discharged axiom's "
            "stratification-level weight); penalties from the honesty "
            "detector reports; closure factor REUSES "
            ".axiom-stratification.json per-node closures (node-granular — "
            "over-penalizes, never under-penalizes; closure_source records "
            "exact/approx/none). Bonuses are additive, bounded, and capped "
            "at 100. Stale-provenance entries are excluded. Every score "
            "decomposes into the recorded {base, factors, bonus}. See the "
            "module docstring's false-positive profile before trusting any "
            "single low score."
        ),
    }

    try:
        with open(out_path, "w", encoding="utf-8") as fh:
            json.dump(report, fh, indent=2)
    except OSError as exc:
        print(f"WARN: could not write {out_path}: {exc}", file=sys.stderr)

    return report, out_path


def print_summary(report, out_path):
    st = report["stats"]
    print("TRUST-FACTOR SUMMARY")
    print(f"  declarations scored : {st['count']} "
          f"(+{st['excluded_stale']} stale excluded)")
    print(f"  mean / median       : {st['mean']} / {st['median']}")
    print(f"  below 50            : {st['count_below_50']} "
          f"(done-only: {st['done_count_below_50']})")
    print(f"  decile histogram    : {st['decile_histogram']}  "
          f"[{st['decile_sparkline']}]")
    if report.get("inputs_absent"):
        print(f"  inputs absent       : {', '.join(report['inputs_absent'])}")
    d = report.get("delta_vs_prev")
    if d:
        print(f"  delta vs prev       : mean {d['mean_delta']:+}; "
              f"{d['changed']} changed, {len(d['new_declarations'])} new, "
              f"{len(d['removed_declarations'])} removed")
    print("  ten lowest (done):")
    for t in st["ten_lowest"]:
        print(f"    {t['score']:6.1f}  {t['name']}  ← {t['dominant_factor']}")
    print(f"  report: {os.path.relpath(out_path, PROJECT_DIR)}")


def main():
    ap = argparse.ArgumentParser(
        description="Per-declaration composite trust score (0-100).")
    ap.add_argument("--summary", action="store_true",
                    help="Print the stats block only.")
    ap.add_argument("--json", action="store_true",
                    help="Print the full report JSON to stdout.")
    ap.add_argument("--gate", action="store_true",
                    help="Exit 1 when any done declaration scores <50; "
                         "exit 2 (fail closed) when nothing was scanned.")
    ap.add_argument("--reports-dir", default=None,
                    help="Directory containing the detector reports "
                         "(default: repo root). Output is written here too.")
    ap.add_argument("--sorry-db", default=None,
                    help="Path to the sorry DB (default: <reports-dir>/.sorry-db).")
    ap.add_argument("--root", default=None,
                    help="Lean source root for the native_decide grep "
                         "(default: PhysProof/). Use for corpus mode.")
    ap.add_argument("--out", default=None,
                    help="Report output path (default: "
                         "<reports-dir>/.trust-factors.json).")
    ap.add_argument("--session", type=int, default=None,
                    help="Override current session number (testability).")
    args = ap.parse_args()

    try:
        report, out_path = compute(args)
    except Exception as exc:  # never raises — degrade loudly, exit clean
        print(f"ERROR: trust-factor computation failed: {exc}",
              file=sys.stderr)
        return 2 if args.gate else 0

    if args.json:
        print(json.dumps(report, indent=2))
    elif args.summary:
        print_summary(report, out_path)
    else:
        print_summary(report, out_path)
        print()
        print("  (full per-declaration decomposition in the report file; "
              "--json to dump)")

    if args.gate:
        if report["stats"]["count"] == 0:
            print("GATE FAIL (closed): no declarations scanned",
                  file=sys.stderr)
            return 2
        if report["stats"]["done_count_below_50"] > 0:
            return 1
    return 0


if __name__ == "__main__":
    try:
        sys.exit(main())
    except BrokenPipeError:  # e.g. `--json | head` — never raises
        try:
            sys.stdout.close()
        except Exception:
            pass
        os._exit(0)
