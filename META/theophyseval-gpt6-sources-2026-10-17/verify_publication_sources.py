#!/usr/bin/env python3
"""Public-export privacy and scientific-coverage negative controls; no network/cache reads."""
import copy
import hashlib
import importlib.util
import json
from pathlib import Path
import subprocess
import sys

ROOT = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location('exporter', ROOT / 'export_publication_sources.py')
exporter = importlib.util.module_from_spec(spec)
spec.loader.exec_module(exporter)


def main():
    document = exporter.build()
    public_bytes = (ROOT / exporter.OUTPUT).read_bytes()
    exporter.require(public_bytes == exporter.serialized(document), 'Committed export mismatch')
    checks = ['deterministic_rebuild_matches_committed_bytes', 'strict_public_schema_and_privacy_scan',
              '70_unique_sources_in_original_inventory_order', '66_1_2_1_final_coverage',
              '64_local_hash_reviews_and_2_web_only_reviews']

    def rejected(name, mutate):
        candidate = copy.deepcopy(document)
        mutate(candidate)
        try:
            exporter.validate(candidate)
        except (ValueError, KeyError, TypeError):
            checks.append(name)
        else:
            raise AssertionError('Negative control was accepted: ' + name)

    def row_value(key, value):
        return lambda d: d['sources'][0].__setitem__(key, value)

    rejected('reject_missing_source', lambda d: d['sources'].pop())
    rejected('reject_duplicate_source', lambda d: d['sources'].__setitem__(1, d['sources'][0]))
    rejected('reject_inflated_summary', lambda d: d['coverage'].__setitem__('scoped_primary_text', 70))
    rejected('reject_false_replication', row_value('independent_result_replication', True))
    rejected('reject_stale_overlay_status', lambda d: d['sources'][15].__setitem__('review', 'metadata_only'))
    rejected('reject_absolute_local_path', row_value('assessment', '/home/example/private/cache.txt'))
    rejected('reject_windows_local_path', row_value('scope', r'C:\Users\example\private.txt'))
    rejected('reject_file_uri', row_value('primary_url', 'file:///private/cache.txt'))
    rejected('reject_unapproved_private_field', row_value('private_cache', '/cache/private'))
    rejected('reject_raw_body_field', row_value('raw_body', 'synthetic source text'))
    rejected('reject_nested_metadata_body', lambda d: d['sources'][0]['primary_metadata'][0].__setitem__('body', 'synthetic body'))
    rejected('reject_nested_date_payload', lambda d: d['sources'][0]['primary_metadata'][0].__setitem__('date', {'date-parts': [[2026]], 'payload': 'hidden'}))
    rejected('reject_bearer_token', row_value('assessment', 'Bearer synthetic-private-value'))
    rejected('reject_hf_token', row_value('scope', 'hf_syntheticnotarealcredential12345'))
    rejected('reject_signed_url', row_value('primary_url', 'https://example.org/paper?X-Amz-Signature=synthetic'))
    rejected('reject_trailing_dot_localhost', row_value('primary_url', 'http://localhost./example'))
    rejected('reject_encoded_loopback_host', row_value('primary_url', 'http://%31%32%37.0.0.1/example'))
    rejected('reject_trailing_dot_gated_host', row_value('primary_url', 'https://huggingface.co./datasets/example/repo/resolve/pin/file'))
    rejected('reject_blank_token_query', row_value('primary_url', 'https://example.org/path?token='))
    rejected('reject_abbreviated_loopback', row_value('primary_url', 'http://127.1/paper'))
    rejected('reject_hex_loopback', row_value('primary_url', 'http://0x7f.1/paper'))
    rejected('reject_encoded_gated_url', row_value('primary_url', 'https://huggingface.co/datasets/example/repo/%72esolve/pin/file'))
    rejected('reject_double_encoded_gated_url', row_value('primary_url', 'https://huggingface.co/datasets/example/repo/%2562lob/pin/file'))
    rejected('reject_double_encoded_private_path', row_value('scope', '%252Fhome%252Fexample%252Fprivate'))
    rejected('reject_credential_url', row_value('primary_url', 'https://name:secret@example.org/paper'))
    rejected('reject_private_ip_url', row_value('primary_url', 'http://127.0.0.1/paper'))
    rejected('reject_gated_payload_url', row_value('primary_url', 'https://huggingface.co/datasets/example/repo/resolve/pin/instruction.md'))
    rejected('reject_gated_path_in_prose', row_value('scope', 'tasks-isolated/example/instruction.md'))
    rejected('reject_encoded_private_path', row_value('assessment', '%2Fhome%2Fexample%2Fprivate'))
    rejected('reject_bad_hash', lambda d: d['sources'][0]['access_evidence'][0].__setitem__('retrieval_content_sha256', 'not-a-hash'))
    def invent_web_hash(d):
        row = next(r for r in d['sources'] if r['source_id'] == '14')
        entry = next(e for e in row['access_evidence'] if e['kind'] == 'web_reader_scoped_text')
        entry['retrieval_content_sha256'] = 'a' * 64
    rejected('reject_invented_web_reader_hash', invent_web_hash)

    rows = {r['source_id']: r for r in document['sources']}
    for source in ('E01', 'E02', 'E03', 'E04', 'E07'):
        exporter.require([h['stage'] for h in rows[source]['review_history']] ==
                         ['baseline', 'gap_fill', 'permitted_reference_ingestion'], 'History lost')
        exporter.require(any('not' in h['assessment'] or 'distinguish' in h['assessment']
                             for h in rows[source]['review_history']), 'Scientific caveat lost')
    checks.append('earlier_scientific_caveats_retained_under_access_updates')
    exporter.require('resolving' in rows['16']['discrepancies'][0] and
                     'ambiguity remains' in rows['16']['review_history'][0]['discrepancies'][0],
                     'Book identity resolution/history lost')
    checks.append('book_identity_resolution_retains_historical_discrepancy')
    exporter.require(rows['E07']['discrepancies'] and '1980' in rows['E07']['discrepancies'][0],
                     'Supplied reference year discrepancy lost')
    checks.append('supplied_reference_year_discrepancy_retained')
    exporter.require(all(not (e.get('url', '').startswith('https://huggingface.co') and
                      '/resolve/' in e['url']) for r in document['sources'] for e in r['access_evidence']),
                     'Authenticated payload URL exported')
    checks.append('authenticated_reference_receipts_reduced_to_public_citation_and_hashes')
    # Different hash seeds catch accidental set/dict-order dependence in byte output.
    for seed in ('7', '103'):
        result = subprocess.run(['env', 'PYTHONHASHSEED=' + seed, sys.executable,
                                 str(ROOT / 'export_publication_sources.py'), '--check'],
                                capture_output=True, text=True)
        exporter.require(result.returncode == 0, 'Cross-seed deterministic check failed')
    checks.append('deterministic_across_two_python_hash_seeds')
    result = {'schema_version': 1, 'ok': True, 'checks_passed': len(checks), 'checks': checks,
              'coverage': document['coverage'], 'public_export_sha256': hashlib.sha256(public_bytes).hexdigest(),
              'exporter_sha256': hashlib.sha256((ROOT / 'export_publication_sources.py').read_bytes()).hexdigest(),
              'verifier_sha256': hashlib.sha256(Path(__file__).read_bytes()).hexdigest(),
              'limitations': ['Pattern checks supplement an explicit field allowlist and frozen input hashes; they are not a universal secret detector.',
                             'Source access and review grades are inherited from the retained scholarly audit; this exporter does not reread scientific texts.',
                             'No official task payloads, solver outputs or grader content were accessed for these checks.']}
    print(json.dumps(result, indent=2, sort_keys=True))


if __name__ == '__main__':
    main()
