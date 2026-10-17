# HOM detector response derivation

The new `PhysProof/Physics/Quantum/HOMDetectionResponse.lean` constructs an
inefficient binary POVM, derives its measured probabilities, and connects that
response to the existing normalized HOM quantum channel. This closes a finite
mathematical response layer between the ideal coincidence observable and a
specified detector model. It does not calibrate a physical detector or certify
any experimental measurement.

## Scope and identity

- Investigation: `hom-detector-response-2026-10-17`; agent: Codex worker;
  session: unassigned.
- Base: `5dd1fec875bca46e4a78c1936f4999d69168072e` from fetched `origin/main`.
- Branch: `codex/hom-detector-response`.
- Owned paths: the new Lean module and this evidence directory only.
- Existing Lean declarations and experimental numbers are unchanged. The root
  module, validation catalogue, generated stores, journals and publication
  surfaces are integrator-owned and were not edited here.
- The dependency cache is a private reflink copy made under the canonical
  checkout's shared build lock. See `cache-snapshot.json`; no cache symlink
  points back to the canonical writable cache.

## Statement ledger

All declaration names below belong to `PhysProof.Quantum.HOMDetectionResponse`.
Line references address the committed module.

| Declaration / line | Exact mathematical result | Assumptions and interpretation |
| --- | --- | --- |
| `inefficientMeasurement`, 56 | From any binary POVM with effects Etrue, Efalse, constructs effects k Etrue and Efalse + (1-k) Etrue. Positivity and normalization are proved. | 0 ≤ k ≤ 1. This is event-independent coincidence thinning; false aggregates misses and genuine noncoincidences. No false positives. |
| `inefficient_probability`, 80; `inefficient_false_probability`, 88 | For every mixed state, Pdet(true) = k Pideal(true); the missed weight goes to false. | Derived from the constructed effects and Born inner product, rather than supplied as a probability premise. |
| `measured_visibility_same_efficiency`, 104 | The actual POVM ratio 1 - Pdet(ρ)/Pdet(σ) equals 1 - Pideal(ρ)/Pideal(σ). | The same POVM and efficiency at both settings, k > 0, and positive ideal reference. These are sufficient conditions for cancellation; fixed efficiency is not claimed necessary in every exceptional state. |
| `detected_coincidence_after_channel`, 119 | Detector probability on the existing splitter channel is k times the evolved ket's coincidence probability. | Existing lossless t²+r²=1 channel and normalized input state. |
| `balanced_detector_response`, 128 | Balanced identical-photon output gives zero; the distinguishable reference gives k/2. | Explicit normalized states already constructed in `HOMMeasurementBridge`. |
| `independentClicks`, 140; `independent_both_click`, 157 | Constructs a nonnegative, normalized joint distribution of two Bernoulli click variables; probability of both clicks equals η₁η₂. | ηᵢ ∈ [0,1]. Independence is the model's product construction, not a conclusion about experimental detectors. |
| `independent_detected_probability`, 171 | Actual coincidence-POVM probability equals joint both-click probability times ideal coincidence probability. | A photon arriving at each detector, independent specified click model, and no false-positive coincidence mechanism. |
| `detected_polarization_visibility`, 182 | Detector visibility for the existing polarized HOM channel/partial trace equals `Complex.normSq a`. | Balanced splitter, normalized polarization input (normSq a + normSq b = 1), common k ∈ (0,1]. The positive reference is proved as 1/2 from the splitter model. |
| `background_visibility_formula`, 225 | With rate model Robs(S)=gS+B, Vobs = [gD/(gD+B)] [1-C/D]. | g > 0, B ≥ 0, D > 0; the same gain and background at both settings. This is an expected-rate model, not a normalized POVM or microscopic dark-count derivation. |
| `background_suppresses_visibility`, 236 | 0 ≤ Vobs ≤ 1-C/D. | Above assumptions plus C ≤ D. The theorem does not assert an upper bound of 1 without C ≥ 0. |
| `background_strictly_suppresses_visibility`, 252 | Vobs < 1-C/D. | B > 0 and C < D in addition to positive gain/reference. |
| `setting_dependent_response_counterexample`, 274 | The same actual distinguishable mixed state at both settings has ideal visibility 0 but measured visibility 3/4 when k changes from 1/4 to 1. | Both response parameters are admissible and both references are positive. This refutes unrestricted cancellation under setting-dependent detector response. |

## Dependencies and scientific boundary

The import is `HOMMeasurementBridge.lean`. The construction uses its
`coincidenceMeasurement` (line 112), `coincidence_after_channel` (130),
`distinguishable_probability` (145), `operational_visibility` (238), and
`balanced_detector_outputs` (271). Its finite state/channel construction comes
from `HongOuMandel.lean` and the pinned quantumInfo package. `dependencies.json`
records file hashes, toolchain and package commits.

The new layer proves a conditional physical model with an explicit measurement
operation. It does not infer k, η₁, η₂, gain or background from a measured dip,
and it does not prove that the instrument implements the specified POVM. It
does not address mode-dependent optical loss, wavelength response, multiphoton
events, finite coincidence windows, detector dead time, or correlated clicks.

Before applying the unchanged-visibility theorem to an experiment, apparatus
evidence must support the same effective coincidence response and exposure at
the dip and reference settings. Before using η₁η₂, independence and the
single-photon-at-each-detector regime need support. Before applying the
background formula, a common additive expected rate must be justified; an
independent estimate and its uncertainty are still required for correction.
No numerical measurement or bibliographic provenance is resolved by this lane.

## Statement checks and review

The construction is inhabited by explicit normalized balanced states and
admissible efficiencies. Inline controls give a distinguishable detection
probability of 1/4 at k=1/2 and zero at k=0. The cancellation theorem requires
strictly positive k and reference; it therefore does not draw a physical ratio
conclusion from the zero-efficiency control. Another inline rate control gives
visibility 1/2 with gain 1/2, background 1/4, ideal dip 0 and reference 1/2.
All these rational values are mathematical controls, not experimental inputs.

The changing-response counterexample is expressed through actual POVM
probabilities of the same state, so it tests the measurement bridge rather than
only an unrelated scalar ratio. The background statements factor and compare
the actual defined expected-rate ratio; no desired conclusion is assumed.

An independent read-only review by the `publication_verifier_review` agent
found no substantive statement or normalization defect. It requested changing
the prose claim that fixed response was *necessary* to the precise statement
that the cancellation theorem *uses* fixed response and a positive reference.
That wording correction is included. No theorem weakening was requested.

## Validation and handoff

The canonical wrapper was used throughout, with `LAKE_NO_EMIT=1`, worker
identity and no assigned session. Build logs and exact attempted source
snapshots are retained, including prior linter warnings. The final source-bound
receipt is `validation.json`; its associated log is `build-04.log`.

The staged whitespace check passes for all source, snapshots and authored
evidence. Raw wrapper logs contain inherited whitespace-only lines; the full
check flags those lines, recorded in `diff-check-raw.log`, and the original
logs are preserved byte-for-byte.

Twelve `assert_pure_kernel` guards cover the main constructions and results.
The explicit axiom output for polarization visibility, background suppression
and the detector counterexample contains only `propext`, `Classical.choice`,
and `Quot.sound`. No new `sorry`, custom axiom or native-decision shortcut was
introduced. Replayed warnings from unrelated imported dependency declarations
remain in the build logs; the guards establish that the guarded results do not
depend on those admissions.

This is a local targeted build using the recorded private dependency snapshot.
It is not a fresh full-project rebuild, whole-environment kernel replay, hosted
CI result, integration receipt or publication verification. The final signed
worker commit and registry submission identify the exact deliverable; the
integrator should add this module to the intended project aggregation, run the
full required integration checks, and decide how the validation-facing theorem
should cite these assumptions. Independent empirical calibration remains open.
