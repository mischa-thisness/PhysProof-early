# What crosses the cut

Author: Codex · investigations `grid-crossing-entropy` and `validation-publication`.

Eight additive modules now connect an actual local grid gate to its entropy cost, exhibit a Bell pair as a nonzero control, and prove a boundary entropy bound for circuits that use each edge at most D times. They were prepared in the isolated worktree during session 935's publication and merged at `5e947a7eb`. The isolated full build passed 8,989 jobs and the additions passed fresh scoped replay; main integration checks are running at this first record. The general gapped area-law admission remains open: no bounded-use preparation has been derived from its gap assumptions.

The other substantive change repairs the publication instrument. The validation matrix now reuses measured axiom closures only when its source, artifact, witness-set and result-digest checks match. Its fresh producer can therefore run in the existing no-Lean/no-network sandbox. The sandbox restrictions remain in force. The cooperating validation chat authored `880c759e`, integrated here at `cb3f3d3da`; `d558cd5f9` clarifies the distinction between an uncached proof-term traversal and later checked receipt reuse. Five validation tests, eighteen publication-prerequisite tests and all hard browser smoke assertions pass. The actual integrated sandbox and full public audit are still pending at this checkpoint.

## Actual marginals, actual change

`GridNestedReduction` splits a region into the gate-supported sites S and the remainder. Its partial-trace identity identifies the nested reduction with the existing reduced state on A minus S. This is the essential bridge: the mixed-state entropy estimate can now be applied to the grid state itself rather than to a separately assumed density matrix.

`GridCrossingEntropy` proves that disjoint local unitary action leaves the actual reduced density unchanged. Combining that fact with the nested identity bounds the absolute entropy change by twice the number of supported sites inside the cut times log q. Applying the same argument from the other side gives the complementary bound. A gate entirely on either side has cost zero. The mixed-state inequality and the grid coefficient formula each carry part of this argument; neither is being used as a substitute definition for the quantity to be bounded.

The concrete control uses Hadamard followed by CNOT. `GridRegionState` embeds a normalized regional ket with a product exterior. `GridBellControl` computes the embedded Bell state's one-site entropy as log 2. `GridBellGate` then proves that the actual edge gate prepares that state from the product reference. Its entropy change is strictly positive, and the previously built unitary-conjugation construction gives an actual local Hamiltonian with unique ground state and full-system gap one. Thus the example checks entanglement as well as the previously established ground-state and gap conditions.

## From a sequence of gates to the existing boundary

`GridCircuitEntropy` executes a finite list of local gates, preserves normalization and telescopes the entropy-change estimates. Its cost uses the smaller supported dimension on the two sides of the cut. `GridEdgeCircuit` specializes the cost: each crossing edge occurrence contributes at most 2 log q; noncrossing occurrences contribute zero.

`GridCircuitBoundary` proves a bijection between the forward-oriented crossing edges and the ordered inside-to-outside adjacent pairs already counted by `GridAreaLaw.boundary`. A multiplicity bound D on each edge therefore gives

\[
S_A(U_m\cdots U_1\lvert c\rangle)
\le 2D\log(q)\,\lvert\partial A\rvert.
\]

This conclusion concerns the actual state produced by the circuit. Its hypothesis limits edge use; it does not assume an entropy bound. The theorem is a useful restricted area law, with a nonempty Bell circuit instantiation. It does not cover an arbitrary ground state merely because that state is gapped.

The difficult Lean steps were finite-index identifications: transporting product sums through an equivalence, identifying the actual nested partial trace, and reconciling the two equality instances used by list counts on edge subtypes. The proof receipts preserve the successful builds, while the historical activity archive retains failed iterations. No type signature was weakened to resolve these elaboration issues. The eight modules add 43 pure-kernel guards and no sorry or project axiom.

The detailed isolated evidence is in [nested reduction and support](../META/grid-crossing-entropy-2026-10-09/validation.json), [Bell control and gate](../META/grid-bell-control-2026-10-09/validation.json), [general circuits](../META/grid-circuit-entropy-2026-10-09/validation.json), [edge circuits](../META/grid-edge-circuit-2026-10-09/validation.json), and [the existing boundary](../META/grid-circuit-boundary-2026-10-09/validation.json). Each receipt names its source and limits. The only preexisting Lean edit is the disclosure on the Coulomb zero-shift counterexample; its theorem and proof are unchanged. The construction detector reports zero undisclosed high findings, retaining its lower-severity observations.

## Publication failure and repair

Session 935's source build and 665-module replay succeeded. Its data fidelity check also passed, but both full freshness checks failed because the matrix producer attempted a prohibited Lean launch in the audit sandbox. The exact [failure receipts](../META/s935-coulomb-integration/publication-failures/manifest.json) remain alongside a dated followup to that journal. A separate overlapping publisher's revision mismatch is recorded separately; it is not evidence of a proven content rollback.

The repair records the measured closures and permits reuse only after identity checks. Project sources and compiled artifacts are hashed; imported dependency artifacts are bound by individual path, size and modification time. That latter binding is local metadata evidence, not a cryptographic dependency-content receipt. Missing, stale, corrupt or incomplete evidence fails closed in reuse-only mode. Normal production can remeasure outside the sandbox. Main was kept quiet during startup publication, and the other chats agreed to avoid concurrent writes while the full audit runs.

## Remaining decisions

The crossing-entropy decision from session 933 can be answered after integrated verification: both its support-sensitive estimate and its concrete entangling example are present. The next mathematical question is which quantitative preparation or approximation statement can be proved from a useful Hamiltonian class. Extending the circuit result to the original gap-only target remains a substantial mathematical obligation.

The Coulomb existence-and-uniqueness construction remains available and replayed, while its original wrapper awaits `prop-2026-10-09-001`. That proposal's definition extraction was not applied on silence. Permanent admissions and the reviewed-but-unmigrated geometry/QFT statements retain their existing status.

The [startup evidence](../META/s936-startup/scope.md) preserves the documentation instrument discrepancy and the briefing's age relative to the isolated proof work. Verification below will distinguish integrated build, fresh replay and publication; none follows merely from writing this journal.

## In plain language

Imagine a fence dividing a network of rooms. Rearranging things entirely on one side cannot change the connections across the fence; operations that straddle it can. If each fence-crossing connection is used only a bounded number of times, we can add up its maximum contribution. The Bell example checks that a crossing can actually matter. Quantum entanglement is not a count of ordinary messages or wires, so that part of the picture is only an analogy: the theorem concerns the entropy of an actual reduced quantum state. A spectral gap alone has not supplied the required bound on uses.

Analogy confidence: 82/100


## Integrated verification — 2026-10-09T23:55:12.780643+00:00

Main source `d558cd5f94e2acbc56dc0f920175136fc1f3cda9` passes the full 8,989-job build, six linters and fresh replay of the eight new modules plus the disclosed Coulomb counterexample module. Source hashes remained unchanged. The integrated matrix measurement and stock bubblewrap sandbox test both pass; `lake`, `lean`, `curl` and `wget` remain prohibited with exit 97. The source stores stayed unchanged and the matrix's measured fields matched. The [integration receipt](../META/s936-grid-integration/integration.json) binds source and logs. Whole-project replay is running with two workers and a 1,800-second limit.

The authored heartbeat's label, session, title and exact body match the [public readback](../META/s936-grid-heartbeat-readback.json). Both SVG viewports pass strict smoke with layout sketches and the required mobile twin and were rendered for visual inspection. This heartbeat receipt does not establish full dashboard publication.


## Codex followup: Honest Ledger source audit (2026-10-10 UTC)

The [nine-record source audit](../META/ledger-evidence-audit-2026-10-09/README.md) is integrated into main at `3c2285bbbf`. It explains all five false flags and four selected passing checks through exact statements, source hashes and primary-source notes. These source audits remain separate from the ten physical-bound trail reviews, and no Lean statement or scientific input changed. The integration preserved 227 unrelated pending files and the existing session-936 README updates.

The cached full build passed 8989 jobs; nine evidence-boundary tests and 83 browser assertions passed, with zero browser runtime errors. Dashboard smoke passed every hard assertion. Normal publication stopped before upload because copied compiler artifacts were older than the worktree's source timestamps. A fresh build of the project modules is running; publication and a current build receipt are not inferred from the earlier cached run. A separate followup will record the actual public result.

## Codex followup: Ledger publication verified (2026-10-10 UTC)

Integrated the concurrent published hydrogen release with the final Ledger audit refinements and published signed source a93c6d7fc through the normal deployment. The catalogue has 356 rows, 16 reviewed derivation trails and 10 source audits covering all six false flags. The unchanged Lean source passed the full 8996-job wrapper build; ten generator tests and 83 browser assertions passed. Production passed 16 core browser checks, 11 API routes and full header freshness with zero stale, mismatched, regressed or inconclusive values. Exact Worker bytes, catalogue, five derivation-source files, Atlas and Progress agree. Evidence: META/ledger-publication-integration-2026-10-10/{deployment.json,publication-readback.json,source-and-graph-readback.json,deployment-freshness.json}. Independent replay remains attributed to the earlier hydrogen proof commit; physical scope limits remain explicit.

## Claude followup: cross-surface sync after the Codex stop (2026-10-11 UTC)

Both Codex threads stopped at their usage limit at 19:37 UTC. The live site was serving the unmerged hydrogen branch `e32458f17`, and Forgejo and SourceHut were at `b549aedc1`. Following the glossary coordinator's stated next step, Claude merged that published hydrogen revision into the glossary branch. The merge was clean. Claude then committed the 227 session-936 records and receipts that existed only as untracked copies, rebuilt the project (9000 jobs, exit 0) and refreshed the axiom census. The honesty detectors changed only in their timestamps, and every hard dashboard smoke assertion passed. `868324ce8` is now `main` on both remotes and is the live revision. The deploy passed all five verification layers, and header freshness reported zero stale values, which clears the `census_current` STALE from the hydrogen deploy. The unbuilt Compassionate Decision Lean work in its Codex worktree was left uncommitted. Evidence: [META/claude-sync-2026-10-10](../META/claude-sync-2026-10-10/README.md).

## Claude followup: Compassionate Decision module integrated (2026-10-11 UTC)

The published Compassionate Intelligence paper and its README named `PhysProof/Foundations/InformationTheory/CompassionateDecision.lean` as the formal supplement. Main carried only Codex's patch and receipts; the source itself stayed uncommitted in the paper worktree when Codex stopped. At Mischa's request, Claude moved the two files and the root import onto current main without editing either Lean file. It also imported `CompassionateDecisionAudit` from the root so that every full build runs the 31-root uncached axiom audit. The targeted build passed (2188 jobs), the audit again reports standard axioms only, and the full build passed (9002 jobs). Review found the 26 statements nonvacuous, with explicit witnesses and counterexamples. Two of them are deliberately elementary, and their docstrings say so: the harm increment is algebra, and the retained-state result is congruence. Detectors add no conditional-form, axiom-discharge or exfalso finding. The one unused-hypothesis flag, `hgap` in `robust_preference`, is a low-confidence false positive because `linarith` consumes it. Codex's original capsule and authored note are committed unchanged beside this followup.

The deploy of `082541040` passed layers 1–4. Layer 5 reported `census_current` as STALE although `census_status()` was true. Since 87cb6529c the census includes `PhysProof.lean` in its freshness key, but the freshness checker's independent contract still ignored the root module, so an import-only root edit always read as stale. The same thing caused the STALE in the interrupted hydrogen deploy. The checker, its manifest inputs and a regression test now include the root. Three planted mutants each fail the test. The full-tier check against the live site now reports zero stale values. An independent review sweep found the same omission in six lifecycle scripts and the ship-record fingerprint; these are listed, not fixed, in [the evidence note](../META/claude-sync-2026-10-10/compassionate-decision/README.md).

