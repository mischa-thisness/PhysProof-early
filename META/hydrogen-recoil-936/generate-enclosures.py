"""Propose exact rational endpoints; Lean checks all bounds independently."""
from fractions import Fraction as F
from pathlib import Path
import json
root=Path(__file__).resolve().parents[2]
old=json.loads((root/'META/hydrogen-correction-936/enclosures.json').read_text())
def lean(x):
    x=F(x);return f'({x.numerator} / {x.denominator} : ℝ)'
def down(x):return F(x.numerator*10**18//x.denominator,10**18)
def up(x):return F(-(-x.numerator*10**18//x.denominator),10**18)
xl,xu=map(F,[old['xlo'],old['xhi']]);rl=F(183615267,10**5);ru=F(183615268,10**5)
yl=down(xl*rl/(2*(1+ru)**2));yu=up(xu*ru/(2*(1+rl)**2))
rows=[];proofs=[]
for r in old['rows']:
 bl,bu=F(r['bl']),F(r['bu']);lo=down(bl+yl*bl**2);hi=up(bu+yu*bu**2)
 rows.append(dict(name=r['name'],lo=str(lo),hi=str(hi)))
 proofs.append(f'''theorem {r['name']}_binding_bounds {{x rho : ℝ}} (hx : CoulombDirac.couplingBox x)
    (hr : massRatioBox rho) :
    {lean(lo)} ≤ binding x rho {r['N']} {r['k']} ∧
    binding x rho {r['N']} {r['k']} ≤ {lean(hi)} := by
  have h := quadratic_binding_bounds (CoulombDirac.{r['name']}_binding_bounds hx)
    (massCoefficient_bounds hx hr) (by norm_num : (0 : ℝ) ≤ {lean(bl)})
    (by norm_num : (0 : ℝ) ≤ {lean(yl)})
  dsimp only [binding]
  constructor <;> linarith [h.1, h.2]
''')
Path(__file__).with_name('binding-certificates.txt').write_text('\n'.join(proofs))
Path(__file__).with_name('enclosures.json').write_text(json.dumps(dict(coefficient=[str(yl),str(yu)],bindings=rows),indent=2)+'\n')
print('Proposals saved; no proof is trusted until Lean builds them.')
