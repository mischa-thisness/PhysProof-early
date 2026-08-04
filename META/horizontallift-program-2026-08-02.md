# HorizontalLift / Layer-7 program — banked s783 (2026-08-02)

Recon: one read-only deep-inventory agent (8 tasks, all anchors verified
against the working tree), s783. ST-A7 template per the spectral bank
(`META/spectral-general-case-program-2026-07-23.md`), whose §8 land-time
re-verification rules went seven-for-seven and transfer verbatim (§7
below). **Every claim is a floor; relocate anchors BY NAME at land time.**

## 0. The finding that reshapes the target (BLOCKING, read first)

**The marker cannot be closed as stated; it must be superseded.**
`horizontalLift_exists_unconditional` (Connection.lean:1497, 26 attempts)
quantifies over `PrincipalBundle G P M` — a structure that carries **no
local-triviality data at all** (PrincipalBundle.lean:172: only
`TopologicalSpace P` + `MulAction G P` + seven fields; no charts, no
guaranteed local sections; the only `Trivialization` (:296) is a GLOBAL
`Homeomorph P (M × G)` that need not exist). "Picard–Lindelöf on the
trivialization chart" is **unstateable** against this type. Independently,
the velocity `pathVelocity_coords` is `Classical.choose` of a (since s398
*proved*, zero-axiom) existential exposing only constant-path vanishing —
opaque forever, unpinnable by any theorem; `is_horizontal` is provable
exactly for constant lifts. Three postmortems (s573/s576/s670) + the
HorizontalLiftPicard.lean header agree.

**Program consequence.** The end-state is the s771 supersession idiom:
build the enriched locally-trivial bundle layer, prove existence there,
TRANSPORT it into `HorizontalLiftOdeExistenceProperty` for the enriched
instance class (the iter-19 Path-β property surface was explicitly built
for consumer-free axiom retirement — recon task 9), retire the two ODE
axioms (`horizontalLift_ode_existence` :1100, `_uniqueness` :1324, both
L5-placeholder) with control pins, and file a level-2 restatement
proposal for the :1497 marker (Mischa decides, deletion-form precedent
23-002/s771). **The marker's sorry is not the target; the door is.**

## 1. What exists (the drawer, anchor-verified s783)

- **D1. HorizontalLiftPicard.lean (s671-673) — a FINISHED Stage-0 kit**,
  647 lines, axiom-clean, guarded: `TrivConnectionData B E` (Banach
  chart-local connection data), `liftField`, `connFormApply` + simp kit;
  `horizontalLift_chartLocal_of_picardLindelof` (:221 — conditional
  non-abelian chart lift with GENUINE horizontality via the
  `uniqueDiffOn_Icc_zero_one` + `HasDerivWithinAt.derivWithin` pinning
  idiom — the exact antidote to choose-opacity);
  `flatHorizontalLift_constDrift_exists` (unconditional, time-indep PL);
  `AbelianTrivConnectionData` + **unconditional abelian existence**
  (:376, FTC-1, no smallness) + uniqueness (:423) + the full abelian
  holonomy/transition layer (:477-582: `holonomy`, `holonomy_add_adjacent`,
  canonical form, `transitionHolonomy_cocycle` Čech 1-cocycle,
  `abelianLift_transition_law`).
- **D2. The s711 banked glue brick — execution-ready**
  (`META/s711-banked-bricks.md` §wave2-1): `hasDerivWithinAt_Icc_glue`
  (two solutions on `[0,t*]`/`[t*,1]`, seam agreement ⇒ if-glued solution
  on `[0,1]`) via `Set.Icc_union_Icc_eq_Icc` + `HasDerivWithinAt.union`
  (verified at Mathlib Deriv/Basic.lean:407) + per-side EqOn congr +
  ⊥-filter vacuity; abelian 2-chart corollary with shifted FTC witness.
  Est. 120-220 LOC. Placement: append to HorizontalLiftPicard.lean.
- **D3. Mathlib PL/Gronwall** (pinned rev): `IsPicardLindelof` (:83,
  time-dependent, Lipschitz-on-ball + **`mul_max_le` smallness**) with
  whole-Icc existence `exists_eq_forall_mem_Icc_hasDerivWithinAt₀`
  (:756) and flow/Lipschitz-in-data (:765); Gronwall Icc uniqueness
  `ODE_solution_unique_of_mem_Icc_right` (:244, EqOn-on-Icc shape).
  **Constraint: `mul_max_le` blocks the general linear field on `[0,1]`
  in one application** — subdivision + D2-gluing is the route.
- **D4. Bundle-side proved stones** (PrincipalBundle.lean):
  `fiber_is_torsor` :223, `transitionFunction` :246,
  `transition_cocycle` :260, `Trivialization.equivariant` :296-307,
  `global_section_iff_trivial` :324 (contains the section→homeomorph
  construction pattern), GaugeTransformation `determined_by_function`.
- **D5. Mathlib manifold ODE — present but unusable here**
  (`exists_isMIntegralCurveAt_of_contMDiffAt` needs `IsManifold`;
  gluing `isMIntegralCurveOn_piecewise` needs `BoundarylessManifold`);
  Mathlib has **no principal bundles, no connections, no evolution
  families** — charter premise re-verified at the pinned rev.
- **D6. In-repo evolution bricks**: Semigroup/HilleYosida/AnalyticVector
  (autonomous linear only; usable later, not on this road).
- **Freedom F1: zero external consumers of the path-level API** —
  `parallelTransport`/`holonomy`/`HorizontalPath`/`pathVelocity` are
  consumed nowhere outside Connection.lean (lattice YM has its own
  plaquette holonomy). Blast radius = one file + registry prose.
- **Freedom F2: equivariance caveat** — in-file `adjointAction = id` and
  `LieAlgebraOf` has no algebra inside Connection.lean (instances live
  downstream). Chart-level patching states cleanly over Banach `E`;
  bundle-level Ad-equivariance needs import rearrangement — Stage-4
  design question, flagged not decided.

## 2. Axiom visibility (this program's rows)

| Axiom | File:line | Visibility | Disposition |
|---|---|---|---|
| `horizontalLift_ode_existence` | Connection.lean:1100 | public (L5) | superseded at the enriched type (Stage 5); retirement = control-pin pair + level-2 proposal |
| `horizontalLift_ode_uniqueness` | Connection.lean:1324 | public (L5) | same, via Gronwall-Icc (D3) |
| `LieAlgValued1FormIsSmooth.placeholder` | Connection.lean:183 | public (L5-adjacent) | untouched (orthogonal; form-smoothness is not on this road) |

## 3. The stages

### Stage 0 — the chart-local kit  — **PRE-LANDED (s671-673, D1)**
Recorded, not priced. The genuine-horizontality idiom is the program's
core asset.

### Stage 1 — the glue brick (D2, execution-ready)
`hasDerivWithinAt_Icc_glue` + abelian 2-chart corollary, per the banked
design. Gap kind: **mechanical (design in hand)**.
Price (i) 200-300 / (ii) **120-220**. 0.5 session.

### Stage 2 — the local-triviality layer (the door frame)
`LocallyTrivialPrincipalBundle` extending `PrincipalBundle`: open cover
`U i`, equivariant fibrewise homeos `π⁻¹(U i) ≅ U i × G`
(Trivialization-shaped, LOCAL), chart-transition functions + cocycle at
the new layer (D4 stones re-graded), local sections exist. Gap kind:
**interface (new structure)**.
Price (i) 400-650 / (ii) 250-400. 1-1.5 sessions.

### Stage 3 — chart-local `[0,1]` existence, general linear field
Subdivision beats `mul_max_le`: uniform Lipschitz/bound on the compact
window ⇒ finitely many PL applications on subintervals (D3 whole-Icc
form) + D2-gluing by induction ⇒ chart-local lift on all of `[0,1]` +
Gronwall uniqueness. Gap kind: **mathematical, drawer-deflated**.
Price (i) 450-700 / (ii) 250-450. 1-2 sessions.

### Stage 4 — cross-chart equivariant patching
Lebesgue-number subdivision of `[0,1]` against the pulled-back cover;
transport of chart solutions through transition functions (right-translation
of the fibre solution; the abelian `transition_law` template at D1 tail);
the F2 equivariance-design decision executes here (chart-level Banach
statement first; bundle-level Ad only if the import graph allows).
Gap kind: **mathematical + design**.
Price (i) 500-800 / (ii) 300-500. 1.5-2.5 sessions.

### Stage 5 — the bundle-level theorem + supersession + endgame
Existence/uniqueness over `LocallyTrivialPrincipalBundle` (new honest
statement); TRANSPORT into `HorizontalLiftOdeExistenceProperty` /
`_UniquenessProperty` for the enriched class (iter-19 seam, F1 makes it
consumer-free); control pins both ways; level-2 proposal: restate-or-
supersede the :1497 marker + retire the two axioms (deletion-form
precedent s771/23-002 — Mischa decides). Gap kind: **interface**.
Price (i) 250-400 / (ii) 150-250. 0.5-1 session.

## 4. PRE-REGISTERED PRICING TEST

| Stage | (i) all-new | (ii) drawer-real | sessions |
|---|---|---|---|
| 1 glue | 200-300 | 120-220 | 0.5 |
| 2 local-triv layer | 400-650 | 250-400 | 1-1.5 |
| 3 chart [0,1] | 450-700 | 250-450 | 1-2 |
| 4 patching | 500-800 | 300-500 | 1.5-2.5 |
| 5 supersession | 250-400 | 150-250 | 0.5-1 |
| **TOTAL** | **1,800-2,850** | **1,170-1,820** | **5-7.5** |

Pre-registered risks: Stage 3's uniform-Lipschitz bookkeeping across
subintervals; Stage 4's equivariance import-graph question (F2).
**Meta-note, pre-registered with eyes open:** across the spectral program
the named risks went 0-for-4 at predicting the binding obstruction while
the §8 recheck protocol went seven-for-seven; the s783 recon has already
delivered this program's statement-class finding (§0). Judgment rule as
in the spectral bank §6: land actuals against BOTH columns; expect the
naming layers, not the arguments, to set the size.

## 5. Non-goals (named, not smuggled)

Form-smoothness (`LieAlgValued1FormIsSmooth`); the manifold-grade
(`IsManifold`) route (D5 — a future refinement, not this program);
non-abelian holonomy-group structure theory; Maxwell/lattice consumers
(none exist yet — F1); unilateral closure or deletion of the :1497
marker (level-2 proposal; Mischa decides).

## 5b. STAGE 1 LANDED (s784) — and the corollary was false as banked

Fifth worktree shift, first on Opus 5 (the model boundary crossed
mid-program; the delegation economy held — see §5c). +367 LOC on
`HorizontalLiftPicard.lean` (647 → 1011), zero walls, zero sorries, all
`{propext, Classical.choice, Quot.sound}`:

- `hasDerivWithinAt_Icc_glue` — **stronger than banked**: state-dependent
  field `f : ℝ → E → E`, not the sketch's `F : ℝ → E`.
- `hasDerivWithinAt_Icc_vacuous_of_gt`/`_of_lt` — the ⊥-filter escape,
  closed by the DIRECT Mathlib lemma `HasFDerivWithinAt.of_notMem_closure`
  (`FDeriv/Basic.lean:368`, applies by defeq) instead of the sketched
  `mem_closure_iff_nhdsWithin_neBot` filter surgery.
- `abelianLift_shiftedFTC_hasDerivWithinAt` (free base point + offset —
  the freedom the second chart consumes),
  `abelianHorizontalLift_concat` (gluing form),
  `abelianHorizontalLift_concat_exists` (unconditional existence) with a
  **fourth conjunct the bank did not price: the concatenated Wilson line**
  `g 1 = g₀ + hol₁(0,t*) + hol₂(t*,1)`.

**STATEMENT FINDING — the ninth consecutive, and the first found by an
agent rather than the orchestrator.** The banked two-chart corollary is
**not provable as sketched**: without `D₁.liftField t* = D₂.liftField t*`
the splice has a genuine CORNER at the seam, where no two-sided
within-`[0,1]` derivative exists for *any* value — no restatement
recovers it. The hypothesis is now explicit with an in-module note on why
it cannot be dropped. Nothing is lost: it is automatic in the case
Stage 3 actually consumes (subdividing ONE field), and the bank's named
fallback (shared-field corollary) is derived from the general form as
GLUE PROBE 1.

**Pricing:** (ii) 120-220 → actual 367, ≈1.7× over. The overshoot is
entirely docstrings + probes; the six proof bodies total ~85 lines, i.e.
**under** the low end. Same diagnosis as every stage of the spectral
program, refined: the ARGUMENT is cheap, the NAMING and the PROSE are the
size — and this time the prose is load-bearing (it carries the corner
finding).

## 5c. The model boundary (recorded for the meta-record)

The Fable-5 credit exhaustion killed the first Stage-1 shift before its
first commit (worktree auto-cleaned, main tree untouched, recovery ≈30 s
— memory `agent_death_is_cheap_when_committed`). The re-dispatch ran on
Opus 5 against the same spec. Outcome: PASS, zero walls, one route
improvement (the direct vacuity lemma), one statement finding, one
unpriced bonus theorem — the same shape the four Fable shifts produced.
**Heartbeat 505 pre-registered the question** (is the delegation economy
a property of the METHOD or of the model?); on this one data point the
answer is METHOD.

## 5d. Process finding — `.sorry-db` `proof_kind` erasure (integrity)

The shift observed and reverted a real hazard: running
`scripts/sorry-scan.sh` STANDALONE drops `"proof_kind"` from ~25 records
(the classifier that sets it is a separate lifecycle step), and the
pre-commit guard's advice text ("`git add .sorry-db`") therefore invites
a commit that silently erases permanent-admission markers. Live DB
verified intact at s784 (26/26 permanent records carry `proof_kind` —
`make end` runs the classifier). Filed as **prop-2026-08-02-005**.

## 5e. STAGE 2 LANDED (s785) — and Stage 4's plan changed before it was written

Sixth shift, +856 LOC in `PhysProof/Geometry/FiberBundle/LocalTriviality.lean`,
zero walls, zero sorries, pure kernel, 30 guards.

**The consumer-decides rule ran first (tenth application) and produced
four decisions no field layout could have been guessed into:**

- **D1 — indexed cover.** Mathlib's ready-made partition engine
  `exists_monotone_Icc_subset_open_cover_unitInterval`
  (`Topology/UnitInterval.lean:481`, over `lebesgue_number_lemma_of_metric`)
  is INDEXED; the `sUnion` siblings return a set *member*, not an index,
  which under `Set (Set M)` drags a membership proof into every Stage-4
  window. Fields: `baseSet : ι → Set M`, `open_baseSet`, `cover`, `triv`,
  with `ι` a structure parameter.
- **D2 — the cover is primitive, the trivialization takes `U` as a
  parameter** (the opposite of Mathlib's `Bundle.Trivialization`, which
  carries `baseSet` internally): the Lebesgue step consumes openness +
  union alone.
- **D3 — total functions with junk, not `↥(π⁻¹U) ≃ₜ ↥U × G`.** Stage 4
  reassembles `p(t) = c_i(t) • σ_i(γ t)`, so it needs `coord : P → G` and
  `sect : M → P`; the subtype shape makes `sect` dependent (the existing
  `LocalSection` shape) and forces `Set.MapsTo` surgery at every
  composition with a path.
- **D4 — the transition multiplies on the RIGHT and is the INVERSE of the
  repo's existing one.** With the LEFT action, `c_i(p)⁻¹ * c_j(p)` is the
  well-defined combination (the left-multiplied version conjugates);
  evaluated at `σ_i(x)` it is choice-free, and its cocycle is
  `g_ij * g_jk = g_ik`, mirroring `PrincipalBundle.transition_cocycle`
  (:260), which composes LEFT. **Pinned explicitly**
  (`transition_eq_transitionFunction`) rather than silently identified.
- **D5 — THE FINDING THAT RESHAPES STAGE 4.** The s784 seam hypothesis
  (`hfield`, the corner obstruction) is **not dischargeable by
  chart-restart** across two base patches: the chart fields differ by the
  gauge law `A_j = g⁻¹A_i g + g⁻¹dg`. **Stage 4 must TRANSPORT then
  splice, not restart then splice**, and `coord_eq_coord_mul_transition`
  is the transport. Differentiability of `g_ij` is named here as a
  NON-DELIVERABLE at this grade (smooth-grade work) rather than smuggled.
- **D7** — seams live in overlaps for free (closed windows share
  endpoints): landed as `seam_mem_overlap`.

**Mechanical check, landed as a theorem not a probe:**
`exists_subdivision_along_path` runs D1 end-to-end against the real field
shape and hands Stage 4 `t : ℕ → ℝ`, `idx : ℕ → ι`, and the window
containment — in REAL coordinates, because the Stage-1 consumers state
their windows as `Set.Icc (0:ℝ) t*`. If any decision above were wrong it
would not compile.

**Mathlib-independence (the bank's Stage-2 open question): DECIDED —
steal the layout, extend nothing.** Field names borrowed verbatim; no
Mathlib parent (the `PartialEquiv` bookkeeping buys no theorem we need,
`equivariant` has no counterpart, and the honest-count discipline prefers
a structure whose every field is used downstream).

**Pricing:** (ii) 250–400 → actual 856, ≈2.3× over; **proof bodies ~90
lines, every tactic block ≤ 12**. Third consecutive stage where the
argument came in under the low end and the naming/prose set the size —
and here the prose is the D1–D7 analysis, i.e. the most load-bearing
artifact of the shift.

**Also reproduced:** the `prop-2026-08-02-005` integrity trap (the
pre-commit guard's `sorry-scan.sh` erased `proof_kind` from 33 records,
854 → 821). The agent did not stage it and restored with `git checkout`.
Second independent reproduction; the proposal stands.

## 5f. STAGE 3 LANDED (s786) — the clause was never about the interval

+377 LOC in `HorizontalLiftPicard.lean` (in-file extension, not a new module),
zero sorries, six declarations, **all pure kernel** (`propext`,
`Classical.choice`, `Quot.sound` only — verified by `#print axioms`
out-of-tree). Full build 8,669 / 0 errors.

**The payload:** `exists_horizontalLift_Icc_zero_one_of_linear` — a chart-local
horizontal lift on ALL of `[0,1]` for any bounded linear gauge field, with **no**
hypothesized `IsPicardLindelof` premise. This is the arc's first unconditional
existence statement.

**How the clause is paid (the finding).** `mul_max_le` reads
`M(‖x₀‖ + a)·w ≤ a`. `L` grows with the ball radius, so a bigger ball buys
nothing by itself — which is why the clause looks unbeatable on `[0,1]`. But the
growth is **affine with slope `M·w`**: once `M·w ≤ 1/2`, the choice
`a = 2M‖x₀‖w + 1` closes it. Nothing in that argument mentions `[0,1]`. **The
window length is the only thing the clause ever constrained.** A field growing
faster than linearly in the fibre state would defeat the same trick — the
linearity is load-bearing, not decorative.

**The bricks:**
- `hasDerivWithinAt_Icc_glue_gen` — Stage 1's glue with variable endpoints. The
  generalisation was a **deduplication**: the Stage-1 statement became a
  one-line instance, name and signature preserved, consumer untouched.
- `hasDerivWithinAt_singleton_any` — the accumulation-point sibling of the two
  `_vacuous` lemmas (Mathlib's `hasFDerivWithinAt_singleton` pins the value at
  `0`; the base case needs `f 0 (g 0)`).
- `exists_hasDerivWithinAt_Icc_of_windows` (+ `[0,1]` specialisation) — the
  induction.
- `exists_isPicardLindelof_of_linear` — the arithmetic above.

**s785's open question, ANSWERED by a signature.** Carry the partial lift as a
**total function with junk**, not on `↥(Set.Icc 0 (T n))`: the glue eats and
returns total functions, so `if u ≤ T n then g u else h u` IS the induction
accumulator. Eleventh consumer-decides application, and the cheapest — the
consumer already existed.

**The unpredicted decision — cap the subdivision.** The induction demands a
window for every `n : ℕ`; `[0,1]` supplies only `N`. `T n = min (n/N) 1` keeps
every window inside `[0,1]` where the hypotheses on `A` hold, and the degenerate
`[1,1]` windows past `n = N` need **no case split** (`M · 0 ≤ 1/2`). This is the
one design decision that could have been got wrong silently.

**NOT DELIVERED — Gronwall uniqueness for the general linear field.** The
Stage-3 line reads "… + Gronwall uniqueness"; that half is open.
`abelianHorizontalLift_unique` covers the state-independent case only. Cheap now
that `M` is in hand (`ODE_solution_unique` family against the same bound), but a
separate brick. "Stage 3 complete" = existence + smallness discharge.

**Pricing: (ii) 250–450 → actual 377, IN BAND** — the arc's first (Stage 1: 367
vs 120–220; Stage 2: 856 vs 250–400, 2.3×). **Candidate rule: new-module stages
overrun on the naming/prose layer; in-file extensions price accurately.** Stage 4
is also an in-file extension — one more test.

**Fourth reproduction** of the `prop-2026-08-02-005` integrity trap (guard's
`sorry-scan.sh` erases `proof_kind` from 33 records, 853 → 820, deterministic).
Not staged; restored.

**Infrastructure:** the loop had been **silently wedged** since s785 — `op daemon`
(1Password, spawned by deploy) inherited fd 8 and pinned `.session-loop.lock`.
A lock-contended iteration exits 0, so a skip is indistinguishable from a clean
no-op. Fixed with `8>&-` on the deploy spawn. **The keyring credential is now
load-bearing**: unprovisioned, deploy falls through to `op` every iteration.

## 5g. STAGE 4 LANDED (s787) — transport, splice, assemble, and the first nontrivial transition

New module `PhysProof/Geometry/FiberBundle/CrossChartLift.lean` (imports BOTH the
bundle layer and the ODE layer — no cycle, probe-verified), plus the `[a,b]`
generalisation of Stage 3 in `HorizontalLiftPicard.lean`.

**Method note.** The seam law was verified **four independent ways before a line
landed**: my own scratch probe, then three adversarial lenses each of which re-derived
it by elaboration rather than agreeing with the plan. Zero refutations. That is the
statement-verification protocol run at fleet scale, and it paid twice (below).

**The seam law (S4b).** `chartPoint e c x := c • σ_e(x)` is the bridge from a
`G`-valued chart solution back to `P`. Its three properties are the whole algebra:

- `coord_chartPoint` / `proj_chartPoint` — it is a section of `coord` over `x`;
- **`chartPoint_eq_iff`** — `chartPoint e₁ c₁ x = chartPoint e₂ c₂ x ↔ c₂ = c₁ * g₁₂(x)`,
  **both directions**. `←` builds the transported splice; `→` certifies the assembly.

The handedness (transition on the **RIGHT**, index order `i j`) is *forced*, not
chosen, and is reached by two independent routes — via `sect_eq_transition_smul` +
freeness, and via `coord_eq_coord_mul_transition`. The two agree. Freeness in
cancellation form (`PrincipalBundle.smul_left_cancel`) was missing from the repo and is
now named; it had been open-coded inline three times.

**What is single-valued (the design decision).** Chart coordinates genuinely disagree
across a seam — that is D5, not a defect. So a single `G`-valued curve on `[0,1]` is
the WRONG object. The assembled datum is a *family* `c : ℕ → ℝ → G` (a Čech 0-cochain
of local solutions) plus the seam transport; what is single-valued is the point of `P`.

**S4c/S4d — the induction and the assembly.** `exists_transported_family` builds the
family (solver quantified over the starting coordinate, same reason as Stage 3);
`chartPoint_seam_agree` proves the induced bundle points agree at every seam; and
`exists_crossChart_pointCurve` assembles one `p : ℝ → P` with `π (p s) = γ s` on
`[0,1]`.

**The adversary's first catch: "therefore" was carrying ~45 LOC.** "Seams agree
THEREFORE one curve" is not free. The windows are closed and overlap at endpoints; the
subdivision is only `Monotone`, so past the index where `t` reaches `1` **every** later
window is `[1,1]` and infinitely many windows contain that point. An `if`-cascade is
impossible (the window count is an existential). Three new bricks were required and
none existed: `exists_window_index` (covering), `window_agree` (any two windows
containing a time agree — the non-adjacent case forces `s` to be exactly the shared
endpoint), `exists_assembled` (`Classical.epsilon` choice of window).

**The adversary's second catch, and the honest fix.** With `Sol := fun _ _ _ _ => True`
the *entire* conclusion holds with constant "solutions" and a discontinuous `p`. So the
theorem's content is the **patching**, not the lifting. Landed as the in-file theorem
`trivial_Sol_still_satisfies` — the boundary is exhibited, not described. The word
"horizontal" is refused throughout; horizontality lives entirely in whatever `Sol` the
caller supplies (Stage 5).

**S4e — the degeneracy that mattered most, and its repair.** Before this session
`LocallyTrivialPrincipalBundle` had exactly ONE inhabitant anywhere in the repo: the
one-patch `Unit`-indexed bridge. So in every instance that existed, `i = j`,
`baseSet = univ`, `transition = 1` — the whole cross-chart layer collapsed to its
diagonal. True, and **unwitnessed**: exactly the `docs/WITNESS-DEPTH.md` shape, one
grep away from reading as discharged. Now closed by a real two-patch witness:
`ℝ × G → ℝ` covered by `Iio 1` and `Ioi 0`, second chart twisted by a constant `h`
(the twist is on the RIGHT because the action is on the LEFT — that commutation is
exactly why a right-twisted chart is legal). On it:

- `transition_twoPatch : transition false true x = h⁻¹` — **the first nontrivial
  transition function exhibited in this project**;
- `chartPoint_twoPatch_ne` — the same coordinate names DIFFERENT points in the two
  charts, so the seam law does real work;
- `subdivision_crosses_seam` — for `γ = id`, EVERY subdivision must use both patches
  (`γ 0 ∉ Ioi 0`, `γ 1 ∉ Iio 1`). **The transport is not merely applicable; it is
  unavoidable.**

**Stage 3 `[a,b]` (the enabling generalisation).** Base-cover windows are not `[0,1]`,
so `exists_horizontalLift_Icc_of_linear` generalises the Stage-3 payload to an
arbitrary window and arbitrary initial value: `N = ⌈2M(b−a)⌉₊ + 1`,
`T n = min (a + n(b−a)/N) b`, one genuinely new hypothesis `hab : a ≤ b`.
`exists_isPicardLindelof_of_linear` needed **no change** — it was already stated over
an arbitrary `[tmin,tmax]`. The induction generalised by a near-pure rename, with the
`[0,1]` version retained as a one-line corollary (the s786 deduplication pattern,
second application).

**NOT delivered, named:** the `G`-vs-Banach instantiation (probe-verified that
`Multiplicative E` supplies `Group`/`TopologicalSpace`/`IsTopologicalGroup` and accepts
a `LocalTrivialization`, but nothing performs the bridge); continuity of the assembled
path; chart-independence of horizontality (still needs transition differentiability,
the standing smooth-grade non-deliverable); Gronwall uniqueness (still open from s786).

## 5h. STAGE 5 LANDED (s787) — the bundle-level lift, and a NEGATIVE result that closes the endgame

New module `BundleHorizontalLift.lean`. Stage 5 was chartered to retire the two ODE
axioms. **It could not, and the reason is now three machine-checked theorems rather than
a docstring.** That negative result is the stage's most valuable output.

### The positive half — the statement the programme was built to reach

`exists_bundle_horizontalLift`: for a locally trivial principal bundle with fibre
`Multiplicative E`, a continuous base path `γ`, and a per-chart gauge field bounded
uniformly in the chart index and continuous in time, there exist a subdivision, a patch
assignment, a windowwise family **each member of which solves the actual gauge equation
`ġ = −A_i(t)·g` on its own window**, and a single `p : ℝ → P` with `π ∘ p = γ` on `[0,1]`.

This is Stage 4 with the abstract `Sol` **replaced by the real equation**, so the
theorem can no longer be satisfied by the constant junk that `trivial_Sol_still_satisfies`
exhibits. The grade bridge is `G := Multiplicative E`; `exists_solOde` discharges Stage
4's solver hypothesis from Stage 3's `[a,b]` payload. One hazard paid explicitly: Stage 4
quantifies `hsolve` over **all** `lo hi` while Stage 3 needs `lo ≤ hi`; on a reversed
pair the window is empty and the ODE condition is vacuous, so the constant function
serves — stated, not hidden.

Exercised on the Stage-4 two-patch witness (`exists_bundle_horizontalLift_twoPatch`),
whose transition is not `1` and whose structure group is not a subsingleton.

### The negative half — why the axioms cannot be retired, proved

The third conjunct of `HorizontalLiftOdeExistenceProperty` is
`ω.form.apply (σ t) (pathVelocity σ t) = LieAlgebraOf.zero G`. Three new theorems:

- **`connectionForm_apply_coords`** — `ω.form.apply p ⟨p, c⟩ = ⟨c⟩` for **every**
  connection form. `reproduces_fundamental` plus the placeholder definition of
  `fundamentalVectorField` do not merely forbid a degenerate `ω`; they **determine it
  completely**. The connection is not a parameter one could choose badly — on this
  surface it is not a parameter at all. *(My first written explanation said the weaker,
  wrong thing — that `reproduces_fundamental` prevents degeneracy. Corrected in-module
  and replaced by this theorem.)*
- **`horizontality_iff_velocity_zero`** — the conjunct is therefore **equivalent** to
  `pathVelocity_coords σ t = fun _ => 0`, for every `ω`, `σ`, `t`. It says nothing about
  the connection and everything about an opaque function.
- **`horizontal_of_const_path`** — and it is discharged exactly where the one available
  specification reaches: constant lifts.

`pathVelocity_coords` is `Classical.choose` of a **`Prop`**-valued existential. Proof
irrelevance means the zero witness written in its own proof is unrecoverable — this is
the point I nearly got wrong in the other direction, having seen the explicit witness in
the source and inferred the projection would reduce. It does not.

**So the obstruction is in the axioms' own statement, not in the bundle**, and no
local-triviality work can reach it. This independently confirms §0 and the three
postmortems (s573/s576/s670), upgrading them from prose to kernel-checked theorems.

### A named fraud route (adversarial finding, recorded in-module)

Uniqueness is **not** vacuous — its horizontality hypotheses are satisfiable, since the
constant lift really is horizontal, so there is no `exfalso` shortcut. But it **is**
provable at `Subsingleton G` / `Subsingleton P`, with three of five hypotheses unused. A
"retirement" that quietly instantiated the enriched class at a trivial structure group
would typecheck and would be fraud. Named in `§ S5d` so it is not walked into.

### Control pins — negative half only, and the asymmetry is the point

`assert_pure_kernel` on all five new results, plus `assert_not_axiom_matching` naming the
two axioms this stage was chartered to retire. These certify the new lift **owes nothing**
to those axioms. The **positive** presence pin of the s771 supersession idiom is
deliberately NOT written: it would assert a supersession that has not happened.

### Governance

`prop-2026-08-04-004` filed (level 2, Mischa decides; supersedes `-003`, which I withdrew
minutes after filing to correct a factual gap). Three options — (A) restate over a real
derivative (`mfderivWithin`, a change of statement, multi-session), (B) keep both and
re-document as *statement*-blocked rather than Mathlib-blocked, (C) deprecate-and-delete in
the s771 idiom. Recommendation: **(B) now, (A) as the standing target**. The current
docstrings say the blocker is missing manifold-valued Picard-Lindelöf infrastructure; the
real blocker is that the conclusion quantifies over a `Classical.choose` of a `Prop`.
**Nothing was retired this session.** Both axioms are untouched.

**DECISION TAKEN (s787, Mischa in-session): option (B).** `prop-2026-08-04-004`
approved — keep both axioms, re-document them as **statement**-blocked rather than
Mathlib-blocked. Executed the same session: both `Connection.lean` docstrings rewritten
and the `Axioms/MathLibDebt.lean` registry entry reclassified in place. Option (A) — the
`mfderivWithin` restatement — remains the standing target; option (C) is not taken.
**No axiom was retired, deleted, or restated.** Two stale facts were corrected while
rewriting (`pathVelocity_coords` has not been an axiom since s398; the axiom
`pathVelocity_const_coords` it cited no longer exists), and one outright false sentence
was withdrawn — the old uniqueness docstring claimed the horizontality hypotheses "hold
vacuously", which `horizontality_iff_velocity_zero` refutes. One claim of my own was
softened on review: "the value off the constant locus is *independent*" became the weaker
and defensible "no theorem can pin it from the property alone", because Lean cannot prove
its own independence results.

**A trap found while doing it, and reported not fixed** (`prop-2026-08-04-005`):
`axiom-stratification.py`'s `load_mathlib_debt_items` harvests *any* double-quoted string
from the `mathlibDebtItems` block, and its own comment wrongly asserts that Lean comments
cannot contain quotes. Ten phantom "axioms" are currently in the debt registry, all of
them prose fragments. **My option-B comment tripped it too** — the phrase `"Mathlib debt"`
in quotes created an eleventh; I caught it on a post-edit check and rephrased. Same root
cause as the open `prop-2026-08-04-001`. Not fixed unilaterally: it moves classification
data that the briefing, dashboard and integrity suite consume.

**§0's "consumer-free" premise is FALSE — corrected here.** §0 says the iter-19 Path-β
surface "was explicitly built for consumer-free axiom retirement". It was not achieved:
both axioms have live consumers —
`Connection.lean:1465` destructures `horizontalLift_ode_existence` inside
`horizontalLift_exists`, and `:1530` applies `horizontalLift_ode_uniqueness` inside
`horizontalLift_unique`; both are registered in `Axioms/MathLibDebt.lean:483-484`. Any
deletion-form option must restate or re-prove those two consumers first, which prices
option (C) well above what §0 implies. (One recon agent reported "consumer-free"; an
adversarial judge contradicted it; a direct grep settled it against the agent. Recorded
because the wrong answer was the one that agreed with the plan.)

### Collateral finding, not pursued here

`ConnectionForm` appears to be a **subsingleton** — with `form_apply_basePoint_indep`
(`GaugeTransformation.lean`) added to `connectionForm_apply_coords`, any two connection
forms on the same bundle would be equal. If so the "space of connections" in this model
is a single point, which bears on Curvature / gauge-orbit / holonomy content built on it.
Reported, not formalized: it belongs to the gauge layer, not to Layer 7.

## 5i. THE SOUNDNESS DEFECT, AND ITS CONTAINMENT (s787)

**Executing option B (a docstring pass) uncovered that the two ODE axioms were JOINTLY
INCONSISTENT.** `False` was derivable from `horizontalLift_ode_existence` +
`horizontalLift_ode_uniqueness` (+ the smooth placeholder, which only inhabits
`ConnectionForm` and does no logical work).

**Mechanism — the existence axiom was far stronger than it looked.** Instantiated at the
degenerate bundle `G := PUnit`, `M := P`, `π := id`, the conjunct "σ covers γ" pins
`σ = γ` *exactly*. So the axiom, handed an arbitrary path, returned that very path
certified horizontal — and horizontality *is* "velocity coordinates vanish"
(`horizontality_iff_velocity_zero`). Hence existence **alone** proved
`pathVelocity_coords σ t = 0` for every `σ`, `t`, over every `P`: exactly the "zero
reading" the docstrings had called unrecoverable. Uniqueness proves the negation.

Surfaced by an adversarial docstring-audit agent. **I rebuilt the derivation
independently before acting** — different bundle for the uniqueness half, after the
product route hit the `Prod.mulAction` diamond — and confirmed the axiom closure myself.

**THE CONTAINMENT FAILED — corrected in place.** An adversarial re-attack broke the
*patched* pair (`Attack.boom : False`, zero sorries, closure containing both axioms,
verified by me against the patched tree). The second route needs no degenerate group at
all: horizontality **does not see the bundle**
(`horizontality_bundle_independent`) — it reduces to `pathVelocity_coords σ t = 0`, which
mentions only the path and the total space. So take existence at a well-behaved bundle to
get a horizontal lift of a *non-constant* path, transfer horizontality for free, then
apply uniqueness at a bundle on the **same total space whose base is a single point**,
where "covers γ" is vacuous and uniqueness collapses every horizontal path to a constant
(`horizontal_collapses_to_const_of_subsingleton_base`). Both structure groups in the
derivation are `Nontrivial`.

**So option (1) is the wrong SHAPE of fix, not merely too weak.** The biting degeneracy is
on the **base**, not the group, and it is reachable from any total space. No hypothesis on
`G` — on either axiom — can close it. The `[Nontrivial G]` now on the existence axiom buys
nothing and costs the trivial-structure-group case, for which the classical theorem is
true; whether to revert is filed (`prop-2026-08-04-007`), not taken.

**I reported this containment as working before the re-attack returned. That was wrong,
and the correction is the reason the re-attack was run at all.**

**Containment as applied (option 1, `prop-2026-08-04-006`, Mischa approved) — retained but
ineffective:**
`[Nontrivial G]` added to `horizontalLift_ode_existence` and propagated to nine
consumers (`horizontalLift_exists`, `parallelTransport`, `parallelTransport_fiber`,
`parallelTransport_same_fiber`, `holonomy`, `holonomy_spec`, `holonomyGroup`,
`parallelTransport_const_loop`, `holonomyGroup_one_mem`).

**Why that hypothesis is exactly right, and proved:**
`subsingleton_group_of_proj_injective` — an injective projection plus an inhabited total
space forces `Subsingleton G` (`action_preserves_fiber` + `action_free`). So the injective
projection that made "covers γ" pin the lift is available *only* for a trivial structure
group. `proj_not_injective_of_nontrivial` is the contrapositive the patch leans on. The
old derivation now fails at `failed to synthesize Nontrivial PUnit` — verified.

**AND IT DID NOT HOLD.** The known route was closed; a second one was found immediately.
The closed route is provably the trivial-group case, which is what made the patch look
principled — but the *class* of routes is far larger, because horizontality is
bundle-blind. Two honest costs: the patch excludes trivial-structure-group bundles, for which the
classical theorem *is* true — so the axiom is now weaker than the mathematics it stands
for; and the uniqueness axiom was **not** patched. The `mfderivWithin` restatement
(option 2) is the only route that removes the cause, because it replaces a horizontality
condition about `Classical.choose` with one about an actual derivative.

**Formal record, landed safely:** `existence_property_forces_zero`,
`uniqueness_property_refutes_zero_witness`, `ode_axiom_pair_unsatisfiable` — all take the
axioms' *statements* as hypotheses rather than invoking the global axioms, so proving the
inconsistency does not import it. All `assert_pure_kernel`. They remain true after the
patch; they simply can no longer be instantiated *from* the axioms.

## 6. First dispatch (784)

Stage 1 (the banked glue brick) — execution-ready, worktree shift, the
s711 design verbatim with its verified Mathlib names. Then Stage 2 with
a fresh recon of Mathlib's `Trivialization`-shape reuse question
(steal the shape, keep independence — decide at write time).

## 7. Land-time re-verification (transfers verbatim)

The spectral bank's §8 rules apply: relocate every anchor by declaration
name; re-run the §2 axiom rows; re-check the Mathlib rev pins (D2's
`HasDerivWithinAt.union`, D3's PL/Gronwall names); worktree agents commit
early; builds via `scripts/lake-build.sh`; statement-first at every stage
opening.
