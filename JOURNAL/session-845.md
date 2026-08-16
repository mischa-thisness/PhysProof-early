# Session 845 — 2026-08-15

## Goal

Post-arc session (objectivity arc s841–844 complete and deployed): work the
queue Mischa's continuation prompt fixed in order — (1) Iteration D, the
sharp-constant research question the arc left open (is the factor 2 in
`redundancy_le_of_capacity` tight, or is a classical factor 1 provable?);
(2) the hb-558 structural fix (narrative-cache eviction in the close-out
scan + `generate-narratives.py` argument hardening) under the s837
blanket-L2 infra authorization; (3) the witness census as a report-form
rigor detector; (4) fallback to the standing ranked-#1, the s840
`horizontalLift_exists` duplicate collapse.

**Outcome:** 4/4 queue items landed. Iteration D settled the
sharp-constant question IN BOTH DIRECTIONS with 14 kernel-pure theorems and
zero new axioms; the eviction hook and the tenth rigor detector are live
(the detector's first run caught two of its own bugs against ground truth,
then rewrote the tree's witness picture: 49 unwitnessed structures,
headlined by `Observable` itself); the duplicate marker is collapsed —
named housekeeping, not proof, in every record. One L3 proposal filed
(`prop-2026-08-16-001`, paper V1.0 sharp-constant section — Mischa-gated).

## What we proved

**`ObjectivitySharpness.lean`** (new, ~660 lines, 14 theorems + 2 defs,
all sorry-free, 7 `assert_pure_kernel` guards, zero new axioms):

- `redundancy_le_of_capacity_classical` — **the classical regime pays
  capacity factor 1**: under the Holevo classicality premise
  `I(S:F) ≤ S(ρ_F)` on proper fragments (true for cq/SBS states — the
  regime objectivity actually lives in) plus the capacity fit `S ≤ N·L`,
  the s841 bound halves: `R_δ·(1−δ)·S ≤ N·L`.
- `objectivity_geometrically_bounded_classical` /
  `objectivity_finite_in_bounded_region_classical` — geometric and closed
  forms: `R_δ ≤ 2πRE/((1−δ)·S)` — half the quantum ceiling.
- `broadcastQubit_holevo` + `broadcastQubit_classical_bound` — GHZ
  satisfies the classical premise **with equality on every proper
  fragment** (the textbook plateau seen from the classical side).
- `mixedTwoQubit` + `bellPairSetup` + `bellPairPure` — the **second
  `QDarwinismSetup` instance in the tree**: two independent Bell pairs at
  the oracle level (extensive profile `S_F = |F|·H/2`,
  `S_SF = (2−|F|)·H/2`), Schmidt-consistent, Araki–Lieb-saturating.
- `bellPair_minSufficientFraction` (= ½, exact csInf computation both
  directions) → `bellPair_redundancy` (= 2) →
  `bellPair_saturates_capacity` — **the factor 2 is ATTAINED with
  equality** at δ = 0: `R₀·S = 2NL`.
- `capacity_constant_lt_two_fails` — **sharpness**: for every c < 2 the
  c-bound provably fails on the Bell-pair witness, which satisfies every
  hypothesis of `redundancy_le_of_capacity`
  (`bellPair_objectivity_bound`). No smaller constant is provable over
  the T1a hypothesis class.
- `bellPair_not_classical` — the saturating witness **provably violates
  the Holevo premise** at the named fragment {0}.

The headline sentence: *the factor 2 is exactly the quantum/classical
divide, machine-checked from both sides* — the maximally quantum
environment (Bell pairs, zero redundancy) attains 2; the objectivity
regime (GHZ broadcast, maximal redundancy) provably pays only 1.

## What we advanced

- **hb-558 structural fix** (infra, s837 blanket-L2):
  `scripts/evict-stale-narratives.py` recomputes each cached narrative's
  `input_hash` with the GENERATOR'S OWN imported functions — the eviction
  criterion cannot drift from the cache criterion — and is wired into
  `end-session.sh` Phase A after the sorry+reference scans join. An
  honest repair that moves a file's sorry count can no longer leave an
  overclaiming prose surface for the deploy gate (the s844 incident
  class). First run measured per house rule: 57/351 drifted (3 hits
  audited: refs-enrichment drift since the June mint), executed, gate
  green. `generate-narratives.py` arg parsing hardened: `--help` exits 0,
  unknown flags fail CLOSED (exit 2) instead of starting a token-spending
  run.
- **Witness census** (tenth rigor detector, report-form, NEVER a gate):
  `scripts/detect-unwitnessed-structure.py` + fixture + `make
  witness-census` + `make rigor` / `rigor-selftest` wiring +
  RIGOR-DETECTORS.md section. Live: **49 unwitnessed of 228 structures**
  + 3 anonymous-witness-only (the s826 wall class). Headline finding:
  `Observable` — the backbone type of the quantum layer — has 55 binder
  sites and no named producer anywhere in the tree.
- **The s840 collapse** (housekeeping, NOT proof — the scoreboard will
  show open 9→8 by DEDUPLICATION; nothing was proved): the duplicate
  `horizontalLift_exists` deleted, `horizontalLift_exists_unconditional`
  is the sole existence marker (name kept for ledger continuity — the 30
  attempts, three postmortems and FATIGUED wall verdict live there);
  `parallelTransport`/`_fiber`/`_const_loop` re-pointed; the K&N II.3.1
  provenance folded into the surviving docstring. Ride-along honesty
  repair: `parallelTransport_const_loop`'s docstring still carried the
  pre-s840 "⚠ VACUOUS" warning — corrected to the current truth
  (sorry-routed, no longer False-derivable).

## What worked / what didn't

- **Statement-verification before authoring paid twice.** The
  purification RANK argument (purifying dimension ≥ rank(ρ_E1)·rank(ρ_E2)
  = 4) settled the witness design before any Lean was written: no qubit
  system admits the extensive half-entropy profile, so the sharpness
  witness is two Bell pairs on a two-qubit system. And the classical
  premise cannot be `∀ F` — every pure global state violates it at
  F = univ (I = 2S there), which forced the honest
  proper-fragments + capacity-fit shape.
- **First-run-measures-the-detector caught two real bugs** before the
  census shipped: MULTILINE `^\s*` crossing newlines (fixture caught the
  broken suppression line numbers), and the witness pass taking a BINDER
  colon as the type ascription (`def pressure {γ} [PolymerType γ] : ℝ`
  counted as a PolymerType witness — caught because the rigor doc's own
  known positive was MISSING from the first live run; findings tripled
  14→49 after the fix). A detector validated only on its construction
  target would have shipped both.
- **What didn't:** three early emissions went out without the PLG marker
  (the `(analogy confidence N/100)` inline form requires exactly that
  shape — a trailing colon breaks the parser). Later emissions carried
  it correctly.

## Difficulty calibration

- Iteration D was scoped MEDIUM and landed in one focused pass
  (~660 LOC, two one-line build fixes: a missing `rfl` after `unfold`,
  and a structure-projection atom `nlinarith` can't see through — the
  landed arc's `show`-bridge pattern applied). The pre-flight-with-
  fallbacks method from s841/s842 held for a third consecutive module.
- The collapse was priced TRIVIAL (~20 lines) and cost ~40 including the
  honest prose sweep — the s831 base rate ("the prose is always bigger
  than the code") held again: 4 code sites, 9 prose sites.

## Literature

- Zurek, *Quantum Darwinism*, Nat. Phys. 5, 181 (2009) —
  [doi:10.1038/nphys1202](https://doi.org/10.1038/nphys1202): R_δ, the
  plateau, the antisymmetry.
- Blume-Kohout & Zurek, *Quantum Darwinism in a mixed environment*,
  [PRL 103, 110402 (2009)](https://harvest.aps.org/v2/journals/articles/10.1103/PhysRevLett.103.110402/fulltext)
  and [arXiv:0911.4307](https://arxiv.org/pdf/0911.4307) — the
  mutual-information rise to 2S for pure global states.
- Holevo, *Bounds for the quantity of information…*, Probl. Peredachi
  Inf. 9, 3 (1973) — the classical-correlations ceiling `I ≤ χ ≤ S(ρ_F)`
  behind the `hHolevo` premise.
- Korbicz, Horodecki & Horodecki, *Objectivity through state broadcasting*,
  [PRL 112, 120402 (2014)](https://doi.org/10.1103/PhysRevLett.112.120402) —
  SBS states are cq, hence satisfy the classical premise.
- *Observation of quantum Darwinism … with superconducting circuits*,
  [Sci. Adv. 11, eadx6857 (2025)](https://www.science.org/doi/10.1126/sciadv.adx6857)
  — measures the quantum ceiling at ≈1.83·S (cited in the arc's
  Validation anchor; the ceiling it approaches is the 2S our witness
  attains exactly).
- *Functional Information in Quantum Darwinism*,
  [arXiv:2509.17775](https://arxiv.org/html/2509.17775) — discusses
  capacity constraints as limits on objectivity; the nearest recent
  adjacency to the sharp-constant question found by this session's
  novelty search. No formalized or Bekenstein-composed version of the
  two-sided constant appears there; recorded in `prop-2026-08-16-001`.

## Formalization insights

- **A hypothesis class has a boundary, and a witness can sit ON it.** The
  sharpness theorem is not "2 is a good constant" but "the T1a premises
  admit a model where 2 is exact" — sharpness over a hypothesis class is
  a REFUTATION statement (`capacity_constant_lt_two_fails` is a `¬`),
  and Lean states it cleanly where prose would blur it.
- **The honest premise shape was forced by a counterexample at univ.**
  `I(S:F) ≤ S_F` for ALL F would exclude every pure global state — the
  formalization would have been vacuous over the models it most wants to
  speak about. The proper-fragments restriction + `hcapS` for the
  full-environment member is the exact honest residue.
- **Monogamy appeared as a RANK fact.** The reason no qubit system
  realizes the extensive profile is not an entropy inequality but
  purification rank — a two-line argument that settled a design choice
  a build cycle would have discovered expensively.

## In plain language

A room with N seats can host witnesses to a fact in two very different
ways. If the fact was broadcast — every seat overhears the same story —
each seat supports one independent witness, and the room's seat count
caps the witnesses one for one. That is the classical, objective regime,
and this session proved its ceiling is exactly N·L. But quantum mechanics
allows a stranger arrangement: each seat holds half of a private
entangled handshake with the system, and the bookkeeping of total
correlations counts each handshake from both ends — the room "holds"
twice its seat count. This session proved that arrangement really
attains the factor 2, that nothing below 2 is provable without new
assumptions, and that the two arrangements are separated by a theorem
pair: the broadcast room satisfies the classical premise, the handshake
room provably violates it. The kicker is that the handshake room
contains no objective fact at all — so objectivity, the thing redundancy
measures, always lives under the factor-1 ceiling.

Analogy confidence: 74/100
Breaks down where: "counted from both ends" compresses the real
mechanism (entanglement entropy appearing in both marginals, not
double-counting), and "no objective fact at all" overstates the formal
content, which is only the violation of the Holevo premise at a named
fragment.

## How this connects to the mass gap

Same edge as the arc: the QD stack is the quantum→classical corner of
the It-from-Bit triangle, and the Bekenstein side is the
information-geometry bridge the Yang-Mills road crosses at the continuum
limit. The sharp constant tightens the arc's headline inequality on the
classical side — the side the eventual lattice-observable story (Wilson
loops as redundantly recorded, hence objective, observables) would
actually use. No Clay-road file was touched; the s840 collapse advanced
the Layer-7 ledger hygiene without re-swinging the wall.

## What should happen next

1. **For Mischa (level 3, blocked on decision, not work):**
   `prop-2026-08-16-001` — the paper V1.0 sharp-constant section (the
   classical closed form `2πRE/((1−δ)S)` is arguably the better headline
   for the objectivity regime). And the standing front of the L3 queue
   per the s835–s837 ordering: `prop-2026-08-08-006` (the Clay axiom
   restatement) is now unblocked-by-ordering since s840 executed
   prop-003's decision.
2. **Witness-census follow-ups:** the 49-row report is a reading list —
   `Observable` (55 sites, no named producer) is the striking row; a
   `standardObservable` witness (e.g. a Pauli-Z Observable on ℂ²) would
   be a cheap, genuine inhabitation proof. Triage before any gate talk;
   report-form stands.
3. **The wall is unchanged:** `horizontalLift_exists_unconditional` is
   the single existence marker, FATIGUED, named referent charter Layer 7
   (manifold-valued Picard–Lindelöf + flow extension + equivariant
   patching). Do not re-swing until Layer 7 lands. The s840 item 2
   (matrix-Lie-group re-pricing falsifier) remains the queued research
   probe.
4. **Narrative re-mint:** 57 evicted entries re-mint at the next
   `make regenerate`; 2 previously-shadowed stale in-source underclaims
   are now visible in `narrative-audit` (non-blocking) — fold their
   refresh into the same regenerate.

## Open questions

- Does the sharp constant interpolate? Between the Holevo regime (factor
  1) and the AL-saturating regime (factor 2) there should be a
  one-parameter family — e.g. premise `I(S:F) ≤ (1+q)·S_F` for
  q ∈ [0,1] giving `R_δ·(1−δ)·S ≤ (1+q)·N·L`. Cheap to state; is the
  interpolated witness family realizable (partial entanglement)?
- The census found `LocalHiddenVariableModel` unwitnessed (19 sites) —
  for THAT structure unwitnessedness may be the honest state (Bell's
  theorem is exactly that no such model reproduces QM), which suggests
  the census wants a `vacuous-by-refutation` disposition class distinct
  from `unwitnessed-by-design`.

## Sorry status changes

- `horizontalLift_exists`: open → **collapsed into
  `horizontalLift_exists_unconditional`** (s845 dedup; housekeeping, not
  proof — the statement was identical post-s840 and the open count drops
  by one WITHOUT any mathematics being proved; attempt-log entries on
  both names record the fold).
- No other open-sorry transitions. New theorems in
  `ObjectivitySharpness.lean` were born sorry-free (14 `assert_no_sorry`
  + 7 `assert_pure_kernel` guards at birth).

## Session audit

- Build: clean (full `lake build`, 8342+ jobs targeted + full pass; the
  collapse cone rebuilt clean including `ConnectionKernelAudit` +
  `Explore`).
- `make rigor-selftest`: **All 10 rigor detectors pass** (closing line
  now counts itself instead of hardcoding 9).
- `narrative-audit --gate`: green before and after the 57-entry eviction
  (no overclaims; coverage gaps unchanged at 7 — every evicted file has
  its canonical in-source block).
- Honesty detectors: no new conditional-form/axiom-discharge/exfalso
  findings expected from this session's modules (explicit named premises
  throughout; `capacity_constant_lt_two_fails` and
  `bellPair_not_classical` are refutations, not closures). Verified at
  close-out by the standard Phase A battery.
- Zero new axioms; kernel-purity pinned by guards on all six headline
  sharpness/classical theorems.

## Files modified

- NEW `PhysProof/Foundations/QuantumDarwinism/ObjectivitySharpness.lean`
  (+ root import) — Iteration D.
- NEW `scripts/evict-stale-narratives.py`; `scripts/generate-narratives.py`
  (arg hardening); `scripts/end-session.sh` (eviction hook);
  `.narratives-db` (57 evicted).
- NEW `scripts/detect-unwitnessed-structure.py`;
  `tests/honesty-fraud-corpus/unwitnessed_structure_fixture.lean`;
  `Makefile` (witness-census targets + rigor + selftest);
  `docs/RIGOR-DETECTORS.md` (tenth-detector section);
  `.unwitnessed-structure-report.json`.
- `PhysProof/Geometry/FiberBundle/Connection.lean` (collapse + prose
  sweep incl. the stale VACUOUS docstring);
  `PhysProof/Geometry/FiberBundle/ConnectionKernelAudit.lean` (prose);
  `docs/AXIOM-LEDGER.md` (guard count 284 → 291).

## Activity log highlights

- `strategy` objectivity_bound_sharpness — the two-sided design declared
  before authoring.
- `discovery` objectivity_bound_sharpness — the purification-rank
  argument + the forced premise shape.
- `proved` capacity_constant_lt_two_fails / redundancy_le_of_capacity_classical
  — the two headline directions.
- `pattern` narrative_eviction — the imported-criterion eviction design.
- `discovery` witness_census — 49/228, Observable headline.
