#!/usr/bin/env python3
"""Regression: one Lean source-root list, and every consumer uses it.

Before scripts/_lean_sources.py, each tool kept its own `PhysProof/` path. The
vendored Lean-QuantumInfo libraries (vendor/lean-quantuminfo, imported by the
root module) were outside the sorry, axiom, compiler-trust and replay
accounting, and two build-input fingerprints disagreed about vendor/*.lean.

These tests pin:
  * the list agrees with the vendored `[[lean_lib]]` entries in lakefile.toml;
  * module-name mapping and classification for project and vendored files;
  * consumers name the shared module instead of a private path list;
  * the Lean ledger's vendored module roots match the Python list.
"""

import importlib.util
import re
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SCRIPTS = ROOT / 'scripts'


def load(name, file):
    spec = importlib.util.spec_from_file_location(name, SCRIPTS / file)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


ls = load('_lean_sources', '_lean_sources.py')


def lakefile_libs(text):
    """(name, srcDir, globs) for every [[lean_lib]] table, without tomllib."""
    libs = []
    for block in re.split(r'^\[\[lean_lib\]\]\s*$', text, flags=re.M)[1:]:
        block = re.split(r'^\[', block, maxsplit=1, flags=re.M)[0]
        name = re.search(r'^name\s*=\s*"([^"]+)"', block, re.M)
        src = re.search(r'^srcDir\s*=\s*"([^"]+)"', block, re.M)
        globs = re.search(r'^globs\s*=\s*\[([^\]]*)\]', block, re.M)
        libs.append((name.group(1) if name else None,
                     src.group(1) if src else '.',
                     re.findall(r'"([^"]+)"', globs.group(1)) if globs else []))
    return libs


class LakefileAgreement(unittest.TestCase):
    def test_vendored_libraries_match_lakefile(self):
        libs = lakefile_libs((ROOT / 'lakefile.toml').read_text(encoding='utf-8'))
        vendored = {(n, s) for n, s, _ in libs if s.startswith('vendor/')}
        expected = {(m, v['src_dir']) for v in ls.VENDORED for m in v['modules']}
        self.assertEqual(vendored, expected)
        for name, src, globs in libs:
            if src.startswith('vendor/'):
                self.assertEqual(globs, [f'{name}.+'],
                                 'vendored_sources() assumes the `<lib>.+` glob')

    def test_project_library_present(self):
        names = {n for n, _, _ in lakefile_libs((ROOT / 'lakefile.toml').read_text(encoding='utf-8'))}
        self.assertIn(ls.PROJECT_MODULE, names)


class TreeBehaviour(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.root = Path(self.tmp.name)
        for rel in ('PhysProof.lean', 'PhysProof/A/B.lean',
                    'vendor/lean-quantuminfo/QuantumInfo/X/Y.lean',
                    'vendor/lean-quantuminfo/ClassicalInfo/Z.lean',
                    'vendor/lean-quantuminfo/README.lean',
                    'Other/Ignored.lean'):
            p = self.root / rel
            p.parent.mkdir(parents=True, exist_ok=True)
            p.write_text('-- x\n', encoding='utf-8')
        (self.root / 'lakefile.toml').write_text('', encoding='utf-8')

    def tearDown(self):
        self.tmp.cleanup()

    def rel(self, paths):
        return [p.relative_to(self.root).as_posix() for p in paths]

    def test_sources_split(self):
        self.assertEqual(self.rel(ls.project_sources(self.root)),
                         ['PhysProof.lean', 'PhysProof/A/B.lean'])
        self.assertEqual(self.rel(ls.vendored_sources(self.root)),
                         ['vendor/lean-quantuminfo/ClassicalInfo/Z.lean',
                          'vendor/lean-quantuminfo/QuantumInfo/X/Y.lean'])

    def test_build_inputs_cover_both_and_config(self):
        rel = self.rel(ls.build_inputs(self.root))
        self.assertIn('PhysProof/A/B.lean', rel)
        self.assertIn('vendor/lean-quantuminfo/QuantumInfo/X/Y.lean', rel)
        self.assertIn('lean-toolchain', rel)
        self.assertNotIn('Other/Ignored.lean', rel)

    def test_module_names(self):
        r = self.root
        self.assertEqual(ls.module_name(r, r / 'PhysProof.lean'), 'PhysProof')
        self.assertEqual(ls.module_name(r, r / 'PhysProof/A/B.lean'), 'PhysProof.A.B')
        self.assertEqual(ls.module_name(r, r / 'vendor/lean-quantuminfo/QuantumInfo/X/Y.lean'),
                         'QuantumInfo.X.Y')
        self.assertIsNone(ls.module_name(r, r / 'vendor/lean-quantuminfo/README.lean'))
        self.assertIsNone(ls.module_name(r, r / 'Other/Ignored.lean'))

    def test_classify(self):
        self.assertEqual(ls.classify_module('PhysProof.A'), 'project')
        self.assertEqual(ls.classify_module('QuantumInfo.Finite.Entropy.DPI'), 'vendored')
        self.assertEqual(ls.classify_module('ClassicalInfo.Entropy'), 'vendored')
        self.assertIsNone(ls.classify_module('Mathlib.Data.List'))

    def test_build_status_uses_shared_inputs(self):
        bs = load('_build_status', '_build_status.py')
        self.assertEqual(sorted(map(str, bs._build_inputs(self.root))),
                         sorted(map(str, ls.build_inputs(self.root))))


class ConsumersUseSharedList(unittest.TestCase):
    CONSUMERS = ('sorry-scan.sh', '_build_status.py', 'build-unified-validation.py',
                 'compiler-trust-scan.py', 'envcheck.sh')

    def test_consumers_reference_shared_module(self):
        for name in self.CONSUMERS:
            text = (SCRIPTS / name).read_text(encoding='utf-8')
            self.assertIn('_lean_sources', text, f'{name} does not use scripts/_lean_sources.py')

    def test_lean_inventory_vendored_roots_match(self):
        text = (ROOT / 'PhysProof/Axioms/LiveAxiomInventory.lean').read_text(encoding='utf-8')
        m = re.search(r'def vendoredModuleRoots\s*:\s*List Lean\.Name\s*:=\s*\[([^\]]*)\]', text)
        self.assertIsNotNone(m, 'vendoredModuleRoots not found in LiveAxiomInventory.lean')
        roots = set(re.findall(r'`([A-Za-z]+)', m.group(1)))
        self.assertEqual(roots, set(ls.vendored_module_roots()))

    def test_axiom_audit_vendored_roots_match(self):
        text = (SCRIPTS / 'axiom-audit.sh').read_text(encoding='utf-8')
        m = re.search(r'vendoredRoots : Array Name := #\[([^\]]*)\]', text)
        self.assertIsNotNone(m)
        self.assertEqual(set(re.findall(r'`([A-Za-z]+)', m.group(1))),
                         set(ls.vendored_module_roots()))


if __name__ == '__main__':
    sys.exit(unittest.main())
