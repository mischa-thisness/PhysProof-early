# Evidence for the hasMassGap review

These are standalone Lean probes and notes behind `../hasmassgap-vacuity-2026-11-01.md`. None of them is
in the build.

**Provenance.** The probes were first written between 2026-11-04 and 2026-11-05 in a RAM scratch
directory, which a reboot on 2026-11-06 wiped. Every file here was rebuilt on 2026-11-07 by replaying the
recorded tool calls from the session transcripts. The replay stubbed out `lean`, `lake`, `leanchecker`,
`make` and `git` writes, so any log it produced would show a compile that never ran. All such logs were
removed. For the density chain, the rebuilt sources match the SHA-256 hashes the fleet recorded before
the reboot (`density-kernel/notes/sha256.txt`).

**What counts as compile evidence.**

- `compile-check-2026-11-07/`: the committed sources, compiled exactly as committed into a fresh build
  tree against main's oleans, with one log per module. 78 modules, all exit 0, no `sorry`, 676 axiom
  prints. Three probes print project axioms on purpose:
  - `round1/audit/L4Axioms` and `L4Wit` list the repo's axiom carriers.
  - `fredenhagen/tie/WightmanFreeRealization` has `freeWightman_eq`, an equality with the repo's
    `freeScalarField`, which carries `freeScalarField_locality_axiom`.

  `build_committed.py` reruns the check.
- `rebuild-2026-11-07/`: the first recompile after the replay, from the replay tree.
- `round1/audit/census-2026-11-07/`: the kernel census metaprograms rerun on 2026-11-07, with their TSV output.
- The `skeptic-round3/` folders: work done live on 2026-11-07 by the third-round skeptics, with their
  own logs, mutants and checkpoints.

Notes and `CHECKPOINT.md` files from before the reboot are the agents' own text, rebuilt from the
transcripts. Their claims about compile runs and mutants are claims, not logs. The third-round skeptics
reran what they could.

| Folder | What it holds |
|---|---|
| `round1/` | First-round probes from 2026-11-04: predicate chain, reduction to density, rods, sharp collar rate, operator view, audit and census metaprograms, candidate collar patch |
| `density-kernel/` | The density chain and `free_scalar_not_hasMassGap`. `README.md` gives the compile order |
| `fredenhagen/` | Fredenhagen 1985 in Lean with his exact prefactor, controls, and the free-net instance |
| `fredenhagen/tie/` | `WightmanRealization`, `realized_transfer`, and the nondegeneracy counter-model. `deps/` holds copies it compiles against. `skeptic-round3/dens/` has the unconditional `free_realized_not_hasMassGap` |
| `commutation/` | The commutation-premise predicate, its free-net iff, its incomparability with `hasMassGap`, and the published prefactor |
| `doublecone/` | No uniform collar bound on double cones, with numerics scripts |
| `literature/` | Literature notes (Araki 1963, Strohmaier 2000 and others) and my reading of Fredenhagen 1985 |
| `reviewer-reports/` | Structured results of every workflow agent (round 1, round 2, round 3, final check) from the surviving journals, and the two standalone reviews of the first draft, with scratch paths normalised |

Scripts carry the scratch directory they were written for, so set the directory variables at their top
before running them. Files named `*Probe*.lean` were left out because commits block them.
`round1/candidate/CollarCandidateCheck.lean` is the renamed copy of the patch check. It and
`Transfer.lean` need the candidate patch compiled to an overlay; `round1/candidate/README.md` explains how.
