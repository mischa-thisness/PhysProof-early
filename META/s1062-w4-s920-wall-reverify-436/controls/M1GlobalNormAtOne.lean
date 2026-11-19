import PhysProof.Targets.GridGapOnlyAreaObstruction

/-!
# Control M1 (must FAIL): the global-norm refutation needs `2 ≤ q`

`AreaLawControls.not_globalNormAreaLaw` refutes the locality-free mutant of `UniformAreaLaw`
at `q = 2`. This mutant claims the same refutation at `q = 1` with the same proof script.
The claim is false: at `q = 1` every grid state space is one-dimensional, every entropy is
zero, and the mutant statement holds (proved in the twin `M1GlobalNormAtOneTwin.lean`). The
script must fail exactly where it needs `2 ≤ 1` for the in-tree obstruction.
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

example : ¬ GlobalNormAt 1 := by
  intro h
  obtain ⟨C, -, hC⟩ := h 1 1 one_pos one_pos
  exact not_uniform_unitGap_linear_entropy_bound 1 (by norm_num)
    ⟨C, fun L hL H Ω hH hn hg hgap A => hC L hL H Ω 0 hH hn hg hgap A⟩
