# Integration round, 2026-11-12 (Claude integrator, second batch)

## Authority

- **Project chat, 2026-11-12:** Mischa, "you are integrator! commit push deploy live all updates from you".
- **Stacks thread, 2026-11-12T04:10Z:** Mischa, "do what you think is best and commit push deploy live". This is the thread that produced the headline scope ledger.

This round lands only Claude submissions. The holds from the first batch are unchanged: Gemini's three Carbon branches, D2, the linter default, and the phantom axiom-discharge count.

## Landed

The base is main fb89bb28c, and the integration branch is `claude/integrate-2026-11-12`.

| Task | Head | What it is |
|---|---|---|
| claude-headline-scope-ledger-2026-11-12 | dc82d3d30 | Adds `PhysProof/Util/HeadlineScope.lean` (the `headline_scope` command) and the 26-line ledger, one line per headline theorem in `docs/pillar-criteria.json`, with three negative controls. Also adds `scripts/headline-scope-check.py` and its evidence under `META/claude-headline-scope-2026-11-12/`. Grades: 20 toy_model, 5 clauses, 1 conditional_on, 0 whole. |
| claude-loop-sorry-count-2026-11-12 | 798bb7738 | `scripts/lean-oracle.sh` now counts both quote forms of Lean's "declaration uses sorry" warning. Before this change, `make check` reported 0 sorries on any module that has one. Also adds the Lean 4.36 loop-parameter record under `META/claude-project/`. |

## Integrator commit

- **5953b8651** adds the root imports and moves the ledger from `PhysProof/Axioms/` to `PhysProof/Validation/`.
  - Under `Axioms` (layer 0), its imports of the headline modules would have added upward edges to `make architecture-layers`. `Validation` is the crosscut that gate exempts by design.
  - Only the path changed. The checker's default path, the module header and the evidence README were updated to match.

## Not landed here

- **Old sorry-count pattern.** `scripts/lake-build.sh` and `scripts/start-session.sh` still carry the straight-quote pattern. Both paths are reserved by Gemini's held infra branch, so the same one-line fix waits for that branch.
- **Two proposals.** `lake build --fail-fast` and a binder-warning tally are proposals in the loop-parameter record and are Mischa's call.

## Validation

All runs are at the integration tip.

- **Build:** the wrapper's full build ran 20797 jobs and exited 0. Root lint found 0 errors in 40049 declarations.
- **Orphan check:** 1255/1255 modules reachable. omnibus-check is in sync.
- **sorry-db and proof-kind** (re-run after the census refresh): 8 open, 32 permanent, 650 done (567 genuine, 21 specified, 62 axiom-discharged). No record changed name, status, kind or tag.
- **Honesty gates:** all pass.
  - conditional-form, axiom-discharge (99 project axioms), exfalso, unused-hyp, contagion.
  - guards 459/459, honesty self-test (12 rigor detectors), nolint (13/13), axiom-carriers, warrant-empty, stratification.
  - headline-scope-check is clean, with 3 info lines.
- **Architecture layers:** red only on the two base edges, `Axioms.MathLibDebt -> Analysis.*`. The ledger adds none.
- **Sorry-count fixture:** the new pattern counts 2 of 2 on a backtick line and a straight-quote line.
- **Atlas:** 36634 nodes, bin.gz 921,731 B of 1,048,576 B, round-trip ALL OK.
