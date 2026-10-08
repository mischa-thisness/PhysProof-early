#!/usr/bin/env python3
"""Compare an exported proof to the immutable s920 statement baseline.

This wrapper checks the reference hash before invoking the reviewed Comparator
frontend. It never compiles project sources, refreshes the baseline, or downloads
tools. See META/openai-math-review-2026-10-06/comparator/README.md.
"""
import argparse
import hashlib
import json
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MANIFEST = ROOT / 'META/openai-math-review-2026-10-06/comparator/manifest.json'

def sha256(path):
    with Path(path).open('rb') as stream:
        return hashlib.file_digest(stream, 'sha256').hexdigest()

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--reference', required=True, type=Path)
    parser.add_argument('--candidate', required=True, type=Path)
    parser.add_argument('--replay', required=True, type=Path,
                        help='Reviewed export-replay executable built as documented')
    args = parser.parse_args()
    manifest = json.loads(MANIFEST.read_text())
    actual = sha256(args.reference)
    if actual != manifest['reference_export_sha256']:
        parser.error('Reference export differs from the frozen, reviewed SHA-256; refusing replay')
    candidate_hash = sha256(args.candidate)
    print('Frozen reference SHA-256: ' + actual, flush=True)
    print('Candidate SHA-256: ' + candidate_hash, flush=True)
    proc = subprocess.run([str(args.replay.resolve()), str(args.reference.resolve()),
                           str(args.candidate.resolve()), *manifest['targets']], check=False)
    return proc.returncode

if __name__ == '__main__':
    raise SystemExit(main())
