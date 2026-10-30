/- @dashboard
id: casimir_energy_bridge
label: Populated nonlinear motion and barrier control
domain: validation
phase: 10
difficulty: hard
blocks:
blockedBy: torsional_energy
desc: Instantiates a moving nonlinear solution and checks strict energy barriers.
relevance: The constructed motion differs from the tangent oscillator at its initial state.
ref: Decca et al. (2003), geometry and equation 2
url: https://arxiv.org/html/quant-ph/0306136v2
-/

/- PLAIN
The example starts with both displacement and velocity nonzero. Its force
curves, so the tangent spring gives the wrong acceleration. Actual nonlinear
motion exists, conserves energy, and cannot cross the stated barriers during
its interval of existence. The numbers are synthetic units, not measurements.
confidence: 90
breaks: Local conservative model only; no global lifetime, period, fit or empirical error bar.
-/

import PhysProof.Physics.CondensedMatter.TorsionalEnergy

/-! # Synthetic inhabitation, with old observations preserved
The ideal force law used in this control is polynomial. Positive-gap inverse
powers are admitted by the general regularity theorem, but neither a material
Casimir force law nor pressure-conversion/sign conventions are derived here.
The source's small-angle, small-amplitude, high-Q and calibration limits remain.
-/

set_option autoImplicit false
noncomputable section
namespace PhysProof.CasimirEnergyBridge
open Set TorsionalResonance TorsionalFiniteMotion TorsionalEnergy

/-- A curved force, centered at positive equilibrium separation one. -/
def syntheticForce : ℝ → ℝ := quadraticForce 0 1 2 1

lemma synthetic_regular : ContDiffOn ℝ 1 syntheticForce (Ioi 0) :=
  ((quadratic_regularity 0 1 2 1).of_le (by norm_num)).contDiffOn

lemma synthetic_torque (x : ℝ) : torque 4 1 1 syntheticForce x = -3*x-x^2 := by
  unfold torque syntheticForce quadraticForce
  ring

/-- The potential is computed from its integral definition. -/
theorem synthetic_potential (x : ℝ) :
    potential 4 1 1 syntheticForce x = 3*x^2/2+x^3/3 := by
  have hp (s : ℝ) : HasDerivAt (fun y : ℝ => -3*y^2/2-y^3/3)
      (torque 4 1 1 syntheticForce s) s := by
    convert ((((hasDerivAt_id s).pow 2).const_mul (-3)).div_const 2).sub
      (((hasDerivAt_id s).pow 3).div_const 3) using 1 <;> try rfl
    rw [synthetic_torque]
    simp only [id_eq]
    ring
  have hc : Continuous (torque 4 1 1 syntheticForce) := by
    unfold torque syntheticForce quadraticForce
    fun_prop
  rw [potential, intervalIntegral.integral_eq_sub_of_hasDerivAt
    (fun s _ => hp s) (hc.intervalIntegrable 0 x)]
  norm_num
  ring

/-- The energy lies strictly below both unequal nonlinear barriers. -/
theorem populated_barriers :
    energy 1 4 1 1 syntheticForce (1/10) (1/10) = 61/3000 ∧
    potential 4 1 1 syntheticForce (-1/5) = 43/750 ∧
    potential 4 1 1 syntheticForce (1/5) = 47/750 ∧
    (61/3000 : ℝ) < min (43/750) (47/750) := by
  norm_num [energy, synthetic_potential]

/-- A constructed, genuinely moving nonlinear trajectory inhabits the energy
and barrier theorems. Its lifetime is a nonempty local interval only. -/
theorem nonlinear_confined_solution :
    ∃ ε > 0, ∃ q v : ℝ → ℝ, q 0 = 1/10 ∧ v 0 = 1/10 ∧
      ∀ t ∈ Ioo (-ε) ε,
        q t ∈ GapDomain 1 1 ∧ Dynamics 1 4 1 1 syntheticForce q v t ∧
        energy 1 4 1 1 syntheticForce (q t) (v t) = 61/3000 ∧ |q t| < 1/5 := by
  obtain ⟨ε,hε,q,v,hq,hv,hd⟩ := exists_local_trajectory 1 4 1 1 (1/10) (1/10)
    syntheticForce synthetic_regular (by norm_num)
  have h0 : (0 : ℝ) ∈ Ioo (-ε) ε := by constructor <;> linarith
  have he := energy_conserved 1 4 1 1 (-ε) ε syntheticForce q v
    (by norm_num) (by norm_num) synthetic_regular.continuousOn h0 hd
  have hb := barrier_confinement 1 4 1 1 (-ε) ε (1/5) syntheticForce q v
    (by norm_num) (by norm_num) synthetic_regular.continuousOn h0 hd
    (by norm_num [hq])
    (by norm_num [hq,hv,energy,synthetic_potential])
    (by norm_num [hq,hv,energy,synthetic_potential])
  refine ⟨ε,hε,q,v,hq,hv,fun t ht => ⟨(hd t ht).1,(hd t ht).2,?_,hb t ht⟩⟩
  exact (he t ht).trans (by norm_num [hq,hv,energy,synthetic_potential])

/-- Same initial position, different acceleration: the tangent law is not exact. -/
theorem tangent_model_fails (q v : ℝ → ℝ) (hq : q 0 = 1 / 10)
    (hd : Dynamics 1 4 1 1 syntheticForce q v 0) :
    ¬ OscillatorAt 1 3 q v 0 := by
  intro hlin
  have he := hd.2.unique hlin.2
  norm_num [synthetic_torque,hq] at he

/-- Kinematics alone does not imply conservation; this prescribed motion gains energy. -/
theorem kinematics_not_conservation :
    HasDerivAt (fun t : ℝ => t) 1 (1/10) ∧
    energy 1 4 1 1 syntheticForce (1/10) 1 - energy 1 4 1 1 syntheticForce 0 1 =
      23/1500 := by
  exact ⟨hasDerivAt_id _, by norm_num [energy,synthetic_potential]⟩

/-- The conservative torsional energy integral matches the derived cubic
potential and initial energy certificate. -/
theorem casimir_energy_conservation_matches_derived (x : ℝ) :
    potential 4 1 1 syntheticForce x = 3 * x ^ 2 / 2 + x ^ 3 / 3 ∧
    energy 1 4 1 1 syntheticForce (1/10) (1/10) = 61 / 3000 :=
  ⟨synthetic_potential x, populated_barriers.1⟩

/-- The nonlinear torsional trajectory derived from Picard-Lindelöf and barrier
confinement stays strictly within the certified excursion bound while conserving energy. -/
theorem casimir_harmonic_confinement_matches_derived :
    ∃ ε > 0, ∃ q v : ℝ → ℝ, q 0 = 1/10 ∧ v 0 = 1/10 ∧
      ∀ t ∈ Ioo (-ε) ε,
        q t ∈ GapDomain 1 1 ∧ Dynamics 1 4 1 1 syntheticForce q v t ∧
        energy 1 4 1 1 syntheticForce (q t) (v t) <
          min (potential 4 1 1 syntheticForce (-1/5)) (potential 4 1 1 syntheticForce (1/5)) ∧
        |q t| < 1/5 := by
  obtain ⟨ε, hε, q, v, hq, hv, hd⟩ := nonlinear_confined_solution
  refine ⟨ε, hε, q, v, hq, hv, fun t ht => ⟨(hd t ht).1, (hd t ht).2.1, ?_, (hd t ht).2.2.2⟩⟩
  rw [(hd t ht).2.2.1, populated_barriers.2.1, populated_barriers.2.2.1]
  exact populated_barriers.2.2.2

/-- The cubic anharmonicity of `syntheticForce` produces an exact barrier
asymmetry and positive safety margins `37/1000` and `127/3000` above the initial
trajectory energy `61/3000`. -/
theorem cas_eng_w6_barrier_asymmetry_matches_derived :
    potential 4 1 1 syntheticForce (1/5) -
      potential 4 1 1 syntheticForce (-1/5) = 2 / 375 ∧
    potential 4 1 1 syntheticForce (-1/5) -
      energy 1 4 1 1 syntheticForce (1/10) (1/10) = 37 / 1000 ∧
    potential 4 1 1 syntheticForce (1/5) -
      energy 1 4 1 1 syntheticForce (1/10) (1/10) = 127 / 3000 ∧
    energy 1 4 1 1 syntheticForce (1/10) (1/10) ∈
      Set.Icc (0 : ℝ) (potential 4 1 1 syntheticForce (-1/5)) := by
  norm_num [energy, synthetic_potential, Set.mem_Icc]

/-- At initial displacement `q 0 = 1/10`, any solution of the nonlinear inertial
dynamics `Dynamics 1 4 1 1 syntheticForce q v 0` has exact acceleration
`deriv v 0 = -31/100`, differing from the tangent harmonic acceleration
`-stiffness 4 1 1 * q 0 = -3/10` by `-1/100` and refuting `OscillatorAt 1 3 q v 0`. -/
theorem cas_eng_w6_initial_acceleration_defect_matches_derived
    (q v : ℝ → ℝ) (hq : q 0 = 1 / 10)
    (hd : Dynamics 1 4 1 1 syntheticForce q v 0) :
    deriv v 0 = -31 / 100 ∧
    deriv v 0 - (-stiffness 4 1 1 * q 0) = -1 / 100 ∧
    ¬ OscillatorAt 1 3 q v 0 := by
  have hinert := dynamics_inertial 1 4 1 1 syntheticForce q v 0 (by norm_num) hd
  rw [one_mul, synthetic_torque, hq] at hinert
  have hdv : deriv v 0 = -31 / 100 := by linarith
  refine ⟨hdv, ?_, tangent_model_fails q v hq hd⟩
  rw [hdv, hq]
  norm_num [stiffness]

/-- The cubic potential of `syntheticForce` decomposes into its odd cubic barrier
asymmetry `2 x³ / 3` and its even average matching the tangent harmonic potential
`stiffness 4 1 1 * x² / 2`, while its derivative at `x = 1/10` recovers minus the
nonlinear torque. -/
theorem cas_eng_w1_torque_potential_antiderivative_matches_derived (x : ℝ) :
    potential 4 1 1 syntheticForce x - potential 4 1 1 syntheticForce (-x) = 2 * x ^ 3 / 3 ∧
    (potential 4 1 1 syntheticForce x + potential 4 1 1 syntheticForce (-x)) / 2 =
      stiffness 4 1 1 * x ^ 2 / 2 ∧
    torque 4 1 1 syntheticForce x + torque 4 1 1 syntheticForce (-x) = -2 * x ^ 2 ∧
    HasDerivAt (potential 4 1 1 syntheticForce) (-torque 4 1 1 syntheticForce (1 / 10)) (1 / 10) := by
  refine ⟨?_, ?_, ?_,
    potential_derivative 4 1 1 (1 / 10) syntheticForce synthetic_regular.continuousOn
      (by norm_num) (by norm_num [GapDomain])⟩
  · rw [synthetic_potential x, synthetic_potential (-x)]; ring
  · rw [synthetic_potential x, synthetic_potential (-x)]; norm_num [stiffness]; ring
  · rw [synthetic_torque x, synthetic_torque (-x)]; ring

/-- The initial trajectory energy `61/3000` decomposes additively into pure
potential energy `46/3000` at `(1/10, 0)` and pure kinetic energy `1/200` at
`(0, 1/10)`, contrasting with the non-conservative prescribed-motion gain `23/1500`
while any true solution of `Dynamics 1 4 1 1 syntheticForce q v t` in `GapDomain 1 1`
has zero instantaneous energy derivative. -/
theorem cas_eng_w1_kinematic_power_defect_matches_derived :
    energy 1 4 1 1 syntheticForce (1 / 10) 0 = 46 / 3000 ∧
    energy 1 4 1 1 syntheticForce 0 (1 / 10) = 1 / 200 ∧
    energy 1 4 1 1 syntheticForce (1 / 10) (1 / 10) =
      energy 1 4 1 1 syntheticForce 0 (1 / 10) +
        energy 1 4 1 1 syntheticForce (1 / 10) 0 ∧
    energy 1 4 1 1 syntheticForce (1 / 10) 1 -
      energy 1 4 1 1 syntheticForce 0 1 = 23 / 1500 ∧
    ∀ (q v : ℝ → ℝ) (t : ℝ), q t ∈ GapDomain 1 1 →
      Dynamics 1 4 1 1 syntheticForce q v t →
      HasDerivAt (fun s => energy 1 4 1 1 syntheticForce (q s) (v s)) 0 t := by
  refine ⟨by norm_num [energy, synthetic_potential],
    by norm_num [energy, synthetic_potential],
    by norm_num [energy, synthetic_potential],
    kinematics_not_conservation.2,
    fun q v t hg hd => energy_derivative 1 4 1 1 syntheticForce q v t
      (by norm_num) (by norm_num) synthetic_regular.continuousOn hg hd⟩

/-- The mechanical energy `energy 1 4 1 1 syntheticForce q v` decomposes into the
tangent harmonic energy `v² / 2 + 3 q² / 2` plus the cubic anharmonicity `q³ / 3`;
at any equilibrium crossing `(q = 0)` on the `E = 61/3000` energy surface, `v² = 61/1500`
lies in `[4/100, 41/1000]`, while the initial potential `23/1500` lies in `[15/1000, 16/1000]`. -/
theorem cas_eng_s991_energy_decomposition_and_velocity_bound_matches_derived :
    (∀ q v : ℝ,
      energy 1 4 1 1 syntheticForce q v - (v ^ 2 / 2 + 3 * q ^ 2 / 2) = q ^ 3 / 3) ∧
    (∀ v : ℝ,
      energy 1 4 1 1 syntheticForce 0 v = 61 / 3000 →
      v ^ 2 = 61 / 1500 ∧ v ^ 2 ∈ Set.Icc (4 / 100 : ℝ) (41 / 1000)) ∧
    potential 4 1 1 syntheticForce (1 / 10) = 23 / 1500 ∧
    potential 4 1 1 syntheticForce (1 / 10) ∈ Set.Icc (15 / 1000 : ℝ) (16 / 1000) := by
  refine ⟨?_, ?_, by norm_num [synthetic_potential],
    by norm_num [synthetic_potential, Set.mem_Icc]⟩
  · intro q v
    rw [energy, synthetic_potential]
    ring
  · intro v hv
    rw [energy, synthetic_potential] at hv
    have hv2 : v ^ 2 = 61 / 1500 := by linarith
    refine ⟨hv2, ?_⟩
    rw [hv2]
    norm_num [Set.mem_Icc]

/-- Eliminating the cubic anharmonic term between `3 · potential` and `x · torque`
recovers the exact harmonic energy identity `3 V(x) + x τ(x) = 3 x² / 2`, while at
the barrier endpoints `x = ±1/5` the restoring torques are `-16/25` and `14/25` and
the right-to-left barrier ratio `47/43` lies in `[1, 11/10]`. -/
theorem cas_eng_s991_turning_point_torque_and_barrier_ratio_matches_derived (x : ℝ) :
    3 * potential 4 1 1 syntheticForce x +
      x * torque 4 1 1 syntheticForce x = 3 * x ^ 2 / 2 ∧
    torque 4 1 1 syntheticForce (1 / 5) = -16 / 25 ∧
    torque 4 1 1 syntheticForce (-1 / 5) = 14 / 25 ∧
    potential 4 1 1 syntheticForce (1 / 5) /
      potential 4 1 1 syntheticForce (-1 / 5) = 47 / 43 ∧
    potential 4 1 1 syntheticForce (1 / 5) /
      potential 4 1 1 syntheticForce (-1 / 5) ∈ Set.Icc (1 : ℝ) (11 / 10) := by
  refine ⟨?_, by norm_num [synthetic_torque], by norm_num [synthetic_torque],
    by norm_num [synthetic_potential], by norm_num [synthetic_potential, Set.mem_Icc]⟩
  rw [synthetic_potential x, synthetic_torque x]
  ring

/-- Reversing the initial displacement sign `(q, v) ↦ (-q, v)` splits the mechanical energy
into its odd cubic difference `2 q³ / 3` and its even harmonic average `v² / 2 + 3 q² / 2`;
at `(-1/10, 1/10)`, the mechanical energy is `59/3000 ∈ [19/1000, 20/1000]`. -/
theorem cas_eng_s995_opposite_initial_state_energy_split_matches_derived :
    (∀ q v : ℝ,
      energy 1 4 1 1 syntheticForce q v - energy 1 4 1 1 syntheticForce (-q) v =
        2 * q ^ 3 / 3 ∧
      (energy 1 4 1 1 syntheticForce q v + energy 1 4 1 1 syntheticForce (-q) v) / 2 =
        v ^ 2 / 2 + 3 * q ^ 2 / 2) ∧
    energy 1 4 1 1 syntheticForce (-1 / 10) (1 / 10) = 59 / 3000 ∧
    energy 1 4 1 1 syntheticForce (1 / 10) (1 / 10) -
      energy 1 4 1 1 syntheticForce (-1 / 10) (1 / 10) = 1 / 1500 ∧
    energy 1 4 1 1 syntheticForce (-1 / 10) (1 / 10) ∈
      Set.Icc (19 / 1000 : ℝ) (20 / 1000) := by
  refine ⟨?_, by norm_num [energy, synthetic_potential],
    by norm_num [energy, synthetic_potential],
    by norm_num [energy, synthetic_potential, Set.mem_Icc]⟩
  intro q v
  rw [energy, energy, synthetic_potential q, synthetic_potential (-q)]
  exact ⟨by ring, by ring⟩

/-- Eliminating both quadratic and cubic powers between `6 · potential` and `(2 x + 3) · torque`
yields the exact linear identity `6 V(x) + (2 x + 3) τ(x) = -9 x`, while the mean barrier
height `(V(-1/5) + V(1/5)) / 2 = 3/50` exceeds the initial trajectory energy `61/3000` with
energy-to-mean-barrier ratio `61/180 ∈ [1/3, 7/20]`. -/
theorem cas_eng_s995_barrier_torque_work_identity_matches_derived (x : ℝ) :
    6 * potential 4 1 1 syntheticForce x +
      (2 * x + 3) * torque 4 1 1 syntheticForce x = -9 * x ∧
    (potential 4 1 1 syntheticForce (-1 / 5) +
      potential 4 1 1 syntheticForce (1 / 5)) / 2 = 3 / 50 ∧
    energy 1 4 1 1 syntheticForce (1 / 10) (1 / 10) /
      ((potential 4 1 1 syntheticForce (-1 / 5) +
        potential 4 1 1 syntheticForce (1 / 5)) / 2) = 61 / 180 ∧
    energy 1 4 1 1 syntheticForce (1 / 10) (1 / 10) /
      ((potential 4 1 1 syntheticForce (-1 / 5) +
        potential 4 1 1 syntheticForce (1 / 5)) / 2) ∈
      Set.Icc (1 / 3 : ℝ) (7 / 20) := by
  refine ⟨?_, by norm_num [synthetic_potential],
    by norm_num [energy, synthetic_potential],
    by norm_num [energy, synthetic_potential, Set.mem_Icc]⟩
  rw [synthetic_potential x, synthetic_torque x]
  ring

/-- Session 999 Wave 21: Dyadic displacement combinations `8 V(x) - V(2x) = 6 x²` and
`τ(2x) - 4 τ(x) = 6 x` eliminate the anharmonic Casimir terms, while the barrier-to-initial
potential ratio `V(1/5) / V(1/10)` equals `94 / 23 ∈ [4, 21/5]`. -/
theorem cas_eng_s999_dyadic_displacement_potential_and_torque_matches_derived :
    (∀ x : ℝ,
      8 * potential 4 1 1 syntheticForce x - potential 4 1 1 syntheticForce (2 * x) =
        6 * x ^ 2 ∧
      torque 4 1 1 syntheticForce (2 * x) - 4 * torque 4 1 1 syntheticForce x =
        6 * x) ∧
    8 * potential 4 1 1 syntheticForce (1 / 10) - potential 4 1 1 syntheticForce (1 / 5) =
      3 / 50 ∧
    potential 4 1 1 syntheticForce (1 / 5) / potential 4 1 1 syntheticForce (1 / 10) =
      94 / 23 ∧
    potential 4 1 1 syntheticForce (1 / 5) / potential 4 1 1 syntheticForce (1 / 10) ∈
      Set.Icc (4 : ℝ) (21 / 5) := by
  refine ⟨?_, by norm_num [synthetic_potential],
    by norm_num [synthetic_potential],
    by norm_num [synthetic_potential, Set.mem_Icc]⟩
  intro x
  rw [synthetic_potential x, synthetic_potential (2 * x),
      synthetic_torque x, synthetic_torque (2 * x)]
  exact ⟨by ring, by ring⟩

/-- Session 999 Wave 21: At the unstable Casimir pull-in saddle `x = -3`, the restoring torque
vanishes (`τ(-3) = 0`), the escape barrier is `V(-3) = 9/2` with saddle expansion
`V(-3) - V(-3 + u) = 3 u² / 2 - u³ / 3`, and the initial energy fraction `E(1/10, 1/10) / V(-3)`
equals `61 / 13500 ∈ [4/1000, 5/1000]`. -/
theorem cas_eng_s999_saddle_escape_energy_and_barrier_gap_matches_derived :
    torque 4 1 1 syntheticForce (-3) = 0 ∧
    potential 4 1 1 syntheticForce (-3) = 9 / 2 ∧
    (∀ u : ℝ,
      potential 4 1 1 syntheticForce (-3) - potential 4 1 1 syntheticForce (-3 + u) =
        3 * u ^ 2 / 2 - u ^ 3 / 3) ∧
    energy 1 4 1 1 syntheticForce (1 / 10) (1 / 10) /
      potential 4 1 1 syntheticForce (-3) = 61 / 13500 ∧
    energy 1 4 1 1 syntheticForce (1 / 10) (1 / 10) /
      potential 4 1 1 syntheticForce (-3) ∈
      Set.Icc (4 / 1000 : ℝ) (5 / 1000) := by
  refine ⟨by norm_num [synthetic_torque], by norm_num [synthetic_potential], ?_,
    by norm_num [energy, synthetic_potential],
    by norm_num [energy, synthetic_potential, Set.mem_Icc]⟩
  intro u
  rw [synthetic_potential (-3), synthetic_potential (-3 + u)]
  ring

/-- Session 1003 Wave 25: Under triadic displacement scaling `x ↦ 3x`, the cubic anharmonicity
cancels in `27 * V(x) - V(3x) = 27 x²` while the quadratic torque defect cancels in
`τ(3x) - 9 * τ(x) = 18 x`, and at `x = ±1/10` the potential ratio `V(1/10) / V(-1/10)` equals
`23 / 22 ∈ [1, 11/10]`. -/
theorem cas_eng_s1003_triadic_displacement_potential_and_torque_matches_derived :
    (∀ x : ℝ,
      27 * potential 4 1 1 syntheticForce x - potential 4 1 1 syntheticForce (3 * x) =
        27 * x ^ 2 ∧
      torque 4 1 1 syntheticForce (3 * x) - 9 * torque 4 1 1 syntheticForce x =
        18 * x) ∧
    potential 4 1 1 syntheticForce (-1 / 10) = 11 / 750 ∧
    potential 4 1 1 syntheticForce (1 / 10) /
      potential 4 1 1 syntheticForce (-1 / 10) = 23 / 22 ∧
    potential 4 1 1 syntheticForce (1 / 10) /
      potential 4 1 1 syntheticForce (-1 / 10) ∈
      Set.Icc (1 : ℝ) (11 / 10) := by
  refine ⟨?_, by norm_num [synthetic_potential],
    by norm_num [synthetic_potential],
    by norm_num [synthetic_potential, Set.mem_Icc]⟩
  intro x
  rw [synthetic_potential x, synthetic_potential (3 * x),
      synthetic_torque x, synthetic_torque (3 * x)]
  exact ⟨by ring, by ring⟩

/-- Session 1003 Wave 25: Doubling velocity shifts mechanical energy by
`E(q, 2v) - E(q, v) = 3 v² / 2` with velocity parity `E(q, -v) = E(q, v)`, while at the
certified state `(q₀, v₀) = (1/10, 1/10)` the right-to-left barrier safety-margin ratio
`(V(1/5) - E(1/10, 1/10)) / (V(-1/5) - E(1/10, 1/10))` equals `127 / 111 ∈ [11/10, 6/5]`. -/
theorem cas_eng_s1003_kinetic_scaling_and_barrier_margin_ratio_matches_derived :
    (∀ q v : ℝ,
      energy 1 4 1 1 syntheticForce q (2 * v) - energy 1 4 1 1 syntheticForce q v =
        3 * v ^ 2 / 2 ∧
      energy 1 4 1 1 syntheticForce q (-v) = energy 1 4 1 1 syntheticForce q v) ∧
    (potential 4 1 1 syntheticForce (1 / 5) -
      energy 1 4 1 1 syntheticForce (1 / 10) (1 / 10)) /
    (potential 4 1 1 syntheticForce (-1 / 5) -
      energy 1 4 1 1 syntheticForce (1 / 10) (1 / 10)) = 127 / 111 ∧
    (potential 4 1 1 syntheticForce (1 / 5) -
      energy 1 4 1 1 syntheticForce (1 / 10) (1 / 10)) /
    (potential 4 1 1 syntheticForce (-1 / 5) -
      energy 1 4 1 1 syntheticForce (1 / 10) (1 / 10)) ∈
      Set.Icc (11 / 10 : ℝ) (6 / 5) := by
  refine ⟨?_, by norm_num [energy, synthetic_potential],
    by norm_num [energy, synthetic_potential, Set.mem_Icc]⟩
  intro q v
  unfold energy
  exact ⟨by ring, by ring⟩

/-- Session 1007 Wave 29: Under quartic displacement scaling `x ↦ 4x`, the cubic anharmonicity
`x³ / 3` cancels in `64 * V(x) - V(4x) = 72 x²` while the restoring torque satisfies
`16 * τ(x) - τ(4x) = -36 x`, and across the barrier endpoints `x = ±1/5` the ratio
`V(1/5) / V(-1/5)` equals `47 / 43 ∈ [1, 11/10]`. -/
theorem cas_eng_s1007_quartic_displacement_potential_and_torque_matches_derived :
    (∀ x : ℝ,
      64 * potential 4 1 1 syntheticForce x - potential 4 1 1 syntheticForce (4 * x) =
        72 * x ^ 2 ∧
      16 * torque 4 1 1 syntheticForce x - torque 4 1 1 syntheticForce (4 * x) =
        -36 * x) ∧
    potential 4 1 1 syntheticForce (1 / 5) - potential 4 1 1 syntheticForce (-1 / 5) =
      2 / 375 ∧
    potential 4 1 1 syntheticForce (1 / 5) /
      potential 4 1 1 syntheticForce (-1 / 5) = 47 / 43 ∧
    potential 4 1 1 syntheticForce (1 / 5) /
      potential 4 1 1 syntheticForce (-1 / 5) ∈
      Set.Icc (1 : ℝ) (11 / 10) := by
  refine ⟨?_, by norm_num [synthetic_potential],
    by norm_num [synthetic_potential],
    by norm_num [synthetic_potential, Set.mem_Icc]⟩
  intro x
  rw [synthetic_potential x, synthetic_potential (4 * x),
      synthetic_torque x, synthetic_torque (4 * x)]
  exact ⟨by ring, by ring⟩

/-- Session 1007 Wave 29: Tripling velocity shifts mechanical energy by
`E(q, 3v) - E(q, v) = 4 v²` with second difference `E(q, 2v) - 2 E(q, v) + E(q, 0) = v²`,
while at `(q₀, v₀) = (1/10, 1/10)` the moving-to-rest energy ratio `E(1/10, 1/10) / E(1/10, 0)`
equals `61 / 46 ∈ [13/10, 7/5]`. -/
theorem cas_eng_s1007_triadic_velocity_energy_shift_and_rest_ratio_matches_derived :
    (∀ q v : ℝ,
      energy 1 4 1 1 syntheticForce q (3 * v) - energy 1 4 1 1 syntheticForce q v =
        4 * v ^ 2 ∧
      energy 1 4 1 1 syntheticForce q (2 * v) -
        2 * energy 1 4 1 1 syntheticForce q v +
        energy 1 4 1 1 syntheticForce q 0 = v ^ 2) ∧
    energy 1 4 1 1 syntheticForce (1 / 10) (1 / 10) /
      energy 1 4 1 1 syntheticForce (1 / 10) 0 = 61 / 46 ∧
    energy 1 4 1 1 syntheticForce (1 / 10) (1 / 10) /
      energy 1 4 1 1 syntheticForce (1 / 10) 0 ∈
      Set.Icc (13 / 10 : ℝ) (7 / 5) := by
  refine ⟨?_, by norm_num [energy, synthetic_potential],
    by norm_num [energy, synthetic_potential, Set.mem_Icc]⟩
  intro q v
  unfold energy
  exact ⟨by ring, by ring⟩

/-- Session 1011 Wave 33: Under quintic displacement scaling `x ↦ 5x`, the cubic anharmonicity
`x³ / 3` cancels in `125 * V(x) - V(5x) = 150 x²` while the restoring torque satisfies
`25 * τ(x) - τ(5x) = -60 x`, and the symmetric barrier potential sum `V(1/5) + V(-1/5)`
equals `3 / 25 ∈ [11/100, 13/100]`. -/
theorem cas_eng_s1011_quintic_pot_matches_derived :
    (∀ x : ℝ,
      125 * potential 4 1 1 syntheticForce x - potential 4 1 1 syntheticForce (5 * x) =
        150 * x ^ 2 ∧
      25 * torque 4 1 1 syntheticForce x - torque 4 1 1 syntheticForce (5 * x) =
        -60 * x) ∧
    potential 4 1 1 syntheticForce (1 / 5) + potential 4 1 1 syntheticForce (-1 / 5) =
      3 / 25 ∧
    potential 4 1 1 syntheticForce (1 / 5) + potential 4 1 1 syntheticForce (-1 / 5) ∈
      Set.Icc (11 / 100 : ℝ) (13 / 100) := by
  refine ⟨?_, by norm_num [synthetic_potential],
    by norm_num [synthetic_potential, Set.mem_Icc]⟩
  intro x
  rw [synthetic_potential x, synthetic_potential (5 * x),
      synthetic_torque x, synthetic_torque (5 * x)]
  exact ⟨by ring, by ring⟩

/-- Session 1011 Wave 33: Quadrupling velocity shifts mechanical energy by
`E(q, 4v) - E(q, v) = 15 v² / 2` with vanishing third difference
`E(q, 3v) - 3 E(q, 2v) + 3 E(q, v) - E(q, 0) = 0`, while at `(q₀, v₀) = (1/10, 1/5)`
the mechanical energy `E(1/10, 1/5)` equals `53 / 1500 ∈ [35/1000, 36/1000]`. -/
theorem cas_eng_s1011_quartic_vel_matches_derived :
    (∀ q v : ℝ,
      energy 1 4 1 1 syntheticForce q (4 * v) - energy 1 4 1 1 syntheticForce q v =
        15 * v ^ 2 / 2 ∧
      energy 1 4 1 1 syntheticForce q (3 * v) -
        3 * energy 1 4 1 1 syntheticForce q (2 * v) +
        3 * energy 1 4 1 1 syntheticForce q v -
        energy 1 4 1 1 syntheticForce q 0 = 0) ∧
    energy 1 4 1 1 syntheticForce (1 / 10) (1 / 5) = 53 / 1500 ∧
    energy 1 4 1 1 syntheticForce (1 / 10) (1 / 5) ∈
      Set.Icc (35 / 1000 : ℝ) (36 / 1000) := by
  refine ⟨?_, by norm_num [energy, synthetic_potential],
    by norm_num [energy, synthetic_potential, Set.mem_Icc]⟩
  intro q v
  unfold energy
  exact ⟨by ring, by ring⟩

#check nonlinear_confined_solution
#check casimir_energy_conservation_matches_derived
#check casimir_harmonic_confinement_matches_derived
#check cas_eng_w6_barrier_asymmetry_matches_derived
#check cas_eng_w6_initial_acceleration_defect_matches_derived
#check cas_eng_w1_torque_potential_antiderivative_matches_derived
#check cas_eng_w1_kinematic_power_defect_matches_derived
#check cas_eng_s991_energy_decomposition_and_velocity_bound_matches_derived
#check cas_eng_s991_turning_point_torque_and_barrier_ratio_matches_derived
#check cas_eng_s995_opposite_initial_state_energy_split_matches_derived
#check cas_eng_s995_barrier_torque_work_identity_matches_derived
#check cas_eng_s999_dyadic_displacement_potential_and_torque_matches_derived
#check cas_eng_s999_saddle_escape_energy_and_barrier_gap_matches_derived
#check cas_eng_s1003_triadic_displacement_potential_and_torque_matches_derived
#check cas_eng_s1003_kinetic_scaling_and_barrier_margin_ratio_matches_derived
#check cas_eng_s1007_quartic_displacement_potential_and_torque_matches_derived
#check cas_eng_s1007_triadic_velocity_energy_shift_and_rest_ratio_matches_derived
#check cas_eng_s1011_quintic_pot_matches_derived
#check cas_eng_s1011_quartic_vel_matches_derived
example : (0 : ℝ) < 1-1*(1/10) := by norm_num
assert_pure_kernel synthetic_potential
assert_pure_kernel populated_barriers
assert_pure_kernel nonlinear_confined_solution
assert_pure_kernel tangent_model_fails
assert_pure_kernel kinematics_not_conservation
assert_pure_kernel casimir_energy_conservation_matches_derived
assert_pure_kernel casimir_harmonic_confinement_matches_derived
assert_pure_kernel cas_eng_w6_barrier_asymmetry_matches_derived
assert_pure_kernel cas_eng_w6_initial_acceleration_defect_matches_derived
assert_pure_kernel cas_eng_w1_torque_potential_antiderivative_matches_derived
assert_pure_kernel cas_eng_w1_kinematic_power_defect_matches_derived
assert_pure_kernel cas_eng_s991_energy_decomposition_and_velocity_bound_matches_derived
assert_pure_kernel cas_eng_s991_turning_point_torque_and_barrier_ratio_matches_derived
assert_pure_kernel cas_eng_s995_opposite_initial_state_energy_split_matches_derived
assert_pure_kernel cas_eng_s995_barrier_torque_work_identity_matches_derived
assert_pure_kernel cas_eng_s999_dyadic_displacement_potential_and_torque_matches_derived
assert_pure_kernel cas_eng_s999_saddle_escape_energy_and_barrier_gap_matches_derived
assert_pure_kernel cas_eng_s1003_triadic_displacement_potential_and_torque_matches_derived
assert_pure_kernel cas_eng_s1003_kinetic_scaling_and_barrier_margin_ratio_matches_derived
assert_pure_kernel cas_eng_s1007_quartic_displacement_potential_and_torque_matches_derived
assert_pure_kernel cas_eng_s1007_triadic_velocity_energy_shift_and_rest_ratio_matches_derived
assert_pure_kernel cas_eng_s1011_quintic_pot_matches_derived
assert_pure_kernel cas_eng_s1011_quartic_vel_matches_derived

end PhysProof.CasimirEnergyBridge
