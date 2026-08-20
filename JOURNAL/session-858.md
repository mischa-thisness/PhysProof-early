# Session 858 — 2026-08-20

**Auto-generated:** no

**Two seats.** The QD/CAS arc runs in parallel in
`Foundations/QuantumDarwinism/` (+ the `PhysProof.lean` root-import line);
this journal covers the Geometry/instrument seat only. Claims exchanged and
acknowledged in both directions before either seat started.

## Goal

The 858 narrative's build-on list, items 1–3: the `Subgroup` packaging
(s857's own named next brick), the mode-b triage of the gate-held witnesses,
and — the one worth the most — *verify* the 856 endpoint-rest record rather
than read it.

**Outcome:** all three. The packaging landed; the triage produced a join
rather than a list, and the join is the session's real finding; and the
record verified true, after my verification probe itself came back wrong.

## What we proved

### The subgroup packaging

`PhysProof/Geometry/FiberBundle/UnitaryBundleLift.lean`, §SubgroupPackaging.
`restTransportSubgroup : Subgroup (unitary 𝔸)` plus three membership
bridges, all pure kernel.

No new mathematics — every field is one of s857's theorems. What changes is
what can be *said*: the second probe, *"the closure of any set of transports
is contained in the transports,"* could not be spelled before the object
existed, because there was nothing for `Subgroup.closure` to be taken in.

**Two joints where a rushed version goes wrong**, both written into the
section prose because I nearly took both:

1. **The multiplication order flips.** `Subgroup.mul_mem'` wants `a * b ∈ S`
   from `ha, hb`; `mul_mem_restTransport hu hv` gives `v * u`, because
   `transport_comp` (s854) composes first-then-second into *second × first*.
   Backwards still typechecks against a **symmetric** statement — and this
   one is not symmetric, the algebra is noncommutative.
2. **Inversion is `star`, and that is a theorem.** `Unitary.star_eq_inv`
   plus `star_mem_restTransport`, which needs no unitarity premise because
   `restTransport_mem_unitary` derives it from membership. The subgroup
   therefore carries no side conditions at all.

Full build clean: 10711 declarations.

## The mode-b triage — the finding is a join, not a list

The last three narratives asked for this. The output that matters:

| | count |
|---|---:|
| mode-b gate-held findings | 24 |
| …classified **`genuine`** in the honest count | **12** |
| …not tracked in `.sorry-db` at all | 12 |

**Four of the twelve have docstrings saying they carry no content.** The
sharpest is `yang_mills_continuum_limit_unconditional`, written at s248:

> *"This is the existential-inhabitation form, not the Yang-Mills content…
> inhabitation reduces to '∃ positive real converging to itself'…
> Strengthening would require tying `gapAtSpacing` to a Wilson-action
> plaquette expectation, not an arbitrary function."*

It has been inside the headline 577 for six hundred and ten sessions.

**Why nothing catches them.** All four honest-count detectors ask *how a
proof closes* — repackaged hypotheses, axiom dispatch, `exfalso`, a `True`
conclusion. None asks *whether the statement could have failed*, which is the
rung-1 question s855 made precise on `latticeGap`. `vacuous` is defined for
`True`-conclusions and definitional `rfl`; these are neither, so they land in
`genuine` **by residue**. Structurally this is
`refuted_axiom_has_no_bucket` (s826) one storey up: there the tree knew an
axiom was refuted and no detector cared; here the *author* wrote the
confession into the docstring, and no detector reads docstrings.

Verdicts on all 24 are in `META/mode-b-triage-s858.md`: **9 correct**
(constant is the intended witness — the Yarotsky constant-polynomial base
case, the empty-window branch, the awareness marker flags, and the four
`GrandUnification` admissibility witnesses my own s856 Clay repair
introduced), **4 disclosed by design** (statement-audit modules named for
what they do), **7 genuinely weak**.

**Calibration flag, recorded not acted on:** those four GrandUnification hits
are rated `high` because they match the numeral pattern, while the identical
argument that graded `constant-identifier-witness` as `medium` in s856
applies to them. Severity is tracking the pattern, not the risk.

`prop-2026-08-20-002` filed: add an `inhabitation-only` proof-kind beside
`vacuous`. Reclassification is an AUTONOMY level-3 taxonomy change, so it is
proposed, not taken — and the measurement stands whichever way it goes.

## The record verified — and the probe was wrong first

The narrative asked me to *execute* the s857 claim that endpoint-rest was
answered pre-session. Run against the **built environment**, not the source:
`RestsAtEnds`, `restsAtEnds_reverse`, `seam_agree_of_restsAtEnds`,
`matrixLift_concat_Icc` and `concatCoeff_eqOn_left` all resolve with the
claimed signatures, and a composition example typechecks. Specifically
`matrixLift_concat_Icc` really does take `hseam : A₁ T₁ = A₂ 0` as its only
extra premise, and `seam_agree_of_restsAtEnds` really does supply it — the
exact claim the s856 commit made. **Record-execution ledger: 4 false, 3 true.**

**And my probe came back wrong first.** It used `open Namespace in` before a
block of `#check`s — which scopes to the *next command only* — so three of
five names read as unknown and, for a moment, the record looked false.
Seventh member of the evaluation-order family in six sessions. Fixed with a
plain `open`.

## What worked / what didn't

**Worked — the narrative's instinct to distrust an "answered".** It was
right to ask, even though the answer was yes, because the *cost of asking*
was four minutes and the cost of a false record is sessions.

**Worked — writing the two joints into the prose while taking them.** Both
were places where the wrong choice compiles.

**Didn't work — my verification probe, in the usual family.** The instrument
was wrong before the subject was. That is now so reliable it should be the
default hypothesis when a check disagrees with a record.

**Declined — the ranked #1, seventh consecutive session.** Logged with the
reason, staleness clock deliberately not reset.

## Proof patterns discovered

**A residue is a quantity with no second source, by construction.** `genuine`
is what's left after four detectors decline to object. Four sessions of
building instruments that check whether a *number* has a partner, and the
thing that needed one was a *verdict*.

**When a check disagrees with a record, suspect the check first.** Seven
instances in six sessions; zero counterexamples so far.

## Difficulty calibration

| Target | Predicted | Actual |
|---|---|---|
| the Subgroup packaging | "bounded subtype plumbing" | held — one elaboration error (a `Set` coercion before `𝔸` was known) |
| the mode-b triage | "24 sites to read, a morning" | the reading was fast; the *join* was the work, and it wasn't in the plan |
| verifying the record | "four minutes" | held, plus four more for my own broken probe |

## Literature

- **Subgroups of the unitary group as holonomy carriers.** The classical
  statement that holonomy is a Lie subgroup of the structure group is the
  target this packaging is a prerequisite for; the interval-base caveat from
  s857 still applies.
  [Kobayashi & Nomizu I §II.4](https://doi.org/10.1002/9781118165584)
- **Inhabitation vs. content in formalized statements.** The distinction the
  triage turns on — a proposition that is true but admits no failing input —
  is the falsifiability criterion applied to a formal statement.
  [Popper, *Logik der Forschung* §6](https://doi.org/10.4324/9780203994627)

## In plain language

A library catalogue that records, for every book, how it was bound — sewn,
glued, stapled — and never whether it has any pages. Twelve books in the
"properly bound" section turn out to be blank, and four of them have a note
on the flyleaf, in the author's own hand, saying so. The catalogue was never
wrong about the binding. It was answering a different question than the one
readers were using it to answer.

*(analogy confidence 90/100 — "blank" overstates it: an inhabitation-only
theorem is *true*, just unfalsifiable, which is more like a book of blank
pages that has been correctly certified as a book.)*

## How this connects to the mass gap

`yang_mills_continuum_limit_unconditional` is on the Clay road and is the
**third** member of the rung-1 class — after `uv_stability` and
`latticeGapSurvivesContinuumLimit_unconditional`, both of which received the
`statement-bug` tag in s856. All three say the same thing: the statement
quantifies over arbitrary data where the physics requires *defined* data.
The difference is that this one is closed and classified `genuine`, so it
contributes to the headline while the other two sit visibly open.

## What should happen next

1. **`prop-2026-08-20-002`** — the `inhabitation-only` bucket. Blocked on
   decision, not work.
2. **Tag `yang_mills_continuum_limit_unconditional`** alongside its two
   siblings, whichever way the taxonomy goes — the three are one class.
3. **The three `PregeometryTarget` capstones** are the cheapest real repair
   (each has a named honest strengthening, none is on the Clay road).

## Sorry status changes

None. Open 7 (+1 orphaned), permanent 26, done 677.

## Session audit

- Full build clean: 10711 declarations, six linters green.
- New declarations carry `assert_no_sorry` + `assert_pure_kernel`.
- Endpoint-rest record verified against the built environment, not the source.
- Peer-seat claims acknowledged; no path overlap.

## Files modified

| File | Change |
|---|---|
| `PhysProof/Geometry/FiberBundle/UnitaryBundleLift.lean` | +§SubgroupPackaging: 1 def, 3 bridges, 2 probes, guards |
| `META/mode-b-triage-s858.md` | NEW — verdicts on all 24, and the join |
| `.proposals.json` | `prop-2026-08-20-002` |
| `heartbeats.md` | heartbeat 584 |

---

# Part 2 — Seat 2: QD Tier 3 (synergy counterexample + the computed entropy)

## Goal

The s856 close-out's queued next steps, all three: the synergy
counterexample (the CAS memo's breaking point 2 witnessed from inside the
framework), the `DensityOperator.op_injective` promotion, and the first
computed von Neumann entropy of a named state via the diagonal bridge.
Plus one data item (the gap-gene uncertainty) and the imports narrowing
this seat owed the new ratchet.

**Outcome:** all landed sorry-free — 5 commits, ~30 new pure-kernel
theorems and witnesses — after both worktree agents were REAPED mid-task
and their work replayed from salvage reports.

## What we proved

- `vonNeumannEntropy_mixedQubit : vonNeumannEntropy mixedQubit =
  Real.log 2` (`DiagonalEntropy.lean` Part V) — the tree's FIRST computed
  von Neumann entropy of a named state. Route: `mixedQubit_eq_diagonal`
  identifies `mixedQubit` with `diagonalDensityOperator uniformTwo` via
  the promoted `DensityOperator.op_injective` + `LinearMap.ext` + one
  `change` to `((2⁻¹:ℝ):ℂ) * x i = ((1/2:ℝ):ℂ) * x i` — the whole WithLp
  stack is defeq-transparent — then `vonNeumannEntropy_diagonal` +
  `H_uniformTwo` finish by rewriting. Kernel three axioms only.
  `broadcastQubitSetup_system_entropy` carries the value to the GHZ
  instance's oracle. Until this commit the tree knew only
  `0 < S(mixedQubit)`.
- `synergyBroadcastSetup` (`SynergyBroadcast.lean`, NEW, 400 LOC) — one
  macro-bit hidden in the PARITY of N agent records, at oracle level.
  Eight theorems, all pure-kernel: `synergy_I_proper` (I(S:F) = 0 at
  EVERY proper coalition — all-but-one included), `synergy_I_univ`,
  `synergy_no_plateau`, `synergy_minSufficientFraction = 1` (csInf dual
  of the broadcast argument: dichotomy univ-vs-proper), `synergy_redundancy
  = 1`, `synergy_not_pure (0 < N)`, `synergy_zero_violates_arakiLieb`,
  `synergy_arakiLieb`. With `casBroadcast_redundancy = N` the two
  witnesses bracket the classical range: all-redundancy vs all-synergy.
  The framework correctly reports ZERO robustness for a collective
  secret — it detects synergy-dominated emergence (Rosas et al. 2020)
  instead of misreporting it as objectivity.
- `synergyBroadcastZeroPure : PureGlobalState (synergyBroadcastSetup 0)`
  — the honest corner, found by statement verification BEFORE authoring:
  N = 0 genuinely admits purity (all three fields vacuous) while provably
  violating Araki–Lieb. The first draft of `synergy_not_pure` without
  `0 < N` was FALSE.

## What worked / what didn't

**Worked — agent death is cheap when the REPORT is rich.** Both worktree
agents were reaped mid-task (the `worktree_reaped_on_parent_exit` class;
zero commits survived). But the diagonal agent had validated its work
with a green targeted build BEFORE the reap and returned the exact
closing proofs; the synergy agent returned its completed
statement-verification findings (including the N = 0 purity corner that
would have sunk a naive draft). Replay in the main tree: the diagonal
recipe applied verbatim and built first try; the synergy file needed two
mechanical fixes (a renamed Mathlib lemma — `Finset.eq_empty_of_isEmpty`
replaces the removed `eq_empty_of_forall_not_mem` spelling — and two
`norm_num`s after goals `rw` had already closed).

**Worked — the fabrication-refusal rule, again, and deeper.** The
gap-gene "≈4.2 bits" in the CAS memo matches NO reachable primary
statement: the arXiv v1 full text (read directly as PDF) states
4.57 ± 0.02 (Gaussian average) and 4.97 ± 0.23 (direct); secondary
literature cites 4.3 for the published decoding map; PNAS/Cell/PubMed
are 403-blocked. Five candidate values across versions and methods — the
`Validation/` omission is now evidence-backed, memo updated.

**Worked — imports narrowed to the s854 measurement.** The two files the
ratchet baseline named as first candidates (`ClassicalBroadcast`,
`BroadcastCircuit`) dropped bare `import Mathlib` (their in-house chains
carry what they use); `SynergyBroadcast` was authored narrow from birth;
baseline 52 → 50 with the reason written in the file; `make imports`
green.

**Didn't work — Workflow worktrees under a long-lived session.** Both
isolation worktrees vanished mid-run with the parent session alive; the
reaping trigger is unidentified (possibly a peer close-out sweeping
`.claude/worktrees/`). Until diagnosed, worktree agents dispatched from
this seat should commit EARLY and treat the final full build as
re-runnable by the orchestrator.

## Proof patterns discovered

- **Salvage-first dispatch**: instruct agents to validate with a targeted
  build and put exact closing proofs in the REPORT before the full-build
  gate — the report then survives environment death and replays
  deterministically.
- **The verified-corner witness pattern**: when statement verification
  finds a hypothesis-free draft false at a degenerate parameter, land
  THREE artifacts — the guarded theorem, the explicit witness of the
  degenerate case, and the violation theorem explaining why the corner is
  unphysical (`synergy_not_pure` / `synergyBroadcastZeroPure` /
  `synergy_zero_violates_arakiLieb`).

## Formalization insights

**(a)** Mathlib's `IsSymmetric.eigenvalues` being choice-ordered means
"the entropy of a named diagonal-ish state" is never definitional — but
once the charpoly-multiset bridge exists, evaluating a SPECIFIC state
reduces to an operator identification, and `DensityOperator`'s
proposition-only fields make that identification one `op_injective` call.
The type system also priced the degenerate corner honestly:
`QDarwinismSetup` does not carry Araki–Lieb as a field, so an
unrealizable N = 0 profile typechecks AND admits a `PureGlobalState` —
the structure cannot see the violation, only a theorem can state it.

**(b)** The surprise is which direction the synergy witness cuts:
`redundancy = 1` is not a failure OF the framework but a correct verdict
BY it — the mutual-information bookkeeping distinguishes "every part
carries the whole" from "only the whole carries anything" with no new
machinery, which is exactly the distinction the emergence literature
(Rosas et al.) says naive objectivity measures blur. Wheeler's angle: an
"it" carried purely in correlations has no locally readable "bit", and
the count says so.

## In plain language

Two things got certified today. First, a committee that hides its verdict
in the XOR of everyone's slips: interview any member — or everyone but
one — and you learn exactly nothing; our ledger now proves such a
"collective secret" has redundancy one, no independent witnesses, the
honest opposite of yesterday's town where every citizen carries the whole
headline. Second, a thermometer upgrade: the tree's reference mystery box
(the maximally mixed qubit) could previously only be certified "warmer
than freezing" (entropy positive); it is now identified as the fair coin
and its temperature read exactly — log 2, the first entropy the tree has
ever computed rather than merely bounded.

Analogy confidence: 84/100
Breaks down where: the "slips" object in Lean is an entropy profile at
oracle level, not a distribution; and the thermometer's "reading" is an
operator identification plus a rewrite chain, not a measurement.

## Difficulty calibration

- `vonNeumannEntropy_mixedQubit`: rated EASY–MEDIUM (WithLp
  identification the risk), actually EASY — the defeq transparency held;
  one `change` + `norm_num` closed `mixedQubit_eq_diagonal`.
- `synergy_minSufficientFraction`: rated MEDIUM (the csInf dual), actually
  EASY–MEDIUM — the `casBroadcast_minSufficientFraction` plumbing
  transferred with the dichotomy swapped; `simp [div_self hN_pos.ne']`
  closed both cast corners.
- `synergy_not_pure`: rated TRIVIAL, actually MEDIUM — the unhypothesized
  draft was FALSE at N = 0; the verification pass (not the prover) caught
  it, and the honest form grew a witness and a violation theorem.
- `synergyBroadcastZeroPure`: unrated (born from the corner), actually
  EASY once `Finset.eq_empty_of_isEmpty` was found (the
  `eq_empty_of_forall_not_mem` spelling no longer exists).

## Sorry status changes

None. All new theorems entered sorry-free; open stays at 7 (+1 orphaned),
permanent 26. `make conditional-form`: done-counted stays 21.

## Files modified (seat 2)

| File | Change |
|---|---|
| `PhysProof/Foundations/QuantumDarwinism/SynergyBroadcast.lean` | NEW: the synergy counterexample (8 theorems + witness) |
| `PhysProof/Foundations/QuantumDarwinism/DiagonalEntropy.lean` | +Part V: uniformTwo, mixedQubit_eq_diagonal, vonNeumannEntropy_mixedQubit |
| `PhysProof/Foundations/QuantumDarwinism/DensityOperator.lean` | +op_injective (promoted) |
| `PhysProof/Foundations/QuantumDarwinism/BroadcastCircuit.lean` | op_injective moved out; imports narrowed; prose |
| `PhysProof/Foundations/QuantumDarwinism/ClassicalBroadcast.lean` | imports narrowed; two stale "never computed" claims retired |
| `PhysProof/Foundations/QuantumDarwinism/ObjectivityBound.lean` | two stale prose claims retired |
| `META/qd-cas-coarse-graining-2026-08-19.md` | gap-gene verification update (five-value spread) |
| `.imports-baseline`, `PhysProof.lean` | ratchet 52 → 50; root import |
