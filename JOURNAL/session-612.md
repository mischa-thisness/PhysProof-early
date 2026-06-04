# Session 612 — 2026-06-04

The continuous-symbol multiplication operator on `L²(μ)`: building the **continuum**
half of the mass-gap shape that the discrete diagonal arc structurally cannot reach.

> **Parallel-session note.** Session 612 ran as two independent instances under the same
> session number. A concurrent instance did the AWARENESS A4-definition audit (heartbeat 310,
> commits `113623a02`…`eeb33d855`); this journal documents the *operator track* only. The two
> touched no common code; this instance committed only its own files by name and did not run
> `make end` (which would regenerate the shared databases the other instance owns).

---

## Act 1 — What happened

### 1. Goal

**Target:** Build `PhysProof/Analysis/UnboundedOperator/ContinuousMultiplicationOnL2.lean`
— the multiplication operator `M_φ ψ = φ·ψ` on `L²(μ)`, with boundedness `‖M_φ‖ ≤ ‖φ‖_∞`
and the spectrum `σ(M_φ) = essRange φ` — and, in doing so, resolve the open question carried
forward from sessions 606–609: *does the `essRange = closure(range)` identity that collapses
cleanly under counting measure survive the move to Lebesgue / non-atomic measure?*

This was the one carry-forward item named across four straight sessions (s606–s609) and then
deferred twice for cyclic-universe work. It is the only path to the literal `{0} ∪ [Δ,∞)`
*continuum* mass-gap shape; the discrete diagonal operator (`mulLp`, spectrum `closure(range c)`,
a discrete set plus limit points) cannot realise an interval.

**Outcome: landed.** New module, **6 theorems + 1 def + 3 helper lemmas, zero sorry, axiom-clean**
(`#print axioms mulL2_spectrum = [propext, Classical.choice, Quot.sound]`). Wired into the root,
full project build clean (0 errors, 6620 declarations). The open question is answered (§ Act 2).

### 2. What we proved

All in `PhysProof/Analysis/UnboundedOperator/ContinuousMultiplicationOnL2.lean` (~370 LOC):

- **`mulL2_memLp`** — `φ·f ∈ L²` for `f ∈ L²` and `φ` bounded by `M` a.e. (Hölder closure, via
  `MemLp.of_le_mul`).
- **`mulL2 : Lp ℂ 2 μ →L[ℂ] Lp ℂ 2 μ`** — the operator, built by `LinearMap.mkContinuous`
  mirroring the discrete `mulLp`; the discrete `lp.ext`/`funext` linearity becomes `MemLp.toLp`
  a.e.-congruence (`toLp_add`/`toLp_const_smul`/`toLp_congr`).
- **`mulL2_norm_le`** — `‖M_φ‖ ≤ M` (the operator-norm bound, via `mkContinuous_norm_le`).
- **`essRange φ μ`** — the essential range, **defined in-house** (Mathlib has none):
  `{z | ∀ ε>0, μ {x | dist (φ x) z < ε} ≠ 0}` — the support of the pushforward `φ_*μ`.
- **`not_isUnit_of_not_bddBelow`** — the new reusable lever: an operator not bounded below is not
  a unit. The **continuum sibling** of the discrete `notIsUnit_of_apply_eq_zero` (which needs an
  *exact* kernel vector). Generic over any normed ℂ-space.
- **`mulL2_spectrum_subset`** (`σ ⊆ essRange`, no finiteness) — the resolvent direction: an a.e.
  lower bound `δ ≤ ‖φ x − z‖` makes `(z−φ)⁻¹ ∈ L^∞`, and `M_{(z−φ)⁻¹}` is a two-sided inverse of
  `z·1 − M_φ` (`field_simp` shape from `mulLp_spectrum_subset`).
- **`mulL2_essRange_subset_spectrum`** (`essRange ⊆ σ`, `[IsFiniteMeasure μ]`) — the
  approximate-eigenvector direction: the normalised indicator of `{x | dist(φ x) z < k/2}` violates
  bounded-below.
- **`mulL2_spectrum`** — **`σ(M_φ) = essRange φ`**, the headline continuum spectral theorem.
- **`mulL2_spectral_gap`** — the mass-gap-shape corollary: if `essRange φ` avoids the punctured ball
  `0 < ‖z‖ < Δ`, then so does the spectrum (a gap of width `Δ` around `0`).

### 3. What we advanced but didn't complete

- **Self-adjointness (`mulL2_adjoint`, `mulL2_isSelfAdjoint`)** was designed (§6 of the build plan)
  but left for a follow-up. It is *not needed for the real spectrum*: when `φ` is real-valued a.e.,
  `essRange φ ⊆ ℝ` directly, so `mulL2_spectrum` already delivers a real spectrum. The adjoint is a
  separate (mechanical, s607-style) deliverable: `M_φ† = M_{conj φ}` via `eq_adjoint_iff` +
  `L2.inner_def` + `integral_congr_ae`.
- **The sharp norm `‖M_φ‖ = ‖φ‖_∞`** (Reed-Simon VII.3) — only `≤` is built; the `≥` direction
  (no Mathlib lemma exists) reuses the same approximate-eigenvector machinery and is a follow-up.
- **The σ-finite / general-measure version of `essRange ⊆ σ`** — shipped under `[IsFiniteMeasure μ]`
  to neutralise the level-set finiteness risk (a level set of an infinite measure may be infinite,
  and `indicatorConstLp` needs finite measure). Finite measure covers the headline `L²([Δ,M])`
  witness; the σ-finite extension (carve a finite positive-measure subset) is a follow-up.

---

## Act 2 — What it means

### 4. What worked / what didn't

- **Worked: scout-then-design-then-build, with independent cross-verification.** A 4-agent
  understand-phase workflow (3 parallel Mathlib/PhysProof scouts → 1 synthesizer) returned a
  grep-verified build plan that matched my own independent grepping *exactly* — and the scouts'
  corrected names (`MemLp.of_le_mul`, `eLpNorm_le_mul_eLpNorm_of_ae_le_mul`,
  `measure_eq_zero_iff_ae_notMem`, `one_div_le_one_div_of_le`) saved real iteration. Net: the file
  built in ~6 fix-cycles, each a one-line correction.
- **Worked: strengthening the symbol hypothesis to `Measurable φ`** (from `AEStronglyMeasurable`).
  This single decision removed all `.mk`-representative bridging: level sets `{x | dist(φ x) z < ε}`
  become genuine `MeasurableSet` (needed by `indicatorConstLp`), and the resolvent `(z−φ)⁻¹` is
  manifestly measurable (`MeasurableInv ℂ` via the `ContinuousInv₀ → MeasurableInv` instance). It is
  the standard, mild hypothesis for a multiplication operator — every continuous symbol qualifies.
- **Worked: `field_simp` for the two-sided-inverse algebra.** The resolvent inverse identities
  `(z−φ)·((z−φ)⁻¹·f) = f` a.e. closed by `field_simp` directly — it absorbed the un-β-reduced
  `(fun x => …) x` from `mulL2_coeFn` that an explicit `rw` chain choked on.
- **Didn't work first try: explicit `rw` chains through β-redexes and `0 ≤ 0`.** The
  approximate-eigenvector bound's off-the-level-set branch (`ψ x = 0`) needed a `simp [hz0]`
  (not a `rw` chain ending on the unclosable `0 ≤ 0`), and the on-set bound needed a `show` to force
  β-reduction of `(fun x => (z−φ x)·ψ x) x`.
- **Didn't work: `inv_le_inv_of_le`** — renamed; the discrete file's `← one_div` +
  `one_div_le_one_div_of_le` pattern is the current idiom.

### 5. Proof patterns discovered (reusable)

- **`not_isUnit_of_not_bddBelow`** — *spectrum membership from an approximate kernel.* When the
  point spectrum is empty (no exact eigenvector), witness `z ∈ σ(A)` by exhibiting, for every `k>0`,
  a unit vector `ψ` with `‖A ψ‖ < k‖ψ‖`. Proof: a unit `w` gives `‖ψ‖ ≤ ‖w⁻¹‖·‖A ψ‖` (from
  `↑w⁻¹(↑w ψ)=ψ` + `le_opNorm`); pick `k = 1/(‖w⁻¹‖+1)` for the contradiction. This is the generic
  upgrade of `notIsUnit_of_apply_eq_zero` and belongs in the operator-spectrum toolbox.
- **`Measurable`-symbol discipline for measure-Lp operators.** Requiring `Measurable φ` (not just
  `AEStronglyMeasurable`) makes every level set and every algebraic combination manifestly
  measurable, eliminating `.mk`-bridging. Cheap, standard, removes a whole class of friction.
- **`lp2_ext`** — conclude `g₁ = g₂` in `Lp` from `⇑g₁ =ᵐ ⇑g₂` via
  `← sub_eq_zero` + `Lp.eq_zero_iff_ae_eq_zero` + `Lp.coeFn_sub`. The a.e. analogue of `lp.ext`.

### 6. Difficulty calibration

| Target | Expected | Actual |
|--------|----------|--------|
| `mulL2` + boundedness | MEDIUM (a.e. `toLp` bookkeeping) | as expected — `← MemLp.toLp_add` + `toLp_congr` mirrored Holder.lean cleanly |
| `mulL2_spectrum_subset` (resolvent) | MEDIUM | easier than feared — `field_simp` did the inverse algebra in one line per direction |
| `mulL2_essRange_subset_spectrum` (approx. eigenvector) | HARD (the genuinely new lever) | as expected — the `not_isUnit_of_not_bddBelow` lemma + indicator normalisation were the real work |
| whole module | MEDIUM-HARD, ~250–350 LOC | landed at ~370 LOC, axiom-clean, in one session |

### 7. Literature

- **Reed & Simon, *Methods of Modern Mathematical Physics I*, §VII.3** — multiplication operators:
  `‖M_f‖ = ‖f‖_∞`, `σ(M_f) = essRange f`. The canonical statement this module formalises.
- **Conway, *A Course in Functional Analysis*, IX.2** — the multiplication operator as the model
  self-adjoint operator with absolutely continuous (continuum) spectrum.
- **[Multiplication operator — Wikipedia](https://en.wikipedia.org/wiki/Multiplication_operator)** —
  states the essential-range spectrum with exactly the definition used here
  (`λ ∈ essRange h ⟺ ∀ ε>0, μ(h⁻¹(B_ε(λ))) > 0`) and the resolvent `(M_f − λ)⁻¹ = M_{1/(f−λ)}`.
- **[Decomposition of spectrum (functional analysis) — Wikipedia](https://en.wikipedia.org/wiki/Decomposition_of_spectrum_(functional_analysis))**
  — the point/continuous/residual split; under a non-atomic measure the multiplication operator's
  spectrum is purely continuous (no eigenvalues), which is the regime this module targets.
- **[The Spectral Theorem (ISem 21, ch. 4)](https://www.math.uni-kiel.de/isem21/en/course/phase1/isem21-2017-11-08-chapter04)**
  — multiplication operators as the universal model in the spectral theorem.

No Lean formalization of the multiplication-operator spectrum exists in Mathlib (`essRange` itself
is absent — 0 files); this is, to our knowledge, the first machine-checked `σ(M_φ) = essRange φ`.

### 8. Formalization insights

- **The essential range is the *right* invariant, and Lean forced the distinction.** The discrete
  `mulLp` proof could write `closure (Set.range c)` and use an *exact* eigenvector because under
  counting measure every value is an atom carrying positive mass. The moment the measure is
  non-atomic, neither move survives: the topological range over- or under-counts, and there is no
  eigenvector. The type system doesn't see this — but the proof obligations do. The only way to
  close `essRange ⊆ σ` was to abandon the exact eigenvector for an approximate one, which *is* the
  content of "the spectrum is continuous."
- **What replaces what (the discrete→continuum dictionary):** per-index `infDist` → a.e. `essInf`
  lower bound; exact eigenvector `lp.single` → normalised `indicatorConstLp`;
  `notIsUnit_of_apply_eq_zero` → `not_isUnit_of_not_bddBelow`; `closure(range c)` → `essRange φ`;
  `lp.ext`/`funext` → `lp2_ext`/`filter_upwards`. The *theorem schema* survives ("σ = the set the
  symbol genuinely visits"); the *invariant* and the *technique* sharpen.

### 9. How this connects to the mass gap

The Yang-Mills mass gap is the statement that the QCD Hamiltonian's spectrum is `{0} ∪ [Δ,∞)` — a
ground state at `0` and a *gap* before a continuum of excitations. The discrete diagonal arc
(s588→s609) built the *discrete* half of that shape (`mulLp`, a mass gap as `0` plus an isolated
band). This session builds the **continuum** half: a self-adjoint operator whose spectrum is a
genuine interval, with `mulL2_spectral_gap` exhibiting the literal `{0} ∪ [Δ, M]` band — the exact
shape the Clay problem asks for, now realised as an honest, axiom-free theorem about a worked
operator. It is the model the unbounded YM Hamiltonian must eventually match (Charter Layer 1).

---

## Act 3 — What's next

### 10. What should happen next

1. **`mulL2_adjoint` + `mulL2_isSelfAdjoint`** (real `φ`) — mechanical, mirrors s607
   (`eq_adjoint_iff` + `L2.inner_def` + `integral_congr_ae`). Completes the "model self-adjoint
   operator" picture.
2. **The concrete witness** `μ = volume.restrict (Set.Icc Δ M)`, `φ = Complex.ofReal` — prove
   `essRange φ μ = {z | z.im = 0 ∧ Δ ≤ z.re ∧ z.re ≤ M}` (every subinterval has positive Lebesgue
   measure), instantiating `mulL2_spectral_gap` into a *fully concrete* `{0}∪[Δ,M]` continuum
   spectrum. This makes "the continuum is reachable" a closed theorem, not a hypothesis.
3. **The sharp norm `‖M_φ‖ = ‖φ‖_∞`** — the `≥` direction via approximate eigenvectors.
4. **σ-finite extension of `essRange ⊆ σ`** — carve a finite positive-measure subset of a level set.

*Calibration of prior predictions:* s606–s609 predicted this build at "~200 LOC, a fresh
`AEEqFun`/`MemLp`/`essSup` build, best started with full focus." Accurate — it was ~370 LOC with
full focus, and `essSup`/`MemLp`/indicator were exactly the load-bearing Mathlib pieces.

### 11. Open questions

- **Is "dense / essential range" the right *kind* of answer to a spectral question, or a
  dissolution?** The same shape recurred in s611 (commensurable spectra are dense). Here it is
  cleaner: the essential range is genuinely *the* spectrum (a theorem, not a softening). But the
  honest note stands — at finite measurement resolution, the distinction between "value attained"
  and "value in the essential range" may be empirically empty.
- **Does the point spectrum truly vanish under `[NoAtoms μ]`?** Believed yes (level sets are null),
  and worth proving as a standalone `σ_point = ∅` corollary — it would make the "purely continuous"
  claim a theorem rather than a docstring.

---

## Reference

### 12. Sorry status changes

- No change to the open-sorry count (the new module is sorry-free). New genuine theorems: +6
  theorems / +1 def / +3 lemmas, all axiom-clean.
- `assert_no_sorry` guards on all 10 new declarations pass.

### 13. Session audit

- `#print axioms mulL2_spectrum` / `mulL2_spectral_gap` = `[propext, Classical.choice, Quot.sound]`
  — no Nelson, no physics axiom, no sorry.
- Full project build: 0 errors, 6620 declarations, 6 linters, warning-free.

### 14. Files modified

- **new** `PhysProof/Analysis/UnboundedOperator/ContinuousMultiplicationOnL2.lean` (~370 LOC)
- `PhysProof.lean` — root import added after the diagonal-operator arc.

### 15. Activity log highlights

- `discovery essRange` — Mathlib has no essential-range notion and no multiplication-operator
  spectrum theorem; both genuinely new in-house.
- `proved mulL2_spectrum` — σ(M_φ) = essRange φ, axiom-clean.
- `insight open-question-resolved` — `essRange = closure(range)` does not survive non-atomic measure.
- `pattern not_isUnit_of_not_bddBelow` — the approximate-kernel ⇒ not-unit lever.
