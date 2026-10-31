#!/usr/bin/env python3
"""Plant source mutants in a mirror of the eight batch-3 files and check that tools/preserve.py rejects each one.
usage: run_mutants.py <worktree> <META dir> <scratch dir> <git-dir>"""
import os, sys, shutil, subprocess, json
W, D, MU, GD = sys.argv[1:5]
MODS = ['E8GeckCompactComplexification','E8GeckCompactSimplicity','E8GeckCompactAutomorphism','E8GeckCompactDerivation',
        'E8GeckCompactExponential','E8GeckCompactLocalSlice','E8GeckCompactGroupSimplicity','E8GeckCompactSimple']
REL = 'PhysProof/Algebra/LieGroup/'
MUTANTS = [
 ('statement', 'E8GeckCompactSimple', 'N = ⊥ ∨ N = ⊤', 'N = ⊤ ∨ N = ⊥', 'declaration_headers_identical'),
 ('def body outside the flagged pair', 'E8GeckCompactLocalSlice', 'kernel.linearProjOfIsCompl complement isCompl_kernel_complement', 'kernel.projectionOnto complement isCompl_kernel_complement', 'definition_bodies_changed_unexplained'),
 ('flagged body with roles swapped', 'E8GeckCompactLocalSlice', 'Submodule.projection kernel complement isCompl_kernel_complement)', 'Submodule.projection complement kernel isCompl_kernel_complement.symm)', 'review_flagged_respellings'),
 ('new top-level command', 'E8GeckCompactDerivation', 'attribute [local instance 100] LieRing.ofAssociativeRing', 'attribute [local instance 1000] LieRing.ofAssociativeRing', 'toplevel_commands_added'),
 ('admission', 'E8GeckCompactGroupSimplicity', '  rw [commutatorCurve_eq]\n', '  rw [commutatorCurve_eq]\n  sorry\n', 'tokens'),
 ('data field of a proof-field-only def', 'E8GeckCompactSimplicity', 'toLinearMap := (ideal_complement I).projection', 'toLinearMap := (ideal_complement I).symm.projection', 'proof_field_only_changes'),
 ('guard removed', 'E8GeckCompactSimplicity', 'assert_pure_kernel zero_projection_control\n', '', 'assert_pure_kernel'),
 ('stop admission', 'E8GeckCompactGroupSimplicity', '  rw [commutatorCurve_eq]\n', '  stop\n  rw [commutatorCurve_eq]\n', 'tokens'),
 ('indented #exit', 'E8GeckCompactSimple', '  exact h.non_abelian mul_comm\n', '  exact h.non_abelian mul_comm\n  #exit\n', 'tokens'),
 ('idealProjection data changed, old line kept in a comment', 'E8GeckCompactSimplicity', 'toLinearMap := (ideal_complement I).projection', 'toLinearMap := (ideal_complement I).symm.projection\n  -- toLinearMap := (ideal_complement I).projection', 'proof_field_only_changes'),
 ('code after a decoy comment', 'E8GeckCompactLocalSlice', '/-- The same projection as an ambient operator. -/', '/- note -- -/\ndef sneaky : Nat := 2\n/-- The same projection as an ambient operator. -/', 'declarations_added_or_removed_in_source'),
]
results = []
for i, (label, mod, old, new, field) in enumerate(MUTANTS):
    root = os.path.join(MU, f'm{i}'); shutil.rmtree(root, ignore_errors=True)
    os.makedirs(os.path.join(root, 'W', REL)); meta = os.path.join(root, 'META'); shutil.copytree(D, meta)
    os.symlink(os.path.join(W, '.lake'), os.path.join(root, 'W', '.lake'))
    for m in MODS:
        shutil.copy(os.path.join(W, REL, m + '.lean'), os.path.join(root, 'W', REL, m + '.lean'))
    f = os.path.join(root, 'W', REL, mod + '.lean'); t = open(f).read()
    assert t.count(old) >= 1, (label, 'anchor not found'); open(f, 'w').write(t.replace(old, new, 1))
    r = subprocess.run(['python3', os.path.join(meta, 'tools', 'preserve.py'), os.path.join(root, 'W'),
                        '1ad5c77920b4a517bb95e94da48ddc45b6dca60f', os.path.join(meta, 'preservation-receipt.json')] + MODS,
                       env=dict(os.environ, GIT_DIR=GD), capture_output=True, text=True)
    rep = json.load(open(os.path.join(meta, 'preservation-receipt.json')))
    x = rep['modules']['PhysProof.Algebra.LieGroup.' + mod]
    others_ok = all(v['preserved'] for k, v in rep['modules'].items() if not k.endswith(mod))
    results.append(dict(mutant=label, module=mod, planted=f'{old!r} -> {new!r}', caught=(not x['preserved']) and not rep['all_preserved'],
                        signal_field=field, signal=x.get(field), other_modules_still_preserved=others_ok))
json.dump(results, open(os.path.join(MU, 'mutation-results.json'), 'w'), indent=1, ensure_ascii=False)
for r in results: print(('CAUGHT ' if r['caught'] else 'MISSED ') + r['mutant'], '|', json.dumps(r['signal'], ensure_ascii=False)[:160], '| others ok:', r['other_modules_still_preserved'])
