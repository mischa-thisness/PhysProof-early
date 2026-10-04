#!/usr/bin/env python3
"""Exact release checks; write a receipt only after every comparison passes."""
import json
import runpy
import subprocess
import tempfile
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
BASE = 'https://physproof.thisness.us'
prior = runpy.run_path(str(ROOT / 'META/dashboard-progress-2026-10-04/verify-publication.py'))
sha = prior['sha']
application_shell = prior['application_shell']


def git(*args):
    return subprocess.check_output(['git', *args], cwd=ROOT, text=True).strip()


def main():
    head = git('rev-parse', 'HEAD')
    checked = []
    with tempfile.TemporaryDirectory(prefix='continuity-publication-') as directory:
        def get(route):
            target = Path(directory) / str(len(checked))
            result = subprocess.run(['curl', '-sS', '--max-time', '45', '--max-redirs', '0',
                                     '-o', str(target), '-w', '%{http_code}', BASE + route],
                                    capture_output=True, text=True, check=True)
            assert result.stdout == '200', (route, result.stdout, result.stderr)
            checked.append(route)
            return target.read_bytes()

        raw = get('/api/session-continuity')
        report = json.loads(raw)
        local = json.loads((ROOT / '.session-continuity.json').read_text())
        assert report == local, 'Continuity report differs from the complete local report'
        assert report['source_revision'] == head, 'Report does not bind this release revision'
        assert set(('913', '914', '915', '916')).issubset(report['sessions'])
        assert not report['sessions']['916']['conflict']
        assert report['sessions']['916']['evidence_valid']
        assert any(r['id'] == 'heartbeat-678-publication-followup-s916' for r in report['followups'])
        assert any(r['id'] == 's915-journal-warning-followup-s916' for r in report['followups'])
        archived = [e for e in report.get('events', []) if e.get('session_id') == '916']
        assert archived and all(e.get('event_id') for e in archived), 'Session events were not archived'

        state = json.loads(get('/api/state'))
        inner = state.get('state', state)
        state_hash = inner.get('git_hash')
        assert state_hash and head.startswith(state_hash), (head, state_hash)
        stats = inner.get('sorry_db', {}).get('stats', {})
        description = 'Formalizing Yang-Mills from first principles in Lean4.'
        if stats.get('done', 0) or stats.get('total', 0):
            description = f"{stats.get('done', 0)} proofs done, {stats.get('total', 0)} open — Formalizing Yang-Mills from first principles."
        shell = get('/live?session=916').decode()
        expected = subprocess.check_output(['node', '--input-type=module', '--no-warnings', '-e',
            "import {buildSpaHtml} from './dashboard/src/html/shell.js'; process.stdout.write(buildSpaHtml({ogDescription:process.argv[1]}));",
            description], cwd=ROOT).decode()
        app_shell, cloudflare_hash = application_shell(shell)
        assert app_shell == expected, 'Application HTML differs from exact local source build'

        entry = json.loads(get('/api/session/916'))['session']
        exact = {}
        for field, suffix in [('markdown', '.md'), ('svg', '.svg'), ('svg_mobile', '.mobile.svg')]:
            exact[field] = entry.get(field) == (ROOT / ('JOURNAL/session-916' + suffix)).read_text()
            assert exact[field], 'Journal mismatch: ' + field
        hearts = json.loads(get('/api/heartbeats'))
        local_hearts = json.loads((ROOT / 'heartbeats.json').read_text())
        live_heartbeat = next(e for e in hearts['entries'] if str(e['label']) == '679')
        local_heartbeat = next(e for e in local_hearts['entries'] if str(e['label']) == '679')
        assert live_heartbeat == local_heartbeat, 'Heartbeat 679 differs'
        assert git('ls-remote', 'origin', 'refs/heads/main').split()[0] == head
        instructions = {path: sha((ROOT / path).read_bytes()) for path in
                        ('AGENTS.md', 'CLAUDE.md', 'DIRECTIVES.md', 'docs/SESSION-CONTINUITY.md')}
        receipt = dict(verified_at=datetime.now(timezone.utc).isoformat(), commit=head,
                       sourcehut_main=head, dashboard_git_hash=state_hash,
                       continuity_report_exact=True, continuity_source_revision=report['source_revision'],
                       continuity_report_sha256=sha(raw), archived_session_events=len(archived),
                       application_shell_exact=True, application_shell_sha256=sha(app_shell.encode()),
                       cloudflare_bootstrap_sha256=cloudflare_hash,
                       journal_exact_matches=exact, heartbeat_label='679', heartbeat_entry_exact=True,
                       shared_instruction_sha256=instructions,
                       http=dict(count=len(checked), status=200, redirects_followed=0, routes=checked))
        (Path(__file__).parent / 'publication-receipt.json').write_text(json.dumps(receipt, indent=2) + '\n')
        print('PASS publication: exact continuity data/revision, application HTML, journal/artworks, heartbeat, and SourceHut main')


if __name__ == '__main__':
    main()
