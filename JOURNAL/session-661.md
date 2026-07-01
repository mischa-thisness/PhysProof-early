# Session 661 — 2026-06-16

**Sesquilinearity of the scalar spectral measure.** Two genuine, axiom-clean
Layer-1 theorems — the multiplicative (`smul`) and additive (`parallelogram`)
halves of the sesquilinearity of `x ↦ μ_x` — built directly on s660's Born-rule
identity, after a statement-verification catch retired the *priced* target as
trivial and redirected the iteration to the content that is actually new.

## Goal

The attackable sorry pool has been confirmed dry for six straight sessions
(s655–s660): the 12 "attackable" sorrys are degenerate phantoms (`haagKastler`,
~9 refusals), a FATIGUED charter-layer blocker (`horizontalLift`), or deep
multi-session walls. Per invariant #11 and the s397 charter directive, a dry
pool **redirects the iteration to the in-house build queue**, treated as
PROOF-regime work. The s660 carry-forward (#10) named the cleanest next brick:
*`scalarPVMMeasure` finite-additivity on disjoint measurable sets, via
`proj_pair_add` + `inner_proj_disjoint` (Pythagorean cross-term vanishing) +
`ENNReal.ofReal_add`; genuine, single-session, builds on the Born-rule identity.*

The goal was therefore **a genuine, single-session, axiom-clean theorem on the
Layer-1 scalar-spectral-measure surface** — net-new charter construction, not the
closure of a tracked sorry.

**Outcome:** the priced target turned out trivial (see next section); the
iteration pivoted and landed **2 new genuine theorems** — `scalarPVMMeasure_smul`
and `scalarPVMMeasure_parallelogram` — both axiom-clean (`#print axioms` shows
only `propext` / `Classical.choice` / `Quot.sound`), both `assert_no_sorry`-
guarded, full module build green (2370 jobs). **No open sorry was closed** (the
20 open are deep walls + permanent admissions); the open count is unchanged at
20. Honest charter-layer construction, which the dry-pool directive intends.

## The statement-verification catch (why the priced target changed)

Before attempting the carry-forward target I ran the Statement Verification
Protocol (CLAUDE.md #1 time-sink guard). The priced theorem
`μ_x(S ∪ T) = μ_x(S) + μ_x(T)` on disjoint measurable `S, T` is **already free**:
`scalarPVMMeasure E x` is a bona-fide `MeasureTheory.Measure ℝ` (built via
`Measure.ofMeasurable` with the countable-additivity witness `scalarPVMSetFn_iUnion`),
so set-additivity is exactly Mathlib's `measure_union hdisj hT` — a one-liner. The
s660 carry-forward over-priced it as a `proj_pair_add` + cross-term-vanishing
brick; the projection-level route would re-derive, by hand, a property the
`Measure` structure already carries.

So I pivoted to the content the `Measure` structure genuinely *cannot* give for
free: the **`x`-dependence**. `x` is a fixed parameter of the measure
constructor, so no measure-theoretic lemma relates `μ_{c·x}` to `μ_x` or
`μ_{x+y}` to `μ_x, μ_y`. That dependence is the scalar measure's own structure,
and it is exactly sesquilinear (it is the diagonal of `(x,y) ↦ ⟨x, E(·) y⟩`).
Both halves of that sesquilinearity are single-session bricks on the same vein
as the s660 Born-rule identity. Emitted as a `calibration` event.

## What we proved

Two complementary genuine theorems in `SpectralMeasure.lean`, both descending
from `scalarPVMMeasure_apply` (the `‖E(S)x‖²` form) and linearity of `E(S)`:

- `scalarPVMMeasure_smul` — `μ_{c·x}(S) = ‖c‖² · μ_x(S)` (the multiplicative
  half). Proof: `scalarPVMMeasure_apply` on both sides, `map_smul`+`norm_smul`
  to pull `c` out of `E(S)(c•x)`, then `ENNReal.ofReal_mul` + `ring`. This is the
  Born-rule normalization behaviour — probabilities scale quadratically with the
  state amplitude.
- `scalarPVMMeasure_parallelogram` — `μ_{x+y}(S) + μ_{x-y}(S) = 2·(μ_x(S)+μ_y(S))`
  (the additive half). Proof: `scalarPVMMeasure_apply` on all four measures,
  `map_add`/`map_sub` to distribute `E(S)` over `x±y`, then Mathlib's
  `parallelogram_law_with_norm_mul ℂ` applied to `E(S)x, E(S)y`, pushed through
  the `ENNReal.ofReal_{add,mul,ofNat}` ladder. Compiled first try.

Together these are the **two halves of the sesquilinearity of `x ↦ μ_x`** —
multiplicative + additive (parallelogram) — the polarisation input for lifting
the diagonal functional calculus `⟨x, f(A) x⟩ = ∫ f dμ_x` to the full
sesquilinear `⟨x, f(A) y⟩`. Emitted a `connection` event on the pair.

## What we advanced but didn't complete

Nothing was attempted-and-abandoned; the non-attempts were honestly out of scope:

- **The sesquilinear form itself.** `⟨x, E(S) y⟩` (off-diagonal) and the
  polarisation `⟨x, f(A) y⟩ = ¼ Σ iᵏ ⟨x+iᵏy, f(A)(x+iᵏy)⟩` are the natural next
  arc — but multi-step (define the form, prove sesquilinearity from smul +
  parallelogram, then Riesz-represent), better started fresh than rushed into a
  half-finished sorry at session end.
- The deep spectral axioms (`weighted_stepFun_L2_convergence`,
  `spectral_theorem_axiom`, `scalarMeasure_agree_Ico…`, `spectralPVM_exists_axiom`)
  stay multi-session charter walls, documented in-source.
- The two pending owner decisions (`prop-2026-06-15-002` Stone structural choice;
  `prop-2026-06-15-001` axiom-gate live wiring) remain unresolved — they gate the
  larger arc and are not loop-actionable.

## What worked / what didn't

- **Recon-via-source beat recon-via-grep.** Reading `scalarPVMMeasure_apply`
  directly revealed it is stated in the `‖·‖ * ‖·‖` *norm-product* form (not
  `‖·‖²`), which is exactly the form of Mathlib's
  `parallelogram_law_with_norm_mul` — so the parallelogram lemma matched with
  zero `sq`/`pow` massaging. The sibling `parallelogram_law_with_norm` (the `^2`
  form) would have needed an extra `simp_rw [sq]` round-trip.
- **Explicit nonneg witnesses, not `by positivity`, inside `rw`.** The
  `ENNReal.ofReal_{add,mul}` rewrites carry nonneg side-conditions; passing
  `by positivity` fails because the `p` metavar is unresolved when the tactic
  runs. `mul_self_nonneg _` / `mul_nonneg (norm_nonneg _) (norm_nonneg _)` /
  `(by norm_num : (0:ℝ) ≤ 2)` pin the argument and let `rw` unify.

## Proof patterns discovered

- **Match the Mathlib norm-form to skip a coercion round-trip.** When an in-house
  measure/operator lemma is stated with `‖·‖ * ‖·‖`, reach for the `_mul`-suffixed
  Mathlib lemma (`parallelogram_law_with_norm_mul`, `inner_self_eq_norm_mul_norm`)
  rather than the `^2` form; the `*`-form composes directly with `ENNReal.ofReal`.
- **The ENNReal `ofReal` push-through ladder for nonneg real identities:**
  `← ofReal_add` (merge a sum of `ofReal`s into one) → rewrite the real identity
  inside the single `ofReal` → `ofReal_mul` + `ofReal_ofNat` to redistribute
  numeric coefficients. A reusable recipe for lifting any nonneg-real algebraic
  identity to `ℝ≥0∞`.

## Difficulty calibration

Priced (carry-forward) as one single-session brick (set-additivity). Reality:
the priced brick was **trivial** (`measure_union`); the genuine content was the
`x`-dependence, which split into **two** EASY bricks, both compiling essentially
first-try. Net: the *complexity* was over-priced and the *count* under-delivered
by the carry-forward — an under-pricing in the unusual direction (the priced
work was easier than thought, not harder).

## Literature

- **Jordan & von Neumann (1935)**, *On inner products in linear, metric spaces*
  (Ann. of Math. 36): a normed space is an inner-product space **iff** the
  parallelogram law `‖x+y‖²+‖x−y‖² = 2‖x‖²+2‖y‖²` holds. `scalarPVMMeasure_parallelogram`
  is the measure-side shadow of this — `μ_x` inherits the parallelogram identity
  precisely because `H` is an inner-product space (Mathlib's
  `parallelogram_law_with_norm_mul`). ([ProofWiki statement](https://proofwiki.org/wiki/Parallelogram_Law_(Inner_Product_Space)), [Rosenzweig notes](https://matthewhr.wordpress.com/wp-content/uploads/2012/09/jordan-von-neumann-theorem.pdf))
- **Reed & Simon**, *Methods of Modern Mathematical Physics I*, §VII (spectral
  theorem via spectral measures + functional calculus): `⟨ψ, f(A)ψ⟩ = ∫ f dμ_ψ`,
  and the **polarisation identity recovers `⟨ψ, f(A)φ⟩`** from the diagonal, then
  the **Riesz lemma on the sesquilinear form** `(ψ,φ) ↦ ⟨ψ,f(A)φ⟩` reconstructs
  the bounded operator `f(A)`. This is exactly the downstream consumer of today's
  two halves. ([functional-calculus approach, arXiv:2003.06130](https://arxiv.org/pdf/2003.06130))

## Formalization insights

- **The genuinely-new content of a "scalar measure" lemma is always the
  state-dependence, never the set-dependence.** Set-level properties (additivity,
  monotonicity, ∅↦0) are free from the `Measure` structure (`measure_union`,
  `measure_mono`, `measure_empty`); the `x`-dependence is the only place a `μ_x`
  lemma can carry non-trivial mathematics. A useful filter for future PVM-measure
  bricks: if the statement quantifies only over sets, check whether Mathlib's
  generic `Measure` API already closes it before reaching for `proj_*`.

## In plain language
Picture a sound-level meter that reports how much power a recording carries in each band of pitches: the recording is the state x, and the meter's reading across bands is the measure μ_x. This session pins down two rules for how that meter responds when you adjust the recording rather than the band you inspect. First, turn the volume up by a factor c and the power in every band rises by c² — power grows as the square of the amplitude, the same quadratic signature as the Born rule. Second, a balance rule: take two recordings, and the meter on their sum plus the meter on their difference always equals twice the meter on each alone (the parallelogram law) — and because both rules hold band-by-band identically, the genuinely new content lives in how the meter answers to the recording, not to which band you pick.
Analogy confidence: 80/100

## How this connects to the mass gap

The scalar spectral measure `μ_x(S) = Prob(energy ∈ S | state x)` is the
probabilistic content of the spectral theorem; the mass-gap condition is
`μ_x((0,Δ)) = 0` for all `x`. The functional calculus `f(A) = ∫ f dE` is built
diagonally (`⟨x, f(A)x⟩ = ∫ f dμ_x`); turning that into the operator `f(A)`
needs the **full** sesquilinear `⟨x, f(A)y⟩`, obtained by polarising the diagonal
— which requires exactly that `x ↦ μ_x` be sesquilinear. Today supplies both
halves of that sesquilinearity, the polarisation input on the Yang-Mills road and
the Riemann (Berry–Keating) spectral pillar alike.

## What should happen next

- **The off-diagonal form `⟨x, E(S) y⟩` and the polarisation lemma** — the
  natural next arc: define the sesquilinear form, prove its sesquilinearity from
  `scalarPVMMeasure_smul` + `scalarPVMMeasure_parallelogram`, then Riesz-represent
  to recover `E(S)`/`f(A)` off-diagonal. Multi-step; deserves a dedicated start.
- **`scalarPVMMeasure_smul` for real scalars / a `_zero` convenience** if a
  downstream consumer wants them — both one-liners on today's lemmas.
- Continue the continuous functional-calculus algebra toward the resolvent-first
  reconstruction (ST-A7), as in s660.
- `prop-2026-06-15-002` (Gap-1 structural choice) still gates the Stone bridge;
  `prop-2026-06-15-001` (axiom-gate live wiring) still awaits a decision — both
  owner calls.

## Open questions

- Can the two sesquilinearity halves plus the polarisation identity produce
  `⟨x, f(A) y⟩` for bounded continuous `f` **without** invoking the
  Lebesgue-differentiation axiom — feeding a resolvent-first spectral calculus
  for the mass-gap road that uses only the continuous symbols it actually needs?

## Sorry status changes

- Open sorrys: **20 → 20 (unchanged)** — no tracked sorry was closed; the deep
  walls and permanent admissions remain.
- Net-new genuine theorems: **+2** (`scalarPVMMeasure_smul`,
  `scalarPVMMeasure_parallelogram`), both `assert_no_sorry`-guarded, axiom-clean.
- Honest-count breakdown: genuine 715 → **717** / specified 20 /
  axiom-discharged 76 / vacuous 1 / open 20 / silent 0.

## Session audit

- Module build (`PhysProof.Analysis.UnboundedOperator.SpectralMeasure`): clean,
  2370 jobs, 0 errors (warnings are pre-existing style nits on unrelated lines).
- `#print axioms` on both new theorems: only `propext` / `Classical.choice` /
  `Quot.sound` — no `sorryAx`, no project axioms.
- Proof-kind classifier: no regression (vacuous 1, specified 20,
  axiom-discharged 76 unchanged).

## Files modified

- `PhysProof/Analysis/UnboundedOperator/SpectralMeasure.lean` —
  `+scalarPVMMeasure_smul` + `+scalarPVMMeasure_parallelogram` + their two
  `assert_no_sorry` guards.

## Activity log highlights

- `session_start` — dry pool (6 sessions) → charter build-queue (scalar spectral
  measure).
- `calibration` — priced target (set-additivity) is free via `measure_union`;
  pivoted to the state-dependence the `Measure` structure can't give.
- `proved` ×2 — `scalarPVMMeasure_smul`, `scalarPVMMeasure_parallelogram`.
- `connection` — the two halves compose to the sesquilinearity of `x ↦ μ_x`, the
  polarisation input for `⟨x, f(A) y⟩`.
