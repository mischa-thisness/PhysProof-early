# Compassionate intelligence: review and reproducibility package

Start with `Papers/compassionate-intelligence/compassionate-intelligence.pdf`.
The paper contains approximately 12,000 words, 14 numbered mathematical results,
corollaries and counterexamples, 27 references, two original figures, an empirical
validation map, a prospective protocol, and a reproducibility appendix.

This is a research manuscript prepared for review. No author or affiliation has
been invented. Internal agent reviews are supplied; no external peer review,
publication, clinical validation, or new human, animal, or device experiment is
claimed.

## Reading and editing

The manuscript directory includes the canonical Markdown, BibTeX bibliography,
standalone LaTeX, final PDF, figure sources and numerical illustration data,
document build scripts, internal reviews, and verification notes. `main.tex`
contains the references and vector diagrams directly; it needs no external image
or bibliography file for compilation. The Markdown regeneration path uses
Pandoc and Tectonic, as described in the nested README.

The Markdown report mirror mentioned in that README is a convenience on the
creating machine; it is not needed to read or regenerate this archive.

## Formal supplement

The archive preserves repository-relative paths. It is an **overlay and evidence
package**, not a complete clone of PhysProof or Mathlib. The formal changes were
checked over this exact PhysProof base commit:

    d558cd5f94e2acbc56dc0f920175136fc1f3cda9

The two new files are:

- `PhysProof/Foundations/InformationTheory/CompassionateDecision.lean`
- `PhysProof/Foundations/InformationTheory/CompassionateDecisionAudit.lean`

`META/compassionate-intelligence-paper/formal-changes.patch` contains those files
and the corresponding root import. To reproduce in a separate clean PhysProof
checkout at the base commit, first check and then apply that patch:

```sh
git apply --check /path/to/package/META/compassionate-intelligence-paper/formal-changes.patch
git apply /path/to/package/META/compassionate-intelligence-paper/formal-changes.patch
```

Do not apply it on top of an unrelated dirty checkout. Existing Bayesian source
files are included for convenient inspection; the complete pinned repository and
dependencies are needed to build. `lean-toolchain`, `lakefile.toml`, and
`lake-manifest.json` preserve the original dependency declarations. The
reproducibility appendix gives commands through `scripts/lake-build.sh`.

The original receipt and logs establish a targeted build, full integration build,
and an uncached axiom dependency audit of 26 new and five existing theorem roots.
The audited closures contain only standard Lean axioms and no `sorryAx`.
The receipt also records hashes for 2,172 imported principal compiled modules.
Those compiled artifacts are inventoried, not bundled here. This evidence is not
a clean-machine verification or a fresh replay of every imported declaration.

## Checking the package

After extraction, from the package root:

```sh
sha256sum -c SHA256SUMS
```

The package manifest checks file identity, not theorem truth or experimental
replication. The mathematical and empirical status of every bridge is stated in
the paper. Pinsker is sourced; selected finite coupling, numerical propagation,
and decision-theoretic arguments have complete conventional proofs. The ethical
conclusion retains an explicit normative premise. Artificial subjective
experience and the theological interpretation are not established by the physics.
