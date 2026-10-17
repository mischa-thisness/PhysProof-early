# HOM claim and provenance audit

Audit date: 2026-10-17. Source revision: `b081eccee6a7c244c355dc8c832e99184b5d12cb`.
Worker: Codex HOM validation audit worker; investigation `hom-validation-audit-2026-10-17`;
no assigned session. Scope: this directory only. This is an audit submission for
integrator review, not an integrated source repair or publication.

The finite quantum interference and measurement bridges state substantive,
explicitly conditional results. They do not predict the two recorded experimental
visibilities from independently calibrated inputs. The unrestricted classical
ceiling language is false without additional phase and detection assumptions.
The 1987 numerical pair has an unresolved extraction trail, and the modern
record still has an unresolved citation. Existing Lean propositions, numerical
values, uncertainty bands, papers and generated stores are preserved.

`ledger.json` maps declarations, evidence grades, sources and proposed actions.
`source-manifest.json` pins the reviewed repository files to SHA-256 and Git
blobs. `source-retrieval.json` retains successful retrievals and failed requests.
`checks.py` and `validation.json` make the numerical probes reproducible.

## What the local declarations establish

All source paths below are relative to the repository root and refer to the
pinned revision. Line numbers are navigation aids; hashes are the durable anchors.

| Local declaration | Genuine content and premises | Limit on the empirical assertion |
| --- | --- | --- |
| `PhysProof/Physics/Quantum/HongOuMandel.lean:67–90`, `beamSplitter`, `twoPhotonUnitary`, `coincidence`, `bosonInput` | Two spatial modes, ordered two-particle amplitudes, symmetric bosonic input, real lossless splitter when `t²+r²=1`; probability uses squared complex amplitudes. | Exactly two photons, finite modes and the Born interpretation are model choices; no inference from raw apparatus counts. |
| Same file:190,204,211, `boson_coincidence`, `distinguishable_coincidence`, `balanced_coincidence` | With `2s²=1`, bosonic coincidence is `(r²−t²)²`; the product-input control gives `t⁴+r⁴`. At `t²=r²=1/2` these are `0` and `1/2`. | A distinguishable quantum control probability of `1/2` is not a universal bound on classical visibility. |
| Same file:280–308, `polarized_coincidence`, `polarized_visibility` | Symmetric input with internal polarization amplitudes `a,b`; `normSq a+normSq b=1`, balanced splitter and normalized spatial input give visibility `normSq a`. Internal labels are summed out. | Pure polarization overlap is represented. Arbitrary spectral/temporal mixtures, multiphoton contamination and detector calibration are not derived. |
| Same file:363, `every_visibility_attainable` | For every `v∈[0,1]`, witnesses based on `sqrt v` and `sqrt (1−v)` attain it in this family. | This establishes flexibility. Selecting the overlap from the same measured dip is a fit, not independent prediction. |
| `PhysProof/Physics/Quantum/HOMMeasurementBridge.lean:47–152,161–246`, especially `operational_visibility` | A normalized ket becomes a density state; the splitter is a unitary channel; a binary diagonal POVM detects unequal spatial ports. Polarization is discarded by partial trace. Born/POVM probabilities agree with the amplitude calculation. | This is a mathematically explicit operational representation. It does not establish that a particular physical detector, gate, loss process or subtraction procedure implements that POVM. |
| Same file:271–325, detector controls | Concrete balanced outputs are `0`, `1/2`, and complementary `1`; transmitting and antisymmetric controls differ; a complex polarization witness has coincidence `3/8`. | Useful nondegenerate controls, not new experimental measurements. |
| `PhysProof/Validation/QuantumInfo/HOMDipTest.lean:450–484`, classical derivation | `(1+cos φ)(1−cos φ)=sin²φ`; the uniform phase average is `1/2`; the encoded constant equals one minus this average. | A model attains `1/2`. These statements contain no quantifier over all classical models and no proof of a universal ceiling. Lines 472–474 already acknowledge the gap. |
| Same file:235–301, interval statements | Exact rational arithmetic for the stored `0.83±0.05` and `0.99±0.01`. `classical_falsified_by_1987` assumes `hT : T → consistentWith [0,1/2]` and applies contradiction. | This does not derive `hT`, source provenance, confidence coverage, or rejection of every classical theory. |
| Same file:308–366, `TestablePrediction` instances | The original record is contained in its own observation window, the modern record in `[0.98,1]`, and the theoretical reference in `[0,1/2]`. | These are declared comparison bands; independent predictive calibration is not supplied by containment. The zero-uncertainty theoretical reference is not an independent experiment. |
| `PhysProof/Validation/Unified.lean:193–246`, HOM certificates | Collects the normalized state laws, channel/POVM equalities and explicit detector outcomes with existing validation results. | Aggregation adds no physical law, apparatus calibration or observation. The file expressly says so. |

`Measurement.interval` constructs `[value−uncertainty,value+uncertainty]`;
`Measurement.consistentWith` requires the entire interval to lie in the chosen
set. These definitions do not assign a confidence level or assert that the true
physical value lies in the interval (`Measurement.lean:158–172` and
`Consistency.lean`, pinned in the manifest). The bridge uses noncomputable real
and complex mathematics; this audit establishes no executable certified predictor.

## Primary-source provenance

**Hong, Ou and Mandel (1987).** The [publisher record](https://journals.aps.org/prl/abstract/10.1103/PhysRevLett.59.2044)
and Crossref agree on the article identity. All three pages of the
[original article scan hosted by Caltech](https://painterlab.caltech.edu/wp-content/uploads/2019/06/iqd_measurement_subpicosecond_time_two_photons.pdf)
were read, including rendered page images. I did not find the printed pair
`0.83±0.05`. Figure 2 on page 2046 plots coincidence counts after subtracting
accidentals; its vertical errors are one standard deviation of counts. The
discussion includes an imperfect-overlap curve factor `0.9`, which is not an
identified estimate with uncertainty `0.05`. Neither figure error bars nor that
factor establish the stored visibility pair. The datum remains **unverified**,
not demonstrated false. A traceable extraction, fit or other primary passage is
required before assigning a visibility uncertainty and convention. No replacement
number was inferred from the graph.

**Claimed Lang et al. (2022).** Anonymous requests to both
[doi.org](https://doi.org/10.1364/OE.462442) and
[Crossref's exact DOI endpoint](https://api.crossref.org/works/10.1364/OE.462442)
returned HTTP 404 on the audit date. Targeted title/author searches did not identify
a matching primary publication. Search failure is not proof that no such work
exists. The local DOI field is already empty and the comment already records the
defect. The `0.99±0.01`, silicon platform attribution and date remain unresolved;
their arithmetic is independent of whether that attribution is true.

**Somaschi et al. (2016), a previously suggested alternative.** The
[primary preprint](https://arxiv.org/pdf/1510.06499), page 4, reports mean wavepacket
overlap `M=0.9956±0.0045` after a `g²(0)` correction and `0.989±0.004` without that
correction. These numbers were also checked in the rendered page. The article
describes semiconductor quantum-dot micropillar sources, not the claimed Lang
silicon source. The [publication DOI](https://doi.org/10.1038/nphoton.2016.23) was
verified through Crossref. The corrected overlap is not automatically the same
observable as raw dip visibility. The accessible main-text passage does not
establish that its `±` is exactly the local asserted one-sigma convention;
supplementary uncertainty reconstruction remains open. The exact symmetric box
is `[0.9911,1.0001]`, so whole-box containment in `[0,1]` fails. This alone does
not reject quantum mechanics: an estimator's uncertainty interval and physical
parameter support serve different purposes. Do not clip it, silently pick the
uncorrected result, or substitute its citation for the unchanged Lang literals.

**Fearn and Loudon (1989).** The [publisher abstract and table](https://opg.optica.org/josab/abstract.cfm?uri=josab-6-5-917)
verify the bibliographic identity and give the two-photon coincidence formula
`(|r|²−|t|²)²` for the `|1,1⟩` input. Full text was not accessible in this audit;
a Crossref request was rate limited. This is insufficient evidence for the local
unrestricted classical claim. The [Brańczyk tutorial](https://arxiv.org/html/1711.00080)
provides an accessible theoretical account distinguishing polarization and spectral
effects; it is a theory source, not independent experimental provenance.

**A counterexample to the unrestricted classical assertion.**
[Sadana et al., PRA 100, 013839 (2019), primary preprint](https://arxiv.org/html/1810.01297)
derives a phase-distribution-dependent classical visibility and reports
`(99.635±0.002)%` with phase-controlled classical microwave fields. Equation 3
and the appendix distinguish uniform phase averaging from controlled phase
ensembles. This is not a replacement quantum optical benchmark, nor evidence
that a classical model reproduces all HOM or quantum phenomena. It directly
prevents inferring that every classical field model has visibility at most one
half from the visibility number alone.

## Audited defects and exact repair scope

1. **HOM-01 — overbroad classical exclusion.** `HOMDipTest.lean:107,206–208,241–243,263–280`
   describes the half ceiling as universal or the result as excluding every
   classical explanation. The arithmetic theorem is valid with its written
   premise; the broader interpretation lacks necessary assumptions and admits a
   classical counterexample. Recommended future change: qualify the prose and
   display name by the precisely modeled source/phase/detector class. Keep the
   existing theorem signatures; do not turn the missing general theorem into
   an assumption that simply restates its conclusion.
2. **HOM-02 — 1987 numerical provenance.** Lines 169–182, associated metadata,
   and the progression theorem's one-sigma descriptions have no verified scalar
   extraction trail in the cited primary article. Preserve the record and attach
   an explicit unresolved-source annotation in a separately approved repair.
3. **HOM-03 — modern numerical provenance.** Lines 184–204 already preserve the
   citation defect. The new retrieval confirms that it remains unresolved. The
   progression arithmetic at 425–440 cannot establish a historical improvement
   between laboratories while either input's provenance is unresolved.
4. **HOM-04 — classical reference versus measurement.** Lines 206–220 and
   345–366 use `Measurement` for an exact theoretical reference. Retain that
   distinction in counts and presentation; no additional apparatus observation
   has been verified by its zero-width self-comparison.
5. **HOM-05 — missing independent calibration and apparatus bridge.** The finite
   quantum model is substantive, but `every_visibility_attainable` shows why
   fitting `a` to the dip cannot validate the same prediction independently.
   The mapping to real source states and detector outcomes needs separate evidence.
6. **HOM-06 — proposed substitute changes observable and statistical question.**
   The Somaschi overlap correction, physical platform, uncertainty convention and
   interval semantics need explicit owner decisions before any substitution.

These are source and interpretation findings. This audit identifies no false
Lean proposition in the inspected definitions and proofs. It did not perform
kernel replay, axiom-closure analysis, or a full dependency audit.

## A precise ceiling candidate, checked before a proof plan

The following is an original bounded formalization proposal, not a quotation
from Fearn and Loudon and not a newly proved Lean theorem.

Let a finite index set describe pulse pairs with weights `pᵢ≥0`, `Σpᵢ=1`, input
energies `Xᵢ,Yᵢ≥0`, and normalized overlap squared `0≤qᵢ≤1`. For each pair,
the balanced, lossless field splitter gives integrated output energies

`I± = (X+Y)/2 ± sqrt(XY) Re(z exp(iφ))`, with `|z|²=q`.

Require, **conditional on that pair's energies and overlap**, phase moments
`E(exp(iφ))=0` and `E(exp(2iφ))=0`. Uniform phase independent of the pair is a
sufficient special case. They imply `E Re(z exp(iφ))=0` and
`E[Re(z exp(iφ))²]=q/2`. Independence of `X` and `Y` is not needed. A marginal
phase condition without the conditional requirement is insufficient when phase
and pulse properties are correlated.

Specify detection as proportional to the product of integrated output energies,
with common gates covering both pulses, the same input ensemble in the overlap
and orthogonal/nonoverlap control, and fixed positive efficiency factors that
cancel. Exclude unmodeled saturation, background subtraction, postselection and
setting-dependent normalization. If a normalized intensity correlation is used,
the conditional first moment ensures the same mean-output denominator in the
two settings; otherwise that equality needs a separate premise and derivation.
These are physical modeling assumptions, not consequences of field algebra.

Define

`A = Σ pᵢ (Xᵢ+Yᵢ)²`, `B = Σ pᵢ XᵢYᵢqᵢ`, `D = A/4`, `C = D−B/2`.

Require `A>0`. Define visibility `V=1−C/D=2B/A`. The target is
`0≤V ∧ V≤1/2`, followed by an equality witness. For each pair,

`(X+Y)²−4XYq = (X−Y)² + 4XY(1−q) ≥ 0`.

Nonnegative weighted summation gives `0≤B` and `4B≤A`. Division by `A>0`
gives the target. One pair with `X=Y>0,q=1` attains `1/2` under the stated phase
moments. This proves the candidate on paper without smuggling the bound into
its assumptions. The field-to-moment derivation, weighted inequality and
measurement interpretation must remain separate declarations/evidence layers.

The exact arithmetic probes include:

| Probe | Result | Consequence |
| --- | --- | --- |
| Equal energies, equal probability phases `0,π` | Mean complex phase zero, mean squared real phase one; `V=1` | First-order incoherence alone does not imply the ceiling. The second phase moment is material. |
| Equal energies, phases `π/2,3π/2` | `V=0` | Phase ensemble changes the result. |
| Equal energies, four cardinal phases | `V=1/2` | Nonempty finite witness for both phase moments and equality. |
| Uniform-phase moment model, `X=1,Y=4,q=1` | `V=8/25` | Unequal energy control lies below the ceiling. |
| Same model, `q=0` | `V=0` | No overlap gives no dip. |
| `X=Y=0` | Baseline zero, ratio rejected | The positive-baseline premise prevents physically undefined visibility from being hidden by totalized division. |
| Dropped constraint `q≤1`, take `q=2,X=Y=1` | Algebraic `V=1`; candidate rejects input | Overlap normalization is a necessary hypothesis. |
| Somaschi corrected literals | Upper endpoint `10001/10000` | Whole-box containment fails by exactly `1/10000`. |

`checks.py` also enumerates rational energies/overlaps and finite mixtures,
checks the polynomial identity exactly, and deliberately rejects malformed
weights and zero baselines. Enumeration is a regression check, not a universal
formal proof. No Lean ceiling theorem has been added or certified here.

For a future proof task, first search Mathlib for weighted finite-sum and
division inequalities, implement the bounded moment model, and prove the
identity plus nonnegative summation. Then prove the field phase-average bridge,
including common normalization, and add the explicit phase-controlled negative
control. Do not attempt a universal theorem over undefined “classical models.”
An arbitrary probability-space extension can follow with integrability
hypotheses; it is not required to make the finite statement useful.

## Independent calibration needed for a predictive HOM test

The accepted continuation in
`META/validation-unification-release-2026-10-13/CONTINUATION.md:11–14` calls for
a shared model, recorded setup, independently calibrated admissible parameters,
and one fixed choice across the comparison corpus. For this lane that means:

- Identify the observable: raw visibility, corrected visibility, or inferred
  wavepacket overlap; record baseline construction, coincidence windows,
  accidental subtraction and fit procedure with their uncertainty propagation.
- Measure splitter transmission/reflection, polarization and other mode overlap,
  source purity/multiphoton contamination, losses and detector response using
  independent controls. Establish how these constrain a state/channel/POVM
  family. A lossless two-mode approximation needs evidence for omitted effects.
- For classical exclusion, record the phase statistics and source preparation
  that place the alternative inside the proposed model. The half ceiling is not
  a substitute for verifying those premises.
- Freeze a calibration set before evaluating held-out dip data. Propagate that
  set through the model to a predictive region; define the sampling/confidence
  rule separately from deterministic whole-interval containment. Fitting overlap
  from each target dip and then checking that same dip is calibration.

No available source in this audit supplies all these inputs for either stored
record. The theorem-to-apparatus bridge remains an explicit research obligation.

## History, checks and handoff

The audit followed the core and routed validation/coordination manuals and the
`science-audit` skill. It used public publisher/arXiv articles and anonymous
Crossref/DOI requests. It did not use credential-dependent scholarly connectors,
private harness memory, or private source databases. This bounded verification
is not an exhaustive literature review. Failed full-text and metadata access
are retained above. No new citation blocks were edited or enriched.

Relevant Git history includes the state derivation `5716ef0f7`, citation repair
`624188b8b`, and operational certificate work `22aeeafb37a7048bb7d6ef357562f71b98df8ae1`
and `87d95f18f370c52e7b199420782eae51cc4418fa`; exact resolved commits appear
in the manifest. Attempt-log queries for `hom_classical_ceiling_matches_derived`
and `hom_dip_test` both returned “No sorry found matching.” This records no
matching open attempt; it does not prove no related work has ever occurred.
The previous audit ledger and continuation were read without changing them.

Reproduce the local artifact and arithmetic checks from the worker root with:

```sh
python3 META/hom-validation-audit-2026-10-17/checks.py
git diff --check
```

The check validates pinned source hashes/blobs, exact numerical controls,
source/claim links and scope. It does not contact external services or rerun
Lean. No Lean or webapp source changed, so heavy Lean builds and dashboard
smoke were not run. Existing proof comments and historical receipts are not
new exact-commit replay evidence. Normal hooks and signing apply to this
report-only commit; registry submission pins committed evidence separately.

Owner decisions remain: authorize narrowly scoped prose/provenance annotations;
provide or reject the 1987 extraction trail; resolve or retire the Lang
attribution with an explicit historical record; decide whether a distinct
Somaschi benchmark is desired; approve the restricted ceiling formalization
and a calibrated measurement model. These decisions are not silently made by
this audit. The named integrator retains integration and publication authority.
