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
import fcntl
import subprocess
import tempfile
import shutil
from datetime import datetime
from collections import defaultdict
from pathlib import Path
from _statement_repairs import active_repairs, repair_for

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


def load_statement_validation():
    """Load .statement-validation.json (written by validate-statements.py
    during end-session truth audit). Returns name -> entry map."""
    if os.path.exists('.statement-validation.json'):
        try:
            data = load_json('.statement-validation.json')
            entries = data.get('results') or data.get('declarations') or []
            return {e.get('name', ''): e for e in entries if e.get('name')}
        except Exception:
            pass
    return {}


def load_heartbeat_signals():
    """Load .heartbeat-signals.json (per-heartbeat structured signals).

    Enriches each entry with a ``prose`` field pulled from heartbeats.json
    (the full-body extract, keyed by number) when that file is present, so the
    target matcher can hit a Lean identifier that appears in a heartbeat's
    reflection — not just in its title or backtick-cited filenames. The signals
    file itself stays lean (it is git-tracked); the prose lives only in the
    in-memory view. See META/heartbeat-rsi-audit-2026-06-18.md.
    """
    if not os.path.exists('.heartbeat-signals.json'):
        return {'heartbeats': []}
    try:
        signals = load_json('.heartbeat-signals.json')
    except Exception:
        return {'heartbeats': []}
    try:
        if os.path.exists('heartbeats.json'):
            full = load_json('heartbeats.json')
            prose_by_n = {}
            for e in full.get('entries', []) or []:
                n = e.get('n')
                if n is not None:
                    prose_by_n[n] = e.get('body_md', '') or ''
            for hb in signals.get('heartbeats', []) or []:
                hb['prose'] = prose_by_n.get(hb.get('number'), '')
    except Exception:
        pass  # prose enrichment is best-effort; title/files_cited still match
    return signals


def load_cascade_downstream():
    """Load .priority-ranking.json downstream-target lists, keyed by target name."""
    if not os.path.exists('.priority-ranking.json'):
        return {}
    try:
        db = load_json('.priority-ranking.json')
        out = {}
        for t in db.get('targets', []):
            name = t.get('name', '')
            downstream = t.get('unlocks') or t.get('cascade_targets') or []
            if name and downstream:
                out[name] = downstream[:8]
        return out
    except Exception:
        return {}


def target_knowledge_bundle(name, timeout=20):
    """Call target-knowledge.py --name X --json. Returns dict or None.
    Keep failures silent — knowledge bundles are best-effort enrichment."""
    try:
        result = subprocess.run(
            ['python3', 'scripts/target-knowledge.py', '--name', name, '--json'],
            capture_output=True, text=True, timeout=timeout,
        )
        if result.returncode == 0 and result.stdout.strip():
            return json.loads(result.stdout)
    except Exception:
        pass
    return None


# QW-14 (session 470): context-pack modes.
#
#   lean   — minimal enrichment. Skip knowledge bundles and papers.
#            Target blocks contain only signature + verdict + flags.
#            Engaged via the `CONTEXT_PACK=lean` environment variable.
#
#   normal — current default (session-311 enrichment). Knowledge bundles,
#            3 domain papers, filtered heartbeat hits.
#
#   full   — maximum enrichment. 5 domain papers (vs 3), longer knowledge
#            bundle previews (5 items vs 3), file-header excerpt.
#            Use when the dispatch is high-stakes and the
#            extra context-load is worth the token cost.
#
# Selected via `--context-pack` CLI flag on `plan`, defaulting to
# `$CONTEXT_PACK` env var or `normal`.
CONTEXT_PACK_MODES = ('lean', 'normal', 'full')


def file_header_excerpt(file_path, max_chars=2000):
    """Return the leading docstring + imports of a Lean file.

    For `full` context-pack mode: gives the agent the file's high-level
    intent (the `/-! ## ... -/` section + import lines), which captures
    the per-file architectural commitment that target-level docstrings
    rarely repeat.

    Returns up to `max_chars` characters; truncates mid-section if
    needed. Returns empty string if the file doesn't exist or can't
    be read.
    """
    try:
        text = Path(file_path).read_text(encoding='utf-8', errors='replace')
    except Exception:
        return ''
    # Take everything up to the first non-comment / non-import / non-
    # whitespace declaration. The file header is conventionally a
    # leading block-comment (`/-`, `/-!`, `/--`, or `/- @dashboard` per
    # PhysProof convention) plus `import` lines.
    lines: list[str] = []
    in_block_comment = False
    for line in text.splitlines():
        stripped = line.strip()
        if in_block_comment:
            lines.append(line)
            if stripped.endswith('-/'):
                in_block_comment = False
            continue
        if stripped.startswith('/-'):
            in_block_comment = True
            lines.append(line)
            # Single-line `/- ... -/` block — close immediately.
            if stripped.endswith('-/') and len(stripped) > 3:
                in_block_comment = False
            continue
        if (stripped.startswith('import ') or stripped.startswith('--') or
                not stripped):
            lines.append(line)
            continue
        # Hit a real declaration → stop.
        break
    excerpt = '\n'.join(lines)
    if len(excerpt) > max_chars:
        excerpt = excerpt[:max_chars].rsplit('\n', 1)[0] + '\n...'
    return excerpt


def papers_for_file(file_path, limit=3, timeout=10):
    """Return up to N paper titles from Papers/modules matching the
    target's domain (inferred from file path). Empty list on failure."""
    parts = file_path.split('/') if file_path else []
    if len(parts) < 3 or parts[0] != 'PhysProof':
        return []
    # Use the 2nd-most-specific directory as the domain keyword
    # (e.g. Foundations/Awareness/Core.lean → "awareness").
    domain = parts[2].lower() if len(parts) >= 3 else parts[1].lower()
    if not domain:
        return []
    try:
        result = subprocess.run(
            ['python3', 'scripts/papers-index.py',
             '--grep', domain, '--limit', str(limit), '--summary'],
            capture_output=True, text=True, timeout=timeout,
        )
        if result.returncode == 0:
            lines = [ln.strip() for ln in result.stdout.splitlines()
                     if ln.strip()]
            return lines[:limit]
    except Exception:
        pass
    return []


def heartbeat_hits_for_target(signals, name, file_path, max_hits=3):
    """Filter signals.heartbeats to those mentioning this target by name,
    module, or filename. Returns up to N most-recent hits (newest first)."""
    if not signals:
        return []
    hbs = signals.get('heartbeats', []) or []
    needles = set()
    if name:
        needles.add(name.lower())
        # Strip module path, keep leaf identifier.
        if '.' in name:
            needles.add(name.rsplit('.', 1)[-1].lower())
    if file_path:
        leaf = Path(file_path).stem.lower()
        if leaf:
            needles.add(leaf)
    hits = []
    for hb in reversed(hbs):  # newest-first
        # Match against the fields the signals schema (extract-heartbeat-signals.py)
        # actually carries — title + files_cited + patterns + sections + affect —
        # plus the prose body merged in by load_heartbeat_signals() when
        # heartbeats.json is available. Before 2026-06-18 this read
        # hb['text']/hb['files'] — keys that never existed in the signals file —
        # so the blob collapsed to patterns+affect and no Lean target (identifier
        # or filename stem) could ever match. See META/heartbeat-rsi-audit-2026-06-18.md.
        blob = hb.get('_blob')
        if blob is None:
            blob_parts = [hb.get('title', '') or '', hb.get('prose', '') or '']
            blob_parts.extend(hb.get('files_cited', []) or [])
            blob_parts.extend(hb.get('patterns', []) or [])
            blob_parts.extend(hb.get('sections', []) or [])
            blob_parts.extend(hb.get('affect', []) or [])
            blob = ' '.join(str(p) for p in blob_parts).lower()
            hb['_blob'] = blob  # cache: rebuilt once, reused across targets
        for n in needles:
            if n and len(n) >= 3 and n in blob:
                hits.append(hb)
                break
        if len(hits) >= max_hits:
            break
    return hits


def consecutive_empty_dispatches(name, sorry_db_entry):
    """Count the trailing consecutive `parallel:*` attempts that returned
    no proof for this target. Used by the 'exhausted target' gate (O2)."""
    ah = sorry_db_entry.get('attempt_history', []) or []
    count = 0
    for a in reversed(ah):
        strategy = (a.get('strategy') or '').lower()
        result = (a.get('result') or '').lower()
        if not strategy.startswith('parallel:'):
            continue
        if result in ('success', 'proved'):
            break
        count += 1
        if count >= 5:
            break
    return count


# ── Filtering ─────────────────────────────────────────────────────────

SKIP_DIFFICULTIES = {'mathlib-blocker'}
SKIP_VERDICTS = {'LIKELY_FALSE'}
WARN_VERDICTS = {'SUSPICIOUS', 'POISONED'}


def filter_targetable(sorry_db, priority_db, min_score=-100):
    """Filter sorrys to those worth attempting in a parallel session."""
    repairs = active_repairs()
    prio_map = {t['name']: t for t in priority_db.get('targets', [])}
    validation_map = load_statement_validation()
    cascade_map = load_cascade_downstream()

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

        # Session 311: honour the Truth audit verdict — if validate-statements
        # flagged this statement as LIKELY_BUG, don't dispatch an agent at it.
        validation = validation_map.get(name, {})
        validation_verdict = (validation.get('verdict') or
                              validation.get('status') or '').upper()

        # Exhausted-target handling. Session 311 SKIPPED any target with ≥ 3
        # consecutive empty parallel dispatches — a one-way give-up switch that
        # permanently removed the HARDEST targets from the plan (no re-entry code
        # ever existed; the "5-session cooldown" was prose only). The 2026-06-18
        # never-give-up rebuild (R4) inverts this: ≥ 3 empty dispatches no longer
        # excludes — it ESCALATES the strategy. The target stays in the plan with
        # an escalation directive (switch approach: brute sweep / AXLE / decompose;
        # do NOT repeat prior strategies). Giving up on a hard target is no longer
        # an automatic outcome.
        empty_dispatches = consecutive_empty_dispatches(name, s)
        exhausted = empty_dispatches >= 3

        # Session 311: contagion awareness — downstream list + size.
        downstream = cascade_map.get(name, [])

        from _sorry_classify import is_permanent, is_orphaned, is_statement_finding
        skip_reason = None
        repair = repair_for(s, repairs)
        if is_permanent(s):
            skip_reason = 'permanent-admission'
        elif is_orphaned(s):
            skip_reason = 'orphaned'
        elif is_statement_finding(s):
            skip_reason = 'statement-finding'
        elif repair is not None:
            skip_reason = f"statement repair: {repair['id']} ({repair['decision_id']})"
        elif effective_difficulty in SKIP_DIFFICULTIES:
            skip_reason = 'mathlib-blocker'
        elif verdict in SKIP_VERDICTS:
            skip_reason = f'triage: {verdict}'
        elif validation_verdict == 'LIKELY_BUG':
            skip_reason = f'statement-validation: LIKELY_BUG'
        elif score < min_score and not exhausted:
            # Exhausted targets bypass the score floor — never let a hard,
            # often-attempted target fall off the plan for being "low score".
            skip_reason = f'score {score} < {min_score}'

        escalation_directive = ''
        if exhausted:
            escalation_directive = (
                f"ESCALATE — this target has had {empty_dispatches} consecutive empty "
                f"dispatches. Do NOT repeat prior strategies (run "
                f"`python3 scripts/attempt-log.py {name} --show` first). Switch approach: "
                f"(1) brute-force tactic sweep `python3 scripts/brute-prove.py {name}`; "
                f"(2) AXLE `sorry2lemma`/`disprove`/`repair_proofs`; "
                f"(3) decompose into named sub-lemmas. A GENUINE attempt is required — "
                f"another `verification:`/POSTMORTEM reclassification is a bail and fails "
                f"the never-give-up gate.")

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
                'attempt_count': len(s.get('attempt_history') or []),
                'empty_dispatches': empty_dispatches,
                'escalate': exhausted,
                'escalation_directive': escalation_directive,
                'validation_verdict': validation_verdict,
                'validation_reason': validation.get('reason', ''),
                'downstream': downstream,
                'tags': s.get('tags', []) or [],
                'description': (s.get('description', '')
                                or s.get('body', ''))[:400],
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


def format_target_block(i, t, signals):
    """Render one target as a rich context block. Session-311 enrichment:
    contagion cascade, knowledge bundle, heartbeat hits, paper index, flags."""
    flags = []
    if t['verdict'] in WARN_VERDICTS:
        flags.append(f"triage:{t['verdict']}")
    if t['is_frontier']:
        flags.append(f"FRONTIER cascade:{t['cascade_count']}")
    if t['sketch_pct'] > 0:
        flags.append(f"sketch:{int(t['sketch_pct'] * 100)}%")
    if t['attempt_count'] > 0:
        flags.append(f"{t['attempt_count']} prior attempts")
    if t.get('empty_dispatches', 0) > 0:
        flags.append(f"{t['empty_dispatches']} empty parallel dispatches")
    vv = t.get('validation_verdict', '')
    if vv in ('SUSPICIOUS', 'LIKELY_BUG'):
        flags.append(f"validation:{vv}")
    flag_str = '  [' + ', '.join(flags) + ']' if flags else ''

    lines = []
    lines.append(f"### {i}. `{t['name']}`{flag_str}")
    lines.append(
        f"File: `{t['file']}:{t['line']}`  ·  kind: `{t['kind']}`  ·  "
        f"difficulty: `{t['difficulty']}`  ·  score: {t['score']}"
    )

    if t.get('escalate') and t.get('escalation_directive'):
        # R4 — exhausted no longer means excluded; it means switch strategy.
        lines.append(f"🔁 **{t['escalation_directive']}**")
    if t.get('strategy'):
        lines.append(f"Strategy hint: {t['strategy']}")
    if t.get('description'):
        desc = t['description'][:300].replace('\n', ' ')
        lines.append(f"Description: {desc}")
    if t.get('validation_reason'):
        lines.append(f"⚠ Validation flag: {t['validation_reason']}")

    # I1 — contagion awareness: what proving this unblocks
    downstream = t.get('downstream', [])
    cascade = t.get('cascade_count', 0)
    if downstream:
        preview = ', '.join(f'`{d}`' for d in downstream[:5])
        more = f' … (+{len(downstream) - 5} more)' if len(downstream) > 5 else ''
        lines.append(f"**Unlocks {cascade or len(downstream)} downstream:** "
                     f"{preview}{more}")
    elif cascade > 0:
        lines.append(f"**Unlocks {cascade} downstream sorrys** (frontier target)")

    # I2 — knowledge bundle inline
    kb = t.get('_knowledge') or {}
    kb_lines = []
    for key, label in (
        ('similar_proved', 'Similar proved'),
        ('mathlib_hits', 'Mathlib hits'),
        ('recent_strategies', 'Recent strategies tried'),
        ('dependencies', 'Dependencies'),
    ):
        vals = kb.get(key) or []
        if vals:
            preview = ', '.join(f'`{v}`' if isinstance(v, str) else str(v)
                                for v in vals[:3])
            kb_lines.append(f'{label}: {preview}')
    if kb_lines:
        lines.append('Knowledge bundle:')
        for kl in kb_lines:
            lines.append(f'  - {kl}')

    # I4 — heartbeat hits for this target
    hits = heartbeat_hits_for_target(signals, t['name'], t['file'])
    if hits:
        lines.append('Relevant heartbeats:')
        for hb in hits:
            num = hb.get('number', '?')
            sess = hb.get('session', '?')
            text_field = hb.get('text') or hb.get('title') or ''
            text = str(text_field)[:140].replace('\n', ' ')
            lines.append(f'  - HB{num} (s{sess}): {text}')

    # I3 — domain papers
    papers = t.get('_papers') or []
    if papers:
        lines.append('Relevant papers in index:')
        for p in papers:
            lines.append(f'  - {p[:120]}')

    # QW-14 (session 470): file-header excerpt — present only in
    # `--context-pack=full` mode (enrich_targets_with_context attaches
    # `_file_header` only when context_pack == 'full'). Captures the
    # per-file architectural intent (header docstring + imports) that
    # target-level docstrings rarely repeat.
    file_header = t.get('_file_header') or ''
    if file_header:
        lines.append('')
        lines.append('File header excerpt (from `_file_header`):')
        lines.append('```')
        lines.append(file_header)
        lines.append('```')

    # Tags (surface permanent-by-design / honest-open-gap / etc.)
    tags = [str(x) for x in (t.get('tags') or []) if x]
    if tags:
        lines.append(f"Tags: {', '.join(tags)}")

    return '\n'.join(lines)


def enrich_targets_with_context(targets, context_pack='normal'):
    """Fetch knowledge bundles + domain papers for each target. Mutates.
    Caches papers per domain to avoid redundant subprocess calls.

    QW-14 (session 470): the `context_pack` argument switches enrichment
    density:

      - `lean`:   skip enrichment entirely; clear `_papers` and `_knowledge`
                  so format_target_block omits the corresponding subsections.
                  Use when token budget is the binding constraint.

      - `normal`: current default — 3 papers per domain, knowledge bundle.

      - `full`:   5 papers per domain (vs 3), per-file header excerpt
                  attached to `_file_header`. Pricier dispatch but agents
                  see the architectural intent of each target's file.
    """
    if context_pack == 'lean':
        for t in targets:
            t['_papers'] = []
            t['_knowledge'] = {}
            t['_file_header'] = ''
        return targets

    paper_limit = 5 if context_pack == 'full' else 3
    domain_papers_cache: dict = {}
    file_header_cache: dict = {}
    for t in targets:
        # Domain papers (keyed by project subtree)
        parts = t['file'].split('/') if t['file'] else []
        domain = (parts[2].lower()
                  if len(parts) >= 3 and parts[0] == 'PhysProof' else '')
        if domain and domain not in domain_papers_cache:
            domain_papers_cache[domain] = papers_for_file(
                t['file'], limit=paper_limit)
        t['_papers'] = domain_papers_cache.get(domain, [])
        # Per-target knowledge bundle
        t['_knowledge'] = target_knowledge_bundle(t['name']) or {}
        # `full` mode: also attach the file-header excerpt.
        if context_pack == 'full':
            fpath = t.get('file')
            if fpath:
                if fpath not in file_header_cache:
                    file_header_cache[fpath] = file_header_excerpt(fpath)
                t['_file_header'] = file_header_cache[fpath]
            else:
                t['_file_header'] = ''
        else:
            t['_file_header'] = ''
    return targets


_AGENT_DOC_PURPOSES = {
    "CLAUDE.md": "Core Principles, Honest-Count Framework, Contagion Awareness",
    "docs/EFFORT-PROTOCOL.md": "attempt ladder, vocabulary ban, post-mortem format",
    "docs/PARALLEL-SESSIONS.md": "worktree isolation, post-parallel checklist",
    "docs/GOTCHAS.md": "Lean4 / Mathlib pitfalls specific to this project",
    "docs/AUDIT-PROTOCOL.md": "truth audit, honest-count detectors",
    "docs/AXIOM-DISCHARGE-PROTOCOL.md": "honest axiom retirement vs self-discharge",
    "docs/SESSION-PROTOCOL.md": "close-out protocol, journal requirements",
}


def _agent_docs_block(paths=()):
    """Proof/parallel manuals plus path-routed context from the shared manifest."""
    sys.path.insert(0, str(PROJECT_ROOT / "scripts"))
    try:
        import mandatory_docs
        rels = mandatory_docs.agent_tier(paths=paths)
    except Exception:
        # Fail loud in the prompt rather than silently shipping no doc list.
        return ("  - MANIFEST UNAVAILABLE (scripts/mandatory_docs.py failed to\n"
                "    load) — read CLAUDE.md, docs/EFFORT-PROTOCOL.md,\n"
                "    docs/GOTCHAS.md and docs/AUDIT-PROTOCOL.md at minimum,\n"
                "    and report this failure in your JSON.")
    lines = []
    for rel in rels:
        why = _AGENT_DOC_PURPOSES.get(rel)
        lines.append(f"  - `{rel}`" + (f" — {why}" if why else ""))
    return "\n".join(lines)


def generate_agent_prompt(agent_id, assignment, signals=None):
    """Generate the full prompt for one proof agent (session-311 protocol)."""
    if signals is None:
        signals = load_heartbeat_signals()

    targets = assignment['targets']
    files = assignment['files']

    target_blocks = [format_target_block(i, t, signals)
                     for i, t in enumerate(targets, 1)]

    modules = sorted(set(lean_module(f) for f in files))
    build_cmd = ' && '.join(f'bash scripts/lake-build.sh {m}' for m in modules)
    primary_module = modules[0] if modules else 'PhysProof'

    # Session id extracted from filesystem (agents need it for attempt-log)
    session_hint = '$(ls -t JOURNAL/session-*.md 2>/dev/null | head -1 | grep -oE "[0-9]+" | tail -1)'

    return f"""You are proof agent `{agent_id}` in PhysProof's parallel meta-orchestrator.

## Session 311 protocol — READ THIS FIRST
This prompt was generated with session-311 enrichments:
per-target contagion cascade, knowledge bundles, filtered heartbeat hits,
domain paper index. The **Work Protocol** below is a 6-stage effort ladder —
attempt-log entries per stage are MANDATORY, not advisory. `effort-session-audit.py`
will reject the dispatch if a touched target lacks ≥ 3 logged attempts.

## MANDATORY DOCS (read via the Read tool BEFORE SETUP)
Summaries in this prompt are lossy. Skipping these is the top cause of agent
drift (wrong vocabulary, faked proofs, session-247-style false-statement grinding).

{_agent_docs_block(files)}

## SETUP
1. `bash scripts/setup-worktree.sh`
2. Verify build: `{build_cmd}`
   On failure: `rm -rf .lake && bash scripts/setup-worktree.sh`. If still failing,
   report BUILD_FAILED in the JSON and stop.
3. Capture session id: `SESSION={session_hint}`

## YOUR TARGETS (priority order, richest context first)

{chr(10).join(target_blocks)}

## FILES YOU MAY EDIT (no others)
{chr(10).join(f'  - `{f}`' for f in files)}

## WORK PROTOCOL — required for every target, in order

### Stage 0 — Statement verification gate (R1)
BEFORE any proof work, check the target's verdict:
  `python3 -c "import json; d=json.load(open('.statement-validation.json')); print([e for e in (d.get('results') or d.get('declarations') or []) if e.get('name')=='<NAME>'])"`
If the entry is `LIKELY_BUG` or matches a vacuity / circularity pattern, STOP:
  `bash scripts/emit.sh stuck "false_statement_<NAME>" "validation verdict: LIKELY_BUG — skipping per session-311 protocol"`
Record the skip in your final JSON with status=`skipped` and reason=`false_statement_gate`.
Spend effort on statements that can hold (CLAUDE.md: 12 % historic false-statement rate; the validation gate filters them out).
**AXLE pre-flight (advisory, if enabled).** If AXLE is active and the statement is elaborable in the active env (Mathlib-only leaves under stock; any decl under a baked custom env), counterexample-probe it: `python3 scripts/axle.py disprove <file> --names <NAME> --emit`. A non-empty `disproved_theorems` is a hard statement bug — emit `counterexample`, skip with reason=`false_statement_gate`. Fail-soft; NEVER the gate (META/axle-integration-proposal-2026-06-08.md).

### Stage 1 — Mathlib lookup  (ladder step 1)
- `grep -rE "theorem.*<key-symbol>" .lake/packages/mathlib/Mathlib/`
- Retrieval (s887): `python3 scripts/lemma-search.py --goal "<goal>"`; or `#leansearch "<NL query>"` / `#loogle <type pattern>` in a scratch snippet
- Try `exact?`, `apply?`, `simp?` — and `grind` / `hint` / `bound` / `gcongr` (in-toolchain since 4.22, added to the ladder s887)
- **LOG**: `python3 scripts/attempt-log.py <NAME> --session $SESSION --strategy "parallel:mathlib-lookup:<query>" --result <fail|partial|success> --reason "<what-matched-or-didn't>"`

### Stage 2 — Direct tactic  (ladder step 2)
- Manual `have`-chain / `calc` / tactic block following the target's own description
- **LOG**: `parallel:direct:<approach>`

### Stage 3 — Decomposition  (ladder step 3)
- Break the goal into 2–4 sub-lemmas via `have`
- Prove what you can, leave sub-sorrys with `-- NOTE:` comments
- **AXLE atomize (advisory, if enabled):** `python3 scripts/axle.py sorry2lemma <file> --emit` lifts the open goal into named leaf lemmas (Track-B: Mathlib-only leaves work today; emits `strategy`). Re-verify locally — AXLE output is "compiles", not "correct".
- **LOG**: `parallel:decomposition:<how-split>`

### Stage 4 — Alternative strategy  (ladder step 4)
- Use the target's knowledge bundle: try `similar_proved` patterns, or `recent_strategies`
  that haven't appeared in attempt_history
- **LOG**: `parallel:alternative:<what>`

### Stage 5 — Counterexample hunt (C2 — POSITIVE outcome)
Before declaring stuck, try to FALSIFY the statement:
- For ∀ claims, search for a concrete `x` breaking it
- For ∃ claims, try to prove the negation
- Use `norm_num`, `decide`, small finite cases
If you find one, commit:
```lean
example : ¬ <statement> := by
  <your counterexample>
```
Emit: `bash scripts/emit.sh counterexample <NAME> "concrete counterexample — statement is false"`
Report status=`counterexample` in your JSON. This is a **proof of progress**, not a failure.

### Stage 6 — Classify and retire  (ladder step 6)
If genuinely stuck after Stages 1–5:
1. **Named blocker.** Vocabulary ban enforced: no "Mathlib-blocked", "Too hard",
   "Circular" without a *named* missing lemma + an *in-house build target file*
   per docs/YANG-MILLS-CONSTRUCTION.md §3. Example:
   `parallel:classify:missing_InnerProductSpace_on_tensor_product__inhouse_target=Mathlib/HilbertTensorProduct.lean`
2. **Creative SVG (C3).** Emit a 900×70 SVG to the live feed sketching the
   proof tree you explored. `bash scripts/emit.sh svg stuck_tree_<NAME> "<svg xml>"`.
   Shows structural thinking the bullet list can't.
3. **Post-mortem entry.** `python3 scripts/attempt-log.py <NAME> --session $SESSION --strategy "POSTMORTEM" --result fail --reason "what I tried | specific errors | named referent | what next-session should try first"`
4. Leave the `sorry` unchanged — preserve the original statement; a fake or axiom-discharged version is dishonest.

## DEF SORRY DISCIPLINE  (R3 — contagion hazard)
If the target kind is `def` (not `theorem` / `lemma`):
- You MUST construct an **actual value of the declared type**.
- `def foo : T := trivial` / `def foo : T := sorry.elim ...` is **FRAUD** when T
  is not trivially inhabited. See CLAUDE.md Core Principles rule 5.
- If no value is available, retire the declaration via one of:
  * `opaque foo : T` — preserves type, blocks downstream contagion
  * `axiom foo : T` — requires a principled entry in `PhysProof/Axioms/MathLibDebt.lean`
- Session 311 reminder: sorry'd defs silently poison ~139 downstream declarations
  per `.kernel-sorry-db`. Contagion awareness is non-negotiable.

## CRITICAL RULES (absolute)
- Write honest proofs — preserve every type signature; reach for `sorry` rather than `True` or `trivial` on a non-trivial goal
- Keep theorem statements distinct from the axioms they discharge against
- Use `exfalso` only on a genuine contradiction, not from an unsatisfiable hypothesis (False → anything yields no information)
- Stay within your assigned files
- `sorry` is always the right answer when the work doesn't yet close honestly

## ATTEMPT-LOG CONTRACT
Every target you touch accumulates ≥ 3 attempt-log entries across the ladder
before you declare it skipped. `effort-session-audit.py --strict` (runs at
`make end`) gates commits on this minimum — the gate is the session-248
effort protocol made operational.

## FINAL REPORT
After every target is either proved, counter-exampled, or honestly skipped,
output exactly this JSON block:
```json
{{
  "agent_id": "{agent_id}",
  "build_ok": true,
  "results": [
    {{"name": "target_name",
      "status": "proved",
      "strategy": "mathlib:Finset.sum_comm + manual calc",
      "lines_written": 12,
      "ladder_steps_logged": 2}},
    {{"name": "target_name",
      "status": "counterexample",
      "counterexample_line": 234,
      "lines_written": 6,
      "ladder_steps_logged": 3}},
    {{"name": "target_name",
      "status": "skipped",
      "reason": "missing: InnerProductSpace on exteriorPower; in-house target: Mathlib/HilbertTensorProduct.lean (charter Layer 8)",
      "approaches_tried": ["mathlib-lookup", "direct", "decomposition", "alternative"],
      "ladder_steps_logged": 5}}
  ]
}}
```"""


def generate_integration_prompt(claims):
    """Generate prompt for the post-merge integration agent.
    Session 311 (O4): detects the 'all-empty-returns' case and switches to a
    dry-dispatch post-mortem prompt that proposes target re-assignment
    rather than attempting merges on empty branches."""
    agents_info = []
    total_proved = 0
    total_counterexamples = 0
    agents_with_proofs = 0
    dry_agents = []  # agents that returned 0 proofs / 0 counterexamples
    skipped_breakdown = defaultdict(list)  # reason -> [target names]

    for agent_id, info in sorted(claims['agents'].items()):
        targets = info.get('targets', [])
        proved = [t['name'] for t in targets
                  if t.get('result_status') == 'proved']
        cx = [t['name'] for t in targets
              if t.get('result_status') == 'counterexample']
        skipped_this_agent = [t for t in targets
                              if t.get('result_status') == 'skipped']
        total_proved += len(proved)
        total_counterexamples += len(cx)
        if proved or cx:
            agents_with_proofs += 1
        else:
            dry_agents.append(agent_id)

        for t in skipped_this_agent:
            reason = (t.get('result_reason') or 'unknown')[:80]
            skipped_breakdown[reason].append(t['name'])

        if info.get('branch'):
            files_str = ', '.join(os.path.basename(f) for f in info['files'])
            out_lines = [
                f"  {agent_id}: branch `{info['branch']}`",
                f"    files: {files_str}",
                f"    proved: {', '.join(proved) if proved else '(none)'}",
            ]
            if cx:
                out_lines.append(f"    counterexamples: {', '.join(cx)}")
            if len(skipped_this_agent) > 0:
                out_lines.append(f"    skipped: {len(skipped_this_agent)}")
            agents_info.append('\n'.join(out_lines))

    total_landed = total_proved + total_counterexamples

    # ── Fallback branch (O4): dry dispatch, propose re-assignment ──
    if total_landed == 0:
        skipped_summary_lines = []
        for reason, names in sorted(skipped_breakdown.items(),
                                    key=lambda x: -len(x[1])):
            preview = ', '.join(names[:5])
            more = f' (+{len(names) - 5})' if len(names) > 5 else ''
            skipped_summary_lines.append(f"  - **{reason}**: {preview}{more}")

        return f"""You are the integration agent for PhysProof's parallel proof meta-orchestrator.

## Session 311 fallback path: DRY DISPATCH
Every dispatched agent returned 0 proofs and 0 counterexamples.
{len(dry_agents)} / {len(claims['agents'])} agents reported no progress.
Running merges now would be noise — no real changes to land.

## YOUR JOB (fallback mode)
1. **Skip the merge step.** There is nothing to merge — empty branches stay empty.
2. **Write a dry-dispatch journal entry** capturing why this dispatch was fruitless.
3. **Propose target re-assignment** for the next session based on the skip-reason clusters below.
4. **Escalate the strategy on repeatedly-dry targets** (never give up — R4): a target
   with ≥ 3 dry dispatches is NOT parked. Next dispatch must use a DIFFERENT engine
   (brute-force sweep `scripts/brute-prove.py`, AXLE `sorry2lemma`/`disprove`, or a
   decomposition into named sub-lemmas), and/or split it into smaller sub-goals.

## SKIP-REASON BREAKDOWN
{chr(10).join(skipped_summary_lines) if skipped_summary_lines else '  (no skip reasons recorded — agents may have crashed before reporting)'}

## PROCEDURE

### 1. Journal the dry dispatch
Append to the current session journal:
```
### Parallel dispatch — dry return
- {len(claims['agents'])} agents, {claims.get('total_targets', 0)} targets, 0 proved, 0 counterexamples.
- Top skip reasons: <extracted from breakdown above>
- Recommend: <re-assignment proposal>
```

### 2. Propose target re-assignment
Look at the skip-reason clusters. For each cluster:
- "Mathlib gap" reasons → route to the in-house build queue per `docs/YANG-MILLS-CONSTRUCTION.md` §3. Name the charter layer (1-15) and the in-house target file. File the entry in `.mathlib-gaps.json` for tooling continuity, but the retirement plan is *our* construction, not a Mathlib wait list.
- "Statement validation" reasons → route to `python3 scripts/validate-statements.py` follow-up; may need statement rewrite
- "Contagion / blocked_by" reasons → prove the upstream sorry FIRST; re-dispatch downstream next session
- "Time exhausted" reasons → keep on deck; split into smaller sub-goals before next dispatch

### 3. Escalate repeatedly-dry targets (R4 — never give up)
For any target whose attempt_history now shows ≥ 3 consecutive `parallel:*` fails,
do NOT park it. The meta-orchestrator KEEPS it in the plan and tags it `escalate`
with a directive to switch engines. Your job is to make sure the next dispatch
actually changes approach. Record the escalation intent (not a bail):
```
python3 scripts/attempt-log.py <name> --session $SESSION \\
    --strategy "decomposition:split-into-sub-lemmas" --result partial \\
    --reason "≥3 dry parallel dispatches — escalating: prior strategies retired, next attempt uses <brute-sweep|AXLE|decomposition>"
```
Note: `filter_targetable` no longer auto-excludes exhausted targets (the old
one-way give-up switch is removed). A genuine new-engine attempt is required —
a `verification:`/`exhausted-gate` bail does not satisfy the never-give-up gate.

### 4. Emit a retrospective event
`bash scripts/emit.sh pivot dispatch_dry "meta-orchestrator: 0 proofs / {len(claims['agents'])} agents — re-assignment recommended"`

## SKIP THESE STEPS
- Skip `git merge` — there are no real commits worth merging.
- Skip `make scan` — nothing changed.
- Report the dispatch honestly — 0 landings is a calibration signal, not a success to claim.

## REPORT
```json
{{
  "integration_status": "dry_dispatch",
  "agents_total": {len(claims['agents'])},
  "agents_with_proofs": {agents_with_proofs},
  "targets_attempted": {claims.get('total_targets', 0)},
  "proved": 0,
  "counterexamples": 0,
  "skip_reason_clusters": <breakdown object>,
  "exhausted_targets_marked": [],
  "re_assignment_proposal": "<short prose>",
  "next_session_action": "<what to change in the dispatch strategy>"
}}
```"""

    # ── Normal branch: some proofs landed ──
    summary_line = (
        f"{total_proved} proved"
        + (f", {total_counterexamples} counterexamples" if total_counterexamples else "")
        + f" across {agents_with_proofs} / {len(claims['agents'])} agents"
    )
    dry_note = (f"\n## HEADS-UP\n"
                f"{len(dry_agents)} agent(s) returned no landings: {', '.join(dry_agents)}.\n"
                f"Still merge the productive ones; skip empty branches."
                if dry_agents else "")

    return f"""You are the integration agent for PhysProof's parallel proof meta-orchestrator.

## DISPATCH SUMMARY
{summary_line}.
{dry_note}

## YOUR JOB
Merge proof agent branches into main, resolve issues, regenerate guards, verify full build.

## BRANCHES TO MERGE
{chr(10).join(agents_info) if agents_info else '  (no branches with results)'}

## PROCEDURE
For each branch with proved sorrys OR committed counterexamples:
1. `git log main..<branch> --oneline` — check for commits
2. `git merge <branch> --no-edit` — merge into main
3. If conflict: resolve (file-disjoint design makes this rare)
4. `bash scripts/lake-build.sh <affected_module>` — verify incremental build
5. If build fails: try to fix type mismatches; if unfixable, `git merge --abort`
6. After merge succeeds: `git branch -d <branch>` to clean up

## POST-MERGE SEQUENCE
After all merges:
1. `make contagion` — rebuild contagion DB
2. `python3 scripts/generate-guards.py` — regenerate assert_no_sorry guards
3. `make scan` — regenerate .sorry-db
4. `bash scripts/lake-build.sh` — full build verification (MUST pass)
5. `bash scripts/emit.sh milestone parallel_integration "merged {total_proved} proofs + {total_counterexamples} counterexamples"`

## CRITICAL
- If any merge breaks the build and you cannot fix it, `git merge --abort` and continue
- Preserve every type signature; reach for `sorry` rather than weakening to fix build errors
- The full `lake build` at the end MUST succeed
- Counterexamples are real landings — merge them alongside proofs

## REPORT
```json
{{
  "integration_status": "success|partial|failed",
  "branches_merged": ["branch1", "branch2"],
  "branches_skipped": ["branch3 (empty)"],
  "build_status": "clean|fixed|broken",
  "guards_regenerated": true,
  "proofs_landed": {total_proved},
  "counterexamples_landed": {total_counterexamples},
  "sorry_count_before": {claims.get('total_targets', 0)},
  "sorry_count_after": 0,
  "issues": []
}}
```"""


# ── Claims file I/O ──────────────────────────────────────────────────

def save_claims(claims):
    """Atomic write of .proof-claims.json (tmp + os.replace).

    Same pattern as extract-session-errors.py's save_db: a crash
    mid-dump must not leave a truncated claims file for the
    integrate/journal phases to choke on.
    """
    with tempfile.NamedTemporaryFile('w', dir='.',
                                     suffix='.proof-claims.tmp',
                                     delete=False) as tmp:
        json.dump(claims, tmp, indent=2)
        tmp_path = tmp.name
    os.replace(tmp_path, '.proof-claims.json')


def write_claims(agents, skipped):
    """Create a local dispatch plan without replacing unfinished assignments.

    This lock is shared with result updates in this checkout. Cross-worktree
    ownership belongs to the coordination registry, not this local plan file.
    """
    with open('.proof-claims.lock', 'a') as lk:
        fcntl.flock(lk, fcntl.LOCK_EX)
        if os.path.exists('.proof-claims.json'):
            try:
                previous = load_claims()
            except (OSError, ValueError) as exc:
                raise RuntimeError(
                    'Refusing to replace unreadable .proof-claims.json; '
                    'inspect and recover the existing plan first.'
                ) from exc
            previous_agents = previous.get('agents') if isinstance(previous, dict) else None
            complete = (
                isinstance(previous, dict)
                and previous.get('status') == 'agents_complete'
                and isinstance(previous_agents, dict) and bool(previous_agents)
                and all(isinstance(agent, dict) and agent.get('completed_at')
                        for agent in previous_agents.values())
            )
            if not complete:
                raise RuntimeError(
                    'Refusing to replace the existing nonterminal proof plan. '
                    'Collect its agent results with update before planning again; '
                    'inspect abandoned or invalid plans with the coordinator.'
                )
            # Keep completed results and their prompts before accepting a new
            # batch. A unique directory prevents session-number collisions.
            archive_root = Path('.proof-agents/archive')
            archive_root.mkdir(parents=True, exist_ok=True)
            archive = Path(tempfile.mkdtemp(prefix='completed-', dir=archive_root))
            shutil.copyfile('.proof-claims.json', archive / 'proof-claims.json')
            for prompt in Path('.proof-agents').glob('agent-*.md'):
                shutil.copyfile(prompt, archive / prompt.name)
        return _write_claims_locked(agents, skipped)


def _write_claims_locked(agents, skipped):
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

    save_claims(claims)
    return claims


def update_claims_agent(agent_id, branch=None, results=None,
                        dispatched=False, completed=False):
    """Update a single agent's entry in .proof-claims.json.

    Per-agent `update` calls arrive concurrently as parallel agents
    complete, so the read-modify-write is serialized under
    .proof-claims.lock — without it, one agent's results/branch/
    completed_at are silently overwritten by another's stale in-memory
    copy.
    """
    with open('.proof-claims.lock', 'a') as lk:
        fcntl.flock(lk, fcntl.LOCK_EX)
        return _update_claims_agent_locked(
            agent_id, branch=branch, results=results,
            dispatched=dispatched, completed=completed,
        )


def _update_claims_agent_locked(agent_id, branch=None, results=None,
                                dispatched=False, completed=False):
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
    # CLI updates can finish a planned batch without a separate dispatch call.
    if all_done and claims['status'] in ('planned', 'dispatched'):
        claims['status'] = 'agents_complete'

    save_claims(claims)
    return claims


# ── Display ───────────────────────────────────────────────────────────

def print_plan(agents, skipped, targetable):
    """Print the assignment plan as a formatted table."""
    total_targets = sum(len(a['targets']) for a in agents.values())
    # Every open sorry lands in exactly one of targetable/skipped
    # (see filter_targetable), so their sum IS the open count.
    open_count = len(targetable) + len(skipped)

    print("=" * 72)
    print("  META-ORCHESTRATOR: PARALLEL PROOF ASSIGNMENT PLAN")
    print("=" * 72)
    print()
    print(f"  Open sorrys:        {open_count}")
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
    lines.append("| Agent | Targets | Proved | Counterexamples | Skipped | Build | Files |")
    lines.append("|-------|---------|--------|-----------------|---------|-------|-------|")

    total_proved = 0
    total_counterexamples = 0
    total_skipped_agent = 0
    proved_names = []
    counterexample_names = []
    skip_details = []

    for agent_id, info in sorted(claims['agents'].items()):
        n_targets = len(info['targets'])
        proved = sum(1 for t in info['targets']
                     if t.get('result_status') == 'proved')
        # Counterexamples are landings ("a proof of progress, not a
        # failure" per the agent contract), not skips.
        counterexamples = sum(1 for t in info['targets']
                              if t.get('result_status') == 'counterexample')
        skipped = n_targets - proved - counterexamples
        build = 'OK' if info.get('build_ok', True) else 'FAIL'
        files = ', '.join(os.path.basename(f) for f in info['files'])

        lines.append(
            f"| {agent_id} | {n_targets} | {proved} | {counterexamples} "
            f"| {skipped} | {build} | {files} |"
        )
        total_proved += proved
        total_counterexamples += counterexamples
        total_skipped_agent += skipped

        for t in info['targets']:
            if t.get('result_status') == 'proved':
                proved_names.append(
                    (t['name'], t.get('result_strategy', ''))
                )
            elif t.get('result_status') == 'counterexample':
                counterexample_names.append(
                    (t['name'], t.get('result_reason', ''))
                )
            elif t.get('result_reason'):
                skip_details.append(
                    (t['name'], t.get('result_reason', ''))
                )

    lines.append("")
    lines.append(f"**Totals: {total_proved} proved, "
                 f"{total_counterexamples} counterexamples, "
                 f"{total_skipped_agent} skipped**")
    lines.append("")

    if proved_names:
        lines.append("#### Proved")
        for name, strategy in proved_names:
            lines.append(f"- `{name}` — {strategy}")
        lines.append("")

    if counterexample_names:
        lines.append("#### Counterexamples (statement bugs found)")
        for name, reason in counterexample_names:
            lines.append(f"- `{name}` — {reason}")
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

    try:
        claims = write_claims(agents, skipped)
    except (RuntimeError, OSError) as exc:
        print(f"ERROR: {exc}", file=sys.stderr)
        return 1
    print(f"  Written: .proof-claims.json "
          f"({claims['total_targets']} targets across "
          f"{claims['agent_count']} agents)")

    # Session 311: enrich each assignment's targets with knowledge bundles +
    # domain papers before rendering prompts. Shared heartbeat signals.
    # QW-14 (session 470): `context_pack` switches enrichment density.
    context_pack = getattr(args, 'context_pack', None) \
        or os.environ.get('CONTEXT_PACK', 'normal')
    if context_pack not in CONTEXT_PACK_MODES:
        print(f"  WARNING: context_pack='{context_pack}' is not one of "
              f"{CONTEXT_PACK_MODES}; defaulting to 'normal'.")
        context_pack = 'normal'
    print(f"  Enriching targets with context (pack={context_pack})...")
    signals = load_heartbeat_signals()
    for assignment in agents.values():
        enrich_targets_with_context(
            assignment['targets'], context_pack=context_pack)

    prompt_dir = Path('.proof-agents')
    prompt_dir.mkdir(exist_ok=True)
    for agent_id, assignment in agents.items():
        prompt = generate_agent_prompt(agent_id, assignment, signals=signals)
        (prompt_dir / f'{agent_id}.md').write_text(prompt)

    print(f"  Written: .proof-agents/*.md ({len(agents)} prompt files)")
    print()
    print(f"  Ready for dispatch ({context_pack} context).")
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
    # QW-14 (session 470): context-pack mode flag.
    plan_p.add_argument('--context-pack',
                        choices=list(CONTEXT_PACK_MODES),
                        default=None,
                        help='Per-target enrichment density. lean=skip '
                             'enrichment (cost-aware); normal=session-311 '
                             'default (knowledge bundles + 3 papers); '
                             'full=session-470 (5 papers + file-header '
                             'excerpts). Falls back to $CONTEXT_PACK env '
                             'var, then "normal".')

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
