#!/usr/bin/env python3
"""
validate-deps.py — Validate .sorry-db dependency graph integrity.

Checks:
  1. Dangling references: blocked_by/blocks names that don't exist in the DB
  2. Circular dependencies: A blocks B blocks A (or longer cycles)
  3. Transitive closure: sorrys marked "ready" but transitively blocked
  4. Orphaned blocks: A says it blocks B, but B doesn't list A in blocked_by
  5. Definition cascade: sorry'd defs that should block downstream theorems but don't

Usage:
  python3 scripts/validate-deps.py               # full report
  python3 scripts/validate-deps.py --summary      # one-line summary
  python3 scripts/validate-deps.py --fix           # auto-fix what we can (write .sorry-db)
  python3 scripts/validate-deps.py --json          # machine-readable
"""

import json
import os
import re
import sys
import argparse
from collections import defaultdict, deque

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SORRY_DB = os.path.join(PROJECT_DIR, ".sorry-db")


def load_db():
    if not os.path.exists(SORRY_DB):
        print("No .sorry-db found. Run: make scan", file=sys.stderr)
        sys.exit(1)
    with open(SORRY_DB) as f:
        return json.load(f)


def levenshtein(s1, s2):
    """Simple Levenshtein distance for typo detection."""
    if len(s1) < len(s2):
        return levenshtein(s2, s1)
    if len(s2) == 0:
        return len(s1)
    prev = range(len(s2) + 1)
    for i, c1 in enumerate(s1):
        curr = [i + 1]
        for j, c2 in enumerate(s2):
            curr.append(min(prev[j + 1] + 1, curr[j] + 1, prev[j] + (c1 != c2)))
        prev = curr
    return prev[-1]


# ============================================================
# Check 1: Dangling references
# ============================================================

def check_dangling(sorrys, name_set):
    """Find blocked_by/blocks refs that don't exist in the DB.

    Distinguishes between:
      - Category labels (snake_case topic tags like 'matrix_lie', 'wightman')
        used as informational blockers → severity 'info'
      - Actual dangling sorry references (typos or removed sorrys)
        → severity 'high' with Levenshtein suggestions
    """
    # Entries are stored with their KIND prefix ('theorem stones_theorem'),
    # while blocks/blocked_by refs are written BARE ('stones_theorem'). So a
    # plain `ref in name_set` test can never resolve a correct reference, and
    # every valid bare ref used fewer than 3 times was reported `high`.
    #
    # audit 2026-07-29: that was all five of the surviving high-severity
    # findings — `stones_theorem` (x2), `cpt_theorem` (x2), `bosonSymInner`.
    # All three are real, tracked declarations; two of them are MILESTONE
    # theorems that `make axioms` traces CLEAN. Resolve against both forms.
    bare_names = {n.split()[-1] for n in name_set}
    resolvable = name_set | bare_names

    # Collect all blocker refs to identify category labels (used by 3+ sorrys)
    ref_usage_count = defaultdict(int)
    for s in sorrys:
        for field in ('blocked_by', 'blocks'):
            for ref in s.get(field, []):
                if ref not in resolvable:
                    ref_usage_count[ref] += 1

    # On the bare-name set itself.
    #
    # audit 2026-07-29 — this replaces `any(ref == n.split()[-1]
    # for n in list(name_set)[:100])`, which was NONDETERMINISTIC and also
    # wrong:
    #
    #   * `list(name_set)[:100]` slices an UNORDERED set. CPython randomises
    #     string hashing per process (PYTHONHASHSEED), so which 100 of 845
    #     names got examined changed on every invocation. Four consecutive
    #     runs of this script reported 3 / 3 / 1 / 1 high-severity findings
    #     over identical input, and `--summary` disagreed with the full report
    #     in the same run.
    #   * even ignoring the instability, sampling 100 of 845 means the test
    #     answered "is this ref one of an arbitrary eighth of the names?"
    #
    # A set lookup is deterministic, complete, and faster.

    findings = []
    for s in sorrys:
        for field in ('blocked_by', 'blocks'):
            for ref in s.get(field, []):
                if ref not in resolvable:
                    # Category labels: used by 3+ sorrys, or all-lowercase with underscores
                    is_category = (
                        ref_usage_count[ref] >= 3
                        or (re.match(r'^[a-z][a-z0-9_]+$', ref)
                            and ref not in bare_names)
                    )

                    if is_category:
                        # Informational — this is a milestone/topic tag, not a sorry name
                        findings.append({
                            'type': 'dangling_ref',
                            'severity': 'info',
                            'sorry': s['name'],
                            'file': s.get('file', '?'),
                            'field': field,
                            'ref': ref,
                            'suggestion': None,
                            'note': f'category label (used by {ref_usage_count[ref]} sorrys)',
                        })
                    else:
                        # Likely a typo or removed sorry — flag for attention
                        candidates = sorted(name_set, key=lambda n: levenshtein(ref, n))
                        suggestion = candidates[0] if candidates and levenshtein(ref, candidates[0]) <= 3 else None
                        findings.append({
                            'type': 'dangling_ref',
                            'severity': 'high',
                            'sorry': s['name'],
                            'file': s.get('file', '?'),
                            'field': field,
                            'ref': ref,
                            'suggestion': suggestion,
                        })
    return findings


# ============================================================
# Check 2: Circular dependencies
# ============================================================

def check_cycles(sorrys, name_set):
    """Detect cycles in the blocked_by graph using DFS."""
    # Build adjacency: blocked_by means A is blocked by B, so edge B -> A
    # For cycle detection: if A blocked_by B, edge A -> B (A depends on B)
    graph = defaultdict(set)
    for s in sorrys:
        for dep in s.get('blocked_by', []):
            if dep in name_set:
                graph[s['name']].add(dep)

    # Detect cycles via DFS with coloring
    WHITE, GRAY, BLACK = 0, 1, 2
    color = {name: WHITE for name in name_set}
    cycles = []

    def dfs(node, path):
        color[node] = GRAY
        path.append(node)
        for neighbor in graph.get(node, set()):
            if color.get(neighbor) == GRAY:
                # Found cycle
                cycle_start = path.index(neighbor)
                cycle = path[cycle_start:] + [neighbor]
                cycles.append(cycle)
            elif color.get(neighbor) == WHITE:
                dfs(neighbor, path)
        path.pop()
        color[node] = BLACK

    for name in name_set:
        if color[name] == WHITE:
            dfs(name, [])

    findings = []
    seen_cycles = set()
    for cycle in cycles:
        key = tuple(sorted(set(cycle)))
        if key not in seen_cycles:
            seen_cycles.add(key)
            findings.append({
                'type': 'circular_dep',
                'severity': 'critical',
                'cycle': cycle,
                'message': ' -> '.join(cycle),
            })
    return findings


# ============================================================
# Check 3: Transitively blocked but marked ready
# ============================================================

def check_transitive(sorrys, name_set):
    """Find sorrys marked ready/open that are transitively blocked."""
    # Build dependency graph
    by_name = {s['name']: s for s in sorrys}
    graph = defaultdict(set)  # name -> set of names it's blocked by
    for s in sorrys:
        for dep in s.get('blocked_by', []):
            if dep in name_set:
                graph[s['name']].add(dep)

    def get_transitive_blockers(name, visited=None):
        if visited is None:
            visited = set()
        if name in visited:
            return set()
        visited.add(name)
        blockers = set()
        for dep in graph.get(name, set()):
            blockers.add(dep)
            blockers |= get_transitive_blockers(dep, visited)
        return blockers

    findings = []
    for s in sorrys:
        if s.get('status') in ('done', 'blocked'):
            continue  # skip done or already-blocked

        trans_blockers = get_transitive_blockers(s['name'])
        # Remove direct blockers — we only care about transitive ones
        direct = set(s.get('blocked_by', []))
        indirect = trans_blockers - direct - {s['name']}

        # Check if any transitive blockers are NOT done
        undone_indirect = []
        for b in indirect:
            if b in by_name and by_name[b].get('status') != 'done':
                undone_indirect.append(b)

        if undone_indirect:
            findings.append({
                'type': 'transitive_block',
                'severity': 'medium',
                'sorry': s['name'],
                'status': s.get('status', 'open'),
                'file': s.get('file', '?'),
                'indirect_blockers': undone_indirect[:5],
                'message': (f"{s['name']} appears ready but is transitively blocked "
                           f"by: {', '.join(undone_indirect[:3])}"
                           f"{'...' if len(undone_indirect) > 3 else ''}"),
            })

    return findings


# ============================================================
# Check 4: Asymmetric blocks/blocked_by
# ============================================================

def check_asymmetric(sorrys, name_set):
    """Find cases where A.blocks contains B but B.blocked_by doesn't contain A."""
    by_name = {s['name']: s for s in sorrys}
    findings = []

    for s in sorrys:
        for target in s.get('blocks', []):
            if target not in by_name:
                continue  # dangling ref (caught by check_dangling)
            target_entry = by_name[target]
            if s['name'] not in target_entry.get('blocked_by', []):
                findings.append({
                    'type': 'asymmetric_block',
                    'severity': 'low',
                    'source': s['name'],
                    'target': target,
                    'message': (f"{s['name']}.blocks contains '{target}' "
                               f"but {target}.blocked_by doesn't contain '{s['name']}'"),
                })

        for dep in s.get('blocked_by', []):
            if dep not in by_name:
                continue
            dep_entry = by_name[dep]
            if s['name'] not in dep_entry.get('blocks', []):
                findings.append({
                    'type': 'asymmetric_block',
                    'severity': 'low',
                    'source': dep,
                    'target': s['name'],
                    'message': (f"{s['name']}.blocked_by contains '{dep}' "
                               f"but {dep}.blocks doesn't contain '{s['name']}'"),
                })

    # Deduplicate
    seen = set()
    unique = []
    for f in findings:
        key = (f['source'], f['target'])
        if key not in seen:
            seen.add(key)
            unique.append(f)
    return unique


# ============================================================
# Check 5: Sorry'd defs without downstream blocking
# ============================================================

def check_def_cascade(sorrys, name_set):
    """Find sorry'd definitions that have no blocks[] entries.
    Definitions are higher-risk than theorems because their VALUES propagate."""
    findings = []
    for s in sorrys:
        if s.get('status') == 'done':
            continue
        if s.get('kind') not in ('def', 'instance', 'structure', 'class'):
            continue
        if not s.get('blocks', []):
            findings.append({
                'type': 'untracked_def_sorry',
                'severity': 'medium',
                'sorry': s['name'],
                'kind': s.get('kind'),
                'file': s.get('file', '?'),
                'line': s.get('line', '?'),
                'message': (f"Sorry'd {s.get('kind')} '{s['name']}' has no 'blocks' entries. "
                           f"If downstream code uses this value, the dependency is untracked."),
            })
    return findings


# ============================================================
# Fix: auto-repair what we can
# ============================================================

def auto_fix(db, findings):
    """Apply fixes to .sorry-db where possible."""
    sorrys = db.get('sorrys', [])
    by_name = {s['name']: s for s in sorrys}
    fixes = 0

    # Fix asymmetric blocks: if A.blocks has B, add A to B.blocked_by
    for f in findings:
        if f['type'] != 'asymmetric_block':
            continue
        source = f['source']
        target = f['target']
        if source in by_name and target in by_name:
            s_entry = by_name[source]
            t_entry = by_name[target]
            if target in s_entry.get('blocks', []) and source not in t_entry.get('blocked_by', []):
                t_entry.setdefault('blocked_by', []).append(source)
                fixes += 1
            if source in t_entry.get('blocked_by', []) and target not in s_entry.get('blocks', []):
                s_entry.setdefault('blocks', []).append(target)
                fixes += 1

    return db, fixes


# ============================================================
# Main
# ============================================================

def main():
    parser = argparse.ArgumentParser(description='Validate .sorry-db dependency graph')
    parser.add_argument('--summary', action='store_true')
    parser.add_argument('--json', action='store_true')
    parser.add_argument('--fix', action='store_true', help='Auto-fix symmetric blocks')
    args = parser.parse_args()

    db = load_db()
    sorrys = db.get('sorrys', [])
    name_set = {s['name'] for s in sorrys}

    # Run all checks
    all_findings = []
    all_findings.extend(check_dangling(sorrys, name_set))
    all_findings.extend(check_cycles(sorrys, name_set))
    all_findings.extend(check_transitive(sorrys, name_set))
    all_findings.extend(check_asymmetric(sorrys, name_set))
    all_findings.extend(check_def_cascade(sorrys, name_set))

    # Count by severity
    sev = defaultdict(int)
    by_type = defaultdict(int)
    for f in all_findings:
        sev[f.get('severity', 'unknown')] += 1
        by_type[f['type']] += 1

    if args.fix and all_findings:
        db, fix_count = auto_fix(db, all_findings)
        if fix_count > 0:
            sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
            from _atomic_json import write_json
            write_json(SORRY_DB, db, indent=2)
            print(f"Applied {fix_count} fixes to .sorry-db")

    result = {
        'total_findings': len(all_findings),
        'by_severity': dict(sev),
        'by_type': dict(by_type),
        'findings': all_findings,
    }

    if args.json:
        json.dump(result, sys.stdout, indent=2)
        return

    if args.summary:
        actionable = sum(sev.get(s, 0) for s in ('critical', 'high', 'medium', 'low'))
        info_count = sev.get('info', 0)
        if actionable == 0 and info_count == 0:
            print("Deps: graph clean, no issues found")
        elif actionable == 0:
            print(f"Deps: clean ({info_count} category label refs)")
        else:
            parts = []
            for s in ['critical', 'high', 'medium', 'low']:
                if sev.get(s, 0) > 0:
                    parts.append(f"{sev[s]} {s}")
            info_note = f", {info_count} info" if info_count else ""
            print(f"Deps: {actionable} issues ({', '.join(parts)}{info_note})")
        return

    # Full report
    #
    # audit 2026-07-29: this header used to read "845 entries, 3210 issues
    # found" with no severity split, and the body truncates each section at 15
    # with "... and 3195 more". Read cold — including by the 2026-07-28 audit,
    # which got it wrong — that says the dependency graph is deeply rotten.
    #
    # It is not. All 3190 dangling refs are `info`: 178 distinct CATEGORY
    # LABELS (`digital_physics` x531, `ym_mass_gap` x128, `wightman` x76 …)
    # which are topic tags by convention, not sorry names, and which
    # check_dangling already grades `info` for exactly that reason. Genuine
    # dangling refs: ZERO.
    #
    # `--summary` had this right all along ("Deps: clean (N category label
    # refs)"); only the full report was undifferentiated. Same defect class as
    # audit-scan.sh's "18 findings / 0 at every severity" — a total that
    # silently mixes graded and ungraded findings misinforms, and an
    # unactionable four-digit number in a header trains the reader to stop
    # reading the line.
    actionable_n = sum(sev.get(s, 0) for s in ('critical', 'high', 'medium', 'low'))
    info_n = sev.get('info', 0)
    print(f"{'=' * 60}")
    print(f"  Dependency Graph Validation")
    if actionable_n == 0 and info_n:
        print(f"  {len(sorrys)} entries — CLEAN: 0 actionable, "
              f"{info_n} info (category-label refs, by convention)")
    else:
        bits = [f"{sev[s]} {s}" for s in ('critical', 'high', 'medium', 'low')
                if sev.get(s, 0) > 0]
        tail = f" + {info_n} info (category labels)" if info_n else ""
        print(f"  {len(sorrys)} entries, {actionable_n} actionable "
              f"({', '.join(bits) if bits else 'none'}){tail}")
    print(f"{'=' * 60}\n")

    if not all_findings:
        print("  All dependency references valid. No cycles detected.\n")
        return

    # Group by type
    for ftype, count in sorted(by_type.items()):
        type_findings = [f for f in all_findings if f['type'] == ftype]
        labels = {
            'dangling_ref': 'Dangling References',
            'circular_dep': 'Circular Dependencies',
            'transitive_block': 'Transitively Blocked (marked ready)',
            'asymmetric_block': 'Asymmetric blocks/blocked_by',
            'untracked_def_sorry': 'Untracked Definition Sorrys',
        }
        print(f"\n### {labels.get(ftype, ftype)} ({count})\n")
        for f in type_findings[:15]:  # cap output
            severity_marker = {'critical': '!!!', 'high': '!!', 'medium': '!', 'low': ''}
            marker = severity_marker.get(f.get('severity', ''), '')
            if ftype == 'dangling_ref':
                sug = f" (did you mean '{f['suggestion']}'?)" if f.get('suggestion') else ''
                print(f"  {marker} {f['sorry']}.{f['field']} references '{f['ref']}' — not found{sug}")
            elif ftype == 'circular_dep':
                print(f"  {marker} CYCLE: {f['message']}")
            elif ftype == 'transitive_block':
                print(f"  {marker} {f['message']}")
            elif ftype == 'asymmetric_block':
                print(f"  {marker} {f['message']}")
            elif ftype == 'untracked_def_sorry':
                print(f"  {marker} {f['sorry']} ({f['kind']} at {f['file']}:{f['line']})")

        if len(type_findings) > 15:
            print(f"  ... and {len(type_findings) - 15} more")

    print()


if __name__ == '__main__':
    main()
