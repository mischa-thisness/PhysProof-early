# Detector findings on this addition

Author: Codex. The generated reports remain unchanged by this review.

`orphan-premise` reports five high findings because its producer search does
not recognize inline `Or.inl` / `Or.inr` evidence for `SupportedRadialDegree`.
The source supplies exactly that evidence in `hydrogen1SLevel`,
`hydrogen2SLevel`, `hydrogen6PHalfLevel` and `hydrogen6PThreeHalvesLevel`
(lines 259–277 of CoulombDiracPolynomialWitness.lean). The existence theorem
and a concrete 3/5 coupling example compile. These are reachable premises;
the reports are retained as detector observations, not accepted as a proof
that those types are empty.

`energy_neg_k` is an elementary symmetry of the defined energy formula.
Its construction-tautology listing is not claimed as physical validation.
The physical work is the coefficient-equation derivation `polynomial_energy`
and the explicit radial witnesses.

`conjunct-independence` has no independent-negation witnesses for the assembled
certificate. The certificate is intentionally a conjunction of related proved
claims; it does not advertise logical or statistical independence.

`empirical-slack` cannot parse the named hydrogen interval expressions. Lean
checks their exact endpoints and both exclusions. No numerical slack score is
invented for these unparsed sites.

The repository-wide integrity run includes advisory targets and existing
findings. Its process exit is distinct from a zero-findings scientific verdict.
