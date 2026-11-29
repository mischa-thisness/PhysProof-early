---
name: project_validation_physics_derivation_2026_06_19
description: 224-node validation-physics derivation program — roadmap + passes 1-25 DONE (…s700 MT QSL CLOSED; s702-703 Grover/CKM/Bousso; s704 13 locks; s705 pass 21 24 locks; s707 pass 22 12 locks; s708 pass 23 BH achievability + 6 exact-identity locks (queue declared EMPTY); s709 pass 24: the "empty" queue was a STALE LABEL — fresh 70-file recon fleet found 20 verified candidates; landed Mercury-perihelion 42.98"/century DERIVED + EHT/QHE exact-identity locks + CLONING-OPTIMALITY substrate; **s710 pass 25: landed 15/16 banked candidates in ONE session (read-only reconcile fleet corrected my OWN batch-1 m87 theorem-NAME + 3 sketches) — GW250114 1σ-area, Josephson SI-literal-encloses-derived (flip-tested), m87 estimate-bracket (renamed from _dynamics_window), BBN He-4 2σ + D 1σ-disjoint (arg-order fix), London, Kerr-diameter 2√27 honest-negation, Casimir tighten, Landauer instance-bound, HubbleShoes, Awareness A2-Ioc-companion (NOT bound-swap) + A3-taxonomy-ncard, GW170817 chirp-envelope (nlinarith), Moore-Read e/4 (+ s708 admission resolved), Nelson-Kosterlitz jump (band TIGHTENED to catch atom-vs-nucleus, flip-verified); ONLY de-sitter deferred (logb, pass 26)**) + reusable lessons: phase-drops-from-real-inner, HasDerivAt.norm_sq, RCLike.re-needs-rfl, ℝ/ℂ scalar-tower instance, frozen-leg-product-rule, entrywise-not-abstract for 4×4 matrix projectors (-Finset.sum_boole for trace), workflow-args-as-constant-not-global
metadata: 
  node_type: memory
  type: project
  originSessionId: 27e33518-f8e6-4ac0-a0a5-29e4655e84e5
---

**2026-06-19 (s674→s676)** — Multi-pass program: replace every `PhysProof/Validation/*.lean`
node's ASSERTED theoretical bound with a first-principles DERIVATION (a witness-depth
upgrade, docs/WITNESS-DEPTH.md). Plan + per-pass execution logs live in
`META/derive-all-validation-physics-roadmap-2026-06-18.md` (21-agent analysis: 224 nodes
→ S/M/L/XL/OPEN tiers, 6 keystone build-stacks K0-K6, the honestly-open set). ~54% reachable;
~21% genuinely open (SM free params + the mass gap = permanent typed sorrys, DO NOT close).

**Pass 1 landed (s674):** Myrheim-Meyer closed form (mmRatio + estimator-conflation fix); BCS
`Physics/CondensedMatter/BCSGapRatio.lean` (`2π·e^{-γ_E}∈[11/5,252/65]`, wired SuperconductorTest);
Tsirelson operator core lemma.

**Pass 2 landed (s675, commit f7de44cc2):** all 7 queued items — full Tsirelson `‖C‖≤2√2` SOS
(`TsirelsonBound.lean` `chsh_tsirelson_ceiling`), de Sitter entropy band (CyclicUniverseTest),
Higgs VEV from G_F (HiggsTest), Rydberg from α·m_e (FundamentalConstantsTest), Holevo log₂d
(InformationTheoryBenchmarksTest), structural no-cloning (QuantumCloningTest), su(3) dim=8 (Curvature).

**Pass 3 landed (s676, commit 0b41b76c2):** 3 M-tier upgrades — (1) GENUINE Josephson flux quantum
`Physics/CondensedMatter/JosephsonRelation.lean`: `condensate_singlevalued_iff` winding iff via
`Complex.exp_eq_one_iff` + CODATA `h/2e≈2.0678 fWb` band, wired JosephsonTest. (2) GENUINE MT/Lloyd QSL
`Physics/Quantum/MandelstamTammConstant.lean`: closed forms π/2 & 2/π in pi-bound bands + exact inverse
`(π/2)(2/π)=1`, wired QuantumSpeedLimitTest (MT/ML/Lloyd). (3) PARTIAL Weinberg: promoted example to
`weinbergAngle_running_MZ_band`, wired GUTTest. All axiom-clean, full build 8616 jobs.

**Pass 4 part 1 LANDED (s676, commit 02bbe7f6d):** `PhysProof/Physics/Quantum/Pauli.lean` — the SUBSTRATE.
σI/σX/σY/σZ as concrete `Matrix (Fin 2)(Fin 2)ℂ` `!![..]` literals + 23 theorems (involutions σi²=1,
cyclic σxσy=iσz/σyσz=iσx/σzσx=iσy, commutator [σx,σy]=2iσz, Clifford {σi,σj}=0, Hermiticity, tracelessness,
spin-½ Casimir σx²+σy²+σz²=3·1). Sorry-free, axiom-clean, full build 8617 jobs. Registered in PhysProof.lean
(swept by concurrent committer into 4a101ae6b). **Recipe:** `ext i j; fin_cases i <;> fin_cases j <;> simp [σ-defs]`
— Mathlib's `!![..]` fin_two lemmas (`mul_fin_two`/`one_fin_two`) + `add/sub/smul/mul_apply` are ALL default-simp,
so pass ONLY the defs (+`Complex.I_mul_I` for σy², `Complex.conj_I` for σy Hermiticity). Arch: did NOT import the
existing `pauliMatrix : Fin 4→Matrix` in `QFT/Axioms/PoincareGroup.lean` — would invert the dependency (Quantum/
is more foundational than QFT-axioms). **HONEST SCOPE: substrate only — the ⊢N-derived chip does NOT tick; F2
ceilings (Mermin 4/LHV 2, CHSH 2√2) stay asserted literals until part 2.**

**Pass 4 part 2 (NEXT, carry-forward):** the 2-/3-qubit tensor brick. Add `import Mathlib.LinearAlgebra.Matrix.Kronecker`
(`⊗ₖ`, `open scoped Kronecker`; NO `kronecker_fin_two` literal lemma — go entrywise over `Fin 2 × Fin 2`). CLEANEST
first win = Bell singlet as a −1 eigenvector: `(σZ ⊗ₖ σZ) *ᵥ singlet = -singlet` (perfect anticorrelation, no √2/inner-product
needed) → derives `BellTheorem.quantumCorrelation_singlet θ θ = -cos 0 = -1`, wire toward BellTest. THEN instantiate the
abstract `PhysProof.Tsirelson.chsh_tsirelson_ceiling` at concrete Pauli observables (needs CStarRing(Matrix) + Commute(A⊗1)(1⊗B)
+ involution lift), and/or `⟨GHZ|M̂|GHZ⟩=4` (8-dim, heaviest — Mermin operator X⊗Y⊗Y+Y⊗X⊗Y+Y⊗Y⊗X−X⊗X⊗X) → wire
`mermin_quantum_value_matches_derived`. Recon: MerminGHZTest/BellTest bounds are hardcoded `Measurement` literals; template = `derivedConstant ∈ band ∧ measurement.value ∈ band` (mirror `mandelstam_tamm_matches_derived`).

**Pass 4 part 2 + AC-Josephson LANDED (s686, 2026-06-22):** three asserted→derived wirings, all axiom-clean, full build 8620.
(1) **Mermin `M=4`** — `mermin_quantum_value_matches_derived` in MerminGHZTest.lean locks the benchmark literal `mermin_ghz_qm_ideal.value=4` to s686's `mermin_ghz_value` (M|GHZ⟩=4|GHZ⟩). (2) **Bell singlet** — added σZ basis actions + `singletState=|01⟩−|10⟩` + `ZZ_mulVec_singlet` ((σZ⊗σZ)|ψ⁻⟩=−|ψ⁻⟩) to MerminGHZ.lean; cross-ref trio in BellTest.lean wiring to `quantumCorrelation_singlet 0 0=−1` (FIRST operator-level singlet in repo; BellTheorem had only −cos formula). (3) **AC Josephson** — `josephsonPhase`+`josephsonPhase_hasDerivAt`+`josephson_ac_voltage` (V=(ℏ/2e)dφ/dt) in JosephsonRelation.lean Part A′; wired via `shapiro_step_matches_ac_relation` (the DC+AC pair completed, twin of s676's flux quantum).
**Reusable LESSONS:** (a) **eigenvalue-uniqueness via a single nonzero component** — `congrFun (eigeneq) idx` at an index where the state=1 collapses `c•v=λ•v` → `c=λ` with NO `NoZeroSMulDivisors (ι→ℂ)` instance needed (robust idiom). (b) **empirical falsifiability test** — flip the literal (`value:=4→3`), rebuild, confirm it FAILS; proves the lock is load-bearing not decorative (cheap, do it). (c) **three provenance strengths** — wire to a MEASURED literal (Mermin 4, strongest), a THEORETICAL formula value (Bell `quantumCorrelation_singlet 0 0`, consistency cross-check), or a relation's STRUCTURE (Josephson dφ/dt, number stays a band literal); docstring MUST name which. (d) the s686 `kron_mulVec_vKron` brick is factor-count-general → reused at 3-qubit (GHZ) AND 2-qubit (singlet), identical `simp only[..σ-actions,smul_vKron..]; module` shape. (e) recon-workflow (4 read-only agents: 3 candidate-scouts + 1 fail-closed honesty audit) ranked targets + confirmed GENUINE — all built first try.

**Pass 6 LANDED (s687, 2026-06-22):** superdense coding `2 bits/qubit` asserted→derived — the 4th F2 node, same s686 substrate (singletState IS one of the 4 Bell states). In MerminGHZ.lean: Bell basis (bellPhiPlus/PsiPlus/PhiMinus) + 4 corrections `sdc_correction_{I,X,Y,Z}` ({I,X,Y,Z}⊗1 |Φ+⟩ → 4 Bell states, drop-in mulVec+module) + `bell_basis_pairwise_orthogonal` (6 Hermitian inner products =0). In SuperDenseCodingTest.lean: `log2_four_eq_two` + `sdc_quantum_max_matches_derived` (value=2 = log₂4, the 4 backed by orthogonality; falsifiability confirmed value:=3 breaks build). Axiom-clean, full build 8620. **NEW reusable LESSON: Hermitian orthogonality on concrete small vectors = `(star u) ⬝ᵥ v = 0` closed by ONE `simp [.., dotProduct, Fintype.sum_prod_type, Fin.sum_univ_two]`** (real-entry ⟹ conj=id ⟹ finite sum computes; no EuclideanSpace/inner-product instance). Capacity-from-states bridge: `value = log₂(N distinguishable)` with N = #orthogonal states (operator content) — honest, non-vacuous when CONJOINED with the orthogonality (value=log₂4 alone is just 2=2). `Real.logb` is in `Mathlib.Analysis.SpecialFunctions.Log.Base` (NOT a `Logb` module); `logb b (b^n)=n` via `Real.log_pow`+`div_self`. {I,X,Y,Z} corrections cleaner than {I,X,Z,XZ} (no σX·σZ matrix product). F2 cluster now substantially derived; CHSH 2√2 the lone asserted holdout (scoped C*-matrix-norm, multi-session). Difficulty signal now USELESS on this substrate (all built first try) → target via roadmap/recon not ranker.

**Pass 7 LANDED (s688, 2026-06-22):** asymptotic freedom — DIVERSIFIED off the Pauli substrate to the YM pillar. `asymptotic_freedom_matches_derived` in AsymptoticFreedomTest.lean conjoins the measured 3-scale α_s decrease (`asymptotic_freedom_full`) with PROVED `0 < Constructive.betaCoefficient_SUN 3` (=11·3/(48π²), RenormalizationGroup.lean) — experimental fingerprint ↦ negative β-function. Pure constructor term `⟨asymptotic_freedom_full, betaCoefficient_SUN_pos 3 (by norm_num)⟩`. Axiom-clean. **LESSON: importing a sorry-bearing file (RG has `uv_stability` sorry) into a clean theorem is SAFE — but VERIFY via `#print axioms` (the sorry warning propagates to build output, looks alarming, but doesn't touch your decl). Also: a `*_matches_derived` can be a pure `⟨_,_⟩` when both sides are already theorems.** Found+fixed a docstring overclaim: `asymptotic_freedom_long_chain_*` claims "β₀(SU(3))<0" but body never refs betaCoefficient_SUN (narrative-audit class). **VEIN STATUS: clean single-session wins now LARGELY HARVESTED (F2 quantum-info, CM Josephson, YM running); remaining = MULTI-SESSION builds (CHSH 2√2 scoped C*-norm, MT-from-Robertson Ehrenfest+fidelity ODE, Casimir π²/240 ζ-reg L-tier). Next honest step = a build, not another wiring.**

**Pass 8 LANDED (s691, 2026-06-23) — the CHSH `2√2` holdout falls in ONE session:** the F2 ceiling that was carried for 10 sessions as "scoped C*-matrix-norm, MULTI-SESSION, do not one-shot" was already ~80% built — the "multi-session" estimate went STALE when pass-4 (s676) built `PauliCHSH.lean` (observables A0=σZ⊗I,A1=σX⊗I,B0=I⊗σZ,B1=I⊗σX + involutions `A0_sq..B1_sq` + 4 cross-commutes + Landau SOS `C²=4+4(σY⊗σY)`). Only the C*-NORM was missing. Added in PauliCHSH.lean: **`open scoped Matrix.Norms.L2Operator`** (Mathlib's L2-operator-norm C*-structure on `Matrix n n ℂ` — `Matrix.instL2OpNormedRing`+`instCStarRing`; the ONLY norm under which `‖C‖`=operator norm), 4× `A0/A1/B0/B1_isSelfAdjoint` (via `Matrix.conjTranspose_kronecker`+Pauli `σZ/σX_isHermitian`+`conjTranspose_one`+`Matrix.isHermitian_iff_isSelfAdjoint`/`.isSelfAdjoint`), `chshOp` def, and **`chsh_pauli_ceiling : ‖chshOp‖ ≤ 2*Real.sqrt 2`** = ONE-LINE instantiation of the abstract `Tsirelson.chsh_tsirelson_ceiling` (s675). Wired in BellTest.lean: `chsh_tsirelson_matches_derived` (`‖chshOp‖≤2√2 ∧ hensen2015.consistentWith [0,2√2]`, the part-5 cross-ref). Axiom-clean (`#print axioms`=propext/Choice/Quot.sound), full build 8620. **KEY PATTERN = scope-the-norm-onto-the-existing-type (NOT transport-through-StarAlgEquiv):** `open scoped Matrix.Norms.L2Operator` puts the C*-norm on the SAME `Op2:=Matrix (Fin 2×Fin 2) ℂ` the substrate already used → existing facts reuse VERBATIM, no `toEuclideanCLM`/`ofMatrixStarAlgEquiv`. L2Op instances fire on any `[Fintype n][DecidableEq n]`; `Nontrivial Op2` via `Matrix.nonempty`. `ᴴ` needs `open scoped Matrix`. **GOTCHA: the simple un-rotated {Z,X}/{Z,X} operator ALREADY saturates 2√2** (C²={0,8} eigenvalues) — no need for Bob's 45° `(σZ±σX)/√2` irrational matrices; ceiling theorem gives ≤ cleanly. **HONEST SCOPE: upper bound only (‖C‖≤2√2); saturation ‖C‖=2√2 needs the +8 eigenvector, NOT claimed.** F2 now fully harvested at ceiling level. **NEXT: same scope-the-norm pattern for `Mermin ‖M‖≤4` (recon: is the abstract Mermin ceiling built or only the M|GHZ⟩=4 eigenvalue?); RE-PRICE MT-from-Robertson + Casimir π²/240 — a "multi-session" label can be stale (s676 built CHSH's substrate silently).**

**Pass 9 LANDED (s692, 2026-06-23) — Mermin `‖M‖=4` EXACT (stronger than CHSH) + MT/Casimir re-priced:**
The s691 "sibling holdout" `Mermin ‖M‖≤4` recon answer: the abstract Mermin ceiling is NOT built
(no `mermin_*` analogue of `chsh_tsirelson_ceiling`) — and doesn't need to be. Unlike CHSH (SOS beats
the trivial 4-bound down to 2√2), the Mermin quantum ceiling IS 4 = the triangle bound on four norm-1
self-adjoint involutions. In `MerminGHZ.lean`: `open scoped Matrix.Norms.L2Operator` + 4
`XYY/YXY/YYX/XXX_isHermitian` (TWO `conjTranspose_kronecker` rewrites each — `⊗ₖ` is left-assoc) +
`norm_merminOp_le_four` (triangle + `Tsirelson.norm_selfAdjoint_involution_le_one`) +
`four_le_norm_merminOp` (SATURATION) + `norm_merminOp_eq_four`. Wired `mermin_ceiling_matches_derived`
into MerminGHZTest (`‖M‖ = mermin_ghz_qm_ideal.value`). Axiom-clean, full build 8620, falsifiability
confirmed (4→3 breaks lock at line 386).
**WHY STRONGER THAN CHSH:** CHSH landed only `‖C‖≤2√2` (saturation open — `+8` eigenvector of C² unbuilt);
Mermin reaches `‖M‖=4` EXACTLY because the maximal eigenvector (GHZ state) was ALREADY built s686
(`mermin_ghz_value`). A theorem built for the *value* derivation paid a second dividend as the *saturation*
witness. **REUSABLE SATURATION PATTERN: operator-norm LOWER bound `λ≤‖A‖` from an eigenpair `A*ᵥv=λ•v`,
`v≠0` = `Matrix.l2_opNorm_mulVec` (at `WithLp.toLp 2 v`) + `norm_smul` + `Complex.norm_ofNat` +
`le_of_mul_le_mul_right`.** GOTCHA: `EuclideanSpace ℂ ι` is a `WithLp` **STRUCTURE** (not a type synonym)
in this Mathlib → feed `WithLp.toLp 2 v` explicitly; the lemma wraps LHS in `(EuclideanSpace.equiv _ _).symm`
(NOT `WithLp.equiv` — `rw [WithLp.equiv_symm_apply]` MISSES); normalize with
`simp only [mermin_ghz_value, map_smul, norm_smul, Complex.norm_ofNat, PiLp.coe_symm_continuousLinearEquiv]`.
Also: `IsHermitian` proof `show Aᴴ=A` trips `linter.style.show` → use `change`.
**RE-PRICING (s691 carry-forward — grep-before-trust): both remaining "multi-session" labels CONFIRMED
multi-session, NOT stale (unlike CHSH's was).** (a) **MT-from-Robertson τ·ΔE≥πℏ/2**: Robertson root built
(`HilbertSpaceQM.uncertainty_principle` sorry-free) + π/2 constant derived (pass-3), but needs general
Ehrenfest with NONZERO RHS (in-repo `ehrenfest` is degenerate, forces [A,H]=0) + survival-prob cos bound +
arcsin integration; one dep (Stone group law) itself in-progress. Asserted node = `margolus_levitin_action_lower_bound_axiom`
(MathLibDebt.lean) — KEEP. First brick = general bounded-op Ehrenfest lemma. (b) **Casimir π²/240**: Mathlib
has `ζ(-3)=-1/120` (`riemannZeta_neg_nat_eq_bernoulli`) + `ζ(4)=π⁴/90`, but the mode-sum→vacuum-energy→
`-dE/dd` physics bridge (`CasimirModeSum.lean`) is unbuilt. RE-LABEL: the ζ-seed is now an **S-tier Mathlib
wire** (F13 L-tier label stale on THAT piece), full coefficient stays multi-session. Asserted 240 lives only
in `casimir_force_lamoreaux` docstring (Measurement defs are force RATIOS vs [0.9,1.1]). First theorem =
`casimir_regularized_sum : riemannZeta (-3) = -1/120` (1-session seed, NOT the force coefficient).
F2 now fully harvested at ceiling level (CHSH ≤, Mermin =); next honest steps are genuine BUILDS not wirings.

**Pass 10 LANDED (s693, 2026-06-23) — Mermin LHV ceiling `M≤2` → the Mermin node is FULLY derived:**
the LAST asserted literal in MerminGHZTest (`mermin_ghz_lhv_ceiling.value=2`) is now backed. In MerminGHZ.lean:
`mermin_lhv_le_two` + `mermin_lhv_neg_two_le` + `mermin_lhv_attains_two` — for any deterministic local ±1
assignment, `x₁y₂y₃+y₁x₂y₃+y₁y₂x₃−x₁x₂x₃ ∈ {−2,2}` hence ≤2, attained by all-+1. Proof = SIX-fold
`rcases h with h|h <;> ... <;> subst_vars <;> norm_num` over `{±1}⁶` (64 vertices, each norm_num). Wired
`mermin_lhv_ceiling_matches_derived` (test): the literal 2 both bounds all assignments AND is attained =
the sharp local-realistic max. Axiom-clean, full build 8620, falsifiability confirmed (2→3 breaks lock).
**KEY CONTRAST (now both Mermin ceilings derived by DISJOINT tools):** quantum ‖M‖=4 needs C*-operator-norm
ANALYSIS (s692); classical M≤2 is FINITE COMBINATORICS (64-case bash). **LESSON: reached for the heavy tool
first AGAIN** — nearly built a measure-theoretic 3-party LHV model (mirroring BellTheorem.chsh_inequality)
before realizing the deterministic ±1 POINTWISE bound IS the standard Mermin argument (Fine's thm 1982),
4 lines. **HONEST SCOPE: deterministic ±1 case (named in-module)** — the bounded `|·|≤1` version gives the
same ceiling by multilinearity but naive Cauchy-Schwarz on the factored form gives a LOOSE 2√2; the tight 2
needs a vertex/convexity reduction NOT built. Pattern: **multilinear-on-{±1}ⁿ extremum where every vertex
∈ known set ⟹ `rcases<;>subst_vars<;>norm_num`**, no convexity argument needed. `BellTheorem.chsh_pointwise`
is the in-repo template for the integrand-level bound. **STOPPING-RULE QUESTION (hb 399): "node complete" is
a property I assigned, not one the benchmark demanded** — F2 ceiling-level wins now genuinely exhausted; next
= multi-session builds (Ehrenfest brick, Casimir ζ-seed).

**Pass 11 LANDED (s694, 2026-06-23) — CHSH `‖C‖=2√2` EXACT → the F2 ceiling cluster is COMPLETE on BOTH nodes:**
the saturation s691/s692 left open (the `+8` eigenvector of C²) is now built. In `PauliCHSH.lean`:
`chshMaxVec` (= `fun p => if p.1=p.2 then 0 else 1`, the off-diagonal Bell state |01⟩+|10⟩, INTEGER entries) +
`chshMaxVec_ne_zero` + `σYσY_mulVec_chshMaxVec` ((σY⊗σY)|Ψ⁺⟩=|Ψ⁺⟩, +1 eigenvector via `fin_cases i<;>fin_cases j<;>simp`) +
`chshSq_mulVec_chshMaxVec` (C²|Ψ⁺⟩=8|Ψ⁺⟩) + `chsh_pauli_saturation` (2√2≤‖C‖) + `chsh_pauli_norm` (=). Axiom-clean, full build 8620.
**KEY PATTERN = SQUARE-TO-RATIONALIZE: when a self-adjoint operator's maximal eigenvalue is IRRATIONAL (2√2),
prove the norm lower bound through A² (rational eigenvalue 8, integer-entry eigenvector) and recover ‖A‖ via
`k ≤ ‖A²‖ ≤ ‖A‖²`.** The extra step is submultiplicativity `Matrix.l2_opNorm_mul` (ships in the L2 scope, sharper
than generic `norm_mul_le`); payoff = ZERO √2 in any vector (a direct C-eigenvector would carry √2 entries). The
norm-attaining state is literally a Bell pair (|Ψ⁺⟩), generalizing the GHZ-state role Mermin played. Reused the
s692 saturation pattern VERBATIM (`l2_opNorm_mulVec (WithLp.toLp 2 v)` + `simp [..,PiLp.coe_symm_continuousLinearEquiv]`
+ `le_of_mul_le_mul_right`), only operator (C²) + eigenvalue (8) changed. **GOTCHA — numeral matrix mulVec:
`(4:Op2) *ᵥ v = 4•v` has no single obvious lemma; convert `(4:Op2)=(4:ℂ)•(1:Op2)` via
`rw [← Algebra.algebraMap_eq_smul_one, map_ofNat]` then `Matrix.smul_mulVec`+`Matrix.one_mulVec`.** End the eigen-eq
with `← add_smul; norm_num` to keep `8` DERIVED from `4+4` not asserted (honesty-critic flagged this as load-bearing).
**VERIFICATION (ultracode): ran 3 read-only adversarial critics (honesty/physics/xref) on the GREEN proof — all clean;
physics critic re-derived the chain in numpy (‖C‖=2.8284…, C²=4I+4σY⊗σY, C²v=[0,8,8,0]) + confirmed the SYMMETRIC
combo gives +1 (antisymmetric singlet → −1, a wrong-sign trap the kernel can't catch since it'd typecheck vs a
different true statement).** Hb 401 hypothesis: verifying-the-already-green earns its cost iff residual risk lives
in claims/xrefs not math; falsifier = 10 verifications w/ no major finding. **F2 ceiling level now GENUINELY
exhausted (both nodes exact); next = the multi-session BUILDS (Ehrenfest brick, Casimir ζ-seed) — do NOT one-shot.**

**Pass 13 LANDED (s696, 2026-06-26) — the general bounded-operator Ehrenfest brick (first brick toward MT-from-Robertson, NOT the node):**
committed to the multi-session build per s692/s695 carry-forward. Four axiom-clean theorems in `Physics/Quantum/HilbertSpaceQM.lean`
(full build 8620, `#print axioms`=propext/Choice/Quot.sound): `timeEvolution_hasDerivAt` (propagator Schrödinger eq `dU/dt=-i·U·H`),
`timeEvolution_hasDerivAt_apply` (`d/dt(U(t)ψ)=-iH(Uψ)`), **`ehrenfest_general`** (`d/dt⟪ψ(t),Aψ(t)⟫ = i⟪ψ(t),[H,A]ψ(t)⟫`, NONZERO
commutator RHS, no assumption on [A,H]), `ehrenfest_general_expectation` (real `expectationValue` form via reCLM). The old `ehrenfest`
is genuinely DEGENERATE: its hyp `IsSelfAdjoint [A,H]` provably forces [A,H]=0 (skew∧self-adj⟹0 via the file's `eq_zero_of_selfAdj_and_skewAdj`),
so it only stated `d⟨A⟩/dt=0`. **HONEST SCOPE: first brick NOT the node — does NOT tick the ⊢N-derived chip; the QSL node bound stays the
asserted axiom `margolus_levitin_action_lower_bound_axiom` (MathLibDebt.lean), KEEP IT.** The MT inequality `τ·ΔE≥πℏ/2` still needs (i)
a survival-probability cos-lower-bound + (ii) arcsin integration — the NEXT bricks. RE-PRICE: MT's Ehrenfest-half is now DONE (s692 said
"general Ehrenfest + fidelity ODE"; remaining = survival-prob/arcsin chain).
**THE REAL BLOCKER WAS INSTANCES, NOT CALCULUS (load-bearing carry-forward):** the calculus (`HasDerivAt.inner`, `hasDerivAt_exp_smul_const`,
`clm_apply`) was routine. The genuine obstruction: an abstract `[InnerProductSpace ℂ H]` carries `NormedSpace ℝ H` GLOBALLY
(`NormedSpace.complexToReal`, priority 900) **but NOT** `IsScalarTower ℝ ℂ H` — so `restrictScalars ℝ` of a ℂ-linear operator (needed to
feed `HasDerivAt.clm_apply`, which requires the operator over the DERIVATIVE field ℝ, not ℂ) fails to synthesize. **FIX: hand-supply
`private instance : IsScalarTower ℝ ℂ H := IsScalarTower.of_algebraMap_smul fun _ _ => rfl`** (and the same for `H →L[ℂ] H`); true by
construction (`r•_ℝ x = (algebraMap ℝ ℂ r)•_ℂ x`), mirrors the file's pre-existing hand-added `NormedAlgebra ℚ (H→L[ℂ]H)`. **Instances must
be declared BEFORE the theorem using them** (ordering error cost a rebuild). **REUSABLE HELPER: apply a ℂ-CLM `L` to a real-curve `g` via
`(hasDerivAt_const t (L.restrictScalars ℝ)).clm_apply hg` then `simpa`** (restrictScalars makes it ℝ-linear so clm_apply accepts it).
**GOTCHA: `HasDerivAt.scomp`/`scomp_of_eq`/`HasFDerivAt.comp_hasDerivAt` MIS-PLACE the receiver under higher-order point unification
(`(h x)` / `(f x)` patterns)** — the elaborator shoves your HasDerivAt into a Type slot. SIDESTEP: reparametrise `exp((-i·t)•H)=exp(t•((-i)•H))`
(real scalar t) and use `hasDerivAt_exp_smul_const ((-i)•H) t` over ℝ DIRECTLY — no scomp. Needs `IsScalarTower ℝ ℂ (H→L[ℂ]H)` for the
`smul_assoc`+`Complex.real_smul` reparametrisation. `Complex.real_smul {x:ℝ}{z:ℂ}:x•z=↑x*z` (implicit args). The Casimir ζ-seed
(`riemannZeta(-3)=+1/120`; sign RECONFIRMED — pass-9's `-1/120` was wrong, `riemannZeta_neg_nat_eq_bernoulli'`+`bernoulli'_four` give +1/120)
stays the alternative 1-session substrate brick (backs NO node, deferred).

**Pass 14 LANDED (s697, 2026-06-26) — the survival-amplitude bricks (MT second-half SUBSTRATE, not the node):**
continued the committed MT build. Six axiom-clean theorems in `Physics/Quantum/HilbertSpaceQM.lean`
(full build 8620, `#print axioms`=propext/Choice/Quot.sound for all): `survivalAmplitude` (def
`A(t)=⟪ψ,U(t)ψ⟫`) + `survivalAmplitude_zero` (A(0)=1) + **`survivalAmplitude_hasDerivAt`**
(evolution law `A'(t)=-i⟪ψ,HU(t)ψ⟫`, the derivative MT integrates) + `survivalAmplitude_hasDerivAt_zero`
(A'(0)=-i⟨H⟩) + `timeEvolution_inner_map`/`timeEvolution_isometry` (U(t) unitary/isometry on arbitrary
vectors) + **`timeEvolution_speed`** (`‖d/dt(U(t)x)‖=‖Hx‖=√⟨H²⟩` for arbitrary x — the constant
evolution speed). **HONEST SCOPE: bricks NOT node** — does NOT tick the ⊢N chip; QSL bound stays
asserted axiom `margolus_levitin_action_lower_bound_axiom`. After s696+s697, **3 of 4 conceptual
pieces of MT-from-Robertson are in-repo** (Robertson root `uncertainty_principle`, `ehrenfest_general`,
survival-amplitude+speed substrate); remaining = (iii) cos² survival bound `|A(t)|²≥cos²(ΔE·t)` for
ΔE·t≤π/2 + (iv) arcsin integration. Two routes now have substrate (geometric via `timeEvolution_speed`
→ Fubini-Study angle; analytic via spectral-measure characteristic function + Bhattacharyya). STILL
multi-session, do not one-shot.
**REUSABLE PATTERNS:** (a) **frozen-leg product rule** — `(hasDerivAt_const t c).inner ℂ hg` then
`simpa only [inner_smul_right, inner_zero_left, add_zero]`: the const-leg derivative `⟪0,·⟫` drops
for free in the conjugate-linear first slot, so differentiating `t↦⟪c,g(t)⟫` is a one-liner. (b)
**reality coercion** `⟪ψ,Hψ⟫=(⟨H⟩:ℂ)` via `Complex.ext` (`.re` by `simp [expectationValue]`, `.im`
by `simp [expectationValue_real]`). (c) **velocity-as-named-vector** — state the speed identity on
the LITERAL velocity `(-i)•H(U(t)x)` that `timeEvolution_hasDerivAt_apply` produces, not abstract
`‖A'(t)‖` (ties the geometric fact to the derivative theorem, no re-derivation). **CARRIER-COST
MIGRATION (hb 403, opposite direction):** s696 spent its whole session on the missing `IsScalarTower
ℝ ℂ H` instance; s697 spent NONE on instances (priced last session) and all on the math — once a
carrier is priced, the next brick on it is cheap. **VERIFY (ultracode hb 401):** 3 perspective-diverse
critics (physics re-derive/sign-trap, honesty/scope, lean-statement) → 2 clean + 1 minor, 0 blocking.
Physics critic confirmed the `-i` sign correct (HasDerivAt pins the derivative uniquely → green build
can't hide wrong sign). Honesty critic caught 3 narrative fixes (ALL applied): stale cross-ref,
`timeEvolution_speed` "Anandan-Aharonov" mis-label (un-shifted `‖Hx‖`=√⟨H²⟩ ≠ projective ΔE — renamed +
generalized ψ→x), and the now-STALE `MandelstamTammConstant` docstring ("needs general Ehrenfest bridge"
→ now `ehrenfest_general`, UPDATED). hb 401 falsifier: verify earned cost on the NARRATIVE axis
(cross-module staleness), not the proof axis — consistent.

**Pass 15 LANDED (s698, 2026-06-26) — projective ΔE speed + survival-probability object + cos² CLOSING reduction → the MT cos² bound is now FENCED on both ends:**
NINE axiom-clean decls in `Physics/Quantum/HilbertSpaceQM.lean` (full build clean, `#print axioms`=propext/Choice/Quot.sound).
Main pass (6): **`timeEvolution_projective_speed`** (`‖(H−⟨H⟩)U(t)ψ‖ = stdDev = ΔE`, the Anandan–Aharonov constant *projective*/Fubini–Study speed — s697's `timeEvolution_speed` was the *phase-inclusive* √⟨H²⟩; this is the same identity on the mean-shifted H. Proof = 3 rewrites: `map_sub,map_smul,hcomm` (mean-shift commutes with the propagator) + `timeEvolution_isometry` + `stdDev_eq_norm_shifted`) + the survival-probability object `survivalProbability:=‖A(t)‖²` + `survivalAmplitude_norm_le_one` (|A|≤1, Cauchy–Schwarz+isometry) + `survivalProbability_{zero,nonneg,le_one}` (P∈[0,1], the band MT's floor lives in).
Recon-surfaced (3): **`cosSq_le_of_arccos_le`** (`arccos r≤θ≤π/2 → cos²θ≤r²`, pure ℝ — the **ROUTE-AGNOSTIC closing reduction**: once a future session lands `arccos‖A(t)‖≤ΔE·t`, the cos² bound is ONE instantiation away `r:=‖A‖,θ:=ΔE·t`; `Real.cos_le_cos_of_nonneg_of_le_pi`+`Real.cos_arccos`+`Real.cos_nonneg_of_mem_Icc`+nlinarith) + `survivalAmplitude_orthogonal_norm` (`‖U(t)ψ−A(t)·ψ‖²=1−|A|²`, the √(1−|A|²) factor; `@norm_sub_sq ℂ`+`RCLike.mul_conj`) + `shifted_velocity_orthogonal` (`⟪(H−⟨H⟩)ψ,ψ⟫=0`, makes Cauchy–Schwarz give projective ΔE not √⟨H²⟩).
**HONEST SCOPE: bricks NOT node** — QSL bound stays asserted axiom `margolus_levitin_action_lower_bound_axiom`, KEEP. The cos² bound is now fenced on BOTH ends (substrate + closing reduction); the OPEN middle is purely analytic: (a) modulus differentiability of A(t) on the first lobe (`‖·‖` non-diff at A=0), (b) the rate inequality `|d‖A‖/dt|≤ΔE·√(1−‖A‖²)` (support now fully in-repo via projective-speed + the 2 orthogonal lemmas), (c) arccos/Gronwall (`image_le_of_liminf_slope_right_le_deriv_boundary` needs no diff at the degenerate endpoints) → feeds `cosSq_le_of_arccos_le`. Multi-session; do NOT one-shot.
**GOTCHA (banked): `norm_sub_sq` emits `RCLike.re`, not `Complex.re` — a separate `(inner..).re` hcross hyp won't `rw` (defeq, not syntactic). State hcross with `RCLike.re` head; finish `RCLike.re ((↑r)^2)=r^2` with `norm_cast` (NOT `simp [Complex.ofReal_re]`/`push_cast;simp` — both leave it; the cast is the RCLike/algebraMap one, so `Complex.ofReal_pow` misses).** `RCLike.mul_conj : z*conj z = ↑(‖z‖^2)`.
**RECON-as-completeness-critic (ultracode hb 401):** a 4-agent read-only Workflow (2 route scouts + next-brick hunt + adversarial-verify) + synthesis. Adversarial agent re-derived projective_speed from scratch (FS speed²=‖ψ̇‖²−|⟪ψ|ψ̇⟫|²=ΔE²; orthogonal velocity component = −i(H−⟨H⟩)U(t)ψ) → PASS, no overclaim, docstring accurate. The synthesis (not the main plan) is what surfaced `cosSq_le_of_arccos_le` + the 2 orthogonal substrate bricks AND caught a missing `survivalProbability_nonneg` — hb 401's verify pass earned its cost on COMPLETENESS this time (found 4 missing/extra bricks), not just correctness. Route (b) char-fun/Bhattacharyya DOMINATED+BLOCKED (needs the private spectralPVM_exists_axiom + open stepApprox_convergence; reduces to the SAME differential inequality as route a — no shortcut). Single hardest open step = the rate inequality through the |A|∈{0,1} non-differentiability.

**Pass 16 LANDED (s699, 2026-06-26) — the Mandelstam–Tamm RATE INEQUALITY (the analytic heart, hb405 hypothesis CONFIRMED):**
held to hb405's falsifier (substrate complete ⇒ next move is ANALYTIC, not another algebraic brick) and landed it. Two axiom-clean theorems in `Physics/Quantum/HilbertSpaceQM.lean` (full build 8620):
**`survivalProbability_hasDerivAt`** (`HasDerivAt P (2·⟪A(t),A'(t)⟫_ℝ) t` via `HasDerivAt.norm_sq` ∘ `survivalAmplitude_hasDerivAt`, since `P=‖A·‖²` — one line) + **`survivalProbability_deriv_abs_le`** (`|2⟪A,A'⟫_ℝ| ≤ 2·ΔE·√(P(1−P))`, the differential inequality the QSL integrates).
**THE KEY INSIGHT (reusable): the mean energy ⟨H⟩ is a pure phase, and a pure phase has no real part.** `dP/dt = 2·Re(A'·conj A)`; split `H=(H−⟨H⟩)+⟨H⟩`; the `⟨H⟩` term is `-i⟨H⟩|A|²` (purely imaginary) so it DROPS from the real inner product. That is exactly why the QSL carries `ΔE` (spread) not `√⟨H²⟩` (magnitude). The fluctuation `⟪ψ,(H−⟨H⟩)U(t)ψ⟫=⟪(H−⟨H⟩)ψ,U(t)ψ⟫` collapses onto the orthogonal remainder (`shifted_velocity_orthogonal` s698 ⇒ only the ⟂-ψ part survives), Cauchy–Schwarz gives `‖(H−⟨H⟩)ψ‖·‖U(t)ψ−A·ψ‖=ΔE·√(1−P)` (`stdDev_eq_norm_shifted`×`survivalAmplitude_orthogonal_norm` s698), times `|A|=√P`.
**RECALIBRATION:** s698 priced the cos² interior as one undifferentiated multi-session block — too coarse. It splits into a TRACTABLE rate inequality (smooth: work with `P=‖A‖²`, NOT `‖A‖` which is non-diff at 0) + a HARD Gronwall integration (where `arccos`/`√·` go non-diff at `P=1`/`t=0`). Took the smooth half this session.
**GOTCHAS banked:** (a) `HasDerivAt.norm_sq {f:ℝ→F}(hf):HasDerivAt (‖f·‖^2) (2*⟪f x,f'⟫_ℝ) x` — sees `ℂ` as a REAL inner space, the form whose phase-term vanishes. (b) `real_inner_eq_re_inner ℂ` emits `RCLike.re`; downstream lemmas use `Complex.re` (`z.re`) — defeq but `rw` won't bridge ⇒ end the bridge `have` with `; rfl`. `RCLike.inner_apply : ⟪x,y⟫=y*conj x`. `abs_re_le_norm`/`Complex.abs_re_le_norm : |z.re|≤‖z‖`. `Complex.mul_conj : z*conj z=↑(normSq z)`. (c) private `stdDev_eq_norm_shifted` is in-file ONLY → the assembly was validated IN-FILE (probe in a separate file can't see it). (d) `mul_le_mul (h₁:a≤b)(h₂:c≤d)(hc:0≤c)(hb:0≤b):a*c≤b*d`; for the `0≤b` side-goal with opaque `stdDev`, `rw [← hsnorm, ← hrnorm]; positivity` (turns it into `0≤‖s‖*‖r‖`).
**hb405 RESOLVED: confirmed, falsifier did NOT trigger** (closed the analytic rate inequality, not algebraic substrate; resisted padding with a `fubiniStudyAngle` brick). hb406 new hypothesis: `arccos√P≤ΔE·t` is the LAST genuinely-hard lemma, difficulty concentrated at the single point `t=0` (`P=1`), `image_le_of_liminf_slope_right_le_deriv_boundary` (no diff needed there) the right tool; falsifier = a SECOND independent hard obstruction beyond `t=0`.
**REMAINING (multi-session, do NOT one-shot):** Gronwall integrate the rate to `arccos√P(t)≤ΔE·t`, then `cosSq_le_of_arccos_le` (s698) ⇒ `P(t)≥cos²(ΔE·t)`, then `Real.arcsin_one=π/2` ⇒ `τ·ΔE≥π/2` (node ticks, `margolus_levitin_action_lower_bound_axiom` retires). MT node is now ONE lemma from a derived bound.

**Pass 17 LANDED (s700, 2026-06-27) — the Mandelstam–Tamm QUANTUM SPEED LIMIT τ·ΔE≥π/2, sorry-free + axiom-clean — the MT-from-Robertson arc (s692→s700) CLOSES:**
the Gronwall/arccos integration that was "multi-session, do not one-shot" across 5 sessions fell in ONE focused ultracode pass. EIGHT axiom-clean decls in `Physics/Quantum/HilbertSpaceQM.lean` (full build 8620, `#print axioms`=propext/Choice/Quot.sound on all): `stdDev_nonneg`, `survivalProbability_continuous`, **`survivalAngle_hasDerivAt_lobe`** (interior: 0<P<1 ⟹ HasDerivAt arccos√P with |θ'|≤ΔE), **`sqrt_one_sub_survivalProbability_le`** (THE analytic core = local nonlinear Gronwall √(1−P z)≤ΔE(z−x) at a revival P(x)=1), **`survivalAngle_right_slope_le_at_one`** (P=1 right-Dini-slope ≤ ΔE), **`arccos_survivalProbability_le`** (the geodesic bound arccos√P(t)≤ΔE·t via the fencing theorem), **`survivalProbability_ge_cosSq`** (P(t)≥cos²(ΔE·t)), **`orthogonalization_time_bound`** (P(τ)=0 ⟹ π/2≤ΔE·τ = THE QSL). Plus validation wiring `mandelstam_tamm_inequality_derived` in QuantumSpeedLimitTest.lean (node's MT coefficient π/2 now backed by a DERIVED operator inequality, not just an in-band constant).
**HONESTY CORRECTION (load-bearing): the carry-forward's "node ticks, margolus_levitin_action_lower_bound_axiom retires" was WRONG.** Adversarial recon read the actual axiom: it is the Margolus–Levitin MEAN-energy bound (⟨E⟩·τ≥πℏ/2), dimensionful (J·s), `OrthogonalizingEvolution` carries 2 bare positive reals with NO evolution witness. The survival route proves the Mandelstam–Tamm VARIANCE bound (ΔE·τ≥π/2). INDEPENDENT inequalities, different proofs ⟹ axiom does NOT retire; left untouched, distinction documented in-module. DO NOT claim the ML axiom is dischargeable from the MT route.
**KEY PROOF MOVES (reusable):** (a) **barrier-function choice is everything** — `arccos√P` vs `B(t)=ΔE·t` is the ONLY function whose everywhere liminf-slope bound is TRUE not contact-true, because B'≡ΔE constant; `−√P`/`−cos` and `1−P`/`sin²` need contact-only ⟹ strict `lt`-fencing ⟹ fails at the tangent start t=0 (f'=B'=0). (b) **`image_le_of_liminf_slope_right_le_deriv_boundary`** (MeanValue.lean:137) is the right tool — needs ZERO differentiability of f, only ContinuousOn + value condition f(a)≤B(a) + everywhere liminf-slope; degenerate endpoint handled by the VALUE hyp not a derivative. (c) **`θ≤tan θ` (`Real.le_tan`) + `tan(arccos√P)=√(1−P)/√P` (`Real.tan_arccos`) dissolves the arccos pole** without the sharp `θ·cosδ≤sinθ` monotonicity lemma Mathlib LACKS; global Jordan `θ≤(π/2)sinθ` is TOO LOSSY (off by π/2). (d) **hand-built nonlinear Gronwall** (Mathlib has NONE — `gronwallBound` is affine-only): `m=sSup{s∈[x,z]:P s=1}` (`IsClosed.csSup_mem` ⟹ P m=1) + segment-MVT `norm_image_sub_le_of_norm_deriv_le_segment` on [m+ε,z] + ε→0⁺ limit (`ge_of_tendsto`); never divides by √w at the zero. (e) **DE-RISK pattern: build the whole assembly against ONE isolated `sorry` first** (the revival slope), prove every other piece sound, reduce the QSL to one named lemma, THEN close it.
**GOTCHAS banked:** `HasDerivAt.derivWithin` is NOT a constant → use `(hd.hasDerivWithinAt).derivWithin (huniq..)`; `mono_left nhdsWithin_le_nhds` can't infer the set → pass `(s := Set.Ioi (0:ℝ))`; `set..with h` only folds EXISTING occurrences (lemmas invoked after produce unfolded terms — state `have`s with the set names, let defeq match); `ge_of_tendsto` (not le_of_tendsto) for `const ≤ lim`; `Real.continuous_sqrt` exists but NO `Continuous.sqrt` comp lemma. **NEXT: MT chapter CLOSED — do not re-open; honest next = Casimir ζ-seed riemannZeta(-3)=+1/120 (substrate, backs no node) OR the genuinely-separate ML mean-energy build (spectral cos+sin≥1 arg + J·s↔ℏ=1 bridge + witness-carrying OrthogonalizingEvolution restructure).**

**Pass 18 LANDED (s702, 2026-06-28) — the "dry pool" was a STALE LABEL; TWO fresh single-session nodes after a full-suite recon:**
post-MT (s700) the carry-forward read the single-session pool as "dry since s695." RE-TESTED with a 7-cluster + adversarial-verify
recon Workflow over all 70 Validation/*.lean (the s691-CHSH lesson: dry/multi-session labels go stale). Surfaced + landed **two** genuinely-derivable
nodes the prior veins never reached — both axiom-clean, full build 8620.
(1) **Grover optimal-iteration count `⌊(π/4)√8⌋ = 2`** (`grover_3qubit_iterations_matches_derived`, QuantumAlgorithmBenchmarksTest.lean): the node's
prose-cited YAML formula `floor((π/4)√(N/M))=2` (Figgatt 2017, N=8 M=1) is now machine-checked. Proof = `rw [Int.floor_eq_iff]` → `2≤(π/4)√8<3`
each by `push_cast; nlinarith [Real.sq_sqrt(√8²=8), Real.sqrt_nonneg, Real.pi_gt_three, Real.pi_lt_d2]`, then `rw [grover_..._value, hfloor]; norm_num`.
NO new imports. Falsifiability DISCRIMINATING: `⌊(π/4)√16⌋=3≠2` (tracks N). Honest scope: the optimal-count VALUE (Grover/BBBV), NOT algorithm correctness.
(2) **CKM first-row unitarity `∑‖U₀ⱼ‖²=1`** (`unitary_row1_normsq_sum` + `ckm_unitarity_row1_matches_derived`, CPViolationTest.lean, first F5-kinematic-structure
node): for EVERY `U ∈ unitaryGroup (Fin 3) ℂ`, read off `(U·Uᴴ)₀₀=1` via `Matrix.mem_unitaryGroup_iff` + `Matrix.star_apply` + per-term `Complex.mul_conj'`
(NOT `RCLike.mul_conj` — the goal carries StarRing `star`, and `mul_conj'` is the `z*star z=↑‖z‖²` form; `RCLike.mul_conj` wants `starRingEnd`/`conj` and won't `rw`).
Pattern: `key : (↑(∑‖U₀ⱼ‖²):ℂ)=1` via `rw [Complex.ofReal_sum, ← h00]; Finset.sum_congr rfl ...; rw [Matrix.star_apply, Complex.ofReal_pow]; exact (Complex.mul_conj' _).symm`,
then `exact_mod_cast key`. Needs `import Mathlib.LinearAlgebra.UnitaryGroup`. Honest scope: the unitarity STRUCTURE; the magnitudes |V_ud|,|V_us|,|V_ub| + Jarlskog stay OPEN.
**RECON CAUGHT A TRAP:** Barbero-Immirzi `0.2375` is a TRANSCENDENTAL Meissner value — the closed form `ln2/(π√3)≈0.127 ≠ 0.2375`, so it is correctly NOT derivable (left an external literal; do not try to wire it).
**ALREADY-WIRED (don't re-propose):** LQG area-gap (`area_gap_eq`/`area_gap_pos`/`meissner_calibrated_area_gap_positive`) + spin-½ Casimir (`casimirEigenvalue 1 = 3/4`) are BOTH already cited in SpinNetworkTest.
**LESSON: scratch-first de-risks the cast-juggling brick** — developed the CKM `star`/`conj` lemma in a `lake env lean` scratch before editing the module. Three veins now harvested: F2 ceilings, constant-in-band, F5-kinematic-structure. Recon fallback (not built): Schwarzschild Bousso `S_BH=A/4`.

**Pass 20 LANDED (s704, 2026-07-01→03) — the BULK-LOCK pass: 13 locks + 6 audit fixes; the recon fleet redesigned to per-file granularity:**
combined recon+AUDIT Workflow over all 70 files. **THE FLEET LESSON (load-bearing): completion is the unit of salvage.** Two 8-cluster-scout runs died at session limits with ZERO salvage (~2.2M tokens — resume caches bank only COMPLETED agents); redesigned to 70 per-file scouts (medium effort) → three more limit deaths each salvaged everything via resumeFromRunId. Verifiers proved race-safe: returned REJECT-as-duplicate on candidates the main loop landed mid-flight (read the live tree). Verify agents did DESIGN work: the A4 lock's monotone-defeat vector (any ε≥0 works at stub witness → naive fixer re-proves at drifted literal) + bare-equality-lemma mitigation came from a verify note.
**13 locks landed** (all axiom-clean, full build 8620): Bérut kT→kT·ln2 conversion (s647-slip site, vs log_two_gt/lt_d9, flip=5 sites), Awareness A2 295K=siliconSubstrate.temperature (flip=1 site — the lock IS the missing constraint), von Klitzing 1980 contains SI-EXACT R_K=h/e²=662607015×10¹⁴/1602176634² (exact-rational theory side idiom, NEW), MT falsifier tightened to advertised π/2 (Set.Iio mtSaturationCoefficient; coarse kept+relabeled), α-shift 3.1σ QUANTIFIED (3.1²σ²≤Δ²<3.2²σ² squared form = pure rational arithmetic, NEW significance-bracket idiom), α_s+glueball extremal-pair completions (docstrings made TRUE by STRENGTHENING to 3 conjuncts), overlap↔¬disjoint exact dichotomy, Awareness A3 bucket-count DERIVED from classifier range (ncard_pair), A4 ε-lock (bare equality + IsAware at measured budget), Toyabe/Koski inside EXACT [0,ln2] (closes the (ln2,0.7] crack; committed band = proved outer relaxation, ratchet respected), Kerr √27 at 1σ width.
**6 audit fixes:** MutationTest's UNDISCLOSED PASSING MUTANT disclosed (alpha_transposed_passes_canonical_band — the digit-swap mutant passes the canonical wide band; only the test file's tight 1σ band catches it; a mutant is only as caught as the band it's tested against is tight) + strategy prose fix; Measurement singleton example now proves its claim; Consistency false docstring sentence + stale count.
**Ops paydown:** 16 stale narratives cleared via EVICT-then-regen (cache key hashes .sorry-db counts not live tokens → plain regen is a no-op) + 4 narrative-audit matcher exclusions (resolved-phrasing→0-open, sorry-free suffix, OS axiom-system, rules-out meta-verbs; 10-case adversarial spot-check kept OVERCLAIM firing). Deploy gate passes clean.
**PASS-21 QUEUE: ~70 adversarially-verified BUILD candidates remain** — full verdicts (substrate/traps/re-derivations) in `.work/s704/recon-audit-run2-result.json` + roadmap pass-20 section. Top: chsh_tsirelson cross-wire (95), NeutrinoTest missing consistency proofs (93, scaffold repair), storz_chsh LHV falsification (93), BCS e^{2/3}<2 sharpening (92, 2-file sync, 11/5→3 tightening is ratchet-legal), muon g-2 5σ + Hubble >4σ significance brackets (92), Shapiro h·f/(2e) (90, MUST pair with confirmed citation fix: Shapiro 1963 = 9.3/24.85 GHz not 10). CAUTION: sun_bekenstein verify-conf was 0-1-scale (0.62) — re-verify; Casimir π²/240 stays SUBSTRATE (Measurements are ratios; coefficient only in prose).

**Pass 19 LANDED (s703, 2026-06-29) — the Bousso/Bekenstein-Hawking holographic 1/4, derived (s702 recon runner-up):**
the s702 recon's only un-built survivor (Schwarzschild Bousso saturation `S_BH/(A/4)=1`, conf 72) landed — no fresh recon needed, just built the verified candidate.
Added to `BekensteinTest.lean`: `schwarzschildHorizonArea M := 4π(R_s)²=16πM²` (built from `schwarzschildRadius`, NOT a 2nd hand-typed coeff) + `bekensteinHawking_eq_area_div_four` (`S_BH=A/4` by `unfold; ring`).
In `BoussoBoundTest.lean` (now imports sibling `BekensteinTest` — acyclic): `schwarzschild_bousso_saturation_ratio_matches_derived (M)(hM:M≠0)` proves `value = bekensteinHawkingEntropy M/(schwarzschildHorizonArea M/4)`, RHS→1 via `rw [exactly_saturates, ← eq_area_div_four, div_self]` then nonzero `mul_ne_zero (mul_ne_zero (by norm_num) Real.pi_ne_zero) (pow_ne_zero 2 hM)`.
The `1` is now the quotient of TWO independent Schwarzschild quantities (entropy 4πM² vs sphere-area-at-R_s 16πM²) collapsing through the 1/4. Axiom-clean, build 8620, non-vacuous (witnessed M=1). Honest scope: structural saturation S_BH=A/4 (holographic 1/4), NOT the Egan-Lineweaver cosmic log10 numbers (ΛCDM forward model OPEN).
**CHECKED + REJECTED first:** `N_ν=3` (NeutrinoTest) is OPEN free param (generation count, F16) — don't derive; no PMNS-unitarity node exists to reuse the CKM lemma. **s702 recon candidate list now FULLY built** (Grover, CKM, Bousso); next single-session node needs a fresh recon. New idiom this pass: holographic-saturation (a derived geometric ratio).

**Other pass-4 queue (roadmap §6):** MT-from-Robertson as the REAL inequality `τ·ΔE≥πℏ/2`
(needs general Ehrenfest — in-repo `ehrenfest` is degenerate [A,H]=0 only — + fidelity ODE via arcsin_one;
the open companion to pass-3's constant); AC Josephson `V=(ℏ/2e)dφ/dt` (needs a phase ODE).

**Working pattern (load-bearing):** worktree proof-delegation is DEAD (no oleans) → research-parallel
(read-only recon agents/Workflow, grep-verify Mathlib names), build-serial in main via `bash scripts/lake-build.sh`.
VERIFY wiring/done status before editing (pass-2 was ALREADY shipped when "pass 2" was requested — reconcile
git log first). RE-DERIVE agent-supplied bounds. **Honest-scope discipline:** a derived bound = prove the
original claim + NAME the reach in-module (pass-3: MT derives the *constant* not the τΔE≥πℏ/2 *inequality*;
Weinberg is *partial* at recorded couplings). GOTCHA: `ring` can't divide by `Complex.I` (opaque atom, no
I²=-1) → cancel via `mul_left_cancel₀ Complex.I_ne_zero` after rewriting RHS to `I·(2π·n)`. Transcendental
const→rational band template: `le_div_iff₀`/`div_le_iff₀` to clear division, then nlinarith off `Real.pi_gt_d4`/`pi_lt_d4`.
See [[feedback_closeout_via_make_end]], [[feedback_agent_worktree_isolation]], [[project_concurrent_committer_main]].

**Pass 21 LANDED (s705, 2026-07-05) — the verified-queue drain: 24 locks + 2 bug fixes + 1 citation fix, 16 files, 11 commits:**
worked STRAIGHT from the s704 verified queue (no fresh recon needed — the queue was already adversarially verified);
reconciled vs the live tree first: 11/76 items already landed by s704, and the name-grep stale-check gave a FALSE OPEN
(Kerr √27 landed under a different name) → per-file reads are the reliable check. All carry-forward named items landed:
chsh_tsirelson ≤→= (exact ‖chshOp‖=2√2), NeutrinoTest scaffold repair (2 YAML-only pass:true flags kernel-backed),
storz/shalm/giustina model-level LHV chains (bound 2 now DERIVED via chsh_inequality), muon 5σ bracket [5.1,5.2),
Hubble bracket [4.8,4.9) (implies >4σ AND refutes 5σ — two-sided honesty), Shapiro step derived (10·Φ₀) WITH the
9.3/24.85-GHz citation fix, BCS band tightened [11/5→3, 252/65] via e^{2/3}<2 (3-file sync, hook-verified ratchet-legal).
Plus: K_J=2e/h + R_K=h/e² SI-exact band locks, **K_J·Φ₀=10⁶ EXACT reciprocal — flip test showed a 9th-digit drift in h
passes every band but breaks the exactness: the strongest lock class found; prefer exact-identity locks over band locks
when two constants share defining literals**. Landauer band-edge rule + unit normalization (Targets-side for layer
ordering). GrapheneQHE ∀N exclusion + antitone family. **PrecisionGR honest-negation class: kernel-checking the
'every interval contains GR=1' prose PROVED IT FALSE for Hulse-Taylor (1.06σ miss) — landed the negation theorem +
2σ membership + corrected 3 prose surfaces. The falsifiability apparatus catching OUR OWN overclaim is the
validation-as-proof loop closing.** ElectronG-2: 1000× uncertainty bug (denoms 10^17 vs values' 10^14; YAML was right)
fixed BEFORE the significance lock (>3σ proved; 4σ FALSE); sub-Tsirelson proxy overclaim fixed (2.83>2√2 — four edges
now proved ≤ 2√2 itself); Bousso falsifier crack (122.31,123] closed via contrapositive of the consistency theorem;
GW150914 area theorem on derived 16πM² areas. **Flip-test gotcha: verify the sed APPLIED (grep after) before trusting
a 0-error flip — one silent no-op sed nearly passed as a flip-test pass.** Verification: 3-critic adversarial fleet
(honesty/physics/xref) run over the full session diff at close. Pass-22 queue: ~30 items < conf 85, mostly single-site
value locks (hb 417 filter applies); UltimateLaptop Lloyd lock needs REDESIGN (exact-SI value sits OUTSIDE the committed
band, verified — do not force); M-tier BCS n=16 γ-enclosure ([3.40,3.70]) stays the named next BCS build.

**Pass 22 LANDED (s707, 2026-07-05) — the filtered drain: 12 locks + 1 classification repair + 3 caught falsehoods, 7 files, 7 commits:**
Session objective was MISROUTED — the briefing's #1 + fallback-1 were s706's V4 permanent admissions missing their
.sorry-db tags (GOTCHAS PhysProof-5 regression); statement-verification caught it pre-attack, both tagged, pool
restored. **LESSON: a session whose ranker surfaces brand-new COLD-START targets in a paper's Lean anchor file should
check the paper-admission idiom FIRST (the `_open` suffix + in-file DO-NOT-DISCHARGE markers are the tell; s706 forgot
the update-sorry.py tagging step — future paper-revision sessions must tag in the same commit).** Then the filtered
drain: metrology triangle CLOSED (K_J²·R_K=4/h exact + R_K-determined-by-K_J; with s705's K_J·Φ₀=10⁶ → 3 constants,
2 SI literals, 3 exact identities; e-drift flip breaks 4 sites), KM three-generation necessity kinematic core
(2-gen Jarlskog ≡ 0 for ALL U(2) via row-orthogonality collapse to −|U₀₁|²|U₁₁|²; conjoined with measured J>0),
Werner cloning law priced ((2N+1)/(3N) def + instances + strictAnti; **REFERENCES had the formula WRONG:
(N+1)/(2N+1) — third citation-defect catch in three sessions**), tensor no-cloning (linearity-vs-quadratic on vKron;
direct-sum sibling re-scoped), on-shell sin²θ_W derived (1−(m_W/m_Z)² ∈ [0.22337,0.22339]; **caught a scheme
CONFLATION — docstring justified the ratio band from MS-bar 0.23121; the 0.008 gap is now a bracketed theorem**),
Schwinger α/2π derived (d4 π-bounds; matches Fan 2023 to 0.16%, residual priced as 2-5-loop content), Rydberg
frequency wired (derived Ry × SI-exact e/h reproduces the 16-digit literal to 1e-7 relative; pins 5-6 digits,
honest), GLM √N strictAnti. **Proof gotchas banked:** `div_lt_div_iff` is now `div_lt_div_iff₀`; `Complex.mul_conj'`
wants syntactic `starRingEnd` — go via `Complex.star_def` + `mul_conj` (normSq form); `Matrix.one_apply_ne` in an
rw-chain fails on the `(1 : Matrix..) 0 1` head — use `rw [show (1 : Matrix..) 0 1 = 0 from Matrix.one_apply_ne
(by decide)]`; Fin-2 unitarity row-orthogonality = `congrFun (congrFun h 0) 1` + `Fin.sum_univ_two`. Ops: bare
sorry-scan.sh fail-closes on the 813→679 published-done baseline (lifecycle path handles it; hook warn cosmetic).
Pass-23 tail is single-site value locks + the one genuine M-tier derivation left (Buzek-Hillery achievability) +
the Lloyd REDESIGN; apply hb 417's stopping question before building.

**Pass 23 LANDED (s708, 2026-07-05) — the tail drained; THE VERIFIED QUEUE IS NOW EMPTY:**
8 landings, 12 files, 6 commits, all flip-tested + fleet-verified. (1) **Buzek-Hillery achievability**
(M-tier centerpiece): NEW Physics/Quantum/BuzekHillery.lean — explicit cloner as √6-scaled INTEGER
amplitude table (2α,α,α,2β,β,β — zero square roots), clone marginals hand-rolled to (2/3)|ψ⟩⟨ψ|+(1/6)·1,
fidelity EXACTLY 5/6 ∀ unit input via the HOMOGENEOUS identity ⟨ψ|ρ|ψ⟩=(5/6)‖ψ‖⁴ (pure ring, no
hypothesis — normalize as corollary), ×6 isometry witness. Optimality stays cited (multi-session
symmetric-subspace; now ADJACENT to this substrate). (2) **Six exact-identity locks** — hb 419 falsifier
ANSWERED (five more shared-literal pairs existed): Rydberg m⁻¹↔Hz epoch gap EXACTLY 818.440094 Hz
(=2018→2022 R_∞ shift); proton CODATA chain 3789027/10¹⁶; PDG proton 2-file truncation 1/6250000;
eOverH×2=K_J×10⁹; graphene plateaus = exact R_K fractions; R_K/K_J floor pins. **Graphene flip test
proved the DEFEAT-VECTOR value: drift BOTH in-file sites 'consistently' (naive-fixer move) → file
rebuilds clean, ONLY the cross-file lock breaks.** (3) BMV φ=Gm²t/(ħd) derived through the 4
design-literal projections (were inert; now flip breaks 4 sites) + fixed dimensionally-wrong d³ formula
on 2 surfaces. (4) GUT: unification_condition's FIRST theorems — SM provably never unifies (∀M, rational
contradiction), crossings disagree >25%; MSSM crossings agree <0.5% (1/211) but exact coincidence
REFUTED (5.25≠5.275). (5) FQHE Laughlin pumping σ_xy·Φ₀=νe + floor lock (local Φ₀=h/e, NOT h/2e — 1/6
trap). (6) Muon Schwinger anchor (lepton universality transfers the electron bracket, ~10 lines).
(7) **Lloyd HONEST REDESIGN**: lloydCeilingDerived=4c²/h exact (π cancels through ħ=h/2π — no π bounds);
lloyd_printed_si_gap_in_band [2,3]×10⁴⁶ (exact 2.30041×10⁴⁶ > the stated 1×10⁴⁶ σ) — 1998-era constants
vs SI-2019 as a THEOREM (θ_W scheme-gap idiom); band re-labeled NOT widened. (8) CyclicUniverse coherence
honestly SKIPPED (decorative under hb 417 — Λ cancels). **Prose-vs-source catches #5+#6 (hb 420):**
Rydberg docstring DOUBLY false (product off 818 Hz with its own inputs; 2400 Hz matches NO CODATA epoch —
true 6400, fixed 3 surfaces); Lloyd 5-digit justification false. **Proof gotchas banked:** `ring` falls
back to ring_nf and SUCCEEDS-without-closing inside `first | ring | …` — use ring1; default-simp
map_ofNat does NOT fire on (starRingEnd ℂ) 2 — pass Complex.conj_ofNat EXPLICITLY (explicit args re-key
the dtree); fin_cases indices (⟨0,⋯⟩) need full simp, not simp only cons_val lemmas; Int.floor_eq_iff
takes no side-condition arg in this Mathlib.

**Pass 24 LANDED (s709, 2026-07-06) — the "EMPTY" queue was a STALE LABEL (s702/hb 410 AGAIN); + the cloning-optimality build began:**
Ran a fresh full-suite recon FLEET (70 per-file read-only scouts + adversarial verify + independent prose
recompute; 134/231 agents hit the ACCOUNT session limit mid-run, so results are a FLOOR). Found **20
adversarially-verified buildable candidates + 3 confirmed prose errors** after s708 declared the queue
empty. Landed 4 candidates + 3 prose + the cloning substrate, 6 commits, full build 8628.
(1) **CLONING OPTIMALITY substrate** (s708 centerpiece continuation): NEW Physics/Quantum/CloningOptimality.lean —
SWAP op (involution/Hermitian/trace-2), P±=(1±SWAP)/2 projector algebra (idempotent/orthogonal/Hermitian/
complete, traces 3+1 = dim Sym²+dim Λ²), cloneAB = BH TWO-clone JOINT state (partial trace over MACHINE only),
support theorem P₊ρ=ρ=ρP₊ ∧ P₋ρ=0 (the structural property Werner's optimality singles out), marginal
consistency (both partial traces of cloneAB = EXACTLY BuzekHillery.cloneA/cloneB). Optimality itself NEITHER
proved NOR stated (needs CPTP/Choi to state at intended witness; a narrower statement = witness-shallow stub);
named referent in-module (~2-4 sessions). **GOTCHA: abstract projector-algebra rw's fail on the smul-normalized
term (rw [show 1+S+(S+1)=2•(1+S)] didn't match) → on concrete 4×4 matrices stay ENTRYWISE (ext+fin_cases×4+
simp+norm_num); simp's Finset.sum_boole aggregates the SWAP-trace if-sums into filter-cards over ℂ (undecidable)
→ trace proofs need `-Finset.sum_boole`.**
(2) **Mercury perihelion 42.98"/century DERIVED** (recon top candidate, conf 90): the single most famous number
in classical GR testing moved from asserted-band+prose to kernel-checked. 1PN advance 6πGM/(c²a(1−e²)) rad ×
648000/π arcsec/rad → π CANCELS exactly → 3888000·GM/(c²a(1−e²))·(36525/T), pure ℚ in SI-exact c + Mercury
(a,e,T) + JPL-DE430 GM_⊙. 3 thms: enclosure (42.98,42.981), asserted-band membership DERIVED, AND matches Park
2017 MESSENGER residual 42.9799±0.0009 at 1σ (derived 42.98069, diff 0.00079<0.0009). Honest scope: the 1PN
FORMULA is cited (Einstein 1915/MTW §40), NOT derived from field eqs. norm_num handles the giant exact rationals
(scratch-tested first).
(3) **Two exact-identity locks + 1 honest-negation** (hb 419 class, all close by rfl/norm_num): EHT co-lock
(M87* 42±3, SgrA* 51.8±2.3 μas transcribed twice → 4-conjunct rfl lock, BlackHoleShadowTest←BlackHoleTest,
K_J·Φ₀ class); qhe_alpha shared-literal lock (CasimirQHETest←FundamentalConstantsTest, both encode CODATA-2018
137.035999084(21)); Morel honest-negation (the value in qhe_alpha_inverse's OWN cited DOI, Morel 2020
137.035999206(11), sits ~5.8× encoded 1σ OUTSIDE the band — doi-vs-value tension). Defeat-vectors ALL docstringed
(EHT: both defs NAMED shadow but transcribe RING → future split RETIRES lock; QHE: named _literal, convention
pinned 5.8× encoded / ~5.1σ combined / 5.4σ Cs-Rb is a DIFFERENT comparison, symbolic so upgrade forces re-audit).
(4) **hb 425 fired a 3rd time** (prose catches #7-9): CHSHLoopholeFree "10⁹⁹× tighter than 2015 photon experiments
(plural)" FALSE for Giustina (Storz/Giustina = 10⁷⁷× not 10⁹⁹×, refuted by the file's OWN recorded p-values);
"~10⁻⁹ (2015 best)" names Shalm but Giustina 3.74e-31 was 22 orders tighter (improvement ~78 not ~99 orders);
DigitalTest PRL 117,111102(2016) had the 2017 CQG title glued on (WebSearch-confirmed OSTI 1325963 real title).
hb 420 prose-auditor thesis now **7-for-9** across s702-709.
**PASS-25 QUEUE: 16 verified candidates remain** (+ 3 downgraded) — full table in
META/validation-recon-pass24-queue-2026-07-06.md + scratchpad pass25_queue.json. Top: gw250114 area-increase (90),
josephson SI-encloses-derived (88), m87_bh_mass untheoremed-YAML-row (88), hubbleShoes missing instance (88),
BBN He-4 encode+2σ (86), Nelson-Kosterlitz jump derivation (85, **TIGHTEN band per defeat vector**),
de Sitter T=H/2π derivation (82), Moore-Read e/4 pumping (70). **NEXT: pass 25 from THIS queue (verify done-status
first) OR continue the cloning-optimality build (CPTP/Choi layer). The vein is NOT dry — "empty" was stale AGAIN.**
**Fleet lesson reconfirmed (s704): per-item scouts + resume banks only COMPLETED agents; account session limit
hit mid-fleet is survivable — the 97 completed agents' results salvaged fully from the wrapper JSON.** Also: pass
args as a workflow CONSTANT not via the `args` global (the first launch died instantly — `args.files` was undefined).

**Pass 25 LANDED (s710, 2026-07-06) — 15/16 banked candidates in ONE session; the reconcile fleet cross-checked my OWN same-session work:**
Structure that worked: a **read-only 16-agent reconcile+design Workflow** (per-candidate: done-status via per-file read, honesty/non-degeneracy, hb-417 flip-test, ready-to-apply spec anchored on an existing sibling) → **build-serial in main** (worktree agents have no oleans; landing is always serial). I overlapped the fleet's ~17-min recon with building the 5 top candidates I'd reconciled myself first — strictly better wall-clock. 16 agents, 0 errors, 1.39M subagent tokens.
**15 locks landed** (all axiom-clean; full build 8628, all linting): (S-tier) gw250114_area_increase_1sigma, josephson_si_literal_encloses_derived (flip-tested: deflating josephson_si_2019.uncertainty breaks ONLY this lock at the linarith legs), m87_bh_mass_consistent_with_estimate_bracket, bbn_helium4_within_2sigma + bbn_deuterium_1sigma_disjoint, london_penetration_al_consistent, kerr_diameter_coefficient_not_in_radius_band (2√27∉radius band, honest-negation), casimirEffectTest tighten (Lamoreaux [0.9,1.1]→Decca [0.99,1.01] via `exact casimir_matches_qft`), landauer_instance_bound_matches_rule, hubbleShoesTest_consistent, awarenessA2Test_consistent_paper_bound + awareness_A3_band_matches_taxonomy; (M-tier) gw170817_chirp_mass_envelope_derived (Mc⁵=(m₁m₂)³/(m₁+m₂)∈[1,32] via pow_le_pow_left₀+nlinarith), mooreRead_quarter_charge (+ 2 siblings), nelson_kosterlitz_jump_constant_derived. **Only de-sitter deferred to pass 26** (needs new derived_dS_temperature_eV def + logb bracket — the predicted spill).
**THE FLEET-AS-SELF-AUDITOR PAYOFF (load-bearing, hb 420 class applied inward):** the read-only fleet flagged FOUR corrections the ranker/queue missed — (1) my OWN batch-1 m87 theorem NAME `_dynamics_window` baked a false label into the kernel (the [4,10] bracket EXCLUDES the 3.5e9 gas-dynamics value it named) → renamed `_estimate_bracket` + relabeled the YAML theory_bound_name in a follow-up commit; (2) awarenessA2 Icc→Ioc bound-SWAP (the queue's sketch) is a net honesty LOSS (widens falsifier + removes A2 from the Set.Icc-only bound-widening ratchet + contradicts the published paper) → landed an ADDITIVE `_paper_bound` companion keeping the Icc; (3) awareness_A3 bare `ncard=5` never referenced the band (decorative) → tightened to 2-conjunct `ncard=5 ∧ theoreticalBound=Set.Icc 1 5`; (4) nelson-kosterlitz band too loose to catch atom-vs-nucleus → TIGHTENED to [3.4912e-8,3.4914e-8], **flip-verified** (substituting the α-particle nucleus mass 66446573/10^34 fails hClo at build). Also caught the bbn_deuterium disjoint arg-order (predicted.disjointFrom observed, since prediction lies BELOW observation — the queue had it backwards; I'd already fixed it independently, fleet's primed-lemma variant is an equivalent).
**Reusable gotchas:** `Set.ncard_insert_of_notMem` is camelCase (not `_not_mem`) and `@[simp]`; a local `haveI Fintype` + `decide` on `Fintype.card` throws "Expected type must not contain free variables" → use explicit-univ (`ext k; cases k <;> simp`) + `ncard_insert_of_notMem (by simp)` chain + `ncard_singleton`. `field_simp <;> ring` is a safe superset of bare `field_simp` for the pumped-charge identities (ring no-ops on 0 goals). `casimir_matches_qft` already proved the tight band so the tighten is `change …; exact casimir_matches_qft`. Josephson field-binding lock via `simp only [Measurement.interval, def]; push_cast; linarith [h.1/h.2]` OR the `rw [Set.mem_Icc]; constructor; simp only [def]; push_cast; linarith` form (both build). π-bracket for nelson via `mul_le_mul Real.pi_gt_d6.le hClo … Real.pi_pos.le` inside a `calc`. See [[feedback_workflow_synthesis_fail_closed]], [[project_workflow_completion_is_salvage_unit]] (recon parallel / build serial), [[feedback_agent_worktree_isolation]].
**Prediction calibration (s709→s710):** s709 predicted "pass 25 lands ≥6 of 16; M-tier may spill to a 2nd pass" — held: landed 15 (well above 6), only de-sitter (the fiddliest, logb) spilled. **New prediction (pass 26):** de-sitter derivation lands in ≤1 focused session (mirror the entropy sibling's derived-band ⊆ node-band idiom + Real.logb bounds); then the pass-25 queue is genuinely drained and a FRESH recon is required (the "empty" label has been stale 3× — do not trust it, re-measure).

**Pass 26 landed (s711, commit fcd3549a8):** `de_sitter_temperature_log10_matches_derived`
(CyclicUniverseTest) — the one pass-25 M-tier spill. New `measuredDeSitterPatch`
(H=√(Λ/3), G=1) routed through sorry-free `DeSitterPatch.temperature` + wiring theorem
`measuredDeSitterPatch_cosmologicalConstant` (Λ=3H² recovers measured Λ). √ bracketed by
squaring (28812≤28880≤29403), π∈[3,3.15], `planckEnergy_eV := 122089*10^23` (CODATA) →
T_eV∈[1e-34,1e-33] → logb band [-34,-33] ⊂ [-35,-31]. Axiom-clean; flip-verified
mechanically (Λ literal 2888→2880 = 0.28% drift breaks the lower leg, `⊢ False` probe).
Honesty caveat IN-DOCSTRING: H_∞=√(Λ/3) not H₀≈1.21H_∞ (which the node YAML prose names);
both give log₁₀∈[-34,-33] so band membership only. **Gotchas:** `gcongr` auto-discharges
numerator goals from context and leaves ONLY π side-goals → use `(gcongr; linarith [pi bounds])`
not bullets (also avoids the `<;>` lint); `Real.logb_self_eq_one` takes ONE ascribed arg
`(by norm_num : (1:ℝ) < 10)`; the 3*(Λ/3)=Λ wiring closes with explicit `mul_div_cancel₀`,
and `rw` may close goals early (No-goals error on trailing `ring`).
**Pass-25 queue now 16/16 drained. s711 then ran the pass-27 fleet: 18 recon + 14
author-audit (incl. the s711 landing itself) + adversarial verify — results in the s711
journal + META pass-27 queue file.**

**Pass 28 verify tranche COMPLETE (s723, 2026-07-14) — 98/98 priced in ONE session under R1-R5:**
the 98 unpriced pass-27 candidates (verifiers lost twice to rate limits at s711) fully priced by a
3-wave fleet (40/40/18, wf_39c71236-f46): **50 CONFIRMED (build-ready specs) / 31 RESCOPED (named
corrections) / 15 ALREADY_LANDED / 2 REFUTED** (bcs_gap_ratio_tin_interval_membership,
cummins_saturation_shared_literal_lock). Verdicts: `.work/s723/pass28-verify-verdicts-wave{1,2,3}.json`
+ `META/validation-recon-pass28-verdicts-2026-07-14.md`. **R1-R5 MEASURED: 100% cache-hit on both
resumes** (0 re-runs of 40- then 80-call prefixes; s711 baseline 0%) = pexp-723-01. **Fleet-protocol
traps banked:** (a) harness delivers Workflow args as JSON-encoDED STRING even when passed as object —
every script needs the parse-tolerant fail-loud preamble (typeof args==='string' -> JSON.parse + shape
assert; died in 7ms with zero spend, which is the point); (b) pre-guard ALL waves in the script from
launch (`if (WAVE >= 2)`) so advancing waves changes only args.wave — script never edited, R3 satisfied
vacuously; (c) resumed-run usage blocks report FRESH-ONLY spend per invocation (wave-3's 1.246M/18
agents disambiguated; waves 1-2 coincidentally equal at ~2.84M/40). **Side findings landed deeper than
banked:** GUTTest 0.23121(4) is PDG **2020** (Zyla, ptaa104) — matched NEITHER its "2024" label NOR its
2022 DOI (2022=0.23122(4) Workman, 2024=0.23129(4) Navas — verified in primary rpp PDFs); GW170817
"5e-16" appears NOWHERE in Abbott ApJL 848 L13 — real bound is asymmetric -3e-15 <= dv/v <= +7e-16
(4 sites fixed). **NEW SWEEP SURFACED:** the PDG-2024-label + ptac097-DOI mislabel class is ALIVE in
HiggsTest (+QCDTest spillover) — spec banked in the pdg2024 RESCOPED verdict. **NEXT: dedicated build
session(s) over the 50 CONFIRMED + 31 RESCOPED specs (prediction: >=25 of 50 in one session) + the
4 M-tier wave-2 leftovers (josephson pair, nagata, shannon_ratio) + aspect1982 subsumption check.**

**Pass 28 COMPLETE (s723 verify → s724/s725 build).** 98 candidates priced
(50 CONFIRMED / 31 RESCOPED / 15 ALREADY_LANDED / 2 REFUTED); ALL 81 buildable
items landed: 48 file-disjoint halves (s724, 6-agent fleet + inline) + 30
residue (s725, 5-agent fleet) + pdg2024 RESCOPED + GUT pair + both deferred
FILE-2 legs (HiggsTest docstring, MyrheimMeyerHighDim d≥5 ceiling theorem).
Staleness at build time: 0 across both fleets (verify-time was 15%) — hb 449
CONFIRMED. `nanograv_smbhb_band_derivation_assessment` is PERMANENT-ASSERTED
(Phinney-integral non-derivability; recon must not re-scout — META addendum).
Deep catches: PDG edition-triple-check acquired POLARITY (value picks the
edition: CKM→2022-fit, quark/top/αs(MZ)→2024-Navas, αs(mτ)→2014); heaviest
genuine derivations landed: HBT g²(0)=2/1/0 parametric tsum (219 LOC), G_F
from muon lifetime (Kinoshita-Sirlin gap bracket), Lamb-shift leading-order
bracket (spec allowed sorry, agent proved it). Banked next: G_F …87→…88 +
αs(mτ) 0.330→0.312 value refreshes (band-touching, own verify pass);
Arute/Sycamore uncertainty-deflation (unpriced); Migdal citation nit.
