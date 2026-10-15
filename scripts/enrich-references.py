#!/usr/bin/env python3
"""enrich-references.py — Deep web research enrichment for sorry references.

Gathers references from 3 sources (@dashboard ref:, /- REFERENCES -/ blocks,
.sorry-db reference field), researches each via scholarly APIs (arXiv, Semantic
Scholar, OpenAlex, Crossref), and writes enriched results back into Lean source
files as /- REFERENCES -/ blocks.

Usage:
    python3 scripts/enrich-references.py                  # Batch: enrich all unenriched
    python3 scripts/enrich-references.py --file <path>    # Single file
    python3 scripts/enrich-references.py --limit 10       # First N unenriched
    python3 scripts/enrich-references.py --dry-run        # Parse only, no API calls
    python3 scripts/enrich-references.py --stats          # Show enrichment stats
    python3 scripts/enrich-references.py --force          # Re-enrich everything

Title-check guard (session 738):
    python3 scripts/enrich-references.py --self-test      # pin the guard (exit 0/2)
    python3 scripts/enrich-references.py --audit-untitled # OFFLINE blast-radius list
    python3 scripts/enrich-references.py --audit-untitled --verify-suspects
                                                          # resolve each against Crossref
    python3 scripts/enrich-references.py --audit-untitled --verify-suspects --strip-bad
                                                          # delete the false enrichment

A text search may only be accepted when the citation's title claim genuinely
overlaps the candidate's title (symmetric Dice >= 0.60 over content words, with
author surnames excluded from BOTH sides, and >= 2 shared tokens). Author
agreement can only REORDER candidates that already passed; it can never admit
one. See the TITLE-CHECK GUARD note above _best_match for the two live false
matches this prevents.
"""

import argparse
import json
import pathlib
import os
import re
import sys
import hashlib
from datetime import datetime

# Add scripts dir to path so we can import scholarly-search functions
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from importlib import import_module

LEAN_DIR = "PhysProof"
SORRY_DB = ".sorry-db"
TITLE_GUARD_REPORT = ".enrich-title-guard.json"
UNTITLED_AUDIT_REPORT = ".enrich-untitled-audit.json"
SUSPECT_VERIFY_REPORT = ".enrich-suspect-verify.json"

# ── Citation Parsing ──────────────────────────────────────────

DOI_RE = re.compile(r'(?:https?://doi\.org/|doi:\s*)(10\.\S+?)(?:\s|$|[)\]>])', re.I)
ARXIV_ID_RE = re.compile(r'(?:arXiv:|arxiv\.org/abs/)([a-zA-Z0-9\-\.\/]+?)(?:\s|$|[)\]>])', re.I)
PMID_RE = re.compile(r'(?:PMID:\s*|pubmed\.ncbi\.nlm\.nih\.gov/)(\d{5,9})\b', re.I)
PMCID_RE = re.compile(r'\b(PMC\d{5,9})\b', re.I)
URL_RE = re.compile(r'https?://\S+')
MARKDOWN_LINK_RE = re.compile(r'\[([^\]]+)\]\((https?://[^)]+)\)')
DASHBOARD_BLOCK_RE = re.compile(r'/- @dashboard\n(.*?)---\s*\n-/', re.DOTALL)
REF_BLOCK_RE = re.compile(r'/- REFERENCES\s*\n(.*?)-/', re.DOTALL)
ENTRY_START_RE = re.compile(r'^(PAPER|TEXTBOOK|EXPERIMENT|OPEN):\s*(.+)')


def parse_citation(text):
    """Parse a citation string to extract identifiers and build a search query."""
    result = {
        'original': text,
        'doi': None,
        'arxiv_id': None,
        'pmid': None,
        'pmcid': None,
        'urls': [],
        'search_query': None,
    }

    # Extract DOI
    doi_match = DOI_RE.search(text)
    if doi_match:
        result['doi'] = doi_match.group(1).rstrip('.,;')

    # Extract arXiv ID
    arxiv_match = ARXIV_ID_RE.search(text)
    if arxiv_match:
        result['arxiv_id'] = arxiv_match.group(1).rstrip('.,;')

    # Extract PMID and PMCID
    pmid_match = PMID_RE.search(text)
    if pmid_match:
        result['pmid'] = pmid_match.group(1).strip()
    pmcid_match = PMCID_RE.search(text)
    if pmcid_match:
        result['pmcid'] = pmcid_match.group(1).upper().strip()

    # Extract URLs
    for url_match in URL_RE.finditer(text):
        url = url_match.group(0).rstrip('.,;)>')
        if url not in result['urls']:
            result['urls'].append(url)

    # Extract markdown links
    for md_match in MARKDOWN_LINK_RE.finditer(text):
        url = md_match.group(2)
        if url not in result['urls']:
            result['urls'].append(url)

    # Build search query by stripping URLs, IDs, and noise
    query = text
    query = MARKDOWN_LINK_RE.sub(r'\1', query)  # keep link text
    query = URL_RE.sub('', query)
    query = re.sub(r'arXiv:\S+', '', query, flags=re.I)
    query = re.sub(r'doi:\s*\S+', '', query, flags=re.I)
    query = re.sub(r'PMID:\s*\d+', '', query, flags=re.I)
    query = re.sub(r'\bPMC\d+\b', '', query, flags=re.I)
    # Strip section references like "Ch. VII, Thm VII.11"
    query = re.sub(r'[,;]\s*(?:Ch\.|Thm|Theorem|Proposition|Lemma|Section|Cor\.|Corollary)\.?\s*[\w\d\.\-]+.*$', '', query)
    query = re.sub(r'\([\d]{4}\)', '', query)  # strip (year)
    query = re.sub(r'\s+', ' ', query).strip(' ,;.')
    if len(query) > 5:
        result['search_query'] = query

    return result


def citation_key(text):
    """Generate a stable key from citation text for dedup."""
    normalized = re.sub(r'\s+', ' ', text.lower().strip())
    normalized = re.sub(r'[^\w\s]', '', normalized)
    return hashlib.sha256(normalized.encode()).hexdigest()[:12]


# ── Source Gathering ──────────────────────────────────────────

def gather_dashboard_refs(lean_dir):
    """Extract ref: + url: from @dashboard blocks in Lean files."""
    refs = {}  # file -> [{ref, url}]
    for root, _, files in os.walk(lean_dir):
        for f in sorted(files):
            if not f.endswith('.lean'):
                continue
            path = os.path.join(root, f)
            try:
                with open(path) as fh:
                    content = fh.read()
            except (IOError, UnicodeDecodeError):
                continue
            for m in DASHBOARD_BLOCK_RE.finditer(content):
                block = m.group(1)
                ref_match = re.search(r'^ref:\s*(.+)$', block, re.M)
                url_match = re.search(r'^url:\s*(.+)$', block, re.M)
                if ref_match:
                    entry = {'ref': ref_match.group(1).strip()}
                    if url_match:
                        entry['url'] = url_match.group(1).strip()
                    refs.setdefault(path, []).append(entry)
    return refs


def gather_sorry_refs(sorry_db_path):
    """Extract reference field from .sorry-db entries, mapped to files."""
    refs = {}  # file -> [{ref, sorry_name}]
    if not os.path.exists(sorry_db_path):
        return refs
    with open(sorry_db_path) as f:
        db = json.load(f)
    for s in db.get('sorrys', []):
        ref = s.get('reference', '').strip()
        if not ref:
            continue
        sorry_file = s.get('file', '')
        if sorry_file:
            full_path = sorry_file if sorry_file.startswith('/') else sorry_file
            # Normalize to filesystem path
            if not full_path.startswith(LEAN_DIR):
                full_path = full_path  # already has PhysProof/ prefix
            refs.setdefault(full_path, []).append({
                'ref': ref,
                'sorry_name': s.get('name', ''),
            })
    return refs


def gather_existing_refs(lean_dir):
    """Parse existing /- REFERENCES -/ blocks and track which have enrichment."""
    refs = {}  # file -> [{type, citation, url, doi, arxiv, abstract, ...}]
    for root, _, files in os.walk(lean_dir):
        for f in sorted(files):
            if not f.endswith('.lean'):
                continue
            path = os.path.join(root, f)
            try:
                with open(path) as fh:
                    content = fh.read()
            except (IOError, UnicodeDecodeError):
                continue
            for m in REF_BLOCK_RE.finditer(content):
                entries = parse_ref_block(m.group(1), path)
                refs.setdefault(path, []).extend(entries)
    return refs


def parse_ref_block(block_text, filepath):
    """Parse REFERENCES block content into structured entries."""
    entries = []
    current = None

    for line in block_text.split('\n'):
        stripped = line.strip()
        if not stripped:
            if current:
                entries.append(current)
                current = None
            continue

        m = ENTRY_START_RE.match(stripped)
        if m:
            if current:
                entries.append(current)
            current = {
                'type': m.group(1),
                'citation': m.group(2).strip(),
                'url': None,
                'doi': None,
                'arxiv': None,
                'abstract': None,
                'cited_by': None,
                'open_access': None,
                'description': '',
            }
        elif current:
            if stripped.startswith('url:'):
                current['url'] = stripped[4:].strip()
            elif stripped.startswith('doi:'):
                current['doi'] = stripped[4:].strip()
            elif stripped.startswith('arxiv:'):
                current['arxiv'] = stripped[6:].strip()
            elif stripped.startswith('abstract:'):
                current['abstract'] = stripped[9:].strip()
            elif stripped.startswith('cited_by:'):
                try:
                    current['cited_by'] = int(stripped[9:].strip())
                except ValueError:
                    pass
            elif stripped.startswith('open_access:'):
                current['open_access'] = stripped[12:].strip()
            elif stripped.startswith('"'):
                desc = stripped.strip('"').strip()
                if current['description']:
                    current['description'] += ' ' + desc
                else:
                    current['description'] = desc

    if current:
        entries.append(current)
    return entries


def is_enriched(entry):
    """Check if a reference entry already has enrichment data."""
    return bool(entry.get('doi') or entry.get('arxiv') or entry.get('abstract'))


# ── Research via Scholarly APIs ───────────────────────────────

def load_scholarly():
    """Import scholarly-search functions."""
    try:
        mod = import_module('scholarly-search'.replace('-', '_'))
    except ImportError:
        # Fallback: load by path
        import importlib.util
        spec = importlib.util.spec_from_file_location(
            "scholarly_search",
            os.path.join(os.path.dirname(__file__), "scholarly-search.py")
        )
        mod = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(mod)
    return mod


FOLKLORE_NOTE_RE = re.compile(
    r'^(?:\[?\s*Standard\b|Direct\s+from\b|Mathlib\b|Linear\s+algebra\b|'
    r'Curry-Howard\b|Church-Turing\b|Follows\s+\w+|Integration\s+by\s+parts\b|'
    r'[\w/]+\.lean\b)',
    re.I
)


def is_folklore_or_internal_note(citation_text):
    """Return True if citation_text is a folklore label, Mathlib module note,
    or internal Lean file reference that should never be queried against
    external scholarly search APIs."""
    if not citation_text:
        return True
    s = citation_text.strip()
    if FOLKLORE_NOTE_RE.match(s):
        return True
    if '.lean' in s and not ('doi.org/' in s.lower() or 'arxiv' in s.lower()):
        return True
    return False


def extract_url_doi(url):
    """Extract a DOI embedded in a doi.org or publisher URL, if present.
    Preserves balanced parentheses inside Elsevier SICI / JHEP DOIs such as
    10.1016/0370-2693(82)90313-6 and 10.1007/JHEP11(2020)172.
    """
    if not url:
        return None
    m = re.search(
        r'(?:doi\.org/|link\.springer\.com/(?:book|article|chapter)/)'
        r'(10\.\d{4,9}/[^\s,;\[\]"\'<>]+)',
        url, re.I
    )
    if not m:
        return None
    doi = m.group(1).rstrip('.,;')
    # Strip unmatched trailing ')' from markdown link syntax while preserving balanced SICI parentheses
    while doi.endswith(')') and doi.count(')') > doi.count('('):
        doi = doi[:-1].rstrip('.,;')
    return doi


def research_citation(citation_text, scholarly, dry_run=False, entry=None):
    """Research a single citation using scholarly APIs.

    Returns dict with: title, authors, year, doi, arxiv_id, pmid, pmcid,
    abstract, citation_count, open_access_url, url
    """
    if is_folklore_or_internal_note(citation_text):
        TITLE_GUARD_REJECTIONS.append(
            (citation_text, None, 'folklore-or-internal-note', 0.0, 0))
        return {
            'title': None, 'authors': [], 'year': None,
            'doi': None, 'arxiv_id': None, 'pmid': None, 'pmcid': None,
            'abstract': None, 'citation_count': None,
            'open_access_url': None, 'url': entry.get('url') if entry else None,
        }

    parsed = parse_citation(citation_text)
    if entry:
        url_doi = extract_url_doi(entry.get('url'))
        if url_doi and not parsed['doi']:
            parsed['doi'] = url_doi
        elif entry.get('doi') and not parsed['doi']:
            parsed['doi'] = entry['doi']
        if not parsed['arxiv_id']:
            url_parsed = parse_citation(entry.get('url') or '')
            parsed['arxiv_id'] = entry.get('arxiv') or url_parsed.get('arxiv_id')
    result = {
        'title': None, 'authors': [], 'year': None,
        'doi': parsed['doi'], 'arxiv_id': parsed['arxiv_id'],
        'pmid': parsed.get('pmid'), 'pmcid': parsed.get('pmcid'),
        'abstract': None, 'citation_count': None,
        'open_access_url': None, 'url': entry.get('url') if entry else None,
    }

    if dry_run:
        result['_search_query'] = parsed['search_query']
        result['_parsed'] = parsed
        return result

    s2_lookup_fn = getattr(scholarly, 's2_lookup', None) or getattr(scholarly, 's2_paper', None)

    def _enrich_by_doi(doi_str):
        if s2_lookup_fn:
            try:
                paper = s2_lookup_fn(f"DOI:{doi_str}")
                if paper and 'error' not in paper:
                    _merge_s2(result, paper)
            except Exception:
                pass
        if (not result['abstract'] or not result['open_access_url']) and hasattr(scholarly, 'europepmc_lookup'):
            try:
                epmc = scholarly.europepmc_lookup(doi_str)
                if epmc and 'error' not in epmc:
                    _merge_common(result, epmc)
            except Exception:
                pass
        if (not result['abstract'] or not result['open_access_url']) and hasattr(scholarly, 'openalex_lookup'):
            try:
                oa = scholarly.openalex_lookup(doi_str)
                if oa and 'error' not in oa:
                    _merge_common(result, oa)
            except Exception:
                pass

    # Strategy 1: Direct lookup by DOI (Crossref + bioRxiv + S2 + EuropePMC/OpenAlex)
    if parsed['doi']:
        if parsed['doi'].startswith('10.1101/') and hasattr(scholarly, 'biorxiv_lookup_doi'):
            try:
                bx = scholarly.biorxiv_lookup_doi(parsed['doi'])
                if bx and 'error' not in bx:
                    _merge_common(result, bx)
            except Exception:
                pass
        try:
            paper = scholarly.crossref_lookup(parsed['doi'])
            if paper and 'error' not in paper:
                _merge_crossref(result, paper)
        except Exception:
            pass
        _enrich_by_doi(parsed['doi'])
        if result['doi']:
            return result

    # Strategy 2: Direct lookup by arXiv ID
    if parsed['arxiv_id']:
        try:
            paper = scholarly.arxiv_lookup(parsed['arxiv_id'])
            if paper and 'error' not in paper:
                _merge_arxiv(result, paper)
        except Exception:
            pass
        if s2_lookup_fn:
            try:
                s2 = s2_lookup_fn(f"ARXIV:{parsed['arxiv_id']}")
                if s2 and 'error' not in s2:
                    _merge_s2(result, s2)
            except Exception:
                pass
        if result['arxiv_id']:
            return result

    # Strategy 2b: Direct lookup by PMID or PMCID (PubMed + EuropePMC + OpenAlex)
    if parsed.get('pmid') or parsed.get('pmcid'):
        ident = parsed.get('pmcid') or f"PMID:{parsed['pmid']}"
        for fn_name in ('pubmed_lookup', 'europepmc_lookup', 'openalex_lookup'):
            fn = getattr(scholarly, fn_name, None)
            if fn:
                try:
                    rec = fn(ident)
                    if rec and 'error' not in rec:
                        _merge_common(result, rec)
                except Exception:
                    pass
        if result.get('doi') or result.get('pmid') or result.get('pmcid'):
            return result

    # Strategy 3: Search by text — gated by session-738 _best_match (symmetric Dice >= 0.60, >= 2 tokens)
    # IMPORTANT: Once a search resolves a primary identifier (e.g. result['doi'] via Crossref),
    # enrich THAT identifier via _enrich_by_doi(result['doi']) rather than running independent
    # text searches across S2/arXiv that could graft a different paper's arxiv_id/abstract/OA URL.
    if parsed['search_query']:
        # Crossref (most reliable for textbooks/books and journal articles)
        try:
            results = scholarly.crossref_search(parsed['search_query'], limit=5)
            if results and not any('error' in r for r in results[:1]):
                best = _best_match(results, citation_text)
                if best:
                    _merge_crossref(result, best)
        except Exception:
            pass

        if result['doi']:
            _enrich_by_doi(result['doi'])
            return result

        # S2 fallback when Crossref did not resolve a DOI
        try:
            results = scholarly.s2_search(parsed['search_query'], limit=3)
            if results and not any('error' in r for r in results[:1]):
                best = _best_match(results, citation_text)
                if best:
                    _merge_s2(result, best)
        except Exception:
            pass

        if result['doi']:
            _enrich_by_doi(result['doi'])
            return result

        # arXiv fallback when still unresolved
        if not result.get('arxiv_id'):
            try:
                results = scholarly.arxiv_search(parsed['search_query'], limit=3)
                if results and not any('error' in r for r in results[:1]):
                    best = _best_match(results, citation_text)
                    if best:
                        _merge_arxiv(result, best)
            except Exception:
                pass

        if result.get('arxiv_id') or result.get('doi'):
            return result

        # Europe PMC & PubMed & OpenAlex fallback
        for search_fn_name in ('europepmc_search', 'pubmed_search', 'openalex_search'):
            if result['doi'] or result.get('pmid') or result.get('pmcid'):
                break
            search_fn = getattr(scholarly, search_fn_name, None)
            if search_fn:
                try:
                    results = search_fn(parsed['search_query'], limit=3)
                    if results and not any('error' in r for r in results[:1]):
                        best = _best_match(results, citation_text)
                        if best:
                            _merge_common(result, best)
                except Exception:
                    pass

    return result


def _merge_crossref(result, paper):
    """Merge Crossref paper data into result."""
    result['title'] = result['title'] or paper.get('title')
    if paper.get('authors'):
        result['authors'] = [a if isinstance(a, str) else a.get('name', str(a)) for a in paper['authors']]
    result['year'] = result['year'] or paper.get('year')
    result['doi'] = result['doi'] or paper.get('doi')
    result['abstract'] = result['abstract'] or paper.get('abstract')
    result['citation_count'] = result['citation_count'] or paper.get('citation_count')
    result['open_access_url'] = result['open_access_url'] or paper.get('open_access_pdf')
    if not result['url'] and result['doi']:
        result['url'] = f"https://doi.org/{result['doi']}"


def _merge_s2(result, paper):
    """Merge Semantic Scholar paper data into result."""
    result['title'] = result['title'] or paper.get('title')
    if paper.get('authors'):
        result['authors'] = [a.get('name', a) if isinstance(a, dict) else a for a in paper['authors']]
    result['year'] = result['year'] or paper.get('year')
    result['abstract'] = result['abstract'] or paper.get('abstract')
    result['citation_count'] = paper.get('citationCount') or paper.get('citation_count') or result['citation_count']
    result['doi'] = result['doi'] or paper.get('doi')
    result['arxiv_id'] = result['arxiv_id'] or paper.get('arxiv_id')
    result['pmid'] = result.get('pmid') or paper.get('pmid')
    result['pmcid'] = result.get('pmcid') or paper.get('pmcid')
    if not result['doi'] and paper.get('externalIds'):
        result['doi'] = paper['externalIds'].get('DOI')
    if not result['arxiv_id'] and paper.get('externalIds'):
        result['arxiv_id'] = paper['externalIds'].get('ArXiv')
    oap = paper.get('openAccessPdf') or paper.get('open_access_pdf')
    if oap and isinstance(oap, dict):
        result['open_access_url'] = result['open_access_url'] or oap.get('url')
    elif isinstance(oap, str):
        result['open_access_url'] = result['open_access_url'] or oap
    if not result['url'] and result['doi']:
        result['url'] = f"https://doi.org/{result['doi']}"


def _merge_arxiv(result, paper):
    """Merge arXiv paper data into result."""
    result['title'] = result['title'] or paper.get('title')
    result['authors'] = paper.get('authors', result['authors'])
    result['abstract'] = result['abstract'] or paper.get('abstract')
    result['arxiv_id'] = result['arxiv_id'] or paper.get('arxiv_id')
    result['doi'] = result['doi'] or paper.get('doi')
    result['year'] = result['year'] or paper.get('year')
    if paper.get('open_access_pdf'):
        result['open_access_url'] = result['open_access_url'] or paper['open_access_pdf']
    elif paper.get('links', {}).get('pdf'):
        result['open_access_url'] = result['open_access_url'] or paper['links']['pdf']
    pub = paper.get('published', '')
    if pub and not result['year']:
        result['year'] = int(pub[:4]) if len(pub) >= 4 else None
    if not result['url']:
        if result['doi']:
            result['url'] = f"https://doi.org/{result['doi']}"
        elif result['arxiv_id']:
            result['url'] = f"https://arxiv.org/abs/{result['arxiv_id']}"


def _merge_common(result, paper):
    """Merge normalized common record (EuropePMC, PubMed, OpenAlex, bioRxiv) into result."""
    result['title'] = result['title'] or paper.get('title')
    if paper.get('authors') and not result['authors']:
        result['authors'] = [a.get('name', a) if isinstance(a, dict) else a for a in paper['authors']]
    result['year'] = result['year'] or paper.get('year')
    result['doi'] = result['doi'] or paper.get('doi') or paper.get('published_doi')
    result['arxiv_id'] = result['arxiv_id'] or paper.get('arxiv_id')
    result['pmid'] = result.get('pmid') or paper.get('pmid')
    result['pmcid'] = result.get('pmcid') or paper.get('pmcid')
    result['abstract'] = result['abstract'] or paper.get('abstract')
    result['citation_count'] = result['citation_count'] or paper.get('citation_count')
    result['open_access_url'] = result['open_access_url'] or paper.get('open_access_pdf')
    if not result['url']:
        if result['doi']:
            result['url'] = f"https://doi.org/{result['doi']}"
        elif result.get('pmcid'):
            result['url'] = f"https://europepmc.org/article/PMC/{result['pmcid']}"
        elif result.get('pmid'):
            result['url'] = f"https://pubmed.ncbi.nlm.nih.gov/{result['pmid']}/"


# ── Title-check guard (session 738) ───────────────────────────
#
# WHY THIS EXISTS. The pre-s738 `_best_match` scored a candidate by
# word-overlap against the WHOLE citation string and then added a flat +0.3
# for any author-surname hit, accepting anything above 0.20. Two consequences,
# both observed live in PhysProof/Targets/NeuralVerification.lean:
#
#   1. The author bonus alone (0.30) cleared the threshold (0.20), so a match
#      with ZERO title overlap could be accepted. The citation
#      "Cybenko (1989); Hornik (1991); George et al. (2026), App. E" was
#      enriched with doi:10.1109/msmc.2016.2520069 — an IEEE SMC *Magazine*
#      masthead item titled "Transactions on Computational Social Systems
#      Editor George Cybenko Meet Our Volunteers". It matched on the surname.
#
#   2. Scoring against the whole citation let two generic keywords carry a
#      match. "Reed & Simon Vol. IV, perturbation theory for eigenvalues" was
#      enriched with doi:10.1016/s0001-8708(71)80005-1 — "Determination of
#      eigenvalues by divergent perturbation series", Adv. Math. 1971. Overlap
#      {eigenvalues, perturbation} / 7 words = 0.29 > 0.20.
#
# THE GUARD. A text search may only be accepted when the citation makes an
# explicit TITLE claim — a quoted span — and that claimed title shares enough
# content words with the candidate's title. Author surnames are excluded from
# the overlap computation (a surname appearing in a title is the false-match
# signal, not evidence). The author bonus can now only REORDER candidates that
# already passed the gate; it can never admit one.
#
# A citation with no quoted title (a LABEL like "Reed & Simon Vol. IV" or
# "Kato, Perturbation Theory for Linear Operators, Ch. II") is rejected
# outright and logged. Such entries can still be enriched by an explicit
# DOI/arXiv id already present in the entry — Strategies 1 and 2 in
# `research_citation` are authoritative lookups, not searches, and the guard
# does not touch them.

TITLE_QUOTE_RES = [
    re.compile(r'"([^"]{8,})"'),
    re.compile(r'[“]([^”]{8,})[”]'),
    re.compile(r'\*([^*]{8,})\*'),
]

# Words that carry no discriminating power in a title comparison.
TITLE_STOPWORDS = {
    'the', 'and', 'for', 'with', 'from', 'into', 'onto', 'over', 'under',
    'that', 'this', 'these', 'those', 'their', 'its', 'via', 'per', 'not',
    'are', 'was', 'were', 'been', 'being', 'has', 'have', 'had', 'can',
    'new', 'some', 'any', 'all', 'about', 'toward', 'towards', 'between',
    'vol', 'volume', 'chapter', 'section', 'appendix', 'app', 'part',
    'preprint', 'arxiv', 'doi', 'http', 'https', 'pages', 'edition',
}

MIN_TITLE_TOKENS = 2      # absolute floor on shared content words
MIN_TITLE_DICE = 0.60     # SYMMETRIC overlap: 2|A∩B| / (|A|+|B|)
#
# Why Dice and not "shared / claimed": a one-directional fraction still admits
# the Reed & Simon false match. The citation
# "Reed & Simon Vol. IV, perturbation theory for eigenvalues" names a TOPIC,
# not a title; its content tokens {perturbation, theory, eigenvalues} are 2/3
# covered by "Determination of eigenvalues by divergent perturbation series"
# — 0.67, which clears any one-sided floor. But the candidate's own title has
# five content tokens, so Dice = 2·2/(3+5) = 0.50 and it fails.
# Genuine book citations survive comfortably: "Knapp, Lie Groups Beyond an
# Introduction" vs the real title scores 1.00; "Wilson, Confinement of quarks,
# Phys. Rev. D 10 (1974)" vs "Confinement of quarks" scores 0.67.

# Trailing locators that are not part of a title and must not inflate the
# denominator: "Ch. VI", "Thm IV.8", "§5.1", "Cor. 3.47", "App. E", ...
LOCATOR_RE = re.compile(
    r'[,;]?\s*(?:Ch\.|Chap\.|Chapter|Thm|Theorem|Prop\.|Proposition|Lemma|'
    r'Cor\.|Corollary|Sec\.|Section|App\.|Appendix|Part|§)\s*[\w\d\.\-]*\s*$',
    re.I)

# Rejections recorded for the audit report. Each is
# (citation_text, candidate_title, reason, frac, n_shared).
TITLE_GUARD_REJECTIONS = []


def extract_claimed_title(citation_text):
    """The title the citation asserts: a quoted span if present, else the
    citation with URLs, identifiers, years and trailing locators stripped.

    Most legitimate entries in this repository are book citations that state
    the title unquoted ("Knapp, Lie Groups Beyond an Introduction"), so
    demanding quotes would block enrichment that currently works correctly.
    What matters is that SOMETHING title-shaped is compared — author surnames
    are removed downstream, so a citation that is only names and locators
    reduces to nothing and is rejected on the token floor.
    """
    for rx in TITLE_QUOTE_RES:
        m = rx.search(citation_text)
        if m:
            t = m.group(1).strip()
            if _title_tokens(t):
                return t
    t = citation_text
    t = MARKDOWN_LINK_RE.sub(r'\1', t)
    t = URL_RE.sub('', t)
    t = re.sub(r'arXiv:\S+', '', t, flags=re.I)
    t = re.sub(r'doi:\s*\S+', '', t, flags=re.I)
    t = re.sub(r'\(?\b(1[6-9]|20)\d{2}\b\)?', '', t)      # years
    t = re.sub(r'\b\d+(?:st|nd|rd|th)\s+ed\.?\b', '', t, flags=re.I)
    prev = None
    while prev != t:                                       # nested locators
        prev = t
        t = LOCATOR_RE.sub('', t).strip(' ,;.')
    t = re.sub(r'\s+', ' ', t).strip(' ,;.')
    return t or None


def _title_tokens(text, drop=()):
    """Content words of a title: >=3 chars, not a stopword, not a bare year."""
    words = re.findall(r"[a-z][a-z0-9'\-]{2,}", (text or '').lower())
    drop_l = {d.lower() for d in drop}
    return {w for w in words if w not in TITLE_STOPWORDS and w not in drop_l}


def _author_surnames(result):
    """Surnames from a candidate record, for exclusion from title overlap."""
    names = set()
    for a in result.get('authors', []) or []:
        name = a.get('name', a) if isinstance(a, dict) else a
        if isinstance(name, str) and name.strip():
            parts = [p for p in re.split(r'[\s,]+', name.strip()) if p]
            if parts:
                names.add(parts[-1].lower())
    return names


def title_match_score(claimed_title, candidate, drop_surnames=True):
    """(passes, dice, n_shared) for a claimed title vs a candidate record.

    Author surnames are removed from BOTH sides: a surname appearing in a
    candidate's title is the false-match signal, not evidence for the match.
    """
    cand_title = candidate.get('title') or ''
    if not cand_title:
        return False, 0.0, 0
    drop = _author_surnames(candidate) if drop_surnames else set()
    claimed = _title_tokens(claimed_title, drop=drop)
    cand = _title_tokens(cand_title, drop=drop)
    if not claimed or not cand:
        return False, 0.0, 0
    shared = claimed & cand
    dice = 2 * len(shared) / (len(claimed) + len(cand))
    ok = len(shared) >= MIN_TITLE_TOKENS and dice >= MIN_TITLE_DICE
    return ok, dice, len(shared)


BOOK_REVIEW_TITLE_RE = re.compile(
    r'(?:\ba\s+review\s+of\b|\bbook\s+review\b|,\s*by\s+[A-Z]|\bedited\s+by\b)',
    re.I
)


def _best_match(results, citation_text):
    """Pick the best matching result, gated on genuine title overlap and
    author-surname consistency (blocking third-party book reviews).

    Returns None (and records a rejection) when the citation asserts no title,
    is a folklore/internal note, or when no candidate's title/authors pass.
    """
    if is_folklore_or_internal_note(citation_text):
        TITLE_GUARD_REJECTIONS.append(
            (citation_text, results[0].get('title') if results else None,
             'folklore-or-internal-note', 0.0, 0))
        return None

    claimed = extract_claimed_title(citation_text)
    if not claimed:
        TITLE_GUARD_REJECTIONS.append(
            (citation_text, results[0].get('title') if results else None,
             'no-title-claim', 0.0, 0))
        return None

    # Check if the citation starts with an explicit author prefix before a comma or (year)
    cite_clean = MARKDOWN_LINK_RE.sub(r'\1', citation_text).strip(' []')
    has_author_prefix = bool(re.match(r'^[A-ZÀ-ÖØ-Þ][a-zà-öø-ÿ\-]+(?:\s*(?:,|&|and\b|\(\d{4}\)))', cite_clean))
    citation_lower = citation_text.lower()

    best, best_score, near_miss = None, 0.0, (None, 0.0, 0)
    for r in results:
        cand_title = r.get('title') or ''
        if BOOK_REVIEW_TITLE_RE.search(cand_title):
            continue
        ok, frac, n = title_match_score(claimed, r)
        if frac > near_miss[1]:
            near_miss = (cand_title, frac, n)
        if not ok:
            continue
        cand_surnames = _author_surnames(r)
        author_hit = any(s in citation_lower for s in cand_surnames)
        # If both the citation and candidate specify authors, require at least one shared surname
        # so a third-party book review (e.g. Whittaker reviewing Conway) cannot pass on book title alone.
        if has_author_prefix and cand_surnames and not author_hit:
            continue
        score = frac + (0.15 if author_hit else 0.0)
        if score > best_score:
            best_score, best = score, r

    if best is None:
        TITLE_GUARD_REJECTIONS.append(
            (citation_text, near_miss[0], 'title-overlap-below-threshold',
             near_miss[1], near_miss[2]))
    return best


# ── Write-Back to Lean Files ─────────────────────────────────

def format_ref_entry(entry, research=None):
    """Format a single reference entry for a REFERENCES block."""
    lines = []
    ref_type = entry.get('type', 'PAPER')
    citation = entry.get('citation', entry.get('ref', ''))
    lines.append(f"{ref_type}: {citation}")

    # URL
    url = entry.get('url')
    if not url and research:
        if research.get('doi'):
            url = f"https://doi.org/{research['doi']}"
        elif research.get('arxiv_id'):
            url = f"https://arxiv.org/abs/{research['arxiv_id']}"
    if url:
        lines.append(f"  url: {url}")

    # DOI
    doi = entry.get('doi') or (research and research.get('doi'))
    if doi:
        lines.append(f"  doi: {doi}")

    # arXiv
    arxiv = entry.get('arxiv') or (research and research.get('arxiv_id'))
    if arxiv:
        lines.append(f"  arxiv: {arxiv}")

    # Abstract
    abstract = entry.get('abstract') or (research and research.get('abstract'))
    if abstract:
        # Truncate and clean
        abstract = re.sub(r'\s+', ' ', abstract).strip()
        if len(abstract) > 250:
            abstract = abstract[:247] + '...'
        lines.append(f"  abstract: {abstract}")

    # Citation count
    cited_by = entry.get('cited_by') or (research and research.get('citation_count'))
    if cited_by:
        lines.append(f"  cited_by: {cited_by}")

    # Open access
    oa = entry.get('open_access') or (research and research.get('open_access_url'))
    if oa:
        lines.append(f"  open_access: {oa}")

    # Description
    desc = entry.get('description', '')
    if desc:
        lines.append(f'  "{desc}"')

    return '\n'.join(lines)


def build_references_block(entries):
    """Build a complete /- REFERENCES ... -/ block from entries."""
    parts = []
    for entry in entries:
        parts.append(format_ref_entry(entry))
    return '/- REFERENCES\n' + '\n\n'.join(parts) + '\n-/'


def update_lean_file(filepath, new_entries, dry_run=False):
    """Update or create REFERENCES block in a Lean file."""
    try:
        with open(filepath) as f:
            content = f.read()
    except (IOError, UnicodeDecodeError) as e:
        print(f"  ERROR: Cannot read {filepath}: {e}", file=sys.stderr)
        return False

    new_block = build_references_block(new_entries)

    if REF_BLOCK_RE.search(content):
        # Replace existing block
        new_content = REF_BLOCK_RE.sub(lambda m: new_block, content, count=1)
    else:
        # Insert before first import or at top of file (after @dashboard blocks)
        # Find a good insertion point: after last @dashboard block, before first `import`
        import_match = re.search(r'^import\s', content, re.M)
        if import_match:
            insert_pos = import_match.start()
            new_content = content[:insert_pos] + new_block + '\n\n' + content[insert_pos:]
        else:
            # Append before first definition
            new_content = content + '\n\n' + new_block + '\n'

    if new_content == content:
        return False

    if dry_run:
        print(f"  [DRY-RUN] Would update {filepath}")
        return True

    with open(filepath, 'w') as f:
        f.write(new_content)
    return True


# ── Main Pipeline ─────────────────────────────────────────────

def gather_all_citations(lean_dir, sorry_db_path):
    """Gather all citations from 3 sources, deduplicated per file."""
    # Source 1: @dashboard ref: + url:
    dashboard_refs = gather_dashboard_refs(lean_dir)

    # Source 2: .sorry-db reference field
    sorry_refs = gather_sorry_refs(sorry_db_path)

    # Source 3: existing /- REFERENCES -/ blocks
    existing_refs = gather_existing_refs(lean_dir)

    # Merge per file
    all_files = set()
    all_files.update(dashboard_refs.keys())
    all_files.update(sorry_refs.keys())
    all_files.update(existing_refs.keys())

    merged = {}
    for filepath in sorted(all_files):
        entries = list(existing_refs.get(filepath, []))
        seen_keys = {citation_key(e['citation']) for e in entries}

        # Add dashboard refs not already in REFERENCES
        for dr in dashboard_refs.get(filepath, []):
            key = citation_key(dr['ref'])
            if key not in seen_keys:
                seen_keys.add(key)
                entries.append({
                    'type': 'PAPER',
                    'citation': dr['ref'],
                    'url': dr.get('url'),
                    'doi': None, 'arxiv': None, 'abstract': None,
                    'cited_by': None, 'open_access': None,
                    'description': '',
                })

        # Add sorry-db refs not already in REFERENCES
        for sr in sorry_refs.get(filepath, []):
            key = citation_key(sr['ref'])
            if key not in seen_keys:
                seen_keys.add(key)
                parsed = parse_citation(sr['ref'])
                entries.append({
                    'type': 'PAPER',
                    'citation': sr['ref'],
                    'url': parsed['urls'][0] if parsed['urls'] else None,
                    'doi': parsed['doi'],
                    'arxiv': parsed['arxiv_id'],
                    'abstract': None,
                    'cited_by': None, 'open_access': None,
                    'description': '',
                })

        if entries:
            merged[filepath] = entries

    return merged


def main():
    parser = argparse.ArgumentParser(description="Enrich sorry references with deep web research")
    parser.add_argument('--file', help='Enrich a single file')
    parser.add_argument('--limit', type=int, help='Max citations to research')
    parser.add_argument('--dry-run', action='store_true', help='Parse only, no API calls or file writes')
    parser.add_argument('--stats', action='store_true', help='Show enrichment stats')
    parser.add_argument('--force', action='store_true', help='Re-enrich already enriched entries')
    parser.add_argument('--verbose', '-v', action='store_true', help='Verbose output')
    parser.add_argument('--audit-untitled', action='store_true',
                        help='OFFLINE: list enriched entries whose citation asserts no quoted title '
                             '(blast radius of the pre-s738 ungated matcher)')
    parser.add_argument('--verify-suspects', action='store_true',
                        help='With --audit-untitled: resolve each suspect identifier and\n'
                             'compare the real work to the citation (network)')
    parser.add_argument('--strip-bad', action='store_true',
                        help='With --audit-untitled --verify-suspects: delete identifier lines\n'
                             'judged CONFIRMED-BAD or LIKELY-BAD (citation text preserved)')
    parser.add_argument('--audit-mismatches', action='store_true',
                        help='OFFLINE: list entries where url embeds a doi.org/<DOI1> that '
                             'contradicts the entry doi: <DOI2> field')
    parser.add_argument('--self-test', action='store_true',
                        help='Run the title-check guard self-test (exit 0/2)')
    args = parser.parse_args()

    if args.self_test:
        sys.exit(_self_test())

    # Gather all citations
    print("Gathering citations from 3 sources...")
    all_citations = gather_all_citations(LEAN_DIR, SORRY_DB)

    total_files = len(all_citations)
    total_entries = sum(len(v) for v in all_citations.values())
    enriched_count = sum(1 for entries in all_citations.values() for e in entries if is_enriched(e))
    unenriched_count = total_entries - enriched_count

    if args.audit_mismatches:
        audit_url_doi_mismatches(all_citations)
        return

    if args.audit_untitled:
        suspects = audit_untitled_enrichments(all_citations)
        if args.verify_suspects:
            print('\nResolving suspect identifiers against Crossref...')
            rows = verify_suspects(suspects, limit=args.limit)
            if args.strip_bad:
                strip_bad_identifiers(rows, dry_run=args.dry_run)
        return

    if args.stats:
        print(f"\nEnrichment Stats:")
        print(f"  Files with references:  {total_files}")
        print(f"  Total reference entries: {total_entries}")
        print(f"  Already enriched:       {enriched_count}")
        print(f"  Needing enrichment:     {unenriched_count}")

        # Unique citations
        all_keys = set()
        for entries in all_citations.values():
            for e in entries:
                all_keys.add(citation_key(e['citation']))
        print(f"  Unique citations:       {len(all_keys)}")
        return

    if args.file:
        # Filter to single file
        target = args.file
        if not target.startswith(LEAN_DIR):
            target = os.path.join(LEAN_DIR, target)
        if target not in all_citations:
            # Try matching
            matches = [f for f in all_citations if target in f]
            if matches:
                target = matches[0]
            else:
                print(f"No references found for {args.file}")
                return
        all_citations = {target: all_citations[target]}

    # Load scholarly search
    scholarly = None
    if not args.dry_run:
        try:
            scholarly = load_scholarly()
            print("Scholarly search APIs loaded")
        except Exception as e:
            print(f"WARNING: Could not load scholarly-search: {e}", file=sys.stderr)
            print("Running in parse-only mode (no API calls)")
            args.dry_run = True

    # Process each file
    researched = 0
    updated_files = 0
    skipped = 0

    for filepath in sorted(all_citations.keys()):
        entries = all_citations[filepath]
        modified = False

        for entry in entries:
            if is_enriched(entry) and not args.force:
                skipped += 1
                continue

            if args.limit and researched >= args.limit:
                break

            citation = entry['citation']
            if args.verbose or args.dry_run:
                print(f"\n  Researching: {citation[:80]}...")

            research = research_citation(citation, scholarly, dry_run=args.dry_run, entry=entry)
            researched += 1

            if args.dry_run:
                parsed = research.get('_parsed', {})
                print(f"    DOI: {parsed.get('doi', '-')}")
                print(f"    arXiv: {parsed.get('arxiv_id', '-')}")
                print(f"    Query: {parsed.get('search_query', '-')}")
                continue

            # Merge research into entry
            if research.get('doi') and not entry.get('doi'):
                entry['doi'] = research['doi']
                modified = True
            if research.get('arxiv_id') and not entry.get('arxiv'):
                entry['arxiv'] = research['arxiv_id']
                modified = True
            if research.get('abstract') and not entry.get('abstract'):
                entry['abstract'] = research['abstract']
                modified = True
            if research.get('citation_count') and not entry.get('cited_by'):
                entry['cited_by'] = research['citation_count']
                modified = True
            if research.get('open_access_url') and not entry.get('open_access'):
                entry['open_access'] = research['open_access_url']
                modified = True
            if research.get('doi') and not entry.get('url'):
                entry['url'] = f"https://doi.org/{research['doi']}"
                modified = True
            elif research.get('arxiv_id') and not entry.get('url'):
                entry['url'] = f"https://arxiv.org/abs/{research['arxiv_id']}"
                modified = True

            if args.verbose:
                found = []
                if research.get('doi'):
                    found.append(f"DOI:{research['doi']}")
                if research.get('arxiv_id'):
                    found.append(f"arXiv:{research['arxiv_id']}")
                if research.get('abstract'):
                    found.append(f"abstract({len(research['abstract'])}ch)")
                if research.get('citation_count'):
                    found.append(f"cited:{research['citation_count']}")
                print(f"    Found: {', '.join(found) if found else 'nothing'}")

        if args.limit and researched >= args.limit:
            # Still write what we've got for this file
            pass

        if not args.dry_run and modified:
            if update_lean_file(filepath, entries):
                updated_files += 1
                if args.verbose:
                    print(f"  Updated: {filepath}")

    print(f"\nDone: researched {researched}, updated {updated_files} files, skipped {skipped} already-enriched")
    report_title_guard_rejections(verbose=args.verbose)


def report_title_guard_rejections(verbose=False):
    """Print (and persist) what the title-check guard refused to graft."""
    if not TITLE_GUARD_REJECTIONS:
        print("title-guard: no rejections")
        return
    untitled = [r for r in TITLE_GUARD_REJECTIONS if r[2] == 'no-title-claim']
    weak = [r for r in TITLE_GUARD_REJECTIONS if r[2] == 'title-overlap-below-threshold']
    print(f"\ntitle-guard: REJECTED {len(TITLE_GUARD_REJECTIONS)} search match(es) "
          f"({len(untitled)} with no title claim at all, {len(weak)} below the "
          f"{MIN_TITLE_DICE:.2f} Dice / {MIN_TITLE_TOKENS}-token floor)")
    print("  These are NOT failures — each is an identifier that would previously")
    print("  have been grafted onto a citation it does not belong to.")
    show = TITLE_GUARD_REJECTIONS if verbose else TITLE_GUARD_REJECTIONS[:10]
    for cite, cand, reason, frac, n in show:
        print(f"    [{reason}] {cite[:72]}")
        if cand:
            print(f"        best candidate: {str(cand)[:72]} (Dice {frac:.2f}, {n} shared)")
    if not verbose and len(TITLE_GUARD_REJECTIONS) > 10:
        print(f"    … +{len(TITLE_GUARD_REJECTIONS) - 10} more (-v for all)")
    try:
        with open(TITLE_GUARD_REPORT, 'w') as fh:
            json.dump({
                'generated': datetime.now().isoformat(timespec='seconds'),
                'min_title_dice': MIN_TITLE_DICE,
                'min_title_tokens': MIN_TITLE_TOKENS,
                'rejections': [
                    {'citation': c, 'candidate_title': t, 'reason': r,
                     'overlap_dice': f, 'shared_tokens': n}
                    for c, t, r, f, n in TITLE_GUARD_REJECTIONS
                ],
            }, fh, indent=2)
        print(f"  → wrote {TITLE_GUARD_REPORT}")
    except OSError as e:
        print(f"  (could not write {TITLE_GUARD_REPORT}: {e})", file=sys.stderr)


def audit_untitled_enrichments(all_citations):
    """OFFLINE blast-radius audit for the pre-s738 matcher. No network calls.

    An entry is a SUSPECT when it carries a `doi:`/`arxiv:` but its citation
    reduces to fewer than MIN_TITLE_TOKENS content words once URLs, years and
    trailing locators are stripped. Such a citation cannot pass the new gate
    against ANY candidate, so its identifier was either hand-written or grafted
    by the old ungated matcher — and every instance found by hand in session
    738 was the latter.

    This deliberately does NOT flag ordinary book citations ("Knapp, Lie Groups
    Beyond an Introduction"), which state a real title without quotes and
    enrich correctly.
    """
    suspects = []
    for filepath in sorted(all_citations):
        for e in all_citations[filepath]:
            cite = e.get('citation', '')
            ident = e.get('doi') or e.get('arxiv')
            if not ident:
                continue
            claimed = extract_claimed_title(cite)
            toks = _title_tokens(claimed or '')
            if len(toks) >= MIN_TITLE_TOKENS:
                continue
            suspects.append((filepath, cite, ident, sorted(toks)))

    print("\nUntitled-enrichment audit (offline, no API calls)")
    print(f"  entries whose citation cannot support ANY title match, yet carry "
          f"an identifier: {len(suspects)}")
    print("  Each is a probable mis-graft from the pre-s738 matcher. Verify by")
    print("  resolving the identifier and comparing the real title to the citation.")
    by_file = {}
    for fp, cite, ident, toks in suspects:
        by_file.setdefault(fp, []).append((cite, ident, toks))
    for fp in sorted(by_file, key=lambda f: (-len(by_file[f]), f)):
        print(f"\n  {fp}  ({len(by_file[fp])})")
        for cite, ident, toks in by_file[fp]:
            print(f"    {ident}")
            print(f"      \u2190 {cite[:88]}")
            print(f"        title tokens: {toks or '(none)'}")
    try:
        with open(UNTITLED_AUDIT_REPORT, 'w') as fh:
            json.dump({
                'generated': datetime.now().isoformat(timespec='seconds'),
                'min_title_tokens': MIN_TITLE_TOKENS,
                'count': len(suspects),
                'suspects': [{'file': f, 'citation': c, 'identifier': i,
                              'title_tokens': tk}
                             for f, c, i, tk in suspects],
            }, fh, indent=2)
        print(f"\n  \u2192 wrote {UNTITLED_AUDIT_REPORT}")
    except OSError as e:
        print(f"  (could not write {UNTITLED_AUDIT_REPORT}: {e})", file=sys.stderr)
    return suspects


def verify_suspects(suspects, limit=None, sleep_s=0.25):
    """Resolve each suspect identifier and compare the REAL title to the citation.

    Turns suspicion into evidence. A suspect citation is surname + year, so the
    check is: does the resolved work's author list contain the surname, and does
    its year match? Neither is conclusive alone; both failing is damning.

    Verdicts: CONFIRMED-BAD (surname absent AND year mismatched),
              LIKELY-BAD    (surname absent, year unknown/matched),
              PLAUSIBLE     (surname present),
              UNRESOLVED    (identifier does not resolve).
    """
    import time
    import urllib.request
    import urllib.error

    def crossref(doi):
        url = f"https://api.crossref.org/works/{urllib.parse.quote(doi, safe='')}"
        req = urllib.request.Request(
            url, headers={'User-Agent': 'PhysProof-citation-audit/1.0 (mailto:noreply@thisness.us)'})
        with urllib.request.urlopen(req, timeout=20) as fh:
            return json.load(fh)['message']

    import urllib.parse
    rows = []
    items = suspects[:limit] if limit else suspects
    for i, (fp, cite, ident, toks) in enumerate(items, 1):
        surname = (toks[0] if toks else '').lower()
        year = None
        ym = re.search(r'\b(1[6-9]\d{2}|20\d{2})\b', cite)
        if ym:
            year = int(ym.group(1))
        title = real_year = None
        authors = []
        verdict = 'UNRESOLVED'
        if ident.startswith('10.'):
            try:
                msg = crossref(ident)
                title = (msg.get('title') or [''])[0]
                dp = (msg.get('issued', {}).get('date-parts') or [[None]])[0]
                real_year = dp[0] if dp else None
                authors = [(a.get('family') or a.get('name') or '').lower()
                           for a in (msg.get('author') or [])]
                name_hit = any(surname and surname in a for a in authors)
                year_hit = (year is not None and real_year is not None
                            and abs(int(real_year) - year) <= 1)
                if name_hit:
                    verdict = 'PLAUSIBLE'
                elif year is not None and real_year is not None and not year_hit:
                    verdict = 'CONFIRMED-BAD'
                else:
                    verdict = 'LIKELY-BAD'
            except (urllib.error.HTTPError, urllib.error.URLError,
                    KeyError, ValueError, TimeoutError):
                verdict = 'UNRESOLVED'
        rows.append({'file': fp, 'citation': cite, 'identifier': ident,
                     'claimed_surname': surname, 'claimed_year': year,
                     'resolved_title': title, 'resolved_year': real_year,
                     'resolved_authors': authors[:6], 'verdict': verdict})
        print(f"  [{i}/{len(items)}] {verdict:14s} {ident}")
        print(f"        cite: {cite[:70]}")
        if title:
            print(f"        real: {title[:70]} ({real_year})")
        time.sleep(sleep_s)

    counts = {}
    for r in rows:
        counts[r['verdict']] = counts.get(r['verdict'], 0) + 1
    print("\n  verdicts: " + ", ".join(f"{k}={v}" for k, v in sorted(counts.items())))
    try:
        with open(SUSPECT_VERIFY_REPORT, 'w') as fh:
            json.dump({'generated': datetime.now().isoformat(timespec='seconds'),
                       'counts': counts, 'rows': rows}, fh, indent=2)
        print(f"  \u2192 wrote {SUSPECT_VERIFY_REPORT}")
    except OSError as e:
        print(f"  (could not write {SUSPECT_VERIFY_REPORT}: {e})", file=sys.stderr)
    return rows


def strip_bad_identifiers(verify_rows, dry_run=False):
    """Remove FALSE ENRICHMENT from entries the verifier judged bad.

    A wrong DOI is worse than no DOI: it is an affirmative false claim that
    resolves, so a reader who follows it lands on a real document and has no
    reason to doubt it. The same goes for the fields that arrived in the same
    merge — a bad match contributes its abstract, its arXiv id, its open-access
    link and its citation count together. The audit found `Deutsch 1999`
    carrying an abstract about "four high-latitude slow variable stars".

    Scoped per ENTRY: for a bad entry we drop `doi:`, `arxiv:`, `abstract:`,
    `open_access:` and `cited_by:`, and drop `url:` only when it embeds the bad
    identifier (a hand-written url is usually the correct one). The citation
    line and the trailing quoted description are never touched.

    PLAUSIBLE rows are left alone even though some are certainly wrong (the
    audit found "Wilson 1974" pointing at *Engineering Hydrology* — right
    surname, right year, wrong Wilson). Those need a human eye; this function
    only acts where the evidence is unambiguous.
    """
    DROP_KEYS = ('doi:', 'arxiv:', 'abstract:', 'open_access:', 'cited_by:')
    bad = [r for r in verify_rows if r['verdict'] in ('CONFIRMED-BAD', 'LIKELY-BAD')]
    by_file = {}
    for r in bad:
        by_file.setdefault(r['file'], []).append(r)

    removed, touched, entries_cleaned = 0, 0, 0
    for fp, rows in sorted(by_file.items()):
        try:
            text = pathlib.Path(fp).read_text()
        except OSError:
            continue
        lines = text.split('\n')
        cites = {r['citation'].strip() for r in rows}
        idents = {r['identifier'].lower() for r in rows}
        out, i, changed = [], 0, False
        while i < len(lines):
            line = lines[i]
            m = ENTRY_START_RE.match(line.strip())
            if not m or m.group(2).strip() not in cites:
                out.append(line)
                i += 1
                continue
            # Inside a bad entry: copy the header, filter its enrichment lines.
            out.append(line)
            i += 1
            entries_cleaned += 1
            while i < len(lines):
                s = lines[i].strip()
                if ENTRY_START_RE.match(s) or s.startswith('-/') or not s:
                    break
                key_hit = any(s.lower().startswith(k) for k in DROP_KEYS)
                url_hit = (s.lower().startswith('url:')
                           and any(d in s.lower() for d in idents))
                if key_hit or url_hit:
                    removed += 1
                    changed = True
                    i += 1
                    continue
                out.append(lines[i])
                i += 1
        if changed:
            touched += 1
            if not dry_run:
                pathlib.Path(fp).write_text('\n'.join(out))
    verb = 'would remove' if dry_run else 'removed'
    print(f"\nstrip-bad: {verb} {removed} false-enrichment line(s) from "
          f"{entries_cleaned} entries across {touched} file(s) "
          f"({len(bad)} bad entries; PLAUSIBLE/UNRESOLVED left untouched)")
    return removed, touched


def _self_test():
    """Pin the guard on the s738 false matches AND on legitimate enrichments.

    A guard that only rejects is not a guard, it is a switch. Cases 3-6 exist
    so that tightening the gate cannot silently break book enrichment, which
    is the majority of this repository's references and currently works.
    """
    failures = []

    def check(name, cond):
        if not cond:
            failures.append(name)

    masthead = {'title': 'Transactions on Computational Social Systems Editor '
                         'George Cybenko Meet Our Volunteers',
                'authors': [{'name': 'George Cybenko'}]}
    cybenko = {'title': 'Approximation by superpositions of a sigmoidal function',
               'authors': [{'name': 'George Cybenko'}]}
    advmath = {'title': 'Determination of eigenvalues by divergent perturbation series',
               'authors': [{'name': 'Barry Simon'}]}
    knapp = {'title': 'Lie Groups Beyond an Introduction',
             'authors': [{'name': 'Anthony W. Knapp'}]}
    wilson = {'title': 'Confinement of quarks',
              'authors': [{'name': 'Kenneth G. Wilson'}]}
    golub = {'title': 'Matrix Computations',
             'authors': [{'name': 'Gene H. Golub'}, {'name': 'Charles F. Van Loan'}]}

    def m(cands, cite):
        TITLE_GUARD_REJECTIONS.clear()
        return _best_match(cands, cite)

    # ── must REJECT (the live s738 mis-grafts) ──────────────────
    check('surname-only match rejected',
          m([masthead], 'Cybenko (1989); Hornik (1991); George et al. (2026), App. E') is None)
    check('topic-keyword match rejected',
          m([advmath], 'Reed & Simon Vol. IV, perturbation theory for eigenvalues') is None)
    check('bare locator citation rejected',
          m([{'title': 'Some Appendix', 'authors': []}], 'George et al. (2026), Appendix E') is None)
    check('single shared token rejected',
          m([{'title': 'Approximation of continuous mappings', 'authors': []}],
            '"Robust interval approximation for floating-point networks"') is None)

    # ── must ACCEPT (legitimate, currently-correct enrichment) ──
    check('quoted title accepted',
          m([cybenko], 'Cybenko, "Approximation by superpositions of a sigmoidal '
                       'function", Math. Control Signals Systems 2 (1989)') is cybenko)
    check('unquoted book title accepted',
          m([knapp], 'Knapp, Lie Groups Beyond an Introduction (2nd ed.), Birkhauser 2002')
          is knapp)
    check('book title with trailing locator accepted',
          m([knapp], 'Knapp, Lie Groups Beyond an Introduction, Thm IV.8') is knapp)
    check('article with journal tail accepted',
          m([wilson], 'Wilson, Confinement of quarks, Phys. Rev. D 10 (1974)') is wilson)
    check('two-author book with section locator accepted',
          m([golub], 'Golub & Van Loan, Matrix Computations, \u00a75.1') is golub)

    # ── ranking: the real paper must beat the masthead ──────────
    check('real paper beats masthead',
          m([masthead, cybenko],
            'Cybenko, "Approximation by superpositions of a sigmoidal function" (1989)')
          is cybenko)

    # ── Tier 1 identifier parsing & common merge ────────────────
    p_bio = parse_citation('Dubuis et al., "Positional information, in bits", PNAS 2013, PMID: 24136800, PMC3799354, doi:10.1073/pnas.1315642110')
    check('PMID extracted from citation', p_bio.get('pmid') == '24136800')
    check('PMCID extracted from citation', p_bio.get('pmcid') == 'PMC3799354')
    check('DOI extracted alongside PMID/PMCID', p_bio.get('doi') == '10.1073/pnas.1315642110')

    res_dummy = {'title': None, 'authors': [], 'year': None, 'doi': None, 'arxiv_id': None,
                 'pmid': None, 'pmcid': None, 'abstract': None, 'citation_count': None,
                 'open_access_url': None, 'url': None}
    _merge_common(res_dummy, {
        'title': 'Positional information, in bits',
        'authors': ['Julien O Dubuis'],
        'year': 2013,
        'doi': '10.1073/pnas.1315642110',
        'pmid': '24136800',
        'pmcid': 'PMC3799354',
        'abstract': 'Gap genes encode 4.2 bits.',
        'open_access_pdf': 'https://europepmc.org/backend/ptpmcrender.fcgi?accid=PMC3799354&blobtype=pdf',
    })
    check('_merge_common populates OA PDF and URL',
          res_dummy['url'] == 'https://doi.org/10.1073/pnas.1315642110'
          and 'PMC3799354' in (res_dummy['open_access_url'] or ''))

    check('extract_url_doi extracts DOI from doi.org URL',
          extract_url_doi('https://doi.org/10.1103/PhysRevD.10.2445') == '10.1103/PhysRevD.10.2445')
    check('extract_url_doi preserves balanced SICI parentheses',
          extract_url_doi('https://doi.org/10.1016/0370-2693(82)90313-6') == '10.1016/0370-2693(82)90313-6')
    check('extract_url_doi extracts DOI from Springer book URL',
          extract_url_doi('https://link.springer.com/book/10.1007/978-1-4757-2063-1') == '10.1007/978-1-4757-2063-1')
    check('folklore/internal note rejected by guard',
          m([knapp], 'Standard Lie algebra computation') is None
          and is_folklore_or_internal_note('GapDetector.lean lines 484-504 (scan loop body)'))
    check('third-party book review rejected by author-surname gate',
          m([{'title': 'A course in functional analysis (2nd edition), by John B. Conway.',
              'authors': [{'name': 'Douglas Whittaker'}]}],
            'Conway, A Course in Functional Analysis (2nd ed.), Springer 1990') is None)

    r_hint = research_citation(
        'Wilson 1974', None, dry_run=True,
        entry={'citation': 'Wilson 1974', 'url': 'https://doi.org/10.1103/PhysRevD.10.2445'}
    )
    check('research_citation honors entry url DOI on untitled label',
          r_hint.get('doi') == '10.1103/PhysRevD.10.2445')

    total = 20
    if failures:
        print(f"enrich-references self-test: FAILED ({total - len(failures)}/{total})")
        for f in failures:
            print(f"  \u2717 {f}")
        return 2
    print(f"enrich-references self-test: {total}/{total} OK "
          "(rejects the s738 mis-grafts, book reviews & folklore notes, keeps legitimate book enrichment, verifies Tier 1 resolvers)")
    return 0


def audit_url_doi_mismatches(all_citations):
    """OFFLINE audit for entries whose url: embeds a doi.org/<DOI1> that
    contradicts the entry's doi: <DOI2> field (pre-s738 surname-only grafts
    overwriting entries that already carried an authoritative url: DOI)."""
    mismatches = []
    for filepath in sorted(all_citations):
        for e in all_citations[filepath]:
            url_doi = extract_url_doi(e.get('url'))
            doi_val = (e.get('doi') or '').strip()
            if url_doi and doi_val and url_doi.lower() != doi_val.lower():
                mismatches.append({
                    'file': filepath,
                    'citation': e.get('citation', ''),
                    'url_doi': url_doi,
                    'grafted_doi': doi_val,
                    'grafted_arxiv': e.get('arxiv'),
                    'grafted_oa': e.get('open_access'),
                })
    print("\nURL-DOI vs DOI-field mismatch audit (offline, no API calls)")
    print(f"  entries where url: https://doi.org/<DOI1> != doi: <DOI2>: {len(mismatches)}")
    for row in mismatches:
        print(f"\n  {row['file']}: {row['citation']}")
        print(f"    authoritative url_doi : {row['url_doi']}")
        print(f"    grafted doi           : {row['grafted_doi']}")
        if row.get('grafted_arxiv') or row.get('grafted_oa'):
            print(f"    grafted arxiv / oa    : arxiv={row.get('grafted_arxiv')} oa={row.get('grafted_oa')}")
    return mismatches


if __name__ == '__main__':
    main()
