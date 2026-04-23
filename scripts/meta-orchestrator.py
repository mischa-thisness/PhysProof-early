#!/usr/bin/env python3
"""meta-orchestrator.py — Parallel proof agent meta-orchestrator.

Scans all open sorrys, assigns non-overlapping claims to agents via a lock file,
generates per-agent prompts with a strict prove-or-skip contract, and produces
integration prompts and session journal entries.

Phases:
  plan      — Scan sorrys, filter, assign to agents, write .proof-claims.json
  prompts   — Print agent prompts to stdout (for piping into Agent tool)
  integrate — Print integration agent prompt
  journal   — Generate session journal from completed claims
  update    — Update .proof-claims.json with agent results

Usage:
  python3 scripts/meta-orchestrator.py plan [--agents N] [--dry-run] [--min-score S]
  python3 scripts/meta-orchestrator.py prompts [--agent AGENT_ID]
  python3 scripts/meta-orchestrator.py integrate
  python3 scripts/meta-orchestrator.py update AGENT_ID STATUS_JSON
  python3 scripts/meta-orchestrator.py journal
"""

import json
import sys
import os
import argparse
from datetime import datetime
from collections import defaultdict
from pathlib import Path

PROJECT_ROOT = Path(__file__).resolve().parent.parent
os.chdir(PROJECT_ROOT)

# ── Data loading ──────────────────────────────────────────────────────

def load_json(path):
    with open(path) as f:
        return json.load(f)


def load_sorry_db():
    return load_json('.sorry-db')


def load_priority_ranking():
    if os.path.exists('.priority-ranking.json'):
        return load_json('.priority-ranking.json')
    return {'targets': []}


def load_claims():
    if os.path.exists('.proof-claims.json'):
        return load_json('.proof-claims.json')
    return None


# ── Filtering ─────────────────────────────────────────────────────────

SKIP_DIFFICULTIES = {'mathlib-blocker'}
SKIP_VERDICTS = {'LIKELY_FALSE'}
WARN_VERDICTS = {'SUSPICIOUS', 'POISONED'}


def filter_targetable(sorry_db, priority_db, min_score=-100):
    """Filter sorrys to those worth attempting in a parallel session."""
    prio_map = {t['name']: t for t in priority_db.get('targets', [])}

    open_sorrys = [s for s in sorry_db['sorrys']
                   if s.get('status') in ('open', 'ready')]

    targetable = []
    skipped = []

    for s in open_sorrys:
        name = s.get('decl_name', s.get('name', ''))
        prio = prio_map.get(name, {})
        difficulty = s.get('difficulty', 'unknown')
        verdict = prio.get('triage_verdict', 'UNKNOWN')
        score = prio.get('score', 0)

        # Priority ranking has authoritative difficulty (fresh scan loses it)
        prio_difficulty = prio.get('difficulty', '')
        effective_difficulty = (prio_difficulty if prio_difficulty
                                else difficulty)

        skip_reason = None
        if effective_difficulty in SKIP_DIFFICULTIES:
            skip_reason = 'mathlib-blocker'
        elif verdict in SKIP_VERDICTS:
            skip_reason = f'triage: {verdict}'
        elif score < min_score:
            skip_reason = f'score {score} < {min_score}'

        if skip_reason:
            skipped.append((name, skip_reason))
        else:
            targetable.append({
                'name': name,
                'file': s['file'],
                'line': s.get('line', 0),
                'kind': s.get('kind', ''),
                'difficulty': effective_difficulty,
                'strategy': s.get('strategy', ''),
                'score': score,
                'verdict': verdict,
                'sketch_pct': prio.get('sketch_pct', 0),
                'cascade_count': prio.get('cascade_count', 0),
                'is_frontier': prio.get('is_frontier', False),
                'attempt_count': len(s.get('attempt_history', [])),
            })

    return targetable, skipped


# ── Assignment ────────────────────────────────────────────────────────

def assign_to_agents(targetable, agent_count):
    """Assign targets to agents: file-disjoint, score-balanced."""
    by_file = defaultdict(list)
    for t in targetable:
        by_file[t['file']].append(t)

    # Sort file groups by max score descending (highest-value files first)
    file_groups = sorted(
        by_file.items(),
        key=lambda x: max(t['score'] for t in x[1]),
        reverse=True,
    )

    # Greedy bin-packing: assign each file group to the least-loaded agent
    agents = {
        f'agent-{i+1}': {'targets': [], 'files': [], 'total_score': 0}
        for i in range(agent_count)
    }

    for file_path, targets in file_groups:
        best_id = min(
            agents,
            key=lambda a: (len(agents[a]['targets']), -agents[a]['total_score']),
        )
        agents[best_id]['targets'].extend(
            sorted(targets, key=lambda t: -t['score'])
        )
        agents[best_id]['files'].append(file_path)
        agents[best_id]['total_score'] += sum(t['score'] for t in targets)

    # Drop empty agents
    return {k: v for k, v in agents.items() if v['targets']}


# ── Prompt generation ─────────────────────────────────────────────────

def lean_module(file_path):
    """Convert file path to Lean module name."""
    return file_path.replace('/', '.').replace('.lean', '')


def generate_agent_prompt(agent_id, assignment):
    """Generate the full prompt for one proof agent."""
    targets = assignment['targets']
    files = assignment['files']

    target_lines = []
    for i, t in enumerate(targets, 1):
        flags = []
        if t['verdict'] in WARN_VERDICTS:
            flags.append(t['verdict'])
        if t['is_frontier']:
            flags.append(f'FRONTIER cascade:{t["cascade_count"]}')
        if t['sketch_pct'] > 0:
            flags.append(f'sketch:{t["sketch_pct"]*100:.0f}%')
        if t['attempt_count'] > 0:
            flags.append(f'{t["attempt_count"]} prior attempts')
        flag_str = (' [' + ', '.join(flags) + ']') if flags else ''

        target_lines.append(
            f"  {i}. `{t['name']}` in `{t['file']}:{t['line']}`\n"
            f"     kind: {t['kind']}, difficulty: {t['difficulty']}, "
            f"score: {t['score']}{flag_str}\n"
            f"     {('strategy: ' + t['strategy']) if t['strategy'] else '(no strategy hint)'}"
        )

    modules = sorted(set(lean_module(f) for f in files))
    build_cmd = ' && '.join(f'lake build {m}' for m in modules)

    return f"""You are proof agent `{agent_id}` in PhysProof's parallel meta-orchestrator.

## MANDATORY DOCS (read before anything else)
Use the Read tool on each of these files BEFORE running SETUP. Summaries in this
prompt are lossy — the source files are the contract. Skipping this step is the
most common source of agent drift (wrong vocabulary, wrong protocol, faked proofs).

  - `CLAUDE.md` — project conventions (NEVER fake a proof, effort protocol, sorry rules)
  - `docs/EFFORT-PROTOCOL.md` — per-target effort minimums, attempt ladder, post-mortem
  - `docs/PARALLEL-SESSIONS.md` — sub-agent template, worktree isolation, post-parallel checklist
  - `docs/GOTCHAS.md` — Lean4/Mathlib pitfalls, PhysProof-specific traps
  - `docs/AUDIT-PROTOCOL.md` — honest-count rules, build-gated linters, known findings
  - `docs/AXIOM-DISCHARGE-PROTOCOL.md` — how to retire axioms honestly (vs. self-discharge)
  - `docs/SESSION-PROTOCOL.md` — close-out protocol, journal requirements

## SETUP (mandatory after docs read)
1. Run: `bash scripts/setup-worktree.sh`
2. Verify build: `{build_cmd}`
   If build fails, try: `rm -rf .lake && bash scripts/setup-worktree.sh`
   If still fails, report BUILD_FAILED in your JSON and stop.

## YOUR TARGETS (priority order)
{chr(10).join(target_lines)}

## FILES YOU MAY EDIT (no others)
{chr(10).join(f'  - `{f}`' for f in files)}

## PROVE-OR-SKIP CONTRACT
For each target, in order:
1. Read the declaration and surrounding context (100 lines each direction)
2. Search Mathlib for related lemmas in .lake/packages/mathlib/Mathlib/
3. Try multiple strategies: exact?, apply?, simp?, omega, norm_num, manual tactics, decomposition
4. For `def` sorrys: you must provide the actual VALUE (construction), not just a proof term
5. If proved:
   - Run `lake build {modules[0] if modules else 'PhysProof'}` to verify
   - Commit: `git add <file> && git commit -m "prove <name>: <description>"`
6. If stuck after genuine effort (3+ approaches tried):
   - Leave the sorry unchanged
   - Do NOT commit anything for skipped targets
7. Targets marked SUSPICIOUS: verify the statement makes mathematical sense first
8. Targets marked POISONED: check if upstream sorry'd defs make it structurally unprovable

## CRITICAL RULES
- NEVER fake a proof (no weakening to True, no trivial on non-trivial goals)
- NEVER weaken type signatures
- NEVER edit files outside your assignment
- sorry is always the right answer when you cannot prove something honestly

## FINAL REPORT
After all work, output exactly this JSON block:
```json
{{
  "agent_id": "{agent_id}",
  "build_ok": true,
  "results": [
    {{"name": "target_name", "status": "proved", "strategy": "what worked", "lines": 12}},
    {{"name": "target_name", "status": "skipped", "reason": "why stuck", "approaches_tried": ["a", "b", "c"]}}
  ]
}}
```"""


def generate_integration_prompt(claims):
    """Generate prompt for the post-merge integration agent."""
    agents_info = []
    for agent_id, info in sorted(claims['agents'].items()):
        if info.get('branch'):
            files_str = ', '.join(os.path.basename(f) for f in info['files'])
            proved = [t['name'] for t in info['targets']
                      if t.get('result_status') == 'proved']
            agents_info.append(
                f"  {agent_id}: branch `{info['branch']}`\n"
                f"    files: {files_str}\n"
                f"    proved: {', '.join(proved) if proved else '(none)'}"
            )

    return f"""You are the integration agent for PhysProof's parallel proof meta-orchestrator.

## YOUR JOB
Merge proof agent branches into main, resolve issues, regenerate guards, verify full build.

## BRANCHES TO MERGE
{chr(10).join(agents_info) if agents_info else '  (no branches with results)'}

## PROCEDURE
For each branch with proved sorrys:
1. `git log main..<branch> --oneline` — check for commits
2. `git merge <branch> --no-edit` — merge into main
3. If conflict: resolve (file-disjoint design makes this rare)
4. `lake build <affected_module>` — verify incremental build
5. If build fails: try to fix type mismatches; if unfixable, `git merge --abort`
6. After merge succeeds: `git branch -d <branch>` to clean up

## POST-MERGE SEQUENCE
After all merges:
1. `make contagion` — rebuild contagion DB
2. `python3 scripts/generate-guards.py` — regenerate assert_no_sorry guards
3. `make scan` — regenerate .sorry-db
4. `lake build` — full build verification (MUST pass)
5. Report results

## CRITICAL
- If any merge breaks the build and you cannot fix it, abort that merge and continue with others
- Never weaken types or fake proofs to fix build errors
- The full `lake build` at the end MUST succeed

## REPORT
```json
{{
  "integration_status": "success|partial|failed",
  "branches_merged": ["branch1", "branch2"],
  "branches_skipped": ["branch3"],
  "build_status": "clean|fixed|broken",
  "guards_regenerated": true,
  "sorry_count_before": {claims.get('total_targets', 0)},
  "sorry_count_after": 0,
  "issues": []
}}
```"""


# ── Claims file I/O ──────────────────────────────────────────────────

def write_claims(agents, skipped):
    """Write .proof-claims.json lock file."""
    claims = {
        'generated': datetime.now().isoformat(),
        'status': 'planned',
        'agent_count': len(agents),
        'total_targets': sum(len(a['targets']) for a in agents.values()),
        'skipped_count': len(skipped),
        'skipped': [{'name': n, 'reason': r} for n, r in skipped],
        'agents': {},
    }
    for agent_id, assignment in agents.items():
        claims['agents'][agent_id] = {
            'files': assignment['files'],
            'total_score': assignment['total_score'],
            'targets': [
                {
                    'name': t['name'],
                    'file': t['file'],
                    'line': t['line'],
                    'score': t['score'],
                    'difficulty': t['difficulty'],
                    'kind': t['kind'],
                    'verdict': t['verdict'],
                    'status': 'pending',
                    'result_status': None,
                    'result_strategy': None,
                    'result_reason': None,
                }
                for t in assignment['targets']
            ],
            'dispatched_at': None,
            'completed_at': None,
            'branch': None,
            'build_ok': None,
        }

    with open('.proof-claims.json', 'w') as f:
        json.dump(claims, f, indent=2)
    return claims


def update_claims_agent(agent_id, branch=None, results=None,
                        dispatched=False, completed=False):
    """Update a single agent's entry in .proof-claims.json."""
    claims = load_claims()
    if not claims:
        print("ERROR: .proof-claims.json not found", file=sys.stderr)
        return None

    agent = claims['agents'].get(agent_id)
    if not agent:
        print(f"ERROR: {agent_id} not found in claims", file=sys.stderr)
        return None

    if dispatched:
        agent['dispatched_at'] = datetime.now().isoformat()
        claims['status'] = 'dispatched'
    if completed:
        agent['completed_at'] = datetime.now().isoformat()
    if branch:
        agent['branch'] = branch

    if results:
        agent['build_ok'] = results.get('build_ok', True)
        result_map = {r['name']: r for r in results.get('results', [])}
        for target in agent['targets']:
            r = result_map.get(target['name'])
            if r:
                target['status'] = 'done'
                target['result_status'] = r.get('status', 'skipped')
                target['result_strategy'] = r.get('strategy')
                target['result_reason'] = r.get('reason')

    # Check if all agents are done
    all_done = all(
        a.get('completed_at') is not None
        for a in claims['agents'].values()
    )
    if all_done and claims['status'] == 'dispatched':
        claims['status'] = 'agents_complete'

    with open('.proof-claims.json', 'w') as f:
        json.dump(claims, f, indent=2)
    return claims


# ── Display ───────────────────────────────────────────────────────────

def print_plan(agents, skipped, targetable):
    """Print the assignment plan as a formatted table."""
    total_targets = sum(len(a['targets']) for a in agents.values())

    print("=" * 72)
    print("  META-ORCHESTRATOR: PARALLEL PROOF ASSIGNMENT PLAN")
    print("=" * 72)
    print()
    print(f"  Open sorrys:        35")
    print(f"  Targetable:         {len(targetable)}")
    print(f"  Skipped:            {len(skipped)}")
    print(f"  Agents:             {len(agents)}")
    print(f"  Assigned:           {total_targets}")
    print()

    if skipped:
        print("  SKIPPED (not assigned):")
        for name, reason in skipped:
            print(f"    x {name}: {reason}")
        print()

    for agent_id, assignment in sorted(agents.items()):
        targets = assignment['targets']
        total_score = assignment['total_score']
        print(f"  +-- {agent_id} "
              f"({len(targets)} targets, score: {total_score})")
        for f in assignment['files']:
            print(f"  |  file: {f}")
        for t in targets:
            marker = '>>>' if t['is_frontier'] else '   '
            warn = f" !{t['verdict']}" if t['verdict'] in WARN_VERDICTS else ''
            print(f"  |  {marker} {t['name']} "
                  f"(score:{t['score']}, {t['difficulty']}{warn})")
        print(f"  +--")
        print()

    print("=" * 72)


# ── Journal generation ────────────────────────────────────────────────

def generate_journal():
    """Generate markdown journal section from .proof-claims.json."""
    claims = load_claims()
    if not claims:
        print("ERROR: .proof-claims.json not found", file=sys.stderr)
        return 1

    lines = []
    lines.append("### Parallel Proof Orchestrator Results")
    lines.append("")
    lines.append(f"**Agents:** {claims['agent_count']} | "
                 f"**Targets:** {claims['total_targets']} | "
                 f"**Skipped (pre-filter):** {claims['skipped_count']}")
    lines.append("")
    lines.append("| Agent | Targets | Proved | Skipped | Build | Files |")
    lines.append("|-------|---------|--------|---------|-------|-------|")

    total_proved = 0
    total_skipped_agent = 0
    proved_names = []
    skip_details = []

    for agent_id, info in sorted(claims['agents'].items()):
        n_targets = len(info['targets'])
        proved = sum(1 for t in info['targets']
                     if t.get('result_status') == 'proved')
        skipped = n_targets - proved
        build = 'OK' if info.get('build_ok', True) else 'FAIL'
        files = ', '.join(os.path.basename(f) for f in info['files'])

        lines.append(
            f"| {agent_id} | {n_targets} | {proved} | {skipped} "
            f"| {build} | {files} |"
        )
        total_proved += proved
        total_skipped_agent += skipped

        for t in info['targets']:
            if t.get('result_status') == 'proved':
                proved_names.append(
                    (t['name'], t.get('result_strategy', ''))
                )
            elif t.get('result_reason'):
                skip_details.append(
                    (t['name'], t.get('result_reason', ''))
                )

    lines.append("")
    lines.append(f"**Totals: {total_proved} proved, "
                 f"{total_skipped_agent} skipped**")
    lines.append("")

    if proved_names:
        lines.append("#### Proved")
        for name, strategy in proved_names:
            lines.append(f"- `{name}` — {strategy}")
        lines.append("")

    if skip_details:
        lines.append("#### Skipped (agent-reported reasons)")
        for name, reason in skip_details:
            lines.append(f"- `{name}` — {reason}")
        lines.append("")

    if claims.get('skipped'):
        lines.append("#### Pre-filtered (not attempted)")
        for entry in claims['skipped']:
            lines.append(f"- `{entry['name']}` — {entry['reason']}")

    print('\n'.join(lines))
    return 0


# ── Commands ──────────────────────────────────────────────────────────

def cmd_plan(args):
    sorry_db = load_sorry_db()
    priority_db = load_priority_ranking()

    targetable, skipped = filter_targetable(
        sorry_db, priority_db, args.min_score
    )

    if not targetable:
        print("No targetable sorrys found.")
        return 1

    effective_agents = min(args.agents, len(set(t['file'] for t in targetable)))
    if effective_agents < args.agents:
        print(f"  NOTE: Only {len(set(t['file'] for t in targetable))} "
              f"distinct files; capping at {effective_agents} agents")

    if args.agents > 6:
        print(f"  WARNING: {args.agents} agents requested. "
              f"Project experience shows 4-6 is optimal; "
              f"8+ hit API rate limits.")

    agents = assign_to_agents(targetable, effective_agents)
    print_plan(agents, skipped, targetable)

    if args.dry_run:
        print("  DRY RUN -- no files written.")
        return 0

    claims = write_claims(agents, skipped)
    print(f"  Written: .proof-claims.json "
          f"({claims['total_targets']} targets across "
          f"{claims['agent_count']} agents)")

    prompt_dir = Path('.proof-agents')
    prompt_dir.mkdir(exist_ok=True)
    for agent_id, assignment in agents.items():
        prompt = generate_agent_prompt(agent_id, assignment)
        (prompt_dir / f'{agent_id}.md').write_text(prompt)

    print(f"  Written: .proof-agents/*.md ({len(agents)} prompt files)")
    print()
    print("  Ready for dispatch.")
    return 0


def cmd_prompts(args):
    claims = load_claims()
    if not claims:
        print("ERROR: Run 'plan' first", file=sys.stderr)
        return 1

    if args.agent:
        prompt_file = Path('.proof-agents') / f'{args.agent}.md'
        if prompt_file.exists():
            print(prompt_file.read_text())
        else:
            print(f"ERROR: {prompt_file} not found", file=sys.stderr)
            return 1
    else:
        for agent_id in sorted(claims['agents']):
            prompt_file = Path('.proof-agents') / f'{agent_id}.md'
            if prompt_file.exists():
                print(f"--- {agent_id} ---")
                print(prompt_file.read_text())
                print()
    return 0


def cmd_integrate(args):
    claims = load_claims()
    if not claims:
        print("ERROR: Run 'plan' first", file=sys.stderr)
        return 1
    print(generate_integration_prompt(claims))
    return 0


def cmd_update(args):
    try:
        results = json.loads(args.results_json)
    except json.JSONDecodeError as e:
        print(f"ERROR: Invalid JSON: {e}", file=sys.stderr)
        return 1

    claims = update_claims_agent(
        args.agent_id,
        branch=args.branch,
        results=results,
        completed=True,
    )
    if claims:
        proved = sum(
            1 for t in claims['agents'][args.agent_id]['targets']
            if t.get('result_status') == 'proved'
        )
        total = len(claims['agents'][args.agent_id]['targets'])
        print(f"Updated {args.agent_id}: {proved}/{total} proved")
    return 0 if claims else 1


def cmd_journal(args):
    return generate_journal()


def main():
    parser = argparse.ArgumentParser(
        description='Parallel proof agent meta-orchestrator'
    )
    sub = parser.add_subparsers(dest='command')

    plan_p = sub.add_parser('plan', help='Generate assignment plan')
    plan_p.add_argument('--agents', type=int, default=6,
                        help='Number of agents (default: 6)')
    plan_p.add_argument('--dry-run', action='store_true')
    plan_p.add_argument('--min-score', type=int, default=-100,
                        help='Minimum priority score to include')

    prompts_p = sub.add_parser('prompts', help='Print agent prompts')
    prompts_p.add_argument('--agent', help='Specific agent ID')

    sub.add_parser('integrate', help='Print integration prompt')

    update_p = sub.add_parser('update', help='Update agent results')
    update_p.add_argument('agent_id', help='Agent ID (e.g. agent-1)')
    update_p.add_argument('results_json', help='JSON string with results')
    update_p.add_argument('--branch', help='Worktree branch name')

    sub.add_parser('journal', help='Generate journal from results')

    args = parser.parse_args()
    commands = {
        'plan': cmd_plan,
        'prompts': cmd_prompts,
        'integrate': cmd_integrate,
        'update': cmd_update,
        'journal': cmd_journal,
    }

    fn = commands.get(args.command)
    if fn:
        sys.exit(fn(args) or 0)
    else:
        parser.print_help()
        sys.exit(1)


if __name__ == '__main__':
    main()
