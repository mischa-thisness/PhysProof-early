import PhysProof.Foundations.Probability.MartinLofRandomness

/-! Scoping file (designer, lens "adversary", 2026-10-04). Not a tracked module.

Paper S3.5: "In front of a screen full of white noise ... the data is boring as it does not
allow for further compression progress."

A3. A memorizing learner with a real lossless codec. If the compressor's own size is NOT
charged (one-part code) it earns exactly one bit of "compression progress" per step on
EVERY binary stream (so also on every incompressible one; no randomness predicate needed).
If the memory IS charged (two-part code) it earns exactly zero on every stream. -/

namespace SchmidhuberScope.Adversary

open PhysProof

/-- Encode history `h` given memorised list `m`: a flag bit, then either the part of `h`
    after `m` (when `m` is a prefix of `h`) or all of `h`. -/
def memEncode (m h : List Bool) : List Bool :=
  if m <+: h then false :: h.drop m.length else true :: h

/-- Decoder for `memEncode`. -/
def memDecode (m : List Bool) : List Bool → List Bool
  | false :: r => m ++ r
  | true :: r => r
  | [] => []

/-- The codec is lossless for every memory and every history. -/
theorem memDecode_memEncode (m h : List Bool) : memDecode m (memEncode m h) = h := by
  unfold memEncode
  split_ifs with hp
  · simpa [memDecode] using List.prefix_iff_eq_append.mp hp
  · simp [memDecode]

/-- One-part code length: bits of the encoded history only. -/
def onePart (m h : List Bool) : ℕ := (memEncode m h).length

/-- Two-part code length: bits of the memory plus bits of the encoded history. -/
def twoPart (m h : List Bool) : ℕ := m.length + (memEncode m h).length

theorem seqPrefix_succ (x : InfSequence) (t : ℕ) :
    seqPrefix x (t + 1) = seqPrefix x t ++ [x t] := by
  simp [seqPrefix, List.range_succ]

/-- Old compressor (memory = first `t` symbols) on the length-`t+1` history: 2 bits. -/
theorem onePart_old (x : InfSequence) (t : ℕ) :
    onePart (seqPrefix x t) (seqPrefix x (t + 1)) = 2 := by
  have hp : seqPrefix x t <+: seqPrefix x (t + 1) := by
    rw [seqPrefix_succ]; exact List.prefix_append _ _
  unfold onePart memEncode
  rw [if_pos hp, seqPrefix_succ, List.drop_left]
  rfl

/-- New compressor (memory = first `t+1` symbols) on the same history: 1 bit. -/
theorem onePart_new (x : InfSequence) (t : ℕ) :
    onePart (seqPrefix x (t + 1)) (seqPrefix x (t + 1)) = 1 := by
  unfold onePart memEncode
  rw [if_pos (List.prefix_refl _)]
  simp

/-- **One-part reward.** On every binary stream the memorizer's per-step compression
    progress (old compressor minus new compressor on the same history) is exactly 1 bit. -/
theorem memorizer_onePart_reward (x : InfSequence) (t : ℕ) :
    (onePart (seqPrefix x t) (seqPrefix x (t + 1)) : ℤ)
      - onePart (seqPrefix x (t + 1)) (seqPrefix x (t + 1)) = 1 := by
  rw [onePart_old, onePart_new]; norm_num

/-- **Two-part reward.** With the memory charged, the same learner earns exactly 0. -/
theorem memorizer_twoPart_reward (x : InfSequence) (t : ℕ) :
    (twoPart (seqPrefix x t) (seqPrefix x (t + 1)) : ℤ)
      - twoPart (seqPrefix x (t + 1)) (seqPrefix x (t + 1)) = 0 := by
  have h1 := onePart_old x t
  have h2 := onePart_new x t
  unfold onePart at h1 h2
  unfold twoPart
  rw [h1, h2, seqPrefix_length, seqPrefix_length]
  push_cast; omega

/-- Lifetime totals: `n` bits against `0` bits, for every stream `x`. -/
theorem memorizer_totals (x : InfSequence) (n : ℕ) :
    (∑ t ∈ Finset.range n, ((onePart (seqPrefix x t) (seqPrefix x (t + 1)) : ℤ)
        - onePart (seqPrefix x (t + 1)) (seqPrefix x (t + 1))) = n)
    ∧ (∑ t ∈ Finset.range n, ((twoPart (seqPrefix x t) (seqPrefix x (t + 1)) : ℤ)
        - twoPart (seqPrefix x (t + 1)) (seqPrefix x (t + 1))) = 0) := by
  constructor
  · simp [memorizer_onePart_reward]
  · simp [memorizer_twoPart_reward]

/-- The one-part "hindsight" code of every history is one bit: the code length that
    makes the progress possible is not a description length of the data at all. -/
theorem memorizer_onePart_hindsight (x : InfSequence) (n : ℕ) :
    onePart (seqPrefix x n) (seqPrefix x n) = 1 := by
  cases n with
  | zero => unfold onePart memEncode; rw [if_pos (List.prefix_refl _)]; simp
  | succ n => exact onePart_new x n

/-- The two-part hindsight code is never shorter than raw storage: `n + 1` bits. -/
theorem memorizer_twoPart_hindsight (x : InfSequence) (n : ℕ) :
    twoPart (seqPrefix x n) (seqPrefix x n) = n + 1 := by
  have h := memorizer_onePart_hindsight x n
  unfold onePart at h
  unfold twoPart
  rw [h, seqPrefix_length]

end SchmidhuberScope.Adversary

#print axioms SchmidhuberScope.Adversary.memDecode_memEncode
#print axioms SchmidhuberScope.Adversary.memorizer_onePart_reward
#print axioms SchmidhuberScope.Adversary.memorizer_twoPart_reward
#print axioms SchmidhuberScope.Adversary.memorizer_totals
#print axioms SchmidhuberScope.Adversary.memorizer_twoPart_hindsight
