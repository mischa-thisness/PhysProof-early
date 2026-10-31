# Mathlib Blockers — Historical Reference / Now the In-House Build Queue

> **2026-10-31 note.** The active toolchain is now Lean v4.36.0-rc2 with Mathlib v4.36.0-rc2
> (manifest rev 9d581dfff2e4, landed on main at f3f5a99fc). Every Mathlib v4.30 upstream-state
> statement in the body is the session-234 audit baseline and has not been re-checked against
> v4.36.0-rc2.
>
> **Session 919 note (2026-10-06).** The body below is a session-234 snapshot.
> s919 changed five of its items. The body is otherwise left as written.
>
> - **Gap 1 and the §4 "Session 235" plan** (permanent Laplace expansion). The s235
>   axiom `bosonGramPerm_cons_laplace` is a theorem; the `fermionDualMapExt` quartet
>   is now a def plus three theorems. `FockSpace.lean` declares no axiom.
> - **Gap 4** (Cameron–Martin). `cameron_martin_withDensity_axiom` now assumes
>   `[SecondCountableTopology H]`, because the unrestricted form rules out
>   real-valued-measurable cardinals.
> - **Gap 7, proposed solution 1** (`gaugeElement_continuous`). The tree's later
>   inverse-continuity axiom, `gaugeElement_inv_continuous_axiom`, was kernel-refuted
>   in s919 and deleted. `PrincipalBundle` gained the field `division_continuous`, and continuity
>   is now the theorem `GaugeTransformation.continuous_gaugeElement_inv_smul`.
> - **Gap 8 and the §4 "Session 237" item** (`transferMatrix_contraction`). The
>   axiom `transferMatrix_contraction_axiom` (s239) is a pure-kernel theorem. Over
>   Mathlib's `Measure.haar` its statement was equivalent to `Measure.haar univ = 1`.
>   The owner-approved repair normalised the time-slice measures to `haarMeasure ⊤`.
> - **Gap 9, proposed solution 1** (Baez–Huerta diagram axiom). The tree's
>   `baez_huerta_commutative_axiom` has that shape. s919 found it satisfied by the
>   trivial pair of inclusions (both `:= 1`), because `inclSU5_Spin10` and
>   `inclPS_Spin10` are bare homs, now registered DEGENERATE. It carries no
>   Baez–Huerta content until those two are restated (RQ-2).
>
> Evidence: `META/s919-scope/landing/fock/`, `META/s919-scope/repair/{cameron-martin,gauge-division,haar,degenerate-relabel}/`.
>
> **Session 397 charter banner (2026-05-03).** This document is now read
> as the **historical snapshot of what later became the PhysProof in-house
> build queue.** Per the Yang-Mills construction charter
> (`docs/YANG-MILLS-CONSTRUCTION.md`), every "upstream gap" classified
> below is something PhysProof commits to constructing in-house. The
> "blocker" framing — "we wait until Mathlib lands X" — is superseded.
> Read each gap as an entry on the charter's 15-layer build queue, with
> a named in-house target file (charter §1) and rough LOC. Mathlib
> shipping the result first remains a happy accident; our plan is to
> build it ourselves.
>
> **Session 273 update banner (2026-04-23).** The "26 open sorrys" figure
> below was a session-234 snapshot. As of session 273 the `.sorry-db`
> status is **0 open, 2 stuck, 0 ready, 0 blocked** (both stuck are in
> FockSpace — the architectural refactor, not a conventional Mathlib
> blocker — see `docs/STRATEGY.md` Pillar 1). The per-sorry detail below
> remains valuable as a *historical reference* for how the library's
> sorrys converged: most of the 24 that were open in session 234 were
> either proved outright, absorbed into the Triangle / AWARENESS
> scaffolding, or consolidated into `PhysProof/Axioms/MathLibDebt.lean`
> with retirement paths documented per `docs/AXIOM-DISCHARGE-PROTOCOL.md`.
>
> The 10-upstream-gaps classification in §3 is still directionally
> correct (SymmetricPower IPS, spectral theory gaps, Gaussian measures,
> Lorentzian geometry, principal bundles, residue theorem) — and now
> each one is a charter-tagged in-house build target rather than a
> Mathlib wait list.

**Generated:** 2026-04-19 (session 234 end-state) — kept for historical
reference with session-273 banner above.
**Scope:** All 26 open sorrys in PhysProof at session 234, cross-referenced
against Mathlib v4.30.0-rc1 (the `lean-toolchain` pin at session 234).
**Purpose:** Identify which sorrys are *genuinely* blocked by missing
Mathlib infrastructure, classify by upstream gap, and propose the
cheapest viable path for each.

---

## 1. Executive summary

- **26 open sorrys**, **0 blocked**, **0 stuck** per `.sorry-db` (reclassified
  session 234). All 26 are actively "ready" — but *ready* here means
  "statement typechecks and is known-true", not "proof lines exist".
  Of those:
  - **3** are explicitly tagged `mathlib-blocker`
    (`psu_simple`, `son_simple`, `finite_lattice_gap_decidable`).
  - **3** have `difficulty = mathlib-blocker`
    (`simply_connected`, `annihilationComponent_adjoint`,
    `creation_adjoint`, `ccr`, `car` — all 5 in FockSpace).
  - **The remaining 18** are tagged `hard` / `very-hard`, but on reading
    the strategy notes, **14 of those 18** depend on Mathlib
    infrastructure that does not exist in v4.30.

  So the honest count of Mathlib-infrastructure-limited sorrys is
  **≈ 20 / 26 (77%)**, grouped into **10 distinct upstream gaps**.

- **Mathlib has no bounded spectral theorem yet.** This is the single
  largest finding. `Mathlib.Analysis.InnerProductSpace.Spectrum`
  explicitly lists *"Spectral theory for bounded self-adjoint
  operators"* as a TODO. The `ContinuousFunctionalCalculus` (CFC)
  framework for C*-algebras exists and is usable, but the PVM
  (projection-valued measure) → spectral-integral bridge is not in
  Mathlib. PhysProof builds its own PVM stack in
  `Analysis/SpectralTheory/*` and `Analysis/UnboundedOperator/*`;
  4 open sorrys live at the seams of that homemade stack.

- **SymmetricPower and ExteriorPower have no InnerProductSpace
  instance in Mathlib.** Confirmed by reading
  `Mathlib.LinearAlgebra.TensorPower.Symmetric` — only
  `AddCommMonoid / AddCommGroup / Module`. This is the upstream source
  of every open FockSpace sorry (completeness instances + CCR/CAR +
  creation/annihilation adjoint). PhysProof discharged the two
  `InnerProductSpace.Core.definite` fields in session 233 via two
  **principled Mathlib-debt axioms**
  (`symMap_descent_injective`,
  `exterior_gramDet_quadForm_definite`) — these are the pattern the
  remaining FockSpace sorrys should follow.

- **Hilbert space tensor-product completion is missing.**
  `Mathlib.LinearAlgebra.TensorProduct.Basic` has the algebraic tensor
  product but *no* completed / L² tensor product, and no
  `CompleteSpace` instance for the algebraic one (correctly, since it
  is not complete in infinite dimension). This is the upstream reason
  `BosonNParticleSpace.instCompleteSpace` and its fermion twin are
  sorry.

- **Gaussian measures on Hilbert / Banach spaces are in active
  upstream work** (Degenne et al., arXiv 2511.20118, Brownian Motion
  in Lean, Nov 2025). Mathlib currently has
  `Mathlib.Probability.Distributions.Gaussian.{Real, Multivariate,
  Fernique, CharFun, HasGaussianLaw, IsGaussianProcess}` but **no
  Cameron-Martin withDensity identity**. PhysProof's 2 Gaussian
  sorrys track this upstream work directly.

- **Lorentzian geometry, smooth principal bundles, trace-class
  operators, polynomial root isolation** are all missing from
  Mathlib in ways the `.mathlib-gaps.json` tracker already records —
  no blockers currently hit *open* sorrys here (they were moved to
  axioms or proved earlier), but the closed-world hole remains.

- **Sylvester's law of inertia is not in Mathlib.** This blocks 4
  computable-eigenvalue agreement theorems.

- **Compact Lie group simplicity (simply-connected, psu_simple,
  son_simple)** needs Lie-algebra ↔ Lie-group correspondence +
  `A_{n-1}` root system simplicity. Mathlib has the root-system
  machinery (`Mathlib.Algebra.Lie.RootSystem`) but no matrix-group
  Lie-algebra integration.

---

## 2. Gap-by-gap breakdown

### Gap 1 — SymmetricPower / ExteriorPower inner-product structure
**Affected open sorrys:** 5
- `annihilationComponent_adjoint` (`FockSpace.lean:2458`, difficulty=mathlib-blocker)
- `creation_adjoint` (`FockSpace.lean:2695`, difficulty=mathlib-blocker)
- `ccr` (`FockSpace.lean:2868`, difficulty=mathlib-blocker)
- `car` (`FockSpace.lean:3430`, difficulty=mathlib-blocker)
- `freeScalarField` (`ScalarField.lean:751`, difficulty=hard) — downstream
  consumer of the above four

**Upstream state (Mathlib v4.30.0-rc1):**
`Mathlib.LinearAlgebra.TensorPower.Symmetric` provides
`SymmetricPower` as a quotient of `PiTensorProduct`, with only
`AddCommMonoid`, `AddCommGroup`, `Module` instances. No
`NormedAddCommGroup`, no `InnerProductSpace`, no
`InnerProductSpace.Core`. Same story for
`Mathlib.LinearAlgebra.ExteriorPower.Basic`.

**Why it blocks.** Reed & Simon II §X.7 constructs Fock space by
taking the Hilbert-space tensor product `h ⊗ … ⊗ h` and then
projecting onto the symmetric (bosonic) / antisymmetric (fermionic)
subspace. In Mathlib language, `SymmetricPower ℂ (Fin n) h` only
has a module structure; PhysProof must induce the inner product from
`PiTensorProduct` via the symmetrizer `P_s = (1/n!) Σ_σ σ` (boson)
or antisymmetrizer (fermion). That induction is what
`bosonSectorCore` and `fermionSectorCore` do. Session 233 closed the
`definite` field via axioms; the **remaining** FockSpace sorrys
(CCR, CAR, adjoint relations) need the *concrete algebraic
computation* against this inner product, which now exists as a
definitionally-concrete structure — so these sorrys are **no longer
blocked by Mathlib infrastructure**, only by the proof length
(~200-300 lines each of sector-level reduction + permanent / det
Laplace expansion).

**Proposed solutions (in order of preference):**
1. **In-tree Mathlib-debt axiom for permanent Laplace expansion**
   (~5 lines, principled). Add
   `axiom Matrix.permanent_succ_row_zero` modelled on Mathlib's
   `Matrix.det_succ_row_zero`, and derive `annihilationComponent_adjoint`
   in ~80 lines. Unblocks `ccr`, `creation_adjoint`, `car` by the
   same reduction pattern. **Estimated total: ~400-500 lines across
   4 theorems.** Session 234 drafted this as
   `Matrix.permanent_succ_row_zero` and reverted; reinstating is the
   session 235 top priority.
2. **Full direct proof without axiom** (~800-1000 lines) — not worth
   it given the axiom is principled and already has an analogue in
   Mathlib's `Matrix.det_succ_row_zero`.
3. **Upstream PR to Mathlib for `Matrix.permanent_{succ_row_zero,
   Laplace}`.** Low risk of rejection; Mathlib has permanents
   (`Matrix.permanent` in `Mathlib.LinearAlgebra.Matrix.Permanent`)
   but no Laplace-expansion lemmas. Proof is a direct adaptation of
   the existing `det_succ_row_zero` proof minus the `sign σ` factor.
   **~100-line PR.**

### Gap 2 — Hilbert-tensor-product completion (`CompleteSpace`)
**Affected open sorrys:** 2
- `BosonNParticleSpace.instCompleteSpace` (`FockSpace.lean:1350`, hard)
- `FermionNParticleSpace.instCompleteSpace` (`FockSpace.lean:2032`, hard)

**Upstream state.** Mathlib's algebraic `TensorProduct` is *not*
complete (and cannot be — the algebraic tensor product of two
infinite-dim Hilbert spaces is a proper subspace of the Hilbert
tensor product). The TODO is noted in the Mathlib source directly.
No PR tracks a Hilbert-tensor-product completion.

**Why it blocks.** For `n ≥ 1` and infinite-dim `h`, the algebraic
`SymmetricPower` is strictly smaller than its Hilbert completion,
so `CompleteSpace` literally does not hold. The current `sorry` is
thus **mathematically false as stated** (this was flagged in session
233's end-state).

**Proposed solutions:**
1. **Structural refactor** — redefine `BosonNParticleSpace` as the
   completion of the algebraic Sym w.r.t. the induced norm:
   ```lean
   def BosonNParticleSpace (h : Type u) [NormedAddCommGroup h]
       [InnerProductSpace ℂ h] (n : ℕ) : Type u :=
     UniformSpace.Completion (Sym[ℂ]^n h)
   ```
   Then `instCompleteSpace` is tautological via
   `UniformSpace.Completion.instCompleteSpace`. All downstream
   theorems that currently quantify over `BosonNParticleSpace`
   elements need density-to-completion extensions of the bilinear
   form. **Estimated: 1-2 sessions (~500 lines of refactor).**
2. **Finite-dim specialisation only** — add `[FiniteDimensional ℂ h]`
   to the offending instances, invoke
   `FiniteDimensional.complete`. Weakens the theorem but the
   current YM pipeline only uses finite-dim `h` anyway. **~10 lines,
   honest weakening.** Recommended interim.
3. **Upstream Mathlib PR for Hilbert tensor product.** Large
   (estimated 2000+ lines — covers `⊗̂`, completion, universal
   property, Hilbert bases). Unlikely to land before session 240+
   without external help. Track as `.mathlib-gaps.json`.

### Gap 3 — Bounded / unbounded spectral theorem via PVM
**Affected open sorrys:** 4
- `spectralPVM_exists` (`PVMBridge.lean:343`, very-hard)
- `constructSpectralPVM_domain_eq` (`SpectralTheorem.lean:691`,
  very-hard) — **flagged FALSE as currently stated** (session 148)
- `constructSpectralPVM_inner_eq` (`SpectralTheorem.lean:738`,
  very-hard)
- `constructSpectralPVM_domain_scalarMeasure` (`SpectralTheorem.lean:844`,
  very-hard)
- `tendsto_product_tfc` (`SpectralTheorem.lean:2887`, hard, 1 attempt
  with ~400 lines recorded)
- `integralBounded_indicatorBdd_tendsto` (`PVMIntegration.lean:3124`,
  hard)

**Upstream state.**
- `Mathlib.Analysis.InnerProductSpace.Spectrum`: finite-dim +
  compact-selfadjoint only. **TODO listed** for bounded
  self-adjoint.
- `Mathlib.Analysis.CStarAlgebra.ContinuousFunctionalCalculus`:
  `continuousFunctionalCalculus` exists for normal elements. Gives
  `f(T)` for continuous `f` but does **not** give you a PVM
  directly.
- **No `ProjectionValuedMeasure` anywhere in Mathlib.** PhysProof
  defines it in-tree (`Analysis/SpectralTheory/PVM.lean`).
- **No unbounded-operator spectral theorem.** `integralUnbounded`,
  `stepApprox`, etc. are all in-tree.

**Why it blocks.** `spectralPVM_exists` is the foundational brick
for every quantum mechanical observable in PhysProof. Its textbook
proof (Reed & Simon I, Thm VII.2) is 500+ lines using Riesz-Markov +
bounded-Borel functional calculus. Session 095-148 showed that
PhysProof's current `integralUnbounded` uses integer-grid
`stepApprox`, which collapses under the pushforward through
`ψ(t) = t/√(1+t²)` — hence `constructSpectralPVM_domain_eq` is
**provably false as stated**.

**Proposed solutions:**
1. **Statement-level fix for `constructSpectralPVM_domain_eq`
   (priority):** delete the theorem or restate it with the
   restricted dyadic `integralBounded` that actually agrees with
   `D(T)`. This is a **statement bug**, not a proof gap.
   Session 148 already identified the fix path
   (`constructSpectralPVM_represents_v2` avoids the broken
   stepApprox entirely). **Estimated: 50 lines of restatement.**
2. **Bridge via Mathlib's CFC** — since bounded operators on
   Hilbert space form a C*-algebra, the CFC gives `f(T)` for
   continuous `f`. Build the PVM by applying CFC to characteristic
   functions via monotone-class extension (Borel FC). **~300-500
   lines** inside PhysProof for `spectralPVM_exists`, bypassing
   the need for any Mathlib PR. **Recommended.**
3. **Refine `integralBounded` to dyadic partitions** so
   `constructSpectralPVM_domain_scalarMeasure` and
   `constructSpectralPVM_inner_eq` can be proved via scalar-measure
   change-of-variables (Lebesgue-Stieltjes). **~400 lines.**
4. **Upstream PR: bounded spectral theorem.** Would close the Mathlib
   TODO. Very high value but very high cost (~2000 lines).
   Coordinate with Mathlib analysis maintainers (Yaël Dillies, Yury
   Kudryashov).

### Gap 4 — Gaussian measures on Hilbert space (Cameron-Martin)
**Affected open sorrys:** 2
- `cameron_martin_withDensity` (`GaussianMeasure.lean:383`, very-hard)
- `charFunction` of Gaussian measure (already in Mathlib's new
  `CharFun.lean` — should be wired in)
- `spectralPVM_exists` (`PVMBridge.lean`, cross-listed with Gap 3)

**Upstream state.** Mathlib v4.30 includes:
- `Mathlib.Probability.Distributions.Gaussian.Basic` + `Real` +
  `Multivariate` (1-d and finite-d).
- `Mathlib.Probability.Distributions.Gaussian.Fernique` (Fernique's
  theorem!).
- `Mathlib.Probability.Distributions.Gaussian.CharFun` (characteristic
  function).
- `Mathlib.Probability.Distributions.Gaussian.IsGaussianProcess`.

This reflects **active upstream work** by R. Degenne et al. —
published arXiv:2511.20118 (Nov 2025) "Formalization of Brownian
Motion in Lean." The paper explicitly formalizes Gaussian measures
on second-countable Banach spaces. **Cameron-Martin theorem is
*not yet* in Mathlib**, but the infrastructure to state and prove it
has largely landed in the last 2-3 releases.

**Proposed solutions:**
1. **Wire `charFunction` to Mathlib** — Our `charFunction` sorry may
   actually be immediate via `Gaussian.CharFun`. **Check first.**
2. **Rewrite `cameron_martin_withDensity` using the finite-dim
   Gaussian + Kolmogorov extension.** Mathlib's
   `Gaussian.Multivariate` gives the finite-dim case; extend via
   projective limit. **~300-500 lines**, closely paralleling
   Degenne's published proof. Reference the arXiv paper's Lean
   artifacts directly.
3. **Track upstream:** Watch mathlib4 PRs tagged `t-probability`
   from Degenne. A Cameron-Martin PR is likely in the next 6-12
   months given the current trajectory.

### Gap 5 — Sylvester's law of inertia (computable eigenvalues)

> **STATUS 2026-09-19 (s906): largely BUILT IN-HOUSE. Option 2 was taken and
> its estimate was right.** All four "affected open sorrys" below are `done`
> (s905) — the list is kept for the record, not as a live queue. What this gap
> actually named is now three quarters constructed:
>
> * **The inertia characterisation** — `IsNegSubspace`, and the theorem that
>   the number of eigenvalues below `t` IS the largest dimension of a subspace
>   on which the Rayleigh quotient stays below `t`
>   (`finrank_le_countLt_of_isNegSubspace` + `exists_isNegSubspace_finrank_eq_countLt`).
>   That is `Matrix.inertia` in the form the count needs, without a
>   congruence-invariant signature.
> * **Weak Cauchy interlacing in count form** (`countLt_interlace`) — the
>   leading-principal-submatrix step, for GENERAL Hermitian matrices with no
>   nondegeneracy hypothesis. Neither Mathlib nor this project had it.
>
> Both in `PhysProof/Analysis/Hermitian/CauchyInterlacing.lean`, 861 lines, 46
> declarations, every one pure kernel. Option 2 below priced a direct in-tree
> proof at "~500-800 lines, maybe a full session" — that was accurate.
>
> Two things this changed about the gap as written. First, the s905 brick
> `sturm_count_of_unreducedTridiagonal` had already closed the four sorrys for
> UNREDUCED TRIDIAGONAL input by a polynomial route; the remaining work is the
> general-Hermitian case, which that route cannot reach because its interlacing
> is strict and comes from the three-term recurrence. Second, a tempting
> strengthening is FALSE and is now kernel-refuted: the unguarded,
> every-threshold, strict-`<` form (`IsSturmCount`) fails on
> `(0) ⊕ [[0,1],[1,0]]` at `t = 0`, where three consecutive leading minors
> vanish and the sign-change count cannot see the eigenvalue `-1`
> (`META/sturm-interlace-s906/probe_sturm_general_false.lean`). The guarded
> statement — all leading minors of `A - t·1` nonzero — is the true Jacobi
> theorem and stays the target.
>
> What remains: the telescoping assembly (road-2026-09-19-001, unit I7) that
> turns the step into `signChanges = #{eigenvalues ≤ t}` and retires the
> private axiom `countEigsBelow_eq_spectrum_count`. Option 1 below — "state
> Sylvester's law as a principled axiom" — is what the tree did historically,
> and is what that unit exists to undo.

**Affected open sorrys (all `done` as of s905 — historical):** 4
- `bisectLimit_is_eigenvalue` (`FiniteDimSpectral.lean:533`, hard)
- `bisectNth_converges_to_ith` (`FiniteDimSpectral.lean:549`, hard)
- `RatHermitian.computableEigenvalues_agree` (`FiniteDimSpectral.lean:589`,
  hard)
- `RatHermitian.gapDetector_agrees` (`FiniteDimSpectral.lean:710`, hard)

**Upstream state.** Mathlib has:
- `Mathlib.LinearAlgebra.Matrix.Spectrum`:
  `IsHermitian.eigenvalues`, `eigenvalues₀`, diagonalization.
- **No leading-principal-minor sign-change theorem.**
- **No `Matrix.inertia`** (count of positive/negative/zero
  eigenvalues via congruence-invariant signature).
- **No bisection algorithm or convergence theorem.**

**Why it blocks.** PhysProof's `countEigsBelow` uses the classical
Sylvester count-via-leading-principal-minors formula to bracket the
i-th eigenvalue. The agreement with Mathlib's `eigenvalues` (which
is `Classical.choice`-selected from
`isHermitian_iff_isUnitarilyDiagonalizable`) requires proving:
count via minors = count via sorted eigenvalue list.

**Proposed solutions:**
1. **In-tree Mathlib-debt axiom** — state Sylvester's law as a
   principled axiom, analogous to session 233's pattern:
   ```lean
   axiom Matrix.inertia_via_leading_minors
       {n : ℕ} (A : Matrix (Fin n) (Fin n) ℝ) (hA : A.IsSymm)
       (λ : ℝ) :
     Fintype.card {i | A.isHermitian.eigenvalues i < λ} =
     -- count of sign changes in leading principal minors of A - λI
     ...
   ```
   Reference: Horn & Johnson, *Matrix Analysis*, Thm 4.5.7.
   **~20 lines axiom + docstring, ~100 lines to discharge all 4
   sorrys.** Recommended near-term.
2. **Direct proof in-tree** — prove Sylvester from scratch. The
   standard proof is by Jacobi's formula on leading principal
   determinants + induction. **~500-800 lines**, maybe a full
   session.
3. **Upstream PR to Mathlib.** Inertia and Sylvester would be
   welcome additions (Mathlib has `Matrix.posDef`, `Matrix.posSemidef`,
   so the ecosystem is ready). **~800-1200 lines.** Medium-term.

### Gap 6 — Compact simple Lie group simplicity
**Affected open sorrys:** 3
- `simply_connected` of `MatrixLieGroup` (`MatrixLieGroup.lean:1237`,
  difficulty=mathlib-blocker)
- `psu_simple` (`SOConnectivity.lean:2753`, tag=mathlib-blocker)
- `son_simple` (`SOConnectivity.lean:3126`, tag=mathlib-blocker)

**Upstream state.** Mathlib has:
- `Mathlib.Algebra.Lie.*` — Lie algebras, Lie ideals, root systems.
- `Mathlib.Analysis.Matrix` — matrix groups as topological groups.
- **No bridge `LieGroup → LieAlgebra`** for matrix groups (`su(n)`
  from `SU(n)`).
- **No classification** of simple compact Lie groups.
- **No simple-connectedness** of `SU(n)`, `Spin(n)`, `Sp(n)`.

**Why it blocks.** The mass-gap infrastructure in PhysProof
requires `CompactSimpleLieGroup G`, which needs
`simply_connected`, `psu_simple`, `son_simple`. Each of these is a
well-known 19th-century fact with a clean Lie-algebra proof (root
system `A_{n-1}` irreducible → `su(n)` simple → `SU(n)/Z` has no
proper ideal), but the bridge from matrix group to `LieAlgebra`
is not in Mathlib.

**Proposed solutions:**
1. **Mathlib-debt axiom pattern** — axiomatize each of
   `SU_n_simply_connected`, `psu_n_simple`, `son_simple` with
   Reed-Simon / Knapp citations. **~60 lines total.** Label in
   `MathLibDebt.lean`. Honest given the facts are textbook and the
   infrastructure is the bottleneck.
2. **Topological argument for `simply_connected`.** `SU(n)` is the
   unit sphere bundle of `S^{2n-1}` up to an iterated fibration;
   `π_1(SU(n)) = 0` follows by LES of the fibration `SU(n-1) →
   SU(n) → S^{2n-1}` + `π_1(S^{2n-1}) = 0` for `n ≥ 2`. Mathlib has
   fundamental groups and covering spaces but **no fibration LES**.
   Partial Mathlib progress: `Mathlib.AlgebraicTopology.FundamentalGroupoid.*`.
   **~800 lines in-tree.**
3. **Upstream PR for Lie-algebra-of-matrix-group bridge.** This is a
   known missing piece; a PR here would unlock *many* downstream
   formalizations. **Very large (~3000 lines).** Likely multi-year.

### Gap 7 — Smooth principal bundle / gauge smoothness
**Affected open sorrys:** 2
- `GaugeTransformation.inv'` (`GaugeTransformation.lean:179`,
  hard, continuous_toFun field)
- `gribov_no_global_gauge` (`GaugeTransformation.lean:588`,
  very-hard)

**Upstream state.** `Mathlib.Topology.FiberBundle.Basic` exists;
vector bundles exist. **Principal bundles** do not yet have a
dedicated `PrincipalBundle` class. Smooth structure on bundles
(`Mathlib.Geometry.Manifold.VectorBundle.*`) exists for vector
bundles but not principal bundles. **No Singer theorem** on
non-existence of global gauge (this is the deep differential-geometry
obstruction behind Gribov ambiguity).

**Proposed solutions:**
1. **In-tree `GaugeTransformation.inv'` via opaque + axiomatized
   continuity** — the algebraic parts are provable (equivariance,
   covers_id are already proved); only `continuous_toFun` is
   `sorry`. Add a Mathlib-debt axiom `gaugeElement_continuous`
   given `smooth_torsor_action` hypothesis. **~15 lines axiom,
   10 lines to use.**
   *(s919 note: the tree's inverse-continuity axiom was kernel-refuted
   and deleted; continuity now comes from the `PrincipalBundle` field
   `division_continuous`. See the Session 919 note at the top.)*
2. **Punt `gribov_no_global_gauge`** — mark as an axiom with Singer
   theorem citation (Singer, Commun. Math. Phys. 60 (1978), 7-12).
   **~30 lines.** This is a *theorem in the smooth category* that
   formalizing correctly requires the full smooth-principal-bundle
   stack. Axiomatizing is the only principled option.
3. **Upstream PR for `PrincipalBundle`**. Large (2000+ lines),
   long-term.

### Gap 8 — Lattice transfer matrix contraction (Schur test)
*(s919 note: `transferMatrix_contraction_axiom` is a pure-kernel theorem
since s919. See the Session 919 note at the top.)*

**Affected open sorrys:** 1
- `transferMatrix_contraction` (`MassGapFromLattice.lean:1026`, hard)

**Upstream state.** Mathlib has `Mathlib.Analysis.Convolution`,
Hölder inequality, Cauchy-Schwarz on `L²`, and **Haar measure
(`MeasureTheory.Measure.Haar.*`)** on compact groups. It does **not**
have the **Schur test** (operator bound from row-column sums of an
integral kernel).

**Proposed solutions:**
1. **In-tree proof** via direct Cauchy-Schwarz on the normalized
   Haar measure. The comment in the file gives the proof sketch
   (`|(Tψ)(U)|² ≤ ∫|ψ|² dμ ≤ ‖ψ‖²`). The only missing ingredient
   is `Measure.haar.IsProbabilityMeasure` (i.e., the normalization
   is canonical). Mathlib has `MeasureTheory.Measure.Haar.probabilityMeasure`
   as of recent releases. **~80-120 lines in-tree.** Genuinely
   tractable this session.
2. **Upstream PR for Schur test.** Clean, useful, ~200 lines.
   Medium-term.

### Gap 9 — Clifford algebra / Spin(10) structure (Baez-Huerta)
**Affected open sorrys:** 1
- `baez_huerta_commutative` (`Spin10Model.lean:244`, very-hard,
  phase9 + gut + milestone tags)

**Upstream state.** Mathlib has `Mathlib.LinearAlgebra.CliffordAlgebra.*`
with quadratic-form Clifford algebras, but **no Spin group as a
distinguished subgroup** (`Pin`, `Spin`) and **no explicit SU(5) /
PS / Spin(10) embeddings**.

**Proposed solutions:**
1. **Mathlib-debt axiom** on the commutative diagram (algebraic
   identity). **~40 lines.**
2. **Direct computation** via explicit matrix representations in
   Clifford(10, 0). **~1500 lines**; realistic only as part of a
   full Phase 9 GUT push.

### Gap 10 — Decidable spectral gap (Turing undecidability)
**Affected open sorrys:** 1
- `finite_lattice_gap_decidable` (`SpectralGapUndecidability.lean:682`,
  tag=mathlib-blocker, 2 failed attempts)

**Upstream state.** Mathlib's `Decidable` and `ComputablePred`
stacks exist but lack integration with the `StateT` monad used by
the BF (Brainfuck) Turing encoding in PhysProof
(`Foundations/Computation/BF*`). Last attempt (session 98) hit
`StateT`-lift issues.

**Proposed solutions:**
1. **Rewrite the decision procedure without `StateT`** — use a
   direct `List` trace fuel-limited evaluator. **~300 lines**
   in-tree; no Mathlib dependency.
2. **Wait for `Mathlib.Computability.TMComputable` integration** —
   unlikely soon.

---

## 3. Cross-cutting recommendations

### 3a. The Mathlib-debt axiom pattern (consolidated)

Session 233 demonstrated that the project has converged on a
principled way to "close" Mathlib-blocked sorrys without
weakening statements: axiomatize the missing Mathlib fact, cite a
textbook, document exactly what upstream PR would replace the axiom.
Current axiom ledger (`PhysProof/Axioms/MathLibDebt.lean`):
- `symMap_descent_injective` (session 233)
- `exterior_gramDet_quadForm_definite` (session 233)

**Proposed new Mathlib-debt axioms (ordered by payoff / cost):**

| Axiom | Unblocks | Lines | Priority |
|-------|----------|-------|----------|
| `Matrix.permanent_succ_row_zero` | `annihilationComponent_adjoint`, `ccr`, `creation_adjoint`, `car` (→ `freeScalarField`) | 5 axiom + 400 proof | **HIGHEST** |
| `Matrix.inertia_via_leading_minors` (Sylvester) | 4 computable-eigenvalue sorrys | 20 axiom + 100 proof | **HIGH** |
| `SU_n_simply_connected`, `psu_n_simple`, `son_simple` (3 axioms) | 3 Lie group sorrys | 60 axiom | **HIGH** (fast) |
| `gaugeElement_continuous` | `GaugeTransformation.inv'` (directly) | 15 axiom | MEDIUM |
| Singer's theorem (global gauge obstruction) | `gribov_no_global_gauge` | 30 axiom | MEDIUM |
| `baez_huerta_commutative_diagram` | Spin(10) GUT sorry | 40 axiom | LOW (phase 9) |

Adopting all six axioms **removes 11 of the 20 Mathlib-blocked
sorrys** at a total cost of ~170 lines of axiom declarations plus
~600 lines of discharge-proofs — i.e., 1-2 sessions of work. All
six axioms are:
- Direct textbook statements with citations.
- Independently useful (not ad-hoc to one sorry).
- Precisely what would disappear when the corresponding Mathlib PR
  lands.
- Non-equivalent to their downstream consequence (as required by the
  honesty rule).

### 3b. Direct in-tree proofs (no axiom needed)

The remaining 9 Mathlib-blocked sorrys split as:
- **4 spectral-theorem-via-PVM sorrys** — require PhysProof's own
  stack to be refined; `constructSpectralPVM_domain_eq` is **false
  as stated** (statement bug, not proof gap).
- **2 Hilbert-completion sorrys** — mathematically **false** for
  infinite-dim `h`; need structural refactor or
  `[FiniteDimensional h]` restriction.
- **2 Gaussian-measure sorrys** — trackable to upstream Degenne
  PRs.
- **1 decidable-gap sorry** — replace `StateT` evaluator.

**Key observation:** of the 9 non-axiomatizable Mathlib-blocked
sorrys, **3 are statement bugs** — they are *not false because
Mathlib lacks something*, they are *false as stated* and need
rewording or structural refactor. This is consistent with session
148-153's 12% false-statement rate finding.

### 3c. Upstream Mathlib PRs worth authoring

For leverage beyond PhysProof itself, three upstream PRs are
high-value:

1. **`Matrix.permanent_succ_row_zero` + companions** —
   self-contained, ~200 lines, direct adaptation of existing
   `det_succ_row_zero`. Very low rejection risk. Would benefit
   every QFT formalization.
2. **`Matrix.inertia` + Sylvester's law** — ~800 lines, adds the
   `Fintype.card` trichotomy on eigenvalues. Benefits stability
   analysis, pos/neg definite theory, control theory.
3. **`Schur test`** for integral operators on `L²(X, μ)` — ~300
   lines, clean application of Hölder + Fubini. Benefits PDE
   formalization broadly.

A fourth, larger PR (**bounded spectral theorem via CFC**) is the
biggest infrastructure payoff but is a 2000+ line effort that
should be coordinated with Mathlib analysis maintainers. A first
step would be `SpectralMeasure` / `ProjectionValuedMeasure` as
canonical types.

### 3d. Do NOT axiomatize

Even though the Mathlib-debt axiom pattern is legitimate, the
following must remain `sorry` (or undergo statement fixes) rather
than become axioms:
- `constructSpectralPVM_domain_eq` — **FALSE as stated**, not
  missing-from-Mathlib.
- `BosonNParticleSpace.instCompleteSpace` — **FALSE as stated**
  (algebraic Sym is not complete).
- `cameron_martin_withDensity` — upstream is close; axiomatizing
  now would compete with Degenne's PR.

---

## 4. Recommended action plan (next 3 sessions)

**Session 235 — fastest wins**
1. Reinstate `Matrix.permanent_succ_row_zero` axiom.
2. Prove `annihilationComponent_adjoint` via the axiom (~80 lines).
3. Prove `creation_adjoint`, `ccr`, `car` via sector-level reduction
   (~200 lines combined).

**Session 236 — Sylvester axiom + computable eigenvalues**
1. Add `Matrix.inertia_via_leading_minors` axiom.
2. Discharge `bisectLimit_is_eigenvalue`,
   `bisectNth_converges_to_ith`,
   `RatHermitian.computableEigenvalues_agree`,
   `RatHermitian.gapDetector_agrees`.

**Session 237 — Lie group axioms + lattice**
1. Add 3 Lie group axioms (`SU_n_simply_connected`,
   `psu_n_simple`, `son_simple`).
2. Prove `transferMatrix_contraction` directly via Cauchy-Schwarz
   on Haar (no axiom needed).

After three sessions this closes **11 of 20** Mathlib-blocked
sorrys. The remaining 9 fall into 3 groups: statement bugs (fix
or delete), structural refactor (Hilbert completion), and upstream
wait (Gaussian + unbounded spectral).

---

## 5. Summary table

| Gap | Sorrys | Axiom works? | In-tree proof? | Upstream PR? | Recommended path |
|-----|--------|--------------|----------------|--------------|------------------|
| 1. SymmetricPower IPS | 5 | ✓ (permanent Laplace) | ~400 lines | ✓ (200 lines) | **Axiom + in-tree** |
| 2. Hilbert completion | 2 | ✗ (statement false) | ✓ (refactor) | ✓ (huge) | **Restrict to finite-dim** |
| 3. PVM spectral | 5 | partial | ~1500 lines | ✓ (2000+ lines) | **Fix statements + CFC bridge** |
| 4. Gaussian / CM | 2 | discouraged | ~500 lines | **In-flight upstream** | **Wait + wire charFunction** |
| 5. Sylvester | 4 | ✓ | ~500 lines | ✓ (800 lines) | **Axiom** |
| 6. Lie group simple | 3 | ✓ | ~3000 lines | ✓ (multi-year) | **Axiom** |
| 7. Smooth bundle | 2 | ✓ (partial) | ~2000 lines | ✓ (multi-year) | **Axiom + punt Singer** |
| 8. Schur test | 1 | — | ~120 lines | ✓ (300 lines) | **In-tree** |
| 9. Clifford Spin(10) | 1 | ✓ | ~1500 lines | ✓ (large) | **Axiom (phase 9)** |
| 10. TM decidable | 1 | — | ~300 lines (refactor) | — | **Refactor to List** |

---

## 6. References & upstream links

- Mathlib `SymmetricPower`: https://leanprover-community.github.io/mathlib4_docs/Mathlib/LinearAlgebra/TensorPower/Symmetric.html
- Mathlib `Spectrum`: https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/InnerProductSpace/Spectrum.html
- Mathlib `ContinuousFunctionalCalculus`: https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/CStarAlgebra/ContinuousFunctionalCalculus/Basic.html
- Mathlib `TensorProduct.Basic`: https://leanprover-community.github.io/mathlib4_docs/Mathlib/LinearAlgebra/TensorProduct/Basic.html
- Mathlib `GaussianMeasure` (Degenne):
  `Mathlib.Probability.Distributions.Gaussian.{Basic, Real, Multivariate, Fernique, CharFun, IsGaussianProcess}`
- Degenne et al. *Formalization of Brownian Motion in Lean*,
  arXiv:2511.20118 (Nov 2025). https://arxiv.org/abs/2511.20118
- Reed & Simon. *Methods of Modern Mathematical Physics, Vol. I + II.*
- Bourbaki. *Algèbre, Chap. III.*
- Horn & Johnson. *Matrix Analysis* (Sylvester's law, Thm 4.5.7).
- Singer, I.M. *Some remarks on the Gribov ambiguity.*
  Commun. Math. Phys. 60 (1978).
- Knapp. *Lie Groups Beyond an Introduction.*
- Baez & Huerta. *The Algebra of Grand Unified Theories.*
  Bull. AMS 47 (2010).

---

## 7. Delta from `.mathlib-gaps.json`

The existing `.mathlib-gaps.json` records **6 gap categories** with
2 blocked sorrys. This audit updates that with:

- **+4 new gap categories** to track: (5) Sylvester inertia,
  (6) Lie group simplicity, (7) Smooth principal bundle,
  (8) Schur test, (9) Clifford Spin(10), (10) `StateT` TM
  decidable.
- **+18 blocked sorrys** to cross-reference (the 20 Mathlib-limited
  of 26 open, minus the 2 already tracked).
- **Active upstream PR pointers:** Degenne arXiv:2511.20118 for
  Gap 4; Mathlib TODO in `InnerProductSpace.Spectrum` for Gap 3.
- **Statement bugs** that are *not* Mathlib gaps:
  `constructSpectralPVM_domain_eq`,
  `{Boson,Fermion}NParticleSpace.instCompleteSpace`.

Recommend regenerating `.mathlib-gaps.json` with a wider sweep
(scan all open sorrys' `last_attempt_notes` for "Mathlib",
"blocker", "not in Mathlib", etc.), and adding a
`proposed_axiom` field to each entry pointing to the debt-axiom
recommended above.
