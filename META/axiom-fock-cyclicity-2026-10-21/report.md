# Completed bosonic vacuum cyclicity and particle cutoffs

Author: Codex Fock cyclicity worker, physics subagent of the parent campaign.
Task: `axiom-fock-cyclicity-2026-10-21`; unassigned worker, no session borrowed.
Base: `85c4d81a79765e098c7f06a4ebec0b32e4982553` (fresh fetched origin/main).
Branch: `codex/axiom-fock-cyclicity-2026-10-21`.
The exact signed tip is pinned by the registry submission.

## Checked result

For any complex Hilbert space `h` and set `S` whose **complex linear span is dense**,
`dense_segalWordSpan` proves that the complex span of Segal field words applied to the
vacuum is dense in the actual completed bosonic Fock space. The indexed-label version
`dense_span_range_segalWord_map` accepts a map `f : ι → h` with dense complex span of its
range, and uses words over `List ι`. It does not require the label set itself to be dense.

The stronger theorem `closure_segalWordSpanLE` identifies the closure of the span of
words of length at most `N` exactly with `particleCutoff h N`, consisting of Fock vectors
whose sectors above `N` vanish. The bounded-operator helpers
`map_mem_finiteParticle_of_word_length` and
`map_mem_finiteParticle_of_indexed_word_length` therefore extend word-length preservation
to preservation of the actual finite-particle domain. No domain-invariance premise is
assumed in these extension results.

The proof exposes the existing completed symmetric pure-tensor map and proves its
creation/annihilation formulas. Strong induction subtracts the annihilation contraction
terms to express a pure n-particle tensor using words of length at most n. Continuous
multilinearity extends from the allowed generators one coordinate at a time. Closed
preimages of bounded sector injections extend to the Hilbert completions, and the actual
lp single-sector sum proves density and exact cutoff equality. No unbounded field is
applied to a full-Fock-norm limit.

This is a proof prerequisite: **no existing axiom is retired in this branch**. Parent
assembly can combine it with actual mass-shell density, covariance, vacuum invariance and
the test-function action law to retire representation multiplicativity and domain
invariance. Those model-level conclusions are not claimed here.

## Source preservation and scope

- `FockSpace.lean`: one 59-line block inserted before `end BoseFockSpace`, exporting the
  completed pure-tensor map and exact creation/annihilation formulas. Every pre-existing
  byte is preserved, as checked in `preservation.json`.
- `FockCyclicity.lean`: the new proof module and concrete controls, importing FockSpace and
  the existing strict kernel guard only. No dependence on ScalarField or a representation.
- Owned META: receipts, full logs, hashes, review, scoped scans and this report.

Final SHA-256:

- FockSpace: `7d3f148970980375ef1aebabc8edde1e265a4423e53901d32a4b2d22ee86fd4b`.
- FockCyclicity: `96187f60e4168872807435043ea960c0419f3af49baacbda9967263e99663b45`.

## Validation and controls

Final command:
`python3 META/axiom-fock-cyclicity-2026-10-21/build.py 10 PhysProof.Physics.QFT.FreeField.FockCyclicity`,
which runs the required `bash scripts/lake-build.sh` wrapper. **Build10 passed 8,274 jobs**
in 7.33 seconds. All 876 nested Lean/config source hashes were unchanged during compilation.
This is targeted validation, not a full root-module or integrated-branch build. There are
no warnings from the new module or new export block; existing FockSpace warnings remain.

All **28 new strict pure-kernel guards** pass (25 in the new module and three export guards).
The headline density and exact-cutoff theorems print precisely
`[propext, Classical.choice, Quot.sound]`. The proof does not use free-field representation,
covariance, domain-invariance or cyclicity axioms.

Concrete controls retain a genuine two-field vacuum contraction, show a zero letter gives
the zero vector, and prove real labels generate the complex one-mode Fock space. The pair
control distinguishes Segal words from creation-only pure tensors.

Four scoped scanners (vacuity, conditional form, axiom discharge, exfalso) report zero
findings; `git diff --check` passes. Heuristic scans supplement the formal proof. The full
failed logs and exact input hashes for builds01–05 and07 are retained; passing core08/09
and final10 are retained too. No failed run was overwritten or relabeled.

The private writable cache was COW-copied from the completed mass-shell-density worktree,
whose checked source was `e39bafa25b69441c5f3835f5a5b377bfb3d036f2`. That proof branch is
not a source dependency here. The changed FockSpace genuinely rebuilt in build04.
All builds used explicit worker identity, no session, `LAKE_NO_EMIT=1`, four Lean threads,
and unchanged compiler inputs. No timestamp normalization or freshness bypass occurred.

## Review and handoff

The analysis subagent independently reviewed the full mathematics, the final new wrappers
and controls, recomputed both final source hashes, and read the successful build10 receipt.
It found no mathematical or interface concern; see `independent-review.json`.

Gemini's Validation paths and canonical dirty work were preserved. No global lifecycle,
canonical report regeneration, main integration, deployment or publication occurred.
Merge only the exact submitted signed tip after review; combined full validation belongs
to the named integrator. Existing axiom counts remain unchanged for this prerequisite.
