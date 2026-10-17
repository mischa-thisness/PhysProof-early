#!/usr/bin/env python3
"""Verify source binding and compare independently computed mathematical checks."""
import hashlib,json,math,subprocess
from pathlib import Path

p=Path(__file__).resolve().parent
def read(n):return json.loads((p/n).read_text())
num_hash=hashlib.sha256((p/'numerics.py').read_bytes()).hexdigest()
receipts=[read(n) for n in ['theta-results.json','lysogeny-results.json','shear-results.json']]
assert all(x['script_sha256']==num_hash for x in receipts)
theta,lys,shear=[r['result'] for r in receipts]
assert abs(theta['theta2']['moments_quadrature'][0]-1)<1e-9
assert abs(theta['theta2']['moments_quadrature'][1]-1)<1e-9
assert abs(theta['theta2']['moments_quadrature'][2]-2)<1e-9
assert theta['independent_special_function']['absolute_V_discrepancy']<1e-9
assert abs(theta['theta2']['nondetection']-.05)<1e-12
assert 0<theta['theta2']['sigma']<2 and theta['theta2']['K']>0
ode=lys['validation']; disagreements=[]
for i in range(0,len(ode),3):
    group=ode[i:i+3]
    disagreements.append(max(x['payoff'] for x in group)-min(x['payoff'] for x in group))
assert max(disagreements)<2e-9
assert max(x['physical_rhs_max_abs'] for x in ode)<1e-8
assert max(abs(sum(x['state'][:3])-1) for x in ode)<1e-8
# Preserve tiny direct-solver negative values as numerical error, not exact positivity.
minimum_population=min(min(x['state']) for x in ode)
assert minimum_population>-1e-10
assert max(x['payoff'] for x in lys['unilateral_deviation_grid'])<1e-8
assert max(x['payoff'] for x in lys['refined_local_maxima'])<1e-8
comparison=read('shear-convergence-results.json')['runs']; z=[]
for i,j in [(0,1),(1,2)]:
    z.append([abs(comparison[i][key]-comparison[j][key])/math.hypot(comparison[i]['standard_error_between_realizations'][n],comparison[j]['standard_error_between_realizations'][n]) for n,key in enumerate(['mean_E','mean_E0'])])
assert max(v for row in z for v in row)<3
game=read('threehole-results.json')
assert game['script_sha256']==hashlib.sha256((p/'threehole.py').read_bytes()).hexdigest()
assert game['payoff_against_each_column']==['2/3']*3
assert game['payoff_of_each_row_against_column_mix']==['2/3','2/3','0']
assert abs(game['linear_program']['maximin'][-1]-2/3)<1e-12
assert abs(game['linear_program']['minimax'][-1]-2/3)<1e-12
files={f.name:hashlib.sha256(f.read_bytes()).hexdigest() for f in p.iterdir() if f.is_file() and f.name!='validation.json'}
result={'schema_version':1,'author':'Codex / GPT-6-Astra','base_commit':'5dd1fec875bca46e4a78c1936f4999d69168072e','branch':subprocess.check_output(['git','branch','--show-current'],text=True).strip(),'status':'passed','checks':['source-bound result receipts','stationary normalization, mean and second moment','quadrature vs 60-digit special function','ODE solver and coordinate independence','ODE horizon and tolerance convergence','physical steady-state residual','201 sampled unilateral deviations plus refined local maxima','shear representation and horizon consistency using realization-level errors','exact three-hole saddle certificate and independent LP'],'max_ODE_payoff_discrepancy':max(disagreements),'max_physical_ODE_residual':max(x['physical_rhs_max_abs'] for x in ode),'minimum_recorded_population':minimum_population,'shear_comparison_pooled_standard_errors':z,'official_verifier_run':False,'lean_build_required_for_this_python_only_scope':False,'files_sha256':files,'limits':['Numerical computations are not Lean-kernel proofs.','Finite unilateral grid is not a formal global optimization certificate.','Monte Carlo ensembles do not yield a unique exact seed-free value.','Three-hole answer states symmetric placement prior explicitly.','Official benchmark access and grading are separate.']}
(p/'validation.json').write_text(json.dumps(result,indent=2)+'\n')
print(json.dumps({k:v for k,v in result.items() if k!='files_sha256'},indent=2))
