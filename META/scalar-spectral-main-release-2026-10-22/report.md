# Scalar spectral construction release

This user-authorized isolated integration preserves the canonical Gemini checkout.
Its source checkpoint is `22e5cc7b7167fd519bdba949706117501324ff13`, descending
from fetched `17f197c73417a9710c358e8d4728b5e81f939bfa`.

## Proved changes

Two actual scalar-field axioms retain their original types and become a constructed
definition and a theorem: `freeScalarField_jointSpectralMeasure_axiom` and
`freeScalarField_spectralCondition_axiom`. Their retained names are API compatibility,
not axiom declarations. Root retirement guards and strict source guards pin this.
The construction combines real mass-shell L2 multiplication, the completed symmetric
Fock sectors, measurable-map and compressed PVMs, countable orthogonal direct sums,
and identification of the actual Stone generators. No locality premise is used in
the two constructions. The complete free scalar field now retains exactly locality
as its project axiom dependency.

The additional `ScalarMassGapConstruction` module proves the actual constructed
energy measure has a gap at `2*pi*m`, derives the weaker threshold `m`, and transfers
that gap to the actual free-field Hamiltonian. The public
`freeScalarField_massGap_unconditional` theorem has no spectral hypotheses. Its
full-model statement retains the existing locality dependency. This is not an
extra axiom retirement, a proof of locality, a sharpness result, or a complete
spectrum classification. Existing conditional statements remain available unchanged.

## Validation and provenance

Full wrapper build02 passed 9,217 jobs. All 903 source/configuration inputs were
unchanged throughout, with zero missing or stale project ileans. The source-bound
receipt verifier returned `verified: true`. This is a local incremental Lean build,
not an independent clean multi-kernel replay. Worker source modules also have exact
receipts, strict axiom guards, honesty scans, and independent mathematical reviews.

Build01 passed Lean but failed the separate artifact freshness audit for 772 reused
files. That failed audit is retained. For precisely those byte-identical inputs,
we copied genuine source metadata from a stopped, previously verified own release,
using `copy2` after validating prior receipt/Git/source/artifact identities. We did
not invent timestamps or modify freshness gates. All changed and new inputs were
excluded. `verified-predecessor-metadata.json` records this lineage; build02 then
independently passed the normal unchanged-input and artifact-freshness checks.

All 142 Validation files remain byte-identical to the integration base. No Gemini
validation work, claimed producer source, or handwritten frontend source was edited.
The observed existing canonical runtime counter is 1002; it is not this task's
assigned session. No session number was reserved, no journal fabricated, and
`LAKE_NO_EMIT=1` prevented fallback attribution. Investigation receipts and chat
updates record progress while session assignment remains pending.

## Publication

Header, Atlas, browser, main landing and deployment evidence will be appended below
when observed. A worker submission, this local full build, a main push, and a public
readback are separate claims.
