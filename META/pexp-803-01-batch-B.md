# pexp-803-01 batch B — docstring factual audit (10 sites)

Date: 2026-08-09 · Read-only audit; no repo file edited except this report.

Method: every checkable claim in each block was traced to its source — repo
declarations by `grep`/`Read`, Mathlib lemmas in `.lake/packages/mathlib/`,
published theorems by fetching the actual book/paper text, numeric values by
recomputation from the cited constants, project self-claims against `.sorry-db`
and `git`.

## Summary

| # | Site | Verdict | Load-bearing finding |
|---|------|---------|----------------------|
| 1 | `PhysProof/Algebra/LieGroup/CompactSimple.lean:1125` | ACCURATE | def shape, θ=0 identity, degeneracy note, Golub & Van Loan §5.1 all check out |
| 2 | `PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean:173` | ACCURATE | field list matches; Reed–Simon X.39 verified verbatim as Nelson's analytic-vector theorem |
| 3 | `PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean:5410` | ACCURATE | Kronecker identity is mathematically true; cited sibling lemma + s575 provenance confirmed |
| 4 | `PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean:645` | **DEFECTIVE** | Reed & Simon Vol. I **Thm VIII.7(a)** states unitarity + the group law, *not* generator/group commutation |
| 5 | `PhysProof/Foundations/Metatheory/AwarenessRevElephantBridge.lean:210` | ACCURATE | four §4 negative propositions, V4.0 retraction, `rfl`/definitional claim all confirmed |
| 6 | `PhysProof/Foundations/QuantumDarwinism/SpectrumBroadcast.lean:491` | **DEFECTIVE** | Le & Olaya-Castro (2019) has no "Theorem 1"; its one theorem is an **exact iff**, not an `O(√ε+√δ)` trace-distance bound |
| 7 | `PhysProof/Physics/QFT/Axioms/CPTTheorem.lean:1962` | **DEFECTIVE** | "32 logged attempts, **sessions 153**–796" — the attempt log's earliest record is **session 145**; nothing is logged at 153 |
| 8 | `PhysProof/Physics/QFT/Constructive/ContinuumLimit.lean:199` | ACCURATE | modelling description matches the structure; Jaffe–Witten 2000 + Balaban CMP 1984–1989 both check out |
| 9 | `PhysProof/Physics/Quantum/HarmonicOscillator.lean:1134` | ACCURATE | Mathlib lemma exists and states exactly the claimed IBP identity; all four strategy steps match the proof |
| 10 | `PhysProof/Validation/SolarComputeTest.lean:177` | ACCURATE | 3.6 × 10⁸² recomputes from the stated constants; Casini arXiv:0804.2182 verified |

**Counts: 7 ACCURATE · 3 DEFECTIVE · 0 UNCHECKABLE.**

---

## Site 1 — `PhysProof/Algebra/LieGroup/CompactSimple.lean:1125` (`givensRotation`)

### Claims extracted

1. `givensRotation p q θ` is "the identity matrix modified at entries (p,p),
   (p,q), (q,p), (q,q) to contain the 2×2 rotation [[cos θ, −sin θ], [sin θ, cos θ]]".
2. "When θ = 0, this equals the identity matrix."
3. "When p = q, the definition degenerates but is unused (we always require p ≠ q)."
4. "Reference: Golub & Van Loan, *Matrix Computations*, §5.1."

### Checks

1. Against the definition at lines 1133–1140: `i = p ∧ j = p ↦ cos θ`,
   `i = p ∧ j = q ↦ -(sin θ)`, `i = q ∧ j = p ↦ sin θ`, `i = q ∧ j = q ↦ cos θ`,
   `i = j ↦ 1`, else `0`. Entry-for-entry match with the quoted 2×2 block
   (row index `i`, column index `j`). **Holds.**
2. `givensRotation_zero` (line 1143) is a proved `@[simp]` theorem
   `givensRotation p q 0 = 1`, stated for arbitrary `p q`. **Holds** (and holds
   even in the degenerate `p = q` case, since the first branch fires and gives
   `cos 0 = 1`).
3. Degeneracy: with `p = q` the four block branches collapse to one, so the
   matrix is `I` with entry `(p,p)` replaced by `cos θ` — not orthogonal unless
   `cos θ = ±1`. Correctly described as degenerate. "Unused": `grep` shows
   `givensRotation` occurs **only** in this file (lines 1133–1300). The two
   lemmas stated without a `p ≠ q` hypothesis (`givensRotation_zero`,
   `givensRotation_continuous`) are consumed only inside `givensRotation_det`
   and `givensRotationPath`, both of which carry `hpq : p ≠ q`; the SO(n)-valued
   wrappers `givensRotationSO` (1263) and the path (1279) require `hpq`. No
   consumer instantiates `p = q`. **Holds** as a usage claim.
4. Golub & Van Loan, *Matrix Computations*: from ed. 2 onward §5.1 is
   "Householder and Givens Transformations/Matrices"; in the 4th ed. (2013)
   Givens rotations are §5.1.8. The un-editioned "§5.1" is correct for the
   editions in which Givens rotations sit in Chapter 5. **Holds.**
   (Only the 1st edition puts Givens transformations at §3.4; the citation does
   not name that edition.)

### Verdict: **ACCURATE**

---

## Site 2 — `AnalyticVector.lean:173` (`AnalyticOrbit` structure docstring)

### Claims extracted

1. The structure's four data/law components: `seq 0 = x`; every `seq n ∈ D(T)`;
   `T (seq n) = seq (n+1)`; `∑ ‖seq n‖ tⁿ/n!` summable for some positive
   `t = radius`.
2. "This is the standard 'analytic vector' data of Nelson 1959 / Reed–Simon X.39."

### Checks

1. Against `structure AnalyticOrbit` (lines 189–204): fields `seq_zero`,
   `seq_in_domain`, `seq_step`, `radius` + `radius_pos`, and
   `series_summable : Summable (fun n => ‖seq n‖ * radius ^ n / (n ! : ℝ))`.
   Four-for-four match, including the "for some positive t" reading (the radius
   is a field with `0 < radius`). Since `seq 0 = x` and `T (seq n) = seq (n+1)`,
   `seq n = Tⁿ x`, so the summability condition is literally
   `∑ ‖Tⁿ x‖ radiusⁿ / n! < ∞`. **Holds.**
2. Verified against the primary source. Reed & Simon, *Methods of Modern
   Mathematical Physics I*… — specifically Vol. **II**, §X.6 (OCR text obtained
   from archive.org item `methods-of-modern-mathematical-physics-2-simon-reed`):

   > *Definition.* … A vector φ ∈ C^∞(A) is called an **analytic vector** for A
   > if ∑ ‖Aⁿφ‖ tⁿ/n! < ∞ for some t > 0.
   >
   > **Theorem X.39 (Nelson's analytic vector theorem)** Let A be a symmetric
   > operator on a Hilbert space ℋ. If D(A) contains a total set of analytic
   > vectors, then A is essentially self-adjoint.

   X.39 is indeed Nelson's analytic-vector theorem, and the definition R&S give
   is exactly the data the structure bundles. Nelson 1959 (*Analytic vectors*,
   Ann. of Math. 70) is the correct origin. **Holds.**

Note (not part of the graded block, recorded for the caller): the *file header*
at lines 136–142 refers to Stone's theorem as living in
`Analysis/UnboundedOperator/StoneTheorem.lean`; the actual file is
`StonesTheorem.lean` (there is no `StoneTheorem.lean` in that directory). That
is a separate block from site 2 and was not graded here.

### Verdict: **ACCURATE**

---

## Site 3 — `AnalyticVector.lean:5410` (`AnalyticOrbit.expCoeff_antidiagonal_sum`)

### Claims extracted

1. The displayed identity `∑_{n ∈ range(k+1)} conj((it)ⁿ/n!) · ((it)^(k−n)/(k−n)!) = δ_{k,0}`.
2. "every anti-diagonal `k ≥ 1` cancels (this session's `expCoeff_antidiagonal_sum_eq_zero`)".
3. "the `k = 0` anti-diagonal contributes `conj(a₀)·a₀ = conj(1)·1 = 1`".
4. Proof description: `k = 0` by the single-term range-1 sum; `k ≠ 0` by
   `expCoeff_antidiagonal_sum_eq_zero`.
5. Provenance tag "(s575, ST-A3 Nelson Step 5 …)"; "Charter Layer 1".

### Checks

1. Mathematically true, and it is the statement of the lemma at 5432–5436.
   Independent derivation: `conj((it)ⁿ) = (−it)ⁿ = (−1)ⁿ (it)ⁿ` (t real, so
   `conj ↑t = ↑t`, `conj I = −I`), hence the sum equals
   `(it)^k ∑ₙ (−1)ⁿ/(n!(k−n)!) = ((it)^k/k!) ∑ₙ (−1)ⁿ C(k,n) = ((it)^k/k!)(1−1)^k`,
   which is 0 for `k ≥ 1` and 1 for `k = 0`. **Holds.**
2. `AnalyticOrbit.expCoeff_antidiagonal_sum_eq_zero` exists at line 5385 with
   exactly that conclusion (`= 0` under `hk : k ≠ 0`). **Holds.**
3. At `k = 0` the range is `{0}` and the term is `conj(1)·1 = 1`. **Holds.**
4. Proof body (5437–5440) is `by_cases hk : k = 0` → `simp [Finset.sum_range_one]`;
   else `rw [if_neg hk]; exact …_eq_zero t k hk`. Description matches. **Holds.**
5. `git log -S"expCoeff_antidiagonal_sum" -- AnalyticVector.lean` shows the
   lemma landing in commits `64d4d3f4e` / `a9fcfbb50` / `a5736c885`, all titled
   "s575 ST-A3 …". **Holds.** `docs/YANG-MILLS-CONSTRUCTION.md:72` — "Layer 1 —
   Functional analysis foundations … Stone's theorem" — matches the Layer-1 tag.
   **Holds.**

The "significance" paragraph (the N → ∞ double sum collapsing to
`⟨x, seq 0⟩ = ‖x‖²`) is motivational rather than a claim about an external
source; it is internally consistent (`seq 0 = x`, and the regrouping
`⟨Tⁿx, Tᵐx⟩ = ⟨x, T^{n+m}x⟩` is the symmetric-operator step the file works in).

### Verdict: **ACCURATE**

---

## Site 4 — `StonesTheorem.lean:645` (`generator_commutes_value`) — DEFECTIVE

### Claims extracted

1. "The generator commutes with the group: A(U(s)x) = U(s)(Ax) for x ∈ D(A)."
2. "Combined with `generator_domain_invariant`, this says … AU(s) = U(s)A on D(A)."
3. "The proof uses the same commutation of difference quotients as
   `generator_domain_invariant`, combined with uniqueness of limits."
4. **"Reference: Reed & Simon Vol. I, Theorem VIII.7(a)."**

### Checks

1. Matches the theorem statement at 656–659. **Holds.**
2. `generator_domain_invariant` exists at line 628 with the stated conclusion.
   **Holds.**
3. Proof body uses the same `heq` difference-quotient commutation and closes
   with `tendsto_nhds_unique`. **Holds.**
4. **FALSE.** Verified against the book text (archive.org item
   `methods-of-modern-mathematical-physics-1-simon-reed`, the revised/enlarged
   edition — it contains the "Supplement to VIII.8"), §VIII.4 "Stone's theorem":

   > **Theorem VIII.7** Let A be a self-adjoint operator and define U(t) = e^{itA}.
   > Then
   > **(a)** For each t ∈ ℝ, U(t) is a unitary operator and U(t + s) = U(t)U(s)
   > for all s, t ∈ ℝ.
   > (b) If φ ∈ ℋ and t → t₀, then U(t)φ → U(t₀)φ.
   > (c) For ψ ∈ D(A), (U(t)ψ − ψ)/t → iAψ as t → 0.
   > (d) If lim_{t→0} (U(t)ψ − ψ)/t exists, then ψ ∈ D(A).
   >
   > (Theorem VIII.8 is Stone's theorem: "Let U(t) be a strongly continuous
   > one-parameter unitary group on a Hilbert space ℋ. Then there is a
   > self-adjoint operator A on ℋ so that U(t) = e^{itA}.")

   Part **(a)** is unitarity plus the group law. It says nothing about
   `A U(s) = U(s) A` or about domain invariance. Theorem VIII.7 as a whole is
   also stated in the opposite direction from the Lean theorem (R&S start from a
   self-adjoint `A` and define `U(t) = e^{itA}`; the Lean theorem starts from an
   abstract `StronglyContUnitaryGroup` and takes its generator).

   Corroborating usage: arXiv:2201.10205 App. A cites `[Reed–Simon I, Theorem
   VIII.7]` for `U(t)D(H) ⊂ D(H)` and `H U(t)ψ₀ = U(t)Hψ₀` — i.e. even authors
   who read the commutation out of VIII.7 cite the theorem *without* a part
   letter; the letter **(a)** is specifically the wrong sub-item.

**Collateral (not one of the ten sites):** `generator_domain_invariant`
(StonesTheorem.lean:614–627) carries the identical "Reed & Simon Vol. I, Theorem
VIII.7(a)" citation and is wrong in the same way.

### Verdict: **DEFECTIVE** — the source's part (a) says something different from
what the block attributes to it.

---

## Site 5 — `AwarenessRevElephantBridge.lean:210` (`P_to_Q_partial_closure_via_awareness`)

### Claims extracted

1. "`IsAware ε` *entails no phenomenal property* and claims no rank on a
   consciousness scale (see the four negative propositions in `Papers/awareness/` §4
   and the docstring of `Awareness.Core.IsAware`)".
2. "the awareness paper's V4.0 retired the earlier 'strictly weaker' ordering
   phrasing, since only non-entailment was ever proved".
3. "Proof: `rfl` — `IsAware S ε` is *defined* as the conjunction `A1 ∧ A2 ∧ A3 ∧ A4`,
   so the ↔ is definitional."

### Checks

1. `Papers/awareness/main.tex` (abstract, and §4 Remark at line 273) states
   "the four conditions entail no phenomenal property (**Propositions 4.3–4.6**;
   in Lean, per-marker underdetermination theorems …)". That is exactly four
   negative propositions, in §4. **Holds.**
   `PhysProof/Foundations/Awareness/Core.lean`, docstring of `IsAware`
   ("Definition 4.2 (AWARENESS)"), reads: "The property entails no phenomenal
   property and claims no rank on a consciousness scale … the §4 negative
   propositions: AWARENESS ⇏ consciousness / sentience / moral patienthood /
   intentional agency." **Holds.**
2. `Papers/awareness/main.tex:576` (Appendix E, "Version 4.0 — 2026-07-05"):
   "*Strictness retraction.* 'AWARENESS is strictly weaker than phenomenal
   consciousness' … asserted an ordering of which only one half — non-entailment
   — was ever proved … All ordering language is retired". Same text in
   `index.html:118`/`806` and `README.md:25`. **Holds.**
3. `Core.lean:249–253`:
   `def IsAware (ε : ℝ) : Prop := AlphabetizationClosure S ∧ ThermodynamicGrounding S ∧ HonestlyClassifies S ∧ EmpiricallyAnchored S ε`
   — same four conjuncts in the same order as the theorem's RHS (205–207), and
   the proof body is `by rfl`. **Holds.**

The remaining sentence ("the sharpest reduction-lemma of the four: no
information-preserving simplification remains") is an evaluative remark with no
external referent; it does not carry a checkable claim.

### Verdict: **ACCURATE**

---

## Site 6 — `SpectrumBroadcast.lean:491` (`strong_qd_implies_approx_sbs`) — DEFECTIVE

### Claims extracted

1. Headline: "**Strong QD + strong independence ≈ SBS (Le & Olaya-Castro 2019).**"
2. Content: if for each of m disjoint fragments (1) `I(S:Fₖ) ≥ (1−δ)S(ρ_S)` and
   (2) `δ(S|Fₖ) ≤ ε`, then the joint state is `O(√ε + √δ)`-close in **trace
   distance** to an SBS state — "the approximate converse".
3. "Reference: Le & Olaya-Castro (2019), **Theorem 1**." (repeated in the
   trailing `-- REFERENCE:` comment at line 516).
4. In-repo: "the same pattern as `CausalSetDeterminesGeometry` in
   `Pregeometry/CausalSet.lean`".
5. Earlier version "concluded only `∃ C, 0 < C ∧ C ≤ √ε + √δ`" and was flagged
   by the source audit.

### Checks

3./2./1. Fetched the paper (T. P. Le & A. Olaya-Castro, *Strong Quantum
Darwinism and Strong Independence are Equivalent to Spectrum Broadcast
Structure*, **Phys. Rev. Lett. 122, 010403 (2019)**; text from the UCL Discovery
copy of the published PDF). The paper contains exactly **one** theorem, and it
is unnumbered:

> **Theorem.**—A state ρ_SF has spectrum broadcast structure **if and only if**
> it satisfies strong quantum Darwinism and has strong independence.

with

> *Definition: strong quantum Darwinism.* … `I(S:F) = I_acc(S:F) = χ(S_Π:F) = H(S)`
>
> *Definition: strong independence.* … `I(E_j : E_k | S) = 0 ∀ j ≠ k`

plus Corollary 1 (SQD ⟺ bipartite SBS) and Corollary 2 (SQD ⟺ objectivity).

Clause by clause against the docstring:
- There is **no "Theorem 1"** in the paper. **FALSE label.**
- The theorem is an **exact biconditional**, not an approximation. The docstring's
  conclusion (`O(√ε+√δ)`-closeness in trace distance) appears nowhere in the
  theorem. **FALSE.**
- The hypotheses do not match: the paper requires the *exact* chain of equalities
  `I(S:F) = I_acc = χ(S_Π:F) = H(S)` plus vanishing conditional mutual
  information between subenvironments — not `I(S:Fₖ) ≥ (1−δ)S(ρ_S)` and
  `δ(S|Fₖ) ≤ ε`. **FALSE.**
- The headline names "strong independence" but the enumerated hypotheses (1)–(2)
  contain no independence condition at all; item (2) is a low-discord condition.
  Internally inconsistent as well.
- The only `√`-type geometric bound the paper mentions is quoted from
  **Mironowicz et al.** (its ref. [40], Eq. 12–13), not proved as its theorem.

For completeness I also checked the neighbouring attribution the file leans on:
Horodecki, Korbicz & Horodecki, *Quantum origins of objectivity*,
PRA 91, 032122 (2015) = arXiv:1312.6588. Its **Theorem 1** reads: "Assume that a
system undergoes a full decoherence. Then the appearance of a spectrum broadcast
structure is a necessary and sufficient condition for objectivity in the sense of
Definition 1" (with `Objective Existence ⇐ SBS` and
`Objective Existence + Strong Independence ⇒ SBS`). So the `√ε+√δ` statement is
not HKH Theorem 1 either — the docstring's attribution has no home in either
cited paper.

4. `opaque CausalSetDeterminesGeometry : Prop` exists at
   `PhysProof/Foundations/Pregeometry/CausalSet.lean:302`, discharged by
   `axiom order_plus_number_eq_geometry` at line 314 — the same opaque-Prop +
   axiom idiom. **Holds.**
5. Not independently checked against git (an internal audit-history claim); it is
   not the basis of the verdict.

### Verdict: **DEFECTIVE** — the block attributes to Le & Olaya-Castro (2019)
"Theorem 1" a numbered, approximate, trace-distance statement that the paper does
not contain; the paper's single theorem is an exact iff with different hypotheses.

---

## Site 7 — `CPTTheorem.lean:1962` (`cpt_preserves_mass_gap`) — DEFECTIVE

### Claims extracted

1. Statement paraphrase (window/domain/norm) and the physics gloss
   ("the lightest glueball (0⁺⁺) is C-even and self-conjugate under CPT").
2. Proof narrative, steps 1–5, naming: `Continuous.ext_on` density extension;
   the s799 field `translations_generated` giving a `StronglyContUnitaryGroup G`
   with `G.U t = U(t·e₀,1)` and `G.generator = P₀` via two-sided extension +
   `UnboundedOperator.ext`; `AntiunitaryInvolution.commutes_generator`;
   `AntiunitaryInvolution.spectralMeasureB_conjProj_fixed` +
   `spectralMeasureB_subsingleton` (via the s771/s797 `represents` tie);
   `cpt_preserves_mass_gap_of_conjPVM_fixed` composing
   `cpt_preserves_mass_gap_of_pvm_commutes`.
3. History: "before session 647 this theorem concluded only domain and norm
   preservation while its name claimed the spectral statement (audit finding 37);
   it was strengthened and reopened as an honest sorry."
4. **"It stood as the most-attempted wall in the project (32 logged attempts,
   sessions 153–796)."**
5. "the s655 blocker record named three independent fields with no data path";
   "the path was landed as data in s771 (`represents` tie) and s799
   (`translations_generated`)"; "the s720 diagonal instance
   (`diag_window_stability`) rehearsed every step of this argument".
6. "**Reference:** Streater & Wightman, *PCT, Spin and Statistics*, Thm 4-4".

### Checks

1. Matches the theorem statement at 2013–2039. The 0⁺⁺ glueball has
   J^PC = 0^{++}, hence C = +1 (C-even) and is a neutral flavourless
   self-conjugate state. **Holds.**
2. All named declarations exist and sit where claimed:
   - `WightmanAxioms.lean:586` `translations_generated : ∀ (μ : Fin 4), ∃ (G : StronglyContUnitaryGroup H), (∀ t, (G.U t).toClm = poincareRep ((Pi.single μ t), 1)) ∧ G.generator.IsExtensionOf (energyMomentumOp μ) ∧ (energyMomentumOp μ).IsExtensionOf G.generator`
     — exactly "`G.U t = U(t·e_μ,1)`" plus the two-sided extension the docstring
     says is closed with `UnboundedOperator.ext` (proof line 2062–2064 does
     precisely that). **Holds.**
   - `AntiunitaryBorelConjugation.lean:254` `theorem commutes_generator` inside
     `namespace AntiunitaryInvolution` (86/93/310). **Holds.**
   - `AntiunitaryBorelConjugation.lean:235` `spectralMeasureB_conjProj_fixed`. **Holds.**
   - `BorelSpectralMeasure.lean:172` `spectralMeasureB_subsingleton`. **Holds.**
   - `CPTTheorem.lean:1925` `cpt_preserves_mass_gap_of_conjPVM_fixed`, whose body
     calls `cpt_preserves_mass_gap_of_pvm_commutes` (1853). **Holds.**
   - `DiagonalCPTInstance.lean:345` `diag_window_stability`. **Holds.**
   - Proof step 1 uses `Continuous.ext_on qft.domain_dense …` at 2058. **Holds.**
3. Corroborated by `git show df4022966` (the audit-execution commit): the
   pre-audit theorem concluded `Θ.toFun v ∈ commonDomain ∧ ‖Θ.toFun v‖ = ‖v‖`
   with body `⟨hΘ_domain v hv, Θ.preserves_norm v⟩`, and the commit strengthens
   it to the three-conjunct form, disables `assert_no_sorry`, and adds
   "reopened honestly in session 647, audit finding 37". **Holds.**
4. **FALSE.** `.sorry-db` record for `cpt_preserves_mass_gap` has
   `attempts = 33` with `attempt_history` sessions
   `[145, 655, 672×19, 711, 714, 715, 716×2, 717, 718, 719, 720, 736, 796, 799]`.
   - The earliest logged attempt is **session 145** (`[1] ✓ session 145 (from
     journal)`), not 153. **Nothing at all is logged at session 153**, and the
     earliest journal file mentioning the declaration is `JOURNAL/session-142.md`
     (then `session-145.md`); `JOURNAL/session-15*.md` contain no mention.
   - The alternative reading that drops the s145 record gives 31 attempts
     spanning 655–796 — still not "153".
   - "32 logged attempts" is defensible in the past tense (32 records existed
     before the s799 closing attempt; there are 33 today), so the count is not
     the defect; the **session range is**.
   - Secondary caveat on the same sentence: "the most-attempted wall in the
     project" is at best a tie —
     `haagKastler_is_lcqft_on_minkowski_unconditional` also has 33 attempts today
     and also had 32 before s799.
5. Attempt `[2] session 655` in the log reads verbatim: "WightmanTheory carries
   poincareRep, energyMomentumOp, spectralMeasureH as independent fields with NO
   Stone-theorem bridge …". The s771 `represents` tie and the s799
   `translations_generated` field are both documented in the module metadata of
   `BorelSpectralMeasure.lean` / `AntiunitaryBorelConjugation.lean`. **Holds.**
6. **Not resolved.** I could not obtain the text of Streater & Wightman (the
   archive.org copy `pctspinstatistic0000stre` is lending-restricted — 401 on the
   DjVu/hOCR text and on the search-inside endpoint; dokumen.pub is
   Cloudflare-gated; HathiTrust returned 403). What I *could* verify, from the
   publisher's preview PDF containing the full table of contents
   (`api.pageplace.de/preview/DT0400.9781400884230_A27168837/…`), is the chapter-4
   sectioning:

   > 4-1. The Global Nature of Local Commutativity · 4-2. Properties of the
   > Polynomial Algebra of an Open Set · **4-3. The PCT Theorem** (p. 142) ·
   > **4-4. Spin and Statistics** (p. 146) · 4-5. Haag's Theorem and Its
   > Generalizations · 4-6. Equivalence Classes of Local Fields

   So §4-4 is *Spin and Statistics*, not PCT. Whether S&W number theorems
   section-aligned or chapter-sequentially decides whether "Thm 4-4" lands in the
   PCT section, and I could not establish that. Recorded as a flag, not as the
   basis of the verdict. Worth noting that the repository is internally
   inconsistent here: the same file's reference block at
   `CPTTheorem.lean:185` and the `.sorry-db` record for this very declaration
   both say **"Streater & Wightman, Thm 4-3, property (2)"**, while line 177 uses
   Thm 4-3 for `cpt_theorem` and line 181 uses Thm 4-4 for a different
   declaration.

### Verdict: **DEFECTIVE** — "sessions 153–796" does not match the attempt log it
describes (earliest logged attempt: session 145; no session-153 record under any
reading). The S&W "Thm 4-4" citation is separately unverified and internally
contradicted elsewhere in the same file.

---

## Site 8 — `ContinuumLimit.lean:199` (`SchwingerFamily`)

### Claims extracted

1. "The Schwinger n-point function S_n(x_1,…,x_n; a) at lattice spacing a is
   computed from the Euclidean path integral on the lattice."
2. "We model the Schwinger functions abstractly as real-valued functions of the
   lattice spacing (the dependence on the insertion points x_i is suppressed…)".
3. "Reference: Jaffe & Witten, Clay Millennium Problem Statement (2000);
   Balaban, Commun. Math. Phys. (1984-1989)."

### Checks

1. Standard and correct description of lattice Schwinger functions.
2. Against the declaration at 213–215:
   `structure SchwingerFamily where atSpacing : ℝ → ℝ` — a single real-valued
   function of the spacing, with no insertion-point argument. The prose matches
   the declaration exactly, including the explicit disclosure that the `x_i`
   dependence is suppressed. **Holds.**
3. Jaffe & Witten, *Quantum Yang–Mills Theory*, the official Clay Millennium
   problem description, is dated 2000 (claymath.org PDF). **Holds.**
   Balaban's Communications in Mathematical Physics series spans exactly
   1984–1989: "Propagators and renormalization transformations for lattice gauge
   theories I/II", CMP 95 (1984) 17 and CMP 96 (1984) 223; "Averaging operations
   for lattice gauge theories", CMP 98 (1985) 17; "Ultraviolet stability of
   three-dimensional lattice pure gauge field theories", CMP 102 (1985) 255;
   "Renormalization group approach to lattice gauge field theories I", CMP 109
   (1987) 249; "II. Cluster expansions", CMP 116 (1988) 1; "Convergent
   renormalization expansions", CMP 119 (1988) 243; "Large field renormalization
   I/II", CMP 122 (1989) 175 / 355. **Holds.**

### Verdict: **ACCURATE**

---

## Site 9 — `HarmonicOscillator.lean:1134` (`creation_annihilation_L2_adjoint`)

### Claims extracted

1. "⟨φ_m, a† φ_n⟩ = ⟨a φ_m, φ_n⟩".
2. "The proof reduces to showing ∫ φ_m · (deriv φ_n) = − ∫ (deriv φ_m) · φ_n,
   **which is Mathlib's `integral_mul_deriv_eq_deriv_mul_of_integrable`**."
3. Strategy steps 1–4: drop conjugation via `hermiteFunction_conj`; unfold
   creation/annihilation and simplify `I·(−I·z) = z`; the `x·φ_m·φ_n` terms
   cancel between LHS and RHS; apply IBP for the derivative terms.

### Checks

1. Against the statement at 1147–1149:
   `∫ conj(φ_m x) * creationOp φ_n x = ∫ conj(annihilationOp φ_m x) * φ_n x`.
   `creationOp`/`annihilationOp` are defined at 235/242 and, per the proof's own
   intermediate goals, act as `f ↦ (1/√2)(x f − f′)` and `f ↦ (1/√2)(x f + f′)`
   — i.e. `a†` and `a`. The docstring's inner-product form matches. **Holds.**
2. Verified in the pinned Mathlib:
   `.lake/packages/mathlib/Mathlib/MeasureTheory/Integral/IntegralEqImproper.lean:1242`

   ```
   theorem integral_mul_deriv_eq_deriv_mul_of_integrable
       (hu : ∀ x ∈ tsupport v, HasDerivAt u (u' x) x)
       (hv : ∀ x ∈ tsupport u, HasDerivAt v (v' x) x)
       (huv' : Integrable (u * v')) (hu'v : Integrable (u' * v)) (huv : Integrable (u * v)) :
       ∫ (x : ℝ), u x * v' x = - ∫ (x : ℝ), u' x * v x
   ```

   The conclusion is literally `∫ u·v′ = −∫ u′·v`, i.e. the identity the
   docstring names, and it is a Mathlib theorem (not an in-house one). The proof
   at 1206–1215 invokes exactly this lemma. **Holds.**
3. `hermiteFunction_conj` exists (line 655) and
   `annihilationOp_hermiteFunction_conj` (line 714) — the file header at line 59
   documents the latter as "annihilation preserves real-valuedness"; the proof's
   step 1 is `simp_rw [hermiteFunction_conj, annihilationOp_hermiteFunction_conj]`.
   `I_neg_I_mul` (line 249) is the `I·(−I·z) = z` simplifier used in step 2
   (line 1155). The `x·φ_m·φ_n` cancellation is the `h_diff_zero` computation
   (1166–1173), and step 4 is the `h_ibp`/`h_sum_zero` block. All four steps
   correspond to actual proof steps in the stated order. **Holds.**

### Verdict: **ACCURATE**

---

## Site 10 — `SolarComputeTest.lean:177` (`sun_bekenstein_capacity_measurement`)

### Claims extracted

1. "`2π M☉c² R☉/(ℏc ln2) ≈ 3.6 × 10⁸²` bits."
2. "Stored `36 × 10⁸¹`."
3. "V4 Bekenstein regime note: this uses the original `2πRE/(ℏc)` form".
4. "the modern rigorous statement is Casini 2008's relative-entropy positivity
   (**arXiv:0804.2182**), valid for weakly self-gravitating systems — the regime
   the Sun occupies for this bound."

### Checks

1. Recomputed from the constants named in the declaration's own `source` field
   (`M☉ = 1.989e30 kg, R☉ = 6.957e8 m`, IAU 2015):
   `E = M☉c² = 1.989e30 × (2.99792458e8)² = 1.7876e47 J`;
   `2πER = 6.28319 × 1.7876e47 × 6.957e8 = 7.814e56`;
   `ħc = 3.1615e-26 J·m` → `2.4716e82` nats; `/ln 2 = 3.566e82` bits.
   **3.6 × 10⁸² ✓.** (Both M☉ ≈ 1.989e30 kg and the IAU 2015 nominal
   R☉ = 6.957e8 m are the correct nominal values.)
2. `value := 36 * 10 ^ 81` at line 187 = 3.6 × 10⁸². **Holds.**
3. Bekenstein's 1981 bound (Phys. Rev. D 23, 287 — the DOI recorded in the
   declaration, `10.1103/PhysRevD.23.287`) is `S ≤ 2πkRE/(ħc)`. **Holds.**
4. Fetched arXiv:0804.2182: **H. Casini, "Relative entropy and the Bekenstein
   bound"**, submitted 14 April 2008, published Class. Quantum Grav. 25 (2008)
   205021. Abstract: the relative entropy between the vacuum and another state
   reduced to a local region is proposed as the well-defined formulation of the
   bound in flat spacetime, from which "the bound holds automatically". Title,
   author, year, and content all match the docstring's description. The
   "weakly self-gravitating" gloss is a fair rendering of Casini's flat-spacetime
   (gravity-negligible) setting, and the Sun's compactness
   `GM☉/(R☉c²) ≈ 2 × 10⁻⁶` puts it squarely in that regime. **Holds.**

### Verdict: **ACCURATE**

---

## Appendix — sources reached

- Reed & Simon, *Methods of Modern Mathematical Physics I: Functional Analysis*
  (rev. ed.) — archive.org `methods-of-modern-mathematical-physics-1-simon-reed`,
  DjVu text; §VIII.4, Theorems VIII.7 and VIII.8.
- Reed & Simon, *… II: Fourier Analysis, Self-Adjointness* — archive.org
  `methods-of-modern-mathematical-physics-2-simon-reed`; §X.6, Theorem X.39.
- Streater & Wightman, *PCT, Spin and Statistics, and All That* — publisher
  preview PDF (table of contents only); full text unreachable (401/403).
- T. P. Le & A. Olaya-Castro, PRL 122, 010403 (2019) — UCL Discovery published PDF.
- Horodecki, Korbicz & Horodecki, PRA 91, 032122 (2015) — arXiv:1312.6588.
- H. Casini, arXiv:0804.2182 abstract page.
- Jaffe & Witten, *Quantum Yang–Mills Theory* (Clay, 2000); Balaban CMP series
  1984–1989 (bibliographic verification).
- Golub & Van Loan, *Matrix Computations* — sectioning of §5.1 across editions.
- In-repo: `.sorry-db` (attempt histories), `git log`/`git show`,
  `.lake/packages/mathlib/`, `Papers/awareness/{main.tex,index.html,README.md}`.
