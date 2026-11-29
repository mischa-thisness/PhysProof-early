---
name: project_false_axiom_class
description: "s650-s654 — a \"Mathlib-debt\" axiom can be FALSE; suspect class = universal operator-identities over dite-totalised UNBOUNDED operators (bounded ⟹ sound). 2 false (creation_adjoint, ccr) both now PROVEN domain-restricted; car was sound, now DISCHARGED s654 on ALL of lp². Class fully cleared on FockSpace free-field layer."
metadata: 
  node_type: memory
  type: project
  originSessionId: 82756601-f9da-4f90-b14a-171d30ba0a5e
---

**s650** — `creation_adjoint_axiom` (FockSpace.lean), the briefing's #1
"substantive retirement lead," was **FALSE as universally stated** and was
deleted, then replaced by a genuinely-proved domain-restricted
`creation_adjoint` (new lemmas `creationH_adjoint`, `fock_inner_eq_tsum`).
Genuine 714→715, axiom-discharged 77→76, no sorryAx. Full write-up:
`META/false-axiom-creation-adjoint-2026-06-13.md`; journal `session-650.md`.

**Why it was false.** `creation`/`annihilation` are unbounded operators
forced total by `if Memℓp then ⟨…⟩ else 0`. The file's own
`creationComponent_tprod_sq_decomp` proves the per-sector norm grows like
√(n+1)·‖f‖, so for a Φ∈lp² whose creation image isn't square-summable,
`creation Φ = 0` ⟹ `⟨a†Φ,Ψ⟩ = 0` while `⟨Φ,aΨ⟩ ≠ 0`. Counterexample
h=ℂ, f=1, Φₙ=v̂ₙ/(n+1). The fix was never a missing lemma — it was a
missing **domain hypothesis** (`Memℓp` on each operator's image; satisfied
by finite-particle states).

**Why:** an `axiom` is the blindest spot in the repo — no body for the
honest-count detectors, not an open sorry for triage, and asserted *true*.
"Retire axiom X" silently assumes X is true. The retirement pipeline can't
price "prove this is false," so it priced a tractable discharge.

**s651 — the sweep ran; the class is now bounded.** Aimed the same probe at
the two siblings. `ccr_axiom` (bosonic CCR) = SECOND false axiom, same
unbounded mechanism (both a†(g)Ψ and a(f)Ψ escape lp² → commutator 0 ≠ RHS);
removed, `ccr` restated on finite-particle domain (∃N,∀n≥N Ψ.1 n=0) as an
honest sorry. `car_axiom` (fermionic CAR) = SOUND, KEPT: fermionic ops
bounded by ‖f‖ uniformly (Pauli; `fermionicCreationComponent_bounded`, proven
s333), so the dite bad-branch is unreachable. **Sharpened heuristic: a
universal operator-identity axiom over a `dite…else 0`-totalised operator is
false IFF the operator is UNBOUNDED.** Bounded (fermionic/Pauli) ⟹ sound —
do NOT "correct" it (over-correcting a sound axiom = modesty-drift aimed at
axioms; the adversarial verifier proving car TRUE is what stopped it). Root
cause = commutator(+,unbounded) vs anticommutator(−,bounded) sign. Write-up:
`META/axiom-class-sweep-ccr-car-2026-06-13.md`; journal `session-651.md`.

**s653 — `ccr` is PROVEN (carry-forward #1 DONE).** `BoseFockSpace.ccr`
(bosonic CCR on the finite-particle domain) is now a genuine ~250-LOC theorem,
**no sorryAx** (axioms: propext/Classical/Quot.sound + the pre-existing sound
`bosonGramPerm_cons_laplace`). Genuine 714→715, open 21→20. Three layers:
algebraic sector CCR on `Sym[ℂ]ⁿ h` (the feared cancellation is an EXACT
`Fin.cons`/`succAbove` function equality via `Fin.succ_succAbove_succ` — NOT a
quotient permutation; extend off generators with `SymmetricPower.span_tprod_eq_top`
+ `LinearMap.ext_on`) → Hilbert-completion lift (`Completion.induction_on` +
continuity, the s650 `creationH_adjoint` template) → finite-particle Memℓp
assembly (finite support ⟹ Memℓp ⟹ good `dite` branch). Journal `session-653.md`.
The real cost was an instance diamond — see [[project_fockspace_instance_diamond]].

**s654 — `car` is DISCHARGED (carry-forward #1 DONE; the class is fully
cleared).** `FermiFockSpace.car` (fermionic CAR) is now a genuine theorem on
**ALL of F₋(h), no domain restriction** — the structural asymmetry with `ccr`
(which needs finite-particle): the boson is unbounded so the unrestricted claim
is FALSE; the fermion is uniformly ‖f‖-bounded (Pauli) so it holds everywhere.
The s239 `private axiom car_axiom` is deleted. Axiom trail `[propext,
Classical.choice, Quot.sound, fermionDualMapExt(_add/_smul/_ιMulti)]` — no
sorryAx, no car_axiom; the fermionDualMapExt family is pre-existing/sound/out of
the suspect class (inherited, like ccr inheriting bosonGramPerm_cons_laplace).
Mirrored the s653 ccr 3-layer template EXACTLY (`+`/`coe_add` for `−`/`coe_sub`),
the algebraic sector CAR (`car_sector_graded`) already proved. The ONE new
ingredient = **"bounded ⟹ Memℓp on all of lp²"**: uniform completion bound
(`fermionic{Creation,Annihilation}H_norm_le` via `Completion.induction_on` +
`memℓp_gen` + `Summable.of_nonneg_of_le` domination, tail via
`Summable.comp_injective (add_left_injective 1)`, squaring via
`Real.rpow_le_rpow`/`mul_rpow`; keep exponent as `(2:ENNReal).toReal` symbolic —
`ℝ≥0∞` notation is NOT open in FockSpace.lean). The norm-bound base case hit a
SECOND face of the instance diamond (norm flavor) — see
[[project_fockspace_instance_diamond]]. Journal `session-654.md`.
**Both halves of the free-field foundation are now honest theorems:** bosonic
CCR (finite-particle, s653) + fermionic CAR (all states, s654).

**Carry-forward (post-s654):** (1) extract the general "uniform per-sector bound
⟹ Memℓp on all lp²" lift as a reusable lemma parametric over the CLM family
(s653 open-Q2, now ripe — do it when a 2nd consumer appears: number operator /
field smearing). (2) Build the pre-attempt axiom gate (flag every axiom =
universal identity over a totalised operator; would've routed all 3 correctly).
(3) De-diamond decision now better-posed (2 faces, smul+norm; routes localized
+ cheap per use — propose, don't unilaterally refactor). Remaining FockSpace
axioms (`bosonGramPerm_cons_laplace`, `fermionDualMapExt*`) are combinatorial —
out of the suspect class.

**How to apply:** before pricing ANY axiom retirement, probe the *axiom's*
conclusion for a counterexample. Suspect class: universal operator-identity
over a `dite…else 0`-totalised operator. Check boundedness FIRST — bounded ⟹
likely sound (don't touch); unbounded ⟹ counterexample-probe. See
[[feedback_effort_protocol]], [[project_vacuous_existential_sorry_trap]] (the
sorry-side sibling), [[project_concurrent_committer_main]] (make end drops
the session's journal/SVG/heartbeat as "foreign" — path-scoped follow-up
commit needed).
