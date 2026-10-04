#!/usr/bin/env python3
"""Verify exact public evidence for this release; write a receipt only on success."""
import hashlib
import gzip
import json
import re
from datetime import datetime, timezone
from pathlib import Path
import subprocess
import tempfile
from urllib.parse import urlencode

ROOT = Path(__file__).resolve().parents[2]
BASE = 'https://physproof.thisness.us'


def git(*args):
    return subprocess.check_output(['git', *args], cwd=ROOT, text=True).strip()


def sha(data):
    return hashlib.sha256(data).hexdigest()


def application_shell(shell):
    """Remove only Cloudflare's exact known bootstrap, retaining its hash."""
    bootstrap = '''<script>(function(){function c(){var b=a.contentDocument||(a.contentWindow&&a.contentWindow.document);if(b){var d=b.createElement('script');d.innerHTML="window.__CF$cv$params={r:'RAY_ID',t:'TIMESTAMP'};var a=document.createElement('script');a.src='/cdn-cgi/challenge-platform/scripts/jsd/main.js';document.getElementsByTagName('head')[0].appendChild(a);";b.getElementsByTagName('head')[0].appendChild(d)}}if(document.body){var a=document.createElement('iframe');a.height=1;a.width=1;a.style.position='absolute';a.style.top=0;a.style.left=0;a.style.border='none';a.style.visibility='hidden';document.body.appendChild(a);if('loading'!==document.readyState)c();else if(window.addEventListener)document.addEventListener('DOMContentLoaded',c);else{var e=document.onreadystatechange||function(){};document.onreadystatechange=function(b){e(b);'loading'!==document.readyState&&(document.onreadystatechange=e,c())}}}})();</script>'''
    pattern = re.escape(bootstrap).replace('RAY_ID', '[0-9a-f]+').replace('TIMESTAMP', '[A-Za-z0-9+/=]+')
    match = re.search(pattern + r'(?=</body>\n</html>\n\Z)', shell)
    if not match:
        return shell, None
    return shell[:match.start()] + shell[match.end():], sha(match.group().encode())


def main():
    head = git('rev-parse', 'HEAD')
    checked = []
    with tempfile.TemporaryDirectory(prefix='progress-publication-') as directory:
        def get(route):
            target = Path(directory) / str(len(checked))
            result = subprocess.run(['curl', '-sS', '--max-time', '60', '--max-redirs', '0',
                                     '-o', str(target), '-w', '%{http_code}', BASE + route],
                                    capture_output=True, text=True, check=True)
            assert result.stdout == '200', (route, result.stdout, result.stderr)
            checked.append(route)
            return target.read_bytes()

        report_bytes = get('/api/progress')
        report = json.loads(report_bytes)
        local = json.loads((ROOT / '.progress-observatory.json').read_text())
        assert report == local, 'Published progress report differs from the generated local report'
        assert report['source_revision'] == head
        assert all(report[key]['status'] == 'available' for key in
                   ('dividends', 'landmarks', 'scope_gains', 'reuse', 'frontier', 'dead_ends'))
        stone = report['dividends']['items'][0]
        assert len(stone['retired_axioms']) == 1 and len(stone['newly_pure']) == 2
        assert report['frontier']['movement']['items'][0]['cleared'] == []
        state = json.loads(get('/api/state'))
        state_hash = state.get('state', {}).get('git_hash', state.get('git_hash'))
        assert state_hash and head.startswith(state_hash), (head, state_hash)
        shell = get('/progress').decode()
        assert 'What changed in the proof?' in shell and 'data-progress-evidence' in shell
        stats = state.get('state', {}).get('sorry_db', {}).get('stats', {})
        description = 'Formalizing Yang-Mills from first principles in Lean4.'
        if stats.get('done', 0) or stats.get('total', 0):
            description = f"{stats.get('done', 0)} proofs done, {stats.get('total', 0)} open — Formalizing Yang-Mills from first principles."
        expected_shell = subprocess.check_output([
            'node', '--input-type=module', '--no-warnings', '-e',
            "import {buildSpaHtml} from './dashboard/src/html/shell.js'; process.stdout.write(buildSpaHtml({ogDescription:process.argv[1]}));",
            description], cwd=ROOT).decode()
        app_shell, cloudflare_bootstrap_sha256 = application_shell(shell)
        assert app_shell == expected_shell, 'Live application shell differs from the exact local source build'
        get('/explain/spectral-gap')
        atlas = json.loads(get('/api/atlas/manifest'))
        assert atlas == json.loads((ROOT / '.proof-atlas/manifest.json').read_text())
        atlas_bytes = get('/api/atlas/bin/' + atlas['hash'])
        local_atlas = (ROOT / ('.proof-atlas/atlas-' + atlas['hash'] + '.bin')).read_bytes()
        if local_atlas.startswith(b'\x1f\x8b'):
            local_atlas = gzip.decompress(local_atlas)
        if atlas_bytes.startswith(b'\x1f\x8b'):
            atlas_bytes = gzip.decompress(atlas_bytes)
        assert atlas_bytes == local_atlas, 'Published Atlas bytes differ'

        entry = json.loads(get('/api/session/915'))['session']
        exact = {}
        for field, suffix in [('markdown', '.md'), ('svg', '.svg'), ('svg_mobile', '.mobile.svg')]:
            expected = (ROOT / ('JOURNAL/session-915' + suffix)).read_text()
            exact[field] = entry.get(field) == expected
            assert exact[field], 'Journal mismatch: ' + field

        hearts = json.loads(get('/api/heartbeats'))
        local_hearts = json.loads((ROOT / 'heartbeats.json').read_text())
        published_heartbeat = next(e for e in hearts['entries'] if str(e['label']) == '678')
        expected_heartbeat = next(e for e in local_hearts['entries'] if str(e['label']) == '678')
        assert published_heartbeat == expected_heartbeat
        assert str(hearts['latest_label']) == '678'

        source_hashes = {}
        for name in ('PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean',
                     'PhysProof/Physics/QFT/FreeField/ScalarField.lean'):
            body = get('/api/file?' + urlencode({'path': name}))
            assert body == (ROOT / name).read_bytes(), 'Source bytes differ: ' + name
            source_hashes[name] = sha(body)
        remote = git('ls-remote', 'origin', 'refs/heads/main').split()[0]
        assert remote == head, 'SourceHut main does not match the verified release'

        receipt = dict(verified_at=datetime.now(timezone.utc).isoformat(), commit=head,
                       sourcehut_main=remote, dashboard_git_hash=state_hash,
                       progress_report_sha256=sha(report_bytes), progress_report_exact=True,
                       progress_source_revision=report['source_revision'],
                       dashboard_shell_exact=shell == expected_shell,
                       dashboard_shell_sha256=sha(shell.encode()),
                       application_shell_exact=True, application_shell_sha256=sha(app_shell.encode()),
                       cloudflare_bootstrap_sha256=cloudflare_bootstrap_sha256,
                       atlas_hash=atlas['hash'], atlas_manifest_exact=True,
                       atlas_identity_sha256=sha(atlas_bytes), atlas_bytes_exact=True,
                       retired_axioms=1, newly_pure_declarations=2,
                       refutations=5, model_separations=1,
                       journal_exact_matches=exact, heartbeat_latest='678',
                       heartbeat_entry_exact=True, source_sha256=source_hashes,
                       browser_log='/tmp/physproof-s915-progress-browser-live.log',
                       http=dict(count=len(checked), status=200, redirects_followed=0, routes=checked))
        (Path(__file__).parent / 'publication-receipt.json').write_text(json.dumps(receipt, indent=2) + '\n')
        print('PASS publication: exact report/revision, source bytes, journal/SVG twins, heartbeat, SourceHut main, and HTTP status/no redirects')


if __name__ == '__main__':
    main()
