import PhysProof.Foundations.ComputableAnalysis.EncodedIntegerRational
import Mathlib.NumberTheory.Zsqrtd.GaussianInt
import Mathlib.LinearAlgebra.Matrix.Hermitian
import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import Mathlib.GroupTheory.Perm.Fin
import Mathlib.Data.List.Permutation
import Mathlib.Data.List.FinRange

/-!
# Effective finite Gaussian-integer matrices

Flat integer-pair data carry a matrix of an explicitly supplied dimension.
Entries beyond the supplied list are zero. Arithmetic on the pairs is connected
to Mathlib's Gaussian-integer ring without installing a new encoding instance.
-/

namespace PhysProof.EncodedGaussianMatrix

open EncodedIntegerRational

abbrev Code := ℤ × ℤ
abbrev Data := ℕ × List Code

def toGaussian (z : Code) : GaussianInt := ⟨z.1, z.2⟩
def ofGaussian (z : GaussianInt) : Code := (z.re, z.im)

@[simp] theorem toGaussian_ofGaussian (z : GaussianInt) :
    toGaussian (ofGaussian z) = z := rfl
@[simp] theorem ofGaussian_toGaussian (z : Code) :
    ofGaussian (toGaussian z) = z := rfl

theorem toGaussian_injective : Function.Injective toGaussian := by
  intro z w h
  exact congrArg ofGaussian h

def add (z w : Code) : Code := (z.1 + w.1, z.2 + w.2)
def neg (z : Code) : Code := (-z.1, -z.2)
def mul (z w : Code) : Code :=
  (z.1 * w.1 - z.2 * w.2, z.1 * w.2 + z.2 * w.1)
def conjugate (z : Code) : Code := (z.1, -z.2)

@[simp] theorem toGaussian_add (z w : Code) :
    toGaussian (add z w) = toGaussian z + toGaussian w := rfl
@[simp] theorem toGaussian_neg (z : Code) :
    toGaussian (neg z) = -toGaussian z := rfl
@[simp] theorem toGaussian_mul (z w : Code) :
    toGaussian (mul z w) = toGaussian z * toGaussian w := by
  ext <;> simp [toGaussian, mul, sub_eq_add_neg]
@[simp] theorem toGaussian_conjugate (z : Code) :
    toGaussian (conjugate z) = star (toGaussian z) := rfl

theorem primrec_add : Primrec₂ add :=
  (primrec_int_add.comp (Primrec.fst.comp Primrec.fst)
    (Primrec.fst.comp Primrec.snd)).pair
    (primrec_int_add.comp (Primrec.snd.comp Primrec.fst)
      (Primrec.snd.comp Primrec.snd))

theorem primrec_neg : Primrec neg :=
  (primrec_int_neg.comp Primrec.fst).pair (primrec_int_neg.comp Primrec.snd)

theorem primrec_mul : Primrec₂ mul := by
  exact (primrec_int_sub.comp
    (primrec_int_mul.comp (Primrec.fst.comp Primrec.fst) (Primrec.fst.comp Primrec.snd))
    (primrec_int_mul.comp (Primrec.snd.comp Primrec.fst) (Primrec.snd.comp Primrec.snd))).pair
    (primrec_int_add.comp
      (primrec_int_mul.comp (Primrec.fst.comp Primrec.fst) (Primrec.snd.comp Primrec.snd))
      (primrec_int_mul.comp (Primrec.snd.comp Primrec.fst) (Primrec.fst.comp Primrec.snd)))

theorem primrec_conjugate : Primrec conjugate :=
  Primrec.fst.pair (primrec_int_neg.comp Primrec.snd)

/-- Row-major lookup with zero padding; extra list entries are ignored. -/
def entry (d : Data) (i j : ℕ) : Code := d.2.getD (i * d.1 + j) (0, 0)

def toMatrix (d : Data) : Matrix (Fin d.1) (Fin d.1) GaussianInt :=
  fun i j => toGaussian (entry d i j)

theorem primrec_entry : Primrec₂ (fun d : Data => fun ij : ℕ × ℕ => entry d ij.1 ij.2) :=
  (Primrec.list_getD (0, 0)).comp (Primrec.snd.comp Primrec.fst)
    (Primrec.nat_add.comp
      (Primrec.nat_mul.comp (Primrec.fst.comp Primrec.snd) (Primrec.fst.comp Primrec.fst))
      (Primrec.snd.comp Primrec.snd))

private theorem primrec_bounded_forall {α : Type*} [Primcodable α]
    {P : α → ℕ → Prop} {f : α → ℕ}
    (hP : PrimrecRel P) (hf : Primrec f) :
    PrimrecPred (fun a => ∀ i < f a, P a i) := by
  have hs : PrimrecRel (fun i : ℕ => fun a : α => P a i) :=
    hP.comp Primrec.snd Primrec.fst
  exact (hs.forall_mem_list.comp (Primrec.list_range.comp hf) Primrec.id).of_eq
    (fun _ => by simp)

/-- A finite test for equality to the conjugate transpose. -/
def Hermitian (d : Data) : Prop :=
  ∀ i < d.1, ∀ j < d.1, entry d i j = conjugate (entry d j i)

instance (d : Data) : Decidable (Hermitian d) := inferInstanceAs
  (Decidable (∀ i < d.1, ∀ j < d.1, entry d i j = conjugate (entry d j i)))

theorem primrec_hermitian : PrimrecPred Hermitian := by
  apply primrec_bounded_forall (f := Prod.fst) ?_ Primrec.fst
  apply primrec_bounded_forall (f := fun p : Data × ℕ => p.1.1) ?_
    (Primrec.fst.comp Primrec.fst)
  exact Primrec.eq.comp
    (primrec_entry.comp (Primrec.fst.comp Primrec.fst)
      ((Primrec.snd.comp Primrec.fst).pair Primrec.snd))
    (primrec_conjugate.comp (primrec_entry.comp (Primrec.fst.comp Primrec.fst)
      (Primrec.snd.pair (Primrec.snd.comp Primrec.fst))))

theorem hermitian_iff (d : Data) : Hermitian d ↔ (toMatrix d).IsHermitian := by
  constructor
  · intro h
    apply Matrix.ext
    intro i j
    exact (congrArg toGaussian (h i i.isLt j j.isLt)).symm
  · intro h i hi j hj
    apply toGaussian_injective
    exact (congrFun (congrFun h ⟨i, hi⟩) ⟨j, hj⟩).symm

/-- Insertion at every possible position is primitive recursive. -/
theorem primrec_permutationsAux : Primrec₂ (@List.permutations'Aux ℕ) := by
  let step : (ℕ × List ℕ) → ℕ × List ℕ × List (List ℕ) → List (List ℕ) :=
    fun a s => (a.1 :: s.1 :: s.2.1) :: s.2.2.map (fun t => s.1 :: t)
  have hstep : Primrec₂ step := by
    apply Primrec.list_cons.comp
    · exact Primrec.list_cons.comp (Primrec.fst.comp Primrec.fst)
        (Primrec.list_cons.comp (Primrec.fst.comp Primrec.snd)
          (Primrec.fst.comp (Primrec.snd.comp Primrec.snd)))
    · apply Primrec.list_map (Primrec.snd.comp (Primrec.snd.comp Primrec.snd))
      exact Primrec.list_cons.comp
        (Primrec.fst.comp (Primrec.snd.comp Primrec.fst)) Primrec.snd
  apply (Primrec.list_rec Primrec.snd
    (Primrec.list_cons.comp (Primrec.list_cons.comp Primrec.fst (Primrec.const []))
      (Primrec.const [])) hstep).of_eq
  rintro ⟨x, l⟩
  induction l with
  | nil => rfl
  | cons y l ih =>
    dsimp only [step] at ih ⊢
    rw [ih]
    rfl

/-- The elementary permutation enumeration, without a higher-order recursion. -/
theorem primrec_permutations : Primrec (@List.permutations' ℕ) := by
  have hstep : Primrec₂ (fun (_ : List ℕ) (s : ℕ × List (List ℕ)) =>
      s.2.flatMap (List.permutations'Aux s.1)) := by
    apply Primrec.list_flatMap (Primrec.snd.comp Primrec.snd)
    exact primrec_permutationsAux.comp (Primrec.fst.comp (Primrec.snd.comp Primrec.fst))
      Primrec.snd
  apply (Primrec.list_foldr Primrec.id (Primrec.const [[]]) hstep).of_eq
  intro l
  change List.foldr (fun b s => s.flatMap (List.permutations'Aux b)) [[]] l = _
  induction l with
  | nil => rfl
  | cons x l ih =>
    rw [List.foldr_cons, ih]
    rfl

def sum (l : List Code) : Code := l.foldr add (0, 0)
def product (l : List Code) : Code := l.foldr mul (1, 0)

theorem primrec_sum : Primrec sum :=
  Primrec.list_foldr Primrec.id (Primrec.const (0, 0)) (primrec_add.comp (Primrec.fst.comp Primrec.snd) (Primrec.snd.comp Primrec.snd)).to₂

theorem primrec_product : Primrec product :=
  Primrec.list_foldr Primrec.id (Primrec.const (1, 0)) (primrec_mul.comp (Primrec.fst.comp Primrec.snd) (Primrec.snd.comp Primrec.snd)).to₂

@[simp] theorem toGaussian_sum (l : List Code) :
    toGaussian (sum l) = (l.map toGaussian).sum := by
  induction l with
  | nil => rfl
  | cons x l ih =>
    change toGaussian (add x (sum l)) = _
    simp only [toGaussian_add, List.map_cons, List.sum_cons, ih]

@[simp] theorem toGaussian_product (l : List Code) :
    toGaussian (product l) = (l.map toGaussian).prod := by
  induction l with
  | nil => rfl
  | cons x l ih =>
    change toGaussian (mul x (product l)) = _
    simp only [toGaussian_mul, List.map_cons, List.prod_cons, ih]

private theorem primrec_int_product : Primrec (List.prod : List ℤ → ℤ) := by
  apply (Primrec.list_foldr Primrec.id (Primrec.const 1)
    (primrec_int_mul.comp (Primrec.fst.comp Primrec.snd) (Primrec.snd.comp Primrec.snd)).to₂).of_eq
  intro l
  change List.foldr (fun x y : ℤ => x * y) 1 l = l.prod
  induction l with
  | nil => rfl
  | cons x l ih => simp only [List.foldr_cons, List.prod_cons, ih]

/-- The sign of a permutation list, expressed using only comparisons and products. -/
def permutationSign (l : List ℕ) : ℤ :=
  ((List.range l.length).map fun j =>
    ((List.range j).map fun i => if l.getD i 0 < l.getD j 0 then (1 : ℤ) else -1).prod).prod

theorem primrec_permutationSign : Primrec permutationSign := by
  have inner : Primrec (fun p : List ℕ × ℕ =>
      ((List.range p.2).map fun i =>
        if p.1.getD i 0 < p.1.getD p.2 0 then (1 : ℤ) else -1).prod) := by
    apply primrec_int_product.comp
    apply Primrec.list_map (Primrec.list_range.comp Primrec.snd)
    apply Primrec.ite ?_ (Primrec.const 1) (Primrec.const (-1))
    exact Primrec.nat_lt.comp
      ((Primrec.list_getD 0).comp (Primrec.fst.comp Primrec.fst) Primrec.snd)
      ((Primrec.list_getD 0).comp (Primrec.fst.comp Primrec.fst)
        (Primrec.snd.comp Primrec.fst))
  exact primrec_int_product.comp
    (Primrec.list_map (Primrec.list_range.comp Primrec.list_length) inner)

/-- Leibniz determinant computed entirely from finite integer-pair data. -/
def determinant (d : Data) : Code :=
  sum (((List.range d.1).permutations').map fun l =>
    mul (permutationSign l, 0)
      (product ((List.range d.1).map fun i => entry d (l.getD i 0) i)))

theorem primrec_determinant : Primrec determinant := by
  apply primrec_sum.comp
  apply Primrec.list_map (primrec_permutations.comp (Primrec.list_range.comp Primrec.fst))
  apply primrec_mul.comp
  · exact (primrec_permutationSign.comp Primrec.snd).pair (Primrec.const 0)
  · apply primrec_product.comp
    apply Primrec.list_map (Primrec.list_range.comp (Primrec.fst.comp Primrec.fst))
    exact primrec_entry.comp (Primrec.fst.comp Primrec.fst)
      (((Primrec.list_getD 0).comp (Primrec.snd.comp Primrec.fst) Primrec.snd).pair
        Primrec.snd)

assert_pure_kernel primrec_sum
assert_pure_kernel primrec_product
assert_pure_kernel toGaussian_product
assert_pure_kernel primrec_permutationSign
assert_pure_kernel primrec_determinant

assert_pure_kernel primrec_hermitian
assert_pure_kernel hermitian_iff
assert_pure_kernel primrec_permutationsAux
assert_pure_kernel primrec_permutations

#check toMatrix
#check primrec_entry
assert_pure_kernel toGaussian_mul
assert_pure_kernel primrec_add
assert_pure_kernel primrec_neg
assert_pure_kernel primrec_mul
assert_pure_kernel primrec_conjugate
assert_pure_kernel primrec_entry

end PhysProof.EncodedGaussianMatrix
