# Session 911 — 2026-09-25 — the product rule, and three instruments that read the wrong page

## Goal

Loop cold-start after a four-day gap (the loop was torn down after s907; s909 and
s910 ran outside it). The briefing's execution plan came back `primary: null` a
third session running: all seven ranked targets are FATIGUED charter walls, and
the objective redirected the iteration to the build queue. Build-queue #1 is
Layer 1 closure, and the one named missing law of the bounded Borel calculus at
`BorelPVM` grade was **multiplicativity** — the s910 carry-forward, and item 1
of the briefing narrative ("scope it by its consumers first"). Two ungated
honesty repairs from the s908 six-proposal research went first, because they
were live published falsehoods. The narrative's third item — a trust-factor
number it called the window's biggest contradiction — was settled by
execution rather than by argument.

**Outcome:** `offDiagOpB_mul` and 21 further public declarations landed at
`BorelPVM` grade, pure kernel, full build green (8755 jobs): with it the bounded
Borel calculus at the grade where the spectral theorem is *proved* is a unital
`*`-homomorphism. Four instrument defects found and fixed (dashboard strings,
refuted-axiom detector reach, trust scorer, signature registry), five stale
planning instructions about deleted refuted axioms corrected. No open sorry
discharged; none added.

## What we proved

### `offDiagOpB_mul` — multiplicativity at Borel grade

    (∫ f dE) ∘ (∫ g dE) = ∫ (g·f) dE      for every BorelPVM E, bounded measurable f, g

`PhysProof/Analysis/UnboundedOperator/BorelGradeCalculus.lean`, +860 lines, one
new import (`BoundedBorelIntegration`, which imports only `BorelPVM`, so no
cycle). Token-for-token the all-sets `pvmBorelOp_mul` (s902) with
`pvmBorelOp → offDiagOpB`: same binders, independent bounds `Cf Cg Cp`, same
`g·f` order, an arbitrary `BorelPVM` (not only restrictions of all-sets PVMs).

**The finding that made it cheap.** Before pricing anything I grepped the
sibling grade: the all-sets calculus already carried the whole argument —
indicator base case, `SimpleFunc.induction`, weak bounded convergence. So the
unit was a port. The port-map scout mapped every lemma of that chain to a
B-grade counterpart and, inside its probe, closed the entire chain sorry-free
before any file was edited; the build agent integrated it in a worktree.

Chain, in landing order: `offDiagIntegralB_self` (diagonal of the polarised
integral), `offDiagIntegralB_tendsto_of_dominated` / `offDiagOpB_tendsto_weak`
(the weak bounded-convergence engine, previously only for the `approxBounded`
sequence), `proj_idemB` / `proj_mul_complB` / `proj_compl_mulB`,
`offDiagOpB_proj_sandwich`, `offDiagOpB_proj_right_of` / `_left_of`,
`offDiagOpB_commutes_proj` (stronger than its all-sets twin: no symbol witnesses
demanded), `offDiagOpB_mul_const_indicator`, `MulThroughB` + `mulThroughB_all`
(every simple symbol), `offDiagOpB_mul`. Consequences: `offDiagOpB_comm`,
`offDiagOpB_const`, `offDiagOpB_adjoint_comp_self` (`T†T = T_{‖f‖²}`),
`norm_offDiagOpB_apply_sq` (the isometry `‖T x‖² = ∫ ‖f‖² dμ_x`, the equality an
unbounded calculus needs to make truncations Cauchy), and
`offDiagOpB_indicator_mul` (the calculus recovers the PVM's own `proj_inter`).

**A small improvement over the original.** The all-sets proof approximates `g`
by `SimpleFunc.approxOn`, bounded by `2Cg`, and widens its bounds to match. The
B grade already had a convergence lemma for `approxBounded`, bounded by `Cg`
itself, so the port uses it and the `2Cg` widening of `g` disappears.

Controls (eight `example`s): a genuinely complex symbol (`T_i ∘ T_i = −1`),
zero bounds, the indicator product, a non-vacuity instance on
`RMKSpectral.spectralBorelPVM` (the PVM the proved spectral theorem builds).
22 `assert_no_sorry` + 22 `assert_pure_kernel`, one per public declaration.

**Verified independently of the builder** (three adversarial lenses; kernel
SOUND 0.95, statement SOUND_WITH_FIXES 0.9, integration SOUND_WITH_FIXES 0.9;
merged as `549517bfb`, fixes in `ec35722f1`):
statement fidelity (the law is the all-sets statement verbatim; `collectAxioms`
over all 93 constants of the module: none outside the kernel three); a planted
conjugation mutant (`conj g · f`) makes the complex-symbol control fail and,
with the real law, derives `False` — so that control is load-bearing; a planted
wrong right-hand side makes the proof script fail; no name collisions across the
tree; no existing signature changed; the signature-drift gate reads 0
findings with +28 new signatures. The two FIX findings were docstring
overstatements, both corrected before close: the non-vacuity example called its
`f = 1, g = 1_S` conclusion "nondegenerate" although it follows without the law,
and the order-mutant note credited a dropped-factor example whose proof never
touches the law. The review also noted, honestly, that every in-file positive
control sits at constant or indicator symbols; the non-simple instance it probed
(a Dirac `BorelPVM`, both sides `(g a * f a) • 1`) lives in the review probes,
not in the file. Stale "multiplicativity is a later unit" prose in
`OffDiagOperator.lean` (stale since s906's `offDiagOp_mul`) was corrected in the
same commit.

### Instrument repairs (no Lean statement or public count changed)

- **Dashboard — the five failing validation rows** (`099455726`, then
  **superseded at merge**). Three published strings were wrong: a tooltip
  "5 honestly flagged (1 open lithium-7 tension + 2 planted mutants)" that sums
  to 3; instrument cards captioning the CO-anharmonicity and Holometer rows as
  the lithium problem; a strip filing CO under "open physical tension". I built
  a row-derived classifier and rendered it against production data — and then
  found, when checking the remotes before cycling, that the Mac seat had fixed
  the same three strings on 2026-09-22 in its own session 911 (sourcehut only),
  with its own provenance-keyed classifier and regression tests, and that its
  version was already live. At merge I took theirs wholesale rather than ship
  two classifiers; my commit remains in history, superseded. The wasted work
  traces to one command: at session start I compared `main` with
  `sourcehut/main` **without fetching**, and the stale ref read "0 0".
- **Refuted-axiom prose detector reaches planning surfaces** (`b06cf3c77`). s908
  found `docs/pillar-criteria.json` instructing sessions to contribute a
  kernel-refuted axiom to Mathlib; the detector scanned `.lean` only. The new
  MENTION class requires every mention of a refuted axiom on a planning surface
  to carry a retirement marker *in the sentence that names it* (or a
  superseded/struck-through entry header). Replayed against HEAD, it flagged five
  more live instructions — the construction charter listed the refuted axiom
  under "What we will build" and called its proof short; the axiom-discharge
  protocol listed it as a Tier-0 target; the axiom ledger ranked another deleted
  refuted axiom as a live 46-node axiom; STRATEGY.md named it a pillar blocker;
  one directive still authorised its road. All corrected; the Mathlib-PR ledger
  entry closed.
- **Trust scorer** (`2568f3104`). The briefing narrative's "biggest
  contradiction" — four closed, guarded theorems at trust 0.0 as
  `sorry_transitive (unrecognized→0)` — was a six-day-old report plus a scorer
  with no entry for the 2026-09-07 bucket. Fresh census: all four score 85.
  Bucket named; census, classifier and scorer now refresh at session start and
  end.
- **Signature registry** (`69623fcfb`). The Atlas excerpt of
  `objectivity_geometrically_bounded` ended at `(R E : ℝ)`, dropping `hBek`
  (the s910 finding). Two bugs in the registry that also feeds the drift
  integrity gate: comments were stripped *after* whitespace collapse, so the
  first inline comment deleted the rest of 1,879 of 10,500 signatures (18%);
  and one-line proofs were stored as signatures (~2,400 entries), while the
  scanner jumped over 96 declarations entirely. Depth-aware header scanner,
  explicit `length`/`truncated`/`reached_body` metadata for the Atlas,
  re-baselined snapshot, self-test fixtures that the old code fails.

### Merging the Mac seat's line (session 911m)

The Mac seat ran a session 911 on 2026-09-22 (a dashboard/atlas correspondence
audit: import-overlay renderer drawing zero edges, census namespace provenance,
header counting rules) and pushed only to sourcehut. Following Mischa's s905
decision (full merge with history; the Mac line's colliding session numbers get
an `m` suffix), its journal and artwork are merged as `JOURNAL/session-911m.*`
with a provenance banner. Conflicts: generated data took this line's side (it is
regenerated at close-out); the activity log and proof-kind history were
union-merged; `client-app.js` took theirs (see above); `BorelGradeCalculus.lean`
kept both sides — this line's guards and their new `@dashboard`/PLAIN blocks,
whose text ("multiplicativity at this Borel grade remains separate work") was
updated in the merge because it had become false; `STRATEGY.md` kept this line's
corrected blocker sentence. One of their new tests, `import-overlay-regression.js`,
timed out on this Linux builder because it launched Chrome without the standard
flags the dashboard guide requires; fixed. After the merge: full build green
(8755 jobs), `make test` green, dashboard validation and smoke green, signature
drift 0.

## What we advanced but didn't complete

- **The region-capacity witness for the objectivity theorem** (s909 open
  question, s910 next #3, CLAUDE.md priority #3). A read-only design panel ran
  three routes with kernel probes (cavity modes, gapped carriers, reuse of the
  tree). The cavity route's probes are green and pure kernel: under a
  confinement premise stating that each carrier's mode frequency is at least
  π/(2R) (the lowest Dirichlet mode of a segment of length 2R), `hBek` follows
  for every R and every admissible spectrum — R cancels — and
  `objectivity_geometrically_bounded` is instantiated on the general-N
  broadcast setup. The routes also prove where the model fails (sub-wavelength
  carriers; a d-fold degenerate carrier with ln d > π²). Not landed this
  session: the judges' verdict and the synthesis plan are the next iteration's
  input (`META/s911-region-capacity/`). The confinement inequality is a stated
  physical premise, not yet derived from a proved spectrum.
- **Overdue process metrics** (the briefing's ACTION block). Six manual
  measurements, each measured and independently re-derived by a workflow
  (`META/s911-process-metrics/`, 12 agents). Recorded four: `pexp-905m-01`
  journal insider density 9.85 → 7.63 (improved, but n = 2 short horizon
  journals); `pexp-904-01` census empty rows 0; `pexp-905m-02` unplanned sorrys
  per fleet thread 0; `pexp-899-02` compose mismatches found by review 0 (both
  strict cases found by the caller). Three of the four zeros are uninformative:
  the falsifier had nothing to fire on. Two stay **pending with no number**:
  `pexp-903m-01` (the art-review loop never ran in its window: 0 reviews, 0/0)
  and `pexp-905m-03` (no session landed two parallel-built modules). Recording
  a 0 for either would have been a fabricated measurement.

## What worked / what didn't

- **Grep the sibling grade before pricing** worked a third time: s906 found two
  calculi built twice, s907 found the bridge built a mile upstream, s911 found
  the whole multiplicativity argument one grade up. The B-grade unit cost a
  port, not a construction.
- **Scouts that probe, not just read.** The port-map scout closed the entire
  chain inside a scratch probe before the build agent started; the build agent's
  first module build was green.
- **Replaying a detector against the pre-fix files** caught my own first rule.
  The paragraph-wide version of the MENTION rule passed the stale Tier-0 bullet
  because a later sentence of the same bullet mentioned an older, different
  retirement. The sentence-scope rule replaced it, and a self-test mutant pins
  that the paragraph rule would pass the regression fixture.
- **Executing a disputed number beats arguing about it.** The trust-score
  "contradiction" dissolved in one census run; what remained was two real
  defects (stale file, unnamed bucket) that the argument would not have found.
- **Didn't:** my first two live-feed events this session were sent without the
  plain-language gloss, despite a memory note that says exactly this. The note
  was read at session start and did not fire at use time.
- **Didn't:** a divergence check on an unfetched remote-tracking ref. It read
  "0 0" while the other seat was nine commits ahead, and a dashboard repair was
  built twice. `git fetch` belongs inside the check, not before it by memory.

## Proof patterns discovered

- **Port by grade transfer:** when a law exists at an over-quantified grade and
  the target grade has the same API (add, const_smul, indicator, adjoint,
  congruence), port the proof verbatim; every PVM-specific step evaluates the
  projection only on sets that arrive with a measurability witness, so nothing
  in the argument uses the over-quantification.
- **Use the tightest approximating sequence the target grade already has a
  convergence lemma for** (`approxBounded`, bounded by `C`) rather than the
  source proof's (`approxOn`, bounded by `2C`): the widened-bound bookkeeping
  disappears.
- **Pin a control by planting its mutant:** a complex-symbol example is only a
  control if the law with `conj g · f` fails it; add the mutant as a local axiom
  in a probe, re-run the control's proof verbatim, and require failure.
- **Strip comments per line, then collapse whitespace** — the other order turns
  a multi-line signature into one line and a `--` comment deletes its tail.

## Difficulty calibration

- `offDiagOpB_mul`: rated HARD (s910: "until the projection-interchange route is
  scoped"), actually MEDIUM — the route existed a grade up; ~860 lines including
  corollaries, controls and 44 guards, green on the first module build.
- `offDiagOpB_proj_sandwich` (projection interchange): rated the hard step,
  actually EASY once `scalarPVMMeasureB_proj` was found in the sibling
  `BoundedBorelIntegration.lean` — the exact B-grade twin of the all-sets lemma.
- Region-capacity witness: rated HARD (s909), design-panel evidence suggests
  MEDIUM for the cavity route with a stated confinement premise; HARD if the
  premise must itself be derived from a proved Dirichlet spectrum.
- Signature-registry fix: expected a one-line ordering bug, actually a second
  independent extraction bug; the fixture suite, not the first bug, found it.

## Literature

**Borel functional calculus, multiplicativity.** For a resolution of the
identity `E`, `f ↦ ∫ f dE` is a `*`-homomorphism from bounded Borel functions
into bounded operators: W. Rudin, *Functional Analysis*, 2nd ed. (McGraw-Hill,
1991), Thm 12.21, pp. 316–317; M. Reed and B. Simon, *Methods of Modern
Mathematical Physics I: Functional Analysis* (Academic Press, 1980), Ch. VII.
Our proof follows the standard density route (indicators, simple functions,
bounded pointwise limits) but at a grade most textbooks never distinguish:
`BorelPVM` quantifies only over measurable sets, and the formalization shows the
argument never needs more. The textbook's "the property holds for simple
functions, hence by bounded convergence for all" is here two named lemmas, and
the limit passes only in the weak operator topology, which is all the argument
uses.

**Holometer exclusion (dashboard row).** A. S. Chou et al., "First Measurements
of High Frequency Cross-Spectra from a Pair of Large Michelson Interferometers,"
*Phys. Rev. Lett.* 117, 111102 (2016): a model of exotic spatial shear
correlations at the Planck-scale holographic bound is excluded to 4.6σ (OSTI
1325963). The row's new caption says the 4.6 is cited, not derived.

## Formalization insights

**(a) What Lean forced.** The bounds of three operators in `T_f ∘ T_g = T_{gf}`
are independent parameters, and the proof must never relate them; the congruence
lemma `offDiagOpB_congr` (symbols equal ⇒ operators equal, whatever the bounds)
is what lets the limit argument swap a widened bound in and out. The textbook
never mentions it because it writes `T_f` as if the bound were not part of the
data.

**(b) What was surprising.** The multiplicativity proof is the only place in
either calculus where an approximation argument is needed at all: everything
else came from identities among positive measures. And the instruments this
session were wrong in a shared way: each produced a plausible, complete-looking
output from a truncated or stale input — a signature that ended cleanly at a
binder, a trust report with a confident 0.0, a detector reading 0 over the one
file type it scanned. None of them failed loudly; all of them failed
*shaped like success*.

## In plain language

Think of a spectrum as a row of numbered channels, and of a symbol as a volume
setting for each channel. The calculus turns a row of settings into a machine
that adjusts a signal channel by channel. This session proved that running the
signal through the machine for settings `g` and then through the machine for
settings `f` is exactly the same as one pass through the machine whose settings
are the channel-by-channel product. You can multiply the dials instead of
chaining the machines. The proof checks it first for machines that simply mute
some channels, then for machines built from a few blocks of equal settings, and
finally for any settings by approaching them with finer and finer blocks.

Analogy confidence: 82/100

## How this connects to the mass gap

The mass gap is a statement about the spectrum of a Hamiltonian, and every
statement about functions of that Hamiltonian — `e^{−tH}`, spectral projections
onto `[0, Δ)`, resolvents — is a statement about the Borel calculus. Charter
Layer 1 wants the unbounded spectral theorem `T = ∫ λ dE_T(λ)`; the unbounded
calculus is built by truncating to bounded symbols, and the truncations are
Cauchy precisely because of the isometry identity `‖T_f x‖² = ∫ ‖f‖² dμ_x`,
which needed multiplicativity. That identity now exists at the grade where the
spectral theorem is proved rather than axiomatised. From here, a transfer-matrix
gap (`T = e^{−aH}`, gap in the spectrum of `H`) can be phrased as an honest
statement about projections `E([0, Δ))`, computed through a calculus with no
axiom beneath it.

## What should happen next

1. **Land the region-capacity witness** (`META/s911-region-capacity/PLAN.md`
   once the synthesis is written): the cavity route, with its failure theorems
   as controls, in a new `Validation/` or `QuantumDarwinism/` module. Keep the
   confinement inequality a named premise unless a Dirichlet-spectrum theorem
   can supply it; say which in the docstring.
2. **The unbounded calculus at Borel grade** — truncations `f·1_{[−n,n]}` of an
   unbounded symbol, Cauchy on the domain `{x | ∫ ‖f‖² dμ_x < ∞}` by
   `norm_offDiagOpB_apply_sq`. Scope it against `SpectralTheorem.lean`'s
   domain axioms before writing.
3. **Wire `detect-refuted-called-debt.py --mirrors-gate` and the signature
   self-test** into `make integrity` after three clean runs.
4. **Decide `prop-2026-09-20-001`** (Mischa): the charter's build-queue #1 text
   is now partly stale — Layer 1's bounded calculus is complete at both grades.

### Previous predictions

- s910 "Borel multiplicativity: HARD until the projection-interchange route is
  scoped" — the route was scoped by finding it already proved at the all-sets
  grade; actual MEDIUM.
- s910 "Complete, elaborated premise display: MEDIUM" — partly done: the
  registry now carries complete headers and explicit completeness metadata; an
  elaborated-type export was not needed for the `hBek` omission, which was an
  extraction bug.

### Predictions for next session

- Region-capacity witness, cavity route: MEDIUM, 250–400 lines, key risk that
  the judges rule the confinement premise too close to `hBek` itself.
- Unbounded Borel-grade calculus: HARD, multi-session; key risk is the domain
  bookkeeping, not the analysis.

## Open questions

- Should the confinement premise (mode frequency ≥ π/(2R)) be derived from a
  proved spectrum of the Dirichlet Laplacian on a segment, or is a named physical
  premise the honest end state for a Validation-grade witness?
- The signature registry stored proof text as "signatures" for ~2,400
  declarations for an unknown number of sessions. Did the drift gate ever report
  a proof edit as a weakened signature, and was any such report acted on?

---

## Sorry status changes

No sorry opened or closed. Scanner at session start: 8 open (7 attackable +
1 orphaned record), 663 raw done, 649 headline done. New declarations are all
sorry-free and guarded.

## Session audit (22 dimensions)

From the session-start briefing: **16/22 PASS** | 6 warnings | 0 critical.
Warnings: axiom traces (report-form, all five milestones sorryAx-free), csimp
scan (0 escapes, 38 native_decide uses), `#lint` (395), import hygiene (50
nuclear imports), environment replay (started in background; last verdict CLEAN
444 modules), vacuous axioms (`SheafOfSorriesAgenda`, intentional). Manual
observation: the signature-drift dimension was partly blind before this
session's registry fix (see above).

## Files modified

(Auto-generated by stub script — git diff stat for .lean files)

## Activity log highlights

(Auto-generated by stub script — highlight events from activity log)
