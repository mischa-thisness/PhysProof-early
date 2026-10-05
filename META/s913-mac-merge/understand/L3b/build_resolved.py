import io
def rd(p): return open(p, encoding="utf-8").read().split("\n")
def wr(p, L): open(p, "w", encoding="utf-8").write("\n".join(L))
# ---- MathLibDebt: OURS + three comment-only edits
L = rd("MathLibDebt.ours.lean")
A = [
"    -- Mac line (s914m, commit 3af4a3c40), merged 2026-10-04: the same axiom was retired there",
"    -- independently, by a native BorelPVM exponential calculus, the full generator and domain",
"    -- identification, and an independent generator uniqueness. The name carries the s913",
"    -- proof above; the Mac construction is kept beside it in the same file under its own",
"    -- names (stones_theorem_forward_nativeBorel). One retirement, two proofs.",
]
B = [
"    -- Mac line (commit 32aa06acd, 2026-09-27), merged 2026-10-04: the same support statement",
"    -- was proved there independently, and that proof is kept as",
"    -- PhysProof/Analysis/UnboundedOperator/BorelSpectralSupport.lean",
"    -- (BorelPVM.proj_Ioo_eq_zero_of_off_spectrum, SpectralMeasure.proj_eq_zero_of_off_spectrum):",
"    -- bounded-band truncation, the sharp shifted norm estimate, the resolvent inverse bound,",
"    -- and scalar measure support. The name carries the s913 proof above. The Mac line had",
"    -- kept the name as a string entry of this list for tooling continuity; the merged list",
"    -- follows main and drops it, as both lines did for the Stone entry.",
]
assert L[280].endswith("the root by assert_axiom_retired + assert_pure_kernel (PhysProof.lean).")
assert L[776].endswith("assert_axiom_retired + assert_pure_kernel (PhysProof.lean).")
assert L[856] == "      --     a theorem since s913, not a ledger entry)."
L[856] = "      --     a theorem since s913, not a ledger entry; that is the support"
C = ["      --     half only, existence remains this entry\x27s separate debt)."]
L = L[:281] + A + L[281:777] + B + L[777:857] + C + L[857:]
wr("MathLibDebt.resolved.lean", L)
# ---- SpectralMeasure: OURS verbatim
wr("SpectralMeasure.resolved.lean", rd("SpectralMeasure.ours.lean"))
# ---- SpectralTheorem: OURS + THEIRS docstring of representsBorel_iff
S = rd("SpectralTheorem.ours.lean")
assert S[277] == "/-- The twin is exactly `PVMRepresentsBorel` of the carried PVM. -/"
S[277] = "/-- Definitional unfolding: the twin is `PVMRepresentsBorel` of the carried PVM. -/"
wr("SpectralTheorem.resolved.lean", S)
