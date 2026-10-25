# The concrete E8 simple base

The eight explicit coordinate roots now form a RootPairing.Base of the actual 240-root system. Every root is reconstructed with integer coefficients that are either all nonnegative or all nonpositive. The native base support has exactly eight elements, and its actual Cartan matrix equals CartanMatrix.E₈ entrywise. Adjacent and orthogonal controls use this same matrix.

Two finite propositions are checked by decide +kernel: the exact integer reconstruction and the sign dichotomy. The real bridge and additive-closure proof are algebraic. No root-system base is assumed.

The 50-line certificate passed 2,017 jobs in23.807seconds; the 135-line base passed2,450jobs in11seconds. Fifteen strict guards and five complete printed axiom closures are standard-only. Fifteen generated-table long-line warnings remain in the certificate; the base has none. Four scoped scans have no findings, and all2,309 previously tracked Lean files plus configuration are unchanged. An independent reader checked full source, final raw logs and all attempt hashes, and additionally checked all240coordinate reconstructions diagnostically.

Four complete attempts are preserved. Base attempt1 failed on API spellings; attempt2 reached the claimed guards but failed a concrete example; attempt3 passed the entire source. These attempts are not treated interchangeably.

This is a root-system base and Cartan identification. It does not yet construct a Lie algebra of dimension248, a compact real form or a compact E8group. No original axiom is retired. Canonical integration and public verification are subsequent gates.
