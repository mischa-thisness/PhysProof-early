---
name: lean_431_migration_cost
description: "s787 — Lean 4.30→4.32.2 upgrade, MEASURED: PhysProof has 62 real breaks; the 4.31 error set is a strict SUBSET of 4.32.2's, so staging via 4.31 is pure overhead — go direct"
metadata: 
  node_type: memory
  type: project
  originSessionId: 1bcd6942-5904-4a2f-aea1-9b12888cdc36
  modified: 2026-08-04T03:29:14.760Z
---

**s787 (2026-08-03).** The Lean-QuantumInfo fork is fully migrated to v4.31.0
and pushed: fork rev **f970ef4fb77b6952bde4d6711ebfc1979383ea22** on
`forgejo/main`. All five modules PhysProof imports (`Finite.MState`,
`Finite.CPTPMap.Bundled`, `Finite.CPTPMap.CPTP`, `Finite.Entropy.VonNeumann`,
`Finite.Entropy.SSA`) build with 0 errors / 0 sorrys; the nine public SSA
results carry only `[propext, Classical.choice, Quot.sound]`.

**PhysProof was deliberately NOT migrated** — still `v4.30.0-rc1`, still pinned
to fork rev `c5b7505`, green at 8669 jobs. Re-pinning is Mischa's call
(governance prop-2026-08-02-006 covers the toolchain upgrade).

**The cost model, measured rather than estimated.** 4.31's real change is that
defeq checking respects transparency, so `convert` now emits congruence goals
that used to be absorbed. In SSA.lean **16 of 27 errors were that one shape**,
and every one closed by appending `<;> rfl` to the `convert`. Two families:
instance equalities (`Complex.instRing = NormedField.toNormedCommRing.toRing`
and friends) and coercion equalities that are literally `@[simp]`+`rfl` lemmas
(`HermitianMat.mat_inv`, `HermitianMat.mat_reindex`).

**PhysProof's own pass, MEASURED (three throwaway probe worktrees, s787).**
I predicted "the 101 `convert` sites predict the work" — **that prediction was
wrong**, and the probe refutes it. The fork's convert-dominance did NOT transfer,
because PhysProof's proofs are hand-written rather than machine-generated
convert-chains. Measured from a cold build of HEAD 895533327:

| | v4.31.0 | v4.32.2 (direct) |
|---|---|---|
| unique error sites | 114 | 123 |
| — assertion cascade (`… contains sorry`) | 49 | 51 |
| — `has already been declared` (delete local dup) | 7 | 7 |
| — PhysProof honesty assertions | 3 | 3 |
| **— REAL proof breaks** | **55** | **62** |
| files with real breaks | — | 17 |

**The decisive fact: the 4.31 site set is a strict SUBSET of the 4.32.2 set**
(114 in both, 0 unique to 4.31, 9 unique to 4.32.2). So **staging via 4.31 is
pure overhead** — a second full sweep of 358 files to avoid 7 real breaks.
**Go 4.30.0-rc1 → 4.32.2 directly**; skip 4.31 for PhysProof entirely.

Dominant shapes by unique site: unsolved goals 14 · `Type mismatch: After
simplification` 10 (→ `simpa … using!`) · `Function expected at` 7 ·
**`Ambiguous term` 7** (`smul_apply`/`sub_apply` now ambiguous between `_root_`
and `Matrix.` — qualify the name) · `apply` failed 5 · `rewrite` failed 4 ·
`Application type mismatch` 4. Concentration: FockSpace 15, MatrixLieGroup 10,
Curvature 8, PoincareGroup 6, HorizontalLiftPicard 5 = 44 of 62.

**Read raw error counts with suspicion**: 145 error *lines* → 123 unique
*sites* → 62 real breaks. One `ring_nf` line was reported 12 times, and 51
sites are PhysProof's own `assert_no_sorry` firing downstream of a broken
proof. The honesty tooling inflates the apparent count ~2×.

**Scheduling collision:** `Curvature.lean` (8) and `HorizontalLiftPicard.lean`
(5) are the live Layer-7 arc files — a migration would land on top of Stage 4.

Still maintenance, not opportunity: `Mathlib/Analysis/InnerProductSpace/` has
46 entries at both v4.30 and v4.32.2, so the upgrade unblocks nothing on the
YM road.

**Fork's 4.31→4.32.2 leg: DONE (s787), rev `38b8b75`.** Closure green at 8699
jobs, 0 sorrys, same three axioms. Nine files, and the profile shares almost
nothing with 4.31's — do not carry 4.31 intuitions in:
- **13×** `Strictness` gained an `Option Q(PartialOrder _)` index. Idiom: the
  `match pα? with | none => pure .none | some _pα => do` must BE the body — a
  match *inside* a `do` block does not refine the expected type.
- `Mathlib.Topology.Semicontinuous` → `Mathlib.Topology.Semicontinuity.Basic`
  (one stale import cascaded to ~70 bad-imports).
- **`LeftOrdContinuous` STRENGTHENED** to require `s.Nonempty` — the only real
  mathematical change; needed a genuine new case split. **Check whether
  PhysProof uses it before its own hop.**
- `A ^ (-1)` elaborates its exponent at `ℕ` now → ascribe `(-1 : ℤ)`.
- `linarith` no longer sees through `((fun x => 1) + id) t`.

**Counting inverts at 4.32:** fixing a root UNMASKS dependents hidden behind
`bad import`, so the count goes up before down (2→27→3→6→2→1→2→1→0). An early
full-repo build showed 80 errors of which **72 were cascade and 8 real** — and
the 8 were a floor. Always `grep -vc "bad import"` before quoting a number.

**Two failure modes that cost the most time**, both recorded in the fork's
`LEAN-4.31-MIGRATION.md` (read it before starting PhysProof's pass):
- A `failed to synthesize` that *also* mentions a heartbeat timeout is a budget
  problem — raise `synthInstance.maxHeartbeats`, don't hunt the instance.
- Inside `first | a | b | c`, a *partial* tactic (`congr! 1`, `constructor`,
  bare `simp`) counts as success while leaving subgoals, so later alternatives
  never run. Order alternatives total-first and put partial ones last.

**Do not trust a handoff doc's "these errors don't cluster" claim** — that
exact sentence was in the resume note and was wrong. Dump every goal
*statement* first and sort them before reading any single goal.

See [[loop_lock_fd_leak]], [[always_use_main]], [[lake_build_wrapper]].
