# SKEPTIC 1 — self_verification_chain (Soundness.lean:574), verdict PROVABLE_AS_STATED_DEGENERATE

Re-read at HEAD: Soundness.lean:527-605 (statement + docstring), :180 (`axiom IsDefEq … : Prop`),
:490 (verified_typeCheck_bf_simulable, empty-program halting existential), :522 (verdictByte),
:640-680 (bfEcho, bf_echo_reproduces_byte, in-tree s803 certificate), :766 (no_injective_venv_byte_encoder);
VExpr.lean:351 (typeCheck = constant .outOfFuel); Interpreter.lean:171-186 (bfRun, bfRunOnInput);
GapCorrectness.lean:339; TuringComplete.lean:4430.
Olean freshness: Soundness.olean 17:40:10 > Soundness.lean 17:33:33 (last commit e844da3bc); file clean in git.
So the probes elaborate against the HEAD statement.

## S1 — original probes re-run (copies in skeptic1/, exit 0 both)
- skeptic1/SVCStatement.out: identical #print axioms to the original .out (no sorryAx on any claimed theorem;
  live self_verification_chain = [propext, sorryAx, IsDefEq] for reference).
- skeptic1/SVCPinned.out: identical to original (bfRunOnInput_det / pinned_factors [propext, Quot.sound];
  pinned_stub none; pinned_refutable_every_encoder [propext, Classical.choice, Quot.sound]).

## S2 — independent closure, verbatim statement (skeptic1/SkepticSVC.lean, exit 0)
- K1: `#check @self_verification_chain` printed: no universe params, binder shape exactly the source text.
- K2 `svc_verbatim`: the statement re-typed by hand from the source (all three named binders), closed with an
  inline `,.` program and `rfl`, NOT using type_of% nor the in-tree s803 lemma. Axioms [propext, IsDefEq].
- K3 `svc_typeof : type_of% @self_verification_chain := @svc_verbatim` — verbatim text and olean constant agree.
- K2' `echo_any_checker (tc)`: zero axioms — echo route is uniform in the checker (confirms F2 independently).
- K5 `def SVCType : Prop := type_of% @self_verification_chain` already carries [propext, IsDefEq]: both enter
  from the STATEMENT TYPE (IsDefEq via HasType in h_sound; propext from the type), not from any proof. This
  closes the verdict's "where propext enters" UNCHECKED item: harmless, it is in the type.
  Note: IsDefEq is declared `axiom IsDefEq (…) : Prop` (a Prop-valued constant, trivially consistent), not `opaque`
  — terminology slip in the verdict, no effect.
- In-tree certificate `self_verification_chain_conclusion_degenerate`: zero axioms (re-printed).

## S3 — mutation control on the stub route (same probe, exit 0)
- `fixed_input_fails_nonconstant` [propext, Quot.sound]: for the non-constant checker tcVar (accepted at fuel 0,
  outOfFuel otherwise), NO fixed-input program emits the verdict byte (BF determinism across fuel).
- `fixed_input_holds_stub` (zero axioms): at the live stub it does. So the control discriminates, and the
  stub route (svc_as_stated_stub) genuinely leans on the constant stub, while the echo route does not —
  matching the verdict's claim that the echo slack is the load-bearing defect that survives de-stubbing.
- `verdict_is_two` (zero axioms, rfl): verdictByte ∘ typeCheck ≡ 2.

## S4 — bookkeeping claims checked (read-only)
- .sorry-db: 25 attempts; s676 = 20 rows, of which 19 `brute:*` + 1 decomposition — "19 brute sweeps" correct.
- .degenerate-witness-report.json mode_a_findings[0] = self_verification_chain, registered refused escape
  (exists-input-echo, since s647) — correct.
- Papers/modules/PhysProof_Foundations_Metatheory_Soundness.html ~214-219 still states "there exists a Brainfuck
  program that halts with output" and the pre-s647 empty-environment proof — stale prose confirmed.
- TuringComplete.lean:4430 concludes `∃ n bfFinal, BFMultiStep n (compile rm, BFState.initial []) ([], bfFinal)`:
  halting-only, empty input, no output claim — confirmed. `grep BFComputable` over PhysProof/: no hits — confirmed.

## S5 — overstatements (do not change the verdict)
- "a meaningful restatement MUST change the environment type": not kernel-checked. pinned_refutable_every_encoder
  gives ∀ enc, ∃ tc, ¬ Pinned tc enc (no checker-generic pinned simulation at this VEnv), not that every REAL checker
  fails; a checker whose verdict factors through a countable projection of VEnv is not excluded. Design advice, UNCHECKED.

## SKEPTIC 1 RESULT: NOT REFUTED
Verdict PROVABLE_AS_STATED_DEGENERATE stands on compiled evidence: live statement provable verbatim by an echo
program with no link binder used (K2/K3), ↔ True (svc_iff_true), premises jointly satisfiable (links_jointly_satisfiable),
pinned-form findings reproduce. Do not land the closure (degenerate reading).
