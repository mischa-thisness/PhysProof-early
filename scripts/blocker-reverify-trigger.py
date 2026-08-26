#!/usr/bin/env python3
"""
blocker-reverify-trigger.py — Re-verification trigger between .proposals.json
and .sorry-db (approved part (a) of prop-2026-08-05-006).

PROBLEM. Blocker descriptions for open sorrys are claims about the CURRENT
tree stored in .sorry-db attempt history, and nothing re-checks them.
Approved proposals that change structures/types can silently repair (or
invalidate) those claims — e.g. prop-2026-07-27-001 added a `represents`
field to SpectralMeasure, half-repairing cpt_preserves_mass_gap's s655
blocker record; nobody noticed for 116 sessions because the two databases
do not talk. A stale blocker costs what a false one costs: it makes a
target look unattackable.

WHAT THIS DOES. At close-out, for every APPROVED proposal that names a
structure/declaration (identifier-shaped tokens in its title+rationale),
grep the blocker prose of every OPEN sorry for that name and print a
re-verify list: "this open sorry's blocker record mentions a thing an
approved proposal touched — re-read the blocker at source before trusting
it." Advisory only: exit 0 always, never writes .sorry-db or
.proposals.json. Machine copy goes to .blocker-reverify-report.json.

SESSION 887 EXTENSION (process-reform R4 — the re-derivation gate). The
name-collision trigger above catches blockers invalidated by APPROVED
PROPOSALS; it cannot catch blockers that simply went stale by AGE — the
class that cost the most (s796: `cpt_preserves_mass_gap`'s blocker note was
stale by 116 sessions, and re-reading it closed a 32-attempt wall; at
s887 ALL SEVEN open blocker records were 27–88 sessions old). So this
tool now ALSO reports every open sorry whose newest attempt-history entry
is >= --age-threshold sessions old (default 20) as UNVERIFIED: re-derive
the blocker from source (`collectAxioms`, `#print`, read the declaration)
before trusting or scheduling against it. Still advisory, still exit 0.

Usage:
  python3 scripts/blocker-reverify-trigger.py                    # full report
  python3 scripts/blocker-reverify-trigger.py --quiet            # print only on hits
  python3 scripts/blocker-reverify-trigger.py --since-session N  # only proposals from session >= N
  python3 scripts/blocker-reverify-trigger.py --age-threshold 20 # staleness bar (0 disables)
"""

import argparse
import datetime
import json
import os
import re
import sys

REPO_ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

# How many of the most recent attempt-history reason texts count as
# "current" blocker prose for an open sorry.
ATTEMPT_HISTORY_TAIL = 5

# Identifier-shaped tokens that appear constantly in proposal prose but
# never name a Lean structure/declaration worth re-verifying against.
STOPWORDS = {
    # Project / repo furniture
    'PhysProof', 'Mathlib', 'MathLib', 'GitHub', 'SourceHut', 'CachyOS',
    'ClaudeCode', 'JavaScript', 'TypeScript', 'WebSearch', 'WebFetch',
    # Doc / file furniture (the .lean stem before these is what matters,
    # and these never are that stem)
    'CLAUDE', 'README', 'ROADMAP', 'JOURNAL', 'AUTONOMY', 'DIRECTIVES',
    'PROTOCOLS', 'OPERATIONS', 'QUICKSTART', 'AWARENESS', 'STRATEGY',
    # Prose emphasis in ALL_CAPS_WITH_UNDERSCORES / camel prose
    'DO_NOT', 'TODO', 'NOTE', 'HONEST_OPEN_GAP',
    # Tool/infra names that are identifier-shaped but not Lean declarations
    'sorry_db', 'proposals_json', 'session_end', 'blocked_by',
    'proof_kind', 'native_decide',
    # Honesty-command names (scripts/Makefile targets, not structures)
    'assert_pure_kernel', 'assert_no_sorry', 'assert_not_axiom',
    'assert_genuine',
}

MONTHS = {
    'January', 'February', 'March', 'April', 'May', 'June', 'July',
    'August', 'September', 'October', 'November', 'December',
}
STOPWORDS |= MONTHS

# A candidate token is a word of length >= 6 that is shaped like a Lean
# identifier with internal structure: it contains an underscore, or it is
# mixed-case with a capital after position 0 (CamelCase / camelCase).
# ALL-CAPS acronyms are excluded (they are prose emphasis, not decls).
WORD_RE = re.compile(r"[A-Za-z][A-Za-z0-9_']*")


def is_identifier_shaped(tok):
    if len(tok) < 6:
        return False
    if tok in STOPWORDS:
        return False
    if '_' in tok.strip('_'):
        return True
    # internal capital AND some lowercase (rejects ALLCAPS prose emphasis)
    if any(c.isupper() for c in tok[1:]) and any(c.islower() for c in tok):
        return True
    return False


def extract_tokens(*texts):
    """Candidate structure/declaration tokens from proposal prose."""
    tokens = set()
    for text in texts:
        if not text:
            continue
        for tok in WORD_RE.findall(text):
            tok = tok.rstrip("'")
            if is_identifier_shaped(tok):
                tokens.add(tok)
    return tokens


def blocker_prose(sorry):
    """Concatenate the blocker-ish prose of one .sorry-db entry.

    Schema (verified against the live db): top-level `description`,
    `strategy`, `last_attempt_notes` strings + `blocked_by` list, plus
    `attempt_history` entries each carrying a `reason` (and `strategy`)
    text. The most recent few reasons ARE the current blocker record.
    """
    parts = [
        sorry.get('description') or '',
        sorry.get('strategy') or '',
        sorry.get('last_attempt_notes') or '',
        ' '.join(sorry.get('blocked_by') or []),
    ]
    for entry in (sorry.get('attempt_history') or [])[-ATTEMPT_HISTORY_TAIL:]:
        parts.append(entry.get('reason') or '')
        parts.append(entry.get('strategy') or '')
    return '\n'.join(p for p in parts if p)


def trim(text, width=70):
    text = ' '.join((text or '').split())
    return text if len(text) <= width else text[: width - 1] + '…'


def main():
    parser = argparse.ArgumentParser(
        description='Cross-check approved-proposal names against open-sorry blocker prose'
    )
    parser.add_argument('--since-session', type=int, metavar='N', default=None,
                        help='Only consider approved proposals from session >= N')
    parser.add_argument('--quiet', action='store_true',
                        help='Print nothing unless there are hits')
    parser.add_argument('--proposals', default=os.path.join(REPO_ROOT, '.proposals.json'),
                        help='Path to proposals file (read-only)')
    parser.add_argument('--sorry-db', default=os.path.join(REPO_ROOT, '.sorry-db'),
                        help='Path to sorry-db file (read-only)')
    parser.add_argument('--report', default=os.path.join(REPO_ROOT, '.blocker-reverify-report.json'),
                        help='Where to write the machine-readable report')
    parser.add_argument('--age-threshold', type=int, default=20, metavar='N',
                        help='Flag open sorrys whose newest attempt entry is >= N '
                             'sessions old as UNVERIFIED (0 disables; default 20)')
    args = parser.parse_args()

    # Advisory tool: any failure exits 0 with a note, never blocks close-out.
    try:
        with open(args.proposals) as f:
            proposals = json.load(f).get('proposals', [])
        with open(args.sorry_db) as f:
            sorrys = json.load(f).get('sorrys', [])
    except (OSError, json.JSONDecodeError) as e:
        if not args.quiet:
            print(f"Blocker re-verify: skipped ({e})")
        return 0

    approved = [p for p in proposals if p.get('status') == 'approved']
    if args.since_session is not None:
        approved = [p for p in approved
                    if isinstance(p.get('session'), int)
                    and p['session'] >= args.since_session]

    prop_tokens = []  # (proposal, sorted token list)
    for p in approved:
        toks = extract_tokens(p.get('title'), p.get('rationale'))
        if toks:
            prop_tokens.append((p, sorted(toks)))

    open_sorrys = [s for s in sorrys if s.get('status') == 'open']

    pairs = []
    for s in open_sorrys:
        name = s.get('decl_name') or s.get('name') or '?'
        prose = blocker_prose(s)
        if not prose:
            continue
        for p, toks in prop_tokens:
            hits = [t for t in toks if t in prose]
            if hits:
                pairs.append({
                    'sorry': name,
                    'tokens': hits,
                    'proposal': p.get('id'),
                    'title': p.get('title', ''),
                })

    # ── Age-based staleness (s887, R4). A blocker record's authority decays;
    # past the threshold it is an inherited claim, not a measurement
    # ("a claim inherits the authority of its container, not of its
    # evidence" — s834). Current session from .session-number.
    unverified = []
    if args.age_threshold > 0:
        try:
            with open(os.path.join(REPO_ROOT, '.session-number')) as f:
                current_session = int(f.read().strip())
        except (OSError, ValueError):
            current_session = None
        if current_session is not None:
            for s in open_sorrys:
                name = s.get('decl_name') or s.get('name') or '?'
                sessions = [e.get('session', 0)
                            for e in (s.get('attempt_history') or [])
                            if isinstance(e, dict)
                            and isinstance(e.get('session'), int)]
                newest = max(sessions, default=0)
                age = current_session - newest if newest else None
                if age is None or age >= args.age_threshold:
                    unverified.append({
                        'sorry': name,
                        'newest_entry_session': newest or None,
                        'age_sessions': age,
                    })

    # Machine copy
    report = {
        'generated': datetime.datetime.now(datetime.timezone.utc)
                     .strftime('%Y-%m-%dT%H:%M:%SZ'),
        'pairs': pairs,
        'age_threshold': args.age_threshold,
        'unverified': unverified,
    }
    try:
        with open(args.report, 'w') as f:
            json.dump(report, f, indent=2)
            f.write('\n')
    except OSError as e:
        print(f"Blocker re-verify: could not write report ({e})", file=sys.stderr)

    if not pairs and not unverified:
        if not args.quiet:
            print("Blocker re-verify: 0 pairs, 0 stale — no open-sorry blocker "
                  "mentions a name from an approved proposal, and every record "
                  f"is fresher than {args.age_threshold} sessions")
        return 0

    if pairs:
        print(f"Blocker re-verify: {len(pairs)} pair(s) — these open-sorry blocker "
              f"records mention names touched by approved proposals; RE-READ AT "
              f"SOURCE before trusting them:")
        for pair in pairs:
            toks = ', '.join(pair['tokens'][:4])
            if len(pair['tokens']) > 4:
                toks += f", +{len(pair['tokens']) - 4} more"
            print(f"  {pair['sorry']} — blocker mentions {toks} — "
                  f"repaired-or-touched by {pair['proposal']} ({trim(pair['title'])})")
    if unverified:
        print(f"Blocker re-verify: {len(unverified)} UNVERIFIED record(s) — newest "
              f"attempt entry >= {args.age_threshold} sessions old. Re-derive each "
              f"blocker from source (collectAxioms / #print / read the declaration) "
              f"BEFORE scheduling or trusting it (s796 precedent: a 116-session-stale "
              f"record hid a closable wall for 32 attempts):")
        for u in unverified:
            age = u['age_sessions']
            age_s = f"{age} sessions" if age is not None else "no dated entries"
            print(f"  {u['sorry']} — last entry s{u['newest_entry_session']} ({age_s})")
    return 0


if __name__ == '__main__':
    sys.exit(main())
