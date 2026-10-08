#!/usr/bin/env python3
"""Merge the per-domain research ledgers into SYNTHESIS.md and a priority queue.

Reads every ledger-*.jsonl in this directory (one JSON object per line; a line
that does not parse is reported, never silently dropped), then writes:

  SYNTHESIS.md      — the coordinator's merged map (tables by domain), the gap
                      list, the weak-test list, unresolved citations, and the
                      ranked priority-1 queue grouped by target Validation file.
  queue-p1.json     — the machine-readable priority-1 queue (what wave 2 lands).

Run from the repo root or from this directory:
  python3 META/experimental-validation-2026-10-07/synthesize.py
"""

from __future__ import annotations

import json
import re
import sys
from collections import Counter, defaultdict
from pathlib import Path

HERE = Path(__file__).resolve().parent


def load():
    rows, bad = [], []
    for f in sorted(HERE.glob("ledger-*.jsonl")):
        dom = f.stem.replace("ledger-", "")
        for i, line in enumerate(f.read_text(encoding="utf-8").splitlines(), 1):
            line = line.strip()
            if not line:
                continue
            try:
                r = json.loads(line)
            except ValueError as e:
                bad.append((f.name, i, str(e)[:60]))
                continue
            r.setdefault("domain", dom)
            r["_ledger"] = f.name
            rows.append(r)
    return rows, bad


def exp_field(r, k, default=""):
    e = r.get("experiment") or {}
    return e.get(k, default) if isinstance(e, dict) else default


def md_escape(s):
    return str(s).replace("|", "\\|").replace("\n", " ")


def main():
    rows, bad = load()
    kinds = Counter(r.get("kind") for r in rows)
    evid = Counter(r.get("evidence") for r in rows)
    prio = Counter(r.get("priority") for r in rows)
    doms = Counter(r.get("domain") for r in rows)

    out = []
    out.append("# SYNTHESIS — experiments ↔ proofs (session 921, Claude Fable)\n")
    out.append("Merged from the per-domain ledgers in this directory; regenerate with "
               "`python3 META/experimental-validation-2026-10-07/synthesize.py`. Every row "
               "below is an agent's claim with its own evidence grade; the coordinator "
               "did not re-verify citations beyond the agents' recorded resolutions.\n")
    out.append("## Totals\n")
    out.append(f"- findings: {len(rows)} ({', '.join(f'{k}: {v}' for k, v in sorted(kinds.items(), key=lambda kv: -kv[1]))})")
    out.append(f"- evidence: {', '.join(f'{k}: {v}' for k, v in sorted(evid.items(), key=lambda kv: -kv[1]))}")
    out.append(f"- priority: {', '.join(f'P{k}: {v}' for k, v in sorted(prio.items(), key=lambda kv: str(kv[0])))}")
    out.append(f"- domains: {', '.join(f'{k}: {v}' for k, v in sorted(doms.items()))}")
    if bad:
        out.append(f"- unparsable ledger lines: {len(bad)} — " + "; ".join(f"{f}:{i} {m}" for f, i, m in bad[:10]))
    out.append("")

    # Priority-1 queue: proposed/derivable rows with resolved citations
    p1 = [r for r in rows if r.get("priority") == 1 and r.get("kind") in ("proposed", "derivable")
          and exp_field(r, "resolution") == "resolved" and r.get("evidence") in ("value-verified", "source-inspected")]
    p1_unverified = [r for r in rows if r.get("priority") == 1 and r.get("kind") in ("proposed", "derivable") and r not in p1]
    out.append("## Priority-1 queue (new nodes with a derivable bound; citations resolved)\n")
    out.append("| # | domain | experiment | value ± σ | unit | DOI | bound from | repo decl |")
    out.append("|---|---|---|---|---|---|---|---|")
    for i, r in enumerate(p1, 1):
        out.append("| {} | {} | {} | {} ± {} | {} | {} | {} | {} |".format(
            i, r.get("domain"), md_escape(exp_field(r, "display_name"))[:70],
            exp_field(r, "value"), exp_field(r, "uncertainty"), md_escape(exp_field(r, "unit")),
            md_escape(exp_field(r, "doi") or exp_field(r, "arxiv") or ""),
            md_escape(r.get("bound_derivable_from", ""))[:60], md_escape(r.get("repo_decl", ""))[:60]))
    out.append("")
    if p1_unverified:
        out.append(f"Priority-1 rows held back for unresolved or unverified citations: {len(p1_unverified)} — "
                   + "; ".join(md_escape(exp_field(r, 'display_name'))[:50] for r in p1_unverified[:12]) + "\n")

    # Coverage map by domain
    out.append("## Coverage map by domain (declaration → existing → proposed)\n")
    for dom in sorted(doms):
        drows = [r for r in rows if r.get("domain") == dom]
        out.append(f"### {dom} ({len(drows)} findings)\n")
        out.append("| kind | repo decl | theorem kind | physical claim | existing coverage | proposed experiment | evidence | P |")
        out.append("|---|---|---|---|---|---|---|---|")
        for r in drows:
            out.append("| {} | {} | {} | {} | {} | {} | {} | {} |".format(
                r.get("kind"), md_escape(r.get("repo_decl", ""))[:55], r.get("theorem_kind", ""),
                md_escape(r.get("physical_claim", ""))[:70],
                md_escape("; ".join(r.get("existing_coverage") or []))[:70],
                md_escape(exp_field(r, "display_name"))[:60] if r.get("kind") != "existing" else "",
                r.get("evidence", ""), r.get("priority", "")))
        out.append("")

    # Unresolved citations
    unres = [r for r in rows if exp_field(r, "resolution") not in ("resolved", "", None)]
    out.append("## Unresolved citations (leads, never data)\n")
    for r in unres:
        out.append(f"- {r.get('domain')}: {md_escape(exp_field(r, 'display_name'))} — {md_escape(exp_field(r, 'doi') or exp_field(r, 'reference'))} ({r.get('_ledger')})")
    if not unres:
        out.append("- none recorded")
    out.append("")

    # Things that looked wrong
    wrong = [r for r in rows if re.search(r"wrong|mismatch|could not reproduce|discrepan|suspicious", (r.get("notes") or "") + (r.get("caveat") or ""), re.I)]
    out.append("## Findings that flag something in the repo as wrong or suspicious\n")
    for r in wrong:
        out.append(f"- **{md_escape(r.get('repo_decl', ''))}** ({r.get('domain')}): {md_escape((r.get('caveat') or '') + ' ' + (r.get('notes') or ''))[:300]}")
    if not wrong:
        out.append("- none flagged")
    out.append("")

    (HERE / "SYNTHESIS.md").write_text("\n".join(out) + "\n", encoding="utf-8")
    (HERE / "queue-p1.json").write_text(json.dumps(p1, indent=1, ensure_ascii=False) + "\n", encoding="utf-8")
    print(f"findings={len(rows)} p1={len(p1)} p1_heldback={len(p1_unverified)} unresolved={len(unres)} wrong_flags={len(wrong)} bad_lines={len(bad)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
