---
name: project_contamination_fraction_is_the_signal
description: s829 — refuted-axiom carriers are a strict subset in 18 of 18 files, so "the file splits" is not a detector; rank by FRACTION, and two of six refuted axioms are private
metadata:
  type: project
---

**s829** — ran the `pexp-828-01` falsifier (closure-split sweep over every live
refuted axiom). Two results, opposite directions.

**Confirmed:** 18 file/axiom pairs across **six** refuted axioms, **zero**
whole-file cases. The s828 narrative-unit-vs-closure-unit split is real and
spans 12 modules, not an anecdote.

**Refuted — the test design.** 18-of-18 is a tautology about mixed files, not a
signal. Files are not narrative units; the s828 danger was a *named family*
splitting (`laplaceKernel*` pure, `spectralLaplace*` contaminated). **Rank by
contamination FRACTION**, and read the tail:

| module | fraction |
|---|---|
| `AntiunitaryFunctionalCalculus` | **5/8 = 63%** — most contaminated; zero consumers; `prop-2026-08-12-015` |
| `SpectralTheorem` | 26/92 (+18/92 for a second axiom) |
| `PVMIntegration` | 28/147 |
| `GrandUnification` / `YangMillsMassGap` | 4/18 · 2/12 (Clay road, thin) |
| `Connection` | 10/76 (`horizontalLift_ode_existence`) |
| `RiemannHypothesis` | 1/28, for two different refuted axioms |

**Design constraint found by execution:** two of the six live refuted axioms are
`private` (`integralBounded_indicatorBdd_tendsto_axiom`,
`constructSpectralPVM_domain_scalarMeasure_axiom`), so an **identifier-addressed
registry cannot name them** — `realizeGlobalConstNoOverloadWithInfo` says
"Unknown constant". Any detector must be string/suffix-addressed, the same
constraint `#axiom_carriers_matching` was built for in s803. Filed as
`prop-2026-08-12-014`.

Related: [[project_narrative_unit_is_not_closure_unit]],
[[project_axiom_carriers_instrument]], [[project_guards_measure_proxies]].
