#!/usr/bin/env python3
"""Verify later record publication without claiming a new application release."""
import json
import runpy
import subprocess
import tempfile
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
DIRECTORY = Path(__file__).parent
BASE = 'https://physproof.thisness.us'
helpers = runpy.run_path(str(DIRECTORY / 'verify-publication.py'))
sha = helpers['sha']
application_shell = helpers['application_shell']
git = helpers['git']


def main():
    head = git('rev-parse', 'HEAD')
    release = json.loads((DIRECTORY / 'publication-receipt.json').read_text())
    checked = []
    with tempfile.TemporaryDirectory(prefix='continuity-state-sync-') as directory:
        def get(route):
            target = Path(directory) / str(len(checked))
            response = subprocess.run(['curl', '-sS', '--max-time', '45', '--max-redirs', '0',
                '-o', str(target), '-w', '%{http_code}', BASE + route],
                capture_output=True, text=True, check=True)
            assert response.stdout == '200', (route, response.stdout, response.stderr)
            checked.append(route)
            return target.read_bytes()

        raw = get('/api/session-continuity')
        report = json.loads(raw)
        assert report == json.loads((ROOT / '.session-continuity.json').read_text())
        assert report['source_revision'] == head
        for identity in ('heartbeat-679-publication-followup-s916',
                         'session-continuity-publication-followup-s916'):
            record = next(r for r in report['followups'] if r['id'] == identity)
            assert record['status'] == 'verified' and record['evidence_valid']
            assert not record['conflict']
            assert any(e.get('path') == 'META/session-continuity-2026-10-04/publication-receipt.json'
                       for e in record['evidence'])
        assert not report['warnings'], report['warnings']
        state = json.loads(get('/api/state'))
        state_hash = state.get('state', state).get('git_hash')
        assert state_hash and head.startswith(state_hash), (head, state_hash)
        shell, cloudflare_hash = application_shell(get('/live?session=916').decode())
        assert sha(shell.encode()) == release['application_shell_sha256']
        entry = json.loads(get('/api/session/916'))['session']
        for field, suffix in [('markdown', '.md'), ('svg', '.svg'), ('svg_mobile', '.mobile.svg')]:
            assert entry[field] == (ROOT / ('JOURNAL/session-916' + suffix)).read_text()
        hearts = json.loads(get('/api/heartbeats'))
        local_hearts = json.loads((ROOT / 'heartbeats.json').read_text())
        assert next(e for e in hearts['entries'] if str(e['label']) == '679') == next(
            e for e in local_hearts['entries'] if str(e['label']) == '679')
        assert git('ls-remote', 'origin', 'refs/heads/main').split()[0] == head
        receipt = dict(verified_at=datetime.now(timezone.utc).isoformat(),
            state_source_revision=head, sourcehut_main=head,
            published_application_revision=release['commit'], application_shell_unchanged=True,
            application_shell_sha256=sha(shell.encode()), cloudflare_bootstrap_sha256=cloudflare_hash,
            continuity_report_exact=True, continuity_report_sha256=sha(raw),
            followups_verified=['heartbeat-679-publication-followup-s916',
                                'session-continuity-publication-followup-s916'],
            journal_and_artworks_exact=True, heartbeat_679_exact=True,
            http=dict(count=len(checked), status=200, redirects_followed=0, routes=checked))
        (DIRECTORY / 'state-sync-receipt.json').write_text(json.dumps(receipt, indent=2) + '\n')
        print('PASS state sync: exact report/revision, evidence-backed followups, unchanged application, journal/artworks, heartbeat and SourceHut main')


if __name__ == '__main__':
    main()
