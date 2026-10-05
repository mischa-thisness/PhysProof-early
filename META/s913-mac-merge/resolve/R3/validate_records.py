#!/usr/bin/env python3
"""Validate unit R3's record inputs with the Mac line's own tool, in fenced scratch trees.

For each scenario a fresh tree is exported from THEIRS2 (39e63df19) with `git archive`
into a directory OUTSIDE every git worktree (under the session scratchpad), the evidence
files the new records cite are placed at the same relative paths (copied from the merge
worktree where they exist, else a placeholder), and then, with GIT_CEILING_DIRECTORIES set
to the scratch tree's parent:

    python3 scripts/session-record.py add --file <input>      (once per record)
    python3 scripts/session-record.py check --session 916 / 917
    python3 scripts/build-session-continuity.py

Only those three Mac-line entry points are run (all three and scripts/_session_continuity.py
were read in full first: no network, no emit; the one subprocess is
`git -C ROOT rev-parse HEAD`, which the ceiling turns into source_revision "unknown").
Outputs are copied back into validation/ beside this script. Nothing is written to any checkout.
"""
import json
import os
import shutil
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
REPO = '/home/mischa/projects/PhysProof'
WORKTREE = Path('/home/mischa/projects/.physproof-merge-s913')
THEIRS2 = '39e63df19'
SCRATCH = Path('/tmp/claude-1000/-home-mischa-projects-PhysProof/56d83e35-9b1e-40dd-9338-9d018650731e/scratchpad/R3')
OUT = HERE / 'validation'
REC = HERE / 'records'
DEFAULT = sorted(REC.glob('0*.input.json'))
BYID = sorted((REC / 'alt-event-by-id').glob('*.input.json'))
OPT = sorted((REC / 'optional').glob('*.input.json'))
INCIDENT = WORKTREE / 'META/s913-mac-merge/understand2/X1a/incident/main-JOURNAL-events'


def run(cmd, cwd, env, **kw):
    return subprocess.run(cmd, cwd=cwd, env=env, capture_output=True, text=True, timeout=120, **kw)


def export(name, extra_evidence):
    tree = SCRATCH / name / 'tree'
    if tree.parent.exists():
        shutil.rmtree(tree.parent)
    tree.mkdir(parents=True)
    # no enclosing repository
    probe = subprocess.run(['git', '-C', str(tree), 'rev-parse', '--show-toplevel'], capture_output=True, text=True)
    assert probe.returncode != 0, 'scratch tree is inside a git worktree: ' + probe.stdout
    # evidence paths of the twelve existing records, so the baseline carries no missing_evidence noise
    paths = {'scripts/_session_continuity.py', 'scripts/session-record.py', 'scripts/build-session-continuity.py',
             'JOURNAL/continuity', 'JOURNAL/events'}
    ls = subprocess.check_output(['git', '-C', REPO, 'ls-tree', '-r', '--name-only', THEIRS2, 'JOURNAL/continuity']).decode().split()
    for f in ls:
        r = json.loads(subprocess.check_output(['git', '-C', REPO, 'show', f'{THEIRS2}:{f}']))
        paths |= {e['path'] for e in r.get('evidence', []) if 'path' in e}
    ar = subprocess.Popen(['git', '-C', REPO, 'archive', THEIRS2, *sorted(paths)], stdout=subprocess.PIPE)
    subprocess.check_call(['tar', '-x', '-C', str(tree)], stdin=ar.stdout)
    assert ar.wait() == 0
    placed = []
    for rel in sorted(extra_evidence):
        dst = tree / rel
        dst.parent.mkdir(parents=True, exist_ok=True)
        src = WORKTREE / rel
        if src.is_file():
            shutil.copy2(src, dst); placed.append((rel, 'copy of the merge-worktree file'))
        else:
            dst.write_text('placeholder for validation only\n'); placed.append((rel, 'PLACEHOLDER (absent in worktree)'))
    return tree, placed


def scenario(name, inputs, with_incident_events=False, strip_ids=False):
    cited = set()
    for p in inputs:
        cited |= {e['path'] for e in json.loads(p.read_text())['evidence'] if 'path' in e}
    tree, placed = export(name, cited)
    env = {k: v for k, v in os.environ.items() if not k.startswith('PHYSPROOF_')}
    env['GIT_CEILING_DIRECTORIES'] = str(tree.parent)
    log = [f'# scenario {name}', f'# scratch tree: {tree}', f'# GIT_CEILING_DIRECTORIES={tree.parent}',
           '# evidence placed: ' + '; '.join(f'{a} [{b}]' for a, b in placed)]
    if with_incident_events:
        for p in sorted(INCIDENT.glob('*/*.json')):
            d = tree / 'JOURNAL/events' / p.parent.name
            d.mkdir(parents=True, exist_ok=True); shutil.copy2(p, d / p.name)
        log.append('# CONTROL: the eight incident payload copies were placed in the scratch JOURNAL/events/ (they are NOT in the merge tree)')
    base = run([sys.executable, 'scripts/build-session-continuity.py', '--output', str(tree.parent / 'before.json')], tree, env)
    log.append('$ build-session-continuity.py (before adds)\n' + base.stdout + base.stderr)
    ok = True
    stage = tree.parent / 'inputs'; stage.mkdir()
    for p in inputs:
        rec = json.loads(p.read_text())
        if strip_ids:
            rec.pop('id', None)
        f = stage / p.name; f.write_text(json.dumps(rec, ensure_ascii=False, indent=2) + '\n')
        r = run([sys.executable, 'scripts/session-record.py', 'add', '--file', str(f)], tree, env)
        ok &= r.returncode == 0
        log.append(f'$ session-record.py add --file {p.relative_to(REC)}   -> exit {r.returncode}\n' + (r.stdout + r.stderr).replace(str(tree) + '/', ''))
    for sid in ('916', '917'):
        r = run([sys.executable, 'scripts/session-record.py', 'check', '--session', sid], tree, env)
        log.append(f'$ session-record.py check --session {sid}   -> exit {r.returncode}\n' + r.stdout + r.stderr)
    r = run([sys.executable, 'scripts/build-session-continuity.py'], tree, env)
    log.append('$ build-session-continuity.py (after adds)   -> exit %d\n' % r.returncode + r.stdout + r.stderr)
    rep = json.loads((tree / '.session-continuity.json').read_text())
    before = json.loads((tree.parent / 'before.json').read_text())
    def counts(x):
        return dict(sessions=sorted(x['sessions']), investigations=len(x['investigations']), followups=len(x['followups']),
                    decisions=len(x['decisions']), events=len(x['events']), events_omitted=x['events_omitted'],
                    warnings=[(w['code'], w.get('record_ids')) for w in x['warnings']], source_revision=x['source_revision'])
    log.append('before: ' + json.dumps(counts(before), ensure_ascii=False))
    log.append('after:  ' + json.dumps(counts(rep), ensure_ascii=False))
    new_ids = {f['id'] for f in rep['followups']} - {f['id'] for f in before['followups']}
    for f in rep['followups']:
        if f['id'] in new_ids:
            log.append(f"  followup {f['id']}: recorded_at={f['recorded_at']} status={f['status']} match_status={f['match_status']} "
                       f"conflict={f['conflict']} evidence_valid={f['evidence_valid']} matched={f['matched_event_ids'] or f['matched_record_ids']}")
    for i in rep['investigations']:
        log.append(f"  investigation {i['investigation_id']} ({i['id']}): status={i['status']} effective_status={i['effective_status']} "
                   f"conflict={i['conflict']} followup_ids={i['followup_ids']}")
    stored = sorted(p.name for p in (tree / 'JOURNAL/continuity').glob('*.json'))
    log.append(f'stored record files: {len(stored)}')
    # the twelve Mac records are untouched by the adds
    changed = []
    for f in ls_mac():
        blob = subprocess.check_output(['git', '-C', REPO, 'show', f'{THEIRS2}:{f}'])
        if (tree / f).read_bytes() != blob:
            changed.append(f)
    log.append(f'Mac records changed by the adds: {changed or "none (12 of 12 byte-identical to THEIRS2)"}')
    log.append(f'ALL ADDS EXIT 0: {ok}')
    OUT.mkdir(exist_ok=True)
    (OUT / f'{name}.out').write_text('\n'.join(log) + '\n')
    shutil.copy2(tree / '.session-continuity.json', OUT / f'{name}.session-continuity.json')
    d = OUT / f'{name}.stored-records'
    if d.exists():
        shutil.rmtree(d)
    d.mkdir()
    for p in (tree / 'JOURNAL/continuity').glob('*.json'):
        if p.name not in {Path(x).name for x in ls_mac()}:
            shutil.copy2(p, d / p.name)
    print(f'{name}: adds ok={ok}  after={json.dumps(counts(rep), ensure_ascii=False)}')
    return tree, env, ok


def ls_mac():
    return subprocess.check_output(['git', '-C', REPO, 'ls-tree', '-r', '--name-only', THEIRS2, 'JOURNAL/continuity']).decode().split()


def negative_controls(tree, env):
    """The validator can fail: duplicate id, missing evidence, backdating attempt is accepted-as-given
    (so inputs must not carry recorded_at), affirmative without evidence."""
    log = ['# negative controls, run in the scenario-A scratch tree after its adds']
    stage = tree.parent / 'neg'; stage.mkdir()
    first = json.loads(DEFAULT[0].read_text())
    cases = {
        'duplicate-id (create-only)': first,
        'missing-evidence': dict(first, id='neg-missing-evidence', evidence=[{'label': 'x', 'path': 'META/does-not-exist.md'}]),
        'affirmative-followup-without-evidence': dict(json.loads(DEFAULT[1].read_text()), id='neg-no-evidence', evidence=[]),
        'hidden-evidence-path': dict(first, id='neg-hidden', evidence=[{'label': 'x', 'path': '.session-number'}]),
        'unknown-field': dict(first, id='neg-field', note='x'),
    }
    allfail = True
    for name, rec in cases.items():
        f = stage / (name.split()[0] + '.json'); f.write_text(json.dumps(rec))
        r = run([sys.executable, 'scripts/session-record.py', 'add', '--file', str(f)], tree, env)
        allfail &= r.returncode != 0
        log.append(f'{name}: exit {r.returncode}  {(r.stdout + r.stderr).strip().replace(str(tree) + "/", "")}')
    log.append(f'ALL NEGATIVE CONTROLS REJECTED: {allfail}')
    (OUT / 'negative-controls.out').write_text('\n'.join(log) + '\n')
    print('negative controls all rejected:', allfail)
    return allfail


def main():
    assert len(DEFAULT) == 7 and len(BYID) == 6 and len(OPT) == 1, (len(DEFAULT), len(BYID), len(OPT))
    tree, env, a = scenario('A-default-01-07', DEFAULT)
    neg = negative_controls(tree, env)
    _, _, b = scenario('B-by-id-01-04+a1-a6', DEFAULT[:4] + BYID)
    _, _, c = scenario('C-default+optional', DEFAULT + OPT)
    _, _, d = scenario('D-default-no-ids', DEFAULT, strip_ids=True)
    _, _, e = scenario('E-control-selector-with-incident-events', DEFAULT, with_incident_events=True)
    _, _, f = scenario('F-control-by-id-with-incident-events', DEFAULT[:4] + BYID, with_incident_events=True)
    return 0 if all((a, b, c, d, e, f, neg)) else 1


if __name__ == '__main__':
    raise SystemExit(main())
