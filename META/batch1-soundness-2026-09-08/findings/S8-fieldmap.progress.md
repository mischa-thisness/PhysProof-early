# S8-fieldmap progress

Unit: `freeScalarField_fieldMap_map_add_axiom` (PhysProof/Physics/QFT/FreeField/ScalarField.lean:898)

## Established so far
- Axiom read at :898. Quantifies over ALL f : SchwartzSpace4 and ALL x y : (⊤ : Submodule ℂ (ScalarFockSpace m hm)).
- Sibling `freeScalarField_fieldMap_map_smul_axiom` at :909, same shape, same docstring blocker.
- `segalFieldFn` (ScalarField.lean:760) = `BoseFockSpace.annihilation h f̃ Ψ + BoseFockSpace.creation h f̃ Ψ`.
- `BoseFockSpace.creation` (FockSpace.lean:4477) and `.annihilation` (FockSpace.lean:4509) BOTH end in
  `if hmem : Memℓp component 2 then ⟨component, hmem⟩ else 0`  -- default 0 off the summable class.
- Mechanism sketch: D := {Ψ | Memℓp (component Ψ) 2} is a LINEAR SUBSPACE (component map is
  componentwise linear, ℓ² is a subspace). So additivity of the dite'd map fails exactly when
  D ≠ ⊤ and the map is not identically 0 on D. Cases: x∈D, y∉D ⇒ x+y∉D ⇒ LHS=0, RHS=A(x)≠0.

## Established (probe-checked)
- probes/S8-fieldmap-2.lean COMPILES CLEAN. Five theorems, closure
  [propext, Classical.choice, Quot.sound, bosonGramPerm_cons_laplace], NO sorryAx:
  * creation_eq_zero_of_not_memℓp
  * annihilation_add_vacuum      (a(f)(Φ+Ω) = a(f)Φ)
  * creComp_add_vacuum_memℓp_iff (Φ escapes ⟺ Φ+Ω escapes)
  * creation_vacuum_ne_zero      (f ≠ 0 ⇒ a†(f)Ω ≠ 0, via ccr_vacuum)
  * segalFn_not_additive         (escaper + f≠0 ⇒ ¬additive on ⊤)
- probes/S8-fieldmap-3.lean: LIVE #print axioms on all 7 real carriers. Each carries
  the 16 ScalarField private axioms + bosonGramPerm_cons_laplace. No sorryAx anywhere.
- Only remaining link: ∃ Φ ∈ lp², creation-component family ∉ ℓ² (properness of D(a†)).

## Repair (recommended): RE-DOMAIN, not delete
Option (b) of the task brief -- "delete the axiom and accept honest sorrys" -- is NOT
available here. `map_add'` is a Prop that is FALSE on ⊤; a `sorry` on it would be a
sorry on a refuted statement, which CLAUDE.md Core Principle 5 and the s239
FiniteDimSpectral precedent both forbid. (S1 could take sorrys because the hole there
was a `def ... : H := sorry` -- an inhabitation hole -- plus a spec theorem that was
NOT refuted.) So: re-domain.
