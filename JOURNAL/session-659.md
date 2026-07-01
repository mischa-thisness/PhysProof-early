# Session 659 — 2026-06-14 ("Scoping the Stone bridge: name the blocker, send the decision up")

## Goal
Five iterations in, the single-session proof pool is exhausted (the attackable open-sorrys are
phantoms / gameable / charter-blocked — the ranked #1 is the haagKastler phantom for the 5th briefing
running) and the spectral/PVM lemma vein has thinned (s655–s657). Rather than mine a dry vein or pad
with same-pattern breadth (hb 58/360), this iteration invests in the genuinely highest-value blocked
work: the **Stone bridge** under `cpt_preserves_mass_gap` and the spectral mass-gap arguments. The
goal was to scope it precisely and either land a Level-1 first lemma or — if the next step is
genuinely the project owner's decision — name it and send it up.

**Outcome:** scoped (a real correction: Stone is already built in-house), 1 plan doc, 1 Level-2
proposal. No proof (strategic iteration, by design — the next step is a decision + a multi-session
build, not a single lemma).

## What we proved
Nothing — this is a scoping iteration. The honest deliverable is a corrected understanding of the
blocker plus an actionable decision request, not a theorem. (No fabricated proof to clear the
proof-oriented journal floor; per the journal standard, a non-proof session scores below the proof
ceiling and that is the honest reading.)

## What we advanced but didn't complete
- **Correction (the load-bearing finding):** the in-house Stone's theorem is **already built**.
  `StonesTheorem.lean` has `stones_theorem_forward`, `stones_theorem_reverse`, and `stones_theorem`
  as theorems (sorry-free); only `stones_theorem_bijection_nontrivial_axiom` (bijection nontriviality
  in the non-subsingleton case) remains. So the `cpt_preserves_mass_gap` blocker is **narrower** than
  the s655 reading ("build Stone"): it is a *connection* plus *one conjugation lemma*.
- **Gap 1 — structural connection (decision, Level 2/3, filed `prop-2026-06-15-002`).**
  `WightmanTheory` carries `poincareRep`, `energyMomentumOp`, `spectralMeasureH` as three independent
  fields; nothing asserts the time-translation subgroup is a `StronglyContUnitaryGroup` with
  `generator = energyMomentumOp 0` and PVM `= spectralMeasureH`. Options: (A) named structural
  property `WightmanStoneConnection` (non-breaking, mirrors the Path-β idiom — recommended);
  (B) a structure field (breaking, L3); (C) per-consumer hypothesis. Genuinely the owner's call.
- **Gap 2 — the antiunitary-PVM-conjugation lemma** (`Θ E(S) = E(S) Θ` from `Θ A Θ⁻¹ = A`): Level-1
  in-house math but **blocked on the spectral functional calculus** (the `E(S) = 1_S(A)`
  characterization is behind `spectral_theorem_axiom`), so multi-session regardless of Gap 1.

## What worked / what didn't
- **Worked: recon corrected a stale assumption.** I had priced the cpt blocker (s655) as "needs the
  in-house Stone's theorem". Reading `StonesTheorem.lean`'s signatures showed forward/reverse/main are
  already theorems — the over-pricing pattern again (the 4-for-4 over-estimation record, hb 341/354).
  The real gaps are smaller and more precisely nameable.
- **Worked: the s655/s657 PVM algebra is the right substrate** for Gap 2 (`proj_commute` etc.), but is
  not sufficient alone — the `A`-conjugation-to-`E`-conjugation step needs the functional calculus,
  which the PVM algebra does not supply.
- **Didn't attempt a forced conditional lemma.** A "cpt holds IF the Stone connection holds" lemma
  would still need the antiunitary-PVM-conjugation argument (blocked on the calculus), so it would be
  a conditional-form repackaging with no genuine derivation — refused.
- **Chose scope+propose over breadth.** A second Validation channel was available but would edge toward
  the hb-58 same-pattern saturation one session after the Mermin-GHZ channel; the Stone scoping is the
  higher-value, less-repetitive move.

## Proof patterns discovered
- **Re-read the infrastructure before pricing a blocker.** A blocker priced "needs X" months ago can
  be wrong if X has since been built. `StonesTheorem.lean` having forward/reverse as theorems narrowed
  the cpt blocker from "build Stone" to "connect + one lemma". Re-recon the dependency before each
  attempt (the standing over-estimation correction).
- **Scope-and-propose is a legitimate iteration outcome.** When the next step is genuinely the owner's
  structural decision (Level 2/3) and the math beyond it is multi-session, the honest deliverable is a
  precise plan + a proposal, not a forced proof. Name the gaps, route the decision through the queue.

## Difficulty calibration
- `cpt_preserves_mass_gap`: rated HARD, actually BLOCKED — the Stone road is mostly paved; the
  remaining blockers are a structural choice (the owner's, via `prop-2026-06-15-002`) and the spectral
  functional calculus (multi-session), not a single lemma.
- `stones_theorem`: rated HARD, actually EASY — re-reading `StonesTheorem.lean` showed
  `stones_theorem_forward`/`stones_theorem_reverse`/`stones_theorem` are already sorry-free theorems;
  only `stones_theorem_bijection_nontrivial_axiom` remains.
- `WightmanStoneConnection` (proposed): rated MEDIUM, actually UNKNOWN — cannot be priced until the
  Gap-1 decision (A named-property / B field / C hypothesis) lands; the conjugation lemma beyond it is
  calculus-blocked regardless.

## Literature
**Stone's theorem and the spectral measure of the translation generator.** Stone, *Ann. Math.* 33
(1932) 643–648; Reed & Simon Vol. I, Thm VIII.8 (the bijection between self-adjoint operators and
strongly continuous one-parameter unitary groups, `U(t) = e^{itA}`); Schmüdgen, *Unbounded
Self-adjoint Operators on Hilbert Space* (Springer 2012), Thm 6.1. The CPT commutation is Streater &
Wightman, *PCT, Spin and Statistics*, Thm 4-4: an antiunitary intertwining the translations
(`Θ U(a) Θ⁻¹ = U(−a)`) conjugates the generator to itself and hence commutes with its spectral
projections (real indicator functions are fixed under the antiunitary conjugation). What the
formalization adds — once Gaps 1–2 close — is a machine-checked derivation of this from the
already-built in-house Stone machinery rather than an axiom.

## Formalization insights
The over-estimation record (now 5-for-5-ish: momentum operator s646, several spectral lemmas, and now
the Stone road) keeps teaching the same lesson: blockers are priced from memory, and the memory drifts
optimistic-then-pessimistic. The honest correction is cheap — read the file's signatures — and it
repeatedly narrows a "multi-session build" to "one decision + one lemma". The danger is the *inverse*:
treating a genuinely multi-session/structural blocker as a single-iteration target because the loop
wants a checkmark. Naming the two gaps precisely (one a decision, one calculus-blocked) is the
defense against both errors.

## In plain language
Imagine a crew told they must build a whole footbridge across a river before two buildings can be wired together — then they actually walk down to the bank and find the bridge already standing, built in an earlier job and forgotten. This session was that walk-down: re-inspecting a task long priced as "build the spans from scratch" and discovering only two small pieces remain — deciding exactly where to bolt the walkway onto each building (a call for the site owner, not the crew) and fitting one last connector that needs a specialized tool not yet delivered to the site. Rather than fake a finished bridge to look productive, the crew files an accurate survey and routes the placement decision up to the owner.
Analogy confidence: 80/100

## How this connects to the mass gap
The mass gap is a spectral statement about `P₀`'s measure `E`. Every CPT / vacuum / one-particle-space
argument that touches the gap needs `E` to talk to the symmetry group `U(g)` — exactly the connection
Gap 1 names. Paving this bridge (after the decision + the functional calculus) unlocks not just
`cpt_preserves_mass_gap` but the general `Θ P₀ Θ⁻¹ = P₀` and the spectral-window stability lemmas the
Wightman mass-gap road depends on. Scoping it now turns a vague "blocked" into a sequenced plan.

## What should happen next
1. **Decide `prop-2026-06-15-002`** (the Gap-1 structural choice A/B/C) — the gate for the whole road.
2. **Build the spectral functional calculus** enough to state `E(S) = 1_S(A)` and the
   conjugation law `Θ f(A) Θ⁻¹ = f̄(Θ A Θ⁻¹)` (multi-session; the genuine next math).
3. **`prop-2026-06-15-001`** (the s656 axiom-gate live-build wiring) still awaits a decision.
4. If a proof iteration is wanted before the decision lands: a fresh-domain Validation channel
   (cosmology / condensed-matter, to balance breadth) is the cleanest available single-session win.

## Open questions
- Is the named-structural-property route (A) the right long-term shape, or will the mass-gap program
  eventually want the Stone connection as a genuine `WightmanTheory` field (B) despite the breakage?
- Can the antiunitary-PVM-conjugation lemma be stated and proved against the *axiomatized* functional
  calculus now (consuming `spectral_theorem_axiom`), as an honest axiom-backed step, ahead of the
  calculus construction?

## Sorry status changes
- None. No sorrys opened or closed (strategic iteration). Open count steady at 20.

## Session audit (22 dimensions)
- **Honesty:** no forced proof; the iteration's deliverable is a corrected scoping + a routed decision,
  and the journal says so plainly (no fabrication to clear the proof floor).
- **AUTONOMY fidelity:** the structural choice is Level 2/3 — routed via the proposal queue
  (`prop-2026-06-15-002`), not executed unilaterally.
- **Over-estimation correction:** re-read `StonesTheorem.lean` and narrowed a stale "build Stone"
  pricing to "connect + one calculus-blocked lemma".
- **No padding:** declined a second back-to-back Validation channel (hb-58 saturation) and a
  conditional-form cpt repackaging.
- **Emission:** session_start / discovery emitted.

## Files modified
- `META/stone-bridge-plan-2026-06-14.md` — NEW (the scoping + sequenced plan). Commit (this session).
- `.proposals.json` — `prop-2026-06-15-002` (the Gap-1 structural decision).
- `JOURNAL/session-659.md`, `JOURNAL/session-659.svg` — this journal + session art.

## Activity log highlights
- Confirmed the attackable pool dry (5th briefing); chose to scope the Stone bridge over padding.
- Re-read `StonesTheorem.lean`: Stone is already built in-house (only the bijection axiom remains).
- Named the two genuine gaps (structural connection / functional-calculus-blocked conjugation lemma).
- Wrote the plan doc and filed `prop-2026-06-15-002` for the Gap-1 structural decision.
