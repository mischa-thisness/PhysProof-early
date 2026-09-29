# Proposed docstring edits made stale by the s913 landing (prose lens)

Verified against commit 000be0c94 on 2026-09-25. None of these files were edited by me.
Every OLD block is verbatim from the tree (line numbers as of HEAD). Each NEW block names the
landed theorem and makes no claim the leaf does not prove. Statement edits are NOT proposed
anywhere; these are docstring/comment edits only.

---

## E1 — SpectralMeasure.lean:3908-3910 (HIGH: "self-adjointness still open" is now false)

File: `PhysProof/Analysis/UnboundedOperator/SpectralMeasure.lean`

OLD:
```
Still open in `U4`: closedness and self-adjointness of this operator, and the restatement
of `PVMRepresents` over it (done s902 as `PVMRepresentsBorel`; the original deleted
s905). Charter Layer 1. -/
```
NEW:
```
Closedness and self-adjointness of this operator for a real symbol are proved in
`BorelGradeUnbounded.lean` (`pvmUnbOperator_isSelfAdjoint`, s913, by transfer from the
Borel-grade `unbOperatorB_isSelfAdjoint` through `pvmUnbOperator_eq_unbOperatorB`;
self-adjoint implies closed). The restatement of `PVMRepresents` over it is
`PVMRepresentsBorel` (s902; the original deleted s905), and since s913 it is one predicate
with the clamp tie `PVMRepresentsC` (`pvmRepresentsC_iff_pvmRepresentsBorel`).
Charter Layer 1. -/
```
Why: `pvmUnbOperator_isSelfAdjoint` (BorelGradeUnbounded.lean:832) is kernel-checked
(`assert_pure_kernel` at :1183). The sentence now tells a reader the item is open when the
file one directory over closes it.

---

## E2 — SpectralMeasure.lean:4076-4079 (MEDIUM: "not proved here" is true; "genuine further theorem" now has an address)

OLD:
```
A caveat stated rather than glossed: `pvmUnbOp_symmetric` is **symmetry**, not
self-adjointness in the unbounded sense. The latter additionally requires the adjoint's
domain to be no larger than the operator's, which is a genuine further theorem and is not
proved here. Charter Layer 1. -/
```
NEW:
```
A caveat stated rather than glossed: `pvmUnbOp_symmetric` is **symmetry**, not
self-adjointness in the unbounded sense. The latter additionally requires the adjoint's
domain to be no larger than the operator's, which is a genuine further theorem and is not
proved here; it is proved at Borel grade in `BorelGradeUnbounded.lean`
(`mem_unbDomainB_of_adjoint` + `unbOperatorB_isSelfAdjoint`, s913) and transferred to this
operator as `pvmUnbOperator_isSelfAdjoint`. Charter Layer 1. -/
```
Why: the caveat is still literally true of this file but now reads as an open problem.

---

## E3 — SpectralTheorem.lean:263-268 (HIGH: "model not yet available" is now false)

File: `PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean`

OLD:
```
**Non-degeneracy, honestly stated.** The predicate unfolds definitionally to
`PVMRepresentsBorel T E.pvm` (`representsBorel_iff`), whose model is
`pvmRepresentsBorel_self`. A model at THIS level — a value of type
`SpectralMeasure (pvmUnbOperator E idℂ _) hsa` — is not yet available: it
needs self-adjointness of `pvmUnbOperator` (the open s902 item (a)) and a
`PVMRepresentsC` tie for it. Named here rather than papered over. -/
```
NEW:
```
**Non-degeneracy, honestly stated.** The predicate unfolds definitionally to
`PVMRepresentsBorel T E.pvm` (`representsBorel_iff`), whose model is
`pvmRepresentsBorel_self`. A model at THIS level — a value of type
`SpectralMeasure (pvmUnbOperator E idℂ _) hsa` — is `SpectralMeasure.ofBorelCalculus E`
(`BorelGradeUnbounded.lean`, s913): it needed self-adjointness of `pvmUnbOperator`
(s902 item (a), closed as `pvmUnbOperator_isSelfAdjoint`) and a `PVMRepresentsC` tie for
it (`pvmRepresentsC_iff_pvmRepresentsBorel`). Every `SpectralMeasure T hsa` satisfies this
predicate (`SpectralMeasure.representsBorel_of_structure`). -/
```
Why: `SpectralMeasure.ofBorelCalculus` (BorelGradeUnbounded.lean:1060) is exactly the value
this paragraph says does not exist; pure kernel (`assert_pure_kernel` :1194).

---

## E4 — BorelGradeCalculus.lean:1262-1264 (LOW: still true; add the forward-transfer note the s912 plan asked for)

File: `PhysProof/Analysis/UnboundedOperator/BorelGradeCalculus.lean`

OLD:
```
proved again at this grade rather than transferred. All-sets PVMs restrict along
`toBorelPVM`, but no map goes back, so a transfer would cover only restrictions. The PVM
that `spectral_theoremB` constructs is not known to be one.
```
NEW:
```
proved again at this grade rather than transferred. All-sets PVMs restrict along
`toBorelPVM`, but no map goes back, so a transfer would cover only restrictions. The PVM
that `spectral_theoremB` constructs is not known to be one. (Results do flow the other
way: since s913 the all-sets calculi are identified with the Borel ones of the restriction,
`pvmBorelOp_eq_offDiagOpB` / `pvmUnbOperator_eq_unbOperatorB` in `BorelGradeUnbounded.lean`,
so Borel-grade theorems transfer down to all-sets PVMs.)
```
Why: the sentence "no map goes back" is about PVMs and remains true; a reader may
conclude that nothing transfers at all, which the leaf's §7 contradicts.

Same remark applies to BorelGradeCalculus.lean:16-18 ("restrict along `toBorelPVM`; no map
goes back. The calculus existed only at the over-quantified grade until now") — still true;
optional one-clause addition "(results transfer down since s913, `BorelGradeUnbounded.lean` §7)".

---

## E5 — StonesTheorem.lean:2894-2902 (HIGH: two false clauses in a live axiom docstring)

File: `PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean`

OLD:
```
    forward direction's Bochner integral construction is partially
    proved (`stones_theorem_forward_borel` takes a hypothesis about Stone
    quotient convergence; `spectralGenerator_extends_borel` is a sorry'd
    dominated-convergence step). The gap is Mathlib's lack of a
    `BorelFunctionalCalculus` for unbounded operators.
```
NEW:
```
    forward direction's Bochner integral construction is proved at the
    legacy all-sets grade (`stones_theorem_forward_borel` takes a hypothesis
    about Stone quotient convergence, discharged at the spectral group since
    s797 by `stones_theorem_forward_unconditional`; `spectralGenerator_extends_borel`
    is sorry-free, its dominated-convergence step likewise discharged s797).
    The unbounded Borel functional calculus itself is in-house since s913
    (`BorelGradeUnbounded.lean`: `unbOperatorB`, `spectral_theoremB_operator`,
    `spectral_correspondenceB`); what this axiom still needs is a Borel-grade
    Stone forward port and group-from-generator uniqueness
    (META/s912-unbounded-scope/PLAN.md §4).
```
Why: (a) "sorry'd dominated-convergence step" has been false since s797 (already flagged
by audit U14__audit-003, 2026-09-03, never applied); (b) "the gap is Mathlib's lack of a
BorelFunctionalCalculus" is now false on its own terms — the calculus exists in PhysProof.

---

## E6 — StonesTheorem.lean:2914-2919 (MEDIUM: "no parallel sorry-free witness — it IS the Mathlib gap")

OLD:
```
    the topological half of C's content (`negI_in_identityComponent`)
    was provable from existing sorry-free infrastructure. Stone's
    forward direction has *no* parallel sorry-free witness — it IS the
    Mathlib gap (Borel functional calculus for unbounded self-adjoint
    operators). So this iter-12 upgrade does *not* retire the axiom;
```
NEW:
```
    the topological half of C's content (`negI_in_identityComponent`)
    was provable from existing sorry-free infrastructure. At iter-12 Stone's
    forward direction had no parallel sorry-free witness. (Since s913 the
    Borel functional calculus for unbounded self-adjoint operators is
    in-house, `BorelGradeUnbounded.lean`; the remaining gap is the Borel-grade
    Stone port and generator uniqueness.) So this iter-12 upgrade does *not* retire the axiom;
```

---

## E7 — StonesTheorem.lean:2934-2941 (HIGH: Mathlib-gated retirement path, forbidden by PROTOCOLS.md and now doubly stale)

OLD:
```
    bundled axiom. Until Mathlib ships
    `UnboundedContinuousFunctionalCalculus.exists_unique_unitary_group`,
    a decomposed form is NOT preferable to the single axiom.

    **Retirement path.** When Mathlib ships a Borel functional calculus
    for unbounded self-adjoint operators (tracked upstream as
    `UnboundedContinuousFunctionalCalculus` or similar), replace this
    axiom with a direct proof constructing `Φ` from `stones_theorem_forward_borel`
    and `stones_theorem_reverse` composed with uniqueness of the
    generator.
```
NEW:
```
    bundled axiom. (Verdict of s336; see the postmortem correction below.)

    **Retirement path (in-house, charter Layer 1).** The unbounded Borel
    functional calculus is in-house since s913 (`BorelGradeUnbounded.lean`:
    `unbOperatorB`, `spectral_theoremB_operator`, `spectral_correspondenceB`
    under `[Nontrivial H]`, which matches this axiom's `¬ Subsingleton H` gate).
    What remains: (i) a Borel-grade Stone forward port
    (`offDiagOpB E (e^{itλ})` + `offDiagOpB_mul`/`offDiagOpB_adjoint` + dominated
    convergence, generator `= unbOperatorB E idℂ`), and (ii) uniqueness of a
    strongly continuous unitary group from its generator. Then `Φ` is
    `Equiv.ofBijective` from the forward port and `stones_theorem_reverse`
    (META/s912-unbounded-scope/PLAN.md §4, "Unit 5+").
```
Why: PROTOCOLS.md forbids "retires when Mathlib gains X"; the audit of 2026-09-03 flagged
this pair and it was not applied; s913 makes the named Mathlib gap non-existent in-house.

---

## E8 — StonesTheorem.lean:2974-2981 (MEDIUM: s336 postmortem claim that generator uniqueness "is essentially Stone's theorem")

OLD:
```
1. The `stones_unitary_uniqueness_axiom` is essentially Stone's theorem
   itself in disguise: showing `G₁.generator = G₂.generator → G₁ = G₂`
   for strongly continuous unitary groups requires either (i) the full
   spectral / Borel functional calculus to recover `G_i = e^{itA}` from
   each generator and conclude equality, or (ii) Stone-Hille-Yosida
   semigroup uniqueness (which Mathlib v4.30 also lacks for unbounded
   self-adjoint generators).
```
NEW:
```
1. The s336 postmortem held that `stones_unitary_uniqueness_axiom` is
   essentially Stone's theorem in disguise. That verdict is contested
   (audit 2026-09-03, U14__audit-003; META/s912-unbounded-scope/PLAN.md §3):
   `G₁.generator = G₂.generator → G₁ = G₂` is elementary — for `x ∈ D(A)`,
   `t ↦ ‖U₁(t)x − U₂(t)x‖²` has zero derivative by the group law,
   `generator_domain_invariant` and `generator_commutes_value`, so the groups
   agree on the dense `D(A)`. No functional calculus is needed. This claim is
   reasoned, not yet kernel-checked; it is the "Unit 5+" brick, not a
   Mathlib gap.
```
Also the mirror sentence at 2928-2933 ("which is itself essentially Stone's theorem
(forward direction = Hahn-Hellinger spectral theorem + Stone-Bochner construction)") should
carry the same correction.

---

## E9 — StonesTheorem.lean:2991-2999 (MEDIUM: "keep until Mathlib ships"; "once Mathlib catches up")

OLD:
```
**Verdict:** keep the single bundled axiom until Mathlib ships
`UnboundedContinuousFunctionalCalculus`. The named upstream referent is
`Mathlib.Analysis.CStarAlgebra.ContinuousFunctionalCalculus.Unbounded`
(does not exist in v4.30; bounded variant lives at
`Mathlib.Analysis.CStarAlgebra.ContinuousFunctionalCalculus.Unital`).

Estimated LOC for full retirement once Mathlib catches up:
```
NEW:
```
**Verdict (s336, superseded by the charter s397 and by s913):** the single
bundled axiom stays until the in-house Borel-grade Stone port and generator
uniqueness land (see the retirement path above). The unbounded calculus it
was waiting for is `BorelGradeUnbounded.lean` (s913), not a Mathlib module.

Estimated LOC for full retirement (in-house):
```

---

## E10 — StonesTheorem.lean:3017-3020 and 3333-3337 (LOW: two more "when Mathlib eventually lands / absent from Mathlib" sentences)

OLD (3017-3020):
```
that survives any eventual axiom retirement (when Mathlib eventually lands
the unbounded Borel functional calculus, the projections remain valid
without modification).
```
NEW:
```
that survives any eventual axiom retirement (the unbounded Borel functional
calculus is in-house since s913, `BorelGradeUnbounded.lean`; when the
Borel-grade Stone port retires this axiom, the projections remain valid
without modification).
```
OLD (3333-3337):
```
      encapsulates the Borel functional calculus for unbounded
      self-adjoint operators — a textbook theorem (Stone 1932; Reed
      & Simon Vol. I, VIII.8) but one whose full formalization
      requires infrastructure absent from Mathlib v4.30. The axiom is
```
NEW:
```
      encapsulates the Stone forward direction — a textbook theorem
      (Stone 1932; Reed & Simon Vol. I, VIII.8). Its input, the Borel
      functional calculus for unbounded self-adjoint operators, is in-house
      since s913 (`BorelGradeUnbounded.lean`); the Borel-grade Stone port
      and generator uniqueness are what remain. The axiom is
```
Also 2873-2874 ("The axiom's content — the Borel functional calculus / Stone forward
direction Mathlib gap — is unchanged.") → "The axiom's content — the Stone forward
direction — is unchanged; its Borel-calculus input is in-house since s913."

---

## E11 — PhysProof/Axioms/MathLibDebt.lean:266-276 (MEDIUM: ledger entry names the wrong missing piece)

OLD:
```
      -- Charter (s397, in-house) retirement plan:
      --   * PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean
      --     (EXTEND existing, +~250 LOC, charter Layer 1): the existing
      --     file carries the unitary→generator direction; the missing
      --     piece is generator→unitary at the bijection level (the
      --     non-trivial direction is established via PVM functional
      --     calculus E_T ↦ U(t) = exp(itT) = ∫ exp(itλ) dE_T(λ)).
      --     Composes Spectral integral (PVMIntegration.lean) +
      --     unitary group construction. The trivial branch
      --     (Subsingleton H) is already in StonesTheorem.lean.
```
NEW:
```
      -- Charter (s397, in-house) retirement plan (re-priced s913):
      --   * PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean
      --     (EXTEND existing, charter Layer 1): the file carries the
      --     unitary→generator direction and the all-sets forward
      --     direction (stones_theorem_forward_unconditional, s797).
      --     The unbounded Borel calculus E ↦ ∫ λ dE and the bijection
      --     BorelPVM ≃ self-adjoint operators are in-house since s913
      --     (BorelGradeUnbounded.lean: spectral_correspondenceB). The
      --     missing pieces are (i) a Borel-grade Stone forward port
      --     U(t) = offDiagOpB E (e^{itλ}) with generator unbOperatorB E idℂ,
      --     and (ii) uniqueness of a strongly continuous unitary group from
      --     its generator. The trivial branch (Subsingleton H) is already
      --     in StonesTheorem.lean.
```

---

## E12 — PhysProof/Targets/ItFromBitBridge.lean:458-463 (MEDIUM: Mathlib-gated retirement; the in-house path is now one lemma away)

OLD:
```
    this single direction as a principled axiom. When Mathlib gains the
    full spectral theorem for unbounded self-adjoint operators (work
    in progress in `Mathlib.Analysis.InnerProductSpace.Spectrum`), this
    axiom becomes a theorem.
```
NEW:
```
    this single direction as a principled axiom. In-house path (charter
    Layer 1, META/s912-unbounded-scope/PLAN.md §4): since s913 every legacy
    `SpectralMeasure T hsa` restricts to THE Borel spectral measure of `T`
    (`SpectralMeasure.toBorelPVM_eq_lift`) and `T = ∫ λ dE` as operators
    (`spectral_theoremB_operator`); what remains is a Borel-grade support
    lemma (a resolvent point has a spectral band of measure zero around it),
    after which the all-sets `proj_inter` gives this statement at its own
    grade. That lemma is not yet probed.
```

---

## E13 — docs/YANG-MILLS-CONSTRUCTION.md:95-99 and build-queue item 1 (MEDIUM: Layer 1 "What we will build" now built at Borel grade)

OLD (95-99):
```
- The unbounded-operator spectral theorem in the form
  `T = ∫ λ dE_T(λ)` for any closed densely-defined self-adjoint `T`.
  Currently we have the PVM and the integral; the statement that `T`
  reconstructs from its spectral measure has scaffolding but the full
  closure is part of the YM build queue.
```
NEW:
```
- The unbounded-operator spectral theorem in the form
  `T = ∫ λ dE_T(λ)` for any densely-defined self-adjoint `T`.
  **Built, axiom-free at `BorelPVM` grade (s913,
  `Analysis/UnboundedOperator/BorelGradeUnbounded.lean`):**
  `spectral_theoremB_operator` (`∃! E, RepresentsBW T hsa E ∧ T = unbOperatorB E idℂ`,
  `[Nontrivial H]`), the unbounded calculus `unbOperatorB E f` for every measurable
  symbol on `{x | ∫ ‖f‖² dμ_x < ∞}`, self-adjointness for real symbols, and the
  bijection `spectral_correspondenceB : BorelPVM H ≃ {T // T.IsSelfAdjoint}`.
  The all-sets truncation calculus, the clamp calculus and the diagonal model are
  identified with it in the same module. Remaining Layer-1 items: the Borel-grade
  Stone forward port and generator uniqueness (`stones_theorem_bijection_nontrivial_axiom`),
  and the support lemma behind `mathlib_debt_spectralMeasure_vanishes_off_spectrum`.
```
OLD (611-613):
```
1. **Layer 1 closure** — finish the unbounded-operator spectral theorem
   and the named PVM convergence lemmas. Highest leverage; underpins
   everything else.
```
NEW:
```
1. **Layer 1 closure** — the unbounded-operator spectral theorem landed at
   Borel grade (s913, `BorelGradeUnbounded.lean`); remaining: the Borel-grade
   Stone forward port + generator uniqueness, and the Borel-grade support lemma
   for `vanishes_off_spectrum`. Highest leverage; underpins everything else.
```
Also line 85: `Analysis/UnboundedOperator/StoneTheorem.lean` — the file is
`StonesTheorem.lean` (pre-existing typo, LOW).

---

## E14 — CLAUDE.md "Next Priority" block (INFO; auto-state, refreshed by `make end`)

CLAUDE.md:323-327 still says "Land the Borel-grade unbounded calculus, Units 0–3 …" as
priority 1. This is an AUTO-STATE block sourced from the latest journal; it refreshes at
close-out once the s913 journal exists. No manual edit proposed; recorded so the s913
journal's "next priority" names the follow-on (support lemma / Stone port), not Units 0-3.

---

## E15 — SpectralMeasure.lean:3160-3161 (LOW, pre-s913 stale, noted in passing)

"General multiplicativity is still open" in the docstring of `pvmBorelOp_mul_indicator`
was already false: `pvmBorelOp_mul` exists at SpectralMeasure.lean:3502 (s902). Not
caused by s913; recorded because the sweep found it.
