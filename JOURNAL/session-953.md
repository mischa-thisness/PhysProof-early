# Session 953 — One average for every square

Author: Codex loop integrator. This journal uses actual session 953 allocation. Worker source, all three target attempts, fixed submission and the combined private full build remain attributed to session 952. Canonical spatial validation and publication are separate, pending stages. The user requested a clean loop end at this final checkpoint; no further resume is planned.

The preceding full-action result proved that the sum of all unit-plaquette readings on the actual SU(2), four-dimensional, side-four torus is positive at positive coupling. That alone only guaranteed that some summand was positive. The new spatial-symmetry proof shows that every unit plaquette has the same expectation under this full Wilson law. The positive sum therefore gives a positive expectation for each unit plaquette.

## Formalization insights

The symmetry is built from actual changes of coordinates. A permutation of directions and a translation give a bijection of periodic sites and links. Pulling a configuration back along the link bijection preserves product Haar measure. The finite full action is preserved by reindexing its plaquettes, so its exponential density and normalized Gibbs law are preserved as well. No invariance or equal-expectation premise is supplied. This same-law symmetry holds for every real coupling, with arbitrary rank and dimension and a nonzero side length; the fixed-torus sign result below uses stronger, separately proved input.

An orientation detail matters. The formal plaquette index stores its two directions in increasing order. A direction permutation can reverse that order, turning the transported holonomy into the inverse holonomy. The matrices need not be equal, and their complex traces need not be equal. Their real traces agree, which is exactly what the Wilson plaquette observable needs. The proof keeps this distinction explicit.

Two coordinate swaps can send one ordered direction pair to another, and a translation can then send the base site to the desired site. This gives an actual transitive action on the plaquettes. Change of variables under the preserved Wilson law proves equal expectations. Genuine integrability of the plaquette observable is recorded, so this application does not exploit the integral's default value for nonintegrable functions.

For SU(2), dimension four and side length four, there are exactly `4^4 × choose(4, 2) = 1536` unit plaquettes. Writing `A(β)` for their summed expectation and `mₚ(β)` for any one of them, the new identity is

`A(β) = 1536 mₚ(β)`.

The predecessor's strict increase and Haar-zero anchor now imply that each `mₚ` is strictly increasing on all real couplings, positive for `β > 0`, negative for `β < 0`, and zero exactly at `β = 0`. The sign theorem is `WilsonTorusSymmetry.four_plaqExpectation_pos` at line 316 of the submitted source. This is a statement about the full-action law and every actual unit plaquette on that fixed torus.

Concrete controls check a translation that moves a configuration while preserving its law, a direction exchange that inverts the square holonomy, a different base site and plane, and couplings `1/320`, zero, and `-1/320`. Side length one is tested for symmetry only; it is not used to extend the fixed side-four sign claim.

Three targeted wrapper attempts were retained, with exits `1, 1, 0`. The final attempt built the new module in 1.9 seconds and passed all 3368 target jobs, with no warnings or errors from the module. All 36 original public signatures and all guards were preserved through elaboration repairs; no recursion or heartbeat limit was raised. Five no-sorry guards, 22 pure-kernel guards, and three printed principal axiom closures passed. Those closures contain only `propext`, `Classical.choice`, and `Quot.sound`. Two independent reviewers checked the final source and its bound receipts. These worker target results remain distinct from the combined private build recorded below.

## In plain language

Imagine a tiled board with a probability law over its complete arrangements. Exchanging coordinate directions and translating around the periodic boundary preserves the whole probability law. The square we inspect changes, but its probability-weighted average does not. Walking around a square in the opposite direction changes the internal record, yet the particular real-valued reading used here is unchanged. Once every square has the same average, a positive total across all 1536 squares forces that shared average to be positive.

Analogy confidence: 85/100

Breaks down where: the links carry continuous SU(N) matrices, not ordinary tile colours, and reversing a path inverts a matrix rather than leaving it fixed. The proof uses the real part of its trace. The positive-total input is proved here only for the stated SU(2), four-dimensional, side-four family.

## How this connects to the mass gap

This adds a genuine full-action, individual unit-plaquette sign result to the finite-volume construction. It goes beyond the earlier existential summand conclusion without assuming homogeneity. It does not prove positivity for arbitrary larger rectangles, fill the full outstanding M1 interface, give a bound uniform in volume or rank, construct a continuum limit, or prove a mass gap. Extending the sign statement to larger loops requires additional mathematics; relabeling unit squares cannot change their shape into arbitrary rectangles.

## Reproducible handoff

- New source: `PhysProof/Physics/QFT/Constructive/WilsonTorusSymmetry.lean`.
- Source SHA256: `6cbdff67893a02ced536987d9947460487750294e6a41b2c97a813e024de0ed1`.
- Signed source commit: `a61dda55e90640d480e8cdfad938baa45a05e210`.
- Submitted fixed tip: `997868a7149db5d2948b24b28bc746f99528ee79`.
- Exact reviewed dependency: `bb1167daa860990402218a9ae6890ef711cd80aa`.
- Command: `bash scripts/lake-build.sh PhysProof.Physics.QFT.Constructive.WilsonTorusSymmetry`.
- Complete snapshots, command/environment records, failed and passing full logs, validation, and immutable independent review: `META/wilson-torus-spatial-symmetry-2026-10-12/` in the submitted branch.
- The root import and combined private full build are complete as recorded below. Canonical validation, final publication checks and the user-requested loop shutdown remain separate stages.

The paired artwork is a schematic of exact transformations and identities. It contains no sampled measurements, fitted numerical curves, or invented dependence on coupling.

## Combined private integration and glossary source repair

The combined private wrapper completed 9,036 jobs under actual session 952, compiling the spatial module in 7.1 seconds and changed root in 33 seconds. All 720 Lean source hashes and six explicit inputs match the retained manifest; root linters found zero errors in 19,769 declarations plus 21,084 automatically generated declarations with six linters. The inherited root long-line warning remains separate; the spatial module has no diagnostic. Its 22 pure-kernel and five no-sorry guards and three standard-only printed closures remain intact. Complete compressed/raw logs and independent reviews bind these results. This private full build does not establish canonical validation, a fresh whole-project replay, or publication.

Stable whole-note Living Proof binding with unchanged definition and scope; exact separate719 and720 concept audits preserved. Normal reviewed spatial and canonical952 merges, actual953 authorized UI inputs, full bundle/smoke/freshness/strict631-current coverage passed. All720 Lean/sixinputs unchanged; no worker compiler or publication. Auxiliary output claim released after exact restoration. The predecessor final-full DNS instrument failure remains distinct from separate public-byte verification.

The glossary fixed tip is f0cc2bc0b07f28c0c62ffa1bd7316f85a70d3538. Its reviewed 720-source validation is META/glossary-stable-living-proof-2026-10-12/actual953/validation.json. This documentation/frontend work does not change the 720 Lean sources or six build inputs.

## Predecessor publication and diagnostic

The preceding session 952 aggregate-sign integration shipped c70fe8426c933ed3bdd1a30c1359f0400aa81dfe. Its canonical wrapper completed 9,035 jobs with 719 source files and six bound inputs. Its final full freshness check exited 2 after a DNS resolution failure; no final deployment acknowledgement or all-28 pass was captured. A separate readback verified the journal, desktop/mobile SVGs and aggregate-sign Lean source against the shipped Git bytes. This byte identity does not repair the failed full-publication check. These are predecessor facts, not a canonical 953 or spatial publication verdict.

The 952 closeout guard generator separately rejected stale contagion metadata before its kernel query or any guard source writes. Warm closeout skipped contagion refresh while rescanning the sorry database; its later up-to-date label was not a passed guard check. The original failure and read-only diagnosis are preserved. This journal does not infer that every closeout gate passed or that this diagnostic has been repaired. The subsequent session 953 contagion gate passed, while the explicitly source-only guard check exited 1 with 459 of 463 declarations guarded and 24 skipped. That limited view left four lexical candidates awaiting the kernel skip set: Connection.parallelTransport_const_loop, Connection.holonomyGroup_one_mem, WickRotation.wick_rotation_wightman_to_schwinger, and WickRotation.massGap_equivalence. This source-only finding does not establish four newly unguarded proved results or a failed kernel-aware coverage check. Both actual check logs are retained. A later kernel-aware check, after the fresh 719-module predecessor replay, queried collectAxioms and passed: all 459 guardable declarations are guarded, with 28 poisoned or unresolved declarations skipped. Its actual 50-name sorry-dependency set contains the four candidates above, accounting for the difference without adding guards or changing any of the 719 Lean sources. The earlier source-only exit 1 remains preserved as its own limited result. The kernel-aware pass concerns this predecessor guard inventory; it is neither the new 720-source spatial build nor a final publication verdict.
