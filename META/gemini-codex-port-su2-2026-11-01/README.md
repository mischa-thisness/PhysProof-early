# Codex RC2 port, batch `su2`

Evidence for registry task `claude-codex-port-su2-2026-11-01`. It carries Codex's 6 submitted Lean 4.30 task(s) below onto Lean v4.36.0-rc2 main. Codex keeps attribution and its submitted claims; this directory holds only the RC2 repair (`port.patch`) and its receipts, per the integrator's route A (2026-11-01).

| Field | Value |
|---|---|
| Author / model | Claude Code worker (Opus 5.5), Codex RC2 port thread; port and review by Opus 5.5 subagents |
| Authorization | Mischa, project chat 2026-11-01 01:44Z, "Do what is best for all open questions" (answering the coordinator's offer of a porting thread); route chosen by the integrator thread |
| Integration base | origin/main `6e341a1436d059a9c86ec545f910422becbad5ae` |
| Codex heads merged | `d4cb795a585601d868be0a717bf5893d8746fb1f` (chain tips; every task head below is an ancestor) |
| Merge tree (before patch) | `d5996865ad7274e11a6c265e02a9d7f2e8372109` |
| Patched tree | `26406f823dfaf0d18f08c392ebc20bd99c5466d0` (local candidate commit `a27a377f9459558835dba77ba466f3130f2e6246`) |
| port.patch | sha256 `9ec74af2eeda2848dd9920edfa971905c29e5efba8d17e772e513821e8c03bea`, files: `PhysProof/Algebra/LieGroup/SU2PolynomialClebschGordan.lean`, `PhysProof/Algebra/LieGroup/SU2PolynomialRepresentation.lean`, `PhysProof/Algebra/LieGroup/SU2PolynomialTensorIntertwiners.lean`, `PhysProof/Algebra/LieGroup/SU2PolynomialUnitarity.lean`, `PhysProof/Algebra/LieGroup/SU2PolynomialUnitaryClebschGordan.lean` |
| Toolchain | leanprover/lean4:v4.36.0-rc2, Mathlib `9d581dfff2e41de989072ea63abf3daf69311520`, QuantumInfo `9eed7dc0387f29f24f6f746163d4d9613de0c680` |
| Session | none assigned, none invented; every build ran with `LAKE_NO_EMIT=1` |

## Codex tasks in this batch

| Task | Submitted head | Branch | Scopes | Registry state |
|---|---|---|---|---|
| `su2-polynomial-representation-2026-10-27` | `0350c5614ccb1576d91478b5dc0647094970de5a` | `codex/su2-polynomial-representation-2026-10-27` | `META/su2-polynomial-representation-2026-10-27`, `PhysProof/Algebra/LieGroup/SU2PolynomialRepresentation.lean` | submitted |
| `su2-polynomial-irreducibility-2026-10-27` | `3c8e92d23b1086ac40640cdba9a2beb16812dd49` | `codex/su2-polynomial-irreducibility-2026-10-27` | `META/su2-polynomial-irreducibility-2026-10-27`, `PhysProof/Algebra/LieGroup/SU2PolynomialIrreducibility.lean` | submitted |
| `su2-polynomial-unitarity-2026-10-27` | `2ee9992f22d56ad25c74cf3b80da4f5a2a9facf7` | `codex/su2-polynomial-unitarity-2026-10-27` | `META/su2-polynomial-unitarity-2026-10-27`, `PhysProof/Algebra/LieGroup/SU2PolynomialUnitarity.lean` | submitted |
| `su2-polynomial-tensor-intertwiners-2026-10-27` | `5b250bf99ec174b7f67a89da62ff8891fbca707d` | `codex/su2-polynomial-tensor-intertwiners-2026-10-27` | `META/su2-polynomial-tensor-intertwiners-2026-10-27`, `PhysProof/Algebra/LieGroup/SU2PolynomialTensorIntertwiners.lean` | submitted |
| `su2-polynomial-clebsch-gordan-2026-10-27` | `b4eeb89d03969d0ff0336bbeb76fdd5afb7b633f` | `codex/su2-polynomial-clebsch-gordan-2026-10-27` | `META/su2-polynomial-clebsch-gordan-2026-10-27`, `PhysProof/Algebra/LieGroup/SU2PolynomialClebschGordan.lean` | submitted |
| `su2-polynomial-unitary-clebsch-gordan-2026-10-27` | `d4cb795a585601d868be0a717bf5893d8746fb1f` | `codex/su2-polynomial-unitary-clebsch-gordan-2026-10-27` | `META/su2-polynomial-unitary-clebsch-gordan-2026-10-27`, `PhysProof/Algebra/LieGroup/SU2PolynomialUnitaryClebschGordan.lean` | submitted |

`tasks.json` has the full rows as read from `coordination.py status` at 2026-11-01T03:33:08Z.

## How to reproduce the candidate

```sh
git switch -c <integration-branch> 6e341a1436d059a9c86ec545f910422becbad5ae
git merge --no-ff d4cb795a585601d868be0a717bf5893d8746fb1f
git apply --index META/claude-codex-port-2026-11-01/su2/port.patch
git write-tree   # expect 26406f823dfaf0d18f08c392ebc20bd99c5466d0 when based on 6e341a1436d059a9c86ec545f910422becbad5ae
```

## What the patch changes

Each row is one repaired declaration or import, as reported by the porter and checked against the diff by an independent verifier.

| Module | Declaration | Edit | RC2 cause | Header touched |
|---|---|---|---|---|
| SU2PolynomialRepresentation | decode (def, data body toFun) | `toFun p k := coeff (exponent n k) p.val` -> `toFun p k := p.val.coeff (exponent n k)` | MvPolynomial is now `abbrev MvPolynomial σ R := AddMonoidAlgebra R (σ →₀ ℕ)` (Mathlib/Algebra/MvPolynomial/Basic.lean:80). The def `MvPolynomial.coeff m p` was removed with no alias, so `coeff` became an unknown identifier. Its replacement is the structure projection `AddMonoidAlgebra.coeff : R[M] → M →₀ R` (Mathlib/Algebra/MonoidAlgebra/Defs.lean:69), which takes the polynomial first. A pure name substitution cannot elaborate, so the argument order is swapped. The term is the same: coefficient of monomial m in p. | yes |
| SU2PolynomialRepresentation | action_apply | header `coeff (exponent n k) (substitute U.val (encode n v).val)` -> `(substitute U.val (encode n v).val).coeff (exponent n k)`; proof `rfl` unchanged | MvPolynomial.coeff removed; replaced by AddMonoidAlgebra.coeff projection with swapped argument order (Mathlib/Algebra/MvPolynomial/Basic.lean:80, Mathlib/Algebra/MonoidAlgebra/Defs.lean:69) | yes |
| SU2PolynomialRepresentation | action_apply_sum | header `v j * coeff (exponent n k) (substitute U.val (monomialVector n j).val)` -> `v j * (substitute U.val (monomialVector n j).val).coeff (exponent n k)`; proof unchanged | MvPolynomial.coeff removed (same as decode) | yes |
| SU2PolynomialRepresentation | continuous_coefficient | Header: `coeff d (substitute A p)` -> `(substitute A p).coeff d`. Proof, C case: `coeff d (C c : Poly)` -> `(C c : Poly).coeff d`. Add case: `simpa using` -> `simpa using!`. mul_X case: `coeff_add` -> `AddMonoidAlgebra.coeff_add, Finsupp.add_apply`. | MvPolynomial.coeff removed (same as decode). `MvPolynomial.coeff_add` is now protected and deprecated +typeChanged (Mathlib/Algebra/MvPolynomial/Basic.lean:536-537), so the bare `coeff_add` is unknown under `open MvPolynomial`. The replacement is the Finsupp-level `AddMonoidAlgebra.coeff_add` (Mathlib/Algebra/MonoidAlgebra/Defs.lean:198). `simpa ... using h` now closes at reducible transparency (Lean RC2 Lean/Elab/Tactic/Simpa.lean, documented in META/claude-e8-rc2-batch3-2026-10-30/README.md:92); the goal differs from `f + g` only up to Pi.add unfolding. | yes |
| SU2PolynomialRepresentation | substitute_homogeneous | `simpa [substitute, aeval_def] using p.property.eval₂ ...` -> `simpa [substitute, aeval_def] using! p.property.eval₂ ...` | simp now rewrites `aeval` to `bind₁` (aeval_eq_bind₁, Mathlib/Algebra/MvPolynomial/Monad.lean:100). eval₂ C f p and bind₁ f p are only default-transparency defeq, and RC2 simpa closes at reducible transparency (Lean/Elab/Tactic/Simpa.lean) | no |
| SU2PolynomialRepresentation | continuous_action | `apply continuous_finset_sum` -> `apply continuous_finsetSum` | lemma renamed to continuous_finsetSum (to_additive of continuous_finsetProd, Mathlib/Topology/Algebra/Monoid.lean:959) | no |
| SU2PolynomialRepresentation | action_one_degree | simp set `coeff_add` -> `AddMonoidAlgebra.coeff_add, Finsupp.add_apply` | MvPolynomial.coeff_add protected and deprecated +typeChanged (Mathlib/Algebra/MvPolynomial/Basic.lean:536); AddMonoidAlgebra.coeff_add (Mathlib/Algebra/MonoidAlgebra/Defs.lean:198) | no |
| SU2PolynomialRepresentation | triplet_quarterTurn | added `rw [tripletAction, action_two]` before the existing `ext k; fin_cases k <;> simp [...]` | simp unfolds pauliJ to a Subtype.mk whose type is not reducibly `SpecialUnitaryGroup 2`, a plain def at PhysProof/Algebra/LieGroup/MatrixLieGroup.lean:344. RC2 simp then refuses to instantiate action_two's `U : SU2` (unused-simp-arg warning, unsolved goals). Rewriting first avoids this. | no |
| SU2PolynomialUnitarity | coeff_pair | header `coeff d (coeff e (pair p q)) = coeff d p * coeff e q` -> `((pair p q).coeff e).coeff d = p.coeff d * q.coeff e`; proof unchanged | MvPolynomial.coeff removed; AddMonoidAlgebra.coeff projection with swapped argument order (Mathlib/Algebra/MvPolynomial/Basic.lean:80, Mathlib/Algebra/MonoidAlgebra/Defs.lean:69) | yes |
| SU2PolynomialUnitarity | coeff_bar | header `coeff d (bar p) = starRingEnd ℂ (coeff d p)` -> `(bar p).coeff d = starRingEnd ℂ (p.coeff d)`; proof unchanged; @[simp] kept | MvPolynomial.coeff removed (as above) | yes |
| SU2PolynomialUnitarity | coeff_weighted_pair | header `coeff d (coeff e (C (C a) * pair p q)) = a * coeff d p * coeff e q` -> `((C (C a) * pair p q).coeff e).coeff d = a * p.coeff d * q.coeff e`; proof unchanged | MvPolynomial.coeff removed (as above) | yes |
| SU2PolynomialUnitarity | rawMatrix (def, data body) | `fun i k => coeff (exponent n i) (substitute U.val (monomialVector n k).val)` -> `fun i k => (substitute U.val (monomialVector n k).val).coeff (exponent n i)` | MvPolynomial.coeff removed (as above) | yes |
| SU2PolynomialUnitarity | weighted_gram | proof: congrArg lambda `coeff (exponent n i) (coeff (exponent n j) p)` -> `(p.coeff (exponent n j)).coeff (exponent n i)` | MvPolynomial.coeff removed (as above) | no |
| SU2PolynomialUnitarity | continuous_euclideanAction | `continuous_finset_sum` -> `continuous_finsetSum` | rename (Mathlib/Topology/Algebra/Monoid.lean:959) | no |
| SU2PolynomialUnitarity | continuous_normalizedAction | `continuous_finset_sum` -> `continuous_finsetSum` | rename (Mathlib/Topology/Algebra/Monoid.lean:959) | no |
| SU2PolynomialUnitarity | degree_two_control | removed the trailing `rfl` after each of the two `fin_cases k <;> norm_num [...]` blocks (hn, hd) | RC2 norm_num/simp set now closes every case, so the extra `rfl` errored with 'No goals to be solved' | no |
| SU2PolynomialUnitarity | raw_mixer_control | added `rw [action_two]` before `ext k` | After mixer/pythagoreanSU2 unfold to a Subtype.mk, RC2 simp cannot instantiate action_two's `U : SU2`, because SpecialUnitaryGroup is a non-reducible def (MatrixLieGroup.lean:344). Same cause as triplet_quarterTurn. | no |
| SU2PolynomialTensorIntertwiners | biHomogeneous (def, Submodule carrier) | `∀ e, (coeff e p).IsHomogeneous n` -> `∀ e, (p.coeff e).IsHomogeneous n`; zero/add/smul proofs unchanged | MvPolynomial.coeff removed; AddMonoidAlgebra.coeff projection with swapped argument order (Mathlib/Algebra/MvPolynomial/Basic.lean:80, Mathlib/Algebra/MonoidAlgebra/Defs.lean:69) | yes |
| SU2PolynomialTensorIntertwiners | pair_mem | proof `have he : coeff e (pair p.val q.val) = C (coeff e q.val) * p.val` -> `(pair p.val q.val).coeff e = C (q.val.coeff e) * p.val` | MvPolynomial.coeff removed (as above) | no |
| SU2PolynomialTensorIntertwiners | biDecode (def, data body toFun) | `toFun p j i := coeff (exponent n i) (coeff (exponent m j) p.val)` -> `toFun p j i := (p.val.coeff (exponent m j)).coeff (exponent n i)` | MvPolynomial.coeff removed (as above) | yes |
| SU2PolynomialTensorIntertwiners | biEncode_coe | `simp [biEncode, biMonomial]` -> `simp only [biEncode, biMonomial, LinearMap.coe_mk, AddHom.coe_mk, Submodule.coe_sum, Submodule.coe_smul]` | Full simp hit a deterministic whnf timeout at 500000 heartbeats under RC2 Mathlib. The targeted simp only closes the goal. No heartbeat option was added. | no |
| SU2PolynomialTensorIntertwiners | weightedSeries_mul | `Finset.mem_antidiagonal.mp hij` -> `Finset.HasAntidiagonal.mem_antidiagonal.mp hij` (2 places) | The name `Finset.mem_antidiagonal` now resolves to the renamed former `mem_addAntidiagonal` (Mathlib/Data/Finset/MulAntidiagonal.lean:112), which shadows the export of `HasAntidiagonal.mem_antidiagonal` (Mathlib/Algebra/Order/Antidiag/Prod.lean:67-69) | no |
| SU2PolynomialTensorIntertwiners | rawPolynomialMap_mem | `simpa only [h1,h2] using h` -> `simpa only [h1,h2] using! h` | RC2 simpa closes at reducible transparency; `rawPolynomialMap n m r v` unfolds to `delta^r * polarization ...` only at default transparency (Lean/Elab/Tactic/Simpa.lean) | no |
| SU2PolynomialTensorIntertwiners | injection_injective | The term-mode body `:= (e.symm.injective).comp (...)` became `:= by have h := <same term>; exact h` | The term elaborated against `Function.Injective (injection ...)` timed out at whnf (500000 heartbeats) while unifying the composition with the LinearMap coercion. Elaborating the term alone and then calling `exact` checks the defeq directly. | no |
| SU2PolynomialTensorIntertwiners | highestProjection_coeff | Header: `coeff e (highestProjection p.val) = coeff (exponent n 0) (coeff e p.val)` -> `(highestProjection p.val).coeff e = (p.val.coeff e).coeff (exponent n 0)`. Proof: `⟨coeff e p.val, _⟩` -> `⟨p.val.coeff e, _⟩`. | MvPolynomial.coeff removed (as above) | yes |
| SU2PolynomialTensorIntertwiners | highest_image_coefficient | Header: `coeff (exponent n 0) (coeff (exponent m ⟨r, by omega⟩) (rawPolynomialMap ...))` -> `((rawPolynomialMap ...).coeff (exponent m ⟨r, by omega⟩)).coeff (exponent n 0)` (line breaks reflowed). Proof: `congrArg (coeff (exponent m ⟨r, by omega⟩))` -> `congrArg (fun p : Poly => p.coeff (exponent m ⟨r, by omega⟩))`. | MvPolynomial.coeff removed (as above) | yes |
| SU2PolynomialTensorIntertwiners | entries_rawInjection | header `coeff (exponent n i) (coeff (exponent m j) (rawPolynomialMap n m r v))` -> `((rawPolynomialMap n m r v).coeff (exponent m j)).coeff (exponent n i)`; proof unchanged | MvPolynomial.coeff removed (as above) | yes |
| SU2PolynomialTensorIntertwiners | entries_injection | Header: `coeff (exponent n i) (coeff (exponent m j) (rawPolynomialMap n m r (normalization _ v)))` -> `((rawPolynomialMap n m r (normalization _ v)).coeff (exponent m j)).coeff (exponent n i)`. Proof: `simpa [mul_comm] using h.symm` -> `using! h.symm`. | MvPolynomial.coeff removed (as above). RC2 simpa reducible close: `injection` is unfolded in h but not in the goal (Lean/Elab/Tactic/Simpa.lean). | yes |
| SU2PolynomialTensorIntertwiners | entries_injection_basis | header `coeff (exponent n i) (coeff (exponent m j) (delta^r * polarization (m-r) (monomialVector _ k).val))` -> `((delta^r * polarization (m-r) (monomialVector _ k).val).coeff (exponent m j)).coeff (exponent n i)`; proof unchanged | MvPolynomial.coeff removed (as above) | yes |
| SU2PolynomialTensorIntertwiners | raw_zero_right | `rw [tensorCoordinates_rawInjection, ...]` -> `rw [tensorCoordinates_rawInjection n 0 0 (Nat.zero_le _) (Nat.zero_le _) v, ...]` | RC2 rw/simp reject a pattern instantiation that is not type-correct at implicit transparency (Lean/Meta/Check.lean:360 note): `v : Vec n` against `Vec (degree n 0 0)`. With explicit arguments the elaborator accepts it by default-transparency defeq. | no |
| SU2PolynomialTensorIntertwiners | singlet_entries | Added `simp only [monomialVector_coe] at h` after `have h`. The final `simpa [...] using h` -> `using! h`. | After simp reduces `degree 1 1 1`, monomialVector_coe no longer instantiates: the Fin literal's type is not reducibly `Fin (0+1)`. Rewriting first avoids this. The simplified h then matches the goal only up to `Vec 0` vs `Vec (degree 1 1 1)`, which needs the default-transparency close of `using!`. | no |
| SU2PolynomialTensorIntertwiners | triplet_entries | Added `rw [monomialVector_coe (degree 1 1 0) k] at h` after `have h`. norm_num set `coeff_add` -> `AddMonoidAlgebra.coeff_add, Finsupp.add_apply`. | Here `k : Fin 3` sits where `Fin (degree 1 1 0 + 1)` is expected. RC2 simp will not instantiate monomialVector_coe, since the instantiation is not type-correct at implicit transparency (Lean/Meta/Check.lean:360); rw with explicit arguments works. MvPolynomial.coeff_add is protected and deprecated (Basic.lean:536). | no |
| SU2PolynomialTensorIntertwiners | zero_right | `rw [injection_apply]` -> `rw [injection_apply n 0 0 (Nat.zero_le _) (Nat.zero_le _) v]`; `raw_zero_right` -> `raw_zero_right n (normalization (degree n 0 0) v)` | rw instantiation not type-correct at implicit transparency (Vec n vs Vec (degree n 0 0)); Lean/Meta/Check.lean:360 | no |
| SU2PolynomialClebschGordan | sumMap_injective | `iSupIndep_iff_finset_sum_eq_zero_imp_eq_zero` -> `iSupIndep_iff_finsetSum_eq_zero_imp_eq_zero`; `simpa using h r _` -> `simpa using! h r _` | Lemma renamed (Mathlib/LinearAlgebra/DFinsupp.lean:581). The second change is RC2 simpa reducible close: componentModuleMap/asModule vs componentInjection/Target are only default-transparency defeq. | no |
| SU2PolynomialClebschGordan | component_dimension_sum | Both zero cases: `simp [Component, componentDegree, degree]` -> `change (∑ r : Fin (min 0 m + 1), (0 + m - 2 * (r : ℕ) + 1)) = _; rw [Nat.zero_min]; simp`. The succ/zero case uses the analogue with `Nat.min_zero`. | RC2 simp no longer collapses `min 0 m` in the dependent binder type `Fin (min 0 m + 1)` of the sum and leaves `∑ x, (m - 2*x + 1) = m + 1`. rw rewrites the type occurrence. | no |
| SU2PolynomialClebschGordan | right_scalar_control, fundamental_singlet, fundamental_triplet, zero_product_nonzero, fundamental_singlet_norm, fundamental_triplet_norm | `rw [sumMap_lof]` -> `rw [sumMap_lof n m r v]` with explicit arguments in each proof. The arguments are `n 0 0 v`, `1 1 1 (basisVector 0 0)`, `1 1 0 (basisVector 2 k)`, `0 0 0 (basisVector 0 0)`, `1 1 1 (basisVector 0 0)` and `1 1 0 (basisVector 2 0)`. | rw pattern instantiation not type-correct at implicit transparency (e.g. `Vec 0` vs `Vec (componentDegree 1 1 1)`), Lean/Meta/Check.lean:360 | no |
| SU2PolynomialUnitaryClebschGordan | coordinateInjection_equivariant | `rw [injection_equivariant]` -> `rw [injection_equivariant n m r (component_le_left n m r) (component_le_right n m r) U v]` | rw instantiation not type-correct at implicit transparency (Vec (componentDegree n m r) vs Vec (degree n m r)), Lean/Meta/Check.lean:360 | no |
| SU2PolynomialUnitaryClebschGordan | componentMatrix_adjoint_equivariant | removed `dsimp only at he` | RC2 already beta-reduces the type of `congrArg (fun A => ...) h`, so dsimp errored with 'made no progress' | no |
| SU2PolynomialUnitaryClebschGordan | selfGram_scalar | `simpa [...] using he.symm` -> `using! he.symm` | RC2 simpa reducible close: crossIntertwiner application vs crossGram.mulVec are only default-transparency defeq (Lean/Elab/Tactic/Simpa.lean) | no |
| SU2PolynomialUnitaryClebschGordan | componentGramScalar_pos | `simpa only [map_zero] using he` -> `using! he` | RC2 simpa reducible close: `WithLp.ofLp (toLp ...)` vs `productCoordinates` are only default-transparency defeq | no |
| SU2PolynomialUnitaryClebschGordan | zero_degree_coeff | `simp [right_scalar_coeff]` -> `exact (right_scalar_coeff 0 0 0).trans (by simp)` | RC2 simp cannot instantiate right_scalar_coeff: the goal's `0 : Fin (componentDegree 0 0 0 + 1)` is not reducibly `Fin (0 + 1)`. `exact` checks at default transparency. | no |
| SU2PolynomialUnitaryClebschGordan | raw_triplet_not_isometric | removed `dsimp only at he` | congrArg with a lambda is already beta-reduced in RC2; dsimp 'made no progress' | no |

Forced header and data-body rewrites (all reported by the porter, confirmed by the verifier): 11 theorem headers and 4 data bodies change `coeff A B` to `B.coeff A`. RC2 Mathlib reimplements `MvPolynomial` coefficients through `AddMonoidAlgebra.coeff p : M →₀ R`, polynomial first (Mathlib/Algebra/MvPolynomial/Basic.lean:99-538; for example `@[deprecated coeff_add +typeChanged (since := "2026-07-06")]` at :536), so the 4.30 argument order no longer typechecks: the RC2 compile of Codex's original has sorry types at exactly these headers. The rewrite applies the same coefficient function to the same arguments. `manual-review.json` lists every affected declaration with its 4.30 and RC2 pretty-printed types side by side; they differ only in the application form `MvPolynomial.coeff d p` versus `p.coeff d`.

## Validation

- **Build.** `LAKE_NO_EMIT=1 bash scripts/lake-build.sh PhysProof PhysProof.Algebra.LieGroup.SU2PolynomialClebschGordan PhysProof.Algebra.LieGroup.SU2PolynomialIrreducibility PhysProof.Algebra.LieGroup.SU2PolynomialRepresentation PhysProof.Algebra.LieGroup.SU2PolynomialTensorIntertwiners PhysProof.Algebra.LieGroup.SU2PolynomialUnitarity PhysProof.Algebra.LieGroup.SU2PolynomialUnitaryClebschGordan` exited 0 after 76.0 s: Build completed successfully (20419 jobs). Error lines: 0. Log: `build.log.gz`, receipt: `build-receipt.json`. The default target `PhysProof` is named so that every root consumer of a modified main file is rebuilt; the batch modules are named because the root does not import them.
- **Honesty detectors** (`detector-diff.json`, run with `--root` on exported trees of the base and the candidate; keys exclude line numbers):

| Detector | Base | Candidate | Added | Removed |
|---|---|---|---|---|
| conditional-form | 28 | 28 | 0 | 0 |
| unused-hyp | 479 | 483 | 4 | 0 |
| axiom-discharge | 56 | 56 | 0 | 0 |
| exfalso | 1 | 1 | 0 | 0 |
  - added `unused-hyp`: `component_choose_pos` (PhysProof/Algebra/LieGroup/SU2PolynomialTensorIntertwiners.lean:415, low)
  - added `unused-hyp`: `encode_cast` (PhysProof/Algebra/LieGroup/SU2PolynomialTensorIntertwiners.lean:617, high)
  - added `unused-hyp`: `highestProjection_image` (PhysProof/Algebra/LieGroup/SU2PolynomialTensorIntertwiners.lean:504, low)
  - added `unused-hyp`: `rawPolynomialMap_mem` (PhysProof/Algebra/LieGroup/SU2PolynomialTensorIntertwiners.lean:327, low)

  All 4 added finding(s) are in files this batch adds, and every one is already reported by the same detectors on Codex's unported source (`5bbe7080f` against main): they belong to Codex's submitted content, and the port adds none. They are low-confidence unused-hypothesis hits unless marked high.

- **Statement preservation** (`preservation-receipt.json`, `tools/preserve-port.py`). The ported, Lake-built declarations are compared with (a) Codex's original source compiled on the same RC2 toolchain by the probe frontend `tools/ForceFrontend.lean.txt` (structural type hashes, and data-value hashes with proof subterms erased), (b) Codex's own Lean 4.30 build in Codex's task worktree (pretty-printed types), and (c) source text: declaration headers, `assert_pure_kernel`/`assert_no_sorry` lines byte-identical, `#print axioms` set, and no added sorry/admit/native_decide/axiom/opaque/implemented_by/maxHeartbeats tokens.

| Module | Decls (ported/RC2-orig/4.30) | Type hash changed | Data changed beyond proofs | pp type differs vs 4.30 | Headers identical | Guards identical | Preserved |
|---|---|---|---|---|---|---|---|
| SU2PolynomialClebschGordan | 49/49/49 | 0 | 0 | 0 | yes | yes | yes |
| SU2PolynomialIrreducibility | 40/40/40 | 0 | 0 | 0 | yes | yes | yes |
| SU2PolynomialRepresentation | 95/94/95 | 2 | 1 | 3 | no (forced, see above) | yes | yes, after manual review (`manual-review.json`) |
| SU2PolynomialTensorIntertwiners | 106/104/106 | 4 | 2 | 5 | no (forced, see above) | yes | yes, after manual review (`manual-review.json`) |
| SU2PolynomialUnitarity | 64/63/64 | 2 | 1 | 3 | no (forced, see above) | yes | yes, after manual review (`manual-review.json`) |
| SU2PolynomialUnitaryClebschGordan | 81/81/81 | 0 | 0 | 0 | yes | yes | yes |

SU2PolynomialRepresentation, SU2PolynomialTensorIntertwiners and SU2PolynomialUnitarity are marked for manual review for the reason above; after review, statements preserved. The other three modules pass mechanically.

## Review of Codex's originals

An independent audit agent compared each task's report, outcome and boundary files with the Lean it submitted (rev 5bbe7080f), looking for dropped content, vacuity, conditional form and degenerate controls. Findings for this batch (`review-findings.json`):

- **minor** (SU2PolynomialTensorIntertwiners.lean): A control the reviewed proposal required in this leaf was dropped without being reported: the general r=0 identification of symmetric polarization 'with the coefficient definition, not merely its dimension'. The promised link of the n=m=1 images to the existing SU2PolynomialRepresentation singlet and triplet inclusion is also not proved in this leaf.
- **minor** (SU2PolynomialUnitarity.lean): The report says 'Every weight is positive' and the proposal promised to 'Prove every s(n,k)>0', but no theorem states positivity of scale. Only scale_ne_zero, scale_sq and star_scale are proved; positivity holds only because of how scale is defined.
- **minor** (SU2PolynomialUnitarity.lean): normalized_norm_positive_control is just an instance of the theorem it is meant to control. It rewrites with euclideanAction_inner and never computes the normalized image, so it cannot fail independently of that theorem.
- **minor** (SU2PolynomialUnitaryClebschGordan.lean): For the left scalar factor (n=0), the proposal's control that both scalar-factor maps 'give the exact standard scalar-unit tensor inclusions' is proved only as a Gram norm. The coefficient identity is proved only for the right factor, and the report does not mention the asymmetry.
- **minor** (SU2PolynomialUnitaryClebschGordan.lean): Two short names now mean different things in different namespaces. `coupledAction` is defined in both SU2PolynomialRepresentation (singlet-first, 4-dim) and SU2PolynomialUnitaryClebschGordan (degree-first block action). `SU2` in SU2PolynomialRepresentation (PhysProof's subtype SpecialUnitaryGroup 2) also clashes with `SU2` in PhysProof.SpecialUnitaryQuaternionAction (Mathlib's Matrix.specialUnitaryGroup). No meaning changes today, but any downstream file opening both namespaces gets an ambiguous identifier.

## Review of the port

An adversarial verifier re-read every hunk of the diff, re-checked the build logs and re-elaborated the edited leaf files. Findings:

- **minor**: The edits are not all proof-only. 11 theorem headers were rewritten from `coeff A B` to `(B).coeff A`. The change is forced by Mathlib, the porter disclosed it (header_touched=true), and I found no change in meaning. Under honesty rule 2 the integrator still has to sign it off.
- **minor**: Four definition bodies (data) changed in the same way, from `coeff A B` to `(B).coeff A`. The porter disclosed this. Each body still denotes the same function or set.
- **minor**: The edit to raw_zero_right, which adds explicit rw arguments, makes the line 101 characters long. That triggers a new longLine linter warning. The edits table does not mention it.
- **minor**: The added `rw [tripletAction, action_two]` makes the arguments `tripletAction` and `action_two` in the following simp redundant. This produces two new unusedSimpArgs warnings, which the porter did not clean up or report.

## For the integrator

- Wire the batch's new leaf modules into the root import list `PhysProof.lean` (integrator-owned) so that the default build and root-keyed census and environment scans see them. No module imports the six SU2Polynomial leaves.
- None of this batch's new modules is imported by `PhysProof.lean`, so the default build does not compile them unless they are wired into the root import list (integrator-owned).
- The integrator closes the Codex tasks above with `integrate` once their heads are ancestors of main, and this port task likewise.

## Limits

- The preservation comparison against RC2 is exact only for declarations that elaborated in the original source on RC2; where the original failed to elaborate (the reason for the port), the comparison falls back to the 4.30 pretty-printed type and the header text. These cases are listed per module in `preservation-receipt.json`.
- A successful build is local evidence for this candidate tree, not an exact-commit verification receipt for main (docs/REPRODUCIBILITY.md).
