-- s704 scratch probe 2: von Klitzing SI-exact lock
import PhysProof.Validation.CondensedMatter.CondensedMatterClassicsTest

set_option autoImplicit false

namespace PhysProof

-- R_K = h/e^2 with SI-2019 exact h = 6.62607015e-34, e = 1.602176634e-19:
-- h/e^2 = 662607015e-42 / (1602176634e-28)^2 = 662607015 * 10^14 / 1602176634^2
theorem von_klitzing_1980_matches_si_exact_probe :
    ((662607015 * 10 ^ 14 : ℝ) / 1602176634 ^ 2) ∈ von_klitzing_1980_original.interval := by
  unfold Measurement.interval
  rw [Set.mem_Icc]
  constructor <;> · simp only [von_klitzing_1980_original]; push_cast; norm_num

-- Falsifiability sanity (NOT for the real file): a value 1 Ω off must fail.
example :
    ((662607015 * 10 ^ 14 : ℝ) / 1602176634 ^ 2) ∉
      Set.Icc ((258118 : ℝ) / 10 - 2 / 10) ((258118 : ℝ) / 10 + 2 / 10) := by
  rw [Set.mem_Icc]
  push Not
  intro h
  norm_num at h ⊢
  nlinarith [h]

end PhysProof
