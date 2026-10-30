import PhysProof.Algebra.LieGroup.SpecialUnitarySphereCharts
import PhysProof.Topology.TwoChartSimplyConnected
import PhysProof.Topology.SphereCover

/-!
# Simple connectivity of the special unitary groups

The proof proceeds by induction from the singleton SU(1). The first-column
projection has two explicit product charts over opposite punctured spheres.
Each punctured sphere is contractible; their overlap is path connected because
the complex column space has real dimension at least four. The two-chart
van Kampen criterion then carries simple connectivity from SU(n+1) to SU(n+2).

No bundle lifting theorem, SU(2) identification, or simple-connectivity axiom is
assumed in this construction.
-/

namespace PhysProof.SpecialUnitarySimplyConnected

open SpecialUnitarySphere SpecialUnitarySphereCharts

private instance unique_one : Unique (SU 1) where
  default := 1
  uniq U := by
    apply Subtype.ext
    ext i j
    fin_cases i
    fin_cases j
    have hd : U.val.det = 1 := U.prop.2
    change U.val 0 0 = 1
    simpa only [Matrix.det_fin_one] using hd

/-- SU(n+1) is simply connected, including the singleton base case SU(1). -/
theorem simplyConnected_succ (n : ℕ) : SimplyConnectedSpace (SU (n + 1)) := by
  induction n with
  | zero =>
    change SimplyConnectedSpace (SU 1)
    exact SimplyConnectedSpace.ofContractible (SU 1)
  | succ n ih =>
    letI : SimplyConnectedSpace (SU (n + 1)) := ih
    letI : ContractibleSpace (northBase (n + 1)) :=
      SphereCover.cap_contractible (pole (n + 1))
    letI : ContractibleSpace (southBase (n + 1)) :=
      SphereCover.cap_contractible (-pole (n + 1))
    have hd : Module.finrank ℝ (Vec (n + 2)) = (2 * n + 1) + 3 := by
      rw [← Module.finrank_mul_finrank ℝ ℂ (Vec (n + 2))]
      simp only [Complex.finrank_real_complex, Vec, finrank_euclideanSpace_fin]
      omega
    exact TwoChartSimplyConnected.of_preimage_products
      (firstColumn (n + 1)) (continuous_firstColumn (n + 1))
      (northBase (n + 1)) (southBase (n + 1))
      (isOpen_northBase (n + 1)) (isOpen_southBase (n + 1))
      (northBase_union_southBase (n + 1)) (northChart n) (southChart n)
      (northChart_fst n) (SphereCover.overlap_pathConnected (2 * n + 1) hd (pole (n + 1)))

/-- Every nonzero-rank special unitary group is simply connected. -/
theorem simplyConnected (n : ℕ) (hn : 1 ≤ n) : SimplyConnectedSpace (SU n) := by
  cases n with
  | zero => omega
  | succ n => exact simplyConnected_succ n

example : SimplyConnectedSpace (SU 2) := simplyConnected 2 (by omega)
example : SimplyConnectedSpace (SU 3) := simplyConnected 3 (by omega)

#check simplyConnected
#print axioms simplyConnected

assert_pure_kernel simplyConnected_succ
assert_pure_kernel simplyConnected

end PhysProof.SpecialUnitarySimplyConnected
