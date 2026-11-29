---
name: road002_statement_corrected
description: s899 — road-002's target claim and its last unit were both stated wrong; corrected, refuted, and the road is now 15/16 with only the leftovers half open
metadata:
  type: project
---

**road-2026-08-26-002** ("identify the holonomy second-order term as −ε²·F").
As of 2026-08-31 (s899) the road is **15/16**; the one open unit is
`U6b-general-c1`, and only its *leftovers half* remains.

What s899 changed, all of it statement-grade:

- The road's `target_claim` had carried `‖…‖ ≤ K·ε³` since s886. That rate is
  **false at rung 3** — `CubicRateRefuted.cubic_rate_refuted`. Corrected to
  `o(ε²)`.
- `GeneralC1Identification` (HolonomyIdentification.lean §7) as stated in s896
  was **false**, not open — `unconstrained_square_refuted`. Corrected: the four
  maps are pinned by `IsEdgeTransport`, non-vacuity by `edgeTransports_exist`.
- The unit's own `verify` plan named `sinShear` as the non-vacuity witness.
  `sinShear` is C^∞ and satisfies even the refuted rate — a check that cannot
  see the failure. `sqrtShear` (U6d) replaces it.

New modules: `HolonomyRateSharp.lean` (U6c — exact quaternion plaquette norm
`2|sin S||sin T|`, plus `‖F‖ = 2` and the `π`-lattice vanishing),
`CubicRateRefuted.lean` (U6d — `sqrtShear`, both partials identically zero, the
roughness in `A₂`'s undifferentiated `t`-dependence), `PlaquetteModel.lean`
(U6b-vii — the model half, first attempt zero errors).

**What is left:** bound the four leftovers of `secondOrder_model_collapses`
(`⁅U+B,R⁆`, `(L+R)(U+B)`, `(L+R)·R`, `(U+B)·B`, each carrying a transverse
difference, so `o(area)` by `BracketExtraction`'s `corner_modulus`), convert the
`Q`-sum to `R²+B²` with `norm_dysonPair_sub_sq_le` twice, then chain
`firstOrderTerm_extraction` (U4) and `bracket_extraction` (U6b-vi).

See [[defprop_is_silent_on_truth]], [[reason_weaker_than_conclusion]],
[[road003_u4b_split]].
