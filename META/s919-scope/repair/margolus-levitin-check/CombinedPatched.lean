import Mathlib.Topology.Algebra.Module.Basic
import Mathlib.LinearAlgebra.TensorPower.Symmetric
import Mathlib.LinearAlgebra.ExteriorPower.Basic
import Mathlib.MeasureTheory.Measure.MeasureSpace
import Mathlib.MeasureTheory.Integral.DominatedConvergence
import Mathlib.Util.AssertNoSorry
import PhysProof.Mathlib.IteratedTensor
import PhysProof.Mathlib.SymMapDescent
import PhysProof.Util.AssertNotAxiom
import PhysProof.Validation.TestablePrediction
import PhysProof.Validation.Falsifiability
import PhysProof.Wheeler.Basic

set_option autoImplicit false

-- ===== BEGIN PhysProof/Axioms/MathLibDebt.lean =====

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
      -- Inner-product structure on symmetric / exterior powers of a
      -- Hilbert space (the n-particle bosonic / fermionic state spaces).
      -- s328-329 wrapped these as HilbertSymmetricPower /
      -- HilbertExteriorPower via UniformSpace.Completion of the algebraic
      -- power, which inherits NormedAddCommGroup + InnerProductSpace +
      -- CompleteSpace by inferInstance.
      -- Charter (s397, in-house) retirement plan:
      --   * PhysProof/Physics/Quantum/HilbertSymmetricPower.lean
      --     + HilbertExteriorPower.lean (BOTH EXTEND, +~150 LOC each,
      --     charter Layer 8): the wrapper types are already in place;
      --     what remains is to move the inner-product-space instance
      --     proof from "axiom" to "instance via inferInstance" — once
      --     the Gram-determinant identity (proved s318-329 in
      --     FockSpace.lean) is exposed at the wrapper-type level.
      --     Effectively: replace the bare-existential axiom shape with
      --     a structural proof that the completion of the algebraic
      --     power's inner-product extension is positive-definite.
      --   Layer 8 (Fock space) is documented as "done s328-329" in
      --   the charter; this entry retires the residual instance-level
      --   placeholder.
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
      -- (single-output, no `CertifiedNeuralApprox` wrapping).
      -- Charter (s397, in-house) retirement plan:
      --   * PhysProof/Analysis/Measure/SignedRiesz.lean (NEW, ~400 LOC,
      --     charter Layer 3): Hahn-Jordan-based signed RMK extension
      --     over Mathlib's positive-functional rieszMeasure
      --     (RieszMarkovKakutani.Real). Decomposes a bounded linear
      --     functional φ : C(K, ℝ) → ℝ as φ⁺ - φ⁻ via Hahn decomposition,
      --     then applies positive-Riesz to each piece. Builds on
      --     Mathlib's SignedMeasure (VectorMeasure/Basic.lean) and
      --     Hahn decomposition (VectorMeasure/Decomposition/Hahn.lean).
      --   * PhysProof/Foundations/ComputableAnalysis/CybenkoLemma1.lean
      --     (NEW, ~150 LOC, charter Layer 4-bridge): the ReLU
      --     discriminatory property — ∫ relu(w·x + b) dμ = 0 ∀ w, b ⇒
      --     μ = 0 (Cybenko 1989 Lemma 1, direct because ReLU is
      --     non-zero on a half-space).
      -- Discharge: Hahn-Banach (Mathlib's exists_extension_norm_eq) +
      -- signed-RMK + ReLU-discriminatory contradicts a non-zero φ
      -- vanishing on the closure of span{σ(w·x+b)}, so the closure is
      -- all of C(K, ℝ). Phases A-E (sessions 345-348, ~1100 LOC)
      -- supplied the polynomial-decomposition content; this axiom
      -- closes the depth → shallow lift.
    "hermitian_eigenvalues₀_continuous",
      -- Weyl 1912 / Bhatia VI.2.1. Continuity of Hermitian eigenvalues in
      -- matrix entries. Closes neural_extends_bf_gap_detection_unconditional
      -- via the symmetrization bridge. Sessions 344+345 proved the slices
      -- k = ⟨n-1, _⟩ (smallest, s344) and k = ⟨0, _⟩ (largest, s345 Stream A)
      -- redundantly via Rayleigh-iInf/iSup.
      -- Charter (s397, in-house) retirement plan:
      --   * PhysProof/Analysis/Hermitian/CourantFischerMinMax.lean
      --     (NEW, ~200 LOC, charter Layer 1): Courant-Fischer min-max
      --     formula λₖ(A) = min_{V dim k+1} max_{x ∈ V, ‖x‖=1} ⟨x, Ax⟩
      --     for Hermitian A, with the subspace-restriction parametric
      --     form. Builds on Mathlib's Rayleigh quotient infrastructure
      --     (InnerProductSpace/Rayleigh.lean) which already covers
      --     smallest and largest cases. The intermediate-k case
      --     (related: the former courant_fischer_intermediate_k_axiom,
      --     discharged s396 and deleted by ST-A8) follows by
      --     induction on k via eigenvectorBasis + orthogonal-complement
      --     restriction. Closes via continuity of finite-dim min-max
      --     of continuous family of bounded operators.
    -- RETIRED s913: `stones_theorem_bijection_nontrivial_axiom` (session 250; iter-12
    -- restated 2026-04-28) — Stone 1932, Reed-Simon Vol. I Thm VIII.8, the nontrivial
    -- branch of stones_theorem_unconditional — is a THEOREM since s913, same name and
    -- same statement (`axiom X : T` replaced by `theorem X : T := ...`,
    -- docs/AXIOM-DISCHARGE-PROTOCOL.md:79), in
    -- PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean, which now imports
    -- BorelGradeUnbounded.lean (whose closure does not reach StonesTheorem, so no cycle).
    -- Route, section StonePortB: the Borel-grade group U_E(t) = offDiagOpB E (e^{it.})
    -- (BorelPVM.stoneGroupB: group law by offDiagOpB_mul, unitarity by offDiagOpB_adjoint,
    -- strong continuity by dominated convergence); its generator IS unbOperatorB E id
    -- (BorelPVM.generator_stoneGroupB: dominated convergence one way, Fatou the other);
    -- group-from-generator uniqueness by the elementary derivative argument
    -- (StronglyContUnitaryGroup.eq_of_generator_eq, correcting the s336 postmortem);
    -- Phi = stonesEquivB, A to the group of THE Borel PVM of A, inverse the generator
    -- (stones_theorem_reverse). stones_theorem_unconditional is pure kernel. Pinned from
    -- the root by assert_axiom_retired + assert_pure_kernel (PhysProof.lean).
    -- Mac line (commit 3af4a3c40, 2026-10-04), merged 2026-10-05: the same axiom was retired there
    -- independently, by a native BorelPVM exponential calculus, the full generator and domain
    -- identification, and an independent generator uniqueness. The name carries the s913
    -- proof above; the Mac construction is kept beside it in the same file under its own
    -- names (stones_theorem_forward_nativeBorel). One retirement, two proofs.
    -- Session 345 (Stream D): jost_cpt_theorem decomposed into 4 named
    -- sub-axioms tracking the four ingredients of Jost's proof
    -- (forward-tube analyticity, Bargmann-Hall-Wightman, Jost-point
    -- reflection, Wightman reconstruction). The composite jost_cpt_theorem
    -- is now a derived theorem chaining the four sub-axioms. Plan in
    -- `.planning/jost_cpt_retirement_plan.md`.
    "wightman_forward_tube_analyticity_axiom",
      -- Streater-Wightman §3-3 / Bogolubov-Logunov-Oksak-Todorov §10.4.
      -- W3 spectral condition implies Wightman functions extend analytically
      -- to the forward tube T_n.
      -- Charter (s397, in-house) retirement plan:
      --   * PhysProof/Analysis/Distribution/HolomorphyOnTube.lean
      --     (NEW, ~600 LOC, charter Layer 2): multi-variable holomorphy
      --     with distributional boundary values. Builds on Mathlib's
      --     TemperedDistribution + Mathlib.Analysis.Complex.Basic.
      --     Provides the wedge-of-the-edge theorem and analytic
      --     continuation of distributions across the forward tube
      --     boundary T_n ⊂ ℂⁿ.
      --   * PhysProof/Foundations/QFT/Wightman/SpectralCondition.lean
      --     (EXTEND, +~150 LOC): the W3 spectral condition's
      --     Fourier-side encoding (support in V_+) implies
      --     analytic-tube extension via the Paley-Wiener theorem
      --     for tempered distributions.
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
      -- to an antiunitary operator Θ on the Hilbert space.
      -- Charter (s397, in-house) retirement plan:
      --   * PhysProof/Foundations/QFT/Wightman/Reconstruction.lean
      --     (NEW, ~800 LOC, charter Layer 9): Wightman reconstruction
      --     for the tensor algebra of Schwartz space. Builds the GNS
      --     state space from a positive Wightman functional, then
      --     extracts the antiunitary CPT operator via reflection
      --     positivity + the Bargmann-Hall-Wightman extension. Uses
      --     PhysProof's existing TemperedDistribution infrastructure
      --     (Layer 2). The "non-C*-algebraic" obstacle is the tensor
      --     algebra's lack of a normed structure; the workaround is
      --     to define positivity via the Wightman cone explicitly.
    "borchers_wightman_hk_net",
    "borchers_wightman_hk_gap_transfer",
      -- Borchers 1962. Construction of a Haag-Kastler local algebra net from
      -- a Wightman theory + transfer of mass gap. Data+properties split;
      -- closes wightman_to_haagKastler_unconditional.
      -- Charter (s397, in-house) retirement plan:
      --   * PhysProof/Foundations/QFT/HaagKastler/BorchersConstruction.lean
      --     (NEW, ~700 LOC, charter Layer 9-bridge to Layer 11): builds
      --     the local algebra net A(O) from a Wightman QFT by taking
      --     polynomial combinations of smeared field operators with
      --     test functions supported in O. Three pieces: (1) the
      --     algebra-net constructor (data side), (2) Haag duality
      --     and locality (properties side), (3) mass-gap transfer
      --     via vacuum vector + spectral condition.
    "os_reconstruction_with_mass_gap_and_nontriviality_axiom",
      -- Osterwalder-Schrader 1973/1975 / Glimm-Jaffe Ch. 6-7. Full OS
      -- reconstruction + mass gap transfer + nontriviality. Closes
      -- OS_massGap_implies_Wightman_massGap_unconditional,
      -- os_reconstruction_with_mass_gap_unconditional, and
      -- lattice_to_wightman_unconditional via specialisation.
      -- Charter (s397, in-house) retirement plan:
      --   * PhysProof/Foundations/QFT/OS/Reconstruction.lean
      --     (EXTEND existing, +~900 LOC, charter Layer 11 — the entire
      --     OS reconstruction theorem layer): the existing file carries
      --     the OS axiom signatures; what's missing is the full
      --     reconstruction proof — (1) Wick rotation from Schwinger
      --     functions to Wightman functions, (2) reflection-positivity
      --     → physical Hilbert space construction, (3) spectral
      --     condition transfer, (4) mass-gap transfer using
      --     transferMatrix spectral square root, (5) nontriviality
      --     via clustering. Depends on Layer 9 (Wightman) + Layer 1
      --     (spectral theory) + transferMatrix_spectral_square_root
      --     (above). This is the headline Layer 11 build piece.
    "transferMatrix_spectral_square_root_exists",
      -- Mercer's theorem + spectral theorem for compact self-adjoint
      -- integral operators on L²(G^N, Haar). Reed-Simon VI.14+VI.22.
      -- Closes the d≥2 ∧ L≥1 branch of transferMatrix_positive_unconditional.
      -- Charter (s397, in-house) retirement plan:
      --   * PhysProof/Analysis/HilbertSchmidt.lean (EXTEND, +~300 LOC,
      --     charter Layer 1): the file already carries the
      --     Hilbert-Schmidt operator framework; what's missing is
      --     compact-self-adjoint spectral square root via Mercer's
      --     theorem + extension of CFC.sqrt to compact operators.
      --     Builds on Mathlib's CFC.sqrt for bounded SA operators
      --     (CStarAlgebra.ContinuousFunctionalCalculus.Sqrt) and
      --     extends to compact case via spectral decomposition into
      --     summable rank-one projections.
      --   * PhysProof/Physics/QFT/Lattice/TransferMatrix.lean (USE):
      --     consumer site for the d≥2 ∧ L≥1 branch.
      --   This blocker also gates CPT, OS reconstruction, and
      --   Berry-Keating axioms (per s336 transferMatrix_postmortem).
    "cubitt_perez_wolf_encoding",
    "cubitt_perez_wolf_encoding_computable",
    "cubitt_perez_wolf_encoding_halting",
      -- Cubitt-Perez-Garcia-Wolf 2015 (arXiv:1502.04573, 146 pages).
      -- Data+properties split for the computable encoding from partial
      -- recursive codes to lattice Hamiltonians with halting↔gaplessness.
      -- Closes spectral_gap_halting_reduction_unconditional.
      -- Charter (s397, in-house) retirement plan (research-frontier):
      --   * PhysProof/Foundations/ItFromBit/CubittPerezWolf.lean
      --     (NEW, ~3,000-5,000 LOC, charter Layer 12 + Layer 8 bridge):
      --     the encoding from partial-recursive codes to lattice
      --     Hamiltonians with halting ↔ gaplessness. The full Cubitt-
      --     Perez-Garcia-Wolf 2015 paper is 146 pages of intricate
      --     constructions: aperiodic tilings (Robinson 1971), quantum
      --     Turing machines, weighted-tilings encoding, padding tricks
      --     to embed the QTM execution into a translationally-invariant
      --     Hamiltonian's ground-state structure. Highest-cost axiom
      --     in the L2 list and the deepest single piece of the
      --     undecidability-of-spectral-gap result. Realistic horizon:
      --     6-12 months of dedicated work. Note: this is the
      --     undecidability-side bridge to the It-from-Bit anchor
      --     (cf. AreaTheorem and Bell's theorem ruling out hidden
      --     variables); preserving the named referent matters even
      --     before the proof lands.
    "constructive_yang_mills_existence_axiom",
      -- Clay Millennium Prize problem. The classicalAction /
      -- eulerLagrangeOp consistency conjunct that cascade from
      -- lattice_to_wightman_unconditional alone could not supply.
      -- Closes yang_mills_existence_and_mass_gap_unconditional.
      -- Charter (s397, in-house) retirement plan (Clay Prize headline):
      --   This axiom is the integration point of the entire 15-layer
      --   Yang-Mills construction stack. Its retirement IS the Clay
      --   Prize. Per docs/YANG-MILLS-CONSTRUCTION.md the road is:
      --   * PhysProof/Targets/YangMillsExistenceMassGap.lean
      --     (EXTEND scaffolding, +~600 LOC for the integration proof,
      --     charter Layer 15): composes Layer 14 (block-spin / Balaban
      --     UV stability, ~30k LOC new build) + Layer 11 (OS
      --     reconstruction, ~1.5k LOC extend) into a Wightman QFT
      --     for SU(N) YM in 4D. The classicalAction / eulerLagrangeOp
      --     consistency conjunct is the bridge: continuum-limit YM
      --     measure (Layer 14) + reconstruction (Layer 11) → Wightman
      --     theory whose vacuum sector satisfies the YM equations of
      --     motion in the distributional sense.
      --   Aggregate stack to retire this single axiom: ~100k LOC
      --   across Layers 1-15 (charter §2). Realistic horizon: years
      --   of community work; PhysProof commits to building it
      --   in-house regardless of Mathlib status (charter §0).
    "berry_keating_operator_existence_axiom",
      -- Berry-Keating 1999 / Hilbert-Polya conjecture. Existence of a
      -- self-adjoint operator whose eigenvalues are the imaginary parts
      -- of the nontrivial zeta zeros. Closes berryKeatingConjecture_unconditional.
      -- Charter (s397, in-house) retirement plan (Riemann pillar headline):
      --   This axiom is the operator existence half of the Hilbert-Polya
      --   spectral approach to the Riemann Hypothesis. Retiring it would
      --   not prove RH but would give a Lean witness for the Hilbert-
      --   Polya program in concrete form.
      --   * PhysProof/Targets/RiemannHypothesis.lean (EXTEND, +~400 LOC,
      --     charter Layer 1 + Layer 15): builds the candidate Berry-
      --     Keating xp operator on a regularised L²(ℝ⁺) domain and
      --     proves self-adjointness via Stone (using the in-house
      --     stones_theorem_bijection_nontrivial discharge from L1).
      --     The eigenvalue↔zero correspondence remains conjectural;
      --     the axiom asserts only operator EXISTENCE, not the
      --     spectral identification. The conjectural identification
      --     stays as a separate frontier-research item.
      --   Depends on: stones_theorem_bijection_nontrivial_axiom (above)
      --   for self-adjointness construction; a theorem since s913, so this
      --   dependency is met.
    -- stepFun_tendsto_ae_of_finite_borel_measure retired session 402:
    --   FALSE statement (s342 audit): for f = indicator of dyadic rationals,
    --   f(⌊t·2ⁿ⌋/2ⁿ) = 1 always but f(t) = 0 for Lebesgue-a.e. t. The averaged
    --   form (Lebesgue differentiation, dyadic Vitali family) is the true
    --   statement; the pointwise form encoded in the Lean type is unsound.
    --   Zero live consumers when retired — the s253 axiom was a dead intention
    --   for an upstream plumbing path that was never written. The continuous-f
    --   moral content lives in stepFun_tendsto_continuous_of_finite_borel_measure
    --   (proved sorry-free at s342). See s402 retirement docstring for full
    --   counterexample and references.
    "mathlib_debt_limit_kernel_weak_star",
      -- Session 257 addition (s341 promoted L4→L2 via this list). Weak-*
      -- Banach-Alaoglu on weighted L^∞ for exponentially-decaying kernel
      -- families. The unit ball of L^∞(ℝ⁸, w) with weight
      -- w(x,y)=exp(-Δ₀·|x₀-y₀|) is weak-* compact (Banach-Alaoglu);
      -- combined with the dense-pointwise-convergence-on-test-functions
      -- supplied by hdec, this gives the representing kernel Kinf with
      -- the same exponential bound. Closes the measure-theoretic
      -- ingredient of constructInfiniteVolumeLimit (six other OS axioms
      -- handle the rest). Reed-Simon Vol. I §IV.5; Bogachev Measure
      -- Theory Vol. II §6.
      -- Charter (s397, in-house) retirement plan:
      --   * PhysProof/Analysis/Measure/WeightedBanachAlaoglu.lean
      --     (NEW, ~250 LOC, charter Layer 3): the weighted-norm
      --     Banach-Alaoglu specialization. Builds on Mathlib's
      --     Mathlib.Analysis.NormedSpace.WeakDual (provides the L^∞
      --     unit ball weak-* topology). The wrapper proves: weighted-
      --     norm closed unit ball is weak-* compact, then extracts a
      --     weak-* limit point of any sequence of kernels with uniform
      --     exponential bound. Used by OS reconstruction infinite-
      --     volume limit; sister theorems will reuse the same wrapper
      --     for other weighted-L^∞ contexts.
    -- Session 342 additions: L5 audit phase 2 promotions
      -- Picard-Lindelöf for horizontal lift on a principal bundle.
      -- Companion existence + uniqueness pair (s346 iter-19 Tier-3
      -- structural typing kept the bare conclusions but exposed
      -- HorizontalLiftOdeExistenceProperty / UniquenessProperty
      -- with Path-β projections).
      --
      -- *** s787 RECLASSIFICATION (prop-2026-08-04-004, approved,
      -- option B): these two are STATEMENT-blocked, NOT Mathlib-
      -- blocked. They are listed here for #print axioms continuity
      -- and because they remain undischarged — but the
      -- Mathlib-debt label is the wrong diagnosis, and the
      -- retirement plan below was written against it. Shipping manifold-valued Picard-Lindelöf
      -- would NOT make either provable: their conclusions do not
      -- mention a derivative. They quantify over `pathVelocity`,
      -- i.e. Classical.choose of a Prop-valued existential whose
      -- only clause is constant-path vanishing; proof irrelevance
      -- makes the zero witness in its own proof unrecoverable.
      -- Proved in s787 (BundleHorizontalLift.lean):
      --   connectionForm_apply_coords      — ω is not a parameter;
      --                                      every connection form is
      --                                      the coordinate identity
      --   horizontality_iff_velocity_zero  — the horizontality
      --                                      conjunct is EQUIVALENT to
      --                                      the velocity coords
      --                                      vanishing, for every ω
      --   horizontal_of_const_path         — discharged exactly at
      --                                      constant lifts, nowhere else
      -- AND, for the uniqueness axiom only:
      --   uniqueness_axiom_refutes_zero_witness — it is NOT
      --     conservative. It implies the opaque choice is non-zero,
      --     refuting the canonical witness used to prove
      --     pathVelocity_coords_property. Any restatement must carry
      --     that hidden content.
      -- The real route is a RESTATEMENT over mfderivWithin (option A,
      -- standing target), not an upstream wait. Both axioms have live
      -- consumers: horizontalLift_exists uses the existence axiom and
      -- horizontalLift_unique uses the uniqueness axiom, both in
      -- Connection.lean. (Cited by NAME, not line: the s787 docstring
      -- rewrite shifted these by ~55 lines, which invalidated the line
      -- numbers an earlier draft of this very comment carried.) So any
      -- deletion-form option must restate those two consumers first. ***
      --
      -- Superseded retirement plan, kept for the record (it assumed
      -- the Mathlib-debt diagnosis):
      --   * PhysProof/Geometry/FiberBundle/HorizontalLiftPicard.lean
      --     (NEW, ~500 LOC, charter Layer 7): the smooth-manifold-
      --     with-corners specialization of Picard-Lindelöf needed
      --     to pull pathVelocity_coords σ into ker(ω) of the
      --     connection 1-form. NOTE: that file was in fact built
      --     (s671, s674, s784, s786, s787) and is now ~1,470 LOC of
      --     landed chart-local ODE theory — and it did not, and
      --     cannot, discharge these two. That is the evidence for the
      --     reclassification above.
    "pathVelocity_coords",
    "pathVelocity_const_coords",
      -- Coordinate representation of pathVelocity for curves in the
      -- principal bundle (existence + constant-curve specialisation).
      -- Companion to the horizontalLift_ode_* pair.
      -- Charter (s397, in-house) retirement plan:
      --   * PhysProof/Geometry/FiberBundle/PathVelocityCoords.lean
      --     (NEW, ~300 LOC, charter Layer 7): defines pathVelocity in
      --     local coordinates via Mathlib's MFDeriv (manifold
      --     derivative) and proves the coordinate-representation
      --     identity. The architectural prerequisite (TangentSpace ↔
      --     SmoothManifoldWithCorners) is shared with
      --     horizontalLift_ode_*.
      --   Note: pathVelocity_const_coords retired-by-witness in s398
      --   for the trivial existential (∃V, V(constant)=0); the s402
      --   entry preserves the historical name for #print axioms
      --   continuity but the live axiom no longer exists in code.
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
    "LieAlgValued2FormIsSmooth.placeholder",
    "LieGroupRepIsSmooth.placeholder",
      -- Smoothness of Lie-algebra-valued 1-form (connection 1-form),
      -- 2-form (curvature 2-form), and Lie group representations.
      -- Audited s346 iter-20 (negative finding): the opaque + axiom
      -- shape is the honest minimum given the current placeholder
      -- TangentData / LieAlgebraOf framework — no honest Tier-3
      -- structural typing exists at present.
      -- Charter (s397, in-house) retirement plan (multi-session
      -- structural refactor, NOT a single in-iteration target):
      --   * PhysProof/Geometry/Manifold/SmoothBundleValuedForms.lean
      --     (NEW, ~1,200 LOC, charter Layer 6 + Layer 7): bundle-
      --     valued differential forms with smoothness predicates
      --     anchored in Mathlib's SmoothManifoldWithCorners. Three
      --     phases: (1) wire PhysProof's TangentData into
      --     SmoothManifoldWithCorners (~600 LOC, prerequisite for
      --     horizontalLift_ode_* as well); (2) define
      --     SmoothBundleValuedForm with ContMDiff predicate
      --     (~300 LOC); (3) replace each placeholder Prop by
      --     SmoothBundleValuedForm n (~300 LOC across Connection.lean
      --     + Curvature.lean + Representations.lean callers).
      --   * Each existing caller of LieGroupRep / Connection / Curvature
      --     gets a one-line refactor; the multi-session cost is
      --     concentrated in phase 1 (TangentData wiring) which is
      --     also load-bearing for horizontalLift retirement.
      --   Kobayashi-Nomizu Vol I §II.1, §II.5 (the textbook
      --   formulations). Hall *Lie Groups* §3 for Lie group rep
      --   smoothness via matrix exponential.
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
      -- V_{j1} ⊗ V_{j2} ≃ ⊕_k V_k iso.
      -- Charter (s397, in-house) retirement plan:
      --   * PhysProof/Algebra/LieGroup/WignerDMatrices.lean
      --     (NEW, ~600 LOC, charter Layer 6): SU(2) Wigner D-matrices
      --     as the explicit unitary representations on V_{j}; the
      --     Schur orthogonality identity. Builds on PhysProof's
      --     SU2Irreps.lean (existing).
      --   * PhysProof/Algebra/LieGroup/ClebschGordan.lean
      --     (NEW, ~400 LOC, charter Layer 6): the Clebsch-Gordan
      --     coefficient unitary construction via 3j-symbols, plus
      --     the equivariance proof making it SU(2)-equivariant.
      --     Discharges this axiom by inhabiting
      --     ClebschGordanEquivariantIso constructively for every
      --     (j1, j2). The 3j-symbols are computed via Racah's
      --     formula or the Regge-symmetry tables.
      --   Discharges `clebschGordanDecomp_unconditional`. Consumed by
      --   `PhysProof/Algebra/LieGroup/SU2Irreps.lean`.
    "margolus_levitin_action_lower_bound_axiom",
      -- Session 391 addition. Margolus-Levitin 1998 (Physica D 120, 188-195;
      -- arXiv:quant-ph/9710043). For any unitary quantum evolution between a
      -- state and an orthogonal state, the time-energy product satisfies
      -- E·τ ≥ π·ℏ/2 where E is the mean energy above ground state and τ is
      -- the orthogonalization time.
      -- Charter (s397, in-house) retirement plan:
      --   * PhysProof/Foundations/InformationThermodynamics/MargolusLevitin.lean
      --     (EXTEND, +~80 LOC, charter Layer 1 + Layer 4): the file
      --     already carries the structural shape (s391 OrthogonalizingEvolution
      --     carrier + axiom statement). The retirement is a 50-80 line
      --     proof following Margolus-Levitin §2: (1) Stone's theorem
      --     (use stones_theorem_bijection_nontrivial discharge from L1)
      --     to identify the unitary's spectral measure; (2) Cauchy-
      --     Schwarz on the autocorrelation derivative
      --     d/dt ⟨ψ(0)|ψ(t)⟩; (3) the trigonometric estimate
      --     |⟨ψ(0)|ψ(t)⟩| ≥ cos(πEt/(2ℏ)) for every t ≤ πℏ/(2E).
      --   Depends on: stones_theorem_bijection_nontrivial_axiom (above)
      --   for the spectral functional calculus on unbounded SA
      --   Hamiltonians; a theorem since s913 (the unbounded calculus itself
      --   is BorelGradeUnbounded.lean), so this dependency is met.
      --   Consumed by `Foundations.InformationThermodynamics.MargolusLevitin`
      --   to discharge the structural ML inequality powering the Lloyd
      --   ultimate-laptop ceiling.
    -- RETIRED s476: `courant_fischer_intermediate_k_axiom` was the L2
    -- Mathlib-debt axiom for the intermediate-k Courant-Fischer min-max.
    -- Closed sorry-free in `PhysProof/Analysis/Hermitian/CourantFischerMinMax.lean`
    -- via the `courant_fischer_min_max` theorem (commit 6c4432411 closed
    -- `courant_fischer_min_max_step` via `le_antisymm` of 20 sub-helpers
    -- spanning ≤ and ≥ directions; the induction tail closes the
    -- intermediate-k case). `truncation_eigenvalue_upper_bound_unconditional`
    -- in `Foundations/ComputableAnalysis/FiniteDimSpectral.lean` now
    -- references the proved theorem directly (commit ba8181d59). Charter
    -- Layer 1 entry retired in 21 commits across 7 spawn-loop iterations.
    -- RETIRED s918: `nelson_analytic_vector_ess_self_adjoint_axiom` (session 422) —
    -- Nelson 1959 / Reed-Simon Vol II Thm X.39, every symmetric operator with a dense
    -- set of analytic vectors is essentially self-adjoint — is a THEOREM since s918,
    -- same name and same statement, in
    -- PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean (section NelsonRoute,
    -- which adds imports of Closure.lean and Spectrum.lean; no cycle). The s422
    -- plan below routed through a global candidate unitary group plus Stone, and its
    -- step (3) needed density of analytic vectors of radius above |t|, which plain
    -- density does not give (the file's s580 note). The landed route is the textbook
    -- deficiency argument on the closure: symmetric => closable, closure symmetric;
    -- each analytic vector is continued in fixed steps |s| < r/4 that keep the radius
    -- (the uniform k-fold shift `nshift`, radius r/2 for every k) and the norm
    -- (`norm_expOrbit_unitary`); a deficiency vector would grow by |e^{izs}| > 1 per
    -- step while staying bounded, so ker(T* -+ i) = 0; closed range plus the basic
    -- criterion make the closure self-adjoint. Pure kernel; pinned in PhysProof.lean
    -- (assert_axiom_retired / assert_no_sorry / assert_pure_kernel). The s422 entry,
    -- kept verbatim as the record:
    -- | "nelson_analytic_vector_ess_self_adjoint_axiom",
    -- | -- Session 422 addition. Nelson 1959 / Reed-Simon Vol II Thm X.39.
    -- | -- Every symmetric unbounded operator T on a Hilbert space with a
    -- | -- dense set of analytic vectors is essentially self-adjoint. The
    -- | -- "analytic vector" data is carried by the abstract orbit-data
    -- | -- structure `AnalyticOrbit T x` (sequence + radius + summability),
    -- | -- avoiding recursive iterated-domain bookkeeping in the type.
    -- | -- Reference: Reed & Simon Vol II Thm X.39; Nelson, *Analytic vectors*,
    -- | -- Annals of Math 70 (1959), 572-615 (doi:10.2307/1970331).
    -- | -- Mathlib gap: no notion of analytic vector for an unbounded
    -- | -- operator; LinearPMap does not carry iterated-domain machinery.
    -- | -- Charter (s397, in-house) retirement plan:
    -- | --   * PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean
    -- | --     (EXTEND, +~360 LOC, charter Layer 1): the file already carries
    -- | --     the structural shape (s422 AnalyticOrbit + AnalyticVector +
    -- | --     HasDenseAnalyticVectors carriers + axiom statement). The
    -- | --     retirement is a four-step proof per Reed-Simon X.39:
    -- | --     (1) ~80 LOC: power-series convergence on the orbit gives
    -- | --     absolute convergence of `∑ (it)^n / n! · seq n` for `|t| <
    -- | --     radius`.
    -- | --     (2) ~120 LOC: the partial-sum candidate one-parameter family
    -- | --     `t ↦ U(t) x` is `C^∞` with derivative `i T U(t) x` on the
    -- | --     analytic-vector core.
    -- | --     (3) ~60 LOC: dense-analytic-vector hypothesis bounds `U(t)`
    -- | --     on a dense subspace by `e^{|t| · ‖seq‖ᵣ}`, hence extends
    -- | --     boundedly to `H`.
    -- | --     (4) ~80 LOC: the extended `U(t)` is a strongly continuous
    -- | --     one-parameter unitary group, and Stone's theorem (already in
    -- | --     PhysProof, Analysis/UnboundedOperator/StoneTheorem.lean)
    -- | --     identifies its self-adjoint generator as the closure of T.
    -- | --     (5) ~20 LOC: a finite-dim test instance verifying the
    -- | --     trivial regime.
    -- | --   Depends on: Stone's theorem (existing in PhysProof L1), basic
    -- | --   power-series convergence (Mathlib).
    -- | --   Consumed by future Layer 9 (Wightman positivity-of-energy
    -- | --   axiom verification) and Layer 11 (OS reconstruction Hamiltonian
    -- | --   self-adjointness). Mirrors the s421 `relu_discriminatory_axiom`
    -- | --   pattern in `Foundations/ComputableAnalysis/CybenkoLemma1.lean`
    -- | --   (named axiom + retirement plan + sanity checks; future-session
    -- | --   discharge to a theorem).
    -- Session 647 audit additions (the audit-execution session labelled
    -- itself s647 mid-session and closed as JOURNAL/session-648.md, commit
    -- df4022966; the counter 647 was taken by a sibling session): three
    -- axioms whose own docstrings
    -- declare them Mathlib debt but which were missing from this ledger
    -- (s646 source audit, consistency finding).
    "transferMatrix_contraction_axiom",
      -- Session 239 (docstring-declared Mathlib debt; ledgered s647).
      -- L² contraction of the Wilson transfer matrix: the integral
      -- operator with kernel exp(−β·S_temporal) on L²(G^{3N³}, μ_Haar)
      -- satisfies ‖Tψ‖ ≤ ‖ψ‖. Reed-Simon Vol. I Prop. VI.1;
      -- Osterwalder-Seiler 1978 §3. `private axiom` in
      -- PhysProof/Targets/MassGapFromLattice.lean (~line 1046).
      -- Charter (in-house) retirement plan:
      --   * PhysProof/Analysis/Measure/IntegralOperatorContraction.lean
      --     (NEW, ~150 LOC, charter Layer 3): Schur-test / L²
      --     integral-operator norm bound for kernels bounded by 1
      --     against a probability measure, plus the compact-group
      --     Haar-probability instance. The ~120-line consumer-side
      --     proof in MassGapFromLattice.lean then closes via
      --     Cauchy-Schwarz on the product measure (consumer: charter
      --     Layer 10 lattice gauge theory).
    "finite_lattice_gap_decidable_axiom",
      -- Session 239 (docstring-declared Mathlib debt; ledgered s647).
      -- Decidability of the FINITE-volume spectral gap: for fixed
      -- lattice size L > 0, `desc.finiteVolumeHasGap L` is a
      -- ComputablePred (counterpoint to Cubitt-Perez-Garcia-Wolf
      -- thermodynamic-limit undecidability). Yap *Algorithmic Algebra*
      -- Ch. 6 (Sturm sequences). `private axiom` in
      -- PhysProof/Targets/SpectralGapUndecidability.lean (~line 1140).
      -- Charter (in-house) retirement plan:
      --   * PhysProof/Foundations/ComputableAnalysis/SturmSequences.lean
      --     (NEW, ~800 LOC, charter Layer 12 + Layer 4 bridge):
      --     computable ℚ-polynomial arithmetic (Primcodable instances,
      --     computable GCD), Sturm-sequence sign-change root counting,
      --     and a computable characteristic-polynomial path for
      --     rational Hamiltonian descriptions. Five upstream gaps are
      --     itemized in the axiom docstring.
    -- RETIRED s913: `mathlib_debt_spectralMeasure_vanishes_off_spectrum` (session 258,
    -- ledgered s647) — the "supp(E) ⊆ σ(T)" half of the spectral theorem, Reed-Simon
    -- Vol. I Thm VII.2 — is a THEOREM since s913, same name and same statement
    -- (name-preserving retirement, docs/AXIOM-DISCHARGE-PROTOCOL.md), in
    -- PhysProof/Targets/ItFromBitBridge.lean. Route: transfer the legacy
    -- all-sets SpectralMeasure down to Borel grade (eq_unbOperatorB_of_spectralMeasure),
    -- the Borel-grade support lemma + countable cover
    -- (BorelPVM.proj_Ioo_eq_zero_of_forall_mem_resolventSet, BorelGradeUnbounded.lean
    -- §10, ~250 lines), and the all-sets return by proj_inter. The ledger's s647
    -- plan named SpectralMeasure.lean at ~200 LOC; the brick landed one module
    -- lower in the charter's Layer 1 leaf. Pinned from the root by
    -- assert_axiom_retired + assert_pure_kernel (PhysProof.lean).
    -- Mac line (commit 32aa06acd, 2026-09-27), merged 2026-10-05: the same support statement
    -- was proved there independently, and that proof is kept as
    -- PhysProof/Analysis/UnboundedOperator/BorelSpectralSupport.lean
    -- (BorelPVM.proj_Ioo_eq_zero_of_off_spectrum, SpectralMeasure.proj_eq_zero_of_off_spectrum):
    -- bounded-band truncation, the sharp shifted norm estimate, the resolvent inverse bound,
    -- and scalar measure support. The name carries the s913 proof above. The Mac line had
    -- kept the name as a string entry of this list for tooling continuity; the merged list
    -- follows main and drops it, as both lines did for the Stone entry.
    -- Session 711 registry fix: 20 axioms whose own docstrings open
    -- "**Mathlib debt axiom**" (sessions 235/239) but which were never
    -- entered here, so the stratification scanner defaulted them to
    -- "Unclassified axiom (default level 4)". Pure metadata: each entry
    -- below copies the substance of the axiom's in-file docstring and
    -- attaches the charter-style in-house retirement plan.
    "freeScalarField_separable_axiom",
      -- Session 239 (docstring-declared Mathlib debt; ledgered s711).
      -- Separability of the free-scalar Fock space Γ(L²(H_m, dΩ_m)).
      -- Reed-Simon Vol. I Thm II.6 (a countable ℓ²-direct sum of
      -- separable Hilbert spaces is separable). `private axiom` in
      -- PhysProof/Physics/QFT/FreeField/ScalarField.lean (~line 789),
      -- one of the 16 session-239 lifts of unused `WightmanTheory`
      -- structure fields out of `sorry`-in-def contagion.
      -- Charter (in-house) retirement plan:
      --   * PhysProof/Physics/QFT/FreeField/FockSpace.lean
      --     (EXTEND, +~150 LOC, charter Layer 8): separability of the
      --     Hilbert-completion n-particle sectors from separability of
      --     the one-particle space, then of the ℓ²-direct-sum total
      --     space via a countable dense set of finite-particle vectors.
    "freeScalarField_poincareRep_axiom",
    "freeScalarField_poincareRep_mul_axiom",
    "freeScalarField_poincareRep_one_axiom",
    "freeScalarField_poincareRep_unitary_axiom",
    "freeScalarField_vacuum_invariant_axiom",
    "freeScalarField_vacuum_unique_axiom",
      -- Session 239 (docstring-declared Mathlib debt; ledgered s711).
      -- The unitary Poincare representation on the free-scalar Fock
      -- space via second quantization Γ(U) of the one-particle Wigner
      -- rep: data (poincareRep), group-homomorphism law (mul, one),
      -- unitarity, invariance of the vacuum Ω under Γ(U), and vacuum
      -- uniqueness (irreducibility of the one-particle Wigner rep ⇒
      -- Ω spans the invariant subspace). Reed-Simon Vol. II Ch. X.7,
      -- Prop./Thm X.41; Folland *Quantum Field Theory* Ch. 4;
      -- Streater-Wightman Thm 3-5. `private axiom`s in
      -- PhysProof/Physics/QFT/FreeField/ScalarField.lean (~lines
      -- 794-828).
      -- Charter (in-house) retirement plan:
      --   * PhysProof/Physics/QFT/FreeField/SecondQuantization.lean
      --     (NEW, ~900 LOC, charter Layer 8 + Layer 9 bridge): the
      --     functorial second-quantization Γ — a unitary U on the
      --     one-particle space lifts to Sym-power tensor factors and
      --     extends continuously to the Hilbert completion; Γ(UV) =
      --     Γ(U)Γ(V) and Γ(1) = 1 sector-wise; vacuum sector is fixed.
      --   * PhysProof/Physics/QFT/FreeField/WignerRep.lean (NEW,
      --     ~600 LOC, charter Layer 9): the mass-m spin-0 unitary
      --     Wigner rep on L²(H_m, dΩ_m) (boost-invariant measure) and
      --     its irreducibility — the input to vacuum uniqueness.
    "freeScalarField_energyMomentumOp_axiom",
    "freeScalarField_momentum_selfAdjoint_axiom",
    "freeScalarField_spectralMeasureH_axiom",
      -- s797: freeScalarField_spectralMeasureH_axiom RETIRED (2026-08-06
      -- audit P0; registry name preserved per house convention). At the
      -- Borel grade the spectral measure of P₀ exists and is unique by
      -- the in-house spectral_theoremB (s781), so the axiom became
      -- `freeScalarField_spectralMeasureH_def`, a construction
      -- (canonicalSpectralMeasureB). The two spectral axioms below were
      -- retyped to the Borel grade in the same session — their all-sets
      -- forms asserted CH-unsatisfiable objects (s733, Banach–Kuratowski).
    "freeScalarField_jointSpectralMeasure_axiom",
    "freeScalarField_spectralCondition_axiom",
      -- Session 239 (docstring-declared Mathlib debt; ledgered s711).
      -- Energy-momentum operators P_μ (second-quantized translation
      -- generators), their self-adjointness (Stone on the translation
      -- subgroup), the spectral measure of the free Hamiltonian P_0
      -- with spectrum {0} ∪ [m, ∞) (Reed-Simon Vol. II Prop X.45),
      -- the joint spectral measure of the commuting family (Reed-Simon
      -- Vol. I Thm VIII.6), and the W3 spectral condition (joint
      -- support ⊆ forward light cone V₊, Streater-Wightman Axiom W3).
      -- `private axiom`s in
      -- PhysProof/Physics/QFT/FreeField/ScalarField.lean (~lines
      -- 832-856).
      -- Charter (in-house) retirement plan:
      --   * PhysProof/Analysis/UnboundedOperator/JointSpectralMeasure.lean
      --     (NEW, ~500 LOC, charter Layer 1): joint PVM for a finite
      --     commuting family of unbounded self-adjoint operators, built
      --     on the in-house s635-644 spectral-measure chapter + Stone
      --     (StonesTheorem.lean). Sister consumer:
      --     mathlib_debt_spectralMeasure_vanishes_off_spectrum (above;
      --     a theorem since s913, not a ledger entry; that is the support
      --     half only, existence remains this entry's separate debt).
      --     s771 pricing update: the structures now carry clamp-grade
      --     `represents` fields (approved prop-2026-07-27-001), so this
      --     build must also DISCHARGE the ties — the spectralMeasureH /
      --     jointSpectralMeasure axioms assert them since s771 (their
      --     assertions strengthened to match their Reed-Simon names).
      --   * PhysProof/Physics/QFT/FreeField/SecondQuantization.lean
      --     (same NEW file as the poincareRep group above, +~300 LOC,
      --     charter Layer 8): dΓ generators of the translation
      --     subgroup; P_0 spectrum from the one-particle dispersion
      --     ω(p) = √(p² + m²) ≥ m — this is where the mass gap m of
      --     the free theory is actually located.
      -- Session 904 (prop-2026-09-09-002, option (a)): the two Session-239
      -- fieldMap linearity entries are GONE from this ledger.
      --   * `freeScalarField_fieldMap_map_add_axiom` — additivity of the
      --     Segal field φ(f) = a(f̃) + a†(f̃) on the ⊤ domain — was
      --     KERNEL-REFUTED (`freeScalarField_fieldMap_map_add_yields_false`,
      --     ScalarField.lean; registered in .refuted-axioms.json) and
      --     DELETED. The s711 plan text here ("the ⊤-domain statement then
      --     follows for the honest domain") was FALSE: the ⊤-domain
      --     statement does not follow from anything — additivity fails off
      --     the summable class because the `dite (Memℓp …)` guard is
      --     homogeneous but not additive. A refuted axiom is not build-queue
      --     debt, so it does not stay listed.
      --   * `freeScalarField_fieldMap_map_smul_axiom` — homogeneity on ⊤ —
      --     is TRUE and is now a THEOREM of the same name (s904); the
      --     constructor uses `segalFieldFn_smul` on the narrowed domain.
      -- The common domain of `freeScalarField` is now the finite-particle
      -- submodule `scalarFPDomain` (`BoseFockSpace.finiteParticle`), where
      -- additivity is the theorem `segalFieldFn_map_add`. What that
      -- narrowing COSTS is the one new (true) axiom below.
    "freeScalarField_poincareRep_domain_axiom",
      -- Session 904 (prop-2026-09-09-002, option (a)). The axiomatized Fock
      -- Poincaré representation `freeScalarField_poincareRep_axiom`
      -- preserves the finite-particle submodule. TRUE for the genuine second
      -- quantization Γ(U) (sectorwise action U^{⊗n}), not derivable from an
      -- opaque CLM. Replaces the refuted top-domain additivity axiom: net
      -- −1 false axiom, +1 true one; ScalarField private axioms stay at 15.
      -- Reed-Simon Vol. II §X.7.
      -- Charter (in-house) retirement plan:
      --   * PhysProof/Physics/QFT/FreeField/SecondQuantization.lean (the
      --     SAME new file as the poincareRep group above, charter Layer 8):
      --     once `poincareRep g := Γ(U₁(g))` is built sectorwise, sector
      --     preservation is `rfl`-grade and this discharges in the same
      --     commit as `freeScalarField_poincareRep_axiom`; it cannot
      --     outlive it.
    "freeScalarField_covariance_axiom",
      -- Session 239 (docstring-declared Mathlib debt; ledgered s711).
      -- Full Poincare covariance of the free scalar field
      -- (Streater-Wightman Axiom W6, spin-0): U(g) φ(f) x = φ(g·f) (U(g) x)
      -- with trivial spinRep. `private axiom` in
      -- PhysProof/Physics/QFT/FreeField/ScalarField.lean (~line 882).
      -- s799 (2026-08-06 audit P0 §2): assertion STRENGTHENED — the
      -- transformed vector is now PINNED to U(g)x, matching the repaired
      -- WightmanTheory.covariance field (pre-s799 the axiom's ∃ x' was
      -- never related to x). Debt grew by exactly the pin the W6
      -- citation always claimed.
      -- Charter (in-house) retirement plan:
      --   * PhysProof/Physics/QFT/FreeField/SecondQuantization.lean
      --     (same NEW file, +~200 LOC, charter Layer 9): Γ(U) a(f) Γ(U)⁻¹
      --     = a(Uf) intertwining for creation/annihilation, then Segal
      --     field covariance by (anti)linearity; needs the one-particle
      --     rep acting on smeared solutions f̃ = restriction of f̂ to H_m
      --     (WignerRep.lean above supplies the one-particle action).
    "freeScalarField_translations_generated_axiom",
      -- s799 (2026-08-06 audit P0 §3). Stone tie for the free scalar
      -- field: the translation subgroup t ↦ U(t·e_μ, 1) of the Fock
      -- Poincare rep is a strongly continuous unitary group generated
      -- by the second-quantized P_μ — supplies the repaired
      -- WightmanTheory.translations_generated field (the s796 one-link
      -- gap: "U(a) = e^{iaP}" previously lived in a docstring only).
      -- `private axiom` in
      -- PhysProof/Physics/QFT/FreeField/ScalarField.lean.
      -- Charter (in-house) retirement plan — names the DISCHARGED
      -- Stone layer:
      --   * PhysProof/Physics/QFT/FreeField/SecondQuantization.lean
      --     (same NEW file, +~250 LOC, charter Layer 8): realize the
      --     translation subgroup as the spectral unitary group of a
      --     represented spectral measure of dΓ(P_μ); then the tie
      --     discharges from the s797/s798 unconditional Stone layer, Borel
      --     grade since s904 (the measurable-grade originals deleted s905)
      --     (stones_theorem_forward_borel_unconditional,
      --     spectralGenerator_extends_borel_unconditional /
      --     spectralGenerator_restriction_borel_unconditional,
      --     spectralUnitaryGroup_strong_continuity — StonesTheorem.lean)
      --     with no remaining hypothesis.
    "freeScalarField_locality_axiom",
      -- Session 239 (docstring-declared Mathlib debt; ledgered s711).
      -- Locality / microcausality of the free scalar field: bosonic
      -- commutation — the commutator of φ(f) and φ(g) vanishes — for
      -- spacelike-separated test
      -- function supports, via the CCR plus vanishing of the
      -- Pauli-Jordan commutator function Δ(x−y) off the light cone
      -- (Streater-Wightman §3.3). `private axiom` in
      -- PhysProof/Physics/QFT/FreeField/ScalarField.lean (~line 897).
      -- Charter (in-house) retirement plan:
      --   * PhysProof/Physics/QFT/FreeField/PauliJordan.lean
      --     (NEW, ~450 LOC, charter Layer 2 + Layer 9): the Pauli-
      --     Jordan distribution Δ_m as the odd Lorentz-invariant
      --     solution of the Klein-Gordon equation; support-in-the-
      --     light-cone theorem via Lorentz invariance + antisymmetry
      --     (every spacelike vector is conjugate to its negative).
      --     Builds on the in-house TemperedDistribution layer.
      --   * Consumer-side closure in ScalarField.lean (+~150 LOC,
      --     charter Layer 9): CCR for Segal fields reduces the
      --     commutator to Im⟨f̃, g̃⟩ = Δ_m(f, g).
    "bosonGramPerm_cons_laplace",
      -- Session 235 (docstring-declared Mathlib debt; ledgered s711).
      -- Laplace expansion of the matrix PERMANENT (unsigned det
      -- analog) along the first row, stated for the bosonic Gram
      -- permanent: bosonGramPerm h (Fin.cons f g) k
      -- = ∑_j ⟨f, k j⟩ · bosonGramPerm h g (k ∘ j.succAbove).
      -- Partitions Perm (Fin (n+1)) by the image of 0. Supplies ONLY
      -- the combinatorial identity — sesquilinearity, the Sym-quotient
      -- reduction, and the operator-level adjointness a/a† all come
      -- from proved lemmas. Marcus-Minc *Permanents* §II.2;
      -- Bapat-Raghavan Ch. 7. `private axiom` in
      -- PhysProof/Physics/QFT/FreeField/FockSpace.lean (~line 764).
      -- Charter (in-house) retirement plan:
      --   * PhysProof/Mathlib/Permanent.lean (NEW, ~300 LOC, charter
      --     Layer 8 support): in-house `Matrix.permanent` over a
      --     commutative ring with the `succAbove`-row Laplace
      --     expansion, proved by re-indexing Perm (Fin (n+1)) ≃
      --     Fin (n+1) × Perm (Fin n) (`Equiv.Perm.decomposeFin`,
      --     already in Mathlib) — the same bijection Mathlib's
      --     `Matrix.det_succ_row_zero` uses, minus the sign.
      --     Discharge specializes to the Gram-matrix entries.
    "fermionDualMapExt_add",
    "fermionDualMapExt_smul",
      -- Session 235 arc (docstring-declared axiomatization; ledgered
      -- s711). Additivity and conjugate-scalar homogeneity of the
      -- conjugate-linear exterior-power dual lift fermionDualMapExt :
      -- from the n-th exterior power ⋀^n h to ⋀^n (Dual ℂ h) over ℂ —
      -- two of the three characterizing
      -- properties (with the generator action fermionDualMapExt_ιMulti)
      -- of the Riesz duality realizing the Slater-determinant inner
      -- product on the fermionic n-particle sector. Axiomatized because
      -- no semilinear universal property for AlternatingMap /
      -- exteriorPower exists in-tree; downstream proofs
      -- (conj_inner_symm, re_inner_nonneg, definite of
      -- fermionSectorCore) consume only the three properties.
      -- Reed-Simon Vol. II §X.7 Prop X.26. `private axiom`s in
      -- PhysProof/Physics/QFT/FreeField/FockSpace.lean (~lines
      -- 1692-1698).
      -- Charter (in-house) retirement plan:
      --   * PhysProof/Mathlib/AntiExteriorDual.lean (NEW, ~700 LOC,
      --     charter Layer 8): explicit construction of the dual lift
      --     through symmetric-group averaging (alternation) on
      --     PiTensorProduct, mirroring the bosonic
      --     conjGramOnPiTensor_left machinery already proved in
      --     FockSpace.lean (~260 LOC for the symmetric case); the
      --     alternating case adds the sign character. Replaces all
      --     three fermionDualMapExt* axioms (data + ιMulti + add +
      --     smul) with a def and three lemmas.
    "baez_huerta_commutative_axiom",
      -- Session 239 (docstring-declared Mathlib debt; ledgered s711).
      -- The Baez-Huerta commutative diagram for GUT embeddings: the
      -- two paths SM → SU(5) → Spin(10) and SM → PatiSalam → Spin(10)
      -- give the same group homomorphism —
      -- inclSU5_Spin10 ∘ inclSM = inclPS_Spin10 ∘ inclSM_PS.
      -- Georgi-Glashow, Pati-Salam, and Spin(10) GUTs as faces of one
      -- unified structure. The two embedding morphisms are themselves
      -- axioms (explicit Clifford-algebra constructions not yet built
      -- in-tree), so asserting their commutation sits at the same
      -- trust level. Baez & Huerta, *Bull. AMS* 47 (2010), Thm 3 +
      -- §5-6 (2013 Levi L. Conant Prize). `private axiom` in
      -- PhysProof/Physics/GUT/Spin10Model.lean (~line 268).
      -- Charter (in-house) retirement plan:
      --   * PhysProof/Physics/GUT/CliffordEmbeddings.lean (NEW,
      --     ~1,200 LOC, charter Layer 6): concrete Clifford-algebra
      --     Cl(10) model of Spin(10), explicit constructions of
      --     inclSU5_Spin10 (via the exterior-algebra ΛC⁵ spinor rep)
      --     and inclPS_Spin10 (via Spin(4)×Spin(6) ↪ Spin(10)),
      --     retiring the two embedding axioms; the commutation is
      --     then a finite computation on generators per Baez-Huerta
      --     §6, discharging this axiom as a theorem.
      --   Consumer: GUP pillar (gup release track) — this is the
      --   single axiom-kind blocker on that track as of s711.
    -- ══════════════════════════════════════════════════════════════
    -- Session 787: thirteen axioms that were NEVER TRIAGED.
    --
    -- `scripts/axiom-stratification.py` assigns level 2 only by membership
    -- in THIS list and defaults everything else to level 4 "Physics
    -- Extended" — i.e. research-frontier, retires-only-when-the-physics-
    -- settles. Eighteen axioms were sitting in that default. A source
    -- triage of all eighteen (s787) found ZERO frontier conjectures: every
    -- one is buildable. Thirteen of the eighteen even OPEN their docstring
    -- with the literal words "Mathlib debt axiom (session 23…)" while
    -- appearing nowhere in this list. Two of them —
    -- `spectral_theorem_axiom` and `su_n_simply_connected_axiom` — sit in
    -- the axiom closure of 44 and 43 of the project's 368 graph nodes
    -- respectively, so the default bucket was asserting "the physics is
    -- unsettled" about two of the most load-bearing build-queue items in
    -- the repository. See docs/AXIOM-LEDGER.md §2.
    --
    -- Deliberately NOT added: `correspondence_falsifier_specified_to_H1`
    -- (SheafOfSorries) — a paper-§6 falsifier axiom that CLAUDE.md
    -- preserves by design, since the correspondence must be able to FAIL
    -- under its hypotheses. It is not debt. Also not added:
    -- `contagion.`, which is not an axiom at all but a stratification
    -- parser artifact matching a continuation line of a diagnostic string
    -- literal in Linter.lean.
    -- "spectral_theorem_axiom" — entry REMOVED s797 (prop-2026-08-02-004):
    -- the axiom was DELETED (superseded by the proved spectral_theoremB,
    -- s781; tombstone in SpectralTheorem.lean preserves the s733
    -- ZFC-independence finding). spectralPVM_exists_axiom stays: its
    -- spectralPVM consumer chain is still live (fresh grep s797).
    "spectralPVM_exists_axiom",
    -- "tendsto_product_tfc_axiom" — entry REMOVED s905 (road-001 step B): the
    -- private axiom (SpectralTheorem.lean, session 239) was DELETED. Its only
    -- consumer, `tendsto_product_tfc`, had been deleted at s902 (successor
    -- `pvmBorelOp_mul`, SpectralMeasure.lean), leaving the axiom orphaned.
    -- "integralBounded_indicatorBdd_tendsto_axiom" — entry REMOVED s905 (road-001
    -- step D): the private axiom (PVMIntegration.lean, session 239; kernel-REFUTED
    -- s803 by `integralBounded_indicatorBdd_tendsto_axiom_yields_false`) was
    -- DELETED once its last consumer, the wrapper
    -- `integralBounded_indicatorBdd_tendsto`, went with the `integralUnbounded`
    -- bloc. Successor statement: `pvmBorelOp_indicatorBdd_tendsto_axiom_form`
    -- (pure kernel). `.refuted-axioms.json` carries it under `retired`.
      -- Charter Layer 1 (functional analysis). The retirement is SUPERSEDE,
      -- not prove: restate at Borel grade against `BorelPVM` alongside
      -- `spectral_theoremB` (Stage 5 of
      -- META/spectral-general-case-program-2026-07-23.md, Stage 1 landed
      -- s746 as `boundedBorelPVM_tie`), then DELETE the all-sets axioms
      -- and their `Exists.choose` routes. ~1.5-3 k LOC for spectral_theoremB
      -- + ~500-800 to migrate the spectralPVM consumers + ~600-1000 for
      -- product multiplicativity + ~400-700 for continuity-from-below.
      -- Do NOT attempt to repair the dyadic-sampling route: s192/s342
      -- proved the factored pointwise step FALSE for general measurable f.
    "cameron_martin_withDensity_axiom",
      -- Charter Layer 3 (measure theory on infinite-dimensional spaces).
      -- Cameron-Martin quasi-invariance for Gaussian measures. ~800 LOC.
    "gaugeElement_inv_continuous_axiom",
      -- Charter Layer 7 (principal bundles). Continuity of inversion in the
      -- gauge group. ~200-350 LOC.
    "son_simple_axiom",
    "psu_simple_axiom",
      -- Charter Layer 6 (compact simple Lie groups). Simplicity of so(n) and
      -- psu(n) as Lie algebras. ~1.2-1.8 k and ~600-900 LOC respectively.
      -- Sibling `su_n_simply_connected_axiom` is level 3 (established
      -- literature, ~2-3 k LOC) and stays out of this list.
      -- REMOVED 2026-09-19 (s906): "countEigsBelow_eq_spectrum_count". This
      -- entry priced the in-house build at ~400-600 LOC under its 2026-08-06
      -- `hminors` guard, and that build is DONE: the axiom is now the theorem
      -- `countEigsBelow_eq_spectrum_count_proved` in
      -- Foundations/ComputableAnalysis/SturmCount.lean, with exactly the same
      -- hypotheses and a pure-kernel closure, and the axiom declaration is
      -- deleted. What made it reachable for GENERAL Hermitian matrices was
      -- weak Cauchy interlacing in count form, built in-house at
      -- Analysis/Hermitian/CauchyInterlacing.lean -- a theorem Mathlib does
      -- not have either. The estimate was accurate at the scale it measured:
      -- SturmCount.lean is 572 lines on its own, against the ~400-600 this entry
      -- predicted. The interlacing dependency it rests on is a further 861
      -- lines (CauchyInterlacing.lean), which this entry never priced because
      -- nobody had noticed the general case needed a theorem Mathlib does not
      -- have; 1433 lines all told.
      --
      -- REMOVED 2026-09-08: "bisectLimit_is_eigenvalue_axiom" and
      -- "bisectNth_converges_to_ith_axiom". They were never build-queue debt:
      -- each is KERNEL-REFUTED (`False` from each alone; audit unit S3,
      -- countermodel `!![-1,0,-2; 0,-2,0; -2,0,1]`) and both were deleted, the
      -- refutations kept in hypothesis form and registered in
      -- `.refuted-axioms.json` -> `retired`. A refuted axiom is a false
      -- statement, not work we are queued to build; listing one here reads as
      -- "planned" and hides a soundness defect -- the same class
      -- `prop-2026-08-12-012` was filed against. What IS queued is the
      -- mathematics the two restated wrappers now need: the Sturm count for
      -- unreduced tridiagonal matrices (~600-900 LOC) plus the bisection
      -- invariant (~150-250 LOC), tracked as open sorrys in
      -- FiniteDimSpectral.lean rather than as axioms.
    "relu_discriminatory_axiom",
      -- Foundations/ComputableAnalysis/CybenkoLemma1.lean. ReLU is
      -- discriminatory in Cybenko's sense. ~150 LOC.
    "uniq_through_adapter",
      -- Foundations/Metatheory/Lean4LeanAdapter.lean. Rides with the
      -- Lean4Lean port that also retires the five IsDefEq axioms
      -- (Carneiro arXiv:2403.14064). ~2 k LOC for the whole adapter.
    "minlos_extension_axiom",
      -- Analysis/Measure/Cylindrical.lean (s850, prop-2026-08-17-001).
      -- Minlos's theorem: on a separable countably-Hilbert nuclear space a
      -- cylindrical measure with continuous characteristic functional is
      -- the cylindrical trace of a probability measure on the weak dual.
      -- Charter (in-house) retirement plan, charter Layer 3:
      --   * PhysProof/Analysis/Measure/Kolmogorov.lean (NEW, ~0.6 k LOC):
      --     general projective-limit theorem over Mathlib's
      --     projectiveFamilyContent (the kolmogorov_extension4 residual).
      --   * PhysProof/Analysis/Measure/Minlos.lean (NEW, ~3.5-4 k LOC):
      --     nuclear concentration + measurable projection onto WeakDual,
      --     ported from the Douglas-Hoback `bochner` Lean 4 proof (0 sorry /
      --     0 axiom, Mathlib v4.33.0-rc1); the finite-dimensional Bochner
      --     step is NOT needed because the marginals are given. Statement
      --     kept verbatim-compatible so the discharge is a type bridge
      --     (ofMeasure marginals + finite-dimensional charFun uniqueness).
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
    "Spin10SpinorAnomalyFreeHolds.placeholder",
      -- Anomaly safety of the Spin(10) chiral spinor: A(16) = 0 because
      -- so(10) admits no totally symmetric cubic invariant d^{abc}
      -- (SO(N) anomaly-safe for N ≠ 6). Georgi 1982 Ch. 29; Bilal
      -- arXiv:0802.0634 §5. Added s647 (audit): replaces the
      -- by-construction-true conjunct anomaly_spin10_spinor16.value = 0
      -- in the Spin(10) capstones. Retirement: in-house Spin(2n)
      -- representation theory (chiral spinor weights + no cubic
      -- symmetric invariant), Physics/GUT/AnomalyCancellation.lean.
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
      -- GravityIsEquationOfStateHolds.placeholder RETIRED (session 613):
      -- redefined as the genuine ∀-quantified Jacobson statement and proved
      -- from jacobson_einstein_from_thermodynamics. Jacobson 1995
      -- "Thermodynamics of spacetime: the Einstein equation of state",
      -- arXiv:gr-qc/9504004 — now a theorem, no longer an axiom.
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

/-! ### Retired axiom — `stepFun_tendsto_ae_of_finite_borel_measure`

The session-253 axiom `stepFun_tendsto_ae_of_finite_borel_measure` was retired
in session 402. It asserted μ-a.e. *pointwise* convergence of dyadic
left-endpoint approximants `f(⌊t·2ⁿ⌋/2ⁿ) → f(t)` for any finite Borel μ and
any bounded measurable `f`. Session 342's Statement Verification Protocol
flagged it FALSE: take `f` = indicator of dyadic rationals; for Lebesgue-a.e.
`t` (an irrational), `f(t) = 0` but `f(⌊t·2ⁿ⌋/2ⁿ) = 1` for every `n`, so
pointwise convergence fails on a set of full measure. The averaged form
`(1/μ(I_n(t))) ∫_{I_n(t)} f dμ → f(t)` (Lebesgue differentiation, Vitali
family on the dyadic basis) is the true statement; the original axiom
conflated pointwise and averaged convergence.

The axiom had **no live consumers in code** — it was a session-253 dead
intention for an upstream-Mathlib plumbing path that was never written. The
moral content for continuous `f` lives in
`stepFun_tendsto_continuous_of_finite_borel_measure` below (sorry-free since
session 342). The measurable-f variant, when needed, must be stated in the
averaged form. The downstream chain (`weighted_stepFun_L2_convergence`,
`cauchySeq_stepApprox_measurable_fixed`, `stepApprox_convergence`,
`norm_integralBounded_le` [deleted s905], `ib_resolvent_left_inverse`) does not call this
axiom; the s342 docstring named it as morally upstream of the closure plan,
not as a mechanical dependency.

References for the true (averaged) statement:
* Reed & Simon, *Methods of Modern Mathematical Physics* Vol. I, Thm VII.2.
* Rudin, *Real & Complex Analysis*, 3rd ed., §7.
* Bogachev, *Measure Theory* Vol. II, §5.8.
* Mathlib: `Besicovitch.vitaliFamily`, `VitaliFamily.ae_tendsto_average`. -/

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

/-- **The physical premise, as a type rather than a sentence** (s801 repair).

    `ArisesFromOrthogonalizingEvolution E τ` holds when `E` and `τ` really are
    the mean energy above ground state and the orthogonalization time of *some*
    unitary evolution on *some* Hilbert space carrying a normalized state to an
    orthogonal one.

    **Why this is an uninterpreted predicate.** Stating it properly needs the
    unbounded spectral calculus (charter Layer 1) — a Hilbert space, a
    self-adjoint `H`, a normalized `ψ`, `⟨ψ, H ψ⟩ = E` and `⟨ψ, e^{-iHτ/ℏ} ψ⟩ = 0`.
    None of that is available at this layer. Declaring the predicate
    uninterpreted is the project's standard move for a premise that is real but
    not yet formalizable (`DIRECTIVES.md`: replace a `True` placeholder with an
    opaque Prop plus a named axiom, so `#print axioms` surfaces the debt).

    **What it adds, alone and jointly (corrected s919).** On its own an
    uninterpreted `ℝ → ℝ → Prop` adds no strength: every predicate is a model of
    it. It does not stand alone, though. Jointly with
    `margolus_levitin_action_lower_bound_axiom`, a reading is a model exactly
    when it accepts no pair of positive reals with `E · τ < piHbarHalfJouleSeconds`.
    So `fun _ _ => True` is NOT a joint model: it reinstates the pre-s801
    bare-positivity statement, which `margolus_levitin_bare_positivity_yields_false`
    refutes. (Until s919 this docstring said any model could read the predicate
    as `True`; that holds for the predicate alone, not for the pair.) Joint
    models exist — the threshold reading
    `fun E τ => piHbarHalfJouleSeconds ≤ E * τ` and the `fun _ _ => False`
    reading — so the pair introduces no inconsistency, which is precisely what
    the unguarded field did. The intended reading (pairs that come from actual
    orthogonalizing evolutions) can be a joint model only if the constant does
    not exceed `π ℏ / 2`, because the bound is attained; that is why
    `piHbarHalfJouleSeconds` is exactly `h / 4` since s919. -/
axiom ArisesFromOrthogonalizingEvolution : ℝ → ℝ → Prop

/-- **Orthogonalizing-evolution witness.** A pair `(E, τ)` capturing
    the mean energy above ground state (in joules) and the
    orthogonalization time (in seconds) of a unitary quantum
    evolution that takes some normalized state to an orthogonal
    state. This structure is the abstraction layer for the
    Margolus-Levitin bound: the axiom `margolus_levitin_action_lower_bound_axiom`
    asserts that *any* such witness satisfies `E·τ ≥ π·ℏ/2`.

    **⚠ REPAIRED s801 — the premise used to live in this docstring only.**
    Until session 801 the structure carried exactly two reals and two
    positivity proofs, and the sentence "the structure existence is the
    physical premise (some unitary evolution exists with these parameters)"
    was the whole of the physics. Nothing in the type said it. So *every*
    pair of positive reals inhabited the structure, and
    `margolus_levitin_action_lower_bound_axiom` — which quantifies over
    inhabitants — asserted `E·τ ≥ π·ℏ/2` for all of them. Taking
    `E = τ = 10⁻²⁰` gives `10⁻⁴⁰ ≥ 1.6566 × 10⁻³⁴`, refuted by `norm_num`:
    the axiom was FALSE, and `False` was derivable in the live environment.
    Kernel-checked at the time of repair; the record is
    `margolus_levitin_bare_positivity_yields_false` below, which is stated in
    hypothesis form so it never invokes the axiom.

    The citation was never the problem. Margolus–Levitin 1998 §2 is exactly
    right; what went missing in transcription was every hypothesis that makes
    it true. This is the *citation true, transcription false* pattern found in
    `weighted_stepFun_L2_convergence` (s800/s801) and in the s751 junk-set
    reading — third instance, and the first where the missing content was a
    structure field rather than a clause.

    The `arises` field below is the repair: an inhabitant now requires the
    physical premise, so the axiom quantifies over evolutions again instead of
    over arbitrary number pairs. It returns the axiom to honest recorded debt —
    neither provable nor refutable at this layer, which is the correct state
    for a Mathlib-gap axiom.

    **Census verdict (s904).** `ArisesFromOrthogonalizingEvolution` is an
    uninterpreted axiom predicate with no producer and no eliminator, so nothing
    inhabits the `arises` field at this layer — by the s801 decision above, not
    by oversight. The structure is neither provably empty nor provably inhabited
    here (the s904 witness-census fleet, 43/43 rows compiler-settled, confirmed
    no honest witness exists; `Validation/QuantumSpeedLimitDatumTest.lean`
    already states that nothing inhabits it). Minting a witness would need an
    axiom asserting the predicate at a point — the same debt in a worse place —
    so the row is suppressed as a human verdict, not filled:
    unwitnessed-by-design (retire this marker with the predicate itself). -/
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
  /-- **The physical premise (s801).** These two numbers are the mean energy
      and orthogonalization time of an actual unitary evolution between
      orthogonal states — not merely two positive reals. Without this field
      the ML axiom is false; see the structure docstring. -/
  arises : ArisesFromOrthogonalizingEvolution meanEnergyJoules durationSeconds

/-- **π·ℏ/2 in joule-seconds — exactly `h / 4` (repaired s919).** The
    Margolus-Levitin minimum-action constant. Since `ℏ = h / (2π)`,
    `π · ℏ / 2 = h / 4` identically, and the 2019 SI redefinition fixes
    `h = 6.62607015 × 10⁻³⁴ J·s` exactly, so
    `π · ℏ / 2 = 1.6565175375 × 10⁻³⁴ J·s` with no rounding at all. Stored as
    the rational coefficient `16565175375 / 10¹⁰` times `10⁻³⁴` to permit
    `norm_num` reasoning. `piHbarHalfJouleSeconds_eq_planck_div_four` in
    `Foundations/InformationThermodynamics/MargolusLevitin.lean` checks the
    coefficient against `h / 4`. The constant is the threshold that no
    orthogonalizing evolution can cross from below.

    **⚠ REPAIRED s919: the constant used to be rounded UP.** Until session 919
    this was `16566 / 10000 × 10⁻³⁴ = 1.6566 × 10⁻³⁴` J·s, documented as a
    truncation from `ℏ = 1.0545 × 10⁻³⁴ J·s` and `π/2 ≈ 1.5708` (those inputs
    give `1.6564…`, not `1.6566`). It exceeded the true floor `h / 4` by
    `8.24625 × 10⁻³⁹` J·s. The bound is attained (the two-level gate of
    Margolus–Levitin 1998 §3 has `⟨E⟩ · τ = π ℏ / 2` exactly), so under the
    documented reading of `ArisesFromOrthogonalizingEvolution` the axiom below
    was false at every saturating evolution; the s919 axiom sweep
    kernel-checked that against the old value. It was not a Lean
    inconsistency, since the predicate is opaque, but it was an axiom that
    could never be retired once the predicate got its real definition.
    `piHbarHalfJouleSeconds_le_planck_div_four` (same module) guards against
    rounding it up again. -/
noncomputable def piHbarHalfJouleSeconds : ℝ :=
  (16565175375 / 10000000000) * (10 : ℝ) ^ (-34 : ℤ)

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
    Estimated 50–80 lines once the Mathlib infrastructure lands.

    **Tight, not over-rounded (s919).** `piHbarHalfJouleSeconds` is exactly
    `h / 4 = π ℏ / 2`
    (`InformationThermodynamics.piHbarHalfJouleSeconds_eq_planck_div_four`), so
    the saturating two-level gate of Margolus–Levitin 1998 §3 meets this bound
    with equality. While the constant was rounded up to `1.6566 × 10⁻³⁴` that
    gate violated it. The statement text is unchanged; its threshold is now
    lower by `8.24625 × 10⁻³⁹` J·s (relative `≈ 5 × 10⁻⁵`). -/
axiom margolus_levitin_action_lower_bound_axiom (e : OrthogonalizingEvolution) :
    e.meanEnergyJoules * e.durationSeconds ≥ piHbarHalfJouleSeconds

/-- **The tripwire for the s801 repair: bare positivity is not enough.**

Until session 801, `OrthogonalizingEvolution` carried only two reals and their
positivity, so `margolus_levitin_action_lower_bound_axiom` said exactly what
this theorem's hypothesis says — and this theorem shows that sentence entails
`False`. The witness is not delicate: `E = τ = 10⁻²⁰` J·s gives
`10⁻⁴⁰ ≥ 1.6566 × 10⁻³⁴`, which `norm_num` refutes. Any pair whose product
falls below the constant does the same, which is every pair small enough — a
nanojoule for a nanosecond is already 15 orders of magnitude under.

**Why this theorem exists rather than a comment.** The repair is one structure
field (`arises`), and a field is easy to delete: it looks like an unused
hypothesis, `#lint` will not miss it, and no test covers a premise nobody
constructs. Correcting prose with prose is the failure this project keeps
rediscovering, so the correction ships as something that *fails*. Delete
`arises`, or weaken it back to positivity, and this theorem stops being a
statement about a discarded past design and starts being a derivation of
`False` — from an axiom the build still carries.

**Hypothesis form, per the s800 idiom.** It consumes the *statement* of the
bare-positivity claim and never the axiom, so the countermodel is kernel-checked
without a closed proof of `False` entering the environment. `assert_not_axiom`
below pins that property.

Related: the same "citation true, transcription false" mechanism refuted
`weighted_stepFun_L2_convergence` (s800 at `H = ℂ`, s801 in general). There the
missing content was a hypothesis clause; here it was a structure field. -/
theorem margolus_levitin_bare_positivity_yields_false
    (h : ∀ E τ : ℝ, 0 < E → 0 < τ → E * τ ≥ piHbarHalfJouleSeconds) : False := by
  have hE : (0:ℝ) < (10:ℝ) ^ (-20 : ℤ) := by positivity
  have hb := h ((10:ℝ) ^ (-20 : ℤ)) ((10:ℝ) ^ (-20 : ℤ)) hE hE
  rw [piHbarHalfJouleSeconds] at hb
  norm_num at hb

assert_no_sorry margolus_levitin_bare_positivity_yields_false
assert_not_axiom margolus_levitin_bare_positivity_yields_false uses
  margolus_levitin_action_lower_bound_axiom

end PhysProof.Axioms

end -- close MathLibDebt noncomputable section

-- ===== END PhysProof/Axioms/MathLibDebt.lean =====

-- ===== BEGIN PhysProof/Foundations/InformationThermodynamics/MargolusLevitin.lean =====

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

namespace PhysProof
namespace InformationThermodynamics

open PhysProof.Axioms

/-! ## Margolus-Levitin structural inequality -/

/-- **Margolus-Levitin orthogonalization-time bound (structural).**
    For any unitary evolution that takes a normalized quantum state
    to an orthogonal state, the product of mean energy above ground
    state and orthogonalization time is bounded below by `π·ℏ/2`:

        ⟨E⟩ · τ  ≥  π · ℏ / 2.

    This is the structural promotion of the dimensionless saturation
    coefficient `15708/10000` already anchored as a `Measurement` in
    `Validation.QuantumSpeedLimitTest`. Discharged against the
    principled axiom `margolus_levitin_action_lower_bound_axiom` in
    `Axioms.MathLibDebt`, which names the precise Mathlib gap
    (Stone's theorem + spectral functional calculus for unbounded
    self-adjoint operators).

    **Saturation.** The bound is achieved by an optimal two-level
    quantum gate (Margolus-Levitin §3): a two-state Hamiltonian
    `H = E_0 |E_0⟩⟨E_0| + E_1 |E_1⟩⟨E_1|` evolving the equal
    superposition `|+⟩ → |−⟩` in time `τ = πℏ/(E_1 - E_0)` with
    mean energy `⟨E⟩ = (E_1 - E_0)/2`. Since s919 the constant is
    exactly `π·ℏ/2 = h/4` (`piHbarHalfJouleSeconds_eq_planck_div_four`),
    so this gate meets the bound with equality; while the constant was
    rounded up to `1.6566 × 10⁻³⁴` J·s the gate would have violated
    it. -/
theorem margolus_levitin_action_lower_bound (e : OrthogonalizingEvolution) :
    e.meanEnergyJoules * e.durationSeconds ≥ piHbarHalfJouleSeconds :=
  margolus_levitin_action_lower_bound_axiom e

/-! ## The constant is exactly `h / 4` (s919) -/

/-- **The Margolus-Levitin constant is exactly `h / 4`** with the SI-exact Planck constant
    `h = 662607015 / 10⁸ × 10⁻³⁴ J·s`. Since `ℏ = h / (2π)`, `π · ℏ / 2 = h / 4`
    identically, so this pins `piHbarHalfJouleSeconds` to the Margolus-Levitin floor
    itself, with no rounding in either direction.

    **Why it lives here and not beside the constant.** Adding declarations to
    `Axioms/MathLibDebt.lean` changes the order in which Lean v4.30.0-rc1 precomputes
    exported axiom closures, and at the order produced by placing these two theorems
    there, the exported entry of `OrthogonalizingEvolution` drops
    `ArisesFromOrthogonalizingEvolution` (s919, measured). Downstream `#print axioms`
    then under-reports, and the positive pin in
    `Validation/QuantumSpeedLimitDatumTest.lean` fails. This module already carries the
    other facts about the constant, so the guards sit here. -/
theorem piHbarHalfJouleSeconds_eq_planck_div_four :
    piHbarHalfJouleSeconds = (662607015 / 100000000) * (10 : ℝ) ^ (-34 : ℤ) / 4 := by
  unfold piHbarHalfJouleSeconds
  norm_num

/-- **Rounding guard (s919): the constant does not exceed `π ℏ / 2 = h / 4`.**
    This is the load-bearing direction. The Margolus-Levitin bound is attained (the
    two-level gate above), so a constant above `h / 4` makes
    `margolus_levitin_action_lower_bound_axiom` false at every saturating evolution,
    while a constant at or below it keeps the axiom a faithful (or weaker)
    transcription. Until s919 the constant was `1.6566 × 10⁻³⁴` J·s, above `h / 4`,
    and this theorem would have been false. It is proved directly by `norm_num`,
    independently of the equality above, so rounding the coefficient up again breaks
    it even if the equality is edited too. -/
theorem piHbarHalfJouleSeconds_le_planck_div_four :
    piHbarHalfJouleSeconds ≤ (662607015 / 100000000) * (10 : ℝ) ^ (-34 : ℤ) / 4 := by
  unfold piHbarHalfJouleSeconds
  norm_num

/-! ## Positivity -/

/-- **The Margolus-Levitin lower bound is strictly positive.** Since
    `π · ℏ / 2 = h / 4 = 1.6565175375 × 10⁻³⁴ J·s > 0`, the action-product threshold
    is non-degenerate. -/
theorem piHbarHalfJouleSeconds_pos :
    (0 : ℝ) < piHbarHalfJouleSeconds := by
  unfold piHbarHalfJouleSeconds
  positivity

/-- **Action product is strictly positive for any orthogonalizing
    evolution.** Mean energy and duration are both strictly positive
    by structure invariants, so their product is too. -/
theorem orthogonalizingEvolution_action_pos (e : OrthogonalizingEvolution) :
    (0 : ℝ) < e.meanEnergyJoules * e.durationSeconds :=
  mul_pos e.meanEnergyJoules_pos e.durationSeconds_pos

/-- **Action product reaches the threshold.** Combining the
    Margolus-Levitin bound with positivity: every orthogonalizing
    evolution's action product is at least the strictly-positive
    threshold `π·ℏ/2 > 0`. Trivial chaining; useful as a
    canonicalized statement. -/
theorem orthogonalizingEvolution_action_pos_threshold (e : OrthogonalizingEvolution) :
    (0 : ℝ) < e.meanEnergyJoules * e.durationSeconds ∧
      e.meanEnergyJoules * e.durationSeconds ≥ piHbarHalfJouleSeconds :=
  ⟨orthogonalizingEvolution_action_pos e,
   margolus_levitin_action_lower_bound e⟩

/-! ## Connection to the Validation coefficient -/

/-- **The ML action threshold exceeds 10⁻³⁴ J·s.**

    A magnitude sanity check on the constant, and nothing more: it
    proves `piHbarHalfJouleSeconds > 1 × 10⁻³⁴`, which holds because
    the coefficient `16565175375/10¹⁰` exceeds `1`.

    **What this theorem is not.** It does *not* state the dimensionless
    form `(E·τ)/ℏ ≥ π/2`; dividing the structural inequality by `ℏ`
    would need an `ℏ` constant this module does not carry, and no
    theorem here performs that division. The arithmetic behind the
    prose relation is real — `piHbarHalfJouleSeconds = 1.6565175375 × 10⁻³⁴`
    J·s over `ℏ ≈ 1.054571817 × 10⁻³⁴` J·s is `≈ 1.5707963 ≈ π/2`, matching
    the `15708/10000` coefficient in
    `Validation.QuantumSpeedLimitTest` — but it is stated, not proved.
    (Session 889 corrected three prose sites in this file that had
    advertised a `margolus_levitin_dimensionless_form` theorem which
    has never existed.) -/
theorem margolus_levitin_threshold_above_one :
    piHbarHalfJouleSeconds > (1 : ℝ) * (10 : ℝ) ^ (-34 : ℤ) := by
  unfold piHbarHalfJouleSeconds
  have h10 : (0 : ℝ) < (10 : ℝ) ^ (-34 : ℤ) :=
    zpow_pos (by norm_num) _
  have hcoeff : (1 : ℝ) < 16565175375 / 10000000000 := by norm_num
  have := mul_lt_mul_of_pos_right hcoeff h10
  simpa [one_mul] using this

/-! ## Derivation of the Lloyd ops-ceiling -/

/-- **Lloyd ops-ceiling derivation.** Lloyd 2000 reformulates the ML
    bound as a ceiling on logical operations per unit
    `⟨E⟩·τ/ℏ`-action: `ops / (⟨E⟩·τ/ℏ) ≤ 2/π`. The dimensionless
    form `⟨E⟩·τ/ℏ ≥ π/2` of the ML bound, when read as "every
    orthogonalizing operation costs at least `π/2` units of action,"
    immediately gives the inverse ceiling: at most `1/(π/2) = 2/π`
    operations per unit action. This theorem witnesses the
    rational arithmetic identity `(π/2) × (2/π) = 1` at the rational
    truncation level used by the project (`15708/10000 × 6366/10000
    ≈ 1.0000` to 4-decimal precision).

    The `998/1000 ≤ product ≤ 1002/1000` band reflects the rational
    truncation: `(15708 × 6366) / 10⁸ = 99,997,128 / 10⁸ = 0.99997128`,
    which rounds to `1.000` at 3 decimal places. -/
theorem lloyd_ceiling_from_margolus_levitin_rational :
    ((15708 : ℚ) / 10000) * ((6366 : ℚ) / 10000) ∈
      Set.Icc ((998 : ℚ) / 1000) ((1002 : ℚ) / 1000) := by
  refine ⟨?_, ?_⟩ <;> norm_num

#check OrthogonalizingEvolution
#check piHbarHalfJouleSeconds
#check margolus_levitin_action_lower_bound
#check piHbarHalfJouleSeconds_eq_planck_div_four
#check piHbarHalfJouleSeconds_le_planck_div_four
#check piHbarHalfJouleSeconds_pos
#check orthogonalizingEvolution_action_pos
#check orthogonalizingEvolution_action_pos_threshold
#check margolus_levitin_threshold_above_one
#check lloyd_ceiling_from_margolus_levitin_rational

end InformationThermodynamics
end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry InformationThermodynamics.margolus_levitin_action_lower_bound
end PhysProof
-- ============================================================

-- ===== END PhysProof/Foundations/InformationThermodynamics/MargolusLevitin.lean =====

-- ===== BEGIN PhysProof/Validation/QuantumSpeedLimitDatumTest.lean =====

set_option autoImplicit false
set_option relaxedAutoImplicit false
-- The @dashboard / PLAIN blocks above carry long prose lines (session 269).
set_option linter.style.longLine false
namespace PhysProof

open PhysProof.Axioms

/-! # Making the Margolus-Levitin axiom refutable in form

`margolus_levitin_action_lower_bound_axiom` (`Axioms/MathLibDebt.lean`) asserts that any
orthogonalizing evolution satisfies `⟨E⟩ · τ ≥ π ℏ / 2`. It is one of the project's
principled Mathlib-debt axioms, and — per `docs/AXIOM-LEDGER.md` §4 — the only
zero-coverage axiom that is a genuine inequality rather than an opaque placeholder.

**What empirical grounding of an axiom looks like.** A measured action value cannot refute
the axiom by itself, because nothing in the theory says a given number *came from* an
orthogonalizing evolution. `OrthogonalizingEvolution` carries an uninterpreted field
`arises : ArisesFromOrthogonalizingEvolution E τ`, and nothing inhabits it. So the honest
chain quantifies over the datum and takes the realization as an explicit premise:

    (∀ x in the datum's interval, some orthogonalizing evolution realizes x)
      → the datum lies at or above π ℏ / 2

and contrapositively, a datum dipping below the floor refutes that premise. This is the one
place the axiom is empirically load-bearing: every statement about rational literals in this
library is provable by arithmetic alone, so the *physical premise predicate* — not the
inequality — is where the world gets a vote.

**Why the datum stays abstract.** Fixing a concrete measurement would make the second
theorem's antecedent refutable in-file, which is the s725 vacuous-antecedent class (repaired
at `Validation/ParticlePhysics/SpectralTest.lean:419-431`, where a
`¬consistentWith → ¬T` shape was provable from the in-file consistency fact alone, leaving
the hypothesis as dead weight). Here the polarity is the reverse: because `m` is
universally quantified and no concrete measurement is fixed, the antecedent is genuinely
open, and the pair is falsifiable in form without being vacuous.

**What would close it (F1b).** An action datum in joule-seconds with a scalar and an
uncertainty, taken in the ML-limited regime — a saturating point would satisfy the positive
lock trivially. Ness et al. 2021 (Sci. Adv. 7, eabj9119) observe the MT/ML crossover but
publish no such scalar; Bason et al. 2012 was not obtained. Note also that
`piHbarHalfJouleSeconds` is exactly `π ℏ / 2 = h / 4` with the SI-exact `h`
(`piHbarHalfJouleSeconds_eq_planck_div_four`, s919), so the chain's floor carries no
rounding: a datum is adjudicated against the Margolus-Levitin floor itself, and a
saturating datum sits exactly on it. Until s919 this note called the constant a 5-digit
truncation; it was in fact `1.6566 × 10⁻³⁴` J·s, rounded UP about `5 × 10⁻⁵` relative
above `h / 4`, so a narrow datum at true saturation would have satisfied the hypothesis of
`ml_falsified_by_sub_threshold_datum` and wrongly refuted the realization premise.

## Theorems
- `ml_axiom_predicts_action_datum_in_Ici` : the positive direction, under the realization
  premise. Consumes the ML axiom through the Foundations wrapper.
- `ml_falsified_by_sub_threshold_datum` : the modus tollens, via `Measurement.falsifies`.

## Axiom closure
Deliberately NOT `assert_pure_kernel`. The pins below assert positively that both project
axioms appear: `margolus_levitin_action_lower_bound_axiom` enters through the wrapper, and
`ArisesFromOrthogonalizingEvolution` rides in through the `arises` field of the structure
named in the binder. A chain that did not carry them would not be testing the axiom.
-/

/-- **The ML axiom predicts that a realized action datum clears the floor.**

    If every value in the measurement's interval is the action product `⟨E⟩ · τ` of some
    genuine orthogonalizing evolution, then the whole interval lies in
    `[π ℏ / 2, ∞)` — the measurement is consistent with the Margolus-Levitin bound.

    The realization hypothesis `hT` is the physical content; the inequality itself comes
    from the axiom, through `InformationThermodynamics.margolus_levitin_action_lower_bound`. -/
theorem ml_axiom_predicts_action_datum_in_Ici (m : Measurement)
    (hT : ∀ x ∈ m.interval, ∃ e : OrthogonalizingEvolution,
      e.meanEnergyJoules * e.durationSeconds = x) :
    m.consistentWith (Set.Ici piHbarHalfJouleSeconds) := by
  intro x hx
  obtain ⟨e, he⟩ := hT x hx
  rw [Set.mem_Ici, ← he]
  exact InformationThermodynamics.margolus_levitin_action_lower_bound e

/-- **A sub-threshold action datum refutes the realization premise.**

    The modus tollens of the above, via `Measurement.falsifies`. If a measurement's interval
    is *not* contained in `[π ℏ / 2, ∞)` — some value dips below the Margolus-Levitin floor
    — then it is false that every value in that interval arises from an orthogonalizing
    evolution.

    **Reading the refutation honestly.** The conclusion negates the *premise*, not the
    axiom. A physicist facing a real sub-floor datum has two horns: the measured values did
    not come from genuine orthogonalizing evolutions (mis-measurement, wrong regime, an
    evolution that never reaches orthogonality), or the Margolus-Levitin bound itself fails.
    The kernel cannot choose between them; it can only certify that the conjunction is
    untenable. That is the most an axiom-grounding chain can honestly deliver. -/
theorem ml_falsified_by_sub_threshold_datum (m : Measurement)
    (hViolation : ¬ m.consistentWith (Set.Ici piHbarHalfJouleSeconds)) :
    ¬ (∀ x ∈ m.interval, ∃ e : OrthogonalizingEvolution,
      e.meanEnergyJoules * e.durationSeconds = x) :=
  Measurement.falsifies (fun hT => ml_axiom_predicts_action_datum_in_Ici m hT) hViolation

#check ml_axiom_predicts_action_datum_in_Ici
#check ml_falsified_by_sub_threshold_datum

end PhysProof

-- Positive axiom pins: this chain MUST carry both project axioms, or it is not
-- testing the Margolus-Levitin assumption at all.
namespace PhysProof
assert_no_sorry ml_axiom_predicts_action_datum_in_Ici
assert_no_sorry ml_falsified_by_sub_threshold_datum
assert_uses_axiom_matching ml_axiom_predicts_action_datum_in_Ici uses
  "PhysProof.Axioms.margolus_levitin_action_lower_bound_axiom"
assert_uses_axiom_matching ml_axiom_predicts_action_datum_in_Ici uses
  "PhysProof.Axioms.ArisesFromOrthogonalizingEvolution"
assert_uses_axiom_matching ml_falsified_by_sub_threshold_datum uses
  "PhysProof.Axioms.margolus_levitin_action_lower_bound_axiom"
end PhysProof

-- ===== END PhysProof/Validation/QuantumSpeedLimitDatumTest.lean =====

-- ===== BEGIN PhysProof/Wheeler/Thermodynamics.lean =====

/-!
# Wheeler cluster E — thermodynamic & holographic limits (7-refutation, 23, 47)

Wheeler's metaphor 7 imagines the universe as a computer "of infinite size,
complexity, ... power, ... sophistication ...". Modern physics answers metaphor 7
with hard, *finite* ceilings — and that refutation is the honest formal content of
this cluster.

The genuine new kernel here is the **Margolus–Levitin operation-rate ceiling**:

* `wheeler_finite_energy_bounds_orthogonalization_time` — a quantum system with
  finite mean energy `⟨E⟩` above its ground state needs *time at least*
  `πℏ / (2⟨E⟩)` to evolve to an orthogonal (perfectly distinguishable, i.e.
  computationally "next") state. So a finite-energy computer cannot perform
  infinitely many distinct operations per second: its rate is bounded by
  `2⟨E⟩/(πℏ)`. `wheeler_orthogonalization_time_pos` records that this minimum time
  is strictly positive — there is no "infinite power".

This theorem is **derived honestly** from the project's
`margolus_levitin_action_lower_bound`, and therefore *inherits* the named physical
axiom `margolus_levitin_action_lower_bound_axiom` (which names the precise Mathlib
gap: Stone's theorem + spectral calculus for unbounded self-adjoint Hamiltonians).
That dependency is **axiom-discharged, not a `sorry`** — running `#print axioms`
on it shows the ML axiom and Lean's three standard axioms, nothing else. We guard
it with `assert_no_sorry` (not `assert_pure_kernel`, which it would correctly fail,
because it legitimately rests on the physical ML axiom).

**Reuse-cited (proved elsewhere, embedded in the essay from their home modules):**

* metaphor 23 (hierarchy of laws/cost) and the erasure floor — Landauer's
  `kT ln 2`, experimentally confirmed (Bérut 2012, Jun 2014), lives in
  `PhysProof/Foundations/InformationThermodynamics/ThermoTriangle.lean`
  (`landauer_jun_szilard_normalized_agree`);
* metaphor 47 (centralized/bounded) and the memory ceiling — the Bekenstein bound
  and its `S = A/4` saturation live in
  `PhysProof/Foundations/Holography/BekensteinBousso.lean`
  (`canonicalTriangle_saturation_equals_one`).

**FORMALIZATION GAP.** `wheeler_finite_energy_bounds_orthogonalization_time` is a
statement about an abstract `OrthogonalizingEvolution` carrier; it presumes the
Margolus–Levitin bound rather than deriving it from first principles (that is the
content of the named axiom). It bounds the rate of *orthogonalizing* steps, which
is a specific notion of "operation"; it does not bound all conceivable physical
processes. It says the universe-as-computer is finite *given* quantum mechanics
and a finite energy budget — not that the universe *is* a computer. -/

set_option autoImplicit false
set_option linter.style.longLine false

namespace PhysProof.Wheeler

open PhysProof.Axioms InformationThermodynamics

/-- **Metaphor 7 refutation — finite energy ⇒ finite operation rate.** For any
orthogonalizing quantum evolution, the time to reach an orthogonal state is bounded
*below* by `πℏ / (2⟨E⟩)`:

    τ  ≥  piHbarHalfJouleSeconds / ⟨E⟩.

Equivalently the rate of distinct-state ("next computational state") transitions is
bounded *above* by `2⟨E⟩/(πℏ)`. A finite-energy computer therefore cannot have the
"infinite ... power" of Wheeler's metaphor 7: every distinguishing step costs a
fixed minimum of time set by the available energy.

Derived from `margolus_levitin_action_lower_bound` by dividing the action bound
`⟨E⟩·τ ≥ πℏ/2` through by the (strictly positive) mean energy.

AXIOM NOTE: this is `axiom-discharged` against `margolus_levitin_action_lower_bound_axiom`,
not closed by `sorry`; see the module docstring. FORMALIZATION GAP as noted there. -/
theorem wheeler_finite_energy_bounds_orthogonalization_time (e : OrthogonalizingEvolution) :
    piHbarHalfJouleSeconds / e.meanEnergyJoules ≤ e.durationSeconds := by
  have hE := e.meanEnergyJoules_pos
  have h := margolus_levitin_action_lower_bound e
  rw [div_le_iff₀ hE]
  linarith [h, mul_comm e.meanEnergyJoules e.durationSeconds]

/-- **Metaphor 7 refutation — the minimum operation time is strictly positive.**
The Margolus–Levitin lower bound on orthogonalization time, `πℏ/(2⟨E⟩)`, is
strictly positive for any finite mean energy — so the operation rate is strictly
finite. There is no infinite-speed computer at finite energy. -/
theorem wheeler_orthogonalization_time_pos (e : OrthogonalizingEvolution) :
    0 < piHbarHalfJouleSeconds / e.meanEnergyJoules :=
  div_pos piHbarHalfJouleSeconds_pos e.meanEnergyJoules_pos

#check @wheeler_finite_energy_bounds_orthogonalization_time
#check @wheeler_orthogonalization_time_pos

end PhysProof.Wheeler

-- ============================================================
-- Mechanical-honesty guard. This kernel is NOT pure-kernel: it honestly rests on
-- the physical Margolus-Levitin axiom (axiom-discharged, see docstring). We assert
-- only that it contains no `sorry`.
namespace PhysProof.Wheeler
assert_no_sorry wheeler_finite_energy_bounds_orthogonalization_time
assert_no_sorry wheeler_orthogonalization_time_pos
end PhysProof.Wheeler
-- ============================================================

-- ===== END PhysProof/Wheeler/Thermodynamics.lean =====

-- ===== s919 margolus-levitin-check: appended probes =====
namespace PhysProof.S919MLCheck
open PhysProof.Axioms PhysProof.InformationThermodynamics

/-- `h / 4` with the SI-exact Planck constant. -/
noncomputable def hQuarter : ℝ := (662607015 / 100000000) * (10 : ℝ) ^ (-34 : ℤ) / 4

/-- The old (pre-s919) constant. -/
noncomputable def oldConst : ℝ := (16566 / 10000) * (10 : ℝ) ^ (-34 : ℤ)

/-- The ML axiom's statement with threshold `c` and premise predicate `P`. -/
def MLFor (c : ℝ) (P : ℝ → ℝ → Prop) : Prop :=
  ∀ E τ : ℝ, 0 < E → 0 < τ → P E τ → E * τ ≥ c

-- h/4 decimal value and the over-rounding gap claimed in the docstrings
example : hQuarter = (16565175375 / 10000000000) * (10 : ℝ) ^ (-34 : ℤ) := by
  unfold hQuarter; norm_num
example : oldConst - hQuarter = (824625 / 100000) * (10 : ℝ) ^ (-39 : ℤ) := by
  unfold oldConst hQuarter; norm_num
example : hQuarter < oldConst := by unfold oldConst hQuarter; norm_num
-- "ℏ = 1.0545e-34, π/2 ≈ 1.5708 give 1.6564…, not 1.6566"
example : (10545 / 10000 : ℝ) * (15708 / 10000) < 16565 / 10000 := by norm_num
example : (16564 / 10000 : ℝ) < (10545 / 10000) * (15708 / 10000) := by norm_num

-- joint-model characterisation in the ArisesFrom docstring
example (c : ℝ) (P : ℝ → ℝ → Prop) :
    MLFor c P ↔ ¬ ∃ E τ, 0 < E ∧ 0 < τ ∧ P E τ ∧ E * τ < c := by
  constructor
  · rintro h ⟨E, τ, hE, hτ, hP, hlt⟩
    exact absurd (h E τ hE hτ hP) (not_le.mpr hlt)
  · intro h E τ hE hτ hP
    by_contra hc
    exact h ⟨E, τ, hE, hτ, hP, lt_of_not_ge hc⟩
-- `True` reading is not a joint model (with whatever the current constant is)
example : ¬ MLFor piHbarHalfJouleSeconds (fun _ _ => True) := fun h =>
  margolus_levitin_bare_positivity_yields_false (fun E τ hE hτ => h E τ hE hτ trivial)
-- threshold and False readings are joint models
example : MLFor piHbarHalfJouleSeconds (fun E τ => piHbarHalfJouleSeconds ≤ E * τ) :=
  fun _ _ _ _ h => h
example : MLFor piHbarHalfJouleSeconds (fun _ _ => False) := fun _ _ _ _ h => h.elim
-- the "true ML" reading (positive pairs at or above h/4) fails with the OLD constant
example : ¬ MLFor oldConst (fun E τ => hQuarter ≤ E * τ) := by
  intro h
  have hq : (0 : ℝ) < hQuarter := by unfold hQuarter; positivity
  have := h 1 hQuarter one_pos hq (by simp)
  unfold oldConst hQuarter at this
  norm_num at this
end PhysProof.S919MLCheck

#print axioms PhysProof.Axioms.OrthogonalizingEvolution
#print axioms PhysProof.Axioms.OrthogonalizingEvolution.mk
#print axioms PhysProof.Axioms.piHbarHalfJouleSeconds
#print axioms PhysProof.Axioms.margolus_levitin_bare_positivity_yields_false
#print axioms PhysProof.Axioms.margolus_levitin_action_lower_bound_axiom
#print axioms PhysProof.InformationThermodynamics.margolus_levitin_action_lower_bound
#print axioms PhysProof.InformationThermodynamics.piHbarHalfJouleSeconds_pos
#print axioms PhysProof.InformationThermodynamics.orthogonalizingEvolution_action_pos
#print axioms PhysProof.InformationThermodynamics.orthogonalizingEvolution_action_pos_threshold
#print axioms PhysProof.InformationThermodynamics.margolus_levitin_threshold_above_one
#print axioms PhysProof.InformationThermodynamics.lloyd_ceiling_from_margolus_levitin_rational
#print axioms PhysProof.ml_axiom_predicts_action_datum_in_Ici
#print axioms PhysProof.ml_falsified_by_sub_threshold_datum
#print axioms PhysProof.Wheeler.wheeler_finite_energy_bounds_orthogonalization_time
#print axioms PhysProof.Wheeler.wheeler_orthogonalization_time_pos
#print PhysProof.Axioms.piHbarHalfJouleSeconds
-- patched-only: the two new guards, their statements, closures, and the pure-kernel pin
#check @PhysProof.InformationThermodynamics.piHbarHalfJouleSeconds_eq_planck_div_four
#check @PhysProof.InformationThermodynamics.piHbarHalfJouleSeconds_le_planck_div_four
#print axioms PhysProof.InformationThermodynamics.piHbarHalfJouleSeconds_eq_planck_div_four
#print axioms PhysProof.InformationThermodynamics.piHbarHalfJouleSeconds_le_planck_div_four
example : PhysProof.Axioms.piHbarHalfJouleSeconds = PhysProof.S919MLCheck.hQuarter :=
  PhysProof.InformationThermodynamics.piHbarHalfJouleSeconds_eq_planck_div_four
-- the "true ML" reading IS a joint model with the patched constant
example : PhysProof.S919MLCheck.MLFor PhysProof.Axioms.piHbarHalfJouleSeconds
    (fun E τ => PhysProof.S919MLCheck.hQuarter ≤ E * τ) := by
  intro E τ _ _ h
  rw [PhysProof.InformationThermodynamics.piHbarHalfJouleSeconds_eq_planck_div_four]
  exact h
-- decimal reading in the docstring: 1.6565175375e-34
example : PhysProof.Axioms.piHbarHalfJouleSeconds = 1.6565175375e-34 := by
  unfold PhysProof.Axioms.piHbarHalfJouleSeconds; norm_num
