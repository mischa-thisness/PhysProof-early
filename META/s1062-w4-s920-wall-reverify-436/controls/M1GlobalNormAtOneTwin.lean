import PhysProof.Targets.GridGapOnlyAreaObstruction

/-!
# Control M1 twin (must PASS)

The same script refutes the locality-free mutant at `q = 2`; and at `q = 1` the mutant
statement is true (every entropy vanishes), so the M1 failure is the false claim, not a
missing lemma.
-/

open PhysProof PhysProof.GridAreaLaw PhysProof.GridQuantumState

/-- The locality-free mutant of `UniformAreaLaw` at one local dimension `q`. -/
def GlobalNormAt (q : ℕ) : Prop :=
  ∀ J Δ : ℝ, 0 < J → 0 < Δ →
    ∃ C : ℝ, 0 < C ∧ ∀ L : ℕ, 2 ≤ L →
      ∀ (H : Operator L q) (Ω : State L q) (E₀ : ℝ),
        H.IsHermitian → opNorm H ≤ J →
        UniqueGround H Ω E₀ →
        FullSystemGap H Ω E₀ Δ →
        ∀ A : Finset (Vertex L), vonNeumannEntropy Ω A ≤ C * boundary A

example : ¬ GlobalNormAt 2 := by
  intro h
  obtain ⟨C, -, hC⟩ := h 1 1 one_pos one_pos
  exact not_uniform_unitGap_linear_entropy_bound 2 (by norm_num)
    ⟨C, fun L hL H Ω hH hn hg hgap A => hC L hL H Ω 0 hH hn hg hgap A⟩

example : GlobalNormAt 1 := by
  intro J Δ _ _
  refine ⟨1, one_pos, fun L _ H Ω E₀ _ _ hg _ A => ?_⟩
  have hS := vonNeumannEntropy_le_volume Ω hg.1 A
  rw [Nat.cast_one, Real.log_one, mul_zero] at hS
  have hb : 0 ≤ boundary A := Targets.HolographicEntropyCone.cut_nonneg _ _
  linarith
