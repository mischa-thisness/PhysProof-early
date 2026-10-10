# Mathematical referee note

Review by the cooperating formal-proofs agent, session 936, 9 October 2026 local time. This is a review of the evolving manuscript through Section 11, compared with the frozen Lean source and formal research notes. The manuscript and Lean source were not edited during this review. Recommendations were sent to the coordinating agent and academic writer. This note records findings before the writer's corrections; it is not a claim that the final manuscript still contains them.

## Assessment

The central probability and decision arguments are correct under their stated finite-model assumptions. No algebraic counterexample or Lean source defect was found. The manuscript carefully distinguishes information under the observer's model from truth under an evaluation source, does not derive its ethical premise from descriptive physics, and correctly separates proof-assistant, stochastic, numerical, and operating-system kernels. The issues below concern explicitness of assumptions and exact formalization scope. None requires a new Lean build or a source change.

## Requested clarifications

1. **Section 7.2, Theorem 11: sufficient full physical state.** The statement currently introduces “physical and modeled transition laws” as `T_t(h' | h,a)` and `K_t(z' | z,a)`. The coupling proof is correct if the actual conditional next-state law, given the complete physical past and current action, is `T_t(. | h_t,a_t)`. Make this controlled-Markov/sufficient-state assumption explicit for **H**. The decoded process on **Z** need not be Markov. Alternatively, state the conformance bound for every full physical history using its actual conditional next-state law. A uniform bound over decoder preimages handles memory omitted by the decoder, but cannot handle relevant memory omitted from H itself. Suggested sentence: “Assume H is sufficient for the controlled physical dynamics: conditional on the full past and current action, the next-state law is T_t(. | h_t,a_t).” All environmental inputs used by the policy or dynamics must be included in the specified state/action history or in the conditional premise.

2. **Section 2 and formal appendix: KL representation correspondence.** Equation (1) correctly defines conventional extended KL, infinite off support inclusion. PhysProof's `klDivD` in `CrossEntropyKL.lean` returns a real number using totalized real logarithm and division; it is not the conventional extended divergence off absolute continuity. The reused `CuriosityRewards.lean` explicitly records this qualification. Add that the paper identifies the two only on support-compatible arguments. Positive-evidence posterior/prior comparisons and joint/product comparisons used here satisfy this condition. Zero-mass terms then agree under the paper's convention. The manuscript should not imply that general extended-valued KL has been represented literally by that real-valued definition.

3. **Section 3, Counterexample 1: Boolean checked witness.** The general arbitrary-finite-evidence statement is correct, but the new theorem `certain_belief_with_zero_information` takes `p : FinDist Bool`. Label the general argument as proved here with a Lean-new Boolean witness, or add a sentence saying that the checked witness has Boolean evidence and the generalization follows from independence/the existing product-information theorem. This is a status qualification, not a mathematical correction.

4. **Section 2.1, Corollary 1.1: logarithm endpoint.** The cardinality inequality is valid for zero histories, but the displayed reformulation using `ceil(log_2 n)` needs `n >= 1`. Specify a nonnegative integer number of encoded bits, with a faithful encoding on the retained states that must be distinguished. The existing proof already correctly distinguishes the checked cardinality statement from the handwritten logarithmic reformulation.

5. **Section 7.3, Proposition 12: common Lipschitz domain.** State that `L_t, eta_t >= 0` and the ideal and implemented trajectories lie in the common domain on which each Lipschitz condition is asserted. If Lipschitz continuity is global on the specified metric state space, saying so suffices. The displayed product–sum formula and terminal C-Lipschitz loss bound are correct. A bound valid only along the ideal trajectory would not justify applying it to the implemented state.

6. **Section 7.4, Corollary 13.1: attainment of comparator optimum.** The proof begins “Let a* minimize actual risk.” Add a finite nonempty feasible action class or assume that an actual minimizer exists. Alternatively, define regret relative to the infimum and use epsilon-optimal comparators before sending epsilon to zero. Section 2's explicit finite convention currently covers Sections 2–6; it should not be silently relied on for an arbitrary policy class in Section 7. The uniform error and approximate modeled optimality premises otherwise suffice.

## Verified mathematical and status points

- Posterior change and threshold crossing correctly exclude unsupported observations. The constant-belief counterexample disproves only the unconditional information-necessity claim, not evidence-sensitive information dependence.
- The memory theorem concerns different response laws at equal current input, not different stochastic samples. External retained records must be part of the sufficient state.
- The predictive log-loss identity is under the same joint model. The fair-coin-under-a-mixture calculation gives actual saving `(1/2) ln(5/9) < 0`, despite positive prior support for the actual source. The finite Bayesian mixture scope of the existing declaration is accurately disclosed.
- Optional, free information cannot worsen the attained optimal risk because constant actions are admissible policies. The proof assumes the same action set and objective. The convexity reduction of randomized policies is correctly identified as handwritten.
- The joint/product decision bound uses half-L1 total variation, giving `V <= L TV <= L sqrt(I/2)` in nats. The conversion for information in bits includes the factor `ln 2`. Pinsker is sourced rather than claimed as newly Lean-checked.
- Positive information need not have positive decision value; the dominating-action witness has state-dependent loss, so the counterexample is nondegenerate. Its exact logarithm calculation and checked positivity are accurately distinguished.
- The reliable symmetric binary cue has risk `h(3/4-r/2)` and benefit `(h/2)(r-1/2)`. The conditional optimality argument is valid for `1/2 < r <= 1`; it is correctly separated from the checked risk identities.
- The path coupling requires conditional per-step conformance and shared history-based policy. It does not assume independent errors. The product bound and its union-bound corollary are correct once the sufficient-state premise above is explicit.
- Distinct deterministic numerical outputs have TV distance one; Euclidean error cannot simply be substituted for a TV tolerance. The manuscript correctly warns that threshold decisions require a margin argument.
- Robust preference uses complete **interventional** outcome laws and bounded loss. The asymmetric margin `L(delta_a+delta_b)`, symmetric strict margin `2L delta`, and optimization regret `2L delta+eta` have the correct constants.
- The expected-suffering comparison requires a positive welfare weight and an explicit normative rule. The manuscript correctly distinguishes the Lean theorem's real-number positivity assumptions from the additional probability upper bound used in its interpretation.

## Frozen verification provenance

The source hashes were read back during this review and match the receipt:

| File | SHA-256 |
|---|---|
| `CompassionateDecision.lean` | `c85665f7a4178fb187661062e8062dd19934989ccf82a11a1c3cde92afd4b08d` |
| `CompassionateDecisionAudit.lean` | `403b6bd97a4395a2a96fad301f445d91caa9d56d33352448922fba43fe3fb9b4` |
| Root `PhysProof.lean` | `38d8e8744c18a0cd34de7d5e3f85220c17592c5c8e23a89b688aa4c9aadf5ffa` |

The existing receipt reports a successful 2,188-job targeted/audit build and 8,990-job full integration build, with an uncached type-and-value dependency traversal for 26 new and five reused theorem roots. Only `propext`, `Classical.choice`, and `Quot.sound` appear; the basic retained-state law has no axiom dependencies. This is local compiler acceptance and dependency auditing, not clean-machine exact-commit verification or fresh kernel-environment replay. See `../../META/compassionate-intelligence-paper/verification/receipt.json` and its retained logs. No further build was run for this review.
