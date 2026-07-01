# Session 423 — 2026-05-07

## Goal

Iter-2 of the autonomous loop after iter-1's housekeeping arc.
Briefing reported regime LAND: 0 attackable sorrys, 0 housekeeping
signals (the freshness signal closed in iter-1). Per s397 charter,
LAND iterations redirect to `make build-queue`. Top priority:
**Layer 1 closure — finish the unbounded-operator spectral theorem**.
Within Layer 1, the named open piece "Analytic vectors, Nelson's
theorem" had no in-house infrastructure yet. The iteration's task:
scaffold it.

## What we landed

One new file (~250 LOC), one MathLibDebt registry entry, three
numeric-drift updates in CLAUDE.md + README.md. Mirrors the s421
`relu_discriminatory_axiom` pattern: principled named axiom +
structural carrier + sanity checks + retirement plan.

**New file: `PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean`**
(~250 LOC, builds clean):

- Module-level `@dashboard` frontmatter declaring node id
  `analytic_vector`, phase 1, blocks `stones_theorem`, blocked-by
  `adjoint`, with full link/reference metadata for Wikipedia,
  Mathlib, Reed-Simon, Nelson 1959, and Schmüdgen.
- Structure `AnalyticOrbit T x` carrying:
  - `seq : ℕ → H` — the orbit sequence
  - `seq_zero : seq 0 = x` — orbit head
  - `seq_in_domain : ∀ n, seq n ∈ T.domain` — domain witness
  - `seq_step : ∀ n, T.toFun ⟨seq n, seq_in_domain n⟩ = seq (n+1)`
    — step relation
  - `radius : ℝ` + `radius_pos : 0 < radius` — radius of convergence
  - `series_summable : Summable (fun n => ‖seq n‖ * radius^n /
    (n.factorial : ℝ))` — the analytic-vector summability condition
- Definitions: `AnalyticVector T x` (Nonempty AnalyticOrbit) ·
  `analyticVectorSet T : Set H` · `HasDenseAnalyticVectors T`
  (Dense analyticVectorSet).
- **Axiom: `nelson_analytic_vector_ess_self_adjoint_axiom`** —
  the Nelson 1959 / Reed-Simon X.39 statement: for any symmetric
  unbounded `T` with a dense set of analytic vectors, `T` is
  essentially self-adjoint.
- Three sanity-check lemmas (sorry-free):
  - `zero_isAnalyticVector` — the zero vector admits the constant-
    zero orbit.
  - `zero_mem_analyticVectorSet` — direct corollary.
  - `AnalyticOrbit.radius_pos'` — re-export.

The `seq_step` proof for `zero_isAnalyticVector` discharges via
`T.toFun.map_zero` (linearity sends 0 to 0). The `series_summable`
proof discharges via `simp` (the function reduces to the constant
zero, which is summable).

**Registry update (`PhysProof/Axioms/MathLibDebt.lean`).** Added
`nelson_analytic_vector_ess_self_adjoint_axiom` to `mathlibDebtItems`
right after `courant_fischer_intermediate_k_axiom`. Comment block
follows the s396 / s421 format: Reference → Mathlib gap → Charter
retirement plan with five LOC-budgeted steps → Depends on / Consumed
by. Total registry size 30 → 31 (L2 mathlib-debt).

**Numeric-drift updates.** The new axiom shifts live counts:
`total_axioms` 122 → 123, L2 `by_level["2"]` 30 → 31, trust avg
unchanged at 1.86. Updated CLAUDE.md L475 + README.md L161 + L498 +
L515 to match. `check-doc-freshness.py` reports clean after the edit.

## What we did NOT prove

- **`nelson_analytic_vector_ess_self_adjoint_axiom`** itself — kept
  as a principled named axiom rather than a sorry'd theorem. Same
  policy as s421's `relu_discriminatory_axiom` (CybenkoLemma1.lean):
  preserve the project's open-sorry count (3 paper-§8 permanent
  admissions, no attackable) while making the structural commitment
  explicit. The retirement is named in the file's docstring at
  ~360 LOC across four steps (power-series convergence → `e^{itT}`
  curve → closability → Stone-reconstruction).

- **The downstream lift from a specific symmetric Hamiltonian to
  essential self-adjointness.** Nelson's theorem is the *criterion*;
  applying it to (e.g.) the Yang-Mills Hamiltonian on a dense core
  of analytic vectors is the next step, deferred until Layer 9
  (Wightman positivity-of-energy verification) lands.

## Difficulty calibration

Predicted: rated EASY (~30-60 minutes for a CybenkoLemma1-shaped
scaffold). Actual: ~25 minutes. Right ballpark; the s421 template
was directly reusable, with the only friction at the proof of
`zero_isAnalyticVector.seq_step` (initial `simp` made no progress;
`exact T.toFun.map_zero` discharges directly). Tokens spent: well
under 100k.

The single Lean error (`simp made no progress`) cost ~30 seconds
to fix. The dashboard frontmatter style follows Adjoint.lean and
Basic.lean (not CybenkoLemma1, which has only docstring) — chose
the frontmatter route because the new file is being added to a
mature directory (`Analysis/UnboundedOperator/`) where every other
file carries `@dashboard`.

## What worked

- **Reusing the s421 CybenkoLemma1 template structure verbatim.**
  File header + module docstring + charter retirement plan +
  namespace + structure + axiom + sanity checks. The only structural
  difference: this file added `@dashboard` frontmatter (matching the
  surrounding `Analysis/UnboundedOperator/` directory style) where
  CybenkoLemma1.lean has only a `/-! ... -/` docstring.
- **Abstract orbit data instead of recursive iterated-domain
  bookkeeping.** Defining `AnalyticOrbit` as a structure carrying
  the sequence + step witnesses + radius sidesteps the type-level
  complexity of `D(T) ∩ D(T^2) ∩ ...` (which would require a
  recursive Submodule construction). The trade-off: existence of
  the orbit becomes the concrete data, and the sequence literally
  IS `T^n x` by induction over `seq_step`.
- **Updating the docs in the same commit as the axiom addition.**
  Otherwise iter-3 would re-discover the drift the freshness checker
  immediately flags. Adding the axiom and updating its consumers
  in lockstep keeps the briefing's reported numbers consistent.

## Proof patterns

- **Scaffold-with-named-axiom-and-retirement-plan.** Reusable for
  any Layer-N build target where a textbook result lacks Mathlib
  infrastructure. Structure: `axiom <name>_axiom : <statement>` +
  module docstring naming the retirement-plan LOC budget +
  registry entry in `MathLibDebt.lean::mathlibDebtItems` + sanity
  checks anchoring the carrier. Three iterations have used it now
  (s345 + s421 + s422).
- **Linearity discharge for `T 0 = 0`.** When proving an analytic
  property holds at zero, the seq-step obligation
  `T.toFun ⟨0, zero_mem⟩ = 0` reduces to `T.toFun.map_zero` from
  Mathlib's `LinearMap`. No simp lemma fires by default; the direct
  exact term is cleanest.

## Sorry status changes

None. Open sorry count unchanged at 3 (all paper-§8 permanent
admissions). Axiom count: 122 → 123 (+1 for Nelson axiom, registered
in mathlibDebtItems with named retirement plan).

## What we proved

Three sorry-free sanity check lemmas:
- `zero_isAnalyticVector` — every operator's zero vector is analytic
- `zero_mem_analyticVectorSet` — corollary
- `AnalyticOrbit.radius_pos'` — re-export of structure field

The principal Nelson statement is an axiom, not a theorem.

## What we advanced

- Charter Layer 1 build queue: "Analytic vectors, Nelson's theorem"
  line item now has a structural anchor in `AnalyticVector.lean`.
- mathlibDebtItems registry: +1 entry with full retirement plan.
- Doc-freshness: kept at 0 findings across all edits (live counts
  refreshed in the same commit as the axiom addition).

## Formalization insights

The recursion `T^n x` is the trickiest part of the analytic-vector
definition because Mathlib's `LinearPMap` does not carry an iterated-
domain construction. The clean workaround: define `T^n x` by orbit
data — a sequence `seq : ℕ → H` with `seq 0 = x` and `T (seq n) =
seq (n+1)`. Existence of this orbit data is what we need; the
sequence literally IS `T^n x` by induction. This sidesteps the
need for `iterDomain : ℕ → Submodule ℂ H` (a recursive Submodule
construction in dependent type theory).

The `series_summable` field uses `radius : ℝ` rather than `radius :
NNReal` because the formal series in Reed-Simon X.39 quantifies over
"some `t > 0`", and `radius_pos : 0 < radius` keeps the natural
positivity at the elaboration boundary while permitting `ℝ` for the
field-level operations.

## Literature

- **Nelson, *Analytic vectors*, Annals of Mathematics 70 (1959),
  572–615.** [doi:10.2307/1970331](https://doi.org/10.2307/1970331).
  The original paper introducing the analytic-vector criterion.
- **Reed & Simon, *Methods of Modern Mathematical Physics* Vol II,
  Theorem X.39 (Nelson's analytic-vector theorem).** Standard
  textbook treatment with the four-step proof sketched in
  AnalyticVector.lean's retirement plan.
- **Schmüdgen, *Unbounded Self-adjoint Operators on Hilbert Space*,
  Springer 2012, Ch. 7.** Modern treatment connecting analytic
  vectors to deficiency indices.

## In plain language
Picture a stretching rule that only works reliably on certain tame starting points, not on everything. Call a point tame if, when you apply the rule over and over (once, twice, three times...), the successive results grow slowly enough that a factorial-dampened running total of their sizes settles to a finite number — like a bouncing ball whose rebounds shrink fast enough that the total distance travelled is finite. This session built the bookkeeping structure for such tame points (the list of successive results, its shrink-rate guarantee, and its convergence radius) and stated, as a named not-yet-proven rule, Nelson's classic fact: if tame points are sprinkled densely everywhere, then the partial rule snaps into exactly one fully-defined, self-consistent completion.
Analogy confidence: 78/100

## How this connects

This iteration adds infrastructure for verifying Wightman's
positivity-of-energy axiom (charter Layer 9) and the OS reconstruction
Hamiltonian's self-adjointness (charter Layer 11). Both verifications
go through the same recipe: define the Hamiltonian on a convenient
dense core (smooth compactly-supported states or polynomial states),
prove symmetry on that core, exhibit a dense set of analytic vectors,
and apply Nelson's theorem to upgrade to essential self-adjointness.
The `AnalyticOrbit` orbit-data carrier is the load-bearing type the
later lifts will produce.

The s421 CybenkoLemma1 was a Layer 4-bridge build (multivariate
universal approximation). The s422 AnalyticVector is a Layer 1
build. Two consecutive iterations have followed the same scaffold-
then-discharge pattern in different layers — confirming the
template's portability.

## What should happen next

- Iter-3 candidate: another Layer 1 piece. Options listed in
  `docs/YANG-MILLS-CONSTRUCTION.md` §1: (a) `weighted_stepFun_L2_convergence`
  retirement (the closure of the unbounded spectral theorem the
  charter named first), (b) one-parameter unitary group infrastructure
  (the bounded analogue of the matrix exponential extended to
  unbounded), or (c) the operator-iterate machinery `iterDomain` /
  `iterApply` if a future call site needs explicit `T^n x` rather
  than orbit data.
- Future-session: discharge `nelson_analytic_vector_ess_self_adjoint_axiom`
  itself per the four-step retirement plan in this file's docstring.
  Estimated ~360 LOC; multi-session arc.
- Out of scope this session: applying Nelson's theorem to a specific
  Hamiltonian (e.g. free scalar field). That belongs in Layer 9
  / Layer 11.

## Session audit

- `lake build`: clean (8533 jobs, full project, 0 errors, all
  6 linters passed).
- 0 errors, 0 new sorrys, 0 retired sorrys.
- Net done count: 786 (unchanged).
- Open sorry count: 3 (unchanged; all paper-§8 permanent admissions).
- Axiom count: 122 → 123 (+1 for Nelson, registered in mathlibDebtItems).
- L2 mathlib-debt count: 30 → 31. Trust avg unchanged at 1.86.
- `check-doc-freshness.py`: clean after CLAUDE.md + README.md updates.

## Audience

What this iteration built: a structural anchor for the textbook
result that lifts a symmetric Hamiltonian on a dense core to a
self-adjoint operator on the full Hilbert space. The lift is
mathematical (Nelson 1959) and physical (it's the route Wightman's
positivity-of-energy axiom is verified for any concrete QFT). What
makes this Layer 1 work rather than Layer 9 work is the LEVEL: at
Layer 1 we name the abstract criterion (analytic vectors → essential
self-adjointness); at Layer 9 we apply it to the Yang-Mills
Hamiltonian. The two iterations stack vertically: name the criterion
once, apply it to many Hamiltonians. The s422 scaffold is the first
step.

The iteration also demonstrated the s422 axiom-with-retirement-plan
pattern is repeatable: 25 minutes from cold start to clean build,
~250 LOC, mathematically substantial (real Reed-Simon X.39 content),
and the retirement plan is concrete enough for a future session to
pick up. That repeatability is the point — autonomous-loop
iterations work best when each iteration produces a self-contained
build piece a later iteration can extend.

## Reference

- Commit: this iteration's commit (see git log).
- New file: `PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean`.
- Modified: `PhysProof/Axioms/MathLibDebt.lean`, `CLAUDE.md`, `README.md`.
- Charter: `docs/YANG-MILLS-CONSTRUCTION.md` §1 Layer 1.
- Template precedent: `PhysProof/Foundations/ComputableAnalysis/CybenkoLemma1.lean` (s421).
