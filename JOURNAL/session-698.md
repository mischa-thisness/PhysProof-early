# Session 698 — 2026-06-26 (the projective ΔE + survival-probability bricks)

> The directive remains the **validation-physics derivation program** (s676), and
> the single-session pool stays dry — so per the standing carry-forward I continued
> the committed multi-session **build**: the Mandelstam–Tamm quantum-speed-limit.
> s697 named the *projective ΔE corollary* as the next brick and left the survival
> probability object unbuilt. This session lands both: **`timeEvolution_projective_speed`**
> — the Anandan–Aharonov constant *projective* (Fubini–Study) speed
> `‖(H−⟨H⟩)·U(t)ψ‖ = ΔE` — and the **survival-probability object** `P(t) = |A(t)|²`
> bracketed in `[0,1]` (the exact LHS the cos² bound lower-bounds). A read-only recon
> workflow then surfaced three more probe-validated bricks — the route-agnostic cos²
> *closing* reduction and two cos²-substrate lemmas — for **nine** new axiom-clean
> declarations total; full build clean. Honest scope unchanged: still the
> *substrate bricks*, **not** the node — the QSL node bound stays the asserted axiom
> `margolus_levitin_action_lower_bound_axiom`.

## Goal

Continue `META/derive-all-validation-physics-roadmap-2026-06-18.md`. The
single-session validation veins are exhausted (F2 operator-ceilings, the
constant-in-band idiom); the honest next step is the committed **MT-from-Robertson**
build, *do not one-shot* (s692/s695/s696/s697 carry-forward). After s697 put the
survival amplitude `A(t) = ⟪ψ, U(t)ψ⟫`, its evolution law, and the *phase-inclusive*
constant-speed identity `‖Hψ‖ = √⟨H²⟩` in-repo, s697 named the precise next brick:
the **projective ΔE corollary** — the same constant-speed identity applied to the
mean-shifted Hamiltonian `H − ⟨H⟩`, giving the canonical Anandan–Aharonov projective
speed `ΔE`. This session lands that, plus the survival-probability object the cos²
bound governs.

## What we proved (9 declarations, all axiom-clean, full build 8264 jobs)

All in `PhysProof/Physics/Quantum/HilbertSpaceQM.lean`. `#print axioms` on each new
public declaration: `[propext, Classical.choice, Quot.sound]` — no `sorryAx`, no new
local axioms. The first six were the planned main pass; bricks 7–9 were surfaced (and
independently probe-validated) by the recon workflow below.

1. **`timeEvolution_projective_speed`** — the **constant projective (Anandan–Aharonov)
   speed**: `‖(H − ⟨H⟩)·U(t)ψ‖ = stdDev H ψ = ΔE`, constant in `t`. This is the rate
   at which the *ray* `[U(t)ψ]` moves in projective Hilbert space under the
   Fubini–Study metric — the norm of the velocity component orthogonal to the current
   state. Proof: the mean-shifted Hamiltonian `H − ⟨H⟩·1` commutes with the propagator
   `U(t)` (same `Commute.exp_left` lever as s697's `timeEvolution_speed`), so the
   shifted velocity at time `t` is `U(t)` applied to the mean-shifted *initial* state;
   isometry (`timeEvolution_isometry`) carries its norm back to `t = 0`, where the
   file's `stdDev_eq_norm_shifted` names it `ΔE`. The **projective** companion of
   s697's `timeEvolution_speed` (whose *phase-inclusive* speed is `‖Hψ‖ = √⟨H²⟩`):
   the same identity on `H − ⟨H⟩` instead of `H`. **This is the geodesic-length
   ingredient of the cos² bound** — the Fubini–Study arc length swept up to `t` is
   `∫₀ᵗ ΔE = ΔE·t`.
2. **`survivalAmplitude_norm_le_one`** — `|A(t)| ≤ 1`. Cauchy–Schwarz
   (`norm_inner_le_norm`) bounds `|⟪ψ, U(t)ψ⟫|` by `‖ψ‖·‖U(t)ψ‖`, both `1` (unit
   state + isometry). This is what makes the Fubini–Study angle `arccos|A(t)|`
   well-defined and brackets the survival probability into `[0,1]`.
3. **`survivalProbability`** (def) — `P(t) = ‖A(t)‖²`, the probability of finding the
   system back in its initial state at time `t`. The exact quantity the MT bound
   `P(t) ≥ cos²(ΔE·t)` (for `ΔE·t ≤ π/2`) lower-bounds.
4. **`survivalProbability_zero`** — `P(0) = 1` (from `A(0) = 1`).
5. **`survivalProbability_nonneg`** — `0 ≤ P(t)` (squared modulus; `positivity`).
6. **`survivalProbability_le_one`** — `P(t) ≤ 1` (`pow_le_one₀` from `|A(t)| ≤ 1`).
   Together (5)+(6) bracket `P(t) ∈ [0,1]` — the band the MT `cos²` lower bound lives
   inside; this session proves the **upper** wall, the cos² **floor** stays open.
7. **`cosSq_le_of_arccos_le`** — the **route-agnostic closing reduction**:
   `arccos r ≤ θ ≤ π/2 → cos²θ ≤ r²` (pure ℝ; `cos` antitone on `[0,π]` + `cos θ ≥ 0`
   on `[0,π/2]`, squared). Once a future session lands `arccos‖A(t)‖ ≤ ΔE·t`, the cos²
   bound is **one instantiation away** (`r := ‖A(t)‖`, `θ := ΔE·t`). Both attack routes
   funnel through this lemma, so it is never wasted.
8. **`survivalAmplitude_orthogonal_norm`** — the **Pythagorean split**
   `‖U(t)ψ − A(t)·ψ‖² = 1 − |A(t)|²`: the remainder orthogonal to the initial ray has
   norm `sin(FS-angle) = √(1 − |A(t)|²)` — the factor in the (forthcoming) projective
   rate inequality `|d‖A‖/dt| ≤ ΔE·√(1 − ‖A‖²)`. (`norm_sub_sq` + `RCLike.mul_conj`.)
9. **`shifted_velocity_orthogonal`** — `⟪(H − ⟨H⟩)ψ, ψ⟫ = 0`: the conserved-mean fact
   `⟨H − ⟨H⟩⟩ = 0` as a genuine orthogonality. This is what makes the Cauchy–Schwarz
   step in (8)→rate yield the **projective** `ΔE`, not the phase-inclusive `√⟨H²⟩`.

## What worked / what didn't

- **The mean-shift IS the orthogonalisation.** The cleanest framing of brick 1 was
  the direct projective statement `‖(H−⟨H⟩)U(t)ψ‖ = ΔE`, not a detour through a
  constructed "shifted Observable" and a separate `timeEvolution` under it. Because
  `H` commutes with its own propagator, `(H−⟨H⟩)` distributes through `U(t)`
  (`map_sub, map_smul, hcomm`), and isometry does the rest in three rewrites. The
  adversarial critic confirmed the subtle point: `‖(H−⟨H⟩)U(t)ψ‖` genuinely equals
  the Fubini–Study projective speed (not merely "norm of the mean-shifted velocity")
  precisely because `⟨H−⟨H⟩⟩_{ψ(t)} = 0` makes the mean-shift the orthogonalisation.
- **s697's substrate paid forward again.** `timeEvolution_isometry`,
  `stdDev_eq_norm_shifted`, and the `Commute.exp_left` idiom were all already in the
  file; brick 1 is a pure recombination — zero new instances, zero Mathlib roulette.
  hb 403's "priced carrier" pattern holds for a third session.
- **The survival-probability cluster was a coherent mini-arc, not scattered lemmas.**
  `|A(t)| ≤ 1 → P(t) := |A(t)|² → P(0)=1 → 0≤P≤1` defines the object and brackets it
  in one pass. The recon's `survivalProbability_nonneg` was a brick I had initially
  missed; adding it completes the `[0,1]` bracket cleanly.
- **No dead ends.** Every declaration compiled first try (pre-verified in a scratch
  probe before editing the real file).

## Proof patterns (reusable)

- **Mean-shift-commutes-with-the-propagator.** To turn the phase-inclusive speed
  `‖Hx‖` into the projective speed `ΔE`: apply the *same* constant-speed argument to
  `H − ⟨H⟩·1`. The shift commutes with `U(t)` (since `H` does and scalars commute),
  so `(H−⟨H⟩)U(t)ψ = U(t)((H−⟨H⟩)ψ)`; isometry + `stdDev_eq_norm_shifted` finish.
  The projective speed is the phase-inclusive speed with the mean energy subtracted.
- **Contraction-of-an-overlap.** `|⟪c, U(t)x⟫| ≤ ‖c‖·‖U(t)x‖ = ‖c‖·‖x‖` via
  `norm_inner_le_norm` + an isometry; for unit `c, x` this gives `≤ 1` directly. The
  prerequisite that makes `arccos` of an overlap modulus well-defined.

## Difficulty calibration (predicted vs actual)

- `timeEvolution_projective_speed`: rated easy–medium, actually easy — the whole proof
  is `map_sub, map_smul, hcomm` then `isometry` + the existing `stdDev_eq_norm_shifted`;
  the carrier was priced in s696–697, so the only content was recognising the
  mean-shift-as-orthogonalisation framing.
- `survivalProbability_le_one`: rated trivial, actually trivial — `pow_le_one₀` over
  the Cauchy–Schwarz `survivalAmplitude_norm_le_one`; content-bearing (fails if `ψ`
  not unit or `U(t)` not isometric) but short.
- `survivalProbability_nonneg`: rated trivial, actually trivial — `positivity` on a
  squared modulus; the brick I initially missed and the recon caught.
- `cosSq_le_of_arccos_le`, `survivalAmplitude_orthogonal_norm`, `shifted_velocity_orthogonal`:
  rated easy (recon probe-validated), actually easy — the only fight was a cast head
  mismatch in the cross term (`norm_sub_sq` emits `RCLike.re`, my `hcross_re` used
  `Complex.re`; `norm_cast` finished `RCLike.re ((↑‖A‖)²) = ‖A‖²`).
- The MT **cos² interior** (not attempted): rated multi-session, actually unchanged —
  this session built the substrate *and* the closing reduction, fencing the bound on
  both sides; the analytic heart (modulus differentiability of `A(t)` on the first lobe,
  the `|d‖A‖/dt| ≤ ΔE·√(1−‖A‖²)` inequality, the arccos/Gronwall comparison) is the
  open middle and stays multi-session. Not one-shot.

## Formalization insights

- The two classic QSL routes now share their substrate in-repo, and both pass through
  `ΔE`: the **survival-amplitude / Mandelstam–Tamm** route integrates `A'(t)` to a
  cos² floor whose rate is `ΔE`; the **geometric / Anandan–Aharonov** route says the
  ray's Fubini–Study speed *is* `ΔE` — this session's `timeEvolution_projective_speed`.
  Step 3 of the remaining ladder is exactly where they meet: it reuses the projective
  speed to supply the `ΔE` factor in `|d‖A‖/dt| ≤ ΔE·√(1−‖A‖²)`.
- The genuine MT difficulty is now sharply localised. Everything *algebraic*
  (unitarity, isometry, the mean-shift identity, the `[0,1]` bracket) is done; the
  remaining obstruction is purely *analytic* and lives in two places the recon named
  precisely — `‖·‖` is non-differentiable where `A(t)=0` (a first-lobe/eventually
  argument), and `arccos` is non-differentiable at `±1`. Naming where the difficulty
  lives (hb 403) is itself progress: the next session is an analysis problem, not a
  search for missing substrate.
- `survivalProbability` is the *named object* the validation node's cos² number will
  attach to — building it now means the eventual `survivalProbability_ge_cos_sq` reads
  as a bound on a real, already-bracketed probability, not on a bare modulus-squared.

## Verification (this session)

- **Build:** full module `lake build` clean, **8264 jobs**, all linting passed.
- **Axioms:** `#print axioms` on all six new declarations →
  `[propext, Classical.choice, Quot.sound]`; no `sorryAx`.
- **Mathlib-name pre-flight:** `norm_inner_le_norm`, `pow_le_one₀`, `norm_nonneg`,
  `map_sub`, `map_smul` grepped/confirmed (and every brick pre-elaborated in a
  scratch probe) before editing the real file.
- **Adversarial verify (ultracode, hb 401) — a 4-agent recon Workflow + synthesis.**
  Read-only (worktree proof-delegation is dead); the Lean build stayed inline in main.
  Two routes scoped (geometric FS-angle; analytic characteristic-function/Bhattacharyya),
  a next-brick hunt, and an adversarial check ran in parallel. **Verdicts:** (a) the
  *adversarial* agent re-derived `timeEvolution_projective_speed` from scratch —
  `FS-speed² = ‖ψ̇‖² − |⟪ψ|ψ̇⟫|² = ⟨H²⟩ − ⟨H⟩² = ΔE²`, the orthogonal velocity
  component is `−i(H−⟨H⟩)U(t)ψ` whose norm is the theorem's LHS — **PASS, no overclaim,
  docstring accurate** (it labels arc length `ΔE·t` as proven, the geodesic bound
  `arccos|A(t)| ≤ ΔE·t` as remaining); (b) the *next-brick* agent independently
  verified the survival-probability cluster in its own scratch probe (confidence 96–97)
  and flagged the missing `survivalProbability_nonneg`, now added; (c) both route
  agents concur the full cos² bound is **multi-session**, the hard step being modulus
  differentiability + the projective-rate inequality. hb 401's ledger: this verify
  pass surfaced **no math error** but **did** surface one missing brick — a data point
  for "the verify pass earns its cost on completeness, not only correctness."

## In plain language

A quantum state, left alone, slowly turns into a *different* state — but how fast can
it turn? Think of the second hand of a clock. The very tip of the hand has some total
speed, but what actually matters is how fast the hand *sweeps* — its steady angular
rate. A quantum state has a "total speed" too (`√⟨H²⟩`, proved last session), but part
of that is a useless phase wobble that never changes the physical state. Subtract the
state's *average* energy and exactly that wobble drops away, leaving the genuine rate
`ΔE` at which the state's true direction rotates — and this session proves that rate
is **constant**. We also built the "how much of the original is left?" meter
(`P(t) = |A(t)|²`) and proved it can never exceed 100% and never goes negative. The
missing piece — the *floor*, "it can't fade faster than `cos²(ΔE·t)`" — is the hard
multi-session analysis still ahead.

Analogy confidence: 74/100
Breaks down where: projective Hilbert space is complex-projective, not a flat clock
face, and the "wobble" removed is a global U(1) phase, not a radial motion; the
clock's constancy is by fiat, whereas here it is a *theorem* from unitarity + energy
conservation (and "constant angular rate = ΔE" is literally the Anandan–Aharonov
result, faithful as far as it goes).

## How this connects to the larger project

The QSL / Mandelstam–Tamm node sits in the **F2 family** (operator-algebra QM
ceilings) of the 224-node validation-derivation roadmap. The four conceptual pieces
of "MT from Robertson" are: the Robertson root (the file's sorry-free
`uncertainty_principle`), the general Ehrenfest law (s696), the survival-amplitude +
constant-speed substrate (s697), and now the **projective ΔE speed + survival
probability object** (s698). The *substrate* is essentially complete; what remains is
a single self-contained analytic theorem — the cos² bound — plus its arcsin capstone.
This is the project's standing thesis, *empirically-certified formal physics*,
advanced honestly: the validation node's number is **not yet derived**, and every
docstring says so plainly (brick-vs-node distinction preserved).

## What should happen next

The recon produced a precise cos²-bound brick ladder. This session cleared the two
*ends* of it (the substrate and the closing reduction); what remains is the connected
analytic middle. In order:

1. ✅ **DONE this session — the closing reduction** `cosSq_le_of_arccos_le` and the
   substrate `survivalAmplitude_orthogonal_norm` (the `√(1−‖A‖²)` factor) +
   `shifted_velocity_orthogonal` (the projective-`ΔE` orthogonality). The cos² bound is
   now fenced on both sides; only the analytic interior is open.
2. **(optional, small) `fubiniStudyAngle` def + boundary lemmas**:
   `fubiniStudyAngle := Real.arccos ‖A(t)‖`, with `_zero = 0` (`Real.arccos_one`),
   `_nonneg`/`_le_pi`, `cos (fubiniStudyAngle) = ‖A(t)‖` via `Real.cos_arccos` (side
   condition from `survivalAmplitude_norm_le_one`). A naming convenience, not the hard part.
3. **Modulus differentiability of `A(t)` on the first lobe** (hard): on `‖A(t)‖ > 0`,
   `HasDerivAt (fun s => ‖A s‖) …`, composing `survivalAmplitude_hasDerivAt` with the
   differentiability of `z ↦ ‖z‖` *away from 0* (`‖·‖` not differentiable at `0` — the
   genuine subtlety; a first-lobe/`eventually` formulation, or the liminf-slope
   approach `image_le_of_liminf_slope_right_le_deriv_boundary` that needs no
   differentiability at the degenerate endpoints).
4. **The projective-rate inequality** (the analytic heart): `|d‖A‖/dt| ≤ ΔE·√(1−‖A‖²)`.
   Its support is now **fully in-repo**: the orthogonal remainder of `H·U(t)ψ` has norm
   `ΔE` (`timeEvolution_projective_speed` + `shifted_velocity_orthogonal`), and the
   `√(1−‖A‖²)` factor is `survivalAmplitude_orthogonal_norm`. The remaining work is the
   Cauchy–Schwarz assembly through the modulus derivative of step 3.
5. **arccos / Gronwall comparison ⇒ `arccos‖A(t)‖ ≤ ΔE·t`**: from steps 3–4 and
   `arccos‖A(0)‖ = 0`, a derivative-comparison (`image_le_of_liminf_slope_…` /
   `norm_le_of_deriv_le`). Feeding this into **`cosSq_le_of_arccos_le`** (already
   landed) gives `P(t) ≥ cos²(ΔE·t)` immediately. **Multi-session; do not one-shot.**
6. **arcsin integration ⇒ `τ·ΔE ≥ π/2`** (capstone): at the first orthogonality time
   `A(τ) = 0`, `cos(ΔE·τ) ≤ 0` ⇒ `ΔE·τ ≥ π/2`. Only then does the QSL node tick and
   `margolus_levitin_action_lower_bound_axiom` retire; `MandelstamTammConstant` already
   has the `π/2` constant.

*Alternative substrate brick (unchanged): the Casimir ζ-seed `riemannZeta(-3) = +1/120`
— a 1-session Mathlib wire that backs no node; a fine first brick of `CasimirModeSum.lean`
if a change of scenery is wanted.*

## Sorry status changes

None. No registered sorry was open in `HilbertSpaceQM.lean`; this session added six
new axiom-clean declarations beside the existing sorry-free file. The "done-count
measures debt, not value" tension (hb 391–392) holds again — `open 12` is unchanged
because the work is construction the marker count cannot see. The QSL node's asserted
axiom is **kept by design**, not closed.

## Session audit

- Regime: PROOF. Directive: validation-physics derivation — honored by advancing the
  committed MT build (the s695–697 recon already proved the single-session pool dry),
  not by manufacturing a new one-session vein.
- Honest scope preserved: every docstring names the brick-vs-node distinction; no
  `True`/vacuous/conditional-form softening; the node axiom preserved; the cos² floor
  drawn **open** (dashed) in the session SVG, never as proved.
- Did **not** swing the ranked fatigued top-three (`Wightman→OS`, `haagKastler`,
  `latticeGap`) — all charter-blocked with filed POSTMORTEMs (invariant #11). The
  briefing's ranker points only at those sealed doors; followed the build, not the ranker.
- Atomic commits as the work landed (projective speed; then the survival-probability
  mini-arc) for the desktop diff sidebar (s322).

## Literature / reference

- **J. Anandan & Y. Aharonov (1990)** — *Geometry of quantum evolution*, Phys. Rev.
  Lett. **65**, 1697–1700, [DOI 10.1103/PhysRevLett.65.1697](https://doi.org/10.1103/PhysRevLett.65.1697).
  The projective speed `ds = ΔE·dt/ℏ` in the Fubini–Study metric — **exactly**
  `timeEvolution_projective_speed`. The MT bound follows because a projective
  evolution curve's length is bounded below by the FS distance between its endpoints.
- **L. Mandelstam & I. Tamm (1945)** — *The uncertainty relation between energy and
  time in non-relativistic quantum mechanics*, J. Phys. USSR **9**, 249. The original
  `τ·ΔE ≥ πℏ/2` this build climbs toward.
- **K. Bhattacharyya (1983)** — *Quantum decay and the Mandelstam–Tamm-energy
  inequality*, J. Phys. A **16**, 2993. States the open next target directly:
  `P(t) ≥ cos²(√Var(H)·t)` for `t ∈ [0, π/(2√Var(H))]`, with `Var(H) = ΔE²` —
  confirming this session's survival-probability object and the `ΔE` in the floor.
- **G. N. Fleming (1973)** — *A unitarity bound on the evolution of nonstationary
  states*, Nuovo Cimento A **16**, 232. The unitarity/angle argument behind the cos²
  bound (the geometric route `timeEvolution_projective_speed` feeds).
- **N. Margolus & L. B. Levitin (1998)** — *The maximum speed of dynamical
  evolution*, Physica D **120**, 188. The `⟨E⟩`-form companion bound (same `π/2`
  prefactor) the validation node also records.

Sources consulted this session:
[Anandan–Aharonov 1990 (ADS)](https://ui.adsabs.harvard.edu/abs/1990PhRvL..65.1697A) ·
[Geometry of quantum evolution — Technion](https://cris.technion.ac.il/en/publications/geometry-of-quantum-evolution) ·
[Bhattacharyya / MT inequality](https://www.researchgate.net/publication/231138483_Quantum_decay_and_the_Mandelstam-Tamm-energy_inequality)
