# s919 axiom sweep -- group qd-pregeo

Probes compiled with `bash META/s919-scope/axiom-sweep/probe.sh <file>` from the repo root.

## 1. strong_qd_implies_approx_sbs -- CONSISTENT_BY_CONSTRUCTION

`PhysProof/Foundations/QuantumDarwinism/SpectrumBroadcast.lean:513`
`axiom strong_qd_implies_approx_sbs : StrongQDImpliesApproxSBS` where
`opaque StrongQDImpliesApproxSBS : Prop` (line 489). No parameters, no binders.

- Probe: `META/s919-scope/axiom-sweep/qd-pregeo/OpaquePropAxioms.lean` (compiles, rc 0).
- Kernel ConstantInfo of the Prop: `opaqueInfo`, type `Prop`, value `default`,
  levelParams `[]`, not unsafe; `(default : Prop) = True := rfl` checks.
- `exact trivial` / `exact True.intro` FAIL on the goal (opaque not unfolded), so the
  axiom is not provable without itself.
- Model: interpret the fresh Prop constant as `True` (its own kernel value). An axiom
  whose type is a fresh opaque Prop is conservative over the rest of the theory.
- `#print axioms strong_qd_implies_approx_sbs` = `[strong_qd_implies_approx_sbs]`.
- Content: none. The statement does not mention a state, fragments, discord, epsilon,
  delta or SBS; the Le & Olaya-Castro (2019) claim lives only in the docstring.
  Carriers: no Lean declaration consumes `StrongQDImpliesApproxSBS` (grep: only
  comments in SpectrumBroadcast.lean:508 and an `assert_no_sorry` guard at file end).
  Retirement cost: delete axiom + opaque + guard line (L0), or replace with the real
  statement once indexed tensor products / trace distance exist.

## 2. order_plus_number_eq_geometry -- CONSISTENT_BY_CONSTRUCTION

`PhysProof/Foundations/Pregeometry/CausalSet.lean:314`
`axiom order_plus_number_eq_geometry : CausalSetDeterminesGeometry`,
`opaque CausalSetDeterminesGeometry : Prop` (line 302).

- Same probe, same findings: opaqueInfo, value `default` (= `True`), not unfoldable,
  closure `[order_plus_number_eq_geometry]`.
- Content: none -- no causal set, no spacetime, no metric in the type (Malament 1977 is
  docstring only). No consumers in the tree. Retirement cost L0 (delete) or the
  Lorentzian-geometry build (Malament's theorem; thousands of LOC) to state it for real.

## 3. bekenstein_constrains_causet_size -- CONSISTENT_BY_CONSTRUCTION

`PhysProof/Foundations/Pregeometry/CausalSet.lean:350`
`axiom bekenstein_constrains_causet_size : BekensteinConstrainsCausetSize`,
`opaque BekensteinConstrainsCausetSize : Prop` (line 333).

- Same probe, same findings. Content: none. Note the docstring's intended concrete
  statement `(Fintype.card C : ℝ) ≤ Real.exp (2 * Real.pi * R * E)` would be FALSE if
  ever stated over an arbitrary finite causal set with free R, E (take R = 0 or E small,
  card C = 2): exp(0) = 1 < 2. Any future unfolding must tie C to (R, E) by an embedding
  with a density/discreteness-scale hypothesis -- record this before un-opaquing.
  No consumers (comment-only mentions in CausalRecords.lean:46, ObjectivityBound.lean:363).

## 4. strongSubadditivity_axiom -- PROVABLE_AS_STATED (genuine, not degenerate)

`PhysProof/Foundations/QuantumDarwinism/DensityOperator.lean:1174`

Statement verification (probe `SSAStatement.lean`, compiles rc 0):
- verbatim copy `example : ∀ {H_A H_B H_C ...} (t : TripartiteEntropy ...), S(ABC)+S(B) ≤ S(AB)+S(BC) := @strongSubadditivity_axiom` checks.
- inner product on `H_A ⊗[ℂ] H_B` is Mathlib's `TensorProduct.instInnerProductSpace`
  (`#synth`, and `rfl` against it); `inner_tmul` holds.
- `DensityOperator` = linear op + hermitian + `0 ≤ Re⟪ψ,ρψ⟫` + `trace = 1`, so eigenvalues
  are in [0,1] (`IsPositive.nonneg_eigenvalues`, kernel three). No degenerate model enters.
- `vonNeumannEntropy` = Σ negMulLog(eigenvalues of `IsSymmetric.eigenvalues`), natural log,
  0 log 0 = 0. Standard.
- `TripartiteEntropy`: `ρ_AB = ρ_ABC.traceRight` (trace out C), `ρ_B = ρ_AB.traceLeft`
  (trace out A), `ρ_BC_eq` pins ρ_BC's matrix elements on pure tensors to the A-marginal
  of ρ_ABC (repair of 2026-08-06). Pure tensors span, both sides sesquilinear -> exact.
- Structure is inhabited (`tripartiteEntropy_nonempty`, kernel three) -> not vacuous.
- So the axiom IS the Lieb-Ruskai (1973) inequality. True.
- Matrix SSA `Sᵥₙ_strong_subadditivity` (Lean-QuantumInfo): `#print axioms` = kernel three.

PROOF (probe `META/s919-scope/axiom-sweep/qd-pregeo/SSABridge.lean`, 181 lines incl.
comments, compiles rc 0 in ~4 s):
- `toMState b ρ` = matrix of `ρ.op` in an orthonormal basis `b`, as a Lean-QuantumInfo
  `MState` (PSD via `LinearMap.posSemidef_toMatrix_iff`, trace via
  `LinearMap.trace_eq_matrix_trace`). Generalises `densityOperator_equiv_MState`
  (QuantumInfoBridge.lean, EuclideanSpace-only) to any finite-dimensional H.
- entropy bridge `vonNeumannEntropy_eq_Sᵥₙ`: both sides equal Σ negMulLog(re z) over the
  charpoly roots (`IsSymmetric.roots_charpoly_eq_eigenvalues`,
  `Matrix.IsHermitian.roots_charpoly_eq_eigenvalues`), and
  `LinearMap.charpoly_toMatrix` identifies the charpolys. No unitary-invariance
  infrastructure needed (the s204 docstring's "~500 lines" estimate was high).
- marginals: matrix entries in `(bA ⊗ bB) ⊗ bC` (std bases) are inner products
  (`toMatrix_onb_apply`); `inner_partialTraceRight_general`,
  `inner_partialTraceLeft_general` (already in DensityOperator.lean) and the
  `ρ_BC_eq` field give exactly `Matrix.traceRight`, `Matrix.traceLeft`, and the
  re-associated `traceLeft`. QuantumInfo's `MState.assoc'_assoc` (rfl),
  `MState.traceLeft_right_assoc`, `Sᵥₙ_of_assoc_eq` handle the re-bracketing.
- apply `Sᵥₙ_strong_subadditivity X.assoc` (kernel-pure).
- Exact-statement checks: `example : type_of% @strongSubadditivity_axiom :=
  @strongSubadditivity_proved` and universe-explicit
  `theorem strongSubadditivity_axiom_type_check.{u,v,w} : type_of% @strongSubadditivity_axiom.{u,v,w}`.
- `#print axioms S919SSA.strongSubadditivity_proved` =
  `[propext, Classical.choice, Quot.sound]` (also `_type_check`, `_provable`,
  `vonNeumannEntropy_eq_Sᵥₙ`, `toMState_BC`). No project axiom, no sorry, no native_decide.
- Retirement: paste the ~110 lines of lemmas into DensityOperator.lean (which already
  imports `QuantumInfo.Finite.Entropy.SSA`) above the axiom, turn `strongSubadditivity`
  into the proof, delete the axiom. Carriers (declaring-module census):
  `strongSubadditivity` only; downstream modules already route around it.
  Cost: L1, ~110-150 LOC.

## Extra findings

- `subadditivity_from_strongSubadditivity` (DensityOperator.lean:1076): name and docstring
  say "SSA implies subadditivity S(AB) ≤ S(A) + S(B) (apply SSA with C trivial)", but the
  theorem takes SSA as hypothesis `hSSA` and concludes `S(ABC) ≤ S(AB) + S(BC) - S(B)` --
  the hypothesis rearranged by `linarith`. It never mentions S(A) and never sets C trivial.
  Conditional-form/specification, mislabelled. Once SSA is a theorem, `hSSA` can be
  discharged, but the conclusion would still not be subadditivity.
- The s204 axiom docstring's cost estimate ("~500 lines of representation-theory
  infrastructure: unitary invariance of vonNeumannEntropy, functoriality under
  LinearIsometryEquiv") was too high: the charpoly route needs no unitary invariance;
  the whole bridge is ~110 lines over Mathlib + the repo's own
  `inner_partialTrace*_general` lemmas.
- The three opaque-Prop axioms are inert: no declaration consumes their Props, so they
  carry no inferential weight; they are bookkeeping markers, not mathematics. Their
  presence in the axiom count overstates the axiomatic load (and the docstrings' claim of
  "Mathlib-debt" contradicts the in-house charter).
