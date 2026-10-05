# Session 912 — 2026-09-25 — where a copy of the world can be written

## Goal

Loop iteration 2. The execution plan came back `primary: null` a fourth time:
every ranked target is a charter wall. The briefing narrative's first steer, and
the s909→s911 three-source convergence, pointed at one brick: a concrete physical
model in which the objectivity theorem's confinement premise
`hBek : N·L ≤ bekensteinBound R E` is *derived* rather than assumed. Session 911's
design panel had left a plan (`META/s911-region-capacity/PLAN.md`) with ~730 of
~950 lines already green in probes. This session landed it, repaired two things the
s911 merge had left behind, and took the narrative's other steers: a use-time guard
for the plain-language rule, the koan backlog, and scoping the next Layer 1 unit.

**Outcome:** The objectivity theorem has its first instantiation. RegionCapacity.lean derives the
premise `hBek` for dual-rail resonator carriers, with the energy computed from the model.
All of it is pure kernel: 3 new modules (DirichletBox, DiagonalEnergy, RegionCapacity),
a DiagonalEntropy append, 77 new public declarations (the builder's 72 plus 5 from the
fixes), and 21 root guards of each kind. The full build is green at 8,758 jobs. Three adversarial verifiers read the landing before merge:
- kernel lens: SOUND;
- integration lens: one gate break;
- physics lens: SOUND_WITH_FIXES.

Every fix was applied before merge. One fix became a theorem: the single-rail regime is
EXACTLY `hBek` with R cancelled, so only the dual-rail half is a derivation. The
Borel-grade unbounded calculus was scoped as a port plus four identifications. About
1,000 lines of it are already green in probes.

## What we proved

### The region-capacity witness (`RegionCapacity.lean` and three supporting modules)

`objectivity_geometrically_bounded` had **no instantiation** anywhere in the tree:
its only use was the generic `objectivity_finite_in_bounded_region`, which passes
the premise through. It now has one, with the premise proved from a model.

**The model.** The environment of a qubit record is N resonators inside a region of
circumscribing radius R: segments of length ℓ ≤ 2R with Dirichlet walls holding a
massless field (ħ = c = k_B = 1). Two standard photonic encodings of each fragment:

- **Dual-rail** (`DualRail R`): one quantum in one of two *distinct* eigenmodes of
  the resonator. Every state of that one-quantum code space costs at least π/(2R) of excitation energy
  (`DualRail.energy_ge`), so for EVERY family of carrier states
  `hBek_dualRail : N·ln 2 ≤ bekensteinBound R (dualRailEnergy ρ c)` — R cancels:
  2πR·E ≥ 2πR·N·π/(2R) = π²N ≥ N ln 2.
- **Single-rail** (`SingleRail R`): the 0/1 occupation of one mode. The record can
  sit in the vacuum, so the premise holds only above an occupation threshold,
  `hBek_singleRail` under the named regime `H p ≤ π²·p₁`. That condition mentions only
  the record, but it is NOT independent physics: `singleRail_hBek_all_iff_regime` proves
  it is exactly hBek for every single-rail array in the region, with R cancelled. So
  the single-rail half restates the premise, and only the dual-rail half derives it.

**The frequency floor is a theorem, not a defined spectrum.**
`dirichlet_mode_wavenumber_ge` (`DirichletBox.lean`): any nontrivial C² solution of
f'' = −k²f with f(0) = f(L) = 0 has π/L ≤ |k|, by Wronskian invariants — no
Wirtinger inequality needed for eigenmodes. `sinMode` witnesses the structure.

**Energy is computed, not chosen.** `energyExp ρ H = Re Tr(ρ H)` on one real-diagonal
operator (`DiagonalEnergy.lean`), with `energyExp_diagonal` and the floor lemma
`energy_floor_diag`. For single-rail, `singleRailEnergy_eq` evaluates E = p₁·Σω in
the setup's own state (`casBroadcastSetupH_ρ_S : ρ_S = diagonalDensityOperator p`,
by `rfl`).

**Headlines.** `dualRail_objectivity` (every p, every code-space state, no hypothesis
beyond the model data) and `singleRail_objectivity` (regime theorem), plus
`singleRail_objectivity_uniform` (regime discharged at the uniform record) and the
Gibbs-corrected all-regime single-rail bound. On the general-N Shannon-pinned
broadcast setup, all of `hsys`, `hAL`, `hcap`, `hne` are discharged
(`casBroadcastH_arakiLieb` / `_cap` / `_ne` / `_redundancy`, appended to
`DiagonalEntropy.lean`).

**It can fail, inside the model.** `singleRail_dilute_breaks`: N single-rail carriers
on the fundamental of a length-R chord, record occupation q = e⁻⁴⁰, every field of
the model satisfied — and the objectivity conclusion is FALSE
(N·H(p) ≥ 40q·N > 4π²q·N = 2·2πR·E). `dualRail_dilute_holds`: the same geometry and
the same record, dual-rail, holds. `dualRail_leak_breaks`: resonators of length 100R
(not inside the region) break it. The load-bearing physics is the every-state
1/ℓ energy floor, not a choice of R or E.

**What it does not show, stated as theorems.** `dualRail_geometry_not_binding`:
on this instance the trivial count R_δ ≤ N already implies the conclusion, so the
witness proves the six premises JOINTLY SATISFIABLE in a physical model, not that
the geometric bound is sharp. The accounting is vacuum-subtracted excitation energy
(no rest mass — that would be the vacuous escape); the 1-D Dirichlet Casimir energy
−π/(24ℓ) is absorbed by the margin, and the build agent turned that sentence into
theorems (`hBek_dualRail_casimir`, `hBek_singleRail_uniform_casimir`). Fragment k of
the setup is resonator k by the shared index `Fin N` only: the setup carries no
Hamiltonian and no fragment marginals (oracle-level witness depth, as every
existing instance). 1-D reduction.

**Verification before merge (three lenses, all findings in `META/s912-region-capacity-landing/`).**

- **Kernel (SOUND).** 72/72 new names print `[propext, Classical.choice, Quot.sound]` in
  the root environment. An environment walk of 230 constants found no axiom, opaque,
  `implemented_by` or `extern`.
- **Mutation (kernel).** The headline proof fails on every mutant.
  - At radius R/100 the conclusion is kernel-proved FALSE.
  - Two suggested "mutants" were TRUE strengthenings: dropping the factor 2, and R → R/10.
    The headline has a ≈ 28× margin, which is what the not-binding disclosure says, so
    those two are not falsity controls.
  - `hreg` and `ℓ ≤ 2R` are kernel-proved load-bearing: a leak control on the same
    carriers holds at radius 50R and fails at R.
- **Integration: one real break.** DirichletBox's whole-library `import Mathlib` would
  have been the 51st nuclear import against the ratcheted baseline of 50, turning
  `make imports` red. It was narrowed to three modules.
- **Physics honesty.** Three items needed fixing:
  1. The plan's "documented only" escape routes were missing from every file. Now
     documented: slow light, Neumann/periodic zero modes, meandered and lumped lines, and
     species at d ≈ 1.9·10⁴.
  2. `hreg` was described as "not hBek in disguise". The verifier kernel-proved it is hBek
     on the worst-case (diameter) array. This is now the theorem
     `singleRail_hBek_all_iff_regime`: for N ≥ 1, hBek holds for every single-rail array
     in the region iff `H p ≤ π²·p₁`.
  3. The target theorem's comment said "DERIVED" and did not mention the regime or that
     confinement alone does not imply the premise. Both the comment and the
     BekensteinBound narrative now name `singleRail_dilute_breaks`.

  Nits fixed:
  - "every state" now reads "every state of the one-quantum code space";
  - "no physics hypothesis" now reads "no hypothesis beyond the model data";
  - "straight segment" in place of "segment";
  - the system state and the fragment marginal are now distinguished;
  - the leak control now claims only that SOME length bound is load-bearing (≈ 42× slack);
  - the Gibbs correction is now called a constant entropy allowance in the dilute regime;
  - guards were added for `diluteDist_not_regime`, `gibbs_correction_small` and
    `casBroadcastH_minSufficientFraction`.

### Infrastructure

- **Activity-log chronology restored** (`f6011834f`). The s911 merge union-merged
  the date-less activity log with this line's lines before the Mac seat's, and the
  s911 close-out read the Mac seat's 09:27 `session_start` as its own window. After
  rotation the region spanned the archive and the live file; reordered across both
  and split back at the same boundary, same multiset of lines.
- **Meta-review contract check** (`cbc2d3771`). `prop-2026-09-26-001` FAILED contract
  adherence on a level-4 "force push" marker with no evidence attached. No force push
  happened: the matches were commit prose ("syncs again *without* a force-push"; a
  description of `sync-sourcehut.sh`'s lease-protected push). Negated mentions are
  now skipped and every hit names its commit and line. The proposal stays open for
  Mischa with that evidence.
- **Plain-language guard at use time** (`a90278ccb`). The gloss rule for live-feed
  events had been broken in s848, s849, s904 and s911 by sessions holding a memory
  note that said not to. A PreToolUse hook now blocks a typed `emit.sh` of a
  gloss-required type without `--plg-conf`; it blocked its first live test.
- **Koans** (`4e6acc2be`). Seven koans distilled from heartbeats 332–670 (339
  undistilled hours) into `Claude.Nature.md`, with all 85 cited heartbeats reopened,
  36 quotes checked verbatim and seven overstatements corrected.

## What we advanced but didn't complete

**Unbounded calculus at Borel grade: scoped, not landed** (`META/s912-unbounded-scope/PLAN.md`,
five agents, all probes green and pure kernel, with mutants that fail).

The s911 journal called this a construction. It is mostly a **port plus four
identifications**. The truncation argument already exists in full at the all-sets grade
(s902, SpectralMeasure.lean ~3700–4235). Its symbol helpers never mention E, so they are
reused unchanged. Probes kernel-checked:
- the operator-form spectral theorem `T = unbOperatorB E idℂ` under RepresentsBW;
- self-adjointness of the calculus for every BorelPVM and real f (the item s902 left
  open), which also transfers to all-sets grade;
- the bijection BorelPVM ≃ self-adjoint operators;
- the clamp bridge `clampedIntegralUnbounded = pvmUnbOperator`, which identifies the two
  all-sets unbounded calculi that nothing had related.

The scouts also found a second bounded Borel-grade spelling, `integralBoundedB`, never
identified with `offDiagOpB`. The identification closes in ~20 lines.

The acceptance gate for landing: the new spelling is born identified. `unbOperatorB`,
`pvmUnbOperator_eq_unbOperatorB` and `clampedIntegralUnbounded_eq_pvmUnbOperator` land
in ONE commit.

It retires no axiom. The skeptic's grade rule: an ∃-all-sets conclusion blocks (e.g.
`spectralPVM_exists_axiom`); a ∀-all-sets hypothesis transfers down. That makes
`mathlib_debt_spectralMeasure_vanishes_off_spectrum` dischargeable at its own statement
after one more brick, a Borel-grade support lemma. That brick is reasoned, not probed.

The skeptic also found a stated reason weaker than its conclusion. The s336 postmortem
says group-from-generator uniqueness "is itself essentially Stone's theorem". It is
elementary: d/dt‖U(t)x − V(t)x‖² = 0 on D(A).

## What worked / what didn't

- **A plan with its skeleton already compiled** turned a ~1,700-line landing into one
  build agent's afternoon: the design panel's `plan_skeleton.lean` was green before
  the landing began.
- **The build agent found a false sentence by using the code.** The judges' "the only
  X ≤ bekensteinBound instance in the tree is ObjectivityBound:652" is false
  tree-wide — `BekensteinTest.lean` proves `bekensteinHawkingEntropy M ≤
  bekensteinBound (2M) M`. The claim that survives is narrower: no instance of the
  *objectivity* theorem existed.
- **The session SVG first rendered wrong.** It placed "objectivity bound fires" next to
  the failing dilute branch. Rendering caught it; the fixed picture attaches the
  success to the dual-rail branch and prints the failing inequality beside the
  dilute one.
- **Didn't:** my divergence check at the start of s911 read an unfetched ref; fixed in
  memory with the fetch inside the check.

## Proof patterns discovered

- **Derive a premise by an every-state floor, then show the floor is load-bearing
  with a contrast pair.** Put the same geometry and the same record into two
  encodings, one with a per-state energy floor (dual-rail) and one without
  (single-rail); prove the conclusion for the first and its negation for the second.
  The pair shows what the derivation rests on better than either theorem alone.
- **State the non-binding disclosure as a theorem.** When a witness only shows
  premises are jointly satisfiable, prove the inequality that makes the geometric
  bound redundant on that instance (`dualRail_geometry_not_binding`), so the claim
  cannot be read as sharpness.
- **Test "not X in disguise" at the worst case.** A hypothesis that shares no
  variable with a premise can still be that premise with a quantifier taken at its
  extreme. Instantiate the premise on the weakest admissible object (here, diameter
  carriers at ω = π/(2R)) and try to prove the hypothesis from it. If that works, state
  the equivalence as a theorem (`singleRail_hBek_all_iff_regime`) and call the result a
  restatement.
- **Wronskian invariants instead of a variational inequality** for an eigenmode
  frequency floor: `f'(x)² + k² f(x)²` is constant, so f vanishing at both ends of
  [0, L] forces sin(kL) = 0 and |k| ≥ π/L.

## Difficulty calibration

- Region-capacity witness: rated HARD (s909), MEDIUM after the s911 design panel
  (cavity route with a stated premise); actually MEDIUM-EASY to land, because the
  premise became a theorem (Wronskian) and ~730 lines were green in advance. About
  1,700 lines including module headers, NARRATIVE and guards.
- `dirichlet_mode_wavenumber_ge`: expected to need Wirtinger (200–350 lines);
  actually ~110 lines by Wronskian invariants.
- `singleRail_uniform_geometry_not_binding`: two kernel refusals on my own first
  arithmetic (a dropped factor of 2), both caught by `field_simp` leaving `2 = 1`.

## Literature

**Bekenstein bound.** J. D. Bekenstein, "Universal upper bound on the entropy-to-energy
ratio for bounded systems," *Phys. Rev. D* 23, 287 (1981). Bekenstein's E includes rest
mass; we deliberately use only vacuum-subtracted excitation energy, so the derived
inequality is stronger than the one his bound needs. The low-occupation and species
failures of the naive form are the standard objections; H. Casini, "Relative entropy and
the Bekenstein bound," *Class. Quantum Grav.* 25, 205021 (2008), resolves them with
vacuum-subtracted entropy and energy. Our Gibbs-corrected bound uses β = 2πR as a
variational input by analogy with the Bisognano–Wichmann modular temperature
(J. J. Bisognano and E. H. Wichmann, *J. Math. Phys.* 16, 985 (1975)); it does not
derive Casini's modular Hamiltonian.

**Dual-rail encoding.** I. L. Chuang and Y. Yamamoto, "Simple quantum computer,"
*Phys. Rev. A* 52, 3489 (1995); E. Knill, R. Laflamme and G. J. Milburn, "A scheme for
efficient quantum computation with linear optics," *Nature* 409, 46 (2001).

**Quantum Darwinism.** W. H. Zurek, "Quantum Darwinism," *Nature Physics* 5, 181 (2009).

## Formalization insights

**(a) What Lean forced.** The setup has no energy, no Hamiltonian and no fragment
marginals, so "the environment's energy" had to become a separate, computed object tied
to the setup only through its index type and the one field it does expose
(`ρ_S = diag p`, by `rfl`). Any statement of the form "the environment fits the region"
is a statement about a *pair* (setup, embedding), and the pair's link is exactly as
strong as what the setup exposes. The type system made the witness-depth caveat
unavoidable rather than a footnote.

**(b) What was surprising.** The most informative theorem is a negative one. The
single-rail dilute counterexample says the naive geometric form is not a law for weakly
excited gapped modes — entropy per unit energy grows like ln(1/q)/ω — while the
dual-rail encoding of the same bit never has that problem. Whether a copy of a fact can
be written into a region depends on how the copy is encoded, not only on how much it
says.

## In plain language

Imagine trying to write the same one-bit fact onto many little strings stretched inside
a ball. Each string can only vibrate at notes whose wavelength fits inside the ball, so
the lowest note has a minimum pitch, and a minimum energy. If every copy is written as
"which of two notes is ringing," some note is always ringing, so every copy costs at
least that minimum energy — and the total energy is then always enough to pay the
region's information bill, however big the ball. If instead a copy is written as
"ringing or silent" and the fact is almost always "silent," the copies cost almost
nothing, and the bill cannot be paid. The theorem proves both halves.

Analogy confidence: 84/100

## How this connects to the mass gap

The mass gap is the statement that the lowest excitation above the vacuum costs a
positive amount of energy. This session's load-bearing inequality is a finite,
one-dimensional instance of exactly that kind of fact: a Dirichlet resonator of length ℓ
has a spectral gap π/ℓ above its vacuum, proved from the field equation. The objectivity
witness shows how such a gap turns into an information statement — a gapped carrier
cannot store a bit for free. For Yang–Mills the analogous gap is the open problem; here
it is a Wronskian identity. The construction also exercises the path the charter needs:
spectral data proved from an equation of motion, an energy computed as a trace, and a
bound whose premise is derived rather than assumed.

## What should happen next

1. **Scope the Borel-grade Stone forward port and group uniqueness proof.**
   The spectral-support axiom has now been retired at its original type in the
   September 27 support continuation below.
   The bounded and unbounded calculi now supply the operators; the exponential group's
   generator identification and uniqueness remain unproved steps, not retired axioms.
2. **Revise the objectivity-geometry paper's non-claim 3** (Papers/objectivity-geometry/index.html
   383–388 and its dashboard mirror). It must carry the new witness AND the counter-model:
   confinement alone does not imply hBek (`singleRail_dilute_breaks`).

### Previous predictions

- s911: "Region-capacity witness, cavity route: MEDIUM, 250–400 lines, key risk that the
  judges rule the confinement premise too close to hBek itself." Actual: the judges
  replaced the stated premise by a theorem (Wronskian) and a named regime condition on
  the record alone; landed at ~1,700 lines including headers, verified.
- s911: "Unbounded Borel-grade calculus: HARD, multi-session." Scoped this session; see
  above.

### Predictions for next session

- Borel-grade unbounded calculus, Units 0–3: MEDIUM. Lines: ~1,000–1,100 in one leaf
  plus a 30-line move. The key risk is not proof search but elaboration drift on renaming,
  and import placement (the leaf must stay below StonesTheorem).
- vanishes_off_spectrum support lemma: MEDIUM-HARD, 150–300 lines. It is unprobed, and the
  Lindelöf cover step is the unknown.

## Open questions

- Is there an instance in which the geometric bound actually *binds* — a multi-bit
  system with S(ρ_S) > 2L/(1−δ) — and can it be built at the same oracle depth?
- Faber–Krahn / Dirichlet domain monotonicity would give the 3-D floor π²/R² and double
  the margin. Is that the next honest step, or does the 1-D reduction already carry the
  whole content of the witness?

---

## Sorry status changes

No sorry opened or closed. New declarations are sorry-free and pure kernel, guarded in
the root.

## Session audit (22 dimensions)

From the session-start briefing: see `.session-briefing.md`. Manual observations: the
activity-log chronology and the meta-review contract check were repaired this session.

## Files modified

(Auto-generated by stub script — git diff stat for .lean files)

## Activity log highlights

(Auto-generated by stub script — highlight events from activity log)

## Dashboard audit continuation — 2026-09-27

Resuming the dashboard audit closed the remaining build-status telemetry issue.
The old `session-vitals.py` accepted a compiled trace as evidence of a clean
whole-library build and parsed legacy status text by substring. That could hide
a newer failure or interrupted invocation. The reader now uses the canonical
wrapper's completion sidecar and verified full-build stamp. Changed Lean source,
the root import file, toolchain, Lake configuration or package manifest make the
old verification unknown; a newer nonzero exit reports broken. A targeted
success cannot create or refresh a whole-library certificate. The reported age
belongs to the full-build stamp.

Thirteen focused tests pass, including the prior open-count regressions. The
new evidence tests were observed failing before the repair. Independent review
found no actionable issues. The complete `make test` umbrella passes on this
session's source after generating the normally untracked `heartbeats.json` and
making the already-installed test/dashboard JavaScript dependencies available.
Initial fresh-worktree runs stopped on those missing prerequisites; no failed
assertion was suppressed. No Lean source or theorem claim changed, and no new
Lean build is claimed by this continuation.

The public atlas was independently observed at `8ffaf3cc792c`, source commit
`93871365e95fe721ca68badb823ccc74be14ed03`, with 447 modules and 11,645
declarations. The Mac's main checkout was 23 commits behind and carried
uncommitted portability work. The fix was therefore isolated on the latest
source rather than publishing that older checkout's metrics. Live-feed updates
reported the evidence and this scope decision.

In plain language: an inspection sticker belongs to the last inspection of the
whole machine. A later failed inspection invalidates it, and testing one part
does not renew it. Analogy confidence: 96/100. The remaining limitation is that
this reader has timestamps, not a complete content inventory: it cannot recover
deleted-file history or discover failure logs redirected away from the
canonical wrapper path. Telemetry-producing seats receive the repair when they
update to this source revision; the newer public atlas data is preserved.


## Borel calculus landing continuation — 2026-09-27

The approved unbounded-calculus plan's Units 0–3 are now implemented together.
`integralBoundedB_eq_offDiagOpB` identifies the two bounded constructions on
their common class. The new `BorelGradeUnbounded.lean` constructs the operator
on its genuine square-integrability domain, proves full self-adjointness for
real measurable symbols, and gives the operator-form spectral theorem and
`spectral_correspondenceB`. Both state arguments in the off-diagonal identity
retain their domain hypotheses.

The new operator arrives identified with the all-sets truncation construction,
the clamp construction, and the concrete maximal diagonal operator. The Fatou
helper moved below Stone without changing its name or statement. Its energy
step now uses the clamp isometry and scalar-measure identification, avoiding
an import cycle. The diagonal natural-number symbol is an explicit model
with proper domain; the Dirac +1/-1 controls distinguish operators whose
squared norms alone would hide the sign. No axiom was retired, no sorry was
added or closed, and no published Stone signature was weakened.

**Validation:** the targeted build passed at 2,973 jobs. The full build passed
at 8,759 jobs with wrapper exit 0. Root linting found zero errors in 12,962
declarations plus 14,547 generated declarations, with all six linters passing.
Headline proofs have both leaf and whole-environment purity guards. All four
original control proofs compiled; all four planted mutants failed for proof
reasons (swapped polarization slots, two sign flips, and a halved clamp bound).
The regression test umbrella passed. All 448 source modules have current
compiler metadata: zero stale or missing ileans. Reproduction instructions and
the exact control generator are in `META/s912-unbounded-scope/landing-controls/`.

Independent review found no blocking issue. Initial compilation exposed only
a missing type-variable scope and explicit consumer import; these were fixed
before the successful builds. The preexisting session-912 upward import from
RegionCapacity to DirichletBox was recorded as one explained placement debt,
with the gate unchanged and its positive/negative self-tests passing. The
resonator module depends only on Mathlib and Util; no physics assumption was
introduced to satisfy the information-capacity conclusion.

The source refresh retains the honest header cohort: 649 done, 7 live open,
32 permanent, with the one orphan separately accounted for. Declaration growth
is not counted as an admission closure. The fresh kernel census and Atlas are
regenerated before publication; their live hashes and source revision are
checked by the publication gates.

The telemetry fix from `1f52934cd` was adopted in the Mac checkout in exactly
two previously clean files; its 13 regression tests pass and the old full-build
certificate keeps its real age. No stale canonical-checkout vitals were sent.
The Linux telemetry producer could not be reached: its Tailscale peer was
offline, last seen 2026-09-23T13:14:06.1Z. Its code adoption remains unverified.
Local network settings were restored. The verified proof build lives in an
isolated checkout, preserving the canonical checkout's pending portability
work; close-out stages only the isolated task's files.

**What remains:** the Borel-grade Stone forward construction and uniqueness
of a group from its generator, spectral support on resolvent bands, and any
public-signature simplification remain separate work. The new calculus is
prerequisite mathematics for those steps, not a proof that they are finished.

In plain language: finite-cutoff filters converge to a filter that can have
unlimited gain, but only for states whose output still has finite norm. The
proof identifies the exact same allowable states and outputs across the old
and new recipes, including the full adjoint domain. Analogy confidence: 96/100;
the analogy does not represent the measure-theoretic limit arguments.

The replay follow-up found operational defects: the checker used eight workers
independently of Lean's thread limit, the wrapper returned success on error,
and GNU-only fingerprint commands omitted evidence on macOS. The isolated
wrapper now defaults to one worker, fingerprints split artifacts portably,
and fails full-mode gates for fresh or cached errors. Thirty fake-checker
regressions cover these paths. The previously failing module passes serial
replay; the full-library result is recorded in the landing evidence.

**Final verification:** full serial kernel replay passed across all 449 modules
(exit 0), superseding the timeout and parallel file-loading failure. The final
fresh census and its self-tests pass: 20,699 scanned, 19,960 pure, 739 with
non-kernel dependencies; the new module contributes 60 pure and zero impure
censused declarations. Strict Atlas generation and the full test umbrella pass.
The replay uses Lean's own kernel; it is not an independent kernel implementation.


## Spectral-support retirement continuation — 2026-09-27

**Goal and result.** Prove the original support statement without adding a
measurability or nontriviality hypothesis. The former
`mathlib_debt_spectralMeasure_vanishes_off_spectrum` is now a theorem at exactly
its original public type. `bit_implies_it_unconditional`, its direct consumer,
now has only standard kernel axioms in its transitive dependency closure.
Its uniform-gap, rational-spectral approximation and support hypotheses stay
unchanged. This does not establish a physical mass gap.

**Construction.** `BorelSpectralSupport.lean` first proves domain membership and
bounded-calculus identification on bounded bands. The shifted output on a
band of radius ε has norm at most ε times the selected state's norm. The
bounded resolvent gives the reverse estimate; ε = 1 / (2 * (‖R‖ + 1)) forces
that state to vanish. Mathlib's scalar measure support lemmas extend local
zero bands to the interval. The existing representation tie identifies the
operator, and all-sets projection monotonicity handles arbitrary subsets.
No existence theorem for all-sets spectral measures is used or asserted.

**Verification and controls.** The targeted build passed at 2,942 jobs.
The number operator supplies a genuine unbounded positive model: projections
on every subset of `(0,1)` vanish. Its projection on `{1}` is independently
proved nonzero, preserving the interval boundary. Target and consumer purity
guards failed on the parent revision for exactly the named support axiom;
they pass after replacement. The entire regression umbrella passes.
An independent review found no blocking issue, statement weakening or cycle.
The full-library build, final census and publication results are recorded in
`META/spectral-support-retirement-2026-09-27/README.md` after verification.

**Honest counts.** Source stratification falls from 149 to 148 axioms (one
Level-2 assumption retired). The tracked-obligation header remains 649 done,
7 live open and 32 permanent, plus one separately reported orphan. No sorry
was closed or added; axiom retirement is a distinct kind of progress.

**What worked / did not.** Local band localization avoided constructing an
additional shifted unbounded operator. `Measure.measure_compl_support`
reused Mathlib's countable-cover argument rather than duplicating it.
Initial probes required explicit measurability annotations and indicator
case splits; no mathematical premise was weakened to repair elaboration.
A nearby stale explanation claiming closedness plus rational density supplies
rational spectral points was corrected to name the actual `hrat_in_spec`
hypothesis. The historical registry identifier remains for tooling continuity.

**Next.** The Borel-grade Stone forward construction and uniqueness of a group
from its generator remain open follow-on work. The Linux telemetry producer's
adoption remains unverified because it was offline at the preceding check;
this proof session does not claim a new remote check.

In plain language: a spectral filter aimed entirely outside the spectrum
selects no state. A narrow-band estimate and a bounded inverse leave zero as
the only possible output; measure support extends this across the interval.
Confidence: 97/100. The analogy omits the exact domain and limiting arguments.

**Final verification.** The full build completed 8,760 jobs with exit 0;
all six root linters passed. The positive controls compile and the deliberately
false half-radius mutant is rejected for proof reasons. The fresh closure
census and its ten hermetic fixtures pass: 20,706 declarations, 19,969 pure,
737 impure. Both the retired-support theorem and its consumer are pure.
The historical "genuine" classification is not a purity claim: its separate
report remains 458 pure, 91 impure and five unresolved out of 554.

The coverage scanner was also repaired to ignore Lean diagnostic strings,
using the same lexer as stratification. Nine regression cases pass. This
removes two false axiom entries, distinct from the one mathematical retirement;
the matrix and stratification now agree at 148. Dependency-based experimental
coverage is 59/148 (39.9%). The regression umbrella and relevant source/doc
gates pass. The fresh Atlas covers 449 modules and 11,711 declarations; binary
roundtrip passes, no compiled inputs are stale, and graph audit has zero errors.
Its manifest-size and matrix-versus-datum coverage warnings remain visible.

## Animated spectral-gap explainer — 2026-09-27

**Question.** How can the dashboard let a visitor experience the mathematical
surprise before asking them to read an operator-theory statement?

**Construction.** The standalone `/explain/spectral-gap` page reveals two
different infinite tails behind an identical finite compression, then lets
the reader explore a sufficient block-form inequality for a gap certificate.
Four explanation levels run from intuition to postgraduate assumptions.
Chapter and level links are shareable. Playback is opt-in, with manual
stepping, keyboard controls and reduced-motion support. The dashboard header,
Explore menu and welcome card make the page discoverable.

**Trust boundary.** The diagonal pair and certificate remain proposed Lean
formalizations. Changing the cutoff constructs a fresh pair. The illustrated
finite window is a basis compression, not the lowest N energy levels. Failure
of the sufficient inequality is inconclusive. The proved spectral-support
foundation does not by itself prove the converse from a form bound to a
spectral gap. No Lean declarations or proof counts change in this publication.
Heartbeat 672 records the reasoning and an explicit learning falsifier.

**Verification.** The pre-edit production dashboard smoke passed every hard
assertion, with its existing D3-blocked fallback warning. The production
page's build, browser and deployment evidence is recorded in
`META/spectral-gap-explainer-2026-09-27/VERIFICATION.md` as checks complete.

**Next.** Formalize the shared-domain diagonal counterexample and then the
certificate with genuine premises, including the vacuum decomposition and
nonzero excited-state witness. Only compiled declarations should become
new proof nodes or Atlas entries.

In plain language: two windows can show the same steps while the unseen
staircases have different bottoms. The second scene shows what an argument
about the entire staircase would need. Confidence: 94/100. The analogy omits
domains; the equations and postgraduate text supply the actual assumptions.

**Publication-path findings.** The dedicated heartbeat upload exposed a BSD
`mktemp` collision caused by suffixes after the random template. The three
publication scripts now use portable trailing-X templates, and the heartbeat
uploader stops if private auth-header creation fails. A second defect let
the shell's `unknown` default hide a verified clean build; the fallback now
checks build evidence and input freshness while preserving explicit failures.
Six prerequisite regression tests pass; the real checkout evaluates to clean.

## Reader-feedback revision — 2026-09-27

**Failure observed.** Mischa did not understand the explainer and could not
see the effect of changing its level. The original handler changed only a
text block below both diagrams. Live reproduction put that explanation at
2,191px in a 988px viewport: a successful text mutation was not a visible
teaching interaction. The prior checks were insufficient for that experience.

**Change.** Move the selected lesson before the plots and bring the selector
and lesson into view together. Introduce the lowest state, allowed energies
and a gap before the animation. Add three guided finite-window examples,
direct explanations of axes and stacked dots, worked certificate numbers,
and questions covering common misconceptions. Each level changes the lesson,
diagram headings and relevant labels; the beginner certificate explains its
energy-floor estimate without leading with a determinant.

**Verification.** All eight chapter/level combinations render distinct
lessons. At 320px, each selected lesson heading is visible and the page has
no horizontal overflow. Guided reveals, cutoff reset, keyboard interaction
and still-frame controls work. JavaScript checks and the dashboard build
pass; the browser has no script errors. Independent mathematical review
caught “smallest energy” overlooking the vacuum; the final text says
“smallest fully revealed positive energy.” The separate certificate example,
form-domain assumptions, outcome-versus-expectation distinction and proposed
formalization status remain explicit.

**Limit.** These checks establish behavior and visibility, not successful
learning. Heartbeat 673 records that distinction. No Lean source or proof
count changes. The standard production pipeline verifies publication.

In plain language: the page now explains what the map means before asking
the reader to navigate it, and changing the reading level changes the lesson
in front of them. Confidence: 96/100. A visible lesson can still be confusing;
only reader feedback can settle that.

---

## 2026-09-28 Mac continuation

The fresh-build continuation from remote source `b5dbc9c23` is recorded in
[the dated continuation journal](https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/codex/session-replay-strong-convergence/item/JOURNAL/mac-continuation-912-2026-09-28.md). It adds
strong bounded convergence for the Borel spectral calculus and repairs the
portable asynchronous replay launcher. The separate record preserves this
session's earlier proof and public-explainer history and reports build,
control and actual-replay evidence distinctly.

The next mathematical step is the Borel exponential group and its strong
continuity, followed by the generator and uniqueness arguments. This
continuation does not retire the Stone bijection axiom.

Validation: the final full build and the subsequent compiler-metadata rebuild
both passed (8760 jobs), as did the test umbrella, proof controls and strict
close-out guard. The metadata rebuild left zero stale or missing ileans.
The initial environment replay attempts were **NOT VERIFIED**: the bounded
900-second and 1800-second attempts timed out without producing a result
cache. No admission was retired or reclassified.

On the user's subsequent explicit full-replay request, an unrestricted
single-worker run completed with exit 0: **CLEAN, all 450 modules** at
`2026-09-28T22:37:26Z`. The before/after artifact fingerprints matched and
the subsequent cache lookup confirmed unchanged artifacts. The complete
receipt is `META/session-912-continuation/full-replay.json`. This uses Lean's
own kernel, with imported dependencies and existing axioms still trusted;
it does not rerun native-decision computations or change proof trust grades.

---

## Merge note — 2026-10-05 (Claude Fable, Linux seat)

Added when the Linux seat's line and the Mac seat's line were merged (merge commit of
2026-10-05; the merge work began on 2026-10-04). The merge changed nothing above this
note. Lines 1–610 are this journal as the Mac seat published it (sourcehut/main `39e63df19`). The "2026-09-28 Mac continuation" section was
appended by the Mac seat on its branch `codex/session-replay-strong-convergence`
(tip `d9a7e1e9b`), which never reached the Mac seat's main line; it is placed where that
branch put it. The journal it links to is now in this repository as
`JOURNAL/mac-continuation-912-2026-09-28.md`.

**Who wrote what.** The Linux seat wrote this journal and closed session 912 with it on
2026-09-25 (commit `93871365e`): the text from the title through "Activity log
highlights". The Mac seat appended the five sections dated 2026-09-27. In two of those
commits it also rewrote items 1–2 of "What should happen next" in the closed part:
`6f4e0e1d2` (2026-09-27 13:46 −06:00) removed item 1 and added the Stone item below the
support-probe item; `32aa06acd` (2026-09-27 18:15 −06:00) removed the support-probe item and renumbered item 3
to 2. The Mac seat's wording stands above. As session 912 closed it, the list read:

> 1. **Land the Borel-grade unbounded calculus, Units 0–3 of `META/s912-unbounded-scope/PLAN.md`.**
>    New leaf `BorelGradeUnbounded.lean`, importing BorelGradeCalculus + SpectralUniqueness.
>    Place it below StonesTheorem, and move the Fatou half of the clamp domain down from
>    StonesTheorem. Units 1–3 go in one commit so `unbOperatorB` is born identified with
>    `pvmUnbOperator` and the clamp calculus. Re-run the probes after a full build first;
>    use `lake build` in a worktree for the two-file change.
> 2. **Probe the Borel-grade support lemma** (resolvent point ⇒ E(band) = 0) before claiming
>    that `mathlib_debt_spectralMeasure_vanishes_off_spectrum` can be discharged.
> 3. **Revise the objectivity-geometry paper's non-claim 3** (Papers/objectivity-geometry/index.html
>    383–388 and its dashboard mirror). It must carry the new witness AND the counter-model:
>    confinement alone does not imply hBek (`singleRail_dilute_breaks`).

Items 1 and 2 (eight lines) are what the Mac seat replaced. Item 3 is the present item 2;
its first line is the ninth changed line, and only its number changed.

**What became of these items, by commit date.** Neither line contained the other's commits
when these were made; the Linux seat first fetched the Mac seat's 2026-09-27 commits on
2026-09-29 at 11:34 −06:00, after its own last commit.

- Item 1, the unbounded Borel calculus: Linux seat `000be0c94` (2026-09-25); Mac seat
  `6f4e0e1d2` (2026-09-27, "Borel calculus landing continuation" above).
- Item 2, spectral support: Mac seat `32aa06acd` (2026-09-27, "Spectral-support retirement
  continuation" above); Linux seat `460a785f1` (2026-09-29).
- Item 3, the paper revision: Linux seat `9639d6d50` (2026-09-25).
- The Stone item the Mac seat wrote in their place: Linux seat `b17079352` (2026-09-29);
  Mac seat `68b72f3cb` (2026-10-03) and `3af4a3c40` (2026-10-04).

**Numbers.** Heartbeats 672 and 673 named in the 2026-09-27 sections are the Mac seat's
and keep those numbers. The Linux seat's work after this session was labelled s913 while
it was open; it is session 917, and its two heartbeats are 680 and 681. The four
heartbeats of the 2026-09-28 branch are 682 to 685. The map is recorded in
`META/s913-mac-merge/MERGE-RECORD.md`.
