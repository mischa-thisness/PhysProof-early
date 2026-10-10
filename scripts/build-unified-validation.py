#!/usr/bin/env python3
"""Source-derived catalogue for /validation and the Atlas.

Registration, authored trail review, and local compilation are independent facts.
File-local joins prevent an identically named datum elsewhere gaining coverage.
Neither a name ending in _matches_derived nor a green metadata flag is a review.
"""
import argparse
import hashlib
import importlib.util
import json
import re
from bisect import bisect_right
from collections import Counter
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
REVIEW = Path('data/validation-trails.json')
EVIDENCE_REVIEW = Path('data/validation-evidence-reviews.json')
ANNOTATION_KEYS = 'name lean_def source_path value uncertainty unit theory_bound theory_bound_name pass lab year reference doi'.split()
OUTPUT = Path('dashboard/src/data/unified-validation.json')
RECEIPT = Path('META/hydrogen-recoil-936/integration/build.json')
RECEIPT_INDEX = Path('data/validation-build-receipts.json')
CHECKPOINT = Path('.state/stamps/unified-validation-build-input.json')


def module(name, file):
    spec = importlib.util.spec_from_file_location(name, ROOT / file)
    result = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(result)
    return result


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def fingerprint(root):
    # A local source-tree receipt, not an independent replay or publication receipt.
    config = 'lakefile.lean' if (root / 'lakefile.lean').exists() else 'lakefile.toml'
    files = sorted(root.glob('PhysProof/**/*.lean')) + [root / p for p in
        ['PhysProof.lean', config, 'lake-manifest.json', 'lean-toolchain']]
    return hashlib.sha256(''.join(str(p.relative_to(root)) + ':' + sha(p) + '\n'
                                  for p in files).encode()).hexdigest()


def build_receipt(root, source_hash):
    paths = json.loads((root / RECEIPT_INDEX).read_text()) if (root / RECEIPT_INDEX).exists() else [str(RECEIPT)]
    receipts = [(p, json.loads((root / p).read_text())) for p in paths if (root / p).exists()]
    # Preserve historical receipts. Only a successful build of these sources
    # with its retained log bytes may supply the current local-build label.
    for path, receipt in sorted(receipts, key=lambda p: p[1].get('checked_at', ''), reverse=True):
        log = root / receipt.get('log', '')
        if (receipt.get('exit_code') == 0 and receipt.get('source_fingerprint') == source_hash
                and log.is_file() and sha(log) == receipt.get('log_sha256')):
            return path, receipt, True
    return (*receipts[0], False) if receipts else (None, None, False)


def review_current(root, review):
    return bool(review.get('inputs')) and all(
        (root / p).is_file() and sha(root / p) == h for p, h in review['inputs'].items())


def evidence_reviews(root, rows, authored):
    """Join the exact row, bind its annotation and every cited source file.

    A provenance audit is deliberately independent of a derivation review.
    Changed evidence retains a dated note but can never keep a current badge.
    """
    if authored.get('schema_version') != 1:
        raise ValueError('Unsupported evidence audit schema')
    actual = {(r['source_path'], r['name'], r['lean_def']): r for r in rows}
    result = {}
    for audit in authored['reviews']:
        key = (audit['source_path'], audit['name'], audit['lean_def'])
        if key not in actual or key in result:
            raise ValueError(f'Missing or duplicate evidence audit row: {key}')
        required = {audit['source_path']} | {s['file'] for s in audit['steps']}
        if not required.issubset(audit['inputs']):
            raise ValueError(f'Evidence audit omits a cited source hash: {key}')
        if set(audit['annotation']) != set(ANNOTATION_KEYS):
            raise ValueError(f'Incomplete audit annotation: {key}')
        current = review_current(root, audit) and audit['annotation'] == {
            k: actual[key].get(k) for k in ANNOTATION_KEYS}
        result[key] = dict(audit, current=current)
    return result


def join_claims(rows, scanned):
    claims = {}
    identities = Counter((r['source_path'], r['lean_def'].split('.')[-1]) for r in rows)
    for kind, entries in [('prediction', scanned['predictions']),
                          ('band', scanned['bands']), ('refutation', scanned['refutations'])]:
        for entry in entries:
            if entry.get('skipped'):
                continue
            inst = scanned['instances'].get(entry.get('alpha'), {})
            name = entry.get('measurement') or inst.get('measurement')
            if not name:
                continue
            key = (entry['file'], name.split('.')[-1])
            claims.setdefault(key, []).append(dict(entry, kind=kind,
                bound=entry.get('bound') or inst.get('bound_raw')))
    # A parameterized declaration shared by multiple rows needs an explicit
    # argument-aware join. Until then, do not infer coverage from its bare name.
    return {row['id']: (claims.get((row['source_path'], row['lean_def'].split('.')[-1]), [])
            if identities[(row['source_path'], row['lean_def'].split('.')[-1])] == 1 else [])
            for row in rows}


def build(root=ROOT):
    omnibus = module('validation_omnibus', 'scripts/generate-validation-omnibus.py')
    benchmark = module('validation_benchmark', 'scripts/extract-experiment-benchmark.py')
    benchmark.PROJECT_DIR = str(root)
    scanned = omnibus.scan(root / 'PhysProof/Validation', root)
    raw_rows = benchmark.extract_benchmark()['experiments']
    rows = [dict(r, id=r['lean_def'] + '-' + hashlib.sha256((r['source_path'] + '\0' + r['name']).encode()).hexdigest()[:8])
            for r in raw_rows]
    if len({r['id'] for r in rows}) != len(rows):
        raise ValueError('Duplicate source-file + benchmark-row identity')
    joined = join_claims(rows, scanned)
    audits = evidence_reviews(root, rows, json.loads((root / EVIDENCE_REVIEW).read_text()))
    sources = {}

    def declarations(file):
        if file not in sources:
            src = omnibus._strip_comments((root / file).read_text())
            decls = []
            positions, namespaces, stack = [-1], [''], []
            for event in re.finditer(r'^[ \t]*(namespace|end)[ \t]+([\w.]+)', src, re.M):
                parts = event[2].split('.')
                if event[1] == 'namespace':
                    stack.extend(parts)
                elif stack[-len(parts):] == parts:
                    del stack[-len(parts):]
                positions.append(event.start())
                namespaces.append('.'.join(stack))
            for match in re.finditer(r'^[ \t]*(?:(?:noncomputable|private|protected)[ \t]+)*(?:def|theorem|lemma|structure|inductive)[ \t]+([\w.\']+)', src, re.M):
                name = match[1]
                ns = namespaces[bisect_right(positions, match.start()) - 1]
                full = name if name.startswith('PhysProof.') else (ns + '.' if ns else '') + name
                # Point to the name, not whitespace captured by the declaration regex.
                decls.append(dict(name=full, file=file, line=src[:match.start(1)].count('\n') + 1))
            sources[file] = decls
        return sources[file]

    def anchor(file, name):
        candidates = [d for d in declarations(file) if d['name'] == name or
                      d['name'].removeprefix('PhysProof.') == name]
        if not candidates:
            candidates = [d for d in declarations(file) if d['name'].split('.')[-1] == name]
        if len(candidates) != 1:
            raise ValueError(f'Unresolved or ambiguous declaration: {file}: {name}')
        return dict(candidates[0])

    authored = json.loads((root / REVIEW).read_text())
    reviews = authored['trails']
    review_by_key = {}
    for review in reviews:
        for name in review['measurements']:
            key = (review['file'], name)
            if key in review_by_key:
                raise ValueError(f'Duplicate review: {key}')
            review_by_key[key] = review
    actual_keys = {(r['source_path'], r['lean_def']) for r in rows}
    if set(review_by_key) - actual_keys:
        raise ValueError('Authored review points to a missing benchmark row')

    hub = anchor('PhysProof/Validation/Unified.lean', 'PhysProof.unified_validation_with_finite_mass')
    for row in rows:
        audit = audits.get((row['source_path'], row['name'], row['lean_def']))
        if audit:
            row['evidence_audit'] = {k: audit[k] for k in
                ['author', 'date', 'title', 'finding', 'check', 'limits', 'next_action',
                 'annotation', 'current', 'primary_sources']}
            row['evidence_audit']['steps'] = [dict(anchor(s['file'], s['name']), label=s['label'])
                                             for s in audit['steps']]
        try:
            row['measurement'] = anchor(row['source_path'], row['lean_def'])
        except ValueError:
            # Some @experiment rows name an imported parameterized formula, not
            # a local Measurement. Link the annotation without inventing a decl.
            raw = (root / row['source_path']).read_text()
            match = re.search(r'lean_def:\s*' + re.escape(row['lean_def']) + r'\b', raw)
            row['measurement'] = dict(name=row['lean_def'], file=row['source_path'],
                line=raw[:match.start()].count('\n') + 1 if match else 1, reference_only=True)
        row['claims'] = [dict(anchor(c['file'], c['theorem']), kind=c['kind'], bound=c['bound'])
                         for c in joined[row['id']]]
        row['registered'] = any(c['kind'] != 'refutation' for c in row['claims'])
        # Preserve the original flag but name it so it cannot masquerade as proof evidence.
        row['metadata_pass'] = row.pop('pass', None)
        row.pop('sorry_free', None)  # A file-level scan is not theorem closure evidence.
        row['source_leads'] = [d for d in declarations(row['source_path'])
                               if '_matches_derived' in d['name']]
        row['review_status'] = 'unreviewed'
        row['trail'] = []
        review = review_by_key.get((row['source_path'], row['lean_def']))
        if review:
            row['review_status'] = 'reviewed_bound' if review_current(root, review) else 'stale_review'
            row['review'] = {k: review[k] for k in ['author', 'date', 'claim', 'inputs_note', 'limits']}
            row['trail'] = [dict(anchor(s['file'], s['name']), role=s['role'], label=s['label'])
                            for s in review['steps']]
        row['trail'].append(dict(row['measurement'], role='observation', label='Benchmark annotation' if
            row['measurement'].get('reference_only') else 'Recorded input'))
        if row['claims']:
            claim = next((c for c in row['claims'] if c['kind'] != 'refutation'), row['claims'][0])
            row['trail'].append(dict(claim, role='comparison', label='Registered comparison' if
                                     claim['kind'] != 'refutation' else 'Registered refutation'))
            row['trail'].append(dict(hub, role='assembly', label='Single theorem'))

    certificate = authored['chsh_certificate']
    members = []
    for item in certificate['measurements']:
        matches = [r for r in rows if r['source_path'] == item['file'] and r['lean_def'] == item['name']]
        if len(matches) != 1:
            raise ValueError(f'Ambiguous CHSH certificate member: {item}')
        members.append(matches[0]['id'])
    if len(members) != len(set(members)):
        raise ValueError('Duplicate CHSH certificate member')
    certificate = dict(title=certificate['title'], rows=members,
        current=review_current(root, certificate),
        theorem=anchor(certificate['file'], certificate['theorem']),
        radius_theorem=anchor(certificate['file'], certificate['radius_theorem']),
        numerator=certificate['numerator'], denominator=certificate['denominator'])
    source_hash = fingerprint(root)
    receipt_path, receipt, matching = build_receipt(root, source_hash)
    return dict(schema_version=1, source_fingerprint=source_hash, hub=hub,
        scope='Registered comparisons and refutations, with derived CHSH, Mermin and classical-intensity bounds and logarithmic coding references, plus hydrogen correction budgets, a radial-equation derivation of the one-body Dirac correction, and a signed displayed finite-mass correction that still fails the recorded intervals. Measurements remain external inputs. Universal physical derivation remains open.',
        chsh_certificate=certificate,
        counts=dict(rows=len(rows), registered=sum(r['registered'] for r in rows),
            reviewed=sum(r['review_status'] == 'reviewed_bound' for r in rows),
            source_audited=sum(bool(r.get('evidence_audit', {}).get('current')) for r in rows),
            predictions=sum(not r.get('skipped') for r in scanned['predictions']),
            bands=len(scanned['bands']), refutations=len(scanned['refutations']),
            domains=dict(Counter(r['domain'] for r in rows))),
        verification=dict(local_build=matching, receipt=receipt_path,
                          checked_at=receipt.get('checked_at') if matching else None,
                          scope='Local full Lean build; no independent replay attested.' if matching else
                          'Source snapshot. No matching local full-build receipt.'),
        rows=rows)


def record_build(root):
    log = root / '.last-build-output'
    checkpoint = json.loads((root / CHECKPOINT).read_text())
    if checkpoint['source_fingerprint'] != fingerprint(root):
        raise ValueError('Sources changed since the build checkpoint')
    if log.stat().st_mtime_ns < checkpoint['created_ns']:
        raise ValueError('The full build predates the checkpoint')
    if (root / '.last-build-output.exit').read_text().strip() != '0':
        raise ValueError('The last wrapper build did not succeed')
    if (root / '.last-build-output.target').read_text().strip():
        raise ValueError('A full wrapper build is required')
    inputs = list(root.glob('PhysProof/**/*.lean')) + [root / 'PhysProof.lean']
    if max(p.stat().st_mtime for p in inputs) > log.stat().st_mtime:
        raise ValueError('Sources changed after the build log')
    saved = root / RECEIPT.parent / 'lean-build.log'
    saved.parent.mkdir(parents=True, exist_ok=True)
    full_log = log.read_bytes()
    saved.write_bytes(b'Local full-build log excerpt; the receipt records the full log hash.\n' +
                     b'\n'.join(full_log.splitlines()[-120:]) + b'\n')
    receipt = dict(exit_code=0, command='bash scripts/lake-build.sh', author='Codex',
        checked_at=datetime.now(timezone.utc).isoformat(), source_fingerprint=fingerprint(root),
        log=str(saved.relative_to(root)), log_sha256=sha(saved),
        full_log_sha256=hashlib.sha256(full_log).hexdigest(),
        scope='Local source-tree evidence, not an independent exact-commit replay.')
    (root / RECEIPT).write_text(json.dumps(receipt, indent=2) + '\n')


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--record-build', action='store_true')
    parser.add_argument('--begin-build', action='store_true')
    parser.add_argument('--check', action='store_true')
    args = parser.parse_args()
    if args.begin_build:
        import time
        path = ROOT / CHECKPOINT
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(json.dumps(dict(source_fingerprint=fingerprint(ROOT), created_ns=time.time_ns())))
        print('Recorded source fingerprint for the next full build.')
        raise SystemExit(0)
    if args.record_build:
        record_build(ROOT)
    result = build()
    encoded = json.dumps(result, ensure_ascii=False, indent=2) + '\n'
    output = ROOT / OUTPUT
    if args.check:
        if not output.exists() or output.read_text() != encoded:
            raise SystemExit('Unified validation catalogue is stale; regenerate it.')
    else:
        output.parent.mkdir(parents=True, exist_ok=True)
        output.write_text(encoded)
    print('Unified validation:', json.dumps(result['counts']),
          '| local build:', result['verification']['local_build'])
