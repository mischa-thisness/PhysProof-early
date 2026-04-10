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
"""

import argparse
import json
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

# ── Citation Parsing ──────────────────────────────────────────

DOI_RE = re.compile(r'(?:https?://doi\.org/|doi:\s*)(10\.\S+?)(?:\s|$|[)\]>])', re.I)
ARXIV_ID_RE = re.compile(r'(?:arXiv:|arxiv\.org/abs/)([a-zA-Z0-9\-\.\/]+?)(?:\s|$|[)\]>])', re.I)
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
    query = re.sub(r'arXiv:\S+', '', query)
    query = re.sub(r'doi:\s*\S+', '', query, flags=re.I)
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


def research_citation(citation_text, scholarly, dry_run=False):
    """Research a single citation using scholarly APIs.

    Returns dict with: title, authors, year, doi, arxiv_id, abstract,
    citation_count, open_access_url, url
    """
    parsed = parse_citation(citation_text)
    result = {
        'title': None, 'authors': [], 'year': None,
        'doi': parsed['doi'], 'arxiv_id': parsed['arxiv_id'],
        'abstract': None, 'citation_count': None,
        'open_access_url': None, 'url': None,
    }

    if dry_run:
        result['_search_query'] = parsed['search_query']
        result['_parsed'] = parsed
        return result

    # Strategy 1: Direct lookup by DOI (Crossref is authoritative for DOIs)
    if parsed['doi']:
        try:
            paper = scholarly.crossref_lookup(parsed['doi'])
            if paper and 'error' not in paper:
                _merge_crossref(result, paper)
        except Exception:
            pass
        # Enrich with S2 for abstract/citation count
        try:
            paper = scholarly.s2_paper(f"DOI:{parsed['doi']}")
            if paper and 'error' not in paper:
                _merge_s2(result, paper)
        except Exception:
            pass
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
        # Enrich with S2 for citation count
        try:
            s2 = scholarly.s2_paper(f"ArXiv:{parsed['arxiv_id']}")
            if s2 and 'error' not in s2:
                _merge_s2(result, s2)
        except Exception:
            pass
        if result['arxiv_id']:
            return result

    # Strategy 3: Search by text — Crossref first (best for textbooks), then S2, then arXiv
    if parsed['search_query']:
        # Crossref (most reliable for textbooks/books)
        try:
            results = scholarly.crossref_search(parsed['search_query'], max_results=5)
            if results and not any('error' in r for r in results[:1]):
                best = _best_match(results, citation_text)
                if best:
                    _merge_crossref(result, best)
        except Exception:
            pass

        # S2 (best for abstracts and citation counts)
        if not result['abstract']:
            try:
                results = scholarly.s2_search(parsed['search_query'], max_results=3)
                if results and not any('error' in r for r in results[:1]):
                    best = _best_match(results, citation_text)
                    if best:
                        _merge_s2(result, best)
            except Exception:
                pass

        # arXiv (best for preprints and open access)
        if not result.get('open_access_url'):
            try:
                results = scholarly.arxiv_search(parsed['search_query'], max_results=3)
                if results and not any('error' in r for r in results[:1]):
                    best = _best_match(results, citation_text)
                    if best:
                        _merge_arxiv(result, best)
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
    result['citation_count'] = result['citation_count'] or paper.get('citation_count')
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
    if not result['doi'] and paper.get('externalIds'):
        result['doi'] = paper['externalIds'].get('DOI')
    if not result['arxiv_id'] and paper.get('externalIds'):
        result['arxiv_id'] = paper['externalIds'].get('ArXiv')
    oap = paper.get('openAccessPdf') or paper.get('open_access_pdf')
    if oap and isinstance(oap, dict):
        result['open_access_url'] = oap.get('url')
    elif isinstance(oap, str):
        result['open_access_url'] = oap


def _merge_arxiv(result, paper):
    """Merge arXiv paper data into result."""
    result['title'] = result['title'] or paper.get('title')
    result['authors'] = paper.get('authors', result['authors'])
    result['abstract'] = result['abstract'] or paper.get('abstract')
    result['arxiv_id'] = result['arxiv_id'] or paper.get('arxiv_id')
    if paper.get('links', {}).get('pdf'):
        result['open_access_url'] = paper['links']['pdf']
    pub = paper.get('published', '')
    if pub and not result['year']:
        result['year'] = int(pub[:4]) if len(pub) >= 4 else None


def _best_match(results, citation_text):
    """Pick the best matching result by title similarity."""
    citation_lower = citation_text.lower()
    best = None
    best_score = 0
    for r in results:
        title = (r.get('title') or '').lower()
        if not title:
            continue
        # Simple word overlap score
        citation_words = set(re.findall(r'\w{3,}', citation_lower))
        title_words = set(re.findall(r'\w{3,}', title))
        if not citation_words:
            continue
        overlap = len(citation_words & title_words)
        score = overlap / max(len(citation_words), 1)
        # Bonus for author name match
        authors = r.get('authors', [])
        for a in authors:
            name = a.get('name', a) if isinstance(a, dict) else a
            if isinstance(name, str) and any(w in citation_lower for w in name.lower().split()[-1:]):
                score += 0.3
                break
        if score > best_score:
            best_score = score
            best = r
    return best if best_score > 0.2 else None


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
    args = parser.parse_args()

    # Gather all citations
    print("Gathering citations from 3 sources...")
    all_citations = gather_all_citations(LEAN_DIR, SORRY_DB)

    total_files = len(all_citations)
    total_entries = sum(len(v) for v in all_citations.values())
    enriched_count = sum(1 for entries in all_citations.values() for e in entries if is_enriched(e))
    unenriched_count = total_entries - enriched_count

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

            research = research_citation(citation, scholarly, dry_run=args.dry_run)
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


if __name__ == '__main__':
    main()
