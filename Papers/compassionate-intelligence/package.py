#!/usr/bin/env python3
"""Package the review artifacts and exact formal overlay without build caches."""
from pathlib import Path
import hashlib
import json
import zipfile

HERE = Path(__file__).resolve().parent
REPO = HERE.parents[1]
PREFIX = 'compassionate-intelligence-review'


def main():
    files = {}
    excluded = {'main.pdf', 'main.log', 'figures-preview.tex',
                'figures-preview.pdf', 'figures-preview.log'}
    for path in HERE.rglob('*'):
        if not path.is_file() or '__pycache__' in path.parts:
            continue
        if path.name in excluded or path.suffix == '.zip':
            continue
        files[path.relative_to(REPO).as_posix()] = path.read_bytes()
    meta = REPO / 'META/compassionate-intelligence-paper'
    for path in meta.rglob('*'):
        if path.is_file():
            files[path.relative_to(REPO).as_posix()] = path.read_bytes()
    receipt = json.loads((meta / 'verification/receipt.json').read_text())
    for name, expected in receipt['source_files'].items():
        data = (REPO / name).read_bytes()
        if hashlib.sha256(data).hexdigest() != expected:
            raise SystemExit(f'Formal source changed after verification: {name}')
        files[name] = data
    for name in ('BayesMixture.lean', 'CuriosityRewards.lean'):
        path = REPO / 'PhysProof/Foundations/InformationTheory' / name
        files[path.relative_to(REPO).as_posix()] = path.read_bytes()
    files['README.md'] = (HERE / 'PACKAGE-README.md').read_bytes()
    sums = ''.join(f'{hashlib.sha256(data).hexdigest()}  {name}\n'
                   for name, data in sorted(files.items()))
    files['SHA256SUMS'] = sums.encode()
    output = HERE / 'compassionate-intelligence-review-bundle.zip'
    with zipfile.ZipFile(output, 'w', compression=zipfile.ZIP_DEFLATED) as archive:
        for name, data in sorted(files.items()):
            archive.writestr(f'{PREFIX}/{name}', data)
    with zipfile.ZipFile(output) as archive:
        if archive.testzip() is not None:
            raise SystemExit('Archive integrity check failed.')
        for name, data in files.items():
            if archive.read(f'{PREFIX}/{name}') != data:
                raise SystemExit(f'Archive readback mismatch: {name}')
    print(json.dumps({'archive': str(output), 'files': len(files),
                      'bytes': output.stat().st_size,
                      'sha256': hashlib.sha256(output.read_bytes()).hexdigest(),
                      'readback': 'all entries match source bytes'}, indent=2))


if __name__ == '__main__':
    main()
