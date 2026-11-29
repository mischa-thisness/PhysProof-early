---
name: proof_chain_lint_honesty_inversion
description: "s789 — proof-chain-lint inferred 'proved' from zero open sorrys and told us to stop calling the Yang-Mills mass gap a millennium problem"
metadata: 
  node_type: memory
  type: project
  originSessionId: 884a77e6-2ef1-4079-8f26-15a46a40418c
  modified: 2026-08-05T21:25:26.386Z
---

`scripts/proof-chain-lint.py:classify_module` returned `'proved'` whenever
`open_sorrys == 0`. On that inference it reported five Yang-Mills steps as
UNDERSTATED — including the **Mass Gap capstone** — with the recommendation
that `ConstructiveProofChain.lean` stop saying `.millennium`.

That is the exact fallacy the honest-count framework exists to prevent, wired
into a tool that runs inside `make integrity`. `YangMillsMassGap.lean:27` had
the refutation in prose the whole time: *"0 open sorrys since s250 — but read
that closure precisely: the main theorem and the 3D theorem are
conditional-form, and their `_unconditional` companions discharge against …
`constructive_yang_mills_existence_axiom` … the axioms, not proofs, carry the
millennium content."*

**Three separate errors, found by fixing them in order:**

1. **Sorry-freedom ≠ proved.** Fixed by consulting `proof_kind` — a module
   with a `specified` or `axiom_discharged` declaration is not proved. This
   alone resolved 3 of the 5.
2. **File-level is the wrong unit.** Bakry-Emery's module carries two
   *unrelated* axiom-discharged theorems; its `keyResult`
   `bakryEmeryCurvature_SUN` is genuine. Judging the file would have forced
   an honest `.proved` down to `.partiallyDone`. The chain names a
   `keyResult` — judge that.
3. **Under-claiming is not a defect.** Cluster Expansion is sorry-free,
   all-genuine, axiom-free, and honestly `.partiallyDone` — the s648 audit
   downgraded it deliberately because its keyResult proves a finite
   pressure-surrogate bound, not KP convergence. Token counts cannot see
   content. Only OVER-claims are defects now; under-claims are advisories.

Also added: an axiom-closure signal from `.axiom-stratification.json`
`trust_scores[].axioms_in_closure`, with a `closure_known` flag so a file
with no trust-score node reads as *unmeasured*, never as *axiom-free*.

Result: 0 over-claims, 14 consistent, 4 advisories — three `proved` steps
surfaced as axiom-backed (Lattice Gauge Theory, Non-Triviality, Bakry-Emery)
without being called defects, since `ProofStatus.proved` is documented as "no
sorry, all genuine" and never claimed axiom-freedom. That docstring now says
so explicitly, and says `millennium` is a claim about the mathematics rather
than the file.

**Why:** a detector that infers strength from absence-of-sorry will always
drift toward over-claiming, and it is far more dangerous than no detector —
it launders a token count into a mathematical claim, with the project's own
tooling as the authority. **Never take a linter's "understated" verdict as
license to strengthen a public claim.** Related: [[assert_not_axiom]],
[[false_axiom_class]], [[guards_green_because_blind]].
