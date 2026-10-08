"""Exact arithmetic experiment, not a Lean proof.
Candidate gate order: Qiskit CCX definition at d6ec0bac4dd354a26cda24794d7ac68123bebdb6,
crates/circuit/src/standard_gate/mod.rs:1316-1331 (Apache-2.0).
Arithmetic and simulation below are original local experiment code.
"""
from fractions import Fraction as F
from itertools import product
import json,hashlib,datetime
from pathlib import Path
import argparse
parser=argparse.ArgumentParser(description=__doc__)
parser.add_argument("--output",required=True,help="Create-only JSON result path")
args=parser.parse_args()
# a+b*sqrt(2)+i*(c+d*sqrt(2)), with rational coefficients.
def q(a=0,b=0,c=0,d=0):return tuple(map(F,(a,b,c,d)))
zero=q();one=q(1);scale=q(0,F(1,2));zeta=q(0,F(1,2),0,F(1,2))
def add(x,y):return tuple(a+b for a,b in zip(x,y))
def mul(x,y):
 out=[F(0)]*4
 for i,a in enumerate(x):
  for j,b in enumerate(y):
   # index low bit denotes sqrt(2), high bit denotes i.
   k=i^j;factor=(2 if i&j&1 else 1)*(-1 if i&j&2 else 1)
   out[k]+=a*b*factor
 return tuple(out)
def power(x,n):
 y=one
 for _ in range(n):y=mul(y,x)
 return y
assert mul(scale,scale)==q(F(1,2)) and power(zeta,8)==one
base=[('H',2),('CX',1,2),('Tdg',2),('CX',0,2),('T',2),('CX',1,2),('Tdg',2),('CX',0,2),('T',1),('T',2),('H',2),('CX',0,1),('T',0),('Tdg',1),('CX',0,1)]
expanded=[g for old in base for g in ([('T',old[1])]*7 if old[0]=='Tdg' else [old])]
assert len(expanded)==33

def run(word,initial,n=3):
 state={tuple(initial):one}
 for g in word:
  out={}
  def emit(bits,amp):out[bits]=add(out.get(bits,zero),amp)
  for s,a in state.items():
   if g[0]=='H':
    for bit in (0,1):
     t=list(s);t[g[1]]=bit
     emit(tuple(t),mul(a,mul(scale,q(-1 if bit*s[g[1]] else 1))))
   elif g[0]=='T':emit(s,mul(a,zeta) if s[g[1]] else a)
   elif g[0]=='Tdg':emit(s,mul(a,power(zeta,7)) if s[g[1]] else a)
   else:
    assert g[1]!=g[2] and 0<=g[1]<n and 0<=g[2]<n
    t=list(s);t[g[2]]^=s[g[1]];emit(tuple(t),a)
  state={s:a for s,a in out.items() if a!=zero}
 return state

def serial(state):return [{'basis':list(s),'amplitude':[str(x) for x in a]} for s,a in sorted(state.items())]
checks=[]
for s in product((0,1),repeat=3):
 t=(s[0],s[1],s[2]^(s[0]&s[1]));expected={t:one}
 original=run(base,s);result=run(expanded,s)
 assert original==result==expected
 checks.append({'input':list(s),'output':serial(result),'exact_match':True})
# Negative control: removing the T on the first control preserves basis destinations,
# but attaches a nontrivial relative phase on all inputs with that control set.
bad=[g for i,g in enumerate(base) if i!=12]
phase_errors=[]
for s in product((0,1),repeat=3):
 expected={(s[0],s[1],s[2]^(s[0]&s[1])):one};got=run(bad,s)
 assert set(got)==set(expected)
 if got!=expected:phase_errors.append({'input':list(s),'output':serial(got)})
assert len(phase_errors)==4
# Arbitrary register layout samples, including the first/last wires and spectator bits.
layouts=[(4,(0,1,3)),(4,(3,1,0)),(5,(1,4,2))]
layout_checks=[]
for n,wires in layouts:
 word=[tuple([g[0]]+[wires[i] for i in g[1:]]) for g in expanded]
 for s in product((0,1),repeat=n):
  t=list(s);t[wires[2]]^=s[wires[0]]&s[wires[1]]
  assert run(word,s,n)=={tuple(t):one}
 layout_checks.append({'register_width':n,'control_control_target':wires,'all_basis_inputs_checked':2**n,'exact_match':True})
pin={'commit': 'd6ec0bac4dd354a26cda24794d7ac68123bebdb6'}
result={'checked_at':datetime.datetime.now(datetime.timezone.utc).isoformat(),'grade':'exact external arithmetic experiment; not a Lean theorem or kernel replay','source_commit':pin['commit'],'source_url':f'https://github.com/Qiskit/qiskit/blob/{pin["commit"]}/crates/circuit/src/standard_gate/mod.rs#L1301','source_sha256':'3391d866f4db5e2d0f4ebed065abb596e6af73c0722e1b2df093d39531cf802f','gate_count':33,'gate_word':expanded,'basis_checks':checks,'spectator_layout_checks':layout_checks,'negative_control':{'change':'omit T on first control','destinations_still_match':True,'phase_error_count':4,'examples':phase_errors},'remaining':'Lean proof of exact matrix equality for arbitrary pairwise-distinct wires, well-formedness and gate count; then evaluator and timed generator.'}
with Path(args.output).open('x') as out: out.write(json.dumps(result,indent=2)+'\n')
print('PASS: exact 33-gate word, all 8 basis columns, 64 embedded basis cases; missing-T negative control has 4 phase errors despite correct destinations.')
