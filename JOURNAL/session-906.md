# Session 906 — 2026-09-19 — the instrument was in the wrong room

## Goal

The briefing carried no proof primary. All seven ranked targets were fatigued
walls and `.session-execution-plan.json` read `primary: null`, so the session
took the carry-forward instead: **step E of road-001**, the last unit of the
programme Mischa authorized in s826 — delete the kernel-refuted axiom
`weighted_stepFun_L2_convergence` and the construction built on it, and move
`make warrant-empty` to zero.

That is what the session did first. What it turned into was a session about
**instruments**: four separate cases where the thing doing the measuring was
wrong, or was pointed somewhere it could not see, and the measurement looked
fine anyway.

**Outcome:** road-001 unit U6 landed and `make warrant-empty` reads **0** —
zero carriers, zero actionable, zero headline contamination, over a census
regenerated after the deletion. `.refuted-axioms.json` `axioms[]` is now
**empty**: no kernel-refuted axiom is declared anywhere in the library, closing
a programme opened in s800. Two further road-001 units landed by a route nobody
had noticed, leaving that road with one open unit out of fifteen. A new road
opened and six of its seven units landed the same day, among them **weak Cauchy
interlacing in count form** — 861 lines, pure kernel, a theorem neither Mathlib
nor this project had — and then, on the strength of it, **Jacobi's theorem**:
the private axiom `countEigsBelow_eq_spectrum_count` is now proved with exactly
its own hypotheses and its declaration deleted, taking the library from 150
axioms to 149. Five instrument failures found and fixed, four of them by
running a control in its failing direction. The open-proposal queue went 9 → 5.
26 commits, all pushed to both remotes; full library build green at 8754 jobs.

## What we proved

### 1. road-001 U6 — the last refuted axiom is gone (commit `a44af0465`)

765 lines deleted from `PVMIntegration.lean`: the axiom itself, `integralBounded`
and its `_adjoint` / `_comp` / `_eq_pvmIntegralOp`, `stepApprox_convergence`, and
`cauchySeq_stepApprox_measurable_fixed`. Full build green at 8751 jobs.

The landed successor was already in the tree: the pure-kernel `pvmBorelOp` /
`pvmBorelOpB` calculus (s902), whose `pvmBorelOpB_isIndicatorCalculus` proves the
very predicate the refutation shows `integralBounded` fails.

**The refutation got stronger, not weaker.** `integralBounded_not_indicatorCalculus`
named the deleted definition and could not survive it. Restated as
`stepApproxLimit_not_indicatorCalculus`, it is now quantified over ANY
construction `I` that reads the `stepApprox` limit, rather than over the one
definition that happened to do so — with `stepApproxLimitCandidate` / `_spec` as
a non-vacuity witness, so the refuted premise is inhabited rather than empty.
Both `assert_pure_kernel`. A `show` before the `rw` is load-bearing: `atomWitness`
IS the indicator definitionally, and `rw` will not cross that bridge
(PROOF-PATTERNS H2).

### 2. The two bounded Borel calculi are one operator (commit `054b59ccf`)

PhysProof built the bounded Borel functional calculus **twice**, on two lines
that ran in parallel and never met: `pvmBorelOp` (SpectralMeasure.lean, s902) and
`offDiagOp` (OffDiagOperator.lean). The s905 merge recorded in road-001's ledger
that "no theorem in either line relates them", and left three units open to
re-prove each line's results on the other — priced at ~120, ~200 and ~300 lines.

They did not need re-proving. Each is characterised by the SAME identity,
`⟪x, T y⟫ = offDiagIntegral E f x y`, stated in exactly those words on both sides,
and `offDiagOp` already carried `eq_offDiagOp_of_inner`: that identity determines
the operator. New module `CalculusIdentification.lean`, four theorems, all pure
kernel:

| | theorem | priced at | actual |
|---|---|---|---|
| — | `pvmBorelOp_eq_offDiagOp` | — | 1 line |
| main → other | `offDiagOp_mul` | ~200 lines (U3a-iii) | 6 lines |
| main → other | `offDiagOp_eq_integralBoundedContinuous` | ~120 lines (U3a-ii) | 2 lines |
| other → main | `pvmBorelOp_adjoint` | not previously stated | 2 lines |

The last row is the one worth noticing. The transfer is not a courtesy the older
line extends to the newer one: `pvmBorelOp` had self-adjointness only for real
symbols, and the general `(T_f)* = T_{conj f}` was proved on the other line with
no counterpart here. Two constructions of the same object prove different
theorems about it, and identifying them is what lets each keep the other's.

The module exists as a separate file because `PVMIntegration` and
`OffDiagOperator` are siblings under `SpectralMeasure` and neither imports the
other — nothing in the tree could see both calculi at once until now.

### 3. Five instruments that reported green while looking at nothing

This is the session's actual subject. Five of the six items below were genuine
failures and are fixed; the sixth — the stop-reason logger, item (d) — was
investigated on the same suspicion and came back **working**. An instrument
checked and found sound is the same act as one checked and found broken, and the
count is only honest if both are reported.

**(a) The retirement trigger that could never fire.** The s826 directive said to
retire itself once `#axiom_carriers weighted_stepFun_L2_convergence` reads zero.
It cannot: while the axiom exists the sweep counts it as its own carrier, and
once deleted the name no longer resolves, so the command errors instead of
printing 0. Unsatisfiable before the work, unaskable after it. The same shape one
level down killed the 127-line `assert_axiom_carriers_confined` block — a
confinement gate needs its axiom to exist, and the string form reports STALE
PATTERN once it does not. New command `assert_axiom_retired`: fails the build if
any axiom matching the name is declared anywhere in the environment. **Absence
becomes the checked thing.**

**(b) The gate I wrote at 11am, blind by 4pm** (commit `0fc8536f0`).
I ran the negated control on `assert_axiom_retired` — on an axiom that IS
declared — from a file that did not import the declaring module. **It passed.**
The command reads the environment of the file it sits in, so it is exactly as
strong as that file's imports; in a leaf module it passes vacuously, and a
vacuous pass is indistinguishable from a real one. Re-run with the module
imported it failed correctly, resolving even the mangled `_private.…` name. The
gate is sound; its PLACEMENT is load-bearing, and nothing said so. Both runs are
committed as probes rather than described.

**(c) A kernel-refuted axiom labelled "Mathlib Debt"** (commit `b9c4699bb`).
`axiom-stratification.py` hardcoded `if 'weighted_stepFun' in name or 'stepFun' in
name: return 2` — level 2, published as "Mathlib Debt", trust weight 0.85 — for
an axiom that had been kernel-refuted since s800. Debt is mathematics we have not
built yet; this was mathematics that is not true. Now registry-driven, with a new
level 7 "Kernel-Refuted" checked immediately after the Lean kernel axioms and
weighted 0.00. Validated by both controls: with the live (now empty) registry a
real axiom classifies at 5, not 7; registered as refuted, the same axiom
classifies at 7 with its refutation decls quoted.

**(d) A logger that might have been silent for 19 days — and was not** (no
commit; a measurement, and the one item here that came back clean). `META/review-2026-08-31.md` said of the stop-reason log: "cannot
distinguish a clean loop from a silent logger." Distinguished by mutation: lifted
`log_stop_reason` out of `session-loop.sh` into a scratch harness with a scratch
log and called it three times. It appended, and collapsed the same-kind repeat
into `(xrepeat 2)` exactly as designed. The instrument is live, so the silence is
the good reading.

**(e) A publish path that never checked whether today's edition was printed**
(commit `fa0e3d45d`). `sync-heartbeats.sh` regenerated `heartbeats.json` only
when the file was MISSING, never when it was stale — while its own header three
lines above promised "Regenerate heartbeats.json first ... if stale". So the
script whose docstring calls it "their dedicated fast path so the live
dashboard's HEARTBEATS frame updates on every heartbeat" published whatever was
on disk. Found by using it: wrote heartbeat 667, published, read `latest_label`
back — 666. The extractor costs 0.1s over all 666 entries, so the staleness test
was the only thing standing between correct and cheap. Fixed and validated in
both directions.

**(f) A plan note that said work remained, in a file where it was done** (commit
`af49c1ea4`). `CourantFischerMinMax.lean` carried, right after the proof it
describes, "what's left is the recursion plumbing + the Cauchy-interlacing
inf-equality" and "the Cauchy-interlacing piece is the remaining substantive
math". Both theorems are proved, both carry `assert_no_sorry` at the foot of the
file, and all five `sorry` tokens in the module are inside comments. The note was
written before the work and never touched after — the proof took Path C, one of
the three options the note itself lists. **I read it that morning while scoping
this session and took it at face value.** A planning comment does not merely go
stale; it decays into a false claim that work is *open*, and open-work claims are
exactly what the next session's scoping reads.

### 4. The prose caught up with the mathematics (commit `5e34c31c2`)

The last 8 lines calling the two refuted PVM axioms "Mathlib debt" — in three
spectral modules and four places in the Riemann target. Every one was making a
TRUE negative claim (this closure is free of them), so no certification changed;
what changed is that a reader is no longer told the excluded thing was a missing
lemma. One had decayed across an earlier partial edit into `"nor … only on …
nor"`, which reads as the opposite of what the paragraph proves.
`detect-refuted-called-debt` now reads **0 unsuppressed in both categories** over
441 files.

### 4. Weak Cauchy interlacing, in count form — a theorem the library did not have

    theorem countLt_interlace {k} {M : Matrix (Fin (k+1)) (Fin (k+1)) ℂ}
        (hM : M.IsHermitian) (t : ℝ) :
        #{i | (hM.submatrix Fin.castSucc).eigenvalues i < t} ≤ #{i | hM.eigenvalues i < t}
      ∧ #{i | hM.eigenvalues i < t} ≤ #{i | (hM.submatrix Fin.castSucc).eigenvalues i < t} + 1

A Hermitian matrix and a real threshold, no other hypothesis. Mathlib has no
Cauchy interlacing theorem at all; PhysProof's own Courant–Fischer file states
its results for an abstract Hilbert space with an opaque index equivalence,
which the s905 design panel priced above a direct proof.

**Why a count and not the textbook statement.** Books state interlacing as a
claim about sorted lists. That needs the eigenvalues sorted and needs them
distinguishable — and real symmetric matrices repeat eigenvalues while Mathlib's
`eigenvalues` carries no order, so the sorted form is not expressible without
first building a sorting apparatus nobody needs. The count form says the same
thing, needs no order, survives repetition, and is the shape the Sturm/Jacobi
minor count consumes.

**The proof never compares two eigenvalues.** Call `W` *t-negative* when the
Rayleigh quotient stays strictly below `t` on it. Lemma A: every t-negative
subspace has `finrank ≤` the count below `t`. Lemma B: the span of the
eigenvectors below `t` attains it. So the count IS the largest dimension of a
t-negative subspace — and then one half zero-pads such a subspace up to the
bigger matrix, and the other cuts one down by the last-coordinate hyperplane,
which costs at most one dimension.

`PhysProof/Analysis/Hermitian/CauchyInterlacing.lean`, 46 declarations, minimal
Mathlib imports — deliberately not importing `FiniteDimSpectral`, so its
intended consumer can import *this* rather than the reverse. Built by five
agents in parallel using `lake env lean` probes, which take no build lock.

**Verified three ways, none of them the building agent's word.** I recompiled
from the orchestrator seat, printed the axiom closure (exactly the kernel
three), and mutated the `+ 1` to `+ 0` — it fails at `omega`, so the bound is
not slack. Then an adversarial verifier was told to assume it was wrong: it
recompiled all five probes, scanned the directory for `sorry`/`admit`/
`native_decide`/`decide`/`axiom` (0 of each), checked every named statement
trap, and built the decisive test — the `2 × 2` identity at `t = 2`, with both
counts pinned to `2` and `1` through `spectrum.one_eq`, a route touching none
of this development. That test does something the abstract sharpness theorems
cannot: it shows `Matrix.IsHermitian.eigenvalues` is the genuine spectral
function here and not a stub that would make everything vacuous.

**And a statement bug avoided.** It looked as though the road should target the
stronger `IsSturmCount` — every threshold, strict `<`, no minor hypothesis —
because both bisection consumers already factor through `*_of_sturm` and would
shed their tridiagonality hypothesis, making this project's computable
eigenvalue algorithm correct for every rational Hermitian matrix. Four things at
once. It is false, and breaking it took four minutes: `(0) ⊕ [[0,1],[1,0]]` at
`t = 0` has minor sequence `(1,0,0,0)` — three consecutive zeros — so the
sign-change count reads 0 while `−1` is a genuine eigenvalue.
`sturm_count_general_refuted` proves it. A sign-change count cannot see an
eigenvalue across a run of vanishing minors, which is exactly why `hminors` is
in the axiom and why the s905 brick generalises no further.

### 5. Jacobi's theorem — the private axiom is deleted

    theorem countEigsBelow_eq_spectrum_count_proved
        {n : ℕ} (H : RatHermitian n) (t : ℚ)
        (hminors : ∀ k : Fin (n + 1), k.val ≠ 0 →
          leadingMinorSeq (H.entries - t • 1) k ≠ 0) :
        countEigsBelow H.entries t =
          (Finset.univ.filter (fun i => H.isHermitian.eigenvalues i ≤ (t : ℝ))).card

Exactly the axiom's statement, exactly its hypotheses, pure kernel. The axiom
had been in `FiniteDimSpectral.lean` since session 236, refuted at `diag(0,1)`
by the 2026-08-06 audit and repaired with the `hminors` guard that is the
classical hypothesis, and priced in the build-queue registry at ~400–600 LOC.
The estimate was accurate.

`Foundations/ComputableAnalysis/SturmCount.lean`: the bridges (interlacing
transported to leading blocks — the transport is `rfl`, because the block form
was chosen so it would be — plus the sign law in count form), then the
per-level step, then a telescoping induction. **The whole argument, once the
interlacing is in hand, is parity:** two counts differing by 0 or 1 have equal
parity iff they are equal, so a sign change between adjacent minors happens
exactly when the count goes up by one.

**Measured after the deletion:** full library build green at 8754 jobs, 0
errors; the axiom census reads **149** where it read 150, with level 2
"Mathlib Debt" going 55 → 54; no `countEigs` entry remains in the
classification.

**Two non-degeneracy results, proved rather than asserted.**
`flagB_eq_count_step_needs_nonvanishing` shows that dropping BOTH minor
hypotheses makes the step FALSE — `diag(1,0)` at `t = 1`, where both minors
vanish, both flags read false, and the hypothesis-free claim telescopes to "no
eigenvalue of `diag(1,0)` is below 1". And `hminors_diag12` is **the first
kernel-checked witness in this tree that the axiom's own premise is
satisfiable**. The only `hminors` material that existed before was its FAILURE
at `diag(0,1)` and a theorem that the ∀-`t` lift is unsatisfiable — so from the
2026-08-06 repair until today, the guard that made the axiom true had never
been shown to be inhabitable. It is now, at `diag(1,2)`, `t = 0`.

## What we advanced but didn't complete

**Nothing, in the end.** road-2026-09-19-001 was opened this session and all
seven of its units landed the same day — see §4 and §5 below.

**Queue hygiene.** Open proposals 9 → 5. Four withdrawn with the measurement
pasted into the resolution note — three overtaken by landed work (verified
against the tree, not the journals), one re-measured clean one day before it
would have expired into a silent rejection. A fifth was split: its landed third
stopped riding with its two gated ones, which refile unchanged in scope as
`prop-2026-09-19-002` (a public count — gated by s837, so it asks rather than
acts).

## What worked / what didn't

**Worked: improving on the inherited plan rather than executing it.** s905's
carry-forward said to delete the 111 ident-form pins along with the axiom. I
measured first: every one of the 111 subjects is pure-kernel TODAY, so each pin
converts to `assert_pure_kernel` — "exactly the kernel three" instead of "not
this one axiom" — and the two audit files keep their certificates with a stronger
claim. 19 were dropped only because the subject already carried the stronger
guard, verified line by line.

**Worked: running the control the other way.** Three of this session's four
instrument findings came from negated controls, not from reading code. The
stratification fix, the logger, and the gate-placement finding were all invisible
to inspection and obvious to a test.

**Didn't work: trusting a report's prescribed action.** The recon fleet's
"apply the patch BEFORE deleting the axiom, so the surface reads Kernel-Refuted
for one recorded run" was already impossible when it arrived — the working tree
had deleted the axiom an hour earlier, which the fleet's own verifier caught and
reported as a refuted claim. The patch was still right; its stated sequencing was
not.

## Proof patterns discovered

**Definitional-equality bridges do the work that rewriting cannot.** Three
separate times today a step that looked like it needed `convert`, `congr` or
cast-juggling closed by `rfl` instead, because the two sides were definitionally
equal and only syntactically different.

- `stepApproxLimit_not_indicatorCalculus` needed a `show` before its `rw`:
  `atomWitness` IS the indicator definitionally, and `rw` is syntactic
  (PROOF-PATTERNS H2).
- The whole ℚ/ℝ/ℂ alignment that the interlacing assembly was briefed as "the
  main engineering risk" evaporated. `((leadR A (k+1) hk).map ↑).submatrix
  castSucc castSucc` and `(leadR A k _).map ↑` are defeq (both are
  `Matrix.of fun i j => …`), and `IsHermitian` is a `Prop`, so **definitional
  proof irrelevance** makes the two Hermitian proof terms defeq once the
  matrices are. The transport closed by bare `rfl`.
- Same mechanism made `blockCount_n` — "the n-th leading block IS the matrix" —
  a `rfl`: `Fin.castLE le_rfl` is defeq to the identity.

The generalisable move: **when a lemma must cross between two indexings, choose
the definition so the crossing is `rfl`.** The agent that picked `blockHerm`'s
exact form got a three-line transport; a different but equally correct spelling
would have cost a page of `Matrix.submatrix_map` rewriting.

**Proof irrelevance also absorbs hypothesis mismatch.** `offDiagOp_mul` rewrites
through `pvmBorelOp_eq_offDiagOp` even though the goal carries a bundled
`∃ C, ∀ t, ‖f t‖ ≤ C` and the lemma produces `⟨C, hC⟩` — `rw`'s unifier accepts
them because both are proofs of the same `Prop`.

**Parity is the whole of Sturm's theorem.** Once weak interlacing is in hand, the
per-level step is: two naturals differing by 0 or 1 have equal parity iff they
are equal. `rw [Nat.even_iff, Nat.even_iff]; omega` closes it — `omega` handles
an `↔` of two `% 2` facts directly, with no `Nat.even_add_one` case-bash.

## Difficulty calibration

| target | estimate | actual | who estimated |
|---|---|---|---|
| Cauchy interlacing (S3+S6+S8+S9) | 355 LOC | 861 LOC in the landed module | s905 design panel |
| `countEigsBelow_eq_spectrum_count` in-house | 400–600 LOC | 572 LOC (SturmCount alone) | the build-queue registry |
| road-001 U3a-iii multiplicativity | ~200 lines | **6 lines** | s905m merge |
| road-001 U3a-ii continuous bridge | ~120 lines | **2 lines** | s905m merge |
| road-001 U3a-iv BorelPVM port | ~300 lines | still open, now half-priced | s905m merge |

Two lessons. The **mathematics** estimates were good: the registry's 400–600 for
Jacobi landed at 572, and the panel's per-sublemma figures were the right order.
The **integration** estimates were wrong by a factor of thirty, in the same
direction both times, and for one reason: they priced re-proving a result on one
construction when the two constructions were the same object. An estimate that
assumes two things are different when they are not is not off by a percentage.

Also recalibrated: the registry's 400–600 never priced the interlacing theorem
beneath it, because nobody had noticed the general case needed a theorem Mathlib
does not have. 1433 lines all told. The estimate was accurate about the work it
could see.

## Literature

- **Parlett, B. N., *The Symmetric Eigenvalue Problem*, SIAM Classics in Applied
  Mathematics 20 (1998), Ch. 3.** The source of the statement retired today:
  sign changes in the leading-minor sequence of `A − t·1` count eigenvalues below
  `t`, *provided no leading minor vanishes*. The hypothesis is Parlett's, not a
  convenience — the 2026-08-06 audit rediscovered it the hard way by refuting the
  unguarded form at `diag(0,1)`.
- **Horn, R. A. & Johnson, C. R., *Matrix Analysis*, Thm 4.5.7** — cited by
  `docs/MATHLIB-BLOCKERS-REPORT.md` Gap 5 as the reference for Sylvester's law of
  inertia, which is the characterisation proved in-house today as Lemmas A and B
  (`finrank_le_countLt_of_isNegSubspace` / `exists_isNegSubspace_finrank_eq_countLt`).
- **Cauchy interlacing** — the classical statement compares SORTED eigenvalues:
  `λ_i(M) ≤ λ_i(A_k) ≤ λ_{i+1}(M)`. Today's `countLt_interlace` is the count form
  of the same theorem, chosen because Mathlib's `IsHermitian.eigenvalues` carries
  no order and general Hermitian matrices repeat eigenvalues. Verified this
  session: the string `interlac` does not occur anywhere in Mathlib's source, and
  there is no `Matrix.inertia`.
- **Reed & Simon, *Methods of Modern Mathematical Physics I*, Thm VII.2** — the
  `*`-homomorphism law of the bounded Borel calculus, which `offDiagOp_mul`
  inherits through the identification rather than re-proving.

## Formalization insights

**A gate's blind spot is its import closure.** `assert_axiom_retired` folds over
`env.constants`, which holds only what the asserting file transitively imports.
In a leaf module it passes vacuously, and a vacuous pass is byte-identical to a
real one. Measured: the root sees 24 377 project declarations; `PVMIntegration`
sees 631. The s852 "gates that cannot fail" audit looked for assertions whose
SUBJECT cannot exist; this is a second mode where the subject exists and the
observer is in the wrong room, and nothing had swept for it.

**An axiom's instance binders are part of its statement.** The retired axiom
carried `[Fintype (Fin n)] [DecidableEq (Fin n)]`, which shadow the canonical
instances — and `Matrix.one` takes a `DecidableEq` argument, so `t • (1 : Matrix
…)` under a shadowing binder is a syntactically different term. A replacement
without them narrows generality while every count and gate still reads clean.
`Subsingleton.elim` discharges it at no cost; both forms are gated.

**A control can decay into its own failure mode.** The negated control for
`assert_axiom_retired` used an axiom that this same session then proved and
deleted, so the probe now passes — vacuously, for exactly the reason the gate's
docstring warns about. It is kept in place as the record, with a live replacement
beside it.

**Mutation red is not one thing.** A mutant that fails to ELABORATE shows the
proof script is load-bearing; a mutant that elaborates and then fails to prove
shows the STATEMENT is false. Only the second is a mathematical negative control.
Of six mutation tests on the interlacing build, two were the first kind.

## Session audit

- **Commits:** 26, all pushed to both remotes (forgejo + sourcehut), all signed
  and hook-checked; no `--no-verify`.
- **Full builds:** 4, all green — 8751 jobs (pre-U6), 8753 (×2), 8754 (with the
  axiom deleted). 0 errors throughout.
- **Measured twice or more, never carried:** `make warrant-empty` (0 carriers,
  over censuses of 20 152 and 20 206 declarations); the axiom count (149, by
  `axiom-stratification.py`, by the conclusion-defeq scanner, and by the
  close-out's axiom-debt pass).
- **Corrected mid-session, after writing them wrong:** three carried tallies (the
  module's line count, the journal's commit count, the registry's LOC note), the
  road's consumer claim, and this journal's own instrument-failure count. Each
  was correct when written and stale by the time it was read.
- **Not obtained:** a clean `make integrity` verdict — see "What was NOT verified
  this session".
- **Agents:** 9 across two workflows plus a recon fleet, 0 errors, 0 empty
  results. Every Lean claim they returned was recompiled and `#print axioms`-ed
  from this seat before being believed.

## In plain language

**The session's subject was instruments that report green while looking at
nothing.** A smoke alarm that has not sounded in three weeks tells you nothing
until you press the test button. A metal detector mounted at a door nobody walks
through sweeps clean every time. A safety inspection that lists one banned
ingredient passes a dish full of every other one.

Four of those turned up today, and in each case the fix was the same move: make
the instrument fail on purpose and watch. The alarm rang, the detector turned out
to be at the wrong door, and the inspection form was rewritten to list every
ingredient rather than one.

The mathematics underneath: PhysProof had an assumption it had already PROVED
false — not merely unproven, but refuted, with a counterexample checked by the
kernel. Anything built on a false assumption can be made to prove anything at
all, so those proofs were worthless in a specific and measurable way. Today the
assumption and everything resting on it were deleted, and a replacement built on
solid ground took over the work. The register of such assumptions is now empty.

Analogy confidence: 88/100

*Where it breaks:* "worthless" is too strong for how the project actually
counts. A proof resting on a refuted axiom is *warrant-empty* — it carries no
evidence — but its statement may well be true, and several of them were
re-proved rather than discarded. The alarm metaphor also suggests these
instruments were protecting against an intruder, when three of the four were
guarding against the project's own future mistakes.

## How this connects to the mass gap

`integralBounded` was the spectral integral the Yang-Mills road was meant to
integrate against: the Clay-road spine's pins named it, and the s498 consumers
were pointed at it. It was unsound, and had been known unsound since s800. Every
theorem downstream that said "the spectral calculus gives us X" was, until s902
built the replacement and today deleted the original, resting on an object that
fails the defining law of a PVM integral at a Dirac measure on 1/3.

The road to a mass gap runs through a functional calculus for unbounded
self-adjoint operators. You cannot build that on a bounded calculus that is
false. What the last three sessions did is replace the foundation stone while the
building stood — and the count that says the replacement holds is
`make warrant-empty` reading 0.

## What should happen next

1. **The `IsSturmCount` question is now answered, and the answer closes a door.**
   The bisection theorems keep their tridiagonality hypothesis permanently, not
   provisionally: the statement that would remove it is false. If a general
   computable-spectrum path is wanted, it needs a different route — a
   no-two-consecutive-vanishing-minors guard, or a perturbation argument that
   moves the threshold off the bad set. Worth a road of its own, and worth
   scoping with a counterexample search first.

2. **`CauchyInterlacing.lean` has exactly one consumer.** `SturmCount` imports
   it, which closes the island risk this road named — but a general theorem
   about Hermitian matrices deserves more than one caller. The obvious next
   ones: extreme-eigenvalue interlacing (λ_min(M) ≤ λ_min(A_k),
   λ_max(A_k) ≤ λ_max(M)) as corollaries, which several files could use.

3. **road-001's last unit** (`U3a-iv-borel-grade`) is now half-priced: the
   identification means one BorelPVM-grade port serves both calculi.

4. **`prop-2026-09-19-002`** wants a yes or no. The published benchmark line says
   "324 pass / 5 fail" when two of those five are negative controls working
   correctly.

## What was NOT verified this session

**A clean `make integrity` verdict was not obtained, and the reason is my own
process error twice over.** I ran it mid-session to check my own work. Both runs
came back:

    !! ...but the artifacts changed while the replay was running, so
       this is NOT a verdict on the tree currently on disk

— because I was the one changing them, committing and building while it ran. The
second time I already knew the first had failed that way. A third run was
stopped after eleven minutes with no new report written for the last ten.

This is documented behaviour and I did not read the documentation first.
`docs/AUDIT-PROTOCOL.md` §"Environment replay": the replay loads Mathlib's ~7.9k
oleans to verify PhysProof's, measured at **~360 s wall, 48 GB RSS + 10 GB
swap**, and states in so many words *"Never let it overlap a `lake build` or a
worktree agent."* It is wired `--async` at session start and **synchronously at
close-out** precisely so it gets a quiet window. A mid-session run cannot have
one in a session that is doing work.

What the partial runs DID report before the replay, and what is therefore known:
kernel-trust 0 critical; the conclusion-defeq gate consistent (no high finding
classified genuine); name-existence 15 critical, all of them pre-existing paths
in papers HTML and docs, none from this session's files; and — usefully — **149
known axioms**, which is an independent second instrument agreeing with
`axiom-stratification.py` on the retirement.

The cheap detectors all ran clean and they are the ones that answer mid-session
questions: `make warrant-empty` (0 carriers, twice, over a census regenerated
after each change), `make axiom-carriers`, `axiom-stratification.py`,
`detect-refuted-called-debt.py` (0 unsuppressed in both categories). The
expensive thing is the kernel replay, not the scanners.

Carried forward: the close-out replay is the verdict, and it should be read
next session rather than assumed.

## Open questions

- **Is `assert_axiom_retired` the only gate with a placement dependency?** The
  s852 "gates that cannot fail" audit looked for assertions whose SUBJECT could
  not exist. This one's subject exists — the observer is in the wrong room. That
  is a second failure mode, and nothing has swept for it.

- **How many other pairs of parallel constructions are unidentified?** Two
  bounded Borel calculi sat in sibling modules for sessions, each proving
  theorems the other lacked, because no file imported both. The import graph
  makes that invisible by construction.

## Sorry status changes

None. No sorry was opened or closed — and the session's largest single result,
a 767-line theorem the library did not have, did not move that number either,
because it closed no `sorry`: it was new construction, not gap-filling.

Three of the four honest-count buckets moved without a sorry changing state
(deletion, identification, instrument repair), and the fourth moved the same
way. That is worth noting about the metric rather than about the session: the
sorry count measures declared gaps, and a library grows in at least two other
directions — by deleting what was never true, and by building what was never
stated.
