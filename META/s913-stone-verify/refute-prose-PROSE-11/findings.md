# refute-prose-PROSE-11 — findings

## F1 (info, REASONED, reproduced) — evidence and location of PROSE-11 check out
- PhysProof/Targets/ItFromBitBridge.lean:931-936 is the section header
  "### Positive instance: the number operator on ℓ² (retire lens R5, s913)";
  lines 935-936 read "`1` is an eigenvalue, so every band around `1` carries spectral mass".
- The header was introduced by commit b17079352 (git diff 4ca183f9f b17079352 shows the
  three lines as additions).
- Declarations in the section (lines 938-977): numberOperatorMax_spectrum_empty_Ioo_zero_one,
  numberOperatorMax_spectralMeasure_vanishes_Ioo_zero_one,
  numberOperatorMax_spectralMeasure_univ_ne_zero. None mentions 1 ∈ spectrum or a band at 1.
- Tree-wide grep for "(1 : ℂ) ∈ numberOperatorMax.spectrum", "numberOperatorMax_one_mem",
  "Ioo (1 - " in PhysProof/**/*.lean: no hits. The only 1-at-N_max facts are
  numberOperatorMax_firstExcited_mem : (1:ℂ) ∈ numberOperatorMax.pointSpectrum
  (DiagonalOperatorSpectrum.lean:523) and numberOperatorMax_spectrum_eq (σ = ℕ, line 710).
  Neither is applied to a spectral measure anywhere.

## F2 (info, KERNEL-CHECKED) — the missing half is a 2+4-line consequence; the sentence is TRUE, just not landed
- lensX_01_band_at_one.lean, rc=0, 0 "sorry"/"error" lines in .out. Both
  `lensX_numberOperatorMax_one_mem_spectrum : (1:ℂ) ∈ numberOperatorMax.spectrum` (via
  numberOperatorMax_spectrum_eq) and
  `lensX_numberOperatorMax_band_one_ne_zero (ε) (hε : 0 < ε) :
     (diagOpMaxSpectralMeasure (fun n : ℕ => (n : ℝ)) (diagOpMax_isSelfAdjoint_direct _)).pvm.proj
       (Set.Ioo (1 - ε) (1 + ε)) ≠ OrthogonalProjection.zero`
  print `[propext, Classical.choice, Quot.sound]`.
- So the header's claim is mathematically true and derivable from landed material; the defect is
  overstated prose about what the section LANDS (not a false docstring). Medium stands.

## F3 (low, KERNEL-CHECKED) — PROSE-11's suggested fix has one imprecision
- lensX_02_fix_literal_shape.lean, rc=0, pure kernel: the fix's literal call shape
  `spectralMeasure_supportsSpectrum _ 1 h1 ε hε` elaborates when `h1` is a STANDALONE lemma
  `(1:ℂ) ∈ numberOperatorMax.spectrum` (T is then unified through the defeq numberOperatorMax ≡
  diagOpMax (fun n => ↑n) and ((1:ℝ):ℂ) ≡ 1). (The SUP-S3b refuter's R2 failure was the INLINE
  `by rw [numberOperatorMax_spectrum_eq]` route under `E := _`; PROSE-11's shape does not hit it.)
- Imprecision: the fix says the lemma comes "from DiagonalOperatorSpectrum". No such lemma exists
  there — DiagonalOperatorSpectrum.lean has numberOperatorMax_firstExcited_mem (pointSpectrum,
  :523), numberOperatorMax_zero_mem_spectrum (0, :715) and numberOperatorMax_spectrum_eq (:710).
  A `numberOperatorMax_one_mem_spectrum` must be ADDED (2 lines from _spectrum_eq). Reword option
  is accurate as written ("E(ℝ) = 1" matches proj_univ = id used in _univ_ne_zero).

## F4 (info, REASONED) — PROSE-11 duplicates SUP-S3b within this fleet
- META/s913-stone-verify/support/findings.md S3-b and its refuter refute-support-SUP-S3b (verdict
  NOT REFUTED, corrected fix refS3b_02_corrected_fix.lean rc=0) already cover the same sentence,
  same three theorems, same severity (medium). One repair closes both.
- No commit after b17079352 touches ItFromBitBridge.lean (git log empty); PhysProof.lean:938 pins
  only the vanishing instance — consistent with what landed, so nothing in the tree pre-empts the
  finding.

## VERDICT: NOT REFUTED. Claim and location reproduce; severity medium stands; fix needs the
## "from DiagonalOperatorSpectrum" phrase corrected to "derived from numberOperatorMax_spectrum_eq".
