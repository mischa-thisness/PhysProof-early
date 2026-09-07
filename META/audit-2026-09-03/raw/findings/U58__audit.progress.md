# U58 — PhysProof/Validation/CosmologyGravity (10 files, 5283 lines) — COMPLETE

## DONE — all 10 files read in full (sed ranges, no sampling)
BBNDeuteriumTest(557) BlackHoleShadowTest(707) BlackHoleTest(480) CMBTest(495)
ClassicalAndPTATest(582) CyclicUniverseTest(641) GW250114RingdownTest(456)
GravitationalWaveTest(709) NeutronInterferometryTest(174) PrecisionGRTest(482)

14 findings written to U58__audit.jsonl (4 major, 6 minor, 4 enhancement).

## Machine-state baseline for this unit
- .sorry-db: 0 records. .axiom-closure-census.json: 0 impure decls -> unit is pure-kernel
  (spot-confirmed by `#print axioms` on 4 headline theorems: [propext, Classical.choice, Quot.sound]).
- 0 `axiom` declarations in the unit (grep). 0 native_decide. 0 `_unconditional` companions
  (none warranted: no conditional-form, no capstone).
- mechanical-baseline: 2 low-conf unused-hyp leads, BOTH verified DETECTOR FALSE POSITIVES.

## Probes run (all elaborate clean)
- agents/U58/probe1.lean — purity; the 5σ refutation; M87 measured-interval strengthening;
  Kerr-corrected GW150914 area lock; tightened GWSpeed band; speed-of-gravity co-lock by rfl.
- agents/U58/probe2.lean — dS entropy bracket tightened 5 decades -> 1 decade, both legs.
- agents/U58/probe3.lean — the item-9 proposal `eht_kerr_shadow_law_universal`, 3 conjuncts.

## Physics recomputed by hand (all consistent with the encoded literals)
Mercury 1PN precession 42.9807"/cy; m87 theta_g 3.818 uas; sgra theta_g 5.124 uas;
2sqrt27 products; Lambda_planck 2.8881e-122; S_dS 3.263e122 (log10 122.51);
T_dS 1.907e-34 eV (log10 -33.72); flat-LCDM corner bracket [2.7695, 2.9217]e-122;
GW170817 light-travel bound 3.0866e-15; Hubble quadrature 4.847 sigma;
BBN quadrature gaps; chirp-mass box corners; AM-GM total-mass floor 148.93 > 146.17.

## OPEN QUESTIONS (not filed as findings)
- WebSearch budget was exhausted at the start of the run; finding 007 (GWTC-3 "90" is the
  CBC total, not the BBH subset) rests on recall of the paper title/abstract -> confidence 84.
- BBNDeuteriumTest's `bbn_lithium7_predicted = 5.62 +/- 0.25` is attributed to Pitrou et al.
  2018, whose PRIMAT value I recall as ~5.46e-10 rather than 5.62e-10. Could NOT verify
  (no web budget) and the honesty conclusions are unaffected either way (the [1.3,1.9] vs
  [5.21,5.71] disjointness survives), so no finding was filed. Worth one lookup.
