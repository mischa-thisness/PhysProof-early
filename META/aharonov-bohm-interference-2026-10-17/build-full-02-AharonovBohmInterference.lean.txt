/- @dashboard
id: aharonov_bohm_interference
label: Gauge transport and interference probabilities
domain: quantum_info
phase: 10
difficulty: medium
blocks: aharonov_bohm_interference_bridge
blockedBy:
desc: Finite U(1) edge transport, endpoint gauge cancellation, and normalized two-port Born probabilities with explicit path-record controls.
relevance: Supplies a mathematical route from a discrete gauge connection to an observable fringe without assuming the fringe formula.
diffRationale: Telescoping transport, complex amplitude algebra, probability normalization and populated controls.
ref: Aharonov and Bohm, Physical Review 115, 485 (1959)
url: https://doi.org/10.1103/PhysRev.115.485
-/
/- PLAIN
Each segment of a path rotates an amplitude. Multiplying these rotations and recombining two paths creates a fringe. Changing the gauge changes endpoint phases equally, so the predicted probabilities stay the same. Distinguishable path records remove the fringe.
confidence: 100
breaks: Finite edge transport is a stated model. Continuum minimal coupling, magnetic shielding and apparatus calibration are not derived.
-/
import Mathlib.Analysis.Complex.Trigonometric
import Mathlib.Tactic
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

namespace PhysProof.AharonovBohmInterference

noncomputable def phase (x : ℝ) : ℂ := ⟨Real.cos x, Real.sin x⟩

@[simp] theorem phase_zero : phase 0 = 1 := by apply Complex.ext <;> simp [phase]

theorem phase_add (x y : ℝ) : phase (x+y) = phase x * phase y := by
  apply Complex.ext <;> simp [phase, Real.cos_add, Real.sin_add]
  all_goals ring

theorem phase_sub (x y : ℝ) : phase (x-y) = phase x * star (phase y) := by
  apply Complex.ext <;> simp [phase, Real.cos_sub, Real.sin_sub]
  all_goals ring

@[simp] theorem normSq_phase (x : ℝ) : Complex.normSq (phase x) = 1 := by
  simp only [Complex.normSq_apply, phase]
  nlinarith [Real.sin_sq_add_cos_sq x]

/-- The edge labels represent oriented connection integrals, in flux units.
No continuum integral or Stokes theorem is being silently assumed. -/
def action {V : Type*} (a : V → V → ℝ) (p : ℕ → V) : ℕ → ℝ
  | 0 => 0
  | n+1 => action a p n + a (p n) (p (n+1))

/-- Actual sequential multiplication of edge amplitudes; c is charge/hbar. -/
noncomputable def transport {V : Type*} (c : ℝ) (a : V → V → ℝ)
    (p : ℕ → V) : ℕ → ℂ
  | 0 => 1
  | n+1 => transport c a p n * phase (c*a (p n) (p (n+1)))

/-- A vertex gauge changes an edge by its endpoint difference. -/
def gauge {V : Type*} (a : V → V → ℝ) (χ : V → ℝ) (u v : V) : ℝ :=
  a u v + χ v - χ u

theorem transport_action {V : Type*} (c : ℝ) (a : V → V → ℝ)
    (p : ℕ → V) (n : ℕ) : transport c a p n = phase (c*action a p n) := by
  induction n with
  | zero => simp [transport, action]
  | succ n ih => rw [transport, ih, action, mul_add, phase_add]

theorem gauge_action {V : Type*} (a : V → V → ℝ) (χ : V → ℝ)
    (p : ℕ → V) (n : ℕ) :
    action (gauge a χ) p n = action a p n + χ (p n) - χ (p 0) := by
  induction n with
  | zero => simp [action]
  | succ n ih => simp only [action, gauge, ih]; ring

theorem gauge_transport {V : Type*} (c : ℝ) (a : V → V → ℝ) (χ : V → ℝ)
    (p : ℕ → V) (n : ℕ) :
    transport c (gauge a χ) p n =
      transport c a p n * phase (c*(χ (p n)-χ (p 0))) := by
  rw [transport_action, gauge_action, transport_action, ← phase_add]
  congr 1
  ring

theorem relative_transport {V : Type*} (c : ℝ) (a : V → V → ℝ)
    (p q : ℕ → V) (n m : ℕ) :
    transport c a p n * star (transport c a q m) =
      phase (c*(action a p n-action a q m)) := by
  rw [transport_action, transport_action, ← phase_sub, mul_sub]

theorem same_endpoints_gauge_invariant {V : Type*} (c : ℝ) (a : V → V → ℝ)
    (χ : V → ℝ) (p q : ℕ → V) (n m : ℕ)
    (hstart : p 0 = q 0) (hend : p n = q m) :
    transport c (gauge a χ) p n * star (transport c (gauge a χ) q m) =
      transport c a p n * star (transport c a q m) := by
  rw [relative_transport, relative_transport, gauge_action, gauge_action, hstart, hend]
  congr 1
  ring

/-- Equal input amplitudes and a balanced output splitter give amplitudes /2. -/
noncomputable def amplitude (α β : ℝ) : ℂ := (phase α + phase β)/2
noncomputable def probability (α β : ℝ) : ℝ := Complex.normSq (amplitude α β)

/-- Derived from the complex sum, rather than defining probability as a cosine. -/
theorem born_fringe (α β : ℝ) : probability α β = (1+Real.cos (α-β))/2 := by
  simp [probability, amplitude, phase, Complex.normSq_apply,
    Real.cos_sub]
  nlinarith [Real.sin_sq_add_cos_sq α, Real.sin_sq_add_cos_sq β]

theorem probability_bounds (α β : ℝ) : 0 ≤ probability α β ∧ probability α β ≤ 1 := by
  rw [born_fringe]
  constructor <;> linarith [Real.neg_one_le_cos (α-β), Real.cos_le_one (α-β)]

theorem complementary_ports (α β : ℝ) : probability α β + probability α (β+Real.pi) = 1 := by
  rw [born_fringe, born_fringe]
  rw [show α-(β+Real.pi) = (α-β)-Real.pi by ring, Real.cos_sub_pi]
  ring

theorem common_phase_invisible (α β γ : ℝ) : probability (α+γ) (β+γ) = probability α β := by
  rw [born_fringe, born_fringe, show α+γ-(β+γ) = α-β by ring]

theorem path_fringe {V : Type*} (c θ : ℝ) (a : V → V → ℝ)
    (p q : ℕ → V) (n m : ℕ) :
    Complex.normSq ((transport c a p n + phase θ * transport c a q m)/2) =
      (1+Real.cos (c*(action a p n-action a q m)-θ))/2 := by
  rw [transport_action, transport_action, ← phase_add]
  change probability (c*action a p n) (θ+c*action a q m) = _
  rw [born_fringe, show c*action a p n-(θ+c*action a q m) =
    c*(action a p n-action a q m)-θ by ring]

theorem path_fringe_gauge_invariant {V : Type*} (c θ : ℝ) (a : V → V → ℝ)
    (χ : V → ℝ) (p q : ℕ → V) (n m : ℕ)
    (hstart : p 0 = q 0) (hend : p n = q m) :
    Complex.normSq ((transport c (gauge a χ) p n + phase θ * transport c (gauge a χ) q m)/2) =
    Complex.normSq ((transport c a p n + phase θ * transport c a q m)/2) := by
  rw [path_fringe, path_fringe, gauge_action, gauge_action, hstart, hend]
  congr 3
  ring

/-- Orthogonal records |0>, |1> retain separate squared amplitudes at a port. -/
noncomputable def recordedAmplitude (α β : ℝ) : Fin 2 → ℂ := ![phase α/2, phase β/2]
noncomputable def recordedProbability (α β : ℝ) : ℝ :=
  ∑ i : Fin 2, Complex.normSq (recordedAmplitude α β i)

theorem orthogonal_records_flat (α β : ℝ) : recordedProbability α β = 1/2 := by
  norm_num [recordedProbability, recordedAmplitude, Fin.sum_univ_two, map_div₀, normSq_phase]

/-- A concrete nonempty pair of two-edge paths, differing only at the midpoint. -/
def upperPath (i : ℕ) : ℕ := if i=0 then 0 else if i=1 then 1 else 3
def lowerPath (i : ℕ) : ℕ := if i=0 then 0 else if i=1 then 2 else 3
noncomputable def diamond (u v : ℕ) : ℝ := if u=1 ∧ v=3 then Real.pi else 0

theorem populated_diamond : upperPath 0 = lowerPath 0 ∧ upperPath 2 = lowerPath 2 ∧
    action diamond upperPath 2-action diamond lowerPath 2 = Real.pi := by
  norm_num [upperPath, lowerPath, action, diamond]

theorem diamond_destructive :
    Complex.normSq ((transport 1 diamond upperPath 2 + transport 1 diamond lowerPath 2)/2) = 0 := by
  have h := path_fringe 1 0 diamond upperPath lowerPath 2 2
  simpa [populated_diamond.2.2] using h

theorem populated_controls : probability 0 0 = 1 ∧ probability Real.pi 0 = 0 ∧
    recordedProbability 0 0 = 1/2 ∧ recordedProbability Real.pi 0 = 1/2 := by
  simp [born_fringe, orthogonal_records_flat]

example :
    Complex.normSq ((transport 1 (gauge diamond (fun u => (u : ℝ)^2)) upperPath 2 +
      transport 1 (gauge diamond (fun u => (u : ℝ)^2)) lowerPath 2)/2) = 0 := by
  have h := path_fringe_gauge_invariant 1 0 diamond (fun u => (u : ℝ)^2)
    upperPath lowerPath 2 2 populated_diamond.1 populated_diamond.2.1
  simp only [phase_zero, one_mul] at h
  exact h.trans diamond_destructive

#check gauge_transport
#check path_fringe
example : upperPath 1 ≠ lowerPath 1 := by norm_num [upperPath, lowerPath]

assert_pure_kernel transport_action
assert_pure_kernel gauge_action
assert_pure_kernel gauge_transport
assert_pure_kernel relative_transport
assert_pure_kernel same_endpoints_gauge_invariant
assert_pure_kernel born_fringe
assert_pure_kernel probability_bounds
assert_pure_kernel complementary_ports
assert_pure_kernel common_phase_invisible
assert_pure_kernel path_fringe
assert_pure_kernel path_fringe_gauge_invariant
assert_pure_kernel orthogonal_records_flat
assert_pure_kernel populated_diamond
assert_pure_kernel diamond_destructive
assert_pure_kernel populated_controls

end PhysProof.AharonovBohmInterference
