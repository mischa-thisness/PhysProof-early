"""Measured axiom closures for explicitly registered validation witnesses.

A dependency is a proof-term dependency, not evidence that an axiom is true.
Missing declarations and unbuilt inputs are errors, never empty closures.
Measurement walks proof terms without Lean's exported axiom cache; subsequent
production may reuse a receipt bound to the checked sources and artifacts.
"""
import importlib.util
import hashlib
import os
import json
import subprocess
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

def module(name, filename):
    spec = importlib.util.spec_from_file_location(name, ROOT / 'scripts' / filename)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod

# A visited set handles cycles without caching unfinished results.
# This follows Lean CollectAxioms' edges, but never reads exportedAxiomsExt.
QUERY = r'''import PhysProof
set_option maxHeartbeats 0
open Lean
namespace ValidationClosureControl
axiom premise : True
theorem carrier : True := premise
end ValidationClosureControl
def validationClosureWalk (env : Kernel.Environment) (roots : Array Name) : Except String (Array String) := do
    let mut todo := roots
    let mut seen : Std.HashSet Name := {}
    let mut axs : Array String := #[]
    while !todo.isEmpty do
      let n := todo.back!
      todo := todo.pop
      if seen.contains n then continue
      seen := seen.insert n
      let some ci := env.find? n | throw s!"missing constant {n}"
      let deps := match ci with
        | .axiomInfo v => v.type.getUsedConstants
        | .defnInfo v => v.type.getUsedConstants ++ v.value.getUsedConstants
        | .thmInfo v => v.type.getUsedConstants ++ v.value.getUsedConstants
        | .opaqueInfo v => v.type.getUsedConstants ++ v.value.getUsedConstants
        | .quotInfo _ => #[]
        | .ctorInfo v => v.type.getUsedConstants
        | .recInfo v => v.type.getUsedConstants
        | .inductInfo v => v.type.getUsedConstants ++ v.ctors.toArray
      if ci matches .axiomInfo _ then
        unless n == ``propext || n == ``Classical.choice || n == ``Quot.sound do
          axs := axs.push n.toString
      todo := todo ++ deps
    return axs
#eval show Lean.CoreM Unit from do
  let env := (← getEnv).checked.get
  unless validationClosureWalk env #[``ValidationClosureControl.carrier] ==
      Except.ok #["ValidationClosureControl.premise"] do
    throwError "positive axiom closure control failed"
  unless validationClosureWalk env #[``True.intro] == Except.ok #[] do
    throwError "pure axiom closure control failed"
  let roots : Array String := __ROOTS__
  let .ok unionAxioms := validationClosureWalk env (roots.map String.toName)
    | throwError "missing constant in validation dependency graph"
  for root in roots do
    -- If the UNION has no nonkernel axioms, every constituent has none.
    -- Otherwise inspect each root separately; no partial-cycle memo is used.
    let .ok axs := if unionAxioms.isEmpty then Except.ok #[]
                  else validationClosureWalk env #[root.toName]
      | throwError "missing constant in validation dependency graph"
    IO.println ("VALIDATION_AX\t" ++ root ++ "\t" ++ ",".intercalate axs.toList)
'''

def registered_witnesses():
    generator = module('validation_omnibus_scan', 'generate-validation-omnibus.py')
    scan = generator.scan()
    preds = [dict(p, measurement=scan['instances'].get(p['alpha'], {}).get('measurement'))
             for p in scan['predictions'] if not p['skipped']]
    return preds + scan['refutations'] + scan.get('bands', [])

def build_state():
    census = module('validation_build_state', 'axiom-closure-census.py')
    stale, missing = census.ilean_freshness()
    if stale or missing or census.build_lock_held():
        raise RuntimeError(f'validation axiom evidence unavailable: build active or stale; stale={stale[:3]}, missing={missing[:3]}')
    return (census.lean_max_mtime(), census.olean_max_mtime())

def evidence_key():
    """Portable source-content/project-artifact binding; imported artifacts by stat.

    Copies retain source content and use the same read-only artifact tree. No
    absolute paths or checkout directory names enter the identity.
    """
    build_state()  # refuse unbuilt or actively building inputs even on cache hits
    h = hashlib.sha256(QUERY.encode())
    sources = [ROOT / 'PhysProof.lean', *sorted((ROOT / 'PhysProof').rglob('*.lean'))]
    sources += [ROOT / n for n in ('lean-toolchain', 'lake-manifest.json', 'lakefile.toml',
                                   'scripts/generate-validation-omnibus.py',
                                   'scripts/validation_axiom_evidence.py')]
    artifacts = sorted((ROOT / '.lake/build/lib/lean').rglob('*.olean*'))
    if not artifacts:
        raise RuntimeError('validation evidence: no compiled project artifacts')
    for p in sources + artifacts:
        h.update(p.relative_to(ROOT).as_posix().encode() + b'\0')
        with p.open('rb') as f:
            for block in iter(lambda: f.read(1024 * 1024), b''):
                h.update(block)
        h.update(b'\0')
    # The loaded dependency build is also part of the local receipt. These
    # stat identities, unlike max-mtime alone, detect a non-newest replacement.
    for p in sorted((ROOT / '.lake/packages').glob('*/.lake/build/lib/lean/**/*.olean*')):
        st = p.stat()
        h.update(json.dumps([p.relative_to(ROOT).as_posix(), st.st_size,
                             st.st_mtime_ns]).encode())
    return h.hexdigest()


def receipt_path():
    return ROOT / '.validation-axiom-evidence.json'


def read_evidence(key, names):
    try:
        data = json.loads(receipt_path().read_text())
        values = data['closures']
        digest = hashlib.sha256(json.dumps(values, sort_keys=True).encode()).hexdigest()
        if (data.get('schema_version') == 1 and data.get('evidence_key') == key
                and data.get('closures_sha256') == digest
                and isinstance(values, dict) and set(values) == set(names)
                and all(isinstance(v, list) and all(isinstance(a, str) for a in v)
                        for v in values.values())):
            return values
    except (OSError, ValueError, KeyError, TypeError):
        pass
    return None


def write_evidence(key, values):
    data = dict(schema_version=1, evidence_key=key, closures=values,
                closures_sha256=hashlib.sha256(json.dumps(values, sort_keys=True).encode()).hexdigest())
    with tempfile.NamedTemporaryFile(mode='w', dir=ROOT, suffix='.tmp', delete=False) as f:
        json.dump(data, f, indent=2); f.write('\n'); tmp = f.name
    os.replace(tmp, receipt_path())


def closures(witnesses, *, reuse_only=False):
    before = build_state()
    key = evidence_key()
    names = sorted({'PhysProof.' + w['theorem'] for w in witnesses})
    cached = read_evidence(key, names)
    if cached is not None:
        if evidence_key() != key or build_state() != before:
            raise RuntimeError('validation evidence changed during reuse')
        return cached, before
    if reuse_only:
        raise RuntimeError('validation evidence missing, invalid or stale; measure on a built tree outside the fresh sandbox')
    query = QUERY.replace('__ROOTS__', '#[' + ','.join(json.dumps(n) for n in names) + ']')
    with tempfile.NamedTemporaryFile(mode='w', suffix='.lean') as f:
        f.write(query); f.flush()
        result = subprocess.run(['lake', 'env', 'lean', f.name], cwd=ROOT,
                                capture_output=True, text=True, timeout=600)
    if result.returncode:
        raise RuntimeError('validation closure query failed:\n' + result.stdout[-4000:] + result.stderr[-1000:])
    output = {}
    for line in result.stdout.splitlines():
        if line.startswith('VALIDATION_AX\t'):
            _, name, axioms = line.split('\t')
            output[name] = sorted(filter(None, axioms.split(',')))
    if set(output) != set(names) or build_state() != before or evidence_key() != key:
        raise RuntimeError('incomplete closure query or build changed during query')
    write_evidence(key, output)
    return output, before

def join(axioms, experiments, witnesses, evidence):
    matrix = {a['name']: set() for a in axioms}
    links = {}
    for exp in experiments:
        matched = [w for w in witnesses if w['file'] == exp['file']
                   and w.get('measurement') == exp.get('lean_def')]
        names = sorted({'PhysProof.' + w['theorem'] for w in matched})
        known = bool(names) and all(n in evidence for n in names)
        required = sorted({a for n in names for a in evidence.get(n, [])})
        if exp['name'] in links:
            raise RuntimeError('ambiguous duplicate experiment name: ' + exp['name'])
        links[exp['name']] = {'status': 'measured' if known else 'unregistered',
                              'witnesses': names, 'nonkernel_axiom_closure': required if known else None}
        if known:
            for a in required:
                if a in matrix:
                    matrix[a].add(exp['name'])
    return {a: sorted(es) for a, es in matrix.items()}, links
