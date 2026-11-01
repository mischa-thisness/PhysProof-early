import PhysProof.Foundations.QuantumDarwinism.FiniteQuantumPOVMOrthogonalization

/-!
# Three-fragment SBS approximation under actual local isometries

The input is an actual finite cq ensemble and three actual finite measurements.
The local dilation is fixed for the whole ensemble, including inactive labels.
The reference lives in the enlarged fragment spaces. The product of embedded
marginals is the intermediate state; postselection of a correlated state is
not asserted to make it a product. Natural logarithms and half trace norm are used.
-/
set_option autoImplicit false
noncomputable section
open scoped BigOperators RealInnerProductSpace Matrix ComplexOrder MatrixOrder Kronecker

namespace PhysProof.QuantumDarwinism.SpectrumBroadcastIsometricApproximation
open HermitianMat
open FiniteQuantumPOVMInformation FiniteQuantumPOVMOrthogonalization
open SpectrumBroadcastQuantumApproximation SpectrumBroadcastQuantumCriterion
open SpectrumBroadcastPointerDephasing FiniteQuantumPOVMDecoding
open FiniteQuantumRecordDiscrimination FiniteQuantumPerfectRecords
open FiniteQuantumRecordNondisturbance (cqState)
open SpectrumBroadcastDiagonalCriterion (totalCorrelation FixedPointerSBS3)

variable {d e : Type*} [Fintype d] [DecidableEq d] [Fintype e] [DecidableEq e]

omit [DecidableEq e] in
/-- Multiplication is preserved by conjugation with a rectangular isometry. -/
theorem isometric_conj_mul (V : Matrix e d ℂ) (hV : Vᴴ * V = 1)
    (A B : Matrix d d ℂ) :
    (V * A * Vᴴ) * (V * B * Vᴴ) = V * (A * B) * Vᴴ := by
  calc
    _ = V * A * (Vᴴ * V) * B * Vᴴ := by simp only [Matrix.mul_assoc]
    _ = _ := by rw [hV,Matrix.mul_one]; simp only [Matrix.mul_assoc]

omit [DecidableEq e] in
/-- The actual trace norm is unchanged by a rectangular isometric embedding.
The positive square root is earned by positivity and its square, including zero eigenvalues. -/
theorem traceNorm_isometric_conj (V : Matrix e d ℂ) (hV : Vᴴ * V = 1)
    (A : Matrix d d ℂ) : (V * A * Vᴴ).traceNorm = A.traceNorm := by
  classical
  let R := CFC.sqrt (Aᴴ * A)
  have hR : 0 ≤ R := CFC.sqrt_nonneg _
  have hRR : R * R = Aᴴ * A :=
    CFC.sqrt_mul_sqrt_self _ (Matrix.nonneg_conjTranspose_mul_self A)
  have hP : 0 ≤ V * R * Vᴴ := Matrix.nonneg_iff_posSemidef.mpr
    ((Matrix.nonneg_iff_posSemidef.mp hR).mul_mul_conjTranspose_same V)
  have hadj : (V * A * Vᴴ)ᴴ = V * Aᴴ * Vᴴ := by
    simp only [Matrix.conjTranspose_mul,Matrix.conjTranspose_conjTranspose,Matrix.mul_assoc]
  have hs : (V * R * Vᴴ) * (V * R * Vᴴ) = (V * A * Vᴴ)ᴴ * (V * A * Vᴴ) := by
    rw [hadj,isometric_conj_mul V hV,isometric_conj_mul V hV,hRR]
  have hroot := CFC.sqrt_unique hs hP
  unfold Matrix.traceNorm
  rw [hroot]
  change (V * R * Vᴴ).trace.re = R.trace.re
  rw [Matrix.trace_mul_cycle,hV,Matrix.one_mul]

/-- Actual state trace distance is preserved by the same rectangular isometry. -/
theorem traceDistance_embedState (V : Matrix e d ℂ) (hV : Vᴴ * V = 1)
    (ρ σ : MState d) :
    TrDistance (embedState V hV ρ) (embedState V hV σ) = TrDistance ρ σ := by
  change (1/2 : ℝ) * ((V * ρ.m * Vᴴ) - (V * σ.m * Vᴴ)).traceNorm = _
  rw [← Matrix.sub_mul,← Matrix.mul_sub,traceNorm_isometric_conj V hV]
  rfl

variable {a b a' b' : Type*} [Fintype a] [DecidableEq a] [Fintype b] [DecidableEq b]
  [Fintype a'] [DecidableEq a'] [Fintype b'] [DecidableEq b']

omit [Fintype a] [Fintype b] [DecidableEq a'] [DecidableEq b'] in
/-- Two actual local rectangular isometries give a joint isometry. -/
theorem tensor_isometry (U : Matrix a' a ℂ) (V : Matrix b' b ℂ)
    (hU : Uᴴ * U = 1) (hV : Vᴴ * V = 1) :
    (U ⊗ₖ V)ᴴ * (U ⊗ₖ V) = 1 := by
  rw [Matrix.conjTranspose_kronecker,← Matrix.mul_kronecker_mul,hU,hV,
    Matrix.one_kronecker_one]

omit [Fintype a] [DecidableEq a] [Fintype b] [DecidableEq a'] in
/-- A local observable pulls back through the actual tensor embedding. -/
theorem tensor_observable_right (U : Matrix a' a ℂ) (V : Matrix b' b ℂ)
    (hV : Vᴴ * V = 1) (E : Matrix a' a' ℂ) :
    (U ⊗ₖ V)ᴴ * (E ⊗ₖ (1 : Matrix b' b' ℂ)) * (U ⊗ₖ V) =
      (Uᴴ * E * U) ⊗ₖ (1 : Matrix b b ℂ) := by
  rw [Matrix.conjTranspose_kronecker,← Matrix.mul_kronecker_mul,
    ← Matrix.mul_kronecker_mul,Matrix.mul_one,hV]

omit [Fintype a] [Fintype b] [DecidableEq b] [DecidableEq b'] in
/-- The opposite local observable has the analogous earned pullback. -/
theorem tensor_observable_left (U : Matrix a' a ℂ) (V : Matrix b' b ℂ)
    (hU : Uᴴ * U = 1) (E : Matrix b' b' ℂ) :
    (U ⊗ₖ V)ᴴ * ((1 : Matrix a' a' ℂ) ⊗ₖ E) * (U ⊗ₖ V) =
      (1 : Matrix a a ℂ) ⊗ₖ (Vᴴ * E * V) := by
  rw [Matrix.conjTranspose_kronecker,← Matrix.mul_kronecker_mul,
    ← Matrix.mul_kronecker_mul,Matrix.mul_one,hU]

omit [DecidableEq d] [DecidableEq e] in
/-- Rectangular conjugation and test observables satisfy the actual trace pairing. -/
theorem trace_conj_pairing (V : Matrix e d ℂ) (M : Matrix d d ℂ) (E : Matrix e e ℂ) :
    ((V * M * Vᴴ) * E).trace = (M * (Vᴴ * E * V)).trace := by
  calc
    _ = (V * (M * (Vᴴ * E))).trace := by simp only [Matrix.mul_assoc]
    _ = ((M * (Vᴴ * E)) * V).trace := Matrix.trace_mul_comm _ _
    _ = _ := by simp only [Matrix.mul_assoc]

omit [Fintype a'] [DecidableEq a] [DecidableEq a'] [DecidableEq b'] in
/-- Tensor embedding preserves the first marginal by the opposite isometry law. -/
theorem matrix_traceRight_tensor [Finite a'] (U : Matrix a' a ℂ) (V : Matrix b' b ℂ)
    (hV : Vᴴ * V = 1) (M : Matrix (a × b) (a × b) ℂ) :
    ((U ⊗ₖ V) * M * (U ⊗ₖ V)ᴴ).traceRight = U * M.traceRight * Uᴴ := by
  classical
  letI := Fintype.ofFinite a'
  apply Matrix.ext_iff_trace_mul_right.mpr
  intro E
  rw [← Matrix.trace_mul_kron_one_right,trace_conj_pairing,
    tensor_observable_right U V hV,Matrix.trace_mul_kron_one_right,
    trace_conj_pairing]

omit [Fintype b'] [DecidableEq b] [DecidableEq a'] [DecidableEq b'] in
/-- Tensor embedding preserves the second marginal by the opposite isometry law. -/
theorem matrix_traceLeft_tensor [Finite b'] (U : Matrix a' a ℂ) (V : Matrix b' b ℂ)
    (hU : Uᴴ * U = 1) (M : Matrix (a × b) (a × b) ℂ) :
    ((U ⊗ₖ V) * M * (U ⊗ₖ V)ᴴ).traceLeft = V * M.traceLeft * Vᴴ := by
  classical
  letI := Fintype.ofFinite b'
  apply Matrix.ext_iff_trace_mul_right.mpr
  intro E
  rw [← Matrix.trace_mul_one_kron_right,trace_conj_pairing,
    tensor_observable_left U V hU,Matrix.trace_mul_one_kron_right,
    trace_conj_pairing]

/-- Exact first density-matrix marginal under actual local isometries. -/
theorem embedState_tensor_traceRight (U : Matrix a' a ℂ) (V : Matrix b' b ℂ)
    (hU : Uᴴ * U = 1) (hV : Vᴴ * V = 1) (ρ : MState (a × b)) :
    (embedState (U ⊗ₖ V) (tensor_isometry U V hU hV) ρ).traceRight =
      embedState U hU ρ.traceRight := by
  apply MState.ext_m
  exact matrix_traceRight_tensor U V hV ρ.m

/-- Exact second density-matrix marginal under actual local isometries. -/
theorem embedState_tensor_traceLeft (U : Matrix a' a ℂ) (V : Matrix b' b ℂ)
    (hU : Uᴴ * U = 1) (hV : Vᴴ * V = 1) (ρ : MState (a × b)) :
    (embedState (U ⊗ₖ V) (tensor_isometry U V hU hV) ρ).traceLeft =
      embedState V hV ρ.traceLeft := by
  apply MState.ext_m
  exact matrix_traceLeft_tensor U V hU ρ.m

/-- Products are sent to products by the actual local embedding. -/
theorem embedState_tensor_prod (U : Matrix a' a ℂ) (V : Matrix b' b ℂ)
    (hU : Uᴴ * U = 1) (hV : Vᴴ * V = 1) (ρ : MState a) (σ : MState b) :
    embedState (U ⊗ₖ V) (tensor_isometry U V hU hV) (ρ.prod σ) =
      (embedState U hU ρ).prod (embedState V hV σ) := by
  apply MState.ext_m
  change (U ⊗ₖ V) * (ρ.m ⊗ₖ σ.m) * (U ⊗ₖ V)ᴴ =
    (U * ρ.m * Uᴴ) ⊗ₖ (V * σ.m * Vᴴ)
  rw [Matrix.conjTranspose_kronecker,← Matrix.mul_kronecker_mul,
    ← Matrix.mul_kronecker_mul]


variable {ι : Type*} [Fintype ι] [DecidableEq ι]

/-- A common rectangular embedding acts on the actual entire cq matrix. -/
theorem embedState_cq (V : Matrix e d ℂ) (hV : Vᴴ * V = 1)
    (p : ProbDistribution ι) (ρ : ι → MState d) :
    embedState ((1 : Matrix ι ι ℂ) ⊗ₖ V)
      (tensor_isometry 1 V (by simp) hV) (cqState p ρ) =
      cqState p (fun i => embedState V hV (ρ i)) := by
  apply MState.ext_m
  change ((1 : Matrix ι ι ℂ) ⊗ₖ V) *
    (∑ i, (p i : ℝ) • ((MState.ofClassical (ProbDistribution.constant i)).prod (ρ i)).M).mat *
    ((1 : Matrix ι ι ℂ) ⊗ₖ V)ᴴ =
    (∑ i, (p i : ℝ) • ((MState.ofClassical (ProbDistribution.constant i)).prod
      (embedState V hV (ρ i))).M).mat
  simp only [HermitianMat.mat_finset_sum,HermitianMat.mat_smul,
    Matrix.mul_sum,Matrix.sum_mul,Matrix.mul_smul,Matrix.smul_mul]
  apply Finset.sum_congr rfl
  intro i _
  apply congrArg (fun A : Matrix (ι × e) (ι × e) ℂ => (p i : ℝ) • A)
  change ((1 : Matrix ι ι ℂ) ⊗ₖ V) *
    ((MState.ofClassical (ProbDistribution.constant i)).m ⊗ₖ (ρ i).m) *
    ((1 : Matrix ι ι ℂ) ⊗ₖ V)ᴴ =
    (MState.ofClassical (ProbDistribution.constant i)).m ⊗ₖ (V * (ρ i).m * Vᴴ)
  rw [Matrix.conjTranspose_kronecker,Matrix.conjTranspose_one,
    ← Matrix.mul_kronecker_mul,← Matrix.mul_kronecker_mul,
    Matrix.one_mul,Matrix.mul_one]

variable {c c' : Type*} [Fintype c] [DecidableEq c] [Fintype c'] [DecidableEq c']

/-- The same three local isometries act on every joint conditional block. -/
def localEmbedding (U : Matrix a' a ℂ) (V : Matrix b' b ℂ) (W : Matrix c' c ℂ)
    (hU : Uᴴ * U = 1) (hV : Vᴴ * V = 1) (hW : Wᴴ * W = 1)
    (ρ : MState (a × b × c)) : MState (a' × b' × c') :=
  embedState (U ⊗ₖ (V ⊗ₖ W))
    (tensor_isometry U (V ⊗ₖ W) hU (tensor_isometry V W hV hW)) ρ

/-- All three actual marginals are transported by their respective local isometry. -/
theorem localEmbedding_marginals (U : Matrix a' a ℂ) (V : Matrix b' b ℂ)
    (W : Matrix c' c ℂ) (hU : Uᴴ * U = 1) (hV : Vᴴ * V = 1) (hW : Wᴴ * W = 1)
    (ρ : MState (a × b × c)) :
    (localEmbedding U V W hU hV hW ρ).traceRight = embedState U hU ρ.traceRight ∧
    (localEmbedding U V W hU hV hW ρ).traceLeft.traceRight =
      embedState V hV ρ.traceLeft.traceRight ∧
    (localEmbedding U V W hU hV hW ρ).traceLeft.traceLeft =
      embedState W hW ρ.traceLeft.traceLeft := by
  unfold localEmbedding
  rw [embedState_tensor_traceRight U (V ⊗ₖ W) hU (tensor_isometry V W hV hW),
    embedState_tensor_traceLeft U (V ⊗ₖ W) hU (tensor_isometry V W hV hW),
    embedState_tensor_traceRight V W hV hW,embedState_tensor_traceLeft V W hV hW]
  exact ⟨rfl,rfl,rfl⟩

/-- Full conditional correlation, not just pairwise marginals, survives local isometries. -/
theorem localEmbedding_correlation (U : Matrix a' a ℂ) (V : Matrix b' b ℂ)
    (W : Matrix c' c ℂ) (hU : Uᴴ * U = 1) (hV : Vᴴ * V = 1) (hW : Wᴴ * W = 1)
    (ρ : MState (a × b × c)) :
    totalCorrelation (localEmbedding U V W hU hV hW ρ) = totalCorrelation ρ := by
  obtain ⟨h1,h2,h3⟩ := localEmbedding_marginals U V W hU hV hW ρ
  unfold totalCorrelation
  rw [h1,h2,h3]
  simp only [localEmbedding,embedState_entropy]

/-- The product of embedded marginals is the embedding of the original product reference. -/
theorem localEmbedding_product (U : Matrix a' a ℂ) (V : Matrix b' b ℂ)
    (W : Matrix c' c ℂ) (hU : Uᴴ * U = 1) (hV : Vᴴ * V = 1) (hW : Wᴴ * W = 1)
    (ρ : MState (a × b × c)) :
    localEmbedding U V W hU hV hW (quantumProduct ρ) =
      quantumProduct (localEmbedding U V W hU hV hW ρ) := by
  obtain ⟨h1,h2,h3⟩ := localEmbedding_marginals U V W hU hV hW ρ
  unfold quantumProduct
  rw [h1,h2,h3]
  unfold localEmbedding
  rw [embedState_tensor_prod U (V ⊗ₖ W) hU (tensor_isometry V W hV hW),
    embedState_tensor_prod V W hV hW]

omit [DecidableEq ι] in
/-- Averaging preserves the earned full conditional-correlation identity. -/
theorem localEmbedding_conditionalCorrelation (U : Matrix a' a ℂ) (V : Matrix b' b ℂ)
    (W : Matrix c' c ℂ) (hU : Uᴴ * U = 1) (hV : Vᴴ * V = 1) (hW : Wᴴ * W = 1)
    (p : ProbDistribution ι) (ρ : ι → MState (a × b × c)) :
    quantumConditionalCorrelation p (fun i => localEmbedding U V W hU hV hW (ρ i)) =
      quantumConditionalCorrelation p ρ := by
  simp only [quantumConditionalCorrelation,localEmbedding_correlation]

assert_pure_kernel embedState_cq
assert_pure_kernel localEmbedding
assert_pure_kernel localEmbedding_marginals
assert_pure_kernel localEmbedding_correlation
assert_pure_kernel localEmbedding_product
assert_pure_kernel localEmbedding_conditionalCorrelation
#print axioms localEmbedding_correlation


omit [DecidableEq a] [DecidableEq b] in
/-- The tensor of two actual Hermitian projections is again idempotent. -/
theorem tensor_projection (P : HermitianMat a ℂ) (Q : HermitianMat b ℂ)
    (hP : P.mat * P.mat = P.mat) (hQ : Q.mat * Q.mat = Q.mat) :
    (HermitianMat.kronecker P Q).mat * (HermitianMat.kronecker P Q).mat =
      (HermitianMat.kronecker P Q).mat := by
  change (P.mat ⊗ₖ Q.mat) * (P.mat ⊗ₖ Q.mat) = P.mat ⊗ₖ Q.mat
  rw [← Matrix.mul_kronecker_mul,hP,hQ]

/-- Genuine normalized branches multiply on product inputs, including zero weights. -/
theorem tensor_projected_branch (ρ σ : MState a) (ρ' σ' : MState b)
    (P : HermitianMat a ℂ) (Q : HermitianMat b ℂ) (q r : ℝ)
    (h : q • σ.m = P.mat * ρ.m * P.mat)
    (h' : r • σ'.m = Q.mat * ρ'.m * Q.mat) :
    (q*r) • (σ.prod σ').m =
      (HermitianMat.kronecker P Q).mat * (ρ.prod ρ').m *
        (HermitianMat.kronecker P Q).mat := by
  change (q*r) • (σ.m ⊗ₖ σ'.m) =
    (P.mat ⊗ₖ Q.mat) * (ρ.m ⊗ₖ ρ'.m) * (P.mat ⊗ₖ Q.mat)
  rw [← Matrix.mul_kronecker_mul,← Matrix.mul_kronecker_mul,
    ← h,← h',Matrix.smul_kronecker,Matrix.kronecker_smul,smul_smul]

/-- The failure probability of the product projection obeys the scalar union bound. -/
theorem triple_failure_le (a b c : Prob) :
    1-(a : ℝ)*((b : ℝ)*(c : ℝ)) ≤ (1-(a : ℝ))+(1-(b : ℝ))+(1-(c : ℝ)) := by
  have hbc : (b : ℝ)*(c : ℝ) ≤ 1 := mul_le_one₀ b.2.2 c.2.1 c.2.2
  have h1 := mul_nonneg (sub_nonneg.mpr b.2.2) (sub_nonneg.mpr c.2.2)
  have h2 := mul_nonneg (sub_nonneg.mpr a.2.2) (sub_nonneg.mpr hbc)
  nlinarith

/-- A single product projection gives the square root of the sum of three local errors.
The input here is explicitly a product; no factorization of a correlated postselection is used. -/
theorem pointerProduct_gentle (ρ : MState (ι × a)) (σ : MState (ι × b))
    (τ : MState (ι × c)) (i : ι) :
    TrDistance (ρ.prod (σ.prod τ))
      ((pointerRecord ρ i).prod ((pointerRecord σ i).prod (pointerRecord τ i))) ≤
      Real.sqrt ((1-(pointerPrior ρ i : ℝ))+(1-(pointerPrior σ i : ℝ))+
        (1-(pointerPrior τ i : ℝ))) := by
  let P : HermitianMat ((ι × a) × (ι × b) × (ι × c)) ℂ :=
    HermitianMat.kronecker (pointerProjection i)
      (HermitianMat.kronecker (pointerProjection i) (pointerProjection i))
  let q := (pointerPrior ρ i : ℝ)*((pointerPrior σ i : ℝ)*(pointerPrior τ i : ℝ))
  have hP : P.mat * P.mat = P.mat :=
    tensor_projection _ _ (pointer_projective i).isIdempotentElem
      (tensor_projection _ _ (pointer_projective i).isIdempotentElem
        (pointer_projective i).isIdempotentElem)
  have hbranch : q • ((pointerRecord ρ i).prod
      ((pointerRecord σ i).prod (pointerRecord τ i))).m =
      P.mat * (ρ.prod (σ.prod τ)).m * P.mat :=
    tensor_projected_branch _ _ _ _ _ _ _ _ (pointerRecord_weighted ρ i)
      (tensor_projected_branch _ _ _ _ _ _ _ _ (pointerRecord_weighted σ i)
        (pointerRecord_weighted τ i))
  have hq : 0 ≤ q := mul_nonneg Prob.zero_le_coe
    (mul_nonneg Prob.zero_le_coe Prob.zero_le_coe)
  have hg : TrDistance (ρ.prod (σ.prod τ))
      ((pointerRecord ρ i).prod ((pointerRecord σ i).prod (pointerRecord τ i))) ≤
      Real.sqrt (1-q) := by
    by_cases hz : q = 0
    · simpa only [hz,sub_zero,Real.sqrt_one] using
        traceDistance_le_one (ρ.prod (σ.prod τ))
          ((pointerRecord ρ i).prod ((pointerRecord σ i).prod (pointerRecord τ i)))
    · exact traceDistance_projected_le _ _ P hP q (lt_of_le_of_ne hq (Ne.symm hz)) hbranch
  exact hg.trans (Real.sqrt_le_sqrt (triple_failure_le _ _ _))

/-- Weighted product error is bounded in one square-root step; the common prior is retained. -/
theorem pointerProduct_weighted_distance (p : ProbDistribution ι)
    (ρ : ι → MState (ι × a)) (σ : ι → MState (ι × b)) (τ : ι → MState (ι × c)) :
    (∑ i, (p i : ℝ) * TrDistance ((ρ i).prod ((σ i).prod (τ i)))
      ((pointerRecord (ρ i) i).prod ((pointerRecord (σ i) i).prod (pointerRecord (τ i) i)))) ≤
      Real.sqrt (∑ i, (p i : ℝ) * ((1-(pointerPrior (ρ i) i : ℝ))+
        (1-(pointerPrior (σ i) i : ℝ))+(1-(pointerPrior (τ i) i : ℝ)))) := by
  refine (Finset.sum_le_sum (fun i _ => mul_le_mul_of_nonneg_left
    (pointerProduct_gentle (ρ i) (σ i) (τ i) i) (p i).2.1)).trans ?_
  let e := fun i => (1-(pointerPrior (ρ i) i : ℝ))+
    (1-(pointerPrior (σ i) i : ℝ))+(1-(pointerPrior (τ i) i : ℝ))
  have he (i) : 0 ≤ e i := add_nonneg
    (add_nonneg (sub_nonneg.mpr (pointerPrior (ρ i) i).2.2)
      (sub_nonneg.mpr (pointerPrior (σ i) i).2.2))
    (sub_nonneg.mpr (pointerPrior (τ i) i).2.2)
  have h := Real.sum_sqrt_mul_sqrt_le Finset.univ
    (f := fun i => (p i : ℝ)) (g := fun i => (p i : ℝ)*e i)
    (fun _ => Prob.zero_le_coe) (fun i => mul_nonneg Prob.zero_le_coe (he i))
  have hs (i) : Real.sqrt (p i : ℝ)*Real.sqrt ((p i : ℝ)*e i) =
      (p i : ℝ)*Real.sqrt (e i) := by
    rw [Real.sqrt_mul Prob.zero_le_coe,← mul_assoc,Real.mul_self_sqrt Prob.zero_le_coe]
  simpa only [hs,p.normalized,Real.sqrt_one,one_mul] using h

assert_pure_kernel tensor_projection
assert_pure_kernel tensor_projected_branch
assert_pure_kernel triple_failure_le
assert_pure_kernel pointerProduct_gentle
assert_pure_kernel pointerProduct_weighted_distance
#print axioms pointerProduct_gentle


omit [Fintype ι] [Fintype a] [Fintype b] [Fintype c] in
/-- Structural equality instances are named to keep large product elaboration bounded. -/
local instance threeSpaceDecidableEq :
    DecidableEq ((ι × (a × ι)) × (ι × (b × ι)) × (ι × (c × ι))) := inferInstance

omit [Fintype ι] [Fintype a] [Fintype b] [Fintype c] in
local instance cqThreeSpaceDecidableEq :
    DecidableEq (ι × ((ι × (a × ι)) × (ι × (b × ι)) × (ι × (c × ι)))) := inferInstance

/-- One fixed tensor-product dilation, independent of the conditional label. -/
def threeDilation (ΓA : POVM ι a) (ΓB : POVM ι b) (ΓC : POVM ι c) :
    Matrix ((ι × (a × ι)) × (ι × (b × ι)) × (ι × (c × ι))) (a × b × c) ℂ :=
  povmDilation ΓA ⊗ₖ (povmDilation ΓB ⊗ₖ povmDilation ΓC)

theorem threeDilation_isometry (ΓA : POVM ι a) (ΓB : POVM ι b) (ΓC : POVM ι c) :
    (threeDilation ΓA ΓB ΓC)ᴴ * threeDilation ΓA ΓB ΓC = 1 :=
  tensor_isometry _ _ (povmDilation_isometry ΓA)
    (tensor_isometry _ _ (povmDilation_isometry ΓB) (povmDilation_isometry ΓC))

/-- The same local isometries act on the original, possibly correlated, conditional state. -/
def threeEmbedding (ΓA : POVM ι a) (ΓB : POVM ι b) (ΓC : POVM ι c)
    (ρ : MState (a × b × c)) :=
  embedState (threeDilation ΓA ΓB ΓC) (threeDilation_isometry ΓA ΓB ΓC) ρ

/-- The cq input is transported by the actual identity on its pointer and the common dilation. -/
theorem threeEmbedding_cq (p : ProbDistribution ι) (ρ : ι → MState (a × b × c))
    (ΓA : POVM ι a) (ΓB : POVM ι b) (ΓC : POVM ι c) :
    embedState ((1 : Matrix ι ι ℂ) ⊗ₖ threeDilation ΓA ΓB ΓC)
      (tensor_isometry 1 _ (by simp) (threeDilation_isometry ΓA ΓB ΓC)) (cqState p ρ) =
      cqState p (fun i => threeEmbedding ΓA ΓB ΓC (ρ i)) :=
  embedState_cq (threeDilation ΓA ΓB ΓC) (threeDilation_isometry ΓA ΓB ΓC) p ρ

/-- Full conditional correlation is unchanged by these concrete shared local dilations. -/
theorem threeEmbedding_correlation (p : ProbDistribution ι) (ρ : ι → MState (a × b × c))
    (ΓA : POVM ι a) (ΓB : POVM ι b) (ΓC : POVM ι c) :
    quantumConditionalCorrelation p (fun i => threeEmbedding ΓA ΓB ΓC (ρ i)) =
      quantumConditionalCorrelation p ρ :=
  localEmbedding_conditionalCorrelation _ _ _
    (povmDilation_isometry ΓA) (povmDilation_isometry ΓB) (povmDilation_isometry ΓC) p ρ

/-- A concrete product of supported normalized records in the three enlarged spaces. -/
def threeReference (p : ProbDistribution ι) (ρ : ι → MState (a × b × c))
    (ΓA : POVM ι a) (ΓB : POVM ι b) (ΓC : POVM ι c) :=
  cqState p (fun i =>
    (orthogonalRecord ΓA (fun j => (ρ j).traceRight) i).prod
      ((orthogonalRecord ΓB (fun j => (ρ j).traceLeft.traceRight) i).prod
        (orthogonalRecord ΓC (fun j => (ρ j).traceLeft.traceLeft) i)))

/-- The actual reference has normalized factors and mutually orthogonal local supports. -/
theorem threeReference_sbs (p : ProbDistribution ι) (ρ : ι → MState (a × b × c))
    (ΓA : POVM ι a) (ΓB : POVM ι b) (ΓC : POVM ι c) :
    FixedPointerSBS3 p (threeReference p ρ ΓA ΓB ΓC) := by
  refine ⟨orthogonalRecord ΓA (fun j => (ρ j).traceRight),
    orthogonalRecord ΓB (fun j => (ρ j).traceLeft.traceRight),
    orthogonalRecord ΓC (fun j => (ρ j).traceLeft.traceLeft),?_,?_⟩
  · intro i j _ _ hij
    exact ⟨orthogonalRecord_supports _ _ i j hij,
      orthogonalRecord_supports _ _ i j hij,orthogonalRecord_supports _ _ i j hij⟩
  · exact (quantum_cq_product_blocks_iff p _ _ _ _).mpr (fun _ _ => rfl)

/-- The second leg compares the product of embedded marginals to the supported product reference. -/
theorem threeReference_product_distance (p : ProbDistribution ι)
    (ρ : ι → MState (a × b × c))
    (ΓA : POVM ι a) (ΓB : POVM ι b) (ΓC : POVM ι c) :
    TrDistance (quantumProductReference p (fun i => threeEmbedding ΓA ΓB ΓC (ρ i)))
      (threeReference p ρ ΓA ΓB ΓC) ≤
      Real.sqrt ((1-weightedSuccess p (fun i => (ρ i).traceRight) ΓA)+
        (1-weightedSuccess p (fun i => (ρ i).traceLeft.traceRight) ΓB)+
        (1-weightedSuccess p (fun i => (ρ i).traceLeft.traceLeft) ΓC)) := by
  have h := pointerProduct_weighted_distance p
    (fun i => povmEmbedded ΓA (ρ i).traceRight)
    (fun i => povmEmbedded ΓB (ρ i).traceLeft.traceRight)
    (fun i => povmEmbedded ΓC (ρ i).traceLeft.traceLeft)
  simp only [embedded_prior,mul_add,Finset.sum_add_distrib,← weightedError_eq_sum] at h
  have hc := (traceDistance_cq_le p
    (fun i => (povmEmbedded ΓA (ρ i).traceRight).prod
      ((povmEmbedded ΓB (ρ i).traceLeft.traceRight).prod
        (povmEmbedded ΓC (ρ i).traceLeft.traceLeft)))
    (fun i => (pointerRecord (povmEmbedded ΓA (ρ i).traceRight) i).prod
      ((pointerRecord (povmEmbedded ΓB (ρ i).traceLeft.traceRight) i).prod
        (pointerRecord (povmEmbedded ΓC (ρ i).traceLeft.traceLeft) i)))).trans h
  have hp (i : ι) : quantumProduct (threeEmbedding ΓA ΓB ΓC (ρ i)) =
      (povmEmbedded ΓA (ρ i).traceRight).prod
        ((povmEmbedded ΓB (ρ i).traceLeft.traceRight).prod
          (povmEmbedded ΓC (ρ i).traceLeft.traceLeft)) := by
    obtain ⟨h1,h2,h3⟩ := localEmbedding_marginals
      (povmDilation ΓA) (povmDilation ΓB) (povmDilation ΓC)
      (povmDilation_isometry ΓA) (povmDilation_isometry ΓB) (povmDilation_isometry ΓC) (ρ i)
    change quantumProduct (localEmbedding (povmDilation ΓA) (povmDilation ΓB)
      (povmDilation ΓC) (povmDilation_isometry ΓA) (povmDilation_isometry ΓB)
      (povmDilation_isometry ΓC) (ρ i)) = _
    unfold quantumProduct
    rw [h1,h2,h3]
    rfl
  simpa only [quantumProductReference,hp,threeReference,orthogonalRecord] using hc

/-- Genuine full-state approximation, with correlation and measurement errors kept separate. -/
theorem threeReference_distance (p : ProbDistribution ι)
    (ρ : ι → MState (a × b × c))
    (ΓA : POVM ι a) (ΓB : POVM ι b) (ΓC : POVM ι c) :
    TrDistance (cqState p (fun i => threeEmbedding ΓA ΓB ΓC (ρ i)))
      (threeReference p ρ ΓA ΓB ΓC) ≤
      Real.sqrt (quantumConditionalCorrelation p ρ) +
      Real.sqrt ((1-weightedSuccess p (fun i => (ρ i).traceRight) ΓA)+
        (1-weightedSuccess p (fun i => (ρ i).traceLeft.traceRight) ΓB)+
        (1-weightedSuccess p (fun i => (ρ i).traceLeft.traceLeft) ΓC)) := by
  have h := traceDistance_quantumProductReference_le p
    (fun i => threeEmbedding ΓA ΓB ΓC (ρ i))
  rw [threeEmbedding_correlation] at h
  exact (state_traceDistance_triangle _
    (quantumProductReference p (fun i => threeEmbedding ΓA ΓB ΓC (ρ i))) _).trans
      (add_le_add h (threeReference_product_distance p ρ ΓA ΓB ΓC))

variable {X Y Z : Type*} [Fintype X] [DecidableEq X]
  [Fintype Y] [DecidableEq Y] [Fintype Z] [DecidableEq Z]

/-- Sum of the three actual finite-measurement information deficits, with natural logarithms. -/
def measurementDeficit (p : ProbDistribution ι) (ρ : ι → MState (a × b × c))
    (ΛA : POVM X a) (ΛB : POVM Y b) (ΛC : POVM Z c) : ℝ :=
  (Hₛ p-measuredInformation p (fun i => (ρ i).traceRight) ΛA)+
  (Hₛ p-measuredInformation p (fun i => (ρ i).traceLeft.traceRight) ΛB)+
  (Hₛ p-measuredInformation p (fun i => (ρ i).traceLeft.traceLeft) ΛC)

/-- Actual MAP-decoded measurements yield SBS after one shared isometry on each fragment.
This is an enlarged-space theorem. It does not assert orthogonal records
in the original dimensions. -/
theorem isometricSBS_approximation (p : ProbDistribution ι) (ρ : ι → MState (a × b × c))
    (ΛA : POVM X a) (ΛB : POVM Y b) (ΛC : POVM Z c) :
    let ΓA := mapLabelPOVM p (fun i => (ρ i).traceRight) ΛA
    let ΓB := mapLabelPOVM p (fun i => (ρ i).traceLeft.traceRight) ΛB
    let ΓC := mapLabelPOVM p (fun i => (ρ i).traceLeft.traceLeft) ΛC
    FixedPointerSBS3 p (threeReference p ρ ΓA ΓB ΓC) ∧
      TrDistance
        (embedState ((1 : Matrix ι ι ℂ) ⊗ₖ threeDilation ΓA ΓB ΓC)
          (tensor_isometry 1 _ (by simp) (threeDilation_isometry ΓA ΓB ΓC)) (cqState p ρ))
        (threeReference p ρ ΓA ΓB ΓC) ≤
        Real.sqrt (quantumConditionalCorrelation p ρ)+
        Real.sqrt (measurementDeficit p ρ ΛA ΛB ΛC) := by
  dsimp only
  refine ⟨threeReference_sbs _ _ _ _ _,?_⟩
  rw [threeEmbedding_cq]
  apply (threeReference_distance p ρ _ _ _).trans
  apply add_le_add (le_refl _)
  apply Real.sqrt_le_sqrt
  exact add_le_add (add_le_add (mapPOVM_error_le_deficit p _ ΛA)
    (mapPOVM_error_le_deficit p _ ΛB)) (mapPOVM_error_le_deficit p _ ΛC)

assert_pure_kernel threeSpaceDecidableEq
assert_pure_kernel cqThreeSpaceDecidableEq
assert_pure_kernel threeDilation
assert_pure_kernel threeDilation_isometry
assert_pure_kernel threeEmbedding
assert_pure_kernel threeEmbedding_cq
assert_pure_kernel threeEmbedding_correlation
assert_pure_kernel threeReference
assert_pure_kernel threeReference_sbs
assert_pure_kernel threeReference_product_distance
assert_pure_kernel threeReference_distance
assert_pure_kernel measurementDeficit
assert_pure_kernel isometricSBS_approximation
#print axioms isometricSBS_approximation


/-- The actual embedded conditional ensemble selected by the three MAP readouts. -/
def decodedEnsemble (p : ProbDistribution ι) (ρ : ι → MState (a × b × c))
    (ΛA : POVM X a) (ΛB : POVM Y b) (ΛC : POVM Z c) (i : ι) :=
  threeEmbedding (mapLabelPOVM p (fun i => (ρ i).traceRight) ΛA)
    (mapLabelPOVM p (fun i => (ρ i).traceLeft.traceRight) ΛB)
    (mapLabelPOVM p (fun i => (ρ i).traceLeft.traceLeft) ΛC) (ρ i)

/-- The actual enlarged SBS reference chosen by these same MAP readouts. -/
def decodedReference (p : ProbDistribution ι) (ρ : ι → MState (a × b × c))
    (ΛA : POVM X a) (ΛB : POVM Y b) (ΛC : POVM Z c) :=
  threeReference p ρ (mapLabelPOVM p (fun i => (ρ i).traceRight) ΛA)
    (mapLabelPOVM p (fun i => (ρ i).traceLeft.traceRight) ΛB)
    (mapLabelPOVM p (fun i => (ρ i).traceLeft.traceLeft) ΛC)

/-- Cq form of the full isometric theorem, using the earned full-matrix transport. -/
theorem decoded_approximation (p : ProbDistribution ι) (ρ : ι → MState (a × b × c))
    (ΛA : POVM X a) (ΛB : POVM Y b) (ΛC : POVM Z c) :
    FixedPointerSBS3 p (decodedReference p ρ ΛA ΛB ΛC) ∧
    TrDistance (cqState p (decodedEnsemble p ρ ΛA ΛB ΛC))
      (decodedReference p ρ ΛA ΛB ΛC) ≤
      Real.sqrt (quantumConditionalCorrelation p ρ)+
        Real.sqrt (measurementDeficit p ρ ΛA ΛB ΛC) := by
  have h := isometricSBS_approximation p ρ ΛA ΛB ΛC
  dsimp only at h
  rw [threeEmbedding_cq] at h
  exact h

/-- Vanishing full correlation and actual measured deficits force exact enlarged SBS. -/
theorem decoded_zero_cost (p : ProbDistribution ι) (ρ : ι → MState (a × b × c))
    (ΛA : POVM X a) (ΛB : POVM Y b) (ΛC : POVM Z c)
    (hC : quantumConditionalCorrelation p ρ = 0) (hD : measurementDeficit p ρ ΛA ΛB ΛC = 0) :
    cqState p (decodedEnsemble p ρ ΛA ΛB ΛC) = decodedReference p ρ ΛA ΛB ΛC := by
  apply (traceDistance_eq_zero_iff _ _).mp
  apply le_antisymm
  · have h := (decoded_approximation p ρ ΛA ΛB ΛC).2
    simpa only [hC,hD,Real.sqrt_zero,zero_add] using h
  · exact mul_nonneg (by norm_num : (0 : ℝ) ≤ 1/2) (Matrix.traceNorm_nonneg _)

omit [DecidableEq ι] [DecidableEq a] [DecidableEq b] [DecidableEq c] in
/-- The enlarged fragment dimensions are explicit; there is no same-dimension claim. -/
theorem threeSpace_dimension :
    Fintype.card ((ι × (a × ι)) × (ι × (b × ι)) × (ι × (c × ι))) =
      Fintype.card ι ^ 6 * Fintype.card a * Fintype.card b * Fintype.card c := by
  simp only [Fintype.card_prod]
  ring

open SpectrumBroadcastDiagonalCriterion (fairWeights)
open FiniteQuantumHolevoSaturation

/-- Three noisy binary records, conditionally independent with coincident full supports. -/
def noisyTriple (t : Prob) (i : Fin 2) :=
  (noisyBinary t i).prod ((noisyBinary t i).prod (noisyBinary t i))

theorem noisyTriple_correlation (t : Prob) :
    quantumConditionalCorrelation fairWeights (noisyTriple t) = 0 := by
  simp [quantumConditionalCorrelation,noisyTriple,totalCorrelation_product]

theorem noisyTriple_deficit (t : Prob) :
    measurementDeficit fairWeights (noisyTriple t)
      coordinatePOVM coordinatePOVM coordinatePOVM =
      3*Real.binEntropy (t : ℝ) := by
  simp only [measurementDeficit,noisyTriple,MState.traceRight_prod_eq,
    MState.traceLeft_prod_eq,noisyBinary_deficit]
  ring

/-- The constructed SBS approaches noisy products despite their original full supports. -/
theorem noisyTriple_control (t : Prob) (ht : 0 < (t : ℝ)) (ht1 : (t : ℝ) < 1) :
    (∀ i, (noisyBinary t i).M.supportProj = 1) ∧
    0 < measurementDeficit fairWeights (noisyTriple t)
      coordinatePOVM coordinatePOVM coordinatePOVM ∧
    FixedPointerSBS3 fairWeights
      (decodedReference fairWeights (noisyTriple t) coordinatePOVM coordinatePOVM coordinatePOVM) ∧
    TrDistance (cqState fairWeights
        (decodedEnsemble fairWeights (noisyTriple t) coordinatePOVM coordinatePOVM coordinatePOVM))
      (decodedReference fairWeights (noisyTriple t) coordinatePOVM coordinatePOVM coordinatePOVM) ≤
      Real.sqrt (3*Real.binEntropy (t : ℝ)) := by
  have h := decoded_approximation fairWeights (noisyTriple t)
    coordinatePOVM coordinatePOVM coordinatePOVM
  rw [noisyTriple_correlation,noisyTriple_deficit,Real.sqrt_zero,zero_add] at h
  refine ⟨noisyBinary_support t ht ht1,?_,h⟩
  rw [noisyTriple_deficit]
  exact mul_pos (by norm_num) (Real.binEntropy_pos ht ht1)

/-- The complete actual enlarged-state distance tends to zero along the noisy family. -/
theorem noisyTriple_distance_tendsto :
    Filter.Tendsto (fun t : Prob =>
      TrDistance (cqState fairWeights
        (decodedEnsemble fairWeights (noisyTriple t) coordinatePOVM coordinatePOVM coordinatePOVM))
        (decodedReference fairWeights (noisyTriple t) coordinatePOVM coordinatePOVM coordinatePOVM))
      (nhds 0) (nhds 0) := by
  have hc : Continuous (fun t : Prob => Real.sqrt (3*Real.binEntropy (t : ℝ))) :=
    Real.continuous_sqrt.comp (continuous_const.mul
      (Real.binEntropy_continuous.comp continuous_subtype_val))
  have hz : Filter.Tendsto (fun t : Prob => Real.sqrt (3*Real.binEntropy (t : ℝ)))
      (nhds 0) (nhds 0) := by
    simpa only [Prob.coe_zero,Real.binEntropy_zero,mul_zero,Real.sqrt_zero]
      using hc.tendsto (0 : Prob)
  apply squeeze_zero (fun _ => mul_nonneg (by norm_num : (0 : ℝ) ≤ 1/2)
    (Matrix.traceNorm_nonneg _)) _ hz
  intro t
  have h := (decoded_approximation fairWeights (noisyTriple t)
    coordinatePOVM coordinatePOVM coordinatePOVM).2
  simpa only [noisyTriple_correlation,noisyTriple_deficit,Real.sqrt_zero,zero_add] using! h

open SpectrumBroadcastIndependenceBoundary in
/-- The parity control uses its actual finite perfect readout, not only an information premise. -/
theorem parity_measurement_deficit :
    measurementDeficit fairWeights conditionalState recordPOVM recordPOVM recordPOVM = 0 := by
  have hr : readoutState fairWeights localRecord recordPOVM =
      cqState fairWeights coordinateRecord := by
    unfold readoutState
    simp_rw [local_readout]
    rfl
  have hm : measuredInformation fairWeights localRecord recordPOVM = Hₛ fairWeights := by
    rw [measuredInformation,hr]
    exact (cq_mutualInfo_eq_pointerEntropy_iff _ _).mpr
      (fun i j hij _ _ => coordinateRecord_orthogonal i j hij)
  simp only [measurementDeficit,(conditional_singles _).1,(conditional_singles _).2.1,
    (conditional_singles _).2.2,hm,sub_self,zero_add]

open SpectrumBroadcastIndependenceBoundary in
/-- Perfect actual local readout does not remove full parity correlation after local isometries. -/
theorem parity_isometric_control :
    measurementDeficit fairWeights conditionalState recordPOVM recordPOVM recordPOVM = 0 ∧
    quantumConditionalCorrelation fairWeights conditionalState = (1/2 : ℝ)*Real.log 2 ∧
    0 < TrDistance (cqState fairWeights
      (decodedEnsemble fairWeights conditionalState recordPOVM recordPOVM recordPOVM))
      (decodedReference fairWeights conditionalState recordPOVM recordPOVM recordPOVM) := by
  refine ⟨parity_measurement_deficit,parity_saturation_without_sbs.2.1,?_⟩
  have hn : ¬ FixedPointerSBS3 fairWeights (cqState fairWeights
      (decodedEnsemble fairWeights conditionalState recordPOVM recordPOVM recordPOVM)) := by
    intro h
    have hz := ((quantum_sbs_iff _ _).mp h).2
    change quantumConditionalCorrelation fairWeights
      (fun i => threeEmbedding _ _ _ (conditionalState i)) = 0 at hz
    rw [threeEmbedding_correlation] at hz
    exact (ne_of_gt parity_saturation_without_sbs.2.2.1) hz
  apply lt_of_le_of_ne (mul_nonneg (by norm_num : (0 : ℝ) ≤ 1/2) (Matrix.traceNorm_nonneg _))
  intro hz
  have he := (traceDistance_eq_zero_iff _ _).mp hz.symm
  apply hn
  rw [he]
  exact (decoded_approximation fairWeights conditionalState recordPOVM recordPOVM recordPOVM).1

/-- Entanglement and overlapping supports in an inactive block are unrestricted. -/
theorem inactive_isometric_control :
    0 < totalCorrelation (inactiveQuantumBlocks 1) ∧
    (inactiveQuantumBlocks 0).traceRight.m*(inactiveQuantumBlocks 1).traceRight.m ≠ 0 ∧
    cqState (ProbDistribution.constant (0 : Fin 2))
      (decodedEnsemble (ProbDistribution.constant 0) inactiveQuantumBlocks
        coordinatePOVM coordinatePOVM coordinatePOVM) =
      decodedReference (ProbDistribution.constant 0) inactiveQuantumBlocks
        coordinatePOVM coordinatePOVM coordinatePOVM := by
  refine ⟨inactive_entanglement_saturation_control.2.2.1,
    inactive_entanglement_saturation_control.2.2.2,?_⟩
  apply decoded_zero_cost
  · exact inactive_entanglement_saturation_control.2.1
  · simp only [measurementDeficit,Hₛ_constant_eq_zero,deterministic_prior_control,sub_self,zero_add]

/-- Three active, genuinely mixed records attain exact enlarged SBS with actual measurements. -/
theorem mixed_isometric_control :
    (∀ i, (blockRecord i).m*(blockRecord i).m ≠ (blockRecord i).m) ∧
    ∃ Λ : POVM (Fin 3) (Fin 3 × Fin 2),
      cqState (ProbDistribution.uniform : ProbDistribution (Fin 3))
        (decodedEnsemble ProbDistribution.uniform mixedTriple Λ Λ Λ) =
        decodedReference ProbDistribution.uniform mixedTriple Λ Λ Λ := by
  obtain ⟨Λ,hΛ⟩ := three_mixed_measurement_control.1
  refine ⟨blockRecord_mixed,Λ,?_⟩
  apply decoded_zero_cost
  · exact three_mixed_saturation_control.2.2.2
  · simp only [measurementDeficit,mixedTriple,MState.traceRight_prod_eq,MState.traceLeft_prod_eq,hΛ,
      Hₛ_uniform,Finset.card_univ,Fintype.card_fin,Nat.cast_ofNat,sub_self,zero_add]

assert_pure_kernel decodedEnsemble
assert_pure_kernel decodedReference
assert_pure_kernel decoded_approximation
assert_pure_kernel decoded_zero_cost
assert_pure_kernel threeSpace_dimension
assert_pure_kernel noisyTriple
assert_pure_kernel noisyTriple_correlation
assert_pure_kernel noisyTriple_deficit
assert_pure_kernel noisyTriple_control
assert_pure_kernel noisyTriple_distance_tendsto
assert_pure_kernel parity_measurement_deficit
assert_pure_kernel parity_isometric_control
assert_pure_kernel inactive_isometric_control
assert_pure_kernel mixed_isometric_control
#print axioms noisyTriple_distance_tendsto
#print axioms parity_isometric_control
#print axioms inactive_isometric_control
#print axioms mixed_isometric_control
#check original_dimension_boundary
assert_pure_kernel FiniteQuantumPOVMOrthogonalization.original_dimension_boundary


/-- A concrete two-to-three dimensional isometry with an unused output coordinate. -/
def rectangularLift : Matrix (Fin 3) (Fin 2) ℂ :=
  fun i j => if i.val = j.val then 1 else 0

theorem rectangularLift_isometry : rectangularLiftᴴ * rectangularLift = 1 := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    norm_num [rectangularLift,Matrix.mul_apply,Fin.sum_univ_succ,Matrix.conjTranspose_apply]

/-- Rank-deficient inputs and an unused ambient coordinate need neither a unitary nor full rank. -/
theorem rectangular_control :
    (coordinateRecord (0 : Fin 2)).m.det = 0 ∧
    (embedState rectangularLift rectangularLift_isometry (coordinateRecord 0)).m 2 2 = 0 ∧
    (embedState rectangularLift rectangularLift_isometry (coordinateRecord 1)).m 2 2 = 0 ∧
    Sᵥₙ (embedState rectangularLift rectangularLift_isometry (coordinateRecord 0)) = 0 ∧
    TrDistance (embedState rectangularLift rectangularLift_isometry (coordinateRecord 0))
      (embedState rectangularLift rectangularLift_isometry (coordinateRecord 1)) = 1 := by
  refine ⟨?_,?_,?_,?_,?_⟩
  · norm_num [Matrix.det_fin_two,coordinateRecord_apply]
  · simp [embedState_matrix,rectangularLift,Matrix.mul_apply,Fin.sum_univ_two]
  · simp [embedState_matrix,rectangularLift,Matrix.mul_apply,Fin.sum_univ_two]
  · rw [embedState_entropy,coordinateRecord,Sᵥₙ_ofClassical,Hₛ_constant_eq_zero]
  · rw [traceDistance_embedState,← perfect_readout_iff,binaryPerfect_iff_mul_zero]
    exact coordinateRecord_orthogonal 0 1 (by decide)

/-- A zero product Born weight still yields a normalized product reference at distance one. -/
theorem zero_product_projection_control (κ : MState d) :
    let θ := (coordinateRecord (1 : Fin 2)).prod κ
    pointerPrior θ 0 = 0 ∧
    TrDistance (θ.prod (θ.prod θ))
      ((pointerRecord θ 0).prod ((pointerRecord θ 0).prod (pointerRecord θ 0))) = 1 := by
  dsimp only
  obtain ⟨hz,hr,_⟩ := FiniteQuantumPOVMOrthogonalization.zeroBorn_control κ
  refine ⟨hz,?_⟩
  rw [hr,← perfect_readout_iff,binaryPerfect_iff_mul_zero]
  have hprod : ((coordinateRecord (1 : Fin 2)).prod κ).m *
      ((coordinateRecord (0 : Fin 2)).prod κ).m = 0 := by
    change ((coordinateRecord (1 : Fin 2)).m ⊗ₖ κ.m) *
      ((coordinateRecord (0 : Fin 2)).m ⊗ₖ κ.m) = 0
    rw [← Matrix.mul_kronecker_mul,coordinateRecord_orthogonal 1 0 (by decide)]
    simp
  change (((coordinateRecord (1 : Fin 2)).prod κ).m ⊗ₖ _)*
    (((coordinateRecord (0 : Fin 2)).prod κ).m ⊗ₖ _) = 0
  rw [← Matrix.mul_kronecker_mul,hprod,Matrix.zero_kronecker]

assert_pure_kernel rectangularLift
assert_pure_kernel rectangularLift_isometry
assert_pure_kernel rectangular_control
assert_pure_kernel zero_product_projection_control
#print axioms rectangular_control
#print axioms zero_product_projection_control

#check traceDistance_embedState
assert_pure_kernel tensor_isometry
assert_pure_kernel tensor_observable_right
assert_pure_kernel tensor_observable_left
assert_pure_kernel trace_conj_pairing
assert_pure_kernel matrix_traceRight_tensor
assert_pure_kernel matrix_traceLeft_tensor
assert_pure_kernel embedState_tensor_traceRight
assert_pure_kernel embedState_tensor_traceLeft
assert_pure_kernel embedState_tensor_prod
assert_pure_kernel isometric_conj_mul
assert_pure_kernel traceNorm_isometric_conj
assert_pure_kernel traceDistance_embedState
#print axioms traceDistance_embedState

end PhysProof.QuantumDarwinism.SpectrumBroadcastIsometricApproximation
