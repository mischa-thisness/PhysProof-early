# support lens — findings (s913-stone-verify)

## S1 — KERNEL-CHECKED (lensS_01_axioms.lean, rc=0, no sorry warnings)
All 21 declarations print exactly `[propext, Classical.choice, Quot.sound]`:
§12: scalarPVMMeasureB_offDiagOpB, offDiagOpB_unbOpB, unbOpB_offDiagOpB, bandInv_left_inverse,
bandInv_right_inverse, mem_resolventSet_of_proj_Ioo_eq_zero, mem_spectrum_unbOperatorB_idℂ_iff.
Support: spectralMeasure_supportsSpectrum, spectralMeasureB_supportsSpectrumB.
Companions: spectrum_avoids_gap_unconditional, it_from_bit_bridge_unconditional,
spectrum_avoids_gapB_unconditional, it_from_bit_bridgeB_unconditional, bit_implies_it_of_uniform_gap.
Borel twin: spectralMeasureB_vanishes_off_spectrum_Ioo, spectralMeasureB_vanishes_off_spectrum.
Positive instance: numberOperatorMax_spectrum_empty_Ioo_zero_one,
numberOperatorMax_spectralMeasure_vanishes_Ioo_zero_one, numberOperatorMax_spectralMeasure_univ_ne_zero.
Also mathlib_debt_spectralMeasure_vanishes_off_spectrum, mathlib_debt_spectralMeasure_Ici_nonzero_of_excited.
Severity: info.

## S2 — KERNEL-CHECKED (lensS_02_pairs.lean, rc=0)
#check of each pair: spectrum_avoids_gap(B)_unconditional, it_from_bit_bridge(B)_unconditional and
bit_implies_it_of_uniform_gap are EXACTLY the originals with the `SpectralMeasureSupportsSpectrum(B) E`
binder removed; every other binder (order, implicitness, type) identical. bit_implies_it_of_uniform_gap =
bit_implies_it_unconditional minus the 4th explicit hypothesis hE_support. Severity: info.
Side note (info): the Borel twin spectralMeasureB_vanishes_off_spectrum drops the legacy `a < b` binder
(harmless: Ioo a b = ∅ when a ≥ b, and its proof goes through proj_Ioo_eq_zero_of_forall_mem_resolventSet
which is vacuous there). The twin is strictly more general than the legacy theorem's shape.

## S3 — KERNEL-CHECKED (lensS_03_numberop.lean, rc=0, all [propext, Classical.choice, Quot.sound])
On N = numberOperatorMax with E = diagOpMaxSpectralMeasure (n ↦ n):
- 1 ∈ σ(N) (one_mem_spectrum) and ∀ ε>0, E.pvm.proj (Ioo (1-ε) (1+ε)) ≠ 0 (band_around_one_ne_zero,
  via spectralMeasure_supportsSpectrum).
- 1/2 ∉ σ(N) and E.pvm.proj (Ioo (1/4) (3/4)) = 0 (band_around_half_eq_zero, via the vanishing instance).
- Borel grade, same operator: N = unbOperatorB E.pvm.toBorelPVM idℂ (eq_unbOperatorB_of_spectralMeasure);
  (⇒) of mem_spectrum_unbOperatorB_idℂ_iff at l=1 gives nonzero Borel bands; (⇐)/
  mem_resolventSet_of_proj_Ioo_eq_zero at l=1/2, ε=1/4 gives 1/2 ∈ N.resolventSet.
Both halves of σ(∫λdE) ∩ ℝ = supp E are non-vacuous on ONE unbounded operator. Severity: info.

## S3-b — MEDIUM (prose): positive-instance docstring claims a half that is not in the tree
ItFromBitBridge.lean ~931-936 "Both halves of the support equation ... `1` is an eigenvalue, so every band
around `1` carries spectral mass. The discharges have content on a real operator." The three landed
theorems (numberOperatorMax_spectrum_empty_Ioo_zero_one, _spectralMeasure_vanishes_Ioo_zero_one,
_spectralMeasure_univ_ne_zero) cover only the VANISHING half plus E(ℝ) ≠ 0. No landed theorem states
"every band around 1 has nonzero projection" (the SUPPORT half). It is a 3-line consequence
(S3.band_around_one_ne_zero above, kernel-checked). Fix: add
`numberOperatorMax_spectralMeasure_band_one_ne_zero (ε) (hε : 0 < ε) : E.pvm.proj (Ioo (1-ε) (1+ε)) ≠ 0`
or reword the header to "the vanishing half".

## S4 — KERNEL-CHECKED (lensS_04_downstream.lean, rc=0)
Consumers of SpectralMeasureSupportsSpectrum(B) as a hypothesis in the tree (grep, excluding
ItFromBitBridge.lean itself): exactly two — YangMillsMassGap.lean:888 (yang_mills_it_from_bit) and
BandGap.lean:1216 (the anonymous `example` specialising it_from_bit_bridge to HasBandGap). No other file
spells the predicate or its ∀-expansion.
(a) yang_mills_it_from_bit_of_hasMassGap (landed) is exactly yang_mills_it_from_bit minus hE_support (#check
    pair). Both print [propext, Classical.choice, compact_simple_classification, Quot.sound] — the
    setup axiom is inherited by the ORIGINAL too (pre-existing, commit message says so). Info.
(b) BandGap example discharged: the same example with hE_support removed compiles via
    it_from_bit_bridge_unconditional (HasBandGap is defeq HasMassGap). Not landed; the tree's example
    keeps the binder. Would benefit from a companion? It is an `example` by design (tautology-audit
    s242), so NO — a note in its docstring suffices. Low.
(c) In-file consumer mathlib_debt_spectralMeasure_Ici_nonzero_of_excited (ItFromBitBridge.lean:577)
    still takes hE_support and has NO landed companion. Discharged form kernel-checked
    (S4_Ici_nonzero_of_excited_unconditional, pure kernel). Low/medium: the only remaining hE_support
    binder on a theorem (not an example) in the file without a companion.
(d) Bonus: in the strict case Δ < r the hgap_below binder of (c) is also unnecessary
    (S4_Ici_nonzero_strict: Δ < r, r ∈ σ, E(Ici Δ) = 0 ⊢ False, pure kernel). The boundary r = Δ
    genuinely needs hgap_below, so (c)'s binder set is minimal as stated for r ≥ Δ. Info.

## S5 — KERNEL-CHECKED (lensS_05_hcalc.lean, rc=0, all pure kernel)
CorrelationDecay.lean logSobolev_implies_spectral_gap (~1457-1470) takes
  hcalc : (quadratic-form gap on Ω⊥ ∩ D(Ham)) → ∀ S ⊆ Ioo 0 (α/2), E.pvm.proj S = 0.
S5.consequent_iff: for 0 < b, (∀ S ⊆ Ioo 0 b, E.pvm.proj S = 0) ↔ (∀ r ∈ Ioo 0 b, ↑r ∉ Ham.spectrum)
  (⇒ via spectralMeasure_supportsSpectrum, ⇐ via mathlib_debt_spectralMeasure_vanishes_off_spectrum).
Hence hcalc can be restated with a SPECTRAL consequent (…→ ∀ r ∈ Ioo 0 (α/2), ↑r ∉ Ham.spectrum) and the
two forms are interderivable (logSobolev_implies_spectral_gap_spec / _from_spec both pure kernel).
Verdict: the hypothesis can be RESTATED but not WEAKENED by s913 — the s913 theorems make the consequent
interchangeable; the antecedent→consequent implication (Rayleigh/min-max: a form bound on Ω⊥ forces
spectral emptiness) is the genuine remaining content and is NOT discharged by anything landed. REASONED:
discharging it needs (i) ⟨f, Ham f⟩ = ∫ λ dμ_f for f ∈ Ran E(B) (inner_unbOpB exists at Borel grade) and
(ii) an eigenvector-at-0 ⇒ E({0})Ω = Ω lemma (not found in tree) to get Ω ⊥ Ran E(B); a construction, not
a verification. Severity: info (no change required); suggest a one-line docstring note in
CorrelationDecay that hcalc's consequent is now equivalent to σ(Ham) ∩ (0, α/2) = ∅.

## S6 — KERNEL-CHECKED FALSITY CONTROLS (lensS_06_mutants.lean, rc=0, pure kernel), independent of
## the builder's dirac-1 route (instance: N = numberOperatorMax, EB = its legacy PVM restricted)
- MUTANT A (band moved off l: (l+ε, l+2ε)): `¬ ∀ E l ε, 0<ε → E(Ioo (l+ε) (l+2ε)) = 0 → l ∈ ρ(∫λdE)`
  refuted at l = 1, ε = 1/2: the band (3/2, 2) has zero projection (σ(N) = ℕ misses it, via the
  vanishing theorem) yet 1 ∈ σ(N). [propext, Classical.choice, Quot.sound].
- MUTANT B (drop 0 < ε): `¬ ∀ E l ε, E(Ioo (l-ε) (l+ε)) = 0 → l ∈ ρ(∫λdE)` refuted at l = 1, ε = 0
  (empty band, proj_Ioo_eq_zero_of_forall_mem_resolventSet vacuous) vs 1 ∈ σ(N). Pure kernel.
- Control: on the same instance the LANDED hypothesis is unavailable at l = 1 (every band around 1 is
  nonzero), i.e. the landed statement is consistent there. Pure kernel.
Both mutants are FALSITY CONTROLS (mutated statements kernel-refuted), not mere route kills. Info.

## S7 — MEDIUM (landed prose, direction inverted): ItFromBitBridge.lean:180-181 (introduced by b17079352,
## git blame) — SpectralMeasureSupportsSpectrum docstring
Text: "The converse (zero measure near l forces l out of sigma(T)) is the theorem
`mathlib_debt_spectralMeasure_vanishes_off_spectrum` below."
The parenthetical gloss "zero measure near l forces l out of σ(T)" is the CONTRAPOSITIVE of the predicate
line above it (l ∈ σ ⇒ E(band) ≠ 0), i.e. it IS `mem_resolventSet_of_proj_Ioo_eq_zero` /
`spectralMeasure_supportsSpectrum` — not a converse. The named theorem states the genuine converse
(l ∉ σ(T) on (a,b) ⇒ E vanishes on (a,b)). The name is right, the gloss is inverted. REASONED from the
#check output in lensS_02_pairs.lean. Fix: "(no spectrum near l forces zero measure near l)".

## S8 — LOW (landed prose): ItFromBitBridge.lean, docstring of spectralMeasureB_vanishes_off_spectrum_Ioo
"with a = 0, b = Δ this is the gap-below conjunct of BorelPVM.HasGap" — the conjunct is the SUBSET form
(∀ S hS, S ⊆ Ioo 0 Δ → E.proj S hS = 0, #print in lensS_07_hasgap_shape.lean); it is filled by
spectralMeasureB_vanishes_off_spectrum (the subset theorem two lines down, kernel-checked as conjunct 2
of HasMassGapB), while the _Ioo theorem is the single instance S = Ioo 0 Δ. Move the sentence to the
subset theorem's docstring.

## S9 — LOW (pre-existing, not s913): CorrelationDecay.lean docstring "Note that `SpectralMeasure`
## currently carries NO compatibility field linking `E.pvm` to `Ham`"
Stale since s771: `structure SpectralMeasure` (ClampedIntegral.lean:779) has `represents : PVMRepresentsC T pvm`.
Surfaced while checking S5; outside the landing but in the file the task named.

## Root pins (info): PhysProof.lean:928-938 pins the §12 headlines, the two support theorems, three of
## the five companions (bit_implies_it_of_uniform_gap, it_from_bit_bridge(B)_unconditional), the Borel twin
## and the vanishing instance. spectrum_avoids_gap(B)_unconditional and yang_mills_it_from_bit_of_hasMassGap
## are guarded only by file-local assert_no_sorry (ItFromBitBridge.lean:984/986, YangMillsMassGap.lean:949).
## Consistent with the gate-blind-spot rule for the headlines; the two spectrum_avoids companions are
## one-line forwarders, so this is cosmetic.
