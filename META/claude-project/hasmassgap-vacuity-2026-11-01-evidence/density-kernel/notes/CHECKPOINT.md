# density architect checkpoint
2026-11-04. Route chosen: GAUSSIAN TRANSMUTATION (route G). No I0, no sphere means, no Gronwall,
no polynomial induction.
(T) int_{R3} exp(-l|x-c|^2) u(t,x) dx = (pi/l) exp(pi^2 m^2/l) int_R exp(-l tau^2) u(t+tau,c) dtau
exact, from Gaussian FT and omega^2=|p|^2+m^2. Then decay at rate D^2=(T'-|t|)^2 for every tilt
exp<a,y> (c=c0+a/(2l)->c0), Lerch double-exponential kernel gives ball integrals of exp<a,y> u = 0,
Stone-Weierstrass on span of real exponentials gives u(t,.)=0 on the ball.
Leaves compiled as statements: DensityLeaf{Transmutation,Decay,Lerch,ExpMoments,Pieces}.
num/transmutation_check.py: (T) verified by quadrature; see notes below.

## 17:5x DensitySkeleton.lean compiled: headline oneParticleTubeDensity and not_hasMassGap proved from
the five leaves, every assembly step a real proof; #print axioms shows only the leaves' sorryAx.

## Leaf T PROVED (DensityLeafTransmutation.lean, ~240 lines, axioms clean) in the first measured attempt.

## Leaves D and P PROVED (DensityLeafDecay.lean, DensityLeafPieces.lean), axioms clean. Remaining: L, M.

## Leaf M PROVED (DensityLeafExpMoments.lean). Remaining: L only. Proof in progress at scratch/DensityTryL.lean.

## 18:0x ALL FIVE LEAVES PROVED. Clean rebuild from an empty build/ exits 0 for every module.
#print axioms oneParticleTubeDensity and not_hasMassGap: [propext, Classical.choice, Quot.sound].
Files live on tmpfs (task forbids writing under /home): someone authorised must copy them out.

## 18:1x Controls compiled (DensityControls.lean). leanchecker replay of every density module exit 0
(direct binary with toolchain bin first on PATH; the elan-proxied invocation dumped core, exit 139,
even on the smallest module, so that crash is not about these modules). notes/sha256.txt has file hashes.
Architect done: nothing left open in the skeleton; see final report.

## Leaf L independently re-verified by the round 1 worker (closedBall_integral_eq_zero_of_gaussian_decay).
Recompile exit 0, olean byte-identical to build/, axioms [propext, Classical.choice, Quot.sound]. Mutants caught:
planted sorry shows sorryAx; R<=D fails at hgap; wrong bound exponent fails. Raw Expr of the verbatim assigned
statement equals the compiled type. Evidence in scratch/lerch-verify/. Source file not edited.

## Worker gaussian_decay_of_cylinder (leaf D): re-verified, file unchanged (sha256 1c27a92c...). Fresh compile into scratch/leafD-verify/build/ exit 0; olean byte-identical to build/DensityLeafDecay.olean; verbatim statement pinned (scratch/leafD-verify/PinD.lean); stronger-rate mutant fails.

## Integrator, fresh rebuild (2026-11-05 ~01:15Z). All modules recompiled from an empty build/, every exit 0, no sorry warning,
oleans byte-identical to the prior build. DensityEndToEnd.free_scalar_not_hasMassGap compiled, axioms [propext, Classical.choice, Quot.sound].
leanchecker exit 0 on all ten modules, exit 1 on a nonexistent module. Logs in notes/integrator/. README.md gives the compile order.

## Integrator, final (2026-11-05 ~01:30Z). Headline complete, no sorry anywhere in the chain.
Final fresh rebuild from an empty build/: all 12 modules exit 0 (notes/integrator/compile_all.out).
DensityEndToEnd.free_scalar_not_hasMassGap: [propext, Classical.choice, Quot.sound].
Replay: leanchecker exit 0 on the 12 density modules and on all 153 imported PhysProof modules; Mathlib not replayed.
Provenance: closure sources identical to main HEAD 1931d7e32, no olean older than its source; this is not an exact-commit receipt.
New checks: DensityAudit (same-Expr pin, closure contains all five leaves, one-point net has the gap, tube closure proper),
DensityCausalControl (shifted unit-box mode NOT in the tube closure, support outside the diamond). This closes the control the architect had left open.
Mutants: planted sorry shows sorryAx; same proof for the unit box rejected; dropped negation rejected (notes/integrator/mutants.out).
Everything is on tmpfs. Someone authorised must copy this directory out; hashes in notes/integrator/sha256-*.txt.
