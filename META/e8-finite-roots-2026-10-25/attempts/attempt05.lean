import PhysProof.Algebra.LieGroup.E8SimpleRootGeometry

/-!
# The explicit finite E8 root configuration

Integer coordinates below are twice the real coordinates. This makes every
finite computation exact. The two families are the 112 roots with two signed
unit coordinates and the 128 half-coordinate roots with even sign parity.
No Lie algebra dimension or compact group identification is assumed.
-/

namespace PhysProof.E8FiniteRoots
open Matrix

run_cmd do
  liftIO <| IO.FS.writeFile "/home/mischa/.codex/task-artifacts/axiom-loop-2026-10-23/e8-finite-roots/progress05.txt" "original line 15: def sign (b"

def sign (b : Bool) : ℤ := if b then -1 else 1

/-- Ordered coordinate pair, with independent signs. -/
abbrev PairCode := {p : Fin 8 × Fin 8 // p.1 < p.2} × (Bool × Bool)

run_cmd do
  liftIO <| IO.FS.writeFile "/home/mischa/.codex/task-artifacts/axiom-loop-2026-10-23/e8-finite-roots/progress05.txt" "original line 20: def pairVector (p"

def pairVector (p : PairCode) (i : Fin 8) : ℤ :=
  (if i = p.1.val.1 then 2 * sign p.2.1 else 0) +
    (if i = p.1.val.2 then 2 * sign p.2.2 else 0)

/-- The final sign is chosen so the product of all eight signs is positive. -/
run_cmd do
  liftIO <| IO.FS.writeFile "/home/mischa/.codex/task-artifacts/axiom-loop-2026-10-23/e8-finite-roots/progress05.txt" "original line 25: def halfVector (b"

def halfVector (b : Fin 7 → Bool) : Fin 8 → ℤ :=
  Fin.snoc (fun i => sign (b i)) (∏ i, sign (b i))

run_cmd do
  liftIO <| IO.FS.writeFile "/home/mischa/.codex/task-artifacts/axiom-loop-2026-10-23/e8-finite-roots/progress05.txt" "original line 28: def pairRoots"

def pairRoots : Finset (Fin 8 → ℤ) := Finset.univ.image pairVector
run_cmd do
  liftIO <| IO.FS.writeFile "/home/mischa/.codex/task-artifacts/axiom-loop-2026-10-23/e8-finite-roots/progress05.txt" "original line 29: def halfRoots"

def halfRoots : Finset (Fin 8 → ℤ) := Finset.univ.image halfVector
run_cmd do
  liftIO <| IO.FS.writeFile "/home/mischa/.codex/task-artifacts/axiom-loop-2026-10-23/e8-finite-roots/progress05.txt" "original line 30: def doubledRoots"

def doubledRoots : Finset (Fin 8 → ℤ) := pairRoots ∪ halfRoots

#check doubledRoots

run_cmd do
  liftIO <| IO.FS.writeFile "/home/mischa/.codex/task-artifacts/axiom-loop-2026-10-23/e8-finite-roots/progress05.txt" "original line 34: theorem pair_count"

theorem pair_count : pairRoots.card = 112 := by decide +kernel
run_cmd do
  liftIO <| IO.FS.writeFile "/home/mischa/.codex/task-artifacts/axiom-loop-2026-10-23/e8-finite-roots/progress05.txt" "original line 35: theorem half_count"

theorem half_count : halfRoots.card = 128 := by decide +kernel
run_cmd do
  liftIO <| IO.FS.writeFile "/home/mischa/.codex/task-artifacts/axiom-loop-2026-10-23/e8-finite-roots/progress05.txt" "original line 36: theorem families_disjoint"

theorem families_disjoint : Disjoint pairRoots halfRoots := by decide +kernel

run_cmd do
  liftIO <| IO.FS.writeFile "/home/mischa/.codex/task-artifacts/axiom-loop-2026-10-23/e8-finite-roots/progress05.txt" "original line 38: theorem root_count"

theorem root_count : doubledRoots.card = 240 := by
  rw [doubledRoots, Finset.card_union_of_disjoint families_disjoint, pair_count, half_count]

run_cmd do
  liftIO <| IO.FS.writeFile "/home/mischa/.codex/task-artifacts/axiom-loop-2026-10-23/e8-finite-roots/progress05.txt" "original line 41: theorem doubled_square"

theorem doubled_square : ∀ x ∈ doubledRoots, x ⬝ᵥ x = 8 := by decide +kernel

/-- Twice the same simple-root coordinates as the previously earned geometry. -/
run_cmd do
  liftIO <| IO.FS.writeFile "/home/mischa/.codex/task-artifacts/axiom-loop-2026-10-23/e8-finite-roots/progress05.txt" "original line 44: def simple"

def simple : Matrix (Fin 8) (Fin 8) ℤ :=
  !![1, -1, -1, -1, -1, -1, -1, 1;
     2, 2, 0, 0, 0, 0, 0, 0;
     -2, 2, 0, 0, 0, 0, 0, 0;
     0, -2, 2, 0, 0, 0, 0, 0;
     0, 0, -2, 2, 0, 0, 0, 0;
     0, 0, 0, -2, 2, 0, 0, 0;
     0, 0, 0, 0, -2, 2, 0, 0;
     0, 0, 0, 0, 0, -2, 2, 0]

run_cmd do
  liftIO <| IO.FS.writeFile "/home/mischa/.codex/task-artifacts/axiom-loop-2026-10-23/e8-finite-roots/progress05.txt" "original line 54: theorem simple_mem"

theorem simple_mem : ∀ i, simple i ∈ doubledRoots := by decide +kernel

/-- Integral form of reflection on doubled root coordinates. -/
run_cmd do
  liftIO <| IO.FS.writeFile "/home/mischa/.codex/task-artifacts/axiom-loop-2026-10-23/e8-finite-roots/progress05.txt" "original line 57: def reflect (i"

def reflect (i : Fin 8) (x : Fin 8 → ℤ) : Fin 8 → ℤ :=
  x - ((simple i ⬝ᵥ x) / 4) • simple i

run_cmd do
  liftIO <| IO.FS.writeFile "/home/mischa/.codex/task-artifacts/axiom-loop-2026-10-23/e8-finite-roots/progress05.txt" "original line 60: theorem reflection_integral"

theorem reflection_integral : ∀ i, ∀ x ∈ doubledRoots, 4 ∣ simple i ⬝ᵥ x := by decide +kernel

run_cmd do
  liftIO <| IO.FS.writeFile "/home/mischa/.codex/task-artifacts/axiom-loop-2026-10-23/e8-finite-roots/progress05.txt" "original line 62: theorem reflection_closed"

theorem reflection_closed : ∀ i, ∀ x ∈ doubledRoots, reflect i x ∈ doubledRoots := by decide +kernel

noncomputable section

/-- Return from doubled integer coordinates to the actual real vectors. -/
run_cmd do
  liftIO <| IO.FS.writeFile "/home/mischa/.codex/task-artifacts/axiom-loop-2026-10-23/e8-finite-roots/progress05.txt" "original line 67: def realize (x"

def realize (x : Fin 8 → ℤ) : Fin 8 → ℝ := fun j => (x j : ℝ) / 2

run_cmd do
  liftIO <| IO.FS.writeFile "/home/mischa/.codex/task-artifacts/axiom-loop-2026-10-23/e8-finite-roots/progress05.txt" "original line 69: theorem realize_injective"

theorem realize_injective : Function.Injective realize := by
  intro x y h
  funext j
  have hj := congrFun h j
  simp only [realize, div_left_inj' (by norm_num : (2 : ℝ) ≠ 0)] at hj
  exact_mod_cast hj

run_cmd do
  liftIO <| IO.FS.writeFile "/home/mischa/.codex/task-artifacts/axiom-loop-2026-10-23/e8-finite-roots/progress05.txt" "original line 76: theorem realize_dot (x y"

theorem realize_dot (x y : Fin 8 → ℤ) :
    realize x ⬝ᵥ realize y = ((x ⬝ᵥ y : ℤ) : ℝ) / 4 := by
  simp [dotProduct, realize, Fin.sum_univ_succ]
  <;> ring

/-- The explicit 240-element subset of real coordinate space. -/
run_cmd do
  liftIO <| IO.FS.writeFile "/home/mischa/.codex/task-artifacts/axiom-loop-2026-10-23/e8-finite-roots/progress05.txt" "original line 82: def realRoots"

def realRoots : Finset (Fin 8 → ℝ) := by
  classical
  exact doubledRoots.image realize

#check realRoots

run_cmd do
  liftIO <| IO.FS.writeFile "/home/mischa/.codex/task-artifacts/axiom-loop-2026-10-23/e8-finite-roots/progress05.txt" "original line 88: theorem real_root_count"

theorem real_root_count : realRoots.card = 240 := by
  classical
  rw [realRoots, Finset.card_image_of_injective _ realize_injective, root_count]

run_cmd do
  liftIO <| IO.FS.writeFile "/home/mischa/.codex/task-artifacts/axiom-loop-2026-10-23/e8-finite-roots/progress05.txt" "original line 92: theorem real_root_square {x"

theorem real_root_square {x : Fin 8 → ℝ} (hx : x ∈ realRoots) : x ⬝ᵥ x = 2 := by
  classical
  obtain ⟨y, hy, rfl⟩ := Finset.mem_image.mp hx
  rw [realize_dot, doubled_square y hy]
  norm_num

run_cmd do
  liftIO <| IO.FS.writeFile "/home/mischa/.codex/task-artifacts/axiom-loop-2026-10-23/e8-finite-roots/progress05.txt" "original line 98: theorem real_root_ne_zero {x"

theorem real_root_ne_zero {x : Fin 8 → ℝ} (hx : x ∈ realRoots) : x ≠ 0 := by
  intro h
  have := real_root_square hx
  simp [h] at this

run_cmd do
  liftIO <| IO.FS.writeFile "/home/mischa/.codex/task-artifacts/axiom-loop-2026-10-23/e8-finite-roots/progress05.txt" "original line 103: theorem realize_simple (i"

theorem realize_simple (i : Fin 8) : realize (simple i) = E8SimpleRootGeometry.roots i := by
  ext j
  fin_cases i <;> fin_cases j <;>
    norm_num [realize, simple, E8SimpleRootGeometry.roots]

run_cmd do
  liftIO <| IO.FS.writeFile "/home/mischa/.codex/task-artifacts/axiom-loop-2026-10-23/e8-finite-roots/progress05.txt" "original line 108: theorem simple_real_mem (i"

theorem simple_real_mem (i : Fin 8) : E8SimpleRootGeometry.roots i ∈ realRoots := by
  classical
  exact Finset.mem_image.mpr ⟨simple i, simple_mem i, realize_simple i⟩

/-- The integral computation agrees with the actual Euclidean reflection. -/
run_cmd do
  liftIO <| IO.FS.writeFile "/home/mischa/.codex/task-artifacts/axiom-loop-2026-10-23/e8-finite-roots/progress05.txt" "original line 113: theorem realize_reflect (i"

theorem realize_reflect (i : Fin 8) {x : Fin 8 → ℤ} (hx : x ∈ doubledRoots) :
    realize (reflect i x) = E8SimpleRootGeometry.reflection i (realize x) := by
  have hd : (((simple i ⬝ᵥ x) / 4 : ℤ) : ℝ) * 4 = ((simple i ⬝ᵥ x : ℤ) : ℝ) := by
    exact_mod_cast Int.ediv_mul_cancel (reflection_integral i x hx)
  have hq : (((simple i ⬝ᵥ x) / 4 : ℤ) : ℝ) = ((simple i ⬝ᵥ x : ℤ) : ℝ) / 4 :=
    (eq_div_iff (by norm_num : (4 : ℝ) ≠ 0)).mpr hd
  rw [E8SimpleRootGeometry.reflection_apply, ← realize_simple, realize_dot]
  ext j
  simp only [reflect, realize, Pi.sub_apply, Pi.smul_apply, smul_eq_mul,
    Int.cast_sub, Int.cast_mul]
  rw [hq]
  ring

run_cmd do
  liftIO <| IO.FS.writeFile "/home/mischa/.codex/task-artifacts/axiom-loop-2026-10-23/e8-finite-roots/progress05.txt" "original line 126: theorem real_reflection_closed (i"

theorem real_reflection_closed (i : Fin 8) {x : Fin 8 → ℝ} (hx : x ∈ realRoots) :
    E8SimpleRootGeometry.reflection i x ∈ realRoots := by
  classical
  obtain ⟨y, hy, rfl⟩ := Finset.mem_image.mp hx
  exact Finset.mem_image.mpr ⟨reflect i y, reflection_closed i y hy, realize_reflect i hy⟩

run_cmd do
  liftIO <| IO.FS.writeFile "/home/mischa/.codex/task-artifacts/axiom-loop-2026-10-23/e8-finite-roots/progress05.txt" "original line 132: theorem real_reflection_mem_iff (i"

theorem real_reflection_mem_iff (i : Fin 8) (x : Fin 8 → ℝ) :
    E8SimpleRootGeometry.reflection i x ∈ realRoots ↔ x ∈ realRoots := by
  constructor
  · intro h
    simpa only [E8SimpleRootGeometry.reflection_involutive i x] using real_reflection_closed i h
  · exact real_reflection_closed i

run_cmd do
  liftIO <| IO.FS.writeFile "/home/mischa/.codex/task-artifacts/axiom-loop-2026-10-23/e8-finite-roots/progress05.txt" "original line 139: theorem real_roots_span"

theorem real_roots_span : Submodule.span ℝ (realRoots : Set (Fin 8 → ℝ)) = ⊤ := by
  apply top_unique
  rw [← E8SimpleRootGeometry.roots_span]
  apply Submodule.span_mono
  rintro x ⟨i, rfl⟩
  exact simple_real_mem i

/-- A half-coordinate root and an integer-coordinate root are distinct members. -/
run_cmd do
  liftIO <| IO.FS.writeFile "/home/mischa/.codex/task-artifacts/axiom-loop-2026-10-23/e8-finite-roots/progress05.txt" "original line 147: theorem two_family_control"

theorem two_family_control :
    E8SimpleRootGeometry.roots 0 ∈ realRoots ∧
    E8SimpleRootGeometry.roots 1 ∈ realRoots ∧
    E8SimpleRootGeometry.roots 0 ≠ E8SimpleRootGeometry.roots 1 := by
  refine ⟨simple_real_mem 0, simple_real_mem 1, ?_⟩
  intro h
  have := congrFun h 0
  norm_num [E8SimpleRootGeometry.roots] at this

example : realRoots.card = 240 := real_root_count
example : E8SimpleRootGeometry.reflection 0 (E8SimpleRootGeometry.roots 2) ∈ realRoots :=
  real_reflection_closed 0 (simple_real_mem 2)

run_cmd do
  liftIO <| IO.FS.writeFile "/home/mischa/.codex/task-artifacts/axiom-loop-2026-10-23/e8-finite-roots/progress05.txt" "original line 160: assert_pure_kernel pair_count"

assert_pure_kernel pair_count
run_cmd do
  liftIO <| IO.FS.writeFile "/home/mischa/.codex/task-artifacts/axiom-loop-2026-10-23/e8-finite-roots/progress05.txt" "original line 161: assert_pure_kernel half_count"

assert_pure_kernel half_count
run_cmd do
  liftIO <| IO.FS.writeFile "/home/mischa/.codex/task-artifacts/axiom-loop-2026-10-23/e8-finite-roots/progress05.txt" "original line 162: assert_pure_kernel families_disjoint"

assert_pure_kernel families_disjoint
run_cmd do
  liftIO <| IO.FS.writeFile "/home/mischa/.codex/task-artifacts/axiom-loop-2026-10-23/e8-finite-roots/progress05.txt" "original line 163: assert_pure_kernel root_count"

assert_pure_kernel root_count
run_cmd do
  liftIO <| IO.FS.writeFile "/home/mischa/.codex/task-artifacts/axiom-loop-2026-10-23/e8-finite-roots/progress05.txt" "original line 164: assert_pure_kernel doubled_square"

assert_pure_kernel doubled_square
run_cmd do
  liftIO <| IO.FS.writeFile "/home/mischa/.codex/task-artifacts/axiom-loop-2026-10-23/e8-finite-roots/progress05.txt" "original line 165: assert_pure_kernel simple_mem"

assert_pure_kernel simple_mem
run_cmd do
  liftIO <| IO.FS.writeFile "/home/mischa/.codex/task-artifacts/axiom-loop-2026-10-23/e8-finite-roots/progress05.txt" "original line 166: assert_pure_kernel reflection_integral"

assert_pure_kernel reflection_integral
run_cmd do
  liftIO <| IO.FS.writeFile "/home/mischa/.codex/task-artifacts/axiom-loop-2026-10-23/e8-finite-roots/progress05.txt" "original line 167: assert_pure_kernel reflection_closed"

assert_pure_kernel reflection_closed

run_cmd do
  liftIO <| IO.FS.writeFile "/home/mischa/.codex/task-artifacts/axiom-loop-2026-10-23/e8-finite-roots/progress05.txt" "original line 169: assert_pure_kernel realize_injective"

assert_pure_kernel realize_injective
run_cmd do
  liftIO <| IO.FS.writeFile "/home/mischa/.codex/task-artifacts/axiom-loop-2026-10-23/e8-finite-roots/progress05.txt" "original line 170: assert_pure_kernel realize_dot"

assert_pure_kernel realize_dot
run_cmd do
  liftIO <| IO.FS.writeFile "/home/mischa/.codex/task-artifacts/axiom-loop-2026-10-23/e8-finite-roots/progress05.txt" "original line 171: assert_pure_kernel real_root_count"

assert_pure_kernel real_root_count
run_cmd do
  liftIO <| IO.FS.writeFile "/home/mischa/.codex/task-artifacts/axiom-loop-2026-10-23/e8-finite-roots/progress05.txt" "original line 172: assert_pure_kernel real_root_square"

assert_pure_kernel real_root_square
run_cmd do
  liftIO <| IO.FS.writeFile "/home/mischa/.codex/task-artifacts/axiom-loop-2026-10-23/e8-finite-roots/progress05.txt" "original line 173: assert_pure_kernel real_root_ne_zero"

assert_pure_kernel real_root_ne_zero
run_cmd do
  liftIO <| IO.FS.writeFile "/home/mischa/.codex/task-artifacts/axiom-loop-2026-10-23/e8-finite-roots/progress05.txt" "original line 174: assert_pure_kernel realize_simple"

assert_pure_kernel realize_simple
run_cmd do
  liftIO <| IO.FS.writeFile "/home/mischa/.codex/task-artifacts/axiom-loop-2026-10-23/e8-finite-roots/progress05.txt" "original line 175: assert_pure_kernel simple_real_mem"

assert_pure_kernel simple_real_mem
run_cmd do
  liftIO <| IO.FS.writeFile "/home/mischa/.codex/task-artifacts/axiom-loop-2026-10-23/e8-finite-roots/progress05.txt" "original line 176: assert_pure_kernel realize_reflect"

assert_pure_kernel realize_reflect
run_cmd do
  liftIO <| IO.FS.writeFile "/home/mischa/.codex/task-artifacts/axiom-loop-2026-10-23/e8-finite-roots/progress05.txt" "original line 177: assert_pure_kernel real_reflection_closed"

assert_pure_kernel real_reflection_closed
run_cmd do
  liftIO <| IO.FS.writeFile "/home/mischa/.codex/task-artifacts/axiom-loop-2026-10-23/e8-finite-roots/progress05.txt" "original line 178: assert_pure_kernel real_reflection_mem_iff"

assert_pure_kernel real_reflection_mem_iff
run_cmd do
  liftIO <| IO.FS.writeFile "/home/mischa/.codex/task-artifacts/axiom-loop-2026-10-23/e8-finite-roots/progress05.txt" "original line 179: assert_pure_kernel real_roots_span"

assert_pure_kernel real_roots_span
run_cmd do
  liftIO <| IO.FS.writeFile "/home/mischa/.codex/task-artifacts/axiom-loop-2026-10-23/e8-finite-roots/progress05.txt" "original line 180: assert_pure_kernel two_family_control"

assert_pure_kernel two_family_control

run_cmd do
  liftIO <| IO.FS.writeFile "/home/mischa/.codex/task-artifacts/axiom-loop-2026-10-23/e8-finite-roots/progress05.txt" "original line 182: #print axioms root_count"

#print axioms root_count
run_cmd do
  liftIO <| IO.FS.writeFile "/home/mischa/.codex/task-artifacts/axiom-loop-2026-10-23/e8-finite-roots/progress05.txt" "original line 183: #print axioms real_reflection_mem_iff"

#print axioms real_reflection_mem_iff
run_cmd do
  liftIO <| IO.FS.writeFile "/home/mischa/.codex/task-artifacts/axiom-loop-2026-10-23/e8-finite-roots/progress05.txt" "original line 184: #print axioms real_roots_span"

#print axioms real_roots_span

end PhysProof.E8FiniteRoots
