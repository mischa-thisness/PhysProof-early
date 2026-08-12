# Session 807 — 2026-08-11

## Goal

Close the two ingredients s806 left named between the second-moment collapse
and a live contradiction, at the user's explicit direction ("finish the
assembly in DiagonalOperatorMaximal.lean").

**Outcome:** both closed, the composite proved, the live derivation run — and
the `#print axioms` closure refused the headline I was about to write. What is
established is a **three-axiom joint inconsistency**, not one false axiom.

## What we proved

- **`maxDomain_natCast_ne_top`** and **`diagOpMax_natCast_domain_ne_top`** — `diagOpMax (fun k => (k:ℝ))` is a self-adjoint operator whose domain is a *proper* subspace of `ℓ²`, built from `domWitness k = 1/(k+1)`: square-summable by the `p`-series, while `k·w k = k/(k+1) → 1` so its image is not
- **`domWitness_memℓp`** and **`natMul_domWitness_not_memℓp`** — the two halves of that witness, each axiom-free and guarded
- **`constructSpectralPVM_domain_scalarMeasure_axiom_yields_false`** — the axiom plus any self-adjoint operator with proper domain gives `False`; the ψ-pushforward reduction that s806 recorded as open is `rfl` pointwise
- **`exists_selfAdjoint_proper_domain_yields_false`** — the public consequence, discharging the private axiom inside its own module so downstream callers need neither the axiom's name nor a new import

## What we advanced but didn't complete

- **Which of the three axioms is at fault is not settled.** The closure names `constructSpectralPVM_domain_scalarMeasure_axiom`, `spectralPVM_exists_axiom` and `nelson_analytic_vector_ess_self_adjoint_axiom`. The collapse argument points hard at the first, but the derivation uses all three and the record says so.
- **The Nelson dependency is droppable in principle.** It enters only through `diagOpMax_isSelfAdjoint`; a Nelson-free self-adjointness proof for the diagonal maximal operator would narrow the closure to two. Not attempted.
- **The live `False` is not landed, deliberately.** It lives in `META/spectral-inconsistency-s807.md` with its reproduction, per the s801 precedent that refutations ship in hypothesis form.

## What worked / what didn't

- **Reading the definition instead of trusting yesterday's diagnosis.** `pushforwardPVM` sets `proj := fun S => E_B.proj (ψ ⁻¹' S)`, so the reduction s806 called an open question is `rfl` *pointwise*; the `whnf` timeout came from forcing it through the whole structure, proofs included. I had written a property of my route into a docstring, a commit message and a report as a property of the mathematics
- **Filing the proposal is what made me keep looking.** Writing "here are the only two ways out" was uncomfortable enough to re-examine, and the third route — discharge the private axiom inside its own module, export the consequence — appeared about forty minutes later. It needs no import into the spectral core and de-privatises nothing, so `prop-2026-08-12-003` was withdrawn with the reason attached rather than left open
- **Letting `#print axioms` overrule the narrative.** I was ready to write "fourth false axiom". The closure named three, so the claim became "these three are jointly inconsistent", which is weaker, more precise, and the only thing actually checked
- **What did not work: my earlier visibility diagnosis.** I reported `maxDomain` and `mem_maxDomain` as `private` and generalised that into a third instance of a "private is the ceiling" pattern. They are public, in `PhysProof.UnboundedOperator`; I had searched `PhysProof.maxDomain` and read the unknown-identifier error as a visibility fact. The other two instances were real; this one was mine, and it was already in a commit message and a META note when I found it
- **What did not work at first: the `Memℓp` route.** `exact?` timed out with the whole project imported and the p-series lemma was not in the module's closure; `import Mathlib.Analysis.PSeries` plus naming `Real.summable_one_div_nat_pow` explicitly was the fix

## Proof patterns discovered

- **A defeq claim has a cost as well as a truth value, and only one reads off the page.** "Definitionally equal" and "closes by `exact`" are different claims; forcing an identity at structure level drags every proof field through `whnf`, while the same identity at field level is `rfl`. When a composite times out, try the pointwise form before recording the fact as open
- **Discharge a private axiom inside its own module and export the consequence.** This is the general escape from "the refutation needs the axiom, the axiom is private, the witness is downstream": no import inversion, nothing de-privatised, and the axiom stays honestly visible in the exported theorem's closure. Strictly better than either option I had proposed
- **A joint inconsistency is a property of a set, not of a member.** `#print axioms` on a derived `False` names everything the derivation used, and the temptation is to attribute the fault to the one your argument was aimed at. The honest headline is the set; the suspected member belongs in the next sentence, with its evidence
- **Refutations ship in hypothesis form; live instantiations ship in probes.** A bare `theorem : False` makes every honesty guard downstream gameable by one `.elim`. The environment being already inconsistent does not make arming it free

## Difficulty calibration

- `maxDomain_natCast_ne_top`: rated unknown-hard after s806's failed attempt, actually straightforward — the obstacle had been a namespace error of mine, not the `lp` API
- `domWitness_memℓp`: rated three lines, actually five plus one import — `Real.summable_one_div_nat_pow` was not in the module's closure
- the ψ-pushforward reduction: rated open (s806), actually `rfl` — the worst calibration miss of the run, and it was mine to make
- `exists_selfAdjoint_proper_domain_yields_false`: rated blocked on an architecture decision, actually four lines — the decision dissolved once the right route appeared

## Literature

- **M. Reed & B. Simon (1980)**, *Methods of Modern Mathematical Physics I*, rev. ed., Academic Press, ISBN 0-12-585050-6 — §VIII.3 for the bounded transform whose ψ does the squeezing, Thm VIII.4 for the energy identity the axiom transcribes.
- **K. Schmüdgen (2012)**, *Unbounded Self-adjoint Operators on Hilbert Space*, GTM 265, Springer, [doi:10.1007/978-94-007-4753-1](https://doi.org/10.1007/978-94-007-4753-1) — Thm 5.8, the second-moment characterisation, and §1.3 for multiplication operators and their maximal domains.
- **E. Nelson (1959)**, *Analytic vectors*, Ann. of Math. 70, 572–615, [doi:10.2307/1970331](https://doi.org/10.2307/1970331) — the third axiom in the closure, reached through `diagOpMax_isSelfAdjoint`.

## Formalization insights

The `#print axioms` line did work that no amount of care in prose would have done. I had the sentence ready — "fourth false axiom on the spectral road" — and the closure came back with three names. Two of them were not in my story: one because `constructSpectralPVM` is *defined* through `spectralPVM`, and one because self-adjointness came via Nelson. Neither is a surprise on reflection; both were invisible while I was writing the narrative forward from the argument rather than backward from the certificate.

That is the second time in two sessions the same instrument corrected me — the carrier gate caught my own declarations in s804 because I let it run instead of pre-empting it. There is a pattern worth naming: the checks are most useful exactly when I am confident, because that is when I stop looking, and the certificate does not.

## In plain language

An assumption in the library says which vectors an operator is allowed to act on. It says it by adding up contributions from bins labelled by whole numbers — but the bins are filled through a funnel that squeezes the entire number line into the stretch between −1 and 1. Only two bins can ever get anything, one of them is multiplied by zero, and the other never changes. So the assumption says: *every* operator acts on *everything*.

Multiplication by `k` does not. The vector `1/(k+1)` is small enough to live in the space, and multiplying it by `k` gives something that never settles down. So the assumption is contradicted.

The careful part is what the machine reported afterwards. It listed three assumptions used, not one. So what was shown is that the three cannot all be right together — not which of them is wrong. Three struts under a shelf that cannot hold: the arrangement is refuted; the bent strut is not yet identified.

Analogy confidence: 88/100

## How this connects to the mass gap

Charter Layer 1 again, and this is now the fourth defect found in the same construction. The spectral-theorem road carries `weighted_stepFun_L2_convergence` (false, s800), `integralBounded_indicatorBdd_tendsto_axiom` (false, s803), the all-sets grade making `spectralPVM_exists_axiom` independent of ZFC (s805), and now a joint inconsistency involving the domain characterisation. Every one traces to the same design decision — an integer grid, or an all-sets quantifier, standing where a Borel measure-theoretic object was meant. The clamp/Borel migration is not cleanup; it is the repair.

## What should happen next

1. **Narrow the closure.** A Nelson-free proof that `diagOpMax lam` is self-adjoint would drop the derivation to two axioms and sharpen the attribution.
2. **Decide the fault.** With two axioms it becomes worth asking which to keep; today's evidence favours retiring the domain characterisation, since its right-hand side is provably contentless.
3. **`pexp-807-01` recheck (~s811)** — do closures that exceed their narrative usually carry droppable surplus, or load-bearing surplus?
4. **For Mischa:** `prop-2026-08-08-006` first, then `-005` (116 carriers, two axioms, one migration), `-003`, `-001`, `-002`, `prop-2026-08-12-002`, and the Cloudflare Workers token. `prop-2026-08-12-003` was withdrawn today.

## Open questions

- Is a joint inconsistency even the kind of thing that *has* a culprit before someone chooses which axiom to keep? The struts analogy breaks here and I do not think the question is purely rhetorical.
- Three of the four spectral defects were found by pointing an existing instrument somewhere new rather than by building anything. What else is already built and unaimed?

## Sorry status changes

None. Nine new theorems across two modules; no `sorry` opened or closed.

## Session audit

Four module builds and three full builds (8680 jobs, exit 0). Every new declaration's axiom closure printed and recorded; all guarded with `assert_no_sorry`. One import added (`Mathlib.Analysis.PSeries`). One proposal withdrawn with reason.

## Files modified

```
PhysProof/Analysis/UnboundedOperator/DiagonalOperatorMaximal.lean  + witness, domain-properness, 4 guards, 1 import
PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean          + composite refutation + public consequence, 2 guards
META/spectral-inconsistency-s807.md                                + the live derivation, unlanded by design
META/domain-witness-s807.md                                        ~ corrected: the private-visibility claim was wrong
.proposals.json                                                    ~ prop-2026-08-12-003 withdrawn
```

## Activity log highlights

- `proved maxDomain_natCast_ne_top` — a self-adjoint operator that does not act on everything
- `counterexample constructSpectralPVM_domain_scalarMeasure_axiom` — three-axiom joint inconsistency, no `sorryAx`
- heartbeat 534 — the closure refused the sentence I was about to write
