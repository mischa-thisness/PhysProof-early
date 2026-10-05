#!/usr/bin/env python3
"""POLICY (A) ONLY — re-key the Mac line's continuity records and event archive to the m-suffixed session ids.

Usage: python3 policyA-rekey-continuity.py --root <tree> [--apply]
Without --apply it only prints what it would change.

What it rewrites (sessions 913..916 -> 913m..916m):
  JOURNAL/continuity/*.json : session_id; evidence[].path JOURNAL/session-91X.{md,svg,mobile.svg};
                              investigation session_ids[]; followup subject.session_id (event selectors)
  JOURNAL/events/91X/       : directory renamed to 91Xm, each event's session_id rewritten
What it deliberately does NOT rewrite:
  record ids / file names (they are the immutable identity other records point at);
  followup subject {kind: heartbeat, id: N} — the heartbeat renumbering map belongs to the heartbeat unit;
  free prose (titles, outcomes, summaries, event messages that say "Session 916").
NOTE: this edits records that docs/SESSION-CONTINUITY.md declares immutable ("Never edit or delete stored
records"). That is the cost of policy (A); policy (B) needs none of it.
"""
import argparse, json, re
from pathlib import Path

MAP = {str(n): f'{n}m' for n in (913, 914, 915, 916)}
PATH_RE = re.compile(r'^JOURNAL/session-(913|914|915|916)(\.md|\.svg|\.mobile\.svg)$')


def rekey_record(r):
    changed = []
    if r.get('session_id') in MAP:
        changed.append(f"session_id {r['session_id']}->{MAP[r['session_id']]}"); r['session_id'] = MAP[r['session_id']]
    for e in r.get('evidence', []):
        m = PATH_RE.match(e.get('path', ''))
        if m:
            new = f'JOURNAL/session-{m.group(1)}m{m.group(2)}'
            changed.append(f"evidence {e['path']}->{new}"); e['path'] = new
    if isinstance(r.get('session_ids'), list):
        new = [MAP.get(s, s) for s in r['session_ids']]
        if new != r['session_ids']:
            changed.append(f"session_ids {r['session_ids']}->{new}"); r['session_ids'] = new
    subject = r.get('subject')
    if isinstance(subject, dict) and subject.get('session_id') in MAP:
        changed.append(f"subject.session_id {subject['session_id']}->{MAP[subject['session_id']]}")
        subject['session_id'] = MAP[subject['session_id']]
    if isinstance(subject, dict) and subject.get('kind') == 'heartbeat':
        changed.append(f"UNTOUCHED heartbeat subject id {subject.get('id')} (needs the heartbeat unit's renumbering map)")
    return changed


def main():
    ap = argparse.ArgumentParser(); ap.add_argument('--root', type=Path, required=True); ap.add_argument('--apply', action='store_true')
    a = ap.parse_args()
    for p in sorted((a.root / 'JOURNAL/continuity').glob('*.json')):
        r = json.loads(p.read_text()); changed = rekey_record(r)
        for c in changed: print(f'{p.name}: {c}')
        if a.apply and any(not c.startswith('UNTOUCHED') for c in changed):
            p.write_text(json.dumps(r, ensure_ascii=False, indent=2) + '\n')
    events = a.root / 'JOURNAL/events'
    for old, new in MAP.items():
        d = events / old
        if not d.is_dir(): continue
        files = sorted(d.glob('*.json'))
        print(f'events/{old}/ -> events/{new}/ ({len(files)} files)')
        if a.apply:
            for f in files:
                e = json.loads(f.read_text())
                if e.get('session_id') == old: e['session_id'] = new
                f.write_text(json.dumps(e, ensure_ascii=False, indent=2) + '\n')
            d.rename(events / new)


if __name__ == '__main__':
    main()
