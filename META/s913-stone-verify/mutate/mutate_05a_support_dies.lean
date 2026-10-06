import PhysProof.Targets.ItFromBitBridge
/-! M5: spectralMeasure_supportsSpectrum — verbatim _m (def + theorem) + predicate mutants with the
ORIGINAL proof. Expected: _m compiles (kernel three); mutants error INSIDE their declarations. -/
namespace PhysProof
open Set
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

def SpectralMeasureSupportsSpectrum_m
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    {T : UnboundedOperator H} {hsa : T.IsSelfAdjoint}
    (E : SpectralMeasure T hsa) : Prop :=
  ∀ (l : ℝ), (↑l : ℂ) ∈ T.spectrum →
    ∀ ε : ℝ, 0 < ε → E.pvm.proj (Ioo (l - ε) (l + ε)) ≠ OrthogonalProjection.zero

theorem spectralMeasure_supportsSpectrum_m {T : UnboundedOperator H} {hsa : T.IsSelfAdjoint}
    (E : SpectralMeasure T hsa) : SpectralMeasureSupportsSpectrum_m E := by
  intro l hl ε hε h0
  have hT : T = BorelPVM.unbOperatorB E.pvm.toBorelPVM idℂ idℂ_measurable :=
    eq_unbOperatorB_of_spectralMeasure T hsa E
  have h0' : E.pvm.toBorelPVM.proj (Set.Ioo (l - ε) (l + ε)) measurableSet_Ioo
      = OrthogonalProjection.zero := h0
  have hres := BorelPVM.mem_resolventSet_of_proj_Ioo_eq_zero E.pvm.toBorelPVM l ε hε h0'
  rw [← hT] at hres
  exact hl hres
#print axioms spectralMeasure_supportsSpectrum_m

/-- M5a: ≠ → = -/
def Supp_m5a {T : UnboundedOperator H} {hsa : T.IsSelfAdjoint} (E : SpectralMeasure T hsa) : Prop :=
  ∀ (l : ℝ), (↑l : ℂ) ∈ T.spectrum →
    ∀ ε : ℝ, 0 < ε → E.pvm.proj (Ioo (l - ε) (l + ε)) = OrthogonalProjection.zero
theorem m5a_dies {T : UnboundedOperator H} {hsa : T.IsSelfAdjoint}
    (E : SpectralMeasure T hsa) : Supp_m5a E := by
  intro l hl ε hε h0
  have hT : T = BorelPVM.unbOperatorB E.pvm.toBorelPVM idℂ idℂ_measurable :=
    eq_unbOperatorB_of_spectralMeasure T hsa E
  have h0' : E.pvm.toBorelPVM.proj (Set.Ioo (l - ε) (l + ε)) measurableSet_Ioo
      = OrthogonalProjection.zero := h0
  have hres := BorelPVM.mem_resolventSet_of_proj_Ioo_eq_zero E.pvm.toBorelPVM l ε hε h0'
  rw [← hT] at hres
  exact hl hres

/-- M5b: positivity of ε dropped -/
def Supp_m5b {T : UnboundedOperator H} {hsa : T.IsSelfAdjoint} (E : SpectralMeasure T hsa) : Prop :=
  ∀ (l : ℝ), (↑l : ℂ) ∈ T.spectrum →
    ∀ ε : ℝ, E.pvm.proj (Ioo (l - ε) (l + ε)) ≠ OrthogonalProjection.zero
theorem m5b_dies {T : UnboundedOperator H} {hsa : T.IsSelfAdjoint}
    (E : SpectralMeasure T hsa) : Supp_m5b E := by
  intro l hl ε hε h0
  have hT : T = BorelPVM.unbOperatorB E.pvm.toBorelPVM idℂ idℂ_measurable :=
    eq_unbOperatorB_of_spectralMeasure T hsa E
  have h0' : E.pvm.toBorelPVM.proj (Set.Ioo (l - ε) (l + ε)) measurableSet_Ioo
      = OrthogonalProjection.zero := h0
  have hres := BorelPVM.mem_resolventSet_of_proj_Ioo_eq_zero E.pvm.toBorelPVM l ε hε h0'
  rw [← hT] at hres
  exact hl hres

/-- M5c: spectrum → resolventSet -/
def Supp_m5c {T : UnboundedOperator H} {hsa : T.IsSelfAdjoint} (E : SpectralMeasure T hsa) : Prop :=
  ∀ (l : ℝ), (↑l : ℂ) ∈ T.resolventSet →
    ∀ ε : ℝ, 0 < ε → E.pvm.proj (Ioo (l - ε) (l + ε)) ≠ OrthogonalProjection.zero
theorem m5c_dies {T : UnboundedOperator H} {hsa : T.IsSelfAdjoint}
    (E : SpectralMeasure T hsa) : Supp_m5c E := by
  intro l hl ε hε h0
  have hT : T = BorelPVM.unbOperatorB E.pvm.toBorelPVM idℂ idℂ_measurable :=
    eq_unbOperatorB_of_spectralMeasure T hsa E
  have h0' : E.pvm.toBorelPVM.proj (Set.Ioo (l - ε) (l + ε)) measurableSet_Ioo
      = OrthogonalProjection.zero := h0
  have hres := BorelPVM.mem_resolventSet_of_proj_Ioo_eq_zero E.pvm.toBorelPVM l ε hε h0'
  rw [← hT] at hres
  exact hl hres

end PhysProof
