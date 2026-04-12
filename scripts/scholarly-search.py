#!/usr/bin/env python3
"""scholarly-search.py — Unified scholarly search CLI for PhysProof research reports.

Wraps arXiv, Semantic Scholar, OpenAlex, and Crossref APIs into a single tool
that Claude Code agents call in parallel during report generation.

Usage:
    # Search by keyword across all sources
    python3 scripts/scholarly-search.py search "Yang-Mills mass gap spectral theory"

    # Search specific source
    python3 scripts/scholarly-search.py search "spectral gap" --source arxiv
    python3 scripts/scholarly-search.py search "spectral gap" --source semanticscholar
    python3 scripts/scholarly-search.py search "spectral gap" --source openalex

    # Get citation graph for a paper
    python3 scripts/scholarly-search.py citations <paper_id> --source semanticscholar
    python3 scripts/scholarly-search.py references <paper_id> --source semanticscholar

    # Look up paper by DOI
    python3 scripts/scholarly-search.py lookup --doi "10.1007/s00220-004-1063-1"

    # Look up paper by arXiv ID
    python3 scripts/scholarly-search.py lookup --arxiv "2301.12345"

    # Get related/recommended papers
    python3 scripts/scholarly-search.py related <paper_id>

    # Full research sweep (all sources, deduplicated)
    python3 scripts/scholarly-search.py sweep "quantum field theory mass gap lattice"

All output is JSON to stdout. Agents parse and synthesize.
"""

import json
import os
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
import xml.etree.ElementTree as ET

# Rate limit tracking (simple delay between requests per source)
_last_request = {}
RATE_LIMITS = {
    "arxiv": 3.0,           # 3s between requests (arXiv guideline)
    "semanticscholar": 1.0,  # 1 req/s with key, shared pool without
    "openalex": 0.1,         # Very generous limits
    "crossref": 0.5,         # Polite pool
}


def _rate_limit(source):
    """Enforce per-source rate limiting."""
    now = time.time()
    delay = RATE_LIMITS.get(source, 1.0)
    last = _last_request.get(source, 0)
    wait = delay - (now - last)
    if wait > 0:
        time.sleep(wait)
    _last_request[source] = time.time()


def _get(url, headers=None, timeout=15):
    """Make a GET request, return parsed JSON or raw text."""
    hdrs = {"User-Agent": "PhysProof/1.0 (scholarly-search; mailto:mischa@thisness.us)"}
    if headers:
        hdrs.update(headers)
    req = urllib.request.Request(url, headers=hdrs)
    try:
        with urllib.request.urlopen(req, timeout=timeout) as resp:
            data = resp.read().decode()
            try:
                return json.loads(data)
            except json.JSONDecodeError:
                return data
    except urllib.error.HTTPError as e:
        return {"error": f"HTTP {e.code}", "url": url}
    except Exception as e:
        return {"error": str(e), "url": url}


# ── arXiv API ──────────────────────────────────────────────────

def arxiv_search(query, max_results=20, categories=None):
    """Search arXiv for papers matching query."""
    _rate_limit("arxiv")
    # Quote individual terms with AND for multi-word queries
    terms = query.strip().split()
    if len(terms) > 1:
        search_query = " AND ".join(f"all:{t}" for t in terms)
    else:
        search_query = f"all:{query}"
    if categories:
        cat_filter = " OR ".join(f"cat:{c}" for c in categories)
        search_query = f"({search_query}) AND ({cat_filter})"

    url = (f"https://export.arxiv.org/api/query?"
           f"search_query={urllib.parse.quote(search_query)}"
           f"&start=0&max_results={max_results}"
           f"&sortBy=relevance&sortOrder=descending")

    data = _get(url, timeout=20)
    if isinstance(data, dict) and "error" in data:
        return data

    return _parse_arxiv_atom(data)


def arxiv_lookup(arxiv_id):
    """Look up a specific arXiv paper by ID."""
    _rate_limit("arxiv")
    clean_id = arxiv_id.replace("arXiv:", "").strip()
    url = f"https://export.arxiv.org/api/query?id_list={clean_id}"
    data = _get(url, timeout=15)
    if isinstance(data, dict) and "error" in data:
        return data
    results = _parse_arxiv_atom(data)
    return results[0] if results else {"error": "Not found"}


def _parse_arxiv_atom(xml_text):
    """Parse arXiv Atom XML into structured results."""
    ns = {
        "atom": "http://www.w3.org/2005/Atom",
        "arxiv": "http://arxiv.org/schemas/atom",
    }
    try:
        root = ET.fromstring(xml_text)
    except ET.ParseError:
        return [{"error": "Failed to parse arXiv XML"}]

    results = []
    for entry in root.findall("atom:entry", ns):
        title_el = entry.find("atom:title", ns)
        summary_el = entry.find("atom:summary", ns)
        published_el = entry.find("atom:published", ns)
        updated_el = entry.find("atom:updated", ns)

        authors = []
        for author_el in entry.findall("atom:author", ns):
            name_el = author_el.find("atom:name", ns)
            if name_el is not None and name_el.text:
                authors.append(name_el.text.strip())

        categories = []
        for cat_el in entry.findall("atom:category", ns):
            term = cat_el.get("term", "")
            if term:
                categories.append(term)

        links = {}
        for link_el in entry.findall("atom:link", ns):
            rel = link_el.get("rel", "")
            href = link_el.get("href", "")
            link_type = link_el.get("type", "")
            if link_type == "application/pdf" or rel == "related":
                links["pdf"] = href
            elif rel == "alternate":
                links["abstract"] = href

        # Extract arXiv ID from the entry id
        id_el = entry.find("atom:id", ns)
        arxiv_id = ""
        if id_el is not None and id_el.text:
            arxiv_id = id_el.text.strip().split("/abs/")[-1]

        title = title_el.text.strip().replace("\n", " ") if title_el is not None and title_el.text else ""
        abstract = summary_el.text.strip() if summary_el is not None and summary_el.text else ""

        results.append({
            "source": "arxiv",
            "arxiv_id": arxiv_id,
            "title": title,
            "authors": authors,
            "abstract": abstract,
            "categories": categories,
            "published": (published_el.text[:10] if published_el is not None and published_el.text else ""),
            "updated": (updated_el.text[:10] if updated_el is not None and updated_el.text else ""),
            "links": links,
        })

    return results


# ── Semantic Scholar API ───────────────────────────────────────

def _s2_headers():
    """Get Semantic Scholar headers with optional API key."""
    headers = {}
    key = os.environ.get("S2_API_KEY", "")
    if not key:
        env_path = os.path.join(os.path.dirname(__file__), "..", ".env")
        try:
            with open(env_path) as f:
                for line in f:
                    if line.strip().startswith("S2_API_KEY="):
                        key = line.strip().split("=", 1)[1]
                        break
        except FileNotFoundError:
            pass
    if key:
        headers["x-api-key"] = key
    return headers


S2_FIELDS = "paperId,externalIds,title,abstract,authors,year,citationCount,referenceCount,openAccessPdf,fieldsOfStudy,publicationTypes,journal"


def s2_search(query, max_results=20):
    """Search Semantic Scholar for papers."""
    _rate_limit("semanticscholar")
    q = urllib.parse.quote(query)
    url = f"https://api.semanticscholar.org/graph/v1/paper/search?query={q}&limit={max_results}&fields={S2_FIELDS}"
    data = _get(url, headers=_s2_headers())
    if isinstance(data, dict) and "error" in data:
        return [data]
    papers = data.get("data", [])
    return [_normalize_s2(p) for p in papers]


def s2_paper(paper_id):
    """Get a specific paper from Semantic Scholar by ID (S2 ID, DOI, arXiv:ID, etc.)."""
    _rate_limit("semanticscholar")
    url = f"https://api.semanticscholar.org/graph/v1/paper/{urllib.parse.quote(paper_id)}?fields={S2_FIELDS}"
    data = _get(url, headers=_s2_headers())
    if isinstance(data, dict) and "error" in data:
        return data
    return _normalize_s2(data)


def s2_citations(paper_id, max_results=50):
    """Get papers that cite a given paper."""
    _rate_limit("semanticscholar")
    url = (f"https://api.semanticscholar.org/graph/v1/paper/{urllib.parse.quote(paper_id)}"
           f"/citations?fields={S2_FIELDS}&limit={max_results}")
    data = _get(url, headers=_s2_headers())
    if isinstance(data, dict) and "error" in data:
        return [data]
    return [_normalize_s2(c.get("citingPaper", {})) for c in data.get("data", []) if c.get("citingPaper")]


def s2_references(paper_id, max_results=50):
    """Get papers referenced by a given paper."""
    _rate_limit("semanticscholar")
    url = (f"https://api.semanticscholar.org/graph/v1/paper/{urllib.parse.quote(paper_id)}"
           f"/references?fields={S2_FIELDS}&limit={max_results}")
    data = _get(url, headers=_s2_headers())
    if isinstance(data, dict) and "error" in data:
        return [data]
    return [_normalize_s2(r.get("citedPaper", {})) for r in data.get("data", []) if r.get("citedPaper")]


def s2_recommendations(paper_id, max_results=20):
    """Get recommended papers based on a seed paper."""
    _rate_limit("semanticscholar")
    url = (f"https://api.semanticscholar.org/recommendations/v1/papers/forpaper/{urllib.parse.quote(paper_id)}"
           f"?fields={S2_FIELDS}&limit={max_results}")
    data = _get(url, headers=_s2_headers())
    if isinstance(data, dict) and "error" in data:
        return [data]
    return [_normalize_s2(p) for p in data.get("recommendedPapers", [])]


def _normalize_s2(paper):
    """Normalize Semantic Scholar paper to common format."""
    if not paper or not paper.get("paperId"):
        return {"error": "Empty paper"}
    ext_ids = paper.get("externalIds", {}) or {}
    authors = [a.get("name", "") for a in (paper.get("authors") or [])]
    oa = paper.get("openAccessPdf") or {}
    return {
        "source": "semanticscholar",
        "s2_id": paper.get("paperId", ""),
        "doi": ext_ids.get("DOI", ""),
        "arxiv_id": ext_ids.get("ArXiv", ""),
        "title": paper.get("title", ""),
        "authors": authors,
        "abstract": paper.get("abstract", ""),
        "year": paper.get("year"),
        "citation_count": paper.get("citationCount", 0),
        "reference_count": paper.get("referenceCount", 0),
        "fields_of_study": paper.get("fieldsOfStudy") or [],
        "publication_types": paper.get("publicationTypes") or [],
        "journal": (paper.get("journal") or {}).get("name", ""),
        "open_access_url": oa.get("url", ""),
    }


# ── OpenAlex API ───────────────────────────────────────────────

def _openalex_headers():
    """Get OpenAlex headers with optional API key."""
    headers = {}
    key = os.environ.get("OPENALEX_API_KEY", "")
    if not key:
        env_path = os.path.join(os.path.dirname(__file__), "..", ".env")
        try:
            with open(env_path) as f:
                for line in f:
                    if line.strip().startswith("OPENALEX_API_KEY="):
                        key = line.strip().split("=", 1)[1]
                        break
        except FileNotFoundError:
            pass
    if key:
        headers["Authorization"] = f"Bearer {key}"
    return headers


def openalex_search(query, max_results=20):
    """Search OpenAlex for works."""
    _rate_limit("openalex")
    q = urllib.parse.quote(query)
    url = (f"https://api.openalex.org/works?search={q}"
           f"&per_page={max_results}"
           f"&mailto=mischa@thisness.us")
    data = _get(url, headers=_openalex_headers())
    if isinstance(data, dict) and "error" in data:
        return [data]
    results = data.get("results", [])
    return [_normalize_openalex(w) for w in results]


def openalex_lookup(doi=None, openalex_id=None):
    """Look up a specific work in OpenAlex."""
    _rate_limit("openalex")
    if doi:
        url = f"https://api.openalex.org/works/doi:{doi}?mailto=mischa@thisness.us"
    elif openalex_id:
        url = f"https://api.openalex.org/works/{openalex_id}?mailto=mischa@thisness.us"
    else:
        return {"error": "Need doi or openalex_id"}
    data = _get(url, headers=_openalex_headers())
    if isinstance(data, dict) and "error" in data:
        return data
    return _normalize_openalex(data)


def _normalize_openalex(work):
    """Normalize OpenAlex work to common format."""
    if not work or not work.get("id"):
        return {"error": "Empty work"}
    authorships = work.get("authorships", [])
    authors = [a.get("author", {}).get("display_name", "") for a in authorships]
    institutions = []
    for a in authorships:
        for inst in a.get("institutions", []):
            name = inst.get("display_name", "")
            if name and name not in institutions:
                institutions.append(name)

    # Reconstruct abstract from inverted index
    abstract = ""
    inv_idx = work.get("abstract_inverted_index")
    if inv_idx:
        positions = []
        for word, pos_list in inv_idx.items():
            for pos in pos_list:
                positions.append((pos, word))
        positions.sort()
        abstract = " ".join(w for _, w in positions)

    topics = []
    for t in work.get("topics", []):
        topics.append({
            "name": t.get("display_name", ""),
            "score": t.get("score", 0),
        })

    oa = work.get("open_access", {}) or {}
    best_oa = work.get("best_oa_location", {}) or {}

    return {
        "source": "openalex",
        "openalex_id": work.get("id", ""),
        "doi": (work.get("doi") or "").replace("https://doi.org/", ""),
        "title": work.get("title", ""),
        "authors": authors,
        "institutions": institutions,
        "abstract": abstract,
        "year": work.get("publication_year"),
        "citation_count": work.get("cited_by_count", 0),
        "reference_count": len(work.get("referenced_works", [])),
        "topics": topics[:5],
        "type": work.get("type", ""),
        "is_open_access": oa.get("is_oa", False),
        "open_access_url": best_oa.get("pdf_url") or best_oa.get("landing_page_url") or "",
    }


# ── Crossref API ───────────────────────────────────────────────

def crossref_search(query, max_results=20):
    """Search Crossref for works."""
    _rate_limit("crossref")
    q = urllib.parse.quote(query)
    url = (f"https://api.crossref.org/works?query={q}"
           f"&rows={max_results}"
           f"&mailto=mischa@thisness.us")
    data = _get(url)
    if isinstance(data, dict) and "error" in data:
        return [data]
    items = data.get("message", {}).get("items", [])
    return [_normalize_crossref(item) for item in items]


def crossref_lookup(doi):
    """Look up a work by DOI in Crossref."""
    _rate_limit("crossref")
    url = f"https://api.crossref.org/works/{urllib.parse.quote(doi)}?mailto=mischa@thisness.us"
    data = _get(url)
    if isinstance(data, dict) and "error" in data:
        return data
    return _normalize_crossref(data.get("message", {}))


def _normalize_crossref(item):
    """Normalize Crossref item to common format."""
    if not item:
        return {"error": "Empty item"}
    title_list = item.get("title", [])
    title = title_list[0] if title_list else ""
    authors = []
    for a in item.get("author", []):
        given = a.get("given", "")
        family = a.get("family", "")
        authors.append(f"{given} {family}".strip())

    abstract = item.get("abstract", "")
    # Crossref abstracts sometimes have JATS XML tags
    if abstract:
        import re
        abstract = re.sub(r"<[^>]+>", "", abstract).strip()

    published = item.get("published-print") or item.get("published-online") or {}
    date_parts = published.get("date-parts", [[]])[0]
    year = date_parts[0] if date_parts else None

    return {
        "source": "crossref",
        "doi": item.get("DOI", ""),
        "title": title,
        "authors": authors,
        "abstract": abstract,
        "year": year,
        "citation_count": item.get("is-referenced-by-count", 0),
        "reference_count": item.get("references-count", 0),
        "type": item.get("type", ""),
        "container_title": (item.get("container-title") or [""])[0],
        "publisher": item.get("publisher", ""),
    }


# ── Unified sweep ──────────────────────────────────────────────

def sweep(query, max_per_source=15, categories=None):
    """Search all sources, deduplicate by DOI/arXiv ID, return merged results."""
    all_results = []
    errors = []

    # arXiv
    try:
        arxiv_results = arxiv_search(query, max_results=max_per_source, categories=categories)
        if isinstance(arxiv_results, list):
            all_results.extend(arxiv_results)
    except Exception as e:
        errors.append(f"arXiv: {e}")

    # Semantic Scholar
    try:
        s2_results = s2_search(query, max_results=max_per_source)
        if isinstance(s2_results, list):
            all_results.extend(s2_results)
    except Exception as e:
        errors.append(f"S2: {e}")

    # OpenAlex
    try:
        oa_results = openalex_search(query, max_results=max_per_source)
        if isinstance(oa_results, list):
            all_results.extend(oa_results)
    except Exception as e:
        errors.append(f"OpenAlex: {e}")

    # Crossref
    try:
        cr_results = crossref_search(query, max_results=max_per_source)
        if isinstance(cr_results, list):
            all_results.extend(cr_results)
    except Exception as e:
        errors.append(f"Crossref: {e}")

    # Deduplicate by DOI and arXiv ID
    seen_doi = set()
    seen_arxiv = set()
    deduped = []
    for r in all_results:
        if "error" in r:
            continue
        doi = r.get("doi", "")
        arxiv_id = r.get("arxiv_id", "")
        if doi and doi in seen_doi:
            continue
        if arxiv_id and arxiv_id in seen_arxiv:
            continue
        if doi:
            seen_doi.add(doi)
        if arxiv_id:
            seen_arxiv.add(arxiv_id)
        deduped.append(r)

    # Sort by citation count (descending), then year (descending)
    deduped.sort(key=lambda r: (-(r.get("citation_count") or 0), -(r.get("year") or 0)))

    return {
        "query": query,
        "total_raw": len(all_results),
        "total_deduped": len(deduped),
        "errors": errors,
        "results": deduped,
    }


# ── CLI ────────────────────────────────────────────────────────

def main():
    if len(sys.argv) < 2:
        print(__doc__)
        sys.exit(1)

    cmd = sys.argv[1]

    if cmd == "search":
        if len(sys.argv) < 3:
            print("Usage: scholarly-search.py search <query> [--source arxiv|semanticscholar|openalex|crossref] [--max N]", file=sys.stderr)
            sys.exit(1)
        query = sys.argv[2]
        source = None
        max_results = 20
        if "--source" in sys.argv:
            idx = sys.argv.index("--source")
            if idx + 1 < len(sys.argv):
                source = sys.argv[idx + 1]
        if "--max" in sys.argv:
            idx = sys.argv.index("--max")
            if idx + 1 < len(sys.argv):
                max_results = int(sys.argv[idx + 1])

        if source == "arxiv":
            results = arxiv_search(query, max_results)
        elif source == "semanticscholar":
            results = s2_search(query, max_results)
        elif source == "openalex":
            results = openalex_search(query, max_results)
        elif source == "crossref":
            results = crossref_search(query, max_results)
        else:
            results = sweep(query, max_per_source=max_results)
        print(json.dumps(results, indent=2))

    elif cmd == "citations":
        if len(sys.argv) < 3:
            print("Usage: scholarly-search.py citations <paper_id>", file=sys.stderr)
            sys.exit(1)
        paper_id = sys.argv[2]
        max_results = 50
        if "--max" in sys.argv:
            idx = sys.argv.index("--max")
            if idx + 1 < len(sys.argv):
                max_results = int(sys.argv[idx + 1])
        results = s2_citations(paper_id, max_results)
        print(json.dumps(results, indent=2))

    elif cmd == "references":
        if len(sys.argv) < 3:
            print("Usage: scholarly-search.py references <paper_id>", file=sys.stderr)
            sys.exit(1)
        paper_id = sys.argv[2]
        max_results = 50
        if "--max" in sys.argv:
            idx = sys.argv.index("--max")
            if idx + 1 < len(sys.argv):
                max_results = int(sys.argv[idx + 1])
        results = s2_references(paper_id, max_results)
        print(json.dumps(results, indent=2))

    elif cmd == "related":
        if len(sys.argv) < 3:
            print("Usage: scholarly-search.py related <paper_id>", file=sys.stderr)
            sys.exit(1)
        paper_id = sys.argv[2]
        results = s2_recommendations(paper_id)
        print(json.dumps(results, indent=2))

    elif cmd == "lookup":
        doi = None
        arxiv_id = None
        if "--doi" in sys.argv:
            idx = sys.argv.index("--doi")
            if idx + 1 < len(sys.argv):
                doi = sys.argv[idx + 1]
        if "--arxiv" in sys.argv:
            idx = sys.argv.index("--arxiv")
            if idx + 1 < len(sys.argv):
                arxiv_id = sys.argv[idx + 1]
        if doi:
            # Get from multiple sources
            results = {}
            results["crossref"] = crossref_lookup(doi)
            results["semanticscholar"] = s2_paper(f"DOI:{doi}")
            results["openalex"] = openalex_lookup(doi=doi)
            print(json.dumps(results, indent=2))
        elif arxiv_id:
            results = {}
            results["arxiv"] = arxiv_lookup(arxiv_id)
            results["semanticscholar"] = s2_paper(f"ArXiv:{arxiv_id}")
            print(json.dumps(results, indent=2))
        else:
            print("Usage: scholarly-search.py lookup --doi <DOI> | --arxiv <ID>", file=sys.stderr)
            sys.exit(1)

    elif cmd == "sweep":
        if len(sys.argv) < 3:
            print("Usage: scholarly-search.py sweep <query> [--max N] [--categories cat1,cat2]", file=sys.stderr)
            sys.exit(1)
        query = sys.argv[2]
        max_results = 15
        categories = None
        if "--max" in sys.argv:
            idx = sys.argv.index("--max")
            if idx + 1 < len(sys.argv):
                max_results = int(sys.argv[idx + 1])
        if "--categories" in sys.argv:
            idx = sys.argv.index("--categories")
            if idx + 1 < len(sys.argv):
                categories = sys.argv[idx + 1].split(",")
        results = sweep(query, max_per_source=max_results, categories=categories)
        print(json.dumps(results, indent=2))

    else:
        print(f"Unknown command: {cmd}", file=sys.stderr)
        print("Commands: search, citations, references, related, lookup, sweep", file=sys.stderr)
        sys.exit(1)


if __name__ == "__main__":
    main()
