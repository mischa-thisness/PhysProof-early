#!/usr/bin/env python3
"""
Unified scholarly literature search & full-text acquisition for PhysProof.

Integrates Tier 1 capabilities from the Science plugin with PhysProof's unified
multi-source pipeline:
  1. Semantic Scholar (S2) — 200M+ papers, citation graphs, TLDR, recommendations
  2. arXiv — preprints in physics/math/CS/q-bio, field-scoped search, PDF/HTML5 & TeX source download
  3. Crossref — 150M+ DOIs, authoritative publication metadata
  4. OpenAlex — 250M+ works, 2-step entity resolution, filtering/sampling, %PDF- verified OA downloads
  5. Europe PMC — 40M+ life/physical-bio records, full-text JATS XML & plain-text extraction, citations
  6. PubMed / NCBI Entrez & PMC BioC — ESearch/EFetch/ELink/ESummary/ESpell/EGQuery/ECitMatch & BioC full text
  7. bioRxiv / medRxiv — preprint DOI resolution (with version history & published DOI links) and date sweeps

Rate limits are enforced across processes via `fcntl.flock` file locks in `/tmp/physproof-rate-*.lock`
plus `time.monotonic()` pacing and exponential backoff on HTTP 429 / 5xx responses.

Usage:
    # Multi-source search (queries S2 + arXiv + OpenAlex + EuropePMC + PubMed, deduplicates)
    python3 scripts/scholarly-search.py search "Wilson lattice gauge theory mass gap"

    # Search a specific source
    python3 scripts/scholarly-search.py search --source pubmed "gap gene mutual information Drosophila"

    # Look up a specific paper by DOI, arXiv ID, PMID, PMCID, or S2 ID
    python3 scripts/scholarly-search.py lookup "10.1073/pnas.1315642110"
    python3 scripts/scholarly-search.py lookup "PMC3799354"
    python3 scripts/scholarly-search.py lookup "PMID:29328916"
    python3 scripts/scholarly-search.py lookup "arXiv:1201.0198"

    # Fetch full text (Europe PMC JATS XML -> plain text, PMC BioC JSON, or arXiv HTML5)
    python3 scripts/scholarly-search.py fulltext "PMC3799354"

    # Download verified PDF (arXiv, Europe PMC, or OpenAlex OA)
    python3 scripts/scholarly-search.py download-pdf "PMC3799354" -o /tmp/dubuis2013.pdf

    # Download arXiv TeX e-print source bundle
    python3 scripts/scholarly-search.py download-source "arXiv:1201.0198" -o /tmp/dubuis_src

    # Two-step OpenAlex entity resolution & filtering
    python3 scripts/scholarly-search.py resolve authors "William Bialek"
    python3 scripts/scholarly-search.py filter --entity works --filter "authorships.author.id:A5020471449,publication_year:>2010"

    # PubMed cross-database links (gene, protein, taxonomy, structure, pubmed) & citation matching
    python3 scripts/scholarly-search.py elink "29328916" --db protein
    python3 scripts/scholarly-search.py match-citations "PNAS|2013|110|16301|Dubuis|ref1|"

    # Self-test (deterministic unit tests for parsers, rate limiter, and query builders)
    python3 scripts/scholarly-search.py --self-test
"""

from __future__ import annotations

import argparse
import fcntl
import gzip
import hashlib
import io
import json
import os
import re
import sys
import tarfile
import time
import urllib.error
import urllib.parse
import urllib.request
import xml.etree.ElementTree as ET
from pathlib import Path
from typing import Any


# ---------------------------------------------------------------------------
# Environment / Credential Loader (zero-leak: never prints secret values)
# ---------------------------------------------------------------------------

def _load_env_vars() -> dict[str, str]:
    """Load optional API credentials from ~/.env and repo .env without logging values."""
    env: dict[str, str] = {}
    candidates = [
        Path.home() / ".env",
        Path(__file__).resolve().parent.parent / ".env",
    ]
    for path in candidates:
        try:
            if not path.is_file():
                continue
            for raw_line in path.read_text(encoding="utf-8", errors="ignore").splitlines():
                line = raw_line.strip()
                if not line or line.startswith("#") or "=" not in line:
                    continue
                if line.startswith("export "):
                    line = line[len("export "):].strip()
                k, _, v = line.partition("=")
                k = k.strip()
                v = v.strip().strip("'").strip('"')
                if k and v and k not in env:
                    env[k] = v
        except OSError:
            continue
    for k in ("USER_EMAIL", "NCBI_API_KEY", "OPENALEX_API_KEY", "S2_API_KEY"):
        if os.environ.get(k):
            env[k] = os.environ[k]
    return env


_ENV = _load_env_vars()
USER_EMAIL = _ENV.get("USER_EMAIL", "mischa@thisness.us")
NCBI_API_KEY = _ENV.get("NCBI_API_KEY", "")
OPENALEX_API_KEY = _ENV.get("OPENALEX_API_KEY", "")
S2_API_KEY = _ENV.get("S2_API_KEY", "")


# ---------------------------------------------------------------------------
# Cross-process Rate-limited HTTP Client (`fcntl.flock` + `time.monotonic()`)
# ---------------------------------------------------------------------------

USER_AGENT = f"PhysProof-ScholarlySearch/2.0 (https://physproof.org; mailto:{USER_EMAIL})"
BROWSER_USER_AGENT = (
    "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 "
    "(KHTML, like Gecko) Chrome/124.0.0.0 Safari/537.36"
)

_MIN_INTERVALS: dict[str, float] = {
    "s2": 1.1,
    "arxiv": 3.1,
    "crossref": 0.5,
    "openalex": 0.12,
    "europepmc": 0.35,
    "pubmed": 0.12 if NCBI_API_KEY else 0.35,
    "biorxiv": 0.5,
}

_last_request: dict[str, float] = {}
_LOCK_DIR = Path("/tmp")


def _rate_limit(source: str) -> None:
    """Enforce per-source rate limits across concurrent processes via fcntl.flock."""
    interval = _MIN_INTERVALS.get(source, 0.5)
    lock_path = _LOCK_DIR / f"physproof-rate-{source}.lock"
    try:
        lock_path.touch(exist_ok=True)
        with open(lock_path, "r+", encoding="utf-8") as lf:
            fcntl.flock(lf.fileno(), fcntl.LOCK_EX)
            try:
                content = lf.read().strip()
                last_mono = float(content) if content else 0.0
            except ValueError:
                last_mono = 0.0
            now_mono = time.monotonic()
            wait = interval - (now_mono - last_mono)
            if 0 < wait <= 30.0:
                time.sleep(wait)
            new_mono = time.monotonic()
            lf.seek(0)
            lf.truncate()
            lf.write(f"{new_mono:.6f}\n")
            lf.flush()
            _last_request[source] = new_mono
            fcntl.flock(lf.fileno(), fcntl.LOCK_UN)
    except OSError:
        # Fallback to in-process monotonic limiter if /tmp lock is unavailable
        now_mono = time.monotonic()
        last = _last_request.get(source, 0.0)
        wait = interval - (now_mono - last)
        if wait > 0:
            time.sleep(wait)
        _last_request[source] = time.monotonic()


def _build_headers(source: str, accept: str) -> dict[str, str]:
    headers = {"User-Agent": USER_AGENT, "Accept": accept}
    if source == "s2" and S2_API_KEY:
        headers["x-api-key"] = S2_API_KEY
    return headers


def _request_with_retry(
    url: str,
    source: str,
    accept: str = "application/json",
    timeout: int = 25,
    max_retries: int = 3,
    data: bytes | None = None,
) -> tuple[bytes, dict[str, str], int] | None:
    """Execute HTTP request with cross-process rate limiting and exponential backoff on 429/5xx."""
    headers = _build_headers(source, accept)
    for attempt in range(max_retries):
        _rate_limit(source)
        req = urllib.request.Request(url, data=data, headers=headers)
        try:
            with urllib.request.urlopen(req, timeout=timeout) as resp:
                body = resp.read()
                resp_headers = {k.lower(): v for k, v in resp.headers.items()}
                return body, resp_headers, resp.status
        except urllib.error.HTTPError as e:
            if e.code in (429, 500, 502, 503, 504) and attempt < max_retries - 1:
                retry_after = e.headers.get("Retry-After") if e.headers else None
                try:
                    delay = float(retry_after) if retry_after else (2.0 ** attempt) * 1.5
                except ValueError:
                    delay = (2.0 ** attempt) * 1.5
                time.sleep(min(delay, 15.0))
                continue
            if e.code == 404:
                return None
            print(f"  [{source}] HTTP {e.code} for {url[:100]}", file=sys.stderr)
            return None
        except (urllib.error.URLError, TimeoutError, OSError) as e:
            if attempt < max_retries - 1:
                time.sleep((2.0 ** attempt) * 1.0)
                continue
            print(f"  [{source}] Network error: {e}", file=sys.stderr)
            return None
    return None


def _fetch_json(url: str, source: str, timeout: int = 25) -> dict | list | None:
    res = _request_with_retry(url, source, accept="application/json", timeout=timeout)
    if not res:
        return None
    body, _, _ = res
    try:
        return json.loads(body.decode("utf-8", errors="replace"))
    except json.JSONDecodeError as e:
        print(f"  [{source}] JSON decode error: {e}", file=sys.stderr)
        return None


def _fetch_xml(url: str, source: str, timeout: int = 25) -> ET.Element | None:
    res = _request_with_retry(url, source, accept="application/xml, text/xml", timeout=timeout)
    if not res:
        return None
    body, _, _ = res
    try:
        return ET.fromstring(body.decode("utf-8", errors="replace"))
    except ET.ParseError as e:
        print(f"  [{source}] XML parse error: {e}", file=sys.stderr)
        return None


def _fetch_text(url: str, source: str, accept: str = "text/plain, text/html, application/xml", timeout: int = 25) -> str | None:
    res = _request_with_retry(url, source, accept=accept, timeout=timeout)
    if not res:
        return None
    body, _, _ = res
    return body.decode("utf-8", errors="replace")


# ---------------------------------------------------------------------------
# 1. Semantic Scholar (S2) API
# ---------------------------------------------------------------------------

S2_BASE = "https://api.semanticscholar.org/graph/v1"
S2_FIELDS = "paperId,externalIds,title,authors,year,venue,citationCount,influentialCitationCount,isOpenAccess,openAccessPdf,abstract,tldr,fieldsOfStudy,publicationTypes"
S2_CITE_FIELDS = "paperId,externalIds,title,authors,year,venue,citationCount,influentialCitationCount,isOpenAccess,abstract"


def s2_search(query: str, limit: int = 10, year: str | None = None,
              fields_of_study: str | None = None) -> list[dict]:
    """Search Semantic Scholar for papers matching query."""
    params: dict[str, Any] = {
        "query": query,
        "limit": min(limit, 100),
        "fields": S2_FIELDS,
    }
    if year:
        params["year"] = year
    if fields_of_study:
        params["fieldsOfStudy"] = fields_of_study
    url = f"{S2_BASE}/paper/search?{urllib.parse.urlencode(params)}"
    data = _fetch_json(url, "s2")
    if not data or not isinstance(data, dict) or "data" not in data:
        return []
    return [_s2_to_common(p) for p in data["data"] if p]


def s2_lookup(identifier: str) -> dict | None:
    """Look up a single paper on Semantic Scholar."""
    s2_id = _normalize_s2_id(identifier)
    url = f"{S2_BASE}/paper/{urllib.parse.quote(s2_id, safe=':')}?fields={S2_FIELDS}"
    data = _fetch_json(url, "s2")
    if not data or not isinstance(data, dict) or "paperId" not in data:
        return None
    return _s2_to_common(data)


s2_paper = s2_lookup


def s2_citations(identifier: str, limit: int = 20) -> list[dict]:
    """Get papers that CITE the given paper (forward citations)."""
    s2_id = _normalize_s2_id(identifier)
    params = {"fields": S2_CITE_FIELDS, "limit": min(limit, 100)}
    url = f"{S2_BASE}/paper/{urllib.parse.quote(s2_id, safe=':')}/citations?{urllib.parse.urlencode(params)}"
    data = _fetch_json(url, "s2")
    if not data or not isinstance(data, dict) or "data" not in data:
        return []
    results = []
    for item in data["data"]:
        citing = item.get("citingPaper")
        if citing and citing.get("title"):
            results.append(_s2_to_common(citing))
    results.sort(key=lambda x: x.get("citation_count") or 0, reverse=True)
    return results


def s2_references(identifier: str, limit: int = 20) -> list[dict]:
    """Get papers that the given paper CITES (backward references)."""
    s2_id = _normalize_s2_id(identifier)
    params = {"fields": S2_CITE_FIELDS, "limit": min(limit, 100)}
    url = f"{S2_BASE}/paper/{urllib.parse.quote(s2_id, safe=':')}/references?{urllib.parse.urlencode(params)}"
    data = _fetch_json(url, "s2")
    if not data or not isinstance(data, dict) or "data" not in data:
        return []
    results = []
    for item in data["data"]:
        cited = item.get("citedPaper")
        if cited and cited.get("title"):
            results.append(_s2_to_common(cited))
    results.sort(key=lambda x: x.get("citation_count") or 0, reverse=True)
    return results


def s2_recommendations(identifier: str, limit: int = 10) -> list[dict]:
    """Get recommended similar papers from Semantic Scholar."""
    paper = s2_lookup(identifier)
    if not paper or not paper.get("s2_id"):
        return []
    s2_id = paper["s2_id"]
    params = {"fields": S2_CITE_FIELDS, "limit": min(limit, 100)}
    url = f"https://api.semanticscholar.org/recommendations/v1/papers/forpaper/{s2_id}?{urllib.parse.urlencode(params)}"
    data = _fetch_json(url, "s2")
    if not data or not isinstance(data, dict) or "recommendedPapers" not in data:
        return []
    return [_s2_to_common(p) for p in data["recommendedPapers"] if p and p.get("title")]


def _normalize_s2_id(identifier: str) -> str:
    """Convert various identifier formats to S2 query format."""
    identifier = identifier.strip()
    if identifier.startswith(("DOI:", "ARXIV:", "PMID:", "PMCID:", "CorpusId:", "URL:")):
        return identifier
    if identifier.lower().startswith("arxiv:"):
        return f"ARXIV:{identifier[6:]}"
    if identifier.lower().startswith("pmid:"):
        return f"PMID:{identifier[5:].strip()}"
    if identifier.upper().startswith("PMC") and identifier[3:].isdigit():
        return f"PMCID:{identifier.upper()}"
    if identifier.startswith("10.") and "/" in identifier:
        return f"DOI:{identifier}"
    if re.match(r"^\d{4}\.\d{4,5}(v\d+)?$", identifier):
        return f"ARXIV:{identifier}"
    if re.match(r"^[a-z-]+/\d{7}$", identifier):
        return f"ARXIV:{identifier}"
    return identifier


def _s2_to_common(p: dict) -> dict:
    """Normalize Semantic Scholar paper object to common format."""
    ext = p.get("externalIds") or {}
    authors = [a.get("name", "") for a in (p.get("authors") or []) if a.get("name")]
    tldr_obj = p.get("tldr")
    tldr = tldr_obj.get("text") if isinstance(tldr_obj, dict) else None
    oa_pdf = p.get("openAccessPdf")
    pdf_url = oa_pdf.get("url") if isinstance(oa_pdf, dict) else None

    return {
        "source": "s2",
        "s2_id": p.get("paperId"),
        "doi": ext.get("DOI"),
        "arxiv_id": ext.get("ArXiv"),
        "pmid": str(ext.get("PubMed")) if ext.get("PubMed") else None,
        "pmcid": str(ext.get("PubMedCentral")) if ext.get("PubMedCentral") else None,
        "title": p.get("title"),
        "authors": authors,
        "year": p.get("year"),
        "venue": p.get("venue") or "",
        "citation_count": p.get("citationCount"),
        "influential_citations": p.get("influentialCitationCount"),
        "is_open_access": p.get("isOpenAccess"),
        "open_access_pdf": pdf_url,
        "abstract": p.get("abstract"),
        "tldr": tldr,
        "fields": p.get("fieldsOfStudy") or [],
    }


# ---------------------------------------------------------------------------
# 2. arXiv API (Search, Lookup, PDF/HTML5 Download, TeX Source Bundle)
# ---------------------------------------------------------------------------

ARXIV_BASE = "https://export.arxiv.org/api/query"
ARXIV_NS = {
    "atom": "http://www.w3.org/2005/Atom",
    "arxiv": "http://arxiv.org/schemas/atom",
}
_ARXIV_FIELD_RE = re.compile(r"\b(?:ti|au|abs|co|jr|cat|rn|id|all):")


def _clean_arxiv_id(arxiv_id: str) -> str:
    aid = arxiv_id.strip()
    if aid.lower().startswith("arxiv:"):
        aid = aid[6:].strip()
    return aid


def _build_arxiv_search_query(query: str, categories: list[str] | None = None) -> str:
    """Build an arXiv API search_query parameter, preserving explicit field prefixes."""
    q = query.strip()
    if _ARXIV_FIELD_RE.search(q) or any(op in q for op in (" AND ", " OR ", " ANDNOT ")):
        base_q = q
    else:
        words = q.split()
        if len(words) <= 1:
            base_q = f"all:{q}"
        else:
            base_q = " AND ".join(f"all:{w}" for w in words)

    if categories:
        cat_expr = " OR ".join(f"cat:{c.strip()}" for c in categories if c.strip())
        if cat_expr:
            base_q = f"({base_q}) AND ({cat_expr})"
    return base_q


def arxiv_search(
    query: str,
    limit: int = 10,
    sort_by: str = "relevance",
    categories: list[str] | None = None,
) -> list[dict]:
    """Search arXiv for preprints matching query (supports ti:, au:, abs:, cat: prefixes)."""
    sort_map = {
        "relevance": "relevance",
        "date": "submittedDate",
        "updated": "lastUpdatedDate",
    }
    search_query = _build_arxiv_search_query(query, categories=categories)
    params = {
        "search_query": search_query,
        "start": 0,
        "max_results": min(limit, 50),
        "sortBy": sort_map.get(sort_by, "relevance"),
        "sortOrder": "descending",
    }
    url = f"{ARXIV_BASE}?{urllib.parse.urlencode(params)}"
    root = _fetch_xml(url, "arxiv")
    if root is None:
        return []
    return _parse_arxiv_feed(root)


def arxiv_lookup(arxiv_id: str) -> dict | None:
    """Look up a specific arXiv paper by ID."""
    clean_id = re.sub(r"v\d+$", "", _clean_arxiv_id(arxiv_id))
    url = f"{ARXIV_BASE}?id_list={urllib.parse.quote(clean_id)}"
    root = _fetch_xml(url, "arxiv")
    if root is None:
        return None
    entries = _parse_arxiv_feed(root)
    return entries[0] if entries else None


def _parse_arxiv_feed(root: ET.Element) -> list[dict]:
    """Parse Atom XML feed from arXiv API."""
    results = []
    for entry in root.findall("atom:entry", ARXIV_NS):
        title_el = entry.find("atom:title", ARXIV_NS)
        if title_el is None or title_el.text is None:
            continue
        title = re.sub(r"\s+", " ", title_el.text.strip())
        if title == "Error":
            continue

        id_el = entry.find("atom:id", ARXIV_NS)
        raw_id = id_el.text.strip() if id_el is not None and id_el.text else ""
        aid_match = re.search(r"abs/(.+?)(?:v\d+)?$", raw_id)
        aid = aid_match.group(1) if aid_match else raw_id

        authors = []
        for author_el in entry.findall("atom:author", ARXIV_NS):
            name_el = author_el.find("atom:name", ARXIV_NS)
            if name_el is not None and name_el.text:
                authors.append(name_el.text.strip())

        summary_el = entry.find("atom:summary", ARXIV_NS)
        abstract = re.sub(r"\s+", " ", summary_el.text.strip()) if summary_el is not None and summary_el.text else None

        published_el = entry.find("atom:published", ARXIV_NS)
        pub_date = published_el.text.strip() if published_el is not None and published_el.text else None
        year = int(pub_date[:4]) if pub_date and len(pub_date) >= 4 else None

        doi_el = entry.find("arxiv:doi", ARXIV_NS)
        doi = doi_el.text.strip() if doi_el is not None and doi_el.text else None

        jref_el = entry.find("arxiv:journal_ref", ARXIV_NS)
        venue = jref_el.text.strip() if jref_el is not None and jref_el.text else ""

        comment_el = entry.find("arxiv:comment", ARXIV_NS)
        comment = comment_el.text.strip() if comment_el is not None and comment_el.text else None

        pcat_el = entry.find("arxiv:primary_category", ARXIV_NS)
        primary_category = pcat_el.get("term") if pcat_el is not None else None

        categories = []
        for cat_el in entry.findall("atom:category", ARXIV_NS):
            term = cat_el.get("term", "")
            if term:
                categories.append(term)

        pdf_url = f"https://arxiv.org/pdf/{aid}.pdf"
        html_url = f"https://arxiv.org/html/{aid}"
        eprint_url = f"https://export.arxiv.org/e-print/{aid}"

        results.append({
            "source": "arxiv",
            "s2_id": None,
            "doi": doi,
            "arxiv_id": aid,
            "pmid": None,
            "pmcid": None,
            "title": title,
            "authors": authors,
            "year": year,
            "venue": venue or (f"arXiv:{aid}" if aid else ""),
            "comment": comment,
            "primary_category": primary_category,
            "citation_count": None,
            "influential_citations": None,
            "is_open_access": True,
            "open_access_pdf": pdf_url,
            "html_url": html_url,
            "eprint_url": eprint_url,
            "abstract": abstract,
            "tldr": None,
            "fields": categories[:5],
        })
    return results


def arxiv_download_paper(arxiv_id: str, output_path: str, fmt: str = "pdf") -> dict[str, Any]:
    """Download an arXiv paper as PDF (verified %PDF-) or experimental HTML5."""
    clean_id = _clean_arxiv_id(arxiv_id)
    out = Path(output_path)
    out.parent.mkdir(parents=True, exist_ok=True)
    if fmt == "html":
        url = f"https://arxiv.org/html/{urllib.parse.quote(clean_id)}"
        res = _request_with_retry(url, "arxiv", accept="text/html", timeout=35)
        if not res:
            return {"ok": False, "arxiv_id": clean_id, "format": "html", "error": "HTML5 not available on arXiv"}
        body, _, status = res
        out.write_bytes(body)
        return {"ok": True, "arxiv_id": clean_id, "format": "html", "path": str(out), "bytes": len(body), "status": status}

    url = f"https://arxiv.org/pdf/{urllib.parse.quote(clean_id)}.pdf"
    res = _request_with_retry(url, "arxiv", accept="application/pdf", timeout=45)
    if not res:
        return {"ok": False, "arxiv_id": clean_id, "format": "pdf", "error": "Failed to download arXiv PDF"}
    body, _, status = res
    if not body.startswith(b"%PDF-"):
        return {"ok": False, "arxiv_id": clean_id, "format": "pdf", "error": "Response is not a valid %PDF- file"}
    out.write_bytes(body)
    return {"ok": True, "arxiv_id": clean_id, "format": "pdf", "path": str(out), "bytes": len(body), "status": status}


# Bounds for unpacking an e-print tarball. Real arXiv sources are far below
# these; the caps stop a crafted archive from exhausting memory or disk.
ARXIV_SOURCE_MAX_MEMBERS = 5000
ARXIV_SOURCE_MAX_MEMBER_BYTES = 200 * 1024 * 1024
ARXIV_SOURCE_MAX_TOTAL_BYTES = 500 * 1024 * 1024
_TAR_COPY_CHUNK = 1024 * 1024


class ArchiveLimitError(Exception):
    """An archive exceeded the member-count or byte bounds."""


def _safe_extract_tar(
    tf: tarfile.TarFile,
    out_dir: Path,
    max_members: int = ARXIV_SOURCE_MAX_MEMBERS,
    max_member_bytes: int = ARXIV_SOURCE_MAX_MEMBER_BYTES,
    max_total_bytes: int = ARXIV_SOURCE_MAX_TOTAL_BYTES,
) -> tuple[list[str], list[str]]:
    """Write the regular-file members of `tf` under `out_dir`.

    Returns (extracted, skipped) as POSIX paths relative to `out_dir`. Members
    whose resolved path is not inside `out_dir` (absolute names, `..`, or a
    sibling directory that merely shares the prefix), and all links, devices and
    other non-regular members are skipped. Where Python provides
    `tarfile.data_filter` (3.12+, and security backports), each member must also
    pass it. Raises ArchiveLimitError when the member count, a member's size or
    the cumulative size exceeds its bound; files already written are kept.
    """
    root = out_dir.resolve()
    data_filter = getattr(tarfile, "data_filter", None)
    extracted: list[str] = []
    skipped: list[str] = []
    total = 0
    count = 0
    member = tf.next()
    while member is not None:
        count += 1
        if count > max_members:
            raise ArchiveLimitError(f"archive has more than {max_members} members")
        name = member.name
        target = (root / name).resolve()
        if not member.isfile() or not target.is_relative_to(root) or target == root:
            skipped.append(name)
            member = tf.next()
            continue
        if data_filter is not None:
            try:
                data_filter(member, str(root))
            except tarfile.FilterError:
                skipped.append(name)
                member = tf.next()
                continue
        if member.size > max_member_bytes:
            raise ArchiveLimitError(f"member {name!r} is larger than {max_member_bytes} bytes")
        if total + member.size > max_total_bytes:
            raise ArchiveLimitError(f"archive expands to more than {max_total_bytes} bytes")
        src = tf.extractfile(member)
        if src is not None:
            # A member whose path collides with an earlier file or directory
            # ("f" then "f/g", or "d/" then "d") is skipped, not a crash.
            try:
                target.parent.mkdir(parents=True, exist_ok=True)
                dst = open(target, "wb")
            except (FileExistsError, NotADirectoryError, IsADirectoryError):
                src.close()
                skipped.append(name)
                member = tf.next()
                continue
            written = 0
            with src, dst:
                while True:
                    chunk = src.read(_TAR_COPY_CHUNK)
                    if not chunk:
                        break
                    written += len(chunk)
                    if written > max_member_bytes or total + written > max_total_bytes:
                        raise ArchiveLimitError(f"member {name!r} exceeds the extraction bounds")
                    dst.write(chunk)
            total += written
            extracted.append(target.relative_to(root).as_posix())
        member = tf.next()
    return extracted, skipped


def arxiv_download_source(arxiv_id: str, output_dir: str) -> dict[str, Any]:
    """Download and safely unpack the TeX e-print source bundle from export.arxiv.org/e-print/<id>."""
    clean_id = _clean_arxiv_id(arxiv_id)
    out_dir = Path(output_dir)
    out_dir.mkdir(parents=True, exist_ok=True)
    url = f"https://export.arxiv.org/e-print/{urllib.parse.quote(clean_id)}"
    res = _request_with_retry(url, "arxiv", accept="*/*", timeout=45)
    if not res:
        return {"ok": False, "arxiv_id": clean_id, "error": "Failed to fetch e-print source"}
    body, headers, _ = res

    # Case 1: tar archive (gzipped or plain)
    try:
        with tarfile.open(fileobj=io.BytesIO(body), mode="r:*") as tf:
            try:
                extracted_files, skipped = _safe_extract_tar(tf, out_dir)
            except ArchiveLimitError as exc:
                return {"ok": False, "arxiv_id": clean_id, "archive_type": "tar",
                        "output_dir": str(out_dir), "error": f"Refused e-print archive: {exc}"}
            tex_files = [f for f in extracted_files if f.endswith((".tex", ".bbl", ".bib"))]
            return {
                "ok": True,
                "arxiv_id": clean_id,
                "archive_type": "tar",
                "output_dir": str(out_dir),
                "files": extracted_files,
                "tex_files": tex_files,
                "skipped": skipped,
            }
    except tarfile.ReadError:
        pass

    # Case 2: single gzipped TeX file
    if body[:2] == b"\x1f\x8b":
        try:
            with gzip.GzipFile(fileobj=io.BytesIO(body)) as gz:
                decompressed = gz.read(ARXIV_SOURCE_MAX_MEMBER_BYTES + 1)
            if len(decompressed) > ARXIV_SOURCE_MAX_MEMBER_BYTES:
                return {"ok": False, "arxiv_id": clean_id, "archive_type": "gzip-single",
                        "output_dir": str(out_dir),
                        "error": f"Refused e-print: decompresses to more than {ARXIV_SOURCE_MAX_MEMBER_BYTES} bytes"}
            target = out_dir / f"{clean_id.replace('/', '_')}.tex"
            target.write_bytes(decompressed)
            return {
                "ok": True,
                "arxiv_id": clean_id,
                "archive_type": "gzip-single",
                "output_dir": str(out_dir),
                "files": [target.name],
                "tex_files": [target.name],
            }
        except OSError:
            pass

    # Case 3: PDF-only or plain TeX submission
    ext = ".pdf" if body.startswith(b"%PDF-") else ".tex"
    target = out_dir / f"{clean_id.replace('/', '_')}{ext}"
    target.write_bytes(body)
    return {
        "ok": True,
        "arxiv_id": clean_id,
        "archive_type": "raw",
        "output_dir": str(out_dir),
        "files": [target.name],
        "tex_files": [target.name] if ext == ".tex" else [],
    }


# ---------------------------------------------------------------------------
# 3. Crossref API
# ---------------------------------------------------------------------------

CROSSREF_BASE = "https://api.crossref.org/works"


def crossref_search(query: str, limit: int = 10) -> list[dict]:
    """Search Crossref by bibliographic query."""
    params = {
        "query.bibliographic": query,
        "rows": min(limit, 50),
        "mailto": USER_EMAIL,
    }
    url = f"{CROSSREF_BASE}?{urllib.parse.urlencode(params)}"
    data = _fetch_json(url, "crossref")
    if not data or not isinstance(data, dict) or "message" not in data:
        return []
    items = data["message"].get("items", [])
    return [_crossref_to_common(it) for it in items if it]


def crossref_lookup(doi: str) -> dict | None:
    """Look up a specific DOI on Crossref."""
    clean_doi = doi.strip()
    if clean_doi.upper().startswith("DOI:"):
        clean_doi = clean_doi[4:].strip()
    url = f"{CROSSREF_BASE}/{urllib.parse.quote(clean_doi, safe='')}?mailto={urllib.parse.quote(USER_EMAIL)}"
    data = _fetch_json(url, "crossref")
    if not data or not isinstance(data, dict) or "message" not in data:
        return None
    return _crossref_to_common(data["message"])


def _crossref_to_common(m: dict) -> dict:
    """Normalize Crossref work item to common format."""
    titles = m.get("title") or []
    title = titles[0] if titles else None
    if title:
        title = re.sub(r"<[^>]+>", "", title)

    authors = []
    for a in m.get("author") or []:
        family = a.get("family", "")
        given = a.get("given", "")
        if family:
            authors.append(f"{given} {family}".strip() if given else family)

    year = None
    for date_key in ("published-print", "published-online", "issued", "created"):
        dp = (m.get(date_key) or {}).get("date-parts")
        if dp and dp[0] and dp[0][0]:
            year = dp[0][0]
            break

    containers = m.get("container-title") or []
    venue = containers[0] if containers else ""

    abstract = m.get("abstract")
    if abstract:
        abstract = re.sub(r"<[^>]+>", "", abstract).strip()
        abstract = re.sub(r"\s+", " ", abstract)

    pdf_url = None
    for link in m.get("link") or []:
        if link.get("content-type") == "application/pdf":
            pdf_url = link.get("URL")
            break

    return {
        "source": "crossref",
        "s2_id": None,
        "doi": m.get("DOI"),
        "arxiv_id": None,
        "pmid": None,
        "pmcid": None,
        "title": title,
        "authors": authors,
        "year": year,
        "venue": venue,
        "citation_count": m.get("is-referenced-by-count"),
        "influential_citations": None,
        "is_open_access": m.get("is-open-access"),
        "open_access_pdf": pdf_url,
        "abstract": abstract,
        "tldr": None,
        "fields": m.get("subject") or [],
    }


# ---------------------------------------------------------------------------
# 4. OpenAlex API (Search, Lookup, 2-Step Resolve, Filter/Sample, OA PDF)
# ---------------------------------------------------------------------------

OPENALEX_BASE = "https://api.openalex.org"


def _openalex_params(extra: dict[str, Any] | None = None) -> dict[str, Any]:
    params: dict[str, Any] = {"mailto": USER_EMAIL}
    if OPENALEX_API_KEY:
        params["api_key"] = OPENALEX_API_KEY
    if extra:
        params.update(extra)
    return params


def openalex_search(query: str, limit: int = 10) -> list[dict]:
    """Search OpenAlex for works matching query."""
    params = _openalex_params({
        "search": query,
        "per_page": min(limit, 50),
    })
    url = f"{OPENALEX_BASE}/works?{urllib.parse.urlencode(params)}"
    data = _fetch_json(url, "openalex")
    if not data or not isinstance(data, dict) or "results" not in data:
        return []
    return [_openalex_to_common(w) for w in data["results"] if w]


def openalex_lookup(identifier: str) -> dict | None:
    """Look up a single work on OpenAlex by DOI, PMID, PMCID, or OpenAlex ID."""
    ident = identifier.strip()
    if ident.upper().startswith("DOI:"):
        ident = ident[4:].strip()
    if ident.startswith("10."):
        oa_key = f"https://doi.org/{ident}"
    elif ident.lower().startswith("pmid:"):
        oa_key = f"pmid:{ident[5:].strip()}"
    elif ident.upper().startswith("PMC") and ident[3:].isdigit():
        oa_key = f"pmcid:{ident.upper()}"
    elif ident.startswith("W") and ident[1:].isdigit():
        oa_key = ident
    else:
        oa_key = ident
    query_str = urllib.parse.urlencode(_openalex_params())
    url = f"{OPENALEX_BASE}/works/{urllib.parse.quote(oa_key, safe=':/')}?{query_str}"
    data = _fetch_json(url, "openalex")
    if not data or not isinstance(data, dict) or "id" not in data:
        return None
    return _openalex_to_common(data)


def openalex_resolve(entity_type: str, query: str, per_page: int = 5) -> list[dict]:
    """Two-step entity resolution Step 1: resolve human names to OpenAlex IDs."""
    valid_types = {"works", "authors", "sources", "institutions", "topics", "publishers", "funders", "keywords"}
    etype = entity_type.lower().strip()
    if etype not in valid_types:
        raise ValueError(f"Unsupported OpenAlex entity_type '{entity_type}'. Valid: {sorted(valid_types)}")
    params = _openalex_params({
        "search": query,
        "per_page": min(per_page, 25),
        "select": "id,display_name,works_count,cited_by_count",
    })
    url = f"{OPENALEX_BASE}/{etype}?{urllib.parse.urlencode(params)}"
    data = _fetch_json(url, "openalex")
    if not data or not isinstance(data, dict) or "results" not in data:
        return []
    resolved = []
    for item in data["results"]:
        raw_id = item.get("id", "")
        short_id = raw_id.rsplit("/", 1)[-1] if "/" in raw_id else raw_id
        resolved.append({
            "id": short_id,
            "full_id": raw_id,
            "entity_type": etype,
            "display_name": item.get("display_name"),
            "works_count": item.get("works_count"),
            "cited_by_count": item.get("cited_by_count"),
        })
    return resolved


def openalex_get(entity_type: str, entity_id: str, select: str | None = None) -> dict | list | None:
    """Fetch a single OpenAlex entity or up to 50 pipe-separated IDs (e.g. 'W1|W2')."""
    etype = entity_type.lower().strip()
    if "|" in entity_id:
        params = _openalex_params({"filter": f"openalex:{entity_id}", "per_page": 50})
        if select:
            params["select"] = select
        url = f"{OPENALEX_BASE}/{etype}?{urllib.parse.urlencode(params)}"
        data = _fetch_json(url, "openalex")
        return data.get("results", []) if isinstance(data, dict) else None
    params = _openalex_params()
    if select:
        params["select"] = select
    url = f"{OPENALEX_BASE}/{etype}/{urllib.parse.quote(entity_id, safe=':/')}?{urllib.parse.urlencode(params)}"
    return _fetch_json(url, "openalex")


def openalex_filter(
    entity_type: str = "works",
    filter_str: str = "",
    search: str | None = None,
    sort: str | None = None,
    group_by: str | None = None,
    sample: int | None = None,
    seed: int | None = None,
    select: str | None = None,
    limit: int = 25,
) -> dict[str, Any]:
    """Filter, aggregate (`group_by`), or randomly sample (`sample` + `seed`) OpenAlex entities."""
    etype = entity_type.lower().strip()
    params = _openalex_params({"per_page": min(limit, 200)})
    if filter_str:
        params["filter"] = filter_str
    if search:
        params["search"] = search
    if sort:
        params["sort"] = sort
    if group_by:
        params["group_by"] = group_by
    if sample is not None:
        params["sample"] = sample
    if seed is not None:
        params["seed"] = seed
    if select:
        params["select"] = select

    url = f"{OPENALEX_BASE}/{etype}?{urllib.parse.urlencode(params)}"
    data = _fetch_json(url, "openalex")
    if not data or not isinstance(data, dict):
        return {"meta": {}, "results": [], "group_by": []}
    results = data.get("results") or []
    if etype == "works" and not select:
        results = [_openalex_to_common(w) for w in results if w]
    return {
        "meta": data.get("meta") or {},
        "results": results,
        "group_by": data.get("group_by") or [],
    }


def openalex_download_pdf(work_id: str, output_path: str) -> dict[str, Any]:
    """Download an open-access PDF from OpenAlex, checking all candidate locations and %PDF- magic bytes."""
    raw = openalex_get("works", work_id)
    if not raw or not isinstance(raw, dict):
        return {"ok": False, "work_id": work_id, "error": "Work not found on OpenAlex"}

    candidates: list[str] = []
    for loc_key in ("best_oa_location", "primary_location"):
        loc = raw.get(loc_key) or {}
        if loc.get("pdf_url"):
            candidates.append(loc["pdf_url"])
    oa = raw.get("open_access") or {}
    if oa.get("oa_url"):
        candidates.append(oa["oa_url"])
    for loc in raw.get("locations") or []:
        if isinstance(loc, dict) and loc.get("pdf_url"):
            candidates.append(loc["pdf_url"])

    # Deduplicate preserving order
    seen: set[str] = set()
    unique_urls = [u for u in candidates if u and not (u in seen or seen.add(u))]
    if not unique_urls:
        return {"ok": False, "work_id": work_id, "error": "No open-access PDF URL in OpenAlex record"}

    out = Path(output_path)
    out.parent.mkdir(parents=True, exist_ok=True)
    for url in unique_urls:
        for ua in (USER_AGENT, BROWSER_USER_AGENT):
            try:
                _rate_limit("openalex")
                req = urllib.request.Request(url, headers={"User-Agent": ua, "Accept": "application/pdf,*/*"})
                with urllib.request.urlopen(req, timeout=35) as resp:
                    body = resp.read()
                    if body.startswith(b"%PDF-"):
                        out.write_bytes(body)
                        return {
                            "ok": True,
                            "work_id": work_id,
                            "url": url,
                            "path": str(out),
                            "bytes": len(body),
                        }
            except (urllib.error.URLError, TimeoutError, OSError):
                continue
    return {"ok": False, "work_id": work_id, "tried_urls": unique_urls, "error": "No URL returned a valid %PDF- file"}


def openalex_rate_limit() -> dict[str, Any]:
    """Inspect OpenAlex rate-limit response headers."""
    url = f"{OPENALEX_BASE}/works?{urllib.parse.urlencode(_openalex_params({'per_page': 1}))}"
    res = _request_with_retry(url, "openalex", accept="application/json")
    if not res:
        return {"ok": False}
    _, headers, status = res
    return {
        "ok": True,
        "status": status,
        "rate_limit": headers.get("x-ratelimit-limit"),
        "remaining": headers.get("x-ratelimit-remaining"),
        "reset": headers.get("x-ratelimit-reset"),
        "credits_used": headers.get("x-ratelimit-credits-used"),
    }


def _reconstruct_openalex_abstract(inv_idx: dict[str, list[int]] | None) -> str | None:
    if not inv_idx or not isinstance(inv_idx, dict):
        return None
    words: dict[int, str] = {}
    for word, positions in inv_idx.items():
        if isinstance(positions, list):
            for pos in positions:
                if isinstance(pos, int):
                    words[pos] = word
    if not words:
        return None
    return " ".join(words[i] for i in sorted(words))


def _openalex_to_common(w: dict) -> dict:
    """Normalize OpenAlex work object to common format."""
    doi_raw = w.get("doi") or ""
    doi = doi_raw.replace("https://doi.org/", "") if doi_raw.startswith("https://doi.org/") else (doi_raw or None)

    ids = w.get("ids") or {}
    pmid_raw = ids.get("pmid") or ""
    pmid = pmid_raw.rsplit("/", 1)[-1] if pmid_raw else None
    pmcid_raw = ids.get("pmcid") or ""
    pmcid = pmcid_raw.rsplit("/", 1)[-1] if pmcid_raw else None

    authors = []
    for auth in w.get("authorships") or []:
        name = (auth.get("author") or {}).get("display_name")
        if name:
            authors.append(name)

    loc = w.get("primary_location") or {}
    source = loc.get("source") or {}
    venue = source.get("display_name") or ""

    oa = w.get("open_access") or {}
    best_oa = w.get("best_oa_location") or {}
    is_oa = oa.get("is_oa")
    oa_url = best_oa.get("pdf_url") or loc.get("pdf_url") or oa.get("oa_url")

    abstract = _reconstruct_openalex_abstract(w.get("abstract_inverted_index"))

    topics = []
    for t in (w.get("topics") or [])[:5]:
        dn = t.get("display_name")
        if dn:
            topics.append(dn)

    oa_id = w.get("id", "")
    short_oa_id = oa_id.rsplit("/", 1)[-1] if "/" in oa_id else oa_id

    return {
        "source": "openalex",
        "s2_id": None,
        "openalex_id": short_oa_id,
        "doi": doi,
        "arxiv_id": None,
        "pmid": pmid,
        "pmcid": pmcid,
        "title": w.get("display_name") or w.get("title"),
        "authors": authors,
        "year": w.get("publication_year"),
        "venue": venue,
        "citation_count": w.get("cited_by_count"),
        "influential_citations": None,
        "is_open_access": is_oa,
        "open_access_pdf": oa_url,
        "abstract": abstract,
        "tldr": None,
        "fields": topics,
    }


# ---------------------------------------------------------------------------
# 5. Europe PMC API (Search, Lookup, JATS XML / Text Full-Text, PDF, Citations)
# ---------------------------------------------------------------------------

EUROPEPMC_BASE = "https://www.ebi.ac.uk/europepmc/webservices/rest"


def europepmc_search(
    query: str,
    limit: int = 10,
    open_access_only: bool = False,
    sort: str | None = None,
) -> list[dict]:
    """Search Europe PMC with `resultType=core` for rich metadata and OA links."""
    q = f"({query}) AND (OPEN_ACCESS:y)" if open_access_only else query
    params: dict[str, Any] = {
        "query": q,
        "resultType": "core",
        "pageSize": min(limit, 100),
        "format": "json",
    }
    if sort:
        params["sort"] = sort
    url = f"{EUROPEPMC_BASE}/search?{urllib.parse.urlencode(params)}"
    data = _fetch_json(url, "europepmc")
    if not data or not isinstance(data, dict):
        return []
    result_list = (data.get("resultList") or {}).get("result") or []
    return [_europepmc_to_common(r) for r in result_list if r]


def europepmc_lookup(identifier: str) -> dict | None:
    """Look up a single article on Europe PMC by PMCID, PMID, or DOI."""
    ident = identifier.strip()
    if ident.upper().startswith("PMC") and ident[3:].isdigit():
        q = f"PMCID:{ident.upper()}"
    elif ident.lower().startswith("pmid:"):
        q = f"EXT_ID:{ident[5:].strip()} AND SRC:MED"
    elif ident.isdigit():
        q = f"EXT_ID:{ident} AND SRC:MED"
    elif ident.upper().startswith("DOI:"):
        q = f'DOI:"{ident[4:].strip()}"'
    elif ident.startswith("10.") and "/" in ident:
        q = f'DOI:"{ident}"'
    else:
        q = ident
    results = europepmc_search(q, limit=3)
    return results[0] if results else None


def _jats_xml_to_text(xml_str: str) -> dict[str, Any]:
    """Convert Europe PMC / PMC JATS XML into structured plain text with sections and captions."""
    root = ET.fromstring(xml_str)

    def _elem_text(el: ET.Element | None) -> str:
        if el is None:
            return ""
        return re.sub(r"\s+", " ", "".join(el.itertext()).strip())

    title = _elem_text(root.find(".//article-title"))
    abstract_parts = [_elem_text(ab) for ab in root.findall(".//abstract")]
    abstract = "\n\n".join(p for p in abstract_parts if p)

    sections: list[dict[str, str]] = []
    body = root.find(".//body")
    if body is not None:
        for sec in body.findall("./sec"):
            sec_title = _elem_text(sec.find("./title"))
            paragraphs = []
            for p in sec.findall(".//p"):
                pt = _elem_text(p)
                if pt:
                    paragraphs.append(pt)
            if sec_title or paragraphs:
                sections.append({
                    "title": sec_title or "Section",
                    "text": "\n\n".join(paragraphs),
                })
        if not sections:
            body_text = _elem_text(body)
            if body_text:
                sections.append({"title": "Body", "text": body_text})

    figures: list[dict[str, str]] = []
    for fig in root.findall(".//fig"):
        label = _elem_text(fig.find("./label"))
        caption = _elem_text(fig.find("./caption"))
        if label or caption:
            figures.append({"label": label, "caption": caption})

    tables: list[dict[str, str]] = []
    for tw in root.findall(".//table-wrap"):
        label = _elem_text(tw.find("./label"))
        caption = _elem_text(tw.find("./caption"))
        foot = _elem_text(tw.find("./table-wrap-foot"))
        rows_text = []
        for tr in tw.findall(".//tr"):
            cells = [_elem_text(td) for td in list(tr)]
            if any(cells):
                rows_text.append(" | ".join(cells))
        tables.append({
            "label": label,
            "caption": caption,
            "rows": "\n".join(rows_text),
            "foot": foot,
        })

    plain_parts = []
    if title:
        plain_parts.append(f"# {title}")
    if abstract:
        plain_parts.append(f"## Abstract\n{abstract}")
    for sec in sections:
        plain_parts.append(f"## {sec['title']}\n{sec['text']}")
    if figures:
        fig_lines = [f"- **{f['label']}**: {f['caption']}" for f in figures]
        plain_parts.append("## Figures\n" + "\n".join(fig_lines))
    if tables:
        tbl_lines = [
            f"### {t['label']}: {t['caption']}\n{t['rows']}\n{t['foot']}".strip()
            for t in tables
        ]
        plain_parts.append("## Tables\n" + "\n\n".join(tbl_lines))

    return {
        "title": title,
        "abstract": abstract,
        "sections": sections,
        "figures": figures,
        "tables": tables,
        "plain_text": "\n\n".join(plain_parts),
    }


def europepmc_fulltext(pmcid: str, fmt: str = "text") -> dict[str, Any] | None:
    """Fetch full-text JATS XML from Europe PMC (with NCBI EFetch db=pmc fallback) and return structured text or XML."""
    clean_pmc = pmcid.strip().upper()
    if not clean_pmc.startswith("PMC"):
        clean_pmc = f"PMC{clean_pmc}"
    url = f"{EUROPEPMC_BASE}/{urllib.parse.quote(clean_pmc)}/fullTextXML"
    xml_str = _fetch_text(url, "europepmc", accept="application/xml, text/xml, */*", timeout=35, max_retries=1) if False else None
    res = _request_with_retry(url, "europepmc", accept="application/xml, text/xml, */*", timeout=30, max_retries=1)
    src_label = "europepmc"
    if res:
        candidate = res[0].decode("utf-8", errors="replace")
        if "<article" in candidate and "<body" in candidate:
            xml_str = candidate

    # Fallback to NCBI Entrez EFetch db=pmc (recovers NIHMS/author manuscripts like PMC5923900, PMC5793882, PMC4465879)
    if not xml_str:
        ncbi_params = _ncbi_params({"db": "pmc", "id": clean_pmc, "retmode": "xml"})
        ncbi_url = f"{EUTILS_BASE}/efetch.fcgi?{urllib.parse.urlencode(ncbi_params)}"
        res_ncbi = _request_with_retry(ncbi_url, "pubmed", accept="application/xml, text/xml, */*", timeout=35, max_retries=2)
        if res_ncbi:
            candidate = res_ncbi[0].decode("utf-8", errors="replace")
            if "<article" in candidate:
                xml_str = candidate
                src_label = "ncbi_pmc_jats"

    if not xml_str or "<article" not in xml_str:
        return None
    if fmt == "xml":
        return {"pmcid": clean_pmc, "source": src_label, "format": "xml", "xml": xml_str}
    try:
        parsed = _jats_xml_to_text(xml_str)
        parsed["pmcid"] = clean_pmc
        parsed["source"] = src_label
        parsed["format"] = "text"
        return parsed
    except ET.ParseError as e:
        return {"pmcid": clean_pmc, "source": src_label, "format": "raw", "error": str(e), "xml": xml_str}


def europepmc_download_pdf(pmcid: str, output_path: str) -> dict[str, Any]:
    """Download an open-access PDF from Europe PMC with %PDF- magic-byte verification."""
    clean_pmc = pmcid.strip().upper()
    if not clean_pmc.startswith("PMC"):
        clean_pmc = f"PMC{clean_pmc}"
    url = f"https://europepmc.org/backend/ptpmcrender.fcgi?accid={urllib.parse.quote(clean_pmc)}&blobtype=pdf"
    res = _request_with_retry(url, "europepmc", accept="application/pdf,*/*", timeout=45)
    if not res:
        return {"ok": False, "pmcid": clean_pmc, "error": "Failed to fetch PDF from Europe PMC"}
    body, _, status = res
    if not body.startswith(b"%PDF-"):
        return {"ok": False, "pmcid": clean_pmc, "error": "Europe PMC response is not a valid %PDF- file"}
    out = Path(output_path)
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_bytes(body)
    return {"ok": True, "pmcid": clean_pmc, "path": str(out), "bytes": len(body), "status": status}


def europepmc_citations(identifier: str, source: str = "MED", limit: int = 20) -> list[dict]:
    """Get articles citing the given PMID (`source='MED'`) or PMCID (`source='PMC'`)."""
    ident = identifier.strip()
    if ident.upper().startswith("PMC"):
        source = "PMC"
    elif ident.lower().startswith("pmid:"):
        ident = ident[5:].strip()
        source = "MED"
    params = {"page": 1, "pageSize": min(limit, 100), "format": "json"}
    url = f"{EUROPEPMC_BASE}/{source}/{urllib.parse.quote(ident)}/citations?{urllib.parse.urlencode(params)}"
    data = _fetch_json(url, "europepmc")
    if not data or not isinstance(data, dict):
        return []
    items = (data.get("citationList") or {}).get("citation") or []
    return [_europepmc_to_common(c) for c in items if c]


def europepmc_references(identifier: str, source: str = "MED", limit: int = 20) -> list[dict]:
    """Get backward references of the given PMID (`source='MED'`) or PMCID (`source='PMC'`)."""
    ident = identifier.strip()
    if ident.upper().startswith("PMC"):
        source = "PMC"
    elif ident.lower().startswith("pmid:"):
        ident = ident[5:].strip()
        source = "MED"
    params = {"page": 1, "pageSize": min(limit, 100), "format": "json"}
    url = f"{EUROPEPMC_BASE}/{source}/{urllib.parse.quote(ident)}/references?{urllib.parse.urlencode(params)}"
    data = _fetch_json(url, "europepmc")
    if not data or not isinstance(data, dict):
        return []
    items = (data.get("referenceList") or {}).get("reference") or []
    return [_europepmc_to_common(r) for r in items if r]


def _europepmc_to_common(r: dict) -> dict:
    """Normalize Europe PMC record to common format."""
    authors = []
    author_list = (r.get("authorList") or {}).get("author") or []
    for a in author_list:
        full_name = a.get("fullName")
        if full_name:
            authors.append(full_name)
    if not authors and r.get("authorString"):
        authors = [x.strip() for x in r["authorString"].rstrip(".").split(",") if x.strip()]

    year = None
    pub_year = r.get("pubYear")
    if pub_year and str(pub_year).isdigit():
        year = int(pub_year)

    pmcid = r.get("pmcid")
    has_pdf = r.get("hasPDF") == "Y"
    is_oa = r.get("isOpenAccess") == "Y"
    pdf_url = None
    if pmcid and (is_oa or has_pdf):
        pdf_url = f"https://europepmc.org/backend/ptpmcrender.fcgi?accid={pmcid}&blobtype=pdf"

    journal_info = r.get("journalInfo") or {}
    journal_title = (journal_info.get("journal") or {}).get("title") or r.get("journalTitle") or ""

    abstract = r.get("abstractText")
    if abstract:
        abstract = re.sub(r"<[^>]+>", "", abstract).strip()

    title = r.get("title")
    if title:
        title = re.sub(r"<[^>]+>", "", title).strip().rstrip(".")

    return {
        "source": "europepmc",
        "s2_id": None,
        "doi": r.get("doi"),
        "arxiv_id": None,
        "pmid": str(r.get("pmid")) if r.get("pmid") else None,
        "pmcid": pmcid,
        "title": title,
        "authors": authors,
        "year": year,
        "venue": journal_title,
        "citation_count": r.get("citedByCount"),
        "influential_citations": None,
        "is_open_access": is_oa,
        "open_access_pdf": pdf_url,
        "abstract": abstract,
        "tldr": None,
        "fields": [],
    }


# ---------------------------------------------------------------------------
# 6. PubMed / NCBI Entrez E-Utilities & PMC BioC API
# ---------------------------------------------------------------------------

EUTILS_BASE = "https://eutils.ncbi.nlm.nih.gov/entrez/eutils"
BIOC_BASE = "https://www.ncbi.nlm.nih.gov/research/bionlp/RESTful/pmcoa.cgi"


def _ncbi_params(extra: dict[str, Any] | None = None) -> dict[str, Any]:
    params: dict[str, Any] = {
        "tool": "PhysProofScholarlySearch",
        "email": USER_EMAIL,
    }
    if NCBI_API_KEY:
        params["api_key"] = NCBI_API_KEY
    if extra:
        params.update(extra)
    return params


def pubmed_search(
    query: str,
    limit: int = 10,
    sort: str = "relevance",
    min_date: str | None = None,
    max_date: str | None = None,
) -> list[dict]:
    """Search PubMed via ESearch + EFetch XML to return rich article metadata and abstracts."""
    params = _ncbi_params({
        "db": "pubmed",
        "term": query,
        "retmax": min(limit, 100),
        "retmode": "json",
        "sort": sort,
    })
    if min_date or max_date:
        params["datetype"] = "pdat"
        if min_date:
            params["mindate"] = min_date
        if max_date:
            params["maxdate"] = max_date

    url = f"{EUTILS_BASE}/esearch.fcgi?{urllib.parse.urlencode(params)}"
    data = _fetch_json(url, "pubmed")
    if not data or not isinstance(data, dict):
        return []
    id_list = (data.get("esearchresult") or {}).get("idlist") or []
    if not id_list:
        return []
    return pubmed_fetch_abstracts(id_list)


def pubmed_fetch_abstracts(pmids: list[str]) -> list[dict]:
    """Fetch full PubMed XML records (structured abstracts, MeSH, IDs) for a list of PMIDs."""
    clean_ids = [str(p).strip().replace("PMID:", "").replace("pmid:", "") for p in pmids if str(p).strip()]
    if not clean_ids:
        return []
    params = _ncbi_params({
        "db": "pubmed",
        "id": ",".join(clean_ids[:200]),
        "retmode": "xml",
    })
    url = f"{EUTILS_BASE}/efetch.fcgi?{urllib.parse.urlencode(params)}"
    root = _fetch_xml(url, "pubmed")
    if root is None:
        return []
    return _parse_pubmed_xml(root)


def _parse_pubmed_xml(root: ET.Element) -> list[dict]:
    """Parse PubmedArticleSet XML from NCBI EFetch."""
    results: list[dict] = []
    for article_el in root.findall(".//PubmedArticle"):
        medline = article_el.find("./MedlineCitation")
        if medline is None:
            continue
        pmid_el = medline.find("./PMID")
        pmid = pmid_el.text.strip() if pmid_el is not None and pmid_el.text else None

        art = medline.find("./Article")
        if art is None:
            continue

        title_el = art.find("./ArticleTitle")
        title = "".join(title_el.itertext()).strip().rstrip(".") if title_el is not None else None

        abstract_parts: list[str] = []
        for ab_el in art.findall("./Abstract/AbstractText"):
            label = ab_el.get("Label")
            txt = "".join(ab_el.itertext()).strip()
            if txt:
                abstract_parts.append(f"{label}: {txt}" if label else txt)
        abstract = " ".join(abstract_parts) if abstract_parts else None

        authors: list[str] = []
        for au in art.findall("./AuthorList/Author"):
            last = au.findtext("LastName") or ""
            fore = au.findtext("ForeName") or au.findtext("Initials") or ""
            collective = au.findtext("CollectiveName") or ""
            if last:
                authors.append(f"{fore} {last}".strip())
            elif collective:
                authors.append(collective.strip())

        journal_title = (
            art.findtext("./Journal/Title")
            or art.findtext("./Journal/ISOAbbreviation")
            or medline.findtext("./MedlineJournalInfo/MedlineTA")
            or ""
        )

        year_str = (
            art.findtext("./Journal/JournalIssue/PubDate/Year")
            or art.findtext("./ArticleDate/Year")
            or ""
        )
        if not year_str:
            medline_date = art.findtext("./Journal/JournalIssue/PubDate/MedlineDate") or ""
            m_yr = re.search(r"\b(19\d\d|20\d\d)\b", medline_date)
            if m_yr:
                year_str = m_yr.group(1)
        year = int(year_str) if year_str.isdigit() else None

        doi = None
        pmcid = None
        for id_el in article_el.findall("./PubmedData/ArticleIdList/ArticleId"):
            id_type = id_el.get("IdType", "")
            val = (id_el.text or "").strip()
            if id_type == "doi" and val:
                doi = val
            elif id_type == "pmc" and val:
                pmcid = val if val.upper().startswith("PMC") else f"PMC{val}"

        mesh_terms: list[str] = []
        for mh in medline.findall("./MeshHeadingList/MeshHeading/DescriptorName"):
            if mh.text:
                mesh_terms.append(mh.text.strip())

        pdf_url = f"https://europepmc.org/backend/ptpmcrender.fcgi?accid={pmcid}&blobtype=pdf" if pmcid else None

        results.append({
            "source": "pubmed",
            "s2_id": None,
            "doi": doi,
            "arxiv_id": None,
            "pmid": pmid,
            "pmcid": pmcid,
            "title": title,
            "authors": authors,
            "year": year,
            "venue": journal_title,
            "citation_count": None,
            "influential_citations": None,
            "is_open_access": bool(pmcid),
            "open_access_pdf": pdf_url,
            "abstract": abstract,
            "tldr": None,
            "fields": mesh_terms[:8],
        })
    return results


def pubmed_lookup(identifier: str) -> dict | None:
    """Look up a single article on PubMed by PMID, PMCID, or DOI."""
    ident = identifier.strip()
    if ident.lower().startswith("pmid:"):
        ident = ident[5:].strip()
    if ident.isdigit():
        recs = pubmed_fetch_abstracts([ident])
        return recs[0] if recs else None
    if ident.upper().startswith("PMC") and ident[3:].isdigit():
        recs = pubmed_search(f"{ident.upper()}[pmcid]", limit=1)
        return recs[0] if recs else None
    if ident.upper().startswith("DOI:"):
        ident = ident[4:].strip()
    if ident.startswith("10.") and "/" in ident:
        recs = pubmed_search(f'"{ident}"[doi]', limit=1)
        return recs[0] if recs else None
    recs = pubmed_search(ident, limit=1)
    return recs[0] if recs else None


def pubmed_fulltext_bioc(pmid_or_pmcid: str) -> dict[str, Any] | None:
    """Fetch structured full-text JSON from NCBI's PMC BioC REST API, falling back to Europe PMC / NCBI PMC JATS XML."""
    ident = pmid_or_pmcid.strip()
    if ident.lower().startswith("pmid:"):
        ident = ident[5:].strip()
    url = f"{BIOC_BASE}/BioC_json/{urllib.parse.quote(ident)}/unicode"
    raw_text = _fetch_text(url, "pubmed", accept="application/json, text/plain", timeout=35)
    data = None
    if raw_text and raw_text.lstrip().startswith(("{", "[")):
        try:
            data = json.loads(raw_text)
        except json.JSONDecodeError:
            data = None
    if data:
        doc_list = data if isinstance(data, list) else [data]
        passages: list[dict[str, str]] = []
        for col in doc_list:
            for doc in (col.get("documents") or []) if isinstance(col, dict) else []:
                for p in doc.get("passages") or []:
                    infons = p.get("infons") or {}
                    sec_type = infons.get("section_type") or infons.get("type") or "body"
                    txt = (p.get("text") or "").strip()
                    if txt:
                        passages.append({"section_type": sec_type, "text": txt})
        if passages:
            plain = "\n\n".join(f"[{p['section_type']}] {p['text']}" for p in passages)
            return {
                "id": ident,
                "source": "pmc_bioc",
                "format": "bioc_json",
                "passages": passages,
                "plain_text": plain,
            }

    # Fallback: resolve PMCID and fetch from Europe PMC / NCBI PMC JATS XML
    pmcid = ident if ident.upper().startswith("PMC") else None
    if not pmcid:
        rec = pubmed_lookup(ident)
        if rec and rec.get("pmcid"):
            pmcid = rec["pmcid"]
    if pmcid:
        return europepmc_fulltext(pmcid, fmt="text")
    return None


def pubmed_elink(
    ids: list[str],
    dbfrom: str = "pubmed",
    db: str = "pubmed",
    linkname: str | None = None,
) -> dict[str, Any]:
    """Query NCBI ELink to map records across Entrez databases (gene, protein, nuccore, taxonomy, pubmed)."""
    clean_ids = [str(i).strip().replace("PMID:", "") for i in ids if str(i).strip()]
    params = _ncbi_params({
        "dbfrom": dbfrom,
        "db": db,
        "id": ",".join(clean_ids),
        "retmode": "json",
    })
    if linkname:
        params["linkname"] = linkname
    url = f"{EUTILS_BASE}/elink.fcgi?{urllib.parse.urlencode(params)}"
    data = _fetch_json(url, "pubmed")
    if not data or not isinstance(data, dict):
        return {"dbfrom": dbfrom, "db": db, "linksets": []}
    linksets = []
    for ls in data.get("linksets") or []:
        src_ids = ls.get("ids") or []
        links: dict[str, list[str]] = {}
        for ldb in ls.get("linksetdbs") or []:
            lname = ldb.get("linkname", "default")
            links[lname] = [str(x) for x in (ldb.get("links") or [])]
        linksets.append({"source_ids": src_ids, "links": links})
    return {"dbfrom": dbfrom, "db": db, "linksets": linksets}


def pubmed_discover_links(id_val: str, dbfrom: str = "pubmed") -> list[dict[str, str]]:
    """Discover all available Entrez cross-database link types for an ID (`cmd=acheck`)."""
    clean_id = str(id_val).strip().replace("PMID:", "")
    params = _ncbi_params({
        "dbfrom": dbfrom,
        "id": clean_id,
        "cmd": "acheck",
    })
    url = f"{EUTILS_BASE}/elink.fcgi?{urllib.parse.urlencode(params)}"
    root = _fetch_xml(url, "pubmed")
    if root is None:
        return []
    available = []
    for linfo in root.findall(".//LinkInfo"):
        available.append({
            "dbto": linfo.findtext("DbTo") or "",
            "linkname": linfo.findtext("LinkName") or "",
            "menu_tag": linfo.findtext("MenuTag") or "",
        })
    return available


def pubmed_match_citations(citations: list[dict[str, Any] | str]) -> list[dict[str, Any]]:
    """Resolve raw citations to PMIDs via NCBI `ecitmatch.cgi`.

    Accepts either pipe-delimited strings `journal|year|volume|first_page|author_name|key|`
    or dicts with keys `journal`, `year`, `volume`, `first_page`, `author_name`, `key`.
    """
    bdata_lines: list[str] = []
    for idx, c in enumerate(citations):
        if isinstance(c, str):
            line = c.strip()
            if not line.endswith("|"):
                line += "|"
            bdata_lines.append(line)
        elif isinstance(c, dict):
            j = str(c.get("journal", "")).replace("|", " ")
            yr = str(c.get("year", "")).replace("|", " ")
            vol = str(c.get("volume", "")).replace("|", " ")
            fp = str(c.get("first_page", "")).replace("|", " ")
            au = str(c.get("author_name", "")).replace("|", " ")
            key = str(c.get("key", f"ref_{idx}")).replace("|", " ")
            bdata_lines.append(f"{j}|{yr}|{vol}|{fp}|{au}|{key}|")

    if not bdata_lines:
        return []
    params = _ncbi_params({
        "db": "pubmed",
        "retmode": "xml",
        "bdata": "\r".join(bdata_lines),
    })
    url = f"{EUTILS_BASE}/ecitmatch.cgi?{urllib.parse.urlencode(params)}"
    text = _fetch_text(url, "pubmed", accept="text/plain")
    if not text:
        return []
    matched: list[dict[str, Any]] = []
    for raw_line in text.strip().splitlines():
        parts = raw_line.strip().split("|")
        if len(parts) >= 7:
            pmid_val = parts[6].strip()
            matched.append({
                "journal": parts[0],
                "year": parts[1],
                "volume": parts[2],
                "first_page": parts[3],
                "author_name": parts[4],
                "key": parts[5],
                "pmid": pmid_val if pmid_val.isdigit() else None,
                "raw_status": pmid_val,
            })
    return matched


def pubmed_espell(term: str, db: str = "pubmed") -> dict[str, Any]:
    """Verify biomedical spelling via NCBI ESpell."""
    params = _ncbi_params({"db": db, "term": term})
    url = f"{EUTILS_BASE}/espell.fcgi?{urllib.parse.urlencode(params)}"
    root = _fetch_xml(url, "pubmed")
    if root is None:
        return {"query": term, "corrected": term}
    return {
        "query": root.findtext("Query") or term,
        "corrected": root.findtext("CorrectedQuery") or term,
    }


def pubmed_egquery(term: str) -> list[dict[str, Any]]:
    """Global Entrez query across all NCBI databases (EGQuery)."""
    params = _ncbi_params({"term": term})
    url = f"{EUTILS_BASE}/egquery.fcgi?{urllib.parse.urlencode(params)}"
    root = _fetch_xml(url, "pubmed")
    if root is None:
        return []
    counts = []
    for item in root.findall(".//ResultItem"):
        cnt_str = item.findtext("Count") or "0"
        cnt = int(cnt_str) if cnt_str.isdigit() else 0
        if cnt > 0:
            counts.append({
                "dbname": item.findtext("DbName") or "",
                "menuname": item.findtext("MenuName") or "",
                "count": cnt,
            })
    counts.sort(key=lambda x: x["count"], reverse=True)
    return counts


def pubmed_esummary(ids: list[str], db: str = "pubmed") -> list[dict[str, Any]]:
    """Fetch lightweight document summaries for any NCBI Entrez database (`esummary.fcgi`)."""
    clean_ids = [str(i).strip().replace("PMID:", "") for i in ids if str(i).strip()]
    if not clean_ids:
        return []
    params = _ncbi_params({
        "db": db,
        "id": ",".join(clean_ids[:200]),
        "retmode": "json",
        "version": "2.0",
    })
    url = f"{EUTILS_BASE}/esummary.fcgi?{urllib.parse.urlencode(params)}"
    data = _fetch_json(url, "pubmed")
    if not data or not isinstance(data, dict):
        return []
    res = data.get("result") or {}
    uids = res.get("uids") or []
    return [res[uid] for uid in uids if uid in res]


# ---------------------------------------------------------------------------
# 7. bioRxiv / medRxiv API (DOI Resolution & Date-Window Filtering)
# ---------------------------------------------------------------------------

BIORXIV_BASE = "https://api.biorxiv.org/details"


def biorxiv_lookup_doi(doi: str, server: str = "biorxiv") -> dict | None:
    """Look up a bioRxiv or medRxiv preprint by DOI (returns latest version + published DOI if any)."""
    clean_doi = doi.strip()
    if clean_doi.upper().startswith("DOI:"):
        clean_doi = clean_doi[4:].strip()
    servers = [server] if server in ("biorxiv", "medrxiv") else ["biorxiv", "medrxiv"]
    if len(servers) == 1:
        other = "medrxiv" if servers[0] == "biorxiv" else "biorxiv"
        servers.append(other)

    for srv in servers:
        url = f"{BIORXIV_BASE}/{srv}/{urllib.parse.quote(clean_doi, safe='/')}/na/json"
        data = _fetch_json(url, "biorxiv")
        if not data or not isinstance(data, dict):
            continue
        collection = data.get("collection") or []
        if collection:
            latest = collection[-1]
            rec = _biorxiv_to_common(latest, server=srv)
            rec["version_count"] = len(collection)
            return rec
    return None


def biorxiv_search_dates(
    start_date: str,
    end_date: str,
    server: str = "biorxiv",
    category: str | None = None,
    keywords: list[str] | None = None,
    author: str | None = None,
    max_results: int = 25,
    max_pages: int = 5,
) -> list[dict]:
    """Search bioRxiv/medRxiv over a date window (`YYYY-MM-DD`) with local filtering and short-page termination."""
    srv = server if server in ("biorxiv", "medrxiv") else "biorxiv"
    cat_param = category.lower().replace(" ", "_") if category else None
    cursor = 0
    matched: list[dict] = []

    for _ in range(max_pages):
        url = f"{BIORXIV_BASE}/{srv}/{urllib.parse.quote(start_date)}/{urllib.parse.quote(end_date)}/{cursor}/json"
        if cat_param:
            url += f"?category={urllib.parse.quote(cat_param)}"
        data = _fetch_json(url, "biorxiv")
        if not data or not isinstance(data, dict):
            break
        collection = data.get("collection") or []
        if not collection:
            break

        for item in collection:
            if category and cat_param:
                item_cat = (item.get("category") or "").lower().replace(" ", "_")
                if cat_param not in item_cat:
                    continue
            if author:
                if author.lower() not in (item.get("authors") or "").lower():
                    continue
            if keywords:
                haystack = f"{item.get('title', '')} {item.get('abstract', '')}".lower()
                if not all(kw.lower() in haystack for kw in keywords):
                    continue
            matched.append(_biorxiv_to_common(item, server=srv))
            if len(matched) >= max_results:
                return matched

        if len(collection) < 100:
            break
        cursor += 100

    return matched


def _biorxiv_to_common(item: dict, server: str = "biorxiv") -> dict:
    """Normalize a bioRxiv/medRxiv collection entry to common format."""
    doi = item.get("doi")
    version = item.get("version", "1")
    authors_raw = item.get("authors") or ""
    authors = [a.strip() for a in authors_raw.split(";") if a.strip()]
    date_str = item.get("date") or ""
    year = int(date_str[:4]) if len(date_str) >= 4 and date_str[:4].isdigit() else None
    pdf_url = f"https://www.{server}.org/content/{doi}v{version}.full.pdf" if doi else None
    jats_url = item.get("jatsxml")
    cat = item.get("category")

    return {
        "source": server,
        "s2_id": None,
        "doi": doi,
        "published_doi": item.get("published") if item.get("published") != "NA" else None,
        "arxiv_id": None,
        "pmid": None,
        "pmcid": None,
        "title": item.get("title"),
        "authors": authors,
        "year": year,
        "venue": f"{server} ({cat})" if cat else server,
        "version": version,
        "citation_count": None,
        "influential_citations": None,
        "is_open_access": True,
        "open_access_pdf": pdf_url,
        "jatsxml_url": jats_url,
        "abstract": item.get("abstract"),
        "tldr": None,
        "fields": [cat] if cat else [],
    }


# ---------------------------------------------------------------------------
# Multi-source Orchestration & Deduplication
# ---------------------------------------------------------------------------

def _dedup_key(paper: dict) -> str:
    """Generate a deduplication key for a paper."""
    if paper.get("doi"):
        return f"doi:{paper['doi'].lower()}"
    if paper.get("arxiv_id"):
        aid = re.sub(r"v\d+$", "", paper["arxiv_id"].lower())
        return f"arxiv:{aid}"
    if paper.get("pmid"):
        return f"pmid:{paper['pmid']}"
    if paper.get("pmcid"):
        return f"pmcid:{paper['pmcid'].upper()}"
    if paper.get("title"):
        norm = re.sub(r"[^a-z0-9]", "", paper["title"].lower())[:60]
        return f"title:{norm}"
    return f"id:{id(paper)}"


def _merge_records(existing: dict, new: dict) -> dict:
    """Merge metadata from new into existing, preferring richer fields."""
    merged = dict(existing)
    for key in (
        "s2_id", "openalex_id", "doi", "published_doi", "arxiv_id", "pmid", "pmcid",
        "title", "year", "venue", "abstract", "tldr", "open_access_pdf", "html_url",
        "eprint_url", "jatsxml_url", "citation_count", "influential_citations", "is_open_access",
    ):
        if merged.get(key) is None and new.get(key) is not None:
            merged[key] = new[key]
    if not merged.get("venue") and new.get("venue"):
        merged["venue"] = new["venue"]
    if len(new.get("authors") or []) > len(merged.get("authors") or []):
        merged["authors"] = new["authors"]
    if len(new.get("fields") or []) > len(merged.get("fields") or []):
        merged["fields"] = new["fields"]
    sources = set(merged.get("sources", [merged.get("source", "")]))
    sources.add(new.get("source", ""))
    merged["sources"] = sorted(s for s in sources if s)
    return merged


def search_all(query: str, limit: int = 10, sources: list[str] | None = None,
               year: str | None = None) -> list[dict]:
    """Query multiple scholarly databases and merge/deduplicate results."""
    if sources is None:
        sources = ["s2", "arxiv", "openalex", "europepmc", "pubmed"]

    all_papers: list[dict] = []
    for src in sources:
        if src == "s2":
            all_papers.extend(s2_search(query, limit=limit, year=year))
        elif src == "arxiv":
            all_papers.extend(arxiv_search(query, limit=limit))
        elif src == "crossref":
            all_papers.extend(crossref_search(query, limit=limit))
        elif src == "openalex":
            all_papers.extend(openalex_search(query, limit=limit))
        elif src == "europepmc":
            all_papers.extend(europepmc_search(query, limit=limit))
        elif src == "pubmed":
            all_papers.extend(pubmed_search(query, limit=limit))

    by_key: dict[str, dict] = {}
    title_index: dict[str, str] = {}

    for p in all_papers:
        if not p.get("title"):
            continue
        key = _dedup_key(p)
        norm_title = re.sub(r"[^a-z0-9]", "", p["title"].lower())[:60]

        if key in by_key:
            by_key[key] = _merge_records(by_key[key], p)
        elif norm_title and norm_title in title_index:
            existing_key = title_index[norm_title]
            by_key[existing_key] = _merge_records(by_key[existing_key], p)
        else:
            p["sources"] = [p.get("source", "")]
            by_key[key] = p
            if norm_title:
                title_index[norm_title] = key

    results = list(by_key.values())
    results.sort(key=lambda x: (x.get("citation_count") or -1), reverse=True)
    return results[:limit * 2]


def lookup(identifier: str) -> dict | None:
    """Look up a paper across all relevant sources and merge metadata."""
    ident = identifier.strip()
    result = None

    is_pmc = ident.upper().startswith("PMC") and ident[3:].isdigit()
    is_pmid = ident.lower().startswith("pmid:") or ident.isdigit()
    is_arxiv = ident.lower().startswith("arxiv:") or bool(re.match(r"^\d{4}\.\d{4,5}(v\d+)?$", ident)) or bool(re.match(r"^[a-z-]+/\d{7}$", ident))
    is_biorxiv_doi = "10.1101/" in ident

    if is_pmc:
        for fn in (europepmc_lookup, pubmed_lookup, openalex_lookup, s2_lookup):
            rec = fn(ident)
            if rec:
                result = _merge_records(result, rec) if result else rec
        return result

    if is_pmid:
        for fn in (pubmed_lookup, europepmc_lookup, openalex_lookup, s2_lookup):
            rec = fn(ident)
            if rec:
                result = _merge_records(result, rec) if result else rec
        return result

    if is_arxiv:
        ax = arxiv_lookup(ident)
        if ax:
            result = ax
        s2 = s2_lookup(ident)
        if s2:
            result = _merge_records(result, s2) if result else s2
        if result and result.get("doi"):
            oa = openalex_lookup(result["doi"])
            if oa:
                result = _merge_records(result, oa)
        return result

    if is_biorxiv_doi:
        bx = biorxiv_lookup_doi(ident)
        if bx:
            result = bx

    s2 = s2_lookup(ident)
    if s2:
        result = _merge_records(result, s2) if result else s2

    doi = (result or {}).get("doi") or (ident if ident.startswith("10.") or ident.upper().startswith("DOI:") else None)
    if doi:
        cr = crossref_lookup(doi)
        if cr:
            result = _merge_records(result, cr) if result else cr
        oa = openalex_lookup(doi)
        if oa:
            result = _merge_records(result, oa) if result else oa
        epmc = europepmc_lookup(doi)
        if epmc:
            result = _merge_records(result, epmc) if result else epmc

    if result and (result.get("pmid") or result.get("pmcid")):
        pm = pubmed_lookup(result.get("pmid") or result["pmcid"])
        if pm:
            result = _merge_records(result, pm)

    return result


def fulltext(identifier: str, fmt: str = "text") -> dict[str, Any] | None:
    """Fetch full text for a PMCID, PMID, DOI, or arXiv ID across Europe PMC, PMC BioC, and arXiv."""
    ident = identifier.strip()
    if ident.upper().startswith("PMC") and ident[3:].isdigit():
        res = europepmc_fulltext(ident, fmt=fmt)
        if res:
            return res
        return pubmed_fulltext_bioc(ident)

    if ident.lower().startswith("pmid:") or ident.isdigit():
        rec = lookup(ident)
        if rec and rec.get("pmcid"):
            res = europepmc_fulltext(rec["pmcid"], fmt=fmt)
            if res:
                return res
        return pubmed_fulltext_bioc(ident)

    if ident.lower().startswith("arxiv:") or re.match(r"^\d{4}\.\d{4,5}(v\d+)?$", ident):
        clean_id = _clean_arxiv_id(ident)
        html_str = _fetch_text(f"https://arxiv.org/html/{urllib.parse.quote(clean_id)}", "arxiv", accept="text/html")
        if html_str and "<article" in html_str:
            plain = re.sub(r"<[^>]+>", " ", html_str)
            plain = re.sub(r"\s+", " ", plain).strip()
            return {"arxiv_id": clean_id, "source": "arxiv_html", "format": "text", "plain_text": plain}
        return None

    # DOI or general identifier: resolve first
    rec = lookup(ident)
    if rec:
        if rec.get("pmcid"):
            res = europepmc_fulltext(rec["pmcid"], fmt=fmt)
            if res:
                return res
        if rec.get("pmid"):
            res = pubmed_fulltext_bioc(rec["pmid"])
            if res:
                return res
    return None


def download_pdf(identifier: str, output_path: str) -> dict[str, Any]:
    """Download a verified %PDF- file for an arXiv ID, PMCID, DOI, or OpenAlex work ID."""
    ident = identifier.strip()
    if ident.upper().startswith("PMC") and ident[3:].isdigit():
        return europepmc_download_pdf(ident, output_path)
    if ident.lower().startswith("arxiv:") or re.match(r"^\d{4}\.\d{4,5}(v\d+)?$", ident) or re.match(r"^[a-z-]+/\d{7}$", ident):
        return arxiv_download_paper(ident, output_path, fmt="pdf")
    if ident.startswith("W") and ident[1:].isdigit():
        return openalex_download_pdf(ident, output_path)

    rec = lookup(ident)
    if not rec:
        return {"ok": False, "identifier": ident, "error": "Could not resolve identifier"}
    if rec.get("pmcid"):
        res = europepmc_download_pdf(rec["pmcid"], output_path)
        if res.get("ok"):
            return res
    if rec.get("arxiv_id"):
        res = arxiv_download_paper(rec["arxiv_id"], output_path, fmt="pdf")
        if res.get("ok"):
            return res
    if rec.get("openalex_id"):
        res = openalex_download_pdf(rec["openalex_id"], output_path)
        if res.get("ok"):
            return res
    return {"ok": False, "identifier": ident, "error": "No verified open-access PDF available"}


def citations(identifier: str, limit: int = 20) -> list[dict]:
    """Get forward citations via Semantic Scholar, with Europe PMC fallback."""
    res = s2_citations(identifier, limit=limit)
    if res:
        return res
    return europepmc_citations(identifier, limit=limit)


def references(identifier: str, limit: int = 20) -> list[dict]:
    """Get backward references via Semantic Scholar, with Europe PMC fallback."""
    res = s2_references(identifier, limit=limit)
    if res:
        return res
    return europepmc_references(identifier, limit=limit)


def related(identifier: str, limit: int = 10) -> list[dict]:
    """Get recommended similar papers."""
    return s2_recommendations(identifier, limit=limit)


def sweep(topic: str, limit: int = 10, cite_depth: int = 5) -> dict:
    """Perform a multi-query research sweep on a topic across all Tier 1 sources."""
    print(f"=== Sweep: {topic} ===", file=sys.stderr)
    print("  Step 1: Multi-source search (S2 + arXiv + OpenAlex + EuropePMC + PubMed)...", file=sys.stderr)
    primary = search_all(topic, limit=limit)
    print(f"    Found {len(primary)} unique papers", file=sys.stderr)

    seeds = [p for p in primary if (p.get("citation_count") or 0) > 5][:3]
    citing_papers: list[dict] = []
    ref_papers: list[dict] = []
    rec_papers: list[dict] = []

    for i, seed in enumerate(seeds):
        ident = seed.get("s2_id") or (f"DOI:{seed['doi']}" if seed.get("doi") else None)
        if not ident:
            continue
        title_short = (seed.get("title") or "")[:50]
        print(f"  Step 2.{i+1}: Expanding seed '{title_short}...' (cited {seed.get('citation_count')}x)", file=sys.stderr)
        citing_papers.extend(s2_citations(ident, limit=cite_depth))
        ref_papers.extend(s2_references(ident, limit=cite_depth))
        rec_papers.extend(s2_recommendations(ident, limit=cite_depth))

    seen = {_dedup_key(p) for p in primary}
    novel_citing = []
    for p in citing_papers:
        k = _dedup_key(p)
        if k not in seen:
            seen.add(k)
            novel_citing.append(p)
    novel_refs = []
    for p in ref_papers:
        k = _dedup_key(p)
        if k not in seen:
            seen.add(k)
            novel_refs.append(p)
    novel_recs = []
    for p in rec_papers:
        k = _dedup_key(p)
        if k not in seen:
            seen.add(k)
            novel_recs.append(p)

    novel_citing.sort(key=lambda x: x.get("citation_count") or 0, reverse=True)
    novel_refs.sort(key=lambda x: x.get("citation_count") or 0, reverse=True)
    novel_recs.sort(key=lambda x: x.get("citation_count") or 0, reverse=True)

    return {
        "topic": topic,
        "primary": primary[:limit],
        "citing_frontier": novel_citing[:limit],
        "foundational_refs": novel_refs[:limit],
        "recommendations": novel_recs[:limit],
        "stats": {
            "primary_count": len(primary),
            "seeds_expanded": len(seeds),
            "novel_citing": len(novel_citing),
            "novel_refs": len(novel_refs),
            "novel_recommendations": len(novel_recs),
        },
    }


# ---------------------------------------------------------------------------
# Display Formatting
# ---------------------------------------------------------------------------

def _format_paper(p: dict, idx: int | None = None, verbose: bool = False) -> str:
    """Format a paper dict as readable text."""
    prefix = f"[{idx}] " if idx is not None else ""
    title = p.get("title") or "(untitled)"
    year = p.get("year") or "n.d."
    authors = p.get("authors") or []
    if len(authors) > 3:
        auth_str = f"{authors[0]} et al. ({len(authors)} authors)"
    elif authors:
        auth_str = ", ".join(authors)
    else:
        auth_str = "(unknown authors)"

    cites = p.get("citation_count")
    cite_str = f" | Cited: {cites}" if cites is not None else ""
    infl = p.get("influential_citations")
    if infl:
        cite_str += f" ({infl} influential)"

    venue = p.get("venue") or ""
    venue_str = f" | {venue}" if venue else ""

    ids = []
    if p.get("doi"):
        ids.append(f"DOI:{p['doi']}")
    if p.get("arxiv_id"):
        ids.append(f"arXiv:{p['arxiv_id']}")
    if p.get("pmid"):
        ids.append(f"PMID:{p['pmid']}")
    if p.get("pmcid"):
        ids.append(f"PMCID:{p['pmcid']}")
    if p.get("s2_id"):
        ids.append(f"S2:{p['s2_id'][:12]}")
    id_str = "  IDs: " + " | ".join(ids) if ids else ""

    srcs = p.get("sources") or ([p["source"]] if p.get("source") else [])
    src_str = f"  [via {', '.join(srcs)}]" if srcs else ""

    lines = [
        f"{prefix}{title} ({year})",
        f"  {auth_str}{venue_str}{cite_str}",
    ]
    if id_str:
        lines.append(f"{id_str}{src_str}")
    if p.get("open_access_pdf"):
        lines.append(f"  PDF: {p['open_access_pdf']}")
    if p.get("tldr"):
        lines.append(f"  TLDR: {p['tldr']}")
    if verbose and p.get("abstract"):
        abs_text = p["abstract"]
        if len(abs_text) > 500:
            abs_text = abs_text[:497] + "..."
        lines.append(f"  Abstract: {abs_text}")
    return "\n".join(lines)


def _format_sweep(result: dict, verbose: bool = False) -> str:
    """Format a sweep result as readable text."""
    out = [f"=== Research Sweep: {result['topic']} ===\n"]
    stats = result["stats"]
    out.append(
        f"Stats: {stats['primary_count']} primary, {stats['seeds_expanded']} seeds expanded, "
        f"{stats['novel_citing']} citing frontier, {stats['novel_refs']} foundational refs, "
        f"{stats['novel_recommendations']} recommendations\n"
    )
    for section_key, label in [
        ("primary", "PRIMARY RESULTS (by citation count)"),
        ("foundational_refs", "FOUNDATIONAL REFERENCES (cited by top papers)"),
        ("citing_frontier", "CITING FRONTIER (recent papers building on top results)"),
        ("recommendations", "RECOMMENDED SIMILAR PAPERS"),
    ]:
        papers = result.get(section_key, [])
        out.append(f"--- {label} ({len(papers)}) ---")
        for i, p in enumerate(papers, 1):
            out.append(_format_paper(p, idx=i, verbose=verbose))
            out.append("")
    return "\n".join(out)


# ---------------------------------------------------------------------------
# Deterministic Self-Test Suite (`--self-test`)
# ---------------------------------------------------------------------------

def _run_self_test() -> int:
    """Run deterministic unit tests for parsers, rate limiter, and query builders."""
    # 1. Cross-process rate limiter lock creation & monotonic pacing
    t0 = time.monotonic()
    _rate_limit("openalex")
    _rate_limit("openalex")
    elapsed = time.monotonic() - t0
    assert elapsed >= 0.08, f"Expected rate limiter to pace consecutive calls, got {elapsed:.4f}s"

    # 2. arXiv query builder: plain vs field-scoped pass-through
    q_plain = _build_arxiv_search_query("lattice gauge mass gap")
    assert q_plain == "all:lattice AND all:gauge AND all:mass AND all:gap", q_plain
    q_field = _build_arxiv_search_query("au:Dubuis AND ti:positional", categories=["q-bio.MN", "physics.bio-ph"])
    assert q_field == "(au:Dubuis AND ti:positional) AND (cat:q-bio.MN OR cat:physics.bio-ph)", q_field

    # 3. OpenAlex inverted index abstract reconstruction
    inv = {"Mutual": [0], "information": [1], "is": [2], "4.2": [3], "bits.": [4]}
    assert _reconstruct_openalex_abstract(inv) == "Mutual information is 4.2 bits."

    # 4. Europe PMC JATS XML parser
    sample_jats = """
    <article>
      <front>
        <article-meta>
          <title-group><article-title>Positional information, in bits</article-title></title-group>
          <abstract><p>Gap genes encode 4.2 +/- 0.05 bits of positional information.</p></abstract>
        </article-meta>
      </front>
      <body>
        <sec><title>Results</title><p>Single genes carry ~2 bits; all four carry 4.2 bits.</p></sec>
        <fig><label>Fig. 1</label><caption>Joint expression profiles.</caption></fig>
        <table-wrap><label>Table 1</label><caption>MI values</caption><table><tr><td>Kruppel</td><td>1.95</td></tr></table></table-wrap>
      </body>
    </article>
    """
    parsed_jats = _jats_xml_to_text(sample_jats)
    assert parsed_jats["title"] == "Positional information, in bits"
    assert "4.2 +/- 0.05 bits" in parsed_jats["abstract"]
    assert len(parsed_jats["sections"]) == 1
    assert parsed_jats["figures"][0]["label"] == "Fig. 1"
    assert "Kruppel | 1.95" in parsed_jats["tables"][0]["rows"]

    # 5. PubMed XML parser
    sample_pubmed = """
    <PubmedArticleSet>
      <PubmedArticle>
        <MedlineCitation>
          <PMID>24136800</PMID>
          <Article>
            <Journal><Title>Proceedings of the National Academy of Sciences</Title><JournalIssue><PubDate><Year>2013</Year></PubDate></JournalIssue></Journal>
            <ArticleTitle>Positional information, in bits.</ArticleTitle>
            <Abstract><AbstractText Label="SIGNIFICANCE">Embryonic patterning.</AbstractText></Abstract>
            <AuthorList><Author><LastName>Dubuis</LastName><ForeName>Julien O</ForeName></Author></AuthorList>
          </Article>
          <MeshHeadingList><MeshHeading><DescriptorName>Drosophila</DescriptorName></MeshHeading></MeshHeadingList>
        </MedlineCitation>
        <PubmedData>
          <ArticleIdList>
            <ArticleId IdType="doi">10.1073/pnas.1315642110</ArticleId>
            <ArticleId IdType="pmc">PMC3799354</ArticleId>
          </ArticleIdList>
        </PubmedData>
      </PubmedArticle>
    </PubmedArticleSet>
    """
    pm_recs = _parse_pubmed_xml(ET.fromstring(sample_pubmed))
    assert len(pm_recs) == 1
    assert pm_recs[0]["pmid"] == "24136800"
    assert pm_recs[0]["pmcid"] == "PMC3799354"
    assert pm_recs[0]["doi"] == "10.1073/pnas.1315642110"
    assert pm_recs[0]["authors"] == ["Julien O Dubuis"]
    assert "SIGNIFICANCE: Embryonic patterning." in pm_recs[0]["abstract"]

    # 6. Deduplication & merging across sources
    merged = _merge_records(
        {"source": "arxiv", "arxiv_id": "1201.0198", "title": "Positional information, in bits", "authors": ["J. Dubuis"]},
        pm_recs[0],
    )
    assert merged["pmid"] == "24136800"
    assert merged["pmcid"] == "PMC3799354"
    assert merged["arxiv_id"] == "1201.0198"
    assert set(merged["sources"]) == {"arxiv", "pubmed"}

    # 7. e-print tar extraction: containment, non-regular members and size caps
    import tempfile
    with tempfile.TemporaryDirectory() as tmp:
        base = Path(tmp)
        out = base / "src"
        out.mkdir()

        def _tar(entries: list[tuple[str, bytes | None]]) -> tarfile.TarFile:
            buf = io.BytesIO()
            with tarfile.open(fileobj=buf, mode="w") as w:
                for name, data in entries:
                    info = tarfile.TarInfo(name)
                    if data is None:
                        info.type = tarfile.SYMTYPE
                        info.linkname = "../outside"
                        w.addfile(info)
                    else:
                        info.size = len(data)
                        w.addfile(info, io.BytesIO(data))
            buf.seek(0)
            return tarfile.open(fileobj=buf, mode="r:*")

        with _tar([("main.tex", b"x"), ("sub/a.bib", b"y"), ("../src-evil/x", b"z"),
                   ("../../abs", b"z"), ("link", None)]) as tf:
            got, skipped = _safe_extract_tar(tf, out)
        assert got == ["main.tex", "sub/a.bib"], got
        assert set(skipped) == {"../src-evil/x", "../../abs", "link"}, skipped
        assert not (base / "src-evil").exists(), "sibling-prefix member escaped out_dir"
        with _tar([("f", b"1"), ("f/g", b"2")]) as tf:
            got, skipped = _safe_extract_tar(tf, base / "collide")
        assert (got, skipped) == (["f"], ["f/g"]), (got, skipped)
        for limits, entries in (
            ({"max_members": 2}, [("a", b"1"), ("b", b"2"), ("c", b"3")]),
            ({"max_member_bytes": 4}, [("a", b"12345")]),
            ({"max_total_bytes": 6}, [("a", b"1234"), ("b", b"1234")]),
        ):
            with _tar(entries) as tf:
                try:
                    _safe_extract_tar(tf, base / "capped", **limits)
                except ArchiveLimitError:
                    pass
                else:
                    raise AssertionError(f"limit {limits} not enforced")

    print("scholarly-search.py --self-test: ALL 7 TEST SUITES PASSED")
    return 0


# ---------------------------------------------------------------------------
# CLI Interface
# ---------------------------------------------------------------------------

def main() -> int:
    if "--self-test" in sys.argv:
        return _run_self_test()

    parser = argparse.ArgumentParser(
        description="Unified scholarly literature search & full-text acquisition for PhysProof.",
    )
    sub = parser.add_subparsers(dest="command", required=True)

    # search
    sp_search = sub.add_parser("search", help="Search across scholarly databases")
    sp_search.add_argument("query", help="Search query string")
    sp_search.add_argument(
        "--source", "-s",
        choices=["all", "s2", "arxiv", "crossref", "openalex", "europepmc", "pubmed"],
        default="all",
        help="Database to search (default: all)",
    )
    sp_search.add_argument("--limit", "-n", type=int, default=10, help="Max results per source (default: 10)")
    sp_search.add_argument("--year", "-y", help="Year filter for S2 (e.g. '2020-2026', '2024-')")
    sp_search.add_argument("--category", "-c", action="append", help="arXiv category filter (e.g. hep-lat, quant-ph)")
    sp_search.add_argument("--open-access", action="store_true", help="Filter Europe PMC to open-access only")
    sp_search.add_argument("--verbose", "-v", action="store_true", help="Include abstracts in output")
    sp_search.add_argument("--json", "-j", action="store_true", help="Output raw JSON")

    # lookup
    sp_lookup = sub.add_parser("lookup", help="Look up a specific paper by DOI, arXiv ID, PMID, PMCID, or S2 ID")
    sp_lookup.add_argument("identifier", help="Paper identifier")
    sp_lookup.add_argument("--verbose", "-v", action="store_true", help="Include full abstract")
    sp_lookup.add_argument("--json", "-j", action="store_true", help="Output raw JSON")

    # fulltext
    sp_ft = sub.add_parser("fulltext", help="Fetch full text (Europe PMC JATS XML/text, PMC BioC JSON, or arXiv HTML5)")
    sp_ft.add_argument("identifier", help="PMCID (e.g. PMC3799354), PMID, DOI, or arXiv ID")
    sp_ft.add_argument("--format", "-f", choices=["text", "xml"], default="text", help="Output format (text or xml)")
    sp_ft.add_argument("--json", "-j", action="store_true", help="Output structured JSON")

    # download-pdf
    sp_pdf = sub.add_parser("download-pdf", help="Download a verified %PDF- file (arXiv, Europe PMC, or OpenAlex OA)")
    sp_pdf.add_argument("identifier", help="arXiv ID, PMCID, DOI, or OpenAlex Work ID")
    sp_pdf.add_argument("--output", "-o", required=True, help="Output file path")

    # download-source
    sp_src = sub.add_parser("download-source", help="Download and unpack arXiv TeX e-print source bundle")
    sp_src.add_argument("arxiv_id", help="arXiv identifier (e.g. arXiv:1201.0198)")
    sp_src.add_argument("--output", "-o", required=True, help="Output directory")

    # resolve (OpenAlex 2-step entity resolution)
    sp_res = sub.add_parser("resolve", help="Resolve names to OpenAlex entity IDs (authors, institutions, sources, topics)")
    sp_res.add_argument("entity_type", choices=["works", "authors", "sources", "institutions", "topics", "publishers", "funders", "keywords"])
    sp_res.add_argument("query", help="Name or search phrase")
    sp_res.add_argument("--limit", "-n", type=int, default=5)

    # filter (OpenAlex filter/group_by/sample)
    sp_flt = sub.add_parser("filter", help="Filter, group_by, or sample OpenAlex entities")
    sp_flt.add_argument("--entity", default="works", help="Entity type (default: works)")
    sp_flt.add_argument("--filter", dest="filter_str", default="", help="OpenAlex filter string")
    sp_flt.add_argument("--search", help="Full-text search string")
    sp_flt.add_argument("--sort", help="Sort expression (e.g. cited_by_count:desc)")
    sp_flt.add_argument("--group-by", help="Group-by field for faceted counts")
    sp_flt.add_argument("--sample", type=int, help="Random sample size")
    sp_flt.add_argument("--seed", type=int, help="Random seed for reproducible sampling")
    sp_flt.add_argument("--select", help="Comma-separated fields to return")
    sp_flt.add_argument("--limit", "-n", type=int, default=25)

    # elink (PubMed cross-database links)
    sp_elink = sub.add_parser("elink", help="Find cross-database NCBI Entrez links (gene, protein, nuccore, taxonomy, pubmed)")
    sp_elink.add_argument("ids", nargs="+", help="One or more PMIDs or Entrez IDs")
    sp_elink.add_argument("--dbfrom", default="pubmed")
    sp_elink.add_argument("--db", default="pubmed", help="Target Entrez database (e.g. protein, gene, taxonomy, pubmed)")
    sp_elink.add_argument("--linkname", help="Optional specific linkname")
    sp_elink.add_argument("--discover", action="store_true", help="List all available link types (cmd=acheck)")

    # match-citations (PubMed ecitmatch)
    sp_match = sub.add_parser("match-citations", help="Match pipe-delimited citations (journal|year|vol|page|author|key|) to PMIDs")
    sp_match.add_argument("citations", nargs="+", help="Pipe-delimited citation strings")

    # biorxiv-dates
    sp_bx = sub.add_parser("biorxiv-dates", help="Search bioRxiv/medRxiv over a YYYY-MM-DD date window")
    sp_bx.add_argument("start_date", help="Start date (YYYY-MM-DD)")
    sp_bx.add_argument("end_date", help="End date (YYYY-MM-DD)")
    sp_bx.add_argument("--server", choices=["biorxiv", "medrxiv"], default="biorxiv")
    sp_bx.add_argument("--category", help="Subject category filter")
    sp_bx.add_argument("--keyword", "-k", action="append", help="Case-insensitive keyword filter")
    sp_bx.add_argument("--author", help="Author substring filter")
    sp_bx.add_argument("--limit", "-n", type=int, default=25)

    # citations
    sp_cite = sub.add_parser("citations", help="Get papers citing a given paper (forward)")
    sp_cite.add_argument("identifier", help="Paper identifier")
    sp_cite.add_argument("--limit", "-n", type=int, default=20, help="Max results (default: 20)")
    sp_cite.add_argument("--verbose", "-v", action="store_true", help="Include abstracts")
    sp_cite.add_argument("--json", "-j", action="store_true", help="Output raw JSON")

    # references
    sp_refs = sub.add_parser("references", help="Get papers referenced by a given paper (backward)")
    sp_refs.add_argument("identifier", help="Paper identifier")
    sp_refs.add_argument("--limit", "-n", type=int, default=20, help="Max results (default: 20)")
    sp_refs.add_argument("--verbose", "-v", action="store_true", help="Include abstracts")
    sp_refs.add_argument("--json", "-j", action="store_true", help="Output raw JSON")

    # related
    sp_rel = sub.add_parser("related", help="Get recommended similar papers")
    sp_rel.add_argument("identifier", help="Paper identifier")
    sp_rel.add_argument("--limit", "-n", type=int, default=10, help="Max results (default: 10)")
    sp_rel.add_argument("--verbose", "-v", action="store_true", help="Include abstracts")
    sp_rel.add_argument("--json", "-j", action="store_true", help="Output raw JSON")

    # sweep
    sp_sweep = sub.add_parser("sweep", help="Multi-query research sweep: search + expand top seeds")
    sp_sweep.add_argument("topic", help="Research topic")
    sp_sweep.add_argument("--limit", "-n", type=int, default=10, help="Max results per category (default: 10)")
    sp_sweep.add_argument("--cite-depth", type=int, default=5, help="Citations/refs per seed paper (default: 5)")
    sp_sweep.add_argument("--verbose", "-v", action="store_true", help="Include abstracts")
    sp_sweep.add_argument("--json", "-j", action="store_true", help="Output raw JSON")

    args = parser.parse_args()

    if args.command == "search":
        if args.source == "all":
            results = search_all(args.query, limit=args.limit, year=args.year)
        elif args.source == "s2":
            results = s2_search(args.query, limit=args.limit, year=args.year)
        elif args.source == "arxiv":
            results = arxiv_search(args.query, limit=args.limit, categories=args.category)
        elif args.source == "crossref":
            results = crossref_search(args.query, limit=args.limit)
        elif args.source == "openalex":
            results = openalex_search(args.query, limit=args.limit)
        elif args.source == "europepmc":
            results = europepmc_search(args.query, limit=args.limit, open_access_only=args.open_access)
        elif args.source == "pubmed":
            results = pubmed_search(args.query, limit=args.limit)
        else:
            results = []

        if args.json:
            print(json.dumps(results, indent=2))
        else:
            print(f"Found {len(results)} results for '{args.query}' (source: {args.source}):\n")
            for i, p in enumerate(results, 1):
                print(_format_paper(p, idx=i, verbose=args.verbose))
                print()

    elif args.command == "lookup":
        paper = lookup(args.identifier)
        if not paper:
            print(f"Paper not found: {args.identifier}", file=sys.stderr)
            return 1
        if args.json:
            print(json.dumps(paper, indent=2))
        else:
            print(_format_paper(paper, verbose=True))

    elif args.command == "fulltext":
        ft = fulltext(args.identifier, fmt=args.format)
        if not ft:
            print(f"Full text not available for: {args.identifier}", file=sys.stderr)
            return 1
        if args.json:
            print(json.dumps(ft, indent=2))
        elif args.format == "xml":
            print(ft.get("xml", ""))
        else:
            print(ft.get("plain_text", ""))

    elif args.command == "download-pdf":
        res = download_pdf(args.identifier, args.output)
        print(json.dumps(res, indent=2))
        return 0 if res.get("ok") else 1

    elif args.command == "download-source":
        res = arxiv_download_source(args.arxiv_id, args.output)
        print(json.dumps(res, indent=2))
        return 0 if res.get("ok") else 1

    elif args.command == "resolve":
        res = openalex_resolve(args.entity_type, args.query, per_page=args.limit)
        print(json.dumps(res, indent=2))

    elif args.command == "filter":
        res = openalex_filter(
            entity_type=args.entity,
            filter_str=args.filter_str,
            search=args.search,
            sort=args.sort,
            group_by=args.group_by,
            sample=args.sample,
            seed=args.seed,
            select=args.select,
            limit=args.limit,
        )
        print(json.dumps(res, indent=2))

    elif args.command == "elink":
        if args.discover:
            res = pubmed_discover_links(args.ids[0], dbfrom=args.dbfrom)
        else:
            res = pubmed_elink(args.ids, dbfrom=args.dbfrom, db=args.db, linkname=args.linkname)
        print(json.dumps(res, indent=2))

    elif args.command == "match-citations":
        res = pubmed_match_citations(args.citations)
        print(json.dumps(res, indent=2))

    elif args.command == "biorxiv-dates":
        res = biorxiv_search_dates(
            args.start_date,
            args.end_date,
            server=args.server,
            category=args.category,
            keywords=args.keyword,
            author=args.author,
            max_results=args.limit,
        )
        print(json.dumps(res, indent=2))

    elif args.command == "citations":
        results = citations(args.identifier, limit=args.limit)
        if args.json:
            print(json.dumps(results, indent=2))
        else:
            print(f"Papers citing '{args.identifier}' ({len(results)} results):\n")
            for i, p in enumerate(results, 1):
                print(_format_paper(p, idx=i, verbose=args.verbose))
                print()

    elif args.command == "references":
        results = references(args.identifier, limit=args.limit)
        if args.json:
            print(json.dumps(results, indent=2))
        else:
            print(f"References of '{args.identifier}' ({len(results)} results):\n")
            for i, p in enumerate(results, 1):
                print(_format_paper(p, idx=i, verbose=args.verbose))
                print()

    elif args.command == "related":
        results = related(args.identifier, limit=args.limit)
        if args.json:
            print(json.dumps(results, indent=2))
        else:
            print(f"Papers related to '{args.identifier}' ({len(results)} results):\n")
            for i, p in enumerate(results, 1):
                print(_format_paper(p, idx=i, verbose=args.verbose))
                print()

    elif args.command == "sweep":
        result = sweep(args.topic, limit=args.limit, cite_depth=args.cite_depth)
        if args.json:
            print(json.dumps(result, indent=2))
        else:
            print(_format_sweep(result, verbose=args.verbose))

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
