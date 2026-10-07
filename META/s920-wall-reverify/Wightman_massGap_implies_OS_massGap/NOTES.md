# s920 wall re-verify: Wightman_massGap_implies_OS_massGap (Reconstruction.lean:2062)

Statement (live): for any `qft : WightmanTheory FI H`, `Δ`, `0 < Δ`, `qft.hasMassGap Δ`,
conclude `∃ os : OSTheory, os.hasMassGap Δ`. Body: `sorry`.

## Finding 1 (read, then checked below): conclusion is hypothesis-free (already known since 2026-06-11)
`trivialOSTheory_hasMassGap hΔ` closes the conclusion with `_qft`, `_hqft` unused. The s790
tripwire `OS_massGap_existential_is_hypothesis_free` is this fact in-tree.

## Finding 2 (hypothesis, to be compiled): EVERY OSTheory has S_n ≡ 0 for n ≥ 1 — no gap needed
`schwinger_linear` is linearity over ALL functions ℝ^{4n} → ℝ and `euclidean_covariance` (R = 1)
gives invariance under translation τ by a fixed nonzero vector. For any g there is f with
f − f∘τ = g (fundamental-domain telescoping along x₀: k(x) = ⌊x₀⌋, base(x) = x − k(x)·â,
f(x) = discrete antiderivative of j ↦ g(base x + j·â) at k(x)). Then S g = S f − S (f∘τ) = 0.
This subsumes the s919 `os_hasMassGap_schwinger_two_eq_zero` (which used the gap + junk integral).
Consequence: `os.hasMassGap Δ ↔ 0 < Δ` for EVERY os (K = 0 represents S₂ = 0).

## Finding 2 — COMPILED (WallProbe.lean, exit 0, kernel three only)
`S920Wall.OSTheory_schwinger_eq_zero : ∀ os n, 0 < n → ∀ g, os.schwingerFn n g = 0`.
Proof uses only `os.schwinger_linear n` and `os.euclidean_covariance n 1 _ aVec` (aVec = unit time
vector), via `linear_invariant_zero` (every g = F − F∘τ, F = discrete antiderivative along ⌊x₀⌋).
`#print axioms` = [propext, Classical.choice, Quot.sound]. The s919 lemma
`os_hasMassGap_schwinger_two_eq_zero` is recovered WITHOUT its gap hypothesis
(`s919_lemma_recovered`). Oleans checked fresher than clean sources (OS/Reconstruction/Wightman).

## Finding 3 — COMPILED: exact characterisations
- `OSTheory_hasMassGap_iff : os.hasMassGap Δ ↔ 0 < Δ` (every os).
- `OSTheory_hasMassGapWithConstant_iff : os.hasMassGapWithConstant Δ C ↔ 0 < Δ ∧ 0 < C`.
- `wall_conclusion_iff : (∃ os : OSTheory, os.hasMassGap Δ) ↔ 0 < Δ`.
- `wall_provable : type_of% @Wightman_massGap_implies_OS_massGap.{u,v}` (verbatim statement) —
  degenerate proof (trivialOSTheory witness), NOT the intended Wick rotation.
- `any_wick_map_is_gapped`: any map `WightmanTheory FI H → OSTheory` lands in gapped theories at
  every Δ > 0, so the restatement `(osFromWightman qft).hasMassGap Δ` is degenerate too.
- `no_OSTheory_carries_nonzero_two_point` (+ non-vacuity `nonzero_two_point_exists`): no OSTheory
  has a nonzero S₂, so a faithful Wick rotation of any theory with nonzero two-point function
  cannot be an `OSTheory` at all. The intended mathematics is UNSTATEABLE on the current type.

## Finding 4 — tripwire caveat (argued from Finding 2)
The s790 tripwire `OS_massGap_existential_is_hypothesis_free` says "if hasMassGap is strengthened so
the zero-kernel theory no longer has a gap, the target becomes honestly attackable". Wrong
direction: every OSTheory has S₂ ≡ 0, so any such strengthening of hasMassGap ALONE makes it
unsatisfiable and the target FALSE (given satisfiable hypotheses). The repair has to be in
`OSTheory` (test-function domain), not in `hasMassGap`.

## Finding 5 — COMPILED (SingletonProbe.lean, exit 0, kernel three only): OSTheory is a singleton
- `OSTheory_schwingerFn_eq : os.schwingerFn = trivialSchwingerFunction` (S₀ is linear on functions
  of the one-point space ℝ^{4·0}, so S₀ f = f 0 · S₀ 1 = f 0; S_n ≡ 0 for n ≥ 1 by Finding 2).
- `OSTheory_eq_trivial : ∀ os : OSTheory, os = trivialOSTheory` (+ `Subsingleton OSTheory` instance).
- `wall_conclusion_iff_trivial : (∃ os, os.hasMassGap Δ) ↔ trivialOSTheory.hasMassGap Δ`.
So every theorem in the library that quantifies over `OSTheory` is a statement about one object,
`trivialOSTheory`. Files mentioning OSTheory (names only; consumers NOT re-audited here):
ReflectionPositivity.lean, Reconstruction.lean, MassGapFromOS.lean, ThermodynamicLimit.lean,
OsterwalderSchrader.lean, WickRotation.lean, YangMillsMassGap.lean, MassGapFromLattice.lean.

## Verdict
PROVABLE_AS_STATED_DEGENERATE. `wall_provable` proves the verbatim statement; the proof is the
reverted 2026-06-11 vacuous close, and it is now forced: there is only one OSTheory and it is gapped
at every Δ > 0. The intended mathematics (Wick rotation from qft, decay rate = spectral gap) is not
open-but-hard on this type — it is unstateable: no OSTheory carries a nonzero two-point function.
Do NOT land `wall_provable` as a genuine close. Restatement needed at the `OSTheory` level.

UNCHECKED: satisfiability of the hypothesis `qft.hasMassGap Δ` (HasGap needs proj(Ici Δ) ≠ 0, so a
≥2-dim gapped WightmanTheory; no sorry-free in-tree witness found by grep; not load-bearing since
the conclusion is hypothesis-free).
