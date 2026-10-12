"""Session 951 raw artifacts plus narrowly verified Cloudflare HTML insertion; explicit root launch only."""
from pathlib import Path
import base64, concurrent.futures, datetime, importlib.util, json, re, subprocess
R = Path('/home/mischa/projects/PhysProof/.git/loop-start-receipts/20261012T060018Z')
TIP = 'a52010dfe106cd1dda8b562020b9b478793b167d'
BASE = 'https://physproof.thisness.us'
TRANSPORT_SHA = '2a38000c89dc09aae06e9122ced2af3a058192d70a6b533216cf06198a2900f6'
ARTIFACTS = R / 's951-public-byte-readback-v2-artifacts'

# This code runs only after explicit launch. Import the actual built bundle and
# invoke its fetch method with an empty Worker environment: neither KV nor a
# source HTML file is substituted for the compiled response.
NODE_RESPONSES = r"""
import { pathToFileURL } from 'node:url';
const { default: worker } = await import(pathToFileURL(process.argv[1]).href);
const responses = [];
for (const route of ['/glossary', '/glossary-tooltips.js']) {
  const response = await worker.fetch(new Request(process.argv[2] + route), {});
  if (response.status !== 200) throw new Error('Compiled route status: ' + route + ' ' + response.status);
  responses.push({route, status: response.status, content_type: response.headers.get('content-type'),
    body_base64: Buffer.from(await response.arrayBuffer()).toString('base64')});
}
process.stdout.write(JSON.stringify(responses));
"""

def main():
    spec = importlib.util.spec_from_file_location('glossary_publication_gate', R / 'watch-publication-951.py')
    gate = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(gate)  # Definitions only; no watcher is launched.
    gate.require(re.fullmatch(r'[0-9a-f]{40}', TIP) and TIP == gate.check_identity(), 'Readback fixed tip mismatch/pending')
    gate.require(not (R / 's951-public-byte-readback-v2.json').exists(), 'Existing byte receipt requires inspection before rerun')
    freshness_raw = (R / 's951-deploy-full-freshness.json').read_bytes()
    started, start_sha = gate.resume_start()
    d = gate.validate_freshness(freshness_raw, started)
    commit = d['head']
    canonical_sha = gate.check_shipped_source(commit)
    capture_raw = (R / 's951-publication-capture.json').read_bytes()
    capture = json.loads(capture_raw)
    gate.require(capture['session_id'] == 951 and capture['integration_tip'] == TIP and capture['source_commit'] == commit,
                 'Publication capture identity mismatch')
    gate.require(capture['freshness_sha256'] == gate.sha(freshness_raw) and capture['resume_start_sha256'] == start_sha
                 and capture['canonical_receipt_sha256'] == canonical_sha and capture['freshness_rows'] == 28,
                 'Publication capture binding mismatch')
    guard_sha = gate.prepublication_gate(started, d['generated'])
    sources = gate.glossary_bindings(commit)
    bundle = gate.bundle_binding()
    gate.require(capture['prepublication_gate_sha256'] == guard_sha and capture['strategy_sha256'] == gate.STRATEGY_SHA
                 and capture['glossary_source_hashes'] == sources and capture['compiled_bundle'] == bundle,
                 'Guard/source/compiled bundle changed since capture')
    excerpt = (R / 's951-loop-publication-result.log').read_bytes()
    gate.require(gate.sha(excerpt) == capture['publication_excerpt_sha256'] and b'-> Loop publish:' in excerpt
                 and '✓ deployed to live dashboard'.encode() in excerpt, 'Actual deployment acknowledgement missing')
    transport_path = R / 'verify-glossary-html-transport-951.py'
    gate.require(gate.sha(transport_path.read_bytes()) == TRANSPORT_SHA, 'Transport verifier source changed')
    tspec = importlib.util.spec_from_file_location('glossary_html_transport', transport_path)
    transport = importlib.util.module_from_spec(tspec); tspec.loader.exec_module(transport)
    ARTIFACTS.mkdir(exist_ok=False)
    compiled_raw = subprocess.check_output(['node', '--input-type=module', '-e', NODE_RESPONSES,
                         str(gate.ROOT / bundle['path']), BASE], cwd=gate.ROOT, timeout=60)
    compiled = json.loads(compiled_raw)
    gate.require(len(compiled) == 2 and {r['route'] for r in compiled} == {'/glossary', '/glossary-tooltips.js'},
                 'Compiled route inventory differs')
    gate.write_new(ARTIFACTS / 'compiled-responses.json', compiled_raw)
    def fetch(url, stem):
        header_path = ARTIFACTS / (stem + '.headers')
        body_path = ARTIFACTS / (stem + '.public')
        # This exclusive new directory belongs only to this readback attempt.
        result = subprocess.run(['curl', '-fSs', '--compressed', '--max-time', '45',
                   '-H', 'Cache-Control: no-cache', '-H', 'Pragma: no-cache',
                   '-D', str(header_path), '-o', str(body_path), '-w', '%{http_code}', url], capture_output=True)
        gate.write_new(ARTIFACTS / (stem + '.curl-stderr'), result.stderr)
        gate.require(result.returncode == 0 and result.stdout == b'200', 'Public response is not HTTP 200: ' + url)
        raw_headers = header_path.read_bytes()
        blocks = [x for x in re.split(rb'\r?\n\r?\n', raw_headers) if x.startswith(b'HTTP/')]
        gate.require(bool(blocks), 'HTTP response headers absent')
        lines = blocks[-1].decode('iso-8859-1').splitlines()
        gate.require(re.fullmatch(r'HTTP/[^ ]+ 200(?: .*|)', lines[0]) is not None, 'Final header status is not 200')
        headers = {}
        for line in lines[1:]:
            key, value = line.split(':',1); key = key.lower()
            gate.require(key not in headers, 'Duplicate response header: ' + key)
            headers[key] = value.strip()
        return body_path.read_bytes(), headers
    with concurrent.futures.ThreadPoolExecutor(max_workers=3) as pool:
        session_future = pool.submit(fetch, BASE + '/api/session/951', 'session-951')
        route_futures = {r['route']: pool.submit(fetch, BASE + r['route'], r['route'][1:]) for r in compiled}
        session = json.loads(session_future.result()[0])['session']
        rows = []
        for key, suffix in [('markdown', '.md'), ('svg', '.svg'), ('svg_mobile', '.mobile.svg')]:
            path = 'JOURNAL/session-951' + suffix
            public = session[key].encode()
            expected = gate.git('show', commit + ':' + path)
            gate.require(public == expected, 'Public journal artifact differs from shipped Git bytes: ' + path)
            gate.write_new(ARTIFACTS / ('session-951' + suffix + '.expected'), expected)
            gate.write_new(ARTIFACTS / ('session-951' + suffix + '.public'), public)
            rows.append({'kind': 'git_source', 'path': path, 'public_url': BASE + '/api/session/951',
                         'public_sha256': gate.sha(public), 'git_sha256': gate.sha(expected), 'raw_equal': True, 'verified': True})
        for response in compiled:
            expected = base64.b64decode(response['body_base64'], validate=True)
            public, headers = route_futures[response['route']].result()
            gate.require(response['status'] == 200, 'Compiled response status differs')
            stem = response['route'][1:]
            gate.write_new(ARTIFACTS / (stem + '.expected'), expected)
            gate.require(headers.get('content-type') == response['content_type'], 'Public content type differs')
            if response['route'] == '/glossary':
                match, normalized, insertion = transport.verify(expected, public, headers)
                gate.write_new(ARTIFACTS / (stem + '.normalized'), normalized)
                gate.write_new(ARTIFACTS / (stem + '.insertion'), insertion)
            else:
                gate.require(public == expected, 'Public JavaScript differs from compiled Worker')
                match = {'raw_equal':True, 'underlying_worker_body_equal':True, 'normalization_applied':False,
                         'transformation':'none', 'normalized_sha256':gate.sha(public), 'insertion_bytes':0}
            rows.append({'kind': 'compiled_worker_response', 'route': response['route'],
                         'public_url': BASE + response['route'], 'http_status': 200,
                         'public_sha256': gate.sha(public), 'compiled_response_sha256': gate.sha(expected),
                         'compiled_bytes': len(expected), 'public_bytes':len(public),
                         'compiled_content_type': response['content_type'], 'verified':True,
                         'comparison':match, 'raw_equal':match['raw_equal']})
    gate.check_identity()
    gate.require(gate.resume_start()[1] == start_sha, 'Resume binding changed during readback')
    gate.require((R / 's951-deploy-full-freshness.json').read_bytes() == freshness_raw
                 and (R / 's951-publication-capture.json').read_bytes() == capture_raw,
                 'Publication evidence changed during readback')
    gate.require(gate.prepublication_gate(started, d['generated']) == guard_sha
                 and gate.bundle_binding() == bundle, 'Guard or compiled bundle changed during readback')
    gate.require(gate.sha(transport_path.read_bytes()) == TRANSPORT_SHA, 'Transport verifier changed during readback')
    out = {'recorded_at': datetime.datetime.now(datetime.timezone.utc).isoformat(), 'source_commit': commit,
           'integration_tip': TIP, 'session_id': 951, 'schema_version':2,
           'all_verified':True, 'all_raw_equal':all(row['raw_equal'] for row in rows), 'rows':rows,
           'freshness_sha256': gate.sha(freshness_raw), 'publication_capture_sha256': gate.sha(capture_raw),
           'canonical_receipt_sha256': canonical_sha, 'prepublication_gate_sha256': guard_sha,
           'strategy_sha256': gate.STRATEGY_SHA, 'glossary_source_hashes': sources, 'compiled_bundle': bundle,
           'transport_verifier_sha256':TRANSPORT_SHA, 'readback_script_sha256':gate.sha(Path(__file__).read_bytes()),
           'artifacts_directory':str(ARTIFACTS),
           'artifacts':{str(p.relative_to(ARTIFACTS)):gate.sha(p.read_bytes()) for p in ARTIFACTS.iterdir() if p.is_file()},
           'expected_response_method': 'Import dashboard/dist/index.js; worker.fetch(new Request(public URL), {})',
           'scope': 'Three public UTF-8 journal/SVG artifacts match shipped Git blobs and the JavaScript response matches compiled Worker bytes exactly. HTML raw equality is reported separately: any difference must be exactly one full allowlisted Cloudflare JavaScript-detection insertion before the final body close, with its ray and timestamp bound to response headers; all remaining bytes match the compiled Worker. Raw/expected/insertion/normalized bytes are retained. The compiled bundle is not a Git source blob. No new Lean compilation/replay, browser interaction, external challenge-script audit, or general site-byte equivalence inferred.'}
    gate.write_new(R / 's951-public-byte-readback-v2.json', gate.json_bytes(out))
    print(json.dumps(out, indent=2))

if __name__ == '__main__':
    main()
