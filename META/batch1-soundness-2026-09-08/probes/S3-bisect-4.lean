import PhysProof.Foundations.ComputableAnalysis.FiniteDimSpectral
namespace PhysProof
def P3 : Matrix (Fin 3) (Fin 3) ℚ := !![0, 1, 0; 1, 0, 1; 0, 1, 0]
def C3 : Matrix (Fin 3) (Fin 3) ℚ := !![-1, 0, -2; 0, -2, 0; -2, 0, 1]
-- sanity: countEigsBelow on the tridiagonal witness vs true strict count
-- spectrum P3 = {-sqrt2, 0, sqrt2} ~ {-1.4142, 0, 1.4142}
#eval (List.range 9).map (fun k => (((k : ℚ) - 4) / 2, countEigsBelow P3 (((k : ℚ) - 4) / 2)))
#eval (eigLowerBound P3 (by omega), eigUpperBound P3 (by omega))
#eval (List.range 4).map (fun i => (i, (List.range 14).map (fun s =>
  bisectNth P3 i (eigLowerBound P3 (by omega)) (eigUpperBound P3 (by omega)) s)).getLast!)
-- countermodel: spectrum C3 = {-sqrt5, -2, sqrt5} ~ {-2.236, -2, 2.236}
#eval (List.range 9).map (fun k => (((k : ℚ) - 4) / 2, countEigsBelow C3 (((k : ℚ) - 4) / 2)))
#eval (List.range 3).map (fun i =>
  bisectNth C3 i (eigLowerBound C3 (by omega)) (eigUpperBound C3 (by omega)) 20)
end PhysProof
