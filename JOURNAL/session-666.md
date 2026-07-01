# Session 666 — 2026-06-16

> _The integral was grounded; now it is a complete sesquilinear form._

Regime: PROOF · active pillar: riemann · autonomous loop iteration 2 (extending the
s665 off-diagonal spectral-integral layer).

## Goal

Session 665 landed the off-diagonal spectral integral `offDiagIntegral`
(`∫ f dμ_{x,y}` as the polarisation of four positive-measure Bochner integrals), its
keystone grounding `∫ 1_S dμ_{x,y} = ⟨x, E(S) y⟩`, ℂ-homogeneity in the symbol, and
the *right-slot* grounded sesquilinearity (`add_right`, `smul_right`, `conj_symm`).
Two structural pieces were missing to make the layer a self-contained object: the
**left-slot** (antilinear) half of the sesquilinear form, and **additivity in the
symbol** `f` (I had `smul` and `zero` but not `add`). This iteration closes both.

The #1 ranked target `haagKastler_is_lcqft_on_minkowski_unconditional` was declined
again (same `PEmpty.elim` phantom, now logged as "5 attempts"), per invariant #11.

## What we proved

Four genuine, axiom-clean, `assert_no_sorry`-guarded theorems in
`PhysProof/Analysis/UnboundedOperator/SpectralMeasure.lean` (full `lake build`: 0
errors, all linters pass):

- **`offDiagIntegral_add`** — `∫ (f + g) dμ_{x,y} = ∫ f dμ_{x,y} + ∫ g dμ_{x,y}`,
  given integrability of `f` and `g` against each of the four shifted diagonal
  measures, and **`offDiagIntegral_sub`** (the same for `f − g`). With
  `offDiagIntegral_smul`/`_zero` (s665) these make `f ↦ ∫ f dμ_{x,y}` ℂ-linear in the
  symbol on every integrable class.
- **`offDiagIntegral_indicator_add_left`** — additivity in the left state `x`, and
  **`offDiagIntegral_indicator_smul_left`** — conjugate-homogeneity in `x`
  (`∫ 1_S dμ_{c•x, y} = conj(c) • ∫ 1_S dμ_{x,y}`). Together with the s665 right-slot
  lemmas, `(x, y) ↦ ∫ 1_S dμ_{x,y}` is now a **complete sesquilinear form** —
  antilinear in `x`, linear in `y`, Hermitian.

The integral layer is now fourteen declarations: one `noncomputable def` and thirteen
theorems.

## What worked

- **Both additions fell out first build.** `offDiagIntegral_add`/`_sub` are
  `simp only [offDiagIntegral]` + `integral_add`/`integral_sub` ×4 + `ring`; the
  left-slot lemmas are the keystone + `inner_add_left` / `inner_smul_left`. No
  instance-diamond or beta-redex fights this iteration — the s665 idioms (explicit
  args, `simp only [offDiagIntegral]` to beta-reduce) carried over cleanly.

## Proof patterns discovered

- **The grounded keystone is a linearity engine.** Every sesquilinearity corollary
  (both slots, both operations) is two lines: rewrite the three `offDiagIntegral`
  occurrences to `⟨·, E(S) ·⟩` via `offDiagIntegral_indicator`, then apply the
  matching inner-product lemma (`inner_add_left/right`, `inner_smul_left/right`). Once
  the integral is *grounded* to the inner product on indicators, the entire
  sesquilinear structure is inherited for free from `InnerProductSpace`.

## Difficulty calibration

- `offDiagIntegral_add` / `_sub`: rated EASY (carry-forward called it "a cheap
  adjacent brick"), actually EASY — first build, modulo the eight honest
  integrability hypotheses.
- `offDiagIntegral_indicator_add_left` / `_smul_left`: rated TRIVIAL, actually TRIVIAL
  — two-line keystone consequences, exactly as predicted.

## Formalization insights

- The eight `Integrable` hypotheses on `offDiagIntegral_add` are honest, not
  cosmetic: `integral_add` genuinely needs integrability, and integrating a complex
  measure through four positive ones means four pairs of hypotheses. For a *bounded*
  Borel symbol they are all automatic (each `scalarPVMMeasure E v` is an
  `IsFiniteMeasure`), so a downstream bounded-symbol corollary can discharge them — a
  small named next brick rather than a hidden assumption baked into the statement.
- `inner_smul_left` lands `conj c * ⟨x, z⟩`; pairing it with `smul_eq_mul` on the
  `(starRingEnd ℂ) c • _` right-hand side closes the goal by `rfl` — the antilinear
  slot needs no special handling beyond naming the conjugation.

## In plain language
Picture a totaling machine with two input trays: drop a list of contributions in the left tray and another in the right, and it reads out a single number. This session proved the machine obeys the bookkeeping rules you'd expect of an honest till — merge two lists in either tray and the totals add up, scale a list and the readout scales to match — with one deliberate quirk: the left tray applies a mirror-flip the right tray does not, and swapping the trays mirror-flips the readout. You can also split the weighting recipe it runs into pieces and add the partial totals. The real win was the shortcut: once each single line-item is priced by one fixed reference rule, all of this well-behaved arithmetic follows automatically, with no item-by-item checking.
Analogy confidence: 72/100

## How this connects to the mass gap

A *sesquilinear* form that is antilinear in `x`, linear in `y`, and Hermitian is
exactly the shape of `⟨x, T y⟩` for a self-adjoint operator `T` — and recovering that
operator from the form is the Riesz step that turns the spectral integral into the
bounded functional calculus `f(A)`. Completing both slots is the structural
precondition for that representation: the form must *be* sesquilinear before Riesz can
hand back an operator. That operator-valued calculus is the machinery in which the
Yang–Mills mass-gap condition `E((0,Δ)) = 0` is stated.

## What should happen next

1. A **bounded-symbol corollary** of `offDiagIntegral_add` discharging the four
   integrability pairs from `IsFiniteMeasure` + boundedness — makes the linearity
   usable without eight hypotheses at every call site.
2. **General-`f` sesquilinearity** (the s665 named blocker): the Jordan–von Neumann /
   simple-function-density lift of the grounded sesquilinearity to all bounded Borel
   `f`. Multi-session.
3. **Riesz representation** `(x, y) ↦ ⟨x, f(A) y⟩ ↦ f(A)` — the terminal capstone.

## What we did NOT land (the honest scope)

The sesquilinearity proved here is still **grounded** — it holds for the indicator
symbol `1_S`, not for a general bounded Borel `f`. The general-`f` lift remains the
named multi-session blocker (quadratic functional ⟹ Jordan–von Neumann). This
iteration completes the *form* on indicators and the *symbol* linearity separately; it
does not combine them into general-`f` sesquilinearity, and does not claim to.

## Sorry status changes

Open-sorry count **unchanged at 20**. Charter-Layer-1 construction (four net-new
genuine, axiom-clean theorems), not sorry-closure. No sorrys opened, no statements
weakened.

## Session audit

- **Honesty:** all four declarations genuine, `assert_no_sorry`-guarded, full build
  clean; the grounded-vs-general distinction is stated explicitly rather than blurred.
- **Scope:** the phantom #1 target was declined with a named reason (invariant #11).
- **Risk:** this is lemma-mining adjacent — the right-slot/left-slot/integrand
  corollaries are cheap consequences of the s665 keystone. Their value is
  completeness (the layer is now a closed sesquilinear-form object), not depth; the
  depth is in the named multi-session blockers, which are honestly deferred.

## Literature

- **Reed & Simon, *Methods of Modern Mathematical Physics* Vol. I, §VII** — the Borel
  functional calculus and the sesquilinear form `⟨x, f(A) y⟩ = ∫ f dμ_{x,y}` whose
  structural prerequisites this iteration completes.
- **The off-diagonal complex measure** `μ_{u,v}(ω) = ⟨E(ω)u, v⟩` is sesquilinear in
  `(u, v)` for each fixed `ω`; the integral inherits that structure on indicators.

Sources:
- [Borel functional calculus — Wikipedia](https://en.wikipedia.org/wiki/Borel_functional_calculus)
- [Projection-valued measure — Wikipedia](https://en.wikipedia.org/wiki/Projection-valued_measure)
