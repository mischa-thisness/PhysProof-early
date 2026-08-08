# Citation-vs-transcription audit — session 801, slice A

**Date:** 2026-08-08 · **Auditor:** sub-agent A (read-only; no edits made)
**Question:** for each axiom, does the cited source actually prove the
statement *as transcribed*, or does it prove a neighbouring statement of a
different **grade**?

**Precedents this audit extends.**
`weighted_stepFun_L2_convergence` (s800): Reed–Simon VII.2 cited truly, but
R–S is about convergence against the **Borel** calculus while the axiom
transcribes **left-endpoint dyadic Riemann sampling** — citation true,
transcription false. `±1 ∉ σ(B)` (s751): true sentence in speech, different
theorem in Lean (`ker(I − B²) = 0`).

---

## Summary table

| # | Axiom | Verdict | One-line reason |
|---|-------|---------|-----------------|
| 14 | `margolus_levitin_action_lower_bound_axiom` | **OVERSTRONG — FALSE, `False` derivable** | `OrthogonalizingEvolution` carries only two positive reals; the axiom asserts `E·τ ≥ πℏ/2` for *every* pair. Take `E = τ = 10⁻²⁰`. |
| 2 | `bisectLimit_is_eigenvalue_axiom` | **OVERSTRONG — FALSE, explicit countermodel** | Source (Jacobi/Sylvester) needs non-vanishing leading minors; the axiom quantifies over all `RatHermitian`. `H = [[-1,0,-2],[0,-2,0],[-2,0,1]]`, `i = 1` → limit `-1 ∉ σ(H) = {-√5, -2, √5}`. |
| 3 | `bisectNth_converges_to_ith_axiom` | **OVERSTRONG — FALSE, same countermodel** | Same matrix, distinct eigenvalues so all four hypotheses hold; claims `computableEigenvalues 1 = -2`, actual limit is `-1`. |
| 12 | `mathlib_debt_limit_kernel_weak_star` | **GRADE-MISMATCH** | Glimm–Jaffe's decay constant is `C_n(f)` (test-function-dependent); the Lean `hdec` uses one uniform `C`, which + OS0 linearity forces `S_L = S_{L+1}`. The "thermodynamic limit" is constant; Banach–Alaoglu is never needed. Provable in ~25 LOC. |
| 7 | `spectralPVM_exists_axiom` | **GRADE-MISMATCH** (self-disclosed) | R–S VII.7–8 lives at the **Borel** PVM grade; the Lean `ProjectionValuedMeasure` is quantified over **arbitrary sets**. Not provable in ZFC; false under CH at continuous spectrum. |
| 9 | `tendsto_product_tfc_axiom` | **GRADE-MISMATCH** | Cited R–S VIII.5 is *multiplicativity* `(fg)(T) = f(T)g(T)`; the Lean statement is a *truncation-convergence* claim about `integralBounded`, i.e. the s800 dyadic-Riemann grade. |
| 10 | `integralBounded_indicatorBdd_tendsto_axiom` | **GRADE-MISMATCH** (self-disclosed) | Content claimed = PVM σ-additivity `E({‖f‖≤N}) ↑ I`; content stated = dyadic-Riemann limit of an **indicator**, which is exactly where Riemann ≠ Borel. |
| 11 | `mathlib_debt_spectralMeasure_vanishes_off_spectrum` | **GRADE-MISMATCH (citation)** | R–S Chapter VII is the **bounded** theory; `T` here is unbounded (the unbounded PVM theorem is VIII.6). Also VII.2 is not `supp(E) = σ(T)`. The mathematical content is true. |
| 15 | `multivariate_continuous_to_shallow_relu_uat_axiom` | **GRADE-MISMATCH (citation)** | "Named referent: Cybenko 1989 Thm 1" requires a **continuous sigmoidal** σ; ReLU is unbounded and not sigmoidal. Correct referent is Leshno–Lin–Pinkus–Schocken 1993. Lean statement is true. |
| 16 | `relu_discriminatory_axiom` | **GRADE-MISMATCH (citation)** | Cybenko Lemma 1 is "**bounded**, measurable sigmoidal ⇒ discriminatory"; ReLU is neither. The in-file claim that Cybenko §III's Wiener-Tauberian argument applies to relu ramps is false (that argument needs `σ ∈ L^∞ ∩ L¹`-type control). Lean statement is true. |
| 1 | `berry_keating_operator_existence_axiom` | **OVERSTRONG** | The cited works *conjecture*; they prove nothing. The axiom's whole live content is RH itself (s711 note: the existential half is provable without it), and the docstring contradicts itself ("asserts exactly the Berry-Keating conjecture" vs "strictly strengthens … to the full Riemann Hypothesis"). |
| 4 | `countEigsBelow_eq_spectrum_count` | FAITHFUL | Post-2026-08-06 repair matches Jacobi/Gundelfinger exactly; 18 448 randomised exact-arithmetic instances satisfying `hminors`, zero mismatches. |
| 5 | `hermitian_eigenvalues₀_continuous` | FAITHFUL | Weyl `|λₖ(A) − λₖ(B)| ≤ ‖A − B‖` gives Lipschitz, hence continuity in the entrywise (Pi) topology; antitone `eigenvalues₀` indexing is the right one. |
| 6 | `nelson_analytic_vector_ess_self_adjoint_axiom` | FAITHFUL | `AnalyticOrbit` is exactly Nelson's analytic-vector data; `Dense` is *stronger* than R–S X.39's "total", so the axiom is weaker than the cited theorem. `IsEssSelfAdjoint` is the genuine closure-is-self-adjoint notion. |
| 8 | `stones_theorem_bijection_nontrivial_axiom` | FAITHFUL (one vacuous conjunct) | Matches R–S VIII.8 including the strong-continuity grade. Conjunct 1 (`∀ G, (Φ.symm G).val.IsSelfAdjoint`) is the subtype's own `.property` — zero content. |
| 13 | `cameron_martin_withDensity_axiom` | FAITHFUL (one caveat) | Density and translation direction verified against the 1-D `N(m, σ²)` computation; `GaussianMeasure` genuinely pins Gaussianity via `charFunction` + `mgf`. Caveat: no separability/Radon hypothesis, which Bogachev Thm 2.6.1 carries. |

**Score:** 3 false-and-refutable · 1 overstrong-but-disclosed · 7 grade-mismatch · 5 faithful.

---

## 14. `margolus_levitin_action_lower_bound_axiom` — **FALSE**
`PhysProof/Axioms/MathLibDebt.lean:1704`

**Lean statement.**
```
axiom margolus_levitin_action_lower_bound_axiom (e : OrthogonalizingEvolution) :
    e.meanEnergyJoules * e.durationSeconds ≥ piHbarHalfJouleSeconds
```
with (same file, 1663–1673)
```
structure OrthogonalizingEvolution where
  meanEnergyJoules : ℝ
  durationSeconds  : ℝ
  meanEnergyJoules_pos : 0 < meanEnergyJoules
  durationSeconds_pos  : 0 < durationSeconds
```
and `piHbarHalfJouleSeconds := (16566 / 10000) * (10 : ℝ) ^ (-34 : ℤ)` ≈ `1.6566e-34`.

**What the source says.** Margolus & Levitin, *Physica D* 120 (1998) 188–195:
a quantum system in state `|ψ⟩` evolving unitarily under a Hamiltonian `H`,
with `E = ⟨ψ|H|ψ⟩` measured **above the ground-state energy**, cannot reach a
state orthogonal to `|ψ⟩` in time less than `πℏ/(2E)`. Verified by web search:
"τ ≥ πℏ/(2⟨E⟩) … Hamiltonian non-degenerate with discrete spectrum, `Ē =
⟨ψ|Ĥ|ψ⟩`". The theorem's force comes entirely from the relation between `E`
and `τ` **through the evolution**.

**The mismatch.** `OrthogonalizingEvolution` contains **no Hilbert space, no
Hamiltonian, no state, and no orthogonality condition**. It is a pair of
positive reals. The docstring says "The structure existence is the physical
premise (some unitary evolution exists with these parameters)" — the structure
does not encode that premise, and nothing in the type system supplies it. The
axiom therefore asserts a numerical inequality about **arbitrary** positive
reals.

**Counterexample (gold — `False` is derivable).**
```lean
example : False := by
  have h := margolus_levitin_action_lower_bound_axiom
    ⟨(10:ℝ)^(-20:ℤ), (10:ℝ)^(-20:ℤ), by positivity, by positivity⟩
  -- h : 10⁻²⁰ * 10⁻²⁰ ≥ 1.6566e-34,  i.e.  1e-40 ≥ 1.6566e-34
  norm_num [piHbarHalfJouleSeconds] at h
```
`10⁻⁴⁰ < 1.6566 × 10⁻³⁴`. This is a live inconsistency in the environment,
not a representation-relative junk problem: the witness is a pair of literal
positive reals and the refutation is pure `norm_num`.

**Honest repair.** Either add the physical content to the structure (Hilbert
space, self-adjoint `H`, unit `ψ`, `⟨ψ, U(τ)ψ⟩ = 0`, `E = ⟨ψ, Hψ⟩` with
ground-state normalisation) — which makes it a hard theorem — or restate the
axiom in the `opaque Prop` + `axiom P.placeholder : P` idiom so it carries no
false universally-quantified arithmetic. This is the same class as the s236
`countEigsBelow` defect: a true textbook theorem stripped of the hypotheses
that make it true.

---

## 2 & 3. `bisectLimit_is_eigenvalue_axiom`, `bisectNth_converges_to_ith_axiom` — **FALSE**
`PhysProof/Foundations/ComputableAnalysis/FiniteDimSpectral.lean:653, 678`

**Lean statements.**
```
private axiom bisectLimit_is_eigenvalue_axiom {n} (H : RatHermitian n) (hn : 0 < n) (i : Fin n) :
    (H.computableEigenvalues hn i).toReal ∈ spectrum ℝ (H.toRealMatrix)

private axiom bisectNth_converges_to_ith_axiom {n} (H : RatHermitian n) (hn : 0 < n) (i : Fin n)
    (eigenvalues_sorted : Fin n → ℝ) (hsorted : Monotone eigenvalues_sorted)
    (hspec : ∀ j, eigenvalues_sorted j ∈ spectrum ℝ (H.toRealMatrix))
    (hcount : ∀ j, (univ.filter (fun k => eigenvalues_sorted k ≤ eigenvalues_sorted j)).card = j.val + 1) :
    (H.computableEigenvalues hn i).toReal = eigenvalues_sorted i
```
Both are discharged into the public theorems `bisectLimit_is_eigenvalue`
(663) and `bisectNth_converges_to_ith` (692).

**The stated derivation, and why it no longer holds.** Both docstrings say
they "follow from `countEigsBelow_eq_spectrum_count` (Sylvester)". That axiom
was **repaired on 2026-08-06** to carry `hminors : ∀ k ≠ 0, leadingMinorSeq
(H.entries − t•1) k ≠ 0` — the non-degeneracy hypothesis that Jacobi's
theorem actually requires. The bisection evaluates `countEigsBelow` at
**arbitrary dyadic midpoints**, and nothing prevents those midpoints from
being exactly the degenerate points. So the stated reason is now false, and
the axioms inherit no hypothesis at all: they quantify over **every**
`RatHermitian n`, where the source quantifies over matrices with
non-vanishing leading principal minors at the evaluation point. This is
exactly the audit's target pattern ("the statement quantifying over arbitrary
objects where the source assumes non-degeneracy").

**Counterexample (gold), exact arithmetic.** Take
```
H = [[-1,  0, -2],
     [ 0, -2,  0],
     [-2,  0,  1]]        (symmetric over ℚ, so a valid RatHermitian 3)
σ(H) = {-√5, -2, √5} ≈ {-2.2360679…, -2, 2.2360679…}
```
Gershgorin: `eigLowerBound = -4`, `eigUpperBound = 4`. Trace of `bisectNth
H.entries 1 (-4) 4 s` (`i = 1`, the middle eigenvalue), with the file's own
`leadingMinorSeq` / `signChanges` / `countEigsBelow` definitions, computed in
exact `Fraction` arithmetic:

| step | interval | mid | minors of `H − mid·1` | `countEigsBelow` | true `#{λ ≤ mid}` |
|---|---|---|---|---|---|
| 0 | `[-4, 4]` | `0` | `(1, -1, 2, 10)` | 2 | 2 ✓ |
| 1 | `[-4, 0]` | `-2` | `(1, 1, 0, 0)` | **0** | **2** ✗ |
| 2 | `[-2, 0]` | `-1` | `(1, 0, 0, 4)` | **1** | **2** ✗ |
| 3 | `[-1, 0]` | `-1/2` | `(1, -1/2, 3/4, 57/8)` | 2 | 2 ✓ |
| 4 | `[-1, -1/2]` | `-3/4` | `(1, -1/4, 5/16, 355/64)` | 2 | 2 ✓ |
| … | `[-1, -2⁻ˢ]` | … | | 2 | 2 |

**Mechanism.** At `mid = -1` the minor sequence is `(1, 0, 0, 4)`: two
*consecutive* zeros. `signChanges` (line 133) counts a change on `a * b < 0
∨ (a = 0 ∧ b ≠ 0)`, which correctly handles Gundelfinger's **isolated**-zero
case but undercounts by one on a consecutive-zero block. The bisection reads
`count(-1) = 1 ≤ i = 1`, sets `lo := -1`, and thereafter every midpoint in
`(-1, 0)` returns `2 > 1`, so `hi ↓ -1`. Hence

* `bisectNth H.entries 1 (-4) 4 s → -1`, so
  `(H.computableEigenvalues _ 1).toReal = -1`.
* `-1 ∉ spectrum ℝ H.toRealMatrix = {-√5, -2, √5}` → **`bisectLimit_is_eigenvalue_axiom` is false.**
* With `eigenvalues_sorted = (-√5, -2, √5)` — monotone, all in the spectrum,
  and `hcount` holds because the three eigenvalues are distinct — the second
  axiom claims `-1 = -2` → **`bisectNth_converges_to_ith_axiom` is false.**

`eigApprox` (481–487) uses `bisectNth H.entries i.val lo hi (bisectStepsNeeded
width k)` and `bisectStepsNeeded → ∞`, so `.toReal` is the bisection limit.

A randomised sweep (4 000 small integer symmetric matrices, `n ∈ {2,3,4}`,
50 bisection steps, exact rationals) produced **96** instances where the limit
is not in the spectrum and **214** where it is not the `i`-th eigenvalue, so
the failure is generic rather than a knife-edge.

**Cross-check on the repaired parent.** Under `hminors`, 18 448 randomised
instances (`n ≤ 5`, rational `t`) gave **zero** mismatches between
`countEigsBelow` and `#{λ ≤ t}` — the 2026-08-06 repair of
`countEigsBelow_eq_spectrum_count` is sound. The defect is confined to the two
corollary axioms, which were never given the repaired hypothesis.

**Honest repair.** Add the non-degeneracy hypothesis along the whole
bisection path (e.g. `∀ s, leadingMinorSeq (H.entries − (mid s)•1) k ≠ 0`), or
switch the counting function to a Sturm sequence of the characteristic
polynomial, which does not have the consecutive-zero hole.

---

## 12. `mathlib_debt_limit_kernel_weak_star` — GRADE-MISMATCH
`PhysProof/Physics/QFT/Constructive/ThermodynamicLimit.lean:861`

**What the source says.** Glimm & Jaffe Ch. 18.2 / Banach–Alaoglu: a family
of two-point kernels `{K_L}` uniformly bounded in a weighted `L^∞` norm has a
weak-* convergent subnet, whose limit represents the limiting Schwinger
functional with the same bound. The Cauchy input in Glimm–Jaffe is
`|S_n^{(L)}(f) − S_n^{(L')}(f)| ≤ C_n(f)·exp(−m·min(L,L'))` — **the constant
depends on the test function `f`.** This file states that correct form in
prose, at `thermodynamic_limit_exists` (line 148).

**What the Lean statement says.** The axiom's `hdec` fixes a **single** `C`
outside the `∀ f` binder:
```
(m C : ℝ) (hm : 0 < m) (hC : 0 < C)
(hdec : ∀ (L n : ℕ) (f : EuclideanSpace ℝ (Fin (4*n)) → ℝ), 0 < L →
        |family.schwingerAtVolume L n f − family.schwingerAtVolume (L+1) n f| ≤ C * exp (−m * L))
```

**Why the difference matters — the hypotheses collapse.** `hgap_uniform`
forces `family.schwingerAtVolume L n = os_L.schwingerFn n` for every `L > 0`,
and `OSTheory.schwinger_linear` (OsterwalderSchrader.lean:421) makes that
**linear** in `f`. So `D := S_L n − S_{L+1} n` is a linear functional with
`|D(f)| ≤ C·e^{−mL}` for *all* `f`. If `D(f₀) ≠ 0` then `D(t•f₀) = t·D(f₀)`
is unbounded — contradiction. Hence `D ≡ 0`, i.e.

> `family.schwingerAtVolume L = family.schwingerAtVolume (L+1)` for every `L ≥ 1`.

The "thermodynamic limit" is a constant sequence. `schwinger_limit` (an
`limUnder` of an eventually-constant sequence) equals `schwingerAtVolume 1 2 f`,
and `hgap_uniform` **at `L = 1`** already hands over a kernel `K` satisfying
both conjuncts of `LimitKernelWeakStarProperty` verbatim (`hasMassGapWithConstant`
is definitionally the same `∀ f, S₂ f = ∫ K·f` plus the same everywhere-bound).

**Verdict.** The cited Banach–Alaoglu theorem is a genuine and hard result;
the transcribed statement never reaches it. As stated the axiom is **true and
provable in ~25 LOC** from its own hypotheses, and it should be retired to a
theorem rather than carried as Mathlib debt. Restoring the `f`-dependent
`C_n(f)` recovers the intended (hard) content — and would then also require
restricting the representation clause to a predual class, since `∀ f :
EuclideanSpace ℝ (Fin 8) → ℝ` currently includes non-integrable `f` where
Mathlib's `∫` is junk `0`.

Same defect is present in the hypothesis `OSTheory.hasMassGapWithConstant`
itself (OsterwalderSchrader.lean:690) — noted, out of slice.

---

## 7. `spectralPVM_exists_axiom` — GRADE-MISMATCH (already disclosed in-file)
`PhysProof/Analysis/SpectralTheory/PVMBridge.lean:551`

Cited: Reed–Simon Vol. I Thm VII.7–VII.8 (spectral theorem, PVM form). The
docstring's own "Independence finding (recorded s736)" states the mismatch
precisely and correctly: `ProjectionValuedMeasure` requires `proj : Set ℝ →
OrthogonalProjection H` with `proj_inter` / `proj_iUnion_disjoint` over
**arbitrary** sets, while R–S VII.7–8 constructs a **Borel** PVM. At `T =`
multiplication by the coordinate on `L²[0,1]`, an all-sets representing PVM
would yield a total σ-additive singleton-vanishing extension of Lebesgue
measure to `𝒫([0,1])`, which contradicts Banach–Kuratowski (1929) under CH.

Two grades are stacked here, and only one is disclosed:
1. **all-sets vs Borel** — disclosed, correct.
2. **Riemann sampling vs spectral integral** — the conclusion is stated as
   convergence of `E.stepApprox (fun t => (t : ℂ)) n`, the same left-endpoint
   dyadic construction s800 refuted. Here it is *benign*: the symbol `t ↦ t`
   is continuous and `T` is bounded, so the sampling converges uniformly on
   the (compact) spectrum. Worth recording explicitly so that the benignity is
   known to depend on continuity of the symbol, not on the construction.

No new finding beyond the in-file record; the disclosure is accurate.

---

## 9. `tendsto_product_tfc_axiom` — GRADE-MISMATCH
`PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean:2905`

**Cited:** R–S Vol. I Thm VIII.5, described in-file as "functional calculus
multiplicativity: `(fg)(T) = f(T) g(T)` on appropriate domains", plus
Schmüdgen §5.3.

**Transcribed:** not multiplicativity at all, but a **convergence** claim —
`integralBounded (tfc f n * tfc g n) x → (integralUnbounded (f*g)).toFun x`
for measurable `f, g`.

**Why the difference matters.** The convergence claim is true at the *Borel*
grade (dominated convergence in the scalar spectral measure `μ_x`, with
dominating function `|fg| ∈ L²(μ_x)` supplied by `x ∈ D((fg)(T))`). But
`integralBounded` in this file is not a Borel integral: it is defined through
`stepApprox_convergence` (PVMIntegration.lean:3083), which consumes
`weighted_stepFun_L2_convergence` — the axiom **kernel-refuted in s800**. So
the objects the conclusion talks about are dyadic-Riemann limits totalised by
`limUnder`, and for measurable symbols those limits are exactly what s800
showed need not exist. The axiom is in the same class as
`integralBounded_indicatorBdd_tendsto_axiom` — which the 2026-08-06 audit
already flagged, naming *this* axiom as the same class (see
PVMIntegration.lean:4911).

The docstring's honesty about the *inner* lemma is exemplary (it records the
session-192 `h_uniform_cauchy` counterexample). The residual defect is that
the *outer* statement is presented as "a standard fact of spectral functional
calculus (R–S VIII.5)" when R–S VIII.5 is about a different object (the Borel
calculus) and a different assertion (multiplicativity, not truncation
convergence).

---

## 10. `integralBounded_indicatorBdd_tendsto_axiom` — GRADE-MISMATCH (disclosed)
`PhysProof/Analysis/UnboundedOperator/PVMIntegration.lean:4918`

**Cited:** R–S Vol. I Thm VIII.4 (domain-density), Birman–Solomyak §5.1.
**Claimed content:** `E({‖f‖ ≤ N}) ↑ E(ℝ) = I` strongly — PVM σ-additivity.
**Transcribed content:** `integralBounded E (indicatorBdd f N) x → x`, i.e.
the dyadic-Riemann limit of an **indicator function**.

The bridge between the two is "`integralBounded(1_S)` coincides with `E(S)`",
and that identification is precisely where Riemann sampling and Borel
integration part company: for `S` = the dyadic rationals, every left-endpoint
sample of `1_S` is `1` (so the step approximations march to `E(ℝ) = I`) while
`E(S) = 0` for any non-atomic `E`. That is the `weighted_stepFun_L2_convergence`
defect in indicator form.

The in-file **⚠ JUNK-ENTANGLED (2026-08-06 audit)** paragraph states this
correctly and says the statement is "neither provable nor refutable" because
`limUnder` totalises a diverging limit. Confirmed; no new finding. The
citation itself is the residual problem: R–S VIII.4 / Birman–Solomyak §5.1
support the σ-additivity claim, which is *not* the Lean statement.

---

## 11. `mathlib_debt_spectralMeasure_vanishes_off_spectrum` — GRADE-MISMATCH (citation)
`PhysProof/Targets/ItFromBitBridge.lean:467`

**Cited:** "Reed & Simon Vol. I, Thm VII.2", for the identity `supp(E) = σ(T)`
("⊆" direction).

**Three separate grade problems in the citation:**

1. **Bounded vs unbounded.** R–S Chapter VII is the spectral theory of
   **bounded** self-adjoint operators. The axiom's `T : UnboundedOperator H`.
   The unbounded PVM spectral theorem is Thm **VIII.6** in the same book
   (which this repo cites correctly elsewhere — ClampedIntegral.lean:829).
2. **Theorem number vs content.** R–S VII.2 is the Riesz–Markov step
   (existence/uniqueness of the scalar spectral measures `μ_ψ` with
   `⟨ψ, f(A)ψ⟩ = ∫ f dμ_ψ`). The support-equals-spectrum statement lives in
   §VII.3 (spectral projections), not VII.2. *(I could not confirm the exact
   numbering by web search; rated medium confidence.)*
3. **Internal inconsistency across the repo.** The same theorem number VII.2
   is used in `PVMIntegration.lean` (s800 record, line 1993) for "the Borel
   calculus, which the Reed–Simon citation actually describes", and here for
   `supp(E) = σ(T)`. These are different theorems; at most one attribution can
   be right. Worth reconciling in one pass.

**Mathematical content: true.** Since s771, `SpectralMeasure T hsa` carries
`represents : PVMRepresentsC T pvm` (ClampedIntegral.lean:735), a genuine tie,
so `E` is `T`'s spectral measure and not a free PVM. The arbitrary-set
quantification `∀ S ⊆ Ioo a b` is harmless: `proj_inter` gives `E(S) = E(S) ·
E(Ioo a b) = 0` once `E(Ioo a b) = 0`. So this is a citation defect, not a
false statement.

---

## 15. `multivariate_continuous_to_shallow_relu_uat_axiom` — GRADE-MISMATCH (citation)
`PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean:654`

**Lean statement (true).** Every continuous `f : ℝⁿ → ℝ`, every compact `K`,
every `ε > 0` admits a single-hidden-layer **ReLU** MLP within `ε` on `K`.

**Cited named referent.** "Cybenko 1989, Theorem 1" (docstring line 642) and,
in the section header, "Hornik 1991, Theorem 2".

**The mismatch.** Cybenko's Theorem 1 hypothesises a **continuous sigmoidal**
`σ`; sigmoidal means bounded, with `σ(t) → 0, 1` as `t → ∓∞`. ReLU is
unbounded and has neither limit, so Cybenko's Theorem 1 does not cover it.
Hornik 1991 Theorem 2 likewise assumes a **bounded** nonconstant activation.
Confirmed by web search: "Cybenko's 1989 result required the activation
function to be a bounded, continuous sigmoidal function … ReLU networks are
universal approximators because ReLU is not a polynomial, even though ReLU is
not bounded and not sigmoidal."

**The correct referent** is already in the reference list, third: Leshno–Lin–
Pinkus–Schocken 1993 (dense iff `σ` is not a polynomial), with Pinkus,
*Acta Numerica* 8 (1999) as the survey. Fix = promote reference 3 to the named
referent and demote Cybenko/Hornik to "the sigmoidal ancestors".

The Hahn-Banach + signed-Riesz discharge path described in the docstring does
work for ReLU on a **compact** `K` (the ramps are bounded there), so the plan
is sound; only the attribution is mis-graded.

---

## 16. `relu_discriminatory_axiom` — GRADE-MISMATCH (citation)
`PhysProof/Foundations/ComputableAnalysis/CybenkoLemma1.lean:215`

**Lean statement (true after the 2026-08-06 repair).** For a signed measure
`μ` on `ℝⁿ` with both Jordan parts supported in a compact `K`, if
`∫ relu(w·x+b) dμ = 0` for all `w, b` then `μ = 0`. The compact-support repair
is correct and its rationale (junk-value refutation of the unrestricted form)
is sound: on compact `K` the ramps are bounded, both Bochner integrals are
genuine, and the standard argument closes (for fixed `w`, `b ↦ ∫ (w·x + b)⁺ dμ`
is the double primitive of the pushforward `ν_w`; identically zero ⇒ `ν_w = 0`
for every `w` ⇒ all one-dimensional projections of `μ` vanish ⇒ `μ = 0`).

**The citation defect (two clauses).**
1. The module is named for "Cybenko 1989 Lemma 1", which reads "**any
   bounded, measurable sigmoidal** function is discriminatory" (confirmed by
   web search). ReLU satisfies neither adjective. Cybenko's Lemma 1 does not
   entail this statement.
2. The header (lines 127–130) asserts "The classical proof in Cybenko 1989
   §III uses Wiener's Tauberian theorem applied to the family
   `{relu(w · x + b)}_{b ∈ ℝ}`". This is false twice over: Cybenko §III
   applies Wiener's Tauberian theorem to bounded sigmoidal `σ`, and the
   theorem's `L¹`-closure hypothesis is unavailable for an unbounded ramp.
   Likewise "Hornik 1991 Theorem 1 uses Fourier analysis directly" — Hornik's
   Theorem 1 also assumes boundedness.

This is a "stated reason is false on execution" instance
(`project_stated_reasons_are_the_target`), not a false statement. Repair =
retitle the module's referent to Leshno et al. 1993 / the direct half-space
argument the docstring itself sketches (which is correct and is the actual
~150 LOC retirement path).

---

## 1. `berry_keating_operator_existence_axiom` — OVERSTRONG
`PhysProof/Targets/RiemannHypothesis.lean:446`

**Lean statement.** `BerryKeatingOperatorExistenceProperty` (line 380) unfolds
to
```
∃ (H : Type) … (_bk : BerryKeatingOperator H),
  ∀ (z : NontrivialZetaZero), z.val = (1/2 : ℂ) + (z.val.im : ℂ) * Complex.I
```
The `∀ z` clause mentions none of the existentially bound variables, so the
property is `(∃ H …, BerryKeatingOperator H) ∧ RH`.

**What the cited works prove.** Berry & Keating, *Nonlinearity* 12 (1999)
355–367 is a semiclassical **conjecture** about `H = xp`; Connes, *Selecta
Math.* 5 (1999) 29–106 gives a trace formula whose positivity would be
equivalent to RH; Hilbert–Pólya (1914) is folklore. **None of the three proves
either conjunct.** The docstring is explicit about this in its "Why iter-15
cannot retire this axiom" paragraph, which is honest.

**The two defects.**
1. **The docstring contradicts itself.** Line 402: "This axiom asserts exactly
   the Berry-Keating conjecture". Line 412: "This extra `reconstructsZero`
   conjunct **strictly strengthens** the Berry-Keating statement to the full
   Riemann Hypothesis". Both cannot hold. The second is right.
2. **The axiom's live content is RH alone.** The s711 correction (line 479)
   records that the existential half is provable without the axiom
   (`berryKeatingOperator_exists_diagonal`). Since `spectralBridge` (line 863)
   is `rw [hrec]; simp` from precisely the critical-line decomposition, and
   the axiom supplies `hrec` for free, anything downstream that instantiates
   this axiom has assumed RH and then "derived" it. That is the
   axiom-discharge shape (`docs/AXIOM-DISCHARGE-PROTOCOL.md` Step 5), even
   though `riemannHypothesis_conditional` correctly takes `hrec` as an
   explicit hypothesis rather than pulling the axiom.

**Recommendation.** Split: an axiom for the Berry–Keating/Hilbert–Pólya
*existence* claim (which is what the citations conjecture), and — if RH is
wanted as a hypothesis anywhere — a separately named `riemann_hypothesis_axiom`
so that no consumer can pick up RH while believing it picked up a spectral
realisation. Also delete or fix line 402.

---

## 4. `countEigsBelow_eq_spectrum_count` — FAITHFUL
`PhysProof/Foundations/ComputableAnalysis/FiniteDimSpectral.lean:587`

Cited Horn & Johnson Thm 4.5.7 (Sylvester's law of inertia) and Parlett Ch. 3;
the operative classical result is **Jacobi's theorem**: if all leading
principal minors `d₁, …, d_n` of a real symmetric `A` are non-zero, the number
of negative eigenvalues equals the number of sign changes in `(1, d₁, …, d_n)`.
Applied to `A = H − t·1`, and with `d_n = det(H − t·1) ≠ 0` forcing `t ∉
σ(H)`, `#{λ < t} = #{λ ≤ t}`, which is the Lean conclusion. The 2026-08-06
repair added exactly the hypothesis the classical statement carries, and the
docstring's account of the `diag(0,1), t = 0` countermodel and the two
positive-control `example`s (623, 637) are correct.

Empirical cross-check: 18 448 randomised instances (`n ≤ 5`, symmetric integer
matrices, rational `t`, exact fraction arithmetic) satisfying `hminors` — zero
mismatches. Note the file's `signChanges` clause `(a = 0 ∧ b ≠ 0)` is
inoperative under `hminors`, so the Lean function reduces to the classical
sign-change count there.

---

## 5. `hermitian_eigenvalues₀_continuous` — FAITHFUL
`PhysProof/Foundations/ComputableAnalysis/NeuralGapDetection.lean:187`

Cited Bhatia Thm VI.2.1 / Kato II §5 / Horn–Johnson Thm 4.3.1: Weyl's
perturbation inequality `|λₖ(A) − λₖ(B)| ≤ ‖A − B‖_op` **in the ordered
indexing**. `Matrix.IsHermitian.eigenvalues₀` is Mathlib's antitone-sorted
indexing, which is the indexing Weyl's inequality is stated for — this is the
grade that would break if `eigenvalues` (which routes through `Classical.choice`)
had been used instead, and the docstring is explicit that `eigenvalues₀` was
chosen for exactly that reason. Continuity is asserted w.r.t. the subtype
topology induced from `Matrix (Fin n) (Fin n) ℝ = Fin n → Fin n → ℝ`
(product topology); norm-equivalence in finite dimensions makes
`‖·‖_op`-Lipschitz ⇒ product-continuous. Hypothesis-by-hypothesis match.

---

## 6. `nelson_analytic_vector_ess_self_adjoint_axiom` — FAITHFUL
`PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean:239`

Cited Nelson 1959 / R–S Thm X.39. Checks performed:

* **Linearity.** `UnboundedOperator` (Basic.lean:169) bundles `toFun : domain
  →ₗ[ℂ] H` and `domain_dense`. Nelson needs both; both are present. (Had
  `toFun` been a bare function, the axiom would have been false.)
* **Analytic vector.** `AnalyticOrbit` (189) supplies `seq 0 = x`, `seq n ∈
  domain`, `T (seq n) = seq (n+1)`, and `Summable (‖seq n‖·r^n/n!)` for some
  `r > 0` — exactly `x ∈ ⋂ₙ D(Tⁿ)` with `Σ ‖Tⁿx‖ tⁿ/n! < ∞`. No weakening.
* **Density grade.** R–S X.39 asks for a **total** set of analytic vectors;
  the Lean hypothesis is `Dense (analyticVectorSet T)`, which is stronger
  (dense ⇒ total). So the axiom is *weaker* than the cited theorem — the safe
  direction. (The two coincide anyway, since analytic vectors form a subspace.)
* **Conclusion grade.** `IsEssSelfAdjoint` (Adjoint.lean:348) = "there is a
  closed minimal extension and it is self-adjoint", with `IsSelfAdjoint` the
  genuine `D(T) = D(T*)` + agreement pair (Adjoint.lean:330), not merely
  symmetric. Correct notion.

---

## 8. `stones_theorem_bijection_nontrivial_axiom` — FAITHFUL (one vacuous conjunct)
`PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean:2955`

Cited Stone, *Ann. Math.* 33 (1932); R–S Vol. I Thm VIII.8; Schmüdgen Thm 6.1.
The grade that matters most here is **strong vs norm continuity** — if
`StronglyContUnitaryGroup` had demanded norm continuity the bijection would be
false (norm-continuous ⟺ bounded generator). It does not: line 260 is
`strong_continuity : ∀ (x : H), Continuous (fun t => (U t).toClm x)`, the
correct per-vector grade. `IsSelfAdjoint` is the genuine notion (not
symmetric), the group law and `U 0 = 1` are present, and `generator` (273) is
the standard `lim_{t→0} (U(t)x − x)/(it)` with the punctured-neighbourhood
filter. The `¬ Subsingleton H` gate only weakens the axiom (the trivial case
is proved separately). Conjunct 2, `∀ A, (Φ A).generator = A.val`, is the
Stone correspondence itself; combined with `Φ : ≃` it is exactly existence +
uniqueness.

**Note (not a citation defect).** Conjunct 1, `∀ G, (Φ.symm G).val.IsSelfAdjoint`,
is `(Φ.symm G).property` — the subtype's own field. It carries zero content
and is provable by `fun G => (Φ.symm G).2` from the bare `∃ Φ`. Harmless, but
it inflates the apparent strength of the property and should be dropped or
annotated.

---

## 13. `cameron_martin_withDensity_axiom` — FAITHFUL (one caveat)
`PhysProof/Analysis/FunctionalIntegral/GaussianMeasure.lean:781`

**Statement:** `μ.measure.map (· + μ.covariance k) = μ.measure.withDensity
(cameronMartinDensity μ k)`, with `cameronMartinDensity μ k x = exp(⟨k,x⟩ −
⟨k,m⟩ − ½⟨k,Ck⟩)`.

Verified against the cited Cameron–Martin (1944) / Bogachev Thm 2.6.1 by
direct 1-D computation. With `μ = N(m, σ²)`, `C = σ²`, `h = Ck = σ²k`:
`map (·+h) μ = N(m + σ²k, σ²)`, and

`dN(m+σ²k,σ²)/dN(m,σ²)(x) = exp(k(x−m) − σ²k²/2) = exp(⟨k,x⟩ − ⟨k,m⟩ − ½⟨k,Ck⟩)`.

Direction, sign and the `C k` (not `k`) translation all match. `Measure.map
(·+Ck)` is the pushforward, so `(map T μ)(A) = μ(A − Ck)`, the correct
translate.

**Is `μ` genuinely Gaussian?** Yes — the structure (542) carries
`isProbability`, `charFunction : GaussianCharFunctionHolds mean covariance
measure` (the literal `charFun μ ξ = exp(i⟨ξ,m⟩ − ⟨ξ,Cξ⟩/2)`), and `mgf`
(integrability + `E[e^{⟨k,·⟩}] = exp(⟨k,m⟩ + ½⟨k,Ck⟩)`). Since s346 iter 18
the `charFunction` field has no default, so every constructor supplies a real
witness. This is not the "decorative parameter" shape.

**Caveat (named, not a refutation).** There is no separability / Radon
hypothesis on `H`. Bogachev's Thm 2.6.1 is stated for **Radon** Gaussian
measures on locally convex spaces, and "characteristic function determines the
measure" needs separability (or Radon-ness) in general. On a non-separable
`H` with `BorelSpace H`, the inference "charFun + mgf ⇒ Gaussian ⇒
Cameron–Martin" is not automatic. Adding `[SecondCountableTopology H]` or a
`IsRadonMeasure` field would close the gap at zero cost to every current
consumer.

---

## Cross-cutting observations

1. **The `weighted_stepFun_L2_convergence` defect has three siblings, not
   one.** `tendsto_product_tfc_axiom` (#9),
   `integralBounded_indicatorBdd_tendsto_axiom` (#10), and — benignly —
   `spectralPVM_exists_axiom` (#7) all state their conclusions in terms of
   left-endpoint dyadic sampling while citing Borel-grade sources. #7 is safe
   only because its symbol `t ↦ t` is continuous; that is a property of the
   instance, not of the construction, and deserves to be said out loud.

2. **"Follows from `<axiom X>`" survives `<axiom X>`'s repair.** The
   2026-08-06 repair of `countEigsBelow_eq_spectrum_count` added a hypothesis;
   the two corollary axioms whose docstrings say they follow from it were
   left unhypothesised, and are false. A mechanical check — *"when an axiom
   gains a hypothesis, re-derive every declaration whose docstring names it"* —
   would have caught both.

3. **A structure with no physical fields cannot carry a physical theorem.**
   `OrthogonalizingEvolution` (#14) is the sharpest case in the slice: the
   citation is impeccable and the transcription is a universally quantified
   arithmetic falsehood. The class marker is "the structure's fields are all
   scalars, and the cited theorem's hypotheses relate objects that are not
   among them."

4. **Reference numbering should be reconciled once.** Reed–Simon Vol. I
   Thm VII.2 is currently cited in this repo for two mutually incompatible
   contents (the Borel calculus, and `supp(E) = σ(T)`), and Chapter VII
   (bounded) citations are attached to unbounded-operator statements in at
   least one place (#11). A single pass over R–S citations against a physical
   copy would settle it.
