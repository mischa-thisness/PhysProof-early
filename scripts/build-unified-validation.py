#!/usr/bin/env python3
"""Source-derived catalogue for /validation and the Atlas.

Registration, authored trail review, and local compilation are independent facts.
File-local joins prevent an identically named datum elsewhere gaining coverage.
Neither a name ending in _matches_derived nor a green metadata flag is a review.
"""
import argparse
import fcntl
import hashlib
import importlib.util
import json
import os
import re
import shlex
import tempfile
import time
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


LEAN_SOURCES = module('_lean_sources', 'scripts/_lean_sources.py')


def build_inputs(root):
    # Project and vendored sources from the shared list (scripts/_lean_sources.py),
    # so an edit to vendor/*.lean invalidates the receipt like any PhysProof edit.
    config = 'lakefile.lean' if (root / 'lakefile.lean').exists() else 'lakefile.toml'
    sources = [p for p in LEAN_SOURCES.project_sources(root) + LEAN_SOURCES.vendored_sources(root)
               if p.parent != root]
    return sources + [root / p for p in
        ['PhysProof.lean', config, 'lake-manifest.json', 'lean-toolchain']]


def fingerprint(root):
    # A local source-tree receipt, not an independent replay or publication receipt.
    files = build_inputs(root)
    return hashlib.sha256(''.join(str(p.relative_to(root)) + ':' + sha(p) + '\n'
                                  for p in files).encode()).hexdigest()


def safe_evidence_path(root, value):
    """Only repository-relative evidence, without traversal or symlinks."""
    if not isinstance(value, str) or not value:
        return None
    relative = Path(value)
    if relative.is_absolute() or '..' in relative.parts:
        return None
    if any(part == '.git' or part == '.env' or part.startswith('.env.') for part in relative.parts):
        return None
    path = root
    for part in relative.parts:
        path = path / part
        if path.is_symlink():
            return None
    return relative.as_posix()


def receipt_paths(root):
    if safe_evidence_path(root, str(RECEIPT_INDEX)) is None:
        return []
    try:
        paths = json.loads((root / RECEIPT_INDEX).read_text()) if (root / RECEIPT_INDEX).exists() else [str(RECEIPT)]
    except (OSError, ValueError):
        return []
    if not isinstance(paths, list):
        return []
    return sorted({p for value in paths if (p := safe_evidence_path(root, value)) is not None})


def indexed_receipts(root):
    receipts = []
    for path in receipt_paths(root):
        try:
            receipt = json.loads((root / path).read_text())
        except (OSError, ValueError):
            continue
        if isinstance(receipt, dict):
            receipts.append((path, receipt))
    return receipts


def receipt_input_paths(root):
    """Shared producer/checker/sandbox input list; missing paths stay inputs."""
    paths = set(receipt_paths(root))
    if safe_evidence_path(root, str(RECEIPT_INDEX)) is not None:
        paths.add(str(RECEIPT_INDEX))
    for _, receipt in indexed_receipts(root):
        if (log := safe_evidence_path(root, receipt.get('log'))) is not None:
            paths.add(log)
    return sorted(paths)


def full_build_command(command):
    """Accept a full wrapper receipt, including recorded env/clean prefixes."""
    if not isinstance(command, str):
        return False
    try:
        lexer = shlex.shlex(command, posix=True, punctuation_chars=';')
        lexer.whitespace_split = True
        tokens = list(lexer)
    except ValueError:
        return False
    if ';' in tokens:
        tokens = tokens[len(tokens) - tokens[::-1].index(';'):]
    while tokens and re.fullmatch(r'[A-Za-z_][A-Za-z0-9_]*=.*', tokens[0]):
        tokens.pop(0)
    return tokens == ['bash', 'scripts/lake-build.sh']


def build_receipt(root, source_hash):
    receipts = indexed_receipts(root)
    # Preserve historical receipts. Only a successful build of these sources
    # with its retained log bytes may supply the current local-build label.
    for path, receipt in sorted(receipts, key=lambda p: str(p[1].get('checked_at') or ''), reverse=True):
        log_path = safe_evidence_path(root, receipt.get('log'))
        try:
            matches = (type(receipt.get('exit_code')) is int and receipt['exit_code'] == 0
                       and full_build_command(receipt.get('command'))
                       and receipt.get('source_fingerprint') == source_hash
                       and log_path is not None and (root / log_path).is_file()
                       and sha(root / log_path) == receipt.get('log_sha256'))
        except OSError:
            matches = False
        if matches:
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

    hub = anchor('PhysProof/Validation/Unified.lean', 'PhysProof.unified_validation_with_quantum_protocols')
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
        scope='Registered comparisons and refutations, with reviewed finite-model bounds and specified-formula enclosures. These include CHSH, Mermin and classical-intensity bounds, logarithmic coding references, the sharp six-Pauli-input classical teleportation ceiling, the sharp single-use zero-error four-message superdense-coding bound, the finite-state Margolus-Levitin bound with an attaining state, the universal CPTP one-to-two-qubit cloning optimum, and a precise enclosure of the specified BCS formula. The separate finite HOM state derivation establishes interference and polarization-overlap dependence; it does not promote the externally supplied HOM observation windows to derived bounds. Hydrogen correction budgets, the radial-equation one-body Dirac correction, and the signed displayed finite-mass correction remain available; the latter still fails the recorded intervals. Measurements remain external inputs. Reviewed mathematical results do not add observations, authenticate sources or establish that an apparatus realizes a model. Universal physical derivation remains open.',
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


def local_path(root, path):
    """Use the reader's path policy before any receipt-writer filesystem access."""
    root = root.resolve()
    relative = Path(path)
    if relative.is_absolute():
        try:
            relative = relative.relative_to(root)
        except ValueError as error:
            raise ValueError(f'Evidence path must be inside the checkout: {path}') from error
    if safe_evidence_path(root, relative.as_posix()) is None:
        raise ValueError(f'Evidence path must be inside the checkout without traversal, '
                         f'symlinks, Git metadata or environment files: {path}')
    result = root / relative
    if not result.is_relative_to(root):
        raise ValueError(f'Evidence path must be inside the checkout: {path}')
    return result


def begin_build(root, checkpoint_path=CHECKPOINT):
    path = local_path(root, checkpoint_path)
    path.parent.mkdir(parents=True, exist_ok=True)
    # The default stamp is disposable local state. An explicitly retained
    # checkpoint is create-only, just like the receipt it will support.
    mode = 'w' if path == root.resolve() / CHECKPOINT else 'x'
    with path.open(mode) as output:
        output.write(json.dumps(dict(source_fingerprint=fingerprint(root), created_ns=time.time_ns())) + '\n')


def record_build(root, receipt_path, log_path=Path('.last-build-output'),
                 checkpoint_path=CHECKPOINT, saved_log_path=None):
    """Create a new receipt and then register it, preserving all earlier evidence.

    --log selects the wrapper's input log and its .exit/.target sidecars.
    Its bytes are copied, create-only, to --saved-log (default: lean-build.log
    beside the receipt). When both paths are identical the retained input is
    read in place and never rewritten. This is local build evidence only.
    """
    root = root.resolve()
    destination = local_path(root, receipt_path)
    log = local_path(root, log_path)
    saved = local_path(root, saved_log_path or destination.parent / 'lean-build.log')
    checkpoint_file = local_path(root, checkpoint_path)
    index = local_path(root, RECEIPT_INDEX)
    build_lock_path = local_path(root, '.lake-build.lock')
    lock_path = local_path(root, '.state/cache/validation-build-receipts.lock')
    exit_file = local_path(root, Path(str(log) + '.exit'))
    target_file = local_path(root, Path(str(log) + '.target'))
    if destination in (saved, log, checkpoint_file, index, build_lock_path, lock_path,
                       exit_file, target_file):
        raise ValueError('Receipt, log, checkpoint and index paths must be distinct')
    if destination.exists() or destination.is_symlink():
        raise ValueError(f'Refusing to overwrite a retained receipt: {destination}')
    if saved != log and (saved.exists() or saved.is_symlink()):
        raise ValueError(f'Refusing to overwrite a retained log: {saved}')
    if saved in (checkpoint_file, index, build_lock_path, lock_path, exit_file, target_file):
        raise ValueError('Retained log must be distinct from the checkpoint and index')

    # Cooperate with the wrapper lock: an unfinished build cannot inherit an
    # earlier success sidecar, and its log cannot change while we retain it.
    with build_lock_path.open('a') as build_lock:
        try:
            fcntl.flock(build_lock, fcntl.LOCK_SH | fcntl.LOCK_NB)
        except BlockingIOError as error:
            raise ValueError('A wrapper build is still running') from error
        checkpoint = json.loads(checkpoint_file.read_text())
        created_ns = checkpoint.get('created_ns')
        if type(created_ns) is not int or created_ns <= 0:
            raise ValueError('Invalid build checkpoint timestamp')
        source_hash = fingerprint(root)
        if checkpoint.get('source_fingerprint') != source_hash:
            raise ValueError('Sources changed since the build checkpoint')
        if exit_file.read_text().strip() != '0':
            raise ValueError('The last wrapper build did not succeed')
        if target_file.read_text().strip():
            raise ValueError('A full wrapper build is required')
        if min(p.stat().st_mtime_ns for p in (log, target_file, exit_file)) < created_ns:
            raise ValueError('The full build predates the checkpoint')
        if max(p.stat().st_mtime_ns for p in build_inputs(root)) > log.stat().st_mtime_ns:
            raise ValueError('Sources changed after the build log')
        full_log = log.read_bytes()
        if not full_log:
            raise ValueError('The wrapper build log is empty')
        if fingerprint(root) != source_hash:
            raise ValueError('Sources changed while recording the build')
        # Record the seat that ran the build; unknown attribution stays unknown
        # (docs/SESSION-CONTINUITY.md) rather than defaulting to one seat.
        author = os.environ.get('PHYSPROOF_AGENT', '').strip() or 'unrecorded'
        receipt = dict(exit_code=0, command='bash scripts/lake-build.sh', author=author,
            checked_at=datetime.now(timezone.utc).isoformat(), source_fingerprint=source_hash,
            log=str(saved.relative_to(root)), log_sha256=hashlib.sha256(full_log).hexdigest(),
            full_log_sha256=hashlib.sha256(full_log).hexdigest(),
            scope='Local source-tree evidence, not an independent exact-commit replay.')

        # Serialize index appenders independently of atomic replacement of the
        # JSON file. Failures before a complete receipt never change the index.
        lock_path.parent.mkdir(parents=True, exist_ok=True)
        with lock_path.open('a') as index_lock:
            fcntl.flock(index_lock, fcntl.LOCK_EX)
            paths = json.loads(index.read_text()) if index.exists() else (
                [str(RECEIPT)] if (root / RECEIPT).exists() else [])
            if not isinstance(paths, list) or any(not isinstance(p, str) for p in paths):
                raise ValueError('Invalid validation build receipt index')
            relative_destination = str(destination.relative_to(root))
            if relative_destination in paths:
                raise ValueError(f'Receipt path is already registered: {relative_destination}')
            saved.parent.mkdir(parents=True, exist_ok=True)
            if saved != log:
                with saved.open('xb') as retained:
                    retained.write(full_log)
            destination.parent.mkdir(parents=True, exist_ok=True)
            with destination.open('x') as retained:
                retained.write(json.dumps(receipt, indent=2) + '\n')
            index.parent.mkdir(parents=True, exist_ok=True)
            temporary = None
            try:
                with tempfile.NamedTemporaryFile(mode='w', dir=index.parent, delete=False) as output:
                    temporary = Path(output.name)
                    output.write(json.dumps(paths + [relative_destination], indent=2) + '\n')
                os.replace(temporary, index)
            finally:
                if temporary is not None and temporary.exists():
                    temporary.unlink()
    return receipt


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument('--record-build', action='store_true')
    mode.add_argument('--begin-build', action='store_true')
    mode.add_argument('--check', action='store_true')
    parser.add_argument('--receipt', type=Path, help='New receipt path; required with --record-build')
    parser.add_argument('--log', type=Path, default=Path('.last-build-output'),
                        help='Wrapper log, with matching .exit and .target sidecars')
    parser.add_argument('--saved-log', type=Path,
                        help='New retained log path (default: lean-build.log beside receipt)')
    parser.add_argument('--checkpoint', type=Path, default=CHECKPOINT,
                        help='Source checkpoint written before running the full wrapper build')
    args = parser.parse_args()
    if args.record_build and args.receipt is None:
        parser.error('--record-build requires --receipt pointing to a new receipt')
    if (args.receipt is not None or args.saved_log is not None) and not args.record_build:
        parser.error('--receipt and --saved-log require --record-build')
    if args.begin_build:
        begin_build(ROOT, args.checkpoint)
        print('Recorded source fingerprint for the next full build.')
        raise SystemExit(0)
    if args.record_build:
        record_build(ROOT, args.receipt, args.log, args.checkpoint, args.saved_log)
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
