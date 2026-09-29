#!/usr/bin/env python3
"""Generate single-edit semantic mutants of mutate_00_base.lean.
Each mutant = exactly one substring replacement, asserted to occur exactly once."""
import pathlib, sys
D = pathlib.Path(__file__).parent
base = (D / "mutate_00_base.lean").read_text()

M = {
 "m01_resolvent_swap": (
  "‖(x : H)‖ ≤ C * ‖T.shiftByScalar z x‖ := by",
  "C * ‖T.shiftByScalar z x‖ ≤ ‖(x : H)‖ := by"),
 "m01b_resolvent_no_hz": (
  "(hz : z ∈ T.resolventSet) :\n    ∃ C : ℝ, 0 ≤ C ∧ ∀ x : T.domain, ‖(x : H)‖ ≤ C * ‖T.shiftByScalar z x‖ := by",
  ":\n    ∃ C : ℝ, 0 ≤ C ∧ ∀ x : T.domain, ‖(x : H)‖ ≤ C * ‖T.shiftByScalar z x‖ := by"),
 "m01c_resolvent_C_one": (
  "‖(x : H)‖ ≤ C * ‖T.shiftByScalar z x‖ := by",
  "‖(x : H)‖ ≤ ‖T.shiftByScalar z x‖ := by"),
 "m02_band_half_delta": (
  "≤ δ * ‖(E.proj (Set.Ioo (r - δ) (r + δ)) measurableSet_Ioo).toClm w‖ := by",
  "≤ δ / 2 * ‖(E.proj (Set.Ioo (r - δ) (r + δ)) measurableSet_Ioo).toClm w‖ := by"),
 "m03_support_no_hyp": (
  "theorem exists_band_proj_zero_of_mem_resolventSet_m (E : BorelPVM H) (r : ℝ)\n    (hr : (r : ℂ) ∈ (unbOperatorB E idℂ idℂ_measurable).resolventSet) :",
  "theorem exists_band_proj_zero_of_mem_resolventSet_m (E : BorelPVM H) (r : ℝ) :"),
 "m03b_support_whole_line": (
  "E.proj (Set.Ioo (r - δ) (r + δ)) measurableSet_Ioo = OrthogonalProjection.zero := by\n  obtain ⟨C, hC0, hC⟩",
  "E.proj Set.univ MeasurableSet.univ = OrthogonalProjection.zero := by\n  obtain ⟨C, hC0, hC⟩"),
 "m04_cover_Icc": (
  "E.proj (Set.Ioo a b) measurableSet_Ioo = OrthogonalProjection.zero := by\n  have h' :",
  "E.proj (Set.Icc a b) measurableSet_Icc = OrthogonalProjection.zero := by\n  have h' :"),
 "m05_domtie_no_htie": (
  "(htie : ∀ (x y : T.domain),\n      @inner ℂ H _ (T.toFun x) (↑y : H)\n        = offDiagIntegralB E (fun lam => (lam : ℂ)) (↑x : H) (↑y : H)) :\n    T = unbOperatorB E idℂ idℂ_measurable := by\n  have hmem",
  ":\n    T = unbOperatorB E idℂ idℂ_measurable := by\n  have hmem"),
 "m06_repBW_swap_tie": (
  "@inner ℂ H _ (T.toFun x) (↑y : H)\n           = offDiagIntegralB E (fun lam => (lam : ℂ)) (↑x : H) (↑y : H)) := by\n  constructor",
  "@inner ℂ H _ (↑y : H) (T.toFun x)\n           = offDiagIntegralB E (fun lam => (lam : ℂ)) (↑x : H) (↑y : H)) := by\n  constructor"),
 "m06b_repBW_no_dom": (
  "((∀ x : H, x ∈ (T.domain : Set H)\n          ↔ Integrable (fun lam : ℝ => lam ^ 2) (scalarPVMMeasureB E x)) ∧\n       ∀ (x y : T.domain),",
  "(∀ (x y : T.domain),"),
 "m07_bounded_doubled": (
  "unbOperatorB E f hf = UnboundedOperator.ofContinuousLinearMap (offDiagOpB E f hf hb) := by",
  "unbOperatorB E f hf = UnboundedOperator.ofContinuousLinearMap ((2 : ℂ) • offDiagOpB E f hf hb) := by"),
 "m08_diag_neg_lam": (
  "= BorelPVM.unbOperatorB (diagPVM b lam).toBorelPVM idℂ idℂ_measurable :=\n  eq_unbOperatorB_of_spectralMeasure",
  "= BorelPVM.unbOperatorB (diagPVM b (fun i => -lam i)).toBorelPVM idℂ idℂ_measurable :=\n  eq_unbOperatorB_of_spectralMeasure"),
 "m09_diagOnBasis_conj": (
  "diagOnBasis b (fun i => f (lam i)) C (fun i => hf (lam i))\n      = BorelPVM.offDiagOpB",
  "diagOnBasis b (fun i => (starRingEnd ℂ) (f (lam i))) C (fun i => by rw [Complex.norm_conj]; exact hf (lam i))\n      = BorelPVM.offDiagOpB"),
 "m10_step_succ": (
  "= offDiagOpB E (stepSymbol f n)\n          (simpleSymbol_measurable",
  "= offDiagOpB E (stepSymbol f (n + 1))\n          (simpleSymbol_measurable"),
 "m11_cfc_neg": (
  "= offDiagOpB (spectralBorelPVM T) (fun t => ((g t : ℝ) : ℂ))\n          (Complex.continuous_ofReal.comp g.continuous).measurable hb := by",
  "= offDiagOpB (spectralBorelPVM T) (fun t => ((-g t : ℝ) : ℂ))\n          (Complex.continuous_ofReal.comp g.continuous.neg).measurable (fun t => by simpa using hb t) := by"),
 "m13_iId_to_id": (
  "¬ (unbOperatorB (dirac (H := H) 1) iIdℂ iIdℂ_measurable).IsSelfAdjoint := by\n  intro hsa",
  "¬ (unbOperatorB (dirac (H := H) 1) idℂ idℂ_measurable).IsSelfAdjoint := by\n  intro hsa"),
 "m14_bothslots_add_hy": (
  "x ∈ unbDomainB E f →\n        @inner ℂ DiagH _ y (unbOpB E f hf x) = offDiagIntegralB E f y x) := by\n  intro h",
  "x ∈ unbDomainB E f → y ∈ unbDomainB E f →\n        @inner ℂ DiagH _ y (unbOpB E f hf x) = offDiagIntegralB E f y x) := by\n  intro h"),
}

for name, (old, new) in M.items():
    n = base.count(old)
    if n != 1:
        print(f"!! {name}: pattern occurs {n} times", file=sys.stderr); sys.exit(1)
    (D / f"{name}.lean").write_text(base.replace(old, new))
    print("wrote", name)
