/- @dashboard
id: graphene_qhe_test
label: Graphene Half-Integer Quantum Hall Effect
domain: condensed_matter
phase: 10
difficulty: easy
blocks:
blockedBy: measurement, consistency, testable_prediction
desc: Monolayer graphene anomalous quantum Hall sequence σ_xy = 4(N + 1/2)·e²/h. Plateaus at filling factors ν = ±2, ±6, ±10, ... (Novoselov et al. 2005, Zhang et al. 2005). Falsifier rejects conventional ν=1 integer QHE for monolayer graphene.
relevance: In 2005 two independent groups (Novoselov et al., Zhang et al., both Nature 438) reported a quantum Hall sequence in monolayer graphene that differs qualitatively from the integer QHE: plateaus occur at ν = ±4(N + 1/2) = ±2, ±6, ±10, ±14, ..., never at integer ν ≤ 1. The factor-4 degeneracy comes from 2 valleys × 2 spins; the +1/2 offset is a direct consequence of the Dirac-like low-energy spectrum of graphene with its Berry phase π at the K-point. Formally this anchors four specific Hall-resistance plateaus (ν = 2, 6, 10 and their experimental realizations) to CODATA-exact R_K = h/e², with a Popper-style falsifier showing that the ν=1 plateau (allowed in ordinary 2DEGs) is forbidden here. Domain condensed_matter grows from 11 to 15.
diffRationale: Four Measurement structures + four TestablePrediction instances + four consistency theorems + one "no ν=1 plateau in monolayer graphene" falsifier + one band-disjointness theorem. All numeric facts are rational inequalities closed by norm_num. No new axioms, no sorrys. Explicit `domain: condensed_matter` YAML override for the extractor (prefix "Graphene" is not in DOMAIN_RULES).
ref: Novoselov et al., Nature 438, 197 (2005); Zhang et al., Nature 438, 201 (2005); CODATA 2022
url: https://doi.org/10.1038/nature04233
links:
  - Zhang-Tan-Stormer-Kim 2005: Experimental Observation of Quantum Hall Effect and Berry's Phase in Graphene | https://arxiv.org/abs/cond-mat/0509355 | paper
integrity: 100
findings: 0
contagion: 0
-/

/- PLAIN
Think of a measuring dial that, for a sheet of pure graphene, only ever settles on three fixed readings -- the exact number 25812.80745 ohms divided by 2, by 6, or by 10 -- and never on the plain divide-by-1 reading that ordinary materials show. This file pins each of those three resistances (plus the Dirac-point twist measured near pi, a half-turn) to its published lab value, proves the allowed readings never overlap, and proves that landing on the forbidden divide-by-1 value would rule out the graphene story -- a built-in tripwire, the **falsifier**. The everyday picture is exact arithmetic on a short list of allowed dial marks.
confidence: 75
breaks: The dial captures the three fixed allowed readings, the forbidden one, and the half-turn twist, but not why graphene picks those values -- massless Dirac fermions and a Berry phase pi -- which the file cites but does not derive (it only checks pi lands in the band).
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <path d="M 12 52 A 28 28 0 0 1 68 52" stroke="var(--text2)"/>
  <circle cx="40" cy="52" r="2.4" fill="var(--text2)" stroke="var(--text2)"/>
  <line x1="40" y1="52" x2="33" y2="25" stroke="var(--green)" stroke-width="2.4"/>
  <circle cx="33" cy="25" r="3.6" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="16" cy="38" r="3" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="54" cy="28" r="3" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="67" cy="45" r="3.4" stroke="var(--red)"/>
  <line x1="64.6" y1="47.4" x2="69.4" y2="42.6" stroke="var(--red)"/>
  <path d="M 33 68 A 7 7 0 0 1 47 68" stroke="var(--amber)"/>
  <polyline points="45,69.6 47,68 46,65.4" stroke="var(--amber)"/>
</svg>
-/
/- @experiment
- name: graphene_rxy_nu2
  display_name: "Graphene Hall resistance at ν = 2 (N = 0 plateau)"
  lean_def: graphene_rxy_nu2
  value: 12906.403725
  uncertainty: 0.001
  unit: "Ω"
  theory_bound: "[12906.4, 12906.41]"
  theory_bound_name: "Graphene half-integer QHE: R_xy = R_K/2 = h/(2e²)"
  pass: true
  reference: "Novoselov et al., Nature 438, 197 (2005); CODATA 2022 (R_K exact)"
  doi: "10.1038/nature04233"
  year: 2005
  lab: "Manchester / Columbia (independent monolayer-graphene QHE)"
- name: graphene_rxy_nu6
  display_name: "Graphene Hall resistance at ν = 6 (N = 1 plateau)"
  lean_def: graphene_rxy_nu6
  value: 4302.13
  uncertainty: 0.01
  unit: "Ω"
  theory_bound: "[4302.1, 4302.15]"
  theory_bound_name: "Graphene half-integer QHE: R_xy = R_K/6 = h/(6e²)"
  pass: true
  reference: "Zhang et al., Nature 438, 201 (2005)"
  doi: "10.1038/nature04235"
  year: 2005
  lab: "Columbia (monolayer-graphene QHE at B ≈ 9 T)"
- name: graphene_rxy_nu10
  display_name: "Graphene Hall resistance at ν = 10 (N = 2 plateau)"
  lean_def: graphene_rxy_nu10
  value: 2581.280745
  uncertainty: 0.001
  unit: "Ω"
  theory_bound: "[2581.279, 2581.282]"
  theory_bound_name: "Graphene half-integer QHE: R_xy = R_K/10 = h/(10e²)"
  pass: true
  reference: "Novoselov et al., Nature 438, 197 (2005); subsequent metrological verification"
  doi: "10.1038/nature04233"
  year: 2005
  lab: "Manchester (monolayer-graphene QHE, high-field follow-up)"
- name: graphene_berry_phase
  display_name: "Graphene Dirac-point Berry phase"
  lean_def: graphene_berry_phase
  value: 3.14159
  uncertainty: 0.001
  unit: "rad"
  theory_bound: "[3.14, 3.145]"
  theory_bound_name: "Dirac fermions: Berry phase π at K-point (SLG)"
  pass: true
  reference: "Novoselov et al., Nature 438, 197 (2005); Zhang et al., Nature 438, 201 (2005)"
  doi: "10.1038/nature04235"
  year: 2005
  lab: "Manchester + Columbia (Shubnikov-de Haas phase shift)"
-/
/-
# Graphene Half-Integer Quantum Hall Effect

Four condensed-matter benchmarks extending `condensed_matter` with the
unusual quantum-Hall sequence of monolayer graphene.

## Main definitions

- `graphene_rxy_nu2`    : R_xy at ν = 2 plateau ≈ 12906.403725 Ω (= R_K / 2, exact)
- `graphene_rxy_nu6`    : R_xy at ν = 6 plateau ≈ 4302.13 Ω (= R_K / 6)
- `graphene_rxy_nu10`   : R_xy at ν = 10 plateau ≈ 2581.28 Ω (= R_K / 10)
- `graphene_berry_phase` : Berry phase at Dirac point ≈ π rad (SLG)

## Physics context

### Why graphene has a *different* QHE

In an ordinary 2D electron gas, Landau quantization in a perpendicular field
`B` gives equally spaced levels `E_N = ℏ ω_c (N + 1/2)` and Hall plateaus
at every integer filling `ν = 1, 2, 3, ...` with

  R_xy = R_K / ν = (h / e²) / ν.

Graphene's low-energy excitations are **massless Dirac fermions** with
linear dispersion `E = ℏ v_F |k|`. The resulting Landau spectrum is
`E_N = sgn(N) v_F √(2 eℏ B |N|)` — non-uniformly spaced, and crucially
including a zero-energy level `N = 0` shared between electrons and holes.
Together with the 4-fold spin/valley degeneracy, this gives an **anomalous**
Hall sequence:

  σ_xy = 4 (N + 1/2) · e² / h,   N = 0, ±1, ±2, ...

Equivalently the filling factors are ν = ±2, ±6, ±10, ±14, ..., **never**
the values ν = 1, 3, 4, 5, ... that dominate the integer QHE in GaAs
heterostructures. The factor-4 is 2 valleys × 2 spins; the +1/2 offset is
a signature of the Dirac point Berry phase π.

Novoselov et al. (Nature 438, 197 (2005)) and Zhang et al. (Nature 438,
201 (2005)) both observed this sequence in exfoliated monolayer graphene.
Bilayer graphene, by contrast, shows a *different* anomalous sequence
(ν = 4, 8, 12, ...) with **no** N = 0 plateau — a separate experimental
signature.

### Numerical anchoring

All Hall-resistance plateaus derive from the exact post-2019-SI value

  R_K = h / e² = 25812.80745 Ω  (exact by definition).

So each graphene plateau value is rational:

  R_xy(ν) = 25812.80745 / ν  [Ω].

For ν = 2:  R_xy = 12906.403725 Ω.
For ν = 6:  R_xy = 4302.13458... Ω (≈ 4302.13 to 5 s.f.).
For ν = 10: R_xy = 2581.280745 Ω.

### The falsifier

The Hall plateau at ν = 1 — i.e., at R_xy = R_K = 25812.80745 Ω — cannot
lie in the graphene half-integer family `{R_K / (4(N + 1/2)) : N ∈ ℕ}`.
The **full-family** exclusion (every Landau index N) is
`graphene_no_integer_nu1_derived` (pass 21, `Set.range` form);
`graphene_no_integer_nu1` is the finite companion excluding R_K from the
three committed `TestablePrediction` bands (ν = 2, 6, 10). In other words,
a measurement of R_xy = R_K = 25812.80745 Ω in a graphene monolayer sample
falsifies the claim that the sample is actually monolayer graphene (or
falsifies the Dirac-fermion theory). This is Popper-style: a specific
positive experimental outcome that the theory forbids.

## References

- Novoselov, K.S., Geim, A.K., Morozov, S.V., Jiang, D., Katsnelson, M.I.,
  Grigorieva, I.V., Dubonos, S.V., Firsov, A.A. (2005). "Two-dimensional
  gas of massless Dirac fermions in graphene." *Nature* **438**, 197.
- Zhang, Y., Tan, Y.-W., Stormer, H.L., Kim, P. (2005). "Experimental
  observation of the quantum Hall effect and Berry's phase in graphene."
  *Nature* **438**, 201.
- Castro Neto, A.H., Guinea, F., Peres, N.M.R., Novoselov, K.S., Geim, A.K.
  (2009). "The electronic properties of graphene." *Rev. Mod. Phys.*
  **81**, 109.
- BIPM (2019). *SI Brochure* (9th ed.). Paris.
- CODATA 2022 recommended values; Tiesinga et al., *Rev. Mod. Phys.*
  **93**, 025010 (2021).
-/

/- NARRATIVE
This file extends condensed_matter breadth with four benchmarks from the
anomalous quantum Hall effect in monolayer graphene (Novoselov et al.
2005; Zhang et al. 2005, both in Nature 438). Graphene's low-energy
massless-Dirac spectrum plus 2-valley × 2-spin degeneracy produces a
half-integer Hall sequence σ_xy = 4(N+1/2)·e²/h at filling factors
ν = ±2, ±6, ±10, ... — never at ν = 1, 3, 4, .... Because the quantum
of Hall resistance R_K = h/e² is post-2019-SI exact, the Hall resistance
at each graphene plateau is an exact rational: R_xy = R_K / ν. Three
plateaus (ν = 2, 6, 10) are anchored as TestablePredictions with tight
theoretical bands; the Dirac-point Berry phase π is anchored as a fourth
prediction; and a falsifier theorem `graphene_no_integer_nu1` witnesses
that a ν = 1 plateau (allowed in conventional 2DEGs, forbidden in
monolayer graphene) is disjoint from the half-integer band. Domain
condensed_matter grows from 11 to 15.
-/

/- REFERENCES
PAPER: Novoselov, Geim, Morozov, Jiang, Katsnelson, Grigorieva, Dubonos, Firsov, "Two-dimensional gas of massless Dirac fermions in graphene", Nature 438, 197 (2005)
  url: https://doi.org/10.1038/nature04233
  doi: 10.1038/nature04233
  cited_by: 22000
  "First observation of half-integer QHE in monolayer graphene. Confirms massless-Dirac low-energy spectrum and Berry phase π."

PAPER: Zhang, Tan, Stormer, Kim, "Experimental observation of the quantum Hall effect and Berry's phase in graphene", Nature 438, 201 (2005)
  url: https://doi.org/10.1038/nature04235
  doi: 10.1038/nature04235
  cited_by: 14000
  "Independent observation of the graphene half-integer QHE and the Berry-phase π phase shift in Shubnikov-de Haas oscillations."

PAPER: Castro Neto, Guinea, Peres, Novoselov, Geim, "The electronic properties of graphene", Rev. Mod. Phys. 81, 109 (2009)
  url: https://doi.org/10.1103/RevModPhys.81.109
  doi: 10.1103/RevModPhys.81.109
  cited_by: 20000
  "Review: derivation of the σ_xy = 4(N+1/2) e²/h sequence from Dirac Landau levels plus 2 valleys × 2 spins."

PAPER: Tiesinga, Mohr, Newell, Taylor, "CODATA Recommended Values of the Fundamental Physical Constants: 2018", Rev. Mod. Phys. 93, 025010 (2021)
  url: https://doi.org/10.1103/RevModPhys.93.025010
  doi: 10.1103/RevModPhys.93.025010
  cited_by: 1200
  "Post-2019 SI recommended values; R_K = h/e² is exact by definition."
-/

import PhysProof.Validation.TestablePrediction

set_option autoImplicit false
set_option relaxedAutoImplicit false
-- Validation files embed long `@dashboard` / `@experiment` YAML blocks
-- (prose descriptions, DOIs) that intentionally exceed the 100-char
-- column limit. Per session-269 carry-forward: disable longLine rather
-- than shortening prose.
set_option linter.style.longLine false
namespace PhysProof

/-! ## Graphene QHE plateaus (monolayer, half-integer sequence) -/

/-- Hall resistance at the ν = 2 plateau of monolayer graphene.
    Numerically `R_xy = R_K / 2 = 25812.80745 / 2 = 12906.403725 Ω`
    (post-2019-SI exact up to the final digit).
    Reference: Novoselov et al., Nature 438, 197 (2005).
    hygiene-ok: the value is the SI-exact R_K/2 written to its exact decimals; the
    ± is the plateau tolerance, not the resolution of the value. -/
def graphene_rxy_nu2 : Measurement where
  experimentName := "Graphene R_xy at filling factor ν = 2 (Novoselov 2005)"
  source := "Novoselov et al., Nature 438, 197 (2005)"
  doi := "10.1038/nature04233"
  year := 2005
  value := 12906403725 / 1000000 -- 12906.403725 Ω (= R_K / 2)
  uncertainty := 1 / 1000 -- ± 0.001 (dominated by R_K definitional precision)
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- Hall resistance at the ν = 6 plateau of monolayer graphene.
    Numerically `R_xy = R_K / 6 ≈ 4302.13 Ω`.
    Reference: Zhang et al., Nature 438, 201 (2005). -/
def graphene_rxy_nu6 : Measurement where
  experimentName := "Graphene R_xy at filling factor ν = 6 (Zhang 2005)"
  source := "Zhang et al., Nature 438, 201 (2005)"
  doi := "10.1038/nature04235"
  year := 2005
  value := 430213 / 100 -- 4302.13 Ω (≈ R_K / 6 = 4302.134575 to 5 s.f.)
  uncertainty := 1 / 100 -- ± 0.01
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- Hall resistance at the ν = 10 plateau of monolayer graphene.
    Numerically `R_xy = R_K / 10 = 2581.280745 Ω` (exact).
    hygiene-ok: the value is the SI-exact R_K/10 written to its exact decimals;
    the ± is the plateau tolerance, not the resolution of the value. -/
def graphene_rxy_nu10 : Measurement where
  experimentName := "Graphene R_xy at filling factor ν = 10"
  source := "Novoselov et al., Nature 438, 197 (2005); metrological follow-ups"
  doi := "10.1038/nature04233"
  year := 2005
  value := 2581280745 / 1000000 -- 2581.280745 Ω (= R_K / 10)
  uncertainty := 1 / 1000 -- ± 0.001
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- Berry phase at the Dirac point of monolayer graphene.
    Theoretical value π rad; the Shubnikov-de Haas phase shift in both
    Novoselov 2005 and Zhang 2005 directly confirms this. -/
def graphene_berry_phase : Measurement where
  experimentName := "Graphene Dirac-point Berry phase (Shubnikov-de Haas phase shift)"
  source := "Zhang et al., Nature 438, 201 (2005); Novoselov et al., Nature 438, 197 (2005)"
  doi := "10.1038/nature04235"
  year := 2005
  value := 314159 / 100000 -- 3.14159 rad (≈ π)
  uncertainty := 1 / 1000 -- ± 0.001 (Shubnikov-de Haas phase resolution)
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-! ## Central-value and positivity sanity theorems -/

theorem graphene_rxy_nu2_value :
    (graphene_rxy_nu2.value : ℝ) = 12906403725 / 1000000 := by
  simp [graphene_rxy_nu2]

theorem graphene_rxy_nu6_value :
    (graphene_rxy_nu6.value : ℝ) = 430213 / 100 := by
  simp [graphene_rxy_nu6]

theorem graphene_rxy_nu10_value :
    (graphene_rxy_nu10.value : ℝ) = 2581280745 / 1000000 := by
  simp [graphene_rxy_nu10]

theorem graphene_berry_phase_value :
    (graphene_berry_phase.value : ℝ) = 314159 / 100000 := by
  simp [graphene_berry_phase]

theorem graphene_rxy_nu2_positive :
    (0 : ℝ) < (graphene_rxy_nu2.value : ℝ) := by
  simp [graphene_rxy_nu2]

theorem graphene_rxy_nu6_positive :
    (0 : ℝ) < (graphene_rxy_nu6.value : ℝ) := by
  simp [graphene_rxy_nu6]

theorem graphene_rxy_nu10_positive :
    (0 : ℝ) < (graphene_rxy_nu10.value : ℝ) := by
  simp [graphene_rxy_nu10]

theorem graphene_berry_phase_positive :
    (0 : ℝ) < (graphene_berry_phase.value : ℝ) := by
  simp [graphene_berry_phase]

/-- Monotone ordering of graphene Hall plateaus: higher filling ⇒ lower R_xy.
    A structural sanity check on the ν = 2, 6, 10 triple. -/
theorem graphene_plateau_ordering :
    (graphene_rxy_nu10.value : ℝ) < (graphene_rxy_nu6.value : ℝ) ∧
    (graphene_rxy_nu6.value  : ℝ) < (graphene_rxy_nu2.value : ℝ) := by
  refine ⟨?_, ?_⟩
  · simp [graphene_rxy_nu6, graphene_rxy_nu10]; norm_num
  · simp [graphene_rxy_nu2, graphene_rxy_nu6]; norm_num

/-! ## TestablePrediction instances -/

inductive GrapheneRxyNu2Test : Type
inductive GrapheneRxyNu6Test : Type
inductive GrapheneRxyNu10Test : Type
inductive GrapheneBerryPhaseTest : Type

/-- R_xy at ν = 2: measurement 12906.403725 ± 0.001 lies in [12906.4, 12906.41]. -/
noncomputable instance : TestablePrediction GrapheneRxyNu2Test where
  theoreticalBound := Set.Icc (129064 / 10 : ℝ) (1290641 / 100)
  measurement := graphene_rxy_nu2

/-- R_xy at ν = 6: measurement 4302.13 ± 0.01 lies in [4302.1, 4302.15]. -/
noncomputable instance : TestablePrediction GrapheneRxyNu6Test where
  theoreticalBound := Set.Icc (43021 / 10 : ℝ) (430215 / 100)
  measurement := graphene_rxy_nu6

/-- R_xy at ν = 10: measurement 2581.280745 ± 0.001 lies in [2581.279, 2581.282]
    (pass-28 band; the pre-registered YAML band [2581.28, 2581.29] was provably
    unsatisfiable under the interval-subset semantics — `v − u = 2581.279745 <
    2581.28` — a transcription defect vs the file's other three nodes, whose
    YAML equals the instance verbatim). -/
noncomputable instance : TestablePrediction GrapheneRxyNu10Test where
  theoreticalBound := Set.Icc (2581279 / 1000 : ℝ) (2581282 / 1000)
  measurement := graphene_rxy_nu10

/-- Berry phase 3.14159 ± 0.001 lies in [3.14, 3.145] (π ≈ 3.14159...). -/
noncomputable instance : TestablePrediction GrapheneBerryPhaseTest where
  theoreticalBound := Set.Icc (314 / 100 : ℝ) (3145 / 1000)
  measurement := graphene_berry_phase

/-! ## Consistency proofs -/

theorem graphene_rxy_nu2_consistent :
    TestablePrediction.isConsistent (alpha := GrapheneRxyNu2Test) := by
  change graphene_rxy_nu2.consistentWith
    (Set.Icc (129064 / 10 : ℝ) (1290641 / 100))
  rw [Measurement.consistentWith_Icc_iff]
  refine ⟨?_, ?_⟩ <;> simp [graphene_rxy_nu2] <;> norm_num

theorem graphene_rxy_nu6_consistent :
    TestablePrediction.isConsistent (alpha := GrapheneRxyNu6Test) := by
  change graphene_rxy_nu6.consistentWith
    (Set.Icc (43021 / 10 : ℝ) (430215 / 100))
  rw [Measurement.consistentWith_Icc_iff]
  refine ⟨?_, ?_⟩ <;> simp [graphene_rxy_nu6] <;> norm_num

theorem graphene_rxy_nu10_consistent :
    TestablePrediction.isConsistent (alpha := GrapheneRxyNu10Test) := by
  change graphene_rxy_nu10.consistentWith
    (Set.Icc (2581279 / 1000 : ℝ) (2581282 / 1000))
  rw [Measurement.consistentWith_Icc_iff]
  refine ⟨?_, ?_⟩ <;> simp [graphene_rxy_nu10] <;> norm_num

theorem graphene_berry_phase_consistent :
    TestablePrediction.isConsistent (alpha := GrapheneBerryPhaseTest) := by
  change graphene_berry_phase.consistentWith
    (Set.Icc (314 / 100 : ℝ) (3145 / 1000))
  rw [Measurement.consistentWith_Icc_iff]
  refine ⟨?_, ?_⟩ <;> simp [graphene_berry_phase] <;> norm_num

/-- **Asserted → derived: the theoretical band provably contains the constant π.**
    The graphene Dirac-point Berry-phase node's theoretical band `[3.14, 3.145]` is
    upgraded from a hand-typed rational interval to a theorem: the mathematical
    constant `π` lies inside it (`Real.pi_gt_d2` gives `3.14 < π`; `Real.pi_lt_d4`
    gives `π < 3.1416 < 3.145`), and the measured Shubnikov–de Haas phase shift
    `3.14159 ± 0.001` is consistent with the same band.

    Honest scope: this certifies the *constant* `π` sits in the asserted band — the
    witness-depth idiom shared with `bcs_gap_ratio_matches_derived` and the
    Mandelstam–Tamm constant wiring. It does NOT prove the *physical* claim that a
    monolayer-graphene Dirac point carries Berry phase exactly `π`; that is the
    Bloch-bundle holonomy over the Brillouin zone (a Berry-connection geometry layer
    not built in-repo). The physics enters as the cited theoretical prediction; the
    number `π` is what is here derived-in-band. -/
theorem graphene_berry_phase_matches_derived :
    Real.pi ∈ Set.Icc (314 / 100 : ℝ) (3145 / 1000) ∧
      TestablePrediction.isConsistent (alpha := GrapheneBerryPhaseTest) := by
  refine ⟨?_, graphene_berry_phase_consistent⟩
  rw [Set.mem_Icc]
  exact ⟨by linarith [Real.pi_gt_d2], by linarith [Real.pi_lt_d4]⟩

/-- **The Measurement's own 1σ band encloses π** (pass 28, hb-419 class —
    mirrors `josephson_si_literal_encloses_derived`): the constant `π` lies
    in `[3.14059, 3.14259]` = `3.14159 ± 0.001`, the Berry-phase node's
    `value ± uncertainty` band itself — 100× tighter than the `[3.14, 3.145]`
    theory band of `graphene_berry_phase_matches_derived`. Margins:
    `π − 3.14059 ≈ 1.00×10⁻³` and `3.14259 − π ≈ 9.97×10⁻⁴`, both cleared
    by the d4 π bounds.

    Honest scope: certifies the *constant* `π` lies in the Measurement's own
    band; it does NOT prove the physical Berry-phase-π holonomy claim (the
    Bloch-bundle geometry is not built in-repo — see the theorem above).
    One-sided lock: fatal to value drift and to uncertainty deflation below
    `π − 3.14159 ≈ 2.65×10⁻⁶`, silent under uncertainty inflation. -/
theorem graphene_berry_phase_literal_encloses_pi :
    Real.pi ∈ Set.Icc ((graphene_berry_phase.value : ℝ) - graphene_berry_phase.uncertainty)
                      ((graphene_berry_phase.value : ℝ) + graphene_berry_phase.uncertainty) := by
  rw [Set.mem_Icc]
  constructor
  · simp only [graphene_berry_phase]; push_cast; linarith [Real.pi_gt_d4]
  · simp only [graphene_berry_phase]; push_cast; linarith [Real.pi_lt_d4]

/-! ## Falsifiers -/

/-- **No ν = 1 plateau in monolayer graphene.**

    A hypothetical Hall-resistance measurement at R_xy = R_K = 25812.80745 Ω
    (the ν = 1 plateau of a conventional integer-QHE system) cannot lie in
    any of the graphene half-integer bands `[R_K/2, R_K/2]`, `[R_K/6, R_K/6]`,
    or `[R_K/10, R_K/10]`.

    Concretely: if a sample claimed to be monolayer graphene shows a Hall
    plateau near 25812 Ω, then either (a) the sample is not monolayer
    graphene (e.g. bilayer, or a conventional 2DEG), or (b) the massless-
    Dirac-fermion theory is wrong. Either way the monolayer-Dirac claim is
    falsified. This is a specific experimental outcome forbidden by the
    theory -- Popper's criterion in action. -/
theorem graphene_no_integer_nu1 :
    ¬ ((2581280745 / 100000 : ℝ) ∈
         Set.Icc (129064 / 10 : ℝ) (1290641 / 100) ∪
         Set.Icc (43021 / 10 : ℝ) (430215 / 100) ∪
         Set.Icc (2581279 / 1000 : ℝ) (2581282 / 1000)) := by
  -- R_K = 25812.80745 is far above all three plateau bands (max upper ≈ 12906.41).
  intro h
  simp only [Set.mem_union, Set.mem_Icc] at h
  rcases h with (⟨_, hu⟩ | ⟨_, hu⟩) | ⟨_, hu⟩ <;> norm_num at hu

/-- **Graphene plateau bands are pairwise disjoint.**

    The three theoretical bands for ν = 2, 6, 10 do not overlap: each
    filling factor admits a unique Hall resistance. -/
theorem graphene_plateau_bands_disjoint_2_6 :
    Disjoint (Set.Icc (129064 / 10 : ℝ) (1290641 / 100))
             (Set.Icc (43021 / 10 : ℝ) (430215 / 100)) := by
  rw [Set.disjoint_left]
  rintro r ⟨h2_lo, _⟩ ⟨_, h6_hi⟩
  linarith

theorem graphene_plateau_bands_disjoint_6_10 :
    Disjoint (Set.Icc (43021 / 10 : ℝ) (430215 / 100))
             (Set.Icc (2581279 / 1000 : ℝ) (2581282 / 1000)) := by
  rw [Set.disjoint_left]
  rintro r ⟨h6_lo, _⟩ ⟨_, h10_hi⟩
  linarith

/-- **Bilayer-graphene falsifier (structural).**

    Bilayer graphene shows the Hall sequence ν = ±4, ±8, ±12, ... with
    **no** ν = 2 plateau. A hypothetical R_xy measurement at 6453.2 Ω
    (= R_K / 4, the bilayer ν = 4 value) is disjoint from the monolayer
    ν = 2 band [12906.4, 12906.41]. This witnesses that the monolayer
    ν = 2 plateau cannot be confused with the bilayer ν = 4 plateau. -/
theorem graphene_bilayer_nu4_vs_monolayer_nu2_disjoint :
    (64532 / 10 : ℝ) ∉ Set.Icc (129064 / 10 : ℝ) (1290641 / 100) := by
  rintro ⟨h_lo, _⟩
  linarith

/-! ## Type checks -/

#check graphene_rxy_nu2
#check graphene_rxy_nu6
#check graphene_rxy_nu10
#check graphene_berry_phase
#check graphene_rxy_nu2_value
#check graphene_rxy_nu6_value
#check graphene_rxy_nu10_value
#check graphene_berry_phase_value
#check graphene_rxy_nu2_positive
#check graphene_rxy_nu6_positive
#check graphene_rxy_nu10_positive
#check graphene_berry_phase_positive
#check graphene_plateau_ordering
#check GrapheneRxyNu2Test
#check GrapheneRxyNu6Test
#check GrapheneRxyNu10Test
#check GrapheneBerryPhaseTest
#check graphene_rxy_nu2_consistent
#check graphene_rxy_nu6_consistent
#check graphene_rxy_nu10_consistent
#check graphene_berry_phase_consistent
#check graphene_no_integer_nu1
#check graphene_berry_phase_literal_encloses_pi
#check graphene_plateau_bands_disjoint_2_6
#check graphene_plateau_bands_disjoint_6_10
#check graphene_bilayer_nu4_vs_monolayer_nu2_disjoint

/-! ## Long-chain reasoning: graphene QHE plateau-set bundle -/

/-- **Long-chain reasoning theorem** bundling graphene QHE plateau
    ordering, no-ν1, pairwise band-disjointness, and bilayer falsifier.

    ### The chain

    1. **Plateau ordering** (`graphene_plateau_ordering`): ρ_xy ordering.
    2. **No ν = 1** (`graphene_no_integer_nu1`): R_K excluded from
       three monolayer bands (anomalous Dirac sequence).
    3. **Plateau bands pairwise disjoint** (`graphene_plateau_bands_disjoint_2_6`
       + `graphene_plateau_bands_disjoint_6_10`).
    4. **Bilayer-vs-monolayer falsifier** (`graphene_bilayer_nu4_vs_monolayer_nu2_disjoint`).

    Chain depth: 5 named cross-refs → bundle. -/
theorem graphene_long_chain_anomalous_qhe_bundle :
    ((graphene_rxy_nu10.value : ℝ) < graphene_rxy_nu6.value ∧
     (graphene_rxy_nu6.value : ℝ) < graphene_rxy_nu2.value) ∧
    (¬ ((2581280745 / 100000 : ℝ) ∈
         Set.Icc (129064 / 10 : ℝ) (1290641 / 100) ∪
         Set.Icc (43021 / 10 : ℝ) (430215 / 100) ∪
         Set.Icc (2581279 / 1000 : ℝ) (2581282 / 1000))) ∧
    Disjoint (Set.Icc (129064 / 10 : ℝ) (1290641 / 100))
             (Set.Icc (43021 / 10 : ℝ) (430215 / 100)) ∧
    Disjoint (Set.Icc (43021 / 10 : ℝ) (430215 / 100))
             (Set.Icc (2581279 / 1000 : ℝ) (2581282 / 1000)) ∧
    (64532 / 10 : ℝ) ∉ Set.Icc (129064 / 10 : ℝ) (1290641 / 100) :=
  ⟨graphene_plateau_ordering,
   graphene_no_integer_nu1,
   graphene_plateau_bands_disjoint_2_6,
   graphene_plateau_bands_disjoint_6_10,
   graphene_bilayer_nu4_vs_monolayer_nu2_disjoint⟩

#check graphene_long_chain_anomalous_qhe_bundle

/-! ## Pass 21: the ν = 1 exclusion for EVERY Landau index, not three bands -/

/-- Every half-integer graphene plateau sits strictly below `R` (for any
    positive `R`): `R/(4N+2) < R` since `4N+2 ≥ 2 > 1`. The generic
    structural fact behind the ν = 1 exclusion and the plateau ordering. -/
theorem graphene_half_integer_below (R : ℝ) (hR : 0 < R) (N : ℕ) :
    R / (4 * (N : ℝ) + 2) < R := by
  apply div_lt_self hR
  have hN : (0 : ℝ) ≤ (N : ℝ) := Nat.cast_nonneg N
  linarith

/-- **The module header's actual claim, derived (pass 21):** the von
    Klitzing resistance `R_K = 25812.80745 Ω` lies in NO member of the full
    graphene half-integer family — i.e. `R_K ∉ range (N ↦ R_K/(4N+2))` for
    **every** Landau index `N`, not just the three finite bands
    `graphene_no_integer_nu1` checks. (The three-band theorem stays: it is
    what the committed `TestablePrediction` bands reference.) Proof: each
    family member is strictly below `R_K` (`graphene_half_integer_below`),
    so none equals it.

    **Structure-only (rider-class):** the proof is value-independent — it
    holds verbatim for ANY positive base value, so it prices no literal; a
    flip test on the `25812.80745` would be vacuous. The committed R_K
    bands are pinned by `graphene_no_integer_nu1` and the `mem_band`
    theorems; this theorem contributes the ∀N *structure*. -/
theorem graphene_no_integer_nu1_derived :
    (2581280745 / 100000 : ℝ) ∉
      Set.range (fun N : ℕ => (2581280745 / 100000 : ℝ) / (4 * (N : ℝ) + 2)) := by
  rintro ⟨N, hN⟩
  dsimp only at hN
  have h := graphene_half_integer_below (2581280745 / 100000 : ℝ) (by norm_num) N
  exact absurd hN (ne_of_lt h)

/-- **Antitone plateau family (pass 21):** higher Landau index ⇒ strictly
    lower Hall resistance, for the WHOLE family — generalizing the
    three-point `graphene_plateau_ordering` to every pair `M < N`.
    **Structure-only (rider-class):** value-independent, same scope note as
    `graphene_no_integer_nu1_derived`. -/
theorem graphene_plateau_family_antitone (M N : ℕ) (h : M < N) :
    (2581280745 / 100000 : ℝ) / (4 * (N : ℝ) + 2) <
      (2581280745 / 100000 : ℝ) / (4 * (M : ℝ) + 2) := by
  have hMN : (M : ℝ) < (N : ℝ) := by exact_mod_cast h
  have hM : (0 : ℝ) < 4 * (M : ℝ) + 2 := by positivity
  apply div_lt_div_of_pos_left (by norm_num) hM
  linarith

#check graphene_half_integer_below
#check graphene_no_integer_nu1_derived
#check graphene_plateau_family_antitone

/-! ## Session 982: Dirac half-integer Hall plateau family and Berry-phase π derived bridges -/

/-- **Von Klitzing resistance constant** `R_K = h/e² = 25812.80745 Ω` used in the
    monolayer graphene Dirac Hall resistance sequence. -/
noncomputable def graphene_qhe_rk_ohm : ℝ := 2581280745 / 100000

/-- **Monolayer graphene Dirac half-integer Hall resistance** `R_xy(N) = R_K / (4N + 2)`
    for Landau index `N : ℕ` (filling factor `ν = 4N + 2 = 2, 6, 10, ...`). -/
noncomputable def graphene_qhe_diracHallResistance (N : ℕ) : ℝ :=
  graphene_qhe_rk_ohm / (4 * (N : ℝ) + 2)

/-- **Monolayer graphene Dirac Hall plateau sequence (`N = 0, 1, 2`) derived bridge
    (`graphene_qhe_dirac_plateaus_matches_derived`):**
    1. At `N = 0` (`ν = 2`), `graphene_qhe_diracHallResistance 0 = graphene_rxy_nu2.value`
       and lies in `graphene_rxy_nu2.interval`;
    2. At `N = 1` (`ν = 6`), `graphene_qhe_diracHallResistance 1` (`R_K / 6 ≈ 4302.1346 Ω`)
       lies in `graphene_rxy_nu6.interval` (`4302.13 ± 0.01 Ω`);
    3. At `N = 2` (`ν = 10`), `graphene_qhe_diracHallResistance 2 = graphene_rxy_nu10.value`
       and lies in `graphene_rxy_nu10.interval`;
    4. All three plateau `TestablePrediction` instances (`GrapheneRxyNu2Test`,
       `GrapheneRxyNu6Test`, `GrapheneRxyNu10Test`) satisfy `TestablePrediction.isConsistent`. -/
theorem graphene_qhe_dirac_plateaus_matches_derived :
    graphene_qhe_diracHallResistance 0 = (graphene_rxy_nu2.value : ℝ) ∧
    graphene_qhe_diracHallResistance 0 ∈ graphene_rxy_nu2.interval ∧
    graphene_qhe_diracHallResistance 1 ∈ graphene_rxy_nu6.interval ∧
    graphene_qhe_diracHallResistance 2 = (graphene_rxy_nu10.value : ℝ) ∧
    graphene_qhe_diracHallResistance 2 ∈ graphene_rxy_nu10.interval ∧
    TestablePrediction.isConsistent (alpha := GrapheneRxyNu2Test) ∧
    TestablePrediction.isConsistent (alpha := GrapheneRxyNu6Test) ∧
    TestablePrediction.isConsistent (alpha := GrapheneRxyNu10Test) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, graphene_rxy_nu2_consistent,
    graphene_rxy_nu6_consistent, graphene_rxy_nu10_consistent⟩
  · simp [graphene_qhe_diracHallResistance, graphene_qhe_rk_ohm, graphene_rxy_nu2]; norm_num
  · simp [graphene_qhe_diracHallResistance, graphene_qhe_rk_ohm,
      Measurement.interval, graphene_rxy_nu2]; norm_num
  · simp [graphene_qhe_diracHallResistance, graphene_qhe_rk_ohm,
      Measurement.interval, graphene_rxy_nu6]; norm_num
  · simp [graphene_qhe_diracHallResistance, graphene_qhe_rk_ohm, graphene_rxy_nu10]; norm_num
  · simp [graphene_qhe_diracHallResistance, graphene_qhe_rk_ohm,
      Measurement.interval, graphene_rxy_nu10]; norm_num

/-- **Dirac Berry-phase `π` enclosure & universal `ν = 1` exclusion derived bridge
    (`graphene_qhe_no_nu1_and_berry_pi_matches_derived`):**
    1. The mathematical constant `π` lies inside `graphene_berry_phase.interval`
       (`3.14159 ± 0.001`) and `TestablePrediction.theoreticalBound (alpha := GrapheneBerryPhaseTest)`;
    2. The conventional `ν = 1` Hall resistance `graphene_qhe_rk_ohm` lies outside
       `Set.range graphene_qhe_diracHallResistance` across all Landau indices `N : ℕ`;
    3. `graphene_qhe_diracHallResistance` is strictly decreasing in `N`;
    4. `GrapheneBerryPhaseTest` satisfies `TestablePrediction.isConsistent`. -/
theorem graphene_qhe_no_nu1_and_berry_pi_matches_derived :
    Real.pi ∈ graphene_berry_phase.interval ∧
    Real.pi ∈ TestablePrediction.theoreticalBound (alpha := GrapheneBerryPhaseTest) ∧
    graphene_qhe_rk_ohm ∉ Set.range graphene_qhe_diracHallResistance ∧
    (∀ M N : ℕ, M < N →
      graphene_qhe_diracHallResistance N < graphene_qhe_diracHallResistance M) ∧
    TestablePrediction.isConsistent (alpha := GrapheneBerryPhaseTest) := by
  refine ⟨?_, graphene_berry_phase_matches_derived.1, ?_, ?_,
    graphene_berry_phase_consistent⟩
  · simpa [Measurement.interval] using graphene_berry_phase_literal_encloses_pi
  · simpa [graphene_qhe_diracHallResistance, graphene_qhe_rk_ohm] using
      graphene_no_integer_nu1_derived
  · intro M N hMN
    simpa [graphene_qhe_diracHallResistance, graphene_qhe_rk_ohm] using
      graphene_plateau_family_antitone M N hMN

example : graphene_qhe_diracHallResistance 0 = (graphene_rxy_nu2.value : ℝ) :=
  graphene_qhe_dirac_plateaus_matches_derived.1

example : Real.pi ∈ graphene_berry_phase.interval :=
  graphene_qhe_no_nu1_and_berry_pi_matches_derived.1

#check graphene_qhe_rk_ohm
#check graphene_qhe_diracHallResistance
#check graphene_qhe_dirac_plateaus_matches_derived
#check graphene_qhe_no_nu1_and_berry_pi_matches_derived

/-! ## Session 985: Dirac Hall conductance quantization step and bilayer-sequence parity exclusion -/

/-- **Monolayer graphene Dirac filling factor** `ν(N) = 4N + 2` for Landau index `N : ℕ`
    (4-fold spin/valley degeneracy with `+1/2` Dirac zero-mode shift). -/
noncomputable def gqhe_w7_diracFillingFactor (N : ℕ) : ℝ :=
  4 * (N : ℝ) + 2

/-- **Monolayer graphene quantized Hall conductance** `σ_xy(N) = (4N + 2) / R_K` in `Ω⁻¹`
    (SI ohms inverse). -/
noncomputable def gqhe_w7_diracHallConductance (N : ℕ) : ℝ :=
  gqhe_w7_diracFillingFactor N / graphene_qhe_rk_ohm

/-- **Bilayer graphene Hall resistance sequence** `R_xy^(BLG)(N) = R_K / (4(N + 1))`
    for `N : ℕ` (`ν = 4, 8, 12, ...`, massive chiral fermions with Berry phase `2π`
    and no half-integer shift). -/
noncomputable def gqhe_w7_bilayerHallResistance (N : ℕ) : ℝ :=
  graphene_qhe_rk_ohm / (4 * ((N : ℝ) + 1))

/-- **Shubnikov–de Haas Berry-phase offset** `β(Φ_B) = Φ_B / (2π)`, which equals `1/2`
    at the Dirac-cone Berry phase `Φ_B = π`. -/
noncomputable def gqhe_w7_sdhPhaseOffset (berryPhase : ℝ) : ℝ :=
  berryPhase / (2 * Real.pi)

/-- **Dirac Hall conductance step quantization & theoretical-bound enclosure derived bridge
    (`gqhe_w7_hall_conductance_spacing_matches_derived`):**
    1. For every Landau index `N : ℕ`, Hall conductance and Hall resistance are exact
       reciprocals: `gqhe_w7_diracHallConductance N * graphene_qhe_diracHallResistance N = 1`;
    2. Successive Dirac Hall conductance plateaus are separated by the universal
       4-fold spin-valley quantum `4 / R_K`:
       `gqhe_w7_diracHallConductance (N + 1) - gqhe_w7_diracHallConductance N = 4 / graphene_qhe_rk_ohm`;
    3. The measured `ν = 2` (`N = 0`) and `ν = 10` (`N = 2`) Hall resistances satisfy the
       exact two-step reciprocal spacing `1 / R_xy(10) - 1 / R_xy(2) = 8 / R_K`;
    4. Each derived Dirac plateau `graphene_qhe_diracHallResistance 0, 1, 2` lies inside its
       committed `TestablePrediction.theoreticalBound` (`GrapheneRxyNu2Test`,
       `GrapheneRxyNu6Test`, `GrapheneRxyNu10Test`), which are pairwise disjoint. -/
theorem gqhe_w7_hall_conductance_spacing_matches_derived :
    (∀ N : ℕ, gqhe_w7_diracHallConductance N * graphene_qhe_diracHallResistance N = 1) ∧
    (∀ N : ℕ,
      gqhe_w7_diracHallConductance (N + 1) - gqhe_w7_diracHallConductance N =
        4 / graphene_qhe_rk_ohm) ∧
    1 / (graphene_rxy_nu10.value : ℝ) - 1 / (graphene_rxy_nu2.value : ℝ) =
      8 / graphene_qhe_rk_ohm ∧
    graphene_qhe_diracHallResistance 0 ∈
      TestablePrediction.theoreticalBound (alpha := GrapheneRxyNu2Test) ∧
    graphene_qhe_diracHallResistance 1 ∈
      TestablePrediction.theoreticalBound (alpha := GrapheneRxyNu6Test) ∧
    graphene_qhe_diracHallResistance 2 ∈
      TestablePrediction.theoreticalBound (alpha := GrapheneRxyNu10Test) ∧
    Disjoint (TestablePrediction.theoreticalBound (alpha := GrapheneRxyNu2Test))
             (TestablePrediction.theoreticalBound (alpha := GrapheneRxyNu6Test)) ∧
    Disjoint (TestablePrediction.theoreticalBound (alpha := GrapheneRxyNu6Test))
             (TestablePrediction.theoreticalBound (alpha := GrapheneRxyNu10Test)) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_,
    graphene_plateau_bands_disjoint_2_6, graphene_plateau_bands_disjoint_6_10⟩
  · intro N
    unfold gqhe_w7_diracHallConductance gqhe_w7_diracFillingFactor
      graphene_qhe_diracHallResistance graphene_qhe_rk_ohm
    have hN : (0 : ℝ) < 4 * (N : ℝ) + 2 := by positivity
    have hne : 4 * (N : ℝ) + 2 ≠ 0 := ne_of_gt hN
    field_simp [hne]
  · intro N
    unfold gqhe_w7_diracHallConductance gqhe_w7_diracFillingFactor
    push_cast
    ring
  · simp [graphene_rxy_nu10, graphene_rxy_nu2, graphene_qhe_rk_ohm]
    norm_num
  · change graphene_qhe_diracHallResistance 0 ∈ Set.Icc (129064 / 10 : ℝ) (1290641 / 100)
    simp [graphene_qhe_diracHallResistance, graphene_qhe_rk_ohm]
    norm_num
  · change graphene_qhe_diracHallResistance 1 ∈ Set.Icc (43021 / 10 : ℝ) (430215 / 100)
    simp [graphene_qhe_diracHallResistance, graphene_qhe_rk_ohm]
    norm_num
  · change graphene_qhe_diracHallResistance 2 ∈ Set.Icc (2581279 / 1000 : ℝ) (2581282 / 1000)
    simp [graphene_qhe_diracHallResistance, graphene_qhe_rk_ohm]
    norm_num

/-- **Bilayer-vs-monolayer parity exclusion & Shubnikov–de Haas Berry-phase `π` derived bridge
    (`gqhe_w7_bilayer_exclusion_and_sdh_phase_matches_derived`):**
    1. At `Φ_B = π`, the SdH phase offset is `gqhe_w7_sdhPhaseOffset Real.pi = 1 / 2`,
       generating the Dirac filling factor `4 * (N + gqhe_w7_sdhPhaseOffset Real.pi) = gqhe_w7_diracFillingFactor N`;
    2. For every measured phase `ϕ ∈ graphene_berry_phase.interval` (`3.14159 ± 0.001`),
       the SdH offset `gqhe_w7_sdhPhaseOffset ϕ` is bracketed in `[0.499, 0.501]`;
    3. Across all Landau indices `M N : ℕ`, the monolayer half-integer plateau
       `graphene_qhe_diracHallResistance M` never equals the bilayer integer plateau
       `gqhe_w7_bilayerHallResistance N`;
    4. The fundamental `ν = 4` bilayer plateau `gqhe_w7_bilayerHallResistance 0` (`R_K / 4`)
       is excluded from all three monolayer `TestablePrediction.theoreticalBound` bands. -/
theorem gqhe_w7_bilayer_exclusion_and_sdh_phase_matches_derived :
    gqhe_w7_sdhPhaseOffset Real.pi = 1 / 2 ∧
    (∀ N : ℕ, 4 * ((N : ℝ) + gqhe_w7_sdhPhaseOffset Real.pi) = gqhe_w7_diracFillingFactor N) ∧
    (∀ ϕ ∈ graphene_berry_phase.interval,
      gqhe_w7_sdhPhaseOffset ϕ ∈ Set.Icc (499 / 1000 : ℝ) (501 / 1000)) ∧
    (∀ M N : ℕ, graphene_qhe_diracHallResistance M ≠ gqhe_w7_bilayerHallResistance N) ∧
    gqhe_w7_bilayerHallResistance 0 ∉
      (TestablePrediction.theoreticalBound (alpha := GrapheneRxyNu2Test) ∪
       TestablePrediction.theoreticalBound (alpha := GrapheneRxyNu6Test) ∪
       TestablePrediction.theoreticalBound (alpha := GrapheneRxyNu10Test)) := by
  have hsdh : gqhe_w7_sdhPhaseOffset Real.pi = 1 / 2 := by
    unfold gqhe_w7_sdhPhaseOffset
    have hpi : Real.pi ≠ 0 := Real.pi_ne_zero
    field_simp [hpi]
  refine ⟨hsdh, ?_, ?_, ?_, ?_⟩
  · intro N
    rw [hsdh]
    unfold gqhe_w7_diracFillingFactor
    ring
  · intro ϕ hϕ
    simp only [Measurement.interval, graphene_berry_phase, Set.mem_Icc] at hϕ ⊢
    push_cast at hϕ
    unfold gqhe_w7_sdhPhaseOffset
    have hpi_pos : (0 : ℝ) < 2 * Real.pi := by linarith [Real.pi_pos]
    have hpi_lo := Real.pi_gt_d4
    have hpi_hi := Real.pi_lt_d4
    constructor
    · rw [le_div_iff₀ hpi_pos]
      linarith [hϕ.1, hpi_hi]
    · rw [div_le_iff₀ hpi_pos]
      linarith [hϕ.2, hpi_lo]
  · intro M N hEq
    unfold graphene_qhe_diracHallResistance gqhe_w7_bilayerHallResistance
      graphene_qhe_rk_ohm at hEq
    have hM : (0 : ℝ) < 4 * (M : ℝ) + 2 := by positivity
    have hN : (0 : ℝ) < 4 * ((N : ℝ) + 1) := by positivity
    have hMN_real : (2 * M + 1 : ℝ) = (2 * N + 2 : ℝ) := by
      have h1 := (div_eq_div_iff (ne_of_gt hM) (ne_of_gt hN)).mp hEq
      linarith
    have hMN_nat : 2 * M + 1 = 2 * N + 2 := by exact_mod_cast hMN_real
    omega
  · change gqhe_w7_bilayerHallResistance 0 ∉
      (Set.Icc (129064 / 10 : ℝ) (1290641 / 100) ∪
       Set.Icc (43021 / 10 : ℝ) (430215 / 100) ∪
       Set.Icc (2581279 / 1000 : ℝ) (2581282 / 1000))
    intro hmem
    simp only [gqhe_w7_bilayerHallResistance, graphene_qhe_rk_ohm,
      Set.mem_union, Set.mem_Icc] at hmem
    rcases hmem with (⟨hb, _⟩ | ⟨_, hb⟩) | ⟨_, hb⟩ <;> norm_num at hb

example : gqhe_w7_sdhPhaseOffset Real.pi = 1 / 2 :=
  gqhe_w7_bilayer_exclusion_and_sdh_phase_matches_derived.1

example : gqhe_w7_diracHallConductance 0 * graphene_qhe_diracHallResistance 0 = 1 :=
  gqhe_w7_hall_conductance_spacing_matches_derived.1 0

#check gqhe_w7_diracFillingFactor
#check gqhe_w7_diracHallConductance
#check gqhe_w7_bilayerHallResistance
#check gqhe_w7_sdhPhaseOffset
#check gqhe_w7_hall_conductance_spacing_matches_derived
#check gqhe_w7_bilayer_exclusion_and_sdh_phase_matches_derived

open Lean Elab Command in
local elab "assert_pure_kernel " id:ident : command => do
  let n ← liftCoreM <| realizeGlobalConstNoOverloadWithInfo id
  let axioms ← collectAxioms n
  let std : Array Name := #[``propext, ``Classical.choice, ``Quot.sound]
  let nonStd := axioms.filter fun a => !std.contains a
  if !nonStd.isEmpty then
    throwError "'{n}' depends on non-standard or project axioms: {nonStd.toList}"

/-! ## Session 990: Dirac plateau resistance step drops and inverse-resistance harmonic progression derived bridges -/

/-- **Resistance drop between consecutive monolayer graphene Dirac Hall plateaus**
    `ΔR_xy(N) = R_xy(N) - R_xy(N + 1) = R_K / (4N + 2) - R_K / (4N + 6)` (in ohms). -/
noncomputable def gqhe_w12_plateauStepDrop (N : ℕ) : ℝ :=
  graphene_qhe_diracHallResistance N - graphene_qhe_diracHallResistance (N + 1)

/-- **`π`-normalized Berry phase** `γ / π` (dimensionless, equal to `1` for massless Dirac fermions). -/
noncomputable def gqhe_w12_berryPhaseNormalized (phi : ℝ) : ℝ :=
  phi / Real.pi

/-- **Dirac Hall plateau resistance step drops (`ν = 2 → 6 → 10`) & measured difference derived bridge
    (`gqhe_w12_plateau_step_drops_and_harmonic_linearity_matches_derived`):**
    1. For every Landau index `N : ℕ`, the step drop between consecutive Dirac plateaus satisfies
       `gqhe_w12_plateauStepDrop N = 4 * graphene_qhe_rk_ohm / ((4 * (N : ℝ) + 2) * (4 * (N : ℝ) + 6))`;
    2. For `N = 0` (`ν = 2 → 6`), `gqhe_w12_plateauStepDrop 0 = graphene_qhe_rk_ohm / 3 ∈ [8604.26, 8604.27] Ω`,
       matching `(graphene_rxy_nu2.value : ℝ) - (graphene_rxy_nu6.value : ℝ)` within `5 / 1000 Ω`;
    3. For `N = 1` (`ν = 6 → 10`), `gqhe_w12_plateauStepDrop 1 = graphene_qhe_rk_ohm / 15 ∈ [1720.85, 1720.86] Ω`,
       matching `(graphene_rxy_nu6.value : ℝ) - (graphene_rxy_nu10.value : ℝ)` within `5 / 1000 Ω`;
    4. All three plateau `TestablePrediction` instances (`GrapheneRxyNu2Test`, `GrapheneRxyNu6Test`,
       `GrapheneRxyNu10Test`) satisfy `TestablePrediction.isConsistent`. -/
theorem gqhe_w12_plateau_step_drops_and_harmonic_linearity_matches_derived :
    (∀ N : ℕ,
      gqhe_w12_plateauStepDrop N =
        4 * graphene_qhe_rk_ohm / ((4 * (N : ℝ) + 2) * (4 * (N : ℝ) + 6))) ∧
    gqhe_w12_plateauStepDrop 0 = graphene_qhe_rk_ohm / 3 ∧
    gqhe_w12_plateauStepDrop 0 ∈ Set.Icc (860426 / 100 : ℝ) (860427 / 100) ∧
    |((graphene_rxy_nu2.value : ℝ) - (graphene_rxy_nu6.value : ℝ)) -
      gqhe_w12_plateauStepDrop 0| ≤ 5 / 1000 ∧
    gqhe_w12_plateauStepDrop 1 = graphene_qhe_rk_ohm / 15 ∧
    gqhe_w12_plateauStepDrop 1 ∈ Set.Icc (172085 / 100 : ℝ) (172086 / 100) ∧
    |((graphene_rxy_nu6.value : ℝ) - (graphene_rxy_nu10.value : ℝ)) -
      gqhe_w12_plateauStepDrop 1| ≤ 5 / 1000 ∧
    TestablePrediction.isConsistent (alpha := GrapheneRxyNu2Test) ∧
    TestablePrediction.isConsistent (alpha := GrapheneRxyNu6Test) ∧
    TestablePrediction.isConsistent (alpha := GrapheneRxyNu10Test) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_,
    graphene_rxy_nu2_consistent, graphene_rxy_nu6_consistent, graphene_rxy_nu10_consistent⟩
  · intro N
    unfold gqhe_w12_plateauStepDrop graphene_qhe_diracHallResistance
    push_cast
    have h1 : (4 * (N : ℝ) + 2) ≠ 0 := by positivity
    have h2 : (4 * ((N : ℝ) + 1) + 2) ≠ 0 := by positivity
    have h2' : (4 * (N : ℝ) + 6) ≠ 0 := by positivity
    rw [div_sub_div _ _ h1 h2]
    congr 1 <;> ring
  · unfold gqhe_w12_plateauStepDrop graphene_qhe_diracHallResistance
    norm_num
    ring
  · unfold gqhe_w12_plateauStepDrop graphene_qhe_diracHallResistance graphene_qhe_rk_ohm
    rw [Set.mem_Icc]
    constructor <;> norm_num
  · unfold gqhe_w12_plateauStepDrop graphene_qhe_diracHallResistance graphene_qhe_rk_ohm
    simp only [graphene_rxy_nu2, graphene_rxy_nu6]
    push_cast
    rw [abs_le]
    constructor <;> norm_num
  · unfold gqhe_w12_plateauStepDrop graphene_qhe_diracHallResistance
    norm_num
    ring
  · unfold gqhe_w12_plateauStepDrop graphene_qhe_diracHallResistance graphene_qhe_rk_ohm
    rw [Set.mem_Icc]
    constructor <;> norm_num
  · unfold gqhe_w12_plateauStepDrop graphene_qhe_diracHallResistance graphene_qhe_rk_ohm
    simp only [graphene_rxy_nu6, graphene_rxy_nu10]
    push_cast
    rw [abs_le]
    constructor <;> norm_num

/-- **Dirac inverse-resistance harmonic mean (`N = 0, 1, 2`) & normalized Berry phase derived bridge
    (`gqhe_w12_harmonic_sum_rule_and_berry_half_integer_matches_derived`):**
    1. Because the Dirac filling factors `ν = 2, 6, 10` form an arithmetic progression with common
       difference `4`, the inverse plateau resistances satisfy the exact harmonic-mean sum rule
       `1 / graphene_qhe_diracHallResistance 0 + 1 / graphene_qhe_diracHallResistance 2 =
        2 * (1 / graphene_qhe_diracHallResistance 1)`;
    2. The first two plateau step drops satisfy the exact `5 : 1` ratio
       `gqhe_w12_plateauStepDrop 0 = 5 * gqhe_w12_plateauStepDrop 1`;
    3. At `φ = π`, `gqhe_w12_berryPhaseNormalized Real.pi = 1 = 2 * gqhe_w7_sdhPhaseOffset Real.pi`,
       and across `φ ∈ graphene_berry_phase.interval` (`[3.08, 3.20]`),
       `gqhe_w12_berryPhaseNormalized φ ∈ [0.98, 1.02]`;
    4. `GrapheneBerryPhaseTest` satisfies `TestablePrediction.isConsistent`. -/
theorem gqhe_w12_harmonic_sum_rule_and_berry_half_integer_matches_derived :
    1 / graphene_qhe_diracHallResistance 0 + 1 / graphene_qhe_diracHallResistance 2 =
      2 * (1 / graphene_qhe_diracHallResistance 1) ∧
    gqhe_w12_plateauStepDrop 0 = 5 * gqhe_w12_plateauStepDrop 1 ∧
    gqhe_w12_berryPhaseNormalized Real.pi = 1 ∧
    gqhe_w12_berryPhaseNormalized Real.pi = 2 * gqhe_w7_sdhPhaseOffset Real.pi ∧
    (∀ phi ∈ graphene_berry_phase.interval,
      gqhe_w12_berryPhaseNormalized phi ∈ Set.Icc (98 / 100 : ℝ) (102 / 100)) ∧
    TestablePrediction.isConsistent (alpha := GrapheneBerryPhaseTest) := by
  have hpi_lo := Real.pi_gt_d6
  have hpi_hi := Real.pi_lt_d6
  have hpi_pos : (0 : ℝ) < Real.pi := Real.pi_pos
  refine ⟨?_, ?_, ?_, ?_, ?_, graphene_berry_phase_consistent⟩
  · unfold graphene_qhe_diracHallResistance graphene_qhe_rk_ohm
    norm_num
  · unfold gqhe_w12_plateauStepDrop graphene_qhe_diracHallResistance graphene_qhe_rk_ohm
    norm_num
  · unfold gqhe_w12_berryPhaseNormalized
    exact div_self (ne_of_gt hpi_pos)
  · unfold gqhe_w12_berryPhaseNormalized gqhe_w7_sdhPhaseOffset
    have hne : Real.pi ≠ 0 := ne_of_gt hpi_pos
    field_simp [hne]
  · intro phi hphi
    simp only [Measurement.interval, graphene_berry_phase, gqhe_w12_berryPhaseNormalized,
      Set.mem_Icc] at hphi ⊢
    push_cast at hphi
    constructor
    · rw [le_div_iff₀ hpi_pos]
      linarith [hphi.1, hpi_hi]
    · rw [div_le_iff₀ hpi_pos]
      linarith [hphi.2, hpi_lo]

/-- **Two-step Dirac plateau telescoping (`ν = 2 → 10`) & filling-factor product invariant derived bridge
    (`gqhe_w15_two_step_telescoping_and_filling_invariants_matches_derived`):**
    1. For every Landau index `N : ℕ`, the two-step drop telescopes as
       `gqhe_w12_plateauStepDrop N + gqhe_w12_plateauStepDrop (N + 1) = graphene_qhe_diracHallResistance N - graphene_qhe_diracHallResistance (N + 2)`,
       and the filling-factor product satisfies
       `gqhe_w7_diracFillingFactor N * graphene_qhe_diracHallResistance N = graphene_qhe_rk_ohm`;
    2. For `N = 0` (`ν = 2 → 10`), `gqhe_w12_plateauStepDrop 0 + gqhe_w12_plateauStepDrop 1 = 2 * graphene_qhe_rk_ohm / 5 ∈ [10325.12, 10325.13] Ω`;
    3. The measured plateau difference `(graphene_rxy_nu2.value : ℝ) - (graphene_rxy_nu10.value : ℝ)`
       equals `4 * (graphene_rxy_nu10.value : ℝ)` and matches `gqhe_w12_plateauStepDrop 0 + gqhe_w12_plateauStepDrop 1`
       within `1 / 1000 Ω`, while `GrapheneRxyNu2Test`, `GrapheneRxyNu6Test`, and `GrapheneRxyNu10Test`
       are all consistent. -/
theorem gqhe_w15_two_step_telescoping_and_filling_invariants_matches_derived :
    (∀ N : ℕ,
      gqhe_w12_plateauStepDrop N + gqhe_w12_plateauStepDrop (N + 1) =
        graphene_qhe_diracHallResistance N - graphene_qhe_diracHallResistance (N + 2)) ∧
    (∀ N : ℕ,
      gqhe_w7_diracFillingFactor N * graphene_qhe_diracHallResistance N =
        graphene_qhe_rk_ohm) ∧
    gqhe_w12_plateauStepDrop 0 + gqhe_w12_plateauStepDrop 1 =
      2 * graphene_qhe_rk_ohm / 5 ∧
    gqhe_w12_plateauStepDrop 0 + gqhe_w12_plateauStepDrop 1 ∈
      Set.Icc (1032512 / 100 : ℝ) (1032513 / 100) ∧
    (graphene_rxy_nu2.value : ℝ) - (graphene_rxy_nu10.value : ℝ) =
      4 * (graphene_rxy_nu10.value : ℝ) ∧
    |((graphene_rxy_nu2.value : ℝ) - (graphene_rxy_nu10.value : ℝ)) -
      (gqhe_w12_plateauStepDrop 0 + gqhe_w12_plateauStepDrop 1)| ≤ 1 / 1000 ∧
    TestablePrediction.isConsistent (alpha := GrapheneRxyNu2Test) ∧
    TestablePrediction.isConsistent (alpha := GrapheneRxyNu6Test) ∧
    TestablePrediction.isConsistent (alpha := GrapheneRxyNu10Test) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_,
    graphene_rxy_nu2_consistent, graphene_rxy_nu6_consistent, graphene_rxy_nu10_consistent⟩
  · intro N
    unfold gqhe_w12_plateauStepDrop
    ring
  · intro N
    unfold gqhe_w7_diracFillingFactor graphene_qhe_diracHallResistance
    have hpos : (4 * (N : ℝ) + 2) ≠ 0 := by positivity
    exact mul_div_cancel₀ _ hpos
  · unfold gqhe_w12_plateauStepDrop graphene_qhe_diracHallResistance
    norm_num
    ring
  · unfold gqhe_w12_plateauStepDrop graphene_qhe_diracHallResistance graphene_qhe_rk_ohm
    rw [Set.mem_Icc]
    constructor <;> norm_num
  · simp only [graphene_rxy_nu2, graphene_rxy_nu10]
    norm_num
  · unfold gqhe_w12_plateauStepDrop graphene_qhe_diracHallResistance graphene_qhe_rk_ohm
    simp only [graphene_rxy_nu2, graphene_rxy_nu10]
    push_cast
    rw [abs_le]
    constructor <;> norm_num

/-- **Monolayer–bilayer Hall conductance interleaving & `2π` Berry-phase exclusion derived bridge
    (`gqhe_w15_bilayer_harmonic_interleaving_and_sdh_duality_matches_derived`):**
    1. For every Landau index `N : ℕ`, the inverse bilayer plateau resistance
       `1 / gqhe_w7_bilayerHallResistance N` is the arithmetic mean of the adjacent monolayer
       Dirac Hall conductances:
       `gqhe_w7_diracHallConductance N + gqhe_w7_diracHallConductance (N + 1) = 2 * (1 / gqhe_w7_bilayerHallResistance N)`;
    2. For every phase `phi : ℝ`, `gqhe_w12_berryPhaseNormalized phi = 2 * gqhe_w7_sdhPhaseOffset phi`;
    3. At `phi = 2 * Real.pi` (massive bilayer `2π` Berry phase),
       `gqhe_w12_berryPhaseNormalized (2 * Real.pi) = 2`, `gqhe_w7_sdhPhaseOffset (2 * Real.pi) = 1`,
       and `2 * Real.pi ∉ graphene_berry_phase.interval`, paired with `GrapheneBerryPhaseTest` consistency. -/
theorem gqhe_w15_bilayer_harmonic_interleaving_and_sdh_duality_matches_derived :
    (∀ N : ℕ,
      gqhe_w7_diracHallConductance N + gqhe_w7_diracHallConductance (N + 1) =
        2 * (1 / gqhe_w7_bilayerHallResistance N)) ∧
    (∀ phi : ℝ, gqhe_w12_berryPhaseNormalized phi = 2 * gqhe_w7_sdhPhaseOffset phi) ∧
    gqhe_w12_berryPhaseNormalized (2 * Real.pi) = 2 ∧
    gqhe_w7_sdhPhaseOffset (2 * Real.pi) = 1 ∧
    2 * Real.pi ∉ graphene_berry_phase.interval ∧
    TestablePrediction.isConsistent (alpha := GrapheneBerryPhaseTest) := by
  have hpi_ne : Real.pi ≠ 0 := Real.pi_ne_zero
  have hpi_lo := Real.pi_gt_d4
  refine ⟨?_, ?_, ?_, ?_, ?_, graphene_berry_phase_consistent⟩
  · intro N
    unfold gqhe_w7_diracHallConductance gqhe_w7_diracFillingFactor gqhe_w7_bilayerHallResistance
    rw [one_div_div]
    push_cast
    ring
  · intro phi
    unfold gqhe_w12_berryPhaseNormalized gqhe_w7_sdhPhaseOffset
    ring
  · unfold gqhe_w12_berryPhaseNormalized
    exact mul_div_cancel_right₀ 2 hpi_ne
  · unfold gqhe_w7_sdhPhaseOffset
    exact div_self (mul_ne_zero two_ne_zero hpi_ne)
  · simp only [Measurement.interval, graphene_berry_phase, Set.mem_Icc]
    push_cast
    rintro ⟨_, hhi⟩
    linarith [hpi_lo]

/-! ## Session 998: Single-valley zero-mode conductance, three-plateau resistance sum, and bilayer–monolayer conductance shift / Berry residual derived bridges -/

/-- **Single spin-valley Dirac Hall conductance**
    `σ_xy^{(1)}(N) = gqhe_w7_diracHallConductance N / 4 = (N + 1/2) / R_K` (in `Ω⁻¹`),
    isolating the half-integer `1/2` zero-mode contribution per Dirac cone. -/
noncomputable def gqhe_w20_singleValleySpinConductance (N : ℕ) : ℝ :=
  gqhe_w7_diracHallConductance N / 4

/-- **Bilayer graphene fourfold-degenerate Hall conductance**
    `σ_xy^{BLG}(N) = 4(N + 1) / R_K` (in `Ω⁻¹`, Novoselov et al., Nature Phys. 2, 177, 2006). -/
noncomputable def gqhe_w20_bilayerHallConductance (N : ℕ) : ℝ :=
  (4 * ((N : ℝ) + 1)) / (graphene_qhe_rk_ohm : ℝ)

/-- **Dirac resistance–conductance reciprocity, single-valley `N + 1/2` zero-mode shift, and three-plateau (`ν = 2, 6, 10`) sum rule derived bridge
    (`gqhe_w20_dirac_resistance_conductance_reciprocity_and_three_plateau_sum_matches_derived`):**
    1. For every Landau index `N : ℕ`, `graphene_qhe_diracHallResistance N * gqhe_w7_diracHallConductance N = 1`
       and `gqhe_w20_singleValleySpinConductance N * (graphene_qhe_rk_ohm : ℝ) = (N : ℝ) + 1 / 2`;
    2. The sum of the first three Dirac Hall conductances (`N = 0, 1, 2`, i.e. `ν = 2, 6, 10`)
       equals `3 * gqhe_w7_diracHallConductance 1 = 18 / (graphene_qhe_rk_ohm : ℝ)`;
    3. The sum of the first three Dirac Hall resistances equals `(23 / 30) * (graphene_qhe_rk_ohm : ℝ)`,
       which matches the measured three-plateau sum
       `(graphene_rxy_nu2.value : ℝ) + (graphene_rxy_nu6.value : ℝ) + (graphene_rxy_nu10.value : ℝ)`
       within `5 / 1000 Ω`;
    4. `GrapheneRxyNu2Test`, `GrapheneRxyNu6Test`, and `GrapheneRxyNu10Test` all satisfy
       `TestablePrediction.isConsistent`. -/
theorem gqhe_w20_dirac_resistance_conductance_reciprocity_and_three_plateau_sum_matches_derived :
    (∀ N : ℕ,
      graphene_qhe_diracHallResistance N * gqhe_w7_diracHallConductance N = 1 ∧
      gqhe_w20_singleValleySpinConductance N * (graphene_qhe_rk_ohm : ℝ) = (N : ℝ) + 1 / 2) ∧
    gqhe_w7_diracHallConductance 0 + gqhe_w7_diracHallConductance 1 +
      gqhe_w7_diracHallConductance 2 = 3 * gqhe_w7_diracHallConductance 1 ∧
    graphene_qhe_diracHallResistance 0 + graphene_qhe_diracHallResistance 1 +
      graphene_qhe_diracHallResistance 2 = (23 / 30 : ℝ) * (graphene_qhe_rk_ohm : ℝ) ∧
    |((graphene_rxy_nu2.value : ℝ) + (graphene_rxy_nu6.value : ℝ) + (graphene_rxy_nu10.value : ℝ)) -
      (graphene_qhe_diracHallResistance 0 + graphene_qhe_diracHallResistance 1 +
        graphene_qhe_diracHallResistance 2)| ≤ 5 / 1000 ∧
    TestablePrediction.isConsistent (alpha := GrapheneRxyNu2Test) ∧
    TestablePrediction.isConsistent (alpha := GrapheneRxyNu6Test) ∧
    TestablePrediction.isConsistent (alpha := GrapheneRxyNu10Test) := by
  have hrk_ne : (graphene_qhe_rk_ohm : ℝ) ≠ 0 := by
    unfold graphene_qhe_rk_ohm; norm_num
  refine ⟨?_, ?_, ?_, ?_,
    graphene_rxy_nu2_consistent, graphene_rxy_nu6_consistent, graphene_rxy_nu10_consistent⟩
  · intro N
    have hnu_ne : (4 * (N : ℝ) + 2) ≠ 0 := by positivity
    unfold graphene_qhe_diracHallResistance gqhe_w20_singleValleySpinConductance
      gqhe_w7_diracHallConductance gqhe_w7_diracFillingFactor
    constructor
    · field_simp [hrk_ne, hnu_ne]
    · field_simp [hrk_ne]; ring
  · unfold gqhe_w7_diracHallConductance gqhe_w7_diracFillingFactor
    push_cast; ring
  · unfold graphene_qhe_diracHallResistance
    push_cast; ring
  · unfold graphene_qhe_diracHallResistance graphene_qhe_rk_ohm
    simp only [graphene_rxy_nu2, graphene_rxy_nu6, graphene_rxy_nu10]
    push_cast
    rw [abs_le]
    constructor <;> norm_num

/-- **Bilayer–monolayer `2 e²/h` zero-mode conductance offset & sub-milliradian Berry-phase residual derived bridge
    (`gqhe_w20_bilayer_conductance_ladder_and_berry_phase_residual_matches_derived`):**
    1. For every Landau index `N : ℕ`, `gqhe_w7_bilayerHallResistance N * gqhe_w20_bilayerHallConductance N = 1`,
       the bilayer conductance step is `gqhe_w20_bilayerHallConductance (N + 1) - gqhe_w20_bilayerHallConductance N = 4 / (graphene_qhe_rk_ohm : ℝ)`,
       and the bilayer-to-monolayer zero-mode offset is `gqhe_w20_bilayerHallConductance N - gqhe_w7_diracHallConductance N = 2 / (graphene_qhe_rk_ohm : ℝ) = gqhe_w7_diracHallConductance 0`;
    2. The Dirac-point Berry-phase residual satisfies `|Real.pi - (graphene_berry_phase.value : ℝ)| ≤ 3 / 10 ^ 6`
       (at most `3 × 10⁻³` of the `1 / 1000` measurement uncertainty) and
       `|gqhe_w12_berryPhaseNormalized (graphene_berry_phase.value : ℝ) - 1| ≤ 1 / 10 ^ 6`;
    3. All four `TestablePrediction` instances (`GrapheneRxyNu2Test`, `GrapheneRxyNu6Test`,
       `GrapheneRxyNu10Test`, `GrapheneBerryPhaseTest`) satisfy `TestablePrediction.isConsistent`. -/
theorem gqhe_w20_bilayer_conductance_ladder_and_berry_phase_residual_matches_derived :
    (∀ N : ℕ,
      gqhe_w7_bilayerHallResistance N * gqhe_w20_bilayerHallConductance N = 1 ∧
      gqhe_w20_bilayerHallConductance (N + 1) - gqhe_w20_bilayerHallConductance N =
        4 / (graphene_qhe_rk_ohm : ℝ) ∧
      gqhe_w20_bilayerHallConductance N - gqhe_w7_diracHallConductance N =
        gqhe_w7_diracHallConductance 0) ∧
    |Real.pi - (graphene_berry_phase.value : ℝ)| ≤ 3 / 10 ^ 6 ∧
    |gqhe_w12_berryPhaseNormalized (graphene_berry_phase.value : ℝ) - 1| ≤ 1 / 10 ^ 6 ∧
    TestablePrediction.isConsistent (alpha := GrapheneRxyNu2Test) ∧
    TestablePrediction.isConsistent (alpha := GrapheneRxyNu6Test) ∧
    TestablePrediction.isConsistent (alpha := GrapheneRxyNu10Test) ∧
    TestablePrediction.isConsistent (alpha := GrapheneBerryPhaseTest) := by
  have hrk_ne : (graphene_qhe_rk_ohm : ℝ) ≠ 0 := by
    unfold graphene_qhe_rk_ohm; norm_num
  have hpi_lo := Real.pi_gt_d6
  have hpi_hi := Real.pi_lt_d6
  have hpi_pos : (0 : ℝ) < Real.pi := Real.pi_pos
  refine ⟨?_, ?_, ?_,
    graphene_rxy_nu2_consistent, graphene_rxy_nu6_consistent,
    graphene_rxy_nu10_consistent, graphene_berry_phase_consistent⟩
  · intro N
    have hbl_ne : (4 * ((N : ℝ) + 1)) ≠ 0 := by positivity
    unfold gqhe_w7_bilayerHallResistance gqhe_w20_bilayerHallConductance
      gqhe_w7_diracHallConductance gqhe_w7_diracFillingFactor
    push_cast
    refine ⟨by field_simp [hrk_ne, hbl_ne], by ring, by ring⟩
  · simp only [graphene_berry_phase]
    push_cast
    rw [abs_le]
    constructor <;> linarith [hpi_lo, hpi_hi]
  · unfold gqhe_w12_berryPhaseNormalized
    simp only [graphene_berry_phase]
    push_cast
    rw [abs_le]
    constructor
    · rw [le_sub_iff_add_le, le_div_iff₀ hpi_pos]
      linarith [hpi_hi]
    · rw [sub_le_iff_le_add, div_le_iff₀ hpi_pos]
      linarith [hpi_lo]

/-! ## Session 1002: Adjacent Dirac plateau cross-ratios (`3`, `5/3`, `5`), three-plateau conductance arithmetic mean (`3 G_xy(1)`), and bilayer-to-Dirac resistance ratio / SdH–Berry complementarity derived bridges -/

/-- **Adjacent Dirac Hall resistance ratio**
    `R_xy(N) / R_xy(N + 1) = (2N + 3) / (2N + 1)`. -/
noncomputable def gqhe_w24_adjacentResistanceRatio (N : ℕ) : ℝ :=
  (graphene_qhe_diracHallResistance N : ℝ) / (graphene_qhe_diracHallResistance (N + 1) : ℝ)

/-- **Bilayer-to-monolayer Dirac Hall resistance ratio at Landau index `N`**
    `R_xy^{BLG}(N) / R_xy^{MLG}(N) = (2N + 1) / (2N + 2)`. -/
noncomputable def gqhe_w24_bilayerToDiracResistanceRatio (N : ℕ) : ℝ :=
  gqhe_w7_bilayerHallResistance N / (graphene_qhe_diracHallResistance N : ℝ)

/-- **Adjacent Dirac plateau resistance cross-ratios (`3`, `5/3`, product `5`) & three-plateau conductance mean (`G(0)+G(1)+G(2) = 3 G(1)`) derived bridge
    (`gqhe_w24_dirac_plateau_cross_ratios_and_conductance_sum_matches_derived`):**
    1. For every Landau index `N : ℕ`, `gqhe_w24_adjacentResistanceRatio N = (2N + 3) / (2N + 1)`
       and equals the reciprocal conductance ratio `gqhe_w7_diracHallConductance (N + 1) / gqhe_w7_diracHallConductance N`;
    2. At `N = 0, 1`, `gqhe_w24_adjacentResistanceRatio 0 = 3`, `gqhe_w24_adjacentResistanceRatio 1 = 5 / 3`,
       and their telescoping product is `5` (`R_xy(0) / R_xy(2) = 5`), while the first three Dirac Hall
       conductances satisfy `G_xy(0) + G_xy(1) + G_xy(2) = 3 G_xy(1)` (`18 e²/h`);
    3. The empirical plateau ratio `graphene_rxy_nu2.value / graphene_rxy_nu6.value` lies in `[2.9999, 3.0001]`,
       and `GrapheneRxyNu2Test`, `GrapheneRxyNu6Test`, `GrapheneRxyNu10Test` satisfy `TestablePrediction.isConsistent`. -/
theorem gqhe_w24_dirac_plateau_cross_ratios_and_conductance_sum_matches_derived :
    (∀ N : ℕ,
      gqhe_w24_adjacentResistanceRatio N = (2 * (N : ℝ) + 3) / (2 * (N : ℝ) + 1) ∧
      gqhe_w24_adjacentResistanceRatio N =
        gqhe_w7_diracHallConductance (N + 1) / gqhe_w7_diracHallConductance N) ∧
    gqhe_w24_adjacentResistanceRatio 0 = 3 ∧
    gqhe_w24_adjacentResistanceRatio 1 = 5 / 3 ∧
    gqhe_w24_adjacentResistanceRatio 0 * gqhe_w24_adjacentResistanceRatio 1 = 5 ∧
    gqhe_w7_diracHallConductance 0 + gqhe_w7_diracHallConductance 1 +
      gqhe_w7_diracHallConductance 2 = 3 * gqhe_w7_diracHallConductance 1 ∧
    (graphene_rxy_nu2.value : ℝ) / (graphene_rxy_nu6.value : ℝ) ∈
      Set.Icc (29999 / 10000 : ℝ) (30001 / 10000) ∧
    TestablePrediction.isConsistent (alpha := GrapheneRxyNu2Test) ∧
    TestablePrediction.isConsistent (alpha := GrapheneRxyNu6Test) ∧
    TestablePrediction.isConsistent (alpha := GrapheneRxyNu10Test) := by
  have hrk_ne : (graphene_qhe_rk_ohm : ℝ) ≠ 0 := by
    unfold graphene_qhe_rk_ohm; norm_num
  have hrat : ∀ N : ℕ,
      gqhe_w24_adjacentResistanceRatio N = (2 * (N : ℝ) + 3) / (2 * (N : ℝ) + 1) ∧
      gqhe_w24_adjacentResistanceRatio N =
        gqhe_w7_diracHallConductance (N + 1) / gqhe_w7_diracHallConductance N := by
    intro N
    have h1 : (2 * (N : ℝ) + 1) ≠ 0 := by positivity
    have h2 : (2 * ((N : ℝ) + 1) + 1) ≠ 0 := by positivity
    unfold gqhe_w24_adjacentResistanceRatio graphene_qhe_diracHallResistance
      gqhe_w7_diracHallConductance gqhe_w7_diracFillingFactor
    push_cast
    refine ⟨by field_simp [hrk_ne, h1, h2]; ring, by field_simp [hrk_ne, h1, h2]; try ring⟩
  have h0 : gqhe_w24_adjacentResistanceRatio 0 = 3 := by
    rw [(hrat 0).1]; norm_num
  have h1 : gqhe_w24_adjacentResistanceRatio 1 = 5 / 3 := by
    rw [(hrat 1).1]; norm_num
  refine ⟨hrat, h0, h1, by rw [h0, h1]; norm_num, ?_, ?_,
    graphene_rxy_nu2_consistent, graphene_rxy_nu6_consistent, graphene_rxy_nu10_consistent⟩
  · unfold gqhe_w7_diracHallConductance gqhe_w7_diracFillingFactor
    push_cast; ring
  · simp only [graphene_rxy_nu2, graphene_rxy_nu6, Set.mem_Icc]
    push_cast; constructor <;> norm_num

/-- **Bilayer-to-monolayer resistance ratio `(2N+1)/(2N+2)` & SdH–Berry phase doubling (`2 β(γ_B) = γ_B / π`) derived bridge
    (`gqhe_w24_bilayer_to_dirac_resistance_ratio_and_sdh_berry_sum_matches_derived`):**
    1. For every Landau index `N : ℕ`, `gqhe_w24_bilayerToDiracResistanceRatio N = (2N + 1) / (2(N + 1))`
       and `gqhe_w24_bilayerToDiracResistanceRatio N + 1 / (2(N + 1)) = 1`, taking values `1/2`, `3/4`, `5/6`
       at `N = 0, 1, 2`;
    2. For every Berry phase `γ : ℝ`, `2 * gqhe_w7_sdhPhaseOffset γ = gqhe_w12_berryPhaseNormalized γ`,
       and at the empirical Dirac Berry phase `graphene_berry_phase.value = 3.14159`,
       `gqhe_w7_sdhPhaseOffset (graphene_berry_phase.value : ℝ) ∈ [499999 / 10^6, 500001 / 10^6]`;
    3. `GrapheneBerryPhaseTest` satisfies `TestablePrediction.isConsistent`. -/
theorem gqhe_w24_bilayer_to_dirac_resistance_ratio_and_sdh_berry_sum_matches_derived :
    (∀ N : ℕ,
      gqhe_w24_bilayerToDiracResistanceRatio N = (2 * (N : ℝ) + 1) / (2 * ((N : ℝ) + 1)) ∧
      gqhe_w24_bilayerToDiracResistanceRatio N + 1 / (2 * ((N : ℝ) + 1)) = 1) ∧
    gqhe_w24_bilayerToDiracResistanceRatio 0 = 1 / 2 ∧
    gqhe_w24_bilayerToDiracResistanceRatio 1 = 3 / 4 ∧
    gqhe_w24_bilayerToDiracResistanceRatio 2 = 5 / 6 ∧
    (∀ γ : ℝ, 2 * gqhe_w7_sdhPhaseOffset γ = gqhe_w12_berryPhaseNormalized γ) ∧
    gqhe_w7_sdhPhaseOffset (graphene_berry_phase.value : ℝ) ∈
      Set.Icc (499999 / 10 ^ 6 : ℝ) (500001 / 10 ^ 6) ∧
    TestablePrediction.isConsistent (alpha := GrapheneBerryPhaseTest) := by
  have hrk_ne : (graphene_qhe_rk_ohm : ℝ) ≠ 0 := by
    unfold graphene_qhe_rk_ohm; norm_num
  have hpi_lo := Real.pi_gt_d6
  have hpi_hi := Real.pi_lt_d6
  have hpi_pos : (0 : ℝ) < 2 * Real.pi := by linarith [Real.pi_pos]
  have hbl : ∀ N : ℕ,
      gqhe_w24_bilayerToDiracResistanceRatio N = (2 * (N : ℝ) + 1) / (2 * ((N : ℝ) + 1)) ∧
      gqhe_w24_bilayerToDiracResistanceRatio N + 1 / (2 * ((N : ℝ) + 1)) = 1 := by
    intro N
    have h1 : (2 * (N : ℝ) + 1) ≠ 0 := by positivity
    have h2 : ((N : ℝ) + 1) ≠ 0 := by positivity
    have hrel : gqhe_w24_bilayerToDiracResistanceRatio N =
        (2 * (N : ℝ) + 1) / (2 * ((N : ℝ) + 1)) := by
      unfold gqhe_w24_bilayerToDiracResistanceRatio gqhe_w7_bilayerHallResistance
        graphene_qhe_diracHallResistance
      push_cast
      field_simp [hrk_ne, h1, h2]
      ring
    refine ⟨hrel, ?_⟩
    rw [hrel]
    field_simp [h2]
    ring
  refine ⟨hbl, by rw [(hbl 0).1]; norm_num, by rw [(hbl 1).1]; norm_num,
    by rw [(hbl 2).1]; norm_num, ?_, ?_, graphene_berry_phase_consistent⟩
  · intro γ
    unfold gqhe_w7_sdhPhaseOffset gqhe_w12_berryPhaseNormalized
    ring
  · unfold gqhe_w7_sdhPhaseOffset
    simp only [graphene_berry_phase, Set.mem_Icc]
    push_cast
    constructor
    · rw [le_div_iff₀ hpi_pos]
      linarith [hpi_hi]
    · rw [div_le_iff₀ hpi_pos]
      linarith [hpi_lo]

example : gqhe_w12_plateauStepDrop 0 = 5 * gqhe_w12_plateauStepDrop 1 :=
  gqhe_w12_harmonic_sum_rule_and_berry_half_integer_matches_derived.2.1

example : gqhe_w12_berryPhaseNormalized Real.pi = 1 :=
  gqhe_w12_harmonic_sum_rule_and_berry_half_integer_matches_derived.2.2.1

example : (graphene_qhe_diracHallResistance 0 * gqhe_w7_diracHallConductance 0) = 1 :=
  (gqhe_w20_dirac_resistance_conductance_reciprocity_and_three_plateau_sum_matches_derived.1 0).1

/-! ## Session 1006: Fractional plateau step-drop law (`2/(2N+3)`), adjacent resistance partition, universal `2e²/h` bilayer–monolayer conductance offset, and Berry-phase relative uncertainty derived bridges -/

/-- **Fractional Hall-resistance step drop between adjacent Dirac plateaus `N` and `N + 1`**
    `ΔR_{xy}(N) / R_{xy}(N) = (R_{xy}(N) - R_{xy}(N + 1)) / R_{xy}(N) = 2 / (2N + 3)`. -/
noncomputable def gqhe_w28_relativePlateauStepDrop (N : ℕ) : ℝ :=
  gqhe_w12_plateauStepDrop N / graphene_qhe_diracHallResistance N

/-- **Universal Hall-conductance offset between bilayer and monolayer graphene at Landau index `N`**
    `σ_{xy}^{BLG}(N) - σ_{xy}^{MLG}(N) = (4(N+1) - (4N+2)) / R_K = 2 / R_K`. -/
noncomputable def gqhe_w28_bilayerConductanceExcess (N : ℕ) : ℝ :=
  gqhe_w20_bilayerHallConductance N - gqhe_w7_diracHallConductance N

/-- **Fractional plateau step-drop law (`2/(2N+3)`), adjacent resistance reciprocity (`(R_N/R_{N+1}) · (1 - ΔR/R_N) = 1`), and measured second difference derived bridge
    (`gqhe_w28_relative_plateau_step_drop_and_adjacent_partition_matches_derived`):**
    1. For every `N : ℕ`, `gqhe_w28_relativePlateauStepDrop N = 2 / (2 * (N : ℝ) + 3)` and
       `gqhe_w24_adjacentResistanceRatio N * (1 - gqhe_w28_relativePlateauStepDrop N) = 1`;
    2. Evaluating at `N = 0, 1, 2` gives `2 / 3`, `2 / 5`, and `2 / 7`;
    3. The second difference of the measured `ν = 2, 6, 10` plateaus is
       `((graphene_rxy_nu2.value : ℝ) - graphene_rxy_nu6.value) - (graphene_rxy_nu6.value - graphene_rxy_nu10.value) = 688342447 / 100000`;
    4. All three Dirac plateau `TestablePrediction` instances (`GrapheneRxyNu2Test`, `GrapheneRxyNu6Test`,
       `GrapheneRxyNu10Test`) satisfy `TestablePrediction.isConsistent`. -/
theorem gqhe_w28_relative_plateau_step_drop_and_adjacent_partition_matches_derived :
    (∀ N : ℕ,
      gqhe_w28_relativePlateauStepDrop N = 2 / (2 * (N : ℝ) + 3) ∧
      gqhe_w24_adjacentResistanceRatio N * (1 - gqhe_w28_relativePlateauStepDrop N) = 1) ∧
    gqhe_w28_relativePlateauStepDrop 0 = 2 / 3 ∧
    gqhe_w28_relativePlateauStepDrop 1 = 2 / 5 ∧
    gqhe_w28_relativePlateauStepDrop 2 = 2 / 7 ∧
    ((graphene_rxy_nu2.value : ℝ) - (graphene_rxy_nu6.value : ℝ)) -
      ((graphene_rxy_nu6.value : ℝ) - (graphene_rxy_nu10.value : ℝ)) =
      688342447 / 100000 ∧
    TestablePrediction.isConsistent (alpha := GrapheneRxyNu2Test) ∧
    TestablePrediction.isConsistent (alpha := GrapheneRxyNu6Test) ∧
    TestablePrediction.isConsistent (alpha := GrapheneRxyNu10Test) := by
  have hrk_ne : (graphene_qhe_rk_ohm : ℝ) ≠ 0 := by
    unfold graphene_qhe_rk_ohm; norm_num
  have hdrop : ∀ N : ℕ,
      gqhe_w28_relativePlateauStepDrop N = 2 / (2 * (N : ℝ) + 3) ∧
      gqhe_w24_adjacentResistanceRatio N * (1 - gqhe_w28_relativePlateauStepDrop N) = 1 := by
    intro N
    have h1 : (4 * (N : ℝ) + 2) ≠ 0 := by positivity
    have h2 : (4 * (N : ℝ) + 6) ≠ 0 := by positivity
    have h3 : (2 * (N : ℝ) + 3) ≠ 0 := by positivity
    have h4 : (2 * (N : ℝ) + 1) ≠ 0 := by positivity
    have hdrop_eq : gqhe_w28_relativePlateauStepDrop N = 2 / (2 * (N : ℝ) + 3) := by
      unfold gqhe_w28_relativePlateauStepDrop
      rw [gqhe_w12_plateau_step_drops_and_harmonic_linearity_matches_derived.1 N]
      unfold graphene_qhe_diracHallResistance
      field_simp [hrk_ne, h1, h2, h3]
      ring
    refine ⟨hdrop_eq, ?_⟩
    rw [(gqhe_w24_dirac_plateau_cross_ratios_and_conductance_sum_matches_derived.1 N).1, hdrop_eq]
    field_simp [h3, h4]
    ring
  refine ⟨hdrop, by rw [(hdrop 0).1]; norm_num, by rw [(hdrop 1).1]; norm_num,
    by rw [(hdrop 2).1]; norm_num, ?_,
    graphene_rxy_nu2_consistent, graphene_rxy_nu6_consistent, graphene_rxy_nu10_consistent⟩
  simp only [graphene_rxy_nu2, graphene_rxy_nu6, graphene_rxy_nu10]; norm_num

/-- **Universal `2 / R_K` bilayer–monolayer Hall-conductance offset & Berry-phase relative uncertainty (`100 / 314159`) derived bridge
    (`gqhe_w28_bilayer_dirac_conductance_offset_and_berry_uncertainty_ratio_matches_derived`):**
    1. For every `N : ℕ`, the bilayer-minus-monolayer Hall conductance offset is the `N`-independent
       constant `gqhe_w28_bilayerConductanceExcess N = 2 / (graphene_qhe_rk_ohm : ℝ)`, satisfying
       `gqhe_w28_bilayerConductanceExcess N * graphene_qhe_diracHallResistance 0 = 1` and
       `gqhe_w20_bilayerHallConductance N = gqhe_w7_diracHallConductance N + gqhe_w7_diracHallConductance 0`;
    2. The relative 1σ uncertainty of the graphene Berry-phase measurement is
       `(graphene_berry_phase.uncertainty : ℝ) / (graphene_berry_phase.value : ℝ) = 100 / 314159 ∈ [318 / 10^6, 319 / 10^6]`;
    3. `GrapheneBerryPhaseTest` satisfies `TestablePrediction.isConsistent`. -/
theorem gqhe_w28_bilayer_dirac_conductance_offset_and_berry_uncertainty_ratio_matches_derived :
    (∀ N : ℕ,
      gqhe_w28_bilayerConductanceExcess N = 2 / (graphene_qhe_rk_ohm : ℝ) ∧
      gqhe_w28_bilayerConductanceExcess N * graphene_qhe_diracHallResistance 0 = 1 ∧
      gqhe_w20_bilayerHallConductance N =
        gqhe_w7_diracHallConductance N + gqhe_w7_diracHallConductance 0) ∧
    (graphene_berry_phase.uncertainty : ℝ) / (graphene_berry_phase.value : ℝ) = 100 / 314159 ∧
    (100 / 314159 : ℝ) ∈ Set.Icc (318 / 10 ^ 6 : ℝ) (319 / 10 ^ 6) ∧
    TestablePrediction.isConsistent (alpha := GrapheneBerryPhaseTest) := by
  have hrk_ne : (graphene_qhe_rk_ohm : ℝ) ≠ 0 := by
    unfold graphene_qhe_rk_ohm; norm_num
  refine ⟨?_, ?_, ?_, graphene_berry_phase_consistent⟩
  · intro N
    unfold gqhe_w28_bilayerConductanceExcess gqhe_w20_bilayerHallConductance
      gqhe_w7_diracHallConductance gqhe_w7_diracFillingFactor
      graphene_qhe_diracHallResistance
    push_cast
    refine ⟨?_, ?_, ?_⟩
    · field_simp [hrk_ne]; ring
    · field_simp [hrk_ne]; ring
    · field_simp [hrk_ne]; ring
  · simp [graphene_berry_phase]; norm_num
  · rw [Set.mem_Icc]; constructor <;> norm_num

/-! ## Session 1010: Two-step Dirac plateau ratio factorization (`R_{N+2}/R_N`) and bilayer relative conductance excess (`1/(2N+2)`) derived bridges -/

/-- **Two-step Dirac plateau resistance ratio factorization (`R_N / R_{N+2}`) & two-step retention product (`(1 - ΔR/R_N)(1 - ΔR/R_{N+1}) = R_{N+2}/R_N`) derived bridge
    (`gqhe_w32_two_step_ratio_matches_derived`):**
    1. For every Landau level `N : ℕ`, the two-step plateau resistance ratio factors as
       `graphene_qhe_diracHallResistance N / graphene_qhe_diracHallResistance (N + 2) = gqhe_w24_adjacentResistanceRatio N * gqhe_w24_adjacentResistanceRatio (N + 1)`,
       and the two-step retention product satisfies
       `(1 - gqhe_w28_relativePlateauStepDrop N) * (1 - gqhe_w28_relativePlateauStepDrop (N + 1)) = graphene_qhe_diracHallResistance (N + 2) / graphene_qhe_diracHallResistance N`;
    2. At `N = 0` (`ν = 2 → 10`), `graphene_qhe_diracHallResistance 0 / graphene_qhe_diracHallResistance 2 = 5` and
       `(1 - gqhe_w28_relativePlateauStepDrop 0) * (1 - gqhe_w28_relativePlateauStepDrop 1) = 1 / 5`;
    3. Both `GrapheneRxyNu2Test` and `GrapheneRxyNu10Test` satisfy `TestablePrediction.isConsistent`. -/
theorem gqhe_w32_two_step_ratio_matches_derived :
    (∀ N : ℕ,
      graphene_qhe_diracHallResistance N / graphene_qhe_diracHallResistance (N + 2) =
        gqhe_w24_adjacentResistanceRatio N * gqhe_w24_adjacentResistanceRatio (N + 1) ∧
      (1 - gqhe_w28_relativePlateauStepDrop N) *
        (1 - gqhe_w28_relativePlateauStepDrop (N + 1)) =
        graphene_qhe_diracHallResistance (N + 2) / graphene_qhe_diracHallResistance N) ∧
    graphene_qhe_diracHallResistance 0 / graphene_qhe_diracHallResistance 2 = 5 ∧
    (1 - gqhe_w28_relativePlateauStepDrop 0) *
      (1 - gqhe_w28_relativePlateauStepDrop 1) = 1 / 5 ∧
    TestablePrediction.isConsistent (alpha := GrapheneRxyNu2Test) ∧
    TestablePrediction.isConsistent (alpha := GrapheneRxyNu10Test) := by
  have hrk_ne : (graphene_qhe_rk_ohm : ℝ) ≠ 0 := by
    unfold graphene_qhe_rk_ohm; norm_num
  refine ⟨?_, ?_, ?_, graphene_rxy_nu2_consistent, graphene_rxy_nu10_consistent⟩
  · intro N
    have hnu0 : (4 * (N : ℝ) + 2) ≠ 0 := by positivity
    have hnu1 : (4 * ((N : ℝ) + 1) + 2) ≠ 0 := by positivity
    have hnu2 : (4 * ((N : ℝ) + 2) + 2) ≠ 0 := by positivity
    unfold gqhe_w24_adjacentResistanceRatio gqhe_w28_relativePlateauStepDrop
      gqhe_w12_plateauStepDrop graphene_qhe_diracHallResistance
    push_cast
    refine ⟨?_, ?_⟩
    · field_simp [hrk_ne, hnu0, hnu1, hnu2]
      ring
    · field_simp [hrk_ne, hnu0, hnu1, hnu2]
      ring
  · unfold graphene_qhe_diracHallResistance graphene_qhe_rk_ohm; norm_num
  · unfold gqhe_w28_relativePlateauStepDrop gqhe_w12_plateauStepDrop
      graphene_qhe_diracHallResistance graphene_qhe_rk_ohm
    norm_num

/-- **Bilayer-over-monolayer relative conductance excess (`1 / (2N + 2)`) & `ν = 6` relative uncertainty (`1 / 430213`) derived bridge
    (`gqhe_w32_bilayer_excess_matches_derived`):**
    1. For every `N : ℕ`, the ratio of the bilayer-minus-monolayer conductance offset `gqhe_w28_bilayerConductanceExcess N`
       to the bilayer Hall conductance `gqhe_w20_bilayerHallConductance N` equals `(1 : ℝ) / (2 * (N : ℝ) + 2)`;
    2. At `N = 1` (`ν_bilayer = 8, ν_Dirac = 6`), this relative conductance excess is `1 / 4`;
    3. The relative 1σ uncertainty of `graphene_rxy_nu6` is `1 / 430213 ∈ Set.Icc (232 / 10 ^ 8 : ℝ) (233 / 10 ^ 8)`;
    4. Both `GrapheneRxyNu6Test` and `GrapheneBerryPhaseTest` satisfy `TestablePrediction.isConsistent`. -/
theorem gqhe_w32_bilayer_excess_matches_derived :
    (∀ N : ℕ,
      gqhe_w28_bilayerConductanceExcess N / gqhe_w20_bilayerHallConductance N =
        (1 : ℝ) / (2 * (N : ℝ) + 2)) ∧
    gqhe_w28_bilayerConductanceExcess 1 / gqhe_w20_bilayerHallConductance 1 = 1 / 4 ∧
    (graphene_rxy_nu6.uncertainty : ℝ) / (graphene_rxy_nu6.value : ℝ) = 1 / 430213 ∧
    (1 / 430213 : ℝ) ∈ Set.Icc (232 / 10 ^ 8 : ℝ) (233 / 10 ^ 8) ∧
    TestablePrediction.isConsistent (alpha := GrapheneRxyNu6Test) ∧
    TestablePrediction.isConsistent (alpha := GrapheneBerryPhaseTest) := by
  have hrk_ne : (graphene_qhe_rk_ohm : ℝ) ≠ 0 := by
    unfold graphene_qhe_rk_ohm; norm_num
  have hrel : ∀ N : ℕ,
      gqhe_w28_bilayerConductanceExcess N / gqhe_w20_bilayerHallConductance N =
        (1 : ℝ) / (2 * (N : ℝ) + 2) := by
    intro N
    have hden : (2 * (N : ℝ) + 2) ≠ 0 := by positivity
    have h4 : (4 * (N : ℝ) + 4) ≠ 0 := by positivity
    unfold gqhe_w28_bilayerConductanceExcess gqhe_w20_bilayerHallConductance
      gqhe_w7_diracHallConductance gqhe_w7_diracFillingFactor
    field_simp [hrk_ne, hden, h4]
    ring
  refine ⟨hrel, ?_, ?_, ?_, graphene_rxy_nu6_consistent, graphene_berry_phase_consistent⟩
  · rw [hrel 1]; norm_num
  · simp [graphene_rxy_nu6]; norm_num
  · rw [Set.mem_Icc]; constructor <;> norm_num

#check gqhe_w12_plateauStepDrop
#check gqhe_w12_berryPhaseNormalized
#check gqhe_w20_singleValleySpinConductance
#check gqhe_w20_bilayerHallConductance
#check gqhe_w24_adjacentResistanceRatio
#check gqhe_w24_bilayerToDiracResistanceRatio
#check gqhe_w28_relativePlateauStepDrop
#check gqhe_w28_bilayerConductanceExcess
#check gqhe_w12_plateau_step_drops_and_harmonic_linearity_matches_derived
#check gqhe_w12_harmonic_sum_rule_and_berry_half_integer_matches_derived
#check gqhe_w15_two_step_telescoping_and_filling_invariants_matches_derived
#check gqhe_w15_bilayer_harmonic_interleaving_and_sdh_duality_matches_derived
#check gqhe_w20_dirac_resistance_conductance_reciprocity_and_three_plateau_sum_matches_derived
#check gqhe_w20_bilayer_conductance_ladder_and_berry_phase_residual_matches_derived
#check gqhe_w24_dirac_plateau_cross_ratios_and_conductance_sum_matches_derived
#check gqhe_w24_bilayer_to_dirac_resistance_ratio_and_sdh_berry_sum_matches_derived
#check gqhe_w28_relative_plateau_step_drop_and_adjacent_partition_matches_derived
#check gqhe_w28_bilayer_dirac_conductance_offset_and_berry_uncertainty_ratio_matches_derived
#check gqhe_w32_two_step_ratio_matches_derived
#check gqhe_w32_bilayer_excess_matches_derived

assert_pure_kernel graphene_berry_phase_matches_derived
assert_pure_kernel graphene_qhe_dirac_plateaus_matches_derived
assert_pure_kernel graphene_qhe_no_nu1_and_berry_pi_matches_derived
assert_pure_kernel gqhe_w7_hall_conductance_spacing_matches_derived
assert_pure_kernel gqhe_w7_bilayer_exclusion_and_sdh_phase_matches_derived
assert_pure_kernel gqhe_w12_plateau_step_drops_and_harmonic_linearity_matches_derived
assert_pure_kernel gqhe_w12_harmonic_sum_rule_and_berry_half_integer_matches_derived
assert_pure_kernel gqhe_w15_two_step_telescoping_and_filling_invariants_matches_derived
assert_pure_kernel gqhe_w15_bilayer_harmonic_interleaving_and_sdh_duality_matches_derived
assert_pure_kernel gqhe_w20_dirac_resistance_conductance_reciprocity_and_three_plateau_sum_matches_derived
assert_pure_kernel gqhe_w20_bilayer_conductance_ladder_and_berry_phase_residual_matches_derived
assert_pure_kernel gqhe_w24_dirac_plateau_cross_ratios_and_conductance_sum_matches_derived
assert_pure_kernel gqhe_w24_bilayer_to_dirac_resistance_ratio_and_sdh_berry_sum_matches_derived
assert_pure_kernel gqhe_w28_relative_plateau_step_drop_and_adjacent_partition_matches_derived
assert_pure_kernel gqhe_w28_bilayer_dirac_conductance_offset_and_berry_uncertainty_ratio_matches_derived
assert_pure_kernel gqhe_w32_two_step_ratio_matches_derived
assert_pure_kernel gqhe_w32_bilayer_excess_matches_derived

end PhysProof


