import subprocess,sys,os,re,shutil
V=sys.argv[1]; M=os.path.join(V,'mutants')
ENV=dict(os.environ)
def compile(name,src):
    p=os.path.join(M,name+'.lean'); open(p,'w').write(src)
    r=subprocess.run(['timeout','300','elan','run','leanprover/lean4:v4.36.0-rc2','lean','-DmaxHeartbeats=500000','-DautoImplicit=false','-DrelaxedAutoImplicit=false',p],capture_output=True,text=True,env=ENV,cwd=M)
    out=r.stdout+r.stderr
    open(os.path.join(M,name+'.out'),'w').write(out)
    errs=re.findall(r'^[^\n]*: error[^\n]*\n[^\n]*',out,flags=re.M)
    return r.returncode,errs,out
def mutate(base,old,new,count=1):
    s=open(os.path.join(V,base+'.lean')).read()
    n=s.count(old)
    if n<1: raise SystemExit('pattern missing: '+old)
    return s.replace(old,new,count)
muts=[
 ('MutA_half_interval','Commutation',"(∀ t : ℝ, |t| < r → Commute (hk.poincareAction (timeElement t) a) b) →\n      ‖hk.vacuum (a * b) - hk.vacuum a * hk.vacuum b‖ ≤\n        C * ‖a‖ * ‖b‖ * Real.exp (-Δ * r)\n\n/-! ## 2.","(∀ t : ℝ, |t| < r / 2 → Commute (hk.poincareAction (timeElement t) a) b) →\n      ‖hk.vacuum (a * b) - hk.vacuum a * hk.vacuum b‖ ≤\n        C * ‖a‖ * ‖b‖ * Real.exp (-Δ * r)\n\n/-! ## 2."),
 ('MutB_sign_flip','Commutation',"C * ‖a‖ * ‖b‖ * Real.exp (-Δ * r)\n\n/-! ## 2.","C * ‖a‖ * ‖b‖ * Real.exp (Δ * r)\n\n/-! ## 2."),
 ('MutC_rate_iff','Commutation',"HasCommutationClustering (theory m hm) Δ ↔ 0 < Δ ∧ Δ ≤ 2 * Real.pi * m := by","HasCommutationClustering (theory m hm) Δ ↔ 0 < Δ ∧ Δ ≤ 4 * Real.pi * m := by"),
 ('MutD_no_premise_in_reflected_bound','Commutation',"theorem reflected_product_bound (a b : globalAlgebra m hm) {r : ℝ}\n    (hc : ∀ t : ℝ, |t| < r → Commute (action m hm (timeElement t) a) b)\n","theorem reflected_product_bound (a b : globalAlgebra m hm) {r : ℝ}\n"),
 ('MutE_no_premise_in_analyticity','Commutation',"theorem analyticOnNhd_continuation_of_premise (a b : globalAlgebra m hm) {r : ℝ}\n    (hc : ∀ t : ℝ, |t| < r → Commute (action m hm (timeElement t) a) b) :","theorem analyticOnNhd_continuation_of_premise (a b : globalAlgebra m hm) {r : ℝ} :"),
 ('MutF_published_rate','Commutation',"      Real.exp (-(2 * Real.pi * m) * r) * Real.sqrt\n        (‖(a : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm).adjoint\n            (vacuum (OneParticleSpace m hm))‖ *\n          ‖(b : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)\n            (vacuum (OneParticleSpace m hm))‖ *\n          (‖(a : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)\n            (vacuum (OneParticleSpace m hm))‖ *\n          ‖(b : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm).adjoint\n            (vacuum (OneParticleSpace m hm))‖)) := by\n  refine (covariance_le_sqrt_legs","      Real.exp (-(4 * Real.pi * m) * r) * Real.sqrt\n        (‖(a : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm).adjoint\n            (vacuum (OneParticleSpace m hm))‖ *\n          ‖(b : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)\n            (vacuum (OneParticleSpace m hm))‖ *\n          (‖(a : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)\n            (vacuum (OneParticleSpace m hm))‖ *\n          ‖(b : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm).adjoint\n            (vacuum (OneParticleSpace m hm))‖)) := by\n  refine (covariance_le_sqrt_legs"),
 ('MutG_swap_direction','Commutation',"    Commute a (action m hm (timeElement t) b) := by\n  have h2","    Commute a (action m hm (timeElement (-t)) b) := by\n  have h2"),
 ('MutH_constant_halved','Commutation',"      ≤ C * ‖hk.net.embed _ a‖ * ‖hk.net.embed _ b‖ * Real.exp (-Δ * r) := by\n  have hlab","      ≤ (C / 2) * ‖hk.net.embed _ a‖ * ‖hk.net.embed _ b‖ * Real.exp (-Δ * r) := by\n  have hlab"),
 ('MutI_deterministic_coin','WhiteNoise',"def coin : Measure Bool := (2⁻¹ : ℝ≥0∞) • Measure.dirac true + (2⁻¹ : ℝ≥0∞) • Measure.dirac false","def coin : Measure Bool := (1 : ℝ≥0∞) • Measure.dirac true + (0 : ℝ≥0∞) • Measure.dirac false"),
 ('MutJ_shift_direction','WhiteNoise',"def T (g : PoincareCover) (x : Cfg) : Cfg := fun p => x (pointAction g p)","def T (g : PoincareCover) (x : Cfg) : Cfg := fun p => x (pointAction g⁻¹ p)"),
 ('MutK_toy_boost_acts','FrameToy',"  open Classical in if g = timeElement (g.1 0) then g.1 0 else 0","  g.1 0"),
 ('MutL_disjoint_dropped','WhiteNoise',"theorem truncated_zero_of_disjoint {O V : Set MinkowskiSpace} (h : Disjoint O V)\n    (a : A O) (b : A V) :","theorem truncated_zero_of_disjoint {O V : Set MinkowskiSpace}\n    (a : A O) (b : A V) :"),
 ('MutM_completion_removed','Separation',"theorem completion_not_hasMassGap (Δ : ℝ) : ¬ (completion (theory m hm)).hasMassGap Δ := by","theorem completion_not_hasMassGap (Δ : ℝ) : ¬ (theory m hm).hasMassGap Δ := by"),
]
only=set(sys.argv[2:])
for name,base,old,new in muts:
    if only and name not in only: continue
    src=mutate(base,old,new)
    rc,errs,out=compile(name,src)
    print('==',name,'exit',rc,'errors',len(errs))
    for e in errs[:4]: print('   ',e[:230].replace('\n',' | '))
    sys.stdout.flush()
