# s919 axiom sweep: adversarial verification of qd-pregeo scout claim

Probes compiled with `bash META/s919-scope/axiom-sweep/probe.sh <file>` from the repo root.

## strongSubadditivity_axiom: scout verdict PROVABLE_AS_STATED, CONFIRMED

Axiom: `PhysProof.QuantumDarwinism.strongSubadditivity_axiom`
(`PhysProof/Foundations/QuantumDarwinism/DensityOperator.lean:1174`).
Scout probe: `META/s919-scope/axiom-sweep/qd-pregeo/SSABridge.lean`.
Verify probe: `META/s919-scope/axiom-sweep/qd-pregeo-verify/SSABridgeVerify.lean`
(the scout's proof body copied byte-for-byte, lines 1-174, plus independent checks).
Output: `SSABridgeVerify.out`. rc 0, 0 errors, 0 warnings, ~4 s.

What I checked:
- Source is unmodified (git clean). The DensityOperator olean (2026-09-18 19:20) is newer
  than the source's last commit (9824fb572, 13:24), so the probe compiled against the
  current statement. `#check @strongSubadditivity_axiom` prints the source statement,
  and the proof uses `t.ρ_BC_eq`, so the post-2026-08-06 structure with the repair field is the one loaded.
- Statement is not degenerate. `DensityOperator` has `hermitian`, `pos` (Re<psi, rho psi> >= 0)
  and `trace_one` fields. `vonNeumannEntropy` is the sum of `negMulLog` over `IsSymmetric.eigenvalues`.
  `TripartiteEntropy` pins `ρ_AB = ρ_ABC.traceRight` (Tr_C) and `ρ_B = ρ_AB.traceLeft`
  (Tr_A). `ρ_BC_eq` gives ρ_BC's matrix elements on pure tensors as the sum over the A-index,
  which is the correct Tr_A marginal. Pure tensors span the space and both sides are sesquilinear, so the field fixes ρ_BC.
  The structure is inhabited for nontrivial factors (`tripartiteEntropy_nonempty`).
  So the statement is the real Lieb-Ruskai inequality, and the verdict is not DEGENERATE_TRUE.
- (V1) `theorem S919SSA_verify_type.{u,v,w} : type_of% @PhysProof.QuantumDarwinism.strongSubadditivity_axiom.{u,v,w} := @S919SSA.strongSubadditivity_proved.{u,v,w}`
  (fully qualified, universe-generic) compiles.
- (V2) A verbatim copy of lines 1174-1181 with every name fully qualified and no `open` is proved by the
  scout theorem. A separate check, `example : type_of% @S919SSA_verify_verbatim := @...strongSubadditivity_axiom`, ties the copy to the axiom.
- (V3) A MetaM check finds the axiom (`axiomInfo`, levels [u_4,u_5,u_6]) and the theorem (`thmInfo`,
  levels [u_1,u_2,u_3]). After positional level renaming the two types are **syntactically `Expr ==`**,
  which is stronger than defeq: the instances, implicit arguments, universes and conclusion are all the same.
  The proof term mentions none of `sorryAx`, `Lean.ofReduceBool`, `Lean.trustCompiler`,
  the axiom, or the library theorem `strongSubadditivity`.
- `#print axioms` gives `[propext, Classical.choice, Quot.sound]` for:
  `S919SSA.strongSubadditivity_proved`, `_axiom_provable`, `_axiom_type_check`,
  `toMState`, `vonNeumannEntropy_eq_Sᵥₙ`, `toMState_traceRight`, `toMState_traceLeft`, `toMState_BC`,
  `S919SSA_verify_type`, `S919SSA_verify_verbatim`, and Lean-QuantumInfo's `Sᵥₙ_strong_subadditivity`.
  Control: `PhysProof.QuantumDarwinism.strongSubadditivity` = kernel three + `strongSubadditivity_axiom`,
  so the scan does detect the axiom where it is used.
- The probe contains no sorry, admit or native_decide (grep). The external dependency is Lean-QuantumInfo
  (`.lake/packages/quantumInfo`). Its SSA, VonNeumann and MState files contain no sorry, native_decide
  or `axiom` (grep), and its closure is the kernel three.
- The scout's original file also recompiles unchanged and prints the same kernel-three closures.

Refutation attempts that failed: different instances (ruled out by Expr ==), universe
specialisation (the check is universe-generic), weaker conclusion (ruled out by Expr ==), hidden
sorry/native_decide/project axiom (the closure is the kernel three), stale olean (mtime and source checks).

Residual trust (general, not specific to this claim): imported oleans (Mathlib, QuantumInfo, PhysProof)
are not re-checked by `lake env lean`. A lean4checker replay would cover them.

Verdict: PROVABLE_AS_STATED (genuine, not degenerate). Retiring the axiom means moving the ~110
lines of bridge lemmas into DensityOperator.lean, which already imports `QuantumInfo.Finite.Entropy.SSA`.
