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

## REPAIR PLAN (exact text)

### Phase 1 — refutation infrastructure (FockSpace.lean, namespace BoseFockSpace,
### after `ccr` at :5210). All five COMPILED in probes/S8-fieldmap-2.lean.
creation_eq_zero_of_not_memℓp / annihilation_add_vacuum /
creComp_add_vacuum_memℓp_iff / creation_vacuum_ne_zero / segalFn_not_additive
+ NOT YET WRITTEN: exists_creation_domain_escaper (~280 LOC, plan below).

### Phase 2 — hypothesis-form refutation (ScalarField.lean, after
### massShellRestriction_nonzero :1082)
theorem freeScalarField_fieldMap_map_add_yields_false (m hm) (hax : <axiom stmt>) : False
assert_not_axiom freeScalarField_fieldMap_map_add_yields_false uses
  freeScalarField_fieldMap_map_add_axiom
NOTE: assert_pure_kernel CANNOT be used -- the closure necessarily contains
FockSpace's permanent bosonGramPerm_cons_laplace (it is in the closure of the
BosonNParticleSpace inner-product instance itself). Use assert_not_axiom.

### Phase 3 — register in .refuted-axioms.json `axioms` (not `retired`; still declared)

### Phase 4 — the re-domain (deletes BOTH fieldMap axioms)
FockSpace.lean: finiteParticle submodule + dense + vacuum_mem + creation/annihilation
  mem + add + smul lemmas (~140 LOC; creation_memℓp_of_finite/annihilation_memℓp_of_finite
  at :5136/:5157 must lose `private`).
ScalarField.lean: scalarFPDomain, segalFieldFn_mem_fp, segalFieldFn_map_add,
  segalFieldFn_map_smul; new private axiom freeScalarField_poincareRep_domain_axiom;
  restate locality + covariance binders; rewire 5 structure fields; drop
  @[nolint sorryInDef] at :1006 (the def has no sorry).

### Escaper construction plan (probes/S8-fieldmap-4.lean drafts phases 1-3)
1. FP predicate + creMem/annMem (re-proofs of the two private lemmas)
2. creation_coe_succ / annihilation_coe / FP_creation / FP_smul / creation_smul_of_finite
3. ladder y f 0 = vacuum, y f (n+1) = creation f (y f n);
   ann_y : a(f) (y f (n+1)) = ((n+1) * <f,f>) . y f n     [induction on public `ccr`]
   y_support / y_eq_single / norm_y_eq  (via lp.single + lp.norm_single)
4. norm recursion ||y (n+1)||^2 = (n+1) ||f||^2 ||y n||^2  [via public creation_adjoint]
5. Phi.1 n := (1/((n+1) * ||y n||)) . (y f n).1 n ; Memlp by sum 1/(n+1)^2 < inf;
   NOT Memlp of the creation image by sum ||f||^2/(n+1) = inf
   (Real.not_summable_one_div_natCast).

## Exact restated axiom texts (Phase 4)

### NEW axiom replacing the two refuted ones (ScalarField.lean, after
### freeScalarField_poincareRep_unitary_axiom)
private axiom freeScalarField_poincareRep_domain_axiom (m : ℝ) (hm : 0 < m) :
    ∀ (g : PoincareCover) (x : ScalarFockSpace m hm),
      x ∈ scalarFPDomain m hm →
      freeScalarField_poincareRep_axiom m hm g x ∈ scalarFPDomain m hm

### locality axiom, restated (binder ⊤ -> scalarFPDomain; mem_top -> segalFieldFn_mem_fp)
private axiom freeScalarField_locality_axiom (m : ℝ) (hm : 0 < m) :
    ∀ (_α _β : Unit) (f g : SchwartzSpace4),
      (∀ (x y : EuclideanSpace ℝ (Fin 4)),
        f.toFun x ≠ 0 → g.toFun y ≠ 0 →
        lorentzInner (WithLp.equiv 2 (Fin 4 → ℝ) x - WithLp.equiv 2 (Fin 4 → ℝ) y)
                     (WithLp.equiv 2 (Fin 4 → ℝ) x - WithLp.equiv 2 (Fin 4 → ℝ) y) > 0) →
      ∀ (x : scalarFPDomain m hm),
        segalFieldFn m hm f (segalFieldFn m hm g x.val)
          = segalFieldFn m hm g (segalFieldFn m hm f x.val)
(the ⟨…, Submodule.mem_top⟩ wrappers are no longer needed once the equality is
stated on the underlying Fock vectors; the structure field is then satisfied by
`fun α β f g hsep x => Subtype.ext (freeScalarField_locality_axiom m hm α β f g hsep x)`)

### covariance axiom, restated the same way (x : scalarFPDomain m hm, and the
### inner ⟨…, mem_top⟩ becomes ⟨…, segalFieldFn_mem_fp …⟩ / the poincareRep
### image uses freeScalarField_poincareRep_domain_axiom)

## Guards / instruments touched
- ScalarField.lean:1418-1420 assert_no_sorry freeScalarField_{massGap,isWightman,twoPoint}
  -- stay VALID under the re-domain (no sorry introduced). They would FAIL under any
  "delete + sorry" variant.
- SchrodingerEquation.lean assert_no_sorry hydrogen_hamiltonian_selfadjoint_unconditional -- same.
- ScalarField.lean:1006 @[nolint sorryInDef] -- remove (no sorry in the def).
- ScalarField.lean:1384/1386/1388 @audit axiom-trace lines claim sorryAx -- false, correct them.
- MathLibDebt.lean ~:863-880 -- delete the two names, correct the "top-domain statement
  then follows" clause, add the new poincareRep_domain axiom entry.
- .refuted-axioms.json -- add to `axioms` at Phase 3, move to `retired` at Phase 4.
