# Session 709 — 2026-07-06

**Validation-derivation pass 24 + the cloning-optimality build begins.** Regime
PROOF. The one-line prompt `make session && derive experimental validation`
routed into the standing s676 validation-derivation directive. The session's
thesis: s708 declared the verified queue *empty*, and a fresh full-suite recon
proved that label stale — 20 verified candidates and 3 false docstrings were
still there.

## Goal

Two objectives, chosen against the CLAUDE.md "Next Priority" note (queue empty —
either re-run a fresh recon or commit to a multi-session build):

- Commit to the **cloning-optimality build** — the natural continuation of
  s708's Bužek-Hillery centerpiece, over the `BuzekHillery.lean` substrate.
- Run a **fresh full-suite recon** to test whether "empty queue" was a
  measurement or a stale label (the s702 / hb 410 lesson), with the hb-425
  docstring-arithmetic recompute folded into every scout.

**Outcome:** both delivered — 6 commits, ~18 new theorems (all axiom-clean),
full build 8628 jobs, all linters pass. The recon surfaced **20
adversarially-verified candidates + 3 confirmed prose errors** (a floor: 134 of
231 fleet agents hit the account session limit mid-run). Landed 4 candidates + 3
prose fixes + the cloning substrate; 16-candidate pass-25 queue banked.

## What we proved

- `Physics/Quantum/CloningOptimality.lean` (NEW, sorry-free, axiom-clean): the
  symmetric-subspace stage of the optimality half — `swapOp` involution +
  Hermitian + trace 2, the `symProj`/`antiProj` = (1±SWAP)/2 algebra, and the
  two-clone joint state's support in `Sym²(ℂ²)`.
- `swapOp_mul_self`, `symProj_idempotent`, `antiProj_idempotent`,
  `symProj_mul_antiProj`, `symProj_trace` (=3), `antiProj_trace` (=1) — the full
  projector algebra, closed entrywise on the 4×4 matrix.
- `symProj_mul_cloneAB` / `cloneAB_mul_symProj` / `antiProj_mul_cloneAB` — the
  support theorem `P₊ρ_AB = ρ_AB = ρ_AB P₊` and `P₋ρ_AB = 0`: the Bužek-Hillery
  two-clone output lives entirely in the symmetric subspace.
- `cloneAB_marginal_fst` / `cloneAB_marginal_snd` — both partial traces of
  `cloneAB` equal `BuzekHillery.cloneA` / `cloneB` exactly, tying the new joint
  state to the achievability module's marginals.
- `mercuryGRPrecession_enclosure` / `_in_asserted_band` / `_matches_measured` —
  Mercury's 42.98″/century perihelion advance DERIVED (π cancels exactly); the
  derived 42.98069 agrees with Park 2017's MESSENGER residual 42.9799 ± 0.0009
  at 1σ, and the asserted [42.5, 43.5] band becomes a derived consequence.
- `eht_shadow_shared_literal_co_lock` — 4-conjunct `rfl` lock pinning the EHT
  M87* 42±3 and Sgr A* 51.8±2.3 μas literals across `BlackHoleTest` and
  `BlackHoleShadowTest` (hb 419 exact-identity class, K_J·Φ₀ precedent).
- `qhe_alpha_shares_codata2018_literal` + `morel_value_outside_qhe_alpha_band` —
  the QHE α⁻¹ shared-literal lock plus the honest-negation that Morel 2020's own
  published `137.035999206(11)` sits ~5.8× the encoded 1σ outside the band.

## What we advanced

- Cloning **optimality itself** is neither proved nor stated — deliberately. The
  genuine statement quantifies over *all* CPTP cloning channels, which PhysProof
  can't yet express; a statement over a narrower class would be a
  witness-shallow stub. Named referent in-module (~2–4 sessions).
- The never-give-up gate ran the first *completed* 19-tactic `make brute` sweep
  on `haagKastler_is_lcqft_on_minkowski_unconditional` (s708's aborted on a
  sorrydb data bug). All 19 honest fails; postmortem logged; sorry preserved.
- 16 recon candidates queued for pass 25 (`META/validation-recon-pass24-queue-2026-07-06.md`).

## What worked

- **The recon *as* the docstring-audit.** hb 425 proposed a dedicated
  docstring-arithmetic pass; folding the recompute into every scout's job
  instead fired 3 catches on its first outing — cheaper to run than to skip.
- **Per-file fleet + salvage-from-wrapper.** 134 of 231 agents hit the account
  session limit, but the 97 completed agents' results salvaged fully from the
  wrapper JSON `result` field — per-item granularity (s704 lesson) made the
  limit survivable rather than a total loss.
- **Scratch-testing the giant-rational `norm_num` first.** The Mercury
  enclosure and 1σ-agreement proofs run over exact rationals ~10⁴⁷; a
  `lake env lean` scratch confirmed `norm_num` closes them before editing the
  module, avoiding a slow failed build.
- **Did NOT work: the abstract projector-algebra route.** `rw [show 1+S+(S+1) =
  2•(1+S)]` after `smul_mul`/`mul_add` failed to match (instance-level term
  mismatch under the smul); abandoned for the entrywise route.

## Proof patterns discovered

- **Entrywise, not abstract, for small concrete matrix algebra.** On 4×4
  `Matrix (Fin 2 × Fin 2) ℂ`, projector identities close by `ext ⟨i,j⟩ ⟨k,l⟩;
  fin_cases …(×4); simp [defs, mul_apply, one_apply, Fintype.sum_prod_type,
  Fin.sum_univ_two]; norm_num` far more reliably than algebraic rewrites.
- **`-Finset.sum_boole` for filter-card traces.** `simp` aggregates a SWAP-trace
  if-sum into a `{x | …}.card` over ℂ (undecidable at that type); pass
  `-Finset.sum_boole` (or `rw [Matrix.trace, Fintype.sum_prod_type]` first) to
  keep it an arithmetic sum `norm_num` can close.
- **π-cancellation → pure rational.** When a physics formula carries `π` in the
  numerator and the unit conversion carries `1/π` (rad↔arcsec via `648000/π`),
  the π's annihilate and the whole quantity is exact rational arithmetic that
  `norm_num` evaluates directly, even at 10⁴⁷-scale literals.
- **Workflow args as a script constant, not the `args` global.** For a
  self-contained fleet, embed the work-list in the script; the first launch died
  instantly because `args.files` was `undefined` (`args` is for parameterized
  *named* workflows).

## Difficulty calibration

- `CloningOptimality (module)`: rated MEDIUM, actually MEDIUM — the projector
  algebra was the friction (abstract route failed), not the physics; ~1 session
  as priced.
- `mercuryGRPrecession_matches_measured`: rated MEDIUM (80–120 LOC), actually
  EASY/MEDIUM — the π-cancellation made it pure `norm_num`; the only care was
  robust brackets and the honest-scope docstring.
- `eht_shadow_shared_literal_co_lock`: rated EASY, actually EASY — closes by
  `rfl` (exact-identity lock).

## Literature

- **Mercury perihelion:** Einstein, *Erklärung der Perihelbewegung des Merkur*
  (Sitzungsber. Preuss. Akad. Wiss., 1915); Misner-Thorne-Wheeler §40; Park,
  Folkner, Konopliv et al., AJ 153, 121 (2017), DOI 10.3847/1538-3881/aa5be2.
  GM_⊙ = 1.32712440018×10²⁰ m³/s² (JPL DE430; IAU 2015 nominal 1.3271244×10²⁰).
- **Cloning optimality:** Bužek & Hillery, PRA 54, 1844 (1996); Werner, PRA 58,
  1827 (1998); Bruß-Ekert-Macchiavello, PRL 81, 2598 (1998); Scarani et al.,
  RMP 77, 1225 (2005) §II.
- **EHT:** ApJL 875, L1 (2019); ApJL 930, L12 (2022).
- **α⁻¹ tension:** Tiesinga et al. (CODATA 2018), RMP 93, 025010 (2021); Morel
  et al., Nature 588, 61 (2020), DOI 10.1038/s41586-020-2964-7.
- **Holometer (prose fix):** Chou et al., PRL 117, 111102 (2016), DOI
  10.1103/PhysRevLett.117.111102 (WebSearch-confirmed via OSTI 1325963).
- **CHSH (prose fix):** Shalm et al., PRL 115, 250402 (2015); Giustina et al.,
  PRL 115, 250401 (2015); Storz et al., Nature 617, 265 (2023).

## Formalization insights

- Lean forced the **witness-depth honesty of NOT stating optimality.** It would
  have been easy to write a `no_cloner_exceeds_5_6` quantified over
  Bužek-Hillery-shaped maps and call the node closed — but that inhabits the
  same trap as a PEmpty subalgebra: a statement that typechecks while missing the
  physics. The honest move was the substrate + a named docstring gap.
- The **provenance discipline on the Mercury lock**: the 1σ agreement is
  genuinely true at the published elements but depends on `a` to the 6th digit,
  so the docstring must say the 1PN *formula* is cited (not derived from the
  field equations in Lean) and pin GM's source — else "derived" overclaims.
- A **`_literal` suffix + convention-pinning docstring** is how the QHE lock
  stays honest: it certifies transcription consistency, not a physical
  derivation, and names the live doi-vs-value tension it disciplines.

## In plain language

Two everyday pictures. First, the cloning substrate: the two copies out of the
best quantum photocopier are perfectly interchangeable, so we built the "swap
test" and a pair of sieves that split any two-copy state into its swap-proof and
swap-hating parts (mesh sizes 3 and 1), then proved the real copier's output
passes entirely through the swap-proof sieve — the stage on which "no copier
beats five-sixths" plays out. (analogy confidence 78/100 — the sieve image
suggests separating grains, but projectors act on amplitudes and the mesh sizes
are subspace dimensions.) Second, the session's meta-lesson: I had marked a
filing cabinet EMPTY and moved on, and opening every drawer found twenty folders
still inside, one of them the most famous single measurement in gravity, plus
three memos whose own attached receipts contradicted them. "Empty" on the
outside of a box is not evidence about the inside. (analogy confidence 88/100 —
undersells that the fleet is 70 readers at once, not one person serially.)

## How this connects to the mass gap

Indirectly, through the honest-count discipline the Yang-Mills road runs on. The
cloning-optimality substrate is a clean instance of the charter's rule: build
the mathematics in-house, and when the headline claim needs a witness level the
repo can't yet express (here CPTP channels; there constructive 4-D QFT), state
the substrate and name the gap rather than stub the theorem. The Mercury
derivation is the validation-as-proof thesis at its sharpest — a measured number
becomes a theorem tying the formal apex to the physical world, reach named
in-module.

## What should happen next

- **Pass 25 from the banked queue** (verify done-status against the tree first).
  Top: `gw250114_area_increase_1sigma` (90), `josephson_si_literal_encloses_derived`
  (88), the untheoremed `m87_bh_mass` YAML row (88), `hubbleShoesTest` missing
  instance (88), BBN He-4 encode + 2σ (86), Nelson-Kosterlitz jump (85 —
  **tighten the band** per the verifier's defeat vector), de Sitter T=H/2π (82),
  Moore-Read e/4 (70).
- **OR continue the cloning-optimality build** — the CPTP/Choi layer, the
  optimality theorem's prerequisite.
- **Prediction calibration:** s708 predicted "no pass 24 — the queue is empty."
  That held literally (the *queue* was empty) but missed that a fresh
  *measurement* refills it. New prediction: pass 25 lands ≥ 6 of the 16 queued
  candidates in one session; the M-tier derivations (Nelson-Kosterlitz, de
  Sitter, Moore-Read) may spill to a second pass.

## Open questions

- Is "empty/dry" ever a trustworthy label, or must the loop re-measure the pool
  every time before believing its own prior verdict? Three sessions running
  (s702, and s709 twice-over) the label has been wrong when checked. Process
  experiment `pexp-709-01` tests the cheaper version.
- Can optimality be stated at genuine witness level without the full CPTP
  formalism — over the covariant-channel subclass Werner's proof actually uses —
  or is that the same witness-shallow trap in disguise?

## Sorry status changes

No open-sorry status changes: the session's proofs are all new theorems, not
sorry closures. Open sorrys unchanged at 12 attackable + 13 permanent
admissions. The `haagKastler` gate attempt logged a completed brute sweep +
postmortem; sorry preserved honestly.

## Session audit

Full build clean (8628 jobs, 0 errors, 6 linters pass). New module carries
`assert_no_sorry` guards + `#print axioms` (propext/Choice/Quot.sound). All
commits passed gitleaks + bound-widening gates. Prose fixes are docstring/YAML
only (no proof surface touched). `make end` runs the integrity + honesty +
governance suites.

## Files modified

- `PhysProof/Physics/Quantum/CloningOptimality.lean` (new, ~240 lines)
- `PhysProof/Physics/Quantum/BuzekHillery.lean` (docstring cross-ref)
- `PhysProof/Validation/QuantumCloningTest.lean` (docstring cross-ref)
- `PhysProof/Validation/CosmologyGravity/ClassicalAndPTATest.lean` (+120, Mercury)
- `PhysProof/Validation/CosmologyGravity/BlackHoleShadowTest.lean` (+40, EHT co-lock)
- `PhysProof/Validation/CondensedMatter/CasimirQHETest.lean` (+60, α lock + negation)
- `PhysProof/Validation/ParticlePhysics/CHSHLoopholeFreeTest.lean` (2 prose fixes)
- `PhysProof/Validation/DigitalTest.lean` (1 prose fix)
- `PhysProof.lean` (register `CloningOptimality`)
- `META/validation-recon-pass24-queue-2026-07-06.md` (new)
- `JOURNAL/session-709.{svg,mobile.svg}` (new)

## Activity log highlights

`session_start` → `strategy` (recon fleet launch) → fleet completes (97/231
salvaged) → `milestone` (cloning-optimality substrate sorry-free) → `deadend`
(abstract projector route) → `explain` (why 5/6, symmetric subspace) →
`calibration` (the stale-label finding) → `proved` (Mercury 42.98) → `proved`
×2 (EHT + Morel locks) → heartbeat 427. ~12 manual cognitive events.
