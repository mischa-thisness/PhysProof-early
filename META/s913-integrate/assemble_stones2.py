import pathlib, re
ROOT = pathlib.Path('/home/mischa/projects/PhysProof')
src = (ROOT / 'META/s913-integrate/StonesTheorem.stage1.lean').read_text()
checks_body = (ROOT / 'META/s913-integrate/port_checks.txt').read_text()
def rep(old, new, count=1):
    global src
    assert src.count(old) == count, (old[:90], src.count(old))
    src = src.replace(old, new)

# (A) STONE-01 Borel half, next to the all-sets half
rep('''`offDiagOpB` of the restriction, follows by `pvmBorelOp_eq_offDiagOpB` and belongs in the
Borel-grade Stone port, a module above both this file and `BorelGradeUnbounded.lean`. -/''',
'''`offDiagOpB` of the restriction, is `spectralUnitaryOp_eq_offDiagOpB` below (this file
imports `BorelGradeUnbounded.lean` since s913). -/''')
rep('''    (le_trans (norm_nonneg _) ((expFun_bdd t).choose_spec 0)) (expFun_bdd t).choose_spec
    (expFun_continuous t) (expFun_bdd t)]
''','''    (le_trans (norm_nonneg _) ((expFun_bdd t).choose_spec 0)) (expFun_bdd t).choose_spec
    (expFun_continuous t) (expFun_bdd t)]

/-- **STONE-01, Borel half (s913):** `U(t)` IS the Borel-grade bounded calculus `offDiagOpB`
of the restriction `E.pvm.toBorelPVM` at `e^{iλt}`, through `spectralUnitaryOp_eq_pvmBorelOp`
and the grade bridge `pvmBorelOp_eq_offDiagOpB` (`BorelGradeUnbounded.lean` §7). -/
theorem spectralUnitaryOp_eq_offDiagOpB (E : SpectralMeasure A hsa) (t : ℝ) :
    spectralUnitaryOp E t
      = BorelPVM.offDiagOpB E.pvm.toBorelPVM (expFun t) (expFun_measurable t)
          (expFun_bdd t).choose_spec := by
  rw [spectralUnitaryOp_eq_pvmBorelOp, ProjectionValuedMeasure.pvmBorelOp_eq_offDiagOpB]
''')

# (B) the all-sets group IS the Borel group: add at the end of section StonePortB
rep('''
end StonePortB
''', '''
/-- **The all-sets spectral unitary group IS the Borel-grade Stone group of its
restriction** (STONE-01, both halves; born identified): for every legacy `SpectralMeasure`,
`spectralUnitaryGroup E t = stoneUnitaryB E.pvm.toBorelPVM t`. -/
theorem spectralUnitaryGroup_eq_stoneUnitaryB (E : SpectralMeasure A hsa) (t : ℝ) :
    spectralUnitaryGroup E t = BorelPVM.stoneUnitaryB E.pvm.toBorelPVM t := by
  apply UnitaryOp.ext'
  show spectralUnitaryOp E t = BorelPVM.stoneOpB E.pvm.toBorelPVM t
  rw [spectralUnitaryOp_eq_offDiagOpB,
    BorelPVM.stoneOpB_eq_offDiagOpB E.pvm.toBorelPVM t (expFun_measurable t)
      (expFun_bdd t).choose_spec]

end StonePortB
''')

# (C) section header of the case split
rep('''* **Nontrivial case:** dispatched to the Mathlib-debt axiom
  `stones_theorem_bijection_nontrivial_axiom` which encapsulates the full
  Borel functional calculus / spectral theorem content (Stone 1932).
-/''', '''* **Nontrivial case:** dispatched to `stones_theorem_bijection_nontrivial_axiom`,
  a Mathlib-debt axiom from session 250 to session 913 and a THEOREM since s913 (the
  `_axiom` suffix of the name is historical): the Borel-grade Stone bijection `stonesEquivB`
  of section `StonePortB` below.
-/''')
rep('/-! ### Mathlib-debt axiom and case-split helpers for Stone\'s theorem',
    '/-! ### The nontrivial-case Stone bijection (axiom s250, theorem s913) and case-split helpers')

# (D) the axiom becomes a theorem: replace the whole docstring + declaration
d0 = src.index('/-- **Mathlib-debt axiom (session 250; iter-12 restated 2026-04-28):**')
d1 = src.index('    StonesBijectionNontrivialProperty H _hH\n', d0) + len('    StonesBijectionNontrivialProperty H _hH\n')
old_decl = src[d0:d1]
assert 'axiom stones_theorem_bijection_nontrivial_axiom' in old_decl
NEW_DECL = '''/-- **PROVED (session 913) — formerly a Mathlib-debt axiom (session 250; iter-12
    restated 2026-04-28):** Stone's theorem bijection in the nontrivial case.

    **Statement (unchanged).** `¬ Subsingleton H → StonesBijectionNontrivialProperty H _hH`,
    character for character the axiom's: the retirement replaces `axiom X : T` by
    `theorem X : T := …`, as `docs/AXIOM-DISCHARGE-PROTOCOL.md`:79 prescribes. The `_axiom`
    suffix of the name is historical.

    For a complete complex Hilbert space `H` that is **not** a subsingleton, there is a
    bijection `Φ : {A : UnboundedOperator H // A.IsSelfAdjoint} ≃ StronglyContUnitaryGroup H`
    whose inverse lands in self-adjoint operators and whose forward image of `A` has
    generator `A`. Classical result of M. H. Stone, *Ann. Math.* 33 (1932) 643-648;
    cf. Reed & Simon, *Methods of Modern Mathematical Physics*, Vol. I (1980), Thm VIII.8.

    **Proof (s913, charter Layer 1).** `Φ := stonesEquivB` (section `StonePortB` above):
    `A ↦ ∫ e^{itλ} dE_A(λ)` with `E_A` the Borel PVM of `A`, inverse `G ↦ G.generator`.
    Reverse-direction self-adjointness is `stones_theorem_reverse` (the subtype property of
    `Φ.symm G`); forward generator agreement is `BorelPVM.generator_stoneGroupB` composed with
    `A = ∫ λ dE_A`; bijectivity uses group-from-generator uniqueness
    (`StronglyContUnitaryGroup.eq_of_generator_eq`). The `¬ Subsingleton H` gate becomes the
    `[Nontrivial H]` of the bounded-transform lift (`not_subsingleton_iff_nontrivial`).
    `#print axioms` is the kernel three; `assert_axiom_retired` and `assert_pure_kernel` in
    `PhysProof.lean` pin both facts from the root, where they cannot pass vacuously.

    **History.** Session 250 introduced the axiom to close the nontrivial branch of
    `stones_theorem_unconditional`. Iter-12 (2026-04-28) retyped its conclusion as the named
    property `StonesBijectionNontrivialProperty`. Session 336 tried to decompose it into a
    quotient-convergence axiom and a uniqueness axiom and kept it bundled (postmortem below,
    corrected). The s397 charter made its retirement an in-house build item. From s904 the
    forward direction was proved over the legacy all-sets `SpectralMeasure`
    (`stones_theorem_forward_borel_unconditional`), which could not take the Borel PVM of
    `spectral_theoremB_operator` (no Borel→all-sets constructor exists); what the axiom still
    stood for was a Borel-grade Stone port and uniqueness from the generator, both proved
    in section `StonePortB` (s913).

    References:
    - Stone, *Ann. Math.* 33 (1932), 643-648.
    - Reed & Simon Vol. I, Theorem VIII.8.
    - Schmüdgen, *Unbounded Self-adjoint Operators on Hilbert Space*
      (Springer 2012), Theorem 6.1. -/
theorem stones_theorem_bijection_nontrivial_axiom
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [CompleteSpace H] (_hH : ¬ Subsingleton H) :
    StonesBijectionNontrivialProperty H _hH := by
  haveI : Nontrivial H := not_subsingleton_iff_nontrivial.mp _hH
  exact ⟨stonesEquivB, fun G => (stonesEquivB.symm G).property,
    fun A => stonesEquivB_generator A⟩

/-! ### Inline checks for the Stone bijection (s913) -/

section StoneChecksB

''' + checks_body + '''

end StoneChecksB
'''
src = src[:d0] + NEW_DECL + src[d1:]

# (E) postmortem: the uniqueness correction is now kernel-checked; the verdict is superseded
rep('''groups agree on the dense `D(A)`, hence everywhere. No functional
   calculus and no Hille–Yosida. Reasoned, not yet kernel-checked; it is
   the "Unit 5+" brick, not a Mathlib gap.''',
'''groups agree on the dense `D(A)`, hence everywhere. No functional
   calculus and no Hille–Yosida. Kernel-checked since s913:
   `StronglyContUnitaryGroup.eq_of_generator_eq` (section `StonePortB`).''')
rep('''**Verdict (s336, superseded by the charter s397 and by s913):** the single
bundled axiom stays until the in-house Borel-grade Stone port and generator
uniqueness land (see the retirement path in the axiom's docstring).''',
'''**Verdict (s336, superseded by the charter s397 and by s913):** the single
bundled axiom stayed until the in-house Borel-grade Stone port and generator
uniqueness landed; both did in s913 (section `StonePortB`), and
`stones_theorem_bijection_nontrivial_axiom` is a theorem.''')

# (F) Path beta paragraph
rep('''calculus is in-house since s913, `BorelGradeUnbounded.lean`; when the
Borel-grade Stone port retires this axiom, the projections remain valid
without modification).''', '''calculus is in-house since s913, `BorelGradeUnbounded.lean`; the Borel-grade
Stone port retired the axiom in s913, and the projections remain valid without
modification, now instantiated by a theorem).''')

# (G) stones_theorem_unconditional docstring + proof comments
rep('''    * **Nontrivial case** (`¬ Subsingleton H`): dispatched to the
      principled Mathlib-debt axiom
      `stones_theorem_bijection_nontrivial_axiom`. This axiom
      encapsulates the Stone forward direction and group-from-generator
      uniqueness — a textbook theorem (Stone 1932; Reed & Simon Vol. I,
      VIII.8). Its input, the Borel functional calculus for unbounded
      self-adjoint operators, is in-house since s913
      (`BorelGradeUnbounded.lean`); the Borel-grade Stone port and
      generator uniqueness are what remain. The axiom is
      gated on `¬ Subsingleton H` so that it covers only the
      spectral-theoretic content, not the structural triviality of
      the `H = {0}` case.''',
'''    * **Nontrivial case** (`¬ Subsingleton H`): dispatched to
      `stones_theorem_bijection_nontrivial_axiom`, a principled
      Mathlib-debt axiom from session 250 and a theorem since s913 (the
      name is historical): the Borel-grade Stone bijection `stonesEquivB`
      — `A ↦ ∫ e^{itλ} dE_A` over the in-house unbounded Borel calculus
      (`BorelGradeUnbounded.lean`), with group-from-generator uniqueness
      (Stone 1932; Reed & Simon Vol. I, VIII.8). The case split is kept
      because the nontrivial branch needs `[Nontrivial H]` for the
      bounded-transform lift; since s913 the whole theorem is pure kernel.''')
rep('''  · -- Nontrivial case: invoke the principled Mathlib-debt axiom.
    exact stones_theorem_bijection_nontrivial_axiom hSub''',
'''  · -- Nontrivial case: the Borel-grade Stone bijection (a theorem since s913;
    -- the `_axiom` suffix of its name is historical).
    exact stones_theorem_bijection_nontrivial_axiom hSub''')
rep('''  --   ¬ Subsingleton H → principled Mathlib-debt axiom encoding the
  --   Borel functional calculus for unbounded self-adjoint operators).''',
'''  --   ¬ Subsingleton H → a principled Mathlib-debt axiom until s913, the
  --   Borel-grade Stone bijection `stonesEquivB` since).''')
rep('''-- Iter-12 path-β axiom hygiene: confirm the structural-typing additions
-- introduce no new axioms beyond the kernel set + the existing
-- stones_theorem_bijection_nontrivial_axiom (when transitively required).''',
'''-- Iter-12 path-β axiom hygiene: the structural-typing additions introduce no
-- axioms beyond the kernel set (stones_theorem_bijection_nontrivial_axiom is a
-- theorem since s913).''')

# (H) guards
rep('assert_no_sorry stones_theorem_unconditional  -- session 250: closed via case-split + Mathlib-debt axiom',
    'assert_no_sorry stones_theorem_unconditional  -- s250 case split; pure kernel since s913')
rep('assert_no_sorry spectralUnitaryOp_eq_pvmBorelOp  -- s913: STONE-01 identification\n',
'''assert_no_sorry spectralUnitaryOp_eq_pvmBorelOp  -- s913: STONE-01 identification
assert_no_sorry spectralUnitaryOp_eq_offDiagOpB  -- s913: STONE-01, Borel half
assert_no_sorry spectralUnitaryGroup_eq_stoneUnitaryB
assert_no_sorry stones_theorem_bijection_nontrivial_axiom  -- s913: a theorem (name historical)
assert_no_sorry stonesEquivB
assert_no_sorry stonesEquivB_generator
assert_no_sorry BorelPVM.norm_offDiagOpB_sub_unbOpB_sq
assert_no_sorry BorelPVM.stoneGroupB
assert_no_sorry BorelPVM.generator_stoneGroupB
assert_no_sorry BorelPVM.generator_stoneGroupB_isSelfAdjoint
assert_no_sorry StronglyContUnitaryGroup.eq_of_generator_eq
assert_no_sorry StronglyContUnitaryGroup.toClm_apply_eq_of_generator_eq
assert_no_sorry StronglyContUnitaryGroup.hasDerivAt_orbit
assert_pure_kernel PhysProof.stones_theorem_bijection_nontrivial_axiom
assert_pure_kernel PhysProof.stones_theorem_unconditional
assert_pure_kernel PhysProof.stonesEquivB
assert_pure_kernel PhysProof.BorelPVM.stoneGroupB
assert_pure_kernel PhysProof.BorelPVM.generator_stoneGroupB
assert_pure_kernel PhysProof.StronglyContUnitaryGroup.eq_of_generator_eq
assert_pure_kernel PhysProof.spectralUnitaryGroup_eq_stoneUnitaryB
''')

(ROOT / 'META/s913-integrate/StonesTheorem.new.lean').write_text(src)
print('stage2 written', len(src.split(chr(10))), 'lines')
