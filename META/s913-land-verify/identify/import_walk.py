import re,os
def mod2path(m): return m.replace('.','/')+'.lean'
def imports(m):
    p=mod2path(m)
    if not os.path.exists(p): return []
    return re.findall(r'^import (PhysProof\.[\w.]+)', open(p,encoding='utf-8').read(), re.M)
def closure(root):
    seen=set(); st=[root]
    while st:
        m=st.pop()
        if m in seen: continue
        seen.add(m); st.extend(imports(m))
    return seen
c=closure('PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded')
print('closure size', len(c))
for m in ['PhysProof.Analysis.UnboundedOperator.StonesTheorem','PhysProof.Analysis.UnboundedOperator.HilleYosida','PhysProof.Analysis.SpectralTheory.CalculusIdentification','PhysProof.Analysis.UnboundedOperator.OffDiagOperator','PhysProof.Analysis.UnboundedOperator.DiagonalOperatorSpectrum','PhysProof.Analysis.UnboundedOperator.Spectrum','PhysProof.Analysis.SpectralTheory.PVMBridge']:
    print(m, m in c)
print('StonesTheorem imports BGU?', 'PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded' in closure('PhysProof.Analysis.UnboundedOperator.StonesTheorem'))
print('HilleYosida imports Spectrum?', 'PhysProof.Analysis.UnboundedOperator.Spectrum' in closure('PhysProof.Analysis.UnboundedOperator.HilleYosida'))
print('Spectrum imports HilleYosida?', 'PhysProof.Analysis.UnboundedOperator.HilleYosida' in closure('PhysProof.Analysis.UnboundedOperator.Spectrum'))
print('SpectralUniqueness imports HilleYosida?', 'PhysProof.Analysis.UnboundedOperator.HilleYosida' in closure('PhysProof.Analysis.SpectralTheory.SpectralUniqueness'))
