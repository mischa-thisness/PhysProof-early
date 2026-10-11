# Controlled physical evidence for information and memory

## What is experimentally established?

### Takeaway
**Recorded information has controllable physical consequences: using a measured state for timely feedback can change a particle's motion and free-energy balance, while resetting a physical bit has a measured work cost under specified conditions.** These are intervention experiments in information thermodynamics. They establish neither consciousness nor a thermodynamic moral objective.

### Cited Findings
- **Jun, Gavrilov and Bechhoefer (2014): intervention and control.** Investigators varied the barrier, tilt, and duration of a virtual double-well potential acting on a colloidal particle. The erasure protocol forces either initial well into one final well; the similar no-erasure control retains two possible final states. Work was inferred from particle trajectories and the calibrated time-dependent potential, using `W=∫∂tU dt`, rather than directly calorimeter-measured heat. Table I's asymptotic fits give full-erasure mean work `(0.71±0.03)kT`, versus `(0.05±0.03)kT` for no erasure. The former agrees with `kT ln2≈0.693kT`; the latter is near zero. This experimentally connects phase-space compression to irreversible work in this apparatus. The work floor concerns means; individual cycles can be below it. Conditions include thermal surroundings, an initially symmetric two-state memory, complete reset, and sufficiently slow operation for the extrapolation. [Primary paper, Figures 2–4, Eq. 2 and Table I](https://arxiv.org/pdf/1408.5089); [published DOI](https://doi.org/10.1103/PhysRevLett.113.190601).
- **Toyabe et al. (2010): intervention and measured response.** An electric field imposed a tilted periodic potential on a rotating bead dimer. Conditional potential switching used its measured angular position; investigators varied the measurement-to-switch delay. Short-delay feedback produced uphill motion; sufficiently delayed feedback produced downhill motion. Work was calculated from switching-induced potential changes, and free energy from the calibrated potential. At delay `1.1ms`, the reported excess free energy was `⟨ΔF−W⟩=0.062kBT` per cycle, with information `I=0.22` nats: efficiency `⟨ΔF−W⟩/(kBTI)=28%`. These are distinct quantities. No scalar uncertainty is printed beside that `0.062` result; figures show standard-deviation error bars across seven particles. Additional time-reversed protocols tested the generalized Jarzynski relation. The interpretation assumes negligible position-classification error and equilibration within wells between cycles. Energy comes from the thermal environment; the computer/controller consumes energy. [Primary paper, pages 2–4, Figures 3–4](https://arxiv.org/pdf/1009.5287v2); [published article](https://www.nature.com/articles/nphys1821).

### Inferences
- The intervention in Toyabe supports a causal statement about the **feedback protocol**: its timing changes the direction and energetics of particle motion. It is stronger evidence than a correlation between two measured biological signals.
- Combining these results supports physical information processing with measurable energetic constraints. It does not establish that every act of storage, recall, computation, or sensing necessarily dissipates `kT ln2`; the erasure result is narrower.
- For the original argument, these experiments anchor “memory” and “informative connection” in physical mechanisms. The passage from these mechanisms to suffering requires separate biological evidence; the passage to moral obligation requires an ethical premise.

### Gaps
- These studies do not manipulate lived meaning, moral goodness, “Spirit,” or “soul.” Applying those words to the demonstrated mechanisms is an operational interpretation, not a measured experimental result.
- A statistical falsifier for the proposed erasure mapping would be a replicated mean below the applicable bound after validating reset fidelity, state symmetry, correlations, temperature, calibration, and work accounting. This would challenge the empirical application before challenging a mathematical inequality.
- A feedback falsifier would be reproducible energy gains outside the applicable information-corrected balance after accounting for measurement errors and protocol work. Mere isolated low-work trajectories do not provide such a falsifier.

## What precisely does PhysProof certify?

### Takeaway
PhysProof cleanly verifies the corrected Jun unit conversion and the arithmetic relationship of its error interval to the Landauer floor. Its existing Toyabe benchmark has a documented quantity/units error, so the Toyabe primary paper is usable evidence but the current stored experimental theorem is not a faithful numerical certificate of that result.

### Cited Findings
- **Jun declaration → derivation → experiment:** `landauer_jun2014_asymptotic` encodes `1.024±0.043` in `kT ln2` units. `landauer_jun2014_encoding_matches_derived` proves that these literals approximate `0.71/ln2` and `0.03/ln2` to within `0.0005`. `landauer_jun2014_asymptotic_straddles_floor` proves that the interval `[0.981,1.067]` crosses 1. These certify conversion and compatibility of supplied data, not empirical truth or a universal lower bound. [Declaration](/home/mischa/projects/PhysProof/PhysProof/Validation/LandauerLadderTest.lean:255), [conversion theorem](/home/mischa/projects/PhysProof/PhysProof/Validation/LandauerLadderTest.lean:386), [interval theorem](/home/mischa/projects/PhysProof/PhysProof/Validation/LandauerLadderTest.lean:575).
- **Landauer premise:** `LandauerAccounted.real_bound` proves `kBT ln2≤Q` from a predicate already assuming the stronger rational-bracket accounting inequality. It supplies rigorous numerical bookkeeping; it is not a microscopic derivation of the physical law. [Predicate and theorem](/home/mischa/projects/PhysProof/PhysProof/Foundations/Awareness/Thermo.lean:175).
- **Toyabe defect:** `toyabe_info_engine_work_ratio` stores `0.28±0.04` as work divided by `kT`. The source's `0.28` is an efficiency; no `±0.04` is supported. The module explicitly records this defect. Consequently `toyabe_fraction_of_ceiling_matches_derived` proves correct arithmetic about a misidentified quantity, not a correct experimental efficiency bound. [Documented defect and record](/home/mischa/projects/PhysProof/PhysProof/Validation/InformationEngineTest.lean:225), [affected theorem](/home/mischa/projects/PhysProof/PhysProof/Validation/InformationEngineTest.lean:300).
- **Clean engine mathematics still available:** `szilard_ceiling_in_ln2_band` proves `ln2∈[0.692,0.694]`. The accompanying documentation explicitly says that the Sagawa–Ueda physical inequality is a cited premise; its statistical-mechanics derivation is absent from this module. [Exact scope](/home/mischa/projects/PhysProof/PhysProof/Validation/InformationEngineTest.lean:385).

### Inferences
- Use the primary Toyabe result and corrected Jun record in the strengthened argument. State that the numerical encoding defect is already documented; do not silently present the defective row as validation.
- A corrected Toyabe validation would separately encode `I`, `⟨ΔF−W⟩/kBT`, and efficiency, with source-supported uncertainties only. No repository modification is required to state the physically verified result accurately.

### Gaps
- Source inspection only; this strand ran no builds, changed no Lean files, and left the original report untouched. The mathematical derivations are distinct from empirical calibration and from the proposed ethical conclusion.
