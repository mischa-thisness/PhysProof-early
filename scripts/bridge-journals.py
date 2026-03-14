#!/usr/bin/env python3
"""Bridge .claude/sessions/ → JOURNAL/ with full section extraction.

Single source of truth for session bridging. Called by:
  - scripts/start-session.sh
  - scripts/session-end-full.sh
  - scripts/push-dashboard.sh
"""
import glob, re, os, sys

def extract_section(content, heading):
    """Extract content under a ## heading, stopping at next ## or end."""
    pattern = r'^## ' + re.escape(heading) + r'\s*\n(.+?)(?=\n## |\Z)'
    m = re.search(pattern, content, re.MULTILINE | re.DOTALL)
    return m.group(1).strip() if m else ''

def bridge():
    journal_files = sorted(glob.glob('JOURNAL/session-*.md'))
    existing_ids = set()
    for f in journal_files:
        m = re.search(r'session-(\d+)', f)
        if m:
            existing_ids.add(int(m.group(1)))

    claude_sessions = sorted(glob.glob('.claude/sessions/2026-*.md'))
    bridged = 0

    for path in claude_sessions:
        with open(path) as f:
            content = f.read()
        if len(content) < 500:
            continue
        m = re.search(r'Session\s+(\d+)', content)
        if not m:
            continue
        sid = int(m.group(1))
        if sid in existing_ids:
            continue
        journal_path = f'JOURNAL/session-{sid:03d}.md'
        if os.path.exists(journal_path):
            continue

        date_m = re.search(r'(\d{4}-\d{2}-\d{2})', os.path.basename(path))
        date = date_m.group(1) if date_m else ''

        # Extract sections — try multiple heading variants
        goal = extract_section(content, 'Goal') or extract_section(content, 'Goals')
        if not goal:
            goal = f'Session {sid}'
        else:
            goal = goal.split('\n')[0]

        progress = extract_section(content, 'Progress') or extract_section(content, 'What I proved')
        advanced = extract_section(content, 'What I advanced') or extract_section(content, 'In progress')
        files = extract_section(content, 'Files modified') or extract_section(content, 'Files changed')
        sorry = extract_section(content, 'Sorry status')
        worked = extract_section(content, 'What worked')
        learned = extract_section(content, 'What I learned') or extract_section(content, 'Lessons')
        next_s = extract_section(content, 'Next session')
        feedback = extract_section(content, 'Feedback') or extract_section(content, 'Changes to CLAUDE')

        with open(journal_path, 'w') as out:
            out.write(f'# Session {sid:03d} — {date}\n\n')
            out.write(f'## Goal\n{goal}\n\n')
            out.write(f'## What I proved\n')
            out.write(f'{progress}\n\n' if progress else '\n')
            if advanced:
                out.write(f"## What I advanced but didn't complete\n{advanced}\n\n")
            if files:
                out.write(f'## Files modified\n{files}\n\n')
            if sorry:
                out.write(f'## Sorry status changes\n{sorry}\n\n')
            if worked:
                out.write(f"## What worked / what didn't\n{worked}\n\n")
            if learned:
                out.write(f'## What I learned\n{learned}\n\n')
            if next_s:
                out.write(f'## Next session should\n{next_s}\n\n')
            if feedback:
                out.write(f'## Feedback / changes to CLAUDE.md\n{feedback}\n\n')

        print(f'  Bridged session {sid:03d}')
        bridged += 1

    if bridged == 0:
        print('  All sessions already in JOURNAL/')
    else:
        print(f'  {bridged} new journal(s) bridged')

if __name__ == '__main__':
    bridge()
