"""Authored vocabulary for the newly introduced coordination manual."""
import hashlib
import importlib.util
import json
from pathlib import Path
import subprocess

ROOT = Path(__file__).resolve().parents[3]
OUT = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location('coverage', ROOT / 'scripts/check-glossary-coverage.py')
cov = importlib.util.module_from_spec(spec)
spec.loader.exec_module(cov)
source = ROOT / 'dashboard/src/data/glossary-entries.json'
entries = json.loads(source.read_text())
category = next(e['category'] for e in entries if e['category']['id'] == 'sec-ops')
revision = subprocess.check_output(['git', 'rev-parse', 'HEAD'], cwd=ROOT, text=True).strip()
paths = ['docs/COORDINATION.md', 'scripts/coordination.py']

rows = [
    ('coordination-integrator', 'Project integrator', ['integrator', 'integration owner', 'publisher'],
     ['project integrator', 'named integrator', 'assigned integrator', 'designated integrator'],
     'The project integrator is the explicitly assigned seat responsible for combining reviewed worker submissions, maintaining the canonical checkout and shared records, and publishing the verified main branch.',
     'A worker’s task authorization does not by itself transfer this role. A running process or a role environment variable is not proof of assignment. Integration, successful checks, branch publication and public readback are distinct outcomes.',
     'An editor can assemble independently reviewed chapters into one edition. Accepting a chapter does not certify that the printed edition is correct; assembly and final verification still matter.',
     'Roles and scope; Integrator dispositions',
     'The manual assigns canonical ownership explicitly. The implementation records role/authorization assertions for cooperative review, not authenticated user approval or a universal lifecycle lease.'),
    ('path-claim', 'Path claim', ['ownership claim', 'shared claim', 'file reservation'],
     ['path claim', 'path claims', 'shared registry claim', 'shared registry claims'],
     'A path claim reserves specified repository files or directories for one task owner and worktree in the shared coordination registry. Overlapping scopes are rejected, including reservations whose heartbeat has expired.',
     'This is cooperative coordination among worktrees sharing one Git common directory. Its token fences registry updates, not arbitrary file writes. It is not a lock across separate clones or machines, and expiration grants no takeover or deletion permission.',
     'A sign-out ledger identifies who is working on a shared drawing. An overdue entry prompts contact with the owner; it does not mean the drawing may be discarded.',
     'Shared registry; claim, owned and operation methods',
     'Claim creation checks literal paths, overlap, current HEAD and ownership. Expired reservations continue to block; the token is not a filesystem capability.'),
    ('verified-handoff', 'Verified worktree handoff', ['handoff', 'ownership transfer'],
     ['worktree handoff', 'verified handoff'],
     'A verified worktree handoff transfers an owned task to another prepared worktree at the exact committed source tip, with the remaining work and evidence recorded. The project requires that source tip to be reachable on the origin remote before transfer.',
     'The registry checks local remote-tracking references, clean owned scopes and matching source/destination commits, then rotates the owner token. A fresh remote check is separate. This transfers ownership; it does not establish recipient acknowledgement, mathematical correctness, a main-branch merge or deployment.',
     'Passing a labeled laboratory notebook preserves which experiment and unfinished step the next researcher receives. The transfer itself neither repeats the experiment nor confirms the result.',
     'Owner handoff procedure; operation handoff branch',
     'The implementation checks exact committed tips and local origin reachability, and requires a named handoff branch; documentation explicitly distinguishes remote freshness and recipient acceptance.')]

for id, title, aliases, terms, definition, scope, analogy, sections, findings in rows:
    assert not any(e['id'] == id for e in entries), id
    body = ('<p class="entry-definition">' + definition + '</p>\n<p class="entry-scope">' + scope + '</p>\n'
        '<!--P:' + id + '--><details><summary>Intuition and limits</summary><div class="plain"><p class="plain-text">' + analogy + '</p></div></details><!--/P-->\n'
        '<p>Sources: <code>docs/COORDINATION.md</code> and <code>scripts/coordination.py</code>.</p>')
    e = {'id': id, 'title': title, 'category': category, 'aliases': aliases, 'match_terms': terms, 'html': body,
         'review': {'date': '2026-10-11', 'source_revision': revision, 'source': paths[0], 'sources': paths[1:],
                    'scope': 'Direct manual and implementation comparison; this does not certify every running harness or remote host.'},
         'editorial_review': {'date': '2026-10-11', 'scope': 'Definition, operational limits, example fidelity and precise matching forms.'},
         'source_references': paths}
    snapshots = [{'path': p, 'sha256': hashlib.sha256((ROOT / p).read_bytes()).hexdigest()} for p in paths]
    receipt = {'id': id, 'entry': e, 'evidence': {'disposition': 'new-source-reviewed-concept', 'findings': findings,
        'sources': [{'path_or_url': s['path'], 'sha256_if_local': s['sha256'], 'revision_or_access_date': 'Git revision ' + revision,
                     'lines_or_sections': sections, 'supports': findings} for s in snapshots]}}
    path = OUT / 'entries' / (id + '.json')
    path.write_text(json.dumps(receipt, indent=2, ensure_ascii=False) + '\n')
    e['review'].update(schema_version=2, content_sha256=cov.entry_fingerprint(e), source_snapshots=snapshots,
        receipt={'path': path.relative_to(ROOT).as_posix(), 'sha256': hashlib.sha256(path.read_bytes()).hexdigest()})
    entries.append(e)
source.write_text(json.dumps(entries, indent=2, ensure_ascii=False) + '\n')
mapping_path = ROOT / 'dashboard/src/data/glossary-coverage.json'
mapping = json.loads(mapping_path.read_text())
mapping['documents']['docs/COORDINATION.md'] = {
    'terms': ['coordination-integrator', 'path-claim', 'verified-handoff', 'worktree-isolation', 'source-revision', 'provenance', 'session-capsule'],
    'scope': 'Explicit worker/integrator ownership, same-host path reservations, exact-tip handoffs, attributed source evidence and separate integration/publication states. Claims do not provide a distributed lock or authenticate role assertions.'}
mapping_path.write_text(json.dumps(mapping, indent=2, ensure_ascii=False) + '\n')
print('Added three coordination concepts and the new manual mapping.')
