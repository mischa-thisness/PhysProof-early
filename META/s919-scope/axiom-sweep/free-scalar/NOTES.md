# s919 axiom sweep — group free-scalar

Scope: PhysProof/Physics/QFT/FreeField/ScalarField.lean private axioms (:791-:1168)
plus PhysProof/Analysis/SpectralTheory/PVMBridge.lean:565 spectralPVM_exists_axiom.
Read-only sweep; probes live in this directory and are compiled with
`bash META/s919-scope/axiom-sweep/probe.sh <file>`.

## Headline: the free-scalar axiom family is jointly INCONSISTENT (kernel-checked)

Probe: `META/s919-scope/axiom-sweep/free-scalar/SpectralSign.lean` (compiled, exit 0, no
`sorry`; output saved in `SpectralSign.out`).

* `free_scalar_spectral_sign_inconsistent` (hypothesis form). For ANY opaque data
  `U : PoincareCover → (ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)`,
  `P : Fin 4 → UnboundedOperator _`, `hsa`, `JS : JointSpectralMeasureB P hsa`, the five
  statements copied verbatim from `_vacuum_invariant` (:819), `_covariance` (:1112),
  `_translations_generated` (:1153), `_jointSpectralMeasure` (:883, as the value `JS`) and
  `_spectralCondition` (:890) derive `False`.
  `#print axioms`: `[propext, Classical.choice, Quot.sound, bosonGramPerm_cons_laplace]`.
  The last is FockSpace's inner-product debt. It is not under test here, and the sibling sweep
  `fock-boson-laplace` found it PROVABLE_AS_STATED, so retiring it would make this closure
  pure kernel.
* `free_scalar_axioms_derive_false` (live form). This instantiates the hypothesis form with
  the library's own private axioms. The application type-checks, so every copied statement
  matches its original. The closure is the four above plus the 8 free-scalar axioms:
  poincareRep, energyMomentumOp, momentum_selfAdjoint, jointSpectralMeasure,
  vacuum_invariant, covariance, translations_generated and spectralCondition.
* `freeScalarField_wightman_derives_false` derives `False` from the `WightmanTheory` value
  `freeScalarField m hm` itself, through its own fields.

**Mechanism (a sign defect, not a domain escape).**
1. `massShellRestrictionFn f p = 𝓕(f)(ω_p, p)`, using Mathlib's kernel `e^{-2πi⟨x,ξ⟩}`
   (Euclidean pairing) on the FORWARD shell.
2. `poincareActTestFn (t e₀, 1) f = f(· - t e₀)`. By the Fourier shift theorem
   (`massShellRestrictionFn_timeShift`, pure kernel), the restriction gets multiplied by
   `exp(-2πi t ω_p)`.
3. Covariance at `x = Ω` together with vacuum invariance and `segalFieldFn_vacuum` gives
   `U(t e₀)(a†(f̃)Ω) = a†(e^{-2πitω} f̃)Ω`. So `U(te₀)` is FORCED on one-particle vectors.
4. The in-house Stone generator convention is `Ax = lim (U(t)x - x)/(it)`, i.e. `U(t) = e^{itA}`.
   `ψ = a†(f̃)Ω` is in its domain with `Aψ = a†(-2πω f̃)Ω`. This is an L² dominated-convergence
   argument (`L2_quot_tendsto`, pure kernel) combined with the isometry
   `⟨a†(a)Ω, a†(b)Ω⟩ = ⟨a,b⟩` (`inner_oneP`).
   `translations_generated` makes `P 0` extend this generator, so `P₀ψ = a†(-2πωf̃)Ω` and
   `Re⟨P₀ψ,ψ⟩ = -2π∫ω|f̃|² dΩ ≤ -2πm‖f̃‖² < 0` (`re_inner_K_neg`, pure kernel).
5. `spectralCondition` applied to `S = {p | p 0 < 0} ⊆ V₊ᶜ` kills the `P₀`-marginal on
   `(-∞,0)`. The `RepresentsBW` first-moment tie of `jointSpectralMeasure` then gives
   `Re⟨P₀ψ,ψ⟩ = Re offDiagIntegralB(λ) ψ ψ ≥ 0` (`re_offDiag_id_nonneg`, pure kernel).
   This contradicts step 4.

**Attribution.** Every model of covariance + vacuum_invariant + translations_generated has a
time generator of NEGATIVE energy (spectrum `{0} ∪ (-∞, -2πm]`). One such model is the
second quantisation `Γ(u)` with `(u(a,A)h)(p) = e^{-2πi⟨a,ι(p)⟩} h(φ_Λ(p))` and
`ι(φ_Λ p) = Λᵀ ι(p)`. Equivalently it is the physical field conjugated by the antiunitary
`Γ(J)` with `(Jh)(p) = conj h(-p)`. That model satisfies every free-scalar axiom
except spectralCondition, which it violates (it obeys the BACKWARD-cone condition). So the
false claim is `_spectralCondition_axiom`.
The root cause is the sign convention in the `def massShellRestrictionFn`: it should evaluate
`𝓕f` at `(-ω_p, p)` (or use `𝓕⁻`). With Mathlib's 2π normalisation the gap would then be
`2πm`, not `m`. `hasMassGap m` stays true but is not sharp.

**Contagion.** `OS_reconstruction_unconditional` (Reconstruction.lean:1552) and
`hydrogen_hamiltonian_selfadjoint_unconditional` (SchrodingerEquation.lean:~449) are both
inhabited by `freeScalarField 1 one_pos`. Their closures therefore rest on a
jointly-inconsistent axiom set.

## Per-axiom verdicts (ScalarField.lean)

Model used below. Call it Γ(u_Θ): the second quantisation of the one-particle representation
`(u(a,A)h)(p) = e^{-2πi⟨a,ι(p)⟩} h(φ_Λ(p))`, where `ι(φ_Λ p) = Λᵀι(p)`, `Λ = sl2c_to_lorentz A`,
and `Λᵀ = ηΛ⁻¹η ∈ SO⁺(1,3)` preserves the forward shell and dΩ. For every real Schwartz f this
gives `(g·f)~ = u(g) f̃`, so Γ(u_Θ) satisfies covariance on the finite-particle (FP) domain.
It is not built in-tree. Probe `TrivialRepModel.lean` (exit 0, kernel three) shows that the
trivial rep `U g = 1` satisfies the copied mul/one/unitary/vacuum_invariant/domain
statements, and that `idOp` inhabits energyMomentumOp + momentum_selfAdjoint.

| axiom | line | verdict | note |
|---|---|---|---|
| separable | 791 | CONSISTENT_GENUINE | True (L²(dΩ) separable via Mathlib `Lp.SecondCountableTopology`, plus Sym-power span density, completion and lp countable sum). Routine but not cheap: about 400-700 LOC in-house. |
| poincareRep | 796 | CONSISTENT_BY_CONSTRUCTION | Fresh data constant. Trivial rep alone; Γ(u_Θ) jointly. |
| poincareRep_mul | 800 | CONSISTENT_BY_CONSTRUCTION | Trivial rep (probe); Γ(u_Θ) jointly. |
| poincareRep_one | 807 | CONSISTENT_BY_CONSTRUCTION | Same as above. |
| poincareRep_unitary | 811 | CONSISTENT_BY_CONSTRUCTION | Same as above. |
| vacuum_invariant | 819 | CONSISTENT_BY_CONSTRUCTION | Same as above. It is used in the refutation, but it holds in Γ(u_Θ). |
| vacuum_unique | 827 | CONSISTENT_GENUINE | Fails for the trivial rep. It holds for Γ(u_Θ): on sector n≥1 a translation acts by `e^{-2πi⟨a,Σι(p_j)⟩}`, and `Σω ≥ nm > 0`. |
| energyMomentumOp | 834 | CONSISTENT_BY_CONSTRUCTION | Fresh data constant (idOp in the probe; generators of Γ(u_Θ) jointly). |
| momentum_selfAdjoint | 839 | CONSISTENT_BY_CONSTRUCTION | idOp alone. Jointly it is Stone's theorem for the Γ(u_Θ) translation generators. |
| jointSpectralMeasure | 883 | CONSISTENT_GENUINE | Joint spectral theorem for the 4 strongly commuting generators (SNAG / Reed–Simon VIII.6). Est. 1000-2000 LOC on top of the in-house single-operator `spectral_theoremB`. |
| spectralCondition | 890 | **REFUTED** (jointly) | `SpectralSign.lean`: with covariance + vacuum_invariant + translations_generated + jointSpectralMeasure it derives False. It is false in every model of those four. |
| poincareRep_domain | 955 | CONSISTENT_BY_CONSTRUCTION | Trivial rep (probe); Γ(u_Θ) preserves sectors. |
| covariance | 1112 | CONSISTENT_GENUINE | True for Γ(u_Θ), via the Fourier formula `(g·f)~ = u(g)f̃` (the time-shift case is kernel-checked as `massShellRestrictionFn_timeShift`). Needs second quantisation (charter Layer 8). This axiom FORCES the negative-energy sign. |
| translations_generated | 1153 | CONSISTENT_BY_CONSTRUCTION | Here `energyMomentumOp` is fresh: take P_μ := generator of t ↦ U(te_μ) (strongly continuous for Γ(u_Θ)). This is the axiom that ties P₀ to the forced sign. |
| locality | 1168 | CONSISTENT_GENUINE | A closed statement with no opaque constant. True: the CCR on the FP domain give `[φ(f),φ(g)] = 2i Im⟨f̃,g̃⟩`. Here `⟨f̃,g̃⟩ = ∫∫f(x)g(y)D(x−y)` with `D(z)=∫e^{2πi⟨z,ι(p)⟩}dΩ` (a conjugated Δ₊), and Im D is supported in the closed cone. The {f≠0}×{g≠0} hypothesis gives an open spacelike set and the test function vanishes to all orders on the cone. This is Pauli–Jordan real analysis: est. 1500-3000 LOC. Not vacuous, since small balls separated spacelike satisfy it. |

## PVMBridge.lean:565 spectralPVM_exists_axiom — UNDETERMINED (no kernel probe); my assessment is FALSE in ZFC, not independent

Exact statement (probe `PVMExistsStatement.lean`, exit 0):
`∀ {H : Type u} [...] (T : BoundedSelfAdjoint H), ∃ E : ProjectionValuedMeasure H,
∀ x, Tendsto (fun n => E.stepApprox (fun t => ↑t) n x) atTop (𝓝 (T x))`.
`ProjectionValuedMeasure` takes `proj_inter`/`proj_iUnion_disjoint` over ARBITRARY subsets of ℝ.
The probe kernel-checks that all `E.proj S` commute (proj_inter used both ways).

* **Not provable in Lean.** Instantiate at H = L²[0,1] (in `Type`) with T = multiplication by
  x. Then S ↦ ‖E(S)1‖² is a σ-additive extension of Lebesgue measure to all subsets of [0,1]
  vanishing on singletons. CH refutes that (Banach–Kuratowski / Ulam), and Lean + CH is
  consistent.
* **Not merely independent; it is refutable in ZFC** (paper argument, not formalised):
  1. The stepApprox convergence gives `T = ∫λ dE_B` on all of H, so ‖Tx‖² = ∫λ²dμ_x and E_B
     is compactly supported. Bounded spectral uniqueness then gives `E(B) = M_{1_B}` for Borel B.
  2. proj_inter makes every `E(S)` commute with every `M_{1_B}`, so `E(S) ∈ L^∞' = L^∞`, i.e.
     `E(S) = M_{1_{W(S)}}`.
  3. `S ↦ [W(S)]` is then a σ-homomorphism `P([0,1]) → MALG(Leb)` that is the identity on Borel
     sets and therefore onto. Its kernel N is a σ-complete ideal containing singletons, with
     `P([0,1])/N ≅` the random algebra.
  4. Gitik–Shelah, *Forcings with ideals and simple forcing notions*, Israel J. Math. 68
     (1989) 129–160: there is no σ-complete ideal I over a set X with P(X)/I isomorphic to
     random-real forcing. Contradiction.
  So the docstring's "unprovable in ZFC / consistent relative to a measurable" framing
  understates the defect. The axiom is false outright, because a PVM forces a homomorphism
  into the SEPARABLE measure algebra, not just an RVM-type measure.
  A kernel refutation would need Gitik–Shelah (forcing) and is out of reach. Confidence in
  the reduction (steps 1–3, textbook): high. Confidence in the cited theorem's exact scope:
  high (abstract confirmed by web search, 2026-10-06). It has not been verified line by line.
* Retirement cost: its only consumer chain `spectralPVM_exists → spectralPVM →
  constructSpectralPVM` already ends in a refutation artifact (per its docstring). Deleting
  it is cheap: the defs plus `constructSpectralPVM`, migrated to `BorelPVM`.

## Probe index (all compiled with probe.sh, exit 0, no sorry/admit/native_decide)
- `SpectralSign.lean` / `.out` — the joint refutation. Hypothesis form, live form, and the
  WightmanTheory-value form. Lemmas: `massShellRestrictionFn_timeShift`, `inner_oneP`,
  `norm_oneP_quot`, `L2_quot_tendsto`, `re_inner_K_neg`, `re_offDiag_id_nonneg`.
- `TrivialRepModel.lean` / `.out` — trivial-rep witnesses for mul/one/unitary/vacuum_invariant/domain.
  It also shows idOp inhabits energyMomentumOp + selfAdjoint.
- `TypesCheck.lean` / `.out` — elaborated types of all 15 ScalarField axioms, via `open private`.
- `PVMExistsStatement.lean` — exact statement of spectralPVM_exists_axiom, and a kernel check
  that all PVM projections commute (step 2 of the ZFC refutation sketch).

## Side findings
- With Mathlib's 2π-normalised Fourier kernel the physical gap is `2πm` (after the sign fix),
  not `m`. `freeScalarField_massGap`'s target `hasMassGap m` is satisfiable but not sharp.
  `Targets/YangMillsMassGap.lean:839` restates it.
- SpectralMeasure.lean:262-280 says the all-sets PVM existence is "consistent only relative to
  a measurable cardinal". For a PVM REPRESENTING a continuous-spectrum operator, the
  Gitik–Shelah reduction above makes it ZFC-false.
