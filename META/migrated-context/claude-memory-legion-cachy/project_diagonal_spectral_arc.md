---
name: project_diagonal_spectral_arc
description: "s588–s634 — spectral theory of the diagonal/multiplication operator: discrete σ(N_max)=ℕ; s612 CONTINUUM bounded mulL2 on L²(μ), σ(M_φ)=essRange φ; **s621–s634 UNBOUNDED mult op COMPLETE CHAPTER**: domain D_φ (dense/antitone), unbdMulOp=M_φ as LinearPMap, symmetric, extends mulL2, adjoint M_φ†=M_{φ̄}, and **s634 M_φ SELF-ADJOINT for real φ — PROVEN axiom-clean, zero sorry** (UnboundedMultiplicationOnL2.lean + UnboundedMultiplicationSelfAdjoint.lean). Next = UNBOUNDED σ(M_φ)=essRange φ (connect to in-house Spectrum.lean via resolvent; Mathlib has NO unbounded-LinearPMap spectrum). See [[heartbeats-data-source]] hb311."
metadata: 
  node_type: memory
  type: project
  originSessionId: c9447a03-97e7-46fb-a26b-3ca5cfb1b412
---

**s588–s604 (one ~8.5h autonomous run, 17 iterations)** — built the diagonal/number
operator's **complete, end-to-end spectral theory**, all sorry-free, in
`PhysProof/Analysis/UnboundedOperator/` (`DiagonalOperator.lean`,
`DiagonalOperatorMaximal.lean`, `DiagonalOperatorSpectrum.lean`, `Closure.lean`).
Extends [[project_diagonal_operator_spectrum]] and [[project_unbounded_diagonal_build_plan]].

**The chain (don't redo — it's done):**
- s588 `diagOp_pointSpectrum`: σₚ(D)={λₖ} on the finite-support core (no spectral theorem)
- s591 `closure` (Closure.lean): operator closure T̄ via Mathlib `Submodule.toLinearPMap`
- s592 `closure_isMinimal` + `isEssSelfAdjoint_of_closure_isSelfAdjoint`
- s593 `isEssSelfAdjoint_iff_closure_isSelfAdjoint` (axiom-free) + `diagOpMax_isSelfAdjoint`
- s595 `diagOp_isClosable` AXIOM-FREE (sequential closure + coordinate squeeze)
- s596 `diagOpMax` (maximal mult op on {Σλₖ²|xₖ|²<∞}), symmetric, extends, CLOSED; `D̄⊆D_max`
- s597 `closure_diagOp_eq_diagOpMax`: **D̄ = D_max AXIOM-FREE** (abstract closure = explicit op)
- s598 `diagOpMax_pointSpectrum`: σₚ(D_max)={λₖ} exactly
- s600 `diagOpMax_closure_range_subset_spectrum`: closure{λₖ}⊆σ (lower bound)
- s601 `mulℓ2`: bounded multiplication CLM on ℓ² (the resolvent's vehicle), norm ≤ M
- s602 `diagResolvent` + `diagOpMax_spectrum`: **σ(D_max)=closure{λₖ} AXIOM-FREE** (full spectrum)
- s603 `numberOperatorMax_spectrum_eq`: **σ(N_max)=ℕ exactly** (range(n:ℂ) closed via ℕ↪ℝ↪ℂ)
- s604 `numberOperatorMax_spectrum_gap`: gap Δ=1 on the FULL spectrum (the **mass-gap shape**)

**The honest seam (load-bearing):** EVERY spectrum result is axiom-free
`[propext, Classical.choice, Quot.sound]`; ONLY self-adjointness carries
`nelson_analytic_vector_ess_self_adjoint_axiom`. The spectrum never needs
self-adjointness — only closedness (s596) + point spectrum (s598) + resolvent (s602).

**Lean gotchas (recurred 4×):** inside `namespace UnboundedOperator`, bare `closure`
and `IsClosed` resolve to the OPERATOR versions — use `_root_.closure` /
`_root_.IsClosed` for the topological set ones. `rw [someDef]` fails on plain defs
(use rfl-equality / `change`). `(2:ℝ≥0∞)` needs `open scoped ENNReal` (use `(2:ENNReal)`
where absent). `injective_iff_map_eq_zero` has NO `LinearMap.` prefix.

**s605 — abstract Hilbert-basis generalization STARTED (bounded layer):**
- `BoundedMultiplication.lean` `mulLp`: generalizes mulℓ2 off ℓ²(ℕ) to `lp E 2` over any
  normed ℂ-family `E : ι → Type` (`(mulLp c x) i = c i • x i`, opNorm ≤ M). + `mulLp_norm_le`.
- `DiagonalOnHilbertBasis.lean` `diagOnBasis`: the **abstract bounded diagonal operator** on
  any `HilbertBasis ι ℂ H`, defined by **transport-by-isometry** `b.repr.symm ∘ mulLp ∘ b.repr`.
  `diagOnBasis_repr_apply` (b.repr(Dx)ᵢ=cᵢ·b.repr(x)ᵢ — diagonal in basis), `diagOnBasis_norm_le`
  (‖·‖≤M, isometry transports mulLp_norm_le). Axiom-clean, sorry-free, wired in PhysProof.lean.
  **Pattern: conjugate-by-isometry transports every norm fact for free via `LinearIsometryEquiv.norm_map`.**
  Gotcha: `ℓ²(ι,ℂ)` notation does NOT parse in a `(… : … →L …)` ascription — use `lp (fun _:ι=>ℂ) 2`;
  `mkContinuous_norm_le` needs `import Mathlib.Analysis.Normed.Operator.Basic`.

**s606 — σ-transport DONE (the bounded essential-range spectrum + transport):**
`DiagonalSpectrumOnHilbertBasis.lean` (new, wired in PhysProof.lean). All axiom-clean
`[propext, Classical.choice, Quot.sound]`, no Nelson, no sorry.
- `mulLp_spectrum`: **σ(mulLp c) = closure(Set.range c)** — bounded multiplication operator
  spectrum = essential range (counting-measure ⇒ closure of range). ⊇ eigenvalues (`single i 1`
  eigvec; `notIsUnit_of_apply_eq_zero` = a unit CLM is injective; `spectrum.isClosed`); ⊆ the
  s602 resolvent recast for the CLM Banach algebra (`mulLp((z-c)⁻¹)` two-sided inverse,
  `spectrum.mem_resolventSet_of_left_right_inverse`, `infDist_pos_iff_notMem_closure`).
- `diagOnBasis_spectrum`: **σ(diagOnBasis b c) = closure(range c)** — transported via
  `spectrum_conjL`.
- `spectrum_conjL` (REUSABLE LEVER): σ(e.symm∘A∘e)=σ(A) for any `ContinuousLinearEquiv e`.
  Mathlib has `LinearEquiv.conj`/`conjRingEquiv` ONLY on bare `Module.End` (not continuous endos),
  so hand-rolled `isUnit_conjL` (conjugate of an inverse = inverse of the conjugate, via Units).
  The s605 "riskier algebra-iso" fork was a false dilemma — direct IsUnit-conjugation, ~40 LOC.
- Gotchas: `lp.single` needs `DecidableEq ι` → `open scoped Classical in` (BEFORE the docstring,
  not between docstring and `lemma`); keep DecidableEq out of the spectrum theorems' TYPES
  (they don't name `lp.single`) to satisfy `unusedDecidableInType`. `mulLp_apply` is Pi-coe
  `(·:∀i,E i)` while `lp.single_apply_ne` is FunLike `⇑` — they don't `simp only`-connect; use
  `lp.coeFn_single`+`Pi.single_apply`+`split_ifs`. Symm-coe wants `coe_symm_toContinuousLinearEquiv`
  (`⇑e.toCLE.symm = e.symm`), NOT the reversed `toContinuousLinearEquiv_symm`. `field_simp` fully
  closes the resolvent identities (drop the trailing `ring` — "no goals").

**s607 — adjoint + self-adjointness (`DiagonalAdjointOnHilbertBasis.lean`, new, axiom-clean):**
`mulLp_adjoint`: **(mulLp c)† = mulLp(star∘c)** (adjoint = conjugate symbol) via
`ContinuousLinearMap.eq_adjoint_iff` + `lp.inner_eq_tsum` + `tsum_congr` +
`inner_smul_left/right` + `starRingEnd_apply` + `star_star`. `mulLp_isSelfAdjoint` /
`diagOnBasis_isSelfAdjoint`: **real symbol (star(c i)=c i) ⟹ self-adjoint** — transported
across the unitary b.repr by `IsSelfAdjoint.adjoint_conj` (the s606 transport lever's 3rd
client: norm→spectrum→adjoint). `repr_toContinuousLinearMap_adjoint`: (b.repr.toCLM)†=b.repr.symm
via `inner_map_map`. `diagOnBasis_spectrum_real`: real symbol ⟹ σ⊆{im=0} (off s606 spectrum).
Gotchas: `ContinuousLinearMap.adjoint` needs **[CompleteSpace H]** (spectrum work did NOT —
HilbertBasis suffices; `omit [CompleteSpace H] in` for the spectrum_real corollary); same
coercion-normalize-before-rw + open/omit-before-docstring traps as s606.

**s608 — point spectrum / eigenstates (`DiagonalEigenstatesOnHilbertBasis.lean`, new, axiom-clean):**
`diagOnBasis_apply_basis`: **diagOnBasis(b i)=c i•b i** (basis vectors ARE eigenstates) via
diagOnBasis_apply+b.repr_self+mulLp_single+map_smul+symm_apply_apply (transport lever's 4th client).
`mulLp_hasEigenvalue`/`diagOnBasis_hasEigenvalue`: each c i a genuine `Module.End.HasEigenvalue`
(eigenvector single i 1 / b i nonzero via `Orthonormal.ne_zero`). `mulLp_hasEigenvalue_iff`:
**σₚ(mulLp c)=range c EXACTLY** (converse = coordinatewise (c i−z)xᵢ=0; nonzero eigvec forces z=c i).
With s606 this gives **σₚ=range c ⊊ closure(range c)=σ** (the point-vs-full spectrum gap: an
accumulation value is in σ but is NOT an eigenvalue). API: `hasEigenvalue_of_hasEigenvector`,
`mem_eigenspace_iff`, `exists_hasEigenvector`, CLM→End via `ContinuousLinearMap.coe_coe`. GOTCHA
that cost 4 cycles: a `Set.range c` membership needs `c i = z` NOT `z = c i` — the kernel's
"type mismatch" was a stray `.symm`, not the coercion I was hardening; read the line the kernel names.

**s609 — mass-gap SHAPE (`DiagonalGapOnHilbertBasis.lean`, new, axiom-clean, built FIRST TRY):**
`isClosed_gap_set Δ`: {z|z=0 ∨ Δ≤‖z‖} closed (isClosed_eq continuous_id continuous_const ∪
isClosed_le continuous_const continuous_norm, via Set.setOf_or). `mulLp_spectral_gap`/
`diagOnBasis_spectral_gap`: **gapped symbol (∀i, c i=0 ∨ Δ≤‖c i‖) ⟹ z∈σ → z=0 ∨ Δ≤‖z‖** —
the punctured disk 0<‖z‖<Δ is spectrum-free. `diagOnBasis_spectrum_subset_gap`: σ⊆{0}∪{Δ≤‖z‖}.
Pure `closure_minimal` off s606 spectrum; the Clay {0}∪[Δ,∞) shape coordinate-free (s604
numberOperatorMax_spectrum_gap is the concrete ℓ²(ℕ) Δ=1 instance). The hard work was all
banked in s606 — the gap is just choosing the right closed containing set.

**CONTINUUM FRONTIER SCOUTED (s609):** the L²(μ) multiplication operator is NOT Mathlib-prebuilt
— only norm-bound bricks exist (`nnnorm_le_mul_nnnorm_of_ae_le_mul`, `mem_Lp_of_nnnorm_ae_le_mul`).
Full build ≈200 LOC of AEEqFun/MemLp/essSup; deferred to a fresh focused start (the genuine
{0}∪[Δ,∞) continuum with possibly-EMPTY point spectrum).

**s612 — THE CONTINUUM OPERATOR DONE (`ContinuousMultiplicationOnL2.lean`, new, axiom-clean, wired):**
`mulL2 (hφ:Measurable φ)(hM:∀ᵐx,‖φ x‖≤M)(hM0:0≤M) : Lp ℂ 2 μ →L[ℂ] Lp ℂ 2 μ` — multiplication
by a bounded measurable symbol, built `LinearMap.mkContinuous` (continuum sibling of `mulLp`).
`mulL2_norm_le : ‖M_φ‖≤M`. **`mulL2_spectrum : σ(M_φ)=essRange φ`** axiom-clean
`[propext,choice,Quot]`, + `mulL2_spectral_gap` (the {0}∪[Δ,M] band corollary).
- **`essRange φ μ := {z | ∀ε>0, μ{x|dist(φ x)z<ε}≠0}` defined IN-HOUSE** — Mathlib has none (0 files),
  and NO multiplication-operator spectrum theorem (confirmed). This is the first machine-checked one.
- **OPEN QUESTION ANSWERED (the s606→s609 carry):** `essRange=closure(range)` does NOT survive
  non-atomic μ. Counting measure: every singleton has mass ⇒ they coincide (so discrete `mulLp` used
  exact eigenvector + per-index infDist). Non-atomic: a value on a null set is invisible ⇒ essRange
  (= support of φ_*μ) is the correct invariant, point spectrum is EMPTY.
- **NEW LEVER `not_isUnit_of_not_bddBelow`** (generic, any normed ℂ-space): an op not bounded below is
  not a unit (a unit w ⇒ ‖ψ‖≤‖w⁻¹‖·‖Aψ‖). The continuum sibling of `notIsUnit_of_apply_eq_zero`.
- Dictionary discrete→continuum: infDist→a.e. essInf lower bound; `lp.single`→`indicatorConstLp` of a
  near-level-set; `notIsUnit_of_apply_eq_zero`→`not_isUnit_of_not_bddBelow`; `lp.ext`→`lp2_ext` (via
  `Lp.eq_zero_iff_ae_eq_zero`+`Lp.coeFn_sub`). `σ⊆essRange` needs NO finiteness; `essRange⊆σ` shipped
  under `[IsFiniteMeasure μ]` (level set must be finite for `indicatorConstLp`; covers L²([Δ,M])).
- **KEY DECISION: hypothesis `Measurable φ` (not AEStronglyMeasurable)** — makes level sets genuinely
  MeasurableSet + resolvent `(z-φ)⁻¹` manifestly measurable (`MeasurableInv ℂ` via `ContinuousInv₀→
  MeasurableInv`, BorelSpace/Basic:588), removing ALL `.mk`-representative bridging. Standard for a
  mult op. GOTCHAS: `MemLp.of_le_mul` needs `(c:=M)` explicit; force β-reduction with `show` after
  `rw [mulL2_coeFn]`; off-the-set indicator branch = `simp [hz0]` not a rw chain to `0≤0`;
  `inv_le_inv_of_le` renamed → `← one_div`+`one_div_le_one_div_of_le`; `push_neg`/`_root_.not_imp`
  both deprecated → `Classical.not_imp`; `field_simp` closes the resolvent inverse identity directly.
- **Built ALONGSIDE a concurrent session 612** (a parallel me did the AWARENESS A4-definition audit,
  hb310) — shared git index, both stamped 612. Committed ONLY my own files by name (see
  [[project_concurrent_committer_main]]); did NOT run `make end` (would regenerate shared DBs).
- Follow-ups: `mulL2_adjoint`/`isSelfAdjoint` (real φ, mechanical, s607-style); the concrete
  `volume.restrict (Icc Δ M)`/`φ=ofReal` witness proving essRange=band; sharp `‖M_φ‖=‖φ‖_∞`; σ-finite
  extension of `essRange⊆σ`; `σ_point=∅` under `[NoAtoms μ]`.

**s621–s629 — THE UNBOUNDED MULTIPLICATION OPERATOR (`UnboundedMultiplicationOnL2.lean`,
axiom-clean, build-queue #1 = charter Layer 1 "finish the unbounded-operator spectral theorem").**
The unbounded sibling of s612's bounded `mulL2`: `φ` measurable but NOT essentially bounded, so
`f↦φ·f` is only densely defined.
- **Domain `unbdMulDomain φ = {f | φ·f ∈ L²}`** (s621): a `Submodule ℂ (Lp ℂ 2 μ)`; `=⊤` iff `φ`
  a.e.-bounded (recovers mulL2); a.e.-class invariant; membership criterion `mem_..._of_ae_le_mul`.
- **DENSE (s626, the headline):** `unbdMulDomain_dense` — witnesses = bounded-symbol truncations
  `f·1_{‖φ‖≤n}`, each in D_φ + `eLpNorm_indicator_normGt_tendsto_zero` (the complement tail → 0).
  Truncation `Lp` witnesses taken `choose`-OPAQUE to dodge the elaborator `whnf` cost on
  `MemLp.indicator…toLp`.
- **Antitone (s627):** `‖φ‖≤‖ψ‖ a.e. ⇒ D_ψ⊆D_φ` (`MemLp.of_le_mul`, c=1).
- **THE OPERATOR (s628):** `unbdMulOp φ : Lp ℂ 2 μ →ₗ.[ℂ] Lp ℂ 2 μ` — a `LinearPMap`, domain D_φ,
  `toFun g := (mem_unbdMulDomain.mp g.2).toLp (φ·⇑↑g)`, linearity mirrors mulL2's
  `MemLp.toLp_add/const_smul`+`toLp_congr` on the domain SUBTYPE (reach Lp add/smul via
  `Submodule.coe_add`/`coe_smul`). API: `unbdMulOp_domain` (=D_φ, rfl), `unbdMulOp_coeFn`
  (`⇑(M_φ g)=ᵐφ·g`, via `MemLp.coeFn_toLp` — needs the EXPLICIT `mem_unbdMulDomain.mp g.2`, a `_`
  placeholder is under-determined), `unbdMulOp_denselyDefined`.
  - **KEY: needs NO `Measurable φ`** — membership `g∈D_φ` IS the `MemLp(φ·g)` witness (`g.2`), so
    `toLp` is fed directly. Cleaner than bounded `mulL2` (which needs the a.e. bound).
  - **The s627-feared `choose`-opaque dodge was NOT needed for the def** — the `whnf` hazard bites
    *tactic unification against* `MemLp.…toLp` (the density proof), NOT a *definition carrying* a
    `.toLp`. The def built first try.
- **SYMMETRIC for real φ (s628):** `unbdMulOp_symmetric` — `conj φ=φ a.e. ⇒ ⟪M_φ f,g⟫=⟪f,M_φ g⟫`.
  Proof: `L2.inner_def`→`integral_congr_ae` (NO integrability side-goal!)→`RCLike.inner_apply'`
  (`⟪x,y⟫=conj x·y`)+`unbdMulOp_coeFn`+`map_mul`+`hreal`+`ring`. `open scoped InnerProductSpace`
  for `⟪,⟫_ℂ`. Hypothesis-free in φ (purely a.e.-pointwise). First spectral property; QM observable.
- **EXTENSION of bounded mulL2 (s629):** `unbdMulOp_eq_mulL2` — `‖φ‖≤M a.e. ⇒ M_φ⟨f,hf⟩=mulL2 f`;
  5-line proof: both coeFns =ᵐ φ·f → `Lp.ext` (`f=ᵐg→f=g`, `LpSpace/Basic.lean:143`). +
  `unbdMulOp_domain_eq_top_of_aebdd`. So the unbounded LinearPMap SUBSUMES s606/s612, not parallel.
- **REUSABLE PATTERN — operator-equality via `Lp.ext` + coeFn lemmas:** prove each side has the same
  a.e. representative (their coeFn lemmas), chain `.trans …`.symm`, finish `Lp.ext`. Avoids unfolding
  `toLp`/`mkContinuous`/`LinearPMap` internals — the coeFn lemma is the portable interface.
**s630–s634 — SELF-ADJOINTNESS, the hard half (`UnboundedMultiplicationSelfAdjoint.lean`, new file,
axiom-clean, zero sorry).** The `M_φ` chapter is now COMPLETE.
- s630 `unbdMulOp_le_adjoint`: `M_φ ≤ M_φ†` (operator-symmetric) via `IsFormalAdjoint.le_adjoint`.
- s631 `unbdMulOp_isFormalAdjoint_conj` + `_conj_le_adjoint`: formal adjoint of `M_φ` is `M_{φ̄}` (any
  symbol) ⟹ `M_{φ̄} ≤ M_φ†` (the EASY half of `M_φ†=M_{φ̄}`).
- s632 `unbdMulDomain_conj`: `D_{φ̄}=D_φ` (conjugation preserves domain, `unbdMulDomain_mono` both ways).
- s633 STRUCTURAL REDUCTION (statements-first): `unbdMulOp_congr` (a.e.-equal symbols ⟹ equal ops),
  `conj_eq_self`, and `adjoint_le_conj`/`adjoint_eq_conj`/`isSelfAdjoint` proven CONDITIONAL on 2
  drafted analytic sorries. **Key insight: the hard half `M_φ†≤M_{φ̄}` collapses to a pure DOMAIN
  inclusion `D(M_φ†)⊆D_{φ̄}` — the action agreement is FREE from the easy half.**
- **s634 BOTH analytic sorries CLOSED ⟹ `unbdMulOp_isSelfAdjoint` UNCONDITIONAL, axiom-clean**
  (verified independently: main-repo rebuild + `#print axioms`, no sorryAx). The 2 lemmas:
  `eLpNorm_le_of_eLpNorm_indicator_le` (MCT: `eLpNorm` via `∫⁻‖·‖ₑ²` + `lintegral_iSup'` over the
  increasing cover) and `memLp_smul_of_mem_adjoint_domain` (bound via
  `SemilinearMapClass.bound_of_continuous` — NOT `le_opNorm`, which hits a `LinearPMap.domain`
  instance diamond; the truncation `x_n=1_{‖φ‖≤n}·φ̄·g` with `⟪g,M_φ x_n⟫=⟪x_n,x_n⟫` ⟹ `‖x_n‖≤C`).
  Ground by a worktree Opus agent (full-speed budget), applied diff-and-cp, verified in main repo.
- **NEXT (the capstone): UNBOUNDED `σ(M_φ)=essRange φ`** — connect `M_φ` to PhysProof's in-house
  `Analysis/UnboundedOperator/Spectrum.lean` via a resolvent argument (`M_{(z-φ)⁻¹}` bounded for
  z∉essRange). Mathlib has NO spectrum/resolvent for unbounded `LinearPMap` — uses in-house infra.
  A substantial fresh chapter.

**s655 — ABSTRACT-LAYER lemmas (`Spectrum.lean` + `SpectralMeasure.lean`, axiom-clean
`[propext,choice,Quot]`, zero sorry).** Not the concrete `unbdMulOp` chapter — the
*general* `UnboundedOperator`/PVM layer underneath it. Found by reading prose-vs-lemma
gaps (the chapter ASSERTS these in docstrings but never stated them):
- `IsSymmetric.pointSpectrum_subset_real`: eigenvalues of a SYMMETRIC op are real
  (σ_p⊆{im=0}). Strictly weaker hyp than the existing `spectrum_real` (which needs full
  `IsSelfAdjoint`+closedness). Proof = contrapositive of `IsSymmetric.norm_shiftByScalar_le`
  run on a single kernel witness (not a difference, as `shiftByScalar_injective` does).
  `x≠0`(subtype)⟹`↑x≠0`(H) via `ZeroMemClass.coe_eq_zero`; `nlinarith [abs_pos.mpr…, norm_pos…]`.
- `IsSymmetric.inner_eq_zero_of_pointSpectrum_ne`: eigenvectors for DISTINCT eigenvalues
  orthogonal. `conj a·⟨x,y⟩=b·⟨x,y⟩` (symmetry+inner_smul_left/right); reality⟹`conj a=a`⟹
  `(a−b)⟨x,y⟩=0`. The `x≠0` hyp is LOAD-BEARING (makes `a` a genuine eigenvalue ⟹ real).
- `spectrum_eq_continuousSpectrum_of_pointSpectrum_empty`: σ=σ_c for self-adjoint, empty
  σ_p. The "purely continuous spectrum" the position/momentum docstrings promise but never
  state. `rw [T.spectrum_eq_union hsa.isClosed, hpt, residualSpectrum_empty_…, Set.empty_union,
  Set.union_empty]`. (Position/momentum σ=σ_c corollaries SKIPPED — derivable in 1 line from
  existing σ=ℝ + σ_c=ℝ; would be count-padding.)
- `ProjectionValuedMeasure.proj_commute`: E(S)∘E(T)=E(T)∘E(S), 1-line via `proj_inter`+
  `Set.inter_comm`. Asserted in PVMBridge docstring, never a lemma. One brick on the Stone/PVM road.
- **GOTCHA: `spectrum_eq_union` takes `T` EXPLICIT** (it relies on the section `variable
  (T : UnboundedOperator H)`), unlike sibling lemmas that rebind `{T}` implicitly. From a
  lemma with its own `{T}`, call it via dot notation `T.spectrum_eq_union hsa.isClosed`, NOT
  `spectrum_eq_union hsa.isClosed` (which feeds the proof into the T slot).
- **Meta (the s655 finding):** the open-sorry pool was dry of reachable targets — the two
  fresh QFT-axiom targets were a gameable bare existential (`Wightman_massGap_implies_OS_massGap`:
  `trivialOSTheory` K=0 satisfies hasMassGap Δ for all Δ) and a structural blocker
  (`cpt_preserves_mass_gap`: `WightmanTheory` has poincareRep/energyMomentumOp/spectralMeasureH
  as 3 INDEPENDENT fields, NO Stone bridge). Genuine math was NEW construction found in
  prose-gaps, not on the sorry list. NEXT primary (recon-confirmed buildable): the pre-attempt
  axiom gate (carry-forward #2, ×4).

**Next builds (post-s612):**
1. Real-`c` self-adjointness of `diagOnBasis` (transport `mulLp`'s adjoint by the same conjugation,
   now that `spectrum_conjL` exists) + the UNBOUNDED abstract diagonal operator (basis-free D_max).
3. Fock number operator on `BoseFockSpace` — `mulLp` already abstracts over the family `E`, so the
   sector-scaling operator is in hand the moment the sorry'd `Sym[ℂ]^n` sector norms land.

## Former index line (preserved verbatim at the s646 trim)

- [project_diagonal_spectral_arc.md](project_diagonal_spectral_arc.md) — **s588–s634** — diagonal/mult operator spectral theory. **s612 CONTINUUM bounded `mulL2`, σ=essRange φ** (in-house essRange). **s621–s634 UNBOUNDED mult op M_φ — COMPLETE CHAPTER** (`UnboundedMultiplicationOnL2.lean` + `UnboundedMultiplicationSelfAdjoint.lean`): domain D_φ dense/antitone → `unbdMulOp`=M_φ as LinearPMap (no Measurable hyp needed) → symmetric → extends mulL2 → adjoint M_φ†=M_{φ̄} → **s634 M_φ SELF-ADJOINT for real φ, PROVEN axiom-clean zero-sorry** (verified main-repo rebuild + #print axioms). Hard half = pure domain inclusion D(M_φ†)⊆D_{φ̄} (action free from easy half); closed via MCT `eLpNorm_le_of_eLpNorm_indicator_le` + bound-extraction `SemilinearMapClass.bound_of_continuous` (NOT le_opNorm — LinearPMap.domain instance diamond) + truncation ⟪g,M_φ x_n⟫=⟪x_n,x_n⟫. Ground by worktree agent, verified independently. **NEXT capstone: UNBOUNDED σ(M_φ)=essRange φ via in-house Spectrum.lean + resolvent (Mathlib has no unbounded-LinearPMap spectrum)**. Reusable: operator-eq via Lp.ext+coeFn; statements-first reduction makes analytic grind delegatable. Gotchas: `_root_.closure`/`IsClosed`, open/omit-before-docstring, adjoint needs [CompleteSpace].
