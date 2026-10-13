# Sharp finite classical teleportation ceiling

Author: Codex classical teleportation proof worker.
Investigation: `teleportation-derivation-2026-10-13`; no session assigned.
Branch: `codex/teleportation-derivation`.
Base: fetched `origin/main` at `add8b652ac539b04de6490baabed89bc7f7070ca`.

The Micius validation now consumes a derived sharp two-thirds classical ceiling.
Every finite measure-and-prepare qubit strategy has equal-weight six-Pauli-input
average fidelity at most 2/3. Its data are arbitrary PSD POVM effects summing to
identity and arbitrary PSD trace-one prepared states. The corresponding Choi
matrix is proved PSD and trace-normalized, and its packaged CPTP map is proved
equal to the original Born-probability measure-and-prepare action. No covariance,
symmetry or fidelity premise is imposed on arbitrary channels.

The bound follows from the exact Pauli second moment and positivity of the trace
pairing. An explicit six-outcome Pauli measurement-and-preparation strategy has
map `P ↦ (P + trace(P) I)/3` and fidelity exactly 2/3 on every pure input. This
establishes sharpness in the same model. A uniform pure-input guarantee therefore
cannot exceed 2/3. A fixed-output channel scores one on a known input, explicitly
refuting the mistaken pointwise interpretation of the ceiling.

The existing encoded Micius interval [0.79,0.81] lies strictly above every such
classical six-state mean. Every original validation declaration is preserved
modulo comments/whitespace; the entire experiment YAML is byte-identical. All
three measurement records, uncertainties, and registered bands are unchanged.
The shifted-interval control rejects [0.59,0.61], and the attaining channel rejects
a proposed lower ceiling 0.66. These are mathematical controls, not new data.

## Scope and primary sources

The result covers finite deterministic normalized measure-and-prepare channels,
the six-state average, and a uniform guarantee over all pure inputs. It does not
formalize a Haar integral, continuous-outcome POVMs, arbitrary postselection,
statistical significance, source authentication, or apparatus identification.
The experiment-to-model bridge remains conditional on external physical and
sampling justification. The existing Sycamore and entanglement-distance entries
are preserved and are not upgraded by the teleportation theorem.

[Ren et al., Ground-to-satellite quantum teleportation](https://arxiv.org/abs/1707.00934)
reports six input states from three mutually unbiased bases, average 0.80±0.01 and distances up to
1400 km. This source was read 2026-10-13. The Nature DOI is
[10.1038/nature23675](https://doi.org/10.1038/nature23675).
[Massar and Popescu, PRL 74, 1259](https://doi.org/10.1103/PhysRevLett.74.1259)
is the optimal state-estimation reference; the publisher abstract was read, but
its paywalled full text was not used to assert formal equivalence with our finite
proof. The mathematical bound is independently established by the Lean code.

## Validation and preservation

All builds use `bash scripts/lake-build.sh`, `LAKE_NO_EMIT=1`, explicit worker and
investigation identity, and a private writable COW `.lake` seeded from the
completed cloning worker. Replayed traces retain historical absolute paths;
new compiler invocations use this worker's own `.lake` and source paths.
The cache seed is local reuse, not evidence of an anonymous clean bootstrap.

- `targeted-build.log.gz`: physics plus validation target, 8313 jobs PASS.
- `full-build-final.log`: final full wrapper build,9055jobs PASS. The earlier full log is retained as `full-build.log.gz`.
- Strict `assert_pure_kernel` guards cover the bound, attainer, CPTP bridge,
  state preservation, validation bridge and negative controls.
- Printed capstone and experimental bridge axiom closures contain only
  `propext`, `Classical.choice`, `Quot.sound`.
- `preservation.json`: unchanged source data, intervals and existing declarations.
- Scoped detectors use byte-identical copies of the two claimed Lean files;
  27 theorems scanned, zero conditional-form/tautology, vacuity or unused-hypothesis
 findings. These source scans supplement kernel guards; they are not semantic
 proof review.

## Integration request

Merge the exact submitted SHA after independent review. The new physics module
is transitively reached through root-imported `TeleportationTest`; add an explicit
root import if the integrator's module policy requires it. Regenerate canonical
stores and review the single `teleportation_fidelity` derivation row with exact
source pins and the limitations above. The new source marker is
`PhysProof.teleportation_classical_ceiling_matches_derived`.
Keep reviewed-bound status distinct from source-audited measurement status.
The header, derived modal, empirical inspector and node details must expose the
same limited claim. Reconcile any generated narrative/glossary source pins
without overwriting historical records. Publication belongs to the designated
integrator, not this branch.

A useful change in understanding: the same six-input algebra both bounds every
classical strategy and constructs a strategy attaining the bound uniformly.
The fixed-output counterexample makes the interpretation boundary inspectable:
excellent fidelity on one known state establishes no universal reconstruction.
