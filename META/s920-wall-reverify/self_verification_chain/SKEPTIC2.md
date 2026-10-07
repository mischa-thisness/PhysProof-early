# SKEPTIC 2 — self_verification_chain (Soundness.lean:574)

Target verdict: PROVABLE_AS_STATED_DEGENERATE (scout NOTES.md F1–F6).
Probes in skeptic2/: copies SVCStatement.lean, SVCPinned.lean (re-run unchanged) and an
independent SVCSkeptic2.lean. All compiled with probe.sh; exit codes recorded at the end
of each .out file.

## K0 — inputs checked before probing (read only)
- Soundness.lean is unmodified vs HEAD (git status clean for it), and Soundness.olean
  (17:40) is newer than the source (17:33), so the probes elaborate against the current statement.
- Statement history: `git log -L` over the theorem shows only f0639ffa9 (creation) and
  df4022966 (s648, the s647 reopen). The s676 brute sweeps therefore ran against today's statement.
- typeCheck (VExpr.lean:351) is `fun _ _ _ => .outOfFuel`. `#print` in the probe confirms this
  is the elaborated constant the theorem's type refers to.
- `.sorry-db` record #348: 25 attempts. By session and family: s676 brute 19, s676 decomposition 1,
  s649 verification 1, s711 verification 1, s711 decomposition 1, s803 direct 1, s904 verification 1.
  The scout's "25, 19 of them s676 brute sweeps" is CONFIRMED.
- Papers/modules/PhysProof_Foundations_Metatheory_Soundness.html:216 states the pre-s647 conclusion
  ("there exists a Brainfuck program that halts with output"). The proof paragraph that follows also
  describes the pre-s647 Link-2 discharge. CONFIRMED stale; it is staler than the scout reported.
- .degenerate-witness-report.json mode_a_findings lists self_verification_chain as a registered
  refused escape (shape exists-input-echo, refused since s647). CONFIRMED.

## K1 — the statement as elaborated is exactly the source text (SVCSkeptic2.lean, exit 0)
- `svc_type_is_verbatim : type_of% @self_verification_chain = (<verbatim source type>) := rfl`
  compiles. This is a type EQUALITY, not just a one-way application. `#check` shows the theorem
  has no hidden section variables and no universe parameters, and its three binders are exactly
  h_sound, h_bf and h_itfrombit. No missed field, instance or hypothesis changes the reading.

## K2 — independent closure as stated, without the in-tree s803 certificate (exit 0)
- `echo2 := [.input, .output]`. `echo2_prefix b rest : bfRunOnInput echo2 (b :: rest) 3 = some [b] := rfl`
  needs ZERO axioms and holds for any byte and any rest of the input.
- `skeptic_svc : type_of% @self_verification_chain := fun _ _ _ => ⟨echo2, …⟩` uses
  [propext, IsDefEq] (no sorryAx). No link binder is used.
- CONFIRMS F1. The live statement is provable as typed, and the closure does not depend on the scout's
  declarations or on bfEcho / self_verification_chain_conclusion_degenerate.

## K3 — the slack is worse than "per function": one program fits every function at once (exit 0)
- `one_program_every_function : ∃ prog, ∀ (g : VEnv → VConstant → Nat → UInt8) env decl fuel,
  ∃ inp bfFuel, bfRunOnInput prog inp bfFuel = some [g env decl fuel]`, with the quantifiers swapped
  so the program comes before g. ZERO axioms. `… ↔ True` also needs ZERO axioms.
- This strengthens F2: the conclusion does not depend on typeCheck, and the same program `,.`
  witnesses it for every checker at once. The verdict is degenerate independently of the stub,
  as the scout says. The conclusion equals True, so "vacuous conclusion" also fits.

## K4 — the link premises can hold, re-derived independently (exit 0)
- `link1_holds` uses `TypeCheckResult.noConfusion`, with axioms [IsDefEq] only. Link 1 holds only
  because the stub never returns `.accepted` (degenerate, as F3 says).
- `link2_holds` is the empty program, with ZERO axioms. Link 3 is the in-tree `gapDetectorUnary_correct`.
- `skeptic_svc_instantiated` feeds all three to `skeptic_svc`: axioms [propext, Classical.choice,
  Quot.sound, IsDefEq], no sorryAx. CONFIRMS F3: the statement is not true because of false premises.

## K5 — uncached axiom walk, prompted by the s919 axiom-cache defect (exit 0)
- `#print axioms` can under-report through inductives (s919-lean-axiom-cache-defect), so the probe
  runs its own DFS over type, value, ctors, induct and rec rules, with no exportedAxiomsExt cache.
- Results match `#print axioms` on every theorem checked:
  self_verification_chain [IsDefEq, propext, sorryAx];
  self_verification_chain_conclusion_degenerate [];
  no_injective_venv_byte_encoder [Quot.sound, propext];
  verified_typeCheck_bf_simulable []; gapDetectorUnary_correct [Classical.choice, Quot.sound, propext];
  skeptic_svc [IsDefEq, propext]; one_program_every_function [];
  injective_encoder_loophole []; loophole_instantiated [].
  No hidden project axiom and no hidden sorryAx.
- Answers the scout's UNCHECKED propext item: a walk over the TYPE ONLY of self_verification_chain
  already gives [IsDefEq, propext]. So propext enters through the definitions mentioned in the
  statement's type, which is harmless.

## K6 — re-run of the scout's probes (skeptic2/SVCStatement.out, skeptic2/SVCPinned.out, both exit 0)
- The #print axioms output is identical to the scout's report for all 15 declarations.

## K7 — where the scout's reclassification OVERSTATES (refinements, not a refutation of the verdict)
- (a) "a countable environment type with an injective byte encoder … is forced by
  no_injective_venv_byte_encoder plus pinned_refutable_every_encoder". NOT shown to be forced.
  The checker that witnesses pinned_refutable_every_encoder is the classical indicator
  `if e = e₁ then .accepted else .outOfFuel`, which is not a real checker. So that theorem shows
  only that `Pinned · enc` is not checker-generic. It does not show that any real checker fails for
  every encoder at the current VEnv type. pinned_factors requires the verdict to factor through the
  encoder, not the encoder to be injective. Changing VEnv is a sound design choice, but no probe shows
  it is NECESSARY. Status: overstated wording; no probe of necessity exists (UNCHECKED either way).
- (b) The Option A restatement as sketched ("an injective encodeInput" plus a two-verdict
  non-degeneracy companion) still has the echo loophole if the encoder is chosen per checker or
  quantified existentially. `injective_encoder_loophole` (ZERO axioms): for any α with an injective
  ι : α → List UInt8 and any g : α → UInt8, the encoder `a ↦ g a :: ι a` is injective and `,.`
  computes g on that input. Non-vacuity: `loophole_instantiated` at α := List UInt8, ι := id,
  g := gToy, where gToy has two distinct verdicts (`gToy_two_verdicts`, ZERO axioms). So Option A
  is genuine only if encodeInput is a FIXED definition chosen independently of the checker, or the
  theorem is stated against a decoder / computability premise as in Option B. Injectivity and the
  two-verdict companion are not enough.
- (c) Minor: IsDefEq is an `axiom` declaration (Soundness.lean:180), not an "opaque" constant.
  The scout's axiom accounting is otherwise correct.

## SKEPTIC 2 VERDICT: NOT REFUTED
The headline verdict PROVABLE_AS_STATED_DEGENERATE holds. Independent kernel evidence: exact type
identity, a from-scratch closure with no link binder used and no sorryAx, the quantifier-swapped
↔ True with zero axioms, satisfiable links, and an uncached axiom walk that agrees with #print axioms.
The reclassification follows: this is a statement finding needing an owner restatement, the sorry
should not be attacked, and the degenerate proof must not be landed. Two corrections to the
restatement guidance: K7(a), the env-type change is not shown to be forced; and K7(b), an
injective encoder does not block the echo, so the encoder must be a fixed, checker-independent
definition.
