# s919 axiom sweep, group targets-meta: notes (appended per axiom)

Probes compiled with `bash META/s919-scope/axiom-sweep/probe.sh <file>`.

## Soundness.lean IsDefEq family + typeCheck_sound (probe: MetatheoryModels.lean, compiles)

- `IsDefEq` (Soundness.lean:180): CONSISTENT_BY_CONSTRUCTION. It is a Prop-valued
  constant, and its type is inhabited (`fun _ _ _ _ _ _ => False`). Joint models of all five
  property axioms: the empty relation (`isDefEqTheory_empty`, closure [propext]) and the
  closedness relation `closedRel` (`isDefEqTheory_closed`, kernel three). A copy check
  `example : IsDefEqTheory IsDefEq := ⟨closedN', weakN, isType, uniq, typeCheck_sound⟩` checks
  each abstracted schema against the live axioms.
- `IsDefEq.closedN'` (:204), `IsDefEq.weakN` (:229), `IsDefEq.isType` (:246) and `IsDefEq.uniq` (:280):
  CONSISTENT_BY_CONSTRUCTION, with the same joint models. They are not provable:
  `closedN'_fails_total` shows that the total relation violates closedN'.
  Read with the intended meaning, closedN' is false: `closedN'_schema_refutes_TConst` shows that
  any relation closed under Lean4Lean's T-CONST rule violates the closedN' schema on a
  legal PhysProof `VEnv` with an open-typed constant. `VEnv` has no well-formedness field,
  and the axiom has no `WF` hypothesis. The live form is `isDefEq_TConst_yields_false`:
  IsDefEq.closedN' plus T-CONST for IsDefEq derives False. So the planned discharge path,
  "make IsDefEq Lean4Lean's inductive", would make the system INCONSISTENT unless the axioms
  first gain the `VEnv.WF`/`OnCtx`/`CtxClosed` hypotheses that Lean4Lean's theorems carry.
- `typeCheck_sound` (:322): DEGENERATE_TRUE. `typeCheck_sound_free : type_of% @typeCheck_sound`
  is proved without the axiom. The `typeCheck` stub always returns `.outOfFuel`, so the
  hypothesis is false. Its closure is [propext, IsDefEq]: the constant IsDefEq appears in the type
  only. The file's own docstrings already call it vacuous.

## Lean4LeanAdapter.lean glue axioms (probe: MetatheoryModels.lean, compiles)

- `uniq_through_adapter` (:280), `closedN'_through_adapter` (:297), `weakN_through_adapter` (:313),
  `isType_through_adapter` (:329): CONSISTENT_BY_CONSTRUCTION. Each one is about the three opaque
  Props `AgreesWithLean4Lean`, `WFEnv` and `OnCtx`, and nothing in the tree constrains them
  (grep finds them only in this file). Models: `AgreesWithLean4Lean := False`
  (`adapterTheory_empty`, which uses NO axioms), and `AgreesWithLean4Lean := closedRel` with
  WFEnv and OnCtx := True (`adapterTheory_closed`, kernel three). A copy check
  `example : AdapterTheory AgreesWithLean4Lean WFEnv OnCtx := ⟨...four axioms...⟩` is included.
  `joint_model` satisfies all nine metatheory axioms at once.
  Finding: `AgreesWithLean4Lean` has no axiom tying it to `IsDefEq`. Discharging these four
  therefore discharges NOTHING in Soundness.lean, whose axioms are about `IsDefEq` and carry
  no WF/OnCtx/CtxClosed hypotheses. The "DISCHARGE PATH" comments in Soundness.lean are broken.

## SheafOfSorries.lean paper falsifiers (probe: SheafFalsifiers.lean, compiles)

- `correspondence_falsifier_specified_to_H1` (:392) and `correspondence_falsifier_axiom_discharged_to_H2`
  (:440): CONSISTENT_BY_CONSTRUCTION. Both are Prop-VALUED constants
  (`ModuleDAG → ClassifierRestriction → (∃ ...) → Prop`), not propositions. Their types are
  inhabited with NO axioms (`falsifier1Model`, `falsifier2Model := fun _ _ _ => True`), and
  nothing in the tree constrains them. Each asserts nothing: the docstring's "this axiom states
  the direction the paper commits to" is not carried by any type. Only the two sorry'd
  `_unconditional` companions mention them. Those companions hold in the `True` model and fail
  in the `False` model, so they are independent. Kept by design; classification only.

## RiemannHypothesis.lean (probe: BerryKeatingIsRH.lean, compiles, pure kernel)

- `berry_keating_operator_existence_axiom` (:463): UNDETERMINED, because its statement is EXACTLY
  Mathlib's `RiemannHypothesis`. `bk_axiom_statement_iff_RH :
  type_of% @berry_keating_operator_existence_axiom ↔ RiemannHypothesis` is proved WITHOUT the
  axiom, with closure [propext, Classical.choice, Quot.sound]. The operator half is the in-tree
  pure-kernel `berryKeatingOperator_exists_diagonal` (diagonal ℓ² operator over a
  choice-enumeration of the zero ordinates), and the critical-line clause never mentions the
  operator. The strip-RH ↔ Mathlib-RH step uses `riemannZeta_ne_zero_of_one_le_re` plus the
  functional equation `riemannZeta_one_sub`. Not refutable: that would disprove RH. Not
  provable: that would prove RH. RH is open; consistency of the axiom is equivalent to RH,
  which is a Π⁰₁-type statement. The "Berry–Keating operator" in the name carries no content.
  Retirement: rename/restate it as `RiemannHypothesis` (honest), or delete it. The single carrier
  `berryKeatingConjecture_unconditional` already has an axiom-free proof (`..._exists_diagonal`).

## SpectralGapUndecidability.lean (probe: CPWEncodingModels.lean, compiles)

- `cubitt_perez_wolf_encoding` (:737): CONSISTENT_BY_CONSTRUCTION. It is a data axiom
  `Code → LatticeHamiltonianDesc`, and its type is inhabited (`cpwEncodingModel := fun _ => zeroDesc`,
  closure [propext, Quot.sound]). Whether it is consistent together with `_halting` is the open question below.
- `cubitt_perez_wolf_encoding_computable` (:760): CONSISTENT_BY_CONSTRUCTION when paired with the
  data axiom. Model: any constant encoding (`cpw_pair_model`, `Computable.const`). All the risk
  in the triple sits in `_halting`.
- `cubitt_perez_wolf_encoding_halting` (:840): UNDETERMINED (as a triple with the two above).
  `cpw_axiom_is_coHalting_reduction` makes explicit that the triple asserts a COMPUTABLE
  many-one reduction from NON-halting (co-K) into `hasSpectralGap`. That is the mirror image
  of CPW Theorem 1, which says halting ⇒ gapped and is quoted verbatim in the file's own s803 note.
  * Not refuted. `hasSpectralGap` is Σ⁰₂: exact algebraic comparison of finite gaps against
    rational Δ is decidable, and co-K is Π⁰₁ ⊆ Σ⁰₂, so no arithmetic-hierarchy clash.
    `finite_lattice_gap_decidable` is per-L only and does not clash either.
  * `hasSpectralGap` is not degenerate. Mathlib's `eigenvalues₀` is antitone, so the gap is ≥ 0.
    Zero interaction gives gap 0 at every L (gapless). The interaction `|1⟩⟨1| ⊗ I` (d=2)
    gives H_L = 2·(number of excited sites), diagonal, so gap = 2 for all L ≥ 2 (gapped).
    This is an informal check, not kernel-checked. So constancy cannot refute it.
  * Not established. No published theorem I can name gives the mirror orientation. The
    published CPW construction also uses algebraic (not Gaussian-rational) matrix entries and,
    as far as I recall, an open L×L patch. `LatticeHamiltonianDesc` is ℚ(i)-valued and
    `finiteVolumeHamiltonian` lives on the periodic torus, where Robinson-type aperiodic tilings
    are necessarily frustrated. A sign-flipped CPW (a halting reward instead of a penalty, and
    the trivial sector swapped with the gapless sector) looks plausible, but nobody has checked it.
  Carriers (in-file only): `cubittPerezWolfEncodingProperty`, `spectral_gap_halting_reduction_unconditional`.
- `finite_lattice_gap_decidable_axiom` (:1208, private; opened via
  `open private finite_lattice_gap_decidable_axiom from PhysProof.Targets.SpectralGapUndecidability`
  and its statement checked): CONSISTENT_GENUINE. It is true. For fixed L, H_L has
  Gaussian-rational entries computable from the code; Hermiticity is decidable exactly; and
  gap > 0 ⇔ the smallest eigenvalue is simple. That is decidable on the charpoly, which is
  real-rooted with ℚ coefficients, via squarefree decomposition plus Sturm/Descartes root
  comparison (decidability of real closed fields; Basu–Pollack–Roy; Yap Ch. 6). Mathlib already
  has `roots_charpoly_eq_eigenvalues₀`. In-house cost is about 3–6 k LOC: Primrec ℚ(i) matrix
  assembly, a computable charpoly (Berkowitz/Faddeev–LeVerrier) proved equal to Mathlib's, a
  real-root comparison algorithm with correctness proof, and the `Computable` plumbing.
  The predicate is not constant (see above), so there is no cheap proof.
