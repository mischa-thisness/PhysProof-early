# Validation-derivation recon — pass 24 result + pass 25 queue (s709, 2026-07-06)

**The "empty queue" was a stale label, not a measurement (again — s702/hb 410).**
After s708 declared the verified queue EMPTY, a fresh full-suite recon fleet
(70 per-file read-only scouts + adversarial verify + independent prose
recomputation) surfaced **20 adversarially-verified buildable candidates + 3
confirmed prose errors**. 134 of 231 agents (incl. ~15 verifiers) hit the
account session limit mid-run, so 20 is a FLOOR — some scouted candidates lost
their verifier and are not counted here.

Fleet run id: `wf_ec7ef663-464`. Full result JSON:
`.../tasks/wfk340w4r.output` (wrapper JSON, `result` field). Trimmed queue:
scratchpad `pass25_queue.json`.

## Landed s709 (4 candidates + 3 prose fixes)

| Item | Kind | File | Note |
|------|------|------|------|
| `mercuryGRPrecession_*` (3 thms) | derivation | ClassicalAndPTATest | 42.98"/century DERIVED — π cancels; agrees w/ Park 2017 at 1σ |
| `eht_shadow_shared_literal_co_lock` | exact-identity | BlackHoleShadowTest←BlackHoleTest | 4-conjunct rfl, K_J·Φ₀ class |
| `qhe_alpha_shares_codata2018_literal` | exact-identity | CasimirQHETest←FundamentalConstantsTest | rfl |
| `morel_value_outside_qhe_alpha_band` | honest-negation | CasimirQHETest | doi-vs-value tension, ~5.8× encoded 1σ |
| DigitalTest:103 | prose | DigitalTest | wrong 2016 PRL title (WebSearch-confirmed OSTI 1325963) |
| CHSHLoopholeFree:340,199 | prose ×2 | CHSHLoopholeFreeTest | false 10⁹⁹× / "2015 best" order-of-magnitude claims |

## Pass 25 queue — 16 verified candidates (conf ≥ 70, adversarially verified)

Ordered by verifier-corrected confidence. Each carries a scout build-sketch +
verifier defeat-vector in `pass25_queue.json`. Apply the hb 417 flip-test
filter + honest-scope discipline before building each.

1. **[90] gw250114_area_increase_1sigma** <constraint-repair/S> GravitationalWaveTest — Hawking area theorem on GW250114: final−σ (360000) > initial+σ (264000). Kernel-backs an untheoremed area-increase claim.
2. **[88] josephson_si_literal_encloses_derived** <constraint-repair/S> JosephsonTest — derived 2e/h = 483597.848… GHz/V ∈ josephson_si_2019 1σ band.
3. **[88] m87_bh_mass_consistent_with_dynamics_window** <constraint-repair/S> BlackHoleTest — the @experiment "[4,10]" pass:true row has NO in-file theorem (the other 3 do). Add `m87_bh_mass.consistentWith (Icc 4 10)`.
4. **[88] hubbleShoesTest_consistent** <constraint-repair/S> CMBTest — `hubble_shoes` Measurement exists but has no TestablePrediction instance/consistency theorem. Add both.
5. **[86] bbn_helium4_predicted_within_2sigma** <constraint-repair/S> BBNDeuteriumTest — encode Pitrou 2018 Yp=0.24709(17) (quoted in REFERENCES, never encoded) + 2σ agreement.
6. **[85] nelson_kosterlitz_jump_constant_derived** <derivation/M> CondensedMatterClassicsTest — universal jump σ_s/T_BKT = 8πk_B(m₄/h)². **Defeat vector: TIGHTEN band to [3.4912e-8, 3.4914e-8]** (the proposed loose band fails to catch the atom-vs-nucleus mass confusion it advertises). π-bracket like Josephson pass-22.
7. **[85] london_penetration_al_consistent** <constraint-repair/S> SuperconductorTest — [45,55]⊆[30,70], kernel-backs a pass:true row.
8. **[85] kerr_diameter_coefficient_not_in_radius_band** <honest-negation/S> BlackHoleShadowTest — 2√27=10.39 ∉ [5.18,5.21] (radius band); the file has drifted on the factor-2 THREE times in prose. **Defeat vector: the band is CORRECT for the radius; fix is RENAME not renumber.**
9. **[82] casimirEffectTest_bound_tightening** <constraint-repair/S> CasimirQHETest — instance uses Lamoreaux's loose [0.9,1.1] while YAML declares [0.99,1.01]; tighten (ratchet-legal).
10. **[82] bbn_deuterium_1sigma_disjoint** <honest-negation/S> BBNDeuteriumTest — observed & SBBN-predicted D/H 1σ intervals are DISJOINT (pred upper 2.495 < obs lower 2.497); the "mild ~1.45σ tension" prose is honest-negatable.
11. **[82] de_sitter_temperature_log10_matches_derived** <derivation/M> CyclicUniverseTest — T=H/(2π) with H=√(Λ/3) derives the asserted [-35,-31] band. Reuses DeSitterPatch.temperature (sorry-free).
12. **[80] awareness_A3_band_matches_taxonomy** <derivation/S> AwarenessTest — the A3 band upper endpoint 5 = |ProofKind| (ncard). Ties the number to the taxonomy.
13. **[80] awarenessA2Test_bound_repair_Ioc** <constraint-repair/S> AwarenessTest — restate A2 bound as Set.Ioc 0 500 (matches YAML "(0,500]" + docstring open-below), not Icc 1 500.
14. **[78] landauer_instance_bound_matches_rule** <constraint-repair/S> LandauerTest — instance Icc literal = the band-edge rule, stated symbolically.
15. **[75] gw170817_chirp_mass_envelope_derived** <constraint-repair/M> ClassicalAndPTATest — 5th-power Mc⁵=(m₁m₂)³/(m₁+m₂): NS masses [1.17,2.16] ⟹ Mc∈[1,2], deriving the asserted envelope.
16. **[70] mooreRead_quarter_charge** <derivation/S> FQHEFractionalChargeTest — Moore-Read e/4 from half-flux-vortex pumping (Φ₀/2 through half-filled LL).

## Downgraded (do NOT build without re-verify — verifier found a flaw)

- `depicciotto_outside_band_falsified` (FQHE) — claim TRUE + unlanded, but re-verify the interval direction before building.
- `eht_shadow_bands_from_kerr_mass_distance` (BlackHoleShadowTest) — arithmetic TRUE but the derivation reuses model-dependent M/D inputs; scope carefully.
- `cow_phase_ratio_eq_mass_ratio` (NeutronInterferometry) — identity as specified is algebraically **FALSE** (sinθ handling); the scout's statement is buggy. Skip or restate.

## Process note

hb 425's docstring-arithmetic hypothesis fired a THIRD independent time (2 false
CHSH order-of-magnitude claims refuted by the file's OWN recorded p-values + 1
glued-wrong paper title). hb 420's standing prose-vs-source auditor thesis is
now 7-for-9 across s702–709. The kernel disciplines the number; only an
adversarial reader disciplines the story about the number — and the recon fleet
IS that reader, run at scale.

## Pass 25 RESULT (s710, 2026-07-06) — 15/16 landed

A read-only 16-agent reconcile+design fleet (per-file done-status + honesty +
hb-417 flip-test + ready-to-apply spec) drove a build-serial-in-main landing of
**15 of the 16** queued candidates in one session (11 commits, full build 8628,
all linting). Verdicts: **11 BUILD, 5 RESTATE** (the fleet corrected the
sketches); all 16 agents returned, 0 errors.

Landed: gw250114_area_increase_1sigma; josephson_si_literal_encloses_derived
(flip-tested); m87_bh_mass_consistent_with_estimate_bracket (**RENAMED** from
`_dynamics_window` + YAML relabel — the fleet caught that the name baked a false
label: [4,10] excludes the 3.5e9 gas-dynamics value); hubbleShoesTest_consistent;
bbn_helium4_within_2sigma; bbn_deuterium_1sigma_disjoint (arg-order corrected);
london_penetration_al_consistent; kerr_diameter_coefficient_not_in_radius_band
(honest-negation); casimirEffectTest bound tighten (`exact casimir_matches_qft`);
landauer_instance_bound_matches_rule; awarenessA2Test_consistent_paper_bound
(**RESTATE** → additive Ioc companion, not a bound-swap: swapping is a net
honesty loss); awareness_A3_band_matches_taxonomy (**RESTATE** → 2-conjunct, bare
ncard was decorative); gw170817_chirp_mass_envelope_derived (nlinarith);
mooreRead_quarter_charge +2 siblings (+ s708 admission prose resolved);
nelson_kosterlitz_jump_constant_derived (**RESTATE** → band tightened to
[3.4912e-8,3.4914e-8], flip-verified vs the α-particle nucleus mass).

Deferred: **de_sitter_temperature_log10_matches_derived** — the one M-tier spill
(needs a new derived_dS_temperature_eV def + logb bracket), predicted.

**Next (pass 26):** de-sitter, then a FRESH full-suite recon — the "empty queue"
label has now gone stale THREE times (s702/s709/re-measured s710); re-measure, do
not trust it.

## Pass 26 RESULT (s711, 2026-07-09) — de-sitter landed; queue drained 16/16

`de_sitter_temperature_log10_matches_derived` landed as specified (the one
M-tier spill): new `measuredDeSitterPatch` (H=√(Λ/3) at measured Λ, G=1) routed
through the sorry-free `DeSitterPatch.temperature` law, with the wiring theorem
`measuredDeSitterPatch_cosmologicalConstant` (Λ=3H² recovers the measured Λ
exactly), √ bracketed by squaring (28812 ≤ 28880 ≤ 29403), π by [3, 3.15],
CODATA Planck energy 1.22089×10²⁸ eV literal → T_eV ∈ [10⁻³⁴, 10⁻³³] →
log₁₀ ∈ [-34,-33] ⊂ [-35,-31] (band strictly tightened vs the node window).
Axiom-clean. Flip-verified mechanically: a 0.28% downward drift in the Λ
literal (2888→2880) breaks the bracket's lower leg (probe committed to
scratch, `⊢ False` confirmed). Honest scope in-docstring: asymptotic
H_∞ = √(Λ/3), NOT today's H₀ (≈1.21 H_∞) named in the node YAML prose — both
give log₁₀ in [-34,-33], so band membership is the claim, never the literal -33.
Commit fcd3549a8.

**The pass-25 queue is now genuinely drained: 16/16 accounted** (15 landed
s710 + de-sitter s711). Per the standing carry-forward, the next move is a
FRESH full-suite recon (the "empty" label has gone stale 3× — s702/s709/s710);
s711 runs it as a combined recon + author-audit fleet (auditing the 16 recent
locks for the m87-mislabel class alongside fresh candidate discovery).
