#!/usr/bin/env python3
"""plg-confidence-metric.py — aggregate Plain-Language Gloss confidence.

Every PLG carries a self-rated confidence 0-100 of how faithfully its analogy
preserves the real structure (docs/PLAIN-LANGUAGE-PROTOCOL.md). This script
rolls those numbers up across all four surfaces — heartbeats, node narratives
(generated + hand-authored Lean /- PLAIN -/), and session journals — into one
distribution: count, mean, median, and the band histogram (faithful / good /
lossy / mnemonic). The point is to make the honesty primitive *visible and
trended*: weak analogies are not hidden, they show up as mass in the low bands.

A low mean is not a failure — it is an honest signal that the project's ideas
are, on average, hard to analogize faithfully. The metric measures disclosure,
not analogy quality.

Outputs `.plg-confidence.json` (rides the dashboard sync) by default.

Usage:
  python3 scripts/plg-confidence-metric.py            # write .plg-confidence.json
  python3 scripts/plg-confidence-metric.py --local    # print JSON, no write
  python3 scripts/plg-confidence-metric.py --summary   # one line (briefing/integrity)
"""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(Path(__file__).resolve().parent))
import plg_lib  # noqa: E402

HEARTBEATS_JSON = ROOT / "heartbeats.json"
NARRATIVES_DB = ROOT / ".narratives-db"
REFERENCES_DB = ROOT / ".references-db"
JOURNAL_DIR = ROOT / "JOURNAL"
OUT = ROOT / ".plg-confidence.json"


def _confidences_heartbeats():
    out = []
    if not HEARTBEATS_JSON.exists():
        return out
    try:
        data = json.loads(HEARTBEATS_JSON.read_text())
    except Exception:
        return out
    entries = data.get("entries") or data.get("heartbeats") or (data if isinstance(data, list) else [])
    for e in entries:
        plg = e.get("plg") if isinstance(e, dict) else None
        if plg and plg.get("confidence") is not None:
            out.append(int(plg["confidence"]))
    return out


def _confidences_narratives():
    out = []
    if NARRATIVES_DB.exists():
        try:
            files = json.loads(NARRATIVES_DB.read_text()).get("files", {})
            for e in files.values():
                if isinstance(e, dict) and e.get("plain_confidence") is not None:
                    out.append(int(e["plain_confidence"]))
        except Exception:
            pass
    return out


def _confidences_references():
    out = []
    if REFERENCES_DB.exists():
        try:
            files = json.loads(REFERENCES_DB.read_text()).get("files", {})
            for e in files.values():
                p = e.get("plain") if isinstance(e, dict) else None
                if isinstance(p, dict) and p.get("confidence") is not None:
                    out.append(int(p["confidence"]))
        except Exception:
            pass
    return out


_SECTION_RE = re.compile(r"(?ims)^##\s+In plain language\s*$(.*?)(?=^##\s|\Z)")


def _confidences_journals():
    out = []
    if not JOURNAL_DIR.exists():
        return out
    for j in JOURNAL_DIR.glob("session-*.md"):
        try:
            txt = j.read_text(errors="replace")
        except Exception:
            continue
        m = _SECTION_RE.search(txt)
        if not m:
            continue
        plg = plg_lib.parse_journal_plg(m.group(1))
        if plg.get("confidence") is not None:
            out.append(int(plg["confidence"]))
    return out


def _bands(vals):
    hist = {b[2]: 0 for b in plg_lib.CONFIDENCE_BANDS}
    for v in vals:
        hist[plg_lib.band_for(v)["key"]] += 1
    return hist


def compute():
    by_surface = {
        "heartbeats": _confidences_heartbeats(),
        "narratives": _confidences_narratives(),
        "lean_plain": _confidences_references(),
        "journals": _confidences_journals(),
    }
    allv = [v for vs in by_surface.values() for v in vs]
    allv_sorted = sorted(allv)
    n = len(allv)
    mean = round(sum(allv) / n, 1) if n else None
    median = allv_sorted[n // 2] if n else None
    return {
        "count": n,
        "mean": mean,
        "median": median,
        "bands": _bands(allv),
        "by_surface": {k: {"count": len(v),
                           "mean": round(sum(v) / len(v), 1) if v else None}
                       for k, v in by_surface.items()},
    }


def main(argv):
    metric = compute()
    if "--summary" in argv:
        if not metric["count"]:
            print("  PLG confidence: no glosses rated yet (backfill pending)")
            return 0
        b = metric["bands"]
        print(f"  PLG confidence: mean {metric['mean']}/100 across {metric['count']} "
              f"analogies (faithful {b['faithful']} · good {b['good']} · "
              f"lossy {b['lossy']} · mnemonic {b['mnemonic']})")
        return 0
    if "--local" in argv:
        json.dump(metric, sys.stdout, indent=2)
        print()
        return 0
    tmp = OUT.with_suffix(".json.tmp")
    tmp.write_text(json.dumps(metric, indent=2))
    tmp.replace(OUT)
    print(f"  wrote {OUT.name}: {metric['count']} analogies, "
          f"mean {metric['mean']}/100")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
