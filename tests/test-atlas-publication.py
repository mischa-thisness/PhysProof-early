#!/usr/bin/env python3
"""Offline loopback fixtures for the standalone read-only Atlas verifier."""
import copy
import gzip
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
import importlib.util
import json
from pathlib import Path
import subprocess
import sys
import tempfile
import threading
import time
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
sys.dont_write_bytecode = True
SPEC = importlib.util.spec_from_file_location('atlas_publication', ROOT / 'scripts/check-atlas-publication.py')
check = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(check)
HASHER = check.bundle_hasher()
MANIFEST = '/api/atlas/manifest/v2'
RETIRED = '/api/atlas/manifest'  # the v1 endpoint, retired 2026-10-31


class Publication(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.directory = Path(self.temp.name) / 'expected'
        self.directory.mkdir()
        self.binary = b'PATL fixture binary bytes'
        self.shards = [{'schema': 'proof-atlas-detail-v1', 'region': r,
                        'nodes': {str(r): {'sig': 'fixture', 'doc': 'Document ' + str(r)}},
                        'modules': {}} for r in range(2)]
        self.h = HASHER(self.binary, self.shards)
        self.routes = {}
        details = []
        self.requests = []
        self.manifest_reads = 0
        for s in self.shards:
            s['hash'] = self.h
            data = check.canonical(s)
            name = 'detail-' + self.h + '-d' + str(s['region']) + '.json'
            (self.directory / name).write_bytes(data)
            path = '/api/atlas/detail/' + self.h + '/d' + str(s['region'])
            self.routes[path] = (200, {}, data)
            details.append({'region': s['region'], 'shard': 'd' + str(s['region']),
                            'url': path, 'bytes': len(data)})
        self.manifest = {'schema': 'proof-atlas-v1', 'version': 2, 'hash': self.h,
                         'counts': {'regions': 2}, 'regions': [{'id': 0}, {'id': 1}],
                         'bin': {'url': '/api/atlas/bin/' + self.h, 'bytes': len(self.binary)},
                         'detail': details, 'sources': {'gitHead': 'fixture'}}
        (self.directory / 'manifest.json').write_bytes(check.canonical(self.manifest))
        (self.directory / ('atlas-' + self.h + '.bin')).write_bytes(self.binary)
        self.bin_path = self.manifest['bin']['url']
        self.routes[self.bin_path] = (200, {'Content-Encoding': 'gzip'}, gzip.compress(self.binary))
        self.set_manifest(self.manifest)
        self.delay = 0
        self.final_manifest = None
        case = self

        class Handler(BaseHTTPRequestHandler):
            def do_GET(self):
                path = self.path.split('?')[0]
                case.requests.append((self.command, self.path, dict(self.headers)))
                if path == MANIFEST:
                    case.manifest_reads += 1
                if case.delay:
                    time.sleep(case.delay)
                status, headers, data = case.routes.get(path, (404, {}, b'absent'))
                if case.final_manifest is not None and case.manifest_reads > 1 and path == MANIFEST:
                    data = check.canonical(case.final_manifest)
                self.send_response(status)
                for key, value in headers.items():
                    self.send_header(key, value)
                self.send_header('Content-Length', str(len(data)))
                self.end_headers()
                try:
                    self.wfile.write(data)
                except (BrokenPipeError, ConnectionResetError):
                    pass

            def log_message(self, *args):
                pass

        self.server = ThreadingHTTPServer(('127.0.0.1', 0), Handler)
        self.thread = threading.Thread(target=lambda: self.server.serve_forever(poll_interval=0.01), daemon=True)
        self.thread.start()
        self.addCleanup(self.server.server_close)
        self.addCleanup(self.server.shutdown)
        self.url = 'http://127.0.0.1:' + str(self.server.server_port)

    def set_manifest(self, manifest):
        self.routes[MANIFEST] = (200, {}, check.canonical(manifest))

    def probe(self, status='mismatch', **kwargs):
        r = check.verify(self.directory, self.url, **kwargs)
        self.assertEqual(r['status'], status, r)
        self.assertEqual(r['verified'], status == 'verified')
        return r

    def test_complete_bundle_matches_and_only_gets_all_shards(self):
        r = self.probe('verified')
        self.assertEqual(r['computedBundleHash'], self.h)
        self.assertEqual(len(r['verifierSources']), 3)
        self.assertTrue(all(len(p['sha256']) == 64 for p in r['verifierSources']))
        self.assertEqual(len(r['assets']), 5)
        self.assertEqual({x[0] for x in self.requests}, {'GET'})
        manifests = [x for x in self.requests if x[1].split('?')[0] == MANIFEST]
        self.assertEqual(len(manifests), 2)
        self.assertNotEqual(manifests[0][1], manifests[1][1])
        self.assertTrue(all(x[2]['Cache-Control'] == 'no-cache, no-store' for x in self.requests))

    def test_retired_v1_endpoint_is_never_read(self):
        self.routes[RETIRED] = (200, {}, b'retired endpoint must not be read')
        self.probe('verified')
        paths = [r[1].split('?')[0] for r in self.requests]
        self.assertEqual(paths.count(MANIFEST), 2)
        self.assertNotIn(RETIRED, paths)

    def test_v1_or_unknown_reference_version_rejected_before_network(self):
        # Only v2 is served; a v1 reference has no endpoint left to match.
        for version in (1, 3):
            with self.subTest(version=version):
                self.manifest['version'] = version
                (self.directory / 'manifest.json').write_bytes(check.canonical(self.manifest))
                self.probe('invalid_reference')
                self.assertEqual(self.requests, [])

    def test_v1_manifest_on_the_v2_endpoint_is_a_mismatch(self):
        m = copy.deepcopy(self.manifest)
        m['version'] = 1
        self.set_manifest(m)
        self.probe()

    def test_identity_and_gzipped_json_responses(self):
        self.routes[self.bin_path] = (200, {}, self.binary)
        for path, (status, _, body) in list(self.routes.items()):
            if path != self.bin_path:
                self.routes[path] = (status, {'Content-Encoding': 'gzip'}, gzip.compress(body))
        self.probe('verified')

    def test_changed_binary_same_length(self):
        self.routes[self.bin_path] = (200, {}, self.binary[:-1] + b'!')
        r = self.probe()
        self.assertNotEqual(r['computedBundleHash'], self.h)

    def test_changed_shard_same_length_with_old_hash_label(self):
        path = self.manifest['detail'][0]['url']
        data = self.routes[path][2].replace(b'fixture', b'mutated')
        self.routes[path] = (200, {}, data)
        self.probe()

    def test_changed_shard_rejected_even_with_bundle_hash_collision(self):
        path = self.manifest['detail'][0]['url']
        self.routes[path] = (200, {}, self.routes[path][2].replace(b'fixture', b'mutated'))
        with patch.object(check, 'bundle_hasher', return_value=lambda *_: self.h):
            self.probe()

    def test_manifest_only_metadata_change(self):
        self.manifest['sources']['gitHead'] = 'changed'
        self.set_manifest(self.manifest)
        self.probe()

    def test_manifest_changed_during_probe(self):
        self.final_manifest = copy.deepcopy(self.manifest)
        self.final_manifest['sources']['gitHead'] = 'changed'
        r = self.probe()
        self.assertTrue(any('during public readback' in i['message'] for i in r['issues']))

    def test_missing_shard_still_reads_other_advertised_shards(self):
        del self.routes[self.manifest['detail'][0]['url']]
        self.probe('missing')
        self.assertIn(self.manifest['detail'][1]['url'], [p.split('?')[0] for _, p, _ in self.requests])

    def test_missing_binary(self):
        del self.routes[self.bin_path]
        self.probe('missing')

    def test_unpublished_manifest(self):
        self.set_manifest({'published': False})
        self.probe('missing')
        self.assertEqual(len(self.requests), 1)

    def test_duplicate_or_missing_regions(self):
        for field in ('regions', 'detail'):
            for duplicate in (True, False):
                with self.subTest(field=field, duplicate=duplicate):
                    m = copy.deepcopy(self.manifest)
                    if duplicate:
                        m[field][1] = m[field][0]
                    else:
                        m[field].pop()
                    self.set_manifest(m)
                    self.probe()

    def test_cross_origin_traversal_and_duplicate_shard_urls(self):
        for url in ('https://elsewhere.invalid/data', '//elsewhere.invalid/data',
                    '/api/atlas/detail/' + self.h + '/../d0', self.manifest['detail'][0]['url']):
            with self.subTest(url=url):
                m = copy.deepcopy(self.manifest)
                m['detail'][1]['url'] = url
                self.set_manifest(m)
                self.probe()
        self.assertTrue(all(p.split('?')[0] == MANIFEST for _, p, _ in self.requests))

    def test_wrong_detail_label_or_region_or_schema(self):
        d = self.manifest['detail'][0]
        for key, value in (('hash', '0' * 12), ('region', 1), ('schema', 'proof-atlas-detail-v0')):
            with self.subTest(key=key):
                shard = copy.deepcopy(self.shards[0])
                shard[key] = value
                self.routes[d['url']] = (200, {}, check.canonical(shard))
                self.probe()

    def test_malformed_duplicate_key_nonfinite_and_nonobject_json(self):
        for data in (b'{', b'[]', b'{"hash":"a","hash":"b"}', b'{"n":NaN}', b'{"n":1e999}', b'\xff'):
            with self.subTest(data=data):
                self.routes[MANIFEST] = (200, {}, data)
                self.probe()

    def test_gzip_corruption_truncation_trailer_and_unsupported_encoding(self):
        for data in (b'not gzip', gzip.compress(self.binary)[:-1], gzip.compress(self.binary) + b'extra',
                     gzip.compress(self.binary) + gzip.compress(b'extra')):
            with self.subTest(data=data):
                self.routes[self.bin_path] = (200, {'Content-Encoding': 'gzip'}, data)
                self.probe()
        self.routes[self.bin_path] = (200, {'Content-Encoding': 'br'}, b'data')
        self.probe()

    def test_encoded_and_decoded_size_limits(self):
        with patch.object(check, 'MAX_ASSET', 1024):
            for encoding, data in (('identity', b'x' * 1025), ('gzip', gzip.compress(b'x' * 1025))):
                with self.subTest(encoding=encoding):
                    self.routes[self.bin_path] = (200, {'Content-Encoding': encoding}, data)
                    self.probe()

    def test_http_error_and_timeout_are_unavailable(self):
        self.routes[self.bin_path] = (503, {}, b'unavailable')
        self.probe('unavailable')
        self.delay = 0.1
        self.probe('unavailable', timeout=0.01)

    def test_redirect_is_not_followed(self):
        self.routes[self.bin_path] = (302, {'Location': self.url + '/unexpected'}, b'')
        self.probe()
        self.assertNotIn('/unexpected', [p for _, p, _ in self.requests])

    def test_invalid_local_reference_does_not_fetch(self):
        (self.directory / ('atlas-' + self.h + '.bin')).write_bytes(b'changed')
        self.probe('invalid_reference')
        self.assertEqual(self.requests, [])

    def test_local_reference_hash_is_recomputed(self):
        path = self.directory / ('atlas-' + self.h + '.bin')
        path.write_bytes(self.binary[:-1] + b'!')
        self.probe('invalid_reference')
        self.assertEqual(self.requests, [])

    def test_invalid_url_is_a_structured_failure_without_requests(self):
        for url in ('http://127.0.0.1:invalid', 'http://127.0.0.1:99999', 'http://[bad',
                    'http://host\n.invalid', 'http://name:password@host.invalid', 'http://host.invalid/path'):
            with self.subTest(url=url):
                r = check.verify(self.directory, url)
                self.assertEqual(r['status'], 'invalid_reference')
        self.assertEqual(self.requests, [])

    def test_overall_time_and_byte_budgets(self):
        self.probe('unavailable', budget=0)
        with patch.object(check, 'MAX_TOTAL', 100):
            self.probe('invalid_reference')
        fetch = check.Fetcher(self.url)
        fetch.total = check.MAX_TOTAL
        with self.assertRaisesRegex(check.Failure, 'total encoded'):
            fetch.get(MANIFEST, check.MAX_MANIFEST)

    def test_output_cannot_create_missing_reference_manifest(self):
        manifest = self.directory / 'manifest.json'
        manifest.unlink()
        args = [sys.executable, str(ROOT / 'scripts/check-atlas-publication.py'),
                '--expected-dir', str(self.directory), '--url', self.url, '--output', str(manifest)]
        result = subprocess.run(args, capture_output=True, text=True)
        self.assertEqual(result.returncode, 2)
        self.assertIn('outside --expected-dir', result.stderr)
        self.assertNotIn('Traceback', result.stderr)
        self.assertFalse(manifest.exists())
        self.assertEqual(self.requests, [])

    def test_cli_receipt_and_non_overwrite(self):
        output = Path(self.temp.name) / 'receipt.json'
        args = [sys.executable, str(ROOT / 'scripts/check-atlas-publication.py'),
                '--expected-dir', str(self.directory), '--url', self.url, '--output', str(output)]
        result = subprocess.run(args, capture_output=True, text=True)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(json.loads(output.read_text())['status'], 'verified')
        original = output.read_bytes()
        self.assertNotEqual(subprocess.run(args, capture_output=True).returncode, 0)
        self.assertEqual(output.read_bytes(), original)


if __name__ == '__main__':
    unittest.main()
