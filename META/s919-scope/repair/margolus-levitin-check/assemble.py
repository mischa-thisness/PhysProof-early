"""Concatenate MathLibDebt + MargolusLevitin + Datum test + Wheeler/Thermodynamics into one
probe file (no module boundaries), so probe.sh can elaborate the patched chain without
patched upstream oleans. usage: python3 -I assemble.py <tree> <extra.lean> <out.lean>"""
import re, sys
tree, extra, out = sys.argv[1:4]
files = ['PhysProof/Axioms/MathLibDebt.lean',
         'PhysProof/Foundations/InformationThermodynamics/MargolusLevitin.lean',
         'PhysProof/Validation/QuantumSpeedLimitDatumTest.lean',
         'PhysProof/Wheeler/Thermodynamics.lean']
internal = {'PhysProof.Axioms.MathLibDebt',
            'PhysProof.Foundations.InformationThermodynamics.MargolusLevitin',
            'PhysProof.Validation.QuantumSpeedLimitDatumTest', 'PhysProof.Wheeler.Thermodynamics'}
imports, bodies = [], []
for f in files:
    lines = open(f'{tree}/{f}').read().split('\n')
    last = max(i for i, l in enumerate(lines) if re.match(r'^import\s', l))
    for l in lines[:last + 1]:
        m = re.match(r'^import\s+(\S+)', l)
        if m and m.group(1) not in internal and l not in imports:
            imports.append(l)
    body = '\n'.join(lines[last + 1:])
    if f.endswith('MathLibDebt.lean'):
        body += '\nend -- close MathLibDebt noncomputable section\n'
    bodies.append(f'-- ===== BEGIN {f} =====\n' + body + f'\n-- ===== END {f} =====\n')
src = '\n'.join(imports) + '\n\nset_option autoImplicit false\n\n' + '\n'.join(bodies)
src += '\n' + open(extra).read()
open(out, 'w').write(src)
print(out, len(src.split(chr(10))), 'lines')
