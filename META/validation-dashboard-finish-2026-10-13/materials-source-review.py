#!/usr/bin/env python3
"""Reproduce the scoped materials-guide source review and its negative controls.

This checks source bytes and the guide's build guard. It does not run Lean or
establish an independent kernel replay, experimental result or publication.
"""
import contextlib
import hashlib
import io
import json
import re
import runpy
import shutil
import subprocess
import tempfile
from datetime import datetime, timezone
from pathlib import Path
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[2]
HERE = Path(__file__).resolve().parent
GUIDE = Path('Papers/materials-technology')
QSL = 'PhysProof/Validation/QuantumSpeedLimitTest.lean'
ML_REVISION = '429710016e6ecb25a7711128386193bcd9ec40dc'
BASELINE = '48ee95d0d'
CHSH = ['PhysProof/Validation/QuantumInfo/CHSHCorpusTest.lean',
        'PhysProof/Validation/ParticlePhysics/BellTest.lean',
        'PhysProof/Validation/ParticlePhysics/CHSHLoopholeFreeTest.lean']


def git(*args):
    return subprocess.check_output(['git', *args], cwd=ROOT)


def digest(data):
    return hashlib.sha256(data).hexdigest()


def main():
    content = (ROOT / GUIDE / 'content.json').read_bytes()
    assert content == git('show', 'HEAD:' + str(GUIDE / 'content.json'))
    cases = json.loads(content)['cases']
    old_html = git('show', 'HEAD:' + str(GUIDE / 'index.html')).decode()
    current_html = (ROOT / GUIDE / 'index.html').read_text()
    cards = r'<article class="mp-card".*?</article>'
    assert re.findall(cards, old_html, re.S) == re.findall(cards, current_html, re.S)
    assert len(re.findall(cards, current_html, re.S)) == len(cases) == 6
    audit = json.loads((ROOT / GUIDE / 'claim-audit.json').read_text())
    baseline = git('rev-parse', BASELINE).decode().strip()
    assert audit['source_revision'] == baseline
    assert audit['reviewed'] == '2026-10-10'
    assert audit['source_reviews'][QSL]['revision'] == ML_REVISION
    assert set(audit['source_reviews']) == {QSL}
    files = sorted({a['file'] for c in cases for a in [c, *c['support']]})
    hashes = []
    for file in files:
        current = (ROOT / file).read_bytes()
        old = git('show', baseline + ':' + file)
        revision = ML_REVISION if file == QSL else baseline
        assert current == git('show', revision + ':' + file)
        hashes.append(dict(file=file, source_revision=revision,
                           baseline_sha256=digest(old), current_sha256=digest(current),
                           changed_since_baseline=current != old))
    assert [h['file'] for h in hashes if h['changed_since_baseline']] == [QSL]
    chsh_hashes = {}
    for file in CHSH:
        current = (ROOT / file).read_bytes()
        assert current == git('show', baseline + ':' + file)
        chsh_hashes[file] = digest(current)
    for case in audit['cases']:
        for anchor in [case['anchor'], *case['support']]:
            expected = ML_REVISION if anchor['file'] == QSL else baseline
            assert anchor['source_revision'] == expected
            assert anchor['sha256'] == digest((ROOT / anchor['file']).read_bytes())

    # The fixture uses the real committed Git objects, with a separate copy of
    # every source input and output. No proof source is edited for these tests.
    original_check_output = subprocess.check_output

    def pinned_git(command, **kwargs):
        assert command[0] == 'git'
        return original_check_output(command, **dict(kwargs, cwd=ROOT))

    checks = []
    with tempfile.TemporaryDirectory(prefix='materials-source-review-') as directory:
        fixture = Path(directory)
        for file in {*files, *CHSH, *(str(GUIDE / f) for f in
                    ['build.py', 'content.json', 'template.html'])}:
            destination = fixture / file
            destination.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(ROOT / file, destination)

        def build_fixture():
            with patch('subprocess.check_output', pinned_git), contextlib.redirect_stdout(io.StringIO()):
                runpy.run_path(str(fixture / GUIDE / 'build.py'), run_name='__main__')

        build_fixture()
        checks.append('Exact reviewed baseline and scoped QSL revision build successfully')
        outputs = ['index.html', 'claim-audit.json', 'paper.md']
        saved = {name: (fixture / GUIDE / name).read_bytes() for name in outputs}
        for name in outputs:
            assert saved[name] == (ROOT / GUIDE / name).read_bytes()
        checks.append('Fixture outputs match the regenerated guide exactly')
        for file in [QSL, 'PhysProof/Physics/Quantum/HilbertSpaceQM.lean']:
            path = fixture / file
            original = path.read_bytes()
            path.write_bytes(original + b'\n-- unreviewed source mutation\n')
            try:
                build_fixture()
            except ValueError as error:
                assert str(error) == 'Reviewed source changed: ' + file
            else:
                raise AssertionError('Changed source unexpectedly passed: ' + file)
            assert all((fixture / GUIDE / name).read_bytes() == saved[name] for name in outputs)
            path.write_bytes(original)
            checks.append('Rejected changed source before overwriting outputs: ' + file)

    result = dict(author='Codex validation dashboard worker',
        checked_at=datetime.now(timezone.utc).isoformat(),
        investigation_id='validation-dashboard-finish-2026-10-13',
        reviewed_checkout_head=git('rev-parse', 'HEAD').decode().strip(),
        baseline_source_revision=baseline, scoped_source_revision=ML_REVISION,
        content_sha256=digest(content), application_cards_preserved=len(cases),
        rendered_application_cards_byte_identical=True,
        source_hashes=hashes, chsh_source_hashes=chsh_hashes, checks=checks,
        disposition='The existing Mandelstam-Tamm application card is unchanged. Its '
            'HilbertSpaceQM anchor and all other case sources are byte-identical to the '
            'original review. The changed QSL support file preserves its coefficient '
            'records, distinguishes reference values from observations, and adds the '
            'separately reviewed finite-state Margolus-Levitin result. The guide does '
            'not expand its physics or engineering claim.',
        scope='Source-byte and build-guard review only. No new Lean build, independent '
              'kernel replay, external source authentication or publication.')
    (HERE / 'materials-source-review.json').write_text(json.dumps(result, indent=2) + '\n')
    print(f'PASS: {len(files)} case-source files reviewed; 6 application cards preserved; '
          f'{len(CHSH)} CHSH sources unchanged; both source mutations rejected before output writes.')


if __name__ == '__main__':
    main()
