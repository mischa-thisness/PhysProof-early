# Scalar spectral construction release

This user-authorized isolated integration preserves the canonical Gemini checkout.
Its initial source checkpoint was `22e5cc7b7167fd519bdba949706117501324ff13`, descending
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

## Initial validation and provenance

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

At the initial checkpoint, all 142 Validation files remained byte-identical to its integration base. No Gemini
validation work, claimed producer source, or handwritten frontend source was edited.
The observed existing canonical runtime counter is 1002; it is not this task's
assigned session. No session number was reserved, no journal fabricated, and
`LAKE_NO_EMIT=1` prevented fallback attribution. Investigation receipts and chat
updates record progress while session assignment remains pending.

## Publication

Header, Atlas, browser, main landing and deployment evidence will be appended below
when observed. A worker submission, this local full build, a main push, and a public
readback are separate claims.

## Intermediate publication blocker and supersession

The normal Atlas producer on the initial integration failed its unchanged budget:
792,554 bytes versus 786,432. The graph bytes were preserved. An independently
reviewed optional libdeflate proposal compressed them losslessly to 762,841 bytes;
its tests and local actual-data browser preview passed. This proposal was never
applied to the reserved producer or deployed.

During this investigation Gemini landed Wave 24 at
`90088a7715d28f18fd94e1f7086405c0386547e7`, including its own lossless 7z candidate.
That landed implementation produces 758,176 bytes for our initial exact graph,
with independently verified byte-for-byte recovery. The libdeflate proposal is
therefore superseded; its narrow-handoff question no longer blocks this route.
The initial browser-proposal03 receipt applies only to the old checked source
and local candidate transport. The combined Wave 24 source requires a new full
build, regeneration and browser/public checks before publication.

## Combined Wave 24 verification

Source `5fe5cfcc43e751d43d10580ab1a38347986bc550` adopts Gemini's landed
`90088a7715d28f18fd94e1f7086405c0386547e7` validation and exact Atlas producer.
Full wrapper build03 passed 9,217 jobs with all 903 inputs unchanged and zero
missing or stale project artifacts. An independent audit rehashed 7,200 artifact
facets and verified all 142 Validation source files match Gemini's landed revision.
The selected source-bound receipt verifies this local incremental build.

Normal Atlas generation passed the unchanged 786,432-byte budget at 763,146 bytes,
with 26,448 nodes. Full artifact roundtrip checks passed. The only Atlas warning is
docstring coverage 0.745 below its advisory 0.8 target. No graph data was removed.
Header refresh03 and independent source census all report 107 axioms, exactly two
fewer with no new declarations. The full field retains locality alone; the two
constructed spectral results and raw energy-gap lemmas are pure-kernel.
Normal JS validation passed, and the narrative gate reports no overclaims, with
134 existing coverage gaps and 16 stale underclaims.

Gemini's canonical deployment was observed still uploading source files after
its Wave 24 landing. This release waits for that publication to finish before
starting its own deployment; the canonical checkout and process are untouched.

The actual-data local browser check03 passed all 56 checks, including the visible
107-axiom header, selected source-bound build receipt, served Lean source bytes,
Atlas WebGL rendering and all six selected declarations with their exact project
axiom closures. It recorded no uncaught browser exceptions.

The already reserved canonical runtime counter was observed and mirrored as 1003.
This observation assigns no session to this investigation; no global lifecycle or
fallback emission was run.

## Landed and publicly verified release

Signed publication commit `33ce2641900121984b8f8310242e1cb42b31fe96` was pushed
without force to both origin/main and sourcehut/main. All 13 reviewed fixed worker
submissions were marked integrated in the shared registry; their worktrees remain.
Gemini's active canonical deployment exited at 04:28:44 UTC before this deployment
started. No process was signaled and the canonical checkout was not edited.

The normal deployment returned exit 0. It uploaded all 900 Lean files, the exact
Atlas, paper views and current header data. Production smoke passed 16 checks,
all 11 API probes passed, and the complete header freshness gate returned zero
stale, fidelity, regression, inconclusive or instrument failures.

Public actual-data browser check03 passed all 56 assertions: visible 107 axioms,
source-bound full-build03 receipt, exact served Lean source, both retired declarations,
working WebGL2 Atlas and all six target closures. Public Atlas hash is
`49dcdf013e7b`, with 763,146 compressed bytes. The Cloudflare API returned the exact
reviewed Worker (18,215,370 bytes; SHA256
`80c4d3cf97492d16b65be3cd69311d115ccad6b6e1a93c747ba7316be32c1869`).
The exact-publication-commit SourceHut receipt also matches byte for byte.

`publication03.json`, `public-freshness03.json`, the public browser directory,
`worker-readback03.json` and the independent review records preserve the evidence.
Any subsequent receipt-only commit is a records descendant of the published
revision; it is not another Lean build or deployment. The separate proposed
Margolus-Levitin pair remains excluded from this 107 count pending coordination
of its Gemini-owned validation-guard migration.
