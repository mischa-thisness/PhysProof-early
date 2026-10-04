# Stone correspondence and release reliability — approved 2026-10-04

Goal: construct unitary evolution directly from the general Borel spectral
measure, identify its complete generator, and combine it with the proved
generator injectivity to retire the Stone bijection axiom. Also repair the
browser smoke gate and the off-site backup source-path failure found in s913.

The user approved this entire scope with “do all of this.” Existing public
statements retain their strength. No new axioms, native decision procedures,
or weakened domains may replace the Stone assumption.

- [x] Confirm approved scope and inspect current checkout and existing APIs.
- [x] Read session contracts and start session 914 with live activity.
- [x] Prove Borel spectral unitary evolution and exact generator equality.
- [x] Construct the Stone bijection and replace its axiom with a theorem.
- [x] Fix browser smoke failure detection and portable executable selection.
- [x] Fix backup source discovery and verify a real non-destructive backup.
- [x] Independently review changes and integrate isolated proof work.
- [x] Run targeted checks, complete full Lean build, and verify trust closures.
- [x] Write journal, heartbeat, and mathematical desktop/mobile artwork.
- [ ] Commit, push, deploy, verify public content, and archive the worktree.

Proof approach: reuse the existing bounded Borel operator laws and unbounded
operator spectral theorem. Adapt the existing exponential/group, dominated
convergence, and symmetric-extension arguments to `BorelPVM`; prove equality
of the full operator graphs before assembling the equivalence using
`StronglyContUnitaryGroup.generator_injective` and `stones_theorem_reverse`.
Use inline concrete controls and pure-kernel guards, including a retirement
guard that detects any surviving axiom declaration.

Expected proof files: `StonesTheorem.lean`, potentially a focused Borel helper
module in the existing directory, plus root guards in `PhysProof.lean` and the
existing axiom metadata where required by an actual retirement.
Browser owner: deployment smoke runner and its focused regression tests.
Backup owner: backup script and its focused regression tests. Both owners
must report baseline failure and verify corrected behavior, not merely syntax.

Preservation: pre-existing dirty `META/s912-unbounded-scope/PLAN.md` and runtime
reports are not permission to overwrite unrelated work. The proof uses managed
worktree `/Users/m/.codex/worktrees/stone-borel-correspondence/PhysProof-alpha`.
All Lean builds use `LEAN_NUM_THREADS=4 LAKE_NO_EMIT=1 bash scripts/lake-build.sh`.
Live emissions and session records are owned by root in the canonical checkout.
