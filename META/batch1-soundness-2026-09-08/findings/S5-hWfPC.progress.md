# S5-hWfPC progress — COMPLETE

## Established
1. `hWfPC` is unsatisfiable for EVERY register machine (probe 1, `[propext]`).
   Both binders (:4294-4295 and :4392-4393) are byte-identical.
2. The audit report §1.1's proposed fix ("halting state has pc = length") is WRONG:
   `haltSimulation_of_halt` (:4176) needs `s.pc < rm.instructions.length`.
   The raw finding U30__audit-001 and its verifier both propose the CORRECT fix
   (`sₙ.pc < rm.instructions.length`); only the report's summary row is wrong.
3. The correct repair compiles verbatim (probe 2): only ONE proof line changes.
4. The repaired theorem is non-vacuous end-to-end (probe 4, `rmJ_bf_halts`).
5. An optional program-level corollary (`RMPCClosed`) is constructible pure-kernel
   (probe 5) — but it is STRICTLY STRONGER than `hHaltPC`, so it is a convenience
   corollary, never a replacement hypothesis.
6. Honest-count defect: `.sorry-db` entry 321 (`multiStepSimulation`) = `genuine`;
   the module capstone `brainfuck_simulates_register_machine_from_zero` is NOT in
   `.sorry-db.sorrys` at all — it is invisible to every honest-count instrument.
7. No Lean consumers. Guards: `assert_no_sorry multiStepSimulation` (:4443) and
   `assert_no_sorry brainfuck_simulates_register_machine_from_zero` (:4446), both
   inside TuringComplete.lean; PhysProof.lean carries no guard for either.
   `it_from_bit` does NOT import TuringComplete (ItFromBit.lean imports only
   GapCorrectness) — the vacuity is contained to this module.

## Probes (all under scratchpad/probes/)
- S5-hWfPC-1.lean  hWfPC_unsat + no_rm_satisfies_hWfPC       [propext]
- S5-hWfPC-2.lean  repaired multiStepSimulation + headline   [propext, Classical.choice, Quot.sound]
- S5-hWfPC-3.lean  satisfiability witnesses rmH, rmJ         compiles
- S5-hWfPC-4.lean  end-to-end instantiation rmJ_bf_halts     [propext, Classical.choice, Quot.sound]
- S5-hWfPC-5.lean  RMPCClosed / rmStep_pc_lt / rmRun_pc_lt   [propext]
- S5-hWfPC-6.lean  in-file declaration text + assert_pure_kernel

## Probe results (final, all observed)
- probe1: 'S5Probe.hWfPC_unsat' depends on axioms: [propext]
- probe1: 'S5Probe.no_rm_satisfies_hWfPC' depends on axioms: [propext]
- probe2: 'S5Probe2.multiStepSimulation'' depends on axioms: [propext, Classical.choice, Quot.sound]
- probe2: 'S5Probe2.brainfuck_simulates_register_machine_from_zero'' -> same trio
- probe3: PROBE3 OK (witnesses rmH, rmJ; rfl-level rmRun equalities)
- probe4: 'S5Probe4.rmJ_bf_halts' depends on axioms: [propext, Classical.choice, Quot.sound]
- probe5: 'S5Probe5.rmStep_pc_lt' / 'rmRun_pc_lt' / 'rmJ_pcClosed' -> [propext]
- probe6: 'PhysProof.hWfPC_unsatisfiable' -> [propext]; assert_pure_kernel accepted
- probe7: 'S5Probe7.capstone_conclusion_for_any_program' -> [propext]
