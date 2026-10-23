#!/usr/bin/env python3
"""
target-knowledge.py — Per-sorry knowledge extraction engine

Cross-references journals, activity log, and sorry-db to build
per-target knowledge bundles. Surfaces what prior sessions learned
about each sorry: relevant proof patterns, Mathlib lemmas, open
questions, dead-end strategies, activity log events, error patterns.

This is the "continuous learning" layer — linking accumulated knowledge
to the specific targets where it's actionable.

Usage:
  python3 scripts/target-knowledge.py                    # knowledge for top 9 targets
  python3 scripts/target-knowledge.py --all               # all open sorrys
  python3 scripts/target-knowledge.py --name <name>       # specific sorry
  python3 scripts/target-knowledge.py --json              # machine-readable
  python3 scripts/target-knowledge.py --top 5             # top N targets
"""

import argparse
import glob
import json
import os
import re
import sys
from collections import defaultdict
from dataclasses import dataclass, field
from typing import Optional


# ── Data structures ──────────────────────────────────────────────────────

@dataclass
class KnowledgeBundle:
    """Everything we know about a sorry from prior sessions."""
    name: str
    file: str
    # Direct mentions in journals/activity
    dead_ends: list = field(default_factory=list)       # failed strategies with reasons
    activity_events: list = field(default_factory=list)  # activity log entries mentioning this sorry
    open_questions: list = field(default_factory=list)   # unresolved questions about this sorry
    # Matched by file/module proximity
    related_patterns: list = field(default_factory=list)  # proof patterns from same file/module
    related_lemmas: list = field(default_factory=list)    # Mathlib lemmas used in same file/module
    related_errors: list = field(default_factory=list)    # error patterns from same file/module
    # From sorry-db metadata
    elaborator_errors: str = ''
    missing_typeclasses: list = field(default_factory=list)
    required_imports: list = field(default_factory=list)
    # Statement verification status
    statement_verified: bool = False
    verification_notes: str = ''

    def has_knowledge(self):
        return any([
            self.dead_ends, self.activity_events, self.open_questions,
            self.related_patterns, self.related_lemmas, self.related_errors,
            self.elaborator_errors, self.missing_typeclasses, self.required_imports,
        ])

    def to_dict(self):
        d = {
            'name': self.name,
            'file': self.file,
            'dead_ends': self.dead_ends,
            'activity_events': self.activity_events,
            'open_questions': self.open_questions,
            'related_patterns': self.related_patterns,
            'related_lemmas': self.related_lemmas,
            'related_errors': self.related_errors,
        }
        if self.elaborator_errors:
            d['elaborator_errors'] = self.elaborator_errors
        if self.missing_typeclasses:
            d['missing_typeclasses'] = self.missing_typeclasses
        if self.required_imports:
            d['required_imports'] = self.required_imports
        if self.statement_verified:
            d['statement_verified'] = True
        if self.verification_notes:
            d['verification_notes'] = self.verification_notes
        return d


# ── Journal parsing ──────────────────────────────────────────────────────

SECTION_HEADINGS = {
    'proof_patterns': [
        'Proof patterns discovered', 'Proof patterns',
    ],
    'mathlib_lemmas': [
        'Mathlib lemmas discovered', 'Mathlib lemmas',
    ],
    'error_patterns': [
        'Error patterns',
    ],
    'open_questions': [
        'Open questions',
    ],
    'what_worked': [
        "What worked / what didn't", 'What worked', "What didn't work",
    ],
    'what_proved': [
        'What we proved', 'What I proved', 'What we did', 'Progress',
    ],
    'sorry_status': [
        'Sorry status changes', 'Sorry status',
    ],
    'difficulty_cal': [
        'Difficulty calibration',
    ],
    'formalization': [
        'Formalization insights', 'Formalization vs. textbook',
        'Formalization vs textbook', 'What was strange',
        'The strange thing we learned', 'The strange thing we learned today',
    ],
}


def extract_section(content, headings):
    """Extract content under any of the given ## headings."""
    for heading in headings:
        pattern = r'^## ' + re.escape(heading) + r'[^\n]*\n(.+?)(?=\n## |\Z)'
        m = re.search(pattern, content, re.MULTILINE | re.DOTALL)
        if m:
            return m.group(1).strip()
    return ''


def parse_all_journals(journal_dir='JOURNAL'):
    """Parse all journals, return list of (session_id, sections_dict)."""
    journals = []
    for path in sorted(glob.glob(os.path.join(journal_dir, 'session-*.md'))):
        try:
            with open(path, encoding='utf-8', errors='replace') as f:
                content = f.read()
        except OSError:
            continue

        m = re.search(r'session-(\d+)', os.path.basename(path))
        if not m:
            continue
        sid = int(m.group(1))

        sections = {}
        for key, headings in SECTION_HEADINGS.items():
            text = extract_section(content, headings)
            if text:
                sections[key] = text

        journals.append((sid, sections, content))

    return journals


def extract_bullets(text):
    """Extract bullet points from a section, preserving multi-line bullets."""
    bullets = []
    current = None
    for line in text.split('\n'):
        stripped = line.strip()
        if stripped.startswith('- ') or stripped.startswith('* '):
            if current is not None:
                bullets.append(current)
            current = stripped[2:]
        elif current is not None and stripped and not stripped.startswith('#'):
            current += ' ' + stripped
        elif current is not None and not stripped:
            bullets.append(current)
            current = None
    if current is not None:
        bullets.append(current)
    return bullets


# ── Activity log parsing ─────────────────────────────────────────────────

LINE_RE = re.compile(r'^\[(\d{2}:\d{2}:\d{2})\]\s+(\S+)\s*\|\s*(.*?)\s*\|\s*(.*)')

# Event types worth surfacing per-target
KNOWLEDGE_EVENT_TYPES = {
    'proved', 'stuck', 'pivot', 'discovery', 'counterexample',
    'axiom_alarm', 'pattern', 'difficulty_revision', 'translation',
    'dependency', 'insight', 'attempt', 'error',
}


def parse_activity_log(log_path='JOURNAL/activity.log'):
    """Parse activity log into list of (timestamp, event_type, target, message)."""
    entries = []
    if not os.path.isfile(log_path):
        return entries

    current = None
    try:
        with open(log_path, encoding='utf-8', errors='replace') as f:
            for line in f:
                m = LINE_RE.match(line)
                if m:
                    if current:
                        entries.append(current)
                    ts, etype, target, msg = m.groups()
                    if etype not in KNOWLEDGE_EVENT_TYPES:
                        current = None
                        continue
                    current = (ts, etype, target.strip(), msg.strip())
                else:
                    if current and line.strip():
                        current = (current[0], current[1], current[2],
                                   current[3] + ' ' + line.strip())
    except OSError:
        pass

    if current:
        entries.append(current)
    return entries


# ── Module/file matching ─────────────────────────────────────────────────

def file_to_module(filepath):
    """Convert PhysProof/Foo/Bar.lean -> Foo.Bar for matching."""
    m = re.match(r'PhysProof/(.+)\.lean$', filepath)
    if m:
        return m.group(1).replace('/', '.')
    return os.path.basename(filepath).replace('.lean', '')


def module_components(filepath):
    """Extract matching keys for a file: full module, parent module, filename."""
    keys = set()
    m = re.match(r'PhysProof/(.+)\.lean$', filepath)
    if m:
        parts = m.group(1).split('/')
        # Full module path
        keys.add('.'.join(parts).lower())
        # Parent module (directory)
        if len(parts) > 1:
            keys.add('.'.join(parts[:-1]).lower())
        # Filename without extension
        keys.add(parts[-1].lower())
    else:
        keys.add(os.path.basename(filepath).replace('.lean', '').lower())
    return keys


def decl_name_variants(name):
    """Generate search variants for a declaration name."""
    variants = set()
    # Full name as-is
    variants.add(name.lower())
    # Extract just the identifier (after 'theorem ', 'def ', etc.)
    parts = name.split()
    if len(parts) >= 2:
        variants.add(parts[-1].lower())
    # Handle dotted names
    if '.' in name:
        variants.add(name.rsplit('.', 1)[-1].lower())
    return variants


# ── Knowledge building ───────────────────────────────────────────────────

def build_knowledge(sorry_entries, journal_dir='JOURNAL', activity_log='JOURNAL/activity.log'):
    """Build knowledge bundles for all sorry entries.

    Args:
        sorry_entries: list of sorry dicts from sorry-db
        journal_dir: path to journal directory
        activity_log: path to activity log

    Returns:
        dict mapping sorry name -> KnowledgeBundle
    """
    journals = parse_all_journals(journal_dir)
    activity = parse_activity_log(activity_log)

    # ── Pre-index: group journal content by module/file ──────────────

    # Proof patterns indexed by mentioned backtick names AND by source session's files
    all_patterns = []   # (session_id, bullet_text, mentioned_names)
    all_lemmas = []     # (session_id, bullet_text, mentioned_names)
    all_errors = []     # (session_id, bullet_text, mentioned_names)
    all_questions = []  # (session_id, bullet_text, mentioned_names)

    # Build resolved set for question filtering
    resolved_names = set()
    for sid, sections, _content in journals:
        status_text = sections.get('sorry_status', '')
        for m in re.finditer(r'`([^`]+)`.*(?:\*\*done\*\*|→\s*done|proven|proved)', status_text, re.IGNORECASE):
            resolved_names.add(m.group(1).lower())

    # Also collect per-sorry journal context: any bullet mentioning a sorry name
    # across ALL sections (not just structured ones). These become "journal_context".
    all_journal_context = []  # (session_id, section_key, bullet_text, mentioned_names)

    for sid, sections, full_content in journals:
        for key, collector in [
            ('proof_patterns', all_patterns),
            ('mathlib_lemmas', all_lemmas),
            ('error_patterns', all_errors),
            ('open_questions', all_questions),
        ]:
            text = sections.get(key, '')
            if not text:
                continue
            bullets = extract_bullets(text)
            for bullet in bullets:
                # Extract backtick-enclosed names for matching
                mentioned = set(m.lower() for m in re.findall(r'`([^`]+)`', bullet))
                collector.append((sid, bullet, mentioned))

        # Extract from formalization insights, what-worked, what-proved,
        # difficulty calibration, and next-session as reusable knowledge
        for key in ('formalization', 'what_worked', 'what_proved', 'difficulty_cal'):
            text = sections.get(key, '')
            if not text:
                continue
            bullets = extract_bullets(text)
            for bullet in bullets:
                mentioned = set(m.lower() for m in re.findall(r'`([^`]+)`', bullet))
                if not mentioned:
                    continue
                # Patterns: anything describing a reusable technique
                if any(kw in bullet.lower() for kw in [
                    'pattern', 'trick', 'technique', 'approach', 'strategy',
                    'use ', 'apply ', 'via ', 'proved by', 'key insight',
                    'blocked', 'false', 'circular', 'counterexample',
                ]):
                    all_patterns.append((sid, f'[session {sid}] {bullet}', mentioned))
                # Everything with a backtick mention goes into journal_context
                all_journal_context.append((sid, key, bullet, mentioned))

    # ── Pre-index: group activity events by target ───────────────────

    activity_by_target = defaultdict(list)
    for ts, etype, target, msg in activity:
        if target:
            activity_by_target[target.lower()].append({
                'time': ts,
                'type': etype,
                'message': msg[:300],
            })

    # ── Build per-sorry knowledge ────────────────────────────────────

    bundles = {}

    for sorry in sorry_entries:
        name = sorry.get('name', '')
        filepath = sorry.get('file', '')
        decl = sorry.get('decl_name', '')

        bundle = KnowledgeBundle(name=name, file=filepath)

        # Search variants for this sorry
        search_names = decl_name_variants(name)
        if decl:
            search_names |= decl_name_variants(decl)
        file_keys = module_components(filepath)

        # 1. Dead-end strategies from attempt_history
        for attempt in sorry.get('attempt_history', []):
            if attempt.get('result') == 'fail':
                entry = {
                    'session': attempt.get('session', '?'),
                    'strategy': attempt.get('strategy', '?'),
                    'reason': attempt.get('reason', ''),
                }
                if attempt.get('key_error'):
                    entry['key_error'] = attempt['key_error']
                bundle.dead_ends.append(entry)

        # 2. Activity log events mentioning this sorry
        for variant in search_names:
            if variant in activity_by_target:
                for event in activity_by_target[variant]:
                    if event not in bundle.activity_events:
                        bundle.activity_events.append(event)

        # 3. Open questions mentioning this sorry
        for sid, bullet, mentioned in all_questions:
            if mentioned & search_names:
                # Check if resolved
                is_resolved = any(n in resolved_names for n in mentioned & search_names)
                bundle.open_questions.append({
                    'session': sid,
                    'question': bullet,
                    'possibly_resolved': is_resolved,
                })

        # 4. Proof patterns — match by name mention OR by file/module proximity
        for sid, bullet, mentioned in all_patterns:
            # Direct mention
            if mentioned & search_names:
                bundle.related_patterns.append({
                    'session': sid,
                    'pattern': bullet,
                    'match': 'direct',
                })
            # Module proximity (same file or parent directory)
            elif mentioned & file_keys:
                bundle.related_patterns.append({
                    'session': sid,
                    'pattern': bullet,
                    'match': 'module',
                })

        # 5. Mathlib lemmas — same matching logic
        for sid, bullet, mentioned in all_lemmas:
            if mentioned & search_names:
                bundle.related_lemmas.append({
                    'session': sid,
                    'lemma': bullet,
                    'match': 'direct',
                })
            elif mentioned & file_keys:
                bundle.related_lemmas.append({
                    'session': sid,
                    'lemma': bullet,
                    'match': 'module',
                })

        # 6. Error patterns — same matching
        for sid, bullet, mentioned in all_errors:
            if mentioned & search_names:
                bundle.related_errors.append({
                    'session': sid,
                    'error': bullet,
                    'match': 'direct',
                })
            elif mentioned & file_keys:
                bundle.related_errors.append({
                    'session': sid,
                    'error': bullet,
                    'match': 'module',
                })

        # 6b. Journal context — any bullet from any section mentioning this sorry
        #     Captures insights that don't fall neatly into patterns/lemmas/errors
        seen_context = set()
        for sid, section_key, bullet, mentioned in all_journal_context:
            if mentioned & search_names:
                ctx_key = bullet[:80]
                if ctx_key not in seen_context:
                    seen_context.add(ctx_key)
                    # Classify: difficulty info, blockers, or general context
                    if section_key == 'difficulty_cal':
                        bundle.related_patterns.append({
                            'session': sid,
                            'pattern': f'[difficulty, session {sid}] {bullet}',
                            'match': 'direct',
                        })
                    elif any(kw in bullet.lower() for kw in ['blocked', 'false', 'circular', 'bug']):
                        bundle.related_errors.append({
                            'session': sid,
                            'error': f'[session {sid}] {bullet}',
                            'match': 'direct',
                        })

        # 7. Sorry-db metadata (currently unpopulated but will be after extract-session-errors.py)
        bundle.elaborator_errors = sorry.get('known_elaborator_errors', '')
        bundle.missing_typeclasses = sorry.get('missing_typeclasses', []) or []
        bundle.required_imports = sorry.get('required_mathlib_imports', []) or []

        # 8. Statement verification: check tags and audit findings
        tags = sorry.get('tags', []) or []
        if 'statement-verified' in tags:
            bundle.statement_verified = True
        if 'false-statement' in tags or 'circular' in tags:
            bundle.verification_notes = f'WARNING: tagged as {", ".join(t for t in tags if t in ("false-statement", "circular"))}'
        if not sorry.get('statement_typechecks', True):
            bundle.verification_notes = 'WARNING: statement does not typecheck'

        # Deduplicate activity events
        seen = set()
        deduped = []
        for e in bundle.activity_events:
            key = (e['type'], e['message'][:80])
            if key not in seen:
                seen.add(key)
                deduped.append(e)
        bundle.activity_events = deduped

        # Deduplicate between patterns and errors — if the same bullet
        # appears in both, keep it only in the more specific category (errors)
        error_keys = set()
        for e in bundle.related_errors:
            text = e.get('error', '')
            # Normalize: strip session prefix
            clean = re.sub(r'^\[session \d+\] ', '', text)
            error_keys.add(clean[:80].lower())
        if error_keys:
            bundle.related_patterns = [
                p for p in bundle.related_patterns
                if re.sub(r'^\[.*?\] ', '', p.get('pattern', ''))[:80].lower() not in error_keys
            ]

        bundles[name] = bundle

    return bundles


# ── Formatting ───────────────────────────────────────────────────────────

def format_bundle(bundle, verbose=True):
    """Format a knowledge bundle as markdown for the briefing."""
    if not bundle.has_knowledge():
        return ''

    lines = []

    if bundle.verification_notes:
        lines.append(f'      **{bundle.verification_notes}**')

    if bundle.dead_ends:
        lines.append('      Dead ends (DO NOT retry):')
        for de in bundle.dead_ends:
            reason = f' — {de["reason"]}' if de.get('reason') else ''
            key_err = f' [error: {de["key_error"]}]' if de.get('key_error') else ''
            lines.append(f'        x session {de["session"]}: {de["strategy"]}{reason}{key_err}')

    if bundle.activity_events:
        # Show most recent events first, cap at 5
        events = bundle.activity_events[-5:]
        lines.append(f'      Activity ({len(bundle.activity_events)} events, showing latest):')
        for e in reversed(events):
            msg = e['message'][:150] + ('...' if len(e['message']) > 150 else '')
            lines.append(f'        [{e["type"]}] {msg}')

    if bundle.open_questions:
        active_qs = [q for q in bundle.open_questions if not q.get('possibly_resolved')]
        if active_qs:
            lines.append(f'      Open questions ({len(active_qs)} unresolved):')
            for q in active_qs[-3:]:  # latest 3
                lines.append(f'        ? (session {q["session"]}) {q["question"][:150]}')

    if bundle.related_patterns:
        # Prefer direct matches, cap at 3
        direct = [p for p in bundle.related_patterns if p['match'] == 'direct']
        module = [p for p in bundle.related_patterns if p['match'] == 'module']
        shown = (direct[:2] + module[:1]) if direct else module[:3]
        if shown:
            lines.append('      Relevant patterns:')
            for p in shown:
                tag = '' if p['match'] == 'direct' else ' (same module)'
                pat = p['pattern'][:180] + ('...' if len(p['pattern']) > 180 else '')
                lines.append(f'        * {pat}{tag}')

    if bundle.related_lemmas:
        direct = [l for l in bundle.related_lemmas if l['match'] == 'direct']
        module = [l for l in bundle.related_lemmas if l['match'] == 'module']
        shown = (direct[:2] + module[:1]) if direct else module[:3]
        if shown:
            lines.append('      Relevant Mathlib lemmas:')
            for l in shown:
                tag = '' if l['match'] == 'direct' else ' (same module)'
                lem = l['lemma'][:180] + ('...' if len(l['lemma']) > 180 else '')
                lines.append(f'        * {lem}{tag}')

    if bundle.related_errors:
        shown = bundle.related_errors[:2]
        if shown:
            lines.append('      Known error patterns:')
            for e in shown:
                err = e['error'][:180] + ('...' if len(e['error']) > 180 else '')
                lines.append(f'        ! {err}')

    if bundle.elaborator_errors:
        lines.append(f'      Elaborator errors: {bundle.elaborator_errors[:200]}')

    if bundle.missing_typeclasses:
        lines.append(f'      Missing typeclasses: {", ".join(bundle.missing_typeclasses[:5])}')

    if bundle.required_imports:
        lines.append(f'      Required imports: {", ".join(bundle.required_imports[:5])}')

    return '\n'.join(lines)


# ── Main ─────────────────────────────────────────────────────────────────

def main():
    parser = argparse.ArgumentParser(description='Per-sorry knowledge extraction')
    parser.add_argument('--json', action='store_true', help='Machine-readable output')
    parser.add_argument('--top', type=int, default=9, help='Number of targets')
    parser.add_argument('--all', action='store_true', help='All open sorrys')
    parser.add_argument('--name', help='Specific sorry name')
    parser.add_argument('--summary', action='store_true', help='One-line summary')
    args = parser.parse_args()

    if not os.path.exists('.sorry-db'):
        print("No .sorry-db found.", file=sys.stderr)
        sys.exit(1)

    with open('.sorry-db') as f:
        db = json.load(f)

    sorrys = db.get('sorrys', [])
    open_sorrys = [s for s in sorrys if s.get('status') != 'done']

    if args.name:
        matches = [s for s in open_sorrys
                   if args.name.lower() in s.get('name', '').lower()
                   or args.name.lower() in s.get('decl_name', '').lower()]
        if not matches:
            print(f"No sorry matching '{args.name}'", file=sys.stderr)
            sys.exit(1)
        target_sorrys = matches
    elif args.all:
        target_sorrys = open_sorrys
    else:
        # Use next-target.py scoring to get top N
        try:
            import importlib.util
            spec = importlib.util.spec_from_file_location(
                'next_target',
                os.path.join(os.path.dirname(os.path.abspath(__file__)), 'next-target.py'))
            nt = importlib.util.module_from_spec(spec)
            spec.loader.exec_module(nt)
            audit = nt.load_audit_data()
            repairs = nt.active_repairs()
            cur_session = nt._ps.current_session(db)
            scored = []
            for s in open_sorrys:
                if s.get('status') in ('blocked', 'stuck', 'orphaned'):
                    continue
                if nt.is_permanent(s) or nt.repair_for(s, repairs) is not None:
                    continue
                if not nt.check_unblocked(s, sorrys):
                    continue
                score, _ = nt.score_sorry(s, audit, cur_session)
                scored.append((score, s))
            scored.sort(key=lambda x: -x[0])
            target_sorrys = [s for _, s in scored[:args.top]]
        except Exception as e:
            print(f"(next-target import failed: {e}, using fallback)", file=sys.stderr)
            target_sorrys = open_sorrys[:args.top]

    bundles = build_knowledge(target_sorrys)

    if args.summary:
        with_knowledge = sum(1 for b in bundles.values() if b.has_knowledge())
        total_events = sum(len(b.activity_events) for b in bundles.values())
        total_deadends = sum(len(b.dead_ends) for b in bundles.values())
        total_patterns = sum(len(b.related_patterns) for b in bundles.values())
        print(f"Target knowledge: {with_knowledge}/{len(bundles)} targets with prior knowledge, "
              f"{total_events} activity events, {total_deadends} dead ends, {total_patterns} patterns")
        return

    if args.json:
        output = {name: b.to_dict() for name, b in bundles.items()}
        json.dump(output, sys.stdout, indent=2)
        return

    # Markdown output
    for sorry in target_sorrys:
        name = sorry.get('name', '')
        bundle = bundles.get(name)
        if not bundle or not bundle.has_knowledge():
            continue
        formatted = format_bundle(bundle)
        if formatted:
            print(f'\n    **Prior knowledge for `{sorry.get("decl_name", name)}`:**')
            print(formatted)


if __name__ == '__main__':
    main()
