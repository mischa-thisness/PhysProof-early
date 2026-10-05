#!/usr/bin/env python3
"""Generate the continuity-record INPUT files of unit R3 (inputs for
`python3 scripts/session-record.py add --file X`; never stored records).

Writes only into records/ beside this script. No `recorded_at` is ever written:
the tool stamps the time at submission. An `id` is supplied (readable, the Mac
line's own practice; the writer "generates id/time if absent"); apply.py
--no-ids strips it so the tool assigns a uuid instead.

Sets:
  records/01..07   the default set (7 records)
  records/alt-event-by-id/a1..a6   alternative to 05..07 (one per public event id)
  records/optional/o1              spectral-support note (no Mac record states it)
"""
import json
from pathlib import Path

HERE = Path(__file__).resolve().parent
OUT = HERE / 'records'
AUTHOR = 'Claude Fable · merge of 2026-10-05'
INV = 'two-seat-merge-2026-10-05'
SID = '917'
MR = {'label': 'Merge record of 2026-10-05', 'path': 'META/s913-mac-merge/MERGE-RECORD.md'}
HB = {'label': 'Heartbeats, with provenance lines on the renumbered entries', 'path': 'heartbeats.md'}
STONE = {'label': 'Merged source: sections StonePortB and StoneNativeBorelMac',
         'path': 'PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean'}


def write(rel, rec):
    p = OUT / rel
    p.parent.mkdir(parents=True, exist_ok=True)
    assert 'recorded_at' not in rec
    p.write_text(json.dumps(rec, ensure_ascii=False, indent=2) + '\n')
    print(f'{rel}  summary/question chars: {len(rec.get("summary", rec.get("question", "")))}')


def base(kind, rid, **kw):
    return dict(schema_version=1, kind=kind, id=rid, author=AUTHOR, session_id=SID, **kw)


# 01 -- the investigation ------------------------------------------------------
write('01-two-seat-merge-investigation.input.json', base(
    'investigation', 'two-seat-merge-2026-10-05-s917', investigation_id=INV,
    title='Two seats, one history: which number names which work',
    question=(
        'The Linux seat and the Mac seat diverged after session 912 (commit 93871365e, 2026-09-25) and numbered '
        'sessions and heartbeats independently. Both used the session label 913 and the heartbeat numbers 672 and 673, '
        'and a Mac branch used heartbeat numbers 674 to 677 that the Mac main line later reused. The two lines and that '
        'branch were merged in one commit on 2026-10-05 (the merge work began on 2026-10-04). After the merge, which '
        'session and heartbeat numbers denote which seat\'s work? Short answer: the Mac seat\'s numbers stand; the Linux '
        'seat\'s work labelled s913 is session 917. The full dated map is the follow-up attached to this investigation.'),
    session_ids=['912', '913', '914', '915', '916', '917'], targets=[], status='answered',
    evidence=[MR, HB]))

# 02 -- the numbering map ------------------------------------------------------
write('02-numbering-map-followup.input.json', base(
    'followup', 'two-seat-merge-numbering-map-s917', investigation_id=INV,
    subject={'kind': 'investigation', 'id': INV}, status='answered',
    summary=(
        'Numbering map, decided by the owner on 2026-10-04 ("Mac numbers stand") and applied in the merge commit of '
        '2026-10-05. (1) Unchanged, exactly as published: the Mac seat\'s sessions 913, 914, 915 and 916 with their '
        'journals, its heartbeats 672 to 679, its twelve continuity records and its session-916 event archive. '
        '(2) Session 917 is the Linux seat\'s work of 2026-09-25 to 2026-09-29 (17 commits, 000be0c94 to fa82c1040). '
        'That seat labelled it s913 and has not closed it. Where the label is part of a name or of authored text it '
        'was kept: in those commit subjects, in the evidence directory names META/s913-*, in the experiment ids '
        'pexp-913-01 and pexp-913-02 and in the Lean and document text those commits wrote, "s913" means this work '
        'and not the Mac seat\'s session 913. Machine-read session fields of that work were re-keyed from 913 to 917 '
        'in the merge commit, among them the session field of heartbeats 680 and 681, the session markers of the '
        'Linux seat\'s lines in JOURNAL/activity.log and the session fields of those two experiments. (3) The Linux seat\'s two heartbeats of 2026-09-29, written as 672 ("the other ledger") '
        'and 673 ("the disguise was a derivative"), are heartbeats 680 and 681. (4) The four heartbeats of the Mac '
        'branch codex/session-replay-strong-convergence (2026-09-28, tip d9a7e1e9b), written as 674 to 677 under '
        'session label 912, are heartbeats 682 to 685. The Mac main line\'s later heartbeats 674 to 677 are different '
        'entries and keep their numbers. Each renumbered entry carries a provenance line in heartbeats.md. '
        'Session 917 is the Linux seat\'s open session, and no capsule for 917 exists yet. This record claims the '
        'number for that session; it does not enforce the claim: scripts/start-session.sh allocates the highest '
        'JOURNAL/session-N.md plus one, which is 917 on either seat until JOURNAL/session-917.md exists. The '
        'committed .session-number stays 916, the last closed session; 917 is written into the Linux seat\'s working '
        'tree when the merge lands there. This merge reverses the direction of the '
        'session-905 convention, under which the Mac line\'s sessions took the suffix m and its heartbeats were '
        'renumbered.'),
    evidence=[MR, HB]))

# 03 -- Stone: two proofs ------------------------------------------------------
write('03-stone-correspondence-two-proofs-followup.input.json', base(
    'followup', 'stone-correspondence-two-proofs-followup-s917', investigation_id='stone-correspondence',
    subject={'kind': 'investigation', 'id': 'stone-correspondence'}, status='answered',
    summary=(
        'The answer stands, and the merged history holds two separately committed proofs. This investigation and the capsules '
        'of sessions 913 and 914 describe the Mac seat\'s line: generator uniqueness on 2026-10-03 (commit 68b72f3cb, '
        'session 913) and the retirement of stones_theorem_bijection_nontrivial_axiom on 2026-10-04 (3af4a3c40, '
        'session 914). On the Linux seat\'s line the same axiom had become a theorem of the same name and type on '
        '2026-09-29 (b17079352; section StonePortB with BorelPVM.stoneGroupB, BorelPVM.generator_stoneGroupB and '
        'stonesEquivB). Neither line contained the other\'s commits when its proof was committed: the Linux seat first '
        'fetched the Mac line\'s post-912 commits after its own last commit, and the Mac line\'s history never '
        'contained the Linux seat\'s commits before this merge. So "The Stone bijection axiom remained open at this '
        'point" (session 913 capsule) and "One axiom was retired" (session 914 capsule) are true of the Mac line; by '
        'commit date the first retirement in the merged history is the one of 2026-09-29. In the merged tree the '
        'theorem\'s body is the 2026-09-29 proof. The Mac construction is kept beside it under its own names in section '
        'StoneNativeBorelMac, identified with the Linux objects by BorelPVM.expOp_eq_stoneOpB and '
        'BorelPVM.unitaryGroup_eq_stoneGroupB (both rfl), and the Mac proofs of the two statements both lines proved, '
        'uniqueness from the generator and the bijection, are kept there as example declarations. The Linux work '
        'carries the working label s913 and is session 917 (investigation two-seat-merge-2026-10-05). Limits: this '
        'follow-up rests on reading the merged source and on commit dates; build and replay receipts for the merged '
        'tree are separate and are not claimed here.'),
    evidence=[STONE, MR]))

# 04 -- heartbeat 678 ----------------------------------------------------------
write('04-heartbeat-678-stone-dates-followup.input.json', base(
    'followup', 'heartbeat-678-stone-dates-followup-s917', investigation_id='stone-correspondence',
    subject={'kind': 'heartbeat', 'id': '678'}, status='answered',
    summary=(
        'Additive note to the follow-up Codex recorded for this heartbeat on 2026-10-04, whose date correction reads '
        '"the Stone retirement was session 914 on 2026-10-04". That is the Mac seat\'s retirement (commit 3af4a3c40); '
        'on the Mac line the axiom was still open at session 913 (68b72f3cb, 2026-10-03). On the Linux seat\'s line, '
        'which the Mac line\'s history did not contain, the same axiom had been retired on 2026-09-29 (b17079352). The '
        'merged tree keeps both proofs: the theorem\'s body is the 2026-09-29 proof, and the Mac construction stands '
        'beside it in section StoneNativeBorelMac. The publication check in the earlier follow-up is not affected, and '
        'the heartbeat text is unchanged.'),
    evidence=[STONE, MR]))

# 05-07 and a1-a6 -- the leaked test events -----------------------------------
EVID = [
    {'label': 'Local activity-log lines of the incident',
     'path': 'META/s913-mac-merge/understand2/X1a/incident/main-activity-log-lines.txt'},
    MR,
    {'label': 'The regression test whose payload this is', 'path': 'tests/test-emission-identity.py'},
]
CAUSE = ('On 2026-10-04 local time a verification agent of the two-seat merge (Claude Fable, Linux seat) ran that test twice, '
         'thirteen seconds apart, with its temporary directory inside a git worktree of the repository. There the test\'s copy of scripts/emit.sh resolved the main checkout through git\'s '
         'common directory, so {the_payloads} queued in that checkout and sent by its next real emit. ')
ID913 = ('The id 913 was read from the Linux checkout\'s .session-number, that seat\'s working label at the time; '
         '{they} to neither the Mac seat\'s session 913 nor the Linux seat\'s work. ')
WHO_PL = {
    '913': 'The agent name "codex" on some of them is a parameter of the test; Codex did not emit them. '
           + ID913.format(they='the events belong'),
    '916': 'They carry no agent name; no agent of session 916 emitted them. ',
    '917': 'The agent name "claude-fable" and the investigation "review" on them are parameters of the test, not an '
           'observation by this seat. ',
}
for n, sid in zip(('05', '06', '07'), ('913', '916', '917')):
    s = (f'Correction. The note events with target "observed" and message "This is an actual test observation" under '
         f'session id {sid}, timestamped 2026-10-05T00:03:50Z to 00:04:03Z, are payloads of the regression test '
         f'tests/test-emission-identity.py. They record no observation and no work in session {sid}. ' + WHO_PL[sid]
         + CAUSE.format(the_payloads='the payloads were')
         + 'The local log shows eight payloads queued and then sent in one flush; the payload copies kept beside it carry '
           'session id 913 four times, 916 twice and 917 twice, and each session id has its own follow-up. The original '
           'events were not deleted by this merge: six of the eight were in the public feed when it was read back on '
           '2026-10-04 (merge record), none is in this repository\'s JOURNAL/events archive, and copies of the '
           'eight payloads are kept under META/s913-mac-merge/understand2/X1a/incident/main-JOURNAL-events/. '
           'Removing them from the public event store is the owner\'s decision.')
    write(f'{n}-test-events-{sid}-correction-followup.input.json', base(
        'followup', f'test-events-{sid}-correction-followup-s917', investigation_id=INV,
        subject={'kind': 'event', 'session_id': sid, 'target': 'observed', 'type': 'note'},
        status='revised', summary=s, evidence=EVID))

# The six event ids of the orchestrator's public read-back (checks/live-events-readback.tsv;
# NOT measured by this unit: no network). Each id is also a payload copy in the incident dir.
PUBLIC = [('913', '1322ae56-9795-4462-91d4-c04921c7f65d', '2026-10-05T00:03:50.254449Z', 'codex'),
          ('913', 'd6770282-f02e-41a0-89a5-71b749d42fcf', '2026-10-05T00:04:03.543082Z', 'codex'),
          ('913', '741d4168-0c13-4809-a2c9-2f9b6bfa52ef', '2026-10-05T00:04:03.646859Z', None),
          ('916', 'e58b176e-6fcf-415e-ba0f-48acfc5fcc8e', '2026-10-05T00:04:03.466907Z', None),
          ('917', '702a69c6-b21c-4db3-a0e1-6db7c90cb9e0', '2026-10-05T00:03:50.099142Z', 'claude-fable'),
          ('917', '1a95ce16-0c29-461f-a05d-6731d9cd7804', '2026-10-05T00:04:03.391390Z', 'claude-fable')]
for i, (sid, eid, ts, agent) in enumerate(PUBLIC, 1):
    who = {'codex': 'The agent name "codex" on it is a parameter of the test; Codex did not emit it. ',
           'claude-fable': 'The agent name "claude-fable" and the investigation "review" on it are parameters of the '
                           'test, not an observation by this seat. ',
           None: 'It carries no agent name; no agent of session ' + sid + ' emitted it. '}[agent]
    if sid == '913':
        who += ID913.format(they='the event belongs')
    s = (f'Correction. This note event (session id {sid}, target "observed", message "This is an actual test '
         f'observation", timestamp {ts}) is a payload of the regression test tests/test-emission-identity.py. It records '
         f'no observation and no work in session {sid}. ' + who + CAUSE.format(the_payloads='the payload was')
         + 'Seven more payloads of the two runs were queued with it. The original event was not deleted by this '
           'merge: it was in the public feed when the feed was read back on 2026-10-04 (merge record), it is not in '
           'this repository\'s JOURNAL/events archive, and a copy of its payload is kept under '
           'META/s913-mac-merge/understand2/X1a/incident/main-JOURNAL-events/. Removing it from the public event '
           'store is the owner\'s decision.')
    write(f'alt-event-by-id/a{i}-test-event-{sid}-{eid[:8]}-correction-followup.input.json', base(
        'followup', f'test-event-{eid[:8]}-correction-followup-s917', investigation_id=INV,
        subject={'kind': 'event', 'id': eid}, status='revised', summary=s, evidence=EVID))

# o1 -- spectral support (optional) -------------------------------------------
write('optional/o1-spectral-support-two-proofs-followup.input.json', base(
    'followup', 'spectral-support-two-proofs-followup-s917', investigation_id=INV,
    subject={'kind': 'investigation', 'id': INV}, status='answered',
    summary=(
        'A second result both seats proved, each without the other line\'s commits, after session 912: the retirement of the spectral-support '
        'axiom mathlib_debt_spectralMeasure_vanishes_off_spectrum to a theorem of the same name and statement. The Mac '
        'seat was first by commit date (32aa06acd, 2026-09-27); the Linux seat followed on 2026-09-29 (460a785f1), '
        'before it had fetched the Mac line\'s commit. In the merged tree the theorem\'s body is the Linux proof through '
        'BorelGradeUnbounded.lean section 10, and the Mac proof is kept as the module BorelSpectralSupport.lean under '
        'its own names. Limits: source reading and commit dates only; build and replay receipts for the merged tree '
        'are separate.'),
    evidence=[
        {'label': 'Merged theorem and its two-proof note', 'path': 'PhysProof/Targets/ItFromBitBridge.lean'},
        {'label': 'The Mac seat\'s proof, kept as a module',
         'path': 'PhysProof/Analysis/UnboundedOperator/BorelSpectralSupport.lean'},
        {'label': 'The Linux seat\'s proof, section 10',
         'path': 'PhysProof/Analysis/UnboundedOperator/BorelGradeUnbounded.lean'},
        MR]))

# 08 -- PROPOSED by R3-verify: the claim on number 917 as an open decision ------
# An open decision is printed in every briefing on both seats (scripts/extract-carryforward.py,
# pending_decisions); a follow-up is not. Submit only if the orchestrator adopts it.
write('proposed/08-session-917-allocation-decision.input.json', base(
    'decision', 'session-917-allocation-s917', investigation_id=INV,
    decision_id='session-917-allocation', status='open',
    text=(
        'Session number 917 is taken by the Linux seat\'s open session (its work labelled s913; numbering map in '
        'investigation two-seat-merge-2026-10-05). Nothing mechanical holds the number: scripts/start-session.sh '
        'allocates the highest JOURNAL/session-N.md plus one, which is 917 on either seat until '
        'JOURNAL/session-917.md is committed. Until a follow-up to this decision records that session 917 is closed, '
        'a session started on another seat from the merged tree would also be numbered 917. Should the other seat '
        'wait for that close-out, or take 918 by hand?'),
    falsifier=('A journal, capsule or heartbeat for session 917 written by a seat other than the Linux seat before '
               'the Linux seat closes its session 917.'),
    evidence=[MR, {'label': 'The allocator (lines 64-74)', 'path': 'scripts/start-session.sh'}]))
