#!/usr/bin/env python3
"""Deterministic, allowlisted public projection of the three frozen source ledgers.

Reads only the named audit JSON inputs; never opens cached bodies, dataset files,
solver outputs, graders, environment variables, or network connections.
Run with --check to compare the committed export without writing anything.
"""
import argparse
import collections
import hashlib
import ipaddress
import json
from pathlib import Path
import re
from urllib.parse import parse_qsl, unquote, urlsplit

ROOT = Path(__file__).resolve().parent
OUTPUT = 'publication-source-audit.json'
PINNED_INPUTS = {
    'source-audit-ledger.json': '8f9f704ae3b0030a428ba000f59a64617f2b2a8f3f8436094cfc4814884ef603',
    'gapfill-ledger.json': '815067f93b37b08bda1cc2ffef1c0e58aa7b5db7c679be37fef8056910aca1a5',
    'environment-source-ledger.json': '0c3fd36ce6bfb70520c0eb0f98184eb1b6e700e46c13e377befa9023d189a069',
}
CATEGORIES = {
    'scoped_primary_text': 'scoped_primary_text',
    'primary_text_via_web': 'scoped_primary_text',
    'partial_primary_preview': 'partial_book_preview',
    'metadata_and_abstract': 'unavailable_article_body',
    'metadata_only': 'unavailable_article_body',
    'dataset_reference_subset': 'limited_dataset_entry',
}
EXPECTED = {'scoped_primary_text': 66, 'partial_book_preview': 1,
            'unavailable_article_body': 2, 'limited_dataset_entry': 1}
ROW_KEYS = {'source_id', 'numbered_reference', 'citation_as_printed', 'cited_urls',
            'primary_url', 'primary_metadata', 'bibliographic_identity_check', 'role',
            'coverage_category', 'review', 'scope', 'assessment', 'discrepancies',
            'independent_result_replication', 'review_history', 'access_evidence'}
HISTORY_KEYS = {'stage', 'review', 'scope', 'assessment', 'discrepancies',
                'independent_result_replication'}
META_KEYS = {'title', 'authors', 'date', 'doi', 'container', 'page'}
ACCESS_KEYS = {'stage', 'kind', 'url', 'http_status', 'retrieved_utc',
               'retrieval_content_sha256', 'text_sha256', 'bytes', 'format',
               'rejection_reason', 'limitation'}
FORBIDDEN_KEYS = {'private_cache', 'text_path', 'source_path', 'stdout', 'stderr',
                  'extraction_stderr', 'authorization', 'token', 'access_token',
                  'api_key', 'raw_body', 'body', 'instruction', 'solution', 'grader',
                  'command', 'environment', 'logs'}
ALLOWED_QUERY = {'query', 'format', 'doi', 'forcedownload', 'aid', 'series', 'vol'}
SENSITIVE = re.compile(
    r'(?i)(?:/(?:home|tmp|root|Users|private|var|mnt|etc|opt|run|usr|proc|dev|boot|media|Volumes)/|(?:^|\s)[A-Z]:[\\/]|'
    r'file://|Bearer\s+\S+|\b(?:hf_|sk-|gh[pousr]_|github_pat_)[A-Za-z0-9_-]{12,}|'
    r'-----BEGIN (?:[A-Z ]*PRIVATE KEY)|'
    r'(?:access[_-]?token|api[_-]?key|authorization|password)\s*[:=])')


def digest(data):
    return hashlib.sha256(data).hexdigest()


def require(condition, message):
    if not condition:
        raise ValueError(message)


def decoded_text(value):
    for _ in range(8):
        decoded = unquote(value)
        if decoded == value:
            return value
        value = decoded
    raise ValueError('Excessive URL-encoding depth')


def public_url(value):
    u = urlsplit(value)
    require(u.scheme in ('http', 'https') and u.hostname, 'Non-public URL scheme/host')
    require(not u.username and not u.password, 'Credentials in URL')
    require('%' not in u.netloc and not u.hostname.endswith('.'), 'Noncanonical URL hostname')
    require(u.hostname not in ('localhost', 'localhost.localdomain') and
            '.' in u.hostname and not u.hostname.endswith(('.local', '.internal', '.localhost')),
            'Local URL host')
    try:
        address = ipaddress.ip_address(u.hostname)
    except ValueError:
        require(not re.fullmatch(r'(?:0[xX][0-9a-fA-F]+|[0-9]+)(?:\.(?:0[xX][0-9a-fA-F]+|[0-9]+))*', u.hostname),
                'Noncanonical numeric IP host')
    else:
        require(address.is_global, 'Private/reserved IP in URL')
    require(all(k in ALLOWED_QUERY for k, _ in parse_qsl(u.query, keep_blank_values=True)), 'Unapproved URL query')
    require(not (u.hostname == 'huggingface.co' and
                 ('/resolve/' in decoded_text(u.path) or '/blob/' in decoded_text(u.path))), 'Gated payload URL')
    require(not SENSITIVE.search(decoded_text(value)), 'Sensitive URL text')
    return value


def privacy_scan(value):
    if isinstance(value, dict):
        for key, item in value.items():
            require(key.lower() not in FORBIDDEN_KEYS, 'Forbidden exported key: ' + key)
            privacy_scan(item)
    elif isinstance(value, list):
        for item in value:
            privacy_scan(item)
    elif isinstance(value, str):
        require(not SENSITIVE.search(decoded_text(value)), 'Sensitive text in exported string')
        for url in re.findall(r'https?://[^\s<>"\]]+', value):
            public_url(url.rstrip('.,;'))
        require('tasks-isolated/' not in value and 'tasks-realistic/' not in value,
                'Gated task path in exported string')


def exact_keys(value, expected):
    require(set(value) == expected, 'Unexpected schema keys: ' + repr(set(value) ^ expected))


def validate(document):
    exact_keys(document, {'schema_version', 'audit', 'paper', 'coverage', 'limitations',
                          'provenance', 'sources'})
    exact_keys(document['audit'], {'date', 'model', 'runtime_model', 'reasoning_effort', 'scope'})
    exact_keys(document['paper'], {'version', 'url', 'pdf_sha256'})
    exact_keys(document['coverage'], set(EXPECTED) | {'total_sources', 'numbered_references',
               'appendix_sources', 'locally_hashed_primary_text', 'web_reader_primary_text'})
    exact_keys(document['provenance'], {'source_commit', 'dataset_revision', 'merge_order',
               'exporter', 'exporter_sha256', 'inputs'})
    rows = document['sources']
    require([s['source_id'] for s in rows] ==
            [f'{i:02}' for i in range(1, 62)] + [f'E{i:02}' for i in range(1, 10)],
            'Source identity/order/uniqueness mismatch')
    counts = collections.Counter(s['coverage_category'] for s in rows)
    require(dict(counts) == EXPECTED, 'Coverage category count mismatch')
    require(document['coverage'] == dict(EXPECTED, total_sources=70, numbered_references=61,
            appendix_sources=9, locally_hashed_primary_text=64, web_reader_primary_text=2),
            'Coverage summary mismatch')
    require(sum(s['review'] == 'scoped_primary_text' for s in rows) == 64, 'Hashed count mismatch')
    require([s['source_id'] for s in rows if s['review'] == 'primary_text_via_web'] == ['14', '42'],
            'Web-only sources changed')
    require([s['source_id'] for s in rows if s['coverage_category'] == 'unavailable_article_body']
            == ['12', '60'], 'Unavailable sources changed')
    for row in rows:
        exact_keys(row, ROW_KEYS)
        require(row['numbered_reference'] == (not row['source_id'].startswith('E')), 'Reference class')
        require(row['coverage_category'] == CATEGORIES[row['review']], 'Review/category mismatch')
        require(row['independent_result_replication'] is False, 'Replication overclaim')
        require(row['review_history'][-1]['review'] == row['review'], 'Stale final review')
        for item in row['review_history']:
            exact_keys(item, HISTORY_KEYS)
            require(item['independent_result_replication'] is False, 'Historical replication overclaim')
        for item in row['primary_metadata']:
            require(set(item) <= META_KEYS, 'Unapproved metadata field')
            require(isinstance(item['title'], str), 'Invalid metadata title')
            require(isinstance(item['authors'], list) and
                    all(isinstance(a, str) for a in item['authors']), 'Invalid author list')
            date = item['date']
            if isinstance(date, dict):
                exact_keys(date, {'date-parts'})
                require(isinstance(date['date-parts'], list) and all(
                    isinstance(part, list) and all(type(n) is int for n in part)
                    for part in date['date-parts']), 'Invalid structured date')
            else:
                require(isinstance(date, list) and all(isinstance(d, str) for d in date),
                        'Invalid date list')
        for item in row['access_evidence']:
            require(set(item) <= ACCESS_KEYS, 'Unapproved access field')
            for key in ('retrieval_content_sha256', 'text_sha256'):
                if item.get(key) is not None:
                    require(re.fullmatch('[0-9a-f]{64}', item[key]), 'Invalid digest')
            if item['kind'] == 'web_reader_scoped_text':
                require(item.get('retrieval_content_sha256') is None, 'Invented web-reader body hash')
        public_url(row['primary_url'])
        for url in row['cited_urls']:
            public_url(url)
    for item in document['provenance']['inputs']:
        exact_keys(item, {'name', 'sha256'})
        require(re.fullmatch(r'[A-Za-z0-9_.-]+\.json', item['name']), 'Unsafe provenance filename')
        require(re.fullmatch('[0-9a-f]{64}', item['sha256']), 'Bad provenance hash')
    privacy_scan(document)


def build():
    provenance = {}

    def read(name):
        require(name in PINNED_INPUTS or re.fullmatch(
            r'evidence/(?:web-reader-reviews|supp-paper-pdf|gap-16-preview|'
            r'gap-E0[234]-(?:trieste|nomad|wfu)|environment-E0[1-7])\.json', name),
            'Input is not on the exporter allowlist')
        data = (ROOT / name).read_bytes()
        sha = digest(data)
        if name in PINNED_INPUTS:
            require(sha == PINNED_INPUTS[name], 'Frozen ledger hash changed: ' + name)
        provenance[Path(name).name] = sha
        return json.loads(data)

    baseline = read('source-audit-ledger.json')
    gap = read('gapfill-ledger.json')
    env = read('environment-source-ledger.json')
    require(gap['baseline_ledger_sha256'] == PINNED_INPUTS['source-audit-ledger.json'],
            'Gap-fill baseline mismatch')
    require(env['prior_overlay_sha256'] == PINNED_INPUTS['gapfill-ledger.json'],
            'Environment overlay mismatch')
    web = read('evidence/web-reader-reviews.json')
    paper = read('evidence/supp-paper-pdf.json')
    rows = {}

    def history(row, stage):
        return {'stage': stage, **{k: row[k] for k in HISTORY_KEYS - {'stage'}}}

    def access(item, stage, kind):
        result = {'stage': stage, 'kind': kind}
        for key in ('http_status', 'retrieved_utc', 'text_sha256', 'bytes', 'format', 'rejection_reason'):
            if key in item:
                result[key] = item[key]
        result['url'] = public_url(item.get('requested_url', item.get('url')))
        result['retrieval_content_sha256'] = item.get('sha256', item.get('raw_fulltext_sha256'))
        return result

    for original in baseline['sources']:
        row = {k: original[k] for k in ROW_KEYS - {'coverage_category', 'review_history', 'access_evidence'}}
        row['primary_metadata'] = [{k: m[k] for k in META_KEYS if k in m}
                                   for m in original['primary_metadata']]
        row['review_history'] = [history(row, 'baseline')]
        row['access_evidence'] = [access(r, 'baseline', 'successful_retrieval_artifact')
                                  for r in original['successful_retrievals']]
        row['access_evidence'] += [access(r, 'baseline', 'rejected_retrieval_artifact')
                                   for r in original['rejected_retrievals']]
        if row['source_id'] in ('14', '42'):
            w = next(w for w in web['entries'] if w['source_id'] == row['source_id'])
            row['access_evidence'].append({'stage': 'baseline', 'kind': 'web_reader_scoped_text',
                'url': public_url(w['url']), 'retrieved_utc': web['review_date'],
                'retrieval_content_sha256': None, 'limitation': w['limitation']})
        rows[row['source_id']] = row

    for stage, overlay in (('gap_fill', gap), ('permitted_reference_ingestion', env)):
        for update in overlay['updates']:
            row = rows[update['source_id']]
            require(row['review'] == update['prior_review'], 'Overlay prior-state mismatch')
            for key in ('review', 'scope', 'assessment', 'independent_result_replication'):
                row[key] = update[key]
            if update['source_id'] == '16':
                row['discrepancies'] = ['The bibliography cites the 1991 original; DOI metadata dates '
                    'the electronic publication to 2015. The partial preview confirms the five authors '
                    'and 1991 copyright, resolving the original identity concern; full-book review remains incomplete.']
            if stage == 'permitted_reference_ingestion' and update['source_id'] == 'E07':
                row['discrepancies'] = row['discrepancies'] + [
                    'The supplied reference filename dates the paper to 2011; its title-page publication is 1980.']
            row['review_history'].append(history(row, stage))
            evidence = update.get('new_primary_evidence')
            if not evidence:
                continue
            if stage == 'permitted_reference_ingestion':
                receipt = read(evidence['receipt'])
                require(receipt['raw_sha256'] == evidence['raw_fulltext_sha256'], 'Reference hash mismatch')
                row['access_evidence'].append({'stage': stage,
                    'kind': 'permitted_scholarly_reference_text', 'url': row['primary_url'],
                    'retrieved_utc': receipt['ingested_utc'],
                    'retrieval_content_sha256': receipt['raw_sha256'],
                    'text_sha256': receipt['text_sha256'], 'bytes': receipt['bytes'], 'format': 'pdf',
                    'limitation': 'Authenticated solver-provided scholarly reference; metadata and hashes only. '
                        'The canonical citation URL is shown, not the authenticated retrieval location.'})
            elif evidence['raw_fulltext_sha256'] is None:
                row['access_evidence'].append({'stage': stage, 'kind': 'web_reader_scoped_text',
                    'url': public_url(evidence['url']), 'retrieved_utc': gap['audit_date'],
                    'retrieval_content_sha256': None,
                    'limitation': 'Web-reader text review; no local body hash at this stage.'})
            else:
                receipt = read(evidence['receipt'])
                require(receipt['sha256'] == evidence['raw_fulltext_sha256'], 'Open-copy hash mismatch')
                kind = 'partial_book_preview' if update['source_id'] == '16' else 'scoped_primary_text'
                row['access_evidence'].append(access(receipt, stage, kind))
    for row in rows.values():
        row['coverage_category'] = CATEGORIES[row['review']]
    document = {
        'schema_version': 1,
        'audit': {'date': baseline['audit_date'], 'model': baseline['audit_model'],
                  'runtime_model': 'gpt-6-astra', 'reasoning_effort': 'ultra', 'scope': baseline['scope']},
        'paper': {'version': baseline['paper_version'], 'url': 'https://arxiv.org/abs/2610.16733v1',
                  'pdf_sha256': paper['sha256']},
        'coverage': dict(EXPECTED, total_sources=70, numbered_references=61,
                        appendix_sources=9, locally_hashed_primary_text=64, web_reader_primary_text=2),
        'limitations': [
            'Scoped primary-text review is not verification of every claim or independent scientific replication.',
            'The inventory covers the paper bibliography and explicit appendix sources, not recursive bibliographies.',
            'Review history retains earlier access limitations; the last history entry gives the current status.',
            'Successful retrieval artifacts can be metadata or catalogue responses. Their hashes alone do not establish primary-text access.',
            'The two web-reader-only reviews have no locally retained scientific-body hash.',
            'The dataset entry covers catalogue/intake and permitted scholarly references only; no full-task, answer-key, or grader audit is claimed.',
            'No raw source bodies, gated task payloads, solver outputs, credentials, local paths, or official evaluation feedback are exported.',
            'The full 16-step Hyperresearch pipeline was not executed; this records the actual source audit and focused follow-ups.'
        ],
        'provenance': {'source_commit': 'bdb323e195323e9c8903e3b524e02691bb9428f7',
                       'dataset_revision': env['release'],
                       'merge_order': list(PINNED_INPUTS),
                       'exporter': Path(__file__).name, 'exporter_sha256': digest(Path(__file__).read_bytes()),
                       'inputs': [{'name': k, 'sha256': v} for k, v in sorted(provenance.items())]},
        'sources': list(rows.values()),
    }
    validate(document)
    return document


def serialized(document):
    return (json.dumps(document, ensure_ascii=False, indent=2, sort_keys=True) + '\n').encode()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--check', action='store_true')
    args = parser.parse_args()
    content = serialized(build())
    destination = ROOT / OUTPUT
    if args.check:
        require(destination.read_bytes() == content, 'Committed public export differs from deterministic rebuild')
    else:
        destination.write_bytes(content)
    print(json.dumps({'ok': True, 'mode': 'check' if args.check else 'export',
                      'sources': 70, 'coverage': EXPECTED, 'sha256': digest(content)}))


if __name__ == '__main__':
    main()
