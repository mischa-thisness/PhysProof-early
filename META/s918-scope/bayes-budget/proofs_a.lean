import PhysProof.Foundations.InformationTheory.BayesLearnerProgress

set_option autoImplicit false
set_option linter.style.longLine false
set_option linter.unusedSectionVars false

namespace S918Scope.BayesBudgetA

open Real Finset
open PhysProof.InformationTheory
open PhysProof.InformationTheory.PrequentialProgress (symCount empirical codeLen)

variable {α : Type*} [Fintype α] [DecidableEq α]

noncomputable def iidWeight (p : FinDist α) {n : ℕ} (y : Fin n → α) : ℝ :=
  ∏ i, p.prob (y i)

noncomputable def iidExp (p : FinDist α) (n : ℕ) (f : (Fin n → α) → ℝ) : ℝ :=
  ∑ y : Fin n → α, iidWeight p y * f y

theorem iidWeight_nonneg (p : FinDist α) {n : ℕ} (y : Fin n → α) : 0 ≤ iidWeight p y :=
  Finset.prod_nonneg fun _ _ => p.nonneg _

theorem iidWeight_sum_one (p : FinDist α) (n : ℕ) : ∑ y : Fin n → α, iidWeight p y = 1 := by
  unfold iidWeight
  rw [← Fintype.prod_sum (fun (_ : Fin n) (a : α) => p.prob a)]
  simp [p.sum_one]

theorem iidExp_const (p : FinDist α) (n : ℕ) (c : ℝ) : iidExp p n (fun _ => c) = c := by
  unfold iidExp
  rw [← Finset.sum_mul, iidWeight_sum_one, one_mul]

theorem iidExp_add (p : FinDist α) (n : ℕ) (f g : (Fin n → α) → ℝ) :
    iidExp p n (fun y => f y + g y) = iidExp p n f + iidExp p n g := by
  unfold iidExp
  rw [← Finset.sum_add_distrib]
  exact Finset.sum_congr rfl fun y _ => by ring

theorem iidExp_const_mul (p : FinDist α) (n : ℕ) (c : ℝ) (f : (Fin n → α) → ℝ) :
    iidExp p n (fun y => c * f y) = c * iidExp p n f := by
  unfold iidExp
  rw [Finset.mul_sum]
  exact Finset.sum_congr rfl fun y _ => by ring

theorem iidExp_sum {ι : Type*} [Fintype ι] (p : FinDist α) (n : ℕ) (f : ι → (Fin n → α) → ℝ) :
    iidExp p n (fun y => ∑ i, f i y) = ∑ i, iidExp p n (f i) := by
  unfold iidExp
  simp_rw [Finset.mul_sum]
  exact Finset.sum_comm

theorem iidExp_succ (p : FinDist α) (n : ℕ) (F : (Fin (n + 1) → α) → ℝ) :
    iidExp p (n + 1) F = ∑ b, p.prob b * iidExp p n (fun y => F (Fin.cons b y)) := by
  unfold iidExp
  rw [← Fintype.sum_equiv (Fin.consEquiv (fun _ : Fin (n + 1) => α))
    (fun q => iidWeight p (Fin.cons q.1 q.2 : Fin (n + 1) → α) * F (Fin.cons q.1 q.2)) _
    (fun q => rfl)]
  rw [Fintype.sum_prod_type]
  refine Finset.sum_congr rfl fun b _ => ?_
  rw [Finset.mul_sum]
  refine Finset.sum_congr rfl fun y _ => ?_
  simp only [iidWeight, Fin.prod_univ_succ, Fin.cons_zero, Fin.cons_succ]
  ring

noncomputable def cnt {n : ℕ} (y : Fin n → α) (a : α) : ℝ :=
  ∑ i, if y i = a then (1 : ℝ) else 0

theorem cnt_cons {n : ℕ} (b : α) (y : Fin n → α) (a : α) :
    cnt (Fin.cons b y : Fin (n + 1) → α) a = (if b = a then 1 else 0) + cnt y a := by
  unfold cnt
  rw [Fin.sum_univ_succ]
  simp only [Fin.cons_zero, Fin.cons_succ]

theorem cnt_zero (y : Fin 0 → α) (a : α) : cnt y a = 0 := by simp [cnt]

theorem iidExp_cnt (p : FinDist α) (n : ℕ) (a : α) :
    iidExp p n (fun y => cnt y a) = n * p.prob a := by
  induction n with
  | zero => simp [cnt_zero, iidExp_const]
  | succ n ih =>
    rw [iidExp_succ]
    simp_rw [cnt_cons, iidExp_add, iidExp_const, ih]
    simp_rw [mul_add, Finset.sum_add_distrib, ← Finset.sum_mul, p.sum_one]
    simp [Finset.sum_ite_eq']
    ring

theorem iidExp_cnt_sq (p : FinDist α) (n : ℕ) (a : α) :
    iidExp p n (fun y => cnt y a ^ 2) = n * p.prob a + n * (n - 1) * p.prob a ^ 2 := by
  induction n with
  | zero => simp [cnt_zero, iidExp_const]
  | succ n ih =>
    rw [iidExp_succ]
    have hsq : ∀ b (y : Fin n → α), cnt (Fin.cons b y : Fin (n + 1) → α) a ^ 2
        = (if b = a then 1 else 0) + (2 * (if b = a then 1 else 0)) * cnt y a + cnt y a ^ 2 := by
      intro b y
      rw [cnt_cons]
      split_ifs <;> ring
    simp_rw [hsq, iidExp_add, iidExp_const, iidExp_const_mul, iidExp_cnt, ih]
    simp_rw [mul_add, Finset.sum_add_distrib]
    have e1 : ∑ b, p.prob b * (if b = a then (1 : ℝ) else 0) = p.prob a := by simp
    have e2 : ∑ b, p.prob b * (2 * (if b = a then (1 : ℝ) else 0) * (n * p.prob a))
        = 2 * p.prob a * (n * p.prob a) := by
      simp [Finset.sum_ite_eq']; ring
    have e3 : ∀ c : ℝ, ∑ b, p.prob b * c = c := fun c => by
      rw [← Finset.sum_mul, p.sum_one, one_mul]
    rw [e1, e2, e3, e3]
    push_cast; ring

theorem iidExp_chiSq (p : FinDist α) (hp : ∀ a, 0 < p.prob a) (n : ℕ) (hn : 0 < n) :
    iidExp p n (fun y => ∑ a, (cnt y a / n) ^ 2 / p.prob a)
      = 1 + ((Fintype.card α : ℝ) - 1) / n := by
  have hn' : (n : ℝ) ≠ 0 := by exact_mod_cast hn.ne'
  rw [iidExp_sum]
  have hterm : ∀ a, iidExp p n (fun y => (cnt y a / n) ^ 2 / p.prob a)
      = 1 / n + ((n : ℝ) - 1) / n * p.prob a := by
    intro a
    have hpa := (hp a).ne'
    have : (fun y : Fin n → α => (cnt y a / n) ^ 2 / p.prob a)
        = fun y => (1 / ((n : ℝ) ^ 2 * p.prob a)) * cnt y a ^ 2 := by
      funext y; field_simp
    rw [this, iidExp_const_mul, iidExp_cnt_sq]
    field_simp
  simp_rw [hterm]
  rw [Finset.sum_add_distrib, ← Finset.mul_sum, p.sum_one, Finset.sum_const, Finset.card_univ,
    nsmul_eq_mul]
  field_simp
  ring

theorem symCount_extend {n : ℕ} (a0 : α) (y : Fin n → α) (a : α) :
    (symCount (fun i => if h : i < n then y ⟨i, h⟩ else a0) n a : ℝ) = cnt y a := by
  unfold symCount cnt
  rw [← Finset.sum_boole, Finset.sum_range]
  refine Finset.sum_congr rfl fun i _ => ?_
  simp [i.isLt]

#print axioms iidExp_succ
#print axioms iidExp_cnt
#print axioms iidExp_cnt_sq
#print axioms iidExp_chiSq
#print axioms symCount_extend

end S918Scope.BayesBudgetA
