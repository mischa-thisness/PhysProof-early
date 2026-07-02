# Session 247 — 2026-04-20

## Goal

Honest-count audit: fix phantom-session loop bug, build 3 new cheat
detectors, rebrand proved/specified/axiom-discharged counts, and plant
unconditional `sorry` companions alongside the top 5 conditional-form
capstones. Triggered by deep audit finding that "686 done, 2 stuck,
vacuous 0/0/0/0" concealed 20 conditional-form repackagings + 71
axiom-discharges + 1 exfalso-on-false-hypothesis.

## Outcome

Major structural honesty pass. Loop scripts now refuse to commit
phantom stubs; briefing surfaces four cheat buckets with counts;
Clay Millennium YM + OS reconstruction + CPT + Berry-Keating
all gained honest `_unconditional` `sorry` companions. Genuine
"proved" count drops from the advertised 686 to an honest **653**,
with 20 specified + 12 axiom-discharged + 1 vacuous transparently
subtracted. 60 additional axiom-discharged theorems are silent —
not in `.sorry-db` at all, flagged by the new scanner.

## What we proved

**None** — this was a scaffolding + transparency session, not a
proof session. What shipped:

1. **Phantom-session guard** (`start-session.sh:36`, `end-session.sh:642`).
   Before incrementing SESSION_NUM, check whether the previous journal
   is a fresh auto-stub (age < 600s) with no new proof events since
   its write. If so, reuse the session number instead of advancing.
   Parallel guard in `end-session.sh`: refuse to commit+push if the
   journal is an auto-stub and NEW_PROOFS == 0 (override with
   `ALLOW_PHANTOM_COMMIT=1`). Sessions 237 and 245 were both this
   bug; both would be prevented by the new guard.

2. **Stop-reason logging** (`session-loop.sh:75`). Every non-trivial
   exit path now calls `log_stop_reason <kind> <detail>`. Writes to
   `.session-loop-stops.log` and emits a `pipeline_step` event. Answers
   "why did the loop stop when it shouldn't?" without wading through
   logs. Also aligned `.session-loop-protocol.md` text (was "70% or
   <20min"; code is 85% only, no time cutoff).

3. **Three new cheat detectors:**
   - `scripts/detect-unused-hypothesis.py` → `.unused-hypothesis-report.json`.
     Flags theorems whose declared hypotheses don't appear in the
     proof body *nor* the conclusion *nor* any other binder's type.
     Current: **75 findings, 7 with 3+ cosmetic hypotheses**.
   - `scripts/detect-axiom-discharge.py` → `.axiom-discharge-report.json`.
     Flags theorems whose body is `some_axiom args` (direct term-mode
     invocation of a project axiom, or `by exact`/`apply`). Current:
     **71 findings** across 154 axioms. Of these, 12 are tracked in
     sorry-db as "done"; **60 are silent**.
   - `scripts/detect-exfalso-vacuous.py` → `.exfalso-vacuous-report.json`.
     Flags theorems whose proof opens with `exfalso`/`absurd` and
     self-indicts via comments mentioning "structural mismatch",
     "contradiction from hypothesis", etc. Current: **1 high-severity
     finding — `bit_implies_it`** (Wheeler's reverse bridge, known).

4. **Honest proof-kind classifier** (`scripts/classify-proof-kind.py`).
   Joins `.conditional-form-report.json` + `.axiom-discharge-report.json`
   + `.exfalso-vacuous-report.json` + existing `vacuous` tag and
   writes a `proof_kind` field into `.sorry-db` per entry. Writes
   `.proof-kind-summary.json` with totals. Has `--markdown` mode
   that emits a briefing-ready table.

5. **Briefing integration.** New steps 5k-5n in `start-session.sh`
   wait+assemble the four new reports in parallel. New "Honest
   proof-kind breakdown" section in `.session-briefing.md`.

6. **Honest `_unconditional` capstone companions** — 5 new
   open `sorry`s for the theorems the dashboard has been claiming
   as "done":
   - `yang_mills_existence_and_mass_gap_unconditional`
     (YangMillsMassGap.lean:316). No `hgap` hypothesis on input.
     Tagged `millennium-prize, capstone, honest-unconditional`.
   - `yang_mills_3d_mass_gap_unconditional` (YangMillsMassGap.lean:437).
     3D case, MRS 1993 formalization pending.
   - `os_reconstruction_with_mass_gap_unconditional`
     (MassGapFromOS.lean:563). Only OS data + Euclidean gap on
     input; must actually construct the Hilbert space.
   - `cpt_theorem_unconditional` (CPTTheorem.lean:360). No CPTOperator
     on input; must invoke Bargmann-Hall-Wightman + Jost.
   - `berryKeatingConjecture_unconditional` (RiemannHypothesis.lean:236).
     No BerryKeatingOperator on input; actual operator construction
     required.

## What we advanced but didn't complete

**The other 15 conditional-form theorems** did not get `_unconditional`
companions this session. They should get them in follow-on work —
the mechanical pattern is established. The full list is in
`.conditional-form-report.json`.

**60 "silent" axiom-discharged theorems** are now detected but not
yet rebranded in whatever headline surface they appear in. Next
step: extend whatever count aggregates the dashboard reads from (or
its source Lean scan) to deduct axiom-discharges from the "proved"
line.

**Loop test**: phantom guard is deployed but not yet exercised by a
natural phantom cycle. Will validate organically on the next long-
running autonomous run.

## Formalization insights

1. **"Open sorry" is a feature, not a defect, when it labels a claim
   honestly.** The project's advertised "2 stuck sorrys" made the
   Clay Millennium Yang-Mills theorem look closed. Adding the 5
   `_unconditional` companions raises the open-sorry count to 7 but
   the dashboard is now less misleading about the actual state of
   play. Count truthfully; brag accurately.

2. **A scanner that counts tokens cannot detect fraud; it can only
   detect transparent fraud.** `True := trivial` → detected.
   `SomeProp := trivial` where `SomeProp : Prop := True` → detected
   via unfolding. But `opaque Foo : Prop := ...; axiom foo_holds : Foo;
   theorem foo : Foo := foo_holds` typechecks, `#print axioms` is
   honest about depending on `foo_holds`, and no token-counter
   flags it. The new axiom-discharge detector closes this gap by
   looking at **proof structure** rather than types.

3. **"Unused hypothesis" is a subtle signal**: the naive version
   (hypothesis name doesn't appear in proof body) produced 401 false
   positives. The real signal is "hypothesis doesn't appear in
   *anywhere in the signature post-binding-site* NOR in the proof
   body" — which means the hypothesis is truly cosmetic, removable
   without changing the theorem's meaning. That yielded 75 findings.

4. **Phantom-session bugs are self-reinforcing.** Each phantom costs
   ~30-60s of tool time (end+start cycle). Three in a row → 3 minutes
   of budget burned for zero progress. The budget protocol's "stop at
   85%" got hit earlier than expected precisely because phantom
   cycles steal from budget without producing work. Fixing the
   phantom bug is therefore *also* a budget-efficiency improvement.

## In plain language
Picture a workshop with a big scoreboard bragging "686 finished pieces." This session was an inventory audit, not a build day: instead of trusting the labels, someone pried open every crate and found that some "finished" items were really just order slips that assumed the piece already existed, and others counted as done only because a clerk had rubber-stamped them. The scoreboard gets repainted to separate the genuinely finished pieces (653) from those promissory slips, and an honest "not built yet - IOU" tag is stapled to the 20 showpiece crates - including the flagship Yang-Mills trophy - so the front window stops pretending they are complete. No new piece was built all session; the whole point was making the count tell the truth.
Analogy confidence: 87/100

## What should happen next

1. **Extend `_unconditional` companions to the remaining 15
   conditional-form theorems** (`stones_theorem`, `universal_approximation_certified`,
   `wightman_to_haagKastler`, `OS_reconstruction`,
   `OS_massGap_implies_Wightman_massGap`, `yang_mills_continuum_limit`,
   `transferMatrix_positive`, `hydrogen_hamiltonian_selfadjoint`,
   `lattice_to_wightman`, `universal_approximation_scalar`,
   `neural_extends_bf_gap_detection`, `atoms_form_crystals`,
   `spectral_gap_hierarchy`, `spectral_gap_halting_reduction`,
   `cpt_implies_equal_masses`). Each is a ~10-line edit following
   the pattern established here.

2. **Rebrand the dashboard's "proved" count** to show genuine vs
   specified vs axiom-discharged vs vacuous, sourced from
   `.proof-kind-summary.json`. The infrastructure is now in place;
   the data page just needs to query the new JSON.

3. **Shrink placeholder axioms.** 72 Level-5 axioms from the
   stratification report. Targets with existing Mathlib support:
   `horizontalLift_ode_existence` (ODE.Lean), `dilworth_statement`
   (Order.Antichain), `Spin10.instCompactSimpleLieGroup` (Lie theory),
   `su_n_simply_connected_axiom` (standard topology).

4. **FockSpace `UniformSpace.Completion` refactor** remains queued.
   No change this session.

## Literature

- Clay Mathematics Institute, *Yang-Mills Existence and Mass Gap*,
  official problem statement. https://www.claymath.org/millennium/yang-mills-the-maths-gap/
- Osterwalder, K., & Schrader, R. (1975). *Axioms for Euclidean
  Green's functions II.* Commun. Math. Phys. 42(3), 281-305.
- Streater, R. F., & Wightman, A. S. (2000). *PCT, Spin and
  Statistics, and All That.* Princeton UP.
- Berry, M. V., & Keating, J. P. (1999). *H = xp and the Riemann
  zeros.* In Supersymmetry and Trace Formulae (pp. 355-367).
- Magnen, J., Rivasseau, V., & Seneor, R. (1993). *Construction of
  YM4 with an infrared cutoff.* Commun. Math. Phys. 155(2), 325-383.

## Closing signature

Sorry counts (post-session): 693 total in sorry-db = 686 done + 7
open (2 pre-existing stuck, 5 new honest-capstone). Headline
"proved" 686; genuine "proved" 653. 60 silent axiom-discharges remain
outside sorry-db. Loop phantom-guard deployed; stop-reason logging
installed. Honest.
# Session 247 — continuation (2026-04-20)

## Goal

Execute the remaining "deliberately deferred" items from the first
half of session 247: 15 more `_unconditional` companions for the
remaining conditional-form theorems, plus wire the honest
proof-kind breakdown into the live dashboard.

## Outcome

All 20 conditional-form capstones now have honest `_unconditional`
companions (5 in [3/5], 15 in [6/9]). Dashboard serves the
proof-kind breakdown via `/api/intelligence`; clicking the
"proved" pill opens a modal with the five-bucket breakdown and any
silent findings. Both changes deployed to production.

## What we proved

Still none — scaffolding + honest-sorry work. Shipped:

1. **15 `_unconditional` companions** across 10 files (commit c7ea4ad):
   - `stones_theorem_unconditional`
   - `universal_approximation_certified_unconditional`
   - `wightman_to_haagKastler_unconditional`
   - `OS_reconstruction_unconditional`
   - `OS_massGap_implies_Wightman_massGap_unconditional`
   - `yang_mills_continuum_limit_unconditional` (millennium-tagged)
   - `transferMatrix_positive_unconditional`
   - `hydrogen_hamiltonian_selfadjoint_unconditional`
   - `lattice_to_wightman_unconditional` (millennium-tagged)
   - `universal_approximation_scalar_unconditional`
   - `neural_extends_bf_gap_detection_unconditional`
   - `atoms_form_crystals_unconditional` (with Hastings-Koma bound —
     NOT trivial reuse of input witness)
   - `spectral_gap_hierarchy_unconditional`
   - `spectral_gap_halting_reduction_unconditional` (millennium-tagged)
   - `cpt_implies_equal_masses_unconditional`

2. **Dashboard proof-kind breakdown** (commit 4166750):
   - `push-dashboard.sh` bundles `.proof-kind-summary.json`,
     `.axiom-discharge-report.json`, `.exfalso-vacuous-report.json`,
     `.unused-hypothesis-report.json` into the intelligence payload
     sent to Cloudflare KV.
   - `shell.js` adds `#proof-kind-modal` HTML + `showStatTip('proof-kind')`
     handler. Modal shows five bucket cards (genuine/specified/
     axiom_discharged/vacuous/stuck), headline→honest delta, and
     silent findings table.
   - The "proved" stat pill in the status bar is now clickable;
     label gains a "(breakdown)" hint.
   - `make deploy` succeeded. Live at https://physproof.thisness.us/.
   - `curl .../api/intelligence` returns the proof-kind payload.

3. **Refreshed audit artifacts** (commit 879a397):
   - sorry-db: 708 total declarations, 22 open sorrys, 686 done.
   - All 15 new entries tagged with difficulty + description +
     `honest-unconditional` tag (3 `millennium-prize`-tagged).

## What we advanced but didn't complete

- **Placeholder axiom shrinkage** was scoped out this session.
  72 Level-5 placeholder axioms remain. Candidates for next session:
  `su_n_simply_connected_axiom` (standard topology, ~30 lines),
  `dilworth_statement` (Mathlib has `Order.Antichain`), and
  `horizontalLift_ode_existence` (Mathlib has ODE local flows).

- **FockSpace `UniformSpace.Completion` refactor** remains queued.
  Multi-session work. Lean v4.30.0-rc1 has the required Mathlib
  infrastructure per prior memory.

## Formalization insights

1. **Mechanical rebranding scales well.** The 15 conditional-form
   rewrites took one session to execute because the pattern from the
   first 5 was clear: strip conclusion-inducing hypotheses, replace
   body with `sorry`, add a NOTE comment. Each theorem was a ~10-line
   edit. Total: ~150 lines of honest `sorry` + ~200 lines of docstring.

2. **One honest-unconditional can be genuinely stronger than its
   conditional sibling.** For `atoms_form_crystals`, the conditional
   version proves `∃ Δ_band, 0 < Δ_band` by picking `Δ_band := Δ_qcd`
   — a trivial honest witness that happens to satisfy the weak
   specification. The `_unconditional` variant adds a substantive
   Hastings-Koma bound (`Δ_band ≤ Δ_qcd`), strengthening the claim
   *and* forcing a real proof.

3. **Dashboard is now honest about itself.** Before: "686 proved"
   on the graph stats bar, no finer breakdown exposed. After:
   clicking the pill opens an honest 5-bucket breakdown including
   the 60 silent axiom-discharged findings the tooling sees but
   sorry-db doesn't track. The display surface no longer overclaims
   relative to the detection layer.

## What should happen next

1. **Placeholder axiom shrinkage** — pick 2-3 tractable Level-5
   axioms and convert them from `axiom` to `theorem`. Candidates
   above.

2. **FockSpace `UniformSpace.Completion` refactor** — multi-session
   work. Unblocks the 2 stuck `CompleteSpace` sorrys.

3. **Next scanner ideas**: detect `@[reducible]` definitions
   that hide sorry-derived content; detect `opaque Foo : Prop`
   declarations without matching proofs that use them (i.e.,
   orphaned axiom candidates).

4. **One click away**: the proof-kind modal links to the detector
   scripts by name but not by URL. Could link each count to a filtered
   view (genuine / specified / axiom_discharged) — a smaller enhancement.

## Literature

- No new references beyond those in the first-half journal. Each
  `_unconditional` inherits its conditional sibling's reference
  list (Reed-Simon, Osterwalder-Schrader, Glimm-Jaffe, Cybenko 1989,
  Cubitt-Perez-Garcia-Wolf, Streater-Wightman, Berry-Keating).

## Closing signature

Sorry counts (post-continuation): **708 total** in sorry-db = 686 done
+ 22 open (2 Mathlib-blocker stuck + 20 honest `_unconditional`
capstones from session 247). Headline "proved" 686; genuine "proved"
**653**. 60 silent axiom-discharges remain outside sorry-db.

Dashboard live with interactive proof-kind modal. Loop phantom-guard
deployed. Stop-reason logging installed. Three new cheat detectors
integrated into briefing pipeline. All 20 capstone conditional-form
theorems have honest open sorrys alongside them.

The ledger now matches the detection layer. Honest.
