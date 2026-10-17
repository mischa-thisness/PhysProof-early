# claude-lp-separable-stage2-2026-10-16 — free-field separability, stage 2

Author: Claude Fable worker loop. Base `8db949941d1a60cb4592add8e0ecf68059735c9e`
(tip of the reviewed stage-1 branch `claude/lp-separable`, task
`claude-lp-separable-2026-10-16`; this stage consumes its
`PhysProof.lp.separableSpace_of_countable` and its
`SeparableSpace (OneParticleSpace m hm)` instance), branch
`claude/lp-separable-stage2`.

## What landed

1. **`FockSpace.lean`, inside `namespace BoseFockSpace`, directly after the
   private pure-tensor inner-product lemma `bosonSectorInner_tprod_tprod`**
   (new declarations only; no existing statement or proof changed):
   - `tprodAlg` (private def): `SymmetricPower.tprod ℂ` typed as a multilinear
     map into `BosonNParticleSpaceAlg h n`, with two `rfl` controls showing the
     sector's `NormedAddCommGroup` / `Module ℂ` instances unfold to the
     symmetric power's `AddCon.addCommGroup` / `SymmetricPower.module` (H1).
   - `norm_tprodAlg_le` (private): `‖tprod g‖ ≤ n! * ∏ ‖g i‖` from
     `inner_self_eq_norm_sq`, `BosonNParticleSpaceAlg.inner_eq`,
     `bosonSectorInner_tprod_tprod` and `bosonGramPerm_abs_le`.
   - `continuous_tprodAlg` (private): `MultilinearMap.continuous_of_bound`.
   - `PhysProof.BosonNParticleSpaceAlg.separableSpace` (theorem): range of a
     continuous map out of the separable `Fin n → h` is separable, its `ℂ`-span
     is separable, and `SymmetricPower.span_tprod_eq_top` says the span is
     everything (term-mode `have`, hazard H2).
   - `PhysProof.BosonNParticleSpace.instSeparableSpace` (instance) +
     `PhysProof.BosonNParticleSpace.separableSpace` (pinned theorem alias):
     `UniformSpace.Completion.separableSpace_completion` via `inferInstanceAs`,
     with the two explicit-instance-path controls of hazard H3 (metric path and
     uniform path both resolve).
   - `PhysProof.BoseFockSpace.instSeparableSpace` (instance) +
     `PhysProof.BoseFockSpace.separableSpace` (pinned theorem alias):
     `delta BoseFockSpace; exact PhysProof.lp.separableSpace_of_countable
     ENNReal.ofNat_ne_top` (no global `Fact (2 ≠ ∞)` added).
   - `import PhysProof.Mathlib.LpSeparable` added to the import block.
2. **`ScalarField.lean`**: `private axiom freeScalarField_separable_axiom` is
   now `private theorem` with the same name and byte-identical statement,
   proved by `inferInstanceAs` on `BoseFockSpace (OneParticleSpace m hm)`;
   `#print axioms`, `assert_no_sorry`, `assert_pure_kernel` and an
   explicit-instance-path control sit next to it. Prose the change falsified
   was corrected (module docstring, the session-239 axiom-block docstring, the
   audit-trace comments on `freeScalarField_isWightman` / `_massGap` /
   `_twoPoint`, re-measured from the build output, not decremented).

## Binder note (honesty)

Every stage-2 declaration in `FockSpace.lean` carries `[CompleteSpace h]`. It
is inherited from the `variable` line of `namespace BoseFockSpace` through the
private lemma `bosonSectorInner_tprod_tprod` (the `#check` receipt in the file
shows the binder), and is not used mathematically for the sector results. Both
project consumers (`BoseFockSpace`, `OneParticleSpace`) are complete, so
nothing is blocked; dropping the binder would require restating frozen private
lemmas and is a separate task.

## What is NOT claimed

- No orthonormal basis, dimension count, or sharp constant: `n!` is a crude
  bound on `‖tprod g‖` (the operator norm is `√(n!)`), enough for continuity.
- No `SecondCountableTopology` instance is declared: it follows automatically
  from the `SeparableSpace` instances through Mathlib's global
  `UniformSpace.secondCountable_of_separable` (one control example checks this).
- `ScalarField.lean` still declares 14 private axioms (15 before this change);
  nothing else in the file changed.
- The name `freeScalarField_separable_axiom` on a theorem is naming debt kept
  on purpose (downstream reference unchanged); the docstring says it is a
  theorem and names the task.

## Receipt

`validation.json` holds the build commands, exit codes, the `#print axioms`
lines for every new theorem and for the three audit-traced ScalarField
theorems, the sha256 of the gzipped build logs stored next to it, and the
integrator requests (root `assert_axiom_retired` pin and root import,
MathLibDebt ledger annotation, AxiomCooccurrence prose, dotfile store
regeneration).
