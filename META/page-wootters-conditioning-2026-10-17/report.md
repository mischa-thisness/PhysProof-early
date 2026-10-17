# Page–Wootters conditional evolution: submitted worker evidence

Author: Codex Page–Wootters conditioning worker; investigation `page-wootters-conditioning-2026-10-17`. Session unassigned. Base: `d1d7beb7a16a9aa600d00af2b56832863a43916d`; branch: `codex/page-wootters-conditioning`.

This lane replaces a missing model-to-observable derivation with a concrete, normalized finite model. It does not change the existing validation records or discharge the opaque cosmological `PageWoottersMechanismHolds` claim. The two new modules and this META directory are the only owned writing scopes. The Gemini loop remains the named canonical integrator; no worker lifecycle, shared emission, main push, integration, or publication was performed.

## Mathematical result

`PageWoottersConditioning.lean` represents a two-qubit pure state by its complex amplitude matrix, with the first index the clock. The operator `evolve U V Ψ = U * Ψ * V.transpose` applies local ket unitaries; the right transpose is deliberate and is not a density-matrix adjoint. Complex conjugation enters the clock bra and the squared-overlap fidelity instead.

The proof checks both inverse identities for the real polarization rotation, its group law, and Hermiticity of the local Hamiltonian. For the normalized singlet it derives the zero sum-Hamiltonian constraint and exact stationarity under equal local rotations. It then projects a rotating normalized clock ket into the actual singlet amplitudes. The event probability is exactly one half at every angle, so there is no implicit division by a null event. The normalized system ket obeys the corresponding local unitary evolution and componentwise Schrödinger equation. Its Born probabilities are `sin² θ` and `cos² θ`, are nonnegative, and sum to one. Distinct endpoint probabilities demonstrate observable conditional evolution in an inhabited model.

`PageWoottersConditioningBridge.lean` proves that the endpoints are extrema, derives their contrast, and matches the preserved theoretical ceiling value 1. A generic contrast bound for nonnegative readouts is kept separate from this model-specific saturation. Global singlet fidelity is a separate observable from conditional fringe contrast.

The controls are part of the compiled source:

- The HH product state is normalized and has constant conditional system probability whenever its clock event is nonzero. At the orthogonal clock projection the event has zero mass; Lean's totalized division gives zero, and the text explicitly rejects that as an operational conditional distribution.
- An explicit separable product of opposite local-energy eigenstates is normalized and globally stationary, yet every conditional H/V probability is one half. Stationarity alone does not guarantee observable relational motion. Its factorization is checked, not inferred from a label.
- Unequal local generator rates yield a normalized state orthogonal to the initial singlet at a concrete parameter time. Equal generators are a substantive premise of the stationary singlet model.
- Forgetting the two orthogonal clock outcomes sums their joint Born masses before dividing. It gives one-half system probabilities and zero contrast, despite global stationarity. Both the event and contrast denominators remain positive.

## Primary-source boundary and legacy defects

The [Moreva primary preprint](https://arxiv.org/html/1310.4691v1) supplies the finite singlet and equal-generator model in equations 1–2. Its abstract and Fig. 3 assign conditional evolution to the internal observer and global-state tomography to the external super-observer. The [publisher abstract](https://doi.org/10.1103/PhysRevA.89.052122) confirms those roles. The primary source separately describes clock-resolution suppression and calibrated clock delays; this lane does not derive its GPPT two-time estimator.

The unchanged `PageWoottersTimeEmergenceTest.lean` reverses those observer labels and describes the stationarity fidelity as a reduced-state test. Its exact summaries `0.85 ± 0.10` and `0.95 ± 0.05` were not located in the retrieved text. That is unresolved provenance, not a proof that the numbers are false. Publisher full text required access. The existing low-visibility interval theorem is arithmetic about its encoded row; it is not a universal experimental falsification of this mechanism.

The preprint PDF was downloaded with verified PDF magic and hashed in `primary-source-receipt.json`; its bytes remain in private Git administrative storage. The source resolver identified the DOI and OpenAlex work through arXiv/OpenAlex. Its Semantic Scholar HTTP 429 is retained. Raw resolver output is privately preserved and hashed; the committed identifier receipt excludes the paper's abstract. Both scholarly-tool self-tests passed. The offline reference audit found 56 pre-existing suspect entries outside this lane; no registry/reference repair is claimed or performed.

## Verification and handoff

The final source hashes, wrapper commands, exit statuses and guard count are in `validation.json`. Each attempt has a source snapshot and checksum; failed attempts 01–03 are retained, and targeted attempts 04–05 passed. Full wrapper logs are retained losslessly, including verbose dependency replay. Replayed historical trace paths identify cached dependency receipts; the new modules' compilation traces point to this private worktree. The cache is a private reflink snapshot of the completed Josephson checkout, taken under its exclusive build lock, with no shared package symlinks.

`preservation.json` compares complete old files and all existing validation declaration names/experiment metadata. Old validation data/types, the opaque WDW claims, root imports, toolchain and dependency manifest remain bytewise identical to the base. `review.md` records independent root mathematical review. The only subsequent source changes add node metadata and plain-language blocks; `plg-check.json` validates those and the local heartbeat. Normal hooks and signed commits are used.

The integrator should import `PhysProof.Validation.PageWoottersConditioningBridge` in the root module when landing this branch, then regenerate canonical node/atlas/activity reports and validate the fixed integrated commit. No broad WDW axiom retirement follows from a concrete finite example. Remaining owner decisions are precise provenance for the two old numerical rows, correction/migration of observer labels without erasing historical records, a calibrated detector/tomography bridge, and a separate derivation of the GPPT two-time/coarse-clock estimator. The present ideal angle is dimensionless; connecting it to physical delay requires calibrated rotation rate.
