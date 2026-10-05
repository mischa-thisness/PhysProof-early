#!/usr/bin/env python3
"""Apply the script / test / dashboard / doc fixes the verification fleets found
necessary for the merged tree on the Linux seat, plus the Mac-name alias in
BorelGradeUnbounded.lean.  Every step asserts its anchor, so a second run fails
loudly instead of applying twice.  Writes only inside the merge worktree."""
import pathlib, subprocess

WT = '/home/mischa/projects/.physproof-merge-s913'
U1 = WT + '/META/s913-mac-merge/understand'
U2 = WT + '/META/s913-mac-merge/understand2'
CODEX = 'd9a7e1e9b'


def sh(*a, **k):
    r = subprocess.run(list(a), cwd=WT, capture_output=True, text=True, **k)
    assert r.returncode == 0, (a, r.stdout[-400:], r.stderr[-400:])
    return r.stdout


def rd(p):
    return pathlib.Path(WT, p).read_text()


def wr(p, t):
    pathlib.Path(WT, p).write_text(t)


def once(p, old, new, tag):
    t = rd(p)
    assert t.count(old) == 1, f'{tag}: anchor occurs {t.count(old)} times in {p}'
    wr(p, t.replace(old, new))
    print('  edited', p, '-', tag)


# --- scripts and tests -------------------------------------------------------
sh('git', 'apply', U2 + '/X1a/patches/P6-emit-sandbox-guard-and-hermetic-test.patch'); print('  P6 emit sandbox guard + hermetic test')
sh('git', 'apply', U2 + '/X1a/patches/P2-emit-no-telemetry-archive.patch'); print('  P2 no telemetry in the event archive')
pre = {'scripts/envcheck.sh': '13414fafd21417044de475a4acac178f75c6b30e',
       'tests/envcheck-wrapper-regression.sh': 'e2c69ca77db46e96397bf851eedad278c8720fab',
       '.gitignore': 'e9e932930844e51ba6362b5ca9d35d09827e5381'}
for p, h in pre.items():
    assert sh('git', 'hash-object', p).strip() == h, f'precondition hash differs for {p}'
sh('git', 'checkout', CODEX, '--', *pre.keys()); print('  CODEX envcheck.sh + test + .gitignore')
sh('git', 'apply', '-p1', U2 + '/X1b/patches/envcheck-workers-linux.on-CODEX-blobs.patch'); print('  envcheck worker default per seat')
sh('git', 'apply', U2 + '/X3n/patch-linux-launch-flags-both.patch'); print('  Linux Chrome launch flags in two browser tests')
sh('git', 'checkout', CODEX, '--', 'META/session-912-continuation'); print('  CODEX META/session-912-continuation')

# --- detect-allsets (conflicted): main + two notes, labels by date -------------
t = pathlib.Path(U1 + '/X1/resolved/scripts/detect-allsets-quantification.py').read_text()
a = 's913 / s914m: RETIRED on '
b = 'RETIRED on '
assert t.count(a) == 1; t = t.replace(a, b)
a = 'both seats — now a theorem of the same name (StonesTheorem.lean), '
b = 'both seats (Linux 2026-09-29, Mac 2026-10-04) — now a theorem of the same name (StonesTheorem.lean), '
assert t.count(a) == 1; t = t.replace(a, b)
a = 's913m "\n        "(Mac line, 2026-09-27): the same statement was proved "'
b = 'Mac line "\n        "(commit 32aa06acd, 2026-09-27): the same statement was proved "'
assert t.count(a) == 1, t.count(a); t = t.replace(a, b)
assert '913m' not in t and '914m' not in t
wr('scripts/detect-allsets-quantification.py', t); print('  detect-allsets-quantification.py resolved')

# --- dashboard and docs --------------------------------------------------------
wr('docs/DASHBOARD-GLOSSARY.md', pathlib.Path(U2 + '/X2n/DASHBOARD-GLOSSARY.resolved.B.md').read_text()); print('  DASHBOARD-GLOSSARY.md resolved')
old = pathlib.Path(U2 + '/X2n/content-truth/glossary-stone.old.txt').read_text().rstrip('\n')
new = pathlib.Path(U2 + '/X2n/content-truth/glossary-stone.new.B.txt').read_text().rstrip('\n')
assert 'closed out as session 917' in new
new = new.replace('closed out as session 917', 'recorded as session 917')
once('dashboard/src/html/glossary.js', old, new, 'Stone entry credits both seats')
once('docs/AXIOM-LEDGER.md',
     '| `stones_theorem_bijection_nontrivial_axiom` — **retired s914 by a pure-kernel theorem at the same type; native Borel spectral evolution and full generator-domain equality complete the correspondence** |',
     '| `stones_theorem_bijection_nontrivial_axiom` — **retired 2026-09-29 by the Linux seat (b17079352, recorded as s917) with a pure-kernel theorem at the same type (`stonesEquivB`); proved independently in s914 (Mac seat, 2026-10-03/04, 3af4a3c40) by native Borel spectral evolution and full generator-domain equality** |',
     'Stone ledger row credits both seats')

# --- Lean: keep the Mac name for the diagonal representation witness ------------
P = 'PhysProof/Analysis/UnboundedOperator/BorelGradeUnbounded.lean'
once(P,
     '  ⟨diagOpMax_representsBW _ (diagOpMax_isSelfAdjoint_direct _),\n    diagOpMax_natCast_domain_ne_top⟩\n\nsection DiagonalOnBasis\n',
     '  ⟨diagOpMax_representsBW _ (diagOpMax_isSelfAdjoint_direct _),\n    diagOpMax_natCast_domain_ne_top⟩\n\n'
     'open UnboundedOperator in\n'
     '/-- The Mac seat\'s name for `diagOpMax_representsBW`: same statement, same proof term, declared\n'
     'there in `DiagonalRepresents.lean` (commit 6f4e0e1d2, 2026-09-27) and public under this name\n'
     'until the two lines were merged on 2026-10-04. Kept as an alias so the name keeps resolving;\n'
     '`diagOpMax_representsBW` is the declaration the rest of the library uses. -/\n'
     'theorem diag_representsBW (lam : ℕ → ℝ) (hsa : (diagOpMax lam).IsSelfAdjoint) :\n'
     '    BoundedTransformLift.RepresentsBW (diagOpMax lam) hsa\n'
     '      (diagPVM stdHilbertBasis lam).toBorelPVM :=\n'
     '  diagOpMax_representsBW lam hsa\n\n'
     'section DiagonalOnBasis\n', 'Mac alias diag_representsBW')
once(P, 'assert_no_sorry PhysProof.diagOpMax_representsBW\n',
     'assert_no_sorry PhysProof.diagOpMax_representsBW\nassert_no_sorry PhysProof.diag_representsBW\n', 'alias guard')
R = 'PhysProof.lean'
once(R,
     '-- `diagOpMax_representsBW` is this line\'s name for the Mac line\'s `diag_representsBW`\n'
     '-- (same statement, same proof term); one declaration is kept, under this name.\n',
     '-- `diagOpMax_representsBW` is this line\'s name for the Mac line\'s `diag_representsBW`\n'
     '-- (same statement, same proof term); the Mac name is kept as an alias of it, and both\n'
     '-- are pinned.\n', 'root comment')
once(R, 'assert_pure_kernel PhysProof.diagOpMax_representsBW\n',
     'assert_pure_kernel PhysProof.diagOpMax_representsBW\nassert_pure_kernel PhysProof.diag_representsBW\n', 'root alias pin')
print('done')
