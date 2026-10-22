"""Read the deployed Worker through the account API and compare exact code bytes."""
from datetime import datetime, timezone
from email.parser import BytesParser
from email.policy import default
import argparse
import hashlib
import json
from pathlib import Path
import urllib.request

parser = argparse.ArgumentParser()
parser.add_argument('--output', required=True)
parser.add_argument('--expected-bundle', required=True,
                    help='Previously recorded JSON with reviewed bundle sha256 and bytes')
args = parser.parse_args()
root = Path(__file__).resolve().parents[2]
settings = {}
for line in (Path.home() / '.config/physproof/deploy.env').read_text().splitlines():
    key, sep, value = line.partition('=')
    if sep and key == 'CF_API_TOKEN':
        settings[key] = value.strip().strip('\"').strip("'")
base = ('https://api.cloudflare.com/client/v4/accounts/'
        '0e9177e2217d7e43ef702b28ef906314/workers/scripts/physproof-dash')

def get(suffix):
    request = urllib.request.Request(base + suffix, headers={
        'Authorization': 'Bearer ' + settings['CF_API_TOKEN'],
        'User-Agent': 'PhysProof-release-audit/1'})
    with urllib.request.urlopen(request, timeout=60) as response:
        return response.headers.get('Content-Type'), response.read()

ctype, content = get('')
message = BytesParser(policy=default).parsebytes(
    ('Content-Type: ' + ctype + '\r\nMIME-Version: 1.0\r\n\r\n').encode() + content)
parts = [part.get_payload(decode=True) for part in message.iter_parts()
         if part.get_filename() == 'index.js'
         or part.get_param('name', header='content-disposition') == 'index.js']
assert len(parts) == 1, 'Expected one deployed index.js module'
deployed = parts[0]
local = (root / 'dashboard/dist/index.js').read_bytes()
expected = json.loads(Path(args.expected_bundle).read_text())
expected_match = (hashlib.sha256(deployed).hexdigest() == expected['sha256']
                  and len(deployed) == expected['bytes'])
_, content = get('/deployments')
response = json.loads(content)
assert response.get('success'), 'Deployment inventory request failed'
deployments = [{key: row.get(key) for key in ['id', 'source', 'strategy', 'versions', 'created_on']}
               for row in response['result']['deployments']]
record = {
    'checked_utc': datetime.now(timezone.utc).isoformat(),
    'read_only': True, 'deployed_module': 'index.js',
    'deployed_sha256': hashlib.sha256(deployed).hexdigest(),
    'deployed_bytes': len(deployed),
    'local_sha256': hashlib.sha256(local).hexdigest(), 'local_bytes': len(local),
    'exact_worker_bytes_match': deployed == local,
    'reviewed_bundle_record': args.expected_bundle,
    'reviewed_sha256': expected['sha256'], 'reviewed_bytes': expected['bytes'],
    'exact_reviewed_bundle_match': expected_match,
    'recent_deployments': deployments,
}
Path(args.output).write_text(json.dumps(record, indent=2) + '\n')
print(json.dumps({key: value for key, value in record.items() if key != 'recent_deployments'}, indent=2))
raise SystemExit(0 if record['exact_worker_bytes_match'] and expected_match else 1)
