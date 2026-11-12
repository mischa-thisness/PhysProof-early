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
  - The mathlib Community 2019: The Lean Mathematical Library | https://arxiv.org/abs/1910.09336 | paper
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

/- PLAIN
Think of this file as a **renovation punch-list** for a house being built entirely by its own crew: it doesn't lay a single brick itself, it just writes down — room by room, with cost estimates and which contractor will do it — every piece of plumbing and wiring the building still owes itself. A few lines are already ticked off (work the crew finished and signed). The rest are sorted into two boxes: "we know exactly how to build this, just haven't yet" and "nobody anywhere knows how to build this part yet."
confidence: 84
breaks: The list is a static name-registry read by #print axioms, not a board whose items are physically ticked; retired entries keep their names for tooling continuity.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="14" y="14" width="52" height="56" rx="3" stroke="var(--text2)"/>
  <rect x="32" y="9" width="16" height="9" rx="2" stroke="var(--text2)"/>
  <rect x="21" y="26" width="7" height="7" rx="1" stroke="var(--green)"/>
  <polyline points="22.5,29.5 24,31.5 27,27" stroke="var(--green)" stroke-width="2.2"/>
  <line x1="33" y1="29.5" x2="58" y2="29.5" stroke="var(--text2)"/>
  <rect x="21" y="38" width="7" height="7" rx="1" stroke="var(--amber)"/>
  <line x1="33" y1="41.5" x2="58" y2="41.5" stroke="var(--text2)"/>
  <rect x="21" y="50" width="7" height="7" rx="1" stroke="var(--amber)"/>
  <line x1="33" y1="53.5" x2="55" y2="53.5" stroke="var(--text2)"/>
  <rect x="21" y="61" width="7" height="7" rx="1" stroke="var(--red)"/>
  <line x1="33" y1="64.5" x2="51" y2="64.5" stroke="var(--text2)"/>
</svg>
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

  (Historical, session 251.) The 2 sorrys then at `FockSpace.lean:1418,2108`
  (`BosonNParticleSpace.instCompleteSpace` and `FermionNParticleSpace.instCompleteSpace`,
  at that time `CompleteSpace` instances on the algebraic powers themselves) were NOT
  resolved by items 1-2 above.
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
  machinery.

  Sessions 328-329 carried out that refactor. Session 328 renamed the algebraic
  sectors `BosonNParticleSpaceAlg` / `FermionNParticleSpaceAlg` and defined
  `BosonNParticleSpace h n := HilbertSymmetricPower (BosonNParticleSpaceAlg h n)` and
  `FermionNParticleSpace h n := HilbertExteriorPower (FermionNParticleSpaceAlg h n)`
  (FockSpace.lean). Their `CompleteSpace` instances are `inferInstanceAs` of the
  completion instances above and depend only on `propext`, `Classical.choice` and
  `Quot.sound`. The two sorry'd instances on the algebraic powers, renamed
  `BosonNParticleSpaceAlg.instCompleteSpace` / `FermionNParticleSpaceAlg.instCompleteSpace`
  in session 328, were deleted in session 329 without being proved; FockSpace.lean
  records them as false statements. The names `BosonNParticleSpace.instCompleteSpace` /
  `FermionNParticleSpace.instCompleteSpace` now denote instances on the completion
  types, which is a different statement from the session-251 one.
-/

/- NARRATIVE
This registry records in-house construction targets and their retirement history.
The former Margolus-Levitin inequality and opaque evolution predicate have both
been replaced: spectral probability data now generate an actual unitary L² model,
and integration of a proved trigonometric estimate establishes the unchanged
energy-time bound. Equal two-level states attain its exact SI threshold. The
remaining string registry refers to targets elsewhere; it is not an axiom census.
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
import Mathlib.Util.AssertNoSorry
import PhysProof.Mathlib.IteratedTensor
import PhysProof.Mathlib.SymMapDescent
import PhysProof.Util.AssertNotAxiom
import PhysProof.Analysis.MargolusLevitinBound
import PhysProof.Analysis.OrthogonalizingSpectralEvolution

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
    -- has been RETIRED to a theorem. It stacks the scalar statement below
    -- with mlpConcat* (no Hahn-Banach).
    -- RETIRED s919: `multivariate_continuous_to_shallow_relu_uat_axiom` (session 346) —
    -- Cybenko 1989 / Hornik 1991 / Leshno-Lin-Pinkus 1993, single-output shallow ReLU
    -- universal approximation on a compact K ⊂ ℝⁿ — is a THEOREM since s919, same name
    -- and same statement, in Foundations/ComputableAnalysis/NeuralApproximation.lean
    -- (namespace ShallowRelu; no new imports). Route: Stone-Weierstrass in the
    -- ridge-cosine subalgebra of C(K, ℝ) (closed under products by product-to-sum,
    -- separates points), each ridge cosine approximated by the s249 scalar UAT composed
    -- with x ↦ w·x, shallow nets closed under +, scalar ·, constants and uniform limits.
    -- The s397 plan below (SignedRiesz.lean + CybenkoLemma1.lean) was not needed. Pure
    -- kernel, as are coordPolynomialFunction_uniform_relu_approximable,
    -- multivariate_UAT_relu_mlp_certified and universal_approximation_certified_unconditional;
    -- pinned in PhysProof.lean. The s346 entry, kept verbatim as the record:
    -- | "multivariate_continuous_to_shallow_relu_uat_axiom",
    -- | -- Cybenko 1989 / Hornik 1991 / Leshno-Lin-Pinkus 1993. Single-output
    -- | -- continuous target → single-hidden-layer ReLU MLP universal
    -- | -- approximation theorem. Strictly weaker than the retired residual
    -- | -- (single-output, no `CertifiedNeuralApprox` wrapping).
    -- | -- Charter (s397, in-house) retirement plan:
    -- | --   * PhysProof/Analysis/Measure/SignedRiesz.lean (NEW, ~400 LOC,
    -- | --     charter Layer 3): Hahn-Jordan-based signed RMK extension
    -- | --     over Mathlib's positive-functional rieszMeasure
    -- | --     (RieszMarkovKakutani.Real). Decomposes a bounded linear
    -- | --     functional φ : C(K, ℝ) → ℝ as φ⁺ - φ⁻ via Hahn decomposition,
    -- | --     then applies positive-Riesz to each piece. Builds on
    -- | --     Mathlib's SignedMeasure (VectorMeasure/Basic.lean) and
    -- | --     Hahn decomposition (VectorMeasure/Decomposition/Hahn.lean).
    -- | --   * PhysProof/Foundations/ComputableAnalysis/CybenkoLemma1.lean
    -- | --     (NEW, ~150 LOC, charter Layer 4-bridge): the ReLU
    -- | --     discriminatory property — ∫ relu(w·x + b) dμ = 0 ∀ w, b ⇒
    -- | --     μ = 0 (Cybenko 1989 Lemma 1, direct because ReLU is
    -- | --     non-zero on a half-space).
    -- | -- Discharge: Hahn-Banach (Mathlib's exists_extension_norm_eq) +
    -- | -- signed-RMK + ReLU-discriminatory contradicts a non-zero φ
    -- | -- vanishing on the closure of span{σ(w·x+b)}, so the closure is
    -- | -- all of C(K, ℝ). Phases A-E (sessions 345-348, ~1100 LOC)
    -- | -- supplied the polynomial-decomposition content; this axiom
    -- | -- closes the depth → shallow lift.
    -- RETIRED s919: `hermitian_eigenvalues₀_continuous` (session 250; Weyl 1912 /
    -- Bhatia VI.2.1) is a THEOREM since s919, same name and same statement, in
    -- PhysProof/Foundations/ComputableAnalysis/NeuralGapDetection.lean. Route: Weyl's
    -- perturbation inequality `WeylPerturbation.weyl` by the inertia (dimension-count)
    -- argument over ℝ, not the Courant–Fischer plan below; no new import. Pinned in
    -- PhysProof.lean. The s250 entry, kept verbatim as the record:
    -- | "hermitian_eigenvalues₀_continuous",
    -- | -- Weyl 1912 / Bhatia VI.2.1. Continuity of Hermitian eigenvalues in
    -- | -- matrix entries. Closes neural_extends_bf_gap_detection_unconditional
    -- | -- via the symmetrization bridge. Sessions 344+345 proved the slices
    -- | -- k = ⟨n-1, _⟩ (smallest, s344) and k = ⟨0, _⟩ (largest, s345 Stream A)
    -- | -- redundantly via Rayleigh-iInf/iSup.
    -- | -- Charter (s397, in-house) retirement plan:
    -- | --   * PhysProof/Analysis/Hermitian/CourantFischerMinMax.lean
    -- | --     (NEW, ~200 LOC, charter Layer 1): Courant-Fischer min-max
    -- | --     formula λₖ(A) = min_{V dim k+1} max_{x ∈ V, ‖x‖=1} ⟨x, Ax⟩
    -- | --     for Hermitian A, with the subspace-restriction parametric
    -- | --     form. Builds on Mathlib's Rayleigh quotient infrastructure
    -- | --     (InnerProductSpace/Rayleigh.lean) which already covers
    -- | --     smallest and largest cases. The intermediate-k case
    -- | --     (related: the former courant_fischer_intermediate_k_axiom,
    -- | --     discharged s396 and deleted by ST-A8) follows by
    -- | --     induction on k via eigenvectorBasis + orthogonal-complement
    -- | --     restriction. Closes via continuity of finite-dim min-max
    -- | --     of continuous family of bounded operators.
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
      -- s919 DEGENERATE STATEMENT: provable as typed (F is never tied to the smeared
      -- Wightman function; see degenerateStatementItems). The plan below targets the
      -- RESTATED property (boundary value = smeared 2-point function), not this one.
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
      -- s919 DEGENERATE STATEMENT: provable as typed (a bare-function square root of a
      -- C-homogeneous map; see degenerateStatementItems). The Layer-1 plan below targets
      -- the RESTATED linear, positive, self-adjoint square root on L2, not this one.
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
      --   This blocker also gates CPT and OS reconstruction axioms (per s336
      --   transferMatrix_postmortem; the Berry-Keating entry it also named was
      --   shown in s919 to be the Riemann Hypothesis, which it does not gate).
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
    -- MOVED s919: "berry_keating_operator_existence_axiom" left this list. s919 proved
    -- (pure kernel) that its statement was equivalent to the Riemann Hypothesis, so it
    -- was never infrastructure debt; it is restated and renamed `riemann_hypothesis_axiom`
    -- and listed under frontierResearchItems below. The s397 entry, kept verbatim:
    -- | "berry_keating_operator_existence_axiom",
    -- | -- Berry-Keating 1999 / Hilbert-Polya conjecture. Existence of a
    -- | -- self-adjoint operator whose eigenvalues are the imaginary parts
    -- | -- of the nontrivial zeta zeros. Closes berryKeatingConjecture_unconditional.
    -- | -- Charter (s397, in-house) retirement plan (Riemann pillar headline):
    -- | --   This axiom is the operator existence half of the Hilbert-Polya
    -- | --   spectral approach to the Riemann Hypothesis. Retiring it would
    -- | --   not prove RH but would give a Lean witness for the Hilbert-
    -- | --   Polya program in concrete form.
    -- | --   * PhysProof/Targets/RiemannHypothesis.lean (EXTEND, +~400 LOC,
    -- | --     charter Layer 1 + Layer 15): builds the candidate Berry-
    -- | --     Keating xp operator on a regularised L²(ℝ⁺) domain and
    -- | --     proves self-adjointness via Stone (using the in-house
    -- | --     stones_theorem_bijection_nontrivial discharge from L1).
    -- | --     The eigenvalue↔zero correspondence remains conjectural;
    -- | --     the axiom asserts only operator EXISTENCE, not the
    -- | --     spectral identification. The conjectural identification
    -- | --     stays as a separate frontier-research item.
    -- | --   Depends on: stones_theorem_bijection_nontrivial_axiom (above)
    -- | --   for self-adjointness construction; a theorem since s913, so this
    -- | --   dependency is met.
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
    --   summation. The type-level isomorphism is not formalized:
    --   `ClebschGordanEquivariantIso` is a bare opaque `Type`. Its
    --   `_unconditional` companion (sorry'd at this retirement) is
    --   axiom-discharged since s394 against
    --   `clebschGordan_equivariant_iso_inhabited_axiom` (entry below).
    --   Retiring that axiom requires SU(2)-rep infrastructure (Wigner
    --   D-matrices, Hall *Lie Groups* Thm 4.18, ~500-1000 LOC).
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
    --   via Mathlib's `charFun_dirac`. The Tier-2 `_unconditional` companion
    --   has been stated for `[FiniteDimensional ℝ H]` since this retirement.
    --   It was sorry'd at retirement, keyed to upstream Hilbert-space
    --   Gaussian measure theory (Bogachev *Gaussian Measures* 1998
    --   Thm 2.2.4), and has been proved since s347 iter 4 by pulling back
    --   Mathlib's `multivariateGaussian` along an orthonormal basis.
    -- KraftInequalityHolds.placeholder retired session 346 iter 16:
    --   the opaque + axiom pair was vacuously closeable (the antipattern
    --   that iter 5 retired for TruncationEigenvalueUpperBoundHolds).
    --   Replaced with a concrete `def` capturing the Kraft tsum bound,
    --   plus Tier-1 honest theorems for empty-programs and
    --   summable-le-one cases, plus an `_unconditional` companion keyed to
    --   Mathlib's `kraft_mcmillan_inequality` (which exists in
    --   `Mathlib.InformationTheory.Coding.KraftMcMillan` but requires
    --   `Finset (List α) + UniquelyDecodable`, while PhysProof has
    --   `Set ℕ + (ℕ → ℕ)`). The companion was sorry'd at retirement. Since
    --   s394 it is sorry-free, with the bridge taken as the hypothesis
    --   `h_codeword_bridge`: a length-preserving bijection `programs ≃ S` onto
    --   a uniquely decodable binary `S : Finset (List α)`. It therefore
    --   applies only to finite program sets.
    -- TruncationEigenvalueUpperBoundHolds.placeholder retired session 344:
    --   the opaque + axiom pair was vacuously closeable; replaced with a
    --   concrete `def` (trivial direction of Courant-Fischer) and a
    --   genuine proof in FiniteDimSpectral.lean. The hard direction,
    --   `truncation_eigenvalue_upper_bound_unconditional`, was sorry'd at
    --   retirement. Its statement was corrected in s394 (the inf-sup is an
    --   eigenvalue), it was axiom-discharged in s396, and since s476 it is
    --   proved via `courant_fischer_min_max` (see the RETIRED s476 note below).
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
    -- RETIRED 2026-10-22: Margolus-Levitin is proved below from the global
    -- scalar trigonometric inequality integrated against a positive-energy
    -- probability measure. The former opaque evolution predicate now has an
    -- actual strongly continuous unitary L² realization and sharp witnesses.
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
    -- RETIRED s919: `transferMatrix_contraction_axiom` (session 239, ledgered s647) — the
    -- L² contraction ‖Tψ‖ ≤ ‖ψ‖ of the Wilson transfer matrix — is a THEOREM since s919,
    -- same name and same statement text (name-preserving retirement,
    -- docs/AXIOM-DISCHARGE-PROTOCOL.md), in PhysProof/Targets/MassGapFromLattice.lean.
    -- The s919 axiom sweep proved the statement EQUIVALENT to `Measure.haar univ = 1`
    -- over the measures the file then used (Mathlib's `Measure.haar` is
    -- `haarMeasure (Classical.arbitrary _)`): a claim about Classical.choice, neither
    -- provable nor refutable (META/s919-scope/axiom-sweep/lattice-transfer/). Owner-approved
    -- repair: the timeslice measures are products of `normalizedHaar G` = `haarMeasure ⊤`
    -- (total mass 1, kernel-checked), so `transferMatrix` / `TimesliceHilbert` now refer to
    -- the normalized measure. The proof (~45 lines) needed neither the planned
    -- IntegralOperatorContraction.lean Schur-test brick nor Cauchy-Schwarz: kernel ≤ 1
    -- (S ≥ 0 under trace ≤ n, including n = 0), pointwise ‖Tψ(U)‖ ≤ ‖ψ‖₁ ≤ ‖ψ‖₂ on the
    -- probability space, then the L∞ → L² bound. Pinned from the root by
    -- assert_axiom_retired + assert_pure_kernel (PhysProof.lean). The s647 entry, kept
    -- verbatim as the record:
    -- | "transferMatrix_contraction_axiom",
    -- | -- Session 239 (docstring-declared Mathlib debt; ledgered s647).
    -- | -- L² contraction of the Wilson transfer matrix: the integral
    -- | -- operator with kernel exp(−β·S_temporal) on L²(G^{3N³}, μ_Haar)
    -- | -- satisfies ‖Tψ‖ ≤ ‖ψ‖. Reed-Simon Vol. I Prop. VI.1;
    -- | -- Osterwalder-Seiler 1978 §3. `private axiom` in
    -- | -- PhysProof/Targets/MassGapFromLattice.lean (~line 1046).
    -- | -- Charter (in-house) retirement plan:
    -- | --   * PhysProof/Analysis/Measure/IntegralOperatorContraction.lean
    -- | --     (NEW, ~150 LOC, charter Layer 3): Schur-test / L²
    -- | --     integral-operator norm bound for kernels bounded by 1
    -- | --     against a probability measure, plus the compact-group
    -- | --     Haar-probability instance. The ~120-line consumer-side
    -- | --     proof in MassGapFromLattice.lean then closes via
    -- | --     Cauchy-Schwarz on the product measure (consumer: charter
    -- | --     Layer 10 lattice gauge theory).
    -- RETIRED 2026-10-19: exact theorem, preserving the original fixed-L
    -- ComputablePred statement and descriptor. Effective Gaussian-integer
    -- assembly, determinants and guarded Jacobi mesh counts prove the gap test;
    -- positive denominator scaling preserves ordered eigenvalue multiplicities.
    -- Standard Lean foundations only. The registry key and historical plan remain.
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
      -- Construction followup, 2026-10-22: RETIRED by the actual completed Fock action.
      -- Positive inverse-Fourier phase multiplication and the measure-preserving
      -- Lorentz-transpose mass-shell pullback define the one-particle isometry;
      -- its second quantization constructs the original continuous linear map.
      -- Vacuum invariance and finite-particle covariance below are now proved too.
      -- Consequently the earlier representation laws, Stone generators and vacuum
      -- uniqueness have only the standard three logical axioms; historical status
      -- notes below describe their earlier checkpoints, not current dependencies.
      -- ScalarField retains exactly joint spectral measure, spectral support and
      -- locality as model assumptions. No field-constructor or target type changed.
      -- Checked source: 1d906fb7d1b83458dae4f41c9347ac977da941f9.
      -- Evidence: META/scalar-poincare-construction-2026-10-22/report.md.
    "freeScalarField_poincareRep_mul_axiom",
      -- Completion followup, 2026-10-21: RETIRED by theorem with the exact original statement.
      -- Covariance, vacuum invariance, the actual action law and dense vacuum-word
      -- span prove multiplication of the bounded representation maps.
      -- Remaining construction assumptions: representation data, covariance, and
      -- vacuum invariance. Neither the former momentum data nor its Stone tie
      -- is used to establish continuity of the actual translation groups.
      -- Checked source: 2e921dbb414876b2c67748cbb5b41d71e4fcfe2a.
      -- Evidence: META/axiom-mass-shell-density-2026-10-21/vacuum-report.md.
      -- The historical entry and original plan below are preserved.
    "freeScalarField_poincareRep_one_axiom",
      -- Completion followup, 2026-10-18: RETIRED by proof with the same name
      -- and exact statement in ScalarField.lean. Multiplicativity makes U(1)
      -- idempotent; inner-product preservation makes it injective, hence U(1)=1.
      -- The representation, multiplication, and unitarity axioms remain live;
      -- this removes a redundant assumption, not the representation build.
      -- Checked source: 80a98a2b673b6d7a2f604c71af74a999d9a01e3b.
      -- Receipt: META/axiom-scalarfield-2026-10-18/validation.json.
    "freeScalarField_poincareRep_unitary_axiom",
      -- Completion followup, 2026-10-21: RETIRED by theorem with the exact original statement.
      -- Reversible covariance and factorial Fock growth give the one-particle
      -- isometry; completed Fock intertwining proves inner-product preservation.
      -- Remaining construction assumptions: representation data, covariance, and
      -- vacuum invariance. Neither the former momentum data nor its Stone tie
      -- is used to establish continuity of the actual translation groups.
      -- Checked source: 2e921dbb414876b2c67748cbb5b41d71e4fcfe2a.
      -- Evidence: META/axiom-mass-shell-density-2026-10-21/vacuum-report.md.
      -- The historical entry and original plan below are preserved.
    "freeScalarField_vacuum_invariant_axiom",
      -- Construction followup, 2026-10-22: RETIRED by theorem with the original type.
      -- The constructed second quantization fixes the actual zero-particle vacuum.
      -- Kernel closure is the standard three logical axioms only.
      -- Checked source: 1d906fb7d1b83458dae4f41c9347ac977da941f9.
      -- Evidence: META/scalar-poincare-construction-2026-10-22/report.md.
    "freeScalarField_vacuum_unique_axiom",
      -- Completion followup, 2026-10-21: RETIRED with the exact original statement.
      -- Actual spatial translations have weakly mixing one-particle matrix coefficients.
      -- Dense Fock covariance extends this decay to the completed nonvacuum sectors;
      -- every invariant vector is a complex multiple of the actual vacuum.
      -- Uses representation data, covariance and vacuum invariance only; no spectral
      -- condition, joint spectral measure, generator data or prior uniqueness assumption.
      -- Checked source: 2e921dbb414876b2c67748cbb5b41d71e4fcfe2a.
      -- Evidence: META/axiom-mass-shell-density-2026-10-21/vacuum-report.md.
      -- The historical entry and original plan below are preserved.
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
      -- Completion followup, 2026-10-21: RETIRED by definition with the exact original type.
      -- Coordinate Fourier phases, L2 and completed Fock continuity, and the
      -- proved group laws construct actual translation groups and their generators.
      -- Remaining construction assumptions: representation data, covariance, and
      -- vacuum invariance. Neither the former momentum data nor its Stone tie
      -- is used to establish continuity of the actual translation groups.
      -- Checked source: 2e921dbb414876b2c67748cbb5b41d71e4fcfe2a.
      -- Evidence: META/axiom-mass-shell-density-2026-10-21/vacuum-report.md.
      -- The historical entry and original plan below are preserved.
    "freeScalarField_momentum_selfAdjoint_axiom",
      -- Completion followup, 2026-10-18: RETIRED by proof with the same name
      -- and exact statement in ScalarField.lean. The existing translation tie
      -- identifies the full operator graph with a Stone generator; the proved
      -- stones_theorem_reverse supplies self-adjointness. The operator and
      -- translation-generator axioms remain live. Registry string retained.
      -- Checked source: 80a98a2b673b6d7a2f604c71af74a999d9a01e3b.
      -- Receipt: META/axiom-scalarfield-2026-10-18/validation.json.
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
      -- with spectrum {0} ∪ [m, ∞) (Reed-Simon Vol. II Prop X.45; {0} ∪ [2πm, ∞)
      -- in this library's 2π-normalised Fourier convention, s919),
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
      --     the free theory is actually located (generator 2πω(p) ≥ 2πm
      --     under Mathlib's 2π-normalised kernel, s919).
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
      -- Completion followup, 2026-10-21: RETIRED by theorem with the exact original statement.
      -- Covariance preserves vacuum-word length, whose completed length-N span
      -- is the closed particle cutoff N; hence the finite-particle domain persists.
      -- Remaining construction assumptions: representation data, covariance, and
      -- vacuum invariance. Neither the former momentum data nor its Stone tie
      -- is used to establish continuity of the actual translation groups.
      -- Checked source: 2e921dbb414876b2c67748cbb5b41d71e4fcfe2a.
      -- Evidence: META/axiom-mass-shell-density-2026-10-21/vacuum-report.md.
      -- The historical entry and original plan below are preserved.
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
      -- Construction followup, 2026-10-22: RETIRED by theorem with the original type.
      -- The exact inverse-Fourier affine-action formula identifies the transformed
      -- mass-shell restriction; completed finite-particle Segal covariance for the
      -- actual second quantization proves U(g) phi(f)x = phi(g.f)(U(g)x).
      -- Kernel closure is the standard three logical axioms only. The historical
      -- sign-repair record and original construction plan below remain preserved.
      -- Checked source: 1d906fb7d1b83458dae4f41c9347ac977da941f9.
      -- Evidence: META/scalar-poincare-construction-2026-10-22/report.md.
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
      -- s919 (sign repair): under the pre-s919 forward-transform convention of
      -- `massShellRestrictionFn` (𝓕 on the forward shell) this axiom, with
      -- vacuum_invariant + translations_generated + jointSpectralMeasure +
      -- spectralCondition, derived False: kernel record
      -- `FreeScalarSignDefect.pre_s919_free_scalar_axioms_inconsistent`
      -- (ScalarFieldSignDefect.lean, frozen hypothesis form). The def now uses
      -- 𝓕⁻. This axiom's TEXT is unchanged; its elaborated statement (through
      -- `segalFieldFn`) changed. A paper-level model of the repaired family exists
      -- (below), so the entry stays build-queue work, not a refuted member.
      -- Charter (in-house) retirement plan:
      --   * PhysProof/Physics/QFT/FreeField/SecondQuantization.lean
      --     (same NEW file, +~200 LOC, charter Layer 9): Γ(U) a(f) Γ(U)⁻¹
      --     = a(Uf) intertwining for creation/annihilation, then Segal
      --     field covariance by (anti)linearity; needs the one-particle
      --     rep acting on smeared solutions f̃ = 𝓕⁻f restricted to H_m
      --     (WignerRep.lean above supplies the one-particle action
      --     (u(a,A)h)(p) = e^{+2πi⟨a,ι(p)⟩} h(φ_Λ(p)), ι(φ_Λ p) = Λᵀι(p); s919).
    "freeScalarField_translations_generated_axiom",
      -- Completion followup, 2026-10-21: RETIRED by theorem with the exact original statement.
      -- The constructed coordinate groups give the original representation action;
      -- both full generator-graph inclusions hold by the momentum definition.
      -- Remaining construction assumptions: representation data, covariance, and
      -- vacuum invariance. Neither the former momentum data nor its Stone tie
      -- is used to establish continuity of the actual translation groups.
      -- Checked source: 2e921dbb414876b2c67748cbb5b41d71e4fcfe2a.
      -- Evidence: META/axiom-mass-shell-density-2026-10-21/vacuum-report.md.
      -- The historical entry and original plan below are preserved.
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
    "baez_huerta_commutative_axiom",
      -- s919: satisfied by the trivial pair of inclusions (both := 1), because
      -- inclSU5_Spin10 and inclPS_Spin10 are bare homs (degenerateStatementItems); it
      -- carries Baez-Huerta content once those two are restated as embeddings.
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
      -- 2026-10-16: cameron_martin_withDensity_axiom RETIRED (registry name
      -- preserved per house convention, as for freeScalarField_spectralMeasureH
      -- above). It is now a private THEOREM of the same name and byte-identical
      -- statement in GaussianMeasure.lean: the mgf field gives the real moment
      -- generating function of <xi,.> under mu.withDensity(rho_k)
      -- (GaussianMeasure.mgf_inner_withDensity, integrableExpSet = univ),
      -- Mathlib's eqOn_complexMGF_of_mgf' continues it to the complex plane,
      -- evaluation at i gives charFun of the reweighted measure
      -- (GaussianMeasure.charFun_withDensity), charFun_map_add_const plus the
      -- charFunction field give the same charFun for the translate
      -- (GaussianMeasure.charFun_map_translate), and Measure.ext_of_charFun
      -- (which consumes [SecondCountableTopology H]) identifies the measures.
      -- cameron_martin_withDensity and cameron_martin are assert_pure_kernel.
      -- Receipt: META/claude-cameron-martin-retire-2026-10-16/validation.json.
      -- Charter Layer 3 (measure theory on infinite-dimensional spaces).
      -- Cameron-Martin quasi-invariance for Gaussian measures. ~800 LOC.
      -- RESTATED s919: `[SecondCountableTopology H]` added (axiom and both
      -- theorems). The unrestricted statement implies that no type carries a
      -- diffuse probability measure on all of its subsets (no real-valued-
      -- measurable cardinal; pure-kernel hypothesis form `cm_statement_forbids_rvm`,
      -- META/s919-scope/repair/cameron-martin/CameronMartinNonseparable.lean),
      -- so ZFC does not prove it if measurable cardinals are consistent. The
      -- separable statement is the textbook one; retirement price unchanged
      -- (route: bivariate law of (<k,.>, <xi,.>) from the charFunction field,
      -- tilted char function, `Measure.ext_of_charFun`).
    -- "gaugeElement_inv_continuous_axiom" — entry REMOVED s919: the private
    -- axiom (GaugeTransformation.lean, session 239; kernel-REFUTED s919 by
    -- `gaugeElement_inv_continuous_hypothesis_yields_false`) was DELETED once
    -- `PrincipalBundle` gained the field `division_continuous` (Husemoller's
    -- continuous translation function, Fibre Bundles Ch. 4 §2). Its conclusion
    -- is now the pure-kernel theorem
    -- `GaugeTransformation.continuous_gaugeElement_inv_smul`. The estimate
    -- (~200-350 LOC) was close: the repair is ~330 net added lines across four
    -- files, most of it the frozen-record refutation.
    -- `.refuted-axioms.json` carries it under `retired`.
    "son_simple_axiom",
    "psu_simple_axiom",
      -- Completion followup, 2026-10-18: RETIRED by proof in SOConnectivity.lean,
      -- with exactly the original all-n >= 2 abstract-normal-subgroup statement
      -- for SU(n)/center (stronger than the historical Lie-algebra description
      -- below). The public psu_algebraically_simple has only the three standard
      -- Lean axioms. The SU(2) base, diagonalization, coordinate commutators and
      -- finite phase factorization close the construction. son_simple_axiom
      -- above remains live; no SO(n) simplicity retirement is claimed.
      -- Checked source: 0d913995d5d814bc24e4a4ae20d96e5f4cde92e7.
      -- Receipt: META/axiom-psu-normal-reduction-2026-10-18/validation.json.
      -- The sibling su_n_simply_connected_axiom is also RETIRED with its exact
      -- original type: continuous sphere sections, stabilizer product charts,
      -- two-chart gluing, and induction prove SU(n) simply connected.
      -- Checked source: 4d0adc23f5163a2e7ac5a59835e8577c6550fe02.
      -- Receipt: META/axiom-special-unitary-assembly-2026-10-18/targeted-validation.json.
      -- The older estimates/classifications below remain as historical plans;
      -- no registry string or classification rule changes in this followup.
      -- Subsequent sixth-retirement followup, 2026-10-18: son_simple_axiom
      -- is now RETIRED with exactly the original n >= 5 closed connected normal
      -- subgroup statement. This supersedes the preceding five-retirement
      -- note's then-current statement that SO(n) simplicity remained live.
      -- Actual line commutators, odd-dimensional vector stabilizers, subspace
      -- conjugacy and reflection-pair generation reduce both parities to the
      -- independently proved SO(3) theorem. Connectedness removes the finite
      -- scalar center. SOSimple and concrete SO(5)/SO(6) controls have strict
      -- pure-kernel checks. The registry strings and historical plans remain.
      -- Receipt: META/axiom-son-simplicity-2026-10-18/source-validation.json.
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
    -- REMOVED 2026-10-06 (s919): "relu_discriminatory_axiom". The build is
    -- DONE: the axiom is now a theorem of the same name and statement in
    -- Foundations/ComputableAnalysis/CybenkoLemma1.lean, pure kernel. The
    -- route is half-space indicators by dominated convergence, then
    -- Measure.ext_of_charFunDual, then mutual singularity. Priced ~150 LOC
    -- here; the landed proof is about 220 lines with docstrings.
    "uniq_through_adapter",
      -- Foundations/Metatheory/Lean4LeanAdapter.lean. Rides with the
      -- Lean4Lean port that also retires the five IsDefEq axioms
      -- (Carneiro arXiv:2403.14064). ~2 k LOC for the whole adapter.
    "minlos_extension_axiom",
      -- Completion followup, 2026-10-18: RETIRED by proof with the same name
      -- and exact statement in Cylindrical.lean; assert_pure_kernel checks its
      -- closure. MinlosSupport/Concentration/Projection/Minlos build the nuclear
      -- concentration, measurable weak-dual projection and exact finite-marginal
      -- bridge over the existing cylindrical extension. The Hilbertian real-line
      -- instance and a nonzero Gaussian control check inhabited hypotheses.
      -- The Douglas-Hoback port retains its pinned upstream provenance and
      -- Apache license in the supporting META receipts. Historical plan below
      -- is preserved; the registry string is not a claim of a live axiom.
      -- Checked source: 7bed19f3a6c8677ba9519bb4b8a09e48a4cb12b3.
      -- Receipt: META/axiom-minlos-assembly-2026-10-18/targeted-validation.json.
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
is years out.

Some entries are mathematics rather than physics: the Connes trace-formula and
Montgomery pair-correlation placeholders, and since s919 `riemann_hypothesis_axiom`,
an open conjecture stated verbatim as Mathlib's `RiemannHypothesis`. It sits here,
not in `mathlibDebtItems`, because no Mathlib lemma or in-house construction
retires it; only a proof of RH does. -/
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
    "ConstructorRetainsAbility.placeholder",
      -- Deutsch-Marletto constructor theory: a constructor retains
      -- its ability to perform a task after performing it. Deutsch
      -- 2013 "Constructor theory." arXiv:1210.7439. Treated as a
      -- research-direction principle.
    -- Number theory (an open mathematical conjecture, not physics)
    "riemann_hypothesis_axiom",
      -- RENAMED + RESTATED s919 (was "berry_keating_operator_existence_axiom", s250-s918).
      -- Statement: Mathlib's `RiemannHypothesis`, verbatim (Targets/RiemannHypothesis.lean).
      -- s919 proved, pure kernel, that the old statement `BerryKeatingOperatorExistenceProperty`
      -- is equivalent to RH (`berryKeatingOperatorExistenceProperty_iff_riemannHypothesis`):
      -- its operator half is the axiom-free diagonal witness
      -- `berryKeatingOperator_exists_diagonal`, and its critical-line half never mentions the
      -- operator. So the old entry never tracked operator existence; it tracked RH. The old
      -- name survives as a deprecated theorem (same statement) proved from this axiom.
      -- Carriers: berryKeatingOperatorExistenceProperty and the deprecated alias.
      -- berryKeatingConjecture_unconditional is pure kernel since s919.
      -- Retirement plan: a proof of the Riemann Hypothesis. The s397 plan (build the
      -- Berry-Keating xp operator on L²(ℝ⁺), self-adjoint via Stone) would supply only the
      -- operator half, which was already free, and so retires nothing.
      -- Open mathematical conjecture (Clay Millennium Prize), not infrastructure debt.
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

/-- The reduced Planck constant in joule-seconds, using the exact SI value
`h = 6.62607015 × 10⁻³⁴ J·s` and the identity `ℏ = h / (2π)`. -/
noncomputable def reducedPlanckJouleSeconds : ℝ :=
  ((662607015 / 100000000) * (10 : ℝ) ^ (-34 : ℤ)) / (2 * Real.pi)

theorem reducedPlanckJouleSeconds_pos : 0 < reducedPlanckJouleSeconds := by
  unfold reducedPlanckJouleSeconds
  positivity

/-- A normalized positive-energy spectral distribution whose actual unitary
phase evolution has zero overlap at time `τ` and finite mean energy `E`.

This replaces the historical opaque predicate with a construction, without
assuming an energy-time inequality. `OrthogonalizingSpectralEvolution` realizes
every witness in complex L², proves strong continuity and unitarity, identifies
its mean energy and overlap, and constructs an equal two-level witness for every
positive `E`. Continuous and unbounded spectra are allowed. Finite first moment
is enough; membership in the unbounded Hamiltonian's operator domain is not
silently imposed. Identifying a particular experimental system with this model
remains a separate physical premise. -/
def ArisesFromOrthogonalizingEvolution (E τ : ℝ) : Prop :=
  OrthogonalizingSpectralEvolution.Witness reducedPlanckJouleSeconds E τ

/-- Mean energy and positive orthogonalization time of a spectral unitary
quantum evolution. The `arises` field supplies actual spectral data, and the
Margolus-Levitin lower bound is proved from those data below.

Historical repairs remain relevant: s801 added the physical premise because
positivity alone implies a false bound; s919 corrected an upward-rounded
threshold to exact `h/4`. The counterexample to bare positivity is retained.
The former unwitnessed-by-design marker is retired with the opaque predicate:
`OrthogonalizingEvolution.twoLevel` now constructs an inhabitant for every
positive mean energy. -/
structure OrthogonalizingEvolution where
  /-- Mean energy above ground state, in joules. -/
  meanEnergyJoules : ℝ
  /-- Orthogonalization time, in seconds. -/
  durationSeconds : ℝ
  /-- Mean energy is strictly positive. -/
  meanEnergyJoules_pos : 0 < meanEnergyJoules
  /-- Duration is strictly positive. -/
  durationSeconds_pos : 0 < durationSeconds
  /-- Actual spectral realization of the two parameters. -/
  arises : ArisesFromOrthogonalizingEvolution meanEnergyJoules durationSeconds

/-- The exact Margolus-Levitin action threshold `πℏ/2 = h/4` in joule-seconds.
The rational form preserves the existing public constant and its arithmetic
rounding guards. Before s919 this constant was rounded upward; the sharp
witness below would refute that older value. -/
noncomputable def piHbarHalfJouleSeconds : ℝ :=
  (16565175375 / 10000000000) * (10 : ℝ) ^ (-34 : ℤ)

/-- Exact conversion from the phase convention to the existing SI threshold. -/
theorem pi_mul_reducedPlanck_div_two :
    Real.pi * reducedPlanckJouleSeconds / 2 = piHbarHalfJouleSeconds := by
  unfold reducedPlanckJouleSeconds piHbarHalfJouleSeconds
  field_simp [Real.pi_ne_zero]
  ring

/-- The Margolus-Levitin action bound, now a theorem. The historical `_axiom`
name is retained for downstream source compatibility. Its proof integrates
`cos x ≥ 1 - (2/π)(x + sin x)` against the spectral probability measure and
uses the real and imaginary parts of the vanishing overlap. No speed-limit
inequality is included among the realization premises. -/
theorem margolus_levitin_action_lower_bound_axiom (e : OrthogonalizingEvolution) :
    e.meanEnergyJoules * e.durationSeconds ≥ piHbarHalfJouleSeconds := by
  rcases e.arises with ⟨μ, hμ, hpos, hint, hmean, horth⟩
  letI : MeasureTheory.IsProbabilityMeasure μ := hμ
  have hbound := Analysis.margolus_levitin_spectral_action_bound μ
    reducedPlanckJouleSeconds e.meanEnergyJoules e.durationSeconds
    reducedPlanckJouleSeconds_pos e.durationSeconds_pos.le hpos hint hmean
    (OrthogonalizingSpectralEvolution.cosine_integral_eq_zero μ _ _ horth)
    (OrthogonalizingSpectralEvolution.sine_integral_eq_zero μ _ _ horth)
  simpa only [pi_mul_reducedPlanck_div_two] using hbound

/-- Equal superposition of ground energy zero and excited energy `2E`.
This constructs actual orthogonalizing evolution, rather than requiring a
speed-limit witness as an input. -/
noncomputable def OrthogonalizingEvolution.twoLevel (E : ℝ) (hE : 0 < E) :
    OrthogonalizingEvolution where
  meanEnergyJoules := E
  durationSeconds := Real.pi * reducedPlanckJouleSeconds / (2 * E)
  meanEnergyJoules_pos := hE
  durationSeconds_pos := OrthogonalizingSpectralEvolution.twoLevel_duration_pos _ _
    reducedPlanckJouleSeconds_pos hE
  arises := OrthogonalizingSpectralEvolution.twoLevel_witness _ _
    reducedPlanckJouleSeconds_pos hE

/-- The existing threshold is attained for every positive mean energy. -/
theorem OrthogonalizingEvolution.twoLevel_action (E : ℝ) (hE : 0 < E) :
    (twoLevel E hE).meanEnergyJoules * (twoLevel E hE).durationSeconds =
      piHbarHalfJouleSeconds := by
  change E * (Real.pi * reducedPlanckJouleSeconds / (2 * E)) = _
  rw [OrthogonalizingSpectralEvolution.twoLevel_action _ _ hE.ne',
    pi_mul_reducedPlanck_div_two]

/-- Concrete nonvacuity of the carrier used by the public bound. -/
theorem orthogonalizingEvolution_nonempty : Nonempty OrthogonalizingEvolution :=
  ⟨OrthogonalizingEvolution.twoLevel 1 (by norm_num)⟩

example : (OrthogonalizingEvolution.twoLevel 1 (by norm_num)).meanEnergyJoules = 1 := rfl
example : ¬ ArisesFromOrthogonalizingEvolution 1 0 :=
  OrthogonalizingSpectralEvolution.not_witness_zero_time _ _

assert_pure_kernel ArisesFromOrthogonalizingEvolution
assert_pure_kernel margolus_levitin_action_lower_bound_axiom
assert_pure_kernel OrthogonalizingEvolution.twoLevel
assert_pure_kernel OrthogonalizingEvolution.twoLevel_action
assert_pure_kernel orthogonalizingEvolution_nonempty

/-- **The tripwire for the s801 repair: bare positivity is not enough.**

Until session 801, `OrthogonalizingEvolution` carried only two reals and their
positivity, so `margolus_levitin_action_lower_bound_axiom` said exactly what
this theorem's hypothesis says — and this theorem shows that sentence entails
`False`. The witness is not delicate: `E = τ = 10⁻²⁰` J·s gives
`10⁻⁴⁰ ≥ 1.6565175375 × 10⁻³⁴`, which `norm_num` refutes. Any pair whose product
falls below the constant does the same. Here the proposed positive energy and
duration have product 10⁻⁴⁰ J·s, strictly below the exact threshold.

**Why the counterexample remains.** Positivity alone is insufficient; the
spectral realization field is essential. The current implementation constructs
that field using a genuine two-level system and derives the bound for arbitrary
spectral witnesses. This theorem preserves the original regression against
mistaking an arbitrary positive pair for an orthogonalizing evolution.

**Hypothesis form, per the s800 idiom.** It consumes the *statement* of the
bare-positivity claim and never the (historical) axiom, so the countermodel is
kernel-checked without a closed proof of `False` entering the environment. The strict
`assert_pure_kernel` guard below pins that property; the older `assert_not_axiom` pin
is kept as a record but cannot fail since the 2026-10-22 retirement.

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
-- Since the 2026-10-22 retirement `margolus_levitin_action_lower_bound_axiom` is a theorem, so the
-- `assert_not_axiom` pin above can no longer fail; the strict guard below carries the property now.
assert_pure_kernel margolus_levitin_bare_positivity_yields_false

/-! ## Active vs. Retired Partition of `mathlibDebtItems`

`mathlibDebtItems` (43 entries) retains retired historical registry strings for
tooling and audit continuity. Below we separate `mathlibDebtItems` into its exact
17 currently live `axiom` declarations (`activeMathlibDebtItems`) and its 26
retired entries (`retiredMathlibDebtItems`), proving exact counts and a disjoint
set partition over `String` in pure kernel. -/

/-- The 17 entries of `mathlibDebtItems` that remain live `axiom` declarations in `PhysProof`. -/
def activeMathlibDebtItems : List String :=
  [
    "wightman_forward_tube_analyticity_axiom",
    "wightman_reconstruction_antiunitary_axiom",
    "borchers_wightman_hk_net",
    "borchers_wightman_hk_gap_transfer",
    "os_reconstruction_with_mass_gap_and_nontriviality_axiom",
    "transferMatrix_spectral_square_root_exists",
    "cubitt_perez_wolf_encoding",
    "cubitt_perez_wolf_encoding_computable",
    "cubitt_perez_wolf_encoding_halting",
    "constructive_yang_mills_existence_axiom",
    "LieAlgValued1FormIsSmooth.placeholder",
    "LieAlgValued2FormIsSmooth.placeholder",
    "LieGroupRepIsSmooth.placeholder",
    "clebschGordan_equivariant_iso_inhabited_axiom",
    "freeScalarField_locality_axiom",
    "baez_huerta_commutative_axiom",
    "uniq_through_adapter"
  ]

/-- The 26 entries of `mathlibDebtItems` whose `axiom` declarations have been retired
(proved as theorems or superseded in-tree while keeping historical registry strings). -/
def retiredMathlibDebtItems : List String :=
  [
    "SymmetricPower_normedAddCommGroup_innerProductSpace",
    "ExteriorPower_normedAddCommGroup_innerProductSpace",
    "mathlib_debt_limit_kernel_weak_star",
    "pathVelocity_coords",
    "pathVelocity_const_coords",
    "finite_lattice_gap_decidable_axiom",
    "freeScalarField_separable_axiom",
    "freeScalarField_poincareRep_axiom",
    "freeScalarField_poincareRep_mul_axiom",
    "freeScalarField_poincareRep_one_axiom",
    "freeScalarField_poincareRep_unitary_axiom",
    "freeScalarField_vacuum_invariant_axiom",
    "freeScalarField_vacuum_unique_axiom",
    "freeScalarField_energyMomentumOp_axiom",
    "freeScalarField_momentum_selfAdjoint_axiom",
    "freeScalarField_spectralMeasureH_axiom",
    "freeScalarField_jointSpectralMeasure_axiom",
    "freeScalarField_spectralCondition_axiom",
    "freeScalarField_poincareRep_domain_axiom",
    "freeScalarField_covariance_axiom",
    "freeScalarField_translations_generated_axiom",
    "spectralPVM_exists_axiom",
    "cameron_martin_withDensity_axiom",
    "son_simple_axiom",
    "psu_simple_axiom",
    "minlos_extension_axiom"
  ]

/-- Number of currently live Mathlib-debt / build-queue axioms in `mathlibDebtItems`. -/
def activeMathlibDebtCount : ℕ := activeMathlibDebtItems.length

/-- Number of retired historical entries retained in `mathlibDebtItems`. -/
def retiredMathlibDebtCount : ℕ := retiredMathlibDebtItems.length

theorem activeMathlibDebtCount_eq : activeMathlibDebtCount = 17 := rfl

theorem retiredMathlibDebtItems_length : retiredMathlibDebtItems.length = 26 := rfl

theorem retiredMathlibDebtCount_eq : retiredMathlibDebtCount = 26 := rfl

theorem mathlibDebtCount_eq : mathlibDebtCount = 43 := rfl

theorem active_add_retired_eq_mathlibDebtCount :
    activeMathlibDebtItems.length + retiredMathlibDebtItems.length = mathlibDebtCount := rfl

theorem active_retired_list_disjoint :
    ∀ s ∈ activeMathlibDebtItems, s ∉ retiredMathlibDebtItems := by decide

theorem active_retired_disjoint :
    List.Disjoint activeMathlibDebtItems retiredMathlibDebtItems :=
  fun s ha hr => active_retired_list_disjoint s ha hr

theorem activeMathlibDebtItems_subset :
    activeMathlibDebtItems ⊆ mathlibDebtItems := by decide

theorem retiredMathlibDebtItems_subset :
    retiredMathlibDebtItems ⊆ mathlibDebtItems := by decide

theorem mathlibDebtItems_subset_active_append_retired :
    mathlibDebtItems ⊆ activeMathlibDebtItems ++ retiredMathlibDebtItems := by decide

theorem mem_mathlibDebtItems_iff_active_or_retired (s : String) :
    s ∈ mathlibDebtItems ↔ s ∈ activeMathlibDebtItems ∨ s ∈ retiredMathlibDebtItems :=
  ⟨fun h => List.mem_append.mp (mathlibDebtItems_subset_active_append_retired h),
   fun h => h.elim (fun ha => activeMathlibDebtItems_subset ha)
     (fun hr => retiredMathlibDebtItems_subset hr)⟩

#check @activeMathlibDebtItems
#check @retiredMathlibDebtItems
#check @activeMathlibDebtCount
#check @activeMathlibDebtCount_eq
#check @retiredMathlibDebtItems_length
#check @active_add_retired_eq_mathlibDebtCount
#check @mem_mathlibDebtItems_iff_active_or_retired

example : activeMathlibDebtCount = 17 := activeMathlibDebtCount_eq
example : retiredMathlibDebtItems.length = 26 := retiredMathlibDebtItems_length
example : activeMathlibDebtItems.length + retiredMathlibDebtItems.length = mathlibDebtCount :=
  active_add_retired_eq_mathlibDebtCount

assert_pure_kernel activeMathlibDebtItems
assert_pure_kernel retiredMathlibDebtItems
assert_pure_kernel activeMathlibDebtCount
assert_pure_kernel retiredMathlibDebtCount
assert_pure_kernel activeMathlibDebtCount_eq
assert_pure_kernel retiredMathlibDebtItems_length
assert_pure_kernel retiredMathlibDebtCount_eq
assert_pure_kernel mathlibDebtCount_eq
assert_pure_kernel active_add_retired_eq_mathlibDebtCount
assert_pure_kernel active_retired_list_disjoint
assert_pure_kernel active_retired_disjoint
assert_pure_kernel activeMathlibDebtItems_subset
assert_pure_kernel retiredMathlibDebtItems_subset
assert_pure_kernel mathlibDebtItems_subset_active_append_retired
assert_pure_kernel mem_mathlibDebtItems_iff_active_or_retired

end PhysProof.Axioms
