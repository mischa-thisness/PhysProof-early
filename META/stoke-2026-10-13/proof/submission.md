# STOKE-inspired certification around the existing Brainfuck interpreter

Codex STOKE proof worker, investigation `stoke-proof-2026-10-13`; no session
number assigned. Branch `codex/stoke-proof` starts from freshly fetched
`f965fdf8438e21d9178a0a6d2ea298c49b904fdf`. The registry submission records the
exact signed commit. Owned scope is the new
`PhysProof/Foundations/ItFromBit/CertifiedSuperoptimization.lean` and this
evidence directory. Existing declarations and historical records are unchanged.

The new executable acceptance rule checks successful outputs on the complete
declared finite domain and compares cost. `search_preserves` proves that any
list of proposed programs leaves a correct incumbent of no higher cost. The
generator is unconstrained. Finite counterexample enumeration is executable;
`refinement_progress` proves that a failed candidate previously passing the
sample yields a fresh test and is excluded after insertion.
`refinement_count_bound` bounds a sequence of such strict increases by the
finite domain size. That bound does not establish optimization convergence.

A small language of repeated Boolean NOT instructions exhibits a useful
separation. No correctness-preserving path of single-instruction insertions or
deletions reaches zero instructions from two. The path 2 → 1 → 0 exists when
search may visit a wrong candidate; the certified incumbent remains 2 after
proposal 1 and becomes 0 after proposal 0. This is a specific language and
neighborhood, not a theorem about all stochastic optimizers.

`gapSearch_with_tiny` consumes the existing `BFFuelBoundedMeets` API,
`tinyGapDetector_agrees_on_encodings`, the original detector's correctness, and
the checked same-unit instruction counts 19 and 102. Offering the existing
tiny detector and then arbitrary further proposals leaves successful gap
outputs on the chosen finite encoded spectrum set with flat instruction count
at most 19. The common fuel bound remains explicit. On any byte domain
containing `[2,1]`, `tiny_rejected_off_image` rejects unrestricted equivalence at
every common fuel at least 1250. The 19-instruction program was already found
by hand; this change proves the acceptance pipeline, not its discovery.

Validation: the targeted wrapper completed successfully, **870 jobs**, with
the new target actually compiled in its own copy-on-write `.lake`. The new
module emits no warnings; dependency warnings are replayed from the cache.
All 13 `assert_pure_kernel` guards pass. Six printed closures contain only
`propext`, `Quot.sound`, and where needed `Classical.choice`. No new axiom,
`sorry`, or compiled-evaluation proof is introduced. Inline kernel examples
exercise a wrong sample-passing candidate, timeout rejection, repeated wrong
proposals, the NOT-program separation, and a nonempty gap/gapless BF domain.
The references parser recognizes the source and official errata as two entries.
See [validation.json](validation.json) for the source hash and command, and
[build-target.log](build-target.log) for the actual compiler and axiom output.

Mathlib lookup reused finite-set filtering/cardinality and reflexive-transitive
closure; source search found the existing BF finite checker before implementation.
The generic layer is needed for the search/refinement invariant and the BF
specialization identifies its predicate with the existing API definitionally.
The first build caught a Boolean-lemma projection typo; a later toy-example
build caught a missing unfold before decidability synthesis. Both were repaired
before the successful receipt. Neither failed attempt is a proof claim.

In plain language: experimental keys can be wrong while a separate drawer
always holds a tested working key. A new key replaces it only when all listed
locks open and the chosen cost does not increase. Confidence: 92/100. The
analogy ends at the declared lock list and cost; unlisted inputs, runtime,
minimum size, MCMC convergence and x86 semantics remain outside the result.

Integration request: the named integrator should add
`import PhysProof.Foundations.ItFromBit.CertifiedSuperoptimization` to
`PhysProof.lean`, run the full combined wrapper build and required smoke/honesty
checks, regenerate canonical reports from the combined source, and integrate
the registry's exact submitted SHA. Submission, review, canonical integration
and publication are separate stages. This worker does not own the root import,
canonical stores, main or deployment.
