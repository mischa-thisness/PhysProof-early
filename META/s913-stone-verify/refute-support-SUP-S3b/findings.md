# refute-support-SUP-S3b findings

## R1 — REASONED (tree read): the cited location and claim reproduce
- ItFromBitBridge.lean:931-936 header text confirmed verbatim ("Both halves of the support
  equation ... `1` is an eigenvalue, so every band around `1` carries spectral mass").
- Header introduced in b17079352 (git diff 4ca183f9f b17079352 shows it as added); no commit
  after b17079352 touches PhysProof/Targets/ItFromBitBridge.lean (git log b17079352..HEAD empty).
- grep `theorem numberOperatorMax_` tree-wide: DiagonalOperatorSpectrum.lean has spectrum/pointSpectrum
  facts only (no spectral-measure band statement); ItFromBitBridge.lean has exactly the three theorems
  named by the finding (lines 940, 952, 962). No landed theorem states a nonzero band around 1.
- `_univ_ne_zero` (line 962) is E(ℝ) ≠ 0, not the support half.
- Support-lens source text (support/findings.md S3-b) matches the finding as forwarded.

## R2 — KERNEL-CHECKED (refS3b_01_fix_verbatim.lean, rc=1): the finding's SUGGESTED FIX does not compile
The suggested fix verbatim (`spectralMeasure_supportsSpectrum _ 1 (by rw [numberOperatorMax_spectrum_eq]; exact ⟨1, by norm_num⟩) ε hε`)
fails: with `E := _`, the implicit `T` is inferred from `diagOpMaxSpectralMeasure`'s type as `diagOpMax (fun n => ↑n)`, and
`rw` (reducible transparency) does not unfold the plain def `numberOperatorMax`:
  error: Tactic `rewrite` failed: Did not find an occurrence of the pattern numberOperatorMax.spectrum
  in the target expression ↑1 ∈ (diagOpMax fun n => ↑n).spectrum
#print axioms then lists sorryAx (elaboration error). The support lens's own probe worked only because it routed through
`abbrev N := numberOperatorMax` / `abbrev EN : SpectralMeasure N hN` (reducible), which the suggested in-file text does not.
Defect of the finding: fix text as written would not land. Claim unaffected.

## R3 — KERNEL-CHECKED (refS3b_02_corrected_fix.lean, rc=0, no sorry, axioms [propext, Classical.choice, Quot.sound]):
corrected fix compiles in the file's context (namespace PhysProof, open Set, `open UnboundedOperator in`):
  theorem numberOperatorMax_spectralMeasure_band_one_ne_zero (ε : ℝ) (hε : 0 < ε) :
      (diagOpMaxSpectralMeasure (fun n : ℕ => (n : ℝ))
        (diagOpMax_isSelfAdjoint_direct _)).pvm.proj (Set.Ioo (1 - ε) (1 + ε))
        ≠ OrthogonalProjection.zero :=
    spectralMeasure_supportsSpectrum (T := numberOperatorMax) (diagOpMaxSpectralMeasure _ _) 1
      (by rw [numberOperatorMax_spectrum_eq]; exact ⟨1, by norm_num⟩) ε hε
(explicit `(T := numberOperatorMax)`, the same pattern the landed `_vanishes_Ioo_zero_one` uses). Independently reproduces
the support lens's evidence that the missing half is a 3-line consequence.

## R4 — KERNEL-CHECKED FALSITY CONTROL (same probe, rc=0, pure kernel): the fix's statement is centre-sensitive
`mutant_band_half_ne_zero_is_false : ¬ (E.pvm.proj (Ioo (1/2 - 1/4) (1/2 + 1/4)) ≠ 0)` is kernel-refuted via the landed
`numberOperatorMax_spectralMeasure_vanishes_Ioo_zero_one`. So the band-around-1 theorem is not a vacuously true shape.

## R5 — REASONED (tree read), context on severity
- The landing commit message (b17079352) describes the instance honestly: "positive instance on the number operator
  (vanishing on (0,1), E(R) != 0)". Only the in-file header (ItFromBitBridge.lean:933-936) says "Both halves".
- The earlier retire lens R5 (META/s913-land-verify/retire/findings.md:76-85) that the header cites established exactly the
  three landed theorems (vanishing half + E(univ) ≠ 0); the "both halves ... every band around 1" sentence was added at landing
  beyond what R5 established. PhysProof.lean:938 pins only the vanishing instance (consistent with what landed).
- The prose sentence is mathematically TRUE (R3), so this is not a false docstring (high); it is overstated prose about what is
  landed (medium). Severity medium stands.

## VERDICT: NOT REFUTED. Claim reproduces (R1); suggested fix text is broken (R2) — replace with R3's text (or reword header).
