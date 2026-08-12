# Session 808 — 2026-08-11

> **RECONSTRUCTED IN SESSION 809.** This journal was not written live. The loop
> opened 808 at 21:42, wrote an auto-stub, and the session's actual work then
> happened with no session active, so nothing overwrote it. The stub said
> "No sorrys proved this session" and the event digest classified 808
> `driverless_session` — both true about the *loop*, neither true about the
> *work*.
>
> Sources, in descending authority: (1) the shipped tree, re-measured in s809;
> (2) commit `3c2da8dea`'s long-form body; (3) `META/spectral-attribution-s808.md`;
> (4) heartbeat 535. Every closure claim below was re-run in s809 against the
> built environment rather than copied — see § Session audit. Nothing here is
> inferred from the narrative alone; where the record is thin, it says so.

## Goal

Narrow the s807 result. s807 derived `False` from the shipped spectral
environment with no `sorryAx`, but `#print axioms` named **three** axioms —
the implicated domain characterisation, `spectralPVM_exists_axiom`, and
Nelson's analytic-vector theorem — so what it could honestly claim was a
three-axiom *joint inconsistency*, not that any one axiom is false. The goal
was a Nelson-free self-adjointness proof, to drop the closure to two.

**Outcome:** the closure dropped to two, and then the second step made the
attribution single. 0 sorrys closed (none were targeted); 3 new theorems, one
gate inverted, eight false prose claims corrected. Full build 8680 jobs, exit 0.

**The session had a second half that was not Lean.** After the proof, Mischa
asked for an audit of the sourcehut mirror process. That produced two
proposals and one self-correction, recorded below — a journal covering only
the spectral work would misreport what the session was.

## What we proved

**Step 1 — Nelson retired from the diagonal spectral road.**

- `isSelfAdjoint_of_isSymmetric_of_adjointDomain_le` (`Adjoint.lean`) — the
  general criterion. Symmetry gives `D(T) ⊆ D(T*)` and pins the adjoint action
  via `Dense.eq_of_inner_left`, so the only operator-specific obligation left
  is the reverse inclusion `D(T*) ⊆ D(T)`.
- `diagOpMax_adjointDomain_le` (`DiagonalOperatorMaximal.lean`) — that
  obligation, discharged one coordinate at a time. An adjoint witness `z` for
  `y` must satisfy `z k = lam k * y k`, read off by testing the Riesz identity
  against the basis vector `e_k`; and `z ∈ ℓ²` *is* `y ∈ D_max`. The maximal
  domain is maximal precisely because nothing outside it admits a witness.
- `diagOpMax_isSelfAdjoint_direct` — the two combined. `diagOpMax_isSelfAdjoint`
  re-pointed at it; statement and every call site unchanged, only the axiom
  closure moved.

**Step 2 — the attribution.** Two axioms still does not say which to retire.
`domain_secondMoment_characterisation_yields_false` (`SpectralTheorem.lean`)
restates the refutation with the PVM assignment **universally quantified** — no
`spectralPVM`, no `constructSpectralPVM`, an arbitrary `E` — because
`pushforward_secondMoment_set_eq_univ` holds for every projection-valued
measure. So the domain characterisation is false whatever the spectral PVM
turns out to be. `spectralPVM_exists_axiom` was in the closure only as the
subject-term supplier, and by s805 is independent of ZFC, so it could not have
been the refuted party anyway.

**The fault is `constructSpectralPVM_domain_scalarMeasure_axiom`.**

Re-measured in s809, in the shipped environment, not inferred:

| Declaration | `#print axioms` |
|---|---|
| `domain_secondMoment_characterisation_yields_false` | `[propext, Classical.choice, Quot.sound]` |
| `diagOpMax_isSelfAdjoint_direct` | `[propext, Classical.choice, Quot.sound]` |
| `diagOpMax_isSelfAdjoint` | `[propext, Classical.choice, Quot.sound]` |

**Second half — the sourcehut mirror audit.** Two findings, both filed rather
than fixed (level 2, session-lifecycle plumbing):

- `superend-session.sh:795-798` records **every** sourcehut failure as
  `mark_phase "E_srht" "SKIP" "SSH auth failed"`. The cause is hardcoded, so a
  rewind-guard refusal — a mirror-diverged integrity event — is filed under the
  same label as an auth hiccup, at SKIP severity, so it does not count in the
  phase tally. The real error text sits in `$SRHT_ERR` one line earlier and is
  discarded. → `prop-2026-08-12-004`.
- Nothing ever verifies the mirror matches. `ls-remote` appears nowhere in
  `scripts/` or the Makefile; "SourceHut: synced" is the pushing process
  reporting on itself. → same proposal, finding 2. A refspec follow-up is
  `prop-2026-08-12-005`.

**And a correction found while auditing, which generalises better than the
finding did.** The `sourcehut_remote_diverged` memory was reported stale. It was
not — its *body* had said RESOLVED since 2026-08-06. What was stale was the
one-line hook in `MEMORY.md`. The index was read and the file never opened.
**When a memory is later resolved or reversed, the body gets rewritten and the
hook outlives the correction.** The mirror is current; `git ls-remote sourcehut
main` returns two refs because the pattern matches anything ending in `/main`,
and the first line is `refs/heads/lean-quantuminfo/main` at `c5b75059d`
(2026-04-10) — which is precisely the hash the s702 memory recorded as proof
that main was "stuck at April-10". The correct form is `git ls-remote <remote>
refs/heads/main`. A missing prefix produced a months-long false belief that
nearly justified force-pushing a public mirror.

## What we advanced but didn't complete

- **The bare `False` was again deliberately not landed.** The live derivation is
  down to two axioms and stays in `META/spectral-attribution-s808.md` with its
  reproduction. s807's reasoning still governs: a `theorem : False` in the tree
  makes every downstream honesty guard gameable by one `.elim`, and
  demonstrating an inconsistency does not require arming it.
- **Retirement itself is still blocked on a decision, not on work.** Knowing
  which axiom is at fault does not retire it — that is `prop-2026-08-08-005`
  / `-006`, open since 2026-08-08.
- **The session's own record.** The journal was never written. This is the gap
  s809 is repairing, and it is the substantive incomplete item: the strongest
  claims of the session existed only in heartbeat 535 for a full session.

## What worked / what didn't

**Worked — attack the mechanism, not the target.** The s807 problem was stated
as "three axioms, which one is bent?" Neither step answered that question in its
own terms. Step 1 removed an axiom by *not needing it*; step 2 removed one by
*quantifying over what it supplied*. Both are the s802 `countEigsBelow` move.

**Worked — a positive control that carried its own successor instructions.**
`PVMIntegrationAxiomAudit.lean` asserted the Berry–Keating endgame DOES depend
on Nelson, with a standing note: *"If Nelson is ever retired from
`diagOpMax_isSelfAdjoint`, this line fails and the endgame claim upgrades to
kernel set only — update the docstrings when it fires."* It fired in the full
build, on exactly the change it named. Measured, then inverted to
`assert_not_axiom_matching` + `assert_pure_kernel`.

**Didn't work — the `isDefEq` timeout, second sighting.** Same shape as s807
(forcing an identity at the level of an entire structure rather than
pointwise). Recognised in seconds this time and the statement was restructured,
rather than anything being concluded about the mathematics. That the lesson
transferred is itself the observation.

**Didn't work — the session lifecycle.** Doing the work with no session active
cost the journal. Nothing about the mathematics required it.

## Proof patterns discovered

**A guard can carry instructions for the world in which it fails.** The
established pattern is a tripwire that pins a fact and breaks when the fact
changes. This one pinned a fact *and* said what to do when it flipped, and it
cost its author one comment. Third rung of the `refutation_needs_a_tripwire`
lineage: prose warning → mechanical gate → gate that carries its own successor
instructions.

**"Historical rather than necessary" as a defect class.** `diagOpMax_isSelfAdjoint`
had been routed through Nelson's analytic-vector theorem since s593 for no
reason anyone recorded, and the direct proof is elementary. One data point, and
the ambient hypothesis — heavy dependencies acquired by convenience and never
revisited — is untested. See § Open questions.

**When a closure names more than the argument does, try dropping the surplus
before explaining it.** Both steps are instances. Logged as `pexp-807-01`
(recheck ~s811).

**A corrected memory rots at its index, not at its body.** The body of a
memory gets rewritten when the belief is corrected; the one-line hook in
`MEMORY.md` does not, because nothing forces the two to be edited together. So
the failure mode is specific and predictable: *the index disagrees with the
file exactly on the entries that were most recently proved wrong.* Read the
file before acting on a hook, especially a hook that would authorise something
irreversible.

**An ambiguous ref pattern reproduces its own bug inside the check meant to
catch it.** `git ls-remote <remote> main` matches every ref ending in `/main`.
Any mirror-verification built on the bare form has the divergence bug inside
the divergence detector.

## Difficulty calibration

No `.sorry-db` target was attempted, so no per-target calibration applies. The
one estimate worth recording: the Nelson-free proof was expected to be the hard
part and was the small part — the general criterion plus one coordinate-wise
inclusion. The *attribution* step, which looked like a bookkeeping follow-up,
is what produced the stronger theorem.

## Literature

- E. Nelson, *Analytic vectors*, Ann. of Math. 70 (1959) 572–615 — the theorem
  retired from this road. Its remaining two carriers, `diagOp_isEssSelfAdjoint`
  and `numberOperator_isEssSelfAdjoint`, are essential-self-adjointness
  statements about the finite-support core, which is where an analytic-vector
  argument genuinely belongs.
- M. Reed & B. Simon, *Methods of Modern Mathematical Physics I*, Thm VIII.3
  and the basic criterion for self-adjointness of multiplication operators on
  maximal domains — the textbook form of `diagOpMax_isSelfAdjoint_direct`.
- Reed & Simon, Thm VII.7–VII.8 — the PVM-form spectral theorem the refuted
  domain characterisation was purporting to express.
- S. Banach & C. Kuratowski, *Sur une généralisation du problème de la mesure*,
  Fund. Math. 14 (1929) — via s733/s805, why `spectralPVM_exists_axiom` is
  independent of ZFC and therefore could not have been the party refuted here.

## Formalization insights

**What Lean forced precision on.** "Which of these three axioms is false?" has
no formal content as asked. An inconsistency is a property of a *set*, and the
kernel will only ever report the set. Making the question answerable required
changing the *theorem*, not the analysis: quantify over all PVMs and the
subject-term supplier drops out of the closure by construction. The attribution
became a formal consequence instead of a judgement call.

**What was surprising.** That `diagOpMax_isSelfAdjoint`'s dependency on Nelson
was not load-bearing at all. Fifteen sessions of the diagonal spectral road had
carried an analytic-vector theorem in every closure downstream of it, and the
replacement is one criterion plus a basis-vector test.

**Reach, measured not counted.** `#axiom_carriers_matching` over 774,550
declarations reports three Nelson carriers remaining. Six declarations went pure
kernel: `diagonalBKSpectralMeasure_representsC`, `diagonalBerryKeatingOperator`,
`berryKeatingOperator_exists_diagonal`, `zetaDiagonalOperator_isSelfAdjoint`,
`diagOp_closure_isSelfAdjoint`, `numberOperator_closure_isSelfAdjoint`.

## In plain language

Three struts were holding up a shelf that provably cannot hold, and s807 could
only report that the *arrangement* fails, not which strut is bent. This session
took two struts away without weakening the shelf — one by showing the load never
needed it, one by rebuilding the shelf so it doesn't rest there — and what
remained standing under the failure was a single strut. That one is bent.

The strut in question is a formula claiming to describe which states a quantum
observable can act on, by adding up contributions bin by bin. The bins are filled
through a map that squashes the entire real line into the interval (−1, 1), so
only two bins ever receive anything, and one of them is multiplied by its own
zero coefficient. The formula describes nothing — it ends up saying every
observable acts on every state. Multiplication by *k* on square-summable
sequences does not: the sequence 1/(k+1) is square-summable and its image is not.

Analogy confidence: 87/100
Breaks down where: struts fail independently and axioms do not — an inconsistency
is a property of the whole set, so "which one is bent" only becomes a
well-posed question once you have decided which ones you intend to keep. The
shelf metaphor makes the answer sound discovered rather than chosen; here it
was earned by re-proving the failure without the other two.

## How this connects to the mass gap

Indirectly but concretely, through trust rather than through a proof step. The
Clay-road predicate rides the spectral layer, and this session shortened the
list of things that layer's diagonal witnesses depend on: the Berry–Keating
endgame declarations that previously carried Nelson are now pure kernel. It also
sharpens what the s800–s808 audit arc can say about that layer — a single named
false axiom rather than a jointly inconsistent triple — which is what
`prop-2026-08-08-005`/`-006` need in order to be decidable.

No mass-gap sorry moved.

## What should happen next

1. **Write this journal** — done, in s809, eight hours late.
2. **`prop-2026-08-08-006` then `-005`** — the attribution is now sharp enough
   to decide. Blocked on Mischa, not on work.
3. **Test the historical-dependency hypothesis** — heartbeat 535's closing
   question, with a concrete probe: take the heaviest-carrier axioms and ask
   whether the *consumers* need the strength they import.
4. **`pexp-807-01` recheck (~s811)** — do closures that exceed their narrative
   usually carry droppable surplus?

## Open questions

- How many other dependencies in this tree are historical rather than
  necessary — routed through a heavy theorem once, in a session that happened
  to have it open, and never revisited? One data point is not a class.
- The `driverless_session` detector keys on briefing-ingestion signals, not on
  cognition, and fired on a session with unmistakable first-person mathematical
  reasoning. Is the right fix to the detector, or to the lifecycle that let
  substantive work run outside a session?

## Sorry status changes

None. No `sorry` was opened or closed; every landing was a new theorem. The
stub's "Open: 33 → 33, Done: 822 → 822" is accurate as raw pre-provenance-filter
counts.

## Session audit

Re-verified in s809 rather than copied from the s808 record:

- Full build at s808 close: 8680 jobs, exit 0 (`.s808-fullbuild3.log`).
- Build re-confirmed clean at s809 start.
- Three closures independently re-measured via `#print axioms` in the shipped
  environment — all `[propext, Classical.choice, Quot.sound]`. Table above.
- The `retro:Analysis.UnboundedOperator.SpectralTheorem` parse failure at
  `SpectralTheorem.lean:1020` recorded in `.retrospective.json` is **stale**: it
  was a missing `import PhysProof.Util.AssertPureKernel` during the edit, fixed
  at line 179. Line 1020 now reads `assert_pure_kernel
  domain_secondMoment_characterisation_yields_false` and elaborates. Three full
  builds green since.
- Two-sided gate added in `PhysProof.lean` pinning Nelson to exactly three
  carriers; it fails if a fourth appears and fails if the pattern stops matching
  any axiom.

## Files modified

`Adjoint.lean`, `DiagonalOperatorMaximal.lean`, `DiagonalOperatorSpectrum.lean`,
`SpectralTheorem.lean`, `PVMIntegrationAxiomAudit.lean`, `PhysProof.lean`,
`RiemannHypothesis.lean`, `DiagonalPointSpectrum.lean`, `DiagonalRepresents.lean`,
plus `META/spectral-attribution-s808.md` and `heartbeats.md`. Commit
`3c2da8dea`.

## Activity log highlights

The activity log for 808 is thin — 12 events, the loop's own lifecycle plus the
targeted-build failure that produced the stale parse-error record. The session's
reasoning trace is in the commit body and heartbeat 535, not in the feed. That
mismatch is the finding, not a footnote: a session whose machinery is alive and
whose cognition is invisible to the digest looks identical to a driverless one.
