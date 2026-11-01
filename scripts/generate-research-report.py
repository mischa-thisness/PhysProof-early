#!/usr/bin/env python3
# STATUS: DORMANT — not in automated workflow (Makefile/start-session/end-session)
# Last active: ~session 50. Keep for potential reactivation of Hypothesis research pipeline.
"""generate-research-report.py — Orchestrate research report generation from phys-docs annotations.

Reads .hypothesis-docs-inbox.json, runs 5 parallel research agents per annotation,
compiles results via compile-report.py, and pushes to the dashboard.

Usage:
    python3 scripts/generate-research-report.py                  # Full pipeline
    python3 scripts/generate-research-report.py --dry-run        # Show what would be generated
    python3 scripts/generate-research-report.py --summary        # Just output briefing-ready markdown
    python3 scripts/generate-research-report.py --no-push        # Generate but don't push to dashboard
"""

import concurrent.futures
import hashlib
import html.parser
import json
import os
import re
import subprocess
import sys
import tempfile
import urllib.error
import urllib.request

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
PROJECT_ROOT = os.path.dirname(SCRIPT_DIR)
INBOX_PATH = os.path.join(PROJECT_ROOT, ".hypothesis-docs-inbox.json")
LEDGER_PATH = os.path.join(PROJECT_ROOT, ".reports-generated-ids")
REPORTS_DIR = os.path.join(PROJECT_ROOT, "docs", "reports")
SCHOLARLY_SEARCH = os.path.join(SCRIPT_DIR, "scholarly-search.py")
COMPILE_REPORT = os.path.join(SCRIPT_DIR, "compile-report.py")
PUSH_REPORTS = os.path.join(SCRIPT_DIR, "push-reports.sh")

AGENT_ROLES = [
    "literature_search",
    "citation_graph",
    "context_analysis",
    "related_work",
    "open_problems",
]

# PhysProof-relevant keywords for connection detection
# NOTE: "Lean" alone matches "lean manufacturing" etc. Use "Lean 4" or "Lean prover".
PHYSPROOF_KEYWORDS = [
    "spectral theorem", "unbounded operator", "mass gap", "Yang-Mills",
    "gauge theory", "fiber bundle", "Wightman", "Osterwalder-Schrader",
    "Fock space", "lattice gauge", "Lean 4", "Lean prover", "Mathlib",
    "formalization", "proof assistant", "constructive", "Hilbert space",
    "spectral gap", "self-adjoint", "Stone's theorem", "semigroup",
    "C0-semigroup", "principal bundle", "curvature", "Lie group",
]

# Map keywords to PhysProof modules for connection strings
KEYWORD_MODULE_MAP = {
    "spectral theorem": "Analysis/UnboundedOperator/SpectralTheorem",
    "unbounded operator": "Analysis/UnboundedOperator/",
    "self-adjoint": "Analysis/UnboundedOperator/Adjoint",
    "Stone's theorem": "Analysis/UnboundedOperator/StonesTheorem",
    "semigroup": "Analysis/UnboundedOperator/Semigroup",
    "C0-semigroup": "Analysis/UnboundedOperator/Semigroup",
    "mass gap": "Targets/YangMillsMassGap",
    "Yang-Mills": "Physics/Classical/YangMillsClassical",
    "gauge theory": "Geometry/FiberBundle/GaugeTransformation",
    "fiber bundle": "Geometry/FiberBundle/PrincipalBundle",
    "principal bundle": "Geometry/FiberBundle/PrincipalBundle",
    "Ehresmann connection": "Geometry/FiberBundle/Connection",
    "curvature": "Geometry/FiberBundle/Curvature",
    "Wightman": "Physics/QFT/Axioms/WightmanAxioms",
    "Osterwalder-Schrader": "Physics/QFT/Axioms/OsterwalderSchrader",
    "Fock space": "Physics/QFT/FreeField/FockSpace",
    "lattice gauge": "Physics/QFT/Constructive/LatticeGaugeTheory",
    "Hilbert space": "Physics/Quantum/HilbertSpaceQM",
    "Lie group": "Algebra/LieGroup/MatrixLieGroup",
    "spectral gap": "Analysis/SpectralGap/CorrelationDecay",
}


def load_ledger():
    """Load set of already-processed annotation IDs."""
    if not os.path.exists(LEDGER_PATH):
        return set()
    with open(LEDGER_PATH) as f:
        return {line.strip() for line in f if line.strip()}


def save_to_ledger(ann_id):
    """Append an annotation ID to the dedup ledger."""
    with open(LEDGER_PATH, "a") as f:
        f.write(ann_id + "\n")


def load_inbox():
    """Load annotations from the inbox file."""
    if not os.path.exists(INBOX_PATH):
        return []
    try:
        with open(INBOX_PATH) as f:
            data = json.load(f)
        return data if isinstance(data, list) else []
    except (json.JSONDecodeError, OSError):
        return []


def make_slug(title):
    """Generate a filesystem-safe slug from a title."""
    slug = title.lower().strip()
    slug = re.sub(r"[^a-z0-9\s-]", "", slug)
    slug = re.sub(r"[\s]+", "-", slug)
    slug = re.sub(r"-+", "-", slug).strip("-")
    return slug[:60] or "untitled-report"


class _TextExtractor(html.parser.HTMLParser):
    """Extract visible text from HTML, skipping scripts/styles."""
    SKIP_TAGS = {"script", "style", "noscript", "svg", "head"}

    def __init__(self):
        super().__init__()
        self._parts = []
        self._skip_depth = 0

    def handle_starttag(self, tag, attrs):
        if tag.lower() in self.SKIP_TAGS:
            self._skip_depth += 1

    def handle_endtag(self, tag):
        if tag.lower() in self.SKIP_TAGS and self._skip_depth > 0:
            self._skip_depth -= 1

    def handle_data(self, data):
        if self._skip_depth == 0:
            text = data.strip()
            if text:
                self._parts.append(text)

    def get_text(self):
        return " ".join(self._parts)


def fetch_source_context(uri, timeout=15):
    """Fetch a web page and extract its visible text as research context.

    Returns a string of extracted text (up to ~4000 chars), or empty string on failure.
    """
    if not uri or not uri.startswith("http"):
        return ""
    try:
        req = urllib.request.Request(uri, headers={
            "User-Agent": "PhysProof/1.0 (research-report-generator)",
            "Accept": "text/html,application/xhtml+xml,text/plain",
        })
        with urllib.request.urlopen(req, timeout=timeout) as resp:
            content_type = resp.headers.get("Content-Type", "")
            if "html" not in content_type and "text" not in content_type:
                return ""
            raw = resp.read(200_000).decode("utf-8", errors="replace")
    except (urllib.error.URLError, OSError, ValueError):
        return ""

    # Extract text from HTML
    parser = _TextExtractor()
    try:
        parser.feed(raw)
    except Exception:
        return ""
    text = parser.get_text()

    # Collapse whitespace, truncate
    text = re.sub(r"\s+", " ", text).strip()
    return text[:4000]


def extract_research_topics(source_text):
    """Extract research-relevant phrases from source page text.

    Looks for PhysProof-relevant terminology and academic concepts.
    Returns empty string if the page has no meaningful research content
    (e.g., SPA dashboards, login pages).
    """
    if not source_text:
        return ""

    text_lower = source_text.lower()

    # First: find PhysProof-specific keywords — these are always signal
    physproof_hits = []
    for kw in PHYSPROOF_KEYWORDS:
        if kw.lower() in text_lower:
            physproof_hits.append(kw)

    # Second: find general academic/physics terms that indicate real content
    ACADEMIC_TERMS = [
        "theorem", "proof", "lemma", "axiom", "conjecture",
        "quantum field theory", "renormalization", "path integral",
        "Hamiltonian", "Lagrangian", "Hilbert space", "operator",
        "topology", "manifold", "cohomology", "homotopy",
        "measure theory", "functional analysis", "differential geometry",
        "spectral", "eigenvalue", "self-adjoint", "unitary",
        "formalization", "type theory", "proof assistant",
    ]
    academic_hits = []
    for term in ACADEMIC_TERMS:
        if term.lower() in text_lower and term.lower() not in [k.lower() for k in physproof_hits]:
            academic_hits.append(term)

    all_hits = physproof_hits + academic_hits

    # If we found fewer than 3 real terms, the page probably isn't research-relevant
    # (e.g., a dashboard, UI page, login form). Return empty to trigger fallback.
    if len(all_hits) < 3:
        return ""

    # Deduplicate
    seen = set()
    unique = []
    for h in all_hits:
        hl = h.lower()
        if hl not in seen:
            seen.add(hl)
            unique.append(h)

    return " ".join(unique[:12])


# Default research context when the source page has no extractable academic content.
# All phys-docs annotations are about PhysProof, so this is always relevant.
# NOTE: avoid bare "Lean" — search APIs confuse it with "lean manufacturing".
FALLBACK_TOPICS = "Yang-Mills mass gap formalization spectral theorem unbounded self-adjoint operator proof assistant"


def extract_search_terms(annotation):
    """Extract searchable terms from an annotation.

    Priority: source_context topics > user_comment > highlighted_text > fallback.
    """
    parts = []

    # Source page context is the richest signal
    source_topics = annotation.get("_source_topics", "")
    if source_topics:
        parts.append(source_topics)

    comment = annotation.get("user_comment", "")
    if comment:
        comment = re.sub(r"<[^>]+>", "", comment).strip()
        if comment and comment.lower() not in ("explain", "research", "investigate"):
            parts.append(comment)

    highlighted = annotation.get("highlighted_text", "")
    if highlighted and not parts:
        # Only use highlighted text as a last resort before fallback,
        # and only if it contains research-relevant terms
        hl_lower = highlighted.lower()
        has_research_terms = any(kw.lower() in hl_lower for kw in PHYSPROOF_KEYWORDS)
        if has_research_terms:
            parts.append(highlighted[:200])

    # If we have nothing meaningful, use PhysProof's core topics
    if not parts:
        parts.append(FALLBACK_TOPICS)

    return " ".join(parts)


def _extract_alt_query(source_text, existing_query):
    """Extract an alternative search query from source text that differs from existing_query.

    Scans the source text for academic/physics concepts not already in the existing query.
    """
    existing_lower = existing_query.lower()

    # Find PhysProof keywords in source text that aren't in the existing query
    candidates = []
    text_lower = source_text.lower()
    for kw in PHYSPROOF_KEYWORDS:
        if kw.lower() in text_lower and kw.lower() not in existing_lower:
            candidates.append(kw)

    # Also look for common physics/math terms in the text
    EXTRA_TERMS = [
        "quantum field theory", "renormalization", "path integral",
        "functional analysis", "operator algebra", "C*-algebra",
        "lattice QCD", "asymptotic freedom", "confinement",
        "Schwartz space", "distribution theory", "tempered distribution",
        "Sobolev space", "elliptic operator", "index theorem",
        "cohomology", "homotopy", "category theory",
        "Noether theorem", "symmetry breaking", "vacuum state",
        "correlation function", "Green's function", "propagator",
    ]
    for term in EXTRA_TERMS:
        if term.lower() in text_lower and term.lower() not in existing_lower:
            candidates.append(term)

    if not candidates:
        return ""

    # Take up to 5 distinct terms
    seen = set()
    unique = []
    for c in candidates:
        cl = c.lower()
        if cl not in seen:
            seen.add(cl)
            unique.append(c)
        if len(unique) >= 5:
            break

    return " ".join(unique)


def run_scholarly_search(cmd_args, timeout=60):
    """Run scholarly-search.py with given args, return parsed JSON or None."""
    try:
        result = subprocess.run(
            [sys.executable, SCHOLARLY_SEARCH] + cmd_args,
            capture_output=True, text=True, timeout=timeout,
            cwd=PROJECT_ROOT,
        )
        if result.returncode == 0 and result.stdout.strip():
            return json.loads(result.stdout)
    except (subprocess.TimeoutExpired, json.JSONDecodeError, OSError):
        pass
    return None


def extract_papers_from_result(data):
    """Normalize search results into a flat paper list."""
    if data is None:
        return []
    # Sweep result: {query, total_raw, total_deduped, results: [...]}
    if isinstance(data, dict) and "results" in data:
        return [p for p in data["results"] if isinstance(p, dict) and "error" not in p]
    # Direct list of papers
    if isinstance(data, list):
        return [p for p in data if isinstance(p, dict) and "error" not in p]
    return []


def find_physproof_connections(papers):
    """Find connections between papers and PhysProof modules."""
    connections = []
    seen = set()
    for paper in papers:
        title = (paper.get("title") or "").lower()
        abstract = (paper.get("abstract") or "").lower()
        text = title + " " + abstract
        for keyword, module in KEYWORD_MODULE_MAP.items():
            if keyword.lower() in text and module not in seen:
                seen.add(module)
                paper_title = paper.get("title", "Unknown")
                if len(paper_title) > 80:
                    paper_title = paper_title[:77] + "..."
                connections.append(
                    f'"{paper_title}" discusses {keyword}, '
                    f"relevant to PhysProof's {module} module"
                )
    return connections[:10]


def generate_synthesis(role, papers, annotation):
    """Generate a template-based synthesis (no LLM)."""
    if not papers:
        return f"No papers found for {role.replace('_', ' ')} search."

    # Group by source
    by_source = {}
    for p in papers:
        src = p.get("source", "unknown")
        by_source[src] = by_source.get(src, 0) + 1

    source_str = ", ".join(f"{c} from {s}" for s, c in sorted(by_source.items()))

    # Find highest-cited and most recent
    cited = sorted(papers, key=lambda p: -(p.get("citation_count") or 0))
    recent = sorted(papers, key=lambda p: -(p.get("year") or 0))

    parts = [f"Found {len(papers)} papers ({source_str})."]

    if cited and (cited[0].get("citation_count") or 0) > 0:
        top = cited[0]
        parts.append(
            f"Most-cited: \"{top.get('title', '?')}\" "
            f"({top.get('year', '?')}, {top.get('citation_count', 0)} citations)."
        )
    if recent and recent[0].get("year"):
        top = recent[0]
        parts.append(f"Most recent: \"{top.get('title', '?')}\" ({top.get('year', '?')}).")

    if role == "open_problems":
        formal = sum(
            1 for p in papers
            if any(kw in (p.get("title") or "").lower() + (p.get("abstract") or "").lower()
                   for kw in ["formalization", "proof assistant", "lean", "coq", "agda", "isabelle"])
        )
        if formal:
            parts.append(f"{formal} paper(s) relate to formalization or proof assistants.")

    return " ".join(parts)


def deduplicate_papers(papers):
    """Deduplicate papers by DOI/title hash."""
    seen = set()
    unique = []
    for p in papers:
        doi = p.get("doi", "")
        title = (p.get("title") or "").lower().strip()
        key = doi if doi else hashlib.md5(title.encode()).hexdigest()[:12]
        if key and key not in seen:
            seen.add(key)
            unique.append(p)
    return unique


# ── Agent role functions ──────────────────────────────────────────────


def agent_literature_search(annotation, agent_dir):
    """Primary keyword sweep across all sources."""
    terms = extract_search_terms(annotation)
    # Use first 100 chars for search query (API limits)
    query = terms[:100].strip()
    if not query:
        query = annotation.get("doc_title", "physics formalization")

    all_papers = []
    findings = []

    # Sweep all sources using source-derived topics
    data = run_scholarly_search(["sweep", query, "--max", "15",
                                  "--categories", "math-ph,hep-th,quant-ph,math.FA"])
    papers = extract_papers_from_result(data)
    all_papers.extend(papers)
    findings.append({"query": f"sweep: {query}", "paper_count": len(papers)})

    # Second sweep with different angle from source context
    source_ctx = annotation.get("_source_context", "")
    if source_ctx:
        # Extract a complementary query from source text (different from topics)
        # Look for key noun phrases that aren't already in the topic query
        alt_terms = _extract_alt_query(source_ctx, query)
        if alt_terms:
            data2 = run_scholarly_search(["sweep", alt_terms, "--max", "10"])
            papers2 = extract_papers_from_result(data2)
            all_papers.extend(papers2)
            findings.append({"query": f"alt sweep: {alt_terms}", "paper_count": len(papers2)})

    # Narrower search if user comment provides a specific directive
    comment = re.sub(r"<[^>]+>", "", annotation.get("user_comment", "")).strip()
    if comment and len(comment) > 20 and comment.lower() not in ("explain", "research"):
        narrow_query = comment[:80]
        data3 = run_scholarly_search(["search", narrow_query, "--source", "semanticscholar", "--max", "10"])
        papers3 = extract_papers_from_result(data3)
        all_papers.extend(papers3)
        findings.append({"query": f"S2 narrow: {narrow_query}", "paper_count": len(papers3)})

    unique = deduplicate_papers(all_papers)
    return _write_agent_output(
        "literature_search", query, findings, unique, annotation, agent_dir
    )


def agent_citation_graph(annotation, agent_dir):
    """Find seed paper, then get citations and references."""
    title = annotation.get("doc_title", "")
    uri = annotation.get("uri", "")
    all_papers = []
    findings = []

    # Try to find the seed paper on Semantic Scholar
    seed_id = None
    if title:
        data = run_scholarly_search(["search", title[:80], "--source", "semanticscholar", "--max", "3"])
        papers = extract_papers_from_result(data)
        if papers:
            seed_id = papers[0].get("s2_id")
            all_papers.extend(papers[:1])
            findings.append({"query": f"seed: {title[:60]}", "paper_count": len(papers)})

    if seed_id:
        # Get citations
        cit_data = run_scholarly_search(["citations", seed_id, "--max", "30"])
        cit_papers = extract_papers_from_result(cit_data)
        all_papers.extend(cit_papers)
        findings.append({"query": f"citations of {seed_id}", "paper_count": len(cit_papers)})

        # Get references
        ref_data = run_scholarly_search(["references", seed_id, "--max", "30"])
        ref_papers = extract_papers_from_result(ref_data)
        all_papers.extend(ref_papers)
        findings.append({"query": f"references of {seed_id}", "paper_count": len(ref_papers)})
    else:
        findings.append({"query": f"seed lookup for '{title[:60]}'", "error": "seed not found"})

    unique = deduplicate_papers(all_papers)

    # Add citation-graph-specific fields
    output = _write_agent_output(
        "citation_graph", title[:80], findings, unique, annotation, agent_dir
    )
    # Enrich with citing/referenced split
    if seed_id:
        output["citing_papers"] = [p for p in unique if p.get("source") == "semanticscholar"][:15]
        output["referenced_papers"] = [p for p in unique if p.get("source") == "semanticscholar"][:15]
        _rewrite_agent_output(output, agent_dir)
    return output


def agent_context_analysis(annotation, agent_dir):
    """Deep search using full source page context."""
    # Prefer source-derived topics over raw highlighted text
    source_topics = annotation.get("_source_topics", "")
    highlighted = annotation.get("highlighted_text", "")[:150]
    comment = re.sub(r"<[^>]+>", "", annotation.get("user_comment", "")).strip()[:100]

    # Build query from richest available context
    if source_topics:
        query = source_topics[:120]
    else:
        query = (highlighted + " " + comment).strip()[:120]
    if not query:
        query = annotation.get("doc_title", "")[:80]

    all_papers = []
    findings = []

    # arXiv search (context analysis primary source)
    data = run_scholarly_search(["search", query, "--source", "arxiv", "--max", "10"])
    papers = extract_papers_from_result(data)
    all_papers.extend(papers)
    findings.append({"query": f"arXiv: {query[:60]}", "paper_count": len(papers)})

    # Semantic Scholar for cross-referencing
    data2 = run_scholarly_search(["search", query, "--source", "semanticscholar", "--max", "10"])
    papers2 = extract_papers_from_result(data2)
    all_papers.extend(papers2)
    findings.append({"query": f"S2: {query[:60]}", "paper_count": len(papers2)})

    # If source context is available, do a third search with different terms
    source_ctx = annotation.get("_source_context", "")
    if source_ctx:
        alt = _extract_alt_query(source_ctx, query)
        if alt:
            data3 = run_scholarly_search(["search", alt, "--source", "arxiv", "--max", "8"])
            papers3 = extract_papers_from_result(data3)
            all_papers.extend(papers3)
            findings.append({"query": f"arXiv alt: {alt[:60]}", "paper_count": len(papers3)})

    unique = deduplicate_papers(all_papers)

    output = _write_agent_output(
        "context_analysis", query, findings, unique, annotation, agent_dir
    )

    # Extract key claims from highlighted text
    if highlighted:
        sentences = [s.strip() for s in highlighted.split(".") if len(s.strip()) > 20]
        output["key_claims"] = sentences[:5]
        _rewrite_agent_output(output, agent_dir)
    return output


def agent_related_work(annotation, agent_dir):
    """Cross-field discovery via OpenAlex + S2 recommendations."""
    terms = extract_search_terms(annotation)[:100]
    all_papers = []
    findings = []

    # OpenAlex for broad cross-field discovery
    data = run_scholarly_search(["search", terms, "--source", "openalex", "--max", "15"])
    papers = extract_papers_from_result(data)
    all_papers.extend(papers)
    findings.append({"query": f"OpenAlex: {terms[:60]}", "paper_count": len(papers)})

    # Try S2 recommendations if we can find a seed paper
    title = annotation.get("doc_title", "")
    if title:
        seed_data = run_scholarly_search(["search", title[:80], "--source", "semanticscholar", "--max", "1"])
        seed_papers = extract_papers_from_result(seed_data)
        if seed_papers and seed_papers[0].get("s2_id"):
            seed_id = seed_papers[0]["s2_id"]
            rec_data = run_scholarly_search(["related", seed_id])
            rec_papers = extract_papers_from_result(rec_data)
            all_papers.extend(rec_papers)
            findings.append({"query": f"S2 related to {seed_id}", "paper_count": len(rec_papers)})

    unique = deduplicate_papers(all_papers)

    output = _write_agent_output(
        "related_work", terms, findings, unique, annotation, agent_dir
    )

    # Extract cross-field connections from OpenAlex topics
    connections = []
    for p in unique:
        topics = p.get("topics", [])
        for t in topics:
            name = t.get("name", "")
            if name and t.get("score", 0) > 0.5:
                connections.append(f"{name} (from \"{p.get('title', '?')[:50]}\")")
    if connections:
        output["connections"] = list(dict.fromkeys(connections))[:10]
        _rewrite_agent_output(output, agent_dir)
    return output


def agent_open_problems(annotation, agent_dir):
    """Recent work + formalization angle."""
    terms = extract_search_terms(annotation)[:80]
    all_papers = []
    findings = []

    # Recent work with formalization angle
    formal_query = terms + " formalization proof assistant"
    data = run_scholarly_search(["sweep", formal_query[:120], "--max", "10"])
    papers = extract_papers_from_result(data)
    all_papers.extend(papers)
    findings.append({"query": f"formalization sweep: {formal_query[:60]}", "paper_count": len(papers)})

    # Open problems angle
    problems_query = terms + " open problem recent progress"
    data2 = run_scholarly_search(["search", problems_query[:120], "--source", "crossref", "--max", "10"])
    papers2 = extract_papers_from_result(data2)
    all_papers.extend(papers2)
    findings.append({"query": f"Crossref problems: {problems_query[:60]}", "paper_count": len(papers2)})

    # arXiv for very recent preprints
    data3 = run_scholarly_search(["search", terms, "--source", "arxiv", "--max", "10"])
    papers3 = extract_papers_from_result(data3)
    all_papers.extend(papers3)
    findings.append({"query": f"arXiv recent: {terms[:60]}", "paper_count": len(papers3)})

    unique = deduplicate_papers(all_papers)

    output = _write_agent_output(
        "open_problems", terms, findings, unique, annotation, agent_dir
    )

    # Extract open questions from recent papers
    recent = [p for p in unique if (p.get("year") or 0) >= 2023]
    if recent:
        output["recent_progress"] = [
            f"\"{p.get('title', '?')}\" ({p.get('year', '?')})"
            for p in sorted(recent, key=lambda x: -(x.get("year") or 0))[:5]
        ]
        _rewrite_agent_output(output, agent_dir)
    return output


# ── Output helpers ────────────────────────────────────────────────────


def _write_agent_output(role, query, findings, papers, annotation, agent_dir):
    """Write agent output JSON conforming to compile-report.py schema."""
    output = {
        "agent_role": role,
        "query": query,
        "findings": findings,
        "synthesis": generate_synthesis(role, papers, annotation),
        "key_papers": [_normalize_paper(p) for p in
                       sorted(papers, key=lambda p: -(p.get("citation_count") or 0))[:20]],
        "open_questions": [],
        "physproof_connections": find_physproof_connections(papers),
    }
    output_path = os.path.join(agent_dir, f"{role}.json")
    with open(output_path, "w") as f:
        json.dump(output, f, indent=2)
    return output


def _rewrite_agent_output(output, agent_dir):
    """Rewrite an agent output file after enrichment."""
    path = os.path.join(agent_dir, f"{output['agent_role']}.json")
    with open(path, "w") as f:
        json.dump(output, f, indent=2)


def _normalize_paper(paper):
    """Normalize paper to the schema expected by compile-report.py."""
    return {
        "title": paper.get("title", "Untitled"),
        "authors": paper.get("authors", [])[:5],
        "year": paper.get("year"),
        "doi": paper.get("doi", ""),
        "citation_count": paper.get("citation_count", 0),
        "relevance": "",
    }


# ── Main pipeline ─────────────────────────────────────────────────────


AGENT_FUNCTIONS = {
    "literature_search": agent_literature_search,
    "citation_graph": agent_citation_graph,
    "context_analysis": agent_context_analysis,
    "related_work": agent_related_work,
    "open_problems": agent_open_problems,
}


def generate_report_for_annotation(annotation, dry_run=False, no_push=False):
    """Generate a research report for a single annotation."""
    ann_id = annotation.get("id", "")
    title = annotation.get("doc_title", "Untitled")
    slug = make_slug(title)
    report_md_path = os.path.join(REPORTS_DIR, f"{slug}.md")
    report_json_path = os.path.join(REPORTS_DIR, f"{slug}.json")

    if dry_run:
        return {"slug": slug, "title": title, "status": "dry-run", "papers": 0}

    # Fetch source page content for research context
    uri = annotation.get("uri", "")
    print(f"  Fetching source: {uri[:80]}...", file=sys.stderr)
    source_text = fetch_source_context(uri)
    if source_text:
        annotation["_source_context"] = source_text
        topics = extract_research_topics(source_text)
        annotation["_source_topics"] = topics
        print(f"  Source context: {len(source_text)} chars, topics: {topics[:80]}",
              file=sys.stderr)
    else:
        annotation["_source_context"] = ""
        annotation["_source_topics"] = ""
        print(f"  (no source context fetched)", file=sys.stderr)

    # Create agent output directory
    agent_dir = tempfile.mkdtemp(prefix=f"physproof-report-{slug[:20]}-")

    try:
        # Write annotation to temp file for compile-report.py
        ann_file = os.path.join(agent_dir, "annotation.json")
        with open(ann_file, "w") as f:
            json.dump(annotation, f, indent=2)

        # Run 5 agents in parallel
        print(f"  Researching: {title[:60]}...", file=sys.stderr)
        with concurrent.futures.ThreadPoolExecutor(max_workers=5) as executor:
            futures = {}
            for role in AGENT_ROLES:
                fn = AGENT_FUNCTIONS[role]
                futures[executor.submit(fn, annotation, agent_dir)] = role

            for future in concurrent.futures.as_completed(futures):
                role = futures[future]
                try:
                    future.result()
                    print(f"    {role}: done", file=sys.stderr)
                except Exception as e:
                    print(f"    {role}: failed ({e})", file=sys.stderr)
                    # Write error stub
                    error_output = {
                        "agent_role": role,
                        "query": "",
                        "findings": [{"error": str(e)}],
                        "synthesis": f"{role.replace('_', ' ')} search failed: {e}",
                        "key_papers": [],
                        "open_questions": [],
                        "physproof_connections": [],
                    }
                    with open(os.path.join(agent_dir, f"{role}.json"), "w") as f:
                        json.dump(error_output, f, indent=2)

        # Compile report
        os.makedirs(REPORTS_DIR, exist_ok=True)
        compile_result = subprocess.run(
            [sys.executable, COMPILE_REPORT,
             "--agent-dir", agent_dir,
             "--annotation", ann_file,
             "-o", report_md_path],
            capture_output=True, text=True, timeout=30,
            cwd=PROJECT_ROOT,
        )
        if compile_result.returncode != 0:
            print(f"  compile-report.py failed: {compile_result.stderr}", file=sys.stderr)
            return {"slug": slug, "title": title, "status": "compile-failed", "papers": 0}

        # Count papers in the report
        paper_count = 0
        if os.path.exists(report_json_path):
            try:
                with open(report_json_path) as f:
                    rj = json.load(f)
                paper_count = rj.get("paper_count", 0)
            except (json.JSONDecodeError, OSError):
                pass

        # Push to dashboard
        if not no_push and os.path.exists(report_json_path):
            push_result = subprocess.run(
                ["bash", PUSH_REPORTS, report_json_path],
                # push-reports.sh gives curl --max-time 60; leave it room.
                capture_output=True, text=True, timeout=90,
                cwd=PROJECT_ROOT,
            )
            if push_result.returncode == 0:
                print(f"  Pushed to dashboard", file=sys.stderr)
            else:
                print(f"  Dashboard push failed: {push_result.stderr}", file=sys.stderr)

        # Record in ledger
        if ann_id:
            save_to_ledger(ann_id)

        return {"slug": slug, "title": title, "status": "generated", "papers": paper_count}

    finally:
        # Clean up agent temp dir
        import shutil
        shutil.rmtree(agent_dir, ignore_errors=True)


def main():
    args = sys.argv[1:]
    dry_run = "--dry-run" in args
    summary_only = "--summary" in args
    no_push = "--no-push" in args

    annotations = load_inbox()
    if not annotations:
        print("No pending phys-docs annotations.")
        return

    ledger = load_ledger()
    new_annotations = [a for a in annotations if a.get("id", "") not in ledger]

    if not new_annotations:
        print("All phys-docs annotations already processed. No new reports generated.")
        return

    print(f"{len(new_annotations)} new annotation(s) to process "
          f"({len(annotations) - len(new_annotations)} already done).",
          file=sys.stderr)

    results = []
    for ann in new_annotations:
        result = generate_report_for_annotation(ann, dry_run=dry_run, no_push=no_push)
        results.append(result)

    # Output briefing-ready markdown
    generated = [r for r in results if r["status"] == "generated"]
    failed = [r for r in results if r["status"] not in ("generated", "dry-run")]

    if generated or (dry_run and results):
        print("### Generated reports")
        print()
        print("| Report | Papers | Status |")
        print("|--------|--------|--------|")
        for r in results:
            link = f"[{r['title'][:50]}](docs/reports/{r['slug']}.md)"
            print(f"| {link} | {r['papers']} | {r['status']} |")
        print()
        if generated:
            print(f"Reports pushed to dashboard: "
                  f"https://physproof.thisness.us/learn (Documents tab)")
    else:
        print("Report generation failed for all annotations.")
        for r in failed:
            print(f"- {r['title'][:60]}: {r['status']}")


if __name__ == "__main__":
    main()
