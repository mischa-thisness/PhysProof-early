import Mathlib.Computability.Partrec
import Mathlib.Data.Rat.Denumerable
import Mathlib.Computability.Primrec.List
import PhysProof.Util.AssertPureKernel
import Mathlib.Tactic.Linarith
import Mathlib.Data.Nat.GCD.Basic

/-!
# Effective integer and rational data under the existing encodings

This module proves computability properties for Mathlib's actual integer and
rational instances. No alternative encoding is installed globally. The integer operations use the
existing zigzag code. For rationals, the raw reduced-fraction code is distinguished
from the ranked code inherited through `Primcodable.ofDenumerable`; a terminating
effective search bridges the two. These results provide arithmetic infrastructure,
not the finite-lattice spectral-gap decision procedure.
-/

/- PLAIN
A rational number has both a numerator-and-denominator record and a catalogue
number. The proof supplies an effective lookup between them, checking the actual
catalogue order rather than treating the catalogue number as the record itself.
confidence: 90
breaks: The catalogue is infinite; termination follows from the input rational's
existing record, with no uniform running-time bound claimed for the search.
-/

namespace PhysProof.EncodedIntegerRational

open Encodable

@[simp] theorem encode_int_ofNat (n : ℕ) : encode (n : ℤ) = 2 * n := rfl
@[simp] theorem encode_int_negSucc (n : ℕ) : encode (Int.negSucc n) = 2 * n + 1 := rfl

theorem primrec_int_ofNat : Primrec (fun n : ℕ => (n : ℤ)) := by
  apply Primrec.encode_iff.mp
  simpa only [encode_int_ofNat, id_eq] using Primrec.nat_mul.comp (Primrec.const 2) Primrec.id

theorem primrec_int_negSucc : Primrec Int.negSucc := by
  apply Primrec.encode_iff.mp
  simpa only [encode_int_negSucc, id_eq, Nat.succ_eq_add_one] using
    Primrec.succ.comp (Primrec.nat_mul.comp (Primrec.const 2) Primrec.id)

theorem primrec_int_natAbs : Primrec Int.natAbs := by
  apply (Primrec.nat_div.comp (Primrec.succ.comp Primrec.encode) (Primrec.const 2)).of_eq
  intro z
  cases z with
  | ofNat n => change (2 * n + 1) / 2 = n; omega
  | negSucc n => change (2 * n + 1 + 1) / 2 = n + 1; omega

theorem primrec_int_nonneg : PrimrecPred (fun z : ℤ => 0 ≤ z) := by
  apply (Primrec.eq.comp (Primrec.nat_mod.comp Primrec.encode (Primrec.const 2))
    (Primrec.const 0)).of_eq
  intro z
  cases z with
  | ofNat n => change (2 * n) % 2 = 0 ↔ (0 : ℤ) ≤ n; omega
  | negSucc n => change (2 * n + 1) % 2 = 0 ↔ (0 : ℤ) ≤ Int.negSucc n; omega

theorem primrec_int_toNat : Primrec Int.toNat := by
  apply (Primrec.ite primrec_int_nonneg
    (Primrec.nat_div.comp Primrec.encode (Primrec.const 2)) (Primrec.const 0)).of_eq
  intro z
  cases z with
  | ofNat n => change (if (0 : ℤ) ≤ n then (2 * n) / 2 else 0) = n; simp
  | negSucc n => change (if (0 : ℤ) ≤ Int.negSucc n then (2 * n + 1) / 2 else 0) = 0; simp

theorem primrec_int_subNatNat : Primrec₂ Int.subNatNat := by
  apply (Primrec.ite (Primrec.nat_le.comp Primrec.snd Primrec.fst)
    (primrec_int_ofNat.comp (Primrec.nat_sub.comp Primrec.fst Primrec.snd))
    (primrec_int_negSucc.comp (Primrec.pred.comp
      (Primrec.nat_sub.comp Primrec.snd Primrec.fst)))).of_eq
  rintro ⟨m,n⟩
  dsimp only
  split_ifs with h
  · exact (Int.subNatNat_of_le h).symm
  · exact (Int.subNatNat_of_lt (by omega)).symm

theorem primrec_int_neg : Primrec (fun z : ℤ => -z) := by
  apply (primrec_int_subNatNat.comp
    (Primrec.nat_sub.comp primrec_int_natAbs primrec_int_toNat)
    primrec_int_toNat).of_eq
  intro z
  rw [Int.subNatNat_eq_coe]
  cases z <;> simp [Int.natAbs]

theorem primrec_int_add : Primrec₂ (fun a b : ℤ => a + b) := by
  apply (primrec_int_subNatNat.comp
    (Primrec.nat_add.comp (primrec_int_toNat.comp Primrec.fst)
      (primrec_int_toNat.comp Primrec.snd))
    (Primrec.nat_add.comp ((primrec_int_toNat.comp primrec_int_neg).comp Primrec.fst)
      ((primrec_int_toNat.comp primrec_int_neg).comp Primrec.snd))).of_eq
  rintro ⟨a,b⟩
  dsimp only
  rw [Int.subNatNat_eq_coe]
  simp only [Nat.cast_add]
  have ha := Int.toNat_sub_toNat_neg a
  have hb := Int.toNat_sub_toNat_neg b
  omega

theorem primrec_int_sub : Primrec₂ (fun a b : ℤ => a - b) :=
  (primrec_int_add.comp Primrec.fst (primrec_int_neg.comp Primrec.snd)).of_eq
    (fun _ => (sub_eq_add_neg _ _).symm)

theorem primrec_int_mul : Primrec₂ (fun a b : ℤ => a * b) := by
  let mag : ℤ × ℤ → ℕ := fun p => p.1.natAbs * p.2.natAbs
  have hmag : Primrec mag := Primrec.nat_mul.comp
    (primrec_int_natAbs.comp Primrec.fst) (primrec_int_natAbs.comp Primrec.snd)
  have hsign : PrimrecPred (fun p : ℤ × ℤ => (0 ≤ p.1) ↔ (0 ≤ p.2)) :=
    (Primrec.eq.comp (primrec_int_nonneg.decide.comp Primrec.fst)
      (primrec_int_nonneg.decide.comp Primrec.snd)).of_eq (fun _ => by simp)
  apply (Primrec.ite hsign (primrec_int_ofNat.comp hmag)
    (primrec_int_neg.comp (primrec_int_ofNat.comp hmag))).of_eq
  rintro ⟨a,b⟩
  dsimp [mag]
  cases a <;> cases b <;>
    simp only [Int.ofNat_eq_natCast, Nat.cast_nonneg, iff_self, iff_true, iff_false,
      Int.negSucc_not_nonneg, not_true_eq_false, ↓reduceIte,
      Int.natAbs_natCast, Int.natAbs_negSucc, Nat.succ_eq_add_one, Nat.cast_add,
      Nat.cast_one]
  all_goals (simp only [Int.negSucc_eq]; nlinarith)

theorem primrec_int_le : PrimrecRel (fun a b : ℤ => a ≤ b) :=
  (primrec_int_nonneg.comp (primrec_int_sub.comp Primrec.snd Primrec.fst)).of_eq
    (fun _ => sub_nonneg)

assert_pure_kernel primrec_int_subNatNat
assert_pure_kernel primrec_int_neg
assert_pure_kernel primrec_int_add
assert_pure_kernel primrec_int_sub
assert_pure_kernel primrec_int_mul
assert_pure_kernel primrec_int_le

/-- Divisibility is an exact test of the natural remainder. -/
theorem primrec_nat_dvd : PrimrecRel (fun a b : ℕ => a ∣ b) :=
  (Primrec.eq.comp (Primrec.nat_mod.comp Primrec.snd Primrec.fst)
    (Primrec.const 0)).of_eq (fun _ => Nat.dvd_iff_mod_eq_zero.symm)

/-- A bounded divisor search computes gcd, including gcd(0,0). -/
theorem primrec_nat_gcd : Primrec₂ Nat.gcd := by
  have hp : PrimrecRel (fun p : ℕ × ℕ => fun k : ℕ => k ∣ p.1 ∧ k ∣ p.2) :=
    (primrec_nat_dvd.comp Primrec.snd (Primrec.fst.comp Primrec.fst)).and
      (primrec_nat_dvd.comp Primrec.snd (Primrec.snd.comp Primrec.fst))
  apply (Primrec.nat_findGreatest (Primrec.nat_add.comp Primrec.fst Primrec.snd) hp).of_eq
  rintro ⟨a,b⟩
  dsimp only
  apply Nat.findGreatest_eq_iff.mpr
  have hbnd : a.gcd b ≤ a + b := by
    by_cases ha : a = 0
    · simp [ha]
    · exact (Nat.gcd_le_left b (by omega)).trans (by omega)
  refine ⟨hbnd, fun _ => ⟨Nat.gcd_dvd_left _ _, Nat.gcd_dvd_right _ _⟩, ?_⟩
  intro k hk hkbound hd
  by_cases hz : a.gcd b = 0
  · have : a = 0 ∧ b = 0 := Nat.gcd_eq_zero_iff.mp hz
    omega
  · have hle := Nat.le_of_dvd (Nat.pos_of_ne_zero hz) (Nat.dvd_gcd hd.1 hd.2)
    omega

theorem primrec_nat_coprime : PrimrecRel Nat.Coprime :=
  (Primrec.eq.comp primrec_nat_gcd (Primrec.const 1)).of_eq
    (fun _ => Nat.coprime_iff_gcd_eq_one.symm)

assert_pure_kernel primrec_nat_gcd
assert_pure_kernel primrec_nat_coprime

/-- The original, unranked rational encoding, used only as intermediate data. -/
def rawRatCode (q : ℚ) : ℕ := @Encodable.encode ℚ Rat.instEncodable q

@[simp] theorem rawRatCode_eq (q : ℚ) :
    rawRatCode q = Nat.pair (encode q.num) q.den := rfl

/-- Exactly the canonical reduced fractions admitted by the raw encoding. -/
def RawRatValid (n : ℕ) : Prop :=
  0 < n.unpair.2 ∧ (Denumerable.ofNat ℤ n.unpair.1).natAbs.Coprime n.unpair.2

instance (n : ℕ) : Decidable (RawRatValid n) := inferInstanceAs
  (Decidable (0 < n.unpair.2 ∧
    (Denumerable.ofNat ℤ n.unpair.1).natAbs.Coprime n.unpair.2))

theorem rawRatValid_iff (n : ℕ) : RawRatValid n ↔ n ∈ Set.range rawRatCode := by
  constructor
  · intro hn
    let q : ℚ := ⟨Denumerable.ofNat ℤ n.unpair.1, n.unpair.2, Nat.ne_of_gt hn.1, hn.2⟩
    refine ⟨q, ?_⟩
    change Nat.pair (encode (Denumerable.ofNat ℤ n.unpair.1)) n.unpair.2 = n
    rw [show encode (Denumerable.ofNat ℤ n.unpair.1) = n.unpair.1 from
      Denumerable.encode_ofNat n.unpair.1]
    exact Nat.pair_unpair n
  · rintro ⟨q, rfl⟩
    simp only [RawRatValid, rawRatCode_eq, Nat.unpair_pair]
    rw [show Denumerable.ofNat ℤ (encode q.num) = q.num from Denumerable.ofNat_encode q.num]
    exact ⟨q.pos, q.reduced⟩

/-- Rank in the old raw-code range; this is the actual global rational code. -/
def rawRatRank (n : ℕ) : ℕ :=
  (List.range n).countP (fun k => @decide (k ∈ Set.range rawRatCode)
    (@Encodable.decidableRangeEncode ℚ Rat.instEncodable k))

theorem encode_rat_eq_rank (q : ℚ) :
    @encode ℚ (Primcodable.toEncodable) q = rawRatRank (rawRatCode q) := rfl

theorem primrec_rawRatValid : PrimrecPred RawRatValid :=
  (Primrec.nat_lt.comp (Primrec.const 0) (Primrec.snd.comp Primrec.unpair)).and
    (primrec_nat_coprime.comp
      (primrec_int_natAbs.comp ((Primrec.ofNat ℤ).comp (Primrec.fst.comp Primrec.unpair)))
      (Primrec.snd.comp Primrec.unpair))

theorem primrec_rawRatRank : Primrec rawRatRank := by
  apply (Primrec.list_length.comp
    ((Primrec.listFilter primrec_rawRatValid).comp Primrec.list_range)).of_eq
  intro n
  dsimp [rawRatRank]
  rw [List.countP_eq_length_filter]
  congr 1
  apply List.filter_congr
  intro k hk
  exact (@decide_eq_decide (RawRatValid k) (k ∈ Set.range rawRatCode)
    inferInstance (@Encodable.decidableRangeEncode ℚ Rat.instEncodable k)).mpr
      (rawRatValid_iff k)

assert_pure_kernel encode_rat_eq_rank
assert_pure_kernel primrec_rawRatValid
assert_pure_kernel primrec_rawRatRank

/-- Recover the reduced numerator/denominator code by unbounded effective search.
The search terminates because the supplied rational already provides a valid code. -/
theorem computable_rawRatCode : Computable rawRatCode := by
  let search : ℚ → ℕ → Option ℕ := fun q n =>
    if RawRatValid n ∧ rawRatRank n = @encode ℚ Primcodable.toEncodable q then some n else none
  have hp : PrimrecRel (fun q : ℚ => fun n : ℕ =>
      RawRatValid n ∧ rawRatRank n = @encode ℚ Primcodable.toEncodable q) :=
    (primrec_rawRatValid.comp Primrec.snd).and
      (Primrec.eq.comp (primrec_rawRatRank.comp Primrec.snd)
        (Primrec.encode.comp Primrec.fst))
  have hs : Computable₂ search :=
    (Primrec.ite hp (Primrec.option_some.comp Primrec.snd) (Primrec.const none)).to_comp
  apply (Partrec.rfindOpt hs).of_eq_tot
  intro q
  have hvalid : RawRatValid (rawRatCode q) := (rawRatValid_iff _).mpr ⟨q, rfl⟩
  have hdom : (Nat.rfindOpt (search q)).Dom := Nat.rfindOpt_dom.mpr
    ⟨rawRatCode q, rawRatCode q, by
      dsimp only [search]
      rw [if_pos ⟨hvalid, (encode_rat_eq_rank q).symm⟩]
      exact Option.mem_some_iff.mpr rfl⟩
  obtain ⟨r, hr⟩ := Part.dom_iff_mem.mp hdom
  obtain ⟨n, hn⟩ := Nat.rfindOpt_spec hr
  dsimp [search] at hn
  split_ifs at hn with h
  · have hrn : r = n := (Option.mem_some_iff.mp hn).symm
    obtain ⟨q', hq'⟩ := (rawRatValid_iff n).mp h.1
    have he : @encode ℚ Primcodable.toEncodable q' =
        @encode ℚ Primcodable.toEncodable q := by
      rw [encode_rat_eq_rank, hq']
      exact h.2
    have hqq : q' = q := @Encodable.encode_injective ℚ Primcodable.toEncodable q' q he
    have : r = rawRatCode q := by rw [hrn, ← hq', hqq]
    simpa only [this] using hr
  · simp at hn

theorem computable_rat_num : Computable Rat.num := by
  apply ((Primrec.ofNat ℤ).to_comp.comp
    ((Primrec.fst.comp Primrec.unpair).to_comp.comp computable_rawRatCode)).of_eq
  intro q
  simp only [rawRatCode_eq, Nat.unpair_pair]
  exact Denumerable.ofNat_encode q.num

theorem computable_rat_den : Computable Rat.den := by
  apply ((Primrec.snd.comp Primrec.unpair).to_comp.comp computable_rawRatCode).of_eq
  intro q
  simp only [rawRatCode_eq, Nat.unpair_pair]

assert_pure_kernel computable_rawRatCode
assert_pure_kernel computable_rat_num
assert_pure_kernel computable_rat_den

/-- Numerator and denominator can be retrieved together under the same instance. -/
theorem computable_rat_parts : Computable (fun q : ℚ => (q.num, q.den)) :=
  computable_rat_num.pair computable_rat_den

/-- The integer computation surface handles negative operands and zero. -/
theorem integer_arithmetic_control :
    (-7 : ℤ) * (-11) = 77 ∧ (-7 : ℤ) * 11 = -77 ∧
      (-7 : ℤ) + 7 = 0 ∧ Int.natAbs (-37) = 37 := by decide

/-- The rational projections return the reduced fraction, including negative signs. -/
theorem rational_reduction_control :
    ((-14 / 21 : ℚ).num, (-14 / 21 : ℚ).den) = (-2, 3) ∧
      ((0 : ℚ).num, (0 : ℚ).den) = (0, 1) := by
  have hn := Rat.num_div_eq_of_coprime (a := 2) (b := 3) (by decide) (by decide)
  have hd := Rat.den_div_eq_of_coprime (a := 2) (b := 3) (by decide) (by decide)
  norm_num at hn hd ⊢
  exact ⟨hn, by exact_mod_cast hd⟩

/-- Zero denominators and unreduced fractions are excluded by the actual raw codec. -/
theorem invalid_raw_code_control :
    ¬RawRatValid (Nat.pair (encode (2 : ℤ)) 4) ∧
      ¬RawRatValid (Nat.pair (encode (1 : ℤ)) 0) := by
  have h2 : Denumerable.ofNat ℤ (encode (2 : ℤ)) = 2 := Denumerable.ofNat_encode 2
  have h1 : Denumerable.ofNat ℤ (encode (1 : ℤ)) = 1 := Denumerable.ofNat_encode 1
  simp only [RawRatValid, Nat.unpair_pair, h2, h1]
  decide

example : encode (-37 : ℤ) = 73 := rfl
example : Computable (fun q : ℚ => q.num * (q.den : ℤ)) :=
  primrec_int_mul.to_comp.comp computable_rat_num
    (primrec_int_ofNat.to_comp.comp computable_rat_den)

#check primrec_int_add
#check primrec_int_mul
#check computable_rat_num
#check computable_rat_den

assert_pure_kernel computable_rat_parts
assert_pure_kernel integer_arithmetic_control
assert_pure_kernel rational_reduction_control
assert_pure_kernel invalid_raw_code_control
#print axioms computable_rat_num
#print axioms computable_rat_den

assert_pure_kernel primrec_int_ofNat
assert_pure_kernel primrec_int_negSucc
assert_pure_kernel primrec_int_natAbs
assert_pure_kernel primrec_int_nonneg
assert_pure_kernel primrec_int_toNat

end PhysProof.EncodedIntegerRational
