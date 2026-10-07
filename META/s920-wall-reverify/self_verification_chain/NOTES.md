# s920 wall re-verify: self_verification_chain (Soundness.lean:574)

Statement read at HEAD (Soundness.lean:574-597). Conclusion:
  ∃ prog, ∀ env decl fuel, ∃ inp bfFuel,
    bfRunOnInput prog inp bfFuel = some [verdictByte (typeCheck env decl fuel)]
with three link binders h_sound / h_bf / h_itfrombit.

Definitions read transitively: typeCheck (VExpr.lean:351, constant `.outOfFuel`),
TypeCheckResult, VEnv (constants : Name → Option (Option VConstant); defeqs : VDefEq → Prop,
no WF field), VConstant, VDefEq, verdictByte (Soundness.lean:513, total, sorry-free),
HasType/IsDefEq (opaque axiom constant, Soundness.lean:180; appears only in h_sound's type),
bfRunOnInput/bfRun/bfExecOne (Interpreter.lean:171-186), BFState.initial (Brainfuck.lean:270),
gapDetectorUnaryAST/encodeUnary/hasGap (GapDetector.lean), gapDetectorUnary_correct
(GapCorrectness.lean:339), brainfuck_simulates_register_machine_from_zero (TuringComplete.lean:4430).

Prior record: s803 landed `self_verification_chain_conclusion_degenerate` (in-tree, same file,
line ~650) — proves the CONCLUSION outright with the echo program `,.`. s904 noted the stub route.

## Findings (appended one at a time)

### F1 — PROVABLE AS STATED, DEGENERATE (probe SVCStatement.lean, exit 0; output SVCStatement.out)
- `svc_as_stated_echo : type_of% @self_verification_chain := fun _ _ _ => self_verification_chain_conclusion_degenerate`
  — the live statement, verbatim type, closed by the in-tree s803 echo certificate. Axioms
  [propext, PhysProof.Metatheory.IsDefEq] — IsDefEq is the opaque Prop constant appearing only in
  h_sound's binder TYPE (the live sorry'd theorem has the same closure plus sorryAx). No sorry.
- `svc_as_stated_stub` — independent second route: constant program `++.` (bfTwo) with inp := [];
  works only because typeCheck is the constant `.outOfFuel` stub (verdictByte .outOfFuel = 2).
- Neither route uses any of the three link binders. Both are the degenerate reading; neither
  says anything about simulating a typechecker. DO NOT LAND as a closure of the wall.

### F2 — exact characterisation (same probe)
- `conclusionFor_iff_true (f) : ConclusionFor f ↔ True`, ZERO axioms, uniformly in
  f : VEnv → VConstant → Nat → UInt8. Hence live statement ↔ True (`svc_iff_true`), and
  `conclusion_any_checker (tc)` : the conclusion holds for EVERY checker tc, so the statement is
  insensitive to what typeCheck computes — the echo slack (∃ inp inside ∀ env decl fuel) is the
  load-bearing defect; it survives de-stubbing typeCheck.

### F3 — premises are satisfiable (non-vacuity), but Link 1 is itself degenerate
- `links_jointly_satisfiable` (axioms [propext, Classical.choice, Quot.sound, IsDefEq], no sorry):
  Link 1 from the stub (its antecedent `typeCheck … = .accepted` is never true — same DEGENERATE_TRUE
  as typeCheck_sound, s919), Link 2 = in-tree `verified_typeCheck_bf_simulable` (empty program),
  Link 3 = in-tree `gapDetectorUnary_correct` (genuine). `svc_instantiated` feeds them to the binders.
  So the statement is not vacuous-by-false-premises; it is true because the CONCLUSION is free.

### F4 — the docstring's planned fix (pin inp) is ALSO degenerate under the stub
- `pinned_input_still_degenerate (enc)` ZERO axioms: for every encoder enc : VEnv → VConstant → Nat
  → List UInt8, the pinned form ∃ prog, ∀ env decl fuel, ∃ bfFuel, bfRunOnInput prog (enc …) bfFuel =
  some [verdictByte (typeCheck …)] is closed by `++.` (bfTwo_any_input is rfl uniformly in inp).
  So removing ∃ inp alone does not make the wall genuine: the stub must also go (or the checker
  must be universally quantified under a computability hypothesis). And s803's
  no_injective_venv_byte_encoder means no faithful enc exists at the current VEnv type anyway.

### F5 — the pinned restatement is a genuine constraint only off the stub (probe SVCPinned.lean, exit 0)
- `bfRunOnInput_det` [propext, Quot.sound]: BF output does not depend on the halting fuel (via in-tree bfRun_fuel_mono).
- `Pinned tc enc` := ∃ prog, ∀ env decl fuel, ∃ bfFuel, bfRunOnInput prog (enc env decl fuel) bfFuel = some [verdictByte (tc env decl fuel)].
- `pinned_stub` (ZERO axioms): Pinned typeCheck enc for every enc (re-check of F4).
- `pinned_factors` [propext, Quot.sound]: Pinned tc enc → (enc x = enc y → verdictByte (tc x) = verdictByte (tc y)). Necessary condition.
- `pinned_refutable_every_encoder` [propext, Classical.choice, Quot.sound]: ∀ enc, ∃ tc, ¬ Pinned tc enc —
  composed with s803's no_injective_venv_byte_encoder. So at the CURRENT VEnv type the pinned form is
  checker-discriminating (genuine), true at the stub only because the stub is constant. A real checker
  over this VEnv is pinned-simulable only if its verdict factors through the (necessarily non-injective)
  encoder — which forces the restatement to change the environment type (finite/countable env), not just pin inp.
- Sufficiency (factoring + RM/Partrec-computable ⇒ Pinned) is BF Turing-completeness WITH I/O: UNCHECKED, and
  NOT in tree — brainfuck_simulates_register_machine_from_zero (TuringComplete.lean:4430) is halting-only,
  starts from BFState.initial [] (no input), concludes no output; no BFComputable notion exists in PhysProof/.

### F6 — prose / bookkeeping observations (read only, no edits)
- Papers/modules/PhysProof_Foundations_Metatheory_Soundness.html:216 still states the PRE-s647 conclusion
  ("there exists a Brainfuck program that halts with output — i.e., the chain is jointly inhabited and hence
  consistent"). Stale relative to the live statement.
- .degenerate-witness-report.json already lists the wall as a registered refused escape (exists-input-echo) —
  consistent with F1/F2. The .sorry-db record (25 attempts, 19 of them s676 brute sweeps) counts it as an open wall;
  the attempts are against a statement that is provable as typed.
- Even in a strengthened form, none of the three link binders feeds the conclusion: Link 2 is the weak halting
  existential, Link 1 is degenerate (stub), Link 3 is about the gap detector. They are decorative.

## VERDICT: PROVABLE_AS_STATED_DEGENERATE
live statement ↔ True (svc_iff_true); conclusion ↔ True uniformly in the emitted byte (conclusionFor_iff_true,
zero axioms). Two kernel-checked closures (echo `,.`; constant `++.` via the stub). Do not land. Reclassify
as statement finding needing an owner-decided restatement (countable env type + real checker, or a
checker-generic BF-with-I/O simulation theorem).
