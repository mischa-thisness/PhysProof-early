#!/usr/bin/env python3
"""
research-target.py — On-demand internet research for proof targets

Takes a sorry name (or --top N), looks up its reference/strategy from sorry-db,
constructs targeted search queries, and returns structured results.

Designed for use by Claude sessions — call this when you need deeper context
on a sorry's mathematical background before attempting a proof.

Usage:
  python3 scripts/research-target.py <name>               # research a specific sorry
  python3 scripts/research-target.py --top 3               # research top 3 targets
  python3 scripts/research-target.py <name> --queries-only  # show queries without searching
  python3 scripts/research-target.py <name> --mathlib       # focus on Mathlib availability
  python3 scripts/research-target.py <name> --arxiv         # focus on arXiv/papers
  python3 scripts/research-target.py <name> --formalization # focus on prior formalizations
"""

import argparse
import json
import os
import re
import sys


def load_sorry(name):
    """Find a sorry entry by name or substring."""
    with open('.sorry-db') as f:
        db = json.load(f)

    sorrys = db.get('sorrys', [])
    # Exact match on decl_name
    for s in sorrys:
        if s.get('decl_name', '').lower() == name.lower():
            return s
    # Exact match on name
    for s in sorrys:
        if s.get('name', '').lower() == name.lower():
            return s
    # Substring match
    matches = [s for s in sorrys
               if name.lower() in s.get('name', '').lower()
               or name.lower() in s.get('decl_name', '').lower()]
    if len(matches) == 1:
        return matches[0]
    if len(matches) > 1:
        print(f"Ambiguous name '{name}'. Matches:", file=sys.stderr)
        for s in matches:
            print(f"  {s['name']} ({s['file']}:{s['line']})", file=sys.stderr)
        sys.exit(1)
    print(f"No sorry matching '{name}'", file=sys.stderr)
    sys.exit(1)


def load_top_targets(n):
    """Load top N targets using next-target scoring."""
    try:
        import importlib.util
        spec = importlib.util.spec_from_file_location(
            'next_target',
            os.path.join(os.path.dirname(os.path.abspath(__file__)), 'next-target.py'))
        nt = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(nt)

        db = nt.load_db()
        all_sorrys = db.get('sorrys', [])
        audit = nt.load_audit_data()
        repairs = nt.active_repairs()
        cur_session = nt._ps.current_session(db)
        scored = []
        for s in all_sorrys:
            if s.get('status') in ('done', 'blocked', 'stuck', 'orphaned'):
                continue
            if nt.is_permanent(s) or nt.repair_for(s, repairs) is not None:
                continue
            if not nt.check_unblocked(s, all_sorrys):
                continue
            score, _ = nt.score_sorry(s, audit, cur_session)
            scored.append((score, s))
        scored.sort(key=lambda x: -x[0])
        return [s for _, s in scored[:n]]
    except Exception as e:
        print(f"Failed to load targets: {e}", file=sys.stderr)
        sys.exit(1)


def build_queries(sorry, mode='all'):
    """Build targeted search queries for a sorry.

    Returns list of (query_string, category) tuples.
    """
    queries = []
    name = sorry.get('decl_name', sorry.get('name', '').split()[-1])
    reference = sorry.get('reference', '')
    strategy = sorry.get('strategy', '')
    description = sorry.get('description', '')
    file_path = sorry.get('file', '')

    # Extract mathematical domain from file path
    domain = ''
    if 'SpectralTheorem' in file_path or 'PVM' in file_path:
        domain = 'spectral theory operator algebras'
    elif 'FiberBundle' in file_path or 'Connection' in file_path:
        domain = 'differential geometry fiber bundles connections'
    elif 'LieGroup' in file_path or 'LieAlgebra' in file_path:
        domain = 'Lie groups Lie algebras representations'
    elif 'FockSpace' in file_path or 'QFT' in file_path:
        domain = 'quantum field theory Fock space'
    elif 'YangMills' in file_path:
        domain = 'Yang-Mills gauge theory mass gap'
    elif 'Turing' in file_path or 'ItFromBit' in file_path:
        domain = 'computability theory Turing machines'
    elif 'ComputableAnalysis' in file_path or 'FiniteDim' in file_path:
        domain = 'computable analysis numerical linear algebra'
    elif 'Envariance' in file_path or 'QuantumDarwinism' in file_path:
        domain = 'quantum foundations Born rule decoherence'
    elif 'Probability' in file_path or 'MartinLof' in file_path:
        domain = 'algorithmic randomness Kolmogorov complexity'
    elif 'TransferMatrix' in file_path or 'Constructive' in file_path:
        domain = 'constructive quantum field theory lattice'

    # Convert camelCase name to readable terms
    readable = re.sub(r'([a-z])([A-Z])', r'\1 \2', name)
    readable = readable.replace('_', ' ')

    # ── Mathlib queries ──────────────────────────────────────────────
    if mode in ('all', 'mathlib'):
        # Search for the declaration in Mathlib docs
        queries.append((
            f'site:leanprover-community.github.io {name}',
            'mathlib_docs'
        ))
        # Search for related Mathlib theorems
        if domain:
            queries.append((
                f'Mathlib4 Lean4 {readable} {domain}',
                'mathlib_related'
            ))
        # If there's a strategy mentioning specific Mathlib lemmas
        if strategy:
            mathlib_refs = re.findall(r'`([A-Z][a-zA-Z_.]+)`', strategy)
            for ref in mathlib_refs[:2]:
                queries.append((
                    f'site:leanprover-community.github.io {ref}',
                    'mathlib_strategy_ref'
                ))

    # ── arXiv / paper queries ────────────────────────────────────────
    if mode in ('all', 'arxiv'):
        if reference:
            # Extract author names and title keywords
            queries.append((
                f'{reference} formalization proof',
                'reference_search'
            ))
        if description:
            queries.append((
                f'arxiv {readable} {domain} proof',
                'arxiv_description'
            ))

    # ── Formalization queries ────────────────────────────────────────
    if mode in ('all', 'formalization'):
        queries.append((
            f'Lean4 formalization {readable} {domain}',
            'lean4_formalization'
        ))
        queries.append((
            f'formalization "{readable}" Coq Isabelle Agda proof assistant',
            'any_formalization'
        ))
        # Specific Mathlib PR/issue search
        queries.append((
            f'site:github.com/leanprover-community/mathlib4 {readable}',
            'mathlib_github'
        ))

    return queries


def format_research_plan(sorry, queries):
    """Format a research plan for Claude to execute."""
    name = sorry.get('decl_name', sorry.get('name', '').split()[-1])
    lines = []
    lines.append(f'## Research plan for `{name}`')
    lines.append(f'File: {sorry.get("file", "?")}:{sorry.get("line", "?")}')
    lines.append(f'Difficulty: {sorry.get("difficulty", "?")}')
    if sorry.get('strategy'):
        lines.append(f'Strategy: {sorry["strategy"][:200]}')
    if sorry.get('reference'):
        lines.append(f'Reference: {sorry["reference"]}')
    if sorry.get('known_elaborator_errors'):
        lines.append(f'Known errors: {sorry["known_elaborator_errors"][:200]}')
    if sorry.get('required_mathlib_imports'):
        lines.append(f'Mathlib deps: {", ".join(sorry["required_mathlib_imports"][:3])}')
    lines.append('')
    lines.append('### Search queries')
    lines.append('Execute these with WebSearch or Context7:')
    lines.append('')
    for i, (query, category) in enumerate(queries):
        lines.append(f'{i+1}. **[{category}]** `{query}`')
    lines.append('')
    lines.append('### What to look for')
    lines.append('- Existing Mathlib lemmas that could directly prove or decompose this')
    lines.append('- Prior formalizations of the same theorem in any proof assistant')
    lines.append('- Key mathematical techniques used in textbook proofs')
    lines.append('- Known obstacles or impossibility results for formalization')
    lines.append('- Relevant Mathlib PRs or issues (open or merged)')
    return '\n'.join(lines)


def main():
    parser = argparse.ArgumentParser(
        description='Research proof targets via internet search')
    parser.add_argument('name', nargs='?', help='Sorry name (exact or substring)')
    parser.add_argument('--top', type=int, help='Research top N targets')
    parser.add_argument('--queries-only', action='store_true',
                        help='Show queries without executing')
    parser.add_argument('--mathlib', action='store_true',
                        help='Focus on Mathlib availability')
    parser.add_argument('--arxiv', action='store_true',
                        help='Focus on arXiv/papers')
    parser.add_argument('--formalization', action='store_true',
                        help='Focus on prior formalizations')
    parser.add_argument('--json', action='store_true', help='JSON output')
    args = parser.parse_args()

    if not os.path.exists('.sorry-db'):
        print("No .sorry-db found.", file=sys.stderr)
        sys.exit(1)

    # Determine search mode
    mode = 'all'
    if args.mathlib:
        mode = 'mathlib'
    elif args.arxiv:
        mode = 'arxiv'
    elif args.formalization:
        mode = 'formalization'

    # Get targets
    if args.top:
        targets = load_top_targets(args.top)
    elif args.name:
        targets = [load_sorry(args.name)]
    else:
        parser.print_help()
        return

    results = []
    for sorry in targets:
        queries = build_queries(sorry, mode)
        plan = format_research_plan(sorry, queries)
        results.append({
            'name': sorry.get('decl_name', sorry.get('name', '')),
            'queries': [{'query': q, 'category': c} for q, c in queries],
            'plan': plan,
        })

    if args.json:
        json.dump(results, sys.stdout, indent=2)
        return

    if args.queries_only:
        # Compact format for briefing — just name + queries, no boilerplate
        for r in results:
            print(f'### `{r["name"]}`')
            for q in r['queries']:
                print(f'- [{q["category"]}] `{q["query"]}`')
            print()
        return

    for r in results:
        print(r['plan'])
        print()


if __name__ == '__main__':
    main()
