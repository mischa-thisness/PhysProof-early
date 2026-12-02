#!/usr/bin/env python3
"""compile-report.py — Compile parallel agent outputs into a final research report.

Takes JSON outputs from parallel research agents and compiles them into a
structured markdown report suitable for the PhysProof dashboard.

Usage:
    # Compile from agent output files
    python3 scripts/compile-report.py --agent-dir /tmp/report-agents/ --annotation annotation.json

    # Compile from stdin (piped JSON)
    cat agent-outputs.json | python3 scripts/compile-report.py --annotation annotation.json

    # Output to file
    python3 scripts/compile-report.py --agent-dir /tmp/report-agents/ -o docs/reports/report-001.md

Agent output format (each agent writes a JSON file):
{
    "agent_role": "literature_search|citation_graph|context_analysis|related_work|open_problems",
    "query": "what was searched",
    "findings": [ ... ],
    "synthesis": "agent's summary",
    "key_papers": [ { "title", "authors", "year", "doi", "relevance" } ],
    "open_questions": [ ... ]
}
"""

import json
import os
import sys
import hashlib
from datetime import datetime


def load_agent_outputs(agent_dir):
    """Load all agent output JSON files from a directory."""
    outputs = {}
    if not os.path.isdir(agent_dir):
        return outputs
    for fname in sorted(os.listdir(agent_dir)):
        if fname.endswith(".json"):
            path = os.path.join(agent_dir, fname)
            try:
                with open(path) as f:
                    data = json.load(f)
                role = data.get("agent_role", fname.replace(".json", ""))
                outputs[role] = data
            except (json.JSONDecodeError, OSError) as e:
                print(f"Warning: skipping {fname}: {e}", file=sys.stderr)
    return outputs


def load_annotation(path):
    """Load the source annotation."""
    try:
        with open(path) as f:
            return json.load(f)
    except (json.JSONDecodeError, OSError):
        return {}


def deduplicate_papers(all_papers):
    """Deduplicate papers across agents by DOI/title similarity."""
    seen = set()
    unique = []
    for paper in all_papers:
        doi = paper.get("doi", "")
        title = paper.get("title", "").lower().strip()
        key = doi if doi else hashlib.md5(title.encode()).hexdigest()[:12]
        if key not in seen:
            seen.add(key)
            unique.append(paper)
    return unique


def compile_report(annotation, agent_outputs):
    """Compile agent outputs into a structured markdown report."""
    now = datetime.now().strftime("%Y-%m-%d %H:%M")
    report_id = hashlib.md5(json.dumps(annotation, sort_keys=True).encode()).hexdigest()[:8]

    # Extract annotation metadata
    if isinstance(annotation, list):
        # Multiple annotations — use first as primary
        ann = annotation[0] if annotation else {}
        all_annotations = annotation
    else:
        ann = annotation
        all_annotations = [annotation]

    doc_title = ann.get("doc_title", "Unknown Source")
    uri = ann.get("uri", "")
    user_comment = ann.get("user_comment", "")
    # Strip HTML tags from Hypothesis mentions
    import re
    user_comment = re.sub(r"<[^>]+>", "", user_comment).strip()
    highlighted = ann.get("highlighted_text", "")

    lines = []

    # ── Header ──
    lines.append(f"# Research Report: {doc_title}")
    lines.append("")
    lines.append(f"**Generated:** {now}")
    lines.append(f"**Report ID:** `{report_id}`")
    lines.append(f"**Source:** [{doc_title}]({uri})" if uri else f"**Source:** {doc_title}")
    if user_comment:
        lines.append(f"**Annotator's note (quoted):** {user_comment}")
    lines.append("")

    # ── Executive Summary ──
    lines.append("## Executive Summary")
    lines.append("")

    # Collect all syntheses
    syntheses = []
    for role, output in agent_outputs.items():
        s = output.get("synthesis", "")
        if s:
            syntheses.append(s)

    if syntheses:
        lines.append(" ".join(syntheses[:3]))
    else:
        lines.append("*Report compilation pending agent results.*")
    lines.append("")

    # ── Source Context ──
    if highlighted or user_comment:
        lines.append("## Source Context")
        lines.append("")
        if highlighted:
            lines.append("### Highlighted Text")
            for hl_line in highlighted.split("\n"):
                lines.append(f"> {hl_line}")
            lines.append("")
        if user_comment:
            lines.append("### Research Direction")
            lines.append(user_comment)
            lines.append("")

    # If multiple annotations, list them
    if len(all_annotations) > 1:
        lines.append("### All Source Annotations")
        lines.append("")
        for i, a in enumerate(all_annotations, 1):
            t = a.get("doc_title", "Unknown")
            u = a.get("uri", "")
            c = a.get("user_comment", "")
            lines.append(f"{i}. [{t}]({u})" if u else f"{i}. {t}")
            if c:
                lines.append(f"   *{c}*")
        lines.append("")

    # ── Literature Review ──
    lit = agent_outputs.get("literature_search", {})
    if lit:
        lines.append("## Literature Review")
        lines.append("")
        if lit.get("synthesis"):
            lines.append(lit["synthesis"])
            lines.append("")
        papers = lit.get("key_papers", [])
        if papers:
            lines.append("### Key Papers Found")
            lines.append("")
            for p in papers[:20]:
                title = p.get("title", "Untitled")
                authors = ", ".join(p.get("authors", [])[:3])
                if len(p.get("authors", [])) > 3:
                    authors += " et al."
                year = p.get("year", "")
                doi = p.get("doi", "")
                citations = p.get("citation_count", 0)
                relevance = p.get("relevance", "")

                lines.append(f"- **{title}**")
                lines.append(f"  {authors} ({year})")
                if citations:
                    lines.append(f"  Citations: {citations}")
                if doi:
                    lines.append(f"  DOI: `{doi}`")
                if relevance:
                    lines.append(f"  *Relevance: {relevance}*")
                lines.append("")

    # ── Citation Landscape ──
    cit = agent_outputs.get("citation_graph", {})
    if cit:
        lines.append("## Citation Landscape")
        lines.append("")
        if cit.get("synthesis"):
            lines.append(cit["synthesis"])
            lines.append("")

        citing = cit.get("citing_papers", [])
        if citing:
            lines.append("### Papers Citing This Work")
            lines.append("")
            for p in citing[:15]:
                title = p.get("title", "Untitled")
                year = p.get("year", "")
                citations = p.get("citation_count", 0)
                lines.append(f"- {title} ({year}) — {citations} citations")
            lines.append("")

        refs = cit.get("referenced_papers", [])
        if refs:
            lines.append("### Key References")
            lines.append("")
            for p in refs[:15]:
                title = p.get("title", "Untitled")
                year = p.get("year", "")
                lines.append(f"- {title} ({year})")
            lines.append("")

    # ── Context Analysis ──
    ctx = agent_outputs.get("context_analysis", {})
    if ctx:
        lines.append("## Deep Context Analysis")
        lines.append("")
        if ctx.get("synthesis"):
            lines.append(ctx["synthesis"])
            lines.append("")

        claims = ctx.get("key_claims", [])
        if claims:
            lines.append("### Key Claims & Definitions")
            lines.append("")
            for c in claims:
                lines.append(f"- {c}")
            lines.append("")

        methods = ctx.get("methodology", "")
        if methods:
            lines.append("### Methodology")
            lines.append(methods)
            lines.append("")

    # ── Related Work ──
    rel = agent_outputs.get("related_work", {})
    if rel:
        lines.append("## Related Work & Cross-Field Connections")
        lines.append("")
        if rel.get("synthesis"):
            lines.append(rel["synthesis"])
            lines.append("")

        connections = rel.get("connections", [])
        if connections:
            lines.append("### Cross-Field Connections")
            lines.append("")
            for c in connections:
                lines.append(f"- {c}")
            lines.append("")

        papers = rel.get("key_papers", [])
        if papers:
            lines.append("### Related Papers")
            lines.append("")
            for p in papers[:15]:
                title = p.get("title", "Untitled")
                authors = ", ".join(p.get("authors", [])[:3])
                year = p.get("year", "")
                rel_note = p.get("relevance", "")
                lines.append(f"- **{title}** — {authors} ({year})")
                if rel_note:
                    lines.append(f"  *{rel_note}*")
            lines.append("")

    # ── Open Problems ──
    oprob = agent_outputs.get("open_problems", {})
    if oprob:
        lines.append("## Open Problems & Recent Progress")
        lines.append("")
        if oprob.get("synthesis"):
            lines.append(oprob["synthesis"])
            lines.append("")

        problems = oprob.get("open_questions", [])
        if problems:
            lines.append("### Open Questions")
            lines.append("")
            for q in problems:
                lines.append(f"- {q}")
            lines.append("")

        progress = oprob.get("recent_progress", [])
        if progress:
            lines.append("### Recent Progress")
            lines.append("")
            for p in progress:
                lines.append(f"- {p}")
            lines.append("")

    # ── Connections to PhysProof ──
    physproof_connections = []
    for role, output in agent_outputs.items():
        conns = output.get("physproof_connections", [])
        physproof_connections.extend(conns)
    if physproof_connections:
        lines.append("## Connections to PhysProof")
        lines.append("")
        for c in physproof_connections:
            lines.append(f"- {c}")
        lines.append("")

    # ── Recommended Reading ──
    all_papers = []
    for role, output in agent_outputs.items():
        all_papers.extend(output.get("key_papers", []))
    unique_papers = deduplicate_papers(all_papers)
    # Sort by citation count
    unique_papers.sort(key=lambda p: -(p.get("citation_count") or 0))

    if unique_papers:
        lines.append("## Recommended Reading")
        lines.append("")
        lines.append("Deduplicated and ranked by citation impact across all search agents.")
        lines.append("")
        for i, p in enumerate(unique_papers[:25], 1):
            title = p.get("title", "Untitled")
            authors = ", ".join(p.get("authors", [])[:3])
            if len(p.get("authors", [])) > 3:
                authors += " et al."
            year = p.get("year", "")
            doi = p.get("doi", "")
            citations = p.get("citation_count", 0)
            lines.append(f"{i}. **{title}**")
            lines.append(f"   {authors} ({year}) — {citations} citations")
            if doi:
                lines.append(f"   DOI: `{doi}`")
            lines.append("")

    # ── Methodology ──
    lines.append("## Report Methodology")
    lines.append("")
    lines.append("This report was generated by parallel research agents searching across:")
    lines.append("- **arXiv** — Physics and mathematics preprints")
    lines.append("- **Semantic Scholar** — Citation graph and paper discovery (214M+ papers)")
    lines.append("- **OpenAlex** — Broad metadata and cross-field connections (250M+ works)")
    lines.append("- **Crossref** — Published article metadata and DOI resolution")
    lines.append("")
    agents_used = list(agent_outputs.keys())
    lines.append(f"**Agents used:** {', '.join(agents_used)}")
    total_papers = len(unique_papers)
    lines.append(f"**Papers analyzed:** {total_papers}")
    lines.append(f"**Report generated:** {now}")
    lines.append("")

    # ── All Open Questions (collected across agents) ──
    all_questions = []
    for role, output in agent_outputs.items():
        all_questions.extend(output.get("open_questions", []))
    if all_questions:
        lines.append("## Collected Open Questions")
        lines.append("")
        for q in list(dict.fromkeys(all_questions)):  # deduplicate preserving order
            lines.append(f"- {q}")
        lines.append("")

    return "\n".join(lines)


def compile_report_json(annotation, agent_outputs, markdown):
    """Create a JSON structure for dashboard storage."""
    report_id = hashlib.md5(json.dumps(annotation, sort_keys=True).encode()).hexdigest()[:8]

    if isinstance(annotation, list):
        ann = annotation[0] if annotation else {}
    else:
        ann = annotation

    # Collect all unique papers
    all_papers = []
    for role, output in agent_outputs.items():
        all_papers.extend(output.get("key_papers", []))
    unique_papers = deduplicate_papers(all_papers)

    return {
        "id": report_id,
        "title": ann.get("doc_title", "Untitled Report"),
        "uri": ann.get("uri", ""),
        "user_comment": ann.get("user_comment", ""),
        "created": datetime.now().isoformat(),
        "agents_used": list(agent_outputs.keys()),
        "paper_count": len(unique_papers),
        "markdown": markdown,
        "annotation": annotation,
    }


def main():
    args = sys.argv[1:]
    agent_dir = None
    annotation_path = None
    output_path = None

    if "--agent-dir" in args:
        idx = args.index("--agent-dir")
        if idx + 1 < len(args):
            agent_dir = args[idx + 1]

    if "--annotation" in args:
        idx = args.index("--annotation")
        if idx + 1 < len(args):
            annotation_path = args[idx + 1]

    if "-o" in args:
        idx = args.index("-o")
        if idx + 1 < len(args):
            output_path = args[idx + 1]

    # Load agent outputs
    if agent_dir:
        agent_outputs = load_agent_outputs(agent_dir)
    else:
        # Try stdin
        try:
            agent_outputs = json.load(sys.stdin)
        except (json.JSONDecodeError, EOFError):
            agent_outputs = {}

    # Load annotation
    annotation = {}
    if annotation_path:
        annotation = load_annotation(annotation_path)

    if not agent_outputs:
        print("No agent outputs found. Provide --agent-dir or pipe JSON.", file=sys.stderr)
        sys.exit(1)

    # Compile
    markdown = compile_report(annotation, agent_outputs)
    report_json = compile_report_json(annotation, agent_outputs, markdown)

    if output_path:
        # Write markdown report
        with open(output_path, "w") as f:
            f.write(markdown)
        # Write JSON sidecar
        json_path = output_path.rsplit(".", 1)[0] + ".json"
        with open(json_path, "w") as f:
            json.dump(report_json, f, indent=2)
        print(f"Report written to {output_path}", file=sys.stderr)
        print(f"JSON written to {json_path}", file=sys.stderr)
    else:
        # Output JSON to stdout (for piping to push-reports.sh)
        print(json.dumps(report_json, indent=2))


if __name__ == "__main__":
    main()
