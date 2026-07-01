# Session 665 — 2026-06-16

> _The measure had its object; now the integral has something to integrate._

Regime: PROOF · active pillar: riemann · autonomous loop iteration (continuing the
s660–s664 off-diagonal spectral arc).

## Goal

Session 664 packaged the off-diagonal sesquilinear form `S ↦ ⟨x, E(S) y⟩` as a
literal `MeasureTheory.ComplexMeasure ℝ` (`offDiagComplexMeasure`, the complex
measure `μ_{x,y}`). The named next layer of the arc — the s664 carry-forward, the
s663/s662 "Riesz target" — is the **integral** against it: the off-diagonal
functional calculus `⟨x, f(A) y⟩ = ∫ f dμ_{x,y}` for a bounded Borel symbol `f`.
This session opens that layer: define the object `∫ f dμ_{x,y}` and ground it
honestly against the measure built last session.

The #1 ranked target `haagKastler_is_lcqft_on_minkowski_unconditional` was **declined
again** — the unchanged scanner re-ranks the `PEmpty.elim` phantom every warm-start
(≈12 refusals now; degenerately true, no non-gameable strengthening expressible
until the Lorentzian-metric + algebra layers exist). Named per invariant #11, and
`horizontalLift` (FATIGUED, charter Layer 7) left untouched. Redirected to the
genuine charter-Layer-1 frontier instead.

## What we proved

Mathlib's Bochner integral `∫ f ∂μ` is defined against **positive** measures only —
there is no integration theory for complex/vector measures. So `∫ f dμ_{x,y}` cannot
be a Mathlib integral against `offDiagComplexMeasure` directly. The honest
construction — and the textbook one (Reed & Simon §VII) — is the **complex
polarisation of four ordinary Bochner integrals** against the four *positive*
diagonal measures `μ_{x±y}`, `μ_{x±iy}`, mirroring `scalarPVMMeasure_polarization`
one level up (`set ↦ integral`).

One `noncomputable def` and nine genuine, axiom-clean, `assert_no_sorry`-guarded
theorems in `PhysProof/Analysis/UnboundedOperator/SpectralMeasure.lean` (full
`lake build`: 0 errors in 7033 declarations, all linters pass):

- **`offDiagIntegral E f x y`** — the off-diagonal spectral integral, defined as
  `(∫f dμ_{x+y} − ∫f dμ_{x−y} + (∫f dμ_{x−iy} − ∫f dμ_{x+iy})·i) / 4`.
- **`offDiagIntegral_indicator` (the keystone)** — `∫ 1_S dμ_{x,y} = ⟨x, E(S) y⟩`
  for measurable `S`. This is the crown jewel: it certifies that `offDiagIntegral`
  genuinely *is* `∫ · dμ_{x,y}`, agreeing with the complex measure
  `offDiagComplexMeasure` on the indicators the integral is built from. Each diagonal
  integral collapses to `(μ_v S).toReal` via `integral_indicator_const`, and the
  polarised combination is then exactly `scalarPVMMeasure_polarization`.
- **`offDiagIntegral_indicator_eq_measure`** — the explicit `integral ↔ measure`
  bridge (`= offDiagComplexMeasure E x y S`).
- **`offDiagIntegral_smul`** — ℂ-homogeneity in the symbol `f` (no integrability
  hypothesis), and **`offDiagIntegral_zero`**.
- **Grounded sesquilinearity** — `offDiagIntegral_indicator_add_right`,
  `_smul_right` (linearity in the right state `y`), `_conj_symm` (Hermitian
  symmetry). With these, `(x, y) ↦ ∫ 1_S dμ_{x,y}` is a Hermitian sesquilinear form
  on the grounded indicator level.
- **`scalarPVMMeasure_smul_measure`** — the state-homogeneity `μ_{c•x} = ‖c‖² • μ_x`
  *as measures* (via `Measure.ext`), and **`integral_scalarPVMMeasure_smul`** — its
  integral lift `∫ f dμ_{c•x} = ‖c‖² · ∫ f dμ_x`. Reusable building blocks toward the
  general-`f` homogeneity.

## What worked

- **Polarisation as the definitional bridge.** Because Mathlib only integrates
  against positive measures, defining `∫ f dμ_{x,y}` as the `iᵏ`-weighted sum of four
  *positive*-measure Bochner integrals is the only honest route — and it makes the
  keystone fall out of `scalarPVMMeasure_polarization` (already proved s662) without
  re-deriving any analysis.
- **`show`-retype to dodge the instance diamond.** Forcing the goal's smul into a
  freshly-elaborated canonical `r • (1:ℂ)` let the RCLike lemma finally match (see
  *Formalization insights*).
- **Explicit-arg `rw [integral_smul c f]`** on the *smul* form (before converting to
  `*`) cleared the scalar-out-of-integral step where the higher-order implicit match
  failed.
- **Grounded sesquilinearity reused the keystone wholesale** — `add_right`/`_smul_right`/
  `_conj_symm` are each two-line consequences of `offDiagIntegral_indicator` plus an
  inner-product lemma.

## Proof patterns discovered

- **"Polarisation lifts structure one level up."** s662 polarised `set ↦ ⟨x,E(S)y⟩`;
  this session polarises `integral ↦ ∫f dμ_{x,y}`. The same four-point `iᵏ`
  combination that recovered complex amplitudes from real probabilities at the set
  level recovers the complex integral from four real (positive-measure) integrals.
  The grounding keystone is the *same* `scalarPVMMeasure_polarization` evaluated on
  indicators. A reusable template: when Mathlib lacks the complex/vector object, build
  it as the polarisation of the positive objects it already has.
- **The instance-diamond `show`-retype.** When a Mathlib lemma's output carries a smul
  (or other instance) whose discrimination-tree key differs from every named rewrite
  lemma, `show` the goal into the canonical syntactic form (defeq) before rewriting.

## Difficulty calibration

- `offDiagIntegral_indicator` (keystone): rated EASY–MEDIUM, actually MEDIUM — the
  mathematics (polarisation + the prior `scalarPVMMeasure_polarization`) was easy, but
  the missing Bochner import and the real-smul instance diamond made *landing* it
  MEDIUM.
- `offDiagIntegral_smul`: rated TRIVIAL (just `integral_smul`), actually MEDIUM — the
  higher-order `?f a` match failed and `unfold` left a hidden beta-redex; needed
  `simp only [offDiagIntegral]` + explicit-arg `rw [integral_smul c f]`.
- general-`f` sesquilinearity: rated EASY (carry-forward: "descends from polarization
  + the measure's linearity"), actually HARD/multi-session — it is the Jordan–von
  Neumann / simple-function-density step, not a corollary of the measure laws.

## Formalization insights

- **The missing import.** `SpectralMeasure.lean` imported only `Measure.*` modules,
  never the Bochner integral, so `∫…∂μ` parsed as "expected token" at the def body and
  `integral_indicator_const` / `integral_smul` / `integral_zero` were Unknown
  identifiers — the entire "contains sorry" cascade was downstream of one missing
  line. Fix: `import Mathlib.MeasureTheory.Integral.Bochner.Set`.
- **The real-smul instance diamond (the genuine surprise).**
  `integral_indicator_const` yields `μ.real S • (1:ℂ)` in the `NormedSpace ℝ ℂ`
  Module-smul instance, which matches **no** named real-smul lemma's discrimination
  tree — `Complex.real_smul`, `RCLike.real_smul_eq_coe_mul`, full `simp`, and explicit
  `rw` *all* miss with "pattern `?r • ?z` not found", because the instance path is
  syntactically distinct (though defeq). Idiom that works: `show` the goal into a
  freshly-written *canonical* `r • (1:ℂ)`, then `RCLike.real_smul_eq_coe_mul` fires;
  a final `simp` reconciles the `RCLike.ofReal` vs `Complex.ofReal` coercion.
- **The hidden beta-redex.** `unfold offDiagIntegral` leaves the integrand as a
  beta-redex `(fun t' => c • f t') t` that the pretty-printer silently reduces in
  display but `rw` sees literally — so `rw` "could not find the pattern" against what
  *looked* like a clean term. Fix: `simp only [offDiagIntegral]` (which beta-reduces)
  then `rw [integral_smul c f]` with explicit args.

## In plain language
The integration tool on hand is like a kitchen scale that can only read non-negative weights — it can never report a signed or rotating quantity, yet the relationship we want between two quantum states x and y is genuinely complex (it has a direction, not just a size). So the session weighs four separate mixtures on that positive-only scale — the blend x+y, the blend x−y, and two quarter-turn blends x±iy — and recombines the four honest readings with rotating signs, the polarisation trick that rebuilds a signed, complex total out of four purely positive measurements. The keystone theorem then checks the books: on every simple yes-or-no band (the set S), this reconstructed reading exactly equals the value you'd get by consulting the spectral projection E(S) directly, so the rebuilt complex integral provably is the real thing and not just a clever bookkeeping fiction.
Analogy confidence: 80/100

## How this connects to the mass gap

The off-diagonal functional calculus `⟨x, f(A) y⟩ = ∫ f dμ_{x,y}` is the layer the
**Riesz representation** step consumes to recover the bounded operator `f(A)` itself
off the diagonal (Reed & Simon §VII). That operator-valued functional calculus is
what `SpectralTheorem.lean`'s reconstruction fix-path (`⟨Tx,y⟩ = ∫λ dμ_{x,y}`) is
built on — and the spectral theorem is the machinery in which the Yang–Mills mass-gap
condition `E((0,Δ)) = 0` is *stated*. Today's keystone is the first rung of that
ladder: the integral now provably agrees with the spectral measure on every band.

## What should happen next

1. **General-`f` sesquilinearity** via simple-function density (named referent below)
   — the next analytic brick.
2. **Then Riesz-represent** `(x, y) ↦ ⟨x, f(A) y⟩` to recover bounded `f(A)`
   off-diagonal — the terminal capstone (Reed & Simon §VII; multi-session).
3. A cheap adjacent brick: `offDiagIntegral_add` (integrand additivity) under
   per-measure `Integrable` hypotheses — free for bounded measurable `f` against the
   finite `μ_v`.

## What we did NOT land (the honest scope)

**Sesquilinearity in `(x, y)` for a *general* bounded Borel `f` is not proved**, and
the carry-forward's hope that it "descends from `scalarPVMMeasure_polarization` + the
measure's linearity" is optimistic. The obstruction is genuine and named:
`v ↦ ∫ f dμ_v` is a **quadratic** functional (`scalarPVMMeasure_smul` gives
`μ_{c•x} = ‖c‖² μ_x`, plus the parallelogram law), so the polarisation of four such
integrals is sesquilinear only via the **Jordan–von Neumann argument / simple-function
density** — lift the per-band `inner_proj_pair_add` through the integral. For *simple*
`f` it is term-wise immediate (the integral is a finite sum of indicator terms, each
sesquilinear by the keystone); for general bounded Borel `f` it is the arc's next
multi-session analytic brick. This session proves it only at the grounded indicator
level, and names the referent honestly rather than softening the claim.

## Sorry status changes

Open-sorry count **unchanged at 20**. This is charter-Layer-1 construction (ten
net-new genuine, axiom-clean theorems built *next to* the walls), not sorry-closure —
and the loop says so plainly rather than dressing construction as gap-closure. Done
(genuine, present-proof) count grows by the ten new declarations. No sorrys opened, no
statements weakened.

## Session audit

- **Honesty:** every new declaration is genuine — no `True`, no vacuous existential,
  no conditional-form repackaging; all `assert_no_sorry`-guarded; full build clean.
  The one overclaim risk (calling the whole brick "done") is disclosed: general-`f`
  sesquilinearity is explicitly *not* landed and its blocker is named.
- **Scope:** the phantom #1 target was declined with a named reason (invariant #11),
  not silently skipped; the genuine frontier was chosen instead.
- **Build:** `lake build` full, 0 errors, all linters pass, 8607 jobs.
- **Risk:** the polarisation-of-four-integrals definition is honest but verbose; if a
  downstream consumer wants a single-object `∫ · dμ_{x,y}`, the keystone is the bridge
  that lets them treat it as one.

## Literature

- **Reed & Simon, *Methods of Modern Mathematical Physics* Vol. I, §VII** — the Borel
  functional calculus and the spectral theorem `f(A) = ∫ f dP`; the source of the
  `⟨x, f(A) y⟩ = ∫ f dμ_{x,y}` identity this session grounds at the indicator level.
- **The off-diagonal complex measure** `μ_{u,v}(ω) = ⟨E(ω)u, v⟩` is the standard
  object: for every `u, v ∈ H` it is a complex measure on the Borel σ-algebra; the
  functional calculus integrates against it.
- **The polarisation / Jordan–von Neumann structure** is exactly why the off-diagonal
  integral is *not* free from the diagonal Born-probability measures: a quadratic
  functional's polarisation is sesquilinear only through the parallelogram identity —
  the named obstruction to the general-`f` step.

Sources:
- [Borel functional calculus — Wikipedia](https://en.wikipedia.org/wiki/Borel_functional_calculus)
- [Projection-valued measure — Wikipedia](https://en.wikipedia.org/wiki/Projection-valued_measure)
- [The Spectral Theorem (Berkeley notes, L. Tomczak)](https://math.berkeley.edu/~ltomczak/notes/SpecThm.pdf)
