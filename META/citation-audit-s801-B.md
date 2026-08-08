# Citation-vs-transcription audit — slice B (QFT / Wightman / OS axioms)

**Session 801 · 2026-08-08 · read-only audit (no edits, no commits).**

**The question.** Session 800 refuted `weighted_stepFun_L2_convergence`: its
Reed–Simon citation was *true*, but it cited a theorem about the **Borel**
functional calculus while the Lean statement transcribed **left-endpoint dyadic
Riemann sampling**. Citation true, transcription false. This audit asks the same
question of sixteen QFT/Wightman/OS axioms: *does the cited source prove the
statement as transcribed, or a neighbouring statement of a different **grade**?*

---

## Summary table

| # | Axiom | Verdict | One-line reason |
|---|-------|---------|-----------------|
| 6 | `constructive_yang_mills_existence_axiom` | **FALSE — KERNEL-REFUTED** | Quantifies over an *arbitrary* `classicalAction`; `hasClassicalLimit`'s bounded-below conjunct fails at `S φ = −(φ 0)`, so the conclusion is `False`. Kernel-checked below. |
| 16 | `cubitt_perez_wolf_encoding_halting` | **GRADE-MISMATCH (direction reversed)** | CPW Thm 3: halts ⇒ **gapped** (γ ≥ 1), doesn't-halt ⇒ gapless. The axiom asserts halts ↔ **¬**gapped, and the docstring claims this is "the paper's direction". |
| 16 | `cubitt_perez_wolf_encoding` (+ `_computable`) | **GRADE-MISMATCH ×3** | Single bond matrix (CPW: `h_row ≠ h_col` + on-site `h₁`); rational entries only (CPW: algebraic, incl. `ℤ + (1/√2)ℤ`); periodic torus (CPW: open boundary conditions). |
| 1 | `os_reconstruction_with_mass_gap_and_nontriviality_axiom` | **OVERSTRONG** | Hypothesis is only S₂-level reflection positivity (OS/G–J need all n); conclusion adds `isNontrivial`, which OS reconstruction never delivers; the s799 tie omits G–J's density-of-range clause. |
| 5 | `borchers_wightman_hk_gap_transfer` | **OVERSTRONG** | `∃C` is quantified *outside* `∀ O₁ O₂`, demanding one cluster constant uniform over *all* subsets of Minkowski space; Fredenhagen/Haag give a region-dependent constant on bounded double cones. |
| 7 | `transferMatrix_contraction_axiom` | **OVERSTRONG (+ misattributed citation)** | `‖Tψ‖ ≤ ‖ψ‖` needs *normalized* Haar; Mathlib's `Measure.haar` normalizes on `Classical.arbitrary (PositiveCompacts G)`, not on `⊤`. Near-counterexample given. "R&S Vol. I Prop. VI.1" is §"Topologies on bounded operators". |
| 4 | `borchers_wightman_hk_net` | **GRADE-MISMATCH (decorative output)** | Type is `WightmanTheory → HKTheory` with *no* clause tying the net to the field; Borchers 1962 builds `A(O) = {e^{iφ(f)} : supp f ⊆ O}″`. The axiom's content is "`HKTheory` is inhabited". This is the pre-s799 OS defect, unrepaired. |
| 2 | `wightman_forward_tube_analyticity_axiom` | **GRADE-MISMATCH (understated; self-disclosed)** | Schwartz–Kac–Wightman continues *the actual* `W₂` to `T₂`; the transcription asks for *some* analytic `F` with `F(0) = ‖Ω‖²` — the constant `1` works. Nothing ties `F` to `qft`. |
| 3 | `wightman_reconstruction_antiunitary_axiom` | **GRADE-MISMATCH** | Hypothesis carries no CPT content (BHW conjunct ∧ a *universal* SO(4,ℂ) path); conclusion omits the field-level identity `Θφ(f)Θ⁻¹ = …` that *is* S&W Thm 4-4. |
| 8 | `transferMatrix_spectral_square_root_exists` | **GRADE-MISMATCH** | R&S VI.14/VI.22 give a *unique positive* square root of a *positive self-adjoint operator on a Hilbert space*; the statement drops positivity, symmetry and the Hilbert structure and asks for a bare set map `A∘A = T`. |
| 9 | `OSHamiltonian_axiom` | **GRADE-MISMATCH (fully self-disclosed)** | G–J Thm 6.1.2 gives a non-negative **self-adjoint generator**; the type is a bare endofunction inhabited by `id`. |
| 10 | `freeScalarField_spectralCondition_axiom` | FAITHFUL | `forwardLightCone` is the **closed** cone, so `p = 0` (the vacuum) is not wrongly excluded; measurable-set quantifier matches the Borel-grade PVM. |
| 11 | `freeScalarField_locality_axiom` | FAITHFUL (caveat) | Real test functions + Lorentz-invariant `d³p/2ω_p` ⇒ the commutator is Pauli–Jordan and vanishes spacelike. Caveat: asserted on `⊤` where `segalFieldFn` is `dite`-totalized (see the *adjacent finding* below). |
| 12 | `freeScalarField_covariance_axiom` | FAITHFUL (post-s799; same `⊤` caveat) | The s799 pin to `U(g)x` makes it W6 for spin-0. |
| 13 | `freeScalarField_translations_generated_axiom` | FAITHFUL | Mutual-extension form = Stone's theorem (R&S I Thm VIII.8) + `dΓ`; both related objects are themselves axioms, so it is conservative. |
| 14 | `freeScalarField_jointSpectralMeasure_axiom` | FAITHFUL | Post-s797 this is exactly R&S I Thm VIII.6 (commuting family → joint PVM) at the grade where it is true. |
| 15 | `freeScalarField_vacuum_unique_axiom` | FAITHFUL (minor citation slip) | True of the free Fock rep. The file header attributes vacuum uniqueness to "S&W Ch. 3 Thm 3-5", which is the reconstruction/analyticity theorem. |

**Adjacent finding (not in slice, same file):** `freeScalarField_fieldMap_map_add_axiom`
(`ScalarField.lean:~907`) is **FALSE as stated** — see §17.

---

## 1. `os_reconstruction_with_mass_gap_and_nontriviality_axiom`
`PhysProof/Physics/QFT/Axioms/Reconstruction.lean:1845`

**Cited:** Osterwalder–Schrader 1973/1975; Glimm & Jaffe Ch. 6 (reconstruction)
+ Ch. 7 (mass-gap transfer), Thm 6.1.5; Nelson 1973.

**What the source says.** OS reconstruction takes a family of Schwinger
functions satisfying OS0–OS4 — where **OS2 (reflection positivity) is a
condition on the whole tower of n-point functions** — and produces a Wightman
theory. Glimm–Jaffe Thm 6.1.5 constructs the physical Hilbert space *as the
completion of the quotient of the positive-time test-function space by the
null space of the RP form*: the reconstruction map has **dense range**, and
the theory reconstructed from trivial data is trivial. **The theorem says
nothing about nontriviality of the output** — it cannot, because triviality
is inherited from the input.

**What the Lean statement says.** Hypotheses `(_os : OSTheory) (_hΔ : 0 < Δ)
(_hos : os.hasMassGap Δ)`; conclusion `∃ H … qft, qft.isNontrivial ∧
qft.hasMassGap Δ ∧ OSReconstructionTwoPointTie os qft`.

**Clause-by-clause.**

* **(a) OS2 is transcribed at the wrong grade.** `OSTheory.reflection_positivity`
  (`OsterwalderSchrader.lean:471`) quantifies `f : Fin N → (EuclideanSpace4 → ℝ)`
  — *N one-point test functions* — and asserts only
  `0 ≤ Σᵢⱼ cᵢcⱼ S₂(θfᵢ ⊗ fⱼ)`. That is positive-semidefiniteness of the
  **two-point Gram matrix**, i.e. the one-particle sector. The field's own
  docstring concedes it: *"We state the axiom for the two-point function S₂…
  The full axiom involves all n-point functions and is needed for the
  interacting theory."* The axiom therefore claims the OS conclusion from a
  **strictly weaker hypothesis than OS/G–J assume**. → OVERSTRONG.
* **(b) `isNontrivial` is not in the source.** The conclusion asserts a
  *nontrivial* Wightman theory for **every** OS input with a gap. OS
  reconstruction of trivial Euclidean data yields the one-dimensional vacuum
  theory. Whatever makes this satisfiable in Lean (a free field of mass Δ,
  say) is **unrelated to `os`**, which is exactly the s799 complaint.
* **(c) The s799 tie omits G–J's defining clause.** `OSReconstructionTwoPointTie`
  asks for `∃ R` with the Gram identity and the heat-semigroup identity. G–J
  Thm 6.1.5 additionally makes `H` the *completion of the range of R*.
  Without a density/totality clause, `R = 0` satisfies both identities
  whenever `S₂` vanishes on positive-time-supported pairs, and then clause (ii)
  is vacuous — `qft` is unconstrained again.
* **(d) Worse: the hypothesis is only satisfiable by two-point-trivial
  theories** (argument, not kernel-checked). `SchwingerFunction n` is the *raw*
  function type `(ℝ^{4n} → ℝ) → ℝ`. `hasMassGap` demands
  `∀ f, S₂ f = ∫ p, K p * f p` for **all** `f`, including non-measurable ones,
  where Lean's Bochner integral returns `0`. So `S₂` **is** the map
  `f ↦ ∫ K·f`. But `OSTheory.schwinger_linear` demands that map be linear on
  the *whole* function space: pick `V ⊆ {K > 0}` non-measurable, `g = 1_V`,
  and `f` measurable with `∫Kf ≠ 0`; then `K·g` and `K·(f+g)` are
  non-measurable, so `S₂(f+g) = 0` while `S₂ f + S₂ g = ∫Kf ≠ 0`.
  Hence **`hasMassGap Δ` forces `K = 0` a.e., i.e. `S₂ ≡ 0`.** Every
  admissible input to this axiom has vanishing two-point function, `R = 0`
  always discharges the tie, and the axiom still factors through
  `∀ Δ > 0, ∃ qft, nontrivial ∧ gap Δ`. The s799 repair is real in principle
  and inert in practice.

**Verdict: OVERSTRONG.** Two clauses (weaker OS2, added `isNontrivial`) that
the cited theorems do not support, plus a residual decorativeness the s799 tie
does not remove.

---

## 2. `wightman_forward_tube_analyticity_axiom`
`PhysProof/Physics/QFT/Axioms/CPTTheorem.lean:758`

**Cited:** Streater & Wightman §2.5, §3.1 Thm 3-5; BLOT §8.4; Schwartz–Kac–Wightman.

**What the source says.** From W3, `W_n` — *the theory's own* Wightman
distribution — admits a holomorphic extension to the forward tube `T_n` whose
distributional boundary values on `Im ζ = 0` **recover `W_n`**.

**What the Lean statement says** (`WightmanForwardTubeProperty`,
`CPTTheorem.lean:515`): `(∃ ζ₀, Im ζ₀ ∈ V⁺) ∧ (∃ F : ℂ⁴ → ℂ, AnalyticOn ℂ F T₂ ∧
F 0 = (‖qft.vacuum‖:ℂ)^2)`.

**Comparison.** The first conjunct is a fact about ℂ⁴ (witness `(i,0,0,0)`).
The second asks for **some** analytic function with one prescribed value; `F ≡ 1`
works, since `‖Ω‖ = 1` by W1. **There is no clause relating `F` to
`qft.smearedWightmanFunction`, and no boundary-value clause.** The
substantive content of the cited theorem — that the extension *is* the
continuation of `W₂` — is absent.

To the module's credit this is fully disclosed ("while a *trivial* witness
(`F = fun _ => 1`) technically inhabits the second conjunct… retirement via
that witness would be relabeling content"). The honesty is in the docstring;
the *type* still carries nothing, and every downstream `Path β` projection
(`extension_analytic_on_tube`, `extension_origin_eq_one`) inherits the emptiness.

**Verdict: GRADE-MISMATCH (understated, self-disclosed).** Cited: holomorphic
continuation of the Wightman distribution. Transcribed: existence of an
unrelated analytic function taking one value. Compare the s799 OS repair —
this axiom has the identical defect (output not tied to input) and has not been
repaired.

---

## 3. `wightman_reconstruction_antiunitary_axiom`
`PhysProof/Physics/QFT/Axioms/CPTTheorem.lean:1247`

**Cited:** Wightman 1956; S&W §3.4 Thm 3-7 (reconstruction), §4.3 Thm 4-4
(symmetry lift); BLOT Thm 10.3.

**What the source says.** S&W Thm 4-4 (the PCT theorem) has hypothesis **weak
local commutativity at Jost points** and concludes the existence of an
antiunitary `Θ` acting on the **fields**:
`Θ φ_{α₁}(x₁)…φ_{αₙ}(xₙ) Ω` relates to `φ(−x)` with the appropriate spin
signs — equivalently `⟨Ω, φ(x₁)…φ(xₙ)Ω⟩ = ⟨Ω, φ(−xₙ)…φ(−x₁)Ω⟩`.

**What the Lean statement says.** Hypothesis: `JostPointReflectionProperty qft`
=`BargmannHallWightmanProperty qft ∧ ∃γ : ℝ → LorentzGroupC, γ0 = 1 ∧ γ1 = −I ∧
Continuous γ`. Conclusion: that property `∧ ∃ Θ : CPTOperator H`, with three
clauses: `ΘΩ = Ω`, `Θ` preserves `commonDomain`, and
`Θ (U(a,1) v) = U(−a,1) (Θ v)`.

**Comparison.**
* **Hypothesis.** The second conjunct is a *universal* topological fact about
  SO(4,ℂ) (the file proves it: `negI_in_identityComponent`), and the first
  reduces through `WightmanForwardTubeProperty`, which §2 shows is contentless.
  **Weak local commutativity — the actual hypothesis of Thm 4-4 — is nowhere
  stated.** The axiom is effectively unconditional over `WightmanTheory`.
* **Conclusion.** The three clauses constrain only `Θ` and the **translation
  representation**: an antiunitary commuting with `P_μ`, fixing `Ω`, preserving
  the domain. Nothing about `Θ φ_α(f) Θ⁻¹`. Such a `Θ` exists for generic
  reasons (a conjugation adapted to a real structure of the joint spectral
  representation of `P`), independent of any CPT content.

**Verdict: GRADE-MISMATCH.** The cited theorem's hypothesis (WLC) is dropped
and its conclusion (a *field*-level identity) is replaced by a translation-level
one. The docstring's "Proof outline" narrates the full theorem, so the axiom
reads as though it carried it.

---

## 4. `borchers_wightman_hk_net`
`PhysProof/Physics/QFT/Axioms/HaagKastler.lean:736`

**Cited:** Borchers, *Nuovo Cimento* 24 (1962) 214–236; Haag Ch. III.4;
Glimm–Jaffe Ch. 18.

**What the source says.** Borchers *constructs* the net from the fields:
`A(O) := {W(f) = e^{iφ(f)} : supp f ⊆ O}″`, and derives isotony, locality (from
W7 + Reeh–Schlieder), covariance (from W6), the vacuum state
`ω(a) = ⟨Ω, aΩ⟩`, and HK5 (from W3 via GNS). *Every* HK axiom is inherited
from the specific `qft`.

**What the Lean statement says.**
`axiom borchers_wightman_hk_net (qft : WightmanTheory FI H) : HKTheory.{u,u}`.

**Comparison.** The type contains **no proposition at all** — no isotony
inheritance, no `ω = ⟨Ω,·Ω⟩`, no locality transfer, no relation whatsoever
between the returned net and `qft`. The axiom's entire logical content is
"`HKTheory.{u,u}` is inhabited". The docstring's five-bullet "Mathematical
content" section describes the Borchers construction as if the axiom asserted
it; it does not. This is precisely the defect two auditors independently found
in the OS axiom on 2026-08-06 (input bound, never used) — here on the **output**
side, and never repaired.

*(No concrete `HKTheory` witness exists anywhere in the tree, so this axiom is
also the sole source of HK nets — meaning the "structural property"
`BorchersWightmanHKNetProperty` is carried entirely by the two axioms.)*

**Verdict: GRADE-MISMATCH (decorative output).**

---

## 5. `borchers_wightman_hk_gap_transfer`
`PhysProof/Physics/QFT/Axioms/HaagKastler.lean:809`

**Cited:** Källén–Lehmann + Combes–Thomas; Glimm–Jaffe Thm 18.2.1;
Fredenhagen 1985 (via `HKTheory.hasMassGap`'s docstring); Haag Ch. V.

**What the source says.** For a translation-invariant theory with a spectral
gap `Δ`, truncated correlations of local observables decay exponentially:
`|ω(AB) − ω(A)ω(B)| ≤ C ‖A‖‖B‖ e^{−Δd}` for `A ∈ A(O₁)`, `B ∈ A(O₂)`
spacelike-separated by `d`, where **`C` depends on the localization regions**
(their size/energy scale) and the regions are **bounded** (double cones) —
the index set of a Haag–Kastler net.

**What the Lean statement says.** `HKTheory.hasMassGap`
(`HaagKastler.lean:451`) reads

```
0 < Δ ∧ ∃ C, 0 < C ∧ ∀ (O₁ O₂ : Set MinkowskiSpace) (a₁ …) (a₂ …), … ≤ C * ‖·‖ * ‖·‖ * exp (-Δ*d)
```

**Comparison — the exact clause that differs.** `∃ C` is quantified **outside**
`∀ O₁ O₂`. The Lean predicate therefore demands **one constant uniform over
every pair of subsets of Minkowski space**, including unbounded ones; the
source supplies a region-dependent constant on bounded regions. This is a
quantifier-order (uniformity) grade mismatch of exactly the kind the audit
brief names ("a constant that is padded vs sharp" — here the reverse: sharper
than the source proves). Secondary: `O₁ O₂ : Set MinkowskiSpace` ranges over
arbitrary (non-open, unbounded, empty) sets, not the net's index category.

Because of §4, the pair `(net, transfer)` also carries no Borchers content: the
transfer is asserted about a net with no relation to `qft`, and would be
satisfied by a trivial net (`ω` multiplicative ⇒ the truncated correlation is
identically `0` ⇒ every `Δ > 0` "transfers").

**Verdict: OVERSTRONG** on the uniform `C` and the all-sets region quantifier;
inherits §4's decorativeness.

---

## 6. `constructive_yang_mills_existence_axiom` — **FALSE, KERNEL-REFUTED**
`PhysProof/Targets/YangMillsMassGap.lean:407`

**Cited:** Jaffe & Witten (2000) Clay problem statement; Glimm–Jaffe Ch. 6–12;
Balaban 1984–89; Magnen–Rivasseau–Sénéor 1993.

**What the source says.** The Clay problem asks for a nontrivial Wightman QFT
with a mass gap **for the Yang–Mills action** — one specific, physical action
functional.

**What the Lean statement says.**

```lean
axiom constructive_yang_mills_existence_axiom
    (G : Type*) … [CompactSimpleLieGroup G]
    (classicalAction : (MinkowskiSpace → ℝ) → ℝ)
    (eulerLagrangeOp : (MinkowskiSpace → ℝ) → MinkowskiSpace → ℝ) :
    ∃ H_space … qft, qft.isNontrivial ∧ (∃ Δ, 0 < Δ ∧ qft.hasMassGap Δ) ∧
      qft.hasClassicalLimit classicalAction eulerLagrangeOp
```

`classicalAction` is **universally quantified over arbitrary functions**, and
`WightmanTheory.hasClassicalLimit` (`WightmanAxioms.lean:~900`) begins with the
conjunct `∃ C, ∀ φ : MinkowskiSpace → ℝ, classicalAction φ ≥ C` — the action
must be **bounded below on the full function space**.

**The refutation.** Instantiate at `classicalAction := fun ψ => −(ψ 0)`. Given
any `C`, take `φ := fun _ => |C| + 1`; then `−(φ 0) = −(|C|+1) < C`. So no
lower bound exists, `hasClassicalLimit` is false for **every** `qft`, and the
axiom's existential conclusion is `False`.

**Kernel-checked** (`lake env lean`, read-only, this session):

```lean
theorem yang_mills_axiom_false_su3 : False := by
  obtain ⟨H, _, _, _, qft, _hnt, _hgap, hcl⟩ :=
    constructive_yang_mills_existence_axiom (Matrix.specialUnitaryGroup (Fin 3) ℂ)
      (fun ψ : MinkowskiSpace → ℝ => -(ψ 0)) (fun _ _ => 0)
  exact badAction_not_bounded_below' hcl.1
```

```
'PhysProof.yang_mills_axiom_false_su3' depends on axioms:
 [propext, Classical.choice, PhysProof.compact_simple_classification,
  PhysProof.constructive_yang_mills_existence_axiom, Quot.sound,
  PhysProof.psu_simple_axiom]
```

(A positive control `example : (1:Nat) = 2 := rfl` in the same file errors, so
the file is genuinely being checked. A group-generic variant compiles too,
depending only on `constructive_yang_mills_existence_axiom` +
`compact_simple_classification` + the three standard axioms.)

**A second, independent refutation route** (not kernel-checked, but admitted
in-file): with `eulerLagrangeOp := fun _ _ => 0`, the s799 `schwingerDysonCondition`
forces `⟨Ω, φ_i(0)φ_i(g)Ω⟩ = −i ∫ f·g` for all `f,g`, i.e. `∫ f·g = 0` — false
at `f = g` a nonzero bump. The axiom's own docstring states this: *"an
`eulerLagrangeOp` unrelated to any genuine field equation (e.g. `fun _ _ => 0`)
now does too"*.

**The mislabelling.** The docstring calls this situation *"vacuously compatible
in the mathematical sense that no Wightman QFT can satisfy the classical-limit
condition"*. That phrasing would be correct for an axiom of the form
`∀ input, GoodInput → ∃ qft, …`. This axiom has no guard: it asserts the
existential **for every input**, so "no QFT can satisfy it" means the axiom is
**false**, not vacuous. The honest reading was one quantifier away and was missed.

**Blast radius.** `yang_mills_existence_and_mass_gap_unconditional` (the
project's Clay-statement closure) and, through it, the four `_unconditional`
capstones in `Targets/GrandUnification.lean` all consume this axiom. From a
false axiom everything follows; those closures currently certify nothing.

**Minimal honest repair** (for the record, not applied): guard the axiom with
the classical-limit preconditions it needs —
`(hbdd : ∃ C, ∀ φ, classicalAction φ ≥ C) (hmin : ∃ φ₀, …) (hnt : ∃ φ, S φ ≠ 0)
(hEL : «eulerLagrangeOp is the EL operator of classicalAction»)` — or
instantiate `classicalAction`/`eulerLagrangeOp` at the Yang–Mills pair the Clay
statement actually names, instead of quantifying over all functions.

**Verdict: FALSE AS STATED (kernel-refuted).**

---

## 7. `transferMatrix_contraction_axiom`
`PhysProof/Targets/MassGapFromLattice.lean:1025`

**Cited:** "Reed & Simon, Vol. I, Prop. VI.1 (L² contraction of integral
operators with kernels bounded in L∞)"; Creutz Ch. 8; Osterwalder–Seiler 1978 §3.

**Two separate problems.**

**(a) Misattributed citation.** Reed & Simon Vol. I §VI.1 is *"Topologies on
bounded operators"*; it contains no proposition about integral operators. The
argument the docstring gives (Cauchy–Schwarz against a probability measure,
i.e. a Schur test) is correct mathematics with the wrong address.

**(b) The statement is overstrong — the normalization is unpinned.** The
docstring's proof sketch says: *"the Haar measure on a compact group is a
probability measure"*, and blames Mathlib for not "exposing the probability-measure
instance on compact spaces cleanly". That is not the situation. Mathlib's
`MeasureTheory.Measure.haar` is
`haarMeasure (Classical.arbitrary (PositiveCompacts G))`
(`Mathlib/MeasureTheory/Measure/Haar/Basic.lean:580`), normalized so that
`haar K₀ = 1` for an **arbitrary, opaque** `K₀` — *not* `⊤`. (`Classical.arbitrary`
is `Classical.choice`, which does not read the `Inhabited (PositiveCompacts α) = ⟨⊤⟩`
instance.) There is no `IsProbabilityMeasure (haar : Measure G)` instance for
compact groups in Mathlib — the only such instance is `AddCircle.haarAddCircle`,
which is explicitly `haarMeasure ⊤`. Consistently, the in-file proof of
`transferMatrix_memLp` uses `Measure.pi.instIsFiniteMeasure`, not a probability
instance.

**Near-counterexample.** Put `m := (Measure.haar : Measure G) Set.univ ≥ 1`.
Take `trace := fun _ => (n : ℝ)` (continuous; satisfies `htrace_bound`), any
`β > 0`. Then `temporalPlaquetteAction ≡ 0`, the kernel is identically `1`, and
`(Tψ)(U) = μ_temp(univ) · ∫ ψ dμ_spatial`. At `ψ ≡ 1`,
`‖Tψ‖ / ‖ψ‖ = m^{N³} · m^{3N³} = m^{4N³} > 1` for `N ≥ 1` whenever `m > 1`.
So the axiom holds **iff** `Measure.haar` happens to be a probability measure,
which the statement does not require and Lean does not know.

**Verdict: OVERSTRONG** (the cited/claimed proof needs normalized Haar; the
statement is about unnormalized `Measure.haar`) **plus a misattributed citation.**
Honest repair: add `[IsProbabilityMeasure (Measure.haar : Measure G)]` or use
`haarMeasure ⊤` explicitly.

---

## 8. `transferMatrix_spectral_square_root_exists`
`PhysProof/Physics/QFT/Constructive/TransferMatrix.lean:547`

**Cited:** "the underlying mathematics is textbook (Reed-Simon VI.14+VI.22)";
Mercer's theorem; CFC for compact self-adjoint operators.

**What the source says.** The square-root theorem (R&S Vol. I, §VI.4) is: *for
a **bounded positive** operator `A` on a **Hilbert space** there is a **unique
positive** `B` with `B² = A`*. Mercer/Hilbert–Schmidt results likewise require
a symmetric (self-adjoint) kernel and an `L²` structure.

**What the Lean statement says.** `TransferMatrixSquareRootProperty`:
`∃ A : V → V, ∀ ψ, transferMatrix … ψ = A (A ψ)`, where
`V := SpatialLatticeHilbert d L G = ((Fin N → G) → ℂ)` — the **raw function
space**, with no inner product and no `L²` completion — and
`temporalAction : cfg → cfg → ℝ` and `μ : Measure G` are **arbitrary**.

**Comparison, clause by clause.**
* No positivity of `T` is available: `temporalAction` is unconstrained and, per
  the file's own Stage-4 note, downstream (`transferMatrix_positive_unconditional`)
  consumes the axiom *without* a symmetry hypothesis, so it cannot be added.
* No Hilbert structure: the source's theorem is not even *statable* about `V`.
* The conclusion is weaker in kind (any set map `A` with `A∘A = T`), stronger in
  scope (for *every* `(μ, temporalAction)`), and drops uniqueness/positivity.

The docstring's own Stage-3 note even records the general obstruction ("every
function `f` on infinite `V` does NOT always admit `g` with `g∘g = f`"), so the
statement is not a corollary of anything cited.

**Verdict: GRADE-MISMATCH.** Cited: unique positive square root of a positive
self-adjoint Hilbert-space operator. Transcribed: a set-theoretic functional
square root of an arbitrary integral kernel operator on a bare function space.
I could not construct a counterexample (the kernel `exp(−βS)` is strictly
positive, which rules out the easy nilpotent obstructions), so I do not claim
falsity — only that the citation does not support the statement.

---

## 9. `OSHamiltonian_axiom`
`PhysProof/Analysis/FunctionalIntegral/ReflectionPositivity.lean:459`

**Cited:** Glimm & Jaffe Ch. 6.1 Thm 6.1.2.

**What the source says.** Euclidean time translation descends to a strongly
continuous **contraction semigroup** on the OS Hilbert space, whose generator
`H` is **self-adjoint and non-negative**, with `U(t) = e^{−tH}`.

**What the Lean statement says.**
`axiom OSHamiltonian_axiom (rp) : OSHilbertSpace rp → OSHilbertSpace rp`.

A bare endofunction — inhabited by `id`. No linearity, no self-adjointness, no
positivity, no generator relation. The module's 2026-06-11 honesty note says
exactly this and calls the axiom a dependency **marker**; it is logically
conservative. The mismatch is nonetheless real: `OSHamiltonian` is used
downstream under a name that promises Thm 6.1.2's object.

**Verdict: GRADE-MISMATCH (understated; fully self-disclosed, zero soundness
impact).**

---

## 10. `freeScalarField_spectralCondition_axiom` — FAITHFUL
`PhysProof/Physics/QFT/FreeField/ScalarField.lean:890`

**Checked the trap.** The most common way to get this wrong is to write the
**open** forward cone, which excludes `p = 0` and therefore forces `E({0}) = 0`,
contradicting the existence of the vacuum. `forwardLightCone`
(`WightmanAxioms.lean:312`) is `{p | 0 ≤ p 0 ∧ lorentzInner p p ≤ 0}` — the
**closed** cone in the (−,+,+,+) convention used throughout. The vacuum's
`p = 0` is inside, the free-field spectrum `{0} ∪ H_m ∪ (multi-particle
continuum)` is inside, and the axiom asserts `E(S) = 0` only for measurable
`S ⊆ coneᶜ`. Matches W3 (S&W §3.1) and the post-s797 Borel-grade PVM.

*(Not asserted, correctly: R&S Prop X.45's spectrum *shape* `{0} ∪ [m,∞)`. The
s797 note says so explicitly.)*

---

## 11. `freeScalarField_locality_axiom` — FAITHFUL (with a caveat)
`PhysProof/Physics/QFT/FreeField/ScalarField.lean:981`

**Cited:** S&W §3.3 (CCR + vanishing of the Pauli–Jordan function off the light cone).

**Why the statement is true at the honest grade.** Three things had to line up
and all three do:
1. `SchwartzSpace4 = SchwartzMap (EuclideanSpace ℝ (Fin 4)) ℝ` — **real**-valued
   test functions. (Had they been complex, the commutator would be
   `2i Im⟨f̃,g̃⟩` with a nonvanishing `Re⟨f̃₁,g̃₂⟩` cross term at spacelike
   separation, and the axiom would be **false**.)
2. `massShellMeasure = volume.withDensity (1/(2ω_p))` — the **Lorentz-invariant**
   measure. (With flat `d³p` the pairing is not `Δ(x−y)` and does not vanish
   spacelike; that would also have made the axiom false.)
3. The creation/annihilation convention satisfies the CCR
   (`[a(f), a†(g)] = ⟨f,g⟩`, checked on the vacuum and one-particle sectors),
   so `[φ(f), φ(g)] = 2i Im⟨f̃,g̃⟩` = the smeared Pauli–Jordan function, which
   vanishes for spacelike-separated real `f, g`.

**Caveats (both minor).**
* The hypothesis uses **pointwise** non-vanishing (`f.toFun x ≠ 0`) rather than
  supports. Slightly weaker than S&W's support condition, but harmless: `Δ` is a
  measure on the light cone and `f ⊗ g` vanishes there.
* The conclusion is asserted for **all** `x ∈ ⊤`, where `segalFieldFn` is
  `dite (Memℓp …)`-totalized to `0` off the finite-particle domain. I attempted
  a refutation and failed: by the CCR norm identity
  `‖a†(f)Φ‖² = ‖a(f)Φ‖² + ‖f‖²‖Φ‖²`, the junk branch fires for `a(f)` and
  `a†(f)` together, and it is preserved by applying either operator — so the
  junk zeros appear symmetrically on both sides of the commutator in every case
  I constructed. **I do not claim this axiom is false**, but flag that it lives
  in the same `⊤`-domain family as §17 below.

---

## 12. `freeScalarField_covariance_axiom` — FAITHFUL (post-s799)
`PhysProof/Physics/QFT/FreeField/ScalarField.lean:925`

The s799 restatement pins the transformed vector to `U(g) x` (the pre-s799 form
existentially quantified an unrelated `x′`). With the trivial spin rep for
spin-0, the statement is `U(g) φ(f) x = φ(g·f) (U(g) x)`, which is W6 for a
scalar field, and the test-function action `poincareActTestFn g f = f(Λ⁻¹(x−a))`
is the correct convention. `poincareRep` is itself an axiom (opaque), so the
statement is conservative relative to the honest free-field model. Same `⊤`-domain
caveat as §11.

---

## 13. `freeScalarField_translations_generated_axiom` — FAITHFUL
`PhysProof/Physics/QFT/FreeField/ScalarField.lean:966`

**Cited:** R&S Vol. I Thm VIII.8 (Stone); Vol. II §X.7 (`dΓ`).

The statement asserts, per `μ`, a `StronglyContUnitaryGroup` whose `U t`
coincides with `poincareRep (Pi.single μ t, 1)` and whose generator is a mutual
extension of `energyMomentumOp μ` (i.e. equal to it). That is exactly the Stone
tie, at the right grade — and both related objects (`poincareRep`,
`energyMomentumOp`) are themselves axioms of this file, so no concrete object is
being over-claimed. The retirement plan names the specific in-house layer
(`SecondQuantization.lean` `dΓ` generators) rather than a Mathlib wait.
No mismatch found.

---

## 14. `freeScalarField_jointSpectralMeasure_axiom` — FAITHFUL
`PhysProof/Physics/QFT/FreeField/ScalarField.lean:883`

**Cited:** R&S Vol. I Thm VIII.6 (joint spectral measure of a commuting family
of self-adjoint operators).

Post-s797 this is typed at the **Borel** grade (`JointSpectralMeasureB`). The
s797 note is exactly right about why: the previous all-sets `SpectralMeasure`
demanded an object that is CH-unsatisfiable at continuous spectrum, so the axiom
asserted something unprovable-in-ZFC. At the Borel grade the per-component
`RepresentsBW` ties are theorems (`spectral_theoremB`), and only the joint
existence remains axiomatic — which *is* Thm VIII.6's content. Debt matches
citation.

---

## 15. `freeScalarField_vacuum_unique_axiom` — FAITHFUL (minor citation slip)
`PhysProof/Physics/QFT/FreeField/ScalarField.lean:827`

`∀ ψ, (∀ g, U g ψ = ψ) → ∃ c, ψ = c • Ω` is true of the free-field Fock
representation (the only translation-invariant vectors are multiples of the
vacuum), and `poincareRep` being an axiom makes the assertion conservative.

**Slip:** the file-header reference block attributes vacuum uniqueness to
"Streater & Wightman, *PCT*, Ch. 3, Thm 3-5" — Thm 3-5 is the
analyticity/reconstruction result. Uniqueness of the vacuum in S&W comes from
the cluster property (§3.4 / Thm 4-3 territory). Low severity: the statement
is right, the pointer is not.

---

## 16. `cubitt_perez_wolf_encoding` / `_computable` / `_halting`
`PhysProof/Targets/SpectralGapUndecidability.lean:737, 760, 807`

**Source checked verbatim** (arXiv:1502.04573 = *Forum of Mathematics, Pi*
version; text extracted from the published PDF this session).

> **Theorem 3 (Main theorem)** … we can construct explicitly a dimension `d`,
> `d²×d²` matrices `A, A′, B, C, D, D′, Π` and a rational number `β` … (ii) `A′`
> is Hermitian with entries in `ℤ + (1/√2)ℤ` … For each natural number `n`,
> define `h₁(n) = α(n)Π`, `h_col(n) = D + βD′` (independent of `n`),
> `h_row(n) = A + β(A′ + e^{iπφ}B + e^{−iπφ}B† + e^{iπ2^{−|φ|}}C + e^{−iπ2^{−|φ|}}C†)`
> … Then: … **(ii) If UTM halts on input `n`, then the associated family of
> Hamiltonians `{H^Λ(L)(n)}` is gapped in the strong sense of Definition 1 and,
> moreover, the gap `γ ≥ 1`. (iii) If UTM does not halt on input `n`, then the
> associated family … is gapless in the strong sense of Definition 2.**

and eq. (2):
`H^Λ(L) = Σ_rows Σ_c h_row^{(c,c+1)} + Σ_cols Σ_r h_col^{(r,r+1)} + Σ_{i∈Λ(L)} h₁^{(i)}`,
with Theorem 5 and Corollary 4 stating **open boundary conditions** and
**algebraic matrix entries**.

**Four mismatches.**

**(a) The halting direction is REVERSED — the sharpest finding.**
Lean: `(eval c 0).Dom ↔ ¬ (encode c).hasSpectralGap`, i.e. **halts ↔ gapless**.
CPW Thm 3: **halts ⇒ gapped (γ ≥ 1)**, **not-halts ⇒ gapless**. The docstring
asserts *"we follow the paper's 'halting ⇒ gapless' direction"* — the paper's
direction is the opposite. (The 1D follow-up, Bausch–Cubitt–Lucia–Pérez-García
arXiv:1810.01858, *does* use halts ⇒ gapless — but that is a different paper,
a 1D chain, and is not what is cited.) The Lean statement is not refuted by
this (a different construction might realize the reversed correspondence), but
**the cited theorem proves the complement of what is transcribed**, and the
docstring's "sign convention is a matter of construction choice" claim is an
unearned dismissal: the constructions are not interchangeable by fiat, since
one cannot computably complement the halting set.

**(b) One interaction matrix where the source needs three.**
`finiteVolumeHamiltonian` sums `embedBondInteraction … desc.interaction` over
*all* bonds — the **same** matrix on horizontal and vertical bonds, and **no
on-site term**. CPW's `h_row ≠ h_col` (only `h_row` carries the `n`-dependent
phases) and `h₁(n) = α(n)Π` is the *only* place `n` enters as an on-site energy.
The Lean family is invariant under the `x↔y` lattice reflection; CPW's is not
(the tiling/computation has a time direction). So CPW's Hamiltonian is not in
the range of `LatticeHamiltonianDesc.finiteVolumeHamiltonian` at all.

**(c) Rational entries where the source needs algebraic ones.**
`interactionData : List (ℚ × ℚ)` forces rational real and imaginary parts. CPW's
`A′` has entries in `ℤ + (1/√2)ℤ` and `h_row` carries the roots of unity
`e^{iπφ}, e^{iπ2^{−|φ|}}` with `α(n)` algebraic; Corollary 4 says "algebraic
entries". `1/√2 ∉ ℚ`. The ℚ restriction is not incidental — it is what buys
`Primcodable LatticeHamiltonianDesc`, hence what makes
`cubitt_perez_wolf_encoding_computable` *statable*. So the computability axiom
is asserted about a family the cited construction does not inhabit.

**(d) Periodic torus where the source uses open boundary conditions.**
`latticeBonds L` is explicitly *"the L × L **periodic** lattice (torus)"* with
`(y+1) % L` and `(x+1) % L` wraparound. CPW work on the `L×L` **square patch
with open boundary conditions**; the boundary is load-bearing in their
construction (it seeds the Robinson tiling). On a torus the argument is not
established.

**What *does* match (credit where due).** `hasSpectralGap` = `∃Δ>0, ∃L₀, ∀L≥L₀,
finiteVolumeGap L ≥ Δ` matches CPW **Definition 1** exactly, including the
non-degeneracy requirement — `finiteVolumeGap` uses `eigenvalues₀` indices
`N−2, N−1`, i.e. eigenvalues **with multiplicity**, so a degenerate ground state
gives gap `0`. The s648 correction from the all-`L≥1` form was right.
Substituting `¬gapped` for CPW's Definition-2 `gapless` is also sound *given*
the construction's gapped-or-gapless promise.

**Verdict: GRADE-MISMATCH ×4** — direction reversed (a), family too small
(b, c), wrong boundary conditions (d).

---

## 17. Adjacent finding (outside the slice, same file): a FALSE axiom

`freeScalarField_fieldMap_map_add_axiom`
(`PhysProof/Physics/QFT/FreeField/ScalarField.lean:~907`) asserts additivity of
`segalFieldFn m hm f` for **all** `x, y ∈ (⊤ : Submodule ℂ (ScalarFockSpace m hm))`,
while its own docstring says it *"holds on the natural finite-particle-state
domain"*. It is **false on `⊤`**:

Let `D_f := {Φ : the `a(f̃)` component family is `Memℓp … 2`}` — a linear
subspace containing `0` and the vacuum `Ω`. Pick `x ∈ ℓ²` with
`Σ n‖xₙ‖² = ∞` (e.g. `‖xₙ‖² = 1/(n² log² n)`), so `x ∉ D_f`; by the CCR identity
`‖a†(f)Φ‖² = ‖a(f)Φ‖² + ‖f‖²‖Φ‖²` both `dite` branches fire and `φ(f)x = 0`.
Since `D_f` is a subspace and `Ω ∈ D_f`, also `x + Ω ∉ D_f`, so
`φ(f)(x + Ω) = 0`. But `φ(f)x + φ(f)Ω = 0 + a†(f̃)Ω ≠ 0` for `f̃ ≠ 0`
(`massShellRestriction_nonzero` is proved in-file). Additivity fails.

This is the s650–s654 "false-axiom class over `dite`-terms" (see
`project_false_axiom_class`), still live. The sibling
`freeScalarField_fieldMap_map_smul_axiom` has the same shape (`c • x` with
`c ≠ 0` preserves membership, so it may survive; `c = 0` is fine — I did not
find a refutation there).

---

## Method notes

* Every Lean statement was read in full, together with every `def` it unfolds
  through (`OSTheory`, `OSTheory.hasMassGap`, `SchwingerFunction`,
  `WightmanTheory.hasMassGap` → `HasMassGapB` → `BorelPVM.HasGap`,
  `hasClassicalLimit`, `schwingerDysonCondition`, `HKTheory`,
  `HKTheory.hasMassGap`, `forwardLightCone`, `SchwartzSpace4`,
  `massShellMeasure`, `BoseFockSpace.creation/annihilation`,
  `SpatialLatticeHilbert`, `transferMatrixFun`, `spatialHaarMeasure`,
  `LatticeHamiltonianDesc`, `finiteVolumeGap`, `latticeBonds`).
* External checks: CPW arXiv:1502.04573 (PDF text extracted; Theorem 3, eq. (2),
  Definitions 1–2, Theorem 5, Corollary 4 read verbatim); Mathlib
  `Measure/Haar/Basic.lean:580` and `Topology/Sets/Compacts.lean:632`;
  Reed & Simon Vol. I chapter/section structure.
* The §6 refutation was kernel-checked with `lake env lean` on a scratch file
  outside the repository. **No file in the repository was modified.**
* Conservative posture: where I could not construct a counterexample (§8, §11)
  I say so and withhold a falsity claim.
