# Environment replay scope documentation and migration audit

This isolated successor starts at signed `715e0f4da87d57e6cd5e1a79045735785e93118c` under task `lean436-replay-scope-docs-2026-10-23`. It changes only the live audit manual and this evidence directory.

The manual now describes the bundled sequential replay accurately: safe, non-partial project declarations are checked against trusted imported environments; unsafe and partial declarations are skipped and existing project/native axioms are permitted. It names the census receipt and distinguishes selected strict six-checker verification. Historical session-803 resource figures are explicitly historical, and the replay lock is described without implying that it serializes unrelated builds. A process failure is never presented as passing merely because no diagnostic text was counted.

The accompanying read-only migration audit inspected combined source through `3b4689feb9481c8857517f3276a31a1314606a8f` against retained canonical base `d51a094084613af61f0ade24dea61fe793e8312c`. Exact observations and limitations are in `source-review.json`. The two implementation findings (scope missing from CLEAN summary/cache text, and a silent nonzero process exit misclassified as pass) were sent to the coordinator and delegated to the kernel worker under its existing envcheck ownership. This documentation commit does not claim those code fixes are complete.

Validation: twelve source/documentation consistency checks passed; `git diff --check` passed. No executable source changed and no Lean rebuild was run. Bundled and shell replay regression suites are owned by the kernel worker's separate implementation change. No other checkout, lifecycle, report generation, or publication state was modified.
