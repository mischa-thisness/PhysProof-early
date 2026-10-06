# s919 axiom sweep: adversarial verification of the targets-meta scout verdicts (appended per axiom)

Probes compiled with `bash META/s919-scope/axiom-sweep/probe.sh <file>` from the repo root.

## PhysProof.Metatheory.typeCheck_sound (Soundness.lean:322). Scout verdict DEGENERATE_TRUE: CONFIRMED

- Recompile: the scout probe was copied to `targets-meta-verify/MetatheoryModelsRecheck.lean`, with only the namespace
  renamed. It compiles with rc=0 and no errors or warnings, and contains no sorry, admit or native_decide.
  `#print axioms typeCheck_sound_free` gives [propext, PhysProof.Metatheory.IsDefEq]. The propext comes from `simp`.
  IsDefEq comes in only through the statement, via the `HasType` abbrev, and is not used by the proof.
- Independent check: `targets-meta-verify/TypeCheckSoundIndependent.lean` compiles with rc=0. It has:
  * `typeCheck_is_stub : typeCheck env decl fuel = .outOfFuel := rfl`. No axioms.
  * `typeCheck_never_accepts : typeCheck env decl fuel ≠ .accepted`, which is the degeneracy witness. No axioms.
  * `typeCheck_sound_verbatim`, the statement copied verbatim from :322-324. It is a pure term with no simp, and
    its closure is [PhysProof.Metatheory.IsDefEq] only (type-only).
  * Copy fidelity, checked three ways: `example : <verbatim> := @typeCheck_sound`,
    `example : type_of% @typeCheck_sound := typeCheck_sound_verbatim`, and `<verbatim> = type_of% @typeCheck_sound := rfl`.
  * `#check` with pp.universes shows the axiom has no universe params. Its only implicit universe is
    `List.nil.{0}` and `Eq.{1}`. `#print typeCheck` gives `fun _env _decl _fuel => .outOfFuel`.
  * `conclusion_fails_in_empty_model`: once the judgment is uninterpreted, the conclusion alone has no content,
    so every axiom-free proof draws on the unsatisfiable hypothesis.
- About the closure: the constant `IsDefEq` (Soundness.lean:180) is unavoidable in ANY proof of the exact
  statement, because the statement's type mentions it. It is a Prop-valued constant declaration whose type is
  inhabited, so it does not matter for soundness.
- The degeneracy claim is correct. The hypothesis `typeCheck .. = .accepted` cannot be satisfied, because the stub is
  definitionally `.outOfFuel`. The statement therefore says nothing about any real checker, even though its name and
  docstring promise "Lean4Lean soundness". The file admits the vacuity itself, at Soundness.lean:316-321 and VExpr.lean:341-350.
- Carriers: no proof term uses the axiom. The grep hits are the declaration and two docstring mentions, at
  VExpr.lean:348 and DigitalPhysicsBootstrap.lean:410. `self_verification_chain` takes the same Prop as a
  hypothesis `h_sound` and does not cite the axiom.
- Refutation attempts that failed: there is no universe, instance or implicit-argument mismatch. The copy is
  checked by `rfl` against `type_of%`, and the conclusion is not weakened. The proof uses no sorry, native_decide
  or other project axiom apart from the type-level `IsDefEq`.
