import PhysProof.Foundations.ComputableAnalysis.FiniteDimSpectral
namespace PhysProof
def P3 : Matrix (Fin 3) (Fin 3) ℚ := !![0, 1, 0; 1, 0, 1; 0, 1, 0]
#eval (List.range 3).map (fun i =>
  let q : ℚ := bisectNth P3 i (eigLowerBound P3 (by omega)) (eigUpperBound P3 (by omega)) 22
  (Float.ofInt q.num) / (Float.ofNat q.den))
end PhysProof
