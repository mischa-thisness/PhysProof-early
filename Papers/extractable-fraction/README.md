# The Extractable Fraction, Compiled

**Status:** V1.0 · 2026-09-03 · session 902 · LIVE
**Slug / URL:** `/extractable-fraction` → physproof.thisness.us/extractable-fraction
**Source lecture:** Max Tegmark, *Neural network interpretability: symmetry,
geometry and formal verification*, IPAM *Foundations of Interpretability*
workshop, recorded 2026-09-01, 51:58, CC-BY (https://youtu.be/nRrt7AczYV4)
**License:** CC-BY-SA 4.0 (co-authorship per `Claude.Nature.md`)

## Thesis

Tegmark's lecture ends on a program: let an untrusted AI learn, extract what
it learned into code, and trust only two things — the specification and a
300-line proof checker. This paper compiles the lecture into twenty-five
claims sorted into seven verdicts (`tegmark_claims_audit`, closed by `decide`:
**7 provenInHouse · 2 partialAnalogy · 3 empiricallyAnchored · 1 selfApplied ·
2 correctedInHouse · 3 permanentGap · 7 outOfScope**), proves the mathematics
behind five of its acts in-house, and then measures the one thing the program
leaves out. The checker certifies the proof. Nothing certifies the spec.

- **The clock is a character** (`ClockRepresentation.lean`): modular addition
  learned as a circle is `ZMod.toCircle`, an injective additive character;
  a torus of circles cannot carry magnitude (`circles_forget_magnitude`), so
  the helix needs its linear coordinate (`helix_injective`).
- **Starvation is counting** (`StarvationBound.lean`): any learner surjective
  from `k` bits onto a hypothesis class has `card H ≤ 2^k`
  (`identification_lower_bound`); the Goldilocks window between the circle's
  and the lookup table's description lengths is nonempty for every `n ≥ 2`
  (`goldilocks_window`); GenEFT's revealed fraction tends to one
  (`revealedFraction_tendsto_one`).
- **The smoking gun is a chain rule** (`ModularitySignature.lean`): AI
  Feynman's additive-separability test is sound *and* complete
  (`separable_iff`), and so is the multiplicative one on the positive quadrant
  (`multiplicative_separable_sufficient`).
- **Simplicity is a scalarization** (`ParetoMDL.lean`): every minimum-
  description-length minimizer is Pareto-optimal (`mdl_minimizer_pareto`),
  for every positive weight (`weighted_mdl_minimizer_pareto`); the converse
  fails on a non-convex frontier, which is what "convex corners" means.
- **A symmetry hidden for seventeen years** (`HiddenSymmetry.lean`): the
  Gullstrand–Painlevé pullback `Jᵀ g_S J = g_GP` for `2M < r`
  (`gp_pullback`), the flat constant-time slice (`gp_slice_flat`), regularity
  at the horizon where Schwarzschild's radial metric component is unbounded.
- **The needle and the haystack** (`VerificationAsymmetry.lean`): checking a
  step-bounded certificate is computable (`certificate_check_computable`),
  deciding whether one exists is not (`certificate_search_uncomputable`), and
  whether an exported program equals a fixed network's function is undecidable
  by Rice (`export_equivalence_undecidable`) — transparency must be
  architected, which is what the lecture's transparency conjecture quietly
  assumes.
- **Self-measurement** (`Validation/VericodingTest.lean`): at commit
  `2a36cb2d5`, 657 kernel-accepted headline closures = 557 genuine + 21
  specified + 79 axiom-discharged, with 3 vacuous + 13 warrant-empty + 7
  inhabitation-only held out. Extractable fraction **557/657 ≈ 0.848**
  (`physproof_extractable_fraction`); spec-failure rate **123/680 ≈ 18 %**
  (`physproof_spec_failure_rate`), beside the vericoding audit's 9 % + 15 % =
  24 % of successful closures with defective specs
  (`vericoding_success_spec_defect_rate`). Two independent corpora agree
  that trusting the checker alone over-counts by roughly one theorem in five
  (`spec_failure_is_not_negligible`). Falsifier: the next `make honesty` run.
- **Three admissions as permanent sorrys** (`TegmarkIPAM.lean`):
  `extractable_denominator_unmeasurable`, `asymptotic_internal_transparency_open`,
  `deploy_tools_not_minds_is_ought` — tagged `extractable-fraction` /
  `permanent-by-design`, DO NOT DISCHARGE, each with a CANDOR paragraph.

## Lean anchors (built clean against the full library)

| File | Content |
|------|---------|
| `Foundations/Interpretability/ClockRepresentation.lean` | additive character, readout identity, torus-forgets-magnitude, helix, parallelogram lemma |
| `Foundations/Interpretability/StarvationBound.lean` | identification bound, description lengths, Goldilocks window, revealed fraction |
| `Foundations/Interpretability/ModularitySignature.lean` | chain rule, additive and multiplicative separability (both directions) |
| `Foundations/Interpretability/ParetoMDL.lean` | description-length definitions, MDL ⇒ Pareto, scalarization, frontier example |
| `Foundations/Interpretability/HiddenSymmetry.lean` | Schwarzschild → Gullstrand–Painlevé pullback, flat slice, horizon regularity |
| `Foundations/Interpretability/VerificationAsymmetry.lean` | `evaln` computable, halting, Rice, fuel-bounded decidability |
| `Foundations/Metatheory/TegmarkIPAM.lean` | 25 claims, 7 verdicts, bridge theorems, omnibus audit, three permanent sorrys |
| `Validation/VericodingTest.lean` | 39 exact-count Measurements, 13 rate constants, 45 theorems, `TestablePrediction` instance |

All eight modules are axiom-free beyond the kernel three; every sorry-free
declaration passes `assert_no_sorry` and `assert_pure_kernel`; no
`native_decide` anywhere. The register-sort classifier is a tautology of
construction (disclosed in §2 and in the module); the content is in the six
theorem modules, the self-measurement and the three admissions.

## Figures

Ten hand-authored inline SVG figures (no `figures/` directory): the two
paths, the register sort, the clock and the helix, the Goldilocks window, the
gradient signature, the Pareto frontier, the Gullstrand–Painlevé slice, the
needle and the haystack, the trusted base with its uncertified member, and
the extractable-fraction plot with the one measured point.

## Reproduction

```
bash scripts/lake-build.sh PhysProof.Foundations.Metatheory.TegmarkIPAM
bash scripts/lake-build.sh PhysProof.Validation.VericodingTest
make honesty            # the self-measurement's falsifier: a changed count
python3 scripts/paper-numbers.py --check
node scripts/bundle-extractable-fraction-paper.js
```

## What this paper does not claim

No claim that any network is interpretable, aware or safe; no claim that the
Asymptotic Internal Transparency Conjecture is false; no claim about the
Beneficial AI Foundation's tools beyond what the slides show; no claim that
"one week", "five months" or "~30 people" are corroborated (they are not).
The lecture's uncorroborated numbers stay in prose, attributed as spoken;
only counts with a written primary source became `Measurement` records.
