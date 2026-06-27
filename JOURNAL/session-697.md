# Session 697 — 2026-06-26 (the survival-amplitude bricks)

> The directive was again **"derive experimental validation"** — advance the
> validation-derivation program. The single-session pool stays dry (passes 1–12),
> so per the standing carry-forward I continued the committed multi-session **build**:
> the Mandelstam–Tamm quantum-speed-limit. s696 landed the general Ehrenfest half;
> this session lands the **survival amplitude** `A(t) = ⟪ψ, U(t)ψ⟫` — the object the
> MT proof differentiates — its evolution law `A'(t) = -i⟪ψ, H U(t)ψ⟫`, the initial
> slope `A'(0) = -i⟨H⟩`, and the **Anandan–Aharonov constant-speed identity**
> `‖d/dt(U(t)ψ)‖ = ‖Hψ‖`. Six new axiom-clean theorems; full build 8620 jobs.
> Honest scope: still the bricks, **not** the node — the QSL node bound stays the
> asserted axiom `margolus_levitin_action_lower_bound_axiom`.

## Goal

Continue the validation-physics-derivation program
(`META/derive-all-validation-physics-roadmap-2026-06-18.md`). Passes 5–11 exhausted
the F2 operator-ceiling vein; pass 12 (s695) exhausted the constant-in-band idiom;
the single-session pool is genuinely dry. The s692/s695/s696 carry-forward was
explicit and repeated: *the honest next step is one of the multi-session **builds**
— do not one-shot.* The committed build is **MT-from-Robertson** (the QSL node,
`QuantumSpeedLimitTest`). After s696's general Ehrenfest brick, the re-priced
remaining work is exactly two pieces (named in `MandelstamTammConstant`'s own
docstring): (i) the **survival-probability cos-lower-bound** `|A(t)|² ≥ cos²(ΔE·t)`
and (ii) the **arcsin integration** to `τ·ΔE ≥ π/2`. This session builds the
substrate both pieces rest on: the survival amplitude itself and the
constant-speed identity.

## What we proved (6 theorems, all axiom-clean, full build 8620 jobs)

All in `PhysProof/Physics/Quantum/HilbertSpaceQM.lean`. `#print axioms` on each new
public theorem: `[propext, Classical.choice, Quot.sound]` — no `sorryAx`.

1. **`survivalAmplitude`** (def) — `A(t) = ⟪ψ, U(t)ψ⟫`, the overlap of the
   time-evolved state with the initial state. Its modulus-squared is the survival
   probability the MT bound governs.
2. **`survivalAmplitude_zero`** — `A(0) = 1` (from `U(0) = exp 0 = 1` and `‖ψ‖ = 1`).
3. **`survivalAmplitude_hasDerivAt`** — the *evolution law*
   `d/dt ⟪ψ, U(t)ψ⟫ = -i⟪ψ, H U(t)ψ⟫`. The fixed state `ψ` sits frozen in the
   conjugate-linear first slot, so only the second factor differentiates — this is
   `ehrenfest_general` with one leg held still. **This is the derivative the MT bound
   integrates.**
4. **`survivalAmplitude_hasDerivAt_zero`** — the *initial slope* `A'(0) = -i⟨H⟩`,
   from (3) at `t = 0` plus the reality of `⟪ψ, Hψ⟫`.
5. **`timeEvolution_inner_map`** / **`timeEvolution_isometry`** — `U(t)` preserves
   inner products (`⟪U x, U y⟫ = ⟪x, y⟫`) and norms (`‖U x‖ = ‖x‖`); genuine
   unitary/isometry on arbitrary vectors, from `timeEvolution_unitary`.
6. **`timeEvolution_speed`** — the **constant-evolution-speed identity**
   `‖(-i)·H·U(t)x‖ = ‖Hx‖` for arbitrary `x`. The left side is literally the
   velocity vector `d/dt(U(t)x)` from s696's `timeEvolution_hasDerivAt_apply`, so the
   evolved state traverses Hilbert space at a constant rate `‖Hx‖ = √⟨H²⟩`. The
   *canonical* Anandan–Aharonov **projective** speed `ΔE = ‖(H−⟨H⟩)x‖` (= `stdDev`,
   via the file's `stdDev_eq_norm_shifted`) is the same identity on the mean-shifted
   `H−⟨H⟩` — building that `ΔE` corollary is the next brick. This is the second
   classic route to the QSL (geometric), alongside the survival-amplitude route.
   *(Generalised to arbitrary `x : H` and renamed from "Anandan–Aharonov" after the
   verify pass: 3/3 critics flagged that the un-shifted `‖Hx‖` is √⟨H²⟩, not the
   projective ΔE — the name now reserves "Anandan–Aharonov" for the post-shift form.)*

## What worked / what didn't

- **The s696 instance audit paid forward.** The `IsScalarTower ℝ ℂ H` /
  `IsScalarTower ℝ ℂ (H →L[ℂ] H)` instances and the `hasDerivAt_clm_comp` helper
  hand-supplied in s696 were exactly what `survivalAmplitude_hasDerivAt` needed.
  This session's derivative bricks compiled with **zero** new instance friction —
  the carrier was already priced (hb 403). The cost this session was back in the
  mathematics, where it belongs.
- **`HasDerivAt.inner` with a frozen leg is a one-liner.** Feeding
  `hasDerivAt_const t ψ.1` (derivative `0`) as the first argument and s696's
  `timeEvolution_hasDerivAt_apply` as the second, the product rule's `⟪f', g⟫` term
  vanishes (`inner_zero_left`) and `⟪ψ, r•v⟫` collapses (`inner_smul_right`). The
  whole evolution law is `simpa only [survivalAmplitude, inner_smul_right,
  inner_zero_left, add_zero] using (hf.inner ℂ hg)`.
- **The isometry route mirrored the file's own idiom.** `timeEvolution_inner_map`
  reuses the exact `adjoint_inner_left` + `timeEvolution_unitary` move already in
  `expectationValue_const_of_commutator_zero`; `timeEvolution_isometry` is two
  `norm_eq_sqrt_re_inner` rewrites + the inner-map. No Mathlib-name roulette —
  every lemma name was grepped and confirmed before writing (s696 lesson).
- **No dead ends.** Every theorem compiled first or second try; the only fix was
  matching `adjoint_inner_left`'s exact argument order (`⟪A† q, p⟫ = ⟪q, A p⟫`).

## Proof patterns (reusable)

- **Frozen-leg product rule for overlaps.** To differentiate `t ↦ ⟪c, g(t)⟫` with a
  constant first slot: `(hasDerivAt_const t c).inner ℂ hg`, then kill the `⟪0, ·⟫`
  term with `inner_zero_left` and pull the scalar with `inner_smul_right`. The
  conjugate-linear first slot makes the const-leg derivative drop for free.
- **Reality coercion `⟪ψ, Hψ⟫ = (⟨H⟩ : ℂ)`.** `Complex.ext` with `.re` closed by
  `simp [expectationValue]` (it unfolds to `(inner …).re`) and `.im` by
  `simp [expectationValue_real …]` (the im-vanishing theorem). Turns an inner
  product into its real expectation value as a complex literal.
- **Velocity-as-named-vector.** State the speed identity on the *literal* velocity
  vector `(-i)•H(U(t)ψ)` that the derivative theorem produces, not an abstract
  `‖A'(t)‖` — it ties the geometric identity directly to `timeEvolution_hasDerivAt_apply`
  with no re-derivation and no risk of "speed of a different vector."

## Difficulty calibration (predicted vs actual)

Re-confirms hb 403's migration in the *opposite* direction: s696 spent its whole
session on a missing instance and almost none on calculus; s697 spent **none** on
instances (priced last session) and all of its modest cost on the mathematics.

- `survivalAmplitude_hasDerivAt`: predicted medium, actual easy — the frozen-leg
  `HasDerivAt.inner` was a one-liner once s696's instances were in place; the
  carrier-cost had already been paid, so a derivative law on an abstract ℂ-space fell.
- `timeEvolution_speed`: predicted medium, actual easy — the file's own
  `adjoint_inner_left` idiom gave the isometry directly (no new Mathlib hunting).
- The MT *cos² bound* (the remaining piece): predicted multi-session, actual
  unchanged — this session built only its *substrate*, so the multi-session estimate
  for the bound itself (the Fubini–Study geodesic-distance argument, or the
  spectral-measure characteristic-function argument) still stands; not one-shot.
- Meta (hb 403): expected the carrier already priced from s696, actual confirmed —
  zero instance friction, all cost in the mathematics. The calibration unit "how many
  instances does this carrier silently lack" keeps predicting well: price it once,
  then the next brick on the same carrier is cheap.

## Formalization insights

- The two classic QSL routes now have their substrate in-repo from a single
  session: the **survival-amplitude / Mandelstam–Tamm** route (bricks 1–4) and the
  **geometric / Anandan–Aharonov** route (brick 6, the constant-speed identity).
  They meet at `ΔE`: the MT route integrates `A'(t)` to a cos² bound whose rate is
  `ΔE`; the AA route says the state's Hilbert-space speed *is* `ΔE`. Future work can
  take whichever route Mathlib makes cheaper to the `τ·ΔE ≥ π/2` inequality.
- `timeEvolution_inner_map` / `_isometry` are genuinely reusable beyond MT — "U(t)
  is unitary as an isometry" is the right lemma for any norm-preservation argument
  about the propagator, and it was previously only available inline.

## Verification (this session)

- **Build:** full `lake build` clean, **8620 jobs**, all linting passed.
- **Axioms:** `#print axioms` on all six new public theorems →
  `[propext, Classical.choice, Quot.sound]`; no `sorryAx`, no new local axioms.
- **Mathlib-name pre-flight:** every lemma name (`inner_self_eq_norm_sq_to_K`,
  `inner_smul_right`, `inner_zero_left`, `norm_eq_sqrt_re_inner`,
  `adjoint_inner_left`, `Complex.norm_I`, `NormedSpace.exp_zero`) grepped and
  confirmed in `.lake/packages/mathlib` before writing — no rebuild roulette.
- **Adversarial verify (ultracode, hb 401):** ran 3 perspective-diverse read-only
  critics on the green diff — physics (independent re-derivation, sign-trap hunt),
  honesty/scope (vacuity + over/under-claim + cross-ref), Lean-statement
  (statement-says-what-it-claims + guard coverage). **Verdicts: physics clean,
  Lean-statement clean, honesty-scope minor-issues — zero blocking findings.** The
  physics critic re-derived all six theorems from scratch and confirmed the #1
  risk — the `-i` sign of `A'(t)` — is correct (it noted `HasDerivAt` pins the
  derivative uniquely, so a green build there *cannot* hide a wrong-sign theorem).
  The honesty critic caught three genuine narrative fixes, **all applied this
  session**: (a) my header over-claimed that `MandelstamTammConstant` "names exactly
  these two missing pieces" — it actually named a general-Ehrenfest bridge (now
  *superseded* by `ehrenfest_general`, so *that* docstring was itself stale) + arcsin;
  (b) `timeEvolution_speed` was mis-labelled "Anandan–Aharonov" for the un-shifted
  `‖Hψ‖`; (c) it could be stated for arbitrary `x` (it never used `ψ.2`). Fixes:
  corrected the cross-ref, **updated the stale `MandelstamTammConstant` docstring**
  to record the s696/s697 progress, generalised `timeEvolution_speed` to `x : H`,
  and reserved "Anandan–Aharonov" for the projective `ΔE`. hb 401's falsifier gets
  another data point: the verify pass surfaced no math error but **did** catch a
  real cross-module staleness — it earned its cost on the narrative axis, not the
  proof axis, exactly as the hypothesis predicts.

## In plain language

A quantum state left alone doesn't sit still — it drifts away from where it
started. The **survival amplitude** is the running tally of "how much of the
original am I still?" This session built that tally as a real mathematical object
and proved two facts about it. First, the exact rule for how fast it changes the
instant you let go — and at that first instant the speed of forgetting is set
purely by the system's average energy. Second, a surprisingly rigid fact: a quantum
state always cruises through its space of possibilities at a **constant speed**,
and that speed is fixed by how *spread out* its energy is. A state with a sharp,
definite energy barely moves; a state with a wide energy spread races. That single
"speed = energy spread" fact is the hidden reason there's a universal speed limit on
how fast anything quantum can change — the limit this whole build is climbing toward.
*(Confidence 80: the metaphors are faithful — "constant speed = ΔE" is literally the
Anandan–Aharonov theorem and "speed of forgetting at t=0 set by ⟨H⟩" is literally
`A'(0) = -i⟨H⟩`. Where it bends: "speed of forgetting" conflates the amplitude's
phase rotation rate `⟨H⟩` with the probability-decay rate `ΔE`; the honest statement
is that A'(0) is `-i⟨H⟩` and the modulus only starts decaying at second order in `ΔE`.)*

## How this connects to the larger project

The QSL / Mandelstam–Tamm node sits in the **F2 family** (operator-algebra QM
ceilings) of the 224-node validation-derivation roadmap. Pass-3 (s676) derived the
saturation *constant* `π/2`; s696 derived the *general Ehrenfest evolution law*;
s697 derives the *survival amplitude and the constant-speed identity*. Three of the
four conceptual pieces of "MT from Robertson" are now in-repo (Robertson root,
Ehrenfest, evolution substrate); the remaining piece is the cos²-bound + arcsin
integration. This is the project's standing thesis — *empirically-certified formal
physics* — advanced one honest brick: the validation node's number is not yet
derived, and the module says so plainly.

## What should happen next

1. **The cos² survival bound `|A(t)|² ≥ cos²(ΔE·t)` for `ΔE·t ≤ π/2`** — the larger
   of the two remaining MT pieces. Two routes now have substrate: (a) integrate
   `survivalAmplitude_hasDerivAt` using the constant-speed identity to bound the
   Fubini–Study angle's rate by `ΔE` (geometric); (b) write `A(t)` as the energy
   distribution's characteristic function via a spectral measure and apply the
   Bhattacharyya second-moment inequality (analytic). Route (a) reuses
   `timeEvolution_speed` directly. Genuinely multi-session — **do not one-shot.**
2. **Then the arcsin step** `Real.arcsin_one = π/2` integrating `dθ/dt ≤ ΔE` over
   `[0, τ]` to `τ·ΔE ≥ π/2`. Only after this does the QSL node tick; the asserted
   axiom `margolus_levitin_action_lower_bound_axiom` stays until then.
3. **Alternative substrate brick (unchanged):** the Casimir ζ-seed
   `riemannZeta(-3) = +1/120` — a 1-session Mathlib wire that backs no node; a fine
   first brick of `CasimirModeSum.lean` if a change of scenery is wanted.

## Sorry status changes

None. No registered sorry was open in `HilbertSpaceQM.lean`; this session added new
theorems beside the existing sorry-free file (the "done-count measures debt, not
value" tension — hb 391–392 — holds again: `open 12` is unchanged because the work
is construction the count can't see). The QSL node's asserted axiom is **kept by
design**, not closed.

## Session audit

- Regime: PROOF. Directive: "derive experimental validation" — honored by advancing
  the committed MT build, not by harvesting a new one-session vein (the s695–696
  recon already proved that pool dry).
- Honest scope preserved: every docstring names the brick-vs-node distinction; no
  `True`/vacuous/conditional-form softening; the node axiom is preserved.
- Did **not** swing the ranked fatigued top-three (`Wightman→OS`, `haagKastler`,
  `latticeGap`) — all charter-blocked with filed POSTMORTEMs (invariant #11).

## Literature / reference

- **L. Mandelstam & I. Tamm (1945)** — *The uncertainty relation between energy and
  time in non-relativistic quantum mechanics*, J. Phys. USSR **9**, 249. The original
  `τ·ΔE ≥ πℏ/2` this whole build climbs toward.
- **K. Bhattacharyya (1983)** — *Quantum decay and the Mandelstam–Tamm-energy
  inequality*, J. Phys. A: Math. Gen. **16**, 2993. Gives precisely the open next
  brick: the survival probability obeys `P(t) ≥ cos²(√Var(H)·t)` for
  `t ∈ [0, π/(2√Var(H))]`, with `Var(H) = ⟨H²⟩ − ⟨H⟩² = ΔE²` — confirming this
  session's `|A(t)|² ≥ cos²(ΔE·t)` target uses the correct energy variance.
  [Quantum decay and the MT inequality](https://www.researchgate.net/publication/231138483_Quantum_decay_and_the_Mandelstam-Tamm-energy_inequality)
- **G. N. Fleming (1973)** — *A unitarity bound on the evolution of nonstationary
  states*, Nuovo Cimento A **16**, 232. The unitarity/angle argument behind the cos²
  bound (the geometric route `timeEvolution_speed` feeds).
- **J. Anandan & Y. Aharonov (1990)** — *Geometry of quantum evolution*, Phys. Rev.
  Lett. **65**, 1697–1700, [DOI 10.1103/PhysRevLett.65.1697](https://doi.org/10.1103/PhysRevLett.65.1697).
  The integral of `ΔE` over time **is** the Fubini–Study distance in projective
  Hilbert space — the exact geometric content `timeEvolution_speed` (constant speed
  `‖Hψ‖`; projective speed `ΔE` after the mean shift) is the first brick of.
- **N. Margolus & L. B. Levitin (1998)** — *The maximum speed of dynamical
  evolution*, Physica D **120**, 188. The `⟨E⟩`-form companion bound (same `π/2`
  prefactor) that the validation node also records.

Sources consulted this session:
[Anandan–Aharonov 1990 (Google Scholar)](https://scholar.google.com/scholar_lookup?title=Geometry+of+quantum+evolution&author=J.+Anandan&author=Y.+Aharonov&publication_year=1990&journal=Phys.+Rev.+Lett.&pages=1697-1700&doi=10.1103/PhysRevLett.65.1697) ·
[Bhattacharyya / MT inequality](https://www.researchgate.net/publication/231138483_Quantum_decay_and_the_Mandelstam-Tamm-energy_inequality)
