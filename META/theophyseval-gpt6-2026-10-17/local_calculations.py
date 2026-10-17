#!/usr/bin/env python3
"""Public-appendix calculations; no reference answers or official grader imports.

Numerical checks are not Lean proofs or official verifier passes. Run with a
scientific Python environment. Matrices transcribed from rendered pp. 21-22.
"""
import argparse
import hashlib
import json
import platform
from pathlib import Path

import numpy as np
import scipy
from scipy.integrate import solve_ivp
from scipy.optimize import minimize, differential_evolution


def hamiltonian(u, v, phi=0.0):
    p, q = np.exp(2j*np.pi*u), np.exp(2j*np.pi*v)
    th, tt, td = -0.73, 0.19, 1.0
    h = np.zeros((6, 6), dtype=complex)
    for a, b in [(0,1), (1,2), (2,3), (3,4), (4,5), (5,0)]:
        h[a,b] = th*np.exp(1j*phi)
        h[b,a] = h[a,b].conjugate()
    for a,b,z in [(0,2,tt*p*q), (0,3,td*q), (0,4,tt*q),
                  (1,3,tt*q), (1,4,td/p), (1,5,tt/p),
                  (2,4,tt/p), (2,5,td/p/q), (3,5,tt/p/q)]:
        h[a,b], h[b,a] = z, z.conjugate()
    return h


def eig(x, phi=0.0):
    return np.linalg.eigvalsh(hamiltonian(*x, phi))


def gap(x, phi=0.0):
    e = eig(x, phi)
    return float(e[3]-e[2])


def torus_distance(x,y):
    d=np.abs(np.asarray(x)-y)
    return np.linalg.norm(np.minimum(d,1-d))


def nodes(n):
    grid=[(gap((u/n,v/n)),(u/n,v/n)) for u in range(n) for v in range(n)]
    found=[]
    # Refine a full-cell mesh, not just a symmetry path.
    for _,x in sorted(grid)[:240]:
        r=minimize(lambda y:gap(y)**2,x,method='Nelder-Mead',
                   options={'xatol':1e-13,'fatol':1e-26,'maxiter':1500})
        y=np.mod(r.x,1.0)
        y[np.minimum(y,1-y)<1e-10]=0
        if gap(y)<1e-9 and all(torus_distance(y,z)>1e-6 for z in found):
            found.append(y)
    found=sorted(found,key=lambda z:tuple(z.round(9)))
    result=[]
    for y in found:
        phases=[]
        for radius,count in [(0.002,256),(0.001,512)]:
            vec=[]
            for angle in np.arange(count)*2*np.pi/count:
                x=y+radius*np.array([np.cos(angle),np.sin(angle)])
                vec.append(np.linalg.eigh(hamiltonian(*x))[1][:,2])
            product=1+0j
            for i in range(count):
                overlap=np.vdot(vec[i],vec[(i+1)%count])
                product*=overlap/abs(overlap)
            phases.append({'radius':radius,'points':count,'phase_mod_2pi':float(np.angle(product)%(2*np.pi))})
        result.append({'uv':y.tolist(),'energy':float(np.mean(eig(y)[2:4])),
                       'residual_gap':gap(y),'berry_checks':phases})
    return {'grid':n,'nodes':result,'completeness':'finite-grid discovery plus local refinement; not a certified global count'}


def chern(n,phi):
    v=np.empty((n,n,6,3),complex)
    minimum_gap=float('inf')
    for i in range(n):
        for j in range(n):
            e,w=np.linalg.eigh(hamiltonian(i/n,j/n,phi))
            v[i,j]=w[:,:3]
            minimum_gap=min(minimum_gap,float(e[3]-e[2]))
    overlaps=[]
    for axis in [0,1]:
        o=np.linalg.det(np.einsum('...ai,...aj->...ij',v.conj(),np.roll(v,-1,axis=axis)))
        overlaps.append(o/np.abs(o))
    uu,uv=overlaps
    flux=np.angle(uu*np.roll(uv,-1,axis=0)/(np.roll(uu,-1,axis=1)*uv))
    return {'mesh':n,'chern':float(flux.sum()/(2*np.pi)),
            'mesh_minimum_gap':minimum_gap,'maximum_plaquette_flux':float(np.max(np.abs(flux)))}


def band_calculations():
    searches=[nodes(n) for n in [33,65]]
    cherns=[chern(n,.15) for n in [21,41,81,121]]
    # Time reversal is an independent sign control for the Chern calculation.
    reversed_chern=chern(61,-.15)
    extrema={}
    objectives={'direct':lambda x:gap(x,.15),'conduction':lambda x:float(eig(x,.15)[3]),
                'negative_valence':lambda x:float(-eig(x,.15)[2])}
    for name,fun in objectives.items():
        runs=[]
        for seed in [16733,16734,16735]:
            r=differential_evolution(fun,[(0,1),(0,1)],rng=seed,tol=1e-12,atol=1e-13,popsize=25,polish=True)
            runs.append({'seed':seed,'uv':r.x.tolist(),'value':float(r.fun),'success':bool(r.success)})
        extrema[name]=runs
    direct=min(x['value'] for x in extrema['direct'])
    indirect=min(x['value'] for x in extrema['conduction'])+min(x['value'] for x in extrema['negative_valence'])
    # Random probes check basic matrix semantics separately from optimizer success.
    rng=np.random.default_rng(16733)
    errors=[]
    for x in rng.random((100,2)):
        h=hamiltonian(*x,.15)
        errors.append(max(np.max(np.abs(h-h.conj().T)),
                          np.max(np.abs(h-hamiltonian(x[0]+1,x[1]-1,.15))),
                          np.max(np.abs(hamiltonian(-x[0],-x[1],-.15)-h.conj()))))
    assert max(errors)<1e-12
    assert all(abs(x['chern']-round(x['chern']))<1e-10 for x in cherns)
    assert len({round(x['chern']) for x in cherns})==1
    assert abs(reversed_chern['chern']+cherns[-1]['chern'])<1e-10
    return {'A5c':searches,'A5d':{'chern_convergence':cherns,'time_reversal_control':reversed_chern,
            'extrema':extrema,'direct_gap':direct,'indirect_gap':indirect,
            'matrix_control_max_error':float(max(errors)),
            'scope':'floating-point convergence evidence, without interval certification or official grading'}}


def thermostat():
    c0,c1=.75,.25
    b=c1+2*c0*c0
    def analytic(t):
        d=1+2*c0*t+b*t*t
        return np.array([(c0+b*t)/d,b/d])
    checks=[]
    for tol in [1e-8,1e-10,1e-12]:
        sol=solve_ivp(lambda t,y:[y[1]-2*y[0]**2,-2*y[0]*y[1]],(0,2),[c0,b],
                      method='DOP853',rtol=tol,atol=tol/100,dense_output=True)
        times=np.linspace(0,2,201)
        error=float(np.max(np.abs(sol.sol(times)-analytic(times))))
        checks.append({'rtol':tol,'success':bool(sol.success),'max_grid_error':error,
                       'alpha_2':float(sol.y[0,-1])})
    assert checks[-1]['max_grid_error']<1e-11
    return {'A3a':{'answer_rational':'7/19','answer_decimal':7/19,'C0':c0,'C1':c1,'b':b,
                   'ode_comparison':checks,'scope':'closed-form moment system, with Lean verification supplied separately'}}


def horizon():
    # Generalized curvature coefficients, distinct from the prompt's {-1,0,1} domain.
    k,kt,v,b=3.,2.,.75,1.
    roots=np.roots([v,-2*kt,b])
    branches=[]
    for r2 in roots:
        l2=k/(v-kt/r2)
        branches.append({'R_squared':float(r2),'L_squared':float(l2),
                         'positive':bool(r2>0 and l2>0),
                         'L':float(np.sqrt(l2)) if l2>0 else None,'R':float(np.sqrt(r2)) if r2>0 else None,
                         'equation_residual':float(abs(v-2*kt/r2+b/r2**2))})
    return {'A11a':{'branches':branches,
                    'scope':'algebraic conditional result for real curvature coefficients; not a derivation from Einstein equations',
                    'prompt_issue':'The same prompt requires k and ktilde in {-1,0,1} then sets them to 3 and 2. The numerical calculation extends their domain explicitly.'}}


def main():
    parser=argparse.ArgumentParser()
    parser.add_argument('--output',type=Path,required=True)
    args=parser.parse_args()
    result={'author':'GPT-6-Astra (Codex)','mode':'audit-assisted public-appendix calculation',
            'official_verifier_run':False,'official_score':None,
            'source_sha256':hashlib.sha256(Path(__file__).read_bytes()).hexdigest(),
            'environment':{'python':platform.python_version(),'numpy':np.__version__,'scipy':scipy.__version__}}
    result.update(thermostat()); result.update(horizon()); result.update(band_calculations())
    args.output.write_text(json.dumps(result,indent=2)+'\n')
    print(json.dumps({'output':str(args.output),'A3a':result['A3a']['answer_rational'],
                      'A5c_nodes':len(result['A5c'][-1]['nodes']),
                      'A5d':{k:result['A5d'][k] for k in ['direct_gap','indirect_gap']},
                      'official_score':None},indent=2))


if __name__=='__main__':
    main()
