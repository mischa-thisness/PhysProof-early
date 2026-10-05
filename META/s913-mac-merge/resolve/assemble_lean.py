#!/usr/bin/env python3
"""Assemble the resolved Lean files of the s913 Mac-seat merge in the merge worktree.

Policy (measured by the understand fleet, META/s913-mac-merge/understand/): main's
declarations are canonical; every Mac-seat declaration main lacked is ported under
its own name; same-statement second proofs are kept as kernel-checked `example`s;
prose that the merge makes false is corrected.  Each step starts from main's blob
(fa82c1040) and applies a prepared, probe-compiled artifact.  Session labels in
new prose are date/commit based so they stay true under either numbering policy.
"""
import json, pathlib, subprocess, sys

WT = '/home/mischa/projects/.physproof-merge-s913'
U = WT + '/META/s913-mac-merge/understand'
P = 'PhysProof/Analysis/UnboundedOperator/'
OURS = 'fa82c1040'
INCLUDE_CODEX = '--no-codex' not in sys.argv


def git(*a):
    return subprocess.run(['git', '-C', WT, *a], capture_output=True, text=True, check=True).stdout


def ours(path):
    return git('show', f'{OURS}:{path}')


def read(p):
    return pathlib.Path(p).read_text()


def write(path, text):
    pathlib.Path(WT, path).write_text(text)
    print(f'  wrote {path}: {text.count(chr(10))} lines')


def once(text, old, new, tag):
    n = text.count(old)
    assert n == 1, f'{tag}: anchor occurs {n} times'
    return text.replace(old, new)


# 1. DiagonalRepresents: main's file (the Mac version imports BorelGradeUnbounded -> cycle).
write(P + 'DiagonalRepresents.lean', ours(P + 'DiagonalRepresents.lean'))

# 2. BorelGradeCalculus: main's blob (superset of the Mac's 100 declarations).
write(P + 'BorelGradeCalculus.lean', ours(P + 'BorelGradeCalculus.lean'))

# 3. BorelGradeUnbounded: main + the Mac proper-domain control example.
bgu = read(U + '/L1/BGU.merged.lean')
bgu = once(bgu, 'ported from the Mac seat (s913m), where it closed',
           'ported from the Mac seat (commit 6f4e0e1d2, 2026-09-27), where it closed', 'BGU label')
base = ours(P + 'BorelGradeUnbounded.lean')
assert len(bgu.splitlines()) - len(base.splitlines()) == 14, 'BGU must be main + 14 lines'
write(P + 'BorelGradeUnbounded.lean', bgu)

# 4. StonesTheorem: main + Mac block after `end StoneChecksB` + prose corrections.
st = ours(P + 'StonesTheorem.lean')
block = read(U + '/L2a/final/Stones.append.lean')
block = once(block, "(sessions 913m, 914m)", "(Mac seat, 2026-10-03 and 2026-10-04)", 'block h1')
block = once(block, "Sessions 913m and 914m of the Mac seat (commits `68b72f3cb`, `3af4a3c40` on the sourcehut line)",
             "Two sessions of the Mac seat, 2026-10-03 and 2026-10-04 (commits `68b72f3cb`, `3af4a3c40` on the\nsourcehut line),", 'block h2')
block = once(block, "(Mac session 913m) -/", "(Mac seat, 2026-10-03) -/", 'block h3')
block = once(block, "(Mac session 914m)", "(Mac seat, 2026-10-04)", 'block h4')
block = once(block, "uniqueness and of the bijection are kept as kernel-checked `example`s at the end. -/",
             "uniqueness and of the bijection are kept as kernel-checked `example`s at the end. The Mac\n"
             "line's guard `assert_not_axiom stones_theorem_unconditional uses\n"
             "stones_theorem_bijection_nontrivial_axiom` is not carried: its second argument is a theorem on\n"
             "both lines and `assert_not_axiom` reads axiom closures only, so it could not fail;\n"
             "`assert_axiom_retired` and `assert_pure_kernel` on the same names (root module) can. -/", 'block h5')
st = once(st, '\nend StoneChecksB\n', '\nend StoneChecksB\n\n' + block.rstrip('\n') + '\n', 'Stones insert')

edits = {e['id'].split('-')[0]: e for e in json.load(open(U + '/L2b/prose-edits.json'))}
NEW = {}
NEW['E1'] = ("diffRationale: Full Stone correspondence is pure kernel since s913, by two independent in-house routes kept side by side. "
  "Canonical route (s913, 2026-09-29, section StonePortB): the Borel-grade group BorelPVM.stoneGroupB (U(t) = ∫ e^{itλ} dE through the bounded calculus offDiagOpB), "
  "its generator identified with ∫ λ dE including the domain (BorelPVM.generator_stoneGroupB: dominated convergence one way, Fatou the other), "
  "group-from-generator uniqueness (StronglyContUnitaryGroup.eq_of_generator_eq, elementary: symmetry of the generator, no functional calculus), and the bijection stonesEquivB. "
  "Mac-seat route (2026-10-03/04, section StoneNativeBorelMac): BorelPVM.unitaryGroup (the same object as stoneGroupB: unitaryGroup_eq_stoneGroupB, rfl), "
  "generator equality by maximal self-adjointness (UnboundedOperator.IsSelfAdjoint.eq_of_symmetric_extension, BorelPVM.unitaryGroup_generator), stones_theorem_forward_nativeBorel, "
  "and its own proofs of uniqueness and of the bijection kept as kernel-checked examples. "
  "The former axiom stones_theorem_bijection_nontrivial_axiom (s250) is a theorem with its original name and statement. "
  "Reverse direction (generator is self-adjoint) is sorry-free via symmetry + Ran(A±i)=H (Bochner integral). "
  "spectralGenerator_extends_borel and stones_theorem keep their s209 conditional-form hypotheses as reduction lemmas; the Stone-quotient hypothesis is discharged at the spectral group since s797 "
  "(stone_quotient_L2_convergence + stone_quotient_tendsto; corollaries spectralGenerator_extends_borel_unconditional / spectralGenerator_restriction_borel_unconditional / stones_theorem_forward_borel_unconditional). "
  "0 sorry tokens, 0 axioms.")
NEW['E2'] = edits['E2']['new'].replace(
  "* Mac-seat native-Borel route (s913m–s914m, section `MacNativeBorelStone`), an\n"
  "  independent second proof under its own names: `PhysProof.BorelPVM.unitaryGroup`,\n"
  "  `PhysProof.BorelPVM.unitaryGroup_generator`,\n"
  "  `PhysProof.stones_theorem_forward_nativeBorel`,\n"
  "  `PhysProof.StronglyContUnitaryGroup.eq_of_generator_eq_overlap`,\n"
  "  `PhysProof.stones_theorem_bijection_nontrivial_nativeBorel`.\n",
  "* Mac-seat native-Borel route (2026-10-03/04, section `StoneNativeBorelMac`), an\n"
  "  independent second proof under its own names: `PhysProof.BorelPVM.unitaryGroup`\n"
  "  (identified with `stoneGroupB` by `PhysProof.BorelPVM.unitaryGroup_eq_stoneGroupB`),\n"
  "  `PhysProof.BorelPVM.unitaryGroup_generator`,\n"
  "  `PhysProof.stones_theorem_forward_nativeBorel`; its proofs of uniqueness and of the\n"
  "  bijection are kept there as kernel-checked `example`s.\n")
assert NEW['E2'] != edits['E2']['new'], 'E2 adaptation did not apply'
NEW['E3'] = edits['E3']['new']
NEW['E4'] = edits['E4']['new'].replace(
  "The Mac seat reached the same theorem independently (sessions\n913m-914m, section MacNativeBorelStone), identifying",
  "The Mac seat reached the same theorem independently (2026-10-03\nand 2026-10-04, section StoneNativeBorelMac), identifying")
assert NEW['E4'] != edits['E4']['new'], 'E4 adaptation did not apply'
NEW['E5'] = ("  `_axiom` suffix of the name is historical): the Borel-grade Stone bijection `stonesEquivB`\n"
             "  of section `StonePortB` below. An independent second proof of the same statement, by the\n"
             "  Mac seat (2026-10-04), is kept as a kernel-checked `example` at the end of section\n"
             "  `StoneNativeBorelMac`.\n-/")
NEW['E6'] = ("calculus and no Hille–Yosida. Kernel-checked since s913:\n"
             "   `StronglyContUnitaryGroup.eq_of_generator_eq` (section `StonePortB`); the Mac\n"
             "   seat proved the same statement independently through the constancy of the\n"
             "   overlap `⟪U₁(t)x, U₂(t)x⟫` (kept as an `example` in section\n"
             "   `StoneNativeBorelMac`).")
for k in ('E7', 'E8', 'E9'):
    NEW[k] = edits[k]['new']
for k in sorted(NEW):
    st = once(st, edits[k]['old'], NEW[k], 'Stones prose ' + k)
for bad in ('MacNativeBorelStone', 'eq_of_generator_eq_overlap', 'stones_theorem_bijection_nontrivial_nativeBorel', '913m', '914m'):
    assert bad not in st, f'stale name {bad} in resolved StonesTheorem.lean'
assert [l for l in st.split('\n') if l.startswith('diffRationale:')].__len__() == 1
write(P + 'StonesTheorem.lean', st)

# 5-6. ItFromBitBridge (main + Mac scope caveat + leaf pins); BorelSpectralSupport (Mac + provenance).
write('PhysProof/Targets/ItFromBitBridge.lean', read(U + '/L3a/resolved/ItFromBitBridge.resolved.lean'))
write(P + 'BorelSpectralSupport.lean', read(U + '/L3a/resolved/BorelSpectralSupport.resolved.lean'))

# 7. Root module: main + Mac import + Mac pins (all ported names) + identification pins.
root = read(U + '/L3a/resolved/PhysProof.resolved.full.lean')
root = once(root, 'assert_pure_kernel PhysProof.stones_theorem_forward_nativeBorel\n',
            'assert_pure_kernel PhysProof.stones_theorem_forward_nativeBorel\n'
            '-- The Mac line\'s operator and group ARE this line\'s (both `rfl`): one object, two names.\n'
            'assert_pure_kernel PhysProof.BorelPVM.expOp_eq_stoneOpB\n'
            'assert_pure_kernel PhysProof.BorelPVM.unitaryGroup_eq_stoneGroupB\n', 'root ident pins')
if INCLUDE_CODEX:
    anchor = 'assert_pure_kernel PhysProof.BorelPVM.integralBoundedB_eq_offDiagOpB\n'
    i = root.index(anchor) + len(anchor)
    root = root[:i] + 'assert_pure_kernel PhysProof.BorelPVM.offDiagOpB_tendsto_strong\n' + root[i:]
    assert root.count('offDiagOpB_tendsto_strong') == 1
write('PhysProof.lean', root)

# 8. Ledger and the two prose-only spectral files.
mld = read(U + '/L3b/MathLibDebt.resolved.lean')
mld = once(mld, 'Mac line (s914m, commit 3af4a3c40), merged 2026-10-04:', 'Mac line (commit 3af4a3c40, 2026-10-04), merged 2026-10-04:', 'ledger label')
write('PhysProof/Axioms/MathLibDebt.lean', mld)
write(P + 'SpectralMeasure.lean', ours(P + 'SpectralMeasure.lean'))
write(P + 'SpectralTheorem.lean', read(U + '/L3b/SpectralTheorem.resolved.lean'))
print('codex theorem pin included:', INCLUDE_CODEX)
