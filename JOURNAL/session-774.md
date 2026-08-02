# Session 774 — The recheck that refuted the target, and the grade that reads signs

**Date:** 2026-08-01/02 · **Regime:** PROOF · **Active pillar:** riemann (label under 30-003, now evidence-annotated)
**Build:** clean twice (8,667 jobs full after landing; audit module 2,909 with all §13 pins) · **Open sorrys:** 8 → 10 (+2 by design: the honest Stage-4 targets) · **Permanent:** 26

## Goal

Execute `make loop-start` from a repo whose previous session (772) sat
unclosed at the SVG smoke gate, then open Stage 4 of the spectral
general-case program under the s772 standing order: *recheck the pricing
against today's landscape before writing — five-for-five says so.*

**Outcome:** the recheck refuted the banked target before any route code
existed. 9 new kernel-checked theorems landed (pure kernel set, 5 audit-§13
`assert_no_sorry` + 6 `assert_not_axiom` pins); 2 honest typed sorrys now
carry the corrected Stage-4/5 targets; 1 ghost session diagnosed to root
cause and honestly relabelled; 2 level-2 proposals filed; 1 stale proposal
evidence-annotated.

## How this session started (two-terminal protocol, third exercise)

`make loop-start` taken literally would have double-started a repo whose
last session was one validation away from closing: 772's work was committed,
its journal real, and its close blocked twice at the SVG gate (twin-missing
15:26, overlap 15:28) with a 168-line rework left unvalidated when the
driver went silent. Checkpoint-first said: validate the rework (clean),
stage the gate forensics, announce on the feed, and launch the gate's own
printed recovery — a detached `session-loop.sh resume` — which closed 772
and warm-started this session. The takeover cost ~40 minutes of forensics
and one command; the literal command would have orphaned 772's close-out
pipeline entirely.

Mid-close the machinery minted **ghost session 773** (see that journal,
relabelled tonight): end-session's stub generator keys on journal-mtime age,
and a close delayed 4.2 h by its own recovery is exactly where age lies.
Root cause + one-line fix shape filed as prop-2026-08-02-001.

## What we proved

All in the new Stage-4 home `PhysProof/Analysis/SpectralTheory/SpectralUniqueness.lean`
(+559 lines with the audit §13 block), every closure exactly
`{propext, Classical.choice, Quot.sound}` — not Nelson, not either
PVM-integration debt axiom, not either legacy spectral axiom:

- **`representsB_not_unique`** — the statement finding as a theorem: the
  identity operator (`UnboundedOperator.idOp`, via the s719
  bounded-to-unbounded bridge at the identity CLM) is represented at scalar
  grade by BOTH `BorelPVM.dirac 1` and `BorelPVM.dirac (−1)`, which differ
  on the band `{1}`. The banked Stage-5 front theorem
  `∃! E, RepresentsB T hsa E` is refuted, not merely doubted.
- **`representsB_negPushforward`** — the doubling mechanism in full
  generality: for EVERY operator, witness, and representing PVM, the
  pushforward along `t ↦ −t` still represents at scalar grade. Both clauses
  factor through `λ²`, and `(−λ)² = λ²`.
- **`BorelPVM.dirac`** — the atomic Borel PVM, all four laws proved
  (σ-additivity by eventually-constant partial sums; multiplicativity by
  four-way if-split), plus `scalarPVMMeasureB_dirac`
  (`μ_x = ‖x‖² • Measure.dirac a`) and `integral_scalarPVMMeasureB_dirac`.
- **`BorelPVM.offDiagIntegralB_dirac`** — the engine: the four-diagonal
  polarization combination collapses to `f(a) · ⟪x, y⟫` by Mathlib's
  `inner_eq_sum_norm_sq_div_four`. One identity powers both halves of the
  discrimination story.
- **`RepresentsBW`** — the repaired grade: `RepresentsB` ∧ the first-moment
  tie `⟪Tx, y⟫ = ∫ λ dμ_{x,y}` on `D(T) × D(T)` (Option C's clause (2),
  which s772 honestly withheld as unproved).
- **`representsBW_dirac_one_idOp`** and **`not_representsBW_dirac_neg_idOp`**
  — the repair verified in both directions: BW is inhabited at the true
  witness AND refuses the mirror witness. The strengthened clause is not
  decorative; it reads the sign that `λ²` erased.

## What we advanced but didn't complete

The two honest Stage-4/5 targets, now statable and stated as typed sorrys
(entering `.sorry-db` this close):

- **`spectral_existsBW`** — the constructed lift satisfies the first-moment
  tie. Because `offDiagIntegralB` is *defined* as the four-diagonal
  polarization, the obligation reduces to the DIAGONAL first moment
  `Re ⟪x, Tx⟫ = ∫ λ dμ_x` on `D(T)`: bounded-side RMK/CFC tie at the symbol
  `id` + the §4 change of variables + the truncation ladder; integrability
  from `|λ| ≤ 1 + λ²` against the §14 second moment. THE NEXT BRICK.
- **`spectral_uniqueBW`** — route (ii) verbatim from the bank, now over the
  grade where it is true. The s774 recon note that matters: the legacy D4
  `ib_resolvent_left_inverse` rides a transitive sorry through
  `integralBounded_indicatorBdd_tendsto`, so the BorelPVM twin must be built
  from the §10-era clean calculus, not blind re-plumbing.

## What worked / what didn't

- **The recheck discipline, sixth consecutive catch — and this one moved a
  stage.** s765 detached a hypothesis, s766 recharacterized a value, s772
  cut a clause; today the recheck refuted the *target theorem itself* before
  a line of route code existed. The bank's pre-registered risk terms are now
  0-for-3 stages at predicting obstructions while its §8 recheck protocol is
  3-for-3 at catching them. Pre-registered *prices* decay; pre-registered
  *checks* compound.
- **Scratch-probe-first, fifth consecutive non-empty return.** Round 1
  (statements only, sorry-bodied): every shape elaborated; three Mathlib
  name errors surfaced in seconds (`isSelfAdjoint_one` → `IsSelfAdjoint.one`
  with explicit algebra; `ℝ≥0∞` scope; `integral_smul_measure` arg order).
  Round 2 (proofs): five errors, all mechanical, zero mathematical. The
  probe file was deleted after transplant, per the discipline.
- **A second statement near-miss caught at design time:** the first draft of
  `RepresentsBW` quantified the tie's `y` over all of `H`. For `y ∉ D(T)`
  the four polarization states leave the domain, their first moments need
  not converge, and Lean's Bochner integral silently returns junk `0` —
  the clause would have been FALSE at the intended witness. On
  `D(T) × D(T)` nothing is lost for uniqueness: clause (1) puts `E(S)v` in
  the domain for every bounded band, so route (ii) lives inside the square.
- **Didn't work: deploy.** `loop_publish` failed on missing Cloudflare
  credentials (`op signin` is interactive, user-only). Push succeeded, so
  provenance is safe and the provenance-lag guard is not tripped; the
  dashboard will not receive code/journal deploys until Mischa re-arms the
  keyring. Recurs every iteration until then — flagged, non-blocking.
- **Didn't work, then did: the PLG emit format.** Inline `(plg N/100)` text
  suffixes are decoration the schema ignores — the parser wants
  `--plg`/`--plg-conf` flags (or `||` + `--plg-conf`). Two early events
  carry warnings; all later events are clean.

## Proof patterns discovered

- **Statement recheck at stage boundaries beats risk-term pricing.** A
  pre-registered route can be walked flawlessly toward a false target; the
  only instrument that has caught this class (three arcs running) is
  re-verifying the *statement* against the landed predicate, not the plan
  against the drawer inventory. Apply: at every stage opening, elaborate the
  front theorem's statement against current definitions BEFORE pricing the
  route.
- **The Bochner-junk quantifier trap.** Any predicate clause of the form
  `∀ y, ⟨…⟩ = ∫ …` where the integral's finiteness depends on `y` is
  suspect: Lean's `∫` totalizes with junk `0`, so the clause can be
  *false at the true witness* (today) or *vacuously permissive* (the s718
  dyadic variant). Apply: quantify states over the domain that makes the
  integrals converge, and say why in the docstring.
- **Polarization collapse for atomic PVMs.** `offDiagIntegralB (dirac a) f x y
  = f(a) · ⟪x,y⟫` in one `push_cast; ring` after
  `inner_eq_sum_norm_sq_div_four` — because the off-diagonal integral is
  *defined* as the four-diagonal combination, any per-diagonal evaluation
  transports to the full sesquilinear form for free. Apply: prove
  off-diagonal clauses diagonal-first whenever the off-diagonal object is
  polarization-defined.

## Difficulty calibration

- The Stage-4 *opening* was unpriced by the bank (no risk term names the
  statement class): actual ≈ 559 lines incl. certificates + pins, one
  sitting, five mechanical build errors total across both probe rounds.
- `spectral_existsBW`: priced here MEDIUM (200–400 LOC, 1–2 iterations);
  the risk is truncation-ladder integrability plumbing, not the
  polarization algebra.
- `spectral_uniqueBW`: the bank's 550–900 (ii) predates the statement
  repair and both prior stages ran past column (i) — re-price at the first
  uniqueness brick, per bank §12.

## Literature

- M. Reed, B. Simon, *Methods of Modern Mathematical Physics I*, Academic
  Press (1972), Thm VIII.6 — existence AND uniqueness of the spectral
  resolution; the uniqueness half is exactly what today's finding shows
  cannot be stated at scalar grade.
- K. Schmüdgen, *Unbounded Self-adjoint Operators on Hilbert Space*,
  Springer GTM 265 (2012), Thm 5.8,
  [doi:10.1007/978-94-007-4753-1](https://doi.org/10.1007/978-94-007-4753-1).
- The classical mirror of the finding is the **sign ambiguity in the polar
  decomposition**: for self-adjoint `T` the partial isometry is a ±1-valued
  Borel function of `|T|`, unique only up to sets of spectral measure zero —
  `RepresentsB` pins exactly the modulus data (`D(T)` and `‖Tx‖ = ‖|T|x‖`),
  and the negation pushforward realizes the leftover sign freedom at the
  measure level. See the polar-decomposition notes
  [math.mit.edu/~dav/polar.pdf](https://math.mit.edu/~dav/polar.pdf) and
  S. Richard's spectral-theory chapter
  [Chap. 4](https://www.math.nagoya-u.ac.jp/~richard/teaching/s2019/Chap_4.pdf)
  for the standard statements.

## Formalization insights

- **Lean's total Bochner integral turned a textbook-true-looking clause
  false.** On paper, "⟪Tx,y⟫ = ∫λ dμ_{x,y} for x ∈ D(T)" reads fine with
  `y` free — the measure-theory reader auto-inserts "when defined." The
  formal statement has no such escape: the four polarization integrals
  *evaluate*, to junk, and the clause becomes a definite falsehood at the
  intended witness. The type theory forced the quantifier discipline the
  textbook leaves implicit.
- **`integrable_dirac` carries an `‖f a‖ₑ < ∞` hypothesis** — trivially
  discharged by `enorm_lt_top` for real-valued symbols, but invisible until
  the elaborator asks. Cheap to learn in a probe, expensive mid-landing.
- **The s772 binder lesson applied preemptively:** `RepresentsBW` carries
  `hsa` as an explicit binder from birth — family-uniform with
  `PVMRepresents`/`RepresentsB`, immune to variable-inclusion dropping.
- **The tooling face of the same coin (ghost-773):** a lifecycle heuristic
  inferring state from wall-clock age misfired precisely during recovery
  from the system's other failure modes. The authoritative counter
  (`.session-number`) was one comparison away. Checklists that project the
  state onto a non-injective observable — `λ²` for measures, mtime for
  sessions — fail on exactly the fibers the projection collapses.

## In plain language

A security scanner that can only weigh packages cannot tell a parcel from
its mirror image. The project's current definition of "this measurement kit
belongs to this machine" checked two things — which states have finite
energy, and how much — and both are weights: they square the energy
readings, and squaring erases signs. Today we built two genuinely different
measurement kits that pass both checks for the same machine (the kernel
verified the forgery), then added the missing checklist line — the average
*signed* reading — and verified it accepts the true kit and catches the
mirror one. What remains open, and is now written down honestly as two
tracked IOUs, is that the factory-built kit satisfies the new line
(everything needed is proved, the assembly is not), and that the upgraded
checklist identifies kits *uniquely* — the classical fact the whole program
is marching toward.

Analogy confidence: 91/100

The weighing/mirror mapping is structurally exact (λ² is the scale, the
negation pushforward is the mirror, the first moment is the signed line, and
"passes both checks" is literally the two RepresentsB clauses). It omits one
refinement: the new line is only required for states inside the machine's
domain — asking for it outside would make the checklist read gibberish and
call it zero, the Bochner-junk subtlety the formal statement forced.

## How this connects to the mass gap

`spectral_theoremB : ∃! E, …` is the object `StonesTheorem.lean`'s
`spectralGenerator_extends` / `stones_theorem_forward` consume, on the road
to `cpt_preserves_mass_gap`'s Stone-bridge blocker. Today's finding means
that front theorem, as banked, was unprovable — one or two sessions of
route-(ii) work would have walled at the final `∃!` assembly with no
diagnosis in the bank's vocabulary. The corrected grade `RepresentsBW` is
the one Reed–Simon VIII.6 actually speaks at; the Yang-Mills road now runs
through a target that can be reached.

## What should happen next

1. **Brick B — `spectral_existsBW`'s diagonal first moment** (bank §12
   route: RMK/CFC tie at `id` + change of variables + truncation ladder +
   polarization algebra). MEDIUM, 200–400 LOC. Open with the §8 anchor
   relocation as always.
2. **Then the uniqueness leg** (`spectral_uniqueBW`, route (ii)) — build the
   resolvent left-inverse at BorelPVM grade from the clean §10 calculus,
   dodging the legacy transitive sorry.
3. **Mischa's queue grew by two**: prop-2026-08-02-001 (stub-heuristic
   guard) and -002 (driverless-detection daemon); 30-003 is now
   evidence-annotated (23-002's execution moots its premise; only the label
   question survives). The older cluster (29-004, 30-001, 07-12-001, 23-002
   review, s749 disposition) stands. **Deploy credentials** (op signin /
   keyring) needed before the dashboard sees any of this.
4. **Walls stay rotation** — unchanged.

### Previous predictions

s772 predicted Stage 4 next with "recheck the pricing before writing" —
executed; the recheck changed the statement, which no price anticipated.

### Predictions for next session

- `spectral_existsBW` (SpectralUniqueness.lean): MEDIUM — diagonal first
  moment via bounded-side CFC + CoV, ~200–400 LOC, key risk: integrability
  bookkeeping for `|φ|` through the truncation ladder; the polarization
  step is cheap (the engine theorem already exists).

## Open questions

- Should `emit.sh` refuse a `session_end` for a number with no matching
  `session_start`? (Raised in the 773 journal; belongs to the
  prop-2026-08-02-002 discussion.)
- Does the repo want `BorelPVM.dirac` σ-additivity in `HasSum` form too
  (matching `hasSum_norm_sq_proj`), for future atomic constructions? Cheap
  corollary if a consumer appears.

---

## Sorry status changes

Scanner at close: 10 open (8 carried + `spectral_existsBW` +
`spectral_uniqueBW`, both tagged by design as the honest Stage-4/5
targets), 682 done. The two new sorrys are the corrected program targets —
they replace a false `∃!` that would otherwise have entered the pool.

## Session audit (23 dimensions)

- **Build:** full library 8,667 jobs green after registration; audit module
  2,909 jobs with all 11 new §13 pins passing; dashboard smoke test green
  after the planned-node retirement.
- **Honesty:** the refuted target was *stated* as refuted (a theorem), not
  silently dropped; the two open targets are typed sorrys with routes; no
  signature was weakened; the ghost session's placeholder journal was
  replaced with a true record rather than deleted.
- **Autonomy:** takeover executed as gate-recovery, not double-start; the
  stub-heuristic fix went to the proposal queue (level 2), not a hot-patch;
  30-003 was annotated with evidence, its status untouched (Mischa's).
- **Emissions:** 12+ manual cognitive events with PLG (2 early ones carry
  schema warnings from the inline-format mistake, corrected midstream);
  celebration SVGs auto-emitted on both proved events; heartbeat 497
  composed, published, and synced.

## Files modified

- `PhysProof/Analysis/SpectralTheory/SpectralUniqueness.lean` — NEW (+445)
- `PhysProof/Analysis/UnboundedOperator/SpectralGeneralCaseAudit.lean` — §13 (+52)
- `PhysProof.lean` — registration (+1)
- `META/spectral-general-case-program-2026-07-23.md` — bank §12 appendix
- `JOURNAL/session-773.md` — ghost relabelled · `dashboard/src/html/client-app.js` — planned node retired
- `.proposals.json` — +2 filed, 1 annotated · `heartbeats.md` — #497

## Activity log highlights

- [19:02] connection **loop**: takeover announced (SVG rework validates clean)
- [19:2x] counterexample **spectral_uniqueB**: statement finding before any code — six-for-six
- [19:5x] discovery **spectral_uniqueB**: scratch package clean on the first full round
- [20:3x] proved **representsB_not_unique**: non-uniqueness at scalar grade, pure kernel set
- [20:3x] proved **representsBW_discrimination**: the repaired grade works, both directions
- [21:0x] heartbeat **497**: the checklist that weighs but cannot read
