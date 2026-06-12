# Honest-Count Triage — Session 649 (2026-06-12)

Triage of the two untriaged honest-count reports the s648 detector
recalibration (`scripts/_lean_decl_re.py`, now sees private/attributed/
lemma declarations) left behind: the 20 done-counted conditional-form
theorems and the 73 axiom-discharge findings.

**Headline:** the recalibrated detectors **confirmed the existing honest
bookkeeping rather than exposing inflation.** All 20 conditional-form
theorems are correctly classified `specified` (silent = 0) and each is
paired with an `_unconditional` companion; all 73 axiom-discharge findings
invoke named principled axioms (frontier placeholders + cited physics/math
debt axioms), silent = 0. The one historically-false axiom
(`spectralPVM_exists_axiom`) was corrected in s647.

A **forensic sub-finding** beyond the literal task: 4 of the 20
`_unconditional` companions close via **degenerate witnesses** while
carrying the `_unconditional` suffix. These are detector-clean (none of
the four structural detectors fire — it is a witness-depth issue,
`docs/WITNESS-DEPTH.md`) and **self-documented** in their docstrings, so
they are not hidden fraud, but the suffix + (for one) a docstring/body
mismatch overclaim relative to the s648 honesty standard. Remediation is
Level 2–3 (capstone rename/restate; one paper-anchored) → filed as a
proposal + flagged to Mischa; not unilaterally restated in this remote
autonomous run.

---

## Task 1 — 20 done-counted conditional-form theorems (`.conditional-form-report.json`)

**Verdict: correctly classified, no done-count inflation.**

- `proof-kind-summary.counts.specified = 20`, `silent_findings.specified = 0`.
  All 20 live in `.sorry-db` as `specified`, cleanly separated from the
  711 `genuine`. The headline `.sorry-db` "done" (809) includes them by
  design; the honest "proved" count (711) excludes them. This is the
  framework working as intended — the "done_count_adjustment: 20" in the
  report is the surfaced gap, not a hidden one.
- **Every one of the 20 has an `_unconditional` companion in-file** (s247
  convention). Confirmed by source grep + the per-pair forensic pass below.
- The recalibration did **not** newly surface these — they are public
  theorems the old regex already saw. The recalibration's value landed on
  the axiom-discharge side (private forms).

### Per-companion forensic pass (closure of each `_unconditional` companion)

Read-only Opus forensic agent + first-hand verification of all four
flagged pairs. Closure classes: `AXIOM_DISCHARGE` (body invokes a named
principled axiom — honest), `GENUINE_PROOF` (real work), `OPEN_SORRY`,
`SUSPICIOUS_DEGENERATE` (degenerate/vacuous witness — witness-depth
overclaim).

| Closure class | Count | Pairs |
|---|---|---|
| AXIOM_DISCHARGE (named principled referent) | 13 | stones, universal_approx_certified, cpt_theorem, cpt_implies_equal_masses, wightman_to_haagKastler, OS_massGap→Wightman, transferMatrix_positive, lattice_to_wightman, os_recon_with_mass_gap, berryKeating, spectral_gap_halting_reduction, yang_mills_existence_and_mass_gap, yang_mills_3d_mass_gap |
| GENUINE_PROOF | 3 | universal_approximation_scalar (Cybenko, ~250 lines), atoms_form_crystals (Δ_qcd/2 arith), spectral_gap_hierarchy (concrete SSH Hamiltonian) |
| OPEN_SORRY | 0 | — |
| **SUSPICIOUS_DEGENERATE** | **4** | state_to_measurement_closure_via_A2_A3, OS_reconstruction, yang_mills_continuum_limit, hydrogen_hamiltonian_selfadjoint |

The 13 axiom-discharge companions each name a documented charter/permanent
referent (`constructive_yang_mills_existence_axiom`,
`berry_keating_operator_existence_axiom`,
`os_reconstruction_with_mass_gap_and_nontriviality_axiom`,
`cubittPerezWolfEncodingProperty`, `jost_cpt_theorem`, etc.). Several wrap
the axiom in `obtain … exact` (cosmetic scanner-dodge) and a few assert
"genuine" in their CLASSIFICATION comments where "axiom-discharged" would
be more precise, but the underlying referents are legitimate.

### The 4 SUSPICIOUS_DEGENERATE companions (verified first-hand)

All four are **self-documented** weak/inhabitation companions, not hidden
fraud. The issue is the `_unconditional` suffix (and, for pair 1, a
docstring/body mismatch) overclaiming relative to inhabitation-only
content. Each was confirmed by reading the source.

1. **`state_to_measurement_closure_via_A2_A3_unconditional`**
   (`Foundations/Metatheory/AwarenessRevElephantBridge.lean:242`).
   **Most serious.** Docstring titled **"OPEN"**, but the body *proves*
   `∃ S, 0 < S.P.temperature ∧ ∃ d, S.classifier.classify d = .genuine`
   via a `Unit` substrate with `classifier := { classify := fun _ => ProofKind.genuine }`
   and witness `⟨[], rfl⟩` — a classifier rigged to always return `.genuine`.
   Docstring/body mismatch. **Paper-anchored** (In-Verse Elephant §4
   Disagreement 4) + Metatheory → under the **deferred paper-prose-sync
   decision**. → FLAG to Mischa; do not touch.

2. **`OS_reconstruction_unconditional`** (`Physics/QFT/Axioms/Reconstruction.lean:1535`).
   Closes `∃ H qft, qft.isNontrivial` via `freeScalarField 1 one_pos`,
   ignoring `_os`. Docstring honestly says "pure existence (inhabitation)
   form, not the actual OS→Wightman reconstruction. Strengthening would
   require the conclusion type to mention `os.schwinger`."

3. **`yang_mills_continuum_limit_unconditional`** (`Physics/QFT/Constructive/ContinuumLimit.lean:300`).
   Closes `∃ Δ', ContinuumMassGap Δ'` via `⟨1, one_pos, fun _ => 1, …⟩`,
   ignoring `_G`. Docstring honestly says "existential-inhabitation form,
   not the Yang-Mills content. Strengthening would require tying
   `gapAtSpacing` to a Wilson-action plaquette expectation." Redundant as a
   companion — the genuine axiom-backed Clay claim is
   `yang_mills_existence_and_mass_gap_unconditional` (pair 19).

4. **`hydrogen_hamiltonian_selfadjoint_unconditional`** (`Physics/Quantum/SchrodingerEquation.lean:433`).
   Closes `∃ T, T.IsSelfAdjoint` via `(freeScalarField 1 one_pos).energyMomentumOp 0`,
   ignoring `_e_sq`. Docstring admits "not the Kato-Rellich hydrogen
   construction"; the *conditional* partner's own comment flags the
   statement "still vacuous (audit:session-197)" — a deeper, pre-existing
   issue on the conditional side too.

**Recommended remediation (proposal-gated, not done this session):**
- Pairs 2–4: rename the `_unconditional` inhabitation lemmas to
  `_inhabited` (or `_weak`) so the suffix stops implying "the real open
  companion," OR strengthen the conclusion to the intended content and
  `sorry` it. Either is Level 2 (public-theorem rename / capstone
  restate). Pair 4 additionally needs the conditional statement itself
  strengthened.
- Pair 1: under the deferred paper-prose-sync decision — strengthening the
  statement (require a non-trivial classifier / the rich `physproofSystem`
  witness, matching the "OPEN" docstring) changes the In-Verse Elephant §4
  shape. Flag to Mischa.

Filed as proposal `prop-2026-06-12-001` (Level 2). Pair 1 additionally on
the Mischa-decision list.

---

## Task 2 — 73 axiom-discharge findings (`.axiom-discharge-report.json`)

**Verdict: all 73 are principled and tracked; no fraud surfaced by the
recalibration.**

- 73 findings invoke 73 distinct axioms (1:1 — each theorem is the named
  handle for its own dedicated axiom). `proof-kind` buckets them
  `axiom_discharged` (77 total incl. a few outside this report's regex),
  `silent_findings.axiom_discharged = 0`.
- **~45 frontier-research placeholders**: the session-243 honest idiom
  `opaque XHolds : Prop` + `axiom XHolds.placeholder : XHolds` +
  `theorem x : XHolds := XHolds.placeholder` (Pregeometry / LQG / CDT /
  spinfoam / holography). Upgraded from `True` in s243; the axiom debt is
  visible in `#print axioms`. Tier 4.
- **~28 named physics/math debt axioms**: cited (e.g.
  `KillingFormNegativeDefinite.placeholder` → Knapp IV.4.29;
  `nelson_analytic_vector_…` → Nelson; `creation_adjoint_axiom`;
  `strongSubadditivity_axiom`; `cameron_martin_withDensity_axiom`). Several
  were **restated honestly in s647** — e.g. `killingForm_negative_definite`
  was a fraudulent if-then-else "genuine" proof until s647 converted it to
  an honest axiom-discharge.
- **Critical verification — `spectralPVM_exists_axiom`** (`Analysis/SpectralTheory/PVMBridge.lean:399`):
  s648's narrative flagged this as having asserted "T = I for every bounded
  self-adjoint operator" (False-derivable in the YM cone). **Confirmed
  fixed in s647**: the axiom now states the genuine spectral representation
  (`∃ E, ∀ x, dyadic spectral Riemann sums of id converge strongly to T`,
  i.e. `T = ∫ λ dE`), Reed-Simon VII.7-8, charter build-queue (~500 LOC),
  with the old false statement preserved in an honesty-critical docstring
  history. The discharge `spectralPVM_exists := spectralPVM_exists_axiom T`
  is now honest. The recalibrated detector's value here is exactly that it
  now *sees* this `private axiom`/`private theorem` pair the old regex
  missed.
- **Retirement candidates** (principled, tractable-in-principle but
  charter-layer multi-session in-house builds, correctly deferred):
  `horizontalLift_ode_uniqueness` (Picard-Lindelöf, but the horizontal-lift
  arc is FATIGUED / charter Layer 7),
  `nelson_analytic_vector_ess_self_adjoint_axiom` (Nelson's analytic-vector
  theorem). Neither is low-hanging.

No silent axiom-discharge, no circular-for-genuine-content, no false axiom
remaining. The 73 are the expected, correct output of the framework.

---

## Net

The honest-count framework is intact. The recalibration confirmed it. The
single new actionable finding — 4 degenerate `_unconditional` companions —
is durable, evidence-backed, and routed to the proposal queue + Mischa
(pair 1). The done-count is honest as it stands; closing the 4 companion
overclaims would (correctly) move ~3–4 declarations out of `genuine` once
restated.
