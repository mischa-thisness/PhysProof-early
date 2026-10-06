"""Build RecordCheck.lean = PATCHED ScalarField copy + the record module body.

The record module imports `PhysProof.Physics.QFT.FreeField.ScalarField`; in patch mode the
repaired module is not in the tree, so the record is compiled appended to the patched full
copy (same declarations, same namespace). The record's other imports are hoisted.
"""
import sys
D = sys.argv[1]
pat = open(f'{D}/ScalarFieldPatched.lean', encoding='utf-8').read().split('\n')
rec = open(f'{D}/ScalarFieldSignDefect.lean', encoding='utf-8').read().split('\n')
rec_imports = [l for l in rec if l.startswith('import ')]
assert 'import PhysProof.Physics.QFT.FreeField.ScalarField' in rec_imports
extra = [l for l in rec_imports if l != 'import PhysProof.Physics.QFT.FreeField.ScalarField'
         and l not in pat]
last = max(i for i, l in enumerate(pat) if l.startswith('import '))
out = pat[:last + 1] + extra + pat[last + 1:]
body = [l for l in rec if not l.startswith('import ')]
marker = ['', '-- ' + '=' * 70,
          '-- s919 RECORD CHECK: ScalarFieldSignDefect.lean appended to the PATCHED copy',
          '-- ' + '=' * 70]
open(f'{D}/RecordCheck.lean', 'w', encoding='utf-8').write('\n'.join(out + marker + body))
print('extra imports:', extra, 'record body starts at line', len(out) + len(marker) + 1)
