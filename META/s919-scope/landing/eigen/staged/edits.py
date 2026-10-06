import sys
path = sys.argv[1]
s = open(path).read()
E = []
def R(old, new):
    E.append((old, new))

# dashboard header
R("composes the multivariate UAT with Weyl's eigenvalue perturbation theorem (Mathlib-debt axiom)",
  "composes the multivariate UAT with Weyl's eigenvalue perturbation theorem (an axiom until s919, now proved in this file)")
R("with (b) a new principled Mathlib-debt axiom `hermitian_eigenvalues₀_continuous` (Weyl 1912 / Bhatia Thm VI.2.1).",
  "with (b) `hermitian_eigenvalues₀_continuous` (Weyl 1912 / Bhatia Thm VI.2.1), a Mathlib-debt axiom from s250 to s918 and since s919 a theorem proved in this file by Weyl's perturbation inequality (inertia argument).")
# module doc, structure item 2
R("""   By Weyl's perturbation theorem (Mathlib-debt axiom
   `hermitian_eigenvalues₀_continuous`), `spectralGapMatrix` is""",
  """   By Weyl's perturbation theorem (`hermitian_eigenvalues₀_continuous`,
   proved in this file; an axiom until session 919), `spectralGapMatrix` is""")
# NARRATIVE
R("It carries exactly one local axiom, hermitian_eigenvalues₀_continuous, which is now structurally redundant for n ≤ 4 (those branches are pure-kernel) and live only in the n ≥ 5 fallback inside spectralGapMatrix_continuous_unconditional.",
  "It carries no local axiom: hermitian_eigenvalues₀_continuous, the file's Mathlib-debt axiom from session 250, was proved in session 919 for every n by Weyl's perturbation inequality (an inertia, dimension-count argument over ℝ), so the n ≥ 5 branch of spectralGapMatrix_continuous_unconditional is pure-kernel too; the n ≤ 4 slice proofs remain as the elementary route.")
# Rayleigh section doc
R("""matrix in the matrix entries — a SLICE of the Mathlib-debt axiom
`hermitian_eigenvalues₀_continuous` (specifically `k = ⟨n - 1, _⟩`).""",
  """matrix in the matrix entries — a SLICE of
`hermitian_eigenvalues₀_continuous` (specifically `k = ⟨n - 1, _⟩`), proved
in session 344 while the general statement was still a Mathlib-debt axiom.""")
R("""    on the matrix entries. This proves a SLICE of the existing axiom
    `hermitian_eigenvalues₀_continuous` — specifically the case
    `k = ⟨n - 1, _⟩` (smallest in antitone-sorted order).""",
  """    on the matrix entries. This proves a SLICE of
    `hermitian_eigenvalues₀_continuous` (an axiom when this slice was proved
    in session 344, a theorem since session 919) — specifically the case
    `k = ⟨n - 1, _⟩` (smallest in antitone-sorted order).""")
R("""    on the matrix entries. This proves a SLICE of the existing axiom
    `hermitian_eigenvalues₀_continuous` — specifically the case
    `k = ⟨0, _⟩` (largest in antitone-sorted order).""",
  """    on the matrix entries. This proves a SLICE of
    `hermitian_eigenvalues₀_continuous` (an axiom when this slice was proved
    in session 345, a theorem since session 919) — specifically the case
    `k = ⟨0, _⟩` (largest in antitone-sorted order).""")
R("""This is a SLICE of `hermitian_eigenvalues₀_continuous` retired by
genuine proof: the **mid-index slice for `n = 3, k = 1`**.""",
  """This is a SLICE of `hermitian_eigenvalues₀_continuous` (then a
Mathlib-debt axiom, a theorem since session 919) proved directly: the
**mid-index slice for `n = 3, k = 1`**.""")
R("""not of the individual eigenvalues. Genuine continuity for individual
mid-indices `1 ≤ k ≤ n − 2` with `n ≥ 4` remains Mathlib-blocked.""",
  """not of the individual eigenvalues. Individual mid-indices
`1 ≤ k ≤ n − 2` with `n ≥ 4` were open when this was written: `n = 4`
followed by Newton–Girard below (s346 iter 12), and every `n` by Weyl's
perturbation inequality (`hermitian_eigenvalues₀_continuous`, session 919).""")
R("""    This is a SLICE of the existing axiom `hermitian_eigenvalues₀_continuous`
    retired by genuine proof — specifically the mid-index `n = 3, k = 1`
    case.""",
  """    This is a SLICE of `hermitian_eigenvalues₀_continuous` (an axiom when
    this slice was proved in session 346, a theorem since session 919),
    proved directly — specifically the mid-index `n = 3, k = 1`
    case.""")
R("""`n`-specific full-band closure of `spectralGapMatrix_continuous` without
the Mathlib-debt axiom `hermitian_eigenvalues₀_continuous`.""",
  """`n`-specific full-band closure of `spectralGapMatrix_continuous` without
`hermitian_eigenvalues₀_continuous` (then a Mathlib-debt axiom, a theorem
since session 919).""")
R("""    (`hermitian_smallest_eigenvalue_continuous`). Pure-kernel deps —
    no use of the Mathlib-debt axiom `hermitian_eigenvalues₀_continuous`. -/
theorem spectralGapMatrix_n3_continuous_unconditional :""",
  """    (`hermitian_smallest_eigenvalue_continuous`). Pure-kernel deps, and
    independent of `hermitian_eigenvalues₀_continuous` (an axiom until
    session 919). -/
theorem spectralGapMatrix_n3_continuous_unconditional :""")
R("""    slice (`hermitian_smallest_eigenvalue_continuous`). Pure-kernel deps —
    no use of the Mathlib-debt axiom `hermitian_eigenvalues₀_continuous`. -/
theorem spectralGapMatrix_n4_continuous_unconditional :""",
  """    slice (`hermitian_smallest_eigenvalue_continuous`). Pure-kernel deps, and
    independent of `hermitian_eigenvalues₀_continuous` (an axiom until
    session 919). -/
theorem spectralGapMatrix_n4_continuous_unconditional :""")
R("""    Pure-kernel deps — no use of the Mathlib-debt axiom
    `hermitian_eigenvalues₀_continuous`. -/""",
  """    Pure-kernel deps, and independent of
    `hermitian_eigenvalues₀_continuous` (an axiom until session 919). -/""")
R("""  -- `hermitian_smallest_eigenvalue_continuous` (s344). The live axiom
  -- dependency on `hermitian_eigenvalues₀_continuous` is now restricted to
  -- the `n-2` (mid-index) slice only, matching the active-surface shrinkage
  -- programme started in s345. For `n ≤ 1` the gap is constantly 0.""",
  """  -- `hermitian_smallest_eigenvalue_continuous` (s344). The `n-2` (mid-index)
  -- slice comes from `hermitian_eigenvalues₀_continuous`, a Mathlib-debt
  -- axiom from s250 and a theorem since s919, so this lemma is pure-kernel.
  -- For `n ≤ 1` the gap is constantly 0.""")
R("""`spectralGapMatrix_continuous` `∀ k` hypothesis with the Mathlib-debt
axiom `hermitian_eigenvalues₀_continuous`. For `n ∈ {0, 1, 2, 3, 4}`
the axiom is now structurally redundant — the relevant continuity is""",
  """`spectralGapMatrix_continuous` `∀ k` hypothesis with
`hermitian_eigenvalues₀_continuous`, which was a Mathlib-debt axiom when
this section was written. For `n ∈ {0, 1, 2, 3, 4}`
the axiom was structurally redundant — the relevant continuity is""")
R("""Path A approach (non-breaking): keep `continuous_gapExtended` and
`continuous_gapExtendedScalar` intact, add new theorems alongside.
Existing API preserved.
-/""",
  """Path A approach (non-breaking): keep `continuous_gapExtended` and
`continuous_gapExtendedScalar` intact, add new theorems alongside.
Existing API preserved.

**Session 919.** `hermitian_eigenvalues₀_continuous` is now a theorem
(Weyl's perturbation inequality, at the top of this file), so the original
consumers and the `n ≥ 5` branch below are pure-kernel as well. The
`_for_n_le_4` companions remain as the elementary route (trace,
Newton–Girard and the quadratic formula, no inertia argument).
-/""")
R("""    Companion to `spectralGapMatrix_continuous` (which still consumes
    the axiom `hermitian_eigenvalues₀_continuous` for general `n`).
    The `_le_4` restriction reflects the current Mathlib boundary —
    once polynomial-root continuity is upstreamed, this can extend to
    all `n`. -/""",
  """    Companion to `spectralGapMatrix_continuous`, which takes eigenvalue
    continuity for general `n` as a hypothesis (discharged by
    `hermitian_eigenvalues₀_continuous`, a theorem since session 919).
    The `_le_4` restriction is the reach of the elementary slice proofs;
    the general case is `spectralGapMatrix_continuous_unconditional`. -/""")
R("""    Companion to `continuous_gapExtendedScalar` (which consumes the
    Mathlib-debt axiom `hermitian_eigenvalues₀_continuous`). For `n ≤ 4`,""",
  """    Companion to `continuous_gapExtendedScalar` (which consumes
    `hermitian_eigenvalues₀_continuous`, an axiom until session 919). For `n ≤ 4`,""")
R("""    Companion to `continuous_gapExtended` (which consumes the
    Mathlib-debt axiom `hermitian_eigenvalues₀_continuous`). For `n ≤ 4`,""",
  """    Companion to `continuous_gapExtended` (which consumes
    `hermitian_eigenvalues₀_continuous`, an axiom until session 919). For `n ≤ 4`,""")
R("""    deps); for `n ≥ 5` falls back to `spectralGapMatrix_continuous` +
    the Mathlib-debt axiom `hermitian_eigenvalues₀_continuous`.

    **Net axiom impact**: unchanged for `n ≥ 5`, eliminated for `n ≤ 4`.
    The downstream consumer benefits whenever `n` is fixed at a
    concrete `≤ 4` value — the kernel resolution dispatches into the
    axiom-free branch and `#print axioms` on the specialised consumer
    sees only `[propext, Classical.choice, Quot.sound]`. -/""",
  """    deps); for `n ≥ 5` uses `spectralGapMatrix_continuous` with
    `hermitian_eigenvalues₀_continuous` (Weyl's perturbation inequality).

    Pure-kernel for every `n` since session 919, when that theorem replaced
    the Mathlib-debt axiom of the same name. Before then the `n ≥ 5` branch
    carried the axiom, and so did `#print axioms` of this theorem for every
    `n` (the closure counts both branches). -/""")
R("""  · -- n ≥ 5: fall back to the axiom-using consumer.""",
  """  · -- n ≥ 5: the general Weyl continuity theorem (an axiom until s919).""")
R("""    via case-split on `n ≤ 4`. **Pure-kernel** for `n ≤ 4`,
    axiom-using for `n ≥ 5`. Companion to `continuous_gapExtendedScalar`""",
  """    via case-split on `n ≤ 4`. **Pure-kernel** (since session 919 also
    through the `n ≥ 5` branch). Companion to `continuous_gapExtendedScalar`""")
R("""    via case-split on `n ≤ 4`. **Pure-kernel** for `n ≤ 4`,
    axiom-using for `n ≥ 5`. Companion to `continuous_gapExtended`""",
  """    via case-split on `n ≤ 4`. **Pure-kernel** (since session 919 also
    through the `n ≥ 5` branch). Companion to `continuous_gapExtended`""")
R("""    Proof composes two Mathlib-debt axioms:
    * `multivariate_UAT_relu_mlp_certified` (Cybenko 1989 / Leshno-Lin-Pinkus 1993)
    * `hermitian_eigenvalues₀_continuous` (Weyl 1912 / Bhatia Thm VI.2.1)""",
  """    Proof composes:
    * the multivariate UAT `universal_approximation_certified_unconditional`
      (Cybenko 1989 / Leshno-Lin-Pinkus 1993; `NeuralApproximation.lean`,
      whose closure carried the Mathlib-debt axiom
      `multivariate_continuous_to_shallow_relu_uat_axiom` when session 919
      measured it)
    * `hermitian_eigenvalues₀_continuous` (Weyl 1912 / Bhatia Thm VI.2.1;
      an axiom until session 919, now proved in this file)""")
R("""assert_no_sorry continuous_gapExtended_unconditional
end PhysProof""",
  """assert_no_sorry continuous_gapExtended_unconditional
-- session 919: `hermitian_eigenvalues₀_continuous` is a theorem (Weyl's
-- perturbation inequality by the inertia argument). It, the inequality, and
-- the five consumers that carried the axiom are pinned to the kernel axioms.
assert_no_sorry hermitian_eigenvalues₀_continuous
assert_no_sorry WeylPerturbation.weyl
assert_pure_kernel hermitian_eigenvalues₀_continuous
assert_pure_kernel WeylPerturbation.weyl
assert_pure_kernel continuous_gapExtendedScalar
assert_pure_kernel continuous_gapExtended
assert_pure_kernel spectralGapMatrix_continuous_unconditional
assert_pure_kernel continuous_gapExtendedScalar_unconditional
assert_pure_kernel continuous_gapExtended_unconditional
end PhysProof""")
R("""-- Axiom audit: session 346 trace-decomposition theorems should be
-- pure-kernel (no use of `hermitian_eigenvalues₀_continuous` axiom).""",
  """-- Axiom audit (session 919): the general theorem is pure-kernel.
#print axioms PhysProof.hermitian_eigenvalues₀_continuous
-- Session 346 trace-decomposition theorems are pure-kernel and independent
-- of `hermitian_eigenvalues₀_continuous` (an axiom until session 919).""")
R("""-- variants should be pure-kernel (no `hermitian_eigenvalues₀_continuous`).
-- The `_unconditional` variants still see the axiom (for the n ≥ 5 branch),
-- but specialised callers with n ≤ 4 resolve to the pure-kernel branch.""",
  """-- variants are pure-kernel without `hermitian_eigenvalues₀_continuous`.
-- Until session 919 the `_unconditional` variants carried the axiom through
-- the n ≥ 5 branch; since then that branch is the theorem and all are
-- pure-kernel (pinned above by `assert_pure_kernel`).""")
R("""import Mathlib.Util.AssertNoSorry
""",
  """import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel
""")

for old, new in E:
    c = s.count(old)
    if c != 1:
        print("MATCH COUNT", c, "for:", old[:90].replace('\n', '\\n'))
        sys.exit(1)
    s = s.replace(old, new)
open(path, 'w').write(s)
print("applied", len(E), "edits")
