import PhysProof.Targets.GridThreeBoxClusterCircuit

/-!
# A commuting-projector parent for the actual four-site cluster control

Conjugating the nine zero-basis onsite projectors by the actual Bell/Bell/CZ
circuit gives positive commuting projectors of norm at most one. Every term
annihilates the already constructed cluster vector. Terms from F/G have support
contained in FGH, terms from H/K in GHK, and the five spectators remain onsite.
These are support upper bounds, not claims of minimal three-site support.

The exact sum is unitarily conjugate to the product Hamiltonian, so the actual
cluster vector is its unique ground ray at energy zero, with full-system gap
lower bound one. Together with the earned negative tripartite information this
is one finite frustration-free model. No onsite/edge decomposition, exact gap
attainment, generic two-layer locality or original area-law result is asserted.
-/
set_option autoImplicit false
noncomputable section
open scoped BigOperators ComplexOrder
namespace PhysProof.GridAreaLaw
open GridQuantumState

private def gf : Edge 3 := ⟨((1, 1), (1, 2)), Or.inr ⟨rfl, rfl⟩⟩
private def kh : Edge 3 := ⟨((0, 0), (0, 1)), Or.inr ⟨rfl, rfl⟩⟩
private def ugf := liftLocalUnitary (EdgeSites gf) (edgeBellGate gf)
private def ukh := liftLocalUnitary (EdgeSites kh) (edgeBellGate kh)
private def ucz := liftLocalUnitary (EdgeSites threeBoxClusterCZ.edge) threeBoxClusterCZ.unitary

/-- The actual executor order: KH, then GF, then the connecting CZ. -/
def threeBoxClusterGroundUnitary : Matrix.unitaryGroup (Configuration 3 2) ℂ :=
  ucz * (ugf * ukh)

/-- Each original onsite projector is conjugated by the same actual circuit. -/
def threeBoxClusterGroundTerm (v : Vertex 3) : Operator 3 2 :=
  conjugateHamiltonian threeBoxClusterGroundUnitary (productOnsite (fun _ => 0) v)

/-- The parent is the sum of the nine dressed onsite projectors. -/
def threeBoxClusterGroundHamiltonian : Operator 3 2 := ∑ v, threeBoxClusterGroundTerm v

/-- Explicit support certificates; active certificates need not be minimal. -/
def threeBoxClusterGroundSupport (v : Vertex 3) : Finset (Vertex 3) :=
  if v ∈ EdgeSites gf then {(1, 2), (1, 1), (0, 1)}
  else if v ∈ EdgeSites kh then {(1, 1), (0, 1), (0, 0)} else {v}

private theorem unitary_prepares :
    unitaryStateEquiv threeBoxClusterGroundUnitary (productGround (fun _ => 0)) =
      threeBoxClusterState := by
  rw [← threeBoxClusterCircuit_prepares]
  change asMap (ucz.val * (ugf.val * ukh.val)) (productGround (fun _ => 0)) =
    asMap ucz.val (asMap ugf.val (asMap ukh.val (productGround (fun _ => 0))))
  simp only [asMap, map_mul, mul_apply_eq_comp]

private theorem conjugate_mul (U V : Matrix.unitaryGroup (Configuration 3 2) ℂ)
    (P : Operator 3 2) :
    conjugateHamiltonian (U * V) P =
      conjugateHamiltonian U (conjugateHamiltonian V P) := by
  simp [conjugateHamiltonian, Matrix.conjTranspose_mul, mul_assoc]

private theorem conjugate_product (U : Matrix.unitaryGroup (Configuration 3 2) ℂ)
    (P Q : Operator 3 2) :
    conjugateHamiltonian U P * conjugateHamiltonian U Q =
      conjugateHamiltonian U (P * Q) := by
  have hu : U.val.conjTranspose * U.val = 1 := U.property.1
  simp only [conjugateHamiltonian, mul_assoc]
  rw [← mul_assoc U.val.conjTranspose U.val, hu, one_mul]

private theorem onsite_positive (v : Vertex 3) :
    (productOnsite (fun _ => (0 : Fin 2)) v).PosSemidef := by
  rw [productOnsite, Matrix.posSemidef_diagonal_iff]
  intro x
  split_ifs <;> norm_num

private theorem onsite_idempotent (v : Vertex 3) :
    productOnsite (fun _ => (0 : Fin 2)) v * productOnsite (fun _ => 0) v =
      productOnsite (fun _ => 0) v := by
  simp only [productOnsite, Matrix.diagonal_mul_diagonal]
  congr 1
  funext x
  split_ifs <;> simp

private theorem onsite_annihilates (v : Vertex 3) :
    asMap (productOnsite (fun _ => (0 : Fin 2)) v) (productGround (fun _ => 0)) = 0 := by
  ext x
  rw [show asMap (productOnsite (fun _ => (0 : Fin 2)) v)
      (productGround (fun _ => 0)) x =
      (if x v = 0 then (0 : ℂ) else 1) * productGround (fun _ => 0) x from
    congrFun (Matrix.ofLp_toEuclideanCLM _ (productGround (fun _ => 0))) x |>.trans
      (by simp [productOnsite, Matrix.mulVec_diagonal])]
  by_cases hx : x = (fun _ => 0)
  · subst x
    simp
  · simp [productGround, hx]

/-- Genuine positive projectors, bounded termwise, with a common zero-energy vector. -/
theorem threeBoxClusterGroundTerm_properties (v : Vertex 3) :
    (threeBoxClusterGroundTerm v).PosSemidef ∧
      threeBoxClusterGroundTerm v * threeBoxClusterGroundTerm v = threeBoxClusterGroundTerm v ∧
      opNorm (threeBoxClusterGroundTerm v) ≤ 1 ∧
      asMap (threeBoxClusterGroundTerm v) threeBoxClusterState = 0 := by
  refine ⟨(onsite_positive v).mul_mul_conjTranspose_same threeBoxClusterGroundUnitary.val,
    ?_, ?_, ?_⟩
  · rw [threeBoxClusterGroundTerm, conjugate_product, onsite_idempotent]
  · rw [threeBoxClusterGroundTerm, opNorm_conjugateHamiltonian]
    exact productOnsite_norm_le _ v
  · rw [← unitary_prepares, threeBoxClusterGroundTerm, asMap_conjugateHamiltonian,
      LinearIsometryEquiv.symm_apply_apply, onsite_annihilates, map_zero]

/-- The dressed terms commute even where their certified supports overlap. -/
theorem threeBoxClusterGroundTerm_commute (v w : Vertex 3) :
    Commute (threeBoxClusterGroundTerm v) (threeBoxClusterGroundTerm w) := by
  rw [commute_iff_eq, threeBoxClusterGroundTerm, threeBoxClusterGroundTerm,
    conjugate_product, conjugate_product]
  exact congrArg (conjugateHamiltonian threeBoxClusterGroundUnitary)
    (Matrix.commute_diagonal _ _).eq

private theorem term_expand (v : Vertex 3) :
    threeBoxClusterGroundTerm v = conjugateHamiltonian ucz
      (conjugateHamiltonian ugf (conjugateHamiltonian ukh (productOnsite (fun _ => 0) v))) := by
  rw [threeBoxClusterGroundTerm, threeBoxClusterGroundUnitary, conjugate_mul, conjugate_mul]

private theorem ugf_supported : SupportedOn ugf.val (EdgeSites gf) :=
  ⟨(edgeBellGate gf).val, rfl⟩
private theorem ukh_supported : SupportedOn ukh.val (EdgeSites kh) :=
  ⟨(edgeBellGate kh).val, rfl⟩
private theorem ucz_supported : SupportedOn ucz.val (EdgeSites threeBoxClusterCZ.edge) :=
  ⟨threeBoxClusterCZ.unitary.val, rfl⟩

private theorem term_outside (v : Vertex 3)
    (hgf : v ∉ EdgeSites gf) (hkh : v ∉ EdgeSites kh) :
    threeBoxClusterGroundTerm v = productOnsite (fun _ => 0) v := by
  have hcz : v ∉ EdgeSites threeBoxClusterCZ.edge := by
    have hs : EdgeSites threeBoxClusterCZ.edge ⊆ EdgeSites gf ∪ EdgeSites kh := by decide
    intro hv
    exact (Finset.mem_union.mp (hs hv)).elim hgf hkh
  rw [term_expand,
    conjugateHamiltonian_eq_of_disjoint ukh _ (productOnsite_supported _ v)
      ukh_supported (by simpa using hkh),
    conjugateHamiltonian_eq_of_disjoint ugf _ (productOnsite_supported _ v)
      ugf_supported (by simpa using hgf),
    conjugateHamiltonian_eq_of_disjoint ucz _ (productOnsite_supported _ v)
      ucz_supported (by simpa using hcz)]

/-- Actual support propagation through the three gates gives at most three sites.
Spectators have their singleton certificate and are unchanged onsite projectors. -/
theorem threeBoxClusterGroundTerm_supported (v : Vertex 3) :
    SupportedOn (threeBoxClusterGroundTerm v) (threeBoxClusterGroundSupport v) ∧
      (threeBoxClusterGroundSupport v).card ≤ 3 := by
  have hd : Disjoint (EdgeSites gf) (EdgeSites kh) := by decide
  constructor
  · by_cases hgf : v ∈ EdgeSites gf
    · have hp := (productOnsite_supported (fun _ => (0 : Fin 2)) v).mono
        (Finset.singleton_subset_iff.mpr hgf)
      rw [threeBoxClusterGroundSupport, ite_eq_left hgf, term_expand,
        conjugateHamiltonian_eq_of_disjoint ukh _ hp ukh_supported hd]
      have h := SupportedOn.conjugateHamiltonian_union ucz _
        (SupportedOn.conjugateHamiltonian ugf _ ugf_supported hp) ucz_supported
      have hs : EdgeSites gf ∪ EdgeSites threeBoxClusterCZ.edge =
          ({(1, 2), (1, 1), (0, 1)} : Finset (Vertex 3)) := by decide
      simpa only [hs] using h
    · by_cases hkh : v ∈ EdgeSites kh
      · have hp := (productOnsite_supported (fun _ => (0 : Fin 2)) v).mono
          (Finset.singleton_subset_iff.mpr hkh)
        have hb := SupportedOn.conjugateHamiltonian ukh _ ukh_supported hp
        rw [threeBoxClusterGroundSupport, ite_eq_right hgf, ite_eq_left hkh, term_expand,
          conjugateHamiltonian_eq_of_disjoint ugf _ hb ugf_supported hd.symm]
        have h := SupportedOn.conjugateHamiltonian_union ucz _ hb ucz_supported
        have hs : EdgeSites kh ∪ EdgeSites threeBoxClusterCZ.edge =
            ({(1, 1), (0, 1), (0, 0)} : Finset (Vertex 3)) := by decide
        simpa only [hs] using h
      · rw [threeBoxClusterGroundSupport, ite_eq_right hgf, ite_eq_right hkh,
          term_outside v hgf hkh]
        exact productOnsite_supported _ v
  · unfold threeBoxClusterGroundSupport
    split_ifs <;> norm_num

/-- The actual nine-term sum equals conjugation of the product Hamiltonian. -/
theorem threeBoxClusterGround_total :
    threeBoxClusterGroundHamiltonian =
      conjugateHamiltonian threeBoxClusterGroundUnitary (productHamiltonian (fun _ => 0)) := by
  simp [threeBoxClusterGroundHamiltonian, threeBoxClusterGroundTerm,
    productHamiltonian, Hamiltonian, conjugateHamiltonian_sum]

/-- The prepared cluster is the unique ground ray, with full-system gap lower bound one. -/
theorem threeBoxClusterGround_ground_gap :
    threeBoxClusterGroundHamiltonian.IsHermitian ∧
      UniqueGround threeBoxClusterGroundHamiltonian threeBoxClusterState 0 ∧
      FullSystemGap threeBoxClusterGroundHamiltonian threeBoxClusterState 0 1 := by
  rw [threeBoxClusterGround_total, ← unitary_prepares]
  exact ⟨conjugateHamiltonian_isHermitian _ _ (productHamiltonian_isGrid (fun _ => 0)).2.2,
    UniqueGround.conjugate _ _ _ _ (productHamiltonian_uniqueGround (fun _ => 0)),
    FullSystemGap.conjugate _ _ _ _ _ (productHamiltonian_gap (fun _ => 0))⟩

-- The connected active term is a genuine positive projector killing the actual state.
example : (threeBoxClusterGroundTerm (1, 1)).PosSemidef ∧
    asMap (threeBoxClusterGroundTerm (1, 1)) threeBoxClusterState = 0 :=
  ⟨(threeBoxClusterGroundTerm_properties _).1, (threeBoxClusterGroundTerm_properties _).2.2.2⟩

-- The spectator at (2,2) stays exactly the original onsite projector.
example : threeBoxClusterGroundTerm (2, 2) = productOnsite (fun _ => 0) (2, 2) :=
  term_outside _ (by decide) (by decide)

-- The active support certificates have three sites, and the spectator certificate one.
example : (threeBoxClusterGroundSupport (1, 1)).card = 3 ∧
    (threeBoxClusterGroundSupport (0, 0)).card = 3 ∧
    threeBoxClusterGroundSupport (2, 2) = {(2, 2)} := by decide

-- Negative I3 coexists with this explicit finite frustration-free gapped parent.
example : tripartiteInformation threeBoxClusterState threeBoxBellF threeBoxBellG threeBoxBellH < 0 ∧
    UniqueGround threeBoxClusterGroundHamiltonian threeBoxClusterState 0 ∧
    FullSystemGap threeBoxClusterGroundHamiltonian threeBoxClusterState 0 1 :=
  ⟨threeBoxCluster_tripartiteInformation_neg, threeBoxClusterGround_ground_gap.2⟩

#check threeBoxClusterGroundTerm_properties
#check threeBoxClusterGroundTerm_supported
#check threeBoxClusterGround_ground_gap
assert_pure_kernel threeBoxClusterGroundUnitary
assert_pure_kernel threeBoxClusterGroundTerm
assert_pure_kernel threeBoxClusterGroundHamiltonian
assert_pure_kernel threeBoxClusterGroundSupport
assert_pure_kernel threeBoxClusterGroundTerm_properties
assert_pure_kernel threeBoxClusterGroundTerm_commute
assert_pure_kernel threeBoxClusterGroundTerm_supported
assert_pure_kernel threeBoxClusterGround_total
assert_pure_kernel threeBoxClusterGround_ground_gap
#print axioms threeBoxClusterGroundTerm_properties
#print axioms threeBoxClusterGroundTerm_supported
#print axioms threeBoxClusterGround_ground_gap
end PhysProof.GridAreaLaw
