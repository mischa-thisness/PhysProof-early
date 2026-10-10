## Repository coverage and evidence quality

The research supports five new observations, four certificate families, and a queue of experiments whose mathematical connection still needs work. The most informative addition is a failed approximation: two hydrogen transitions cannot both fit any common inverse-square spectral scale. That negative result belongs in the unified theorem alongside successful comparisons because it identifies a quantitative residual that a refined spectrum must explain.

The survey produced **64 freshly reviewed declaration-to-experiment mapping rows**, covering targeted re-audits and candidates. It separately preserves **472 inherited findings that were not all reverified**. Neither count denotes independent experiments. The recorded repository baseline, `d558cd5f9`, contains 672 Lean files and 15,536 source declarations; those source-scan totals include mathematical infrastructure and are neither an elaborated kernel census nor a sensible experimental-coverage denominator. The [reviewed ledger](/home/mischa/.codex/worktrees/experimental-validation-expansion/PhysProof/META/experimental-validation-2026-10-09/research/reviewed-ledger.jsonl), [domain map](/home/mischa/.codex/worktrees/experimental-validation-expansion/PhysProof/META/experimental-validation-2026-10-09/research/domain-map.md), and [repository inventory](/home/mischa/.codex/worktrees/experimental-validation-expansion/PhysProof/META/experimental-validation-2026-10-09/research/repository-inventory.json) retain the scope needed to interpret them.

Each evidence record answers: what source was inspected, what observable was estimated, which mathematical statement predicts it, and which physical assumptions connect apparatus to that statement. Primary measurements with fitted estimators, inferred parameters, compilations, lattice computations, laboratory analogues, exact definitions and unsupported proposals must remain distinguishable. A full-paper transcription can be reliable while its detector model remains unproved; a formally checked comparison can use an incorrectly transcribed width.

Every mapping should therefore retain declaration → experiment → derivation → falsifier → citation, together with uncertainty convention, calibration dependence and remaining obligations. The JCGM framework explicitly treats measurement models and uncertainty propagation; deterministic interval arithmetic addresses only part of that framework. [JCGM publications](https://www.bipm.org/en/committees/jc/jcgm/publications).

The source implementation described below is present in the isolated checkout, but final compilation, refreshed counts and live dashboard verification remain pending.

## Experiments derived from axioms and proofs

The derivation concerns an observable constraint. The experimental value remains an external input whose source and interpretation must be checked independently. The five selected observations yield four certificate families because the two Mermin records share one mathematical development.

| Declaration and observation | Derived comparison and discriminating result | Source and uncertainty |
|---|---|---|
| `FiniteMerminModel.abs_correlation_le_two`; Erven M = 2.77 ± 0.08 | Normalized finite mixtures of deterministic local ±1 responses satisfy absolute correlation ≤ 2. Every prediction misses [2.69, 2.85]; the concrete Pauli operator has norm 4. | Primary value verified; one standard deviation from Poisson counting. [Erven](https://arxiv.org/abs/1309.1379). |
| Same finite-model theorem; Hamel M = 3.04 ± 0.10 | Every such classical prediction misses [2.94, 3.14]. The encoded interval lies in the witness window (2, 4]. | Primary reported width verified; the paper describes a ten-standard-deviation violation. [Hamel](https://arxiv.org/abs/1404.7131). |
| `FiniteIntensityModel.one_le_g2`; Somaschi QD3 g²(0) = 0.0028 ± 0.0012 | Weighted variance gives g² ≥ 1 for the stated finite classical intensity models with positive mean. Every modeled ratio misses [0.0016, 0.0040]. | Primary fitted photon-correlation result; coverage convention unknown. [Somaschi](https://arxiv.org/abs/1510.06499). |
| `williams2017_excludes_three_state_rates`; fitted capacity 1.665 ± 0.018 bits per transmitted polarization qubit | Exact logarithm bounds put [1.647, 1.683] above log₂3 and below log₂4 = 2; every rate ≤ log₂3 misses it. | Primary channel fit verified; reported uncertainty convention unknown. [Williams](https://arxiv.org/abs/1609.00713). |
| `hydrogen2026_excludes_real_scale`; Maisenbacher 2S–6P centroid 730,690,248,610,790 ± 480 Hz | The leading transition ratio is 8/27. No real common scale puts this transition and the stored 1S–2S transition inside both intervals. | Primary centroid verified; combined statistical/systematic one-standard-deviation uncertainty. [Maisenbacher](https://arxiv.org/html/2602.14980v1). |

The Mermin and intensity premises have explicit witnesses. An all-plus local assignment reaches M = 2; steady unit intensity reaches g² = 1. For hydrogen, one scale fits the first centroid exactly, so the second transition supplies the contradiction. These checks establish that the exclusions carry mathematical information rather than exploit impossible hypotheses. The [Mermin](/home/mischa/.codex/worktrees/experimental-validation-expansion/PhysProof/PhysProof/Validation/QuantumInfo/MerminCorpusTest.lean), [antibunching](/home/mischa/.codex/worktrees/experimental-validation-expansion/PhysProof/PhysProof/Validation/QuantumInfo/AntibunchingSourceTest.lean), [coding](/home/mischa/.codex/worktrees/experimental-validation-expansion/PhysProof/PhysProof/Validation/QuantumInfo/SuperdenseCapacityTest.lean), and [hydrogen](/home/mischa/.codex/worktrees/experimental-validation-expansion/PhysProof/PhysProof/Validation/ParticlePhysics/Hydrogen2026Test.lean) modules expose the assumptions and constituent proofs.

The current Mermin theorem covers setting-independent finite mixtures; extending it to general measurable hidden variables requires a reduction to deterministic response assignments. Relating the Pauli norm to the experimental state additionally needs an expectation theorem and source-specific outcome and setting conventions. Erven addresses locality and freedom of choice while retaining fair sampling. Hamel's separate Svetlichny measurement concerns genuine tripartite nonlocality and must not lend that stronger interpretation to its Mermin result. [Erven](https://arxiv.org/abs/1309.1379), [Hamel](https://arxiv.org/abs/1404.7131).

For Somaschi, the supplementary method fits several double-exponential coincidence peaks over a dark-count baseline. Peak areas provide the estimator; Poisson noise, power fluctuations and optical-parameter errors contribute to its uncertainty. The coverage level remains unknown. A photodetection theorem must still connect those counts to the intensity moments used in the finite inequality. The ideal one-photon value zero is a reference, not a first-principles prediction of the device's residual impurity. [Somaschi supplementary methods](https://media.springernature.com/original/springer-static/esm/art%3A10.1038%2Fnphoton.2016.23/MediaObjects/41566_2016_BFnphoton201623_MOESM3_ESM.pdf).

Williams estimates capacity by optimizing mutual information over fitted conditional probabilities, including accidental coincidences. Time-polarization hyperentanglement supplies additional resources. The formal logarithms are coding references: their ordering does not derive a resource-restricted physical capacity no-go theorem. A future channel model must specify allowed resources, conditional detection probabilities, mutual information and its optimization before interpreting the bound operationally. The fitted capacity also differs from demonstrated transmission throughput. [Williams](https://arxiv.org/abs/1609.00713).

Acceptance tests for the next quantum bridges should exercise their new content.

- A Mermin expectation development needs a concrete normalized state and a verified convention map to the experimental settings.
- An intensity extension needs a nontrivial detector model that explains when peak-area normalization estimates the second moment, rather than simply assuming that equality as the entire result.
- A communication extension needs a finite channel for which the optimization can actually be evaluated, with resource restrictions stated before comparison.

These tests make the missing mathematics reviewable.

## Experiments that inform and challenge the proofs

### Exact exclusion and statistical rejection

Hensen's second Bell experiment reports S = 2.35 ± 0.18, placing the entire quoted interval above two. Its conventional analysis nevertheless gives p = 0.029, while the analysis allowing memory and imperfect randomness gives p = 0.061. These are compatible conclusions under different statistical assumptions. An interval theorem therefore supplies no automatic significance threshold. The source's sampling model and inferential procedure must accompany any statistical rejection claim. [Hensen](https://arxiv.org/abs/1603.05705).

There is a further distinction within the formal comparisons. A datum whose interval is not contained in a rival band can still overlap that band. The new universal exclusions prove that every modeled prediction misses the encoded interval, which is stronger. Dashboard “refutation” counts must reveal which predicate was registered; they cannot silently become a count of physical theories experimentally falsified. A stronger mathematical predicate still leaves apparatus applicability and uncertainty coverage to be justified.

### Leading approximations and precision evidence

Hydrogen turns the desired experiment-to-proof feedback into a specific next theorem. The stored Matveev 2013 1S–2S centroid is 2,466,061,413,187,018 ± 11 Hz; Maisenbacher uses the distinct Parthey 2011 input in its own inference. The formal exclusion uses the stored Matveev interval. [Matveev](https://journals.aps.org/prl/abstract/10.1103/PhysRevLett.110.230801), [Maisenbacher](https://arxiv.org/html/2602.14980v1).

The leading model gives ν₁₂ = 3R/4 and ν₂₆ = 2R/9, forcing their ratio to 8/27. The new centroid exceeds the prediction based on the stored first transition by about 5.385444266 GHz; even the nearest encoded endpoints remain about 5.385443783 GHz apart. Varying R cannot eliminate this residual. The result concerns the leading spectrum, whose omitted relativistic, recoil, radiative and finite-size terms are indispensable at this accuracy. The source's external Standard Model calculation has not been reproduced by the repository. [Maisenbacher](https://arxiv.org/html/2602.14980v1).

Define ν₁₂ = 3R/4 + δ₁₂ and ν₂₆ = 2R/9 + δ₂₆, then prove ν₂₆ − 8ν₁₂/27 = δ₂₆ − 8δ₁₂/27. The data then constrain that combination; subsequent physics must derive its terms and bound its remainder. Preserve the current failed comparison as a regression case. Grinin's 1S–3S result offers another useful transition, but its extracted Rydberg constant and proton radius share spectral and QED inputs and cannot count again as independent validation of the same inference. [Grinin](https://www.agpohl.physik.uni-mainz.de/files/2022/01/Science_2020_Grinin.pdf).

M87 illustrates the limitation of a broad successful band. The pooled emission-ring median is 43.3 μas with asymmetric 68% interval [40.2, 44.8]. The repository's fixed geometric expression is approximately 39.49, outside that interval, whereas [38, 46] contains it. This establishes envelope compatibility. Connecting the image estimator and emitting ring to a geometric shadow requires emission, inclination and calibration assumptions; the point mismatch alone does not refute Kerr geometry. M87 remains queued until that map is specified. [EHT analysis, Table 12](https://www.osti.gov/servlets/purl/2468682).

### Correct arithmetic and incorrect transcription

Barreiro's measured capacity is **1.630 ± 0.006**; **1.64 ± 0.02** is a separate imperfection-model prediction. The inherited record used the measured central value with the model's width. Both intervals satisfy the logarithmic ordering, so compilation cannot expose the source error. The applied repair synchronizes the literal, annotation, analyzer explanation, interval endpoints and derivation trail, and adds a direct comparison with the derived logarithms. Its targeted wrapper build passed. This source-correct repair concerns one existing observation, separate from the five additions; full integration remains pending. [Barreiro](https://arxiv.org/pdf/1009.5128).

This example makes independent provenance review essential. A source hash can detect a changed input but cannot establish that the unchanged input was transcribed correctly. Conversely, a corrected citation cannot authenticate an unsupported numerical uncertainty. The inherited superconducting ratio, brain power datum, flux-quantization uncertainty and string-tension attribution remain in the source repair queue. None is certified repaired by this report.

## A single theorem incorporating experimental validation

`unified_validation_expanded` retains its three generated registries and CHSH certificate while adding the four new families:

```lean
(UnifiedValidation ∧ CHSHPredictionCertificate) ∧
MerminExpansionCertificate ∧ AntibunchingSourceCertificate ∧
SuperdenseCapacityCertificate ∧ Hydrogen2026Certificate
```

The [aggregate source](/home/mischa/.codex/worktrees/experimental-validation-expansion/PhysProof/PhysProof/Validation/Unified.lean) makes the components inspectable. Its `assert_no_sorry` and `assert_pure_kernel` guards need execution in the final build before they establish the current checkout's status. Conjunction introduction retains the constituent results; it creates neither another independent observation nor a derivation of every registered band from physical axioms. Baseline registered witness closures included 0 of 133 project axioms; a fresh census is pending. This records an open axiom-to-observable dependency gap. The finite-model exclusions still have substantive content from their explicit definitions and inhabited hypotheses.

The aggregate's proper claim is that the encoded comparisons and model exclusions follow under their declared mathematical conditions. Measurements, physical applicability and statistical interpretation remain external. Each constituent should link to an authored trail giving its law, prediction, source input, observable bridge and falsifier. The [validation trails](/home/mischa/.codex/worktrees/experimental-validation-expansion/PhysProof/data/validation-trails.json) should distinguish unreviewed provenance from an unproved theorem and keep actual kernel axiom closure separate from dashboard dependency metadata.

The observation type should retain dataset identity, calibration inputs, covariance, asymmetric bounds, one-sided limits and unknown coverage. Source corrections should invalidate the affected reviewed trail until both numbers and dependent comparisons are checked. This would let later statistical certificates reuse explicit meanings rather than infer them from prose.

Completeness has two bounded tests: a generator can include every eligible declaration at a particular commit, and a research census can cover a defined repository corpus. The larger aspiration needs a versioned external experiment catalogue and inclusion criteria. Neither finite check establishes that every relevant experiment or physical regime is represented. **Completeness across all known physics remains open.**

## Remaining scope across known physics

The following research connections span the repository's physical domains; they are not audited kernel dependencies or completed new validations. Each candidate needs a forward model that can fail against the source's observable under specified conditions.

| Domain and repository connection | Inspected evidence | Missing derivation and applicable challenge |
|---|---|---|
| Equivalence principle; `ClausiusOnAllHorizons` is only an indirect lead | MICROSCOPE η(Ti,Pt) = (−1.5 ± 2.3 statistical ± 1.5 systematic) × 10⁻¹⁵. [Primary result](https://arxiv.org/abs/2209.15487). | Derive differential acceleration from an explicit action or equivalence premise, then model the accelerometer. A supported nonzero η would challenge that scoped model; agreement alone does not derive a horizon-thermodynamics premise. |
| Strong-field gravity; pulsar comparison families | Double Pulsar observed/GR gravitational-wave-emission ratio 0.999963(63). [Primary timing analysis](https://arxiv.org/abs/2112.06795). | Derive timing with kinematic corrections, mass inference and nuisance parameters; compare the resulting likelihood to observations. |
| Electroweak running; `weinbergAngle_running` | Qweak proton weak charge 0.0719 ± 0.0045. [Primary result](https://arxiv.org/abs/1905.08283). | Match parity asymmetry to weak charge using hadronic and radiative corrections before testing the running-angle prediction. |
| Neutrino sector; `NeutrinoTest` | Daya Bay sin²(2θ₁₃) = 0.0851 ± 0.0024. [Final analysis](https://arxiv.org/abs/2211.14988). | Derive PMNS probabilities and detector energy/baseline response; nonzero mixing alone does not establish CP violation or absolute masses. |
| Higgs sector; `higgsVev_derived` | ATLAS κV = 1.035 ± 0.031, κF = 0.95 ± 0.05, 39% correlation. [Primary fit](https://arxiv.org/abs/2207.00092). | Preserve the fit's sign and invisible-decay assumptions; compare a derived joint prediction with the correlated fit. |
| Atomic spectra; reduced-mass and oscillator approximations | H–D isotope shift 670,994,334,606(15) Hz; CO fitted constants imply a quadratic-truncation spacing ratio about 0.9875997752. [Isotope shift](https://journals.aps.org/prl/abstract/10.1103/PhysRevLett.104.233001), [NIST CO](https://webbook.nist.gov/cgi/cbook.cgi?ID=C630080&Mask=1000). | Source mass inputs and recoil/nuclear corrections; bound omitted molecular terms. CO covariance is unreported and must remain unknown. |
| Condensed matter; `bcsGapRatio_mem_band` | Townsend–Sutton gap energies include Nb 3.05 ± 0.05 and Sn 1.15 ± 0.06 meV. [Primary abstract](https://doi.org/10.1103/PhysRev.128.591). | Supply matched critical temperatures and weak-coupling assumptions before deriving 2Δ/kBTc. These values do not authenticate a universal measured 3.53 ± 0.02 ratio. |
| Information thermodynamics; information-work bounds | Toyabe reports mean ΔF − W = 0.062 kBT; 28% is conversion efficiency. [Primary experiment](https://arxiv.org/abs/1009.5287). | Derive the feedback inequality with explicit information, reservoirs and averaging. No numerical uncertainty was recovered for the headline value. |

One-sided limits provide further tests. Super-K finds no significant proton-decay signal and reports partial-lifetime bounds τ/B(e⁺π⁰) > 2.4 × 10³⁴ years and τ/B(μ⁺π⁰) > 1.6 × 10³⁴ years at 90% confidence. Connecting these to `protonLifetime_from_gut` requires branching fractions, operator and matrix-element assumptions, detector efficiency and background. [Super-K](https://arxiv.org/abs/2010.16098).

The corrected GWTC-3 limit is m_g ≤ 2.42 × 10⁻²³ eV/c² at 90% credibility within a modified-propagation waveform model. This posterior upper limit is compatible with zero; it cannot establish exact masslessness for `graviton_massless_consistent_with_bound`. These surveyed connections are not additional implemented observations. [GWTC-3, corrected v3](https://arxiv.org/abs/2112.06861v3).

### Erasure work and correlated quantum systems

Jun's asymptotic mean full-erasure work is 0.71 ± 0.03 kT, obtained by fitting finite-duration cycles. Fluctuating trajectories below kT ln2, or an interval crossing that floor, do not refute the ensemble law. Aimet's quantum simulator instead tests an identity involving entropy, mutual information and relative entropy; correlated or nonthermal initial states alter the applicable terms. Its 68% bootstrap intervals describe reconstructed quantities in that experiment. The next theorem must state initial conditions, work versus heat, reservoir accounting, feedback and averaging before comparing either experiment. [Jun](https://arxiv.org/abs/1408.5089), [Aimet](https://www.nature.com/articles/s41567-025-02930-9).

### Lattice spectra and continuum existence

The inspected pure-SU(3) scalar-glueball/string-tension ratio is 3.405(21), below the inherited lower band 3.5 even at three quoted errors. It calls for a comparison using a single action, scale convention and continuum extrapolation, with computational evidence labeled explicitly. Full-QCD hadron calculations additionally use quark masses and scale-setting inputs; they cannot be interchanged with pure Yang–Mills spectra. These numerical results guide approximation targets without constructing a continuum Wightman theory or discharging its mass-gap obligation. [SU(3) spectrum](https://arxiv.org/abs/2007.06422), [BMW hadron masses](https://arxiv.org/abs/0906.3599).

Metrology and analogue experiments require equally explicit roles. CODATA constants are correlated adjustment outputs using theory and measurements; recycled calibration inputs do not create independent confirmations. SI defining constants are exact unit definitions. A Bose-gas Hawking analogue concerns phonons in the apparatus and cannot alone establish astrophysical emission. [CODATA 2022](https://arxiv.org/abs/2409.03787), [BIPM SI brochure](https://www.bipm.org/en/publications/si-brochure), [Hawking analogue](https://arxiv.org/abs/1510.00621).

The unfinished range also includes nuclear interactions, classical electromagnetic response, cosmological inference and open-system dynamics. Existing measurements in those areas should enter through the same discipline: name the forward prediction, establish its dependence on physical assumptions, record source-specific calibration and uncertainty, and identify the observations that could discriminate it. Mathematical existence claims may remain experimentally indirect even when their consequences receive increasingly precise support. No amount of numerical catalogue growth substitutes for a missing constructive theorem.

AWARENESS/cognition and cyclic cosmology remain explicit empirical gaps in the [domain map](/home/mischa/.codex/worktrees/experimental-validation-expansion/PhysProof/META/experimental-validation-2026-10-09/research/domain-map.md). The A2 rate ceiling assumes power and temperature values plus an information–energy inequality; the [source audit](/home/mischa/.codex/worktrees/experimental-validation-expansion/PhysProof/META/experimental-validation-2026-10-09/research/notes/repo-awareness-scope.md) records those premises. The inspected brain-power paper estimates about 516 kcal/day, or 25 W, from neuronal scaling and supplies no ± 2 W uncertainty. It does not authenticate the queued 20 ± 2 W datum, and no surveyed result validates the broader cognition architecture. [Herculano-Houzel](https://museufaraday.ist.utl.pt/HistTecnology/Neurons%20pnas.1201895109.pdf).

## Dashboard statistics and integration queue

Integration status recorded at **2026-10-10T01:27:41+00:00** remains provisional. The following catalogue totals were regenerated after the applied Barreiro repair; they are verified local results, not a full-build or publication receipt. The [status record](/home/mischa/.codex/worktrees/experimental-validation-expansion/PhysProof/META/experimental-validation-2026-10-09/research/integration-status.json) separates completed and pending checks.

| Statistic | Baseline | Regenerated local catalogue |
|---|---:|---:|
| Benchmark rows | 351 | 356 |
| Rows with positive registrations | 257 | 261 |
| Positive registered coverage | 73.2194% | 73.3146% |
| Rows without positive registrations | 94 | 95 |
| Prediction registrations | 245 | 249 |
| Refutation registrations | 81 | 86 |
| Allowed-band registrations | 59 | 60 |
| Reviewed trails | — | 16 |

The five observations add four positively covered rows. Hydrogen is refutation-only, so its inclusion increases the denominator and the complement despite adding substantive evidence. Registry categories overlap and cannot be summed into an experiment count. The 64 reviewed mappings and 472 inherited findings belong to the research inventory; they are not the coverage denominator. A refutation registration also need not represent a newly observed falsification of a physical theory.

The [priority bridge queue](/home/mischa/.codex/worktrees/experimental-validation-expansion/PhysProof/META/experimental-validation-2026-10-09/research/bridge-priority-queue.json) specifies four next targets: hydrogen correction residuals, the M87 emission-ring/shadow map, a scale-consistent lattice ratio, and the MICROSCOPE Eötvös observable. For the last, define η = 2(aA − aB)/(aA + aB), ensure a nonzero denominator, derive composition-independent motion from explicit physical premises, and then address detector nuisances. The algebraic implication from equal acceleration alone remains a conditional specification. Detector, state-expectation, channel and statistical bridges form the associated mathematical queue.

The Barreiro repair passed the targeted [project wrapper](/home/mischa/.codex/worktrees/experimental-validation-expansion/PhysProof/scripts/lake-build.sh) build of `SuperdenseCapacityTest`, including `SuperDenseCodingTest`: 8,274 jobs completed. `make omnibus`, `omnibus-check` and all six unified-validation tests also passed. The earlier full rebuild ended with signal 143 after 511 of 561 stale interfaces had been rebuilt; no Lean error was reported, but it produced no completion receipt. Recovery remains in progress.

The remaining [source repairs](/home/mischa/.codex/worktrees/experimental-validation-expansion/PhysProof/META/experimental-validation-2026-10-09/research/repair-queue.jsonl) stay open. Full-build completion, the refreshed project-axiom closure census, dashboard checks and live readback remain pending. Header, Progress, Roadmap and validation views must use the same published snapshot. Passing the targeted build and catalogue checks does not establish those remaining results.
