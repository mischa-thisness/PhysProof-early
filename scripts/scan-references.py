#!/usr/bin/env python3
"""scan-references.py -- Extract /- REFERENCES ... -/ blocks from Lean files.

Walks PhysProof/**/*.lean, parses structured REFERENCES blocks, and outputs
.references-db JSON with typed reference entries.

Follows the sorry-scan.sh pattern: regex extraction, atomic JSON write.
"""

import json
import re
import os
import sys
import glob
from datetime import datetime

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
try:
    import plg_lib
except ImportError:
    plg_lib = None

LEAN_DIR = "PhysProof"
DB_FILE = ".references-db"

# Regex to match /- REFERENCES ... -/ blocks (non-greedy, multiline)
REF_BLOCK_RE = re.compile(r'/- REFERENCES\s*\n(.*?)-/', re.DOTALL)

# Regex to match /- NARRATIVE ... -/ blocks
NARRATIVE_BLOCK_RE = re.compile(r'/- NARRATIVE\s*\n(.*?)-/', re.DOTALL)

# Regex to match /- PLAIN ... -/ blocks — the hand-authored Plain-Language Gloss
# (everyday-objects analogy + confidence + optional breaks + inline metaphor
# SVG). This is the source of truth for a node's .plg card and the ONLY source
# of its metaphor SVG (which cannot be honestly auto-generated). The block is
# parsed by plg_lib.parse_lean_plg. docs/PLAIN-LANGUAGE-PROTOCOL.md.
PLAIN_BLOCK_RE = re.compile(r'/- PLAIN\s*\n(.*?)-/', re.DOTALL)

# Regex to match entry start: TYPE: citation text
ENTRY_START_RE = re.compile(r'^(PAPER|TEXTBOOK|EXPERIMENT|OPEN):\s*(.+)')

# Regex to extract arXiv identifiers from citation text
ARXIV_RE = re.compile(r'arXiv:(\S+)')


def auto_generate_urls(entry):
    """Generate URLs from known identifier patterns in citation text."""
    urls = []
    citation = entry.get('citation', '')

    # arXiv ID patterns: arXiv:XXXX.XXXXX or arXiv:category/XXXXXXX
    arxiv_match = ARXIV_RE.search(citation)
    if arxiv_match:
        urls.append('https://arxiv.org/abs/' + arxiv_match.group(1))

    # Explicit url field
    if entry.get('url'):
        if entry['url'] not in urls:
            urls.append(entry['url'])

    return urls


def parse_references_block(block_text, filepath):
    """Parse the content of a /- REFERENCES ... -/ block.

    Returns list of dicts with keys: type, citation, url, description, urls
    """
    entries = []
    current = None

    for line in block_text.split('\n'):
        line_stripped = line.strip()
        if not line_stripped:
            # Blank line: finalize current entry
            if current:
                current['urls'] = auto_generate_urls(current)
                entries.append(current)
                current = None
            continue

        m = ENTRY_START_RE.match(line_stripped)
        if m:
            if current:
                current['urls'] = auto_generate_urls(current)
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
            # Indented continuation line
            if line_stripped.startswith('url:'):
                current['url'] = line_stripped[4:].strip()
            elif line_stripped.startswith('doi:'):
                current['doi'] = line_stripped[4:].strip()
            elif line_stripped.startswith('arxiv:'):
                current['arxiv'] = line_stripped[6:].strip()
            elif line_stripped.startswith('abstract:'):
                current['abstract'] = line_stripped[9:].strip()
            elif line_stripped.startswith('cited_by:'):
                try:
                    current['cited_by'] = int(line_stripped[9:].strip())
                except ValueError:
                    pass
            elif line_stripped.startswith('open_access:'):
                current['open_access'] = line_stripped[12:].strip()
            elif line_stripped.startswith('"'):
                # Description text (strip surrounding quotes)
                desc = line_stripped.strip('"').strip()
                if current['description']:
                    current['description'] += ' ' + desc
                else:
                    current['description'] = desc
            elif line_stripped.endswith('"'):
                # Continuation of quoted description
                desc = line_stripped.strip('"').strip()
                if current['description']:
                    current['description'] += ' ' + desc
                else:
                    current['description'] = desc
        else:
            # Line outside any entry -- warn and skip
            if line_stripped and not line_stripped.startswith('#'):
                print(f"WARNING: Unexpected line in REFERENCES block in {filepath}: {line_stripped[:80]}", file=sys.stderr)

    # Finalize last entry if block doesn't end with blank line
    if current:
        current['urls'] = auto_generate_urls(current)
        entries.append(current)

    return entries


def main():
    lean_dir = LEAN_DIR
    db_file = DB_FILE

    # Allow overriding via command line
    if len(sys.argv) > 1:
        lean_dir = sys.argv[1]
    if len(sys.argv) > 2:
        db_file = sys.argv[2]

    if not os.path.isdir(lean_dir):
        print(f"ERROR: Cannot find Lean source directory: {lean_dir}", file=sys.stderr)
        sys.exit(1)

    results = {}
    total_entries = 0
    narratives_count = 0
    plain_count = 0
    by_type = {'PAPER': 0, 'TEXTBOOK': 0, 'EXPERIMENT': 0, 'OPEN': 0}

    for filepath in sorted(glob.glob(os.path.join(lean_dir, '**/*.lean'), recursive=True)):
        try:
            with open(filepath) as f:
                content = f.read()
        except (IOError, UnicodeDecodeError) as e:
            print(f"WARNING: Could not read {filepath}: {e}", file=sys.stderr)
            continue

        file_refs = []
        for match in REF_BLOCK_RE.finditer(content):
            try:
                refs = parse_references_block(match.group(1), filepath)
                file_refs.extend(refs)
            except Exception as e:
                print(f"WARNING: Error parsing REFERENCES block in {filepath}: {e}", file=sys.stderr)

        # Extract narrative block
        narrative = None
        narr_match = NARRATIVE_BLOCK_RE.search(content)
        if narr_match:
            narrative = narr_match.group(1).strip()
            narratives_count += 1

        # Extract Plain-Language Gloss block (/- PLAIN -/). Parsed into a
        # structured {text, confidence, breaks, svg} via plg_lib so the node
        # card and the coverage gate read a uniform shape.
        plain = None
        plain_match = PLAIN_BLOCK_RE.search(content)
        if plain_match and plg_lib is not None:
            parsed = plg_lib.parse_lean_plg(plain_match.group(1))
            if parsed and parsed.get("text"):
                plain = parsed
                plain_count += 1

        if file_refs or narrative or plain:
            entry = {}
            if file_refs:
                entry["references"] = file_refs
            if narrative:
                entry["narrative"] = narrative
            if plain:
                entry["plain"] = plain
            results[filepath] = entry
            total_entries += len(file_refs)
            for ref in file_refs:
                ref_type = ref.get('type', '')
                if ref_type in by_type:
                    by_type[ref_type] += 1

    files_with_refs = sum(1 for v in results.values() if v.get('references'))

    db = {
        "generated": datetime.now().isoformat(),
        "files": results,
        "stats": {
            "files_with_references": files_with_refs,
            "files_with_narratives": narratives_count,
            "files_with_plain": plain_count,
            "total_entries": total_entries,
            "by_type": by_type,
        },
    }

    # Atomic write via tmpfile + os.replace (same as sorry-scan.sh)
    tmp_file = db_file + '.tmp'
    with open(tmp_file, 'w') as f:
        json.dump(db, f, indent=2)
    os.replace(tmp_file, db_file)

    print(f"Scanned {len(glob.glob(os.path.join(lean_dir, '**/*.lean'), recursive=True))} files, found {total_entries} references in {files_with_refs} files, {narratives_count} narratives, {plain_count} plain-language glosses")


if __name__ == '__main__':
    main()
