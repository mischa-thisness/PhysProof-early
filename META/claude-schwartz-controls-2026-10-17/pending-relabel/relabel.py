"""Docstring corrections for SchwartzTestFunctions.lean (2026-10-17 review).
Usage: python3 relabel.py <in.lean> <out.lean>. Each replacement must match exactly once."""
import sys
src = open(sys.argv[1]).read()
R = []
def rep(old, new):
    R.append((old, new))

# Module header: say what sections 8-11 add and what stays open.
rep("""still need a joint specification before any consumer migration. None of the
legacy OSTheory axioms or regression statements are changed here.
-/""",
"""still need a joint specification before any consumer migration. None of the
legacy OSTheory axioms or regression statements are changed here.

Sections 8-11 (sessions 963-967) add, for one order `n` and one real bilinear form
`B`, a reflection-twisted pairing on positive-time test functions, its null quotient
`OSPreHilbert B hB`, symmetry lifts and a forward time-translation semigroup with
log-convexity. These are single-order algebraic results and do not settle the
reflection-positivity specification above (open decision
`s920-ostheory-test-function-restatement`; PROTOTYPES item 3 asks for the reflected
tensor-product form across orders): `B` is not tied to a Schwinger functional, is not
required to be continuous, and different orders are never paired. The only
reflection-positive forms built here are the factorized `reflectedProductForm L`. Their
quotients have dimension at most 1, and when translation invariant their time evolution
is the identity. `SchwartzPositiveControls.lean` proves these facts, gives a positive-time
witness at every `n`, and builds a rank-one time-kernel form on `Test 1` with
`T(t) = e^{-t} • id` (a toy control, not a mass-gap model).
-/""")

rep("""subspace (the domain invariance required for the Osterwalder-Schrader contraction semigroup). -/""",
"""subspace (the domain invariance a forward time-translation semigroup needs; no contraction
property is proved in this file). -/""")

rep("""/-! ## 8. Osterwalder–Schrader reflection-positivity bilinear pairing and pre-Hilbert quotient

In Osterwalder–Schrader reconstruction (Osterwalder–Schrader 1973 §3, 1975 §II; Glimm–Jaffe 1987
§6.1), a bilinear Schwinger pairing `B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ` induces the
time-reflected pairing `⟨f, g⟩_{θ, B} := B (timeReflect f) g`.""",
"""/-! ## 8. Single-order reflection-twisted pairing and its quotient

In Osterwalder–Schrader reconstruction (Osterwalder–Schrader 1973 §3, 1975 §II; Glimm–Jaffe 1987
§6.1) the Schwinger functions pair test functions of all orders through `S_{n+m}(Θ f ⊗ g)`.
This section is a single-order prototype: it takes one order `n` and an arbitrary real bilinear
form `B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ`, not tied to any Schwinger functional, and forms the
time-reflected pairing `⟨f, g⟩_{θ, B} := B (timeReflect f) g`.""")

rep("""When `B` satisfies `IsOSReflectionPositive B` (Hermiticity and non-negativity on positive-time
test functions), `positiveTimeReflectionPairing B` satisfies the Osterwalder–Schrader
Cauchy–Schwarz inequality `(B (θ f) g)² ≤ B (θ f) f · B (θ g) g`, its null set
`{f ∈ positiveTimeSubmodule n | B (θ f) f = 0}` is a linear submodule `osNullSubmodule B hB`,
and the quotient `OSPreHilbert B hB := (positiveTimeSubmodule n) ⧸ (osNullSubmodule B hB)` forms
the pre-Hilbert space of physical quantum states. -/""",
"""When `B` satisfies `IsOSReflectionPositive B` (symmetry and non-negativity on positive-time
test functions), `positiveTimeReflectionPairing B` satisfies the Cauchy–Schwarz inequality
`(B (θ f) g)² ≤ B (θ f) f · B (θ g) g`, its null set
`{f ∈ positiveTimeSubmodule n | B (θ f) f = 0}` is a linear submodule `osNullSubmodule B hB`,
and the quotient `OSPreHilbert B hB := (positiveTimeSubmodule n) ⧸ (osNullSubmodule B hB)` carries
a positive-definite symmetric form (§9). It is a single-order prototype, not the OS physical
space: that space is built from finite sequences of all orders and then completed. -/""")

rep("""/-- **Osterwalder–Schrader reflection positivity (Axiom OS2 / E2)** for a bilinear pairing
`B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ`: symmetry and positive-semidefiniteness of `B (timeReflect f) g`
on positive-time Schwartz test functions. -/""",
"""/-- **Single-order reflection positivity** of a bilinear form
`B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ`: symmetry of `B (timeReflect f) g` and non-negativity of
`B (timeReflect f) f` on positive-time Schwartz test functions. It is modelled on the order-`n`
diagonal block of the Osterwalder–Schrader axioms, read with `B (u, v) = S_{2n}(u ⊗ v)`, so that
`B (timeReflect f) g` plays the role of `S_{2n}(Θ f ⊗ g)`: non-negativity comes from positivity
(E2 in OS 1973; OS3 in Glimm–Jaffe), symmetry from Euclidean invariance and permutation
symmetry. It is not the axiom: `B` is not tied to a Schwinger functional, need not be
continuous, different orders are never paired, and symmetry is assumed. Prototype
simplifications: real scalars, unordered positive times, vanishing whenever some block time is
`≤ 0`, and no argument reversal in `timeReflect`. -/""")

rep("""/-- Factorized reflection-positive bilinear form `B_L(f, g) := L (timeReflect f) · L g` associated
to any continuous linear functional `L : Functional n`. Under `reflectionPairing`, the double
time reflection cancels by `timeReflect_involutive`, yielding the positive-semidefinite square
`⟨f, g⟩_{θ, B_L} = L f · L g`. -/""",
"""/-- Factorized bilinear form `B_L(f, g) := L (timeReflect f) · L g` associated to a continuous
linear functional `L : Functional n`. Under `reflectionPairing`, the double time reflection
cancels by `timeReflect_involutive`, yielding the product `⟨f, g⟩_{θ, B_L} = L f · L g`
(a square on the diagonal).
This is a degenerate witness: its positivity does not use the positive-time condition, its OS
quotient has dimension at most 1, and when it is block-translation invariant its time
evolution is the identity (`rank_osPreHilbert_reflectedProductForm_le_one`,
`osTimeTranslate_reflectedProductForm_eq_id` in `SchwartzPositiveControls.lean`). It has the
factorized shape of `PhysProof.ReflPos.pointReflectionPositive`, whose docstring calls that
witness degenerate as physics. Unlike that witness, `reflectedProductForm (integral n)` is
block-translation invariant (`isBlockTranslateInvariant_reflectedProductForm_integral`), so
here the degeneracy is the rank bound and the identity time evolution. -/""")

rep("""/-- **Osterwalder–Schrader pre-Hilbert space quotient**
`(positiveTimeSubmodule n) ⧸ (osNullSubmodule B hB)` before Hilbert completion. -/""",
"""/-- **Single-order OS quotient** `(positiveTimeSubmodule n) ⧸ (osNullSubmodule B hB)`, before
completion. It is a prototype, not the OS pre-Hilbert space, which is built from finite
sequences of all orders (see §8). -/""")

rep("""/-- Every continuous linear functional `L : Functional n` induces an Osterwalder–Schrader
reflection-positive bilinear form `reflectedProductForm L`. -/""",
"""/-- Every continuous linear functional `L : Functional n` gives a form satisfying
`IsOSReflectionPositive`; the positive-time hypotheses are not used, because the reflected
pairing is `L f · L g`. -/""")

rep("""/-- Evaluating the reflection-twisted form of `reflectedProductForm (integral n)` on `unitBump n`
gives `1`, certifying that reflection-positive bilinear forms on `Test n` do not collapse to `0`. -/""",
"""/-- Evaluating the reflection-twisted form of `reflectedProductForm (integral n)` on `unitBump n`
gives `1`, so this form is not the zero map on `Test n`. For `n ≥ 1`, `unitBump n` is not
supported in positive time (`unitBump_not_supportedInPositiveTime` in
`SchwartzPositiveControls.lean`), so this says nothing about the positive-time pairing or
`OSPreHilbert`; nontriviality there is `osPreHilbert_reflectedProductForm_integral_nontrivial`
in `SchwartzPositiveControls.lean`. -/""")

rep("""/-- The reflection-positive bilinear form `reflectedProductForm (integral n)` is non-zero for
every `n : ℕ`. -/""",
"""/-- The bilinear form `reflectedProductForm (integral n)` is non-zero on `Test n` for
every `n : ℕ`. -/""")

rep("""`osInnerProduct B hB x x` is strictly positive on every non-zero quantum state `x ≠ 0` in the
quotient `OSPreHilbert B hB`. -/""",
"""`osInnerProduct B hB x x` is strictly positive on every non-zero class `x ≠ 0` in the
quotient `OSPreHilbert B hB`. -/""")

rep("""/-- The normalized `0`-point Gaussian bump as an element of `positiveTimeSubmodule 0`. -/""",
"""/-- The normalized bump `unitBump 0` (built from Mathlib's default `ContDiffBump`; on the
one-point space `Configuration 0` it is the constant `1`) as an element of
`positiveTimeSubmodule 0`. -/""")

rep("""/-- The Osterwalder–Schrader pre-Hilbert quotient for `reflectedProductForm (integral 0)` is
nontrivial. -/""",
"""/-- The quotient `OSPreHilbert` for `reflectedProductForm (integral 0)` is nontrivial.
Here `integral 0` is evaluation at the single point (`integral 0 f = f 0`), the normalization
`Normalized` imposes on every theory, the collapsed legacy one included. So the `0`-point
sector is the vacuum line every OS theory has, and this is not a witness against collapse;
positive-time nontriviality at every `n` is in `SchwartzPositiveControls.lean`. -/""")

rep("""reflection-positive bilinear form `B` that is invariant under spatial parity (`IsSpaceReflectInvariant B`)
or argument permutation (`IsPermuteInvariant B`) preserves `positiveTimeReflectionPairing B` and its
null submodule `osNullSubmodule B hB`. Consequently, `Submodule.mapQ` lifts both symmetries to
well-defined involutive/group linear operators `osSpaceReflect` and `osPermute` on the quotient
`OSPreHilbert B hB` that commute with each other and preserve `osInnerProduct B hB`. -/""",
"""reflection-positive bilinear form `B` that is invariant under spatial parity
(`IsSpaceReflectInvariant B`) or argument permutation (`IsPermuteInvariant B`) preserves
`positiveTimeReflectionPairing B` and its null submodule `osNullSubmodule B hB`. Consequently,
`Submodule.mapQ` lifts both symmetries to well-defined linear operators on the quotient
`OSPreHilbert B hB`: `osSpaceReflect` is involutive, and `osPermute` satisfies the identity and
inverse laws. No composition law is proved here; `permute` composes as a right action
(`permute_mul` in `SchwartzPositiveControls.lean`). The lifts commute with each other and
preserve `osInnerProduct B hB`. -/""")

rep("""/-- Spatial-parity invariance of a bilinear Schwinger pairing `B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ`. -/""",
"""/-- Spatial-parity invariance of a bilinear form `B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ`. -/""")

rep("""/-- Bosonic permutation invariance of a bilinear Schwinger pairing
`B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ`. -/""",
"""/-- Invariance of a bilinear form `B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ` under the same argument
permutation in both slots. This is weaker than Bose symmetry of a Schwinger function, which
for `B (u, v) = S_{2n}(u ⊗ v)` gives invariance in each slot separately; under that slot-wise
invariance the lift `osPermute σ` is the identity. -/""")

rep("""/-- Bosonic permutation invariance of `B` implies invariance of `positiveTimeReflectionPairing B`
under `positiveTimePermute σ`, using `timeReflect_permute`. -/""",
"""/-- Diagonal permutation invariance of `B` (`IsPermuteInvariant B`) implies invariance of
`positiveTimeReflectionPairing B` under `positiveTimePermute σ`, using `timeReflect_permute`. -/""")

rep("""/-! ## 11. Forward-time block translation semigroup and symmetric OS time evolution on `OSPreHilbert`

Unlike `spaceReflect` and `permute σ`, which commute with Euclidean time reflection `timeReflect`,
a forward-time spacetime translation `blockTranslate a` (`a₀ ≥ 0`) intertwines with `timeReflect` via
`timeReflect (blockTranslate a f) = blockTranslate (timeReflectSpacetime a) (timeReflect f)`.
When `B` is translation-invariant (`IsBlockTranslateInvariant B`), shifting both arguments of `B` by
`-timeReflectSpacetime a = spaceReflectSpacetime a` yields the reflection-pairing adjoint identity
`⟨T_a f, g⟩_{θ, B} = ⟨f, T_{spaceReflectSpacetime a} g⟩_{θ, B}`.
By Cauchy–Schwarz off-diagonal orthogonality (`IsOSReflectionPositive.apply_eq_zero_of_self_eq_zero`),""",
"""/-! ## 11. Forward-time translation semigroup on `OSPreHilbert`

Unlike `spaceReflect` and `permute σ`, which commute with Euclidean time reflection
`timeReflect`, a forward-time spacetime translation `blockTranslate a` (`a₀ ≥ 0`) intertwines
with `timeReflect` via
`timeReflect (blockTranslate a f) = blockTranslate (timeReflectSpacetime a) (timeReflect f)`.
When `B` is translation-invariant (`IsBlockTranslateInvariant B`), shifting both arguments of
`B` by `-timeReflectSpacetime a = spaceReflectSpacetime a` yields the reflection-pairing adjoint
identity `⟨T_a f, g⟩_{θ, B} = ⟨f, T_{spaceReflectSpacetime a} g⟩_{θ, B}`.
By Cauchy–Schwarz off-diagonal orthogonality
(`IsOSReflectionPositive.apply_eq_zero_of_self_eq_zero`),""")

rep("""quotient time-translation operator `osTimeTranslate B hB hT t ht` is symmetric with respect to
`osInnerProduct B hB`. -/""",
"""quotient time-translation operator `osTimeTranslate B hB hT t ht` is symmetric with respect to
`osInnerProduct B hB`. No contraction or decay is proved; on the factorized witnesses the
translation is the identity, and `SchwartzPositiveControls.lean` gives a form on which it is
`e^{-t} • id`. -/""")

rep("""/-- Simultaneous block translation invariance of a bilinear Schwinger pairing
`B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ`. -/""",
"""/-- Simultaneous block translation invariance of a bilinear form
`B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ`. -/""")

# Hygiene: unused simp argument (the only non-comment token change in this file).
rep("""  rw [osBlockTranslate_congr B hB hT timeSpacetime_zero
    (by simp [timeSpacetime_coord]) (by simp)]""",
"""  rw [osBlockTranslate_congr B hB hT timeSpacetime_zero
    (by simp) (by simp)]""")

rep("""/-- **Discrete lattice-step iterate identity:** the `k`-th operator power of the single-step
Euclidean time translation `osTimeTranslate B hB hT a ha` equals translation by `k * a`. -/""",
"""/-- **Natural-number power identity:** the `k`-th operator power of the Euclidean time translation
`osTimeTranslate B hB hT a ha` equals translation by `k * a` (the semigroup law). -/""")

rep("""/-- **Discrete lattice-step OS log-convexity bridge (additive steps `j + k`):**
for any lattice spacing `a ≥ 0` and discrete steps `j, k : ℕ`,
`⟪x, T(a)^(j+k) x⟫_OS ^ 2 ≤ ⟪x, T(a)^(2j) x⟫_OS * ⟪x, T(a)^(2k) x⟫_OS`,
matching `re_inner_transfer_pow_add_self_sq_le` in `WilsonTransferL2SquareRoot.lean`. -/""",
"""/-- **Natural-number power OS log-convexity (additive steps `j + k`):**
for any step `a ≥ 0` (including `a = 0`) and `j, k : ℕ`,
`⟪x, T(a)^(j+k) x⟫_OS ^ 2 ≤ ⟪x, T(a)^(2j) x⟫_OS * ⟪x, T(a)^(2k) x⟫_OS`.
The inequality has the same shape as `re_inner_transfer_pow_add_self_sq_le` in
`WilsonTransferL2SquareRoot.lean`; there is no formal link between the two settings. -/""")

rep("""/-- **Three-step consecutive discrete OS log-convexity on `OSPreHilbert B hB`:**
`⟪x, T(a)^(k+1) x⟫_OS ^ 2 ≤ ⟪x, T(a)^k x⟫_OS * ⟪x, T(a)^(k+2) x⟫_OS`,
matching `re_inner_transfer_pow_succ_self_sq_le` in `WilsonTransferL2SquareRoot.lean`. -/""",
"""/-- **Three-step consecutive OS log-convexity on `OSPreHilbert B hB`:** for any step `a ≥ 0`
(including `a = 0`), `⟪x, T(a)^(k+1) x⟫_OS ^ 2 ≤ ⟪x, T(a)^k x⟫_OS * ⟪x, T(a)^(k+2) x⟫_OS`.
Same inequality shape as `re_inner_transfer_pow_succ_self_sq_le` in
`WilsonTransferL2SquareRoot.lean`; there is no formal link between the two settings. -/""")

out = src
for old, new in R:
    c = out.count(old)
    if c != 1:
        sys.exit(f"replacement matched {c} times:\n{old[:200]}")
    out = out.replace(old, new)
open(sys.argv[2], 'w').write(out)
print(f"{len(R)} replacements applied")
