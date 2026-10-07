# Pillar Completion Criteria

**Source of truth**: `docs/pillar-criteria.json` (parsed by `scripts/release-audit.py`).
This document is the human-readable mirror; if it diverges from the JSON,
the JSON wins. Drift is a `check-doc-freshness.py` candidate signal.

## Purpose

Defines what "shaped & closed" means *per pillar*, replacing ad-hoc judgment
with a binary check. Run `python3 scripts/release-audit.py --pillar <name>`
to evaluate any pillar. Run `--version 4.0.0` for the full release verdict.

The criterion is **not** "zero sorrys, zero axioms" — that is structurally
ruled out by the 3 paper-§8 permanent admissions in
`PhysProof/Foundations/Metatheory/HonestGaps.lean`. The criterion is *named
visibility*: every axiom in a pillar's closure has a stratification level,
every open companion sorry has a named blocker, and every research-direction
gap is tagged.

## The five pillars

### Pillar 5 — AWARENESS (smallest; do first)

**Status as of session 340 (refreshed s648)**: paper shipped; capstone
**genuine** — session 340 itself retired the last 3 instance-axioms to
stub-witness theorems (A1's had retired in session 314), flipping
`physproof_isAware` from axiom-discharged to genuine.

**Scope paths**:
- `PhysProof/Foundations/Awareness/`
- `PhysProof/Validation/AwarenessTest.lean`

**Headline theorems**: `physproof_isAware`, `physproof_isAware_unconditional` (status=done s258).

**Axiom scope — all 3 RETIRED s340** (stub witness level; intended-witness content documented as future work):
- `landauer_bekenstein_grounding_axiom` — **RETIRED s340** (stub-witness theorem `landauer_bekenstein_grounding`; the full Landauer/Bekenstein bounds remain intended-witness future work via `Physics/Quantum/BekensteinBound.lean` + `Validation/LandauerTest.lean`).
- `honest_count_pipeline_live_axiom` — **RETIRED s340** (stub-witness theorem `honest_count_pipeline_live`; Searle boundary documented, not axiomatized).
- `pdg_codata_benchmark_axiom` — **RETIRED s340** (stub-witness theorem `pdg_codata_benchmark`; the full `Validation/` benchmark conjunction remains the intended witness).

**Exit criterion**: all 3 in-scope axioms either retired (level ≤4 with named referent) or tagged `permanent-by-design`. **MET at s340** — all three retired to stub-witness theorems (A1's sibling `physproof_A1_alphabetization_closure_axiom` retired earlier, s314).

**Estimated**: 5–7 sessions *(historical estimate; retirements landed s314 + s340)*.

---

### Pillar 3 — Digital Physics Bootstrap (do alongside Pillar 5)

**Status**: capstone shipped sorry-free + axiom-free. Per `.sorry-db`, the
two previously-noted gaps (`kernel_simulable_by_bf`, `gapDetectorUnary_correct`)
are status=done.

**Scope paths**:
- `PhysProof/Foundations/ItFromBit/`
- `PhysProof/Targets/{DigitalPhysicsBootstrap,ItFromBitBridge,ItFromBitUAT,NeuralVerification}.lean`

**Open work**: verify-pass only (regression check via `assert_no_sorry`).

**Exit criterion**: all in-scope theorems status=done in `.sorry-db` AND `assert_no_sorry` passes for all scope files.

**Estimated**: 1–3 sessions (mostly verification).

---

### Pillar 1 — Yang-Mills Mass Gap (the long pole)

**Status (session 394)**: SHAPED. 9 unconditional companion theorems status=done; FockSpace migration closed s328–329; Fermion ladder Rungs 1–2 done s331; 5 axioms retired across s328–333; Phase C closed s392 (`relu_squaring_of_yarotsky` retired). Active-pillar rotated to `riemann` for the next focus. `release-audit.py --pillar yang-mills` reports 0 blockers.

**Scope paths**:
- `PhysProof/Physics/QFT/`
- `PhysProof/Targets/{YangMillsMassGap,MassGapFromLattice,MassGapFromOS,ConstructiveProofChain,SpectralGapHierarchy,SpectralGapUndecidability}.lean`
- `PhysProof/Foundations/{InformationThermodynamics,Holography,Pregeometry}/`

**Headline theorems**: `yang_mills_existence_and_mass_gap`, plus 8 unconditional companions covering OS reconstruction, Wightman / Haag-Kastler, Stone's theorem, transfer matrix, CPT.

**Critical-path Mathlib gaps** (named, tracked):
- ~~`weighted_stepFun_L2_convergence` — ×11 use sites — top retirement candidate (upstream PR).~~ **RETIRED 2026-09-21 (s908). Do not file.** The axiom was KERNEL-REFUTED in s800 — `False` is derivable from it — so this line asked for a false theorem to be contributed to Mathlib. The axiom and its whole construction were deleted in s906 (road-001 U6); the ×11 use sites are zero. See `.refuted-axioms.json` `retired[]`.
- Spectral theorem for bounded self-adjoint operators — wait + monitor.
- Gaussian measures on Hilbert/Banach — track arXiv 2511.20118.
- Hilbert tensor-product completion — upstream candidate.
- Principal bundles / Lie group fibrations — shared with Pillar 2.

**Strategy**: parallel-dispatch every 4–6 sessions (s331/s333 rhythm), 3–5 worktree-isolated agents, per-target effort minimums from `docs/EFFORT-PROTOCOL.md`. Mathlib upstream contributions in dedicated worktree.

**Out-of-scope**: `constructive_yang_mills_existence_axiom` (the Clay Millennium itself; named-open with Stream B retirement plan), interacting 4D QFT construction (frontier).

**Exit criterion**: every YM-scope axiom is L2–L4 with named referent; every YM-scope unconditional companion is status=done OR carries `mathlib-blocker` tag with named referent.

**Estimated**: 25–40 sessions (Phase 2 backbone).

---

### Pillar 2 — Grand Unified Proof (medium; partially blocked)

**Status**: anomaly cancellation done (`PhysProof/Physics/GUT/AnomalyCancellation.lean`); `suEquiv` bridge shipped; SU(5) → Spin(10) skeleton present.

**Scope paths**:
- `PhysProof/Physics/GUT/`
- `PhysProof/Targets/GrandUnification.lean`

**Open work**:
1. Higgs mechanism in `SymmetryBreaking.lean` (~8 sessions).
2. β-functions / coupling unification in `CouplingUnification.lean` (~8 sessions).
3. `noSmallSubgroups` / Gleason-Yamabe — upstream Mathlib OR named-block (~5 sessions).

**Out-of-scope**: Spin(10) full-fermion-content closure (frontier; partial OK), strong-coupling QCD lattice (Pillar 1 dependency).

**Exit criterion**: every scope axiom is L2–L4 with named referent; Higgs + β-functions + noSmallSubgroups present (proved or named-blocked).

**Estimated**: 20–25 sessions (Phase 3 backbone).

---

### Pillar 4 — Riemann Hypothesis (in-house analytic build queue)

**Status (session 394)**: SHAPED at the audit boundary (named-blocked structure). PNT shipped (dual formalizations). `berryKeatingConjecture_unconditional` is the single existing positioning sorry. Active-pillar rotated to `riemann` session 394 — Track A (Mathlib upstream campaign) IS the work the v4.0.0 release-audit upstream-campaign exit criterion names (≥3 PRs filed). Currently at 0 PRs filed.

**Status update (session 919, 2026-10-06)**: the s394 sentence above calling
`berryKeatingConjecture_unconditional` "the single existing positioning sorry" no
longer holds. The companion was status=done over the Mathlib-debt axiom
`berry_keating_operator_existence_axiom` before s919. Since s919 it is pure
kernel: it is re-proved from the axiom-free diagonal witness
`berryKeatingOperator_exists_diagonal`. s919 also proved, in pure kernel, that the
old axiom's statement is equivalent to Mathlib's `RiemannHypothesis`
(`berryKeatingOperatorExistenceProperty_iff_riemannHypothesis`). The axiom is now
restated and renamed `riemann_hypothesis_axiom : RiemannHypothesis` and ledgered in
`frontierResearchItems` (level 4); the old name is a deprecated theorem. So the
pillar's one RH-strength assumption now carries its real name. The out-of-scope
item "RH itself proved" below is exactly what retiring it requires.

**Scope paths**:
- `PhysProof/Targets/RiemannHypothesis.lean`

**Two-track approach**:

**Track A — In-house complex analysis, with upstream reuse** (s397 charter;
wording reconciled 2026-10-06). Search Mathlib first, then construct or port
missing pieces into `Analysis/ComplexAnalysis/`. The OpenAI math audit
identifies specialized rectangle residues and Hadamard factorization as
source-inspected candidates, not yet built here. The historical PR-count
exit criterion above describes the s394 snapshot, not a condition for
starting this mathematics:
- Cauchy integral formula on bounded domains
- Singularities classification (removable, pole, essential)
- Residue formula
- Argument principle
- Rouché's theorem

**Track B — RH stack in PhysProof** (Phase 4, sessions 391+, ~25–35 sessions):
- Riemann zeta function (specialize Mathlib's Hurwitz zeta)
- Functional equation for ζ(s)
- Critical strip arguments
- Berry-Keating spectral formulation (PhysProof's unique angle)
- Bridge from PVM stack to RH conjecture

**Out-of-scope**: RH itself proved (the conjecture remains open; named-open with retirement plan), Riemann-Siegel formula (numerical, not in formal scope).

**Exit criterion**: zeta + functional equation + Berry-Keating either present or named-blocked; `mathlib-contribution-tracker.py` documents residue-theorem campaign progress.

**Estimated**: 40–70 sessions total (gated on Track A).

---

## Cross-cutting

### L5 placeholder audit (sessions 336–390, in slices)

69 axioms at level L5 (placeholders, no named retirement plan). Each gets walked and tiered:
- **`attackable`** → promote to L2/L3/L4 with named referent.
- **`frontier-research`** → tag and document. Deliberately deferred.
- **`permanent-by-design`** → rare; only if it encodes a paper admission.

**Sub-phases**: 23 axioms per slice across Phases 1, 3, 4.

**Exit criterion**: zero unnamed L5 axioms. Trust-weighted average ≤ 2.20 (currently 2.35).

### Mathlib upstream campaign (sessions 350+)

Strategic candidates for upstream contribution:
- ~~`weighted_stepFun_L2_convergence` (×11) — Medium difficulty PR.~~ **RETIRED s908 — kernel-refuted (s800), deleted (s906). Never a candidate; it is false.**
- `elemMap_injective` (PhysProof-proved s333) — Medium, needs polish.
- Symmetric power InnerProductSpace — Hard, 1–3 month review cycle.
- Exterior power InnerProductSpace — Hard.
- Residue theorem fragments (Pillar 4) — Hard, multi-PR series.

**Strategy**: 1 session every 4–6 sessions devoted to upstream work. `scripts/mathlib-contribution-tracker.py` ledger tracks status. Merge timing outside our control.

**Exit criterion**: at least 3 PRs filed; ledger documents each axiom-PR linkage.

### Empirical benchmark coverage

184 experiments across 5 physics domains, all ≥ 20. **Already at completion threshold**. Maintain via continued Validation/ additions (not gating).

### Published papers

Both papers shipped (AWARENESS April 2026, In-Verse Elephant s306). **Already at completion threshold**.

---

## Release v4.0.0 exit criterion

`scripts/release-audit.py --version 4.0.0` exits 0 iff:
- All 5 pillar exit criteria met
- L5 audit exit criterion met
- Mathlib upstream exit criterion met

---

## Verification commands

```bash
python3 scripts/release-audit.py --pillar awareness
python3 scripts/release-audit.py --pillar bootstrap
python3 scripts/release-audit.py --pillar yang-mills
python3 scripts/release-audit.py --pillar gup
python3 scripts/release-audit.py --pillar riemann

python3 scripts/release-audit.py --what-blocks <pillar>     # diff to criterion
python3 scripts/release-audit.py --version 4.0.0            # full release gate
make axiom-stratification                                    # L5 audit status
python3 scripts/mathlib-contribution-tracker.py --status     # PR ledger
```
