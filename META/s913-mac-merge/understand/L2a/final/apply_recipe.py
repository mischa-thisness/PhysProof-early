#!/usr/bin/env python3
"""L2a resolution recipe for PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean (declaration content).

  python3 apply_recipe.py --out PATH [--ours-ref main]

Builds: OURS' blob of the file (default `main:`; inside the merge worktree `:2:` is the same blob)
  + final/Stones.append.lean  inserted (after one blank line) right after the unique line `end StoneChecksB`
  + final/Stones.guards.lean  inserted right after the unique line
        `assert_pure_kernel PhysProof.spectralUnitaryGroup_eq_stoneUnitaryB`
and writes it to PATH.  Refuses unless the result is byte-identical to final/StonesTheorem.merged.lean,
the file that was compiled as a whole (final/StonesTheorem.merged.out: exit 0, 0 errors).
The script itself writes nowhere but PATH."""
import argparse, hashlib, pathlib, subprocess, sys
HERE = pathlib.Path(__file__).resolve().parent
REPO = '/home/mischa/projects/.physproof-merge-s913'
REL = 'PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean'
EXPECT = '5c3e28be2204ea217e858dc7460cab712fe5dddb77a478b1c85ba294ad0775e4'
ap = argparse.ArgumentParser(); ap.add_argument('--out', required=True); ap.add_argument('--ours-ref', default='main')
a = ap.parse_args()
O = subprocess.run(['git', '-C', REPO, 'show', f'{a.ours_ref}:{REL}'], check=True, capture_output=True).stdout.decode()
A = (HERE/'Stones.append.lean').read_text(); G = (HERE/'Stones.guards.lean').read_text()
a1 = 'end StoneChecksB\n'; a2 = 'assert_pure_kernel PhysProof.spectralUnitaryGroup_eq_stoneUnitaryB\n'
assert O.count(a1) == 1 and O.count(a2) == 1, 'anchor not unique: OURS file changed since the analysis'
i = O.index(a1) + len(a1); R = O[:i] + '\n' + A + O[i:]
j = R.index(a2) + len(a2); R = R[:j] + G + R[j:]
h = hashlib.sha256(R.encode()).hexdigest()
if h != EXPECT:
    sys.exit(f'REFUSED: result sha256 {h} != compiled file {EXPECT}')
pathlib.Path(a.out).write_text(R)
print('wrote', a.out, 'sha256', h, 'lines', R.count('\n'))
