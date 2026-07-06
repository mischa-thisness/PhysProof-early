# Session 708 — Pass 23: the queue drains; the best possible copy, computed

**Date:** 2026-07-05
**Regime:** PROOF (all-pillars campaign, standing validation-derivation directive s676)
**Arc:** validation-physics derivation campaign, execution pass 23 — the final pass from the s704 verified queue

## Goal

Mischa's directive: `make session && derive experimental validation`. Per the
standing s676 campaign directive and the s707 carry-forward, that meant pass 23
of the validation-derivation program under the hb 417 filter ("a lock stops
being witness-depth progress when its flip test breaks nothing anyone would
ever flip"): the Bužek–Hillery achievability derivation (the one genuine M-tier
item left), the hb 419 shared-literal exact-identity sweep, the filtered tail
(FQHE / BMV / GUT / muon / Lloyd-redesign), and the admission-tagging lint
(priority #2).

**Outcome: 8/8 landed + 1 honest skip.** 7 commits, 12 files, every lock
flip-tested, the whole diff adversarially verified twice (recon fleet with
2 verify agents pre-build; 3-critic fleet post-build). The pass-20 verified
queue is now EMPTY. Two new prose-vs-source catches (#5 and #6 in the hb 420
series). Full build clean (8627 jobs); open sorrys unchanged at 12 (no new
sorrys, none discharged — this was a derivation pass, not a sorry pass).

## What we proved

1. **Bužek–Hillery achievability** (`PhysProof/Physics/Quantum/BuzekHillery.lean`,
   NEW, 14 decls, axiom-clean `propext/Classical.choice/Quot.sound`): the
   explicit 1996 universal cloner as a √6-scaled integer-amplitude three-qubit
   table (`2α, α, α, 2β, β, β` — zero square roots anywhere); both clone
   reduced density matrices computed by hand-rolled partial trace and proved
   equal to the shrinking-factor form `(2/3)|ψ⟩⟨ψ| + (1/6)·1`; clone fidelity
   **exactly 5/6 for every unit input**; the ×6 inner-product-preservation
   witness (the map extends to a unitary — extension cited, not formalized);
   trace-1 + Hermiticity. Key insight: the fidelity is the *homogeneous*
   polynomial identity `⟨ψ|ρ|ψ⟩ = (5/6)‖ψ‖⁴`, closed by pure `ring` with no
   normalization hypothesis — the physics `5/6` is a corollary of `‖ψ‖ = 1`.
   Wired into `QuantumCloningTest.lean` via
   `buzek_hillery_achievability_matches_derived`. **Honest scope:**
   achievability only; optimality (Werner 1998 / Bruß–Ekert–Macchiavello 1998)
   stays cited — the symmetric-subspace build is multi-session, and this
   module is now its substrate.
2. **Six exact-identity locks** (hb 419's falsifier answered — the sweep found
   FIVE more shared-literal pairs beyond the metrology triangle):
   `rydberg_mInverse_c_exact_gap` (the CODATA-2022 m⁻¹ literal × SI-exact c
   differs from the CODATA-2018 Hz literal by exactly `409220047/500000 =
   818.440094 Hz` — the 2018→2022 R_∞ shift as an exact rational);
   `proton_mass_chain_exact_gap` (`ratio×m_e − m_p = 3789027/10¹⁶` across
   FundamentalConstantsTest × ParticleZooTest); `proton_mass_pdg_truncation_exact`
   (the suite's only cross-file duplicate of a *measured* constant: exactly
   `1/6250000 MeV` between the 8- and 6-decimal PDG proton masses);
   `eOverH_josephson_exact_wire` (`eOverH×2 = K_J×10⁹` — the exact triangle
   becomes a quadrilateral); `graphene_plateaus_pin_RK` (`2×R_xy(ν=2) =
   10×R_xy(ν=10) = R_K` exactly + the ν=6 truncation band, honestly
   classified band-only); `von_klitzing_RK_literal_is_floor` +
   `josephson_KJ_literal_is_floor` (each literal is the exact decimal floor
   of its SI value — pins the last digit the pass-21 bands leave free).
3. **BMV Newtonian phase derived** (`bmvNewtonianPhase_derived =
   533944000/1054571817 ≈ 0.5063 rad`) through the four design-literal
   Measurement projections — previously flipping mass/separation/time broke
   *nothing*; now a separation flip breaks 4 sites. Plus the detectable-band
   membership and the order-of-magnitude lock vs the proposal's `~1 rad`
   (exact equality correctly NOT claimed).
4. **The GUT unification condition's first theorems** (it had zero, repo-wide):
   `sm_couplings_do_not_unify` (∀M — the two crossing equations demand
   `log-scale/(2π) = 441/109` and `126.6/23` simultaneously; eliminating the
   log atom forces `π = 0`); `sm_crossing_scales_disagree` (>25%);
   `mssm_crossing_scales_agree` (<1/200, actual 1/211, stated over structure
   fields); `mssm_couplings_do_not_unify_exactly` (5.25 ≠ 5.275 — the band is
   the maximal honest statement). The famous SM/MSSM asymmetry, kernel-checked.
5. **FQHE Laughlin pumping** (`laughlin_pumped_charge`: threading `Φ₀ = h/e`
   pumps exactly `νe`, all `ν, e, h`; the `ν = 1/3` quasiparticle charge; the
   Measurement literal locked via the floor-of-value idiom). The local
   `Φ₀ = h/e` is deliberately not `JosephsonRelation`'s superconducting
   `h/2e` (verbatim reuse would give `1/6` — a trap the recon named).
6. **Muon Schwinger anchor** (`muonGMinus2_band_contains_schwinger_derived`):
   the band named for `α/(2π)` gets its formula-side witness by lepton
   universality of the one-loop term — the electron file's pass-22 bracket
   transfers in ~10 lines, exactly as re-priced.
7. **The Lloyd honest redesign** (the s705 "do NOT build as specified" honored):
   `lloydCeilingDerived = 4c²/h` exact (the π cancels through `ℏ = h/2π` — no
   π-bounds needed); **`lloyd_printed_si_gap_in_band`** — Lloyd's printed
   `5.4258×10⁵⁰` exceeds the SI-2019 exact value by `[2,3]×10⁴⁶` (exactly
   `2.30041×10⁴⁶`, *more* than the stated `1×10⁴⁶` uncertainty) — the
   1998-era-constants defect as a bracketed theorem (the s707
   `thetaW_scheme_gap_in_band` idiom); the 4-digit agreement lock (scoped
   in-docstring); the falsifier outer-bound; the ~37-OOM headline priced
   against the derived value; the two Foundations siblings co-locked. Band
   re-labeled, NOT widened (ratchet respected); Measurement literal untouched
   (source-faithful to Nature 406).

## What we advanced but didn't complete

- **Cloning OPTIMALITY** (`≤ 5/6`): still cited, not proved — the
  symmetric-subspace argument is a genuine multi-session build. What changed:
  `BuzekHillery.lean` now provides the concrete substrate it will instantiate
  against.
- **The Margolus–Levitin bound itself** (`ops/sec ≤ 2E/(πℏ)` behind the Lloyd
  numbers): named as open in-module; the mean-energy QSL build remains the
  genuinely separate multi-session item (s700's honesty correction stands).
- **Never-give-up gate**: first GENUINE attempt on
  `latticeGapSurvivesContinuumLimit_unconditional` (19-tactic brute sweep, all
  honest fails — notably `aesop` cannot invent the author-refused constant
  witness because the nested `∃/∧/∀` shape requires constructing `fun _ => 1`).
  Blocker unchanged: Wilson-action transfer matrix + Balaban UV stability
  (charter Layer 11/14). Logged as `brute:` family; sorry + markers preserved.
- **Admission-tagging lint**: already existed (s707, advisory) — ran clean (13
  bound, 24 markers, both directions). Wiring into `INTEGRITY_CHECKS` stays
  gated on open proposal `prop-2026-07-05-003`; not wired unilaterally (L2).

## What worked / what didn't

- **Worked: scratch-first pricing.** The whole BH module was de-risked in a
  6-probe scratch file before touching the tree — every theorem shape
  kernel-checked in isolation, so the module built almost first-try.
- **Worked: build-as-verified.** Landed the BH module and the Rydberg lock
  while the fleet's verify agents were still running; both verifiers then
  independently confirmed the landed work (one explicitly noted the mid-flight
  landing and refused to re-propose — the race-safe file-system-as-coordination
  behavior from s704 again).
- **Worked: adversarial verification doing design work.** The BH verify agent
  REFUTED the recon spec's fidelity coefficient (`(2/3)S²+(1/6)S` — wrong;
  only agrees at `S=1`) and caught a fabricated page number (PRA 54, "4446" →
  1844). I had independently hit the same coefficient issue in the probe file;
  the convergence is the confidence.
- **Didn't (then did): three Lean traps in one theorem.** `ring` inside
  `first | ring | linear_combination` silently falls back to `ring_nf`,
  SUCCEEDS without closing, and starves the second arm — use `ring1`.
  Default-simp `map_ofNat` does not fire on `(starRingEnd ℂ) 2` — pass
  `Complex.conj_ofNat` explicitly (explicit simp args re-key the
  discrimination tree). `fin_cases`-produced `⟨0,⋯⟩` indices don't match
  `simp only` cons_val lemmas — use full `simp` in the branches (the
  Pauli.lean house recipe exists for this exact reason).
- **Didn't: sed with unescaped `![`.** The first BH flip test was a silent
  no-op sed — caught by the mandatory grep-after-sed verify (the exact s705
  gotcha, re-confirmed as load-bearing).

## Proof patterns discovered

- **Homogenize, then normalize** (BuzekHillery): when a quadratic-form value
  depends on a normalization, prove the *homogeneous* polynomial identity
  first (`⟨ψ|ρ|ψ⟩ = (5/6)‖ψ‖⁴`, pure `ring`, no hypothesis), then specialize
  `‖ψ‖ = 1` as a corollary. Sidesteps every `linear_combination` coefficient
  puzzle; the physics constant appears as the leading coefficient of an
  identity rather than the output of a constrained computation.
- **Integer-amplitude scaling** (BuzekHillery): store `√6 × state` so all
  amplitudes are integer multiples of `α, β`; the normalization reappears as
  a disclosed `1/6` in the density matrices. Zero `Real.sqrt` in the whole
  module. (Generalizes s694's square-to-rationalize.)
- **Exact-gap lock** (Rydberg, proton chain, PDG twins): when two files store
  the same constant at different epochs/precisions, lock the *difference* as
  an exact rational equality — stronger than any containment, breaks on
  either literal's 9th digit, and the gap itself is physics (the 2018→2022
  shift, the truncation ulp).
- **Eliminate-the-transcendental-atom** (GUT): two linear equations in
  (`log`, `π`) with inconsistent rational ratios refute an ∀-scale claim —
  `field_simp` + `nlinarith [Real.pi_pos]` closes "these curves never meet"
  with no transcendental bounds at all.
- **Naive-fixer-proof locks** (graphene): the flip test that matters is
  flipping BOTH in-file sites "consistently" — the file rebuilds clean and
  only the cross-file lock breaks. This is hb 417's monotone-defeat vector,
  now demonstrated rather than hypothesized.

## Difficulty calibration

- Bužek–Hillery achievability: the queue rated it M-tier conf 72; actual difficulty matched M-tier — ~3 hours
  including probes and verification, with the cost concentrated in three Lean
  traps (ring1/conj_ofNat/fin_cases), not in the mathematics. Rating accurate.
- The identity locks: predicted 15–30 min each; actual per-lock build time matched the pass-21/22 lock
  economics, with the sweep+verify agent
  overhead dominating — and that overhead is where the real value (two prose
  catches, the defeat-vector design) came from.
- GUT pair: the recon predicted one session for both theorems; actual was one pass
  with a single sign-slip fix (`lt_abs` branch) — and `nlinarith` closed
  the ∀-scale refutations first try, easier than expected for a
  transcendental-atom elimination.
- Lloyd redesign: expected iteration on the 9-point spec; actual was a single-pass build — the s704 verifier's impossibility proof had already done
  the hard thinking.
- CyclicUniverse coherence: the queue rated it conf 85 (highest in the tail); actual verdict was SKIP_DECORATIVE under hb 417 — the confidence score
  measured buildability, not worth-building. A ranker-vs-filter divergence
  worth remembering.

## Literature

- Bužek, V. & Hillery, M., "Quantum copying: Beyond the no-cloning theorem,"
  [Phys. Rev. A 54, 1844 (1996)](https://link.aps.org/doi/10.1103/PhysRevA.54.1844)
  ([arXiv:quant-ph/9607018](https://arxiv.org/abs/quant-ph/9607018)) — the
  universal 1→2 cloner; fidelity 5/6, input-independent (verified via
  WebSearch this session; the recon agent's "PRA 54, 4446" was a fabricated
  page number, caught by the verifier).
- Werner, R.F., "Optimal cloning of pure states," Phys. Rev. A 58, 1827
  (1998); Bruß, Ekert & Macchiavello, PRL 81, 2598 (1998) — optimality of
  (2N+1)/(3N); cited, not formalized.
- Scarani, Iblisdir, Gisin & Acín, "Quantum cloning,"
  [Rev. Mod. Phys. 77, 1225 (2005)](https://arxiv.org/pdf/quant-ph/0511088) —
  the standard-form cloner conventions used in the module docstring.
- Bose et al., "Spin Entanglement Witness for Quantum Gravity,"
  [PRL 119, 240401 (2017)](https://pubmed.ncbi.nlm.nih.gov/29286711/) — the
  BMV proposal; the Newtonian interaction phase goes as `1/d` (the file's
  `d³` was dimensionally wrong, now fixed and kernel-checked).
- Georgi, Quinn & Weinberg, PRL 33, 451 (1974); Dimopoulos, Raby & Wilczek
  (1981) — one-loop coupling running and the (non-)unification arithmetic.
- Lloyd, S., "Ultimate physical limits to computation," Nature 406, 1047
  (2000) — the printed `5.4258×10⁵⁰` reflects 1998-era constants; the gap to
  SI-2019 `4c²/h` is now a bracketed theorem.
- Laughlin, R.B., PRL 50, 1395 (1983) — the flux-pumping argument behind the
  `e/3` quasiparticle charge.
- Tiesinga et al., "CODATA 2018," Rev. Mod. Phys. 93, 025010 (2021) — the
  Rydberg-frequency concise form `3.2898419602508(64)×10¹⁵ Hz` (the file's
  `2400 Hz` uncertainty matched no epoch; corrected to 6400).

## Formalization insights

Lean forced precision on exactly the right things this session. The BH
fidelity's homogeneity was invisible in the physics literature (which always
works normalized) but became the natural statement the moment `ring` was the
target tactic — and it is *stronger*: universality holds as an algebraic
identity, with the unit sphere entering only at the end. The GUT
non-unification proof is more honest than the textbook telling: "the SM
couplings nearly meet" is, at recorded inputs, a theorem that they *never*
meet, plus a quantified near-miss — prose cannot hold both simultaneously,
types can. And the Lloyd redesign shows the mature form of the campaign: when
a committed band and a derived value genuinely conflict, the honest move is
neither forcing the lock nor widening the band, but bracketing the gap itself
as a theorem with its provenance named.

## In plain language

The project keeps a museum of measured numbers, each in a display case with
tolerance labels. This session did three kinds of work. First, it built a new
working exhibit from scratch: the best quantum photocopier physics allows,
assembled gear by gear inside the proof assistant, with a machine-checked
plaque proving both of its copies come out exactly five-sixths faithful no
matter what page you feed it — and an honest second line admitting that "no
copier can do better" is still quoted from the textbook, not yet proved here.
Second, it strung tripwires between duplicate ledger entries in different
rooms: where two cabinets record the same constant, the difference between
them is now itself an exhibit — an exact number, down to the last digit — so a
clerk who quietly retouches one copy (even "fixing" that cabinet's own
checksheet to match) trips the wire to the next room. Third, it rewrote two
mislabeled plaques after checking them against the receipts: one had done its
multiplication wrong with its own numbers, and one justified a tolerance no
source ever issued.

Analogy confidence: 82/100.

## How this connects to the mass gap

Two roads. Concretely: the GUT non-unification pair makes the
`RenormalizationGroup`-adjacent coupling-running layer load-bearing — the same
one-loop β-coefficient machinery (`b₃ = 7`, asymptotic freedom) that the
Yang-Mills pillar's `uv_stability` road runs through, now with its first
∀-scale theorems. Methodologically: the mass gap will one day be a *derived
number confronting a band* (the lattice glueball spectrum); every idiom this
campaign hardens — exact-gap locks, scheme/epoch-gap bracketing, the
flip-test taxonomy, the naive-fixer-proof cross-file wire — is the
verification apparatus that number will land into. The Lloyd redesign is the
dress rehearsal for the day a derived YM quantity disagrees with a committed
literal by more than its stated uncertainty.

## What should happen next

1. **The queue is EMPTY — do not invent a pass 24 from it.** Either re-run the
   full-suite recon fresh (the s702 lesson: dry-pool labels go stale) or
   commit to the multi-session builds: Casimir mode-sum (K-tier), ML
   mean-energy QSL, BCS n=16 γ-enclosure, or **cloning optimality**
   (symmetric-subspace) — which now has its substrate (`BuzekHillery.lean`)
   and is the natural continuation of this session's centerpiece.
2. **The admission-tagging lint wiring** waits on `prop-2026-07-05-003`
   (L2-gated, open). When approved, it is a one-line `INTEGRITY_CHECKS` add.
3. **Tooling carry-forward:** `dashboard-yaml-lint.sh` emits
   non-deterministic false "missing required field" errors (the close fleet
   hit it on QuantumCloningTest.lean) — a small housekeeping fix for a
   future session.
4. **hb 419's hypothesis is now fully answered** (five more pairs existed and
   are locked). The remaining falsifier half — "the next such identity lock
   never fires on a real drift within 50 sessions" — is now armed across 8
   exact locks; nothing to build, just watch.
5. Previous prediction calibration: s707 predicted "pass 23 only under the
   hb 417 filter; the one genuine derivation is Buzek–Hillery; do not build
   the Lloyd lock as specified" — all three held exactly. The CyclicUniverse
   skip validates the filter's negative direction.

## Open questions

- The graphene flip test showed cross-file locks catch what in-file locks
  cannot (the consistent-refactor defeat). Is there a *systematic* residue of
  in-file-only-locked constants? The sweep covered the named SI/CODATA
  families; a future recon could grep for any Measurement value whose digit
  string appears in ≥2 files with no exact wire.
- The BH module proves the cloner extends to a unitary via inner-product
  preservation but doesn't build the extension. Is a general
  "isometry-on-a-subspace extends to a unitary" brick (finite-dim) worth
  landing as substrate for the optimality build?

## Sorry status changes

- Open: 12 → 12 (unchanged — no new sorrys, none discharged; this was a
  derivation pass over sorry-free validation files).
- Done: 679 → 679 headline (the new theorems are additions to sorry-free
  files, tracked as proved declarations, not sorry-DB discharges).
- Never-give-up gate: `latticeGapSurvivesContinuumLimit_unconditional` got its
  FIRST genuine attempt (brute family, 19 tactics, honest fail, logged) — the
  0-real-attempts floor violation named in the briefing is cleared.

## Session audit

- Full `lake build`: clean, 8627 jobs, all linters pass.
- `#print axioms` on all new marquee theorems: `propext, Classical.choice,
  Quot.sound` only (BuzekHillery spot-checked in-file; validation locks are
  `norm_num`/`ring` arithmetic).
- Flip tests: BH amplitude (8+ sites), Rydberg Hz literal (3 sites), BMV
  separation (4 sites), MSSM β (1 site — the missing-constraint case),
  graphene both-sites (cross-file lock only — the defeat-vector case), Lloyd
  literal (2 new sites; the old band tolerates 54259, the new locks do not).
  All flips reverted; grep-after-sed verified each application.
- Adversarial verification: 4-lane recon fleet + 2 verify agents (pre-build);
  3-critic fleet (honesty/physics/xref) over the full session diff
  (post-build) — 6 actionable findings, ALL verified then applied: the Lloyd
  gap's "1998-era constants" story refuted (the paper's own rounding,
  provenance now stated as consistent-with), the Lloyd edge/center
  conflation, the Rydberg 818.44 Hz decomposition (899.38 shift − 80.94
  table rounding), the muon anchor re-proved against the committed band
  OBJECT (its literal-restatement would not have caught the drift its own
  prose warned about), GUT log-scale qualifiers (~17% in mass units), and a
  FOURTH Lloyd literal copy found in GaiaSimulation.lean — docstring fixed +
  co-locked (the printed value now breaks 4 sites across 3 files). The
  sharpest meta-finding: two of the six were fresh errors in docstrings I
  wrote THIS session — hb 420 confirmed on the auditor itself.
- `check-admission-tags.py`: OK (13 bound, 24 markers, both directions).
- Bound-widening ratchet: no theory bound widened (the SpectralTest
  `uncertainty` correction 2400→6400 is a Measurement σ restored to its
  source value — theory bounds untouched; the Lloyd band re-labeled, not
  moved).

## Files modified

- `PhysProof/Physics/Quantum/BuzekHillery.lean` (NEW, ~330 lines)
- `PhysProof/Validation/QuantumCloningTest.lean` (+wiring theorem)
- `PhysProof/Validation/ParticlePhysics/SpectralTest.lean` (docstring fix ×3
  surfaces + 2 locks + eOverH wire)
- `PhysProof/Validation/QuantumGravity/GravEntanglementTest.lean` (d³→d ×2 +
  derivation + 3 locks)
- `PhysProof/Physics/GUT/CouplingUnification.lean` (4 theorems + 3 prose
  surfaces + NARRATIVE/PLAIN refresh)
- `PhysProof/Validation/FundamentalConstantsTest.lean` (2 locks + prose rider)
- `PhysProof/Validation/ParticlePhysics/QCDTest.lean` (2 locks + import)
- `PhysProof/Validation/CondensedMatter/CondensedMatterBenchmarksTest.lean`
  (3 locks + import)
- `PhysProof/Validation/ParticlePhysics/MuonGMinus2Test.lean` (1 lock +
  NARRATIVE fix)
- `PhysProof/Validation/CondensedMatter/FQHEFractionalChargeTest.lean`
  (derivation + 3 theorems)
- `PhysProof/Validation/UltimateLaptopTest.lean` (redesign: 7 decls + YAML
  re-label + docstring corrections)
- `PhysProof.lean` (module registration)
- `META/derive-all-validation-physics-roadmap-2026-06-18.md` (pass-23 section)

## Activity log highlights

- `strategy` → the pass-23 plan under the hb 417 filter
- `stuck` → latticeGap never-give-up sweep (honest fail, first real attempt)
- `discovery` → the homogeneous fidelity identity + the ring/ring_nf trap
- `proved` ×5 → rydberg exact gap, BH cloner, BMV phase, GUT pair, identity batch
- `milestone` → pass 23 complete; the verified queue is empty
