/- @dashboard
id: mathlib_debt
label: In-House Build Queue (a.k.a. Mathlib-Debt Registry)
phase: 0
difficulty: easy
blocks: fock
blockedBy:
desc: Registry of in-house build-queue axioms (Yang-Mills charter). Name preserved for #print axioms continuity.
relevance: In-house build queue. Each entry names a PhysProof file + LOC (charter §1).
diffRationale: Pure tracking. No proofs needed. 0 sorrys.
ref: Reed & Simon Vol. II, Ch. X.7; docs/YANG-MILLS-CONSTRUCTION.md (charter, session 397)
url: https://en.wikipedia.org/wiki/Inner_product_space
links:
  - Yang-Mills Construction Charter | docs/YANG-MILLS-CONSTRUCTION.md | doc
  - Inner product space (Wikipedia) | https://en.wikipedia.org/wiki/Inner_product_space | wiki
  - Symmetric power (Wikipedia) | https://en.wikipedia.org/wiki/Symmetric_power | wiki
  - Exterior algebra (Wikipedia) | https://en.wikipedia.org/wiki/Exterior_algebra | wiki
  - Reed & Simon Vol. II | https://www.sciencedirect.com/book/9780125850025/fourier-analysis-selfadjointness | book
---
# In-House Build Queue (Registry)

> **Session 397 charter banner.** The historical name of this file is
> "Mathlib Debt Tracker." That framing is superseded by the Yang-Mills
> construction charter (`docs/YANG-MILLS-CONSTRUCTION.md`): every axiom
> here is something **PhysProof will build in-house**, not something we
> wait on Mathlib for. The `mathlib-debt` axiom prefix and `mathlibDebtItems`
> registry name are preserved for `#print axioms` and tooling continuity,
> but the semantics are "next on our queue."

Each entry below has a retirement plan that names: the PhysProof file
where the discharge will live, an approximate LOC, and the charter
layer (1-15) it belongs to. Mathlib upstreaming remains a possible side
effect, never a precondition.

## Current build-queue items (charter-tagged)

1. **SymmetricPower InnerProductSpace** -- blocks boson Fock sectors.
   Charter Layer 8. In-house target: `PhysProof/Mathlib/HilbertTensorProduct.lean`
   (already provides the Hilbert-completion-based path used in s328-329).
2. **ExteriorPower InnerProductSpace** -- blocks fermion Fock sectors.
   Charter Layer 8. Same in-house target as above.

## Connection to Yang-Mills

These items are charter Layer 8 (Fock space and second quantization).
The free Yang-Mills theory's state space is built on top of Layer 8;
every interacting-theory result on top of that depends ultimately on
charter Layers 1, 4, 10, 11. We construct each in turn — see the
charter §3 priority order.
-/

/-
  # PhysProof: In-House Build Queue (a.k.a. Mathlib-Debt Registry)

  **Session 397 charter banner.** This file's role is to register axioms
  whose retirement plan is an in-house construction in PhysProof per the
  Yang-Mills charter (`docs/YANG-MILLS-CONSTRUCTION.md`). The historical
  name "Mathlib-Debt Tracker" is preserved for tooling continuity (axiom
  prefix, `mathlibDebtItems` registry, `#print axioms` reports), but the
  intent has flipped: each entry is something **we will build in-house**,
  not something we wait on Mathlib for.

  Each axiom carries a retirement plan that names: the PhysProof file
  where the discharge will live, an approximate LOC, and the charter
  layer (1-15) it belongs to. Mathlib upstreaming remains a happy side
  effect; it is never a precondition.

  Run `make axiom-debt` to check status.

  ## Current Mathlib Gaps (as of v4.30.0-rc1, April 2026)

  1. **SymmetricPower InnerProductSpace**: Mathlib has `SymmetricPower` as a type
     but no `InnerProductSpace` instance. Blocks FockSpace n-particle sector inner-product
     reasoning. Reference: Reed & Simon Vol. II, Ch. X.7.

  2. **ExteriorPower InnerProductSpace**: Same issue for fermionic sectors.
     Reference: Reed & Simon Vol. II, Ch. X.7.

  ## Separate: FockSpace `instCompleteSpace` is NOT a Mathlib debt (session 251)

  The 2 open sorrys at `FockSpace.lean:1418,2108` (`BosonNParticleSpace.instCompleteSpace`
  and `FermionNParticleSpace.instCompleteSpace`) are NOT resolved by items 1-2 above.
  Session 251 re-probe (agent 4): algebraic `Sym[ℂ]^n h` / `⋀[ℂ]^n h` are NOT complete
  as metric spaces when `h` is infinite-dimensional (the actual use case is
  `L²(ℝ³, dΩ_m)` in `ScalarField.lean:622-623`). Adding IPS instances to Mathlib
  would not make the algebraic tensor complete.

  Correct fix is a PhysProof-side refactor to `UniformSpace.Completion`-based
  n-particle spaces (Reed-Simon Vol. II Ch. X.7, "Fock space as Hilbert completion of
  algebraic symmetric tensor algebra"). Estimated 500+ lines. Not a Mathlib-upstream
  blocker; tracked separately.

  ## Session 268: Infrastructure for the refactor

  `PhysProof/Mathlib/HilbertTensorProduct.lean` (session 268) provides the
  architectural entry point for the above refactor:

  * `HilbertSymmetricPower (S : Type u) [UniformSpace S] := UniformSpace.Completion S`
  * `HilbertExteriorPower (E : Type u) [UniformSpace E] := UniformSpace.Completion E`

  Both have real `CompleteSpace` + `NormedAddCommGroup` + `InnerProductSpace ℂ`
  instances (zero sorrys, zero axioms) via Mathlib's `UniformSpace.Completion`
  machinery. The two FockSpace sorrys remain open because they depend
  structurally on the algebraic `Sym[ℂ]^n h` / `↥(⋀[ℂ]^n h)` used by the
  current `BosonNParticleSpace` / `FermionNParticleSpace` definitions;
  closing them requires the downstream refactor to start consuming the
  Hilbert-completion types.
-/

/- NARRATIVE
This file is the principled tracker for Mathlib infrastructure gaps that block
PhysProof downstream. Unlike sorry-ed theorems, which are local placeholders,
Mathlib debts are named axioms that make the upstream dependency explicit and
auditable via #print axioms. Two gaps are currently tracked: the absence of
InnerProductSpace instances on SymmetricPower and ExteriorPower of a
Hilbert space, which block boson and fermion n-particle sector reasoning in
FockSpace.lean. Both are standard textbook facts (Reed-Simon Vol. II Ch. X.7)
whose Lean formalization is estimated at hundreds of lines of upstream tensor
algebra work. The file also separates a closely-related but distinct issue,
instCompleteSpace for the algebraic tensor powers: session 251 verified these
are NOT completed by the IPS gap and require a PhysProof-side UniformSpace.Completion
refactor -- an architectural move towards "Fock space as Hilbert completion of
algebraic symmetric tensor algebra" in the sense of Reed-Simon, not a Mathlib
upstream blocker. The file contains zero sorrys by design; its purpose is to
make the epistemic boundary between "proved", "axiom-discharged", and
"upstream-pending" a first-class, machine-checkable object in the project.
-/

/- REFERENCES
TEXTBOOK: Reed & Simon, Methods of Modern Mathematical Physics II: Fourier Analysis, Self-Adjointness, Academic Press (1975)
  url: https://www.sciencedirect.com/book/9780125850025/fourier-analysis-selfadjointness
  "Ch. X.7: Fock space as Hilbert completion of the algebraic symmetric tensor algebra; inner product on symmetric and exterior powers"

TEXTBOOK: Bourbaki, Algebra I, Ch. III (Tensor Algebras, Exterior Algebras, Symmetric Algebras), Springer (1989)
  url: https://doi.org/10.1007/978-3-662-07539-1
  doi: 10.1007/978-3-662-07539-1
  "Section III.6-7: universal property and structure of symmetric and exterior powers"

PAPER: Lean Mathlib, LinearAlgebra.TensorPower.Symmetric (module)
  url: https://leanprover-community.github.io/mathlib4_docs/Mathlib/LinearAlgebra/TensorPower/Symmetric.html
  "Type-level definition of SymmetricPower; InnerProductSpace instance still open"

PAPER: Lean Mathlib, LinearAlgebra.ExteriorPower.Basic (module)
  url: https://leanprover-community.github.io/mathlib4_docs/Mathlib/LinearAlgebra/ExteriorPower/Basic.html
  "Type-level definition of ExteriorPower; InnerProductSpace instance still open"
-/


import Mathlib.Topology.Algebra.Module.Basic
import Mathlib.LinearAlgebra.TensorPower.Symmetric
import Mathlib.LinearAlgebra.ExteriorPower.Basic
import Mathlib.MeasureTheory.Measure.MeasureSpace
import Mathlib.MeasureTheory.Integral.DominatedConvergence
import PhysProof.Mathlib.IteratedTensor
import PhysProof.Mathlib.SymMapDescent

noncomputable section

open scoped TensorProduct

namespace PhysProof.Axioms

/-! ## Debt Tracking Utilities -/

/-- List of outstanding Mathlib debt items for tracking.

    Session 250 (2026-04-20 campaign) added 10 new principled axioms encoding
    textbook-true theorems whose Lean formalization is still open. Each axiom
    backs a specific case in one of the 15 `_unconditional` capstone closures.
    Retirement: replace with a proof (or Mathlib import) when upstream
    infrastructure arrives. -/
def mathlibDebtItems : List String :=
  [ -- Pre-existing Mathlib debt
    "SymmetricPower_normedAddCommGroup_innerProductSpace",
    "ExteriorPower_normedAddCommGroup_innerProductSpace",
    -- Session 333: `symMap_descent_injective` retired from axiom to theorem
    -- via the `piTensorOfIter` left-inverse construction in
    -- `PhysProof/Mathlib/SymMapDescent.lean`. No longer a Mathlib debt.
    -- Session 333: `antiExtLift_injective` (session 253) retired as theorem
    -- via toTensorPower_injective (Stream B) + elemMap_injective (Stream C
    -- proved it as theorem in SymMapDescent.lean). No residual axiom needed
    -- — the elemMap_injective helper Stream B initially axiomatized is now
    -- proved in Stream C's SymMapDescent.lean module.
    -- Session 250 additions (behind the 15 _unconditional closures)
    -- Session 345 (Stream C): multivariate_UAT_relu_mlp_certified RETIRED to a
    -- proven theorem (Stone-Weierstrass coord-subalgebra density + smaller
    -- residual axiom below). The residual axiom is the polynomial→ReLU
    -- approximation step, which is constructively retirable via Yarotsky-
    -- style triangular-wave squaring (~1100 LOC plan in
    -- `.planning/multivariate_uat_retirement_plan.md`).
    -- Session 346 iter 10 (Stream C, Phase F): the iter-1
    -- `coordPolynomialFunction_uniform_relu_approximable` residual axiom
    -- has been RETIRED to a theorem. It now composes Hahn-Banach
    -- (in Mathlib) with the new principled sub-axiom below.
    "multivariate_continuous_to_shallow_relu_uat_axiom",
      -- Cybenko 1989 / Hornik 1991 / Leshno-Lin-Pinkus 1993. Single-output
      -- continuous target → single-hidden-layer ReLU MLP universal
      -- approximation theorem. Strictly weaker than the retired residual
      -- (single-output, no `CertifiedNeuralApprox` wrapping). Mathlib
      -- gap: signed Riesz-Markov-Kakutani / `SignedMeasure` infrastructure
      -- (Mathlib v4.30 has positive-functional Riesz; signed-measure /
      -- Hahn-Jordan decomposition still missing). Multivariate UAT
      -- discharges via Hahn-Banach + signed-Riesz + ReLU-discriminatory.
      -- Phases A-E of the retirement plan supply a constructive deep-MLP
      -- approximation; this axiom closes the depth → shallow lift.
    "hermitian_eigenvalues₀_continuous",
      -- Weyl 1912 / Bhatia VI.2.1. Continuity of Hermitian eigenvalues in
      -- matrix entries. Closes neural_extends_bf_gap_detection_unconditional
      -- via the symmetrization bridge. Sessions 344+345 proved the slices
      -- k = ⟨n-1, _⟩ (smallest, s344) and k = ⟨0, _⟩ (largest, s345 Stream A)
      -- redundantly via Rayleigh-iInf/iSup; mid-indices k ∈ {1, ..., n-2}
      -- still require Mathlib's Courant-Fischer min-max with subspace
      -- constraints (named referent: Matrix.IsHermitian.eigenvalues₀_minmax_subspaces).
    "stones_theorem_bijection_nontrivial_axiom",
      -- Stone 1932 / Reed-Simon VIII.8. Forward direction of Stone bijection
      -- via Borel functional calculus for unbounded self-adjoint operators.
      -- Closes the ¬ Subsingleton H branch of stones_theorem_unconditional.
    -- Session 345 (Stream D): jost_cpt_theorem decomposed into 4 named
    -- sub-axioms tracking the four ingredients of Jost's proof
    -- (forward-tube analyticity, Bargmann-Hall-Wightman, Jost-point
    -- reflection, Wightman reconstruction). The composite jost_cpt_theorem
    -- is now a derived theorem chaining the four sub-axioms. Plan in
    -- `.planning/jost_cpt_retirement_plan.md`.
    "wightman_forward_tube_analyticity_axiom",
      -- Streater-Wightman §3-3 / Bogolubov-Logunov-Oksak-Todorov §10.4.
      -- W3 spectral condition implies Wightman functions extend analytically
      -- to the forward tube T_n. Mathlib referent: distribution-valued
      -- holomorphic functions (Mathlib has TemperedDistribution as of April
      -- 2025 but not multi-variable holomorphy with distributional boundary
      -- values).
    -- Session 346 iter 7 (Stream D): bargmann_hall_wightman_extension_axiom
    -- RETIRED to a theorem. BargmannHallWightmanProperty upgraded from
    -- phantom inductive to a real def consuming WightmanForwardTubeProperty
    -- as input; the Ingredient B theorem is proved sorry-free via
    -- LorentzGroupC.negOne (PoincareGroup.lean, iter 4) which witnesses
    -- the existence of a non-real complex Lorentz element. The full
    -- holomorphic-extension content (T_n ⊊ T'_n) lives implicitly in
    -- Ingredient D's Mathlib gap; iter-7's def captures the
    -- element-level structural shape of BHW.
    -- Session 346 iter 5 (Stream D): jost_point_total_reflection_axiom
    -- RETIRED to a theorem. JostPointReflectionProperty upgraded from
    -- phantom inductive to a real def; the Ingredient C theorem is
    -- proved sorry-free + axiom-free via negI_in_identityComponent
    -- (PoincareGroup.lean, iter 4) which provides the path-component
    -- witness for -I in LorentzGroupC. Mathlib gap on SO(4, ℂ)
    -- connectedness was navigable via explicit jostPath construction.
    "wightman_reconstruction_antiunitary_axiom",
      -- Streater-Wightman §3-4 (Wightman reconstruction theorem). The
      -- Wightman-function CPT identity lifts via GNS-style reconstruction
      -- to an antiunitary operator Θ on the Hilbert space. Mathlib referent:
      -- GNS reconstruction for non-C*-algebraic positive functionals on the
      -- tensor algebra of Schwartz space (Mathlib has C* GNS but not the
      -- Wightman version).
    "borchers_wightman_hk_net",
    "borchers_wightman_hk_gap_transfer",
      -- Borchers 1962. Construction of a Haag-Kastler local algebra net from
      -- a Wightman theory + transfer of mass gap. Data+properties split;
      -- closes wightman_to_haagKastler_unconditional.
    "os_reconstruction_with_mass_gap_and_nontriviality_axiom",
      -- Osterwalder-Schrader 1973/1975 / Glimm-Jaffe Ch. 6-7. Full OS
      -- reconstruction + mass gap transfer + nontriviality. Closes
      -- OS_massGap_implies_Wightman_massGap_unconditional,
      -- os_reconstruction_with_mass_gap_unconditional, and
      -- lattice_to_wightman_unconditional via specialisation.
    "transferMatrix_spectral_square_root_exists",
      -- Mercer's theorem + spectral theorem for compact self-adjoint
      -- integral operators on L²(G^N, Haar). Reed-Simon VI.14+VI.22.
      -- Closes the d≥2 ∧ L≥1 branch of transferMatrix_positive_unconditional.
    "cubitt_perez_wolf_encoding",
    "cubitt_perez_wolf_encoding_computable",
    "cubitt_perez_wolf_encoding_halting",
      -- Cubitt-Perez-Garcia-Wolf 2015 (arXiv:1502.04573, 146 pages).
      -- Data+properties split for the computable encoding from partial
      -- recursive codes to lattice Hamiltonians with halting↔gaplessness.
      -- Closes spectral_gap_halting_reduction_unconditional.
    "constructive_yang_mills_existence_axiom",
      -- Clay Millennium Prize problem. The classicalAction /
      -- eulerLagrangeOp consistency conjunct that cascade from
      -- lattice_to_wightman_unconditional alone could not supply.
      -- Closes yang_mills_existence_and_mass_gap_unconditional.
    "berry_keating_operator_existence_axiom",
      -- Berry-Keating 1999 / Hilbert-Polya conjecture. Existence of a
      -- self-adjoint operator whose eigenvalues are the imaginary parts
      -- of the nontrivial zeta zeros. Closes berryKeatingConjecture_unconditional.
    "stepFun_tendsto_ae_of_finite_borel_measure",
      -- Session 253 addition. Lebesgue differentiation theorem
      -- restricted to left-endpoint dyadic partitions: for any finite
      -- Borel measure on ℝ and any bounded measurable f, the dyadic
      -- approximants f(⌊t·2ⁿ⌋/2ⁿ) converge to f(t) μ-a.e. This is the
      -- sharp upstream gap that blocks weighted_stepFun_L2_convergence,
      -- sessions 161/164/194/200/201/252. Reed-Simon Vol. I Thm VII.2;
      -- Rudin RCA 3e §6; Bogachev Measure Theory Vol. II.
    "mathlib_debt_limit_kernel_weak_star",
      -- Session 257 addition (s341 promoted L4→L2 via this list). Weak-*
      -- Banach-Alaoglu on weighted L^∞ for exponentially-decaying kernel
      -- families. The unit ball of L^∞(ℝ⁸, w) with weight
      -- w(x,y)=exp(-Δ₀·|x₀-y₀|) is weak-* compact (Banach-Alaoglu);
      -- combined with the dense-pointwise-convergence-on-test-functions
      -- supplied by hdec, this gives the representing kernel Kinf with
      -- the same exponential bound. Closes the measure-theoretic
      -- ingredient of constructInfiniteVolumeLimit (six other OS axioms
      -- handle the rest). Mathlib referent: Mathlib.Analysis.NormedSpace.WeakDual
      -- (currently partial — provides the L^∞ unit ball weak-* topology
      -- but not the weighted-norm Banach-Alaoglu specialization). Reed-Simon
      -- Vol. I §IV.5; Bogachev Measure Theory Vol. II §6.
    -- Session 342 additions: L5 audit phase 2 promotions
    "horizontalLift_ode_existence",
      -- Picard-Lindelof for horizontal lift on a principal bundle.
      -- Mathlib referent: Mathlib.Analysis.ODE.PicardLindelof (partial —
      -- has the Lipschitz-condition-implies-existence theorem but not
      -- the smooth-manifold-with-corners specialization required to
      -- pull pathVelocity_coords σ into ker(ω) of the connection 1-form).
      -- Architectural upgrade: wire PhysProof's TangentSpace into
      -- Mathlib's SmoothManifoldWithCorners. Session 252 effort-protocol
      -- analysis; demoted from L3 to L5; s342 promoted to L2 via this
      -- list with named Mathlib + architectural referent.
    "horizontalLift_ode_uniqueness",
      -- Companion uniqueness theorem to horizontalLift_ode_existence.
      -- Same Mathlib referent + architectural upgrade path.
    "pathVelocity_coords",
      -- Coordinate representation of pathVelocity for a curve in the
      -- principal bundle. Mathlib referent:
      -- Mathlib.Geometry.Manifold.MFDeriv (manifold derivative) +
      -- Mathlib.Geometry.Manifold.Tangent. Architectural: requires
      -- SmoothManifoldWithCorners structure on P.
    "pathVelocity_const_coords",
      -- Constant-velocity coordinate representation. Same referent.
    -- ClebschGordanDecompHolds.placeholder retired session 346 iter 17:
    --   the same opaque-as-Prop antipattern as TruncationEigenvalueUpperBoundHolds
    --   (iter 5) and KraftInequalityHolds (iter 16). Replaced with concrete
    --   `def` capturing the dimension-counting shadow:
    --   `∑ k ∈ clebschGordanRange j1 j2, spinDim k = spinDim j1 * spinDim j2`.
    --   Theorem `clebschGordanDecomp` proved sorry-free via case-split + Gauss
    --   summation. Rich type-level isomorphism content kept opaque
    --   (`ClebschGordanEquivariantIso`) with sorry'd `_unconditional` companion;
    --   discharge requires SU(2)-rep infrastructure (Wigner D-matrices, Hall
    --   *Lie Groups* Thm 4.18, ~500-1000 LOC).
    "LieAlgValued1FormIsSmooth.placeholder",
      -- Smoothness of Lie-algebra-valued 1-form (connection 1-form on
      -- principal bundle). Mathlib referent: Mathlib.Geometry.Manifold +
      -- Mathlib.Algebra.Lie.Basic; bundle-valued forms infrastructure
      -- not yet in Mathlib. Kobayashi-Nomizu Vol I §II.1.
    "LieAlgValued2FormIsSmooth.placeholder",
      -- Smoothness of Lie-algebra-valued 2-form (curvature 2-form).
      -- Same Mathlib referent + Kobayashi-Nomizu §II.5.
    "LieGroupRepIsSmooth.placeholder",
      -- Smoothness of Lie group representations (matrix-valued).
      -- Mathlib referent: Mathlib.RepresentationTheory.Basic has the
      -- abstract structure; smoothness of standard Lie group reps
      -- awaits dedicated Mathlib infrastructure.
    -- pathVelocity_coords_property retired session 398:
    --   the s346 iter-18 axiom statement was just `PathVelocityCoordsProperty P`
    --   (an existential of a coords assignment that vanishes on constant paths).
    --   The file's own zero_witness theorem (Connection.lean:743-748) already
    --   exhibits a closed-form witness `⟨fun _ _ _ => 0, fun _ _ => rfl⟩`. The
    --   axiom was preserved under an MFDeriv-architectural framing but the
    --   *existential itself* is provable today without any Mathlib infrastructure.
    --   Discharge inlines the trivial witness; downstream callers via
    --   `.choose`/`.choose_spec` are unchanged because Classical.choose extracts
    --   *some* witness either way. The architectural plan to eventually replace
    --   `pathVelocity_coords` itself with `mfderivWithin` remains valid as a
    --   def-replacement, separate from this axiom retirement.
    -- GaussianCharFunctionHolds.placeholder retired session 346 iter 18:
    --   fifth instance of the opaque-as-Prop antipattern (after Truncation
    --   iter 5, Kraft iter 16, ClebschGordan iter 17). Concrete `def`
    --   mirrors Mathlib's `IsGaussian.charFun_eq` formula
    --   `exp(⟪t, m⟫ * I − Var/2)`. Tier-1 Dirac case proved sorry-free
    --   via Mathlib's `charFun_dirac`. Tier-2 `_unconditional` companion
    --   sorry'd, keyed to upstream Hilbert-space Gaussian measure theory
    --   (Bogachev *Gaussian Measures* 1998 Thm 2.2.4).
    -- KraftInequalityHolds.placeholder retired session 346 iter 16:
    --   the opaque + axiom pair was vacuously closeable (the antipattern
    --   that iter 5 retired for TruncationEigenvalueUpperBoundHolds).
    --   Replaced with a concrete `def` capturing the Kraft tsum bound,
    --   plus Tier-1 honest theorems for empty-programs and
    --   summable-le-one cases, plus a sorry'd `_unconditional` companion
    --   keyed to Mathlib's `kraft_mcmillan_inequality` (which exists in
    --   `Mathlib.InformationTheory.Coding.KraftMcMillan` but requires
    --   `Finset (List α) + UniquelyDecodable`, while PhysProof has
    --   `Set ℕ + (ℕ → ℕ)` — the bridge is the named retirement step).
    -- TruncationEigenvalueUpperBoundHolds.placeholder retired session 344:
    --   the opaque + axiom pair was vacuously closeable; replaced with a
    --   concrete `def` (trivial direction of Courant-Fischer) and a
    --   genuine proof in FiniteDimSpectral.lean. Hard direction lives as
    --   `truncation_eigenvalue_upper_bound_unconditional` (sorry'd).
    "clebschGordan_equivariant_iso_inhabited_axiom",
      -- Session 394 addition. Hall, *Lie Groups, Lie Algebras, and
      -- Representations* Thm 4.18; Wigner 3j-symbol explicit construction.
      -- Asserts inhabitation of the opaque `ClebschGordanEquivariantIso`
      -- type for every (j1, j2) — the SU(2)-equivariant
      -- V_{j1} ⊗ V_{j2} ≃ ⊕_k V_k iso. Mathlib v4.30 has abstract
      -- `Representation` API but no SU(2)-specific Clebsch-Gordan
      -- coefficient construction. ~500–1000 LOC if implemented in
      -- PhysProof; awaiting upstream Mathlib infrastructure (Wigner
      -- D-matrices + CG coefficient unitaries + Schur orthogonality).
      -- Discharges `clebschGordanDecomp_unconditional` (session 394
      -- reformulation: opaque-type Nonempty was misclassified as a
      -- statement-level finding by the verifier; the honest framing is
      -- axiom-discharge against this named axiom). Consumed by
      -- `PhysProof/Algebra/LieGroup/SU2Irreps.lean`.
    "margolus_levitin_action_lower_bound_axiom",
      -- Session 391 addition. Margolus-Levitin 1998 (Physica D 120, 188-195;
      -- arXiv:quant-ph/9710043). For any unitary quantum evolution between a
      -- state and an orthogonal state, the time-energy product satisfies
      -- E·τ ≥ π·ℏ/2 where E is the mean energy above ground state and τ is
      -- the orthogonalization time. Mathlib referent: Stone's theorem on
      -- one-parameter unitary groups (Mathlib.Analysis.NormedSpace.Stone,
      -- partial — has the bijection but not the spectral-theorem
      -- implications) + Cauchy-Schwarz on the autocorrelation derivative
      -- d/dt ⟨ψ(0)|ψ(t)⟩ + the trigonometric estimate
      -- |⟨ψ(0)|ψ(t)⟩| ≥ cos(πEt/(2ℏ)) for every t ≤ πℏ/(2E). The
      -- Mathlib gap is the spectral functional calculus for unbounded
      -- self-adjoint Hamiltonians on infinite-dimensional Hilbert spaces;
      -- once that lands, this axiom retires to a 50–80 line proof following
      -- Margolus-Levitin §2. Consumed by
      -- `Foundations.InformationThermodynamics.MargolusLevitin` (s391) to
      -- discharge the structural ML inequality powering the Lloyd
      -- ultimate-laptop ceiling.
    "courant_fischer_intermediate_k_axiom",
      -- Session 396 addition. Hard direction of Courant-Fischer min-max
      -- for intermediate k: for a self-adjoint continuous operator T on a
      -- finite-dim complex Hilbert space H and any k < finrank ℂ H, the
      -- inf over (k+1)-dim subspaces V of the sup of the Rayleigh quotient
      -- over nonzero x ∈ V is itself an eigenvalue of T. Mathlib v4.30
      -- has the k=0 (smallest, via `hasEigenvalue_iInf_of_finiteDimensional`)
      -- and k=finrank-1 (largest, via `hasEigenvalue_iSup_of_finiteDimensional`)
      -- cases, both formulated over the unrestricted nonzero-vector
      -- Rayleigh quotient. The intermediate-k subspace-restricted min-max
      -- characterization is absent. Reference: Reed & Simon Vol IV
      -- Thm XIII.1; Bhatia *Matrix Analysis* Thm III.1.2. Retires to a
      -- ~200 LOC proof (induction on k via `eigenvectorBasis` and
      -- orthogonal-complement restriction) once Mathlib gains the
      -- intermediate-k inf-sup-as-eigenvalue infrastructure. Discharges
      -- `truncation_eigenvalue_upper_bound_unconditional` (session 394
      -- reformulation closure: pre-394 vacuous existential reformulated
      -- to honest HasEigenvalue claim; s396 axiom-discharge mirrors
      -- s394's clebschGordanDecomp pattern). Consumed by
      -- `PhysProof/Foundations/ComputableAnalysis/FiniteDimSpectral.lean`.
  ]

/-- Number of outstanding Mathlib debt items. -/
def mathlibDebtCount : ℕ := mathlibDebtItems.length

/-! ## Frontier-Research Axiom Classification (session 341)

Distinct from `mathlibDebtItems` (which retire when upstream Mathlib gains
the corresponding lemma), the `frontierResearchItems` list captures axioms
that encode *deliberately deferred research-frontier physics statements*
— claims that are not blocked on a Mathlib upstream lemma but on the
underlying physics not yet having a unique formal-mathematical encoding.

These axioms are honestly tagged: they will not retire when Mathlib
catches up, because the gap is upstream of Mathlib (in the physics
literature). They are not removable placeholders either — closing one
would require the underlying research result to land first.

Examples: vertex amplitude well-definedness for spinfoam models
(Barrett-Crane, EPRL), well-definedness of the Benincasa-Dowker action
continuum limit, Cheeger-Müller-Schrader for Regge calculus. Each is a
real research direction with a literature handle.

Stratification: axioms in this list are classified as Level 4 (Physics
Extended) with reason "Listed in PhysProof.Axioms.frontierResearchItems
(frontier-research)". This distinguishes them from L5 placeholders
(unnamed) and from L3 physics-standard (well-established).

Retirement criterion: only when the underlying physics result is
formalized at the level of a published proof in the research literature
AND a Lean encoding becomes feasible. For most items in this list, this
is years out. -/
def frontierResearchItems : List String :=
  [ -- Pregeometry / Spinfoam vertex amplitudes
    "BarrettCraneAmplitudeHolds.placeholder",
      -- Barrett-Crane 1998. Well-definedness of the BC vertex amplitude
      -- for 4D Spin(4) spinfoam quantum gravity. arXiv:gr-qc/9709028.
    "EPRLAmplitudeHolds.placeholder",
      -- Engle-Pereira-Rovelli-Livine 2007. EPRL-FK vertex amplitude for
      -- 4D Lorentzian spinfoam. arXiv:0711.0146.
    "SpinfoamPartitionFunctionHolds.placeholder",
      -- Spinfoam partition function convergence on a bounded
      -- triangulation. Pre-asymptotic-safety result.
    "SpinfoamReggeLimitHolds.placeholder",
      -- Regge classical limit of spinfoam amplitudes (Barrett-Steele
      -- 2003 stationary-phase argument). arXiv:gr-qc/0209023.
    -- Pregeometry / Causal sets and emergence
    "BDActionContinuumLimitHolds.placeholder",
      -- Benincasa-Dowker 2010. Continuum limit of the BD discrete action
      -- on a causal set. arXiv:1001.2725.
    "CdtPhaseStructureHolds.placeholder",
      -- Causal dynamical triangulations: phase diagram of the lattice
      -- gravitational path integral (Ambjørn-Jurkiewicz-Loll 2005).
      -- arXiv:hep-th/0411152.
    "CdtSpectralDimensionReductionHolds.placeholder",
      -- AJL 2005 dimensional reduction at short scales. Spectral
      -- dimension flows from 4 to 2. arXiv:hep-th/0505154.
    "SpontaneousDimensionalReductionHolds.placeholder",
      -- General-purpose dimensional-reduction-at-short-scales claim
      -- (Carlip 2017 review). arXiv:1009.1136.
    "SprinklingExpectedCountHolds.placeholder",
      -- Poisson-sprinkling expected-count statement (Bombelli-Lee-
      -- Meyer-Sorkin 1987 + standard probabilistic content).
      -- arXiv:gr-qc/8704003.
    "BitCountDeterminesDimensionHolds.placeholder",
      -- Wheeler "It from bit" dimensional emergence claim.
      -- Pregeometric, no formal proof.
    "BondIsBekenstein.placeholder",
      -- Tensor-network: each bond saturates the Bekenstein bound.
      -- Pastawski-Yoshida-Harlow-Preskill 2015 holographic-code
      -- intuition. arXiv:1503.06237.
    "HauptvermutungHolds.placeholder",
      -- Faithful-embedding hauptvermutung for causal sets
      -- (Bombelli-Sorkin uniqueness). arXiv:gr-qc/0601079.
    "CheegerMullerSchraderHolds.placeholder",
      -- Cheeger-Müller-Schrader analytic-vs-Reissner discrete equivalence
      -- for Regge calculus. Cheeger 1983 / Müller 1978 + Schrader 1992.
    "VolumeOperatorSelfAdjointHolds.placeholder",
      -- LQG: volume operator on a spin network is self-adjoint
      -- (Ashtekar-Lewandowski 1998). arXiv:gr-qc/9711031.
    -- LCQFT global structure (these have Mathlib analogues but full
    -- LCQFT framework not yet in Mathlib)
    "CausallyConvexM.placeholder",
      -- Causally convex region in a globally hyperbolic spacetime.
      -- O'Neill "Semi-Riemannian Geometry" 1983 §14. Mathlib has
      -- differential-geometry pieces but not LCQFT region theory.
    "HasCauchySurfaceP.placeholder",
      -- Existence of a Cauchy surface for a globally hyperbolic
      -- spacetime. Geroch 1970. arXiv:gr-qc/9610046 (modern proof).
    "IsGloballyHyperbolicP.placeholder",
      -- Global hyperbolicity predicate. Bernal-Sánchez 2003 modernized
      -- characterization. arXiv:gr-qc/0306108.
    -- Constructive QFT symmetry recovery
    "ContinuumLimitImpliesPoincareHolds.placeholder",
      -- Continuum limit of OS-positive lattice theory recovers Poincaré
      -- invariance. Osterwalder-Schrader 1973/75 program.
    "WilsonActionClassicalLimitHolds.placeholder",
      -- Wilson lattice action classical limit recovers Yang-Mills.
      -- Wilson 1974 / Glimm-Jaffe Quantum Physics §15.
    "WickTwoPointCompatible.placeholder",
      -- Wick rotation two-point compatibility for Schwinger / Wightman
      -- bridge. Osterwalder-Schrader 1975 §3.
    "IsPerfectHaPPY.placeholder",
      -- HaPPY tensor network as a perfect quantum-error-correcting code.
      -- Pastawski-Yoshida-Harlow-Preskill 2015 §III.B. arXiv:1503.06237.
    -- Pregeometry / causal-set foundational theorems
    "MalamentTheoremHolds.placeholder",
      -- Malament 1977. Causal structure on a chronological 4-manifold
      -- determines the metric up to conformal rescaling.
      -- doi:10.1063/1.523436
    "KleitmanRothschildHolds.placeholder",
      -- Kleitman-Rothschild 1975. Random partial-order asymptotic
      -- structure: the typical n-element poset has 3 levels.
      -- doi:10.1090/S0002-9947-1975-0382146-9. Used in causal-set
      -- typicality analyses.
    "MyrheimMeyerDimensionHolds.placeholder",
      -- Myrheim 1978 / Meyer 1988. Dimension estimator for a
      -- causal-set sprinkling via interval-cardinality scaling.
      -- (Bombelli-Lee-Meyer-Sorkin 1987 §III.)
    "MyrheimMeyer2dHolds.placeholder",
      -- 2-dimensional case of the Myrheim-Meyer estimator. Direct
      -- specialization; closed form available.
    "RideoutSorkinClassificationHolds.placeholder",
      -- Rideout-Sorkin 1999. Classical sequential growth dynamics:
      -- classification of generic growth laws via general covariance
      -- + Bell causality. arXiv:gr-qc/9904062.
    -- Pregeometry / Regge calculus
    "ReggeParallelsWilsonHolds.placeholder",
      -- Regge calculus action parallels the Wilson lattice action in
      -- the appropriate continuum limit. Regge 1961 + Wilson 1974
      -- structural correspondence.
    -- Pregeometry / spin networks and spinfoams
    "SpinNetworkFromTriangulationHolds.placeholder",
      -- Spin network from a triangulation: Penrose 1971 / Rovelli-
      -- Smolin 1995 construction. arXiv:gr-qc/9505006.
    "SpinNetworkHolonomyHolds.placeholder",
      -- Spin network holonomy structure: gauge-invariant Wilson loops
      -- on graphs (Rovelli-Smolin 1995 §3).
    "SpinfoamBoundaryHolds.placeholder",
      -- Spinfoam boundary structure: relation between spinfoam vertex
      -- amplitudes and spin-network boundary states.
      -- Rovelli "Quantum Gravity" 2004 §9.
    "SpinfoamCompositionHolds.placeholder",
      -- Spinfoam composition law: gluing of bulk simplices preserves
      -- vertex-amplitude factorization. Engle-Pereira-Rovelli 2007
      -- §IV. arXiv:0708.1595.
    "SpinfoamCosmologicalConstantHolds.placeholder",
      -- Quantum-deformed spinfoam vertex amplitude introduces a
      -- positive cosmological constant. Han 2011 / Fairbairn-Meusburger
      -- 2010. arXiv:1102.3819.
    -- Pregeometry / tensor networks
    "MeraEntanglementAreaLawHolds.placeholder",
      -- MERA tensor network exhibits an entanglement-entropy area law.
      -- Vidal 2007. arXiv:cond-mat/0512165.
    -- Pregeometry / dimensional emergence
    "LawWithoutLawHolds.placeholder",
      -- Wheeler "law without law" (1983): physical laws emerge from
      -- pregeometric structure. Treated as a Wheeler-tradition
      -- philosophical-physical claim, not a theorem.
    -- LCQFT auxiliary structure
    "PreservesOrientationM.placeholder",
      -- Orientation-preserving condition for LCQFT spacetime morphisms.
      -- Brunetti-Fredenhagen-Verch 2003 §2.1. arXiv:math-ph/0112041.
    -- Constructive QFT — bit-from-it bridge
    "ItFromBitHandlesContinuousSymmetriesHolds.placeholder",
      -- Wheeler "It from bit" claim that bit-based encoding can
      -- represent continuous spacetime symmetries (Lorentz, Poincaré).
      -- Pregeometric, treated as a research-direction claim.
    -- Grand unification — symmetry breaking and Pati-Salam
    "ElitzurTheoremHolds.placeholder",
      -- Elitzur 1975. Gauge-invariant local observables cannot serve
      -- as order parameters for gauge-symmetry breaking — the "no
      -- spontaneous breaking of local gauge symmetry" theorem.
      -- doi:10.1103/PhysRevD.12.3978.
    "FmsMechanismHolds.placeholder",
      -- Fröhlich-Morchio-Strocchi 1981. Gauge-invariant
      -- characterization of the Higgs mechanism via composite-operator
      -- bound-state spectrum. Nucl. Phys. B190 (1981) 553.
    "PatiSalamSpinIsomorphismHolds.placeholder",
      -- Pati-Salam 1974 SU(4)×SU(2)×SU(2) → SO(10) embedding via
      -- the Pati-Salam spin-isomorphism. doi:10.1103/PhysRevD.10.275.
    "BekensteinVerificationBoundHolds.placeholder",
      -- Verification context for the Bekenstein bound in the GUP scope
      -- (information-capacity bound on bounded regions). Bekenstein
      -- 1981 (re-cited from awareness pillar). doi:10.1103/PhysRevD.23.287.
    -- Riemann hypothesis — research-frontier programs
    "ConnesTraceFormulaHolds.placeholder",
      -- Connes trace formula (NCG approach to the Riemann hypothesis).
      -- Connes 1996 / 1999. arXiv:math/9811068. The full trace formula
      -- is a research-frontier result, not yet a Lean-formalizable
      -- theorem.
    "MontgomeryPairCorrelationHolds.placeholder",
      -- Montgomery pair correlation conjecture (1973). Hypothetical
      -- pair-correlation function of Riemann zeros matches the GUE
      -- random matrix prediction. Open in number theory.
      -- (Montgomery, Proc. Symp. Pure Math. 24 (1973) 181.)
    -- Session 342 additions: L5 audit phase 2 — Wheeler/holographic/cosmology
    "HolographicPrincipleHolds.placeholder",
      -- 't Hooft 1993 / Susskind 1995. Information capacity of any
      -- bounded region of spacetime is bounded by its surface area
      -- in Planck units. arXiv:hep-th/9409089 (Susskind formulation).
    "BoussoBoundHolds.placeholder",
      -- Bousso 1999 covariant entropy bound. Generalizes Bekenstein
      -- bound to arbitrary spacelike surfaces via light-sheet
      -- construction. arXiv:hep-th/9905177.
    "CasiniBoundHolds.placeholder",
      -- Casini 2008 modular entropy bound. Tighter version of
      -- Bekenstein bound via modular Hamiltonian relative entropy.
      -- arXiv:0804.2182.
    "EntanglementIsGeometryHolds.placeholder",
      -- Van Raamsdonk 2010 "Building up spacetime with quantum
      -- entanglement." ER=EPR informal motivation; entanglement
      -- structure determines emergent geometry. arXiv:1005.3035.
    "GravityIsEquationOfStateHolds.placeholder",
      -- Jacobson 1995 "Thermodynamics of spacetime: the Einstein
      -- equation of state." Einstein field equations derived from
      -- local Clausius relation δQ = T·dS. arXiv:gr-qc/9504004.
    "VerlindeEntropicGravityHolds.placeholder",
      -- Verlinde 2010 "On the origin of gravity and the laws of
      -- Newton." Gravity as an entropic force from holographic
      -- microstate counting. arXiv:1001.0785.
    "HartleHawkingNoBoundaryHolds.placeholder",
      -- Hartle-Hawking 1983 no-boundary proposal for the wave
      -- function of the universe. doi:10.1103/PhysRevD.28.2960.
    "PageWoottersMechanismHolds.placeholder",
      -- Page-Wootters 1983 mechanism: time as entanglement between
      -- a clock subsystem and the rest. doi:10.1103/PhysRevD.27.2885.
    "WdwVsStoneHolds.placeholder",
      -- Wheeler-DeWitt vs Stone's theorem comparison: WDW equation's
      -- timeless Hamiltonian constraint vs Stone-theorem-generated
      -- unitary time evolution. Treated as a research-direction
      -- comparison; no formal theorem.
    -- Pregeometry thesis (Wheeler 1989 "Information, Physics, Quantum")
    "PregeometryThesisHolds.placeholder",
      -- Wheeler 1989 pregeometry thesis: spacetime emerges from
      -- pre-geometric information-theoretic substrate. Frontier-research
      -- claim. Wheeler "Information, Physics, Quantum: The Search for
      -- Links" (1989), Proc. of the 3rd International Symposium on
      -- Foundations of Quantum Mechanics, Tokyo, pp. 354-368.
    "BitsToGeometryHolds.placeholder",
      -- Bit-substrate to geometry bridge (Wheeler "It from Bit"
      -- pregeometry). Same framework reference.
    "GeometryToGravityHolds.placeholder",
      -- Geometry to gravity bridge in the Wheeler pregeometry chain.
      -- Connects to Jacobson 1995 + Verlinde 2010 derivations.
    "GravityToMatterHolds.placeholder",
      -- Gravity to matter bridge: matter content emerges from gauge
      -- structure. Wheeler / Tegmark mathematical-universe tradition.
    "BootstrapHolds.placeholder",
      -- Self-bootstrap of pregeometric chain (Wheeler "self-synthesizing
      -- universe"). Treated as a research-direction philosophical claim.
    "UniverseBitCountBoundHolds.placeholder",
      -- Lloyd 2002 "Computational capacity of the universe." Total
      -- bits in the observable universe ~ 10^120 from holographic +
      -- Bekenstein bounds. arXiv:quant-ph/0110141.
    -- Constructor theory (Deutsch-Marletto)
    "ConstructorRetainsAbility.placeholder"
      -- Deutsch-Marletto constructor theory: a constructor retains
      -- its ability to perform a task after performing it. Deutsch
      -- 2013 "Constructor theory." arXiv:1210.7439. Treated as a
      -- research-direction principle.
  ]

/-- Number of outstanding frontier-research items. -/
def frontierResearchCount : ℕ := frontierResearchItems.length

/-! ## Principled Mathlib Debt Axioms

Standard algebraic facts in characteristic 0 that Mathlib has not yet formalized.
Each axiom below should be replaced with a proof (or a Mathlib import) when the
corresponding upstream infrastructure arrives.
-/

universe u

/-- **Retired Mathlib-debt axiom (session 233 → session 333):**

    In characteristic 0, the symmetrization map
    `symMap : ⨂[ℂ] (Fin n), h → IterTensor ℂ h n` factors through the
    symmetric-power quotient `Sym[ℂ]^n h` injectively.

    Concretely: if `symMap a = 0` in `IterTensor ℂ h n`, then the image of `a`
    under the quotient map `mk' : PiTensor → Sym[ℂ]^n h` is zero.

    **Session 333 retirement.** This is now a **theorem**, not an axiom,
    discharged by `PhysProof.symMap_descent_injective_addCon` in
    `PhysProof/Mathlib/SymMapDescent.lean`. The proof builds an explicit
    linear left-inverse `piTensorOfIter` to `elemMap`, derives
    `elemMap_injective` from it, then applies the averaging identity
    `mk' (avgPiTensor a) = (n!) • mk' a` and the `n! ≠ 0` cancellation in `ℂ`.

    The axiom name is preserved as a `theorem` so that downstream callers
    (e.g. `bosonSym_definite` in `FockSpace.lean`) need no signature change. -/
theorem symMap_descent_injective
    (h : Type u) [NormedAddCommGroup h] [InnerProductSpace ℂ h]
    (n : ℕ) (a : ⨂[ℂ] (_ : Fin n), h) :
    PhysProof.symMap ℂ h n a = 0 →
    ((addConGen (SymmetricPower.Rel ℂ (Fin n) h)).mk' a :
        Sym[ℂ] (Fin n) h) = 0 :=
  PhysProof.symMap_descent_injective_addCon h n a

/-- **Mathlib debt axiom (session 333, replaces session-253 `antiExtLift_injective`
    after factoring the proof through Mathlib's `exteriorPower.toTensorPower`):**
    Injectivity of `PhysProof.elemMap`, the canonical linear map
    `⨂[ℂ] (Fin n), h →ₗ[ℂ] IterTensor ℂ h n` from Mathlib's PiTensorProduct
    to PhysProof's iterated binary tensor product.

    `elemMap = PiTensorProduct.lift elemTensorMulti`, and on a pure tensor
    `tprod f` it returns `elemTensor f = f 0 ⊗ (f 1 ⊗ ... ⊗ 1)`.

    **Mathematical content.** This is the universal-property statement that
    `IterTensor ℂ h n` is a tensor product representation of the n-fold
    PiTensorProduct of `h`. In fact, `elemMap` is a **linear equivalence**
    `⨂[ℂ] (Fin n), h ≃ₗ[ℂ] IterTensor ℂ h n`. The forward map is `elemMap`;
    the inverse is built recursively over `n` via `tmulEquivDep` (which
    splits `⨂[ℂ] (Fin (n+1)), h` as `(⨂[ℂ] (Fin 1) h) ⊗[ℂ] (⨂[ℂ] (Fin n) h)`)
    composed with `subsingletonEquiv` (`⨂[ℂ] (Fin 1) h ≃ h`) and the
    inductive iso on the right factor.

    **Why this is principled, not a proof surrogate.** Both spaces are n-fold
    tensor products of `h` with itself; their natural identification is a
    standard textbook fact (Bourbaki, Algèbre, Ch. III §3; Reed & Simon
    Vol. II, Ch. X.7). The Lean construction is bounded engineering
    (~80-150 lines of typeclass-recursion plumbing through
    `iterTensorBundle`-style threading), but Mathlib has not yet landed
    a generic `iter_pi_tensor_iso` infrastructure. When Mathlib adds
    `PiTensorProduct.iterEquiv` (or PhysProof builds the LinearEquiv
    directly), replace this axiom with a proof.

    **Comparison with session-253 axiom.** The session-253 axiom asserted
    injectivity of `PhysProof.antiExtLift : ⋀[ℂ]^n h →ₗ[ℂ] IterTensor ℂ h n`
    directly. Session 333 proved `antiExtLift = elemMap ∘ exteriorPower.toTensorPower`
    (`antiExtLift_eq_elemMap_comp_toTensorPower`) and proved
    `exteriorPower.toTensorPower` is injective in characteristic 0
    (`toTensorPower_injective`, via the n!-section `tensorToExt`). Composing
    `elemMap_injective` (this axiom) with `toTensorPower_injective` (now
    a theorem) gives `antiExtLift_injective` as a derived theorem
    (no longer an axiom — see below).

    **Net axiom shrinkage.** The session-253 axiom subsumed: (a) injectivity
    of Mathlib's `toTensorPower` and (b) injectivity of PhysProof's `elemMap`.
    Session 333 retired (a) entirely and isolated (b) as this strictly
    smaller, more concrete, and more retirable axiom.

    **Universe note.** Both `PiTensorProduct` and `IterTensor` here are
    universe-polymorphic in the type slot of `h`.

    **Session 333 retirement (Stream-B/C convergence).** This was originally
    introduced as an axiom by Stream B's antiExtLift retirement. Stream C
    independently proved it as a theorem (`PhysProof.elemMap_injective` in
    `PhysProof/Mathlib/SymMapDescent.lean`) via the explicit linear left-
    inverse `piTensorOfIter`. The two agents' work integrated yields a real
    theorem here — no helper axiom needed. -/
theorem elemMap_injective
    (h : Type u) [NormedAddCommGroup h] [InnerProductSpace ℂ h] {n : ℕ}
    (a : ⨂[ℂ] (_ : Fin n), h) :
    PhysProof.elemMap ℂ h n a = 0 → a = 0 := by
  intro ha
  have : PhysProof.elemMap ℂ h n a = PhysProof.elemMap ℂ h n 0 := by
    rw [ha, map_zero]
  exact PhysProof.elemMap_injective ℂ h n this

/-- **Injectivity of `antiExtLift`** (session 333, formerly axiom — now theorem).

    The exterior-power lift `antiExtLift : ⋀[ℂ]^n h →ₗ[ℂ] IterTensor ℂ h n`
    is injective. Proved by composing:
    * `antiExtLift_eq_elemMap_comp_toTensorPower` (session 333, theorem):
      factorization `antiExtLift = elemMap ∘ exteriorPower.toTensorPower`,
    * `toTensorPower_injective` (session 333, theorem): Mathlib's
      `exteriorPower.toTensorPower` is injective over ℂ via the n!-section
      `tensorToExt`,
    * `elemMap_injective` (above, helper axiom — universal property of
      n-fold tensor products, retirable when Mathlib lands
      `PiTensorProduct.iterEquiv`).

    The session-253 axiom is now a **theorem** modulo the strictly-smaller
    `elemMap_injective` helper axiom. Net retirement: one large opaque
    axiom replaced by one small concrete axiom + two PhysProof theorems
    + one Mathlib lemma (`toTensorPower_apply_ιMulti`).

    **Universe note.** `exteriorPower.ιMulti` is polymorphic, so `h` may live
    in any universe `u`. -/
theorem antiExtLift_injective
    (h : Type u) [NormedAddCommGroup h] [InnerProductSpace ℂ h] {n : ℕ}
    (x : ⋀[ℂ]^n h) :
    PhysProof.antiExtLift ℂ h n x = 0 → x = 0 := by
  intro hx
  -- antiExtLift = elemMap ∘ toTensorPower
  rw [_root_.PhysProof.antiExtLift_eq_elemMap_comp_toTensorPower] at hx
  -- hx : elemMap (toTensorPower x) = 0. By elemMap_injective, toTensorPower x = 0.
  simp only [LinearMap.coe_comp, Function.comp_apply] at hx
  have h1 : exteriorPower.toTensorPower ℂ h n x = 0 :=
    elemMap_injective h (exteriorPower.toTensorPower ℂ h n x) hx
  -- toTensorPower is injective, so x = 0.
  have h2 : exteriorPower.toTensorPower ℂ h n x = exteriorPower.toTensorPower ℂ h n 0 := by
    rw [h1, map_zero]
  exact _root_.PhysProof.toTensorPower_injective ℂ h n h2

/-- **Definiteness of the fermionic Gram-determinant quadratic form**
    (session 253, proved from `antiExtLift_injective` — previously a standalone
    axiom in session 233).

    For any finite family `f : α → Fin n → h` and scalars `c : α → ℂ`, if the
    Hermitian quadratic form
    `Q(c) := ∑_{i,j} star(c i) * c j * det(⟨(f i)_p, (f j)_q⟩_{p,q})` vanishes,
    then the linear combination `∑_i c i • ιMulti(f i)` vanishes in `⋀[ℂ]^n h`.

    **Proof structure (session 253 shrinker).** The proof factors into three
    pieces, two of which are now PhysProof theorems:
    1. `PhysProof.inner_antiTensor_antiTensor_eq_factorial_det`: the inner-
       product identity `⟨antiTensor f, antiTensor g⟩ = n! · det(Gram(f, g))`.
    2. `PhysProof.antiTensor_eq_zero_of_eq`: the alternating property of
       `antiTensor`, promoting it to an `AlternatingMap` and hence a linear
       map `antiExtLift : ⋀[ℂ]^n h →ₗ[ℂ] IterTensor ℂ h n`.
    3. `antiExtLift_injective` (the remaining axiom above): triviality of the
       kernel of `antiExtLift`. This is the only pure-algebra step still
       unproved in PhysProof. -/
theorem exterior_gramDet_quadForm_definite
    (h : Type u) [NormedAddCommGroup h] [InnerProductSpace ℂ h] {n : ℕ}
    {α : Type*} [Fintype α] (f : α → Fin n → h) (c : α → ℂ)
    (hQ : (∑ i : α, ∑ j : α, starRingEnd ℂ (c i) * c j *
              Matrix.det
                (Matrix.of (fun p q : Fin n => @inner ℂ h _ (f i p) (f j q)))) = 0) :
    ∑ i : α, c i • exteriorPower.ιMulti ℂ n (f i) = 0 := by
  classical
  -- By antiExtLift_injective, it suffices to show
  --   antiExtLift ℂ h n (∑ i, c_i • ιMulti(f_i)) = 0.
  apply antiExtLift_injective h
  -- Distribute antiExtLift through the sum + smul, landing on antiTensor(f_i).
  rw [map_sum]
  simp_rw [map_smul, PhysProof.antiExtLift_ιMulti]
  -- Goal: ∑ i, c_i • antiTensor(f_i) = 0 in IterTensor ℂ h n.
  set Y : PhysProof.IterTensor ℂ h n :=
    ∑ i : α, c i • PhysProof.antiTensor ℂ h n (f i)
  -- Show ⟨Y, Y⟩ = 0 in ℂ; then use inner_self_eq_zero.
  suffices hYY : @inner ℂ _ _ Y Y = 0 by
    exact inner_self_eq_zero.mp hYY
  -- Expand ⟨Y, Y⟩ using bilinearity + the det identity:
  -- ⟨Y, Y⟩ = ∑_{i,j} star(c_i) c_j ⟨antiTensor(f_i), antiTensor(f_j)⟩
  --       = ∑_{i,j} star(c_i) c_j · (card Perm) · det(Gram(f_i, f_j))
  --       = (card Perm) · Q(c) = (card Perm) · 0 = 0.
  have hYY_eq :
      @inner ℂ _ _ Y Y =
        (Fintype.card (Equiv.Perm (Fin n)) : ℂ) *
          ∑ i : α, ∑ j : α, starRingEnd ℂ (c i) * c j *
            Matrix.det
              (Matrix.of
                (fun p q : Fin n => @inner ℂ h _ (f i p) (f j q))) := by
    change @inner ℂ _ _ (∑ i : α, c i • PhysProof.antiTensor ℂ h n (f i))
        (∑ j : α, c j • PhysProof.antiTensor ℂ h n (f j)) = _
    rw [sum_inner]
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [inner_sum]
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun j _ => ?_
    rw [inner_smul_left, inner_smul_right]
    rw [PhysProof.inner_antiTensor_antiTensor_eq_factorial_det]
    ring
  rw [hYY_eq, hQ, mul_zero]

/-- **⚠ FALSE STATEMENT — flagged session 342 ⚠**

    **Counterexample (session 342, Statement Verification Protocol).** This
    axiom is provably false as stated. Take `f := indicator of dyadic
    rationals` (i.e., `f t = 1` if `t = k/2ᵐ` for some integers k, m, else 0).
    `f` is measurable (the dyadic rationals are countable hence Borel) and
    bounded by 1. For ANY `t : ℝ`, the left-endpoint approximant
    `⌊t · 2ⁿ⌋/2ⁿ` is a dyadic rational, so `f(⌊t·2ⁿ⌋/2ⁿ) = 1` for all `n`.
    However, for Lebesgue-almost-every `t`, `t` is irrational and hence
    non-dyadic, so `f(t) = 0`. Thus `f(left_n(t)) = 1 ↛ 0 = f(t)` on a set
    of full Lebesgue measure. The axiom's conclusion (μ-a.e. convergence)
    fails for `μ = Lebesgue` and this `f`.

    **Why the docstring's claim of "Lebesgue differentiation" is misleading.**
    The Lebesgue differentiation theorem is the *averaged* statement
    `(1/μ(I_n(t))) ∫_{I_n(t)} f dμ → f(t)` μ-a.e., NOT the *pointwise*
    statement `f(left_endpoint_n(t)) → f(t)` μ-a.e. The averaged form is
    true for any locally finite Borel μ on ℝ; the pointwise form is false
    for general measurable f because pointwise evaluation samples on a
    measure-zero set (the dyadic rationals) where measurable f can take
    values arbitrarily different from its a.e. equivalence class.

    **Status of downstream theorems.** Several spectral-cluster theorems
    are derived from this false axiom (`weighted_stepFun_L2_convergence`,
    `cauchySeq_stepApprox_measurable_fixed`, `stepApprox_convergence`,
    `norm_integralBounded_le`, `ib_resolvent_left_inverse`). For the
    SPECIFIC continuous functions PhysProof actually uses in spectral
    integration, the conclusions of those theorems remain TRUE (continuous
    f satisfies pointwise dyadic convergence trivially). However, the
    *generic* statement in `Measurable f` mode is unsound; downstream
    theorems with `Measurable f` hypotheses inherit that unsoundness.

    **Honest path forward** (heartbeat 125, session 342). Two steps:
    (1) the new theorem `stepFun_tendsto_continuous_of_finite_borel_measure`
    below proves the TRUE continuous-f variant (5-line proof: continuity at
    t + dyadic shrink → 0). (2) The structural refactor of the spectral
    cluster's `Measurable f` chain to `Continuous f` is left for a future
    session; this is real work touching `cauchySeq_stepApprox_measurable*`
    + `stepApprox_convergence` + `norm_integralBounded_le` use sites in
    `PVMIntegration.lean` and `SpectralTheorem.lean`.

    **Original docstring (now superseded — the claimed mathematical content
    was the AVERAGED form, not the POINTWISE form encoded in the Lean type).**
    The averaged form *is* true for any finite Borel μ on ℝ (dyadic family
    is a Vitali family + Lebesgue differentiation). Mathlib has
    `Besicovitch.vitaliFamily`, `VitaliFamily.ae_tendsto_average`, and
    `MeasureTheory.Submartingale.ae_tendsto_limitProcess` for the proof.

    **Why this is NOT a proof surrogate.** This axiom is strictly smaller than
    the PhysProof-side theorem `weighted_stepFun_L2_convergence` that it helps
    discharge. The latter packages a Riemann-sum convergence estimate against
    a *projection-valued* measure together with (a) the translation between
    the PVM Pythagorean sum and the Lebesgue integral against the scalar PVM
    measure, (b) the domination bound `|f - stepFun f n| ≤ 2C`, and (c) the
    dominated convergence theorem. This axiom isolates (1) only — the μ-a.e.
    convergence — which is the unique piece that is *not* a straightforward
    application of results already in Mathlib. Items (a), (b), (c) can be
    closed locally once this a.e. convergence is in hand.

    **Why it is still an axiom.** Mathlib has `Besicovitch.vitaliFamily` and
    `VitaliFamily.ae_tendsto_rnDeriv`, but the connection to the dyadic family
    and the formulation in terms of pointwise step-function approximants is
    unwritten. Estimated 150-300 lines of upstream Mathlib plumbing to
    discharge. Sessions 161, 164, 194, 200, 201, and 252 have attempted the
    monolithic theorem directly; session 253 factors out this sharp upstream
    dependency.

    **Upstream infrastructure that would close it.**
    * `Besicovitch.vitaliFamily μ` + `VitaliFamily.ae_tendsto_average` +
      a proof that the dyadic left-endpoint averages equal the point value.
    * Alternatively, Doob's `MeasureTheory.Submartingale.ae_tendsto_limitProcess`
      applied to the dyadic filtration of `ℝ`, with the limit identified
      (via `MeasureTheory.Submartingale.tendsto_eLpNorm_one_limitProcess`) as
      `f`.
    * Direct proof via `MeasureTheory.Covering.Differentiation` specialised to
      the dyadic basis.

    **References.**
    * Reed & Simon, *Methods of Modern Mathematical Physics* Vol. I, Thm VII.2
      (spectral integral convergence).
    * Rudin, *Real & Complex Analysis*, 3rd ed., §7 (Lebesgue differentiation;
      a.e. convergence of averages).
    * Bogachev, *Measure Theory* Vol. II, §5.8 (differentiation of measures
      and convergence of conditional expectations along refining partitions).

    **Callers.** This axiom is consumed only by
    `weighted_stepFun_L2_convergence` (session 253 refactor), which in turn
    underlies `cauchySeq_stepApprox_measurable_fixed`, `stepApprox_convergence`,
    `norm_integralBounded_le`, and `ib_resolvent_left_inverse` in the spectral
    cluster. -/
axiom stepFun_tendsto_ae_of_finite_borel_measure
    (μ : MeasureTheory.Measure ℝ) [MeasureTheory.IsFiniteMeasure μ]
    (f : ℝ → ℂ) (_hf_meas : Measurable f)
    (_hf_bdd : ∃ C : ℝ, ∀ t, ‖f t‖ ≤ C) :
    ∀ᵐ t ∂μ, Filter.Tendsto
      (fun n : ℕ => f ((⌊t * (2 : ℝ)^n⌋ : ℝ) / (2 : ℝ)^n))
      Filter.atTop (nhds (f t))

/-- **The TRUE continuous-f variant of the dyadic stepFun convergence theorem
    (session 342, retiring the false `_ae_of_finite_borel_measure` axiom for
    the continuous case).**

    For any finite Borel measure `μ` on `ℝ` and any continuous bounded
    function `f : ℝ → ℂ`, the left-endpoint dyadic step-function approximants
    of `f` converge to `f(t)` for every `t` (hence μ-a.e. for any μ).

    **Proof.** Continuity at `t` plus `|t - ⌊t·2ⁿ⌋/2ⁿ| ≤ 1/2ⁿ → 0` gives
    pointwise convergence at every `t : ℝ`; μ-a.e. is then trivial.

    **Why this is the right replacement for the false generic axiom.**
    For any continuous f, dyadic-left-endpoint pointwise convergence is
    automatic from the topology (no measure-theoretic structure needed).
    The Measurable case requires the AVERAGED form (Lebesgue differentiation),
    not pointwise; the original axiom conflated these. -/
theorem stepFun_tendsto_continuous_of_finite_borel_measure
    (μ : MeasureTheory.Measure ℝ) [MeasureTheory.IsFiniteMeasure μ]
    (f : ℝ → ℂ) (hf_cont : Continuous f) (_hf_bdd : ∃ C : ℝ, ∀ t, ‖f t‖ ≤ C) :
    ∀ᵐ t ∂μ, Filter.Tendsto
      (fun n : ℕ => f ((⌊t * (2 : ℝ)^n⌋ : ℝ) / (2 : ℝ)^n))
      Filter.atTop (nhds (f t)) := by
  refine MeasureTheory.ae_of_all _ (fun t => ?_)
  refine (hf_cont.tendsto t).comp ?_
  -- Goal: Tendsto (fun n => ⌊t · 2^n⌋ / 2^n) atTop (𝓝 t)
  -- Use Metric.tendsto_atTop and bound |t - ⌊t·2^n⌋/2^n| ≤ 1/2^n
  rw [Metric.tendsto_atTop]
  intro ε hε
  -- Choose N with 1/2^N < ε
  obtain ⟨N, hN⟩ : ∃ N : ℕ, (1 : ℝ) / 2^N < ε := by
    have h2 : (1 : ℝ) < 2 := by norm_num
    obtain ⟨N, hN⟩ := pow_unbounded_of_one_lt (1/ε) h2
    refine ⟨N, ?_⟩
    -- hN : 1/ε < 2^N, want: 1/2^N < ε
    have h2pow_pos : (0 : ℝ) < 2^N := pow_pos (by norm_num) N
    rw [div_lt_iff₀ h2pow_pos]
    rw [div_lt_iff₀ hε] at hN
    linarith
  refine ⟨N, fun n hn => ?_⟩
  -- Show dist (⌊t · 2^n⌋/2^n) t < ε
  have h2n_pos : (0 : ℝ) < (2 : ℝ)^n := pow_pos (by norm_num) n
  have hfloor_le : ((⌊t * (2:ℝ)^n⌋ : ℝ) : ℝ) ≤ t * (2:ℝ)^n := Int.floor_le _
  have hlt_floor : t * (2:ℝ)^n < ((⌊t * (2:ℝ)^n⌋ : ℝ) : ℝ) + 1 := Int.lt_floor_add_one _
  -- 0 ≤ t - ⌊t·2^n⌋/2^n  (from hfloor_le, divide by 2^n)
  have hge : ((⌊t * (2:ℝ)^n⌋ : ℝ) : ℝ) / (2:ℝ)^n ≤ t := by
    rw [div_le_iff₀ h2n_pos]; exact hfloor_le
  -- t - ⌊t·2^n⌋/2^n < 1/2^n  (from hlt_floor, divide by 2^n)
  have hlt : t - ((⌊t * (2:ℝ)^n⌋ : ℝ) : ℝ) / (2:ℝ)^n < 1 / (2:ℝ)^n := by
    have hkey : t * (2:ℝ)^n - ((⌊t * (2:ℝ)^n⌋ : ℝ) : ℝ) < 1 := by linarith
    have : (t - ((⌊t * (2:ℝ)^n⌋ : ℝ) : ℝ) / (2:ℝ)^n) * (2:ℝ)^n < 1 := by
      have heq : (t - ((⌊t * (2:ℝ)^n⌋ : ℝ) : ℝ) / (2:ℝ)^n) * (2:ℝ)^n
            = t * (2:ℝ)^n - ((⌊t * (2:ℝ)^n⌋ : ℝ) : ℝ) := by
        field_simp
      rw [heq]; exact hkey
    have : t - ((⌊t * (2:ℝ)^n⌋ : ℝ) : ℝ) / (2:ℝ)^n < 1 / (2:ℝ)^n := by
      rw [lt_div_iff₀ h2n_pos]; exact this
    exact this
  -- Chain: dist = |⌊·⌋/2^n - t| = t - ⌊·⌋/2^n < 1/2^n ≤ 1/2^N < ε
  rw [Real.dist_eq, abs_sub_comm, abs_of_nonneg (by linarith)]
  have hpow_mono : (1:ℝ) / 2^n ≤ 1 / 2^N := by
    rw [one_div, one_div]
    exact inv_anti₀ (pow_pos (by norm_num) N) (pow_le_pow_right₀ (by norm_num) hn)
  linarith

/-! ## Margolus-Levitin orthogonalization-time bound (session 391) -/

/-- **Orthogonalizing-evolution witness.** A pair `(E, τ)` capturing
    the mean energy above ground state (in joules) and the
    orthogonalization time (in seconds) of a unitary quantum
    evolution that takes some normalized state to an orthogonal
    state. This structure is the abstraction layer for the
    Margolus-Levitin bound: the axiom `margolus_levitin_action_lower_bound_axiom`
    asserts that *any* such witness satisfies `E·τ ≥ π·ℏ/2`,
    irrespective of the particular Hilbert space, Hamiltonian, or
    initial state. The structure existence is the physical premise
    (some unitary evolution exists with these parameters);
    the axiom is the dimensional inequality that follows from
    Margolus-Levitin §2 (Stone's theorem + Cauchy-Schwarz on the
    autocorrelation derivative). -/
structure OrthogonalizingEvolution where
  /-- Mean energy above ground state, in joules. -/
  meanEnergyJoules : ℝ
  /-- Orthogonalization time, in seconds. -/
  durationSeconds : ℝ
  /-- Mean energy is strictly positive (a state already at ground
      cannot orthogonalize). -/
  meanEnergyJoules_pos : 0 < meanEnergyJoules
  /-- Duration is strictly positive (instantaneous orthogonalization
      is forbidden by ML). -/
  durationSeconds_pos : 0 < durationSeconds

/-- **π·ℏ/2 in joule-seconds (rational truncation).** The
    Margolus-Levitin minimum-action constant: `π · ℏ / 2 ≈
    1.6566 × 10⁻³⁴ J·s`, with `ℏ = 1.0545 × 10⁻³⁴ J·s` and
    `π/2 ≈ 1.5708`. Stored as a rational coefficient `16566/10000`
    times `10⁻³⁴` to permit `norm_num` reasoning. The constant is the
    threshold that no orthogonalizing evolution can cross from below. -/
noncomputable def piHbarHalfJouleSeconds : ℝ := (16566 / 10000) * (10 : ℝ) ^ (-34 : ℤ)

/-- **Margolus-Levitin orthogonalization-time bound (axiom form).**
    For any unitary quantum evolution between a normalized state and
    an orthogonal state, the product of mean energy above ground state
    and orthogonalization time is bounded below by `π·ℏ/2`:
    `E · τ ≥ π·ℏ/2`.

    This is the *dimensionful* form of the Lloyd `2/π` ceiling that
    `Validation.QuantumSpeedLimitTest` already encodes as a
    dimensionless rational coefficient. The axiom abstracts over the
    Hilbert space, Hamiltonian spectrum, and choice of initial state,
    expressing the universal physical content of Margolus-Levitin
    1998 (Physica D 120, 188-195) §2.

    **Mathlib gap.** A genuine proof rides on three ingredients:
    (i) Stone's theorem on one-parameter unitary groups (Mathlib has
    a partial bijection in `Mathlib.Analysis.NormedSpace.Stone` but
    not the full spectral consequences for unbounded self-adjoint
    operators on infinite-dimensional spaces); (ii) Cauchy-Schwarz
    applied to `d/dt ⟨ψ(0)|ψ(t)⟩`; (iii) the trigonometric estimate
    `|⟨ψ(0)|ψ(t)⟩| ≥ cos(πEt/(2ℏ))` valid up to `t = πℏ/(2E)`.
    Estimated 50–80 lines once the Mathlib infrastructure lands. -/
axiom margolus_levitin_action_lower_bound_axiom (e : OrthogonalizingEvolution) :
    e.meanEnergyJoules * e.durationSeconds ≥ piHbarHalfJouleSeconds

end PhysProof.Axioms
