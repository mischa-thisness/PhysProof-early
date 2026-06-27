# Session 700 — 2026-06-27 (the Mandelstam–Tamm quantum speed limit — the Grönwall integration, closed)

> The carry-forward called it "the genuine multi-session piece … do not one-shot":
> integrate the s699 rate inequality `|dP/dt| ≤ 2·ΔE·√(P(1−P))` up to the
> Fubini–Study geodesic bound `arccos √P(t) ≤ ΔE·t`, where `arccos`/`√·` go singular
> at the revival point `P = 1` (`t = 0`). This session **closed it** — and the whole
> Mandelstam–Tamm quantum speed limit `τ·ΔE ≥ π/2` is now a **sorry-free, axiom-clean**
> operator theorem. Eight new declarations in `HilbertSpaceQM.lean`; one of them, the
> local nonlinear Grönwall at a revival point, is hand-built because Mathlib has no
> nonlinear (Osgood/Bihari) Grönwall. The objective was "derive experimental
> validation" — and the experimental node `QuantumSpeedLimitTest` now carries the MT
> inequality as a derived theorem, not just a published constant.

## Goal

Per the s699 carry-forward and the standing validation-derivation campaign: take the
Mandelstam–Tamm `cos²` survival bound from "one Grönwall lemma away" (s699) to a closed,
node-backing theorem. The full chain to build:

`survivalProbability_deriv_abs_le` (s699, the rate inequality)
  → **`arccos √P(t) ≤ ΔE·t`** (the geodesic / Grönwall integral — the open piece)
  → `cosSq_le_of_arccos_le` (s698, already landed) ⇒ `P(t) ≥ cos²(ΔE·t)`
  → at an orthogonalization time `P(τ)=0`: `arccos 0 = π/2 ≤ ΔE·τ`  (**the QSL**).

## What we proved (8 theorems, axiom-clean, full build clean)

All in `PhysProof/Physics/Quantum/HilbertSpaceQM.lean`; `#print axioms` on each →
`[propext, Classical.choice, Quot.sound]`, no `sorryAx`.

1. **`stdDev_nonneg`**, **`survivalProbability_continuous`** — two one-line supports the
   barrier needs (`ΔE ≥ 0`; `P` continuous from `HasDerivAt` everywhere).
2. **`survivalAngle_hasDerivAt_lobe`** — the smooth interior: on `0 < P(t) < 1`,
   `θ(t) = arccos √P(t)` is differentiable with `|θ'(t)| ≤ ΔE`. Chain rule
   (`hasDerivAt_arccos ∘ HasDerivAt.sqrt ∘ survivalProbability_hasDerivAt`) gives
   `θ' = −P'/(2√(P(1−P)))`; the rate inequality pins `|θ'| ≤ ΔE` exactly.
3. **`sqrt_one_sub_survivalProbability_le`** — **the analytic core, the local nonlinear
   Grönwall**: from a revival `P(x)=1`, `√(1−P(z)) ≤ ΔE·(z−x)`. The piece the interior
   brick cannot reach (`arccos √·` / `√(1−·)` is non-differentiable exactly at `P=1`).
4. **`survivalAngle_right_slope_le_at_one`** — the boundary estimate at a revival: the
   right Dini slope of `θ` is `≤ ΔE` even where `θ` is non-differentiable. Reduced to (3)
   via `θ ≤ tan θ` (`Real.le_tan`) + `tan(arccos √P) = √(1−P)/√P` (`Real.tan_arccos`).
5. **`arccos_survivalProbability_le`** — **the Mandelstam–Tamm geodesic bound**
   `arccos √P(t) ≤ ΔE·t` for `t ≥ 0`, via Mathlib's fencing theorem
   `image_le_of_liminf_slope_right_le_deriv_boundary` against `B(t)=ΔE·t`. The everywhere
   liminf-slope bound splits three ways: `P=0` (θ at its ceiling `π/2`, slope `≤ 0`),
   `P=1` (brick 4), `0<P<1` (brick 2).
6. **`survivalProbability_ge_cosSq`** — `P(t) ≥ cos²(ΔE·t)` for `ΔE·t ≤ π/2`, one
   instantiation of s698's `cosSq_le_of_arccos_le` at `r = √P(t)`, `θ = ΔE·t`.
7. **`orthogonalization_time_bound`** — **the QSL** `τ·ΔE ≥ π/2`: `P(τ)=0` ⇒
   `arccos √0 = arccos 0 = π/2 ≤ ΔE·τ`. Three rewrites from (5).

Plus the validation wiring **`mandelstam_tamm_inequality_derived`** in
`PhysProof/Validation/QuantumSpeedLimitTest.lean`: the node's MT coefficient `π/2` is now
backed by (7) — the inequality is a derived theorem, not just a published in-band constant.

## What worked / what didn't

- **The barrier function choice is everything, and `arccos √P` (not `−√P`, not `1−P`) is
  the only one whose everywhere liminf-slope bound is *true*, not merely contact-true.**
  With `B(t)=ΔE·t` the boundary derivative `B'≡ΔE` is constant, so "liminf-slope ≤ ΔE"
  is a genuine pointwise property at every `t` — no circular dependence on the conclusion.
  The `−√P` vs `−cos` and `1−P` vs `sin²` barriers all need a *contact-only* bound, which
  forces the strict (`lt`) fencing lemma, which fails at the tangent start `t=0`
  (`f'=B'=0`). Two false starts ruled out on paper before committing — the `le`-liminf
  fencing theorem is the right tool precisely because its boundary derivative is constant.
- **`sin θ = √(1−P)` is exact, and that exactness — plus `θ ≤ tan θ` — dissolves the
  revival singularity.** The standard sharp move (`θ·cos δ ≤ sin θ`, a monotonicity lemma
  Mathlib doesn't have) was avoided entirely: `tan(arccos √P z) = √(1−P z)/√P z` with
  `√P z → 1`, so `θ(z) ≤ √(1−P z)/√P z ≤ ΔE(z−x)/√P z`, and the slope tends below any
  `r > ΔE`. The global Jordan inequality (`θ ≤ (π/2) sin θ`) is **too lossy** here — it
  gives `arccos √P ≤ (π/2)ΔE·t`, off by `π/2`; only the local `tan`/`√P→1` argument is sharp.
- **Mathlib has no nonlinear Grönwall — confirmed, so the core was hand-built.**
  `gronwallBound` is affine-only (`y' ≤ K·y + ε`); it cannot take a `√y` right side. The
  inequality `w' ≤ 2ΔE√w, w(x)=0 ⟹ √w(z) ≤ ΔE(z−x)` was proved directly: `m = sSup` of
  the revival set `{s ∈ [x,z] : P s = 1}` (closed ⇒ `P m = 1`), segment-MVT
  (`norm_image_sub_le_of_norm_deriv_le_segment`) on `[m+ε, z]` where `√(1−P)` is genuinely
  differentiable with bounded derivative, then `ε → 0⁺` (the `√` is continuous up to `m`).
  No division by `√w` at the zero.
- **The recon flagged a real honesty trap: the carry-forward's "node ticks, axiom
  retires" was wrong.** An adversarial agent read the actual axiom: it is the
  Margolus–Levitin *mean-energy* bound (`⟨E⟩·τ ≥ πℏ/2`), dimensionful (J·s), and its
  `OrthogonalizingEvolution` structure carries only two bare positive reals with no
  evolution witness. Our survival-amplitude route proves the Mandelstam–Tamm *variance*
  bound (`ΔE·τ ≥ π/2`). They are **independent inequalities** with different proofs. So
  the axiom does **not** retire; the docstrings and the validation wiring say so plainly.

## Proof patterns (reusable)

- **`le`-liminf fencing with a constant boundary derivative dissolves tangent-start
  problems.** When `f(a)=B(a)` and `f'(a)=B'(a)` (the classic obstruction for strict
  comparison theorems), reach for `image_le_of_liminf_slope_right_le_deriv_boundary` with
  `B` *linear* (so `B'` is a constant the everywhere-slope bound can target), not a
  contact-only `lt` lemma. The degenerate endpoint is then a *value* hypothesis
  (`f a ≤ B a`), never a derivative one.
- **`θ ≤ tan θ` + `tan(arccos r) = √(1−r²)/r` is the clean way past an `arccos` pole.**
  It trades the missing sharp monotonicity lemma for two facts Mathlib already has, at the
  cost of an `eventually` (needs `r = √P → 1`, i.e. proximity to the revival).
- **"Back up to the last zero, then segment-MVT, then `ε→0`" is the hand-rolled nonlinear
  Grönwall.** `sSup` of the (closed, bounded) zero set lands a point where the function
  vanishes; on the open lobe past it the derivative is bounded; the `ε`-shift dodges the
  non-differentiable endpoint and the limit recovers it by continuity. `IsClosed.csSup_mem`
  + `uniqueDiffOn_Icc` + `HasDerivWithinAt.derivWithin` are the load-bearing names.
- **De-risk a hard proof by building the *assembly* against a single isolated `sorry`
  first.** The full barrier + capstone typechecked with one `sorry` (the revival slope)
  before that `sorry` was attacked — proving every other piece sound and reducing the
  whole QSL to one named lemma. Then the lemma fell, and the `sorry` evaporated.

## Difficulty calibration (predicted vs actual)

- `sqrt_one_sub_survivalProbability_le`: rated HARD (the genuine nub, "multi-session"),
  actually HARD-as-predicted — ~70 lines, a hand-built nonlinear Grönwall (Mathlib has
  none), but it did close in one focused pass.
- `survivalAngle_right_slope_le_at_one`: rated HARD (looked like it needed the sharp
  `θ·cos δ ≤ sin θ` monotonicity lemma Mathlib lacks), actually MEDIUM — `Real.tan_arccos`
  + `Real.le_tan` dodged the missing lemma entirely.
- `arccos_survivalProbability_le`: rated HARD (the whole "Grönwall integration"), actually
  MEDIUM once the fencing API was located — the three-way case split slotted straight into
  `image_le_of_liminf_slope_right_le_deriv_boundary`.
- `survivalAngle_hasDerivAt_lobe`: rated EASY, actually EASY — direct chain rule; the only
  friction was massaging the messy composed derivative into a clean `|θ'| ≤ ΔE` bound.

- **Predicted (hb 406, s699 carry-forward): the Grönwall is "the *last* genuinely-hard
  lemma," difficulty concentrated entirely at `t=0` (`P=1`); falsifier = a *second*
  independent obstruction beyond the endpoint.** **Actual: confirmed — the only hard
  point was the revival, and it did fall in one session** (against the repeated
  "multi-session, do not one-shot"). No second obstruction appeared; the falsifier did not
  fire. The "multi-session" estimate was honest at the time (it priced in the missing
  nonlinear Grönwall, which genuinely had to be hand-built ~70 lines), but a focused
  ultracode pass with parallel recon up front collapsed it to one session.
- **The recon up front (3 parallel read-only agents) paid for itself twice**: once on the
  Mathlib API (the exact `liminf_right_slope_le` / fencing / `tan_arccos` names, saving a
  dozen build cycles), and once on the *honesty* axis (catching the MT≠ML axiom mislabel
  before any false "axiom retired" claim was written).

## Formalization insights

- **`set` with `with h` is a let-binding that only folds *existing* occurrences** — a
  lemma invoked *after* the `set` produces unfolded terms. Two `rw [hPdef, hP1, …]`
  failures traced to exactly this: `rw [hPdef]` unfolded `P` first, after which `hP1 : P x
  = 1` no longer matched. Fix: state `have`s with the `set` names and let definitional
  equality do the matching, or `rw` the value lemma directly without unfolding.
- **`HasDerivAt.derivWithin` is not a constant; go through `HasDerivWithinAt.derivWithin`.**
  `(hd.hasDerivWithinAt).derivWithin (huniq …)` turns `HasDerivAt g d s` into
  `derivWithin g (Icc …) s = d` — the bridge the `derivWithin`-version segment-MVT needs.
- **`mono_left nhdsWithin_le_nhds` cannot infer the punctured set** — pass it explicitly
  (`nhdsWithin_le_nhds (s := Set.Ioi (0:ℝ))`) when the `have` has no expected type.
- **`ge_of_tendsto` vs `le_of_tendsto`** — for `g z ≤ lim` from `∀ᶠ ε, g z ≤ f ε` and
  `f → a`, the const-on-the-left direction is `ge_of_tendsto`, not `le_of_tendsto`.
- **`Real.continuous_sqrt` exists but there is no `Continuous.sqrt` composition lemma** —
  compose `Real.sqrt` manually via `Real.continuous_sqrt.comp`.

## In plain language

A quantum state is like a spinning compass needle that starts pointing North. "How fast
can it swing to point exactly South (an orthogonal, perfectly-distinguishable state)?"
Mandelstam and Tamm answered in 1945: no faster than its energy *spread* allows —
`τ ≥ π/(2ΔE)`. We'd already shown (last session) that the *rate* of swing is capped at
each instant. This session integrated that instantaneous cap into a total bound on the
whole swing. The one genuinely hard spot was the very start, when the needle is still
pointing North and the natural "angle" coordinate (`arccos`) has infinite sensitivity —
the formula divides by zero. We got past it by noticing the needle is momentarily *frozen*
there (its position is flat), and that flatness exactly cancels the blow-up: a careful
"back up to the last time it was pointing North, then apply the mean-value theorem just
past that instant" argument. The payoff is a complete, machine-checked proof that the
clock can't strike South too soon.

Analogy confidence: 80/100.

The compass/needle picture is faithful for the geometry (Fubini–Study angle, energy spread
= angular speed limit) and for *why* the start is singular (flat position ⇒ `arccos` blows
up but the slope stays finite). Where it strains: "energy spread" `ΔE` is a *standard
deviation* of energy, not a literal angular speed, and the bound is a one-sided lower bound
on time, not a literal "top speed" — the metaphor slightly over-promises a symmetric
speedometer.

## How this connects to the larger project

This is the validation-derivation campaign (pass 17) landing its biggest single node yet.
The `QuantumSpeedLimitTest` node previously validated only the dimensionless *constant*
`π/2` against bands, with a docstring asserting "derived from Heisenberg–Robertson" — but
no Lean derivation of the time-dependent inequality existed. Now the operator inequality
`τ·ΔE ≥ π/2` is a sorry-free theorem, and the node cross-references it
(`mandelstam_tamm_inequality_derived`). The honest scope: this is the energy-*variance*
bound; the energy-*mean* (Margolus–Levitin) axiom is a different inequality and stays
asserted. The arc that began at s692 ("MT-from-Robertson is genuinely multi-session")
through s696 (Ehrenfest), s697 (survival amplitude), s698 (projective speed + closing
reduction), s699 (rate inequality) closes here at s700 — six sessions of construction
resolving into a node that is now backed by derivation, not assertion.

## What should happen next

- **The MT chapter is closed; do not re-open it for polish.** The substrate
  (`survivalAmplitude`, `survivalProbability`, the rate inequality, the geodesic bound,
  the cos² bound, the QSL) is complete and axiom-clean.
- **The honest next validation-derivation target is the Casimir ζ-seed**
  `riemannZeta(-3) = +1/120` (the sign reconfirmed at s699: pass-9's `−1/120` was wrong;
  `riemannZeta_neg_nat_eq_bernoulli'` + `bernoulli'_four` give `+1/120`). One-session
  Mathlib wire, but it backs *no* node (the Casimir node validates a force ratio) — name
  it substrate, not a node win.
- **The Margolus–Levitin *mean-energy* bound is a genuinely separate build** if one wants
  to retire `margolus_levitin_action_lower_bound_axiom`: it needs the spectral
  `cos x + (2/π) sin x ≥ 1` argument, a J·s ↔ `ℏ=1` bridge, and a witness-carrying
  restructure of the under-constrained `OrthogonalizingEvolution`. Not a one-session piece.

## Sorry status changes

- **Open count: unchanged (no new sorrys).** Eight new sorry-free, axiom-clean theorems
  added; none introduced a `sorry`. The MT chapter closed without leaving a trace in the
  open pool — the assembly's single scaffolding `sorry` was discharged before landing.

## Session audit

- Full `lake build`: clean (8620 jobs, "All linting checks passed!"), then re-clean after
  the validation wiring.
- `#print axioms` on `orthogonalization_time_bound`, `survivalProbability_ge_cosSq`,
  `arccos_survivalProbability_le`, `sqrt_one_sub_survivalProbability_le`,
  `survivalAngle_right_slope_le_at_one`, `survivalAngle_hasDerivAt_lobe` →
  `[propext, Classical.choice, Quot.sound]` on all.
- Regression guards (`assert_no_sorry`) added for all eight new theorems.
- Honesty correction logged: the survival route proves the MT *variance* bound, **not**
  the Margolus–Levitin *mean-energy* axiom — no axiom retired; no node-tick claimed.

## Literature / reference

- L. Mandelstam, I. Tamm, *The uncertainty relation between energy and time in
  non-relativistic quantum mechanics*, J. Phys. (USSR) **9** (1945) 249.
- J. Anandan, Y. Aharonov, *Geometry of quantum evolution*, Phys. Rev. Lett. **65**
  (1990) 1697 — the Fubini–Study-angle / energy-spread reading the proof formalizes.
- N. Margolus, L. B. Levitin, *The maximum speed of dynamical evolution*, Physica D
  **120** (1998) 188 — the *mean-energy* sibling bound (the asserted axiom; not derived here).
- S. Lloyd, *Ultimate physical limits to computation*, Nature **406** (2000) 1047.
- Mathlib: `Mathlib/Analysis/Calculus/MeanValue.lean`
  (`image_le_of_liminf_slope_right_le_deriv_boundary`, the fencing theorem);
  `Mathlib/Analysis/Calculus/Deriv/Slope.lean` (`HasDerivWithinAt.liminf_right_slope_le`);
  `Mathlib/Analysis/SpecialFunctions/Trigonometric/{Inverse,InverseDeriv,Bounds}.lean`
  (`arccos`/`tan_arccos`/`le_tan`); `Mathlib/Topology/Order/Monotone.lean`
  (`IsClosed.csSup_mem`).
