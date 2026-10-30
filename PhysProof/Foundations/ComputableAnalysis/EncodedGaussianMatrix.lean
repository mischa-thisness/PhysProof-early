import PhysProof.Foundations.ComputableAnalysis.EncodedIntegerRational
import Mathlib.NumberTheory.Zsqrtd.GaussianInt
import Mathlib.LinearAlgebra.Matrix.Hermitian
import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import Mathlib.GroupTheory.Perm.Fin
import Mathlib.Data.List.Permutation
import Mathlib.Data.List.FinRange
import Mathlib.Data.List.GetD
import Mathlib.Algebra.BigOperators.Fin

/-!
# Effective finite Gaussian-integer matrices

Flat integer-pair data carry a matrix of an explicitly supplied dimension.
Entries beyond the supplied list are zero. Arithmetic on the pairs is connected
to Mathlib's Gaussian-integer ring without installing a new encoding instance.
The finite permutation algorithm is proved equal to the actual determinant.
Shifted leading blocks support exact nonzero and sign tests on its real part.
These are primitive-recursive functions, without an efficiency claim: the
permutation enumeration grows factorially. No spectral-gap assertion is made here.
-/

-- Expose matrix function types to Lean 4.36 tactic matching.
attribute [local implicit_reducible] Matrix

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
  Primrec.list_foldr Primrec.id (Primrec.const (0, 0))
    (primrec_add.comp (Primrec.fst.comp Primrec.snd) (Primrec.snd.comp Primrec.snd)).to₂

theorem primrec_product : Primrec product :=
  Primrec.list_foldr Primrec.id (Primrec.const (1, 0))
    (primrec_mul.comp (Primrec.fst.comp Primrec.snd) (Primrec.snd.comp Primrec.snd)).to₂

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

def permutationList {n : ℕ} (σ : Equiv.Perm (Fin n)) : List ℕ :=
  List.ofFn (fun i => (σ i).val)

@[simp] theorem permutationList_length {n : ℕ} (σ : Equiv.Perm (Fin n)) :
    (permutationList σ).length = n := List.length_ofFn

@[simp] theorem permutationList_getD {n : ℕ} (σ : Equiv.Perm (Fin n)) (i : Fin n) :
    (permutationList σ).getD i 0 = (σ i).val := by
  rw [List.getD_eq_getElem _ _ (by simp)]
  simp [permutationList]

theorem permutationList_perm {n : ℕ} (σ : Equiv.Perm (Fin n)) :
    List.Perm (permutationList σ) (List.range n) := by
  simpa [permutationList, List.ofFn_eq_map, Function.comp_def] using σ.ofFn_comp_perm Fin.val

private theorem prod_range_eq_fin {M : Type*} [CommMonoid M] (n : ℕ) (f : ℕ → M) :
    ((List.range n).map f).prod = ∏ i : Fin n, f i := by
  rw [← List.prod_toFinset f List.nodup_range, List.toFinset_range]
  exact Finset.prod_range f

private theorem prod_range_eq_Iio {M : Type*} [CommMonoid M] {n : ℕ}
    (j : Fin n) (f : ℕ → M) :
    ((List.range j.val).map f).prod = ∏ i ∈ Finset.Iio j, f i.val := by
  rw [← List.prod_toFinset f List.nodup_range, List.toFinset_range]
  symm
  apply Finset.prod_bij (fun i _ => i.val)
  · intro i hi
    have hij : i < j := Finset.mem_Iio.mp hi
    exact Finset.mem_range.mpr hij
  · intro i hi k hk h
    exact Fin.ext h
  · intro i hi
    refine ⟨⟨i, (Finset.mem_range.mp hi).trans j.isLt⟩, ?_, rfl⟩
    exact Finset.mem_Iio.mpr (Finset.mem_range.mp hi)
  · intro i hi
    rfl

/-- The computed comparison product is exactly the mathematical permutation sign. -/
theorem permutationSign_eq {n : ℕ} (σ : Equiv.Perm (Fin n)) :
    permutationSign (permutationList σ) = (σ.sign : ℤ) := by
  rw [permutationSign, permutationList_length, prod_range_eq_fin]
  have hsign := congrArg (fun u : ℤˣ => (u : ℤ)) σ.sign_eq_prod_prod_Iio
  rw [hsign]
  simp only [Units.coe_prod]
  apply Finset.prod_congr rfl
  intro j hj
  rw [prod_range_eq_Iio j]
  apply Finset.prod_congr rfl
  intro i hi
  simp only [permutationList_getD]
  simp only [Fin.lt_def]
  split_ifs <;> rfl

theorem permutationList_injective {n : ℕ} :
    Function.Injective (permutationList : Equiv.Perm (Fin n) → List ℕ) := by
  intro σ τ h
  ext i
  exact congrFun (List.ofFn_injective h) i

theorem exists_permutationList {n : ℕ} {l : List ℕ}
    (h : List.Perm l (List.range n)) :
    ∃ σ : Equiv.Perm (Fin n), permutationList σ = l := by
  have hlen : l.length = n := h.length_eq.trans List.length_range
  subst n
  have hnd : l.Nodup := h.nodup_iff.mpr List.nodup_range
  let f : Fin l.length → Fin l.length := fun i =>
    ⟨l.get i, List.mem_range.mp (h.mem_iff.mp (List.get_mem l i))⟩
  have hf : Function.Injective f := by
    intro i j hij
    exact hnd.injective_get (congrArg Fin.val hij)
  let σ : Equiv.Perm (Fin l.length) := Equiv.ofBijective f
    ⟨hf, Finite.surjective_of_injective hf⟩
  refine ⟨σ, ?_⟩
  apply List.ext_getElem
  · simp
  · intro i hi hj
    simp [permutationList, σ, f]

/-- The computed finite expression agrees with Mathlib's determinant in every dimension. -/
theorem toGaussian_determinant (d : Data) :
    toGaussian (determinant d) = Matrix.det (toMatrix d) := by
  classical
  let term : List ℕ → GaussianInt := fun l =>
    toGaussian (permutationSign l, 0) *
      (((List.range d.1).map fun i => toGaussian (entry d (l.getD i 0) i))).prod
  have hnd : ((List.range d.1).permutations').Nodup :=
    (List.permutations_perm_permutations' _).nodup_iff.mp
      (List.nodup_permutations _ List.nodup_range)
  have hsum : toGaussian (determinant d) =
      ∑ l ∈ ((List.range d.1).permutations').toFinset, term l := by
    rw [List.sum_toFinset term hnd]
    simp only [determinant, toGaussian_sum, List.map_map, Function.comp_def,
      toGaussian_mul, toGaussian_product, term]
  rw [hsum, Matrix.det_apply']
  symm
  apply Finset.sum_bij (fun σ _ => permutationList σ)
  · intro σ hσ
    exact List.mem_toFinset.mpr (List.mem_permutations'.mpr (permutationList_perm σ))
  · intro σ hσ τ hτ h
    exact permutationList_injective h
  · intro l hl
    obtain ⟨σ, hσ⟩ := exists_permutationList (List.mem_permutations'.mp
      (List.mem_toFinset.mp hl))
    exact ⟨σ, Finset.mem_univ _, hσ⟩
  · intro σ hσ
    dsimp only [term]
    rw [permutationSign_eq, prod_range_eq_fin]
    simp only [permutationList_getD]
    rfl

/-- Integer-scaled leading principal submatrix, shifted by an integer scalar. -/
def leadingShift (d : Data) (k : ℕ) (a b : ℤ) : Data :=
  let m := min k d.1
  (m, (List.range (m * m)).map fun t =>
    add (mul (b, 0) (entry d (t / m) (t % m)))
      (if t / m = t % m then (-a, 0) else (0, 0)))

@[simp] theorem leadingShift_dim (d : Data) (k : ℕ) (a b : ℤ) :
    (leadingShift d k a b).1 = min k d.1 := rfl

theorem primrec_leadingShift :
    Primrec (fun p : Data × (ℕ × (ℤ × ℤ)) => leadingShift p.1 p.2.1 p.2.2.1 p.2.2.2) := by
  let m : Data × (ℕ × (ℤ × ℤ)) → ℕ := fun p => min p.2.1 p.1.1
  have hm : Primrec m := Primrec.nat_min.comp (Primrec.fst.comp Primrec.snd)
    (Primrec.fst.comp Primrec.fst)
  have ha : Primrec (fun p : Data × (ℕ × (ℤ × ℤ)) => p.2.2.1) :=
    Primrec.fst.comp (Primrec.snd.comp Primrec.snd)
  have hb : Primrec (fun p : Data × (ℕ × (ℤ × ℤ)) => p.2.2.2) :=
    Primrec.snd.comp (Primrec.snd.comp Primrec.snd)
  apply hm.pair
  apply Primrec.list_map (Primrec.list_range.comp (Primrec.nat_mul.comp hm hm))
  have hr := Primrec.nat_div.comp Primrec.snd (hm.comp Primrec.fst)
  have hc := Primrec.nat_mod.comp Primrec.snd (hm.comp Primrec.fst)
  apply primrec_add.comp
  · exact primrec_mul.comp ((hb.comp Primrec.fst).pair (Primrec.const 0))
      (primrec_entry.comp (Primrec.fst.comp Primrec.fst) (hr.pair hc))
  · exact Primrec.ite (Primrec.eq.comp hr hc)
      ((primrec_int_neg.comp (ha.comp Primrec.fst)).pair (Primrec.const 0))
      (Primrec.const (0, 0))

theorem entry_leadingShift (d : Data) (k : ℕ) (a b : ℤ) (i j : ℕ)
    (hi : i < min k d.1) (hj : j < min k d.1) :
    entry (leadingShift d k a b) i j =
      add (mul (b, 0) (entry d i j)) (if i = j then (-a, 0) else (0, 0)) := by
  let m := min k d.1
  have hm : 0 < m := Nat.zero_lt_of_lt hi
  have hidx : i * m + j < m * m := by
    change i < m at hi
    change j < m at hj
    have hprod := Nat.mul_le_mul_right m (Nat.succ_le_iff.mpr hi)
    nlinarith
  have hdiv : (i * m + j) / m = i := by
    rw [Nat.mul_comm i m, Nat.mul_add_div hm, Nat.div_eq_of_lt hj, Nat.add_zero]
  have hmod : (i * m + j) % m = j := Nat.mul_add_mod_of_lt hj
  change ((List.range (m * m)).map fun t =>
    add (mul (b, 0) (entry d (t / m) (t % m)))
      (if t / m = t % m then (-a, 0) else (0, 0))).getD (i * m + j) (0, 0) = _
  rw [List.getD_eq_getElem _ _ (by simpa using hidx)]
  simp only [List.getElem_map, List.getElem_range, hdiv, hmod]

theorem toMatrix_leadingShift_apply (d : Data) (k : ℕ) (a b : ℤ)
    (i j : Fin (min k d.1)) :
    toMatrix (leadingShift d k a b) i j =
      (b : GaussianInt) * toMatrix d (Fin.castLE (min_le_right k d.1) i)
        (Fin.castLE (min_le_right k d.1) j) -
      (if i = j then (a : GaussianInt) else 0) := by
  change toGaussian (entry (leadingShift d k a b) i j) = _
  rw [entry_leadingShift d k a b i j i.isLt j.isLt, toGaussian_add, toGaussian_mul]
  by_cases hij : i = j
  · subst j
    simp only [ite_true]
    rfl
  · have hv : i.val ≠ j.val := fun h => hij (Fin.ext h)
    simp only [hv, hij, ite_false, sub_zero]
    change (b : GaussianInt) * toGaussian (entry d i j) + 0 =
      (b : GaussianInt) * toGaussian (entry d i j)
    exact add_zero _

theorem toComplex_determinant (d : Data) :
    GaussianInt.toComplex (toGaussian (determinant d)) =
      Matrix.det ((toMatrix d).map GaussianInt.toComplex) := by
  rw [toGaussian_determinant, GaussianInt.toComplex.map_det]
  rfl

theorem determinant_re (d : Data) :
    ((determinant d).1 : ℝ) =
      (Matrix.det ((toMatrix d).map GaussianInt.toComplex)).re := by
  have h := congrArg Complex.re (toComplex_determinant d)
  simpa [GaussianInt.toComplex_def, toGaussian] using h

theorem determinant_re_neg_iff (d : Data) :
    (determinant d).1 < 0 ↔
      (Matrix.det ((toMatrix d).map GaussianInt.toComplex)).re < 0 := by
  rw [← determinant_re]
  exact_mod_cast (Iff.rfl : (determinant d).1 < 0 ↔ (determinant d).1 < 0)

theorem determinant_re_ne_zero_iff (d : Data) :
    (determinant d).1 ≠ 0 ↔
      (Matrix.det ((toMatrix d).map GaussianInt.toComplex)).re ≠ 0 := by
  rw [← determinant_re]
  exact_mod_cast (Iff.rfl : (determinant d).1 ≠ 0 ↔ (determinant d).1 ≠ 0)

attribute [local implicit_reducible] leadingShift

/-- The complex matrix of the shifted data, with the precise leading-submatrix convention. -/
theorem toComplexMatrix_leadingShift (d : Data) (k : ℕ) (a b : ℤ) :
    (toMatrix (leadingShift d k a b)).map GaussianInt.toComplex =
      (b : ℂ) • ((toMatrix d).map GaussianInt.toComplex).submatrix
        (Fin.castLE (min_le_right k d.1)) (Fin.castLE (min_le_right k d.1)) -
      (a : ℂ) • (1 : Matrix (Fin (min k d.1)) (Fin (min k d.1)) ℂ) := by
  apply Matrix.ext
  intro i j
  change GaussianInt.toComplex (toMatrix (leadingShift d k a b) i j) =
    (b : ℂ) * GaussianInt.toComplex (toMatrix d
      (Fin.castLE (min_le_right k d.1) i) (Fin.castLE (min_le_right k d.1) j)) -
    (a : ℂ) * (if i = j then 1 else 0)
  simp only [toMatrix_leadingShift_apply, map_sub, map_mul, map_intCast]
  split_ifs <;> simp_all

theorem primrec_shiftDeterminant :
    Primrec (fun p : Data × (ℕ × (ℤ × ℤ)) =>
      determinant (leadingShift p.1 p.2.1 p.2.2.1 p.2.2.2)) :=
  primrec_determinant.comp primrec_leadingShift

theorem primrec_determinant_negative : PrimrecPred (fun d => (determinant d).1 < 0) :=
  ((primrec_int_le.comp (Primrec.const 0) (Primrec.fst.comp primrec_determinant)).not).of_eq
    (fun _ => not_le)

theorem primrec_determinant_nonzero : PrimrecPred (fun d => (determinant d).1 ≠ 0) :=
  (Primrec.eq.comp (Primrec.fst.comp primrec_determinant) (Primrec.const 0)).not

/-- A genuinely complex Hermitian example with determinant five. -/
def complexControl : Data := (2, [(2, 0), (0, 1), (0, -1), (3, 0)])

theorem complexControl_determinant : determinant complexControl = (5, 0) := by
  rfl

theorem complexControl_hermitian : Hermitian complexControl := by
  decide

theorem nonHermitian_control : ¬Hermitian (2, [(0, 0), (1, 0), (0, 0), (0, 0)]) := by
  decide

theorem determinant_zero_dimension (l : List Code) : determinant (0, l) = (1, 0) := rfl

theorem complexControl_shifted :
    determinant (leadingShift complexControl 2 1 2) = (11, 0) := by rfl

/-- Both sign boundaries occur for actual matrices, including a singular one. -/
theorem complexControl_negative_shift :
    determinant (leadingShift complexControl 2 2 1) = (-1, 0) := by rfl

theorem singular_control :
    determinant (2, [(1, 0), (0, 0), (0, 0), (0, 0)]) = (0, 0) := by rfl

theorem zero_padding_control : entry (2, [(3, 4)]) 1 1 = (0, 0) := rfl

assert_pure_kernel complexControl_determinant
assert_pure_kernel complexControl_hermitian
assert_pure_kernel nonHermitian_control
assert_pure_kernel determinant_zero_dimension
assert_pure_kernel complexControl_shifted
assert_pure_kernel zero_padding_control
assert_pure_kernel complexControl_negative_shift
assert_pure_kernel singular_control

assert_pure_kernel toComplexMatrix_leadingShift
assert_pure_kernel primrec_shiftDeterminant
assert_pure_kernel primrec_determinant_negative
assert_pure_kernel primrec_determinant_nonzero

assert_pure_kernel primrec_leadingShift
assert_pure_kernel toMatrix_leadingShift_apply
assert_pure_kernel determinant_re_neg_iff
assert_pure_kernel determinant_re_ne_zero_iff

assert_pure_kernel toGaussian_determinant

assert_pure_kernel permutationSign_eq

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
#check primrec_shiftDeterminant
#check toComplexMatrix_leadingShift
#print axioms toGaussian_determinant
#print axioms primrec_shiftDeterminant
assert_pure_kernel toGaussian_mul
assert_pure_kernel primrec_add
assert_pure_kernel primrec_neg
assert_pure_kernel primrec_mul
assert_pure_kernel primrec_conjugate
assert_pure_kernel primrec_entry

end PhysProof.EncodedGaussianMatrix
