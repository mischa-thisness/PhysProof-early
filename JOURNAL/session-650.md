# Session 650 — 2026-06-13 ("The retirement lead that was a false axiom")

## Goal

Pursue the briefing's recommended highest-leverage item: retire
`creation_adjoint_axiom` (`PhysProof/Physics/QFT/FreeField/FockSpace.lean`),
the s239 Mathlib-debt axiom for bosonic creation/annihilation adjointness
that the s649 axiom-discharge review flagged as a "substantive retirement
lead" — its cited blockers (a sorry'd sector inner-product instance, a
partial sector adjoint) reportedly dissolved in the s328-329 Fock refactor,
"and nobody went back to check." Strategy going in, per heartbeat 349:
probe the conclusion *before* pricing the retirement — five minutes on
"is this even true?" before swinging — then prove inline in `main` against
the live build, agents read-only only (worktree proof delegation is dead).
The briefing's literal #1 ranked target, `haagKastler_…_unconditional`,
was skipped by design (degenerately closable, DO-NOT-CLOSE fenced four
sessions running).

**Outcome:** the probe found the axiom is not provable-because-tractable
but **false-because-overstated**. `creation_adjoint_axiom` is FALSE as
universally quantified. It was removed and replaced by a genuinely-proved,
domain-restricted `creation_adjoint`. Net: a false load-bearing axiom
deleted, a theorem upgraded axiom-discharged → genuine (714→715), two new
genuine lemmas, silent-axiom count still 0, full build clean (8605 jobs).

## What we proved

- `creation_adjoint` (corrected, genuine) — the formal-adjoint identity
  `⟨a†(f)Φ, Ψ⟩ = ⟨Φ, a(f)Ψ⟩` for `Φ, Ψ` on the operators' natural domains.
  The two `Memℓp` hypotheses place the creation image of `Φ` and the
  annihilation image of `Ψ` in `lp²` — i.e. both unbounded operators act
  within `D(a†(f))`, `D(a(f))`, not the extension-by-zero of their `dite`
  totalisation. Every finite-particle state satisfies them, so this is the
  honest adjoint identity on the dense natural domain. Proof: resolve both
  `dite`s to their good branch (`dif_pos` on the hypotheses), expand both
  inner products sector-by-sector (`fock_inner_eq_tsum`), drop the creation
  side's vanishing 0-th sector via a one-step index shift
  (`Summable.tsum_eq_zero_add` + `inner_zero_left`), and equate the
  summands termwise with the sector adjoint. Axiom trail
  `[propext, Classical.choice, Quot.sound, bosonGramPerm_cons_laplace]` —
  standard logical axioms plus the pre-existing principled boson
  Gram-permanent Laplace-expansion axiom already used by
  `annihilationComponent_adjoint`. No `sorryAx`; the false axiom is gone.
- `creationH_adjoint` (new, genuine) — the sector-level completion adjoint
  `⟪creationH f n x, y⟫_{n+1} = ⟪x, annihilationH f n y⟫_n` for the
  Hilbert-completion-typed `BosonNParticleSpace`. Both sides are continuous
  sesquilinear forms; on the dense coe-image of the algebraic symmetric
  power they reduce — via `ContinuousLinearMap.completion_apply_coe` and
  `UniformSpace.Completion.inner_coe` — to the proved, sorry-free algebraic
  adjoint `annihilationComponent_adjoint`. Extended to the whole completion
  by `UniformSpace.Completion.induction_on₂` (the predicate is closed as the
  equaliser of two continuous ℂ-valued maps, `isClosed_eq` of
  `Continuous.inner` composed with the CLM continuities). This is the genuine
  "missing lemma" the s328-329 refactor left open: the completion lift of
  the sector adjoint.
- `fock_inner_eq_tsum` (new, private) — `BoseFockSpace`'s inner product is
  the sector-wise `tsum`, restated with the project's `instInnerProductSpace`
  so that `rw` matches the explicit-instance form the file uses; proved by
  `lp.inner_eq_tsum` through the `BoseFockSpace := lp … 2` defeq. A
  one-liner that exists only to bridge a name-mismatch (see below).

## What we advanced but didn't complete

Nothing was deferred this session — the scope was one axiom, and it
resolved cleanly (as a falseness finding rather than a discharge). The
adjacent fermionic `creation_adjoint`/`ccr_axiom`/`car_axiom` family in the
same file remains as before; only the boson side's false axiom was touched.
The general (domain-free, properly closure-theoretic) statement of bosonic
adjointness — i.e. `a†(f) ⊆ a(f)*` as unbounded operators with explicit
domains — is the honest next frontier, and now has a true sector lemma
(`creationH_adjoint`) to build on.

## What worked / what didn't

- **Worked: probe the conclusion of an axiom, not just a sorry.** hb 349's
  discipline ("five-minute disprove-the-estimate before pricing") was built
  for open sorrys. Applied to an *asserted axiom* it paid off bigger: the
  five-minute read of `creation`'s `dite … else 0` plus the file's own
  `creationComponent_tprod_sq_decomp` (the CCR norm growth) was enough to
  see the universal identity must fail off-domain. The retirement pipeline
  priced this as a tractable discharge precisely because no detector can see
  that an *asserted axiom* is false.
- **Worked: adversarial verification of a high-stakes claim.** Declaring a
  project axiom false and deleting it is consequential, so a read-only Opus
  verifier was tasked to *refute* the counterexample. It returned
  FALSE-CONFIRMED, independently reconstructing the `h=ℂ, Φₙ=v̂ₙ/(n+1)`
  counterexample and explicitly closing the only escape hatch (could the
  RHS collapse to 0 exactly when the LHS does? — no; the constraints are on
  disjoint data). Independent confirmation before acting was the right call.
- **Worked: inline-in-`main` proving against the live build.** Five build
  iterations, each pinning one precise plumbing fact: `completion_apply_coe`
  needs the `show … from` defeq bridge (the form `ccr_vacuum` already uses);
  `lp.inner_eq_tsum` can't `rw`-match the project's `instInnerProductSpace`
  (distinct declaration from `lp.instInnerProductSpace`, defeq only) →
  the `fock_inner_eq_tsum` helper; `tsum_eq_zero_add'` wants the *shifted*
  function's summability while `Summable.tsum_eq_zero_add` wants `f`'s →
  use the dot-method; `inner_coe` won't fire through the
  `BosonNParticleSpace.instInnerProductSpace`-vs-`Completion.toInner`
  instance diamond under `rw`/`simp` → `erw` (rewrite up to reducible
  defeq) bridges it.
- **Didn't fight: the instance/coercion diamonds.** Three of the five
  iterations were pure instance-spelling friction (BoseFockSpace's bespoke
  inner instance, the completion coe target type, the `.1`-vs-`⇑` lp coe).
  The lesson is the recurring one for this file: state helper lemmas with
  the *exact* explicit-instance form the file uses, prove them by the
  canonical Mathlib lemma through defeq, then `rw` matches syntactically.

## Proof patterns discovered

- **Probe-the-conclusion extends from sorrys to axioms.** A `private axiom`
  is the one declaration form where the honest-count detectors are blind to
  falseness (no body to scan, not an open sorry to triage). The cheap
  pre-filter — "can the universally-quantified conclusion be instantiated
  to a counterexample?" — belongs on axioms too, especially "Mathlib-debt"
  axioms that assert an identity over totalised unbounded operators.
- **Totalised unbounded operators break universal operator identities.**
  Any `if Memℓp then ⟨…⟩ else 0` extension of an unbounded operator sends
  domain-escaping inputs to `0`. Any *universally quantified* bilinear
  identity (adjointness, CCR, intertwining) over such a totalisation is
  refutable by an input the operator maps out of the space — the identity
  holds only with a domain (`Memℓp`/finite-particle) hypothesis. A general
  trap to check across the QFT operator files.
- **Sector → completion adjoint transport.** `creationH_adjoint`'s shape —
  `induction_on₂` + `isClosed_eq` of two `Continuous.inner` forms +
  `completion_apply_coe` + `inner_coe` reducing to the algebraic lemma — is
  the reusable recipe for lifting *any* proved algebraic sesquilinear
  identity to the Hilbert completion. The fermionic mirror can copy it.

## Difficulty calibration

- `creation_adjoint_axiom` retirement: rated MEDIUM, actually FALSE — priced at
  100–200 lines ("a genuine axiom retirement" per briefing/CLAUDE.md), but the
  *kind* was mispriced, not the size: a falseness finding, not a discharge.
- `creation_adjoint` (corrected, domain-restricted): rated MEDIUM, actually EASY
  — ~70 lines (one sector lemma + one bridge + the corrected theorem) once the
  `Memℓp` hypotheses pinned both operators' natural domains.
- pricing-vocabulary gap: rated UNKNOWN, actually STUCK — "retire axiom X" had
  no slot for "prove X is false and replace it"; the over-estimation rate
  (5-for-5) held on size but the vocabulary missed the kind of work entirely.

Logged via `attempt-log.py` as
`verification:statement-verify-found-FALSE-then-corrected`.

## Literature

- M. Reed & B. Simon, *Methods of Modern Mathematical Physics, Vol. II:
  Fourier Analysis, Self-Adjointness*, Academic Press (1975), Ch. X.7 —
  bosonic Fock space; creation/annihilation are unbounded operators with
  dense natural domains. The domain dependence of the adjoint relation is
  the textbook content the false axiom elided.
- O. Bratteli & D. W. Robinson, *Operator Algebras and Quantum Statistical
  Mechanics, Vol. 2*, Springer (1981), Prop. 5.2.1 — CCR representation;
  `a(f)` and `a†(f)` are mutually adjoint *on the finite-particle domain*.
- The unboundedness in this formalisation is internal: the proved
  `creationComponent_tprod_sq_decomp` realises the Reed-Simon norm identity
  `‖a†(f)ψ‖²_{n+2} = ⟨f,f⟩‖ψ‖²_{n+1} + ‖a(f)ψ‖²_n`, whence the per-sector
  operator norm `√(n+1)·‖f‖` and the reachability of the `else 0` branch.

## Formalization insights

- The `BoseFockSpace` inner-product instance is a *distinct declaration*
  from `lp.instInnerProductSpace` (it is `delta BoseFockSpace; exact
  lp.instInnerProductSpace`), so Mathlib's `lp.inner_eq_tsum` is defeq-equal
  but `rw`-incompatible with the file's `@inner ℂ _ (instInnerProductSpace
  h).toInner` form. The fix is a thin helper stated in the file's own
  instance form, proved by the Mathlib lemma through defeq. This is a
  general gotcha for any `def`-wrapped type with a re-exported instance.
- `BosonNParticleSpace.instInnerProductSpace` and `UniformSpace.Completion`'s
  `Inner` form an instance diamond (defeq, since the former is
  `inferInstance` over the completion). `UniformSpace.Completion.inner_coe`
  is stated against the latter, so neither `rw` nor `simp only` fires on a
  goal carrying the former — `erw` is the correct tool, exactly its
  intended use (rewrite up to reducible defeq).
- `tsum_eq_zero_add'` (root, `to_additive` of `tprod_eq_zero_mul'`) takes
  `Summable (fun n ↦ f (n+1))` — the *shifted* summability — whereas the
  dot-method `Summable.tsum_eq_zero_add` takes `Summable f`. Easy to grab
  the wrong one; the symptom is an "application type mismatch" on the
  summability argument, not a `rw` failure.

## In plain language
Picture two paired machines wired into a single balance: one loads an item, the other unloads it, and the bookkeeping rule says weighing the loaded item on the left should always read exactly the same as weighing the unloaded item on the right. The catch is that each scale was built to quietly show zero whenever an item exceeds its capacity instead of flagging an error, so the supposedly-always-true balance silently breaks the moment some item overloads one scale into that zero reading. This session found one such overloading item, proved the blanket rule false, scrapped it, and replaced it with the honest version that holds only as long as both items stay within the scales' weighing range.
Analogy confidence: 80/100

## How this connects to the mass gap

Bosonic Fock space `F₊(h)` is the state space of a free field; creation and
annihilation are its building blocks, and their adjoint relation
`a†(f)* ⊇ a(f)` is a prerequisite for the field operators being symmetric
and for the CCR representation that the Wightman/Osterwalder-Schrader
reconstruction consumes. A *false* adjoint axiom silently weakened every
downstream claim that would have rested on it; correcting it to the true,
domain-restricted identity keeps the free-field layer honest as a
foundation for the constructive interacting theory. The honesty is the
point: the mass-gap road must not be paved with asserted falsehoods, even
private ones.

## What should happen next

1. **Audit the sibling operator axioms the same way.** `ccr_axiom`,
   `car_axiom` (and any universally-quantified bilinear identity over the
   `dite`-totalised creation/annihilation) should each get the
   probe-the-conclusion treatment — are they asserted without the domain
   hypothesis the unbounded operators require? This session showed the
   pattern is live in this file.
2. **A pre-attempt "is the conclusion true?" gate for axioms.** The
   detectors triage sorrys but not asserted axioms. A lightweight gate
   that, for every `axiom` whose conclusion is a universally-quantified
   equation over a totalised operator, prompts a counterexample probe would
   have caught this at the s649 review rather than s650.
3. **The closure-theoretic statement.** With `creationH_adjoint` in hand,
   the honest general result `a†(f) ⊆ a(f)*` (unbounded-operator adjoint
   with explicit domains) is now a reachable build-queue item rather than a
   missing-lemma blocker.

## Open questions

- How many other "Mathlib-debt" axioms in the repo assert a universal
  identity over an extension-by-zero totalisation, and is the missing
  domain hypothesis the actual content of the "debt" in each case?
- Is there a mechanical signature for "asserted identity that the totalised
  definition makes false" — e.g. an axiom whose conclusion is an `Eq` whose
  LHS contains an operator defined by `dite … else 0` and whose hypotheses
  do not constrain the `dite` branch?

## Sorry status changes

- No open sorrys added or closed. The change is at the axiom layer:
  `creation_adjoint_axiom` (a false `private axiom`) removed; `creation_adjoint`
  reclassified axiom-discharged → genuine.
- Honest-count: genuine 714 → 715; axiom-discharged 77 → 76; silent 0
  (unchanged); specified 20, vacuous 1 (unchanged); total axioms −1.

## Session audit (22 dimensions)

- Honest proof: ✅ corrected a false statement to a true one; no `True`,
  no vacuous close, no hypothesis-smuggling — the new theorem's `Memℓp`
  hypotheses are load-bearing (they resolve the `dite` and are satisfied by
  the non-trivial finite-particle states).
- Statement verification: ✅ the whole session was a statement-verification
  win (counterexample found before any proof investment).
- Axiom trail: ✅ `#print axioms` clean, no `sorryAx`, only pre-existing
  principled axioms; net axiom count −1.
- Build: ✅ full `lake build` clean, 8605 jobs.
- Effort protocol: n/a in the usual sense — the target was an axiom, and
  the verdict (false) was reached via the counterexample ladder, not a
  proof-attempt ladder; the *correction* was then proved genuinely.
- Contagion: ✅ `creation_adjoint` is used nowhere downstream except its own
  `assert_no_sorry` guard, so the signature change (added hypotheses)
  breaks nothing.

## Files modified

- `PhysProof/Physics/QFT/FreeField/FockSpace.lean` — removed
  `private axiom creation_adjoint_axiom`; added `creationH_adjoint`,
  `fock_inner_eq_tsum`; rewrote `creation_adjoint` as a proved
  domain-restricted theorem; updated the fermion-harness comment that
  cited the deleted axiom as an exemplar.
- `META/false-axiom-creation-adjoint-2026-06-13.md` — the finding write-up
  (counterexample, correction, axiom trail, methodological note).
- `JOURNAL/session-650.md` — this journal.

## Activity log highlights

- `surprise` emitted on the finding (expected provable retirement lead, got
  false load-bearing private axiom).
- `discovery` emitted on the genuine correction (counts 714→715, axiom
  trail clean).
- Adversarial verifier (Opus, read-only): FALSE-CONFIRMED.
- Attempt logged: `verification:statement-verify-found-FALSE-then-corrected`.
