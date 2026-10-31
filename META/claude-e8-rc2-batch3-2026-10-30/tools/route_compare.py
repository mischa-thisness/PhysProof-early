#!/usr/bin/env python3
"""Cross-version route comparison for E8 batch 3 (reads route/route-v430.jsonl and route/route-rc2-ported.jsonl, written
by tools/RouteAll.lean.txt against the Lean 4.30 build of the cutoff and the RC2 port).

For every declaration of the eight modules it compares the CORE constants (what a type or definition value is about;
instances, class projections and class constructors are the separate instance route) and explains each difference by
one of the named RC2 causes below. Anything unexplained fails the receipt. Instance-route drift is reported, not judged:
Mathlib RC2 reprioritized instances under every statement (see README), so raw expression hashes cannot cross versions.

usage: route_compare.py <out.json>
"""
import json, os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); R = os.path.join(HERE, '..', 'route')
load = lambda f: {x['name']: x for x in map(json.loads, open(os.path.join(R, f)))}
A, B = load('route-v430.jsonl'), load('route-rc2-ported.jsonl')
CAUSES = {
 'lie_ring_instance_reclassified': "LieRing.ofAssociativeRing is a global instance in 4.30 (OfAssociative.lean:49) and an @[instance_reducible] def in RC2 (:45-63). It reaches RC2 terms either through a local restoration (attribute [local instance 100] in CompactAutomorphism and CompactDerivation, and upstream in batch 2) or through upstream terms that already contain it (CompactComplexification, CompactSimplicity). The same constant is classified as instance-route in 4.30 and as core in RC2. Required: it is in the 4.30 instance set of the same declaration side.",
 'upstream_basis_parameter': "batch-2 approved restatement (Mischa, 2026-10-30): LieAlgebra.Basis now takes the Cartan subalgebra as a parameter, so generators.h/e/f carry H := PhysProof.E8GeckConstruction.Cartan, a LieSubalgebra. Required: PhysProof.E8GeckConstruction.generators is in the 4.30 core set of the same declaration side.",
 'lie_subalgebra_in_instance_route': "the type former LieSubalgebra occurs as an argument of an RC2 instance route on a coerced Lie subalgebra (through LieSubalgebra.instSetLike), where 4.30 used LieSubalgebra's own structure instances. Required: LieSubalgebra.instSetLike is in the RC2 instance set and not in the 4.30 one, for the same declaration side.",
 'set_builder_renamed': "set-builder notation elaborates to Set.ofPred in RC2 (setOf in 4.30); setOf is the deprecated name.",
 'open_partial_homeomorph_refactor': "RC2 OpenPartialHomeomorph extends PartialHomeomorph, so .source/.target route through OpenPartialHomeomorph.toPartialHomeomorph and PartialHomeomorph.toPartialEquiv.",
 'flagged_projection_respelling': "the two LocalSlice definition bodies flagged for Mischa's review (Submodule.IsCompl.projection -> Submodule.projection); value sameness in sameness/.",
 'aux_renumbering': "compiler-generated _aux_N names are numbered per elaboration.",
}
FLAGGED = {'PhysProof.E8GeckCompactLocalSlice.projectKernel', 'PhysProof.E8GeckCompactLocalSlice.projectComplement'}
def explain(n, side, gone, new):
    a, b = A[n], B[n]; why = {}; gone, new = set(gone), set(new)
    if 'LieRing.ofAssociativeRing' in new and 'LieRing.ofAssociativeRing' in a[side + 'Inst']:
        new.discard('LieRing.ofAssociativeRing'); why['lie_ring_instance_reclassified'] = ['LieRing.ofAssociativeRing']
    if 'PhysProof.E8GeckConstruction.Cartan' in new and 'PhysProof.E8GeckConstruction.generators' in a[side + 'Core']:
        new.discard('PhysProof.E8GeckConstruction.Cartan'); why['upstream_basis_parameter'] = ['PhysProof.E8GeckConstruction.Cartan']
        if 'LieSubalgebra' in new: new.discard('LieSubalgebra'); why['upstream_basis_parameter'].append('LieSubalgebra')
    if 'LieSubalgebra' in new and 'LieSubalgebra.instSetLike' in b[side + 'Inst'] and 'LieSubalgebra.instSetLike' not in a[side + 'Inst']:
        new.discard('LieSubalgebra'); why['lie_subalgebra_in_instance_route'] = ['LieSubalgebra']
    if gone >= {'setOf'} and new >= {'Set.ofPred'}:
        gone.discard('setOf'); new.discard('Set.ofPred'); why['set_builder_renamed'] = ['setOf -> Set.ofPred']
    if 'OpenPartialHomeomorph.toPartialEquiv' in gone and new >= {'OpenPartialHomeomorph.toPartialHomeomorph', 'PartialHomeomorph.toPartialEquiv'}:
        gone.discard('OpenPartialHomeomorph.toPartialEquiv'); new -= {'OpenPartialHomeomorph.toPartialHomeomorph', 'PartialHomeomorph.toPartialEquiv'}
        why['open_partial_homeomorph_refactor'] = ['OpenPartialHomeomorph.toPartialEquiv -> .toPartialHomeomorph.toPartialEquiv']
    if n in FLAGGED and side == 'value' and gone == {'Submodule.IsCompl.projection'} and new == {'Submodule.projection'}:
        gone, new = set(), set(); why['flagged_projection_respelling'] = ['Submodule.IsCompl.projection -> Submodule.projection']
    aux = lambda s: {c for c in s if '._aux_' in c}
    if aux(gone) or aux(new):
        why['aux_renumbering'] = sorted(aux(gone) | aux(new)); gone -= aux(gone); new -= aux(new)
    return why, sorted(gone), sorted(new)
import subprocess
out = dict(source_commit=subprocess.run(['git', '-C', HERE, 'rev-parse', 'HEAD'], capture_output=True, text=True).stdout.strip(), causes=CAUSES, declarations=len(A), names_only_v430=sorted(set(A) - set(B)), names_only_rc2=sorted(set(B) - set(A)),
           level_params_or_prop_changed=[], explained={}, unexplained={}, instance_route_drift_declarations=0)
for n in sorted(set(A) & set(B)):
    a, b = A[n], B[n]
    if (a['levelParams'], a['isProp']) != (b['levelParams'], b['isProp']): out['level_params_or_prop_changed'].append(n)
    if set(a['typeInst']) != set(b['typeInst']) or set(a['valueInst']) != set(b['valueInst']): out['instance_route_drift_declarations'] += 1
    for side in ('type', 'value'):
        gone, new = sorted(set(a[side + 'Core']) - set(b[side + 'Core'])), sorted(set(b[side + 'Core']) - set(a[side + 'Core']))
        if not gone and not new:
            if set(a[side + 'Inst']) != set(b[side + 'Inst']): out.setdefault('core_identical_instance_route_only', {}).setdefault(n, []).append(side)
            continue
        why, g2, n2 = explain(n, side, gone, new)
        if why: out['explained'].setdefault(n, {})[side] = why
        if g2 or n2: out['unexplained'].setdefault(n, {})[side] = {'v430_only': g2, 'rc2_only': n2}
counts = {}
for d in out['explained'].values():
    for s in d.values():
        for c in s: counts[c] = counts.get(c, 0) + 1
out['explained_counts'] = counts
out['ok'] = not (out['unexplained'] or out['names_only_v430'] or out['names_only_rc2'] or out['level_params_or_prop_changed'])
json.dump(out, open(sys.argv[1], 'w'), indent=1, ensure_ascii=False)
print(json.dumps({'ok': out['ok'], 'declarations': out['declarations'], 'core_diff_declarations': len(set(out['explained']) | set(out['unexplained'])),
                  'unexplained': out['unexplained'], 'explained_counts': counts, 'instance_route_drift_declarations': out['instance_route_drift_declarations']}, indent=1))
