# Effective two-mode Josephson dynamics

The new theory derives population transfer and relative-phase dynamics from a
coupled complex-amplitude Schrödinger ODE. It closes the gap left by merely
differentiating a prescribed affine phase. It also shows why the bare phase-rate
voltage conversion is conditional for this finite closed model.

This is an unassigned Codex worker investigation, not canonical session 967.
Gemini's canonical loop remained active at the startup seat check. No lifecycle,
global emission, main integration or publication was performed. Existing Claude,
Gemini and other worker claims were preserved.

## Scope and exact inputs

- Task: `josephson-two-mode-2026-10-17`.
- Branch: `codex/josephson-two-mode`.
- Worktree: `/home/mischa/.codex/worktrees/josephson-two-mode/PhysProof`.
- Freshly fetched base: `5dd1fec875bca46e4a78c1936f4999d69168072e`.
- Owned new theory: `PhysProof/Physics/CondensedMatter/JosephsonTwoMode.lean`.
- Owned new bridge: `PhysProof/Validation/CondensedMatter/JosephsonDynamicsBridge.lean`.
- Owned receipts: this META directory. There is no submitted-worker source dependency.
- Private writable Lake cache: reflink snapshot of the completed photon-background
  checkout, copied while exclusively holding its `.lake-build.lock`. This is a
  compilation cache, not a source dependency or independent clean replay.

Source hashes reviewed and frozen:

| Source | SHA-256 |
| --- | --- |
| JosephsonTwoMode | `ee0e2aadf2693349d0b9413a1e3a8f81d1683cccee65b311427dd07af60dd881` |
| JosephsonDynamicsBridge | `f6fefe7fb44ac2d5b4321aad8b9d65e60f23c47f84792d41ce2b2f0e882d89a6` |

## Model and derived observables

`CoupledAt` requires the two complex derivatives corresponding to

    i ℏ a' = E_L a − K b,       i ℏ b' = E_R b − K a.

Energies and the common coupling are real. `schrodinger_form` checks the algebraic
unsolved form for nonzero ℏ. Physical applications use positive ℏ; the population
and phase identities also hold algebraically for the totalized definitions.

Population is `Complex.normSq`, not an independently supplied flow. Theorems
`population_transfer`, `total_population_hasDerivAt` and
`total_population_conserved` derive the oppositely signed derivatives and global
conservation on any all-real-time solution. L → R population current is
`2(K/ℏ) Im(conj(a)b)`; `sinusoidal_current` derives its polar sine expression.

`relative_phase_hasDerivAt` differentiates the actual principal arguments through
Mathlib's complex-log chain rule. Its slit-plane hypotheses exclude zero
amplitudes and the local chart's branch cut. It gives

    (arg b − arg a)' = (E_L−E_R)/ℏ
      + (K/ℏ) Re(conj(a)b) (1/|b|² − 1/|a|²).

`polar_phase_correction` derives the population-imbalance cosine expression;
`balanced_relative_phase` removes it only under local equal populations.
No global balance or globally smooth principal argument is inferred.

The bridge separately assumes the energy calibration `E_L−E_R=qV`, with nonzero
carrier charge and positive ℏ. It proves

    V = (ℏ/q) (arg b−arg a)' − (K/q) Re(conj(a)b)(1/|b|²−1/|a|²).

`polar_voltage_correction_bound` derives a phase-independent bound
`|K/q| |r²−s²|/(rs)` for positive radii. `bare_voltage_error_bound` propagates an
independent bound on the correction. Choosing `q=2e`, identifying an actual
junction with this model, and calibrating the observables remain physical inputs.

## Inhabitation and falsifying controls

The explicit all-time resonant solution is
`a(t)=cos(t)a₀+i sin(t)b₀`, `b(t)=cos(t)b₀+i sin(t)a₀` for ℏ=K=1 and zero energies.
It satisfies the ODE, rather than merely instantiating its derived conclusion.

- Initial amplitudes `(1,i)` have both populations one and current two.
- Initial amplitudes `(1,2)` have populations one/four, current zero at time zero,
  but relative-phase derivative −3/2. Derivative uniqueness disproves an
  unconditional zero-bias affine-phase law for this finite model.
- The same populated example has calibrated V=0 but bare inferred voltage −3/2;
  the exact correction restores V=0.
- Zero coupling and zero imaginary coherence give zero current. An explicit
  stationary zero-coupling solution checks inhabitation.
- An empty mode has zero transfer and is excluded from the smooth phase chart.

These controls do not refute the macroscopic Josephson relation expressed using
an appropriate electrochemical potential difference. They delimit what follows
from the explicitly stated closed two-mode Hamiltonian.

## Primary-source audit

[B. D. Josephson (1962)](https://doi.org/10.1016/0031-9163(62)91369-0),
*Possible new effects in superconductive tunnelling*, Physics Letters 1, 251–253,
uses a tunnelling Hamiltonian and a perturbative current operator. Equations 2–3
support the phase/coherence and pair-transfer motivation. They do not supply a
microscopic derivation of our finite closed linear model. The original paper was
read from a [university-hosted primary PDF](https://physics.umd.edu/courses/Phys798S/AnlageSpring16/Josephson-1962-Possible%20New%20Effects.pdf).
Its scan has imperfect OCR; no numerical experimental transcription relies on it.

[A. Smerzi et al. (1997)](https://arxiv.org/abs/cond-mat/9706221),
*Quantum Coherent Atomic Tunneling between Two Trapped Bose-Einstein Condensates*,
PRL 79, 4950, equations 2a–2b, supplies the directly comparable coupled amplitudes.
Our model is the zero-self-interaction specialization. Their equations 3a–3b
retain the population correction, while equation 12 uses a large-bias
approximation for affine phase. The paper distinguishes the mathematical
noninteracting limit from a realistic interacting condensate. We do not claim
microscopic BCS, finite-temperature condensates or calibrated Shapiro data.

`primary-sources.json` records URLs, retrieval times, magic-verified PDF hashes
and extracted-text hashes. Full sources are stored privately in worktree Git
administration, not republished. Scholarly resolution found Josephson through
Crossref/OpenAlex/Semantic Scholar and Smerzi through arXiv/OpenAlex/Semantic
Scholar. Missing identifiers in other databases are not positive corroboration.

The system Python 3.14 rejects an existing unescaped `%PDF` argparse help string
before scholarly lookup starts. The original failed receipt is retained; Python
3.13 successfully ran the unmodified tool. Scholarly self-tests passed all six
suites and reference self-tests passed 20/20. The untitled audit's generated
output is copied into this scope; its side-effect on the pre-existing generated
file was restored exactly to HEAD. Existing audit findings are not repaired here.

## Verification and remaining integration work

The initial proof attempts failed on tactic and complex simplification details;
their complete logs and exact hash-matching source snapshots are retained. No
statement was weakened to make a failing control pass. Targeted build 05 passed
3295 jobs with no warnings and all 18 new pure-kernel guards.

Independent root review passed both frozen source hashes: Schrödinger signs,
current/conservation, local phase differentiation, imbalance sign, exact populated
solutions, derivative-uniqueness falsifier, voltage calibration and amplitude
error bound. See `independent-review.json`. Full-build status and exact commands
belong to `validation.json` and the follow-up receipt below.

`preservation.json` verifies bytewise preservation of the old Josephson theory,
validation declarations, complete experiment metadata, root imports and toolchain
pins. Existing tracked files were unchanged at the audit. There are no new
experiment rows or edits to measurement values, uncertainty, bands or empirical
certificates. Root imports remain an integrator decision: importing the new
validation bridge brings the new theory transitively. The private full build is
local compilation evidence, not independent clean kernel replay, hosted CI,
integration, publication or public readback.

## Full-build follow-up

2026-10-17T17:55:55.875013+00:00: full root plus explicit bridge wrapper build **PASS (9081 jobs)**.
Reviewed source hashes stayed unchanged; new modules have no warnings.
The compressed full log and source receipt are retained. Existing warnings in
other root dependencies are not new-module diagnostics. See `validation.json`.
