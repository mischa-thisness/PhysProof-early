import pathlib
ROOT = pathlib.Path('/home/mischa/projects/PhysProof')
src = (ROOT / 'PhysProof/Targets/ItFromBitBridge.lean').read_text()
def rep(old, new, count=1):
    global src
    assert src.count(old) == count, (old[:90], src.count(old))
    src = src.replace(old, new)

# import for the positive instance (retire lens R5: cycle-free, adds one module)
rep('import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded\n',
    'import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded\n'
    'import PhysProof.Analysis.UnboundedOperator.DiagonalOperatorSpectrum\n')

# (1) legacy predicate: the theorem right after the def
rep('''  ∀ (l : ℝ), (↑l : ℂ) ∈ T.spectrum →
    ∀ ε : ℝ, 0 < ε → E.pvm.proj (Ioo (l - ε) (l + ε)) ≠ OrthogonalProjection.zero
''', '''  ∀ (l : ℝ), (↑l : ℂ) ∈ T.spectrum →
    ∀ ε : ℝ, 0 < ε → E.pvm.proj (Ioo (l - ε) (l + ε)) ≠ OrthogonalProjection.zero

/-- **PROVED (session 913): every legacy spectral measure supports the spectrum.** The
single spectral-theoretic fact this predicate was split out to wait for. A real spectral
point `l` has nonzero projection on every band `(l − ε, l + ε)`: the all-sets projection of
the band IS the Borel projection of the restriction (`toBorelPVM_proj`, `rfl`),
`T = ∫ λ dE_B` (`eq_unbOperatorB_of_spectralMeasure`), and a band of projection zero would
put `l` in the resolvent set (`BorelPVM.mem_resolventSet_of_proj_Ioo_eq_zero`,
`BorelGradeUnbounded.lean` §12). Reed & Simon Vol. I, Thm VII.2, the `⊇` half. -/
theorem spectralMeasure_supportsSpectrum {T : UnboundedOperator H} {hsa : T.IsSelfAdjoint}
    (E : SpectralMeasure T hsa) : SpectralMeasureSupportsSpectrum E := by
  intro l hl ε hε h0
  have hT : T = BorelPVM.unbOperatorB E.pvm.toBorelPVM idℂ idℂ_measurable :=
    eq_unbOperatorB_of_spectralMeasure T hsa E
  have h0' : E.pvm.toBorelPVM.proj (Set.Ioo (l - ε) (l + ε)) measurableSet_Ioo
      = OrthogonalProjection.zero := h0
  have hres := BorelPVM.mem_resolventSet_of_proj_Ioo_eq_zero E.pvm.toBorelPVM l ε hε h0'
  rw [← hT] at hres
  exact hl hres
''')

# (2) Borel predicate: the theorem right after the def
rep('''    ∀ ε : ℝ, 0 < ε →
      E.pvm.proj (Ioo (l - ε) (l + ε)) measurableSet_Ioo ≠ OrthogonalProjection.zero
''', '''    ∀ ε : ℝ, 0 < ε →
      E.pvm.proj (Ioo (l - ε) (l + ε)) measurableSet_Ioo ≠ OrthogonalProjection.zero

/-- **PROVED (session 913): every Borel spectral measure supports the spectrum** —
contrapositive of `BorelPVM.mem_resolventSet_of_proj_Ioo_eq_zero` after `T = ∫ λ dE`
(`eq_unbOperatorB_of_representsBW`). -/
theorem spectralMeasureB_supportsSpectrumB {T : UnboundedOperator H} {hsa : T.IsSelfAdjoint}
    (E : SpectralMeasureB T hsa) : SpectralMeasureSupportsSpectrumB E := by
  intro l hl ε hε h0
  have hT : T = BorelPVM.unbOperatorB E.pvm idℂ idℂ_measurable :=
    BorelPVM.eq_unbOperatorB_of_representsBW T hsa E.pvm E.represents
  have hres := BorelPVM.mem_resolventSet_of_proj_Ioo_eq_zero E.pvm l ε hε h0
  rw [← hT] at hres
  exact hl hres
''')

# (3) closing section: companions, Borel twin, positive instance
CLOSING = '''
/-! ## The support hypothesis, discharged (s913)

`SpectralMeasureSupportsSpectrum` was split out as a predicate "so that the bridge theorems
below can be fully proved once this single spectral-theoretic fact is established" (its
docstring). Session 913 established it for every spectral measure at both grades
(`spectralMeasure_supportsSpectrum`, `spectralMeasureB_supportsSpectrumB`). The companions
below are the bridge theorems with `hE_support` discharged; the originals keep their
signatures, so no caller changes. With `mathlib_debt_spectralMeasure_vanishes_off_spectrum`
(a theorem since the same session) the reverse bridge `bit_implies_it_of_uniform_gap` rests
on its genuine premises and the kernel's three axioms only. -/

/-- `spectrum_avoids_gap` without `hE_support`: a mass gap `Δ` leaves no spectrum in `(0, Δ)`. -/
theorem spectrum_avoids_gap_unconditional (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasure T hsa) (Δ : ℝ) (hgap : HasMassGap T hsa E Δ)
    (r : ℝ) (hr_pos : 0 < r) (hr_lt : r < Δ)
    (hr_spec : (r : ℂ) ∈ T.spectrum) : False :=
  spectrum_avoids_gap T hsa E Δ hgap r hr_pos hr_lt hr_spec (spectralMeasure_supportsSpectrum E)

/-- `it_from_bit_bridge` without `hE_support`: a continuous mass gap `Δ > 1` makes every
embedded finite integer spectrum with an excited state gapped. -/
theorem it_from_bit_bridge_unconditional (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasure T hsa) (spec : FiniteSpectrum)
    (hembed : FiniteSpectrumEmbedsInSpectrum spec T)
    (Δ : ℝ) (hgap : HasMassGap T hsa E Δ)
    (h0 : (0 : Nat) ∈ spec)
    (hexcited : ∃ e ∈ spec, 2 ≤ e)
    (hΔ_large : 1 < Δ) :
    ∃ Δ_fin : Nat, FiniteSpectrumHasGap spec Δ_fin :=
  it_from_bit_bridge T hsa E spec hembed Δ hgap h0 hexcited hΔ_large
    (spectralMeasure_supportsSpectrum E)

/-- Borel-grade twin: `spectrum_avoids_gapB` without `hE_support`. -/
theorem spectrum_avoids_gapB_unconditional (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasureB T hsa) (Δ : ℝ) (hgap : HasMassGapB T hsa E Δ)
    (r : ℝ) (hr_pos : 0 < r) (hr_lt : r < Δ)
    (hr_spec : (r : ℂ) ∈ T.spectrum) : False :=
  spectrum_avoids_gapB T hsa E Δ hgap r hr_pos hr_lt hr_spec
    (spectralMeasureB_supportsSpectrumB E)

/-- Borel-grade twin: `it_from_bit_bridgeB` without `hE_support`. -/
theorem it_from_bit_bridgeB_unconditional (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasureB T hsa) (spec : FiniteSpectrum)
    (hembed : FiniteSpectrumEmbedsInSpectrum spec T)
    (Δ : ℝ) (hgap : HasMassGapB T hsa E Δ)
    (h0 : (0 : Nat) ∈ spec)
    (hexcited : ∃ e ∈ spec, 2 ≤ e)
    (hΔ_large : 1 < Δ) :
    ∃ Δ_fin : Nat, FiniteSpectrumHasGap spec Δ_fin :=
  it_from_bit_bridgeB T hsa E spec hembed Δ hgap h0 hexcited hΔ_large
    (spectralMeasureB_supportsSpectrumB E)

/-- **The reverse It-from-Bit bridge with the support hypothesis discharged**
(`bit_implies_it_unconditional` without `hE_support`): a uniform rational gap `Δ₀` over every
embeddable rational spectrum with an excited state, together with `0 ∈ σ(T)`, a positive
rational spectral point, and rational witnesses below positive real spectral points, gives a
continuous mass gap. -/
theorem bit_implies_it_of_uniform_gap (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasure T hsa)
    (hgap : ∃ Δ₀ : ℚ, 0 < Δ₀ ∧
      ∀ (spec : RationalSpectrum),
        (0 : ℚ) ∈ spec →
        (∃ e ∈ spec, e ≠ 0) →
        RationalSpectrumEmbedsInSpectrum spec T →
        RationalSpectrumHasGap spec Δ₀)
    (h0_spec : ((0 : ℝ) : ℂ) ∈ T.spectrum)
    (hq_excited : ∃ q : ℚ, 0 < q ∧ ((↑q : ℝ) : ℂ) ∈ T.spectrum)
    (hrat_in_spec : ∀ r : ℝ, 0 < r → (↑r : ℂ) ∈ T.spectrum →
      ∃ q : ℚ, 0 < q ∧ ((↑q : ℝ) : ℂ) ∈ T.spectrum ∧ (↑q : ℝ) ≤ r) :
    ∃ Δ : ℝ, 0 < Δ ∧ HasMassGap T hsa E Δ :=
  bit_implies_it_unconditional T hsa E hgap h0_spec hq_excited
    (spectralMeasure_supportsSpectrum E) hrat_in_spec

/-- **Borel-grade twin of the vanishing theorem** (retire lens R6, s913): no spectrum in
`(a, b)` makes the Borel spectral projection of `(a, b)` zero — with `a = 0`, `b = Δ` this is
the gap-below conjunct of `BorelPVM.HasGap`. -/
theorem spectralMeasureB_vanishes_off_spectrum_Ioo (T : UnboundedOperator H)
    (hsa : T.IsSelfAdjoint) (E : SpectralMeasureB T hsa) (a b : ℝ)
    (hspec_empty : ∀ r : ℝ, r ∈ Set.Ioo a b → (↑r : ℂ) ∉ T.spectrum) :
    E.pvm.proj (Set.Ioo a b) measurableSet_Ioo = OrthogonalProjection.zero := by
  have hT : T = BorelPVM.unbOperatorB E.pvm idℂ idℂ_measurable :=
    BorelPVM.eq_unbOperatorB_of_representsBW T hsa E.pvm E.represents
  have hres : ∀ r ∈ Set.Ioo a b,
      (r : ℂ) ∈ (BorelPVM.unbOperatorB E.pvm idℂ idℂ_measurable).resolventSet := by
    intro r hr
    have hnot := hspec_empty r hr
    rw [hT] at hnot
    simpa [UnboundedOperator.spectrum] using hnot
  exact BorelPVM.proj_Ioo_eq_zero_of_forall_mem_resolventSet E.pvm a b hres

/-- The subset form, matching the retired theorem's shape at Borel grade (measurable
subsets of `(a, b)`). -/
theorem spectralMeasureB_vanishes_off_spectrum (T : UnboundedOperator H)
    (hsa : T.IsSelfAdjoint) (E : SpectralMeasureB T hsa) (a b : ℝ)
    (hspec_empty : ∀ r : ℝ, r ∈ Set.Ioo a b → (↑r : ℂ) ∉ T.spectrum) :
    ∀ (S : Set ℝ) (hS : MeasurableSet S), S ⊆ Set.Ioo a b →
      E.pvm.proj S hS = OrthogonalProjection.zero :=
  fun S hS hsub => BorelPVM.proj_subset_zero E.pvm hS measurableSet_Ioo hsub
    (spectralMeasureB_vanishes_off_spectrum_Ioo T hsa E a b hspec_empty)

/-! ### Positive instance: the number operator on ℓ² (retire lens R5, s913)

Both halves of the support equation, applied to an unbounded self-adjoint operator with an
actual gap: `N_max = diagOpMax (n ↦ n)` has no spectrum in `(0, 1)`, so its legacy spectral
measure vanishes there, and it is not the zero measure; `1` is an eigenvalue, so every band
around `1` carries spectral mass. The discharges have content on a real operator. -/

open UnboundedOperator in
/-- `N_max` has no spectrum in `(0, 1)`. -/
theorem numberOperatorMax_spectrum_empty_Ioo_zero_one :
    ∀ r : ℝ, r ∈ Set.Ioo (0 : ℝ) 1 → (↑r : ℂ) ∉ numberOperatorMax.spectrum := by
  intro r hr hz
  rcases numberOperatorMax_spectrum_gap hz with h | ⟨_, h⟩
  · have : r = 0 := by exact_mod_cast h
    linarith [hr.1]
  · rw [Complex.ofReal_re] at h
    linarith [hr.2]

open UnboundedOperator in
/-- The vanishing theorem applied to `N_max`: its legacy spectral measure is zero on every
subset of `(0, 1)`. -/
theorem numberOperatorMax_spectralMeasure_vanishes_Ioo_zero_one :
    ∀ S : Set ℝ, S ⊆ Set.Ioo 0 1 →
      (diagOpMaxSpectralMeasure (fun n : ℕ => (n : ℝ))
        (diagOpMax_isSelfAdjoint_direct _)).pvm.proj S = OrthogonalProjection.zero :=
  mathlib_debt_spectralMeasure_vanishes_off_spectrum numberOperatorMax
    (diagOpMax_isSelfAdjoint_direct _) (diagOpMaxSpectralMeasure _ _) 0 1 one_pos
    numberOperatorMax_spectrum_empty_Ioo_zero_one

open UnboundedOperator in
/-- Non-vacuity: that spectral measure is not the zero PVM (`E(ℝ) = 1 ≠ 0` on ℓ²). -/
theorem numberOperatorMax_spectralMeasure_univ_ne_zero :
    (diagOpMaxSpectralMeasure (fun n : ℕ => (n : ℝ))
      (diagOpMax_isSelfAdjoint_direct _)).pvm.proj Set.univ ≠ OrthogonalProjection.zero := by
  intro h0
  rw [(diagOpMaxSpectralMeasure (fun n : ℕ => (n : ℝ))
      (diagOpMax_isSelfAdjoint_direct _)).pvm.proj_univ] at h0
  have h1 := congrArg (fun P : OrthogonalProjection DiagH => P.toClm (stdHilbertBasis 0)) h0
  simp [OrthogonalProjection.id, OrthogonalProjection.zero] at h1
  exact stdHilbertBasis.orthonormal.ne_zero 0 h1
'''
anchor = '\nend PhysProof\n'
first = src.index(anchor)   # the first `end PhysProof` closes the main namespace
src = src[:first] + '\n' + CLOSING + src[first:]

# guards
rep('assert_no_sorry mathlib_debt_spectralMeasure_vanishes_off_spectrum\n',
'''assert_no_sorry mathlib_debt_spectralMeasure_vanishes_off_spectrum
assert_no_sorry spectralMeasure_supportsSpectrum
assert_no_sorry spectralMeasureB_supportsSpectrumB
assert_no_sorry spectrum_avoids_gap_unconditional
assert_no_sorry it_from_bit_bridge_unconditional
assert_no_sorry spectrum_avoids_gapB_unconditional
assert_no_sorry it_from_bit_bridgeB_unconditional
assert_no_sorry bit_implies_it_of_uniform_gap
assert_no_sorry spectralMeasureB_vanishes_off_spectrum
assert_no_sorry numberOperatorMax_spectralMeasure_vanishes_Ioo_zero_one
assert_no_sorry numberOperatorMax_spectralMeasure_univ_ne_zero
''')
(ROOT / 'META/s913-integrate/ItFromBitBridge.new.lean').write_text(src)
print('written', len(src.split(chr(10))))
