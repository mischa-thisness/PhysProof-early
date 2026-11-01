# Proposed finite-vector approximation of arbitrary actual local operators

Exact proposed predecessor: 157081aa296fa19d3d654db3c9cf0a337a7c08fa, reviewed/signed/pushed/registry-submitted. This is a read-only design proposal; no successor claim or source edits have occurred.

Proposed task: free-scalar-norm-controlled-approximation-2026-10-27. Proposed exact additive paths:

- PhysProof/Analysis/CStarAlgebra/FourExponentialDecomposition.lean
- PhysProof/Analysis/CStarAlgebra/StrongExponentialApproximation.lean
- PhysProof/Physics/QFT/FreeField/FreeScalarNormControlledApproximation.lean
- META/free-scalar-norm-controlled-approximation-2026-10-27

The new generic directory is a routine organizational choice for C-star analysis; it creates no backwards physics import. Same unassigned/private/noemit/CPU22-23 worker rules, fresh claimed isolated dependency worktree after authorization.

## Exact mathematical targets

Generic decomposition, for every unital complex C-star algebra A and x:A:

```
exists_four_exponentials (x : A) :
  ∃ c : Fin 4 → ℂ, ∃ h : Fin 4 → selfAdjoint A,
    x = ∑ i, c i • (selfAdjoint.expUnitary (h i) : A) ∧
    ∀ i, ‖c i‖ ≤ ‖x‖
```

This is stronger than invoking four arbitrary unitaries: each unitary must be an actual exponential in the same algebra. For x≠0, normalize Re x and Im x by 2*norm x, giving norm≤1/2. The actual unitary h+i sqrt(1-h²) has real part h and satisfies norm(u-1)²≤2*(1+norm h)≤3<4 by the C-star identity. Its spectrum therefore avoids -1, so the existing argSelfAdjoint/exponential identity applies. The inverse unitaries are exponentials of negative selfadjoints. The four coefficients have norm norm x. Handle x=0 separately. This earns factor4, not the earlier unproved factor2.

Generic bounded-operator exponential continuity on a uniformly bounded strong family:

```
tendsto_exp_apply_of_uniform_bound
  (T : α → H →L[ℂ] H) (T0 : H →L[ℂ] H)
  (hT : ∀ v, Tendsto (fun a => T a v) l (𝓝 (T0 v)))
  (C : ℝ) (hC : 0 ≤ C) (hbound : ∀ a, ‖T a‖ ≤ C) :
  ∀ v, Tendsto (fun a => (NormedSpace.exp (T a)) v) l
    (𝓝 ((NormedSpace.exp T0) v))
```

Earn continuity of multiplication on uniformly bounded strong families and each power by induction. Use the summable majorant C^k/k!*norm v and the existing Tannery theorem, then identify the vector sum with the actual Banach-algebra exponential. No strong convergence without a uniform bound is used. A corresponding star statement follows from star-strong convergence and star(exp T)=exp(star T). The finite-vector application needs no global separability or common sequence for arbitrary local operators.

Actual unrestricted-region target, with Op = ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm and L(O)=FreeScalarLocalAlgebras.algebra m hm O:

```
exists_bounded_strongStar_approximation
  (m : ℝ) (hm : 0 < m) (O : Set PauliJordan.Position)
  (A : Op) (hA : A ∈ L(O)) (F : Finset (ScalarFockSpace m hm))
  (ε : ℝ) (hε : 0 < ε) :
  ∃ V : Set PauliJordan.Position, Bornology.IsBounded V ∧ V ⊆ O ∧
    ∃ B : Op, B ∈ L(V) ∧ ‖B‖ ≤ 4 * ‖A‖ ∧
      ∀ ψ ∈ F, ‖(B-A) ψ‖ < ε ∧ ‖(star B-star A) ψ‖ < ε
```

This directly quantifies over every actual norm-closed local algebra element. It neither assumes the approximation conclusion nor substitutes algebraic words for A. Boundedness and norm control are conclusions. Empty O/F and zero A are explicitly handled. A physical Minkowski-region version can use the existing WithLp conversion and bound link if compact enough; the core actual algebra already uses PauliJordan.Position and is exactly the public net's source.

## Constructive physical proof

1. Use StarAlgebra.adjoin_induction on actual Segal generators. Every fixed algebraic star polynomial P has cutoff approximants P_n in O intersect closedBall(0,2(n+1)), strong/star convergence, and a finite uniform norm bound K_P derived by sums/products of the generator norm-one bounds. The intermediate bound may depend on P; it is not passed off as norm(P).
2. For selfadjoint P, symmetrize the cutoff family. Uniform K_P and strong-star convergence imply strong/star convergence of actual exp(i P_n), which are unitary and belong to the bounded-region algebra. The final unitary norms are one regardless of K_P.
3. For arbitrary selfadjoint H in the norm-closed algebra, choose an algebraic P close in norm and symmetrize it. Norm continuity of the actual exponential bounds the first error on the finite set F; then choose a common cutoff index for the finite set using strong convergence. This earns unitary finite-vector approximation for every exponential of a selfadjoint local operator. It does not claim a common sequence for all Fock vectors.
4. Apply the same-algebra four-exponential decomposition to A, approximate the four exponentials to a suitable ε/(4*(norm A+1)) accuracy on F, and combine the four bounded regions by finite union. The triangle inequality earns norm B≤4 norm A and both finite-vector errors. No Kaplansky density theorem is assumed.

Primary pinned APIs inspected: Mathlib Analysis/CStarAlgebra/Unitary/Span.lean (actual unitarySelfAddISMul and realPart identity), Unitary/Connected.lean:94,184 (spectral exclusion and expUnitary_argSelfAdjoint), CStarAlgebra/Exponential.lean (actual expUnitary and norm continuity), CStarAlgebra/Basic.lean (C-star identity and unitary norm), Algebra/Star/Subalgebra.lean:516 (adjoin_induction), Analysis/Normed/Group/Tannery.lean:40 (arbitrary-filter dominated series limit), and Normed/Algebra/Exponential.lean (actual exponential series). Repository/mathlib searches found no ready Kaplansky density result. Existing proof inputs are the actual compact-smearing package, not an unconstructed operator topology axiom.

## Controls and limits

Zero A has B=0; identity and actual compact local unitaries can be approximated exactly in bounded regions. The existing nonzero compact-mode control gives an A and ψ with positive motion; choose ε below that displacement so every successful approximant cannot collapse to identity on ψ. A generic scalar/matrix control checks the four-exponential normalization, and a warning/example should show why the uniform-bound premise in multiplying strong families cannot simply be dropped if a bounded formal control is feasible.

Factor4 is part of the proposed proof obligation. A conditional transfer of a genuinely uniform bounded-region covariance estimate to arbitrary regions with factor16 can follow this endpoint using finite-vector approximants chosen only for the needed vacuum vectors; it is not assumed or currently proved. This proposal does not claim the missing geometry-independent bounded-region estimate. The original HK signature, one C before all region/operator/d variables, and generic OS pause remain unchanged. No original axiom/interface migration is proposed.
