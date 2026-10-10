"""Propose exact-rational root certificates; Lean checks every inequality."""
from fractions import Fraction as F
from math import isqrt
from pathlib import Path
import json,sys
S=10**24
xl=F(532513540,10**13);xu=F(532513549,10**13)
def sqrt_box(v):
 n=isqrt(v.numerator*S*S//v.denominator)
 return F(n,S),F(n+1,S)
def outward(v,up=False):
 n=v.numerator*S//v.denominator
 return F(n+int(up),S)
def lean(v):return f'({v.numerator} / {v.denominator} : ℝ)'
rows=[];proofs=[]
for name,N,k in [('oneS',0,1),('twoS',1,1),('sixP1',5,1),('sixP3',4,2)]:
 gl=sqrt_box(k*k-xu)[0];gu=sqrt_box(k*k-xl)[1]
 sl=sqrt_box((N+gl)**2+xl)[0];su=sqrt_box((N+gu)**2+xu)[1]
 bl=outward(1/(su*(su+N+gu)));bu=outward(1/(sl*(sl+N+gl)),True)
 args=' '.join(map(lean,[gl,gu,sl,su,bl,bu]))
 proofs.append(f'''/-- Exact enclosure for the {name} scaled binding energy on the full coupling box. -/
theorem {name}_binding_bounds {{x : ℝ}} (hx : couplingBox x) :
    {lean(bl)} ≤ scaledBinding x {N} {k} ∧
    scaledBinding x {N} {k} ≤ {lean(bu)} := by
  exact scaledBinding_bounds {N} {k} {args} hx
    (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
    (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
''')
 rows.append(dict(name=name,N=N,k=k,gl=str(gl),gu=str(gu),sl=str(sl),su=str(su),bl=str(bl),bu=str(bu)))
b=[(F(r['bl']),F(r['bu'])) for r in rows]
c12=(b[0][0]-b[1][1],b[0][1]-b[1][0]);c26=(b[1][0]-(b[2][1]+2*b[3][1])/3,b[1][1]-(b[2][0]+2*b[3][0])/3)
ratio=(c26[0]/c12[1],c26[1]/c12[0])
print('ratio range',*[float(v) for v in ratio]);print('correction Hz range',*[float((v-F(8,27))*2466061413187018) for v in ratio])
p=Path('PhysProof/Computable/HydrogenDiracEnclosure.lean');s=p.read_text()
head=s.split('-- BEGIN NUMERICAL CERTIFICATES')[0]
tail=s.split('-- END NUMERICAL CERTIFICATES',1)[1]
expected=head+'-- BEGIN NUMERICAL CERTIFICATES\n\n'+'\n'.join(proofs)+'\n-- END NUMERICAL CERTIFICATES'+tail
if '--check' in sys.argv:
 assert s==expected, 'Numerical certificates differ from deterministic generator'
else:
 p.write_text(expected)
Path('META/hydrogen-correction-936/enclosures.json').write_text(json.dumps(dict(scale=S,xlo=str(xl),xhi=str(xu),rows=rows,ratio=list(map(str,ratio))),indent=2)+'\n')
