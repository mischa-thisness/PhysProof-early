# YangMillsClassical census unit — progress (session 905)

DONE: AdjointRep — WITNESSED (degenerate, and a singleton).
  - trivialAdjointRep G gAlg (Ad(g) = id for all g) + adjointRep_nonempty
  - assert_no_sorry + assert_pure_kernel both pass
  - Collapse theorems added right after: AdjointRep.toFun_eq_id, AdjointRep.eq_trivial
    (bracket_equivariant quantifies over ALL bracket functions; a constant bracket forces id)
  - Build green: PhysProof.Physics.Classical.YangMillsClassical (no error lines; only pre-existing warnings)
  - Census --summary and full report: AdjointRep row GONE
  - Axioms: [propext, Classical.choice, Quot.sound]
  - Diff written: META/census-s904/YangMillsClassical.diff (73 lines)
NEXT: nothing — unit complete. Level-3 question for the orchestrator: the structure is a
  singleton, so the three consumer theorems are about the trivial rep only (statement defect,
  not emptiness). Fix would restrict bracket_equivariant to a fixed bracket parameter;
  NOT done here (no edits to existing declarations per task contract).
