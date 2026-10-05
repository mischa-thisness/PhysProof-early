#!/usr/bin/env python3
"""Reviewer edit pass 1 (Lean code only): lint + robustness repairs.

Every replacement must match EXACTLY ONCE, or the script aborts without writing.
"""
import sys

path = sys.argv[1]
src = open(path, encoding="utf-8").read()
orig = src

def rep(old, new, count=1):
    global src
    n = src.count(old)
    if n != count:
        sys.exit(f"ABORT: expected {count} match(es), found {n} for:\n{old}")
    src = src.replace(old, new)

# ---- 1. `show` that changes the goal -> `change` (13 uses; linter.style.show) ----
shows = [
    "  show ∑ x, w.prob θ * (K θ).prob x = w.prob θ\n",
    "  show w.prob θ * (K θ).prob x / evidence w K x = 0\n",
    "  show w.prob θ * (K θ).prob x / evidence w K x = w.prob θ\n",
    "    show d.prob (a, b) / d.fst.prob a = 0\n",
    "    show d.fst.prob a * (d.prob (a, b) / d.fst.prob a\n",
    "      show d.prob (a, b) / d.fst.prob a = 0\n",
    "      show d.prob (a, b) / d.fst.prob a = d.snd.prob b\n",
    "    show w.prob θ * (K θ).prob x = evidence w K x * w.prob θ\n",
    "    show w.prob θ * (K θ).prob x = (K θ₀).prob x * w.prob θ\n",
    "  show p.prob θ * (dirac θ).prob x = _\n",
    "  show ∑ θ, p.prob θ * (dirac θ).prob x = p.prob x\n",
    "  show bayesSurprise (reveal p) x = - Real.log (p.prob x)\n",
    "    show (reveal p).prob (x, θ) / (reveal p).fst.prob x = (dirac x).prob θ\n",
]
for s in shows:
    # anchor at line start so a 4-space pattern cannot match inside a 6-space line
    rep("\n" + s, "\n" + s.replace("show ", "change ", 1))

# ---- 2. evidence_le_one: bounded simp ----
rep("    _ = 1 := by simp [w.sum_one]\n",
    "    _ = 1 := by simp only [mul_one]; exact w.sum_one\n")

# ---- 3. bayesUpdate_eq_prior_of_const_on_support: explicit cancel instead of field_simp ----
rep("  · rw [hc θ hp]; field_simp\n",
    "  · rw [hc θ hp]; exact mul_div_cancel_right₀ _ hcpos.ne'\n")

# ---- 4. bayesSurprise_mixJoint: use the bridge lemma instead of `congr 1` + implicit rfl ----
rep("  rw [dif_pos hpos, snd_mixJoint]\n  congr 1\n",
    "  rw [dif_pos hpos, snd_mixJoint]\n"
    "  exact congrArg (fun q => klDivD q w) (condSnd_mixJoint w K x h)\n")

# ---- 5. expected_bayesSurprise_eq_mutualInfo: explicit cancel instead of field_simp ----
rep("    rw [div_div]\n    field_simp\n",
    "    rw [div_div, ← mul_assoc, mul_div_cancel₀ _ h.ne']\n")

# ---- 6. klDivD_eq_zero_iff_of_ac: bounded simp / explicit closes ----
rep("      · rw [← hqi, hac i hqi.symm]; simp\n",
    "      · rw [← hqi, hac i hqi.symm]; simp only [zero_mul, sub_self, le_refl]\n")
rep("        rw [Finset.sum_sub_distrib, p.sum_one, q.sum_one]; norm_num\n",
    "        rw [Finset.sum_sub_distrib, p.sum_one, q.sum_one, sub_self]\n")
rep("      rw [h1, h2]; norm_num\n",
    "      rw [h1, h2, sub_self]\n")

# ---- 7. bayesSurprise_all_zero_iff_indep: explicit instead of simpa ----
rep("    have hb := congrArg (fun q => q.prob (a, b)) h\n"
    "    simpa [FinDist.prod_prob] using hb\n",
    "    have hb : d.prob (a, b) = (d.fst.prod d.snd).prob (a, b) :=\n"
    "      congrArg (fun q => q.prob (a, b)) h\n"
    "    rwa [FinDist.prod_prob] at hb\n")

# ---- 8. reveal_prob: explicit case split instead of `split <;> simp` ----
rep("  rw [dirac_prob]; split <;> simp\n",
    "  rw [dirac_prob]\n"
    "  by_cases h : x = θ\n"
    "  · rw [if_pos h, if_pos h, mul_one]\n"
    "  · rw [if_neg h, if_neg h, mul_zero]\n")

# ---- 9. fst_reveal: explicit single-term sum instead of simp ----
rep("  change ∑ θ, p.prob θ * (dirac θ).prob x = p.prob x\n"
    "  simp [dirac_prob]\n",
    "  change ∑ θ, p.prob θ * (dirac θ).prob x = p.prob x\n"
    "  rw [Finset.sum_eq_single x]\n"
    "  · rw [dirac_prob, if_pos rfl, mul_one]\n"
    "  · intro θ _ hθ\n"
    "    rw [dirac_prob, if_neg (Ne.symm hθ), mul_zero]\n"
    "  · intro hx; exact absurd (Finset.mem_univ x) hx\n")

# ---- 10. bayesSurprise_reveal: explicit rewrites instead of four simp calls ----
rep("    · subst h; simp [hx.ne']\n"
    "    · have h' : ¬ θ = x := fun e => h e.symm\n"
    "      simp [h, h']\n",
    "    · subst h; rw [if_pos rfl, if_pos rfl, div_self hx.ne']\n"
    "    · have h' : ¬ θ = x := fun e => h e.symm\n"
    "      rw [if_neg h, if_neg h', zero_div]\n")
rep("  · simp [Real.log_inv]\n"
    "  · intro b _ hb; simp [hb]\n",
    "  · rw [dirac_prob, if_pos rfl, one_mul, one_div, Real.log_inv]\n"
    "  · intro b _ hb; rw [dirac_prob, if_neg hb, zero_mul]\n")

# ---- 11. reveal_two_part_code_length: explicit instead of simp [infoContent] ----
rep("  rw [fst_reveal, snd_reveal]\n  simp [infoContent]\n",
    "  rw [fst_reveal, snd_reveal]\n"
    "  have h1 : infoContent (dirac x) x = 0 := by\n"
    "    unfold infoContent\n"
    "    rw [dirac_prob, if_pos rfl, Real.log_one, neg_zero]\n"
    "  rw [h1, add_zero]\n")

# ---- 12. last example: no non-terminal norm_num ----
rep("  rw [h1, H_uniform_eq_log_card, Fintype.card_bool]; norm_num; ring\n",
    "  rw [h1, H_uniform_eq_log_card, Fintype.card_bool, Nat.cast_ofNat]; ring\n")

# ---- 13. guards for the four remaining definitions ----
rep("assert_pure_kernel mixJoint\nassert_pure_kernel bayesUpdate\nassert_pure_kernel condSnd\n",
    "assert_pure_kernel mixJoint\nassert_pure_kernel evidence\nassert_pure_kernel bayesUpdate\n"
    "assert_pure_kernel infoGain\nassert_pure_kernel condSnd\nassert_pure_kernel bayesSurprise\n"
    "assert_pure_kernel reveal\n")

if src == orig:
    sys.exit("no change")
open(path, "w", encoding="utf-8").write(src)
print("edits applied; bytes", len(orig.encode()), "->", len(src.encode()))
