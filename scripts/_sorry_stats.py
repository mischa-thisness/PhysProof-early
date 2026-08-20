#!/usr/bin/env python3
"""_sorry_stats.py — the ONE canonical `.sorry-db` stats recount.

Canonical semantics (mirrors scripts/sorry-scan.sh's db['stats'] block and
what scripts/update-sorry.py has always written):

  total       = number of OPEN entries (status not in done/vacuous/permanent)
  permanent   = permanent-by-design paper admissions (intentional open gaps —
                NOT open work; tracked separately so `total` is the honest
                count of sorrys we are actually trying to close)
  done        = PRESENT genuine done — status == 'done' AND not entry['vacuous']
                AND the declaration still exists as a proof in the tree
                (entry['provenance'] in present/unverifiable). This is the honest
                published headline (audit 2026-06-16, #1).
  done_historical = all non-vacuous done entries, incl. stale (write-once record)
  vacuous     = done entries flagged vacuous (trivial/True — not real proofs)
  provenance_census = per-bucket tally (present/axiomatized/vanished/missing/
                unverifiable), recomputed here from the per-entry provenance tags
                set by sorry-scan.sh, so a writer that only touches entries keeps
                the census exact.

The briefing composer and dashboard sync read .sorry-db['stats'] directly
as source of truth, so any writer that recounts with different arithmetic
(s647 audit: register-axiom-discharged.py wrote total=len(ALL entries) and
done-including-vacuous) corrupts the honest-count headline. Every Python
writer that touches stats must call this helper instead of recounting
inline.
"""
from __future__ import annotations


def recount_stats(db: dict) -> dict:
    """Recount db['stats'] in place from db['sorrys']; returns the stats dict.

    Preserves the existing 'phases' breakdown (only sorry-scan.sh computes
    it); any other ad-hoc keys a writer wants (timestamps etc.) must be
    re-added AFTER calling this.
    """
    sorrys = db.get('sorrys', [])
    # 'permanent' = a permanent-by-design paper admission (HonestGaps / ChiangTest /
    # CompressionIntelligence / aware-sun §8). It is an intentional open gap, NOT open
    # work to be closed, so it is excluded from the `total` (open) headline and tracked
    # in its own count. This is the honest open-sorry number (audit 2026-06-18).
    open_entries = [s for s in sorrys if s.get('status') not in ('done', 'vacuous', 'permanent')]
    done_entries = [s for s in sorrys if s.get('status') == 'done']
    vacuous_entries = [s for s in done_entries if s.get('vacuous')]
    genuine_done = [s for s in done_entries if not s.get('vacuous')]
    # Present (provenance-verified) genuine done — the honest headline. A missing
    # provenance tag (db not yet rescanned by sorry-scan.sh) is treated as present
    # so this helper never silently shrinks the count on a half-migrated db.
    present_done = [s for s in genuine_done
                    if s.get('provenance') in (None, 'present', 'unverifiable')]
    # Recompute the census from the per-entry tags when ANY done entry carries
    # one; otherwise preserve the last census sorry-scan.sh wrote.
    old_stats = db.get('stats', {})
    if any('provenance' in s for s in done_entries):
        census = {'present': 0, 'axiomatized': 0, 'vanished': 0, 'missing': 0, 'unverifiable': 0}
        for s in done_entries:
            b = s.get('provenance')
            if b in census:
                census[b] += 1
    else:
        census = old_stats.get('provenance_census', {})
    db['stats'] = {
        # `total` is open PLUS orphaned; `open` is the honest count of sorrys
        # anyone can actually work on (s855 partner-check — see the same note
        # in sorry-scan.sh).
        'total': len(open_entries),
        'open': len([s for s in sorrys if s.get('status') == 'open']),
        'orphaned': len([s for s in sorrys if s.get('status') == 'orphaned']),
        'total_sorry_tokens': sum(s.get('sorry_count', 1) for s in open_entries),
        'done': len(present_done),
        'done_historical': len(genuine_done),
        'provenance_census': census,
        'vacuous': len(vacuous_entries),
        'ready': len([s for s in sorrys if s.get('status') in ('open', 'ready')]),
        'blocked': len([s for s in sorrys if s.get('status') == 'blocked']),
        'stuck': len([s for s in sorrys if s.get('status') == 'stuck']),
        'permanent': len([s for s in sorrys if s.get('status') == 'permanent']),
        'in_progress': len([s for s in sorrys if s.get('status') == 'in-progress']),
        'phases': old_stats.get('phases', {}),
    }
    return db['stats']
