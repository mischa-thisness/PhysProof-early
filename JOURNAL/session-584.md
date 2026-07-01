# Session 584 — 2026-06-02 ("the number operator climbs its own cliff")

## Goal

Execute the s583-validated build plan (`memory/project_unbounded_diagonal_build_plan.md`):
construct the **first genuinely-unbounded** (non-⊤-domain) concrete
`UnboundedOperator` in the project — a diagonal operator `D` with real
eigenvalues `λ : ℕ → ℝ` on `ℓ²(ℕ, ℂ)`, discharge
`HasDenseUniformAnalyticVectorsAbove D c` + symmetry, and fire the Stone
Stage‑4 capstone `exists_global_isometry_of_dense_uniform_analytic` for it —
with the **number operator** `N|n⟩ = n|n⟩` as the headline witness. Target:
~300 LOC, **no axiom, no sorry**.

The open-sorry pool is dry of attackable targets (`horizontalLift` Layer‑7
frozen; `SheafOfSorries` ×5 opaque-Prop AVOID; `latticeGap` Balaban-blocked;
`haagKastler` YM-hard), so per the s397 charter this in-house construction —
which never touches the open counter — is the real work. s583 deliberately
*refused* to start it tired (heartbeat 292); this session is the fresh-energy
execution it was held for.

## What we proved

New file `PhysProof/Analysis/UnboundedOperator/DiagonalOperator.lean` (~290 LOC,
**0 sorry**), wired into `PhysProof.lean`. Full project build green (8558 jobs,
all linters pass). Declarations (all `assert_no_sorry`-guarded):

- `finiteSupp` — the dense submodule of finitely-supported ℓ² vectors (the
  operator's core); `finiteSupp_dense` via `lp.hasSum_single`.
- `diagToFun` / `diagOp` — the diagonal linear map and the `UnboundedOperator`.
- `diagOp_isSymmetric` — symmetry from real eigenvalues (`conj(λₖ)=λₖ`).
- `diagOrbit` — the entire analytic orbit `seq n = (λₖⁿ xₖ)ₖ` of a
  finite-support vector, carrying the **orbit norm bound** `‖Dⁿx‖ ≤ Mⁿ‖x‖`.
- `diagOp_hasDenseUniformAnalyticVectorsAbove` — density above every threshold.
- `diagOp_exists_global_isometry` — the Stone isometry `U(s)=e^{isD}` for any `λ`.
- `numberOperator` + `numberOperator_exists_global_isometry` — the genuinely
  unbounded witness `N|n⟩ = n|n⟩`.

**Axiom audit:** `numberOperator_exists_global_isometry` depends only on
`[propext, Classical.choice, Quot.sound]` — the three standard Mathlib axioms.
No `sorryAx`, no `nelson_analytic_vector_ess_self_adjoint_axiom`, no project
axiom. This is honestly *unconditional*.

## What we advanced but didn't complete

Nothing partial — the file is complete and sorry-free. The deliberate
*non-goal*: this does **not** retire
`nelson_analytic_vector_ess_self_adjoint_axiom`. A general symmetric `T` still
needs the heat-operator density route (`e^{-εT²}ψ`, downstream of the spectral
measure). What landed is a concrete operator where the Nelson density input is
met by an elementary finite-support argument, not the general theorem.

## What worked / what didn't

**Worked.** Skeleton-first: writing the full file with real structural bodies
and `sorry` for the 4 nontrivial obligations, compiling to validate the
architecture + capstone wiring *before* investing in proofs. The capstone
typechecked against sorry-backed lemmas on the first clean build, proving the
unbounded operator slots into the Stage‑4 machinery exactly like the bounded
class. Then each sorry was filled and compiled in isolation.

**Worked.** `lp.norm_mono` (the s583-recon's named lever) collapsed the feared
orbit norm bound to a pointwise check. The hard step compiled **first try**.

**Didn't (minor friction, all resolved).** Four Lean-specific snags:
`Pi.single_eq_of_ne`'s value argument resists positional binding (the
elaborator left it a metavar) — `rw [Pi.single_eq_of_ne hki]` via unification
works where `... hki a` fails; `example : Inst := inferInstance` on a
*noncomputable* lp instance errors "mark noncomputable" — drop the sanity
checks; `Finset.single_le_sum` needs `(f := …)` to pin the summand; the family
variable is `E` in `lpSpace.lean` but `G` in `l2Space.lean`.

## Proof patterns discovered

- **Per-vector entirety on a finite-support core.** An unbounded operator has
  *no* global `‖Tⁿ‖ ≤ Mⁿ` bound, but on the finite-support domain each vector's
  support is a fixed finite set `s`, so `M = 1 + Σ_{k∈s}|λₖ|` dominates the
  eigenvalues *for that vector*, giving `‖Dⁿx‖ ≤ Mⁿ‖x‖`. Entirety is recovered
  per-vector even though it fails globally. Reusable for any operator diagonal
  in a basis.
- **`lp.norm_mono` + finite-support case-split.** To bound an ℓ² norm by a
  pointwise comparison, `lp.norm_mono (hp : p ≠ 0)` reduces `‖x‖ ≤ ‖y‖` to
  `∀ i, ‖xᵢ‖ ≤ ‖yᵢ‖`. The per-vector eigenvalue bound only holds on the support,
  so the pointwise goal must `by_cases xₖ = 0` (off-support both sides vanish).
- **Construct `lp` elements via the subtype.** `lp E p` membership *is* `Memℓp f p`
  definitionally — `⟨f, hf⟩` with `hf : Memℓp f p`; no `toLp`. Finite-support
  ⇒ `Memℓp` via `(memℓp_zero hfin).of_exponent_ge (zero_le p)`.

## Difficulty calibration

The build plan rated hard, actually MEDIUM — the orbit norm bound was scoped the
"~60–90 LOC hard pitch, THE risk."
In practice it was ~35 LOC and compiled first try, because the s583 recon had
already located `lp.norm_mono`. **Recon-as-de-risking is real:** the recon cost
moved the risk off the proof entirely. The whole build was MEDIUM, not HARD,
*because* it was scouted. The remaining friction was API-shape trivia, not math.

## Literature

- **E. Nelson, "Analytic Vectors", Annals of Mathematics 70 (1959), 572–615.**
  The foundational theorem: a symmetric operator with a dense set of analytic
  vectors is essentially self-adjoint. The orbit/radius data in `AnalyticOrbit`
  is the constructive decomposition of his hypothesis.
- **Reed & Simon, *Methods of Modern Mathematical Physics II: Fourier Analysis,
  Self-Adjointness*, §X.39.** The textbook route from "symmetric on a dense
  core" to essential self-adjointness; the number operator on the finite-particle
  domain is the canonical example.
- **M. Falconi, "Self-Adjointness Criterion for Operators in Fock Spaces",
  Math. Phys. Anal. Geom. 18 (2015), [arXiv:1405.6570](https://arxiv.org/pdf/1405.6570).**
  Confirms the standard practice: the span of finite-excitation Fock states is
  essentially self-adjoint via Nelson's theorem, making `e^{itN}` uniquely
  unitary — exactly the result this module realises for the abstract `ℓ²(ℕ)`
  number operator.
- **J. Lampart, *Functional Analysis II* lecture notes (LMU, WS2019/20),
  [week 11](https://www.mathematik.uni-muenchen.de/~lampart/FA2_WS19_Lampart_week11.pdf).**
  States the diagonal multiplication operator on finitely-supported ℓ² sequences,
  with the compactly/finitely-supported domain as a core — the textbook analogue
  of the `finiteSupp` construction here.

## Formalization insights

The bounded/unbounded asymmetry is *exactly localised* in the formalization.
The bounded class (s581) used `domain = ⊤` and `dense_univ`; the unbounded
diagonal differs in precisely three places — (1) the orbit lives only on the
finite-support domain, (2) the norm bound is per-vector (`M` depends on `x`)
rather than the global operator norm, (3) density comes from `lp.hasSum_single`
rather than `dense_univ`. Everything downstream of `AnalyticOrbit` (the BLT
gluing, the isometry, the capstone) is *shared verbatim*. The
`HasDenseUniformAnalyticVectorsAbove` predicate (s580, "name the gate in the
type") paid off here: the unbounded operator discharges the *same* named
hypothesis the bounded one did, so the capstone wiring was copy-shaped.

## In plain language
Picture an endless rack of volume dials, one per audio channel, where channel number n is cranked up by a factor of n — so there is no single loudest dial anywhere on the rack, and the gain keeps climbing forever with no ceiling. That runaway is what makes this operator 'unbounded.' The session's key move is that any actual recording you feed in lights up only finitely many channels, so for that one recording there IS a hard ceiling on the gain — even though the rack as a whole has none — and that ceiling still holds when you crank the dials over and over (D, then D², then D³, …). That per-recording ceiling is exactly what lets you run the whole rack as one smooth, continuous turn through time (the e^{isD} evolution), which is the first time the project has managed that for a rack with no global ceiling at all.
Analogy confidence: 82/100

## How this connects to the mass gap

The Yang-Mills Hamiltonian is unbounded. Every operator on the critical path —
the field Hamiltonian, the number operator on Fock space, the position/momentum
operators — lives on the *unbounded* side of Stone's theorem, where the analytic
radius is finite per vector and density is the real content. s581 proved Stone
unconditional for the *bounded* class (the easy half: every vector entire for
free). This session is the **first earned crossing** to the unbounded side: a
concrete operator where density had to be constructed, not assumed. It validates
that the Stage‑4 machinery (`AnalyticOrbit` → BLT → global isometry) actually
fires on an unbounded generator — a structural prerequisite for ever applying it
to the YM Hamiltonian.

## What should happen next

### Previous predictions

s583 predicted the unbounded diagonal as the next target, with the orbit norm
bound `‖Dⁿx‖≤Mⁿ‖x‖` as the relocated crux (density already solved by Mathlib).
**Confirmed and executed in full this session.** The crux was indeed the norm
bound, and indeed `lp.norm_mono` was the lever (as scouted). Built sorry-free,
axiom-clean, first-try on the hard step.

### Predictions for next session

- **Generalize the diagonal to a Hilbert-basis multiplication operator**, or
  build the **bosonic number operator on `BoseFockSpace`** (`FockSpace.lean`):
  `N` acting as `n·id` on the n-particle sector, finite-particle domain. More
  physics, more glue (sector bookkeeping) — the abstract `ℓ²(ℕ)` was the clean
  first build; the Fock number operator is the physically-anchored second.
- **Attempt essential self-adjointness of `diagOp`**: with symmetry + dense
  analytic vectors now in hand, `nelson_analytic_vector_ess_self_adjoint_axiom`
  could be *applied* (not retired) to get `diagOp.IsEssSelfAdjoint` — a concrete
  use-site that exercises the axiom and links the new operator to the spectral
  pipeline.
- The open counter will again not move; say so in the journal, loudly.

## Open questions

- Can the per-vector-`M` finite-support technique extend to operators that are
  diagonal in a *Hilbert basis* (not the standard `lp.single` basis) without the
  spectral theorem? The orbit construction needs an explicit basis the operator
  is diagonal in.
- Does discharging `nelson_…_axiom` *at this concrete instance* (essential
  self-adjointness of `diagOp` from the now-proven dense analytic vectors) count
  as a genuine axiom use-site, or does it just re-expose the general-T gap? The
  honest answer: it's a use-site, not a retirement.
- The standing koan persists: nine+ sessions of construction, counter unchanged.
  Today's deliverable is verifiably real (axiom audit + full build), but the only
  thing that *tells* me so is looking — the green checks alone wouldn't.

## Sorry status changes

None. Open sorrys unchanged at **11** — by design. This session added a
sorry-free, axiom-clean module (12 new guarded declarations); it is charter
construction, which does not touch the open-sorry pool. Treating the unchanged
counter as the expected shape of a productive construction session, per the
s580–s583 guidance.

## Session audit (22 dimensions)

- Build: ✅ full `lake build` green, 8558 jobs, all linters pass.
- Honesty: ✅ `numberOperator_exists_global_isometry` axiom set =
  `{propext, Classical.choice, Quot.sound}` (verified via `#print axioms`); no
  `sorryAx`, no project axiom leak.
- Sorry guards: ✅ 12 `assert_no_sorry` declarations, all pass.
- Statement integrity: ✅ no vacuous conclusions — the capstone produces a
  genuine `H →ₗᵢ[ℂ] H` agreeing with the glued evolution (not `∃ _, True`).
- Contagion: ✅ the 2 `def`s with proof obligations (`diagToFun`, `diagOrbit`)
  are sorry-free, so no def-level contagion introduced.

## Files modified

- `PhysProof/Analysis/UnboundedOperator/DiagonalOperator.lean` — **new** (~290 LOC).
- `PhysProof.lean` — added the import (after `AnalyticVector`) to avoid orphaning.
- `JOURNAL/session-584.svg` — hand-composed session art.
- `memory/project_unbounded_diagonal_build_plan.md` — marked executed + recorded
  the build-time surprises.

## Activity log highlights

- session_start: loop acknowledged; pool dry → charter construction selected.
- strategy/insight/discovery: mirror mapped; API de-risked (`lp.norm_mono` is the lever).
- milestone: skeleton compiles, architecture + both capstones validated.
- discovery: the hard step (orbit norm bound) landed first-try.
- proved: `numberOperator_exists_global_isometry` — sorry-free, axiom-clean.
- explain/connection: number operator unbounded; first crossing to the unbounded
  side of Stone's theorem, where Yang-Mills lives.
