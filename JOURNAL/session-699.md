# Session 699 — 2026-06-26 (the Mandelstam–Tamm rate inequality — the analytic heart)

> Heartbeat 405 set a hypothesis with teeth: *the MT substrate is complete; the next
> session should land an **analytic** step (the rate inequality), and if it closes only
> algebraic substrate again, "substrate complete" was wrong.* This session held to that
> falsifier and **landed the analytic heart**: the survival probability is
> differentiable (`survivalProbability_hasDerivAt`) and obeys the Mandelstam–Tamm
> **rate inequality** `|d/dt P(t)| ≤ 2·ΔE·√(P(t)·(1 − P(t)))`
> (`survivalProbability_deriv_abs_le`). Two axiom-clean theorems; full build clean.
> The hypothesis is confirmed — the analytic wall was tractable, and the s698 orthogonal
> substrate was exactly the right shape to climb it. Honest scope unchanged: still not
> the node — the QSL bound stays the asserted axiom; what remains is the arccos/Gronwall
> integration, the genuinely multi-session piece.

## Goal

Per heartbeat 405's explicit hypothesis/falsifier and the s699 briefing narrative
("make the analytic step the measure of success, not a brick beside it"): land genuine
progress on the **analytic interior** of the Mandelstam–Tamm `cos²` survival bound, not
another algebraic substrate brick. After s698 fenced the bound on both ends (the
projective `ΔE` speed + orthogonal substrate, and the route-agnostic closing reduction
`cosSq_le_of_arccos_le`), the open middle was a single connected analytic problem. The
target: the differential inequality `|d/dt P(t)| ≤ 2·ΔE·√(P(1−P))` — the rate the whole
quantum-speed-limit integrates.

## What we proved (2 theorems, axiom-clean, full build clean)

Both in `PhysProof/Physics/Quantum/HilbertSpaceQM.lean`; `#print axioms` on each →
`[propext, Classical.choice, Quot.sound]`, no `sorryAx`.

1. **`survivalProbability_hasDerivAt`** — the survival probability is differentiable:
   `d/dt P(t) = 2·⟪A(t), A'(t)⟫_ℝ` (the real inner product of the survival amplitude
   with its derivative). One line from Mathlib's `HasDerivAt.norm_sq` applied to
   s697's `survivalAmplitude_hasDerivAt`, since `P = ‖A·‖²`. The first *analytic*
   (vs algebraic) brick of the MT interior — the rate of change is now a differentiable
   quantity with an explicit derivative.
2. **`survivalProbability_deriv_abs_le`** — the **Mandelstam–Tamm rate inequality**:
   `|2·⟪A(t), A'(t)⟫_ℝ| ≤ 2·ΔE·√(P(t)·(1 − P(t)))`. The differential inequality the QSL
   integrates: the survival probability changes no faster than the energy spread allows,
   maximally near `P = ½` and momentarily frozen at the extremes `P ∈ {0,1}`.

## What worked / what didn't

- **The phase drops from the *real* inner product — that is the whole trick.** Writing
  `A'(t) = -i⟪ψ, H U(t)ψ⟫` and splitting `H = (H−⟨H⟩) + ⟨H⟩`, the mean-energy term
  contributes `-i⟨H⟩|A(t)|²`, which is *purely imaginary*. The derivative of `P` is the
  *real* inner product `⟪A, A'⟫_ℝ = Re(A'·conj A)`, so that phase term vanishes by
  `Complex.re` — leaving only the mean-shifted fluctuation. This is why the bound carries
  the projective `ΔE`, not the phase-inclusive `√⟨H²⟩`: the phase literally has no real
  part to contribute.
- **s698's orthogonal substrate was exactly the right shape.** The mean-shifted
  fluctuation `⟪ψ,(H−⟨H⟩)U(t)ψ⟫ = ⟪(H−⟨H⟩)ψ, U(t)ψ⟫` collapsed onto the orthogonal
  remainder because `(H−⟨H⟩)ψ ⟂ ψ` (`shifted_velocity_orthogonal`, s698), and
  Cauchy–Schwarz against it gave `‖(H−⟨H⟩)ψ‖·‖U(t)ψ − A·ψ‖ = ΔE·√(1−P)` —
  `stdDev_eq_norm_shifted` times `survivalAmplitude_orthogonal_norm` (s698), no new
  geometry needed. The hb405 prediction that "the support is fully in-repo" held exactly.
- **`HasDerivAt.norm_sq` is the right tool, and it sees `ℂ` as a real inner space.**
  `(survivalAmplitude_hasDerivAt …).norm_sq` gives `HasDerivAt (‖A·‖²) (2·⟪A x, A'⟫_ℝ)`
  with the *real* inner product on `ℂ` — exactly the form whose phase-term vanishes.
- **No dead ends in the math; one cast-friction round.** The recon-via-build pattern
  (a scratch probe iterated against the real build) found every fix in one pass; the only
  fight was the `RCLike.re` vs `Complex.re` head mismatch (below).

## Proof patterns (reusable)

- **The phase-part-vanishes-in-the-real-inner pattern.** For `d/dt ‖f(t)‖²` where `f`
  evolves under a self-adjoint generator, split the generator into mean + fluctuation;
  the mean part is a pure phase and contributes `0` to `Re(f'·conj f)`. The rate is
  governed by the *fluctuation* (the variance/`ΔE`), never the mean. The orthogonality
  of the mean-shifted velocity to the state is what makes this rigorous.
- **`HasDerivAt.norm_sq` for survival/fidelity probabilities.** `‖A·‖²` differentiates
  to `2·⟪A x, A'⟫_ℝ` directly; compose with the amplitude's `HasDerivAt`. Avoids the
  modulus `‖·‖` (non-differentiable at `0`) entirely — work with the *square*, which is
  smooth everywhere, and defer the `‖·‖`/`arccos` non-differentiability to the later
  angle step.
- **`RCLike.re = Complex.re` needs an explicit `rfl`.** `real_inner_eq_re_inner ℂ`
  produces `RCLike.re`, but downstream lemmas are stated in `Complex.re` (`z.re`). They
  are defeq, but `rw` will not bridge them — end the bridge `have` with `; rfl`
  (`rw [real_inner_eq_re_inner ℂ, RCLike.inner_apply]; rfl`). `RCLike.inner_apply` gives
  `⟪x,y⟫ = y · conj x`; `abs_re_le_norm`/`Complex.abs_re_le_norm` gives `|z.re| ≤ ‖z‖`.

## Difficulty calibration (predicted vs actual)

- `survivalProbability_hasDerivAt`: rated easy, actually easy — `HasDerivAt.norm_sq`
  is a one-liner once you know `P = ‖A·‖²` and the lemma sees `ℂ` as a real inner space.
- `survivalProbability_deriv_abs_le`: rated HARD/multi-session, actually **HARD but
  one-session** — the recalibration is the story. s698 priced the cos² interior as
  "genuinely multi-session," and the *full* `cos²` bound still is; but the *rate
  inequality* alone landed in one session because s698's three orthogonal substrate
  bricks were precisely its support. The estimate wasn't wrong about the interior; it
  under-resolved that the interior splits into a tractable rate inequality + a hard
  Gronwall step, and this session took the tractable half.
- The arccos/Gronwall integration (not attempted): rated multi-session, actually
  unchanged — the genuine non-differentiability (`‖·‖`/`arccos` at `P ∈ {0,1}`) lives
  entirely there; the rate inequality deliberately works with the *smooth* `P`, leaving
  that wall for next session.

## Formalization insights

- **Heartbeat 405's hypothesis is confirmed; its falsifier did not trigger.** hb405
  claimed the MT substrate was complete and the next move was a single analytic step,
  with the falsifier "if you again close only algebraic substrate, that was wrong." This
  session closed the *analytic* rate inequality — a differentiation + a genuine
  differential inequality — not algebraic recombination. The reflex hb405 feared (reach
  for one more easy brick) was resisted; no `fubiniStudyAngle` stepping-stone was padded
  in. The process experiment resolves in favor of "substrate complete, climb the wall."
- **The MT interior is now one lemma from its capstone, and that lemma is sharply
  named.** Everything up to `|d/dt P| ≤ 2ΔE√(P(1−P))` is done. The remaining step is a
  Gronwall/derivative-comparison through the substitution `P = cos²θ` — equivalently
  `arccos√P(t) ≤ ΔE·t` — and `cosSq_le_of_arccos_le` (s698) already converts that into
  the `cos²` survival bound. The one genuine obstruction is that `arccos`/`√·` are not
  differentiable at `P = 1` (i.e. `t = 0`); Mathlib's
  `image_le_of_liminf_slope_right_le_deriv_boundary` needs no differentiability at the
  degenerate endpoint, so the path is known, just multi-session.
- **The square is the smooth object; the modulus is not.** Working with `P = ‖A‖²`
  (everywhere differentiable) rather than `‖A‖` (non-differentiable at `0`) is what made
  the rate inequality a one-session result. The non-smoothness is real but it is
  *isolated* to the angle step, not spread across the derivative computation.

## Verification (this session)

- **Build:** full `lake build` clean; the module builds at 8264 jobs with both new
  theorems + `assert_no_sorry` guards.
- **Axioms:** `#print axioms` on both → `[propext, Classical.choice, Quot.sound]`.
- **Mathlib-name pre-flight:** `HasDerivAt.norm_sq`, `real_inner_eq_re_inner`,
  `RCLike.inner_apply`, `abs_re_le_norm`, `norm_inner_le_norm`, `RCLike.norm_conj`,
  `Complex.mul_conj`, `Real.sqrt_mul`, `mul_le_mul` all grepped/confirmed and the whole
  proof pre-elaborated in a scratch probe before editing the real file (the private
  `stdDev_eq_norm_shifted` is in-file only, so the final assembly was validated in-file).
- **Honest scope:** the rate inequality is *not* the node — the QSL bound remains the
  asserted axiom `margolus_levitin_action_lower_bound_axiom`; the docstrings name the
  brick-vs-node distinction and the remaining Gronwall step explicitly.

## In plain language

A spinning figure skater can only change how fast they spin so quickly — it's set by
how their mass is spread out. The same rigidity governs a quantum state. Here `P(t)` is
"how much of the original state is still there," and `ΔE` is the spread in the system's
energy. This session proved the speed limit on forgetting: `P` can never change faster
than `2·ΔE·√(P(1−P))`. The `√(P(1−P))` part is largest exactly when `P = ½` — the state
is half-gone and morphing fastest — and drops to zero at the extremes, where the state
is (momentarily) frozen because it's either fully itself or fully transformed. A wide
energy spread lets the state race; a sharp, definite energy keeps it nearly still. That
single rate limit is the engine of the universal quantum speed limit this build is
climbing toward.

Analogy confidence: 76/100
Breaks down where: the skater's angular speed is a rate of *rotation*, while `P` is a
*probability* (a squared overlap), so "can't change spin-rate fast" is an analogy for
"can't change overlap fast," not a literal identity; and the skater image suggests
conservation of angular momentum as the cause, whereas here the real cause is
Cauchy–Schwarz + the energy variance. The `√(P(1−P))` shape (fastest at the half-way
point) is faithful and is the genuinely informative part of the metaphor.

## How this connects to the larger project

The QSL / Mandelstam–Tamm node sits in the **F2 family** of the 224-node
validation-derivation roadmap. The conceptual pieces of "MT from Robertson": the
Robertson root (`uncertainty_principle`), the general Ehrenfest law (s696), the survival
amplitude + constant speed (s697), the projective `ΔE` + survival-probability object +
cos² closing reduction (s698), and now the **rate inequality** (s699). What remains is a
*single* analytic lemma — the Gronwall integration of this rate to `arccos√P ≤ ΔE·t` —
after which `cosSq_le_of_arccos_le` and an arcsin step give the node its `τ·ΔE ≥ π/2`
capstone. This is the project's standing thesis, *empirically-certified formal physics*,
advanced to the point where the validation node is one lemma from a derived (not
asserted) bound — and every docstring still says, plainly, that it is not there yet.

## What should happen next

1. **The Gronwall/arccos integration** (the genuine multi-session piece): from
   `survivalProbability_hasDerivAt` + `survivalProbability_deriv_abs_le`, integrate to
   `arccos √P(t) ≤ ΔE·t` (equivalently `arccos‖A(t)‖ ≤ ΔE·t`). The obstruction is the
   non-differentiability of `arccos`/`√·` at `P = 1` (`t = 0`); the honest route is
   `image_le_of_liminf_slope_right_le_deriv_boundary` (no differentiability needed at the
   degenerate endpoint) or a first-lobe/`eventually` argument. **Multi-session; do not
   one-shot.**
2. **Then the cos² bound + capstone**: feed step 1 into the already-landed
   `cosSq_le_of_arccos_le` to get `P(t) ≥ cos²(ΔE·t)` on the first lobe, then the
   `Real.arcsin_one = π/2` step to `τ·ΔE ≥ π/2`. Only then does the QSL node tick and
   `margolus_levitin_action_lower_bound_axiom` retire; `MandelstamTammConstant` already
   has the `π/2` constant.
3. **Alternative substrate brick (unchanged):** the Casimir ζ-seed
   `riemannZeta(-3) = +1/120` — a 1-session Mathlib wire that backs no node; a fine first
   brick of `CasimirModeSum.lean` if a change of scenery is wanted.

## Sorry status changes

None. Two new axiom-clean theorems added beside the sorry-free file; `open 12` unchanged
(the "done-count measures debt, not value" tension, hb 391–392, holds again — this is
construction the marker cannot see). The QSL node's asserted axiom is **kept by design**.

## Session audit

- Regime: PROOF. Directive: validation-physics derivation — honored by landing the
  committed MT build's **analytic** step, the precise target hb405's hypothesis named.
- Held to the falsifier: did **not** pad the session with an easy algebraic brick (no
  `fubiniStudyAngle` stepping-stone); the deliverable is the genuine rate inequality.
- Did **not** swing the ranked fatigued top-three (`Wightman→OS`, `haagKastler`,
  `latticeGap`) — all charter-blocked with filed POSTMORTEMs (invariant #11). The ranker
  points only at those sealed doors; followed the build.

## Literature / reference

- **K. Bhattacharyya (1983)** — *Quantum decay and the Mandelstam–Tamm-energy
  inequality*, J. Phys. A **16**, 2993. The rate inequality proved this session is
  exactly Bhattacharyya's `|dP/dt| ≤ 2√(Var H)·√(P(1−P))` with `Var H = ΔE²`; integrating
  it is his route to `P(t) ≥ cos²(ΔE·t)`.
- **L. Mandelstam & I. Tamm (1945)** — *The uncertainty relation between energy and
  time*, J. Phys. USSR **9**, 249. The original `τ·ΔE ≥ πℏ/2` this build climbs toward.
- **J. Anandan & Y. Aharonov (1990)** — *Geometry of quantum evolution*, Phys. Rev.
  Lett. **65**, 1697–1700, [DOI 10.1103/PhysRevLett.65.1697](https://doi.org/10.1103/PhysRevLett.65.1697).
  The projective `ΔE` speed (s698) underlying the orthogonal-component bound this rate
  inequality rests on.
- **G. N. Fleming (1973)** — *A unitarity bound on the evolution of nonstationary
  states*, Nuovo Cimento A **16**, 232. The geometric angle argument the Gronwall step
  (next session) completes.

Sources consulted this session:
[Bhattacharyya / MT inequality](https://www.researchgate.net/publication/231138483_Quantum_decay_and_the_Mandelstam-Tamm-energy_inequality) ·
[Anandan–Aharonov 1990 (ADS)](https://ui.adsabs.harvard.edu/abs/1990PhRvL..65.1697A)
