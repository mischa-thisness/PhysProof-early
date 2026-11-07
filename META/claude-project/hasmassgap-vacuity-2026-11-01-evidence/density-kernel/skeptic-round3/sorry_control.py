#!/usr/bin/env python3
"""Sorry controls: replace a leaf's whole proof body by `sorry`, recompile downstream, and check that
`sorryAx` reaches free_scalar_not_hasMassGap. Also the closure walk control: my DensityR3Joint must then show sorryAx too."""
import os, shutil, subprocess
S = "/home/mischa/projects/PhysProof-scratch/hasmassgap-recon/root/scratchpad"
R3 = S + "/probes/round2/density/skeptic-round3"
LEAN = os.path.expanduser("~/.elan/toolchains/leanprover--lean4---v4.36.0-rc2/bin/lean")
env_lp = subprocess.check_output(["bash", "-c", f'. "{S}/leanenv.sh"; printf %s "$LEAN_PATH"'], text=True)
CASES = [
  ("C1_sorry_leaf_L", "DensityLeafLerch", "    ∫ x in Metric.closedBall (0 : E3) R, g x = 0 := by\n", "#print axioms closedBall_integral_eq_zero_of_gaussian_decay"),
  ("C2_sorry_leaf_T", "DensityLeafTransmutation", "      (fun t x => regularizedCoefficient m hm v f (t, x)) := by\n", "#print axioms regularizedCoefficient_transmutation"),
]
for name, mod, head, tail in CASES:
    d = f"{R3}/mut/{name}"
    shutil.rmtree(d, ignore_errors=True); os.makedirs(d + "/build")
    for m in [mod, "DensitySkeleton", "DensityEndToEnd"]:
        shutil.copy(f"{R3}/src/{m}.lean", d)
    p = f"{d}/{mod}.lean"; s = open(p).read()
    assert s.count(head) == 1 and s.count(tail) == 1, name
    a = s.index(head) + len(head); b = s.index(tail)
    open(p, "w").write(s[:a] + "  sorry\n\n" + s[b:])
    env = dict(os.environ, LEAN_PATH=f"{d}/build:{R3}/build:{env_lp}")
    res = []
    for m in [mod, "DensitySkeleton", "DensityEndToEnd"]:
        r = subprocess.run(["timeout", "900", LEAN, "-DmaxHeartbeats=500000", "-DautoImplicit=false",
                            "-DrelaxedAutoImplicit=false", "-o", f"{d}/build/{m}.olean", f"{m}.lean"],
                           cwd=d, env=env, capture_output=True, text=True)
        log = r.stdout + r.stderr
        open(f"{d}/{m}.log", "w").write(log)
        res.append(f"{m}:exit={r.returncode}")
    e2e = open(f"{d}/DensityEndToEnd.log").read()
    blk = [l for l in e2e.split("\n'") if "free_scalar_not_hasMassGap'" in l and "via" not in l]
    print(name, " ".join(res), "| end-to-end:", " ".join(" ".join(blk).split()), flush=True)
