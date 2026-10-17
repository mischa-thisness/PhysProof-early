#!/usr/bin/env python3
"""Independent public-prompt TheoPhysEval calculations, not official grading.

Run: python numerics.py theta|lysogeny|shear --output FILE
Authored by Codex / GPT-6-Astra, 2026-10-17. No reference answers consulted.
"""
import argparse
import hashlib
import json
import math
import platform
import time
from pathlib import Path

import mpmath as mp
import numpy as np
import scipy
from scipy.integrate import quad, solve_ivp
from scipy.optimize import brentq, minimize_scalar
from scipy.special import gammaln


def theta_logistic():
    theta = 2
    def moment_equation(a):
        return gammaln(a+1) + gammaln(a)-2*gammaln(a+0.5)-math.log(2)
    a = brentq(moment_equation, 0.01, 10, xtol=1e-14)
    b = math.exp(2*(gammaln(a+.5)-gammaln(a)))
    sigma = 2/(2*a+1)
    K = math.sqrt(1/(sigma*b))
    norm = 2*math.exp(a*math.log(b)-gammaln(a))
    # x=t^(1/(2a)) removes the singular density at x=0.
    def laplace(v):
        f = lambda t: norm/(2*a)*math.exp(-b*t**(1/a)-v*t**(1/(2*a)))
        return quad(f,0,1,epsabs=2e-13,epsrel=2e-13)[0] + quad(f,1,np.inf,epsabs=2e-13,epsrel=2e-13)[0]
    v = brentq(lambda v:laplace(v)-.05,1,1000,xtol=1e-10)
    moments = [quad(lambda x: norm*x**(2*a-1+j)*math.exp(-b*x*x),0,np.inf,epsabs=1e-11)[0] for j in range(3)]
    # Independent high-precision special-function representation of the Laplace transform.
    mp.mp.dps=60
    am=mp.findroot(lambda z:mp.gamma(z+1)*mp.gamma(z)/mp.gamma(z+mp.mpf('.5'))**2-2,(mp.mpf('.1'),mp.mpf('.5')))
    bm=(mp.gamma(am+mp.mpf('.5'))/mp.gamma(am))**2
    def lm(v):
        nu=2*am
        return 2*bm**am/mp.gamma(am)*mp.gamma(nu)*(2*bm)**(-nu/2)*mp.exp(v*v/(8*bm))*mp.pcfd(-nu,v/mp.sqrt(2*bm))
    vm=mp.findroot(lambda z:lm(z)-mp.mpf('.05'),(mp.mpf(v)*mp.mpf('.99'),mp.mpf(v)*mp.mpf('1.01')))
    return {'task':'theta-logistics','paper_problem':'A.2.1','theta1':{'shape':1,'b':1,'sigma':1,'K':2,'V':19},'theta2':{'shape':a,'b':b,'sigma':sigma,'K':K,'V':v,'moments_quadrature':moments,'nondetection':laplace(v)},'ratio':v/19,'ratio_one_decimal':round(v/19,1),'independent_special_function':{'precision_decimal_digits':60,'shape':str(am),'V':str(vm),'ratio':str(vm/19),'absolute_V_discrepancy':abs(v-float(vm))},'method':'zero-current stationary density; transformed adaptive quadrature and parabolic-cylinder function'}


def lysogen_state(f1,f2,tend=160,rtol=1e-9,method='DOP853',representation='log'):
    if representation=='log':
        def rhs(t,y):
            B=math.exp(y[0]); L1,L2=y[1:3]; P1=math.exp(y[3]); P2=math.exp(y[4]); N=B+L1+L2
            return [1-N-P1-P2,L1*(1-N)+f1*B*P1,L2*(1-N)+f2*B*P2,(100*(1-f1)-1)*B-L1-L2,(100*(1-f2)-1)*B-L1-L2]
        initial=[math.log(.001),0,0,math.log(1e-7),math.log(1e-7)]
    else:
        def rhs(t,y):
            B,L1,L2,P1,P2=y; N=B+L1+L2
            return [B*(1-N-P1-P2),L1*(1-N)+f1*B*P1,L2*(1-N)+f2*B*P2,P1*((100*(1-f1)-1)*B-L1-L2),P2*((100*(1-f2)-1)*B-L1-L2)]
        initial=[.001,0,0,1e-7,1e-7]
    sol=solve_ivp(rhs,(0,tend),initial,method=method,rtol=rtol,atol=rtol*1e-4)
    if not sol.success: raise RuntimeError(sol.message)
    y=sol.y[:,-1]
    state=np.array([math.exp(y[0]),y[1],y[2],math.exp(y[3]),math.exp(y[4])]) if representation=='log' else y
    denom=state[1]+state[2]
    payoff=float((state[1]-state[2])/denom) if denom>0 else None
    physical_rhs=np.asarray(rhs(tend,y))
    if representation=='log':physical_rhs[[0,3,4]]*=state[[0,3,4]]
    return {'payoff':payoff,'state':state.tolist(),'nfev':sol.nfev,'time':tend,'solver_coordinate_rhs_max_abs':float(np.max(np.abs(rhs(tend,y)))),'physical_rhs_max_abs':float(np.max(np.abs(physical_rhs))),'rtol':rtol,'method':method,'representation':representation}


def lysogeny():
    def payoff(f1,f2,**kw): return lysogen_state(f1,f2,**kw)['payoff']
    def gradient(f):
        h=1e-5
        return (payoff(f+h,f)-payoff(f-h,f))/(2*h)
    scan=[{'f':float(f),'own_gradient':gradient(float(f))} for f in np.linspace(.01,.5,26)]
    brackets=[(x['f'],y['f']) for x,y in zip(scan,scan[1:]) if x['own_gradient']*y['own_gradient']<0]
    candidates=[brentq(gradient,x,y,xtol=2e-10) for x,y in brackets]
    if len(candidates)!=1: raise RuntimeError(f'Expected unique interior candidate; got {candidates}')
    f=candidates[0]
    # Check global deviation grid, then refine every local maximum with a bounded optimizer.
    grid=np.linspace(0,1,201)
    values=np.array([payoff(float(x),f) for x in grid])
    maxima=[]
    for i in range(1,len(grid)-1):
        if values[i]>=values[i-1] and values[i]>=values[i+1]:
            result=minimize_scalar(lambda x:-payoff(x,f),bounds=(float(grid[i-1]),float(grid[i+1])),method='bounded',options={'xatol':1e-10})
            maxima.append({'f':float(result.x),'payoff':float(-result.fun)})
    validation=[]
    for f1,f2 in [(f,f),(f-.01,f),(f+.01,f),(.01,f),(.5,f),(1,f)]:
        for method,representation,tend,rtol in [('DOP853','log',160,1e-9),('DOP853','log',320,1e-11),('Radau','direct',160,1e-10)]:
            validation.append({'f1':f1,'f2':f2,**lysogen_state(f1,f2,tend,rtol,method,representation)})
    return {'task':'bacteriophage-competition','paper_problem':'A.2.5','f_star':[f,f],'f_star_two_decimals':[round(f,2)]*2,'payoff':payoff(f,f),'derivative_scan':scan,'unilateral_deviation_grid':[{'f':float(x),'payoff':float(y)} for x,y in zip(grid,values)],'refined_local_maxima':maxima,'validation':validation,'model_assumption':'Logistic limitation uses total bacterial density B+L1+L2; infection consumes one phage; lysogens absorb both phage types. delta tends to infinity.','precision_scope':'Numerical global grid and local refinement, not a formal continuous-domain minimax certificate. (0,0) payoff is undefined and not used.'}


def shear_event(seed,nreal=100,ncycles=1000,first_average=801):
    rng=np.random.default_rng(seed)
    # Primary implementation follows absolute strain boundaries in each monotone segment.
    per=[]; events=0
    def draw_energy():
        while True:
            e=float(rng.normal(-.5,.05))
            if -1<e<0:return e
    for _ in range(nreal):
        e=-.1; center=0.; total=0.; total0=0.
        for c in range(1,ncycles+1):
            for start,end in [(0.,.9),(.9,-.9),(-.9,0.)]:
                direction=1 if end>start else -1
                while True:
                    boundary=center+direction*math.sqrt(-e)
                    if direction*(end-boundary)<0:break
                    center=boundary;e=draw_energy();events+=1
            if c>=first_average:total+=e+center*center;total0+=e
        per.append([total/(ncycles-first_average+1),total0/(ncycles-first_average+1)])
    arr=np.asarray(per)
    return {'algorithm':'absolute-boundary events','seed':seed,'realizations':nreal,'cycles':ncycles,'average_cycles':[first_average,ncycles],'mean_E':float(arr[:,0].mean()),'mean_E0':float(arr[:,1].mean()),'standard_error_between_realizations':(arr.std(axis=0,ddof=1)/math.sqrt(nreal)).tolist(),'per_realization_means':per,'transitions':events}


def shear_renewal(seed,nreal=100,ncycles=1000,first_average=801):
    rng=np.random.Generator(np.random.Philox(seed))
    # Independent formulation: travel distances between renewals. At a reversal,
    # first waiting distance is h + r, where r is progress beyond previous center.
    hs=np.sqrt(-rng.normal(-.5,.05,size=(nreal,6*ncycles)))
    # Truncation is explicit, even though a 10-sigma tail is extremely unlikely.
    bad=(hs<=0)|(hs>=1)|~np.isfinite(hs)
    while bad.any():hs[bad]=np.sqrt(-rng.normal(-.5,.05,size=int(bad.sum())));bad=(hs<=0)|(hs>=1)|~np.isfinite(hs)
    per=[]
    for k in range(nreal):
        h=math.sqrt(.1);r=0.; old_direction=1;index=0;total=total0=0.
        for cycle in range(1,ncycles+1):
            for direction,distance in [(1,.9),(-1,1.8),(1,.9)]:
                remaining=distance
                first=h-r if direction==old_direction else h+r
                if remaining<first:
                    r=(r if direction==old_direction else -r)+remaining
                else:
                    remaining-=first
                    while True:
                        h=float(hs[k,index]);index+=1
                        if remaining<h:break
                        remaining-=h
                    r=remaining
                old_direction=direction
            if cycle>=first_average:total+=-h*h+r*r;total0+=-h*h
        per.append([total/(ncycles-first_average+1),total0/(ncycles-first_average+1)])
    arr=np.asarray(per)
    return {'algorithm':'renewal-distance recurrence with Philox','seed':seed,'realizations':nreal,'cycles':ncycles,'average_cycles':[first_average,ncycles],'mean_E':float(arr[:,0].mean()),'mean_E0':float(arr[:,1].mean()),'standard_error_between_realizations':(arr.std(axis=0,ddof=1)/math.sqrt(nreal)).tolist(),'per_realization_means':per}


def shear():
    primary=shear_event(261016733)
    independent=shear_renewal(20261017)
    batches=[shear_event(261016734+i) for i in range(8)]
    long=shear_renewal(20261018,nreal=1000,ncycles=2000,first_average=1601)
    return {'task':'cyclic-shear-steady-state','paper_problem':'A.3.3','primary_prompt_sized_run':primary,'independent_prompt_sized_run':independent,'replicate_batches':batches,'convergence_longer_larger_run':long,'uncertainty_note':'Standard errors use independent realization means, not correlated cycle observations. Finite ensembles have no unique exact answer without a seed.'}


def main():
    p=argparse.ArgumentParser();p.add_argument('task',choices=['theta','lysogeny','shear']);p.add_argument('--output',type=Path,required=True);a=p.parse_args();start=time.time()
    result={'schema_version':1,'author':'Codex / GPT-6-Astra','evidence_grade':'independent numerical calculation from public prompt; no official grader used','source':'https://arxiv.org/html/2610.16733v1','source_version':'v1','script_sha256':hashlib.sha256(Path(__file__).read_bytes()).hexdigest(),'environment':{'python':platform.python_version(),'numpy':np.__version__,'scipy':scipy.__version__,'mpmath':mp.__version__},'result':{'theta':theta_logistic,'lysogeny':lysogeny,'shear':shear}[a.task]()}
    result['elapsed_seconds']=time.time()-start;a.output.write_text(json.dumps(result,indent=2)+'\n');print(json.dumps({'output':str(a.output),'elapsed_seconds':result['elapsed_seconds']}))


if __name__=='__main__':main()
