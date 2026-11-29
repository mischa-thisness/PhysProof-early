---
name: staged_olean_overlay
description: "s917 — compile an untracked staged module that imports ANOTHER staged module, without touching the tree: lean -o into a symlink mirror of the build, prepend to LEAN_PATH"
metadata:
  node_type: memory
  type: feedback
  originSessionId: fc455fe6-e528-4db0-b6e9-27a6ce421c10
  modified: 2026-10-05T17:54:11.687Z
---

To check staged file B (untracked) that imports staged file A before either lands:

```
OV=<scratch>/overlay; rm -rf $OV && mkdir -p $OV
cp -as $ROOT/.lake/build/lib/lean/PhysProof $OV/PhysProof
cp -as $ROOT/.lake/build/lib/lean/PhysProof.olean $OV/
rm -f $OV/PhysProof/<path>/A.olean
lake env bash -c "cd $STG && lean -DmaxHeartbeats=500000 ... --root=$STG -o $OV/PhysProof/<path>/A.olean $STG/PhysProof/<path>/A.lean"
lake env bash -c "LEAN_PATH=$OV:\$LEAN_PATH lean ... B.lean"
```

**Why:** an overlay holding only A.olean fails: Lean resolves the whole `PhysProof` package from the FIRST search-path entry that has a `PhysProof/` dir, so every other in-tree import ("object file .../AssertPureKernel.olean does not exist") breaks. The `cp -as` mirror makes the overlay a complete package. `--root` keeps A's module name right (private-name mangling).

**How to apply:** let a fleet stage a whole dependent layer in one workflow (s917 staged BayesLearnerProgress against staged PrequentialProgress). The mirror is full of symlinks into `.lake/build`: keep it out of every commit. Re-check B against the tree once A lands, because A may be edited at landing (s917: a comment edit made the overlay olean stale). Complements [[lock_free_probe_fleet]].
