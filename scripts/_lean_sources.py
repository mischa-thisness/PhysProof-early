#!/usr/bin/env python3
"""The one list of Lean source roots the package compiles.

lakefile.toml builds three libraries: `PhysProof` (the project) and the
vendored `ClassicalInfo` and `QuantumInfo` libraries, whose sources live under
vendor/lean-quantuminfo (a vendored closure of Lean-QuantumInfo, MIT). The
vendored modules are compiled into the same package and are imported by the
root `PhysProof` module, so their `sorry`s and `axiom`s are part of the trusted
base of every full build.

Before this module existed every scanner kept its own `PhysProof/` path, and
the vendored code sat outside the sorry, axiom, compiler-trust and replay
accounting while some build-input fingerprints included it and others did not.
Tools now ask this module instead, and report vendored code in a separate
"vendored" bucket so the project's own headline counts keep their meaning.

The Lean side cannot import Python: `PhysProof/Axioms/LiveAxiomInventory.lean`
keeps `vendoredModuleRoots`, and tests/test-lean-sources.py checks that it
names the same libraries as VENDORED and as lakefile.toml.

Usage:
  python3 scripts/_lean_sources.py --list project-dirs|vendored-dirs|
      vendored-modules|project-sources|vendored-sources|build-inputs [--root DIR]
"""
import argparse
import sys
from pathlib import Path

# The project library: its root file and source directory (module `PhysProof.*`).
PROJECT_MODULE = 'PhysProof'
PROJECT_FILES = ('PhysProof.lean',)
PROJECT_DIRS = ('PhysProof',)

# Vendored libraries, one entry per lakefile `[[lean_lib]]` with a vendor srcDir.
# `modules` are the library names; the lakefile globs are `<module>.+`, so the
# sources are `<src_dir>/<module>/**/*.lean`.
VENDORED = (
    {'name': 'lean-quantuminfo',
     'src_dir': 'vendor/lean-quantuminfo',
     'modules': ('ClassicalInfo', 'QuantumInfo')},
)

# Files outside the source roots whose change invalidates build evidence.
CONFIG_FILES = ('lakefile.lean', 'lakefile.toml', 'lake-manifest.json', 'lean-toolchain')


def vendored_dirs():
    """Repo-relative source directories of the vendored libraries."""
    return tuple(f"{v['src_dir']}/{m}" for v in VENDORED for m in v['modules'])


def vendored_module_roots():
    """Root module names of the vendored libraries (`QuantumInfo`, ...)."""
    return tuple(m for v in VENDORED for m in v['modules'])


def project_sources(root):
    """PhysProof.lean plus every .lean under PhysProof/, sorted."""
    root = Path(root)
    files = [root / name for name in PROJECT_FILES if (root / name).is_file()]
    for d in PROJECT_DIRS:
        files += sorted((root / d).rglob('*.lean'))
    return files


def vendored_sources(root):
    """Every vendored .lean the lakefile globs compile, sorted."""
    root = Path(root)
    files = []
    for d in vendored_dirs():
        files += sorted((root / d).rglob('*.lean'))
    return files


def build_inputs(root):
    """Every source and config file whose change invalidates build evidence.

    Config files are listed even when absent (callers decide how to treat a
    missing input)."""
    root = Path(root)
    return project_sources(root) + vendored_sources(root) + [root / n for n in CONFIG_FILES]


def module_name(root, path):
    """Lean module name of a source file under a known root, else None."""
    rel = Path(path).resolve().relative_to(Path(root).resolve()).as_posix()
    if not rel.endswith('.lean'):
        return None
    stem = rel[:-len('.lean')]
    if stem in (f[:-len('.lean')] for f in PROJECT_FILES) or any(
            stem.startswith(d + '/') for d in PROJECT_DIRS):
        return stem.replace('/', '.')
    for v in VENDORED:
        prefix = v['src_dir'] + '/'
        if stem.startswith(prefix):
            inner = stem[len(prefix):]
            if inner.split('/', 1)[0] in v['modules'] and '/' in inner:
                return inner.replace('/', '.')
    return None


def classify_module(name):
    """'project', 'vendored' or None for a Lean module name."""
    head = name.split('.', 1)[0]
    if head == PROJECT_MODULE:
        return 'project'
    if head in vendored_module_roots():
        return 'vendored'
    return None


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.split('\n\n', 1)[0])
    ap.add_argument('--root', type=Path, default=Path(__file__).resolve().parents[1])
    ap.add_argument('--list', required=True,
                    choices=('project-dirs', 'vendored-dirs', 'vendored-modules',
                             'project-sources', 'vendored-sources', 'build-inputs'))
    args = ap.parse_args(argv)
    if args.list == 'project-dirs':
        rows = PROJECT_DIRS
    elif args.list == 'vendored-dirs':
        rows = vendored_dirs()
    elif args.list == 'vendored-modules':
        rows = vendored_module_roots()
    else:
        fn = {'project-sources': project_sources, 'vendored-sources': vendored_sources,
              'build-inputs': build_inputs}[args.list]
        rows = [p.relative_to(args.root).as_posix() for p in fn(args.root)]
    for row in rows:
        print(row)
    return 0


if __name__ == '__main__':
    sys.exit(main())
