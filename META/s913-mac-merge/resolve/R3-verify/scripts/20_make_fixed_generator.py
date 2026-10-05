#!/usr/bin/env python3
"""Build fixes/gen_records.fixed.py from R3/gen_records.py by exact, asserted string replacements,
and fixes/gen_records.patch (apply in the R3 directory with: patch -p1 < gen_records.patch)."""
import subprocess, sys
from pathlib import Path
V=Path('/home/mischa/projects/.physproof-merge-s913/META/s913-mac-merge/resolve/R3-verify')
R=Path('/home/mischa/projects/.physproof-merge-s913/META/s913-mac-merge/resolve/R3')
src=(R/'gen_records.py').read_text()
def rep(old,new):
    global src
    assert src.count(old)==1,(src.count(old),old[:60])
    src=src.replace(old,new)
# --- record 02: label sentence (R1 and R2 re-key machine-read session fields) ---
rep("""        'That seat labelled it s913 while its session was open and never closed it. The label was not rewritten: in '
        'those commit subjects, in the evidence directories META/s913-*, in the process experiments pexp-913-01 and '
        'pexp-913-02 and in the Lean and document text those commits wrote, "s913" means this work and not the Mac '
        'seat\\'s session 913. (3)""",
"""        'That seat labelled it s913 and has not closed it. Where the label is part of a name or of authored text it '
        'was kept: in those commit subjects, in the evidence directory names META/s913-*, in the experiment ids '
        'pexp-913-01 and pexp-913-02 and in the Lean and document text those commits wrote, "s913" means this work '
        'and not the Mac seat\\'s session 913. Machine-read session fields of that work were re-keyed from 913 to 917 '
        'in the merge commit, among them the session field of heartbeats 680 and 681, the session markers of the '
        'Linux seat\\'s lines in JOURNAL/activity.log and the session fields of those two experiments. (3)""")
# --- record 02: reservation and working-tree tense ---
rep("""        'Session 917 is the Linux seat\\'s open session: this record reserves the number until that session\\'s '
        'close-out, and no capsule for 917 exists yet. The committed .session-number stays 916, the last closed '
        'session; 917 is written in the Linux seat\\'s working tree. This merge""",
"""        'Session 917 is the Linux seat\\'s open session, and no capsule for 917 exists yet. This record claims the '
        'number for that session; it does not enforce the claim: scripts/start-session.sh allocates the highest '
        'JOURNAL/session-N.md plus one, which is 917 on either seat until JOURNAL/session-917.md exists. The '
        'committed .session-number stays 916, the last closed session; 917 is written into the Linux seat\\'s working '
        'tree when the merge lands there. This merge""")
# --- record 03 / o1: independence is inferred from disjoint histories ---
rep("'The answer stands, and the merged history holds two independent proofs. This","'The answer stands, and the merged history holds two separately committed proofs. This")
rep("'A second result both seats proved independently after session 912:","'A second result both seats proved, each without the other line\\'s commits, after session 912:")
# --- 05-07 / a1-a6: two runs; where the originals are ---
rep("re-ran that test '\n         'inside a git worktree. There","ran that test twice, '\n         'thirteen seconds apart, with its temporary directory inside a git worktree of the repository. There")
rep("""and each session id has its own follow-up. The original '
           'events remain part of the record. Removing them from the public event store is the owner\\'s decision.')""",
"""and each session id has its own follow-up. The original '
           'events were not deleted by this merge: six of the eight were in the public feed when it was read back on '
           '2026-10-04 (merge record), none is in this repository\\'s JOURNAL/events archive, and copies of the '
           'eight payloads are kept under META/s913-mac-merge/understand2/X1a/incident/main-JOURNAL-events/. '
           'Removing them from the public event store is the owner\\'s decision.')""")
rep("""'Seven more payloads of the same run were queued with it. The original event remains part of the record. '
           'Removing it from the public event store is the owner\\'s decision.')""",
"""'Seven more payloads of the two runs were queued with it. The original event was not deleted by this '
           'merge: it was in the public feed when the feed was read back on 2026-10-04 (merge record), it is not in '
           'this repository\\'s JOURNAL/events archive, and a copy of its payload is kept under '
           'META/s913-mac-merge/understand2/X1a/incident/main-JOURNAL-events/. Removing it from the public event '
           'store is the owner\\'s decision.')""")
# --- proposed record 08: the reservation as an OPEN DECISION (surfaced in every briefing on both seats) ---
src+='''
# 08 -- PROPOSED by R3-verify: the claim on number 917 as an open decision ------
# An open decision is printed in every briefing on both seats (scripts/extract-carryforward.py,
# pending_decisions); a follow-up is not. Submit only if the orchestrator adopts it.
write('proposed/08-session-917-allocation-decision.input.json', base(
    'decision', 'session-917-allocation-s917', investigation_id=INV,
    decision_id='session-917-allocation', status='open',
    text=(
        'Session number 917 is taken by the Linux seat\\'s open session (its work labelled s913; numbering map in '
        'investigation two-seat-merge-2026-10-05). Nothing mechanical holds the number: scripts/start-session.sh '
        'allocates the highest JOURNAL/session-N.md plus one, which is 917 on either seat until '
        'JOURNAL/session-917.md is committed. Until a follow-up to this decision records that session 917 is closed, '
        'a session started on another seat from the merged tree would also be numbered 917. Should the other seat '
        'wait for that close-out, or take 918 by hand?'),
    falsifier=('A journal, capsule or heartbeat for session 917 written by a seat other than the Linux seat before '
               'the Linux seat closes its session 917.'),
    evidence=[MR, {'label': 'The allocator (lines 64-74)', 'path': 'scripts/start-session.sh'}]))
'''
out=V/'fixes/gen_records.fixed.py'
out.write_text(src)
d=subprocess.run(['diff','-u','--label','a/gen_records.py','--label','b/gen_records.py',str(R/'gen_records.py'),str(out)],capture_output=True,text=True)
(V/'fixes/gen_records.patch').write_text(d.stdout)
print('patch lines',d.stdout.count('\n'))
