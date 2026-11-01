# Source-only refresh of the 18 selected roots

At fixed commit `a45df3cc18b83246bf5fa7a4647ba3ddd7583acd`, no new
semantic-scope blocker was found for the 18 propositions described in
`verification/proof-contracts.json`. Every name has an individual reason,
its literal source statement and source hash, its scope limits, and its
project import closure in `source-scope-refresh.json`. `source-statements.md`
provides the readable statement/reason view.

The selected roots reach 179 project source modules. All 179 are byte-identical
between `4f5c5ada31397ffb2759011d7d7f790deed67be8` and `a45df3cc`.
The only two Lean files changed across those commits are `HaagKastler.lean`
and `FreeScalarUniformCovarianceTransfer.lean`; neither is in this closure.
The selected manifest, contracts, toolchain and both dependency configuration
files are also byte-identical. The source closure is a file-level import
graph, not a freshly exported declaration dependency graph.

The actual retained prior scope review is
`META/honesty-evidence-2026-10-31/contract-scope-review.json`, SHA-256
`7495f7d2c77504ae82db258f5e1869ffc8328e4c3ecc3212ebe34fb21ba36660`.
It binds the same manifest and contract hashes and records 18 decisions at
source commit `8662eb646037bcf304b973d225dbe65f7fb7b19a`. The task's initially
named `META/release-acceptance-2026-11-01/admission-review/contract-scope-review.json`
was not an existing artifact; the admission-review directory held a future
acceptance plan. The prior reviewer confirmed the correct retained location.

Ten files inside this closure changed between that older `8662eb64` source
and the current source. Their comment-removed nonblank code lines are equal,
with string contents and indentation retained. The artifact records both
full-file hashes and this bounded lexical comparison. In particular,
documentation corrections concerning transfer positivity and the Wilson
square-root filename do not enlarge any selected theorem. This comparison
does not recertify historical compiled type or definition-closure hashes.

The independent Wilson, E8 and six-root Poisson/bridge/It-from-Bit reviews are
bound by their exact retained hashes. The current scope still distinguishes
finite-model mathematics from physical interpretation: the mass-gap-named
bridge target is an identity for a supplied positive numerical envelope;
`it_from_bit` is a finite-list Brainfuck decision correctness theorem; the
Wilson targets prove specified finite-lattice statements; the E8 targets
concern the actual constructed mathematical objects.

No build, import/export, external checker, public clone or release admission
was run by this review. No execution acceptance or `proof-release-review`
attestation is produced here. A future compiled report must be bound to its
actual source and checked for all 18 names, types, definition closures and
allowed axiom policy before any execution or release review can be issued.
The two out-of-closure Lean changes remain subject to their own whole-project
and semantic review.

Reproduction command, run in this worktree (the writer is create-only):

```text
PYTHONDONTWRITEBYTECODE=1 python3 META/release-final-acceptance-2026-11-01/selected-scope-review/refresh-source-scope.py
```

It exited 0. It reads fixed Git objects, writes only this directory, and
records every Git command's arguments, exit code, output hash and byte count
in `commands.json`. The immutable output identities are in
`artifact-index.json`; the final readback receipt additionally binds this
explanation.
