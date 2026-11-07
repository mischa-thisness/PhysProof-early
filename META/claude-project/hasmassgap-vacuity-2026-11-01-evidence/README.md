# Evidence for the hasMassGap review

Standalone Lean probes and notes behind `../hasmassgap-vacuity-2026-11-01.md`. Nothing here is in the
build. Every file was rebuilt on 2026-11-07 from the session transcripts, after a reboot wiped the RAM
scratch disk that held the originals, and recompiled against main's oleans (`rebuild-2026-11-07/`).

| Folder | What it holds |
|---|---|
| `round1/` | First-round probes (2026-11-04): predicate chain, reduction to density, rods, sharp collar rate, audit and census, candidate collar patch, reviewer reports |
| `density-kernel/` | The density chain and `free_scalar_not_hasMassGap`; `README.md` gives the compile order, `notes/` the fleet's hashes and logs |
| `fredenhagen/` | Fredenhagen 1985 in Lean with the exact prefactor, controls, free-net instance |
| `fredenhagen/tie/` | `WightmanRealization`, `realized_transfer`, the nondegeneracy counter-model; `deps/` holds copies it compiles against |
| `commutation/` | The literal-premise predicate, its free-net iff, the incomparability with `hasMassGap`, published prefactor |
| `doublecone/` | No uniform collar bound on double cones; numerics |
| `literature/` | Literature notes (Araki 1963, Strohmaier 2000 and others) and my reading of Fredenhagen 1985 |
| `reviewer-reports/` | Final reports of every reviewer and skeptic, verbatim, with scratch paths normalised |
| `rebuild-2026-11-07/` | The 2026-11-07 recompile logs and the axiom tally |

Scripts carry the scratch directory they were written for. Set the directory variables at their top
before running them. Files named `*Probe*.lean` were left out (commit-blocked); `round1/candidate/CollarCandidateCheck.lean`
is the renamed copy of the patch check.
