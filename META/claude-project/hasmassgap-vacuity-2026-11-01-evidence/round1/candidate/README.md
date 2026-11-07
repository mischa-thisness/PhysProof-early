# Candidate retarget, not landed

`candidate.patch` retargets the Borchers bridge in `HaagKastler.lean` to `HKTheory.hasCollarMassGap`.
It applies to `origin/main` 2614e5ec7 with `patch -p1`. It is a draft for Mischa's decision.

To reproduce the check without touching a real tree:

1. Build an overlay directory of symlinks over the tree's `.lake/build/lib/lean`, removing the
   symlinks for `HaagKastler.*` so nothing writes through.
2. Compile the patched file to the overlay olean, using the lakefile options:
   `maxSynthPendingDepth=3`, `autoImplicit=false`, `relaxedAutoImplicit=false`,
   `maxHeartbeats=500000`, `pp.unicode.fun=true`.
3. Recompile the 43 non-root transitive importers in topological order into the overlay
   (`downstream-rerun.tsv`), then the root (`rerun-status.txt`).
4. Compile `CollarCandidateCheck.lean`, and `Transfer.lean` after compiling `rate/L3_Rate.lean` as
   module `L3Rate`, with the overlay first on `LEAN_PATH`.

`cc-variant.diff` is the 12-line causal-completion retarget of the same bridge. Only
`HaagKastler.lean` itself was compiled for it.

`consttypes.txt` and `constdelta.txt` are the measured olean differences.

The patched file's last edit was docstring-only and came after the 43-module rerun. The patched file
and `CollarCandidateCheck.lean` were recompiled after that edit.
