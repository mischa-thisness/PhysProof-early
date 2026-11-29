---
name: validation_research_plan
description: The s889 experimental-validation research plan (verified-citation catalogue + derive-where-possible) — Sessions A and B both LANDED; Session C pending with a concrete item list and the traps paid for in A and B
metadata: 
  node_type: memory
  type: project
  originSessionId: 9f05e228-553a-47d0-916c-36a156b85a19
  modified: 2026-08-30T21:05:52.566Z
---

**Plan file:** `/home/mischa/.claude/plans/research-and-identify-addtional-curried-kettle.md`
(approved 2026-08-26; Mischa's ask: "research and identify additional experimental
validation for all of physproof lean source. try to derive"). It carries the
DO-NOT-DERIVE list, defects D-a…D-i, W0–W5, and the three-session sequencing.

**Session A — LANDED in s889 (2026-08-26 → 08-29), four commits:**
`a37c65913` W0.1 (26 orphaned records → benchmark, 235→261), `2510d0783` W0.2
(proton-radius σ 10×, KATRIN record wearing an IceCube DOI, GW170817 zero-σ +
11-decade band), `11f06ef74` X1 (hydrogen re-homed: sign-inverted
`hydrogenTransition` fixed + flip-tested), `e93c0bdb2` X4–X6.
Benchmark 235 → 267 experiments / 68 → 72 files; hygiene criticals 8 → 0.

**Session B — LANDED 2026-08-30**, 7 pathspec-scoped commits `39a3933a0` → `70e8c020a`:
N3 Sorkin (`sorkin_third_order_vanishes` — the residue derived to exactly zero by
sesquilinearity in `BornRuleFromBits`; benchmark vs Kauten 2017 + Sinha 2010),
F1a (abstract ML falsifier chain with positive axiom pins + four D-h prose fixes),
N6 CO (`HO_energy_eigenstate` for every n; `pass:false` honest miss at 1.24 %),
N1 GW250114 ringdown (5-parameter null test), N2 CPT (BASE/ALPHA/CPLEAR + D-e),
X2+X3 (α₂ 29.6→29.57 + the ratchet + α₃ record + SU(5) proton-decay package).
Benchmark 267 → 282 experiments / 72 → 76 files / 4 → 5 **failing records**
(= 2 → 3 honest misses + 2 unchanged mutation-test negative controls).
Full build green 8716 jobs; hygiene 0 critical / 0 high.

**Pending — Session C:** W2 refreshes R1–R7 (**R1 muon g−2 double refresh needs the
prose sweep FIRST** — ~10 sites go false when the anomaly collapses), N7 MICROSCOPE,
N8 DESI, F2 written into `docs/AXIOM-LEDGER.md` §4; N4/N5 only if their one-sided
forms can be made two-sided; F1b only if an action datum in J·s appears. Deferred on
named bricks: condensed-matter dispersion brick then graphene v_F, X7, X9
(road-003 U4b), R9, optional L2 tooling D-i.

**How to apply — traps paid for in A and B:**
- **Re-derive every plan inequality in exact rationals before writing Lean.** B caught
  two false statements this way: the X3 exclusion cap 1.4e15 GeV is FALSE against the
  5.9e33 ν̄K⁺ floor (overshoots 3×; honest cap 1.06e15, 1.7 % margin), and the proposed
  α₂ = 29.59 sits exactly ON the closed band edge (use 29.57, the PDG central).
- **Attribution is load-bearing.** Recon caught three GW250114 misattributions
  (δf̂₂₂₀/δτ̂₂₂₀ are pSEOBNR full-IMR, not ringdown-only; ΔM_f/Δχ_f are the
  inspiral-vs-postmerger test, not two-mode Kerr; SNR 76 is total, ringdown is 40) and
  the CO citation (Huber-Herzberg 1979 via NIST WebBook, NOT Guelachvili 1983, which
  post-dates the Oct-1976 compilation cutoff).
- **Null-result records trip two linters.** σ ≥ |value| → hygiene `high`, fix with
  `hygiene-ok` within 4 lines above the decl. A *fractional deviation* whose name
  carries `f`/`tau`/`mass` trips dimension-lint `high`, fix with
  `dimensionless-by-design` within 4 lines. Both markers need a stated reason.
- `slack-by-design` must sit within 6 lines above the CLAIM SITE; `is_toy` needs
  `source := "derived"` EXACTLY; the extractor globs only `Validation/**` and joins on
  `lean_def`; `@dashboard desc:` must avoid `: ` (D-i); before promising a "dedup lock"
  grep the target for `*Holds.placeholder` (X6 lesson).
- **Verify every DOI at `api.crossref.org/works/<doi>`** before embedding — B found the
  CPTTheorem CPLEAR REFERENCES entry carrying a url and a doi pointing at two DIFFERENT
  papers, neither of which is the source of its quoted number.
- **`pass: false` records are not all honest misses.** The benchmark's "N pass / M fail"
  line mixes physics misses with `MutationTest.lean`'s deliberate negative controls, whose
  failing IS the control succeeding (guarded by theorems like `z_mass_mutant_rejected`, so
  a control that starts passing breaks the build). At the end of B: 5 failing records =
  3 honest misses (CO, BBN lithium-7, holometer) + 2 controls. I got this wrong in B's
  prose by trusting the plan's "5th in the corpus" over my own recon, which had flagged
  it correctly; the peer seat caught it pre-publication. See `prop-2026-08-30-003`.

Related: [[commit_pathspec_not_index]] (concurrent-seat hazard hit during B),
[[atlas_empirical_layer]], [[process_reform_s887]], [[docstring_is_a_proposition]].
