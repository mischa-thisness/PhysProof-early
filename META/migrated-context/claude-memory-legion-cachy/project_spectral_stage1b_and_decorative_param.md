---
name: project_spectral_stage1b_and_decorative_param
description: "s739 — spectral Stage 1b LANDED (form → operator → bridge, axiom-clean); the 11 all-sets lint findings triaged, surfacing a DECORATIVE-PARAMETER defect on the Clay road that no detector catches"
metadata: 
  node_type: memory
  type: project
  originSessionId: 84623faf-a62d-46e2-91c5-eb1de96f3588
  modified: 2026-07-27T15:15:35.907Z
---

**s739 (2026-07-27, autonomous loop)** — two threads, both landed.

## Thread 1 — spectral general-case program, Stage 1b + 1c-prologue

`PhysProof/Analysis/SpectralTheory/RMKSpectralConstruction.lean` grew §6–§10
(+~545 code LOC, sorry-free, axiom closure = propext/Classical.choice/Quot.sound
only). Commits `ddcb87211`, `82ed19fd1`.

- §6 `diagMass` — s738's *measure* identities transferred to *mass* identities at
  a set (`congrArg (· S)` + `ENNReal.toReal_add/_mul`; `(c • μ) S` needs
  `ENNReal.smul_def` **then** `smul_eq_mul`).
- §7 `polarRe T S x y = ¼(μ_{x+y}(S) − μ_{x−y}(S))` — symmetry, zero laws,
  negation, full real homogeneity, unimodular invariance, **Jordan–von Neumann
  additivity**.
- §8 `spectralForm = polarRe x y + i·polarRe x ((−i)•y)` — full sesquilinearity,
  conj-symmetry, diagonal `= μ_x(S)`, bound `2‖x‖‖y‖`.
- §9 `specProj` via `InnerProductSpace.continuousLinearMapOfBilin` — self-adjoint,
  positive, `‖E(S)‖ ≤ 2`, **`E(∅)=0` and `E(ℝ)=I` (2 of 4 BorelPVM fields)**,
  finite additivity on disjoint measurables.
- §10 bridge `formIntegral_eq_inner : ∫ f dμ_{x,y} = ⟨x, f(T)y⟩` + calculus law
  `inner_cfc_mul_split : ⟨x,(fg)(T)y⟩ = ⟨f(T)x, g(T)y⟩`.

**Supersession NOT claimed** — certificate block says so in writing; the
`assert_uses_axiom_matching` control pair is deliberately withheld. Remaining:
multiplicativity (→ idempotence → OrthogonalProjection packaging), σ-additivity
in the strong topology, dyadic tie. **Next step is ONE named thing**: transport
`inner_cfc_mul_split` across the §10 bridge, then monotone-class from continuous
symbols to indicators. Est. 400–800 LOC.

**Three reusable patterns:**
- **One real kernel, read twice.** `Im B_S(x,y) = R_S(x, −i·y)` — the complex form
  is one real kernel evaluated at two arguments, not two constructions.
- **Conj symmetry from unimodular invariance.** `R_S(c•a,c•b)=R_S(a,b)` at `c=i`
  rotates `R_S(−i·x,y)` into `R_S(x,i·y)`. No measure theory in the step.
- **The homogeneity ladder IS the doubling identity → JvN collapses.** No
  rational-homogeneity induction, no continuity argument: the `t=2` rung is
  exactly what the two half-vector parallelogram instances need.

**Traps hit:** `le_or_lt` → **`le_or_gt`** (Mathlib 2026 drift);
`Complex.norm_mul_self_eq_normSq` is the norm↔normSq bridge (no
`normSq_eq_norm_sq'`); **`norm_le_of_forall_inner_le` does not exist** — build the
bound from `inner_self_eq_norm_mul_norm` + `RCLike.re_le_norm`; bound a bundled
map through `ContinuousLinearMap.opNorm_le_bound`, not `mkContinuous_norm_le`
(unification can't see through the `def`); rewriting `c` into `↑c.re + ↑c.im*I`
re-rewrites the `c` inside `c.re` — use a `∀ a b : ℝ` helper instead.

**Workflow that paid:** develop in a scratch file importing ONLY the target module
(1.5 s rebuilds vs ~40 s), migrate wholesale when green, delete. Probe the API
shape with 5 throwaway `example`s BEFORE writing the mathematics.

**PRE-REGISTERED PRICING TEST, first honest read (bank §6):** Stage 0 = 819 LOC
vs (i) 700–900 / (ii) 300–450 → **(i)**. Stage 1 ≈ 1,048 after 2 sessions vs
(i) 1,200–1,800 / (ii) 700–1,100, projected ~1,450–1,850 → **(i)**. The bank's own
"interface stages track (ii)" expectation is refuted. Risk-term selection missed a
**third** time (named risk = RMK API shape; actual friction = name drift only).

## Thread 2 — the 11 all-sets lint findings, triaged (commit `6f4a2249e`)

10/11 are transitive inheritance from the disclosed `ProjectionValuedMeasure`
root. The 11th direction produced the finding:

**`structure SpectralMeasure (T) (hsa) where pvm : ProjectionValuedMeasure H`
mentions `T` in NO field type — the operator parameter is DECORATIVE.** Same for
`JointSpectralMeasure`. Kernel-checked exhibits in
`SpectralGeneralCaseAudit.lean` §11: `spectralMeasure_param_decorative` (transport
between ARBITRARY self-adjoint operators, `rfl` both ways) and
`hasMassGap_param_decorative` (**closes by `Iff.rfl`** — the operator was never in
the statement).

**Consequence:** `constructive_yang_mills_existence_axiom` asserts a
`WightmanTheory` carrying *some* PVM with a gap, not that `energyMomentumOp 0`'s
spectrum has one. Nothing false is proved (it is an axiom), but it is **weaker
than the Clay statement it is named for**. Filed `prop-2026-07-27-001`; must be
decided WITH `prop-2026-07-23-002` (same represents-field design).

**Why the battery missed it:** `detect-phantom-enforcement.py` classifies every
`structure` as RIGID **by fiat**. Rigidity is about *unification*, not
*information* — a rigid former can carry a parameter occurring in none of its
fields. Logged as `pexp-739-01` with falsifier. See
[[project_rigor_detector_suite]].

**Triage pattern (reusable):** *a detector's verdict can be right and its
diagnosis wrong.* When a **transitive** detector fires on a **wrapper**, read the
wrapper's own fields before adopting the root's diagnosis — acting on the flag as
stated would have fixed the named defect and left the real one.

**Triage recorded in `TRIAGED_S739`, a SEPARATE dict from `KNOWN_LEGACY`** —
merging them would make the report read "nothing new here" about 11 unexamined
sites (the alarm-that-cannot-shut-up mode, hb-457). NEW → 0, gate passes,
self-test 5/5, so `prop-2026-07-24-001`'s precondition is met.

## Concurrency (3rd occurrence: s714 → s738 → s739)

A concurrent instance owned the SAME session number, built nine rigor detectors
(`e5af96cb7`), and took heartbeat **464** — I took 465. It swept my scratch file
into its commit via a broad `git add`, and pushed my Stage-1b commit *before* I
amended it, leaving the remote holding a commit my local history had rewritten.
**Fix = `git rebase origin/main` + drop the duplicate, NEVER force-push** (Level 4).
Stash the loop-telemetry files first (`rebase` refuses on unstaged changes).
Declined to extend its brand-new script — leave a live instance's files alone and
write down what you would have done. See [[project_concurrent_committer_main]],
[[feedback_worktree_merge_code_loss]].
