# Project, Lean, graph, data and operations source reviews

This batch reviews all 185 assigned pending terms from catalogue revision
`4aa3d046db74ae1f0c6d377a11b331bb6dac66e4` against repository source revision
`1b243a5077a9464ed7bb6b209b4407e67916832b`, installed Lean 4.30.0-rc1 sources,
pinned Mathlib sources and the cited external primary publications.

The completed set contains 31 vocabulary, 64 Lean, 13 data, 41 operations and
36 graph entries. Ninety entries retain their full wording after direct review;
95 receive corrections. Every entry has a complete canonical replacement plus
its source list, local source hashes where applicable, exact line ranges or
named sections, findings, rationale and disposition. No entry remains unresolved.

The review covers each definition, scope statement, example, analogy and visible
illustration labels. It distinguishes implementation behavior from documentation
claims, literal Lean statements from their intended interpretation, source
inspection from replay, and benchmark containment from scientific validation.
No canonical glossary, Lean source, immutable history or production asset was
modified by this branch.

Representative substantive corrections include:

- Pinned `native_decide` generates a computation axiom; `sorry` does not itself
  populate the project ledger. Axiom collection traverses types and values and
  may use imported cached dependency records.
- Pinned Mathlib's `polyrith` backend is defunct. Tactic names do not provide a
  universal automation guarantee, and `convert` can generate stronger goals
  than necessary.
- Worktree isolation requires the current path-claim and integration protocol;
  a separate checkout grants no independent publication authority.
- The graph's curated edges, degree proxies, spectral statistics and display
  lenses do not measure proof validity, physical quantum states or independent
  confirmations. Atlas positions are quantized, filtering omits nodes, and
  historical timelapse is not a replay of exact prior theorem statements.
- Interval containment differs from precision-level prediction agreement.
  The populated empirical AWARENESS benchmark uses a different predicate from
  Core A4; its sanity windows and separate Rydberg relative bound do not prove
  agreement within the measurement uncertainty.
- An unconditional bridge constructs a minimal `Unit` system with an
  always-genuine classifier. The digital-bootstrap verified variant does not
  use the typechecker-soundness premise and does not link the BF run to the
  typechecker verdict.
- Authored philosophical classifications and their count theorems do not prove
  their interpretations. Permanent-admission propositions can have cheap
  witnesses; their intended questions remain in the accompanying prose.
- Compression does not imply understanding. IIT 4.0 distinguishes system
  integration from structure integration; sparse-cone geometry does not prove
  a conscious language-model workspace.

## Validation and integration

`validate.py` checks all 185 receipt identities, full records and source hashes,
compares repository evidence with the pinned Git revision, and substitutes the
replacements into the frozen 624-entry catalogue in memory. It reports no
receipt errors, no structural errors in owned terms and no introduced structural
errors. There are 183 distinct sources, including 166 with locally checked hashes.
The existing coverage test suite passes all 28 tests. `git diff --check` passes.

The frozen 624-entry baseline has nine out-of-scope entries referencing its
resume-audit receipt, which is absent from this fresh-main worktree. Their 18
missing-reference diagnostics predate this batch and are retained explicitly in
`validation.json`; they are not hidden as a whole-catalogue pass. Integration of
the baseline branch supplies that receipt.

Apply the complete `entry` objects by stable ID after integrating the intended
baseline. Do not interpret the review flag as a fresh compiler run, empirical
replication, exhaustive philosophical verification, or approval to publish.
The integrator must rerun source-freshness, glossary generation and interaction
checks on the combined tree. `manifest.json` lists each receipt hash and the
source inventory. The batch is limited to its claimed evidence directory and is
submitted through the coordination registry at its exact committed tip.
