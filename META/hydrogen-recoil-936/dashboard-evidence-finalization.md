# Finite-mass dashboard evidence: handoff and finalization

Authored by the research agent for session 936. Checked at 2026-10-10T18:46:37.536741+00:00. This note records authored metadata and documentation checks, not an independent Lean replay or publication receipt. The coordinator reports a successful full wrapper build of 8,999 jobs; the coordinator owns its receipt, final hash binding, catalogue generation, integration and deployment.

## Authored changes

The existing hydrogen trail and source audit now include the displayed finite-mass model, its mass-input bridge, centroid cancellation, signed shift, required omitted correction combination and additional failed comparison. The trail also follows actual radial states into the displayed-energy exclusion and shows a positive first-line fit. The exact measurement annotation remains unchanged. The ten existing source-audit records are retained; unrelated trails, reviews and historical integration notes are unchanged.

`data/progress-evidence.json` gains one scope card. Its global `reviewed_revision` remains `36014a716d72497687901dd1bd1ad13618a69b42`. `ROADMAP.md` and `docs/VALIDATION-AS-PROOF.md` explain the new milestone and the remaining physical derivation. The hub is `PhysProof.unified_validation_with_finite_mass`, preserving every prior certificate. These consequences reuse the two existing optical observations and the existing adjusted mass input; they add no benchmark observation. One additional registered refutation is expected (88 total, per coordinator), pending final regeneration and measured counts.

## Model and source boundary

[CODATA 2022, Eq. (30)](https://arxiv.org/html/2409.03787v1#S3.SS1.SSS1) specifies the displayed finite-mass expression. In electron rest-energy units, with `r = mp/me`, `mu = r/(1+r)`, `x = alpha^2` and one-body Dirac energy `f`, the retained energy is

```
1 + r + (f - 1) mu - (f - 1)^2 mu^2 / (2 (1+r))
  + (1-delta_l0) x^2 mu^3 / (2 n^3 r^2 kappa (2l+1)).
```

The two signed angular factors for the 6P states are `kappa = +1, -2`; their 1:2 centroid cancels this displayed angular term exactly. The S term is zero. Writing `f = 1 - x b`, the common reduced-mass factor cancels from the transition ratio and the retained binding becomes `b + q b^2`, where `q = x r / (2 (1+r)^2)`. Lean proves the conversion and the model consequences; the physical finite-mass law is specified, not derived from project axioms. The all-positive-mass statement is an algebraic property of this expression on the stated coupling box, not a claim that the truncation has uniformly controlled physical accuracy for every mass.

The implemented mass envelope is **[1836.15267, 1836.15268]**, containing the existing [CODATA adjusted input](https://physics.nist.gov/cgi-bin/cuu/Value?mpsme%7Csearch_for=mass+of+proton), 1836.152673426(32). No independence of the adjusted constants or joint confidence level is asserted. The implemented squared-coupling envelope remains [0.0000532513540, 0.0000532513549]. The new exact rational ratio enclosure is **[0.29629804737761, 0.29629804737852]**. After calibrating the first line, the model shifts the second prediction by **[-5,148,000, -5,142,000] Hz** and requires **[1,067,167,000, 1,067,171,000] Hz** from the omitted combination.

The earlier `research-recoil.md` calculation used a much narrower mass box [1836.152673394, 1836.152673458] and a different conservative outer remainder interval. It is retained as historical research, not substituted for the current theorem's broader input box or current enclosure. The current Lean numbers above govern the authored dashboard text.

If `nu12 = scale T12 + delta12` and `nu26 = scale T26 + delta26`, the obligation is

```
1,067,167,000 <= delta26 - ratio * delta12 <= 1,067,171,000  (Hz).
```

This is a necessary condition for a future model to fit both stored intervals, not a measured isolated Lamb shift or a fitted correction validated by those same data. Its interval width encloses input and numerical variation, not the omitted physical remainder. Higher-order recoil, radiative and finite-size terms, covariance and the measurement model remain open. The apparatus photon-recoil and hyperfine corrections already included in the centroid must not be applied again. See [research-recoil.md](research-recoil.md) for primary-source conventions and why published uncertainty estimates do not establish a rigorous uniform radiative remainder.

## Final hash binding required

The hydrogen entry in **both** `data/validation-trails.json` and `data/validation-evidence-reviews.json` requires final review of these five input paths:

| Input | Current metadata state |
|---|---|
| `PhysProof/Validation/ParticlePhysics/Hydrogen2026Test.lean` | Prior hash retained; new band and refutation changed this file |
| `PhysProof/Physics/Quantum/CoulombFiniteMass.lean` | `PENDING_FINAL_SOURCE_REVIEW` |
| `PhysProof/Computable/HydrogenRecoilEnclosure.lean` | `PENDING_FINAL_SOURCE_REVIEW` |
| `PhysProof/Validation/ParticlePhysics/HydrogenRecoilTest.lean` | `PENDING_FINAL_SOURCE_REVIEW` |
| `META/hydrogen-recoil-936/research-recoil.md` | `PENDING_FINAL_SOURCE_REVIEW` |

The pending marker is deliberately not a SHA-256 digest. The current schema accepts it but its exact hash comparison makes the review noncurrent. No final source-review badge is asserted by these edits. Review the frozen contents before replacing these markers and the changed old input hash with actual digests. Retain old hashes that still match; do not refresh unrelated reviews merely to produce green badges.

The coordinator should verify the stable full-build receipt and source fingerprint separately; refresh compiler dependency evidence and the catalogue after binding reviews. A current source audit does not itself prove local compilation, clean independent replay, publication or project-axiom derivation. Keep the historical `integration_revalidation` note intact. If the global progress `reviewed_revision` needs updating after the concurrent merge, review the entire authored progress record against the resulting source before rebinding it; this handoff does not authorize treating all old entries as newly reviewed.

The negative comparison is located in `Hydrogen2026Test.lean` alongside the existing datum: `hydrogenFiniteMassBand` and `hydrogen_refutes_finite_mass_band`. This preserves the generator's file-local provenance join without copying the observation. The actual displayed-energy model bridge, quantitative correction and finite-mass certificate are in `HydrogenRecoilTest.lean`. Final generation must confirm that all three model comparisons remain visible, the new refutation joins this existing row, and no duplicate row is introduced.

## Read-only validation performed

- All three edited JSON files parse. Unrelated records, historical integration metadata and the exact hydrogen measurement annotation equal their pre-edit values.
- The ten source-audit records are retained. The evidence-review parser accepts their schema and exact row joins against the existing benchmark data.
- Nine source audits are current; hydrogen is intentionally noncurrent until the five input paths above are reviewed and bound. The hydrogen derivation trail is likewise noncurrent.
- Every hydrogen trail and audit step names an existing declaration in its stated file, including the moved negative comparison. Every cited step file has an input key.
- Exactly one progress card was appended; the prior cards and global reviewed revision were preserved. The new card's declaration line numbers were refreshed after the coordinator's stable-source notice.

No Lean file, generator, generated dashboard file or build receipt was changed by this metadata subtask. No build, lifecycle command, commit or publication was run by the research agent.
