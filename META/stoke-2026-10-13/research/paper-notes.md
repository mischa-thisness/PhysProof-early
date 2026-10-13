# Stochastic superoptimization: source audit and transfer

## What does the source establish?

### Takeaway

The 2013 paper supplies an engineering architecture for heuristic discovery with exact semantic validation. Its central transfer to PhysProof is a separation between the search objective and the acceptance obligation. [Paper, §§3–5](https://theory.stanford.edu/~aiken/publications/papers/asplos13.pdf)

### Cited findings

- Pages 3–4, Eqs. 2–12: a Boltzmann objective combines mismatch and performance; inexpensive test execution guides candidates; sample-perfect candidates invoke a validator; failures refine tests. [Paper](https://theory.stanford.edu/~aiken/publications/papers/asplos13.pdf)
- Pages 5–7, §§4.4–4.7: random-start synthesis prioritizes correctness, followed by optimization; partial-output signals can help or mislead. [Paper](https://theory.stanford.edu/~aiken/publications/papers/asplos13.pdf)
- Pages 8–10, §§5.2–6.3: validation restricts stack addressing and abstracts 64-bit multiplication/division; 40 dual-core machines receive 30-minute budgets per phase; three synthesis cases fail; loops are optimized only in fragments. [Paper](https://theory.stanford.edu/~aiken/publications/papers/asplos13.pdf)
- Page 1, Fig. 1 reports a 1.6× Montgomery-kernel improvement over the compared GCC output. This is a historical benchmark result, not a reproduced PhysProof measurement. [Paper](https://theory.stanford.edu/~aiken/publications/papers/asplos13.pdf)

### Inferences

- A candidate generator need not be sound if every retained result passes a sound certificate check. Conversely, improving a numerical score cannot establish validity.
- Changing the test suite changes the energy landscape. A stationary-distribution theorem for fixed cost cannot automatically apply to an adaptive counterexample-guided process.
- Exact functional equivalence and measured speedup are separate obligations. A theorem about instruction count is not a theorem about hardware time.
- Optimizing a finite, bounded candidate family does not solve unrestricted shortest-program search or unrestricted program equivalence.

### Gaps

- No original STOKE binary, x86 semantics, SMT implementation, benchmark, or proposal distribution was reproduced here.
- The paper does not supply a Lean certificate, global-optimality certificate, mixing-time guarantee, or physics derivation.
- The symmetry asserted for the four practical proposal mechanisms has not been independently verified against implementation. Any formal Metropolis statement must name symmetry as a premise or prove it for the actual sampler.

## Which printed details require correction?

### Takeaway

The author-hosted errata corrects two equations and a SIMD example. Those corrections are part of the integration source, rather than discoveries to claim for PhysProof. [Official errata](https://theory.stanford.edu/~aiken/publications/papers/asplos_13_errata.txt)

### Cited findings

- Eq. 6 (PDF p.3) and the intermediate expression in Eq. 14 (p.6) require a cost difference instead of a quotient. Fig. 13 requires `pmulld` and `paddd`. The reference immediately preceding Eq. 4 is also corrected. [Official errata](https://theory.stanford.edu/~aiken/publications/papers/asplos_13_errata.txt)

### Inferences

- From positive weights `w(x)=exp(-β·c(x))`, the ratio is `w(y)/w(x)=exp(-β·(c(y)-c(x)))`. For a symmetric proposal kernel, acceptance is the minimum of one and this ratio.
- At `β=1`, old cost 2 and new cost 1, the printed quotient gives `exp(-1/2)<1`; the corrected rule accepts with probability one. This is an inexpensive negative control against a consequential transcription error.
- Eq. 14's terminal threshold, `c(new) < c(old) - log(u)/β`, is consistent with the correction when `β>0` and `0<u<1`. Safe early rejection additionally requires a genuine lower bound on the remaining candidate cost.
- The Fig. 13 example should not be advertised as verified IEEE floating-point SAXPY: its displayed C signature is integer-valued and the corrected operations use integer lanes.

### Gaps

- There is no author response or new external communication. The audit uses the existing public errata and the retrieved PDF only.
- Correcting the formula does not establish that the original executable had the same typo; the executable was not inspected.

## What transfers to the existing project?

### Takeaway

PhysProof already has an unusually strong application example: a 19-instruction detector agrees with an older 102-instruction detector on encoded spectra, with explicit failures outside that domain. The new contribution should automate and certify bounded search around such interfaces, without attributing the pre-existing result to STOKE. [ShortGapDetector](../../../PhysProof/Foundations/ItFromBit/ShortGapDetector.lean)

### Cited findings

- `tinyGapDetector_correct_on_encodings`, `tinyGapDetector_agrees_on_encodings`, `tinyGapDetector_differs_off_image_fuel`, `flatCount_tinyGapDetector`, and `flatCount_gapDetectorUnaryAST` are present at the audited base; the shorter program was found by hand and the encoding carries the membership computation. [Source](../../../PhysProof/Foundations/ItFromBit/ShortGapDetector.lean)
- `bfFuelBoundedAgree_zero_of_ne_nil` establishes a timeout false-positive hazard for equality-based acceptance. [Source](../../../PhysProof/Foundations/Interpretability/FuelBoundedAgreeBF.lean)
- `sound_filter_erases_base_rate` separates accepted correctness from generator efficiency. [Source](../../../PhysProof/Foundations/ProofEconomy/FilterPrecision.lean)
- `goodhart_decoupling` supplies an existing warning about proxy optimization. [Source](../../../PhysProof/Foundations/ProofEconomy/Goodhart.lean)
- `weighted_mdl_minimizer_pareto` already supplies the scalarization/Pareto relationship. [Source](../../../PhysProof/Foundations/Interpretability/ParetoMDL.lean)
- `Kc_not_computable` and `KT_computable` separate unrestricted description-length problems from a specific computable fuel-bounded measure. [Source](../../../PhysProof/Foundations/AlgorithmicInfo/KolmogorovUncomputable.lean)
- `gibbsMeasure_isProbability` concerns a normalized measure over compact physical configuration spaces. Its exponential weighting has the same algebraic form as a search weight, but its semantics are different. [Source](../../../PhysProof/Physics/QFT/Constructive/WilsonGibbsMeasure.lean)
- The 2017 followup explicitly separates bounded verification for counterexample generation from sound verification for final loop equivalence, and identifies overfitting when only the fastest test-passing candidate is retained. [Followup, pp.1–4](https://theory.stanford.edu/~aiken/publications/papers/asplos17.pdf)

### Inferences

- Freeze the specification, admissible input domain, interpreter, and resource accounting before running search; include all four in receipts.
- Require successful output, not equality of two timeout results. A finite exhaustive validator is exact only for the recorded finite domain and semantics.
- Keep an independently validated incumbent while the stochastic chain visits wrong programs. Prove that every incumbent remains correct and its declared cost never worsens for every proposal stream; randomness need not appear in that proof.
- Log failed proposals and validation costs. Perfect retained-output correctness tells us little about search productivity.
- A Boltzmann-shaped search is a useful mathematical bridge to statistical mechanics. Search temperature is a tunable algorithm parameter; it is not measured temperature, thermodynamic energy, or evidence for Yang–Mills or AWARENESS.

### Gaps

- Repository mapping is source inspection at base `f965fdf8438e21d9178a0a6d2ea298c49b904fdf`; this research worker did not independently rebuild those existing declarations.
- Integration-specific theorem and executable results must be linked to their actual source and receipts after implementation; projected results must not be reported as tested.
