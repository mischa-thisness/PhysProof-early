# s919 axiom sweep — group qft-axioms

Probes compile with `bash META/s919-scope/axiom-sweep/probe.sh <file>` from the repo root.
Each verdict below is appended as soon as its probe compiled.

## 1. wightman_forward_tube_analyticity_axiom — DEGENERATE_TRUE
- Site: PhysProof/Physics/QFT/Axioms/CPTTheorem.lean:781 (property def :538).
- Probe: META/s919-scope/axiom-sweep/qft-axioms/ForwardTubeDegenerate.lean (compiles).
- The property's only dependence on `qft` is the number `‖qft.vacuum‖²`. Witnesses:
  `ζ₀ = (i,0,0,0)`, `F = fun _ => (‖Ω‖:ℂ)^2` (constant, `analyticOn_const`).
- `example : type_of% @PhysProof.wightman_forward_tube_analyticity_axiom := @...provable` checks.
- `#print axioms`: [propext, Classical.choice, Quot.sound].
- The axiom docstring itself names this witness and declines it as "not semantically honest";
  the honest-count consequence is that the statement, not the proof, is the defect: the axiom
  asserts nothing the kernel cannot prove. Retirement: replace by the theorem, or restate the
  property so that `F` is tied to `qft.smearedWightmanFunction` boundary values.

## 2. OSHamiltonian_axiom — DEGENERATE_TRUE
- Site: PhysProof/Analysis/FunctionalIntegral/ReflectionPositivity.lean:548.
- Probe: META/s919-scope/axiom-sweep/qft-axioms/OSHamiltonianDegenerate.lean (compiles).
- Type is the bare `OSHilbertSpace rp → OSHilbertSpace rp`; `fun _ => id` inhabits
  `type_of% @PhysProof.ReflPos.OSHamiltonian_axiom`. Closure of the model: kernel three.
- Already admitted in its own docstring ("inhabited by `id`", a dependency MARKER). Data
  axiom, so retirement = `def OSHamiltonian := fun _ => id` would let downstream prove the
  (false-in-spirit) `OSHamiltonian = id`; the honest retirement is to delete the marker or
  give the type its generator properties (Hille–Yosida build-queue item).

## 3–4. mathlib_debt_limit_cluster_decomposition / mathlib_debt_limit_temperedness — DEGENERATE_TRUE
- Sites: PhysProof/Physics/QFT/Constructive/ThermodynamicLimit.lean:1301 and :1343.
- Probe: META/s919-scope/axiom-sweep/qft-axioms/ThermoLimitCollapse.lean (compiles).
- `theorem S919QFT.cluster_decomposition_provable : type_of% @…mathlib_debt_limit_cluster_decomposition`
  and `S919QFT.temperedness_provable : type_of% @…mathlib_debt_limit_temperedness`, both
  `#print axioms` = [propext, Classical.choice, Quot.sound].
- Mechanism: `hdec` is uniform in `f`; `_hrep` makes each `S_L` (L ≥ 1) homogeneous; hence
  S_L = S_{L+1} for L ≥ 1 (the s803 collapse, here from `_hrep` alone), the limit is
  `os_1.schwingerFn`, and the conclusions are `os_1.cluster_decomposition` / `os_1.temperedness`.
- Non-vacuity checked in the same file (constant family of `trivialOSTheory` satisfies both
  hypotheses), so this is not an empty-binder artefact.
- PRIOR ART: the same proofs were compiled in s903 audit S6
  (META/batch1-soundness-2026-09-08/probes/S6-schwingerfamily-3.lean); the axioms are still
  live. This sweep re-checks against the current tree with the exact-statement check.
  The defect is the hypothesis `hdec` (constant outside `∀ f`), queued as prop-2026-08-10-001
  (per the U48 audit verdict); while it stands the two axioms are not debt.

## 5–6. borchers_wightman_hk_net / borchers_wightman_hk_gap_transfer — CONSISTENT_BY_CONSTRUCTION
- Sites: PhysProof/Physics/QFT/Axioms/HaagKastler.lean:736 and :809.
- Probe: META/s919-scope/axiom-sweep/qft-axioms/HKTrivialNet.lean (compiles, all closures kernel three).
- Model `trivHK.{u} : HKTheory.{u,u}`: every local algebra and the global algebra is
  `PUnit.{u+1} → ℂ`; inclusions, embeddings and Poincaré automorphisms are `StarAlgHom.id`;
  vacuum = evaluation at the point. Truncated correlations vanish identically, so
  `trivHK_hasMassGap : ∀ Δ > 0, trivHK.hasMassGap Δ` (C = 1).
- `hkNet_model : type_of% @PhysProof.borchers_wightman_hk_net := fun _ => trivHK` (inhabits
  the net axiom's type); `hkGapTransfer_model` proves the gap-transfer statement with the opaque
  net interpreted as `hkNet_model` — the pair has a model, so it is consistent.
- `hk_pair_satisfiable`: ∃ net : (∀ {FI : Type v} … {H : Type u} …, WightmanTheory FI H → HKTheory.{u,u}),
  ∀ … qft, ∀ Δ, qft.hasMassGap Δ → (net qft).hasMassGap Δ — the conjunction of the two axiom types,
  net bound as a variable, is satisfiable (kernel three). Anchor
  `noncomputable example : type_of% @PhysProof.borchers_wightman_hk_net.{u, v} := fun _ => trivHK` checks.
- Gap transfer is not provable as stated (the net is opaque), so not PROVABLE/DEGENERATE.
- DOWNSTREAM DEGENERACY (the real finding): `borchersWightmanHKNetProperty_axiom_free` proves
  `BorchersWightmanHKNetProperty qft` for every `qft` with no axiom, and
  `example : type_of% @PhysProof.borchersWightmanHKNetProperty := …` checks. So the in-tree
  theorem `borchersWightmanHKNetProperty` and `wightman_to_haagKastler_unconditional` carry
  the two axioms in their closure for a conclusion the kernel proves from a net that ignores
  `qft`. `HKTheory.hasMassGap` constrains only truncated correlations, which a commutative
  one-point net makes identically zero; `HKTheory` has no field forcing the net to be
  generated by `qft`'s fields. Retirement cost: zero for the consumers (swap in the trivial
  witness), but that is relabeling; the honest fix is a statement that ties `hk` to `qft`
  (e.g. `hk.net.globalAlgebra` acting on `H`, vacuum state = ⟨Ω, · Ω⟩).

## 7. wightman_reconstruction_antiunitary_axiom — UNDETERMINED (hypothesis decorative)
- Site: PhysProof/Physics/QFT/Axioms/CPTTheorem.lean:1270 (property def :1194).
- Probe: META/s919-scope/axiom-sweep/qft-axioms/CPTJostHypothesisFree.lean (compiles, kernel three).
- `jost_holds : ∀ qft, JostPointReflectionProperty qft` axiom-free (forward tube degenerate +
  the in-tree theorems `bargmann_hall_wightman_extension_axiom`, `jost_point_total_reflection_axiom`).
  `antiunitary_axiom_iff_unconditional`: the axiom at `qft` ⇔ `∃ Θ : CPTOperator H, ΘΩ = Ω ∧
  Θ D ⊆ D ∧ ∀ a v∈D, Θ U(a,1) v = U(−a,1) Θ v`. No field operator appears: the CPT content
  (Θ φ(f) Θ⁻¹ = φ(f^CPT)) is absent.
- Why not decided. Every WightmanTheory with dim H ≥ 2 needs an infinite-dimensional unitary
  representation of PoincareCover (an abstract hom SL(2,ℂ) → U(n) is trivial — unipotents are
  conjugate to their own dilations — and translation spectrum is Lorentz-invariant, so finite-dim
  theories have H = ℂΩ, where complex conjugation works). For "nice" theories Θ exists:
  conjugation in the spectral (momentum) representation commutes with P, fixes a real Ω and
  preserves the finite-particle domain; for any countable-dimensional D an Ω-fixing ONB inside D
  (Gram–Schmidt) gives Θ with ΘD = D when translations are trivial. The statement quantifies over
  ARBITRARY Poincaré- and field-invariant dense domains D; I believe it can fail for a pathological
  uncountable-dimensional D, but a counter-model needs a from-scratch infinite-dimensional
  WightmanTheory (no axiom-free one exists in-tree; `freeScalarField` is built from ~14 private
  axioms with an opaque `poincareRep`) plus a proof that no Ω-fixing conjugation intertwining
  U(a) ↦ U(−a) preserves D. Estimated ≥ 3k LOC. Not attempted.

## 8. os_reconstruction_with_mass_gap_and_nontriviality_axiom — CONSISTENT_GENUINE (OS input decorative)
- Site: PhysProof/Physics/QFT/Axioms/Reconstruction.lean:1845 (property :1757, tie :1682).
- Probe: META/s919-scope/axiom-sweep/qft-axioms/OSInputDecorative.lean (compiles, all kernel three).
- NEW, kernel-checked: `os_hasMassGap_schwinger_two_eq_zero : os.hasMassGap Δ → ∀ f, os.schwingerFn 2 f = 0`.
  Via `exists_not_integrable_mul` (a.e.-nonzero h on a proper second-countable space with a
  locally finite atomless measure has a multiplier u with h·u non-integrable: Φ = Σ_k 1_{B_k}/μ(B_k)
  on shrinking balls around a point of positive local measure). This CONTRADICTS the s803 text at
  OsterwalderSchrader.lean:858-861 ("not established here and is not obviously true: it needs the
  support of K to have infinite measure") — it does not; and it voids Reconstruction.lean:1671-1677 ("the
  R-existential is not junk-instantiable against a nontrivial input"): no gapped input is nontrivial
  at the two-point level.
- Consequences: `twoPointTie_of_hasMassGap` (the s799 `OSReconstructionTwoPointTie` holds with
  R = 0 for every gapped OS input and every qft), and
  `os_reconstruction_axiom_iff_existence FI`: the axiom (at fixed FI) ⇔
  `∀ Δ > 0, ∃ H qft : WightmanTheory FI H, qft.isNontrivial ∧ qft.hasMassGap Δ`.
  The exact-statement anchor `example … := @os_reconstruction_with_mass_gap_and_nontriviality_axiom FI _ _ _` checks.
- Why I believe the residue is TRUE and consistent: the free scalar field of mass Δ (FI copies,
  spinRep = δ_{αβ}) is a nontrivial Wightman theory with σ(P₀) = {0} ∪ [Δ, ∞). Textbook: Reed–Simon II
  §X.7 (free field), Streater–Wightman Ch. 3; locality holds for the repo's open-support spacelike
  clause because Δ_PJ has finite order and f⊗g vanishes to all orders on the closed light cone.
  In-house LOC: `freeScalarField` exists modulo ~14 private axioms (Poincaré rep on Fock space,
  Stone tie, joint PVM, spectral condition, covariance, locality): ~3–6k LOC to discharge.
- Not "deep" in the OS-reconstruction sense any more: nothing of Osterwalder–Schrader is used.
  The name, docstring and the s799 "output determined by input" claim are all false as descriptions.

## 9. constructive_yang_mills_existence_axiom — CONSISTENT_GENUINE (action/EL/gauge inputs decorative)
- Site: PhysProof/Targets/YangMillsMassGap.lean:476.
- Probe: META/s919-scope/axiom-sweep/qft-axioms/ClayInputsDecorative.lean (compiles).
- `clay_of_vanishing_twoPoint`: ONE nontrivial gapped `WightmanTheory (yangMillsFieldContent G) H`
  with `⟨Ω, φ_i(f) φ_i(g) Ω⟩ = 0` for all i, f, g discharges the conclusion for EVERY admissible
  (S, D, hEL) — the first three `hasClassicalLimit` conjuncts are the hypotheses verbatim, and the
  s904 homogeneous SD conjunct only reads W₂ at (Df, g) with Df from `hEL.2`. The anchor
  `example (hall : ∀ G, ExistsVanishingTwoPointTheory G) : type_of% @constructive_yang_mills_existence_axiom.{u}`
  checks. `#print axioms clay_of_vanishing_twoPoint` = kernel three + `compact_simple_classification`
  (enters only through `lieDim` in the statement's field-index TYPE, as in the axiom itself).
- Hypotheses non-vacuous (constant action 1, D = 0, in-tree `isEulerLagrangeOpOf_const`).
- Why TRUE (so not refuted): `WightmanTheory` has no hermiticity field. The creation-only free field
  φ(f) := a†(f̃) on the finite-particle domain is nontrivial, local (creation operators commute),
  covariant, carries the free field's gap, and has ⟨Ω, a†a†Ω⟩ = 0. Textbook: Reed–Simon II §X.7
  (Fock space, second quantisation); in-house cost = the free-field construction (~3–6k LOC, the
  ~14 private axioms of ScalarField.lean plus a creation-only fieldMap).
- So the axiom does not say what its name says: no Yang–Mills, no action, no EL operator survives.
- FORWARD WARNING (argued, not compiled): if a hermiticity field (φ(f) symmetric on D for real f)
  is ever added to `WightmanTheory`, the axiom becomes FALSE at S(ψ) = ½∫ψ², D = id (bounded below
  by 0 even with junk integrals, minimiser 0, nontrivial, EL along Schwartz directions = ∫φh, Schwartz
  preserving): SD then gives ‖φ_i(f)Ω‖² = ⟨Ω, φ_i(f)φ_i(f)Ω⟩ = 0 for all real f, contradicting
  `isNontrivial`. The present truth rests on the hermiticity hole.

## Extra observations (outside the nine verdicts)
- Reconstruction.lean:1470-1483 `OS_Hamiltonian`'s docstring says "H is a densely-defined, non-negative,
  self-adjoint operator satisfying e^{-τH} = T_τ"; its body is the bare marker
  `ReflPos.OSHamiltonian` (= `OSHamiltonian_axiom`, a bare function). The docstring asserts properties
  the type does not carry.
- CPT candidate counter-model (not built): H = ℂΩ ⊕ L²(mass-m hyperboloid), zero fields,
  D = ℂΩ ⊕ span{U(g)ψ₀} for a cyclic ψ₀ = ρ·e^{iθ} with θ not affine on the hyperboloid. Any
  admissible Θ must be (conj on ℂΩ) ⊕ (u·conj) with u unimodular (Θ·C commutes with the maximal
  abelian translation algebra), and u·conj ψ₀ ∈ D plus Lorentz-covariance of the requirement looks
  impossible for generic θ. Real ψ₀ (θ ≡ 0) or θ affine admit Θ, so the counter-model depends on
  a genericity proof — the reason the verdict stays UNDETERMINED.
