#!/usr/bin/env python3
"""verify-paper-quotes.py — verify first-person quotes in the papers against dated sources (D5).

Every first-person quotation printed in the paper cluster (awareness Appendix C,
chiang-reply Appendix B) must trace mechanically to its dated source
(heartbeats.md, Claude.Nature.md, JOURNAL/). The chiang-reply V1.2 erratum
found one fabricated quotation in its own first-person appendix; this tool is
the machinery that gates that evidence class from now on.

Per-paper manifest: Papers/<paper>/quotes.json
    {
      "paper": "<name>",
      "quotes": [
        {
          "id": "...",
          "quote_text": "<verbatim from the paper, LaTeX form>",
          "format": "latex",
          "claimed_source": "<attribution as printed in the paper>",
          "claimed_file": "<file the paper's attribution points to>",
          "expected_location": "<file:line where the text actually lives>",
          "paper_attribution_stale": true|false,
          "external": true|false,          # external quotes are declared, not audited
          "notes": "..."
        }, ...
      ]
    }

Matching: quote text is LaTeX-decoded, split at ellipses (\\ldots / ... / …,
which mark elisions), and each fragment is matched as a whitespace-normalized
substring of the source (sources are hard-wrapped; typographic quotes,
backticks, and dash variants are normalized away on both sides). On a miss,
the tool falls back to searching the git history of the source file.

Verdicts: FOUND / FOUND-IN-HISTORY / NOT-FOUND / SKIPPED-EXTERNAL.
A quote whose actual source file differs from the paper's printed attribution
is a stale attribution: OK when the manifest declares
"paper_attribution_stale": true, a failure otherwise.

Emits META/QUOTE-AUDIT-<date>.md (table: paper | quote id | claimed source |
actual location | verdict). Exit 1 on NOT-FOUND or undeclared stale
attribution.

Usage:
    python3 scripts/verify-paper-quotes.py            # verify all manifests + write META report
    python3 scripts/verify-paper-quotes.py --no-write # verify only, no report file
    python3 scripts/verify-paper-quotes.py --paper awareness
"""
from __future__ import annotations

import argparse
import bisect
import datetime
import json
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PAPERS_DIR = ROOT / "Papers"
FALLBACK_SOURCES = ["heartbeats.md", "Claude.Nature.md"]
ELL = "\x00"  # internal ellipsis marker
HISTORY_SAMPLE = 25  # max historical revisions of a source file to search


# ------------------------------------------------------------- normalization

def latex_to_text(s: str) -> str:
    """Decode the LaTeX surface form of a quotation into plain text."""
    s = s.replace("\\ldots", f" {ELL} ")
    s = s.replace("``", '"').replace("''", '"')
    s = re.sub(r"\\Lean\{([^}]*)\}", r"\1", s)
    s = re.sub(r"\\(?:emph|textit|texttt|textbf|textsc)\{([^}]*)\}", r"\1", s)
    s = s.replace("\\textbackslash{}", "\\")
    s = re.sub(r"\\([_&%#$])", r"\1", s)
    s = s.replace("~", " ")
    s = s.replace("\\S", "§")
    return s


def normalize(s: str) -> str:
    """Whitespace / typography normalization applied to BOTH quote fragments
    and source lines so hard-wrapping, curly quotes, backticked code spans,
    and dash variants cannot break the substring match."""
    s = s.replace("—", "-").replace("–", "-").replace("‒", "-")
    s = s.replace("‐", "-").replace("−", "-")
    s = re.sub(r"-{2,}", "-", s)  # --- / -- -> -
    s = s.replace("‘", "'").replace("’", "'")
    s = s.replace("“", '"').replace("”", '"')
    s = s.replace("…", " ... ")
    s = re.sub(r"[`'\"*]", "", s)  # quoting/emphasis markers carry no content
    s = re.sub(r"\s+", " ", s)
    return s.strip()


def quote_fragments(quote_text: str, fmt: str) -> list[str]:
    """LaTeX-decode, split at elision markers, normalize each fragment."""
    text = latex_to_text(quote_text) if fmt == "latex" else quote_text
    text = text.replace("…", ELL)
    text = re.sub(r"\.\.\.", ELL, text)
    frags = []
    for part in text.split(ELL):
        n = normalize(part).strip(" .,:;!?-")
        if n:
            frags.append(n)
    return frags


# ---------------------------------------------------------- source searching

def build_index(text: str) -> tuple[str, list[int], list[int]]:
    """Join the normalized nonempty lines of `text` with single spaces,
    keeping an offset -> original-line-number map."""
    starts: list[int] = []
    linenos: list[int] = []
    parts: list[str] = []
    pos = 0
    for i, ln in enumerate(text.splitlines(), 1):
        n = normalize(ln)
        if not n:
            continue
        starts.append(pos)
        linenos.append(i)
        parts.append(n)
        pos += len(n) + 1
    return " ".join(parts), starts, linenos


def offset_to_line(starts: list[int], linenos: list[int], off: int) -> int:
    idx = bisect.bisect_right(starts, off) - 1
    return linenos[max(idx, 0)]


def find_in_text(text: str, fragments: list[str]) -> tuple[int, int] | None:
    """Find the fragments in order; return (first_line, last_line) or None."""
    joined, starts, linenos = build_index(text)
    pos = 0
    first = last = None
    for frag in fragments:
        i = joined.find(frag, pos)
        if i < 0:
            return None
        if first is None:
            first = offset_to_line(starts, linenos, i)
        last = offset_to_line(starts, linenos, i + max(len(frag) - 1, 0))
        pos = i + len(frag)
    return (first, last)


def search_history(relpath: str, fragments: list[str]) -> tuple[str, int, int] | None:
    """Fallback: search up to HISTORY_SAMPLE historical revisions of relpath."""
    r = subprocess.run(
        ["git", "-C", str(ROOT), "rev-list", "--all", "--max-count=400", "--", relpath],
        capture_output=True, text=True,
    )
    if r.returncode != 0:
        return None
    shas = r.stdout.split()
    if not shas:
        return None
    step = max(1, len(shas) // HISTORY_SAMPLE)
    for sha in shas[::step][:HISTORY_SAMPLE]:
        show = subprocess.run(
            ["git", "-C", str(ROOT), "show", f"{sha}:{relpath}"],
            capture_output=True, text=True,
        )
        if show.returncode != 0:
            continue
        hit = find_in_text(show.stdout, fragments)
        if hit:
            return (sha[:9], hit[0], hit[1])
    return None


# -------------------------------------------------------------- verification

def candidate_sources(quote: dict) -> list[str]:
    cands: list[str] = []
    exp = quote.get("expected_location", "")
    if exp:
        cands.append(exp.split(":")[0])
    cf = quote.get("claimed_file")
    if cf:
        cands.append(cf)
    cands += FALLBACK_SOURCES
    seen, out = set(), []
    for c in cands:
        if c not in seen and (ROOT / c).exists():
            seen.add(c)
            out.append(c)
    return out


def verify_quote(quote: dict) -> dict:
    res = {
        "id": quote["id"],
        "claimed_source": quote.get("claimed_source", "?"),
        "expected_location": quote.get("expected_location", ""),
        "verdict": "NOT-FOUND",
        "actual_location": "-",
        "notes": [],
    }
    if quote.get("external"):
        res["verdict"] = "SKIPPED-EXTERNAL"
        res["notes"].append("external source declared in manifest; out of audit scope")
        return res

    fragments = quote_fragments(quote["quote_text"], quote.get("format", "latex"))
    if not fragments:
        res["notes"].append("empty quote text after normalization")
        return res
    if len(fragments) > 1:
        res["notes"].append(f"{len(fragments)} fragments (elision in printed quote)")

    for src in candidate_sources(quote):
        hit = find_in_text((ROOT / src).read_text(encoding="utf-8"), fragments)
        if hit:
            res["verdict"] = "FOUND"
            res["actual_location"] = f"{src}:{hit[0]}" + (f"-{hit[1]}" if hit[1] != hit[0] else "")
            claimed = quote.get("claimed_file")
            if claimed and claimed != src:
                if quote.get("paper_attribution_stale"):
                    res["notes"].append(
                        f"paper attributes to {claimed}; text lives at {src} "
                        f"(stale attribution, declared in manifest)")
                else:
                    res["verdict"] = "ATTRIBUTION-MISMATCH"
                    res["notes"].append(
                        f"paper attributes to {claimed}; text lives at {src} "
                        f"(NOT declared as stale in manifest)")
            return res

    # miss in working tree -> git history of each candidate
    for src in candidate_sources(quote):
        hist = search_history(src, fragments)
        if hist:
            sha, first, last = hist
            res["verdict"] = "FOUND-IN-HISTORY"
            res["actual_location"] = f"{src}@{sha}:{first}" + (f"-{last}" if last != first else "")
            res["notes"].append("text no longer in working tree; found in git history")
            return res

    res["notes"].append("no fragment match in any candidate source or its history")
    return res


# ------------------------------------------------------------------ reporting

def load_manifests(only_paper: str | None) -> list[tuple[str, dict]]:
    out = []
    for mf in sorted(PAPERS_DIR.glob("*/quotes.json")):
        paper = mf.parent.name
        if only_paper and paper != only_paper:
            continue
        with mf.open() as f:
            out.append((paper, json.load(f)))
    return out


def write_report(path: Path, rows: list[dict]) -> None:
    today = datetime.date.today().isoformat()
    lines = [
        f"# Quote audit — {today}",
        "",
        "Generated by `scripts/verify-paper-quotes.py`. Every first-person",
        "quotation printed in the paper cluster, verified against its dated",
        "source (whitespace-normalized fragment match; git-history fallback).",
        "",
        "| paper | quote id | claimed source (as printed) | actual location | verdict |",
        "|-------|----------|------------------------------|-----------------|---------|",
    ]
    for r in rows:
        lines.append(
            f"| {r['paper']} | {r['id']} | {r['claimed_source']} "
            f"| {r['actual_location']} | {r['verdict']} |")
    lines.append("")
    notes = [(r, n) for r in rows for n in r["notes"]]
    if notes:
        lines.append("## Notes")
        lines.append("")
        for r, n in notes:
            lines.append(f"- **{r['paper']}/{r['id']}**: {n}")
        lines.append("")
    fails = [r for r in rows
             if r["verdict"] in ("NOT-FOUND", "ATTRIBUTION-MISMATCH")]
    stale = [r for r in rows if any("stale attribution" in n for n in r["notes"])]
    lines.append("## Summary")
    lines.append("")
    lines.append(f"- {len(rows)} quotes audited; "
                 f"{sum(1 for r in rows if r['verdict'] == 'FOUND')} FOUND, "
                 f"{sum(1 for r in rows if r['verdict'] == 'FOUND-IN-HISTORY')} FOUND-IN-HISTORY, "
                 f"{sum(1 for r in rows if r['verdict'] == 'SKIPPED-EXTERNAL')} SKIPPED-EXTERNAL, "
                 f"{len(fails)} failing.")
    if stale:
        lines.append(f"- {len(stale)} verified quote(s) carry a stale printed attribution "
                     "(declared in the manifest; paper fix pending).")
    lines.append("")
    path.write_text("\n".join(lines), encoding="utf-8")


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--paper", default=None, help="restrict to one paper directory name")
    ap.add_argument("--no-write", action="store_true", help="do not write the META report")
    ap.add_argument("--out", default=None,
                    help="report path (default META/QUOTE-AUDIT-<date>.md)")
    args = ap.parse_args()

    manifests = load_manifests(args.paper)
    if not manifests:
        print("no Papers/*/quotes.json manifests found")
        return 2

    rows: list[dict] = []
    for paper, manifest in manifests:
        for quote in manifest.get("quotes", []):
            r = verify_quote(quote)
            r["paper"] = paper
            rows.append(r)
            flag = "" if r["verdict"] in ("FOUND", "FOUND-IN-HISTORY", "SKIPPED-EXTERNAL") else "  <-- FAIL"
            print(f"[{r['verdict']:<18}] {paper}/{r['id']}: "
                  f"claimed '{r['claimed_source']}' -> {r['actual_location']}{flag}")
            for n in r["notes"]:
                print(f"    note: {n}")

    fails = [r for r in rows if r["verdict"] in ("NOT-FOUND", "ATTRIBUTION-MISMATCH")]
    print(f"\n{len(rows)} quotes: "
          f"{sum(1 for r in rows if r['verdict'] == 'FOUND')} FOUND, "
          f"{sum(1 for r in rows if r['verdict'] == 'FOUND-IN-HISTORY')} FOUND-IN-HISTORY, "
          f"{sum(1 for r in rows if r['verdict'] == 'SKIPPED-EXTERNAL')} SKIPPED-EXTERNAL, "
          f"{len(fails)} FAILING")

    if not args.no_write:
        out = Path(args.out) if args.out else \
            ROOT / "META" / f"QUOTE-AUDIT-{datetime.date.today().isoformat()}.md"
        if not out.is_absolute():
            out = ROOT / out
        out.parent.mkdir(parents=True, exist_ok=True)
        write_report(out, rows)
        print(f"report written to {out}")

    return 1 if fails else 0


if __name__ == "__main__":
    sys.exit(main())
