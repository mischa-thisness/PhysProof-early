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
