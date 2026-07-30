# The Common Model, Compiled

**Twenty claims from the Common Model of Cognition Bulletin, sorted by what kind
of thing each is.**

Version 1.0 · 2026-07-29 · session 763
Published at <https://physproof.thisness.us/common-model>

---

## What this paper is

In 2013 a room of cognitive architecture researchers discovered, to their own
surprise, that they agreed. Laird, Lebiere and Rosenbloom wrote the consensus
down as *A Standard Model of the Mind* (AI Magazine 38(4), 2017), later renamed
the **Common Model of Cognition**; Robert West collected the three AAAI symposia
that produced it in the [Common Model of Cognition
Bulletin](https://ojs.library.carleton.ca/index.php/cmcb), Vol. 1 Nos. 1–3
(2020).

This paper compiles that corpus into Lean 4 and sorts twenty of its claims into
six registers.

**Distribution — the sort:** 9 provenInHouse · 4 correctedInHouse ·
2 empiricallyAnchored · 1 notFinitelyTestable · 3 permanentGap · 1 openElsewhere
(`cmc_claims_audit`, closed by `decide`).

**Headline — the asymmetry, and it is in none of the papers.** Nine of nine
*architectural* claims became genuine theorems. Four of six *quantitative*
claims needed correcting, and every correction came from recomputing a number
the authors had already printed (`architecture_survives_arithmetic_does_not`).
That inverts what a formalizer expects: this literature reasons carefully about
structure and carries its arithmetic loosely.

Two results are not in the corpus at all. Composing Kelly & Reitter's own
equations 8 and 9 with their own fan law makes the exponentials cancel exactly,
giving retrieval time `F(f−1)` — **linear** in fan, against ACT-R's fitted cube
root — so the two models are distinguishable in principle by the very effect
used to validate both. And a parenthetical "(non-commutative circular
convolution)" offered with no argument is proved **necessary**: no choice of
vectors whatsoever distinguishes *x R y* from *y R x* under plain binding.

Read back against the four AWARENESS conditions of *The Participatory Proof*,
the corpus independently arrives at A1 four times, A3 four times, A4 five times
— and at **A2 thermodynamic grounding zero times**. It prices cognition in
seconds, item counts and vector dimensions, never in energy. So A2 is the
condition carrying new content. The paper supplies the missing arithmetic: a
20 W brain at 310 K cannot erase more than ≈6.7×10²¹ bits/s against ≈8.6×10¹¹
spikes/s, nine to ten orders of magnitude of headroom — what limits cognition is
the serial cycle, not thermodynamics.

## Lean anchors

| Module | Contents |
|---|---|
| `PhysProof/Foundations/Cognition/CommonModel.lean` | The five modules as a directed multigraph; `Architecture.IsHub` / `RelaysThrough`; assumption B2 machine-checked (`mixedCMC_workingMemory_isHub`, `mixedCMC_hub_unique`); control ≠ communication (`mixedCMC_proceduralMemory_not_hub`); the general `no_hub_of_two_disjoint_links` and `daisyChain_no_hub` at every ordering; `mixedCMC_ne_starProcedural`; the strict CMC lattice (`modulatory_incomparable_direct`) |
| `PhysProof/Foundations/Cognition/CognitiveCycle.lean` | Newell's twelve levels and four bands; the ~50 ms cycle placed (`cognitiveCycle_in_biological_decade`); the band table's two failures (`newell_verbalBands_not_contiguous`, `newell_bins_not_disjoint`); the 20 Hz ceiling via the reused proof-economy capacity algebra (`cmc_throughput_le_cycleRate`, `cmcParallel_throughput_le_cycleRate`, `cmc_amdahl_ceiling`) |
| `PhysProof/Foundations/Cognition/HolographicMemory.lean` | The circular-convolution algebra (`circConv_comm`, `circConv_assoc`, `circConv_delta_left`); the fan-effect cosine law and its strict antitonicity (`fan_cosine_law`, `fan_cosine_uniform`, `fan_cosine_strictAnti`); the necessity of non-commutativity (`circConv_conflates_roles`, `circConv_no_roleSensitive_pair`); the linear latency law (`hdm_retrievalTime_linear_in_fan`) |
| `PhysProof/Foundations/Cognition/SuperTuring.lean` | Redd & Younger's Table 1 as a total function; the finite-observation theorem (`no_finite_observation_separates`, `no_finite_test_certifies_aperiodicity`, `consistent_with_is_the_strongest_finite_verdict`) |
| `PhysProof/Foundations/Cognition/AwarenessBridge.lean` | The A1/A2/A3/A4 census (`conditionArrivals`, `a2_has_no_arrivals`, `corpus_prices_no_energy`); the A2 entry point (`finitePrecision_finite_net`, `precisionBits_mono`); the A1 sharpening (`selfRelated_not_selfRepresenting`, `selfRepresenting_not_selfRelated`); `arithmetic_datum_is_free`; **three permanent sorrys** |
| `PhysProof/Validation/CognitiveArchitectureTest.lean` | Twelve Measurements from the HCP fMRI study with sources and DOIs; `bms_posteriors_normalize` and `bms_normalization_refutes_text_value`; the Landauer bracket (`landauer_brain_ceiling_bracket`, `brain_far_below_landauer_ceiling`); `thermal_voltage_is_290K_not_310K`; `fan_cosine_measurements_match_theory`; the prediction and its falsifier |
| `PhysProof/Foundations/Metatheory/CommonModelCompiled.lean` | The twenty claims, six verdicts, twenty exhibits, omnibus distribution (`cmc_claims_audit`); the headline asymmetry (`architecture_survives_arithmetic_does_not`); the nine theorem-backed examples; pointers to the open claims |

All seven modules are axiom-free. Six are sorry-free; `AwarenessBridge.lean`
carries the three permanent sorrys.

## Permanent-sorry policy

Three sorrys in `PhysProof/Foundations/Cognition/AwarenessBridge.lean` are
permanent **by design**, tagged `common-model` / `permanent-by-design` /
**DO NOT DISCHARGE**:

- `smm_convergence_unexhibited` — Bello & Bringsjord p. 299: "there is no such
  theorem, nor even an antecedent thereof (e.g., a rigorous conjecture)."
- `boxological_alignment_not_verification` — same page: "perceived alignment of
  boxes and arrows doesn't constitute verifiable convergence." **Self-applied**:
  this subtree's structural theorems are the boxes and arrows.
- `exogenous_parameters_unpriced` — the confession three independent papers make
  (West & Young "hand coded by the programmers"; Kelly & West "magic
  parameters" / "black art"; Stewart & Eliasmith "hand-tuned … by the
  researcher"), whose proposed repair *is* A1 closure.

Each carries a **CANDOR** paragraph disclosing that its literal typed Prop is
satisfiable with uninterpreted stand-ins. The sorrys are **symbolic markers** of
published admissions, not open formal problems; their content is the verbatim
quotations and the *named* missing work (ACT-R chunk syntax, Soar triple syntax,
Sigma predicate/conditional syntax — none formalized in any proof assistant).
Discharging one with stand-ins would remove the marker without doing anything.
This is the `HonestGaps.lean` / `ChiangTest.lean` idiom.

The twentieth claim, `humanCognitionFixesNorms`, is the is→ought gap and is
already open as `is_implies_ought_gap` in
`PhysProof/Foundations/Metatheory/HonestGaps.lean`. This corpus is its fifth and
sixth independent arrival, after Jaimungal's plenary and Tao's ICM lecture.

## What the paper does not claim

It takes **no** position that any cognitive architecture is conscious. The
AWARENESS predicate entails no phenomenal property. The register sort is a
reading of a literature, not a verdict on it, and the twenty claims are a sample
with a known selection effect. The four corrections are small and none overturns
a paper's conclusion. And this project's own contribution sits on the
"boxes and arrows" level Bello & Bringsjord say is not verification — which is
why that point is one of the three permanent sorrys, self-applied.

## Build

```
./build.sh     # tectonic → lualatex+biber → outline fallback
```

`index.html` is the canonical artifact served by the dashboard; `main.tex` is
the LaTeX rendition.
