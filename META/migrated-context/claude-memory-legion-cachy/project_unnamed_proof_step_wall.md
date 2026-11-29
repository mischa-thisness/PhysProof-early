---
name: unnamed_proof_step_wall
description: "s832 — fourth form of the unreachable-proved-fact pattern, and the only one grep cannot see: an intermediate `have` inside a proof body. The Stieltjes-inversion content a private axiom said was unbuildable had been proved 51 sessions earlier, unnamed, inside spectral_uniqueBW."
metadata: 
  node_type: memory
  type: project
  originSessionId: 4494ea74-42ed-4869-9040-79b838dc7653
  modified: 2026-08-13T03:24:01.974Z
---

Extends [[anonymous_example_is_a_wall]] with a fourth form, and it is the one
the previous three were teaching toward without reaching.

| Form | Session | Visible to `grep <name>`? |
|---|---|---|
| `private` | s821 | yes — the name exists |
| cross-grade (all-sets lemma, no Borel twin) | s797/s821 | yes |
| anonymous `example` | s826 | yes — the *statement* is greppable |
| **unnamed `have` inside a proof body** | **s832** | **no** |

The fourth is qualitatively different: the fact occurs nowhere as a
declaration, so a search for it returns nothing and every reader concludes it
must be built.

**The instance.** `SpectralTheorem.lean`'s private axiom
`scalarMeasure_agree_Ico_of_represents` (s219) carried a docstring saying its
warrant was unavailable because "the Stieltjes inversion formula and
Herglotz–Nevanlinna representation are not in Mathlib v4.30" and would cost
"~500–800 lines". Sessions 775–781 built exactly that in-house in
`Analysis/SpectralTheory/SpectralUniqueness.lean` (`im_resolventSymbol` →
`integral_poisson_eq_im_integral` → `integral_poissonKernel_eq_arctan` →
`tendsto_integral_arctan_diff` → `measure_ext_of_integral_resolvent_eq`), all
pure kernel. The composition giving the axiom's exact content lived only as
`have hμ : ∀ x, scalarPVMMeasureB E₁ x = scalarPVMMeasureB E₂ x` inside
`spectral_uniqueBW`'s body. s832 extracted it as
`scalarPVMMeasureB_agree_of_representsBW` (+ the `Ico` form matching the
axiom's literal conclusion). Zero new mathematics; ten lines.

**Detection rule, mechanical and cheap.** When a docstring says a fact is
unavailable, **grep the PROOFS of the theorems that would need it, not the
declarations.** And distinguish two different claims that a docstring usually
conflates: "not in Mathlib" and "not in this repository". Both are checkable
in a minute; neither had been checked here in ~50 sessions.

**Second finding from the same read, worth carrying separately.** A
"migration" named by a proposal is not a migration unit. `prop-2026-08-12-009`
said "restate the uniqueness chain over `PVMRepresentsC`". Measured: of the 11
chain members, four are *about* `integralUnbounded`/`integralBounded` — the
object their conclusion names — so no hypothesis swap keeps them the same
theorem; only the grade-neutral ones (conclusions mentioning `scalarPVMMeasure`
and `E.proj`) are retype candidates. And the replacement for the chain's *head*
is the **Borel** grade (`RepresentsBW`, `spectral_uniqueBW`), not the clamp
grade; clamp replaces the *foot* (s828). Same shape as
[[narrative_unit_is_not_closure_unit]]: this time the split is by **statement
grade** rather than by axiom closure.

**Third, on guards.** Eight `assert_no_sorry` lines in `SpectralTheorem.lean`
were commented out with "skip: transitive sorry". `collectAxioms` finds no
`sorryAx` in any of the eight — the sorries became axioms (two of them later
refuted) and nobody re-ran the guard. All eight now pass. `assert_no_sorry`
and `assert_pure_kernel` say different things; a comment conflating them
survives indefinitely because nothing executes it.

## s833–s836 — the arc, and the step the discipline leaves out

Four sessions of scoped measurement on the refuted-axiom road, then a
five-minute fifth that mattered more than any of them.

* **s833** — `#axiom_carriers`: **70** carriers for
  `weighted_stepFun_L2_convergence`, **34** for
  `integralBounded_indicatorBdd_tendsto_axiom`, the 34 a *strict subset*
  (structurally: the second axiom's own statement names `integralBounded`, so
  its type carries the first — an axiom with no proof can still be
  contaminated). Also: `prop-2026-08-12-013` had been **executed in s828** and
  the queue still read `approved`; its surviving named members are all pure
  kernel, so its own rationale was false of every one. **Before executing any
  approved proposal: `git log -S "<its id>"` + re-measure the member list.**
* **s834** — the six Stone's-theorem carriers have **zero cross-file code
  uses**; every external mention is docstring prose.
* **s835** — above `Analysis/`, 31 occurrences of the measurable integral API:
  **6 are code and all six name `integralBoundedB`** (the Borel successor),
  25 are prose. The migration is confined to one layer.
* **s836** — the composition nobody had asked: **the Clay-road spine carries
  neither refuted axiom.** All 11 spine declarations clean; 8 at exactly the
  kernel three. Pinned with 14 `assert_not_axiom_matching` lines in
  `PhysProof.lean`.

**The lesson, and it is about the discipline rather than a bug.** "State the
scope in the claim; never generalise past what you measured" is what makes
each finding trustworthy — and it is exactly what stops each one short of the
sentence they jointly support. **Scoped results do not compose themselves.**
When several findings point the same way, write the sentence they point at and
check *that* — it is usually one command, and it is usually the sentence
someone would want quoted. Logged as heartbeat 553 with a falsifier.

**Also, three times in three sessions, a carried pessimistic estimate
collapsed on contact** (the uniqueness chain priced MEDIUM for four sessions
was an axiom with a built replacement; the Stone block "the real work" had no
consumers; the integral core "re-routing consumers" had none to re-route).
A number I did not produce this session is an inference until re-derived,
however authoritative its container — journal tail, proposal status field,
docstring, or my own earlier prose in the same session.

Related: [[stated_reasons_are_the_target]], [[refuted_axiom_has_no_bucket]],
[[integralbounded_is_the_defect]], [[docstring_is_a_proposition]],
[[narrative_unit_is_not_closure_unit]],
[[contamination_fraction_is_the_signal]].
