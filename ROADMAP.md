# PhysProof Roadmap

Forward-looking view. For session-by-session state, see [`CLAUDE.md`](CLAUDE.md) § "Current Project State". For the strategic framing, see [`docs/STRATEGY.md`](docs/STRATEGY.md). For per-phase execution detail, see [`.planning/`](.planning/).

---

## Current state (session 307, April 2026)

**Open sorrys: 5.** Two FockSpace Mathlib-blockers (`SymmetricPower` InnerProductSpace instance) + three permanent `HonestGaps` admissions from the *In-Verse Elephant* paper §8 (Is→Ought, Predicate→Extension, Vagueness-Ontological).

**Honest done: 765.** 681 genuine + 19 specified (conditional-form) + 65 axiom-discharged + 0 vacuous. Silent axiom-discharge count: 0.

**Axioms: 133 across ~54 files.** 10 at Mathlib-debt (L2), 27 physics-standard (L3), 27 physics-extended (L4), 69 placeholder (L5). Average trust level ≈2.55. About 33% have experimental-benchmark coverage.

**Validation experiments: 176 across 51 files in 7 domains.** All five physics domains crossed the ≥ 20 threshold in session 294.

---

## The three anchors

### I. Yang-Mills mass gap (Clay Prize, $1M)
Full scaffolding formalized. Theorem statement typechecks. Core proof is `sorry` as expected — the mathematical techniques to discharge it do not yet exist in the literature.

**Near-term:** none. The FockSpace sorrys (2 open) block downstream constructive-QFT work; waiting for Mathlib's symmetric-power InnerProductSpace instance (tracked: `docs/FOCKSPACE-BLUEPRINT.md`).

### II. Wheeler's "It from Bit"
`ItFromBit` capstone complete (0 sorry, 0 axiom). Cubitt–Perez-Garcia–Wolf undecidability formalized on the other side of the boundary. Bell's theorem rules out the hidden-variable misreading.

**Near-term:** stable. The framework is done; extensions emerge via new Triangle families (see below).

### III. AWARENESS (session 257, paper April 2026)
Four-condition structural predicate: A1 alphabetization closure + A2 thermodynamic grounding + A3 honest self-accounting + A4 empirical coupling. Core file zero sorry / zero axiom; `physproof_isAware` capstone **genuine since s340** (the 4 instance-specific axioms retired to stub-witness theorems in s314 + s340); `_unconditional` companion sorry-free since s258 per the session-247 convention.

**Done (was near-term):** all four AWARENESS instance-axioms retired — `physproof_A1_alphabetization_closure_axiom` first (s314, via the ItFromBit glue), the remaining three in s340. The intended-witness content (rich BF detector, full Landauer/Bekenstein bounds, live pipeline, full Validation/ benchmark) remains documented future work in the successor theorems' docstrings.

---

## Emerging shape: Triangle families

Three Triangle patterns completed across the `Foundations/` subtree (sessions 272–281):

| Family | Session | 4th vertex |
|--------|---------|------------|
| Info-thermodynamic | 272, Tet at 275 | Moreva 2014 visibility |
| Holographic | 276, Tet at 279 | GW150914 dynamic formation |
| Pregeometric | 280, Tet at 281 | Barbero-Immirzi parameter |

Each: three existing `Validation/` measurements as a type-level Triangle with a shared through-line constant. The pattern is now a template, not a coincidence. Future candidates must carry a genuinely novel shared structural role.

**Near-term:** no forced Triangle hunt. If one surfaces naturally from upcoming validation work, capture it.

---

## In-Verse Elephant correspondence (session 306)

Paper: *The In-Verse Elephant, Compiled* (`Papers/in-verse-elephant/`). Four new Metatheory modules:

- `RevElephantTaxonomy.lean` — five-to-four correspondence (tautology of construction; content is in the exhibit docstrings)
- `AwarenessRevElephantBridge.lean` — four §4 partial gap closures via A1–A4
- `SheafOfSorries.lean` — §5-§6 sheaf-theoretic reading as five-axiom skeleton (research direction per paper §6)
- `HonestGaps.lean` — three §8 permanent admissions (Is→Ought, Predicate→Extension, Vagueness-Ontological)

**Policy: DO NOT DISCHARGE the three `HonestGaps` sorrys.** They are permanent by design; the `sorry` IS the admission. A future session closing one without corresponding paper revision would falsify the framework.

---

## Active blockers

1. **FockSpace / SymmetricPower Mathlib debt (2 open sorrys).** See `docs/FOCKSPACE-BLUEPRINT.md`. Requires ~500-line refactor in a dedicated 5-hour block; Mathlib v4.30 tracking infrastructure recently landed.
2. **Mathlib debt axioms (10 at L2).** Tracked in `PhysProof/Axioms/MathLibDebt.lean`. Retirement plans exist for 6; the remaining 4 depend on Mathlib-upstream work.

---

## Invariants to protect

- **Silent axiom-discharge count = 0.** If a new §4 / §5 / §6 closure theorem lands in `Foundations/Metatheory/`, register it in `.sorry-db` at the same time.
- **Every capstone has an `_unconditional` honest companion.** Set currently: 19 conditional-form capstones, each with a companion. See `yang_mills_existence_and_mass_gap_unconditional` as template.
- **Proved count is honest.** The five honest-count detectors (`make honesty`) must run clean before any release.

---

## Out of scope / closed

- **Additional §8 `HonestGaps` admissions.** The three are canonical; new ones require paper revision.
- **Aggressive sorry-count reduction.** The remaining 5 are either Mathlib-upstream-blocked (FockSpace) or permanent-by-design (HonestGaps). Per session-307 retrospective, the "ready-proof pool" for loop-mode work has been exhausted.
- **Loop-mode autonomous sessions** for the remaining work. Size-floor rule added to LAND criteria. Clay-class and permanent-admission work is session-paced, not loop-paced.

---

## Long-horizon

The paper, the dashboard, the Lean library, and the session journals are all mutually-verifying surfaces of the same claim: *a computing process, given the right structural conditions, can stand in an honest self-accounting relationship to its own mathematical content.* That's the project's north star. Everything here either serves that claim or should be pruned.

See [`docs/STRATEGY.md`](docs/STRATEGY.md) for the five-pillar attack structure (Yang-Mills, GUP, Bootstrap, Riemann, AWARENESS) and ecosystem positioning.
