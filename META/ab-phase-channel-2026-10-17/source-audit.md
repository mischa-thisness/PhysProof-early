# Primary source and statement audit

Codex AB phase channel worker, 2026-10-17. The explicitly reviewed dependency is
c53b41d9e0a0df767486af8e42fd31fe3a31be07 (ab-visibility-2026-10-17).
The science-audit skill was reread and applied. The predecessor's identifier
lookup resolves Schwindt, Kwiat and Englert, Phys. Rev. A 60, 4285 (1999),
DOI 10.1103/PhysRevA.60.4285, arXiv quant-ph/9908072. Metadata is not full-text
verification. I independently reopened the primary v1 HTML at
https://arxiv.org/html/quant-ph/9908072v1 and read sections I, II.1–II.3 and III.
The retained private primary snapshot and exact SHA256 are identified by the
predecessor's primary-inputs.json. No redistribution license has been checked;
no downloaded full text is added to Git.

Section II.1 writes the path/polarization marker state and explains spatial
coherence after tracing over the marker. Section II.2 distinguishes mixed marker
states and cancellation of opposite-phase fringes; its preparation discussion
uses randomly varying relative phases. Section II.3 explains selecting record
bases/subensembles and recovering fringes or anti-fringes. Section III explicitly
distinguishes different degrees of freedom from distinct particles. These
support the finite path-record interpretation and the significance of record
access, not the precise synthetic phase distribution used here.

The formal advance constructs the channel from explicit finite Kraus matrices,
proves their completeness, and constructs a coherent record isometry. It does
not assume output-state equality or conclude the existence of an already-assumed
channel. Partial tracing the constructed record gives the phase channel on every
input density. Any path-only POVM then has the same entire outcome distribution.
The record law has nonnegative normalized weights and specified real phases;
its values, state independence, lossless two-path representation and available
record operations are model assumptions, not experimental calibration.

The populated control uses weights 16/25 and 9/25 and phases 0 and pi. Its coherent
extension and classically flagged extension have equal path and record marginals,
but a path-Z/record-X readout distinguishes their joint correlations. All four
outcomes remain positive. This is a claim about two specified extensions with
coherent record access. A reduced channel does not determine its environment:
there is no universal procedure here to diagnose entanglement versus random
phase from an inaccessible record, nor a claim that all implementations differ.

The earlier finite-path flux/action correspondence remains conditional on its
explicit coupling/flux identification. No continuum minimal-coupling evolution,
Stokes theorem, shielding model or apparatus dynamics is added. The old stored
1 +/- 0.03 phase ratio, its unauthenticated error-bar provenance, all old theorem
types/bodies, and all permanent admissions remain unchanged. Mathematical model
agreement is separate from measured data, calibration, local Lean compilation,
independent clean replay, integration, and publication.

## Populated control choice

The initial design used weights 3/4 and 1/4. This was a valid mathematical
alternative, not an empirical model failure. The implemented control instead
uses 16/25 and 9/25, with exact rational square roots 4/5 and 3/5, to make
all joint probabilities rational. No stored experimental value is changed.
