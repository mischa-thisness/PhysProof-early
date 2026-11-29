---
name: project_spectral_chapter_635_642
description: s635-642 spectral chapter — σ(M_φ)=essRange + position/gapped instances + closedness + the carried-forward dense-range/self-adjointness walls + gotchas
metadata: 
  node_type: memory
  type: project
  originSessionId: 93424383-0fb9-4354-8d8c-62b40c03156a
---

**s635–642 — the unbounded-multiplication SPECTRUM chapter** (built on the s588–634 operator
construction in [[project_diagonal_spectral_arc]]). One 10-iteration session, 8 axiom-clean theorems
+ closedness + 3 koans. All `[propext, Classical.choice, Quot.sound]`, sorry-free.

**The theorems (files under `PhysProof/Analysis/UnboundedOperator/`):**
- `UnboundedMultiplicationSpectrum.lean` — **`unbdMulUO_spectrum`: σ(M_φ)=essRange φ** (general, [SigmaFinite]).
  Bridge `unbdMulUO := ofLinearPMap (unbdMulOp φ) (unbdMulDomain_dense)` connects the Mathlib
  `LinearPMap` M_φ to the in-house `PhysProof.UnboundedOperator` spectrum framework (resolventSet/
  spectrum live there, NOT on LinearPMap). Resolvent dir (no finiteness): `(φ-z)⁻¹` bounded inverse,
  key algebra `φ·(φ-z)⁻¹ = 1 + z(φ-z)⁻¹` keeps image in D_φ. Eigenvector dir (σ-finite): near-level-set
  indicators, σ-finite trim. Also **`unbdMulUO_isClosed`** (real φ): closed via s634 self-adjointness.
- `PositionOperatorSpectrum.lean` — **`positionOperator_spectrum`: σ(Q)=ℝ** (Q=M_{ofReal} on L²(ℝ));
  `positionOperator_pointSpectrum_empty`: **pointSpectrum Q=∅** (no |x⟩ eigenstate in L²); general
  `unbdMulUO_pointSpectrum_subset` (eigenvalues ⊆ atoms of φ_*μ); `positionOperator_isClosed`.
- `MassGapToyModel.lean` — **`gappedOperator_spectrum`: σ={0}∪[Δ,∞)** (symbol g(x)=if x≤0 then 0 else
  x+Δ); `gappedOperator_has_gap` (explicit gap (0,Δ)); **`gappedOperator_pointSpectrum`={0}** (ground
  state, eigenvector 1_{(-1,0)}); `gappedOperator_continuousSpectrum_subset` (⊆[Δ,∞), structural half);
  `gappedOperator_isClosed`.

**WALLS #1 & #2 CLOSED (s644).** (1) `gappedOperator_continuousSpectrum`=[Δ,∞) PROVEN by DIRECT
dense-range, NO self-adjointness: Kᗮ=⊥ by testing y⊥range against bounded-window indicators
1_{s∩Icc(-n)n}∈D_φ → ∫_S conj(φ−z)·y=0 → `Integrable.ae_eq_zero_of_forall_setIntegral_eq_zero` per
window → `ae_eq_restrict_iUnion_iff` over ⋃Icc(-n)n=univ → null level set {φ=z} → y=0; reused the
`residualSpectrum_empty_of_isSelfAdjoint` orthogonal→dense scaffold (Spectrum.lean:663-727). (2) in-house
`ofLinearPMap_isSelfAdjoint` bridge BUILT (Closure.lean, reusable) — KEY: conventions ALIGN with NO
conjugation flip (in-house Riesz-witness adjointDomain ⟪y,fx⟫=⟪z,x⟫ IS Mathlib's witness via
mem_adjoint_domain_of_exists/adjoint_isFormalAdjoint); ~76 lines (recon over-estimated 120-220).
Specialized `unbdMulUO_isSelfAdjoint` → `positionOperator_isSelfAdjoint` + `positionOperator_continuousSpectrum`={z|z.im=0}
(Q PURELY continuous=ℝ). `have h:=…;exact h` dodges an isDefEq heartbeat-timeout on the defeq
ofLinearPMap↔unbdMulUO match. **REMAINING:** momentum P=F⁻¹QF (needs L² Fourier unitary; then σ(P)=ℝ
by unitary conjugation); general complex-symbol closedness; a Validation channel with a genuine
prediction-BOUND. Original wall notes below (now historical):

**CARRIED-FORWARD WALLS (genuine analysis — do in FRESH context, not 9 iterations deep):**
1. **continuousSpectrum(gapped)=[Δ,∞)** — the ⊇ needs `Dense(range(M_φ−z))` via testing y⊥range ⟹
   (φ̄−z̄)·y=0 a.e. ⟹ y=0 over the dense domain (~40 lines). The ⊆ structural half is DONE (uses only
   ¬Surjective + ∉pointSpectrum; the Dense conjunct carries all the analysis).
2. **`UnboundedOperator.IsSelfAdjoint` bridge** from `LinearPMap.IsSelfAdjoint` (s634). The in-house
   IsSelfAdjoint is defined via the in-house `adjointDomain` — a DIFFERENT construction from the
   LinearPMap adjoint — so the bridge RE-DERIVES the adjoint characterization in-house (not cheap like
   closedness was). Unlocks `residualSpectrum_empty_of_isSelfAdjoint` (residual=∅) AND `spectrum_real`
   AND the `spectrum_eq_union` route to continuousSpectrum — may amortize better than the direct
   dense-range. OPEN Q: which route is shorter?
3. General complex-symbol closedness (the from-scratch L²→ae-subsequence argument); momentum P=F⁻¹QF
   (needs L² Fourier unitary); a Validation channel needs a genuine PhysProof prediction-BOUND (the
   TestablePrediction scaffold pairs a theoretical bound with a Measurement — not just a number).

**REUSABLE PATTERNS:** spectrum=set-invariant ⟹ every concrete spectrum is a measure-theory exercise
on essRange, zero operator theory re-done. A gap is a property of a SET (essRange omitting an interval).
Eigenvalues = atoms of φ_*μ (positive-measure level set ⟹ eigenvector 1_S; non-atomic ⟹ no point spec).
Closedness from self-adjointness: `(IsSelfAdjoint.isClosed)` + `ofLinearPMap_graph` (the two IsClosed
are the same graph property). Decomposition's structural half is conjunct-cheap (the Dense conjunct is
the analytic one). **Probe the route (exact?/#check/rfl) BEFORE swinging — it's the work, not a preamble.**

**GOTCHAS (cost real time):** inside `namespace UnboundedOperator`, bare `IsClosed`/`closure` resolve to
the IN-HOUSE unbounded-operator predicates — use `_root_.IsClosed`. `open scoped ENNReal` for ℝ≥0∞ (a
missing one is a SYNTAX error cascading spurious metavar errors). `gappedOperator`/`positionOperator`
are defs → `change` to the `unbdMulUO …` form before the `unbdMulUO_*` lemmas match. `fun_prop`/
`measurability` FAIL on piecewise → explicit `Measurable.ite`. `measure_mono_null` has no `s₂` arg
(extract hsub, apply positionally). `Complex.norm_real : ‖(r:ℂ)‖ = ‖r‖` (real norm, NOT |r| — add
`Real.norm_eq_abs`). `Real.volume_Ioo` needs `import Mathlib.MeasureTheory.Measure.Lebesgue.Basic`.
`Set.eq_empty_iff_forall_notMem` (the not_mem→notMem rename). `infDist_pos_iff_notMem_closure` is
`∉closure ↔ 0<infDist` (use `.mp`). **journal-lint calibration: each entry needs `` - `decl`: rated X,
actually Y `` with X,Y BOTH on the bullet's FIRST line, and DISTINCT decl names — a single-theorem
iteration honestly caps ~93 (don't fabricate; gate warns-not-blocks).**

**HONESTY STANCE (load-bearing):** the gapped operator draws the EXACT silhouette of "vacuum + mass gap
+ continuum" and is NOT Yang–Mills (H_YM is not a multiplication operator; its σ is not read off a
symbol). Stated in module docstring, commit, journal, heartbeat, AND a permanent koan. The toy is
maximally informative about the SHAPE and maximally honest about the DISTANCE. See heartbeats 327–334.

## Former index line (preserved verbatim at the s646 trim)

- [project_spectral_chapter_635_642.md](project_spectral_chapter_635_642.md) — **s635–642** — the unbounded-multiplication SPECTRUM chapter (8 axiom-clean thms): σ(M_φ)=essRange → σ(Q)=ℝ → gapped σ={0}∪[Δ,∞) (a mass-gap toy, NOT YM) → pointSpectrum Q=∅ → pointSpectrum(gapped)={0} → closedness (via s634 self-adjointness) → continuousSpectrum⊆[Δ,∞). **s644 BOTH CARRIED-FORWARD WALLS CLOSED**: continuousSpectrum(gapped)=[Δ,∞) PROVEN (direct dense-range, NO self-adjointness) + in-house IsSelfAdjoint bridge `ofLinearPMap_isSelfAdjoint` (reusable; conventions align w/ no conjugation flip) → `positionOperator_continuousSpectrum`=ℝ (Q purely continuous). Builds on [[project_diagonal_spectral_arc]]; gotchas + reusable patterns + honesty stance inside
