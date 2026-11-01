#!/usr/bin/env python3
"""Read-only Atlas publication verification against an explicit local artifact.

No builds, uploads, credentials, or lifecycle operations. Only GET is used.
Exit 0: verified content match; 1: missing/mismatch; 2: invalid local reference
or arguments; 3: unavailable. A match is content evidence, not proof validity,
source freshness, deployment identity, or a guarantee about other CDN regions.
"""
from __future__ import annotations

import argparse
from datetime import datetime, timezone
import hashlib
import http.client
import importlib.util
import json
import math
from pathlib import Path
import re
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
import uuid
import zlib

ROOT = Path(__file__).resolve().parents[1]
MIB = 1024 * 1024
MAX_ASSET = 16 * MIB
MAX_MANIFEST = 2 * MIB
MAX_TOTAL = 128 * MIB
MAX_REGIONS = 100


class Failure(Exception):
    def __init__(self, status, message):
        self.status = status
        super().__init__(message)


def require(condition, message):
    if not condition:
        raise Failure('mismatch', message)


def canonical(value):
    return json.dumps(value, ensure_ascii=False, separators=(',', ':'),
                      sort_keys=True, allow_nan=False).encode('utf-8')


def sha(data):
    return hashlib.sha256(data).hexdigest()


def strict_json(data):
    def pairs(items):
        result = {}
        for key, value in items:
            if key in result:
                raise ValueError('duplicate JSON key: ' + key)
            result[key] = value
        return result

    def constant(value):
        raise ValueError('non-finite JSON number: ' + value)

    try:
        result = json.loads(data.decode('utf-8'), object_pairs_hook=pairs,
                            parse_constant=constant)
        # Overflow such as 1e999 also becomes infinity in Python's decoder.
        canonical(result)
        return result
    except (ValueError, UnicodeError, RecursionError) as exc:
        raise Failure('mismatch', 'malformed JSON: ' + str(exc)) from exc


def contract_module(name, script):
    # Reuse the producer's contract; importing does not run its main/build.
    # Suppress import bytecode writes outside this verifier's output directory.
    old = sys.dont_write_bytecode
    sys.dont_write_bytecode = True
    try:
        spec = importlib.util.spec_from_file_location(name, ROOT / 'scripts' / script)
        module = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(module)
        return module
    finally:
        sys.dont_write_bytecode = old


def bundle_hasher():
    return contract_module('atlas_publication_contract', 'build-proof-atlas.py').atlas_bundle_hash


def manifest_path():
    # Only the v2 manifest is served; the unversioned v1 endpoint was retired on
    # 2026-10-31, so a v1 reference has nothing left to verify against. The
    # route comes from the contract mirror, which tests/atlas-format-roundtrip.mjs
    # holds to dashboard/src/atlas/data/format.js.
    return contract_module('atlas_format_contract', 'atlas_format.py').MANIFEST_PATH


def manifest_contract(m):
    require(isinstance(m, dict), 'manifest must be an object')
    if m.get('published') is False:
        raise Failure('missing', 'Atlas manifest is not published')
    require(m.get('schema') == 'proof-atlas-v1' and type(m.get('version')) is int
            and m['version'] == 2, 'unsupported manifest schema/version')
    h = m.get('hash')
    require(isinstance(h, str) and re.fullmatch('[0-9a-f]{12}', h), 'invalid bundle hash')
    counts = m.get('counts')
    require(isinstance(counts, dict), 'missing counts')
    n = counts.get('regions')
    require(type(n) is int and 1 <= n <= MAX_REGIONS, 'invalid region count')
    regions, details, binary = m.get('regions'), m.get('detail'), m.get('bin')
    require(isinstance(regions, list) and len(regions) == n, 'missing/extra region rows')
    ids = [r.get('id') if isinstance(r, dict) else None for r in regions]
    require(all(type(r) is int for r in ids) and sorted(ids) == list(range(n)),
            'missing/duplicate region IDs')
    require(isinstance(binary, dict) and binary.get('url') == '/api/atlas/bin/' + h,
            'invalid binary URL (only exact same-origin Atlas paths are allowed)')
    require(type(binary.get('bytes')) is int and 0 < binary['bytes'] <= MAX_ASSET,
            'invalid binary byte count')
    require(isinstance(details, list) and len(details) == n, 'missing/extra detail shards')
    seen = set()
    for d in details:
        require(isinstance(d, dict), 'detail descriptor must be an object')
        r = d.get('region')
        require(type(r) is int and 0 <= r < n and r not in seen, 'missing/duplicate detail regions')
        seen.add(r)
        require(d.get('shard') == 'd' + str(r), 'invalid or duplicate shard name')
        require(d.get('url') == '/api/atlas/detail/' + h + '/d' + str(r),
                'invalid detail URL (only exact same-origin Atlas paths are allowed)')
        require(type(d.get('bytes')) is int and 0 < d['bytes'] <= MAX_ASSET,
                'invalid detail byte count')
    return h


def shard_contract(data, descriptor, h):
    require(len(data) == descriptor['bytes'], 'detail byte count differs from manifest')
    s = strict_json(data)
    require(isinstance(s, dict) and s.get('schema') == 'proof-atlas-detail-v1',
            'unsupported detail schema')
    require(type(s.get('region')) is int and s['region'] == descriptor['region'],
            'detail region differs from descriptor')
    require(s.get('hash') == h, 'detail hash label differs from manifest')
    require(isinstance(s.get('nodes'), dict) and isinstance(s.get('modules'), dict),
            'detail nodes/modules must be objects')
    return s


def local_reference(directory, hasher):
    total = 0
    files = []

    def read(name, limit):
        nonlocal total
        p = directory / name
        with p.open('rb') as f:
            data = f.read(limit + 1)
        require(len(data) <= limit, 'reference file exceeds byte limit: ' + name)
        total += len(data)
        require(total <= MAX_TOTAL, 'reference bundle exceeds total byte limit')
        files.append({'file': name, 'bytes': len(data), 'sha256': sha(data)})
        return data

    m = strict_json(read('manifest.json', MAX_MANIFEST))
    h = manifest_contract(m)
    blob = read('atlas-' + h + '.bin', MAX_ASSET)
    require(len(blob) == m['bin']['bytes'], 'reference binary byte count differs from manifest')
    shards = [shard_contract(read('detail-' + h + '-' + d['shard'] + '.json', MAX_ASSET), d, h)
              for d in m['detail']]
    require(hasher(blob, shards) == h, 'reference bundle hash does not match its bytes')
    return m, blob, shards, files


class NoRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, req, fp, code, msg, headers, newurl):
        fp.close()
        raise Failure('mismatch', 'redirect refused (expected exact Atlas endpoint)')


class Fetcher:
    def __init__(self, base_url, timeout=10, budget=90):
        require(base_url.isascii() and not any(ord(c) <= 32 for c in base_url) and '\\' not in base_url,
                '--url must contain an ASCII origin without whitespace or backslashes')
        u = urllib.parse.urlsplit(base_url)
        port = u.port  # Validate malformed/out-of-range ports before any request.
        require(port is None or 1 <= port <= 65535, 'invalid URL port')
        require(u.scheme in ('http', 'https') and u.hostname and not u.username and not u.password
                and u.path in ('', '/') and not u.query and not u.fragment,
                '--url must be an HTTP(S) origin without credentials, path, query or fragment')
        self.base = base_url.rstrip('/')
        self.timeout = timeout
        self.deadline = time.monotonic() + budget
        self.total = 0
        self.opener = urllib.request.build_opener(NoRedirect())

    def get(self, path, limit, fresh=False):
        # Every manifest read bypasses ordinary cache keys and conditional GETs.
        suffix = '?atlas-readback=' + uuid.uuid4().hex if fresh else ''
        request = urllib.request.Request(self.base + path + suffix, method='GET', headers={
            'Accept-Encoding': 'gzip', 'Cache-Control': 'no-cache, no-store',
            'Pragma': 'no-cache', 'User-Agent': 'PhysProof-Atlas-publication-check/1',
        })
        remaining = self.deadline - time.monotonic()
        if remaining <= 0:
            raise Failure('unavailable', 'overall fetch time budget exhausted')
        try:
            with self.opener.open(request, timeout=min(self.timeout, remaining)) as response:
                require(response.status == 200, 'unexpected HTTP response: ' + str(response.status))
                length = response.headers.get('Content-Length')
                if length is not None:
                    require(length.isdigit() and int(length) <= limit, 'invalid/oversized Content-Length')
                encoding = response.headers.get('Content-Encoding', 'identity').lower().strip()
                require(encoding in ('identity', 'gzip'), 'unsupported Content-Encoding: ' + encoding)
                compressed = bytearray()
                while True:
                    if time.monotonic() >= self.deadline:
                        raise Failure('unavailable', 'overall fetch time budget exhausted')
                    chunk = response.read1(min(65536, limit + 1 - len(compressed)))
                    if not chunk:
                        break
                    compressed.extend(chunk)
                    self.total += len(chunk)
                    require(len(compressed) <= limit, 'encoded response exceeds byte limit')
                    require(self.total <= MAX_TOTAL, 'total encoded response byte limit exceeded')
                require(length is None or len(compressed) == int(length), 'truncated HTTP response body')
                data = bytes(compressed)
                if encoding == 'gzip':
                    decoder = zlib.decompressobj(16 + zlib.MAX_WBITS)
                    data = decoder.decompress(data, limit + 1)
                    require(len(data) <= limit and not decoder.unconsumed_tail,
                            'decoded response exceeds byte limit')
                    require(decoder.eof and not decoder.unused_data,
                            'truncated gzip or trailing/concatenated gzip content')
                self.total += len(data) if encoding == 'gzip' else 0
                require(self.total <= MAX_TOTAL, 'total encoded/decoded response byte limit exceeded')
                return data
        except urllib.error.HTTPError as exc:
            exc.close()
            raise Failure('missing' if exc.code in (404, 410) else 'unavailable',
                          'HTTP ' + str(exc.code)) from exc
        except (urllib.error.URLError, TimeoutError, OSError, http.client.HTTPException) as exc:
            raise Failure('unavailable', 'fetch failed: ' + str(exc)) from exc
        except ValueError as exc:
            raise Failure('unavailable', 'invalid request/response: ' + str(exc)) from exc
        except zlib.error as exc:
            raise Failure('mismatch', 'malformed gzip: ' + str(exc)) from exc


def verify(directory, url, timeout=10, budget=90):
    receipt = {
        'schema': 'atlas-publication-receipt-v1', 'started': datetime.now(timezone.utc).isoformat(),
        'status': 'invalid_reference', 'verified': False, 'url': url,
        'expectedDirectory': str(directory.resolve()), 'assets': [], 'issues': [],
        'limits': {'assetBytes': MAX_ASSET, 'manifestBytes': MAX_MANIFEST,
                   'totalBytes': MAX_TOTAL, 'requestTimeoutSeconds': timeout, 'fetchBudgetSeconds': budget},
        'scope': 'Manifest and complete immutable bundle content at this endpoint during this probe; '
                 'not source freshness, kernel replay, deployment provenance, or global CDN convergence. '
                 'Reference files are a captured in-memory snapshot with per-file digests; '
                 'their later filesystem state is not asserted.',
    }
    try:
        receipt['verifierSources'] = [{'file': p, 'sha256': sha((ROOT / p).read_bytes())}
                                      for p in ('scripts/check-atlas-publication.py',
                                                'scripts/build-proof-atlas.py', 'scripts/atlas_format.py')]
        hasher = bundle_hasher()
        expected, expected_blob, _, files = local_reference(directory, hasher)
        expected_digests = {f['file']: f['sha256'] for f in files}
        receipt['expected'] = {'hash': expected['hash'], 'sources': expected.get('sources'),
                               'manifestCanonicalSha256': sha(canonical(expected)), 'files': files}
        fetch = Fetcher(url, timeout, budget)
    except (Failure, OSError, ValueError, RecursionError) as exc:
        receipt['issues'].append({'status': 'invalid_reference', 'asset': 'reference', 'message': str(exc)})
        return finish(receipt)

    def get(path, limit, fresh=False):
        try:
            data = fetch.get(path, limit, fresh)
            receipt['assets'].append({'path': path, 'bytes': len(data), 'sha256': sha(data)})
            return data
        except Failure as exc:
            issue(path, exc.status, str(exc))
            return None

    def issue(path, status, message):
        receipt['issues'].append({'status': status, 'asset': path, 'message': message})

    path = manifest_path()
    raw = get(path, MAX_MANIFEST, fresh=True)
    if raw is None:
        return finish(receipt)
    try:
        manifest = strict_json(raw)
        h = manifest_contract(manifest)
        receipt['observedHash'] = h
        receipt['observedManifestCanonicalSha256'] = sha(canonical(manifest))
        if manifest != expected or sha(raw) != expected_digests['manifest.json']:
            issue(path, 'mismatch', 'public manifest content differs from explicit local reference')
    except Failure as exc:
        issue(path, exc.status, str(exc))
        return finish(receipt)

    blob = get(manifest['bin']['url'], MAX_ASSET)
    if blob is not None:
        if len(blob) != manifest['bin']['bytes']:
            issue(manifest['bin']['url'], 'mismatch', 'binary byte count differs from manifest')
        if blob != expected_blob:
            issue(manifest['bin']['url'], 'mismatch', 'binary bytes differ from explicit local reference')
    shards = []
    for d in manifest['detail']:
        data = get(d['url'], MAX_ASSET)
        if data is None:
            continue
        try:
            shards.append(shard_contract(data, d, h))
            name = 'detail-' + h + '-' + d['shard'] + '.json'
            if sha(data) != expected_digests.get(name):
                issue(d['url'], 'mismatch', 'detail bytes differ from explicit local reference')
        except Failure as exc:
            issue(d['url'], exc.status, str(exc))
    if blob is not None and len(shards) == len(manifest['detail']):
        computed = hasher(blob, shards)
        receipt['computedBundleHash'] = computed
        if computed != h or computed != expected['hash']:
            issue('bundle', 'mismatch', 'computed public bundle hash differs from advertised/expected hash')
    # A manifest update during the shard reads must not appear to be a stable match.
    final_raw = get(path, MAX_MANIFEST, fresh=True)
    if final_raw is not None:
        try:
            final_manifest = strict_json(final_raw)
            manifest_contract(final_manifest)
            if final_manifest != manifest or final_raw != raw:
                issue(path, 'mismatch', 'manifest changed during public readback; rerun with current reference')
        except Failure as exc:
            issue(path, exc.status, str(exc))
    return finish(receipt)


def finish(receipt):
    statuses = {i['status'] for i in receipt['issues']}
    receipt['status'] = next((s for s in ('invalid_reference', 'mismatch', 'missing', 'unavailable')
                              if s in statuses), 'verified')
    receipt['verified'] = receipt['status'] == 'verified'
    receipt['finished'] = datetime.now(timezone.utc).isoformat()
    return receipt


def positive_seconds(value):
    number = float(value)
    if not math.isfinite(number) or not 0 < number <= 300:
        raise argparse.ArgumentTypeError('must be finite and within (0, 300] seconds')
    return number


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--expected-dir', required=True, type=Path, help='existing Atlas artifacts; never regenerated')
    parser.add_argument('--url', required=True, help='public HTTP(S) origin, e.g. https://example.org')
    parser.add_argument('--output', required=True, type=Path, help='new JSON receipt file (never overwrites)')
    parser.add_argument('--timeout', type=positive_seconds, default=10, help='per-operation socket timeout, seconds')
    parser.add_argument('--budget', type=positive_seconds, default=90, help='fetch time budget, checked between reads')
    args = parser.parse_args()
    # Never create a receipt in the reference tree, even if its manifest is missing.
    if args.output.resolve().is_relative_to(args.expected_dir.resolve()):
        parser.error('--output must be outside --expected-dir to preserve reference artifacts')
    # Exclusive creation reserves only the explicitly requested output. No cache writes.
    try:
        with args.output.open('x', encoding='utf-8') as output:
            receipt = verify(args.expected_dir, args.url, args.timeout, args.budget)
            json.dump(receipt, output, indent=2, ensure_ascii=False, allow_nan=False)
            output.write('\n')
    except OSError as exc:
        parser.error('cannot write receipt: ' + str(exc))
    print(json.dumps({'status': receipt['status'], 'verified': receipt['verified'],
                      'expectedHash': receipt.get('expected', {}).get('hash'),
                      'observedHash': receipt.get('observedHash'), 'receipt': str(args.output)}))
    return {'verified': 0, 'mismatch': 1, 'missing': 1, 'invalid_reference': 2, 'unavailable': 3}[receipt['status']]


if __name__ == '__main__':
    raise SystemExit(main())
