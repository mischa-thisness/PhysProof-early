# Spectral general-case program — banked s733 (2026-07-23)

Recon: one orchestrator + four read-only sweeps (journals s725-s732, diagonal
stack, PVMBridge/Mathlib archaeology, consumer graph). Follows the s726 rot
rule: **every claim below is a floor, not a target — re-verify file:line
anchors by declaration name at land time.** This bank applies the ST-A7
template upgrades mandated by s729-s732: per-stage gap KIND, axiom VISIBILITY
for every axiom named, explicit certificate-file import edits, land-time
re-verification instructions, certificates-at-bank-time, and the
PRE-REGISTERED PRICING TEST (s731/s732 deferred question — answered by this
program's actuals).

## 0. The finding that reshapes the target (BLOCKING, read first)

**The axiom cannot be discharged as stated; it must be superseded.**
`ProjectionValuedMeasure` (SpectralMeasure.lean:193) demands `proj : Set ℝ →
OrthogonalProjection H` with `proj_inter` and `proj_iUnion_disjoint`
quantified over **arbitrary sets, no measurability hypothesis**.
Metatheoretic consequence (textbook-level, NOT formalized —
Banach–Kuratowski 1929; Ulam 1930): take T = multiplication by t on L²[0,1]
(constructible in-house: `unbdMulUO id`, bounded, self-adjoint). Any
all-sets PVM E representing T has Borel restriction = the standard spectral
measure (bounded moment uniqueness — the argument PVMBridge's own :395-404
"witness uniqueness" remark sketches). `proj_inter` over arbitrary sets
forces every E(V) into the commutant of L^∞[0,1] (maximal abelian), so
E(V) = M_{1_{W(V)}}; `proj_iUnion_disjoint` over arbitrary disjoint families
makes S ↦ Leb(W(S)) a σ-additive total-mass-1 extension of Lebesgue measure
to ALL subsets of [0,1] vanishing on singletons. **Under CH no such measure
exists; in ZFC its existence has real-valued-measurable-cardinal strength.**
Hence:
- `spectralPVM_exists_axiom` (PVMBridge.lean:422, PRIVATE) — existence half
  not provable in ZFC; false under CH at continuous-spectrum instances.
- `spectral_theorem_axiom` (SpectralTheorem.lean:2629, PRIVATE) — same
  disease in its existence half (∃!), inherited.
- The diagonal program never hit this: atomic PVMs extend to all sets
  canonically (sum over atoms) — which is exactly why `diagPVM` exists.
- Precedent that this family rots: the pre-s647 `spectralPVM_exists_axiom`
  form was *inconsistent* (asserted T = I; caught by the s646 source audit).
- `proj_inner_diag_of_measurable_agreement` (SpectralTheorem.lean:1654,
  PRIVATE) already papers this same crack ("Borel regularity") and its own
  docstring names the fix: "restrict the PVM proj field to MeasurableSet
  arguments" — the "architectural alternative (deferred)" is no longer
  deferrable for the general case.

**Program consequence.** Stage 0 introduces `BorelPVM` (proj on measurable
sets only) as an ADDITIVE parallel structure. The old all-sets structure and
its diagonal instances stay untouched (additive-only mandate). The general
tie law, its calculus, and the front theorem are stated over `BorelPVM`.
`spectral_theorem_axiom` ends the program deprecated-with-zero-consumers
(deletion = level-2 proposal for Mischa), not "proved".

**Recommend at land time**: record the independence finding in both axiom
docstrings and the honest-count notes regardless of program progress — it
upgrades "unformalized textbook mathematics" to "not the textbook statement".

## 1. What "the general case" means here (staged, weakest-useful → full)

(a) **Multiplication-operator normal form via cyclic vectors** — NO
    infrastructure (`CyclicVector|IsCyclic|cyclicDecomp` = 0 hits repo-wide;
    no direct integrals). The trunk does not need it: the CFC→RMK→PVM road
    is cyclic-free and separability-free. The normal form is DEMOTED to an
    optional corollary; its target side is already built and sorry-free
    (`unbdMulUO`, `unbdMulUO_isSelfAdjoint`, `unbdMulUO_spectrum` =
    essRange, UnboundedMultiplicationSpectrum.lean:282; transport via
    `UnitaryConjugation.conjugate` + `conjugate_isSelfAdjoint` +
    `conjugate_spectrum`, all proved).
(b) **Direct-sum-of-cyclic decomposition** — absent and NOT on the trunk.
    Out of program.
(c) **Bounded case first via PVMBridge** — the actual root. PROVED,
    sorry-free, pinned: the entire bounded-transform pipeline (resolvent
    layer, gram S=(I+T²)⁻¹, `gramSqrt` via CFC.sqrt, commutation,
    `gramSqrt_maps_to_domain` (closed-graph), `boundedTransformClm` ‖B‖≤1,
    `boundedTransformClm_isSelfAdjoint`, `boundedTransform`;
    assert_no_sorry PVMBridge.lean:1875-1934). AXIOM-BACKED: `spectralPVM`
    = Exists.choose of `spectralPVM_exists_axiom` (PRIVATE, :422) and
    `bounded_spectral_theorem` (:468) = choose_spec. The axiom's statement
    form (dyadic `stepApprox` Riemann sums → Tx, corrected s647) is
    statement-clean of both PVM-integration axioms — the replacement
    theorem inherits that clean shape.
(d) **Full unbounded via bounded transform** — transform lemma suite is
    REAL (~300 LOC private drawer, SpectralTheorem.lean:338-655); the
    pushforward is REAL set algebra (35 LOC) but has a DIRECTION BUG:
    `pushforwardPVM` (:254) uses `invBoundedTransformFun ⁻¹' S` where the
    correct map is `fwdBoundedTransformFun ⁻¹' S` (E_T(S) = E_B(φ⁻¹S));
    this is the actual root of the s095/s148 "mass concentrates in (-1,1) /
    integer-grid collapse" false-statement history documented at :297-328
    and :657-705. Stage 2 rebuilds the pushforward in the correct
    direction over BorelPVM; the s148 scalar-measure reformulation
    ("Option C", confirmed s147, in-file :707-735) is the statement shape.

**Naming (parallel-def discipline, never redefine):** `BorelPVM`,
`RepresentsB` (scalar-grade general tie), `RepresentsCB` (clamp/operator-
grade over BorelPVM), `spectral_theoremB` (front ∃!). Old symbols keep
their axioms and their consumers.

## 2. Axiom visibility table (every axiom this program touches or names)

| Axiom | File:line | Visibility | Program disposition |
|---|---|---|---|
| `spectral_theorem_axiom` | Analysis/UnboundedOperator/SpectralTheorem.lean:2629 | **PRIVATE** | superseded by `spectral_theoremB` (Stage 5); deletion = proposal |
| `spectralPVM_exists_axiom` | Analysis/SpectralTheory/PVMBridge.lean:422 | **PRIVATE** | superseded by Stage 1 construction |
| `constructSpectralPVM_domain_scalarMeasure_axiom` | SpectralTheorem.lean:764 | **PRIVATE** | content re-proved as Stage-2 energy identity (statement migrates to BorelPVM) |
| `proj_inner_diag_of_measurable_agreement` | SpectralTheorem.lean:1654 | **PRIVATE** | made unnecessary at BorelPVM grade |
| `scalarMeasure_agree_Ico_of_represents` | SpectralTheorem.lean:1695 | **PRIVATE** | Stage-4 target (route (ii) avoids Stieltjes inversion; route (i) builds it) |
| `tendsto_product_tfc_axiom` | SpectralTheorem.lean:2869 | **PRIVATE** | NON-GOAL (path (a) territory) |
| `weighted_stepFun_L2_convergence` | PVMIntegration.lean:1898 | **PUBLIC** | NON-GOAL (orthogonal; all new statements dodge it) |
| `integralBounded_indicatorBdd_tendsto_axiom` | PVMIntegration.lean:4371 | **PRIVATE** | NON-GOAL (ditto; pin via `assert_not_axiom_matching`) |
| `stones_theorem_bijection_nontrivial_axiom` | StonesTheorem.lean:2234 | **PUBLIC** | STRETCH only (§7); not promised |
| `nelson_analytic_vector_ess_self_adjoint_axiom` | AnalyticVector.lean:239 | **PUBLIC** | untouched (orthogonal) |
| `freeScalarField_spectralMeasureH_axiom` | Physics/QFT/FreeField/ScalarField.lean:842 | **PRIVATE** | lightened only — field type is all-sets `SpectralMeasure`; migration = design decision |

Private axioms are invisible to `assert_not_axiom`; every pin on them MUST
use `assert_not_axiom_matching` / `assert_uses_axiom_matching`
(Util/AssertNotAxiom.lean, built s731) with positive controls.

## 3. Archaeology inventory (drawers; liberation before invention)

D1. **Bounded-transform suite** — SpectralTheorem.lean:338-655, ~300 LOC,
    all PRIVATE, axiom-free real analysis (`fwdBoundedTransformFun`,
    `fwd_inv_compose_eq_id`, `inv_fwd_compose_eq_id`, the
    `invBoundedTransformFun_*` family, `idℂ_comp_invBT_bdd`). Stage 2
    liberates; pinnable only after.
D2. **pushforwardPVM / constructSpectralPVM** — SpectralTheorem.lean:254-287,
    private, ~35 LOC pure preimage set-algebra; adapt to BorelPVM with the
    direction FIXED (φ⁻¹ not ψ⁻¹) + measurability side conditions
    (ψ : ℝ ≃ₜ Ioo(-1,1) strictMono continuous ⇒ MeasurableEmbedding).
D3. **bochnerStepFun/riemannVal uniqueness drawer** — SpectralTheorem.lean:
    1886-2374, ~490 LOC, PRIVATE (riemannVal/riemannIco families,
    stepApprox_interval_eq, inner_diag_proj_eq_norm_sq,
    bochnerStepFun family, integral_bochnerStepFun_eq_sum/_tendsto,
    integralBounded_inner_diag_eq_integral,
    scalarMeasure_eq_of_bounded_integrals_agree). The bochnerStepFun core
    (~400 LOC) is PVM-FREE pure measure theory — reusable verbatim; only
    two splices need BorelPVM twins.
D4. **`ib_resolvent_left_inverse`** — SpectralTheorem.lean:1398-1577, ~180
    LOC, PRIVATE. `resolventFun_continuous` (:947) makes the Stage-4 twin
    an s729-style re-plumb, not new math. Also
    `resolvent_integralBounded_agree` (:1578, proved) as the shape.
D5. **Scalar/polarization layer** — SpectralMeasure.lean:880-1612, ~730 LOC,
    PUBLIC, sorry-free, axiom-free: `scalarPVMMeasure : Measure ℝ`
    (Measure.ofMeasurable — already measurable-only!), `_eq_re_inner`,
    `_polarization`, `offDiagComplexMeasure`, `offDiagIntegral` + lemmas,
    `scalarPVMMeasure_integrable_of_bounded`, IsFiniteMeasure instance.
    This is exactly what the s239 axiom docstring said was missing — IT
    NOW EXISTS. Port to BorelPVM is mechanical.
D6. **PVMMeasureIntegration.lean** — 281 LOC public sorry-free lintegral
    bridges (`lintegral_stepFun_eq_sum_scalarPVM`, `dyadicLeft`,
    `stepFunTrunc`). Stage-2 domain-characterization raw material.
D7. **PVMBridge proved pipeline** — ~1,100 LOC public sorry-free (§1c).
    Stage 1/2 foundation; pin at bank time.
D8. **Clamp calculus + diagonal worked model** — ClampedIntegral.lean (742,
    0 axioms 0 sorrys, dual-pinned): `RepresentsC` (:703) is the
    binder-for-binder template for `RepresentsCB`;
    `diagPVM_representsC_diagOpMax` the worked model; the
    `integralBoundedContinuous` cone is the Stage-3 port source.
D9. **Stone generator drawer** — `generator.domain_dense` inline
    (StonesTheorem.lean:305-570, ~260 LOC FTC/Bochner approximate
    identity) — stretch-only relevance.
D10. **Antiunitary/CPT machinery** (s714-s720, ~900 LOC clean): `conjPVM`
    family. BorelPVM twin mechanical; consumer-side only.
D11. **Mathlib (pinned v4.30.0-rc1, rev 0c154d67)**: cfc suite, RMK
    (`rieszContentAux` etc.), StoneWeierstrass,
    `HasOuterApproxClosed.ext_of_forall_lintegral_eq_of_IsFiniteMeasure`
    (SpectralTheorem already imports HasOuterApproxClosed). Mathlib has NO
    PVM, NO Stone, NO unbounded spectral theorem (grep-verified) — in-house
    per charter.

## 4. The stages

### Stage 0 — BorelPVM + scalar-layer port + bank-time certificates
Gap KIND: **interface**. `structure BorelPVM H` with
`proj : ∀ S : Set ℝ, MeasurableSet S → OrthogonalProjection H` and the four
laws over measurable sets. Port D5 (`scalarPVMMeasureB`,
`offDiagComplexMeasureB`, `offDiagIntegralB`, polarization) — proofs
transfer (sources only sample measurable sets). Add `BorelPVM.stepApprox`
(dyadic Ico's carry free `measurableSet_Ico`). DO NOT attempt an all-sets
junk extension back (§0 says none can exist).
Price (i) new: 700-900 LOC. Price (ii) archaeology: **300-450**. 0.5-1 session.

### Stage 1 — the bounded case (the program's center of mass)
Gap KIND: **mathematical**. For bounded self-adjoint T: positive functional
`f ↦ ⟨x, cfcApply f T x⟩` on C(σ(T)) → μ_x via Mathlib RMK → μ_{x,y} by
polarization (D5 idiom) → E₀(S) sesquilinear → operator via
`InnerProductSpace.toDual` → laws from `cfc_mul` + π-λ/monotone-class →
the tie `boundedBorelPVM_tie` in the SAME statement shape as
`spectralPVM_exists_axiom` (statement-parallel supersession, clean of both
PVM-integration axioms). Pre-registered risk term: RMK API shape (C_c vs
C(compact) plumbing) — interface risk, not math risk.
Price (i): 1,200-1,800. Price (ii): **700-1,100**. 1.5-2.5 sessions.

### Stage 2 — the unbounded lift (scalar-grade general tie = RepresentsB)
Gap KIND: **mathematical, drawer-deflated**. Correct-direction pushforward
`pushforwardBorelPVM := S ↦ E_B(φ⁻¹S)` (D2 adapted; ψ MeasurableEmbedding);
junk-point hygiene `E_B({t : 1 ≤ |t|}) = 0` (no ±1 eigenvectors since
I−B² = gramResolvent injective, ~100-200 LOC); scalar change of variables;
**energy identity** `x ∈ D(T) ↔ ∫ λ² dμ_x < ∞` and `‖Tx‖² = ∫ λ² dμ_x`
(re-proves `constructSpectralPVM_domain_scalarMeasure_axiom`'s content at
the honest home). `RepresentsB` = the s148 "Option C" statement, finally
stated where it is true. Deliver `spectral_existsB`.
Price (i): 900-1,400. Price (ii): **450-800**. 1-2 sessions.

### Stage 3 — operator-grade tie (RepresentsCB) [descopable]
Gap KIND: **interface (large port) + light math**. Port the axiom-free
continuous cone + clamp calculus (D8) to BorelPVM; `RepresentsCB`
binder-for-binder from `RepresentsC`; `spectral_existsCB` via the clamp
ladder (s732 χ-division transfers; windows measurable). DESCOPE VALVE:
defer if consumers only need scalar grade — decide at Stage-2 land time.
Price (i): 1,500-2,200. Price (ii): **800-1,300**. 1.5-2.5 sessions.

### Stage 4 — uniqueness at Borel grade (THE pre-registered risk term)
Gap KIND: **mathematical** (the genuinely open leg). `spectral_uniqueB`.
Borel grade makes `proj_inner_diag_of_measurable_agreement` unnecessary.
Route (ii) [preferred]: resolvent left-inverse at BorelPVM grade (D4
re-plumb) → resolvent-algebra agreement → Stone-Weierstrass/C₀ density →
bounded-continuous agreement → D3's
`scalarMeasure_eq_of_bounded_integrals_agree` port → polarization →
`OrthogonalProjection.ext_of_diag_inner` (:805, public). Pre-registered
sub-risk: resolvent-ALGEBRA → C₀ needs resolvent products inside the
E'-side calculus (available at stepApprox level via measurable
`proj_inter`); named fallback = route (i) Stieltjes inversion (~500-800
LOC, retiring `scalarMeasure_agree_Ico_of_represents`'s content).
Price (i): 1,000-1,600. Price (ii): **550-900**. 1.5-2.5 sessions.

### Stage 5 — the front theorem + endgame certificates + deprecation
Gap KIND: **interface**. `BorelSpectralMeasure` wrapper +
`spectral_theoremB : ∃! E, RepresentsB T hsa E` + `#print axioms` inline +
dual pins + presence pins (`spectral_theorem` still USES its axiom;
`spectral_theoremB` does NOT). File level-2 proposal: delete
`spectral_theorem_axiom`/`spectral_theorem` (zero live term-mode consumers,
s733 recon — the only historical consumer re-founded s726;
`borelFunctionalCalculus` also zero) + record the §0 independence finding
in CLAUDE.md honest-count vocabulary.
Price (i): 250-400. Price (ii): **150-250**. 0.5 session.

## 5. Consumer value

- Stage 1 supersedes `spectralPVM_exists_axiom` + `bounded_spectral_theorem`.
- Stage 2 supersedes `constructSpectralPVM_domain_scalarMeasure_axiom`
  content; delivers the E that `spectralGenerator_extends` /
  `stones_theorem_forward` (StonesTheorem.lean:1370/:1576) take as `hE`
  hypotheses (their restatement + DCT leg = stretch).
- Stage 4 supersedes `scalarMeasure_agree_Ico_of_represents` content.
- Stage 5 retires `spectral_theorem_axiom` by deprecation (migration-free).
- Lightened, NOT closed: `cpt_preserves_mass_gap` (gap (b) falls; gap (a)
  is the Wightman Stone-bridge FIELD — decision-gated, the expired
  prop-2026-06-15-002 needs a fresh proposal if wanted;
  `cpt_preserves_mass_gap_of_pvm_commutes` (:1920) is the consumption
  point); `freeScalarField_spectralMeasureH_axiom` (field type is all-sets
  — migration is a design decision); Stone bijection axiom (stretch: priced
  (i) 700-1,100 / (ii) 400-700, activated only by fresh post-Stage-2 recon).
- Never touched: the two PVM-integration axioms, Nelson,
  `tendsto_product_tfc_axiom`, the BK `represents` field
  (prop-2026-07-23-002).
- Discount: `spectral_theorem_axiom`'s 19 "experiments_depending" rows in
  .axiom-dependency-matrix.json are a coarse physics-tier roster, not a
  real closure.

## 6. PRE-REGISTERED PRICING TEST (answers the s731→s732 deferred question)

| Stage | (i) all-new | (ii) archaeology-real | sessions |
|---|---|---|---|
| 0 BorelPVM+port | 700-900 | 300-450 | 0.5-1 |
| 1 bounded RMK | 1,200-1,800 | 700-1,100 | 1.5-2.5 |
| 2 unbounded lift | 900-1,400 | 450-800 | 1-2 |
| 3 operator grade | 1,500-2,200 | 800-1,300 | 1.5-2.5 |
| 4 uniqueness | 1,000-1,600 | 550-900 | 1.5-2.5 |
| 5 front+certs | 250-400 | 150-250 | 0.5 |
| **TOTAL** | **5,550-8,300** | **2,950-4,800** | **6.5-11** |

Judgment rule (pre-registered): land actual LOC (incl. certificates, s732
convention) + sessions against BOTH columns. Actuals ≈ (ii) ⇒ the ST-A7
strong-branch streak was archaeology-deflation (real, systematic). Actuals
≈ (i) ⇒ pricing was conservative. Between ⇒ report the per-stage split
(expected: interface stages track (ii), mathematical stages track (i)).
Also pre-registered (s732's residual-error finding): the named risk terms
are Stage 1's RMK API shape and Stage 4's resolvent-algebra→C₀ leg. A wall
anywhere ELSE extends the risk-term-selection error streak — record it.

## 7. Certificates at bank time (place BEFORE building)

Prefer a sibling `SpectralGeneralCaseAudit.lean` (keep the ST-A7 block
immutable). Import edits (explicit, s729 lesson): ADD
`PhysProof.Analysis.SpectralTheory.PVMBridge` and
`PhysProof.Analysis.UnboundedOperator.SpectralTheorem`.
Pins: the PVMBridge transform pipeline (boundedTransformClm + isSelfAdjoint
+ boundedTransform + gramSqrt + gramSqrt_maps_to_domain + gramResolvent +
resolventAtI + energy pieces) — each × {weighted_stepFun (public pin),
indicatorBdd (matching), spectralPVM_exists (matching)}; the D5 scalar
layer × {weighted_stepFun, spectral_theorem_axiom (matching)}. POSITIVE
CONTROLS: `assert_uses_axiom_matching bounded_spectral_theorem uses
"spectralPVM_exists_axiom"` and `assert_uses_axiom_matching
spectral_theorem uses "spectral_theorem_axiom"`. NOT pinnable at bank time
(private): D1/D3/D4 — their pins land with their liberation commits (list
in each stage's done-criteria).

## 8. Land-time re-verification instructions (rot rule, operationalized)

At the START of every stage session:
1. Relocate every anchor BY DECLARATION NAME (grep -n), never line number.
2. Re-run the axiom inventory (`grep -rn "^axiom\|private axiom"` over
   Analysis/ + ScalarField.lean) — the §2 table (11 rows) must still be
   exact; any NEW axiom = stop-and-reread.
3. Re-run the consumer check (`grep -rn "spectral_theorem\b\|
   borelFunctionalCalculus"`) — zero-live-consumer must hold before the
   Stage-5 deprecation proposal.
4. Re-check lake-manifest Mathlib rev (0c154d67, v4.30.0-rc1 at bank time);
   if bumped, re-verify D11 names (the s715/s724 drift class bites first
   builds).
5. Re-verify the visibility column before writing any certificate (the
   s731 mid-build scramble is the failure mode).
6. Confirm prop-2026-07-23-002 status (BK field retarget changes Stage-3's
   consumer list).
7. Build via `bash scripts/lake-build.sh`; worktree agents commit EARLY;
   lifecycle steps FOREGROUND (s731 kill pattern).

## 9. Non-goals (named, not smuggled)

The two PVM-integration axioms (path (a) territory — every statement here
is shaped to dodge, not discharge); `tendsto_product_tfc_axiom`; Nelson;
CPT discharge + the Wightman Stone-bridge field (decision-gated — the old
prop expired; fresh proposal needed if wanted); Stone bijection retirement
(stretch, separate activation); the multiplication normal form + cyclic
decomposition (optional corollary road); unilateral deletion of
`spectral_theorem_axiom` (deprecation = level-2 proposal; Mischa decides
deletions).

## 10. Stage-1c execution log + the Dynkin design resolution (s739-s742)

Appended at land time, per the bank's own rot rule. Stage 1 actuals:

| session | LOC | what landed |
|---|---:|---|
| s738 | 503 | §1-§5 diagonal RMK engine |
| s739 | 545 | §6-§10 form, operator `specProj`, `E(∅)=0`, `E(ℝ)=I`, the bridge |
| s740 | 470 | §10.1-§10.5 density law → **`E([c,a])² = E([c,a])`** |
| s741 | 213 | §10.6 **`E(S∩U) = E(S)E(U)`**, §10.7 λ-system ingredients |
| **total** | **1,731** | vs §6 pricing (i) 1,200-1,800 / (ii) 700-1,100 → tracks **(i)** |

The §6 judgment rule is answered for the mathematical-kind stage: actuals
track the all-new column, not the archaeology column. Stage 0 (interface
kind) also tracked (i) at 819 LOC, which **refutes** the bank's own
"interface stages track (ii)" expectation. The pre-registered risk term
(RMK API shape) never fired across four sessions.

### The Dynkin design resolution (s742 recon, before building)

`s741`'s journal flagged an open question: does the good-set predicate need
`U` fixed measurable? **Answer: two-stage — and for a reason the question
did not anticipate.**

The natural phrasing `P S := ⟨E(S)x, E(U)y⟩ = ⟨x, E(S∩U)y⟩` is **circular**
at the λ-system step: σ-additivity of `S ↦ ⟨E(S)x, z⟩` is σ-additivity of
the projections in the *strong* topology, which is itself still open and
scheduled *after* multiplicativity.

The phrasing that works routes everything through the form:

    P S := ∀ x y, spectralForm T (S ∩ U) x y = ⟨x, (E(S) ∘ E(U)) y⟩

* RHS `= spectralForm T S x (E(U)y)` — σ-additive in `S` by §10.7's
  `polarRe_iUnion`; complement by `specProj_compl`.
* LHS σ-additive because `(⋃ fᵢ) ∩ U = ⋃ (fᵢ ∩ U)` and the family stays
  disjoint; complement because `U = (S∩U) ⊔ (Sᶜ∩U)`.

So both λ-conditions use **only** what §10.7 already proved, and no
forward dependency on strong σ-additivity is incurred. Stage A extends in
`S` with `U` an interval; Stage B extends in `U` with `S` now arbitrary
measurable.

Mathlib supplies the rest: `borel_eq_generateFrom_Icc ℝ` and
`isPiSystem_Icc`, whose set-description `{S | ∃ l u, l ≤ u ∧ Icc l u = S}`
matches §10.3's base case verbatim.

**Estimate: 300-400 LOC across the two stages.** BUILT in s742 at 184 LOC —
under the low end, because the recon fixed the predicate before any code was
written.

### Stage 1 status after s742 — the structure exists

| `BorelPVM` field | status | where |
|---|---|---|
| `proj_empty` | **theorem** | §9.1 (s739) |
| `proj_univ` | **theorem** | §9.1 (s739) |
| `proj_inter` | **theorem**, all Borel | §10.8 (s742) |
| `proj_iUnion_disjoint` | **theorem**, strong | §10.9 (s742) |

⇒ `spectralBorelPVM : BorelPVM H` is **constructed** (§10.10), axiom-clean.

**Remaining for Stage 1: the dyadic tie only.** `stepApprox E id n x → T x`.
Decomposition recorded in §10.11 with its first brick
(`inner_cfc_specProj_symbol`) landed; what is left is the dyadic L² estimate
`Σ λ_k² μ(I_k) − 2 Σ λ_k ∫_{I_k} t dμ + ∫ t² dμ = ∫ (sₙ−t)² dμ ≤ 4⁻ⁿ‖x‖²`
plus the tail `E([−n,n)) → I`. Estimated 300-500 LOC.

**Supersession is NOT claimed** and the `assert_uses_axiom_matching` control
pair stays withheld until the tie lands — the axiom's content is the tie, not
the structure.

**Running LOC:** s738 503 · s739 545 · s740 470 · s741 213 · s742 429 =
**2,160**, past the (i) ceiling of 1,800. Report at Stage-1 close.

### Stage 1 CLOSE-OUT (s746) — the tie landed, and the pricing test answered

`boundedBorelPVM_tie` is proved (§10.15, RMKSpectralConstruction.lean):

    ∃ E : BorelPVM H, ∀ x, Tendsto (fun n => BorelPVM.stepApprox E id n x) atTop (nhds (T x))

sorry-free, axiom closure exactly `{propext, Classical.choice, Quot.sound}`.
The `assert_uses_axiom_matching` control pair, **withheld since s739 across
seven sessions**, went in this session (`SpectralGeneralCaseAudit.lean`
Group 3): positive control `bounded_spectral_theorem` USES
`spectralPVM_exists_axiom`; negative controls `boundedBorelPVM_tie` /
`stepApprox_tendsto` / `norm_stepApprox_sub_sq` / `spectralBorelPVM` use
NONE of the four axioms.

**Supersession is now claimed, and only at the grade proved.** The axiom is
the all-sets statement and stays undischarged — bank §0 says no such object
is provable in ZFC. What is proved is its Borel-grade analogue. "Superseded,
not discharged" is the whole claim.

| session | landed LOC | what landed |
|---|---:|---|
| s738 | 503 | §1-§5 diagonal RMK engine |
| s739 | 545 | §6-§10 form, `specProj`, `E(∅)=0`, `E(ℝ)=I`, the bridge |
| s740 | 470 | §10.1-§10.5 density law → `E([c,a])² = E([c,a])` |
| s741 | 213 | §10.6 `E(S∩U)=E(S)E(U)`, §10.7 λ-system ingredients |
| s742 | 429 | §10.8 Dynkin, §10.9 strong σ-additivity, §10.10 the structure |
| s743-s744 | (see s745 commit) | §10.12-§10.14 tie terms, cut identity |
| s745 | 0 | arc-review teardown; no brick |
| **s746** | **480** | §10.15 **the dyadic tie** — 440 code + 40 certificates |

**Answer to §6's pre-registered pricing test — Stage 1 blew through BOTH
columns.** Stage-1 aggregate ≈ 2,837 landed lines (s745's own arc accounting
of 2,357 through s744, plus s746's 480 — the base is s745's figure, not a
fresh recount). Priced (i) all-new 1,200-1,800 / (ii) archaeology 700-1,100.
Actual ≈ **1.6× the (i) ceiling** and ≈ 2.6× the (ii) ceiling. Sessions:
priced 1.5-2.5, actual **8 working sessions** (s738-s746 less s745) — a 3-5×
overrun. The bank's judgment rule offered three verdicts (≈(i), ≈(ii),
between); the actual outcome is a fourth the rule did not anticipate:
*substantially past (i)*. Record it as such rather than rounding it into
"tracks (i)".

**The risk-term-selection error streak extends to its full length.** The
pre-registered Stage-1 risk was the RMK API shape (C_c vs C(compact)
plumbing). It never fired — not once across eight sessions. Every session
that walled, walled somewhere else. That is now the pattern for this bank:
the named risk term has not predicted a single actual obstruction.

**s746's own estimate missed on the axis nobody was watching.** s744
predicted the tie flatly: *one session*, 200-350 LOC, on the grounds that
every ingredient was already proved. The session count was **right** — the
tie landed in one session, and five of the six build attempts compiled
first try, because the ingredients genuinely were all proved. The LOC was
**wrong by ~37%** (480 vs a 350 ceiling), and the reason is diagnostic: the
estimate priced *the argument* (expand `‖Sₙx − Tx‖²`, three terms, collapse)
and not *the vocabulary the argument needs*. `stepApprox`'s dyadic indexing
had never been given a named API, so ~180 lines of grid layer — `gridPt`,
`gridCell`, `gridSymbol`, disjointness, the cover of `(−n,n)`, the sample
bounds — had to be built before the three-term algebra could be written at
all. **Estimates that price the argument systematically under-price the
naming.**

**Stage 2 is next** (unbounded lift via the bounded transform). The direction
bug in the legacy `pushforwardPVM` (φ⁻¹ vs ψ⁻¹, bank §1(d)) is the first
thing to get right.

## 11. Stage-2 close-out (s771) — the supersession milestone, and the honest tail

Appended at supersession time, per the bank's rot rule.

**What closed.** `constructSpectralPVM_domain_scalarMeasure_axiom` is
formally SUPERSEDED: its content — `D(T)` = finite spectral second moment —
is the theorem `BoundedTransformLift.mem_domain_iff_integrable_sq` (§14),
genuine `Integrable (fun λ => λ²)` against the constructed
`spectralBorelPVMUnbounded`'s scalar measure. Control pair placed:
negative pins in `SpectralGeneralCaseAudit.lean` §12 (the superseding
theorem is closure-free of the superseded axiom, both PVM-integration
axioms, and `spectral_theorem_axiom`); positive presence pin in
`SpectralTheorem.lean`'s certificate block (the private legacy wrapper
still rides its axiom — if that pin fails, the zero-consumer deletion
proposal fires). The gate the §14 docstring held shut for fourteen
sessions — the represents-design pair prop-2026-07-23-002 /
prop-2026-07-27-001 — was approved by Mischa 2026-07-30 and executed in
s771: `SpectralMeasure` and `JointSpectralMeasure` moved to
`ClampedIntegral.lean` and carry clamp-grade `represents` fields
(`PVMRepresentsC`; per-component via `marginalPVM` for the joint), the
BK witness shape dropped its measurable-grade field, and the §11
decorative-parameter exhibits flipped from defect-documentation
(`spectralMeasure_param_decorative`, now unstateable) to
repair-documentation (`spectralMeasure_transport_costs_tie`,
`certified_pvm_pins_operator`).

**Stage-2 actuals** (BoundedTransformLift.lean, the §1–§14 arc):

| date | commits | LOC |
|---|---:|---:|
| 2026-07-28 | 8 | +833 −15 |
| 2026-07-29 | 5 | +413 |
| 2026-07-30 | 3 | +317 |
| **total** | **16** | **+1,563 −15** (file: 1,548 lines) |

vs §6 pricing (i) all-new 900–1,400 / (ii) archaeology 450–800, 1–2
sessions. Verdict: **past (i) again** (≈1.12× the ceiling on the main
file alone, before counting audit/cert edits) across ~14 working loop
iterations (s747–s763, interleaved with the CMCB vein) — the Stage-1
"substantially past (i)" pattern repeats, milder. The pre-registered
Stage-2 risk term (the legacy pushforward's φ⁻¹/ψ⁻¹ direction bug) was
addressed at birth in the first commit ("in the right direction") and
never walled — the risk-term-selection error streak extends: still zero
named risks fired across two stages.

**The honest tail — Stage 2 is NOT fully closed.** The bank's Stage-2
deliverable list also named `RepresentsB` (the s148 "Option C" statement
packaged as a predicate at its honest home) and `spectral_existsB`.
Neither exists yet (repo grep, s771). What exists is every ingredient:
construction, junk hygiene, change of variables, both halves of the
energy identity, the §13 converse, the §14 iff, and the supersession.
Naming rule from Stage 1 applies: the remaining work is *packaging
vocabulary*, priced small but never free. Recorded as **Stage-2b
(packaging): state `RepresentsB`, deliver `spectral_existsB`** — open.

**Stage-2b CLOSED (s772).** `RepresentsB` (domain-iff + energy clauses,
scalar grade, family-uniform `hsa`) and `spectral_existsB` land in
`BoundedTransformLift.lean` §15 as pure assembly of the §14 iff and the §7
energy identity — zero new mathematics, exactly as the naming rule
predicted. Certificate exceeds the bank's expectation: closure is the pure
kernel set (propext, Classical.choice, Quot.sound — not even Nelson),
pinned five ways + `#print axioms` in `SpectralGeneralCaseAudit.lean` §12.
The off-diagonal moment clause is deliberately not a conjunct (unproved —
stating it would be the conditional-form trap). One execution note for the
pattern bank: Lean's variable-inclusion DROPS an unused section variable,
so the family-uniform `hsa` parameter must be an explicit binder, not a
section variable — the first build failed exactly there.

**Design input the bank did not anticipate, for the Stage-3 valve.** The
bank's Stage-3 descope decision ("defer operator-grade `RepresentsCB` if
consumers only need scalar grade — decide at Stage-2 land time") now has
a changed landscape: s771 made the CLAMP-grade tie (`PVMRepresentsC`,
over the all-sets `ProjectionValuedMeasure`) the structure's carried
field repo-wide. So operator-grade representation already has a
privileged home at the all-sets grade, and Stage 3's real question is
narrower than priced: whether to PORT that tie to `BorelPVM`
(`RepresentsCB`) or to migrate the structures' `pvm` field to `BorelPVM`
first and let the tie follow. That is a design decision entangled with
the BorelPVM migration half of prop-2026-07-27-001's rationale — flagged
for the next recon, not decided here.

## 12. Stage-4 opening (s774) — the statement finding: uniqueness is FALSE at scalar grade

Appended at recon time, per the bank's rot rule. The s772 close-out ordered
"recheck the pricing against today's landscape before writing — five-for-five
says so." The recheck ran BEFORE any route-(ii) code and fired at the
STATEMENT level, extending five-for-five to six:

**The banked Stage-5 front theorem `spectral_theoremB : ∃! E, RepresentsB` is
FALSE over the landed `RepresentsB`.** The bank (s733) priced Stages 4-5
against full Option C — the s148 in-file sketch at SpectralTheorem.lean
:707-735 has TWO clauses, domain/energy AND the first-moment inner-product
tie. s772 landed `RepresentsB` with only the first, deliberately and
honestly, because the second was unproved at the lift. But both landed
clauses factor through `λ²`, and `(−λ)² = λ²`: the negation pushforward
`E ↦ (t ↦ −t)_* E` preserves `RepresentsB` for EVERY operator and witness,
so every witness asymmetric about the origin doubles. Concrete pair: the
identity operator with the Dirac Borel PVMs at `+1` and `−1`.

**Landed (SpectralUniqueness.lean, new Stage-4 home file, s774; all on the
pure kernel set {propext, Classical.choice, Quot.sound}, pinned in
SpectralGeneralCaseAudit.lean §13):**

- `UnboundedOperator.idOp` + `idOp_isSelfAdjoint`; `BorelPVM.dirac` (all four
  laws proved; σ-additivity by eventually-constant partial sums);
  `scalarPVMMeasureB_dirac` (= `‖x‖² • Measure.dirac a`);
  `offDiagIntegralB_dirac` — the four-diagonal combination collapses by the
  Mathlib polarization identity to `f(a) · ⟪x,y⟫`.
- `representsB_dirac_idOp` (any `a² = 1`), `representsB_negPushforward` (the
  general doubling mechanism), `representsB_not_unique` (the refutation).
- **The repaired grade**: `RepresentsBW := RepresentsB ∧ first-moment tie on
  `D(T) × D(T)`` — with a second statement near-miss caught at design time:
  quantifying the tie's `y` over all of `H` would let the four polarization
  Bochner integrals silently degenerate to junk `0` off the domain, making
  the clause false at the intended witness. On `D(T) × D(T)` nothing is lost:
  clause (1) puts `E(S)v` in `D(T)` for every bounded band `S`, so route (ii)
  lives entirely inside the domain square.
- **The repair discriminates, kernel-checked both ways**:
  `representsBW_dirac_one_idOp` (BW inhabited) and
  `not_representsBW_dirac_neg_idOp` (BW refuses the mirror witness).

**Open, stated as typed sorrys (the honest Stage-4/5 targets, now entering
`.sorry-db`):**

- `spectral_existsBW` — the constructed lift satisfies the first-moment tie.
  Polarization reduces the obligation to the DIAGONAL first moment
  `Re ⟪x, Tx⟫ = ∫ λ dμ_x` on `D(T)` (offDiagIntegralB is *defined* as the
  four-diagonal combination): bounded-side RMK/CFC tie at the symbol `id` +
  §4 change of variables + truncation ladder; integrability from
  `|λ| ≤ 1 + λ²` against the §14 second moment. THE NEXT BRICK.
- `spectral_uniqueBW` — route (ii) verbatim from §4 Stage 4, now over the
  grade at which it is true. The D4 re-plumb must DODGE the legacy transitive
  sorry (`ib_resolvent_left_inverse` rides
  `integralBounded_indicatorBdd_tendsto` — s774 recon note); the §10-era
  BorelPVM calculus is the clean substitute. Re-price at the first
  uniqueness brick: the 550-900 (ii) figure predates the statement repair,
  and both prior stages ran past (i).

**Pattern-bank note.** The risk-term-selection error streak is now BROKEN in
an unanticipated direction: the pre-registered Stage-4 sub-risk (the
resolvent-algebra → C₀ leg) has not yet even been reached, and the actual
first obstruction was the STATEMENT — a class no per-stage risk term in this
bank has ever named, though the bank's own §8 protocol (statement
re-verification at stage start) is exactly what caught it. The protocol,
not the pricing, carried the day.

### Brick B CLOSED (s775) — existence at BW grade, and the ladder that wasn't

`spectral_existsBW` is PROVED, pure kernel set, one session after it was
stated. §16 of `BoundedTransformLift.lean` (~200 landed LOC incl. prose):
`one_sub_mul_fwdBoundedTransformFun` → `integral_id_lift_gramSqrt`
(CoV §4 + density law §5 + junk hygiene §3) →
`re_inner_gramSqrt_boundedTransform` (self-adjoint cfc mover +
`gramSqrt_eq_cfcApply` + `cfcApply_id`/`_mul`/`_congr` + cutoff + RMK
`diagMeasure_integral`) → `first_moment_identity` on all of `D(T)` →
`inner_toFun_polarization` (hand-rolled `inner_map_polarization'` for
`T.toFun`; compiled first try) → `integral_complex_id_eq_inner_toFun`
(realness via `IsSelfAdjoint.isSymmetric`) →
`inner_toFun_eq_offDiagIntegralB` (clause 2) → `representsBW_lift` +
`spectral_existsBW` in `SpectralUniqueness.lean`.

**The priced ladder was never needed.** s774 priced this brick MEDIUM with
a truncation ladder for the unbounded symbol `φ`. Evaluating at `√S`-shifted
states, the §5 density law multiplies the integrand by `(1 − t²)`, and
`(1 − t²)·φ(t) = t·√(1 − t²)` is bounded continuous — the RMK identity
applies with no limit argument. The s759 pattern's positive face, second
consecutive instance at this stage: the §6 energy identity had already made
the same move for `φ²` and the plan did not read it back. Five scratch
rounds, zero mathematical walls; every error was mechanical (rewrite-all
damage, RCLike-vs-Complex coercion, one linear_combination coefficient).

**Stage 4 remaining: `spectral_uniqueBW` only** — route (ii) over
`RepresentsBW`, the genuinely open leg. First brick: the resolvent
left-inverse at BorelPVM grade from the clean §10 calculus (NOT a re-plumb
of the legacy D4, which rides the `integralBounded_indicatorBdd_tendsto`
transitive sorry).

### Uniqueness recon (s776) — the sub-risk is real, and the quarry is stocked

The s776 recon reached the pre-registered Stage-4 sub-risk and it SURVIVED
contact — the first bank risk to do so in three stages: the bounded-Borel
integration layer is ABSENT at BorelPVM grade (`BorelPVM.stepApprox` has
only congr/add/smul/neg/sub). The port inventory, verified by anchor:

- All-sets `norm_stepApprox_le` (SpectralMeasure.lean:403) — self-contained
  Pythagoras; its ingredients (`inner_proj_disjoint`, `ico_dyadic_disjoint`,
  `norm_sq_sum_orthogonal`) all have Borel twins or are measure-free.
- `norm_stepApprox_outer_le` (:1682) + `norm_stepApprox_diff_le` (:1706,
  the s153-corrected outer+inner decomposition) + `cauchySeq_stepApprox` /
  `tendsto_proj_Ico_to_id` downstream.
- The `rfl` bridge: `BorelPVM.stepApprox E.toBorelPVM f n =
  ProjectionValuedMeasure.stepApprox E f n` (BorelPVM.lean:1193).

**The five sub-bricks (R1–R5):**
R1. Port the norm-bound family to Borel grade (~100-180 LOC).
R2. Cauchy → the limit CLM `integralBoundedB E f` for bounded uniformly
    continuous `f` (the resolvent symbol `(t−z)⁻¹`, `Im z ≠ 0`, qualifies
    with modulus `1/|Im z|`).
R3. Matrix elements: `⟪x, integralBoundedB E f y⟫ = offDiagIntegralB`-side
    identity (dominated convergence over the sampled sums; the indicator
    lemma family is the base case).
R4. The resolvent left-inverse from `RepresentsBW`: the band-localized
    measure tie `dμ_{Tx,v} = λ·dμ_{x,v}` (clause (2) + `proj_inter` at
    bounded bands, which clause (1) keeps inside `D(T)`).
R5. Resolvent agreement E₁/E₂ → C₀ density → bounded-continuous agreement
    (D3 port or Mathlib `HasOuterApproxClosed.ext_of_forall_lintegral_eq…`,
    already imported by SpectralTheorem) → polarization →
    `OrthogonalProjection.ext_of_diag_inner`.

R1+R2 is the 777 opening brick.

**R0 landed s777** (the projection-algebra twins, new leaf file
`BoundedBorelIntegration.lean`). **R1 landed s778** — all five norm-bound
theorems, 531 LOC, zero sorries, pure kernel set, via a fresh-context
worktree agent working a surgical spec (every source anchor + proof body
pre-read by the orchestrator): the Bessel bound went CHEAPER than the
all-sets original (Cauchy–Schwarz collapse, no dyadicFamily plumbing);
the outer bound needed only `map_sub` + the uniform bound (the all-sets
factoring lemma was dead weight); the covering family was liberated
(7 private defs/lemmas re-graded through `proj_finite_sum`). No walls.
**R2 is the live brick**: the two jaws are in place —
`norm_stepApprox_diff_le` (inner, killed by uniform continuity) +
`tendsto_proj_Ico_to_id` (outer) — the Cauchy estimate, the limit CLM
`integralBoundedB`, and its uniform bound are the deliverables.

**R2 landed s779** — the arc-central new mathematics, second agent shift,
765 LOC, zero walls, pure kernel: `cauchySeq_stepApprox` (the Cauchy
theorem never previously proved at ANY grade — the fact the
`weighted_stepFun_L2_convergence` debt axiom asserted, built honestly for
the uniformly-continuous bounded class), `integralBoundedB` (mkContinuous
packaging), defining tendsto + contraction bound. Route exactly as
designed: refinement re-expansion by induction (no floor arithmetic),
Lemma A/B fine-grid expansions with `sum_nbij'` reindexing (avoided all
ℕ-subtraction in the inverse map), index-general Bessel/Pythagoras
engines, 3-term window split. The agent strengthened the oscillation
statement (ε ≥ 0 derived from hosc). Running R-road totals: R0 30 LOC ·
R1 531 · R2 765 = 1,326 in `BoundedBorelIntegration.lean`, all
{propext, Classical.choice, Quot.sound}.

**R3 is next**: matrix elements — `⟪x, integralBoundedB E f … y⟫ =` the
`offDiagIntegralB`-side value (dominated convergence over the sampled
sums; the indicator lemma family + `integralBoundedB_tendsto` +
`Filter.Tendsto.inner` are the ingredients). Then R4 (the left-inverse
over `RepresentsBW` — the last genuinely new step) and R5 (agreement).

**R3+R4 landed s780, third agent shift, 1,061 LOC, zero walls, pure
kernel — including the stretch.** Vocabulary fixed by writing R4's first
line first: sampled complex-measure sums (`pvmSumB`). Landed: R3a/b
matrix elements as pvmSumB limits; R3c restriction laws; R4a band-domain
membership (μ_{E(S)w} = μ_w|_S); R4b band ties in both orientations;
`resolventSymbol_norm_le`/`_uniformContinuous`;
**`resolvent_left_inverse_of_representsBW`** (R4c); bonus
**`tendsto_stepApprox_id_of_representsBW`** — the strong sampled-identity
tie for an ARBITRARY representing PVM — plus level-n multiplicativity
`stepApprox_mul_apply`. Declared route deviation, adopted: the DIAGONAL
route (orthogonal-split ⇒ all four polarization measures of `(x, E(S)x)`
are weighted restrictions of `μ_x` ⇒ the band tie
`offDiagIntegralB id x (E(S)x) = ∫_S t dμ_x` is EXACT, no oscillation)
replaced the per-cell w-pairing, which forces polarization cross-terms.
R-road totals: R0 30 · R1 531 · R2 765 · R3+R4 1,061 ≈ 2,387 LOC.

**R5 — the last brick — with a candidate shortcut.** Classical leg:
resolvent agreement (R4c at both E's + the (T−z)-surjectivity machinery
around `resolventAtI` in PVMBridge) → *-algebra of resolvents dense in
C₀ → measure agreement → polarization → `ext_of_diag_inner`. Candidate
shortcut from the bonus tie: both representing PVMs give
`S_n^{E_i}(id)x → Tx`; combined with `stepApprox_mul_apply` and R3b the
resolvent-algebra leg may collapse. NEXT ITERATION: recon both routes
against the drawer (six-for-six says the statement first, the shortcut
second), then dispatch.

## 13. STAGE 4 CLOSED (s781) — `spectral_uniqueBW` proved, `spectral_theoremB` on the books

Appended at close time, per the rot rule.

**The s781 recon first DECLINED the shortcut** (statement-first, now
seven-for-seven: the strong tie carries first-moment data only — exactly
what both witnesses already share; it cannot separate measures) and then
CHEAPENED the classical leg: the resolvent lower bound
`‖(T−z)x‖² = ‖(T−Re z)x‖² + Im²z·‖x‖²` gives dense range at EVERY
nonreal `z` via the annihilator argument (`ker(T−z̄) = 0` kills the
orthogonal complement) — no surjectivity machinery, no `resolventAtI`
dependency. Fourth agent shift, full ladder, NO fallback taken:

- **A**: lower bound + dense range + `resolvent_agree` (`Continuous.ext_on`
  over the dense range, R4c at both witnesses).
- **B**: `tendsto_pvmSumB_self_integral` (DCT over piecewise-sampled step
  functions) → equal genuine resolvent integrals against both diagonal
  measures, at every nonreal `z`.
- **C**: the in-house Poisson engine — `im_resolventSymbol` →
  Poisson-kernel imaginary part → arctan FTC →
  `intervalIntegral_integral_swap` Fubini → 5-case DCT limit →
  **`Measure.ext_of_Icc`** (the C0 drawer recon found it at
  Mathlib `BorelSpace/Order.lean:570` — it collapsed the entire σ-algebra
  assembly). The feared boundary bookkeeping dissolved: symmetric shrink
  `Ioo(a−1/(n+1), b+1/(n+1)) ↓ Icc a b` makes the MOVING endpoint atoms
  vanish by summability of disjoint singleton masses. No countable-atom
  set, no continuity-point selection.
- **D**: with measure equality at ALL states, the band assembly is
  diagonal-direct (`ext_of_diag_inner` per band — polarization never
  needed) → `BorelPVM.ext` (written) → **the `spectral_uniqueBW` sorry
  replaced, statement unchanged** → **`spectral_theoremB : ∃! E,
  RepresentsBW T hsa E`** packaged in the same motion. Probe of record:
  `BorelPVM.dirac 1 = spectralBorelPVMUnbounded idOp …` BY UNIQUENESS —
  the s774 counterexample story closes on its positive twin.

**Kernel closure of both: `{propext, Classical.choice, Quot.sound}`.**

**Pricing test, Stage 4 (pre-registered §6: (i) 1,000–1,600 / (ii)
550–900 / 1.5–2.5 sessions).** Actuals, counting the whole Stage-4 arc
s774–s781: statement repair + existence + R0–R5 ≈ 3,400 R-road LOC +
~560 (s774 statement layer) + ~215 (s775 §16) across 8 sessions — past
BOTH columns again (×2+ the (i) ceiling), the fourth consecutive stage to
do so, with the now-standard diagnosis: the priced argument was never the
cost; the naming layers (liberations, engine rooms, spelling lemmas)
were. Two pre-registered risk terms existed for this stage; the
resolvent-algebra→C₀ sub-risk half-fired (the layer WAS missing — s776,
the first surviving risk) and half-dissolved (SW never needed;
`ext_of_Icc` + Poisson replaced it). The statement-recheck protocol went
seven-for-seven across the stage and refuted/repaired/cheapened at every
single application. **Delegation record**: four fresh-context worktree
shifts, four PASSes, zero walls reaching the 3-attempt ladder, three
agent improvements over the orchestrator's own routes (R1 dead-lemma
drop, R2 hypothesis strengthening, R4 diagonal route) — route specs that
carry purposes license safe deviation.

**Remaining (Stage-5 endgame, small)**: the deletion-or-banner decision
for the four superseded private axioms/wrappers is **prop-2026-08-02-004**
(Mischa); audit §13 pins for the two new theorems landed s781; the
consumer road (Stone bridge, `cpt_preserves_mass_gap`) is the next
program after this bank closes.
