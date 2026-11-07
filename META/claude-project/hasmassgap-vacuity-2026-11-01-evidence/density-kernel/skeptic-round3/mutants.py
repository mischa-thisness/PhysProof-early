#!/usr/bin/env python3
"""skeptic-round3 mutant runner (real lean, not the reconstruction shims).

Source mutants: one exact-string edit in a copy of one chain file; that file and everything downstream
of it are recompiled into the mutant's own build dir, which is placed BEFORE skeptic-round3/build on
LEAN_PATH, so upstream modules come from the fresh unmutated build. A pattern that does not occur
exactly once is reported as INSTRUMENT FAILURE, never as caught.

File mutants: the colleagues' standalone mutant files (skeptic-math/mut, scratch/integrator/mutants),
compiled check-only against skeptic-round3/build.

The lean binary is called by absolute toolchain path and its exit code and stderr are recorded, so a
PATH shim cannot fake a result; a run whose log is empty is flagged."""
import os, shutil, subprocess, sys, concurrent.futures as cf

S = "/home/mischa/projects/PhysProof-scratch/hasmassgap-recon/root/scratchpad"
DEN = S + "/probes/round2/density"
R3 = DEN + "/skeptic-round3"
LEAN = os.path.expanduser("~/.elan/toolchains/leanprover--lean4---v4.36.0-rc2/bin/lean")
env_lp = subprocess.check_output(["bash", "-c", f'. "{S}/leanenv.sh"; printf %s "$LEAN_PATH"'], text=True)
DOWN = {
    "DensityDefs": ["DensityDefs", "DensityLeafTransmutation", "DensityLeafDecay", "DensityLeafLerch",
                    "DensityLeafExpMoments", "DensityLeafPieces", "DensitySkeleton", "DensityEndToEnd"],
    "DensityLeafTransmutation": ["DensityLeafTransmutation", "DensitySkeleton", "DensityEndToEnd"],
    "DensityLeafDecay": ["DensityLeafDecay", "DensitySkeleton", "DensityEndToEnd"],
    "DensityLeafLerch": ["DensityLeafLerch", "DensitySkeleton", "DensityEndToEnd"],
    "DensityLeafExpMoments": ["DensityLeafExpMoments", "DensitySkeleton", "DensityEndToEnd"],
    "DensityLeafPieces": ["DensityLeafPieces", "DensitySkeleton", "DensityEndToEnd"],
    "DensitySkeleton": ["DensitySkeleton", "DensityEndToEnd"],
    "DensityEndToEnd": ["DensityEndToEnd"],
}
# (name, file, old, new, what a correct chain must do)
M = [
 # the 12 of verify-a (definitions copied from verify-a/mutants.py)
 ("M01_defs_exp_sign", "DensityDefs", "Real.exp (κ / l) * ∫ τ", "Real.exp (-κ / l) * ∫ τ", "break"),
 ("M02_defs_prefactor", "DensityDefs", "(Real.pi / l) * Real.exp (κ / l)", "(Real.pi / (2 * l)) * Real.exp (κ / l)", "break"),
 ("M03_T_kappa_doubled", "DensityLeafTransmutation", "GaussianTransmutation (Real.pi ^ 2 * m ^ 2)\n", "GaussianTransmutation (2 * Real.pi ^ 2 * m ^ 2)\n", "break"),
 ("M04_T_dispersion", "DensityLeafTransmutation", "have hω2 : onShellEnergy m hm p ^ 2 = ‖p‖ ^ 2 + m ^ 2 := by", "have hω2 : onShellEnergy m hm p ^ 2 = ‖p‖ ^ 2 - m ^ 2 := by", "break"),
 ("M05_D_rate_stronger", "DensityLeafDecay", "K * Real.exp (-l * (T' - |t|) ^ 2)", "K * Real.exp (-l * (T' + 1 - |t|) ^ 2)", "break"),
 ("M06_L_radius_widened", "DensityLeafLerch", "{R : ℝ} (hR0 : 0 ≤ R) (hR : R < D) :", "{R : ℝ} (hR0 : 0 ≤ R) (hR : R < D + 1) :", "break"),
 ("M07_M_all_space", "DensityLeafExpMoments", "∀ x ∈ Metric.ball (0 : E3) R, h x = 0 := by", "∀ x, h x = 0 := by", "break"),
 ("M08_P_support_for_tsupport", "DensityLeafPieces", "(hS : tsupport g ⊆ S) : L g = 0 := by", "(hS : Function.support g ⊆ S) : L g = 0 := by", "break"),
 ("M09_S_diamond_widened", "DensitySkeleton", "∀ t (x : E3), |t| + ‖x - spatialPart (tubeCenter T)‖ < T - r →\n      regularizedCoefficient", "∀ t (x : E3), |t| + ‖x - spatialPart (tubeCenter T)‖ < T - r + 1 →\n      regularizedCoefficient", "break"),
 ("M10_S_closure_reversed", "DensitySkeleton", "(localReal m hm separatedBox).topologicalClosure ≤\n      (localReal m hm (tubeSequence n)).topologicalClosure :=", "(localReal m hm (tubeSequence n)).topologicalClosure ≤\n      (localReal m hm separatedBox).topologicalClosure :=", "break"),
 ("M11_E_completed_predicate", "DensityEndToEnd", "theorem free_scalar_not_hasMassGap :\n    ∀ (m : ℝ) (hm : 0 < m) (Δ : ℝ), ¬ (FreeScalarVacuumAlgebraNet.theory m hm).hasMassGap Δ :=", "theorem free_scalar_not_hasMassGap :\n    ∀ (m : ℝ) (hm : 0 < m) (Δ : ℝ), ¬ (FreeScalarVacuumAlgebraNet.theory m hm).hasCausallyCompleteMassGap Δ :=", "break"),
 ("M12_sorry_in_leaf_M", "DensityLeafExpMoments", "    ∀ x ∈ Metric.ball (0 : E3) R, h x = 0 := by\n  classical\n", "    ∀ x ∈ Metric.ball (0 : E3) R, h x = 0 := by\n  sorry\n  classical\n", "compile with sorryAx at end-to-end"),
 # skeptic-round3 mathematics mutants
 ("R13_defs_time_width", "DensityDefs", "(Real.pi / l) * Real.exp (κ / l) * ∫ τ : ℝ, Real.exp (-l * τ ^ 2) * u (t + τ) c", "(Real.pi / l) * Real.exp (κ / l) * ∫ τ : ℝ, Real.exp (-(2 * l) * τ ^ 2) * u (t + τ) c", "break"),
 ("R14_defs_l_dependence", "DensityDefs", "(Real.pi / l) * Real.exp (κ / l) * ∫ τ", "(Real.pi / l) * Real.exp (κ * l) * ∫ τ", "break"),
 ("R15_T_space_gaussian_width", "DensityLeafTransmutation", "          Complex.exp ((-(Real.pi ^ 2 * ‖p‖ ^ 2 / l) : ℝ) : ℂ)) := by\n  have hsub", "          Complex.exp ((-(Real.pi ^ 2 * ‖p‖ ^ 2 / (2 * l)) : ℝ) : ℂ)) := by\n  have hsub", "break"),
 ("R16_D_less_vanishing", "DensityLeafDecay", "(hvan : ∀ t x, |t| < T' → ‖x - c₀‖ < ε → u t x = 0)", "(hvan : ∀ t x, |t| < T' → ‖x - c₀‖ < ε / 2 → u t x = 0)", "break"),
 ("R17_L_kernel_reversed", "DensityLeafLerch", "def lerchKer (R Λ : ℝ) (x : E3) : ℝ := 1 - Real.exp (-Real.exp (Λ * (R ^ 2 - ‖x‖ ^ 2)))", "def lerchKer (R Λ : ℝ) (x : E3) : ℝ := 1 - Real.exp (-Real.exp (Λ * (‖x‖ ^ 2 - R ^ 2)))", "break"),
 ("R18_M_closed_ball_false_at_R0", "DensityLeafExpMoments", "∀ x ∈ Metric.ball (0 : E3) R, h x = 0 := by", "∀ x ∈ Metric.closedBall (0 : E3) R, h x = 0 := by", "break (statement false at R = 0)"),
 ("R19_P_bump_too_wide", "DensityLeafPieces", "let b : ContDiffBump y := ⟨r / 2, r, by positivity, by linarith⟩", "let b : ContDiffBump y := ⟨r / 2, 2 * r, by positivity, by linarith⟩", "break"),
 ("R20_S_cylinder_uneroded", "DensitySkeleton", "(ε := 1 / 4 - r) (regularizedCoefficient_transmutation m hm v f) ?_", "(ε := 1 / 4) (regularizedCoefficient_transmutation m hm v f) ?_", "break"),
 ("R21_S_diamond_time_uneroded", "DensitySkeleton", "∀ t (x : E3), |t| + ‖x - spatialPart (tubeCenter T)‖ < T - r →\n      regularizedCoefficient", "∀ t (x : E3), |t| + ‖x - spatialPart (tubeCenter T)‖ < T →\n      regularizedCoefficient", "break"),
 ("R22_S_wrong_mass_in_uc", "DensitySkeleton", "refine unique_continuation_of_transmutation (κ := Real.pi ^ 2 * m ^ 2)", "refine unique_continuation_of_transmutation (κ := 4 * Real.pi ^ 2 * m ^ 2)", "break"),
]
FILEMUT = [
 (DEN + "/skeptic-math/mut", "DensityMutWrongMass"), (DEN + "/skeptic-math/mut", "DensityMutDiamond"),
 (DEN + "/skeptic-math/mut", "DensityMutNoBound"), (DEN + "/skeptic-math/mut", "DensityMutNoCont"),
 (DEN + "/skeptic-math/mut", "DensityMutTarget"), (DEN + "/skeptic-math/mut", "DensityMutLerch"),
 (DEN + "/skeptic-math/mut", "DensityMutCrossBound"), (DEN + "/skeptic-math/mut", "DensityMutPositive"),
 (DEN + "/scratch/integrator/mutants", "DensityMutSorry"), (DEN + "/scratch/integrator/mutants", "DensityMutWrongRegion"),
 (DEN + "/scratch/integrator/mutants", "DensityMutPinWrong"),
]

def lean(args, cwd, lp):
    env = dict(os.environ, LEAN_PATH=lp)
    r = subprocess.run(["timeout", "900", LEAN, "-DmaxHeartbeats=500000", "-DautoImplicit=false",
                        "-DrelaxedAutoImplicit=false"] + args, cwd=cwd, env=env, capture_output=True, text=True)
    return r.returncode, r.stdout + r.stderr

def summarize(log):
    errs = [l for l in log.splitlines() if ": error" in l][:2]
    return " | ".join(e[:170] for e in errs)

def run_src(mut):
    name, mod, old, new, expect = mut
    d = f"{R3}/mut/{name}"
    shutil.rmtree(d, ignore_errors=True); os.makedirs(d + "/build")
    for m in DOWN[mod]:
        shutil.copy(f"{R3}/src/{m}.lean", d)
    p = f"{d}/{mod}.lean"; s = open(p).read()
    c = s.count(old)
    if c != 1:
        return name, expect, f"INSTRUMENT FAILURE: pattern count {c} in {mod}"
    open(p, "w").write(s.replace(old, new))
    lp = f"{d}/build:{R3}/build:{env_lp}"
    for m in DOWN[mod]:
        rc, log = lean(["-o", f"{d}/build/{m}.olean", f"{m}.lean"], d, lp)
        open(f"{d}/{m}.log", "w").write(log)
        if rc != 0:
            return name, expect, f"BROKE at {m} exit={rc} loglen={len(log)}: {summarize(log)}"
    ax = [l for l in open(f"{d}/DensityEndToEnd.log").read().split("\n'") if "free_scalar_not_hasMassGap'" in l and "via" not in l]
    return name, expect, "COMPILED ALL. end-to-end axioms: " + " ".join(" ".join(ax).split())

def run_file(item):
    src, mod = item
    d = f"{R3}/mut/file_{mod}"
    shutil.rmtree(d, ignore_errors=True); os.makedirs(d)
    shutil.copy(f"{src}/{mod}.lean", d)
    rc, log = lean([f"{mod}.lean"], d, f"{R3}/build:{env_lp}")
    open(f"{d}/{mod}.log", "w").write(log)
    sorry = "sorryAx" in log
    return mod, src.split("/density/")[1], f"exit={rc} loglen={len(log)} sorryAx={sorry} {summarize(log)}"

if __name__ == "__main__":
    os.makedirs(R3 + "/mut", exist_ok=True)
    with cf.ThreadPoolExecutor(3) as ex:
        for name, expect, res in ex.map(run_src, M):
            print(f"{name} [expect: {expect}] -> {res}", flush=True)
        for mod, where, res in ex.map(run_file, FILEMUT):
            print(f"FILE {where}/{mod} -> {res}", flush=True)
