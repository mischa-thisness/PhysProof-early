# Density chain: compile order

Fresh compile, in this order. `compile_all.sh` runs all of it; each module's olean goes in `build/`.

1. `DensityDefs`
2. `DensityLeafTransmutation` (leaf T, imports DensityDefs)
3. `DensityLeafDecay` (leaf D, imports DensityDefs)
4. `DensityLeafLerch` (leaf L, imports DensityDefs)
5. `DensityLeafExpMoments` (leaf M, imports DensityDefs)
6. `DensityLeafPieces` (leaf P, imports DensityDefs)
7. `DensityReduction` (byte-identical copy of `evidence/density/Density.lean`, same SHA-256)
8. `DensitySkeleton` (imports 2 to 7; headlines `oneParticleTubeDensity`, `not_hasMassGap`)
9. `DensityEndToEnd` (imports 8; `free_scalar_not_hasMassGap`, the end-to-end theorem)

Checks, not part of the chain; nothing above imports them:

10. `DensityControls` (imports 8)
11. `DensityCausalControl` (imports 7; the shifted mode is outside the tube closure)
12. `DensityAudit` (imports 9, 10, 11; statement pin, closure walk, controls; writes two lists to
    `notes/integrator/`, so compile it from this directory)

Command for one module, from this directory, in bash:

    . ../../../leanenv.sh
    export LEAN_PATH="$PWD/build:$LEAN_PATH"
    timeout 900 elan run leanprover/lean4:v4.36.0-rc2 lean -DmaxHeartbeats=500000 \
      -DautoImplicit=false -DrelaxedAutoImplicit=false -o "build/$MOD.olean" "$MOD.lean"

`replay_all.sh` replays the density modules through `leanchecker`, `replay_imports.sh` the PhysProof
modules they import, and `provenance_check.py` compares the imported sources with main's HEAD.
Use the toolchain's `leanchecker` binary directly: `elan run ... leanchecker` dumped core here.
Logs are in `notes/integrator/`.
