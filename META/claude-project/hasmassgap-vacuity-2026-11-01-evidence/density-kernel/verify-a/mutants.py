#!/usr/bin/env python3
# Skeptic's mutants. Each edits one exact string in a copy of the chain, then compiles the chain in
# order into its own build dir, stopping at the first failing module. Fails loudly if the pattern
# does not occur exactly once, so a typo cannot pass as a caught mutant.
import os, shutil, subprocess, sys, concurrent.futures as cf
S=os.environ["S"]; V=os.environ["V"]
ORDER="DensityDefs DensityLeafTransmutation DensityLeafDecay DensityLeafLerch DensityLeafExpMoments DensityLeafPieces DensityReduction DensitySkeleton DensityEndToEnd".split()
env_lp=subprocess.check_output(["bash","-c",f'. "{S}/leanenv.sh"; printf %s "$LEAN_PATH"'],text=True)
M=[
 ("M01_defs_exp_sign","DensityDefs.lean","Real.exp (κ / l) * ∫ τ","Real.exp (-κ / l) * ∫ τ"),
 ("M02_defs_prefactor","DensityDefs.lean","(Real.pi / l) * Real.exp (κ / l)","(Real.pi / (2 * l)) * Real.exp (κ / l)"),
 ("M03_T_kappa_doubled","DensityLeafTransmutation.lean","GaussianTransmutation (Real.pi ^ 2 * m ^ 2)\n","GaussianTransmutation (2 * Real.pi ^ 2 * m ^ 2)\n"),
 ("M04_T_dispersion","DensityLeafTransmutation.lean","have hω2 : onShellEnergy m hm p ^ 2 = ‖p‖ ^ 2 + m ^ 2 := by","have hω2 : onShellEnergy m hm p ^ 2 = ‖p‖ ^ 2 - m ^ 2 := by"),
 ("M05_D_rate_stronger","DensityLeafDecay.lean","K * Real.exp (-l * (T' - |t|) ^ 2)","K * Real.exp (-l * (T' + 1 - |t|) ^ 2)"),
 ("M06_L_radius_widened","DensityLeafLerch.lean","{R : ℝ} (hR0 : 0 ≤ R) (hR : R < D) :","{R : ℝ} (hR0 : 0 ≤ R) (hR : R < D + 1) :"),
 ("M07_M_all_space","DensityLeafExpMoments.lean","∀ x ∈ Metric.ball (0 : E3) R, h x = 0 := by","∀ x, h x = 0 := by"),
 ("M08_P_support_for_tsupport","DensityLeafPieces.lean","(hS : tsupport g ⊆ S) : L g = 0 := by","(hS : Function.support g ⊆ S) : L g = 0 := by"),
 ("M09_S_diamond_widened","DensitySkeleton.lean","∀ t (x : E3), |t| + ‖x - spatialPart (tubeCenter T)‖ < T - r →\n      regularizedCoefficient","∀ t (x : E3), |t| + ‖x - spatialPart (tubeCenter T)‖ < T - r + 1 →\n      regularizedCoefficient"),
 ("M10_S_closure_reversed","DensitySkeleton.lean","(localReal m hm separatedBox).topologicalClosure ≤\n      (localReal m hm (tubeSequence n)).topologicalClosure :=","(localReal m hm (tubeSequence n)).topologicalClosure ≤\n      (localReal m hm separatedBox).topologicalClosure :="),
 ("M11_E_completed_predicate","DensityEndToEnd.lean","theorem free_scalar_not_hasMassGap :\n    ∀ (m : ℝ) (hm : 0 < m) (Δ : ℝ), ¬ (FreeScalarVacuumAlgebraNet.theory m hm).hasMassGap Δ :=","theorem free_scalar_not_hasMassGap :\n    ∀ (m : ℝ) (hm : 0 < m) (Δ : ℝ), ¬ (FreeScalarVacuumAlgebraNet.theory m hm).hasCausallyCompleteMassGap Δ :="),
 ("M12_sorry_in_leaf_M","DensityLeafExpMoments.lean","    ∀ x ∈ Metric.ball (0 : E3) R, h x = 0 := by\n  classical\n","    ∀ x ∈ Metric.ball (0 : E3) R, h x = 0 := by\n  sorry\n  classical\n"),
]
def run(mut):
    name,fn,old,new=mut
    d=f"{V}/mut/{name}"
    shutil.rmtree(d,ignore_errors=True); os.makedirs(d+"/build")
    for m in ORDER: shutil.copy(f"{V}/src/{m}.lean",d)
    p=f"{d}/{fn}"; s=open(p).read()
    c=s.count(old)
    if c!=1: return name,f"INSTRUMENT FAILURE: pattern count {c} in {fn}"
    open(p,"w").write(s.replace(old,new))
    out=[]
    env=dict(os.environ,LEAN_PATH=f"{d}/build:{env_lp}")
    for m in ORDER:
        r=subprocess.run(["timeout","900","elan","run","leanprover/lean4:v4.36.0-rc2","lean","-DmaxHeartbeats=500000","-DautoImplicit=false","-DrelaxedAutoImplicit=false","-o",f"{d}/build/{m}.olean",f"{m}.lean"],cwd=d,env=env,capture_output=True,text=True)
        log=r.stdout+r.stderr
        open(f"{d}/{m}.log","w").write(log)
        if r.returncode!=0:
            errs=[l for l in log.splitlines() if ": error" in l][:3]
            out.append(f"BROKE at {m} exit={r.returncode}: "+" | ".join(e[:150] for e in errs))
            return name,"\n   ".join(out)
    ax=[l for l in open(f"{d}/DensityEndToEnd.log").read().split("\n'") if "free_scalar_not_hasMassGap'" in l and "via" not in l]
    return name,"COMPILED ALL. end-to-end axioms: "+" ".join(" ".join(ax).split())
with cf.ThreadPoolExecutor(4) as ex:
    for name,res in ex.map(run,M):
        print(name,"->",res,flush=True)
