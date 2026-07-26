# Papers Accuracy Audit — 2026-07-25 (session 738)

Directed audit (user: "audit all of the papers for accuracy. research,
verify, amend."). Scope: every `Papers/` surface — 8 LIVE papers
(awareness, aware-sun, chiang-reply, compression-intelligence,
in-verse-elephant, quantum-cyclic-universe, yang-mills,
validation-as-proof), 3 predraft pillars (bootstrap, gup, riemann),
theorem-shorts/signed-riesz, and Papers/README.md. `Papers/modules/`
(~184 auto-generated per-declaration HTML renders) excluded: those pages
are regenerated from Lean source at every session end by
`scripts/export-papers-html.py`, so auditing them means auditing the
generator, not hand-written claims.

Method: (1) mechanical baselines (quote audit, modesty audit,
paper-numbers pinned-count check); (2) eight read-only research agents —
one per LIVE-paper unit + one for the predrafts — each verifying external
citations via web, recomputing numbers, and checking Lean-anchor claims
against the repo; (3) orchestrator adjudication with independent
re-verification of load-bearing findings; (4) amendments.

## 1. Mechanical baselines (run first, all inline)

- **Quote audit** (`scripts/verify-paper-quotes.py`): 7 quotes — 6 FOUND,
  1 SKIPPED-EXTERNAL (Jaimungal transcript, declared in manifest),
  0 failing. Two FOUND quotes (awareness appC-3 heartbeat 49, appC-4
  heartbeat 46) carry a stale printed attribution — paper says
  `Claude.Nature.md`, text lives in `heartbeats.md` since the s575
  extraction; declared in the manifest as "paper fix pending". →
  amendment queued with the awareness batch.
- **Modesty audit** (`make modesty-audit`): 16 dead-axiom + 6
  closed-sorry + 1 stale-discharge non-allowlisted findings. Triage
  verdicts below (§2).
- **Pinned-count check** (`python3 scripts/paper-numbers.py --check`):
  RESULT OK — all 7 paper surfaces consistent with the pinned snapshot
  c7d74337 (s469). The awareness erratum decomposition 818 = 719 + 20 +
  68 + 1 + 3 + 7 verified arithmetically. 19 historical mentions
  correctly classified as changelog/comparative.

## 2. Modesty-drift triage (23 findings → 11 fixed, 6 allowlisted, 6 in papers)

Every finding was verified against current repo state before action
(git -S dating; sorry-token greps; theorem-body reads).

**Fixed — stale "open" narration for since-closed work** (comment-only
edits; the claims were true when written, repo moved on):

| Surface | Was | Truth | Fix |
|---|---|---|---|
| `PhysProof/Analysis/HilbertSchmidt.lean:50` | `hilbertSchmidt_isCompact` "OPEN sorry" | proved s649 (finite-rank approximation) | docstring → proved s649 |
| `PhysProof/Analysis/SpectralGap/CorrelationDecay.lean` ×5 (10, 166-171, 1302, 1359, 1386) | `logSobolev_implies_spectral_gap` "honest open sorry" | restated 2026-06-11 with load-bearing LSI hypotheses AND proved s649 (Rothaus chain; `hcalc` spectral-calculus step remains a stated hypothesis) | all five mentions → proved s649 with the hcalc disclosure |
| `PhysProof/Physics/QFT/FreeField/FockSpace.lean:5146` | "Build-queue referent (the open sorry)… only ccr_vacuum proved… ~200–300 LOC" | general finite-particle-domain `theorem ccr` assembled s653 from `ccr_sectorH_zero/_succ`; file sorry-free | paragraph → **Closed (session 653)** |
| `PhysProof/Foundations/Metatheory/SheafOfSorries.lean` ×3 (85, 316, 518) | H2 companion "honest sorry (hollow-tetrahedron witness scoped, not built)" | `H2_cech_cornucopia_unconditional` PROVED s713 (tetrahedron witness; `assert_no_sorry` guard at :548) | all three → proved s713 |
| `PhysProof/Interactive/Explore.lean:315` | "16 open sorry tokens as of session 647 (814 closed)" | 24 real tokens / 682 provenance-verified closed at s738, most permanent-by-design | refreshed to s738 numbers, live-pointer kept |
| `CLAUDE.md:288-296` | SheafOfSorries described as "five axioms" incl. H0/H1/H2, "deferred until Mathlib's Alexandrov-sheaf infrastructure stabilizes" | H0/H1 closed s711 via in-house 647-LOC `CechSetCohomology.lean` brick; H2 s713; 2 falsifier axioms + honest-sorry companions deliberately kept | passage rewritten to current state, charter-consistent voice |

**Allowlisted — verified false positives** (added to
`.modesty-allowlist.json` with reasons; review at paper version bumps):

- `glossary.js` "discharged against four axioms" — the modesty-audit
  glossary entry QUOTING the pattern it detects (self-referential).
- `glossary.js` "open sorry" — Haag-Kastler entry's claim "the one open
  sorry in this arc lives in the companion LCQFT.lean" verified TRUE
  (LCQFT.lean:429 carries a real sorry); detector resolves the
  cross-file mention against the wrong file. (File-wide match — caution
  noted in reason.)
- `FockSpace.lean` "ccr_axiom" / "car_axiom" — false-axiom postmortem
  narration (s651 removal, s654 discharge) with in-context qualifiers;
  honest engineering history per the StonesTheorem precedent.
- `CechSetCohomology.lean` "H0_global_sections_axiom" — historical
  design docstring ("replaced by real Props" in-sentence).

**Queued for the paper amendment batch** (§4): the 6 in-verse-elephant
dead-axiom mentions (main.tex:414 + index.html:330, three axiom names
each) — the paper's §5-§6 description of SheafOfSorries as a five-axiom
skeleton, true at publication (s306), superseded s711/s713.

## 3. Independent arithmetic scorecard (orchestrator, python3, primary constants)

aware-sun headline budgets recomputed from IAU nominal / CODATA values
(L☉ = 3.828e26 W, M☉ = 1.98892e30 kg, T_CMB = 2.725 K, T_phot = 5772 K,
R☉ = 6.957e8 m):

| Quantity | Paper | Recomputed | Verdict |
|---|---|---|---|
| M☉c² | — | 1.788e47 J | — |
| Stock/flow M☉c²/L☉ | ~4.7e20 s | 4.670e20 s | ✓ |
| Landauer ceiling @ CMB sink | ~1e49 ops/s | 1.468e49 | ✓ |
| Landauer ceiling @ photosphere sink | ~1e45 ops/s | 6.930e45 | ✓ |
| Sink-rate ratio | ≈2118 | 2118.2 | ✓ |
| Lloyd 2E/πℏ | ~1e81 ops/s | 1.079e81 | ✓ |
| Bekenstein 2πER/(ℏc ln2) | ~3.6e82 bits | 3.566e82 | ✓ |
| V4 factorization: Lloyd/Landauer@CMB gap | ~1e32 = (4.7e20)×(1.6e11) | 7.351e31 = (4.670e20)×(1.574e11) | ✓ |
| Earth atom budget | ~1.3e50 | 1.20e50 @ mean 30 amu (assumption-dependent, OOM-consistent) | ✓ (check module assumption) |

The V4.0 erratum's central claim — reversibility is the SMALLER factor
(1.6e11 ≪ 4.7e20) — verified independently.

Awareness V4.0 presence verified in BOTH main.tex and index.html
(byline, dateline, Appendix E model attribution); `paper-numbers.py
--check` machine-checks the pinned counts as the paper claims since V4.0.

## 4. Agent findings and adjudication

*(filled as the eight research agents report; every load-bearing
INACCURATE verdict independently re-verified before amendment)*

## 5. Amendments applied

*(running list)*

- `CLAUDE.md` SheafOfSorries passage (see §2).
- Lean docstring refreshes ×11 spots across 5 files (see §2). Full
  incremental build after the edits: **green** (8644 jobs, 0 errors,
  linters clean).
- `.modesty-allowlist.json` +6 entries with reasons (see §2).
- `Papers/awareness/quotes.json` appC-3/appC-4 manifest sync: the PAPER's
  printed attributions were already corrected to `heartbeats.md` in V4.0
  (s707), but the manifest's `claimed_source`/`claimed_file`/
  `paper_attribution_stale` fields had lagged, so every quote-audit run
  since V4.0 re-reported "stale attribution … paper fix pending".
  Manifest synced to the paper; re-run: **6 FOUND / 0 failing, no stale
  notes**. (Also refreshed `expected_location` hints and documented the
  prepend-drift of heartbeats.md line numbers.)
- Discovered independently of the agent fleet: `Papers/in-verse-elephant/`
  main.tex:226 + index.html:200 print `particle_physics 66` where the
  pinned benchmark (PPExpParticle) says **67** — the printed domain row
  sums to 198 against the stated 199 total. Queued for the in-verse
  amendment batch.

## 6. Unverifiable / deferred

*(filled at close)*
