import PhysProof.Physics.QFT.Constructive.ThermodynamicLimit

open PhysProof PhysProof.Constructive

namespace S6Repair

/-! ## The REPAIRED structure (field `volume_pos` deleted) -/

structure FiniteVolumeSchwingerFamily' (d : ℕ) where
  /-- The n-point Schwinger function at volume L^d. Only `L ≥ 1` is
      physically meaningful; every consumer guards its hypotheses with
      `0 < L`, so `schwingerAtVolume 0` is never read. -/
  schwingerAtVolume : ℕ → (n : ℕ) → SchwingerFunction n

/-- Concrete witness: the constant family at the trivial (free-of-content)
    Schwinger functions. -/
noncomputable def trivialFamily (d : ℕ) : FiniteVolumeSchwingerFamily' d where
  schwingerAtVolume := fun _ n => trivialSchwingerFunction n

/-- **LOAD-BEARING CHECK: the repaired structure is INHABITED.** -/
theorem repaired_nonempty (d : ℕ) : Nonempty (FiniteVolumeSchwingerFamily' d) :=
  ⟨trivialFamily d⟩

#print axioms repaired_nonempty

/-! ## Satisfiability of the FULL downstream hypothesis set

Nothing below mentions the structure: the hypotheses of every theorem in
`ThermodynamicLimit.lean` only ever mention `family.schwingerAtVolume`, so
exhibiting a raw `S : ℕ → (n : ℕ) → SchwingerFunction n` satisfying them
certifies that the repaired theorems are non-vacuous — not merely that the
carrier type is inhabited. -/

noncomputable def S : ℕ → (n : ℕ) → SchwingerFunction n :=
  fun _ n => trivialSchwingerFunction n

/-- `hdecay` is satisfiable: consecutive differences are identically `0`. -/
theorem S_hdecay :
    ∃ (m C : ℝ), 0 < m ∧ 0 < C ∧
      ∀ (L : ℕ) (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
        0 < L →
        |S L n f - S (L + 1) n f| ≤ C * Real.exp (-m * ↑L) := by
  refine ⟨1, 1, one_pos, one_pos, ?_⟩
  intro L n f _
  have : S L n f - S (L + 1) n f = 0 := by simp [S]
  rw [this, abs_zero, one_mul]
  exact (Real.exp_pos _).le

/-- `huniform` (the uniform-`Cinf` mass-gap + reproduction hypothesis) is
    satisfiable at `Cinf = 1` via `trivialOSTheory`. -/
theorem S_huniform (Δ₀ : ℝ) (hΔ₀ : 0 < Δ₀) :
    ∃ (Cinf : ℝ), 0 < Cinf ∧ ∀ (L : ℕ), 0 < L →
      ∃ (os_L : OSTheory),
        os_L.hasMassGapWithConstant Δ₀ Cinf ∧
        ∀ (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
          os_L.schwingerFn n f = S L n f := by
  refine ⟨1, one_pos, ?_⟩
  intro L _
  exact ⟨trivialOSTheory, trivialOSTheory_hasMassGapWithConstant hΔ₀,
    fun n f => rfl⟩

#print axioms S_hdecay
#print axioms S_huniform

end S6Repair
