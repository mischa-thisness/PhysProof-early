import PhysProof.Validation.ParticlePhysics.BellTest

/-! Scoping file (2026-10-04), lens physics_bridge, candidate C8.
Paper S1: "If the history of the entire universe were computable, and there is no
evidence against this possibility, then its simplest explanation would be the
shortest program that computes it."

The tree already holds evidence against ONE reading of that premise. If the program
computes each wing's outcome from a shared seed (drawn from any prior) and that
wing's OWN setting only, it is a `LocalHiddenVariableModel`, and its CHSH value is
below the lower edge of the in-tree loophole-free Bell Measurement. Computability
plays no role: the statement holds for arbitrary outcome functions.
Bridge-by-reuse; the new content is the constructor and the reading.
Not a tracked module. -/

set_option autoImplicit false
namespace PhysProof.SchmidhuberScope.PhysicsBridge

open PhysProof MeasureTheory

/-- A "local program" picture of a Bell experiment: a seed type `Seed` (the part of
    the universe's initial condition the two wings share), an arbitrary probability
    measure on it (discrete σ-algebra, so every function is measurable), and two
    outcome programs, each reading its OWN setting and the seed. -/
noncomputable def localProgramModel (Seed : Type) (μ : @Measure Seed ⊤)
    (hμ : @IsProbabilityMeasure Seed ⊤ μ) (progA progB : ℕ → Seed → Bool) :
    LocalHiddenVariableModel where
  Lam := Seed
  inst_meas := ⊤
  mu := μ
  prob := hμ
  A := fun a l => if progA a l then 1 else -1
  B := fun b l => if progB b l then 1 else -1
  A_measurable := fun _ => @measurable_from_top Seed ℝ _ _
  B_measurable := fun _ => @measurable_from_top Seed ℝ _ _
  A_bound := fun a l => by split_ifs <;> simp
  B_bound := fun b l => by split_ifs <;> simp

/-- **A setting-local program for the two wings is excluded by the in-tree Bell
    Measurement.** For every seed space, every prior on seeds and every pair of
    outcome programs, the CHSH combination is strictly below the lower edge
    `2.42 − 0.20` of Hensen et al., Nature 526, 682 (2015) (in-tree `hensen2015`,
    `Validation/ParticlePhysics/BellTest.lean:231`). -/
theorem local_program_history_below_hensen (Seed : Type) (μ : @Measure Seed ⊤)
    (hμ : @IsProbabilityMeasure Seed ⊤ μ) (progA progB : ℕ → Seed → Bool) :
    let M := localProgramModel Seed μ hμ progA progB
    (M.correlation 0 0 + M.correlation 0 1 + M.correlation 1 0 - M.correlation 1 1)
      < ((hensen2015.value : ℝ) - hensen2015.uncertainty) :=
  hensen2015_chsh_long_chain _

/-- Non-vacuity: the one-seed universe with constant programs is an instance. -/
noncomputable example : LocalHiddenVariableModel :=
  localProgramModel Unit (@Measure.dirac Unit ⊤ ()) (by infer_instance)
    (fun _ _ => true) (fun _ _ => true)

/-- What the theorem does NOT exclude, as a type: a program whose wing-A outcome may
    read BOTH settings. Such a "nonlocal program" reproduces any ±1 correlation
    table, including one with CHSH value 4, so no Bell bound applies to it. -/
theorem nonlocal_program_reaches_four :
    ∃ out : ℕ → ℕ → Bool × Bool,
      let E : ℕ → ℕ → ℝ := fun a b =>
        (if (out a b).1 then (1 : ℝ) else -1) * (if (out a b).2 then (1 : ℝ) else -1)
      E 0 0 + E 0 1 + E 1 0 - E 1 1 = 4 := by
  refine ⟨fun a b => (true, !(a == 1 && b == 1)), ?_⟩
  simp
  norm_num

#print axioms local_program_history_below_hensen
#print axioms nonlocal_program_reaches_four

end PhysProof.SchmidhuberScope.PhysicsBridge
