#!/usr/bin/env python3
"""proof-metrics-gate.py — the kernel-vs-source sorry reconciliation, as a gate.

s854 found `proof-metrics`'s one positive result: `theorems_with_sorry`,
computed by a Lean metaprogram over `.thmInfo` bodies (`val.value.hasSorry`),
agreed TO THE UNIT with the source-level sorry-token count from an unrelated
text scanner (33 = 7 open + 26 permanent). Two independent methods, one
number — the strongest evidence in that reconciliation pass.

This gate institutionalizes that agreement (s856, prop-2026-08-19-004):

    last .proof-metrics-db entry's theorems_with_sorry
        ==  .sorry-db stats.open + stats.permanent

A divergence means one of the two instruments broke — a sorry the kernel
sees that the scanner misses (worst case: a silent sorry), or a scanner
record with no kernel referent. Which side is wrong is the first question
of the investigation, not an input to it (memory:
red_gate_asks_which_side_is_wrong).

The orphaned DB record is EXCLUDED by construction: it has no live
declaration, so the kernel never sees it, and `stats.open` (s855) already
excludes it. That is why this gate reads `stats.open`, never `stats.total`.

DELIBERATELY NOT GATED HERE: shrinkage of the headline theorem count.
prop-2026-08-19-004 asked which direction counts as a regression for
`proved` (theorem declarations); the answer taken in s856 is that deletion
campaigns are legitimate and recurring (s828/s839 approved deletion lists),
so any shrinkage threshold would be a judgement with false positives. The
count stays observable in `.proof-metrics-db` history; the reconciliation
above is the honesty-relevant invariant, and it is threshold-free.

Exit codes: 0 reconciled · 1 diverged · 2 fail-closed (missing inputs).
Freshness is structural, not checked: the Makefile `proof-metrics` recipe
runs the metrics script (which appends a fresh DB entry) and THEN this gate,
so in the suite the entry compared is always the one just computed. The
failure message prints the entry's timestamp for anyone running it bare.
"""
import json
import os
import sys

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def read_last_metrics(path):
    with open(path, encoding='utf-8') as f:
        hist = json.load(f)
    if not isinstance(hist, list) or not hist:
        return None
    return hist[-1]


def gate(metrics_db_path, sorry_db_path):
    """Return (exit_code, message). Pure; the self-test drives it on fixtures."""
    if not os.path.isfile(metrics_db_path):
        return 2, 'proof-metrics GATE: FAIL-CLOSED — %s missing (run proof-metrics first)' % metrics_db_path
    if not os.path.isfile(sorry_db_path):
        return 2, 'proof-metrics GATE: FAIL-CLOSED — %s missing' % sorry_db_path
    try:
        entry = read_last_metrics(metrics_db_path)
    except (OSError, json.JSONDecodeError) as e:
        return 2, 'proof-metrics GATE: FAIL-CLOSED — unreadable metrics db: %s' % e
    if not entry or 'theorems_with_sorry' not in entry:
        return 2, ('proof-metrics GATE: FAIL-CLOSED — no theorems_with_sorry in the '
                   'last metrics entry (field added s854; re-run proof-metrics)')
    try:
        with open(sorry_db_path, encoding='utf-8') as f:
            stats = json.load(f).get('stats', {})
    except (OSError, json.JSONDecodeError) as e:
        return 2, 'proof-metrics GATE: FAIL-CLOSED — unreadable sorry db: %s' % e
    if 'open' not in stats or 'permanent' not in stats:
        return 2, ('proof-metrics GATE: FAIL-CLOSED — sorry-db stats lacks open/permanent '
                   '(keys published s855; re-run sorry-scan)')
    kernel = entry['theorems_with_sorry']
    source = stats['open'] + stats['permanent']
    if kernel != source:
        return 1, ('proof-metrics GATE: RED — kernel-side theorems_with_sorry = %d '
                   '(metrics entry %s) but source-side open+permanent = %d (%d+%d). '
                   'One instrument broke; find which before touching either number. '
                   'A kernel excess can be a SILENT sorry; a source excess can be a '
                   'stale DB record.' % (kernel, entry.get('timestamp', '?'),
                                         source, stats['open'], stats['permanent']))
    return 0, ('proof-metrics GATE: green — kernel %d == source %d (open %d + permanent %d), '
               'two independent instruments agreeing to the unit.'
               % (kernel, source, stats['open'], stats['permanent']))


def self_test():
    """Three arms on synthetic fixtures: reconciled, diverged, missing."""
    import tempfile
    import shutil
    fails = []
    tmp = tempfile.mkdtemp(prefix='pm-gate-selftest-')
    try:
        mdb = os.path.join(tmp, 'metrics')
        sdb = os.path.join(tmp, 'sorrydb')
        with open(mdb, 'w') as f:
            json.dump([{'timestamp': 't0', 'theorems_with_sorry': 33}], f)
        with open(sdb, 'w') as f:
            json.dump({'stats': {'open': 7, 'permanent': 26}}, f)
        code, _ = gate(mdb, sdb)
        if code != 0:
            fails.append('POSITIVE ARM: reconciled fixture (33 == 7+26) did not pass (exit %d)' % code)
        with open(sdb, 'w') as f:
            json.dump({'stats': {'open': 8, 'permanent': 26}}, f)
        code2, msg2 = gate(mdb, sdb)
        if code2 != 1:
            fails.append('NEGATIVE ARM: diverged fixture (33 vs 34) did not fail (exit %d)' % code2)
        if code == code2:
            fails.append('ARMS DID NOT SEPARATE: reconciled and diverged fixtures agree')
        code3, _ = gate(os.path.join(tmp, 'absent'), sdb)
        if code3 != 2:
            fails.append('FAIL-CLOSED ARM: missing metrics db gave exit %d, not 2' % code3)
    finally:
        shutil.rmtree(tmp, ignore_errors=True)
    if fails:
        print('proof-metrics-gate self-test FAILED:')
        for f_ in fails:
            print('  ✗ ' + f_)
        return 1
    print('proof-metrics-gate self-test PASSED (4 assertions: reconciled passes, '
          'diverged fails, the two arms separate, missing input fails closed)')
    return 0


def main():
    if '--self-test' in sys.argv:
        return self_test()
    code, msg = gate(os.path.join(PROJECT_DIR, '.proof-metrics-db'),
                     os.path.join(PROJECT_DIR, '.sorry-db'))
    print(msg)
    return code


if __name__ == '__main__':
    sys.exit(main())
