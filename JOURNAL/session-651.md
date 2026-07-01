# Session 651 — 2026-06-13 ("The class sweep: a second false axiom, and why the fermions are safe")

## Goal

Run the s650 finding as a *class sweep*, not a victory lap — the briefing's
#1 recommended action and the explicit hb-351 carry-forward. Session 650
deleted `creation_adjoint_axiom` after finding it false (a universal
identity over the `dite … else 0`-totalised *unbounded* bosonic operators,
refutable by a domain-escaping state). The named follow-up: audit the
sibling axioms `ccr_axiom`, `car_axiom`, and any universally-quantified
bilinear identity over the bosonic/fermionic totalised creation/annihilation
for the same pattern, with an adversarial refuter before any deletion.
Strategy: the five-minute probe-the-axiom-conclusion, then correct honestly
inline in `main`; do NOT swing at the ranked-#1 `haagKastler` phantom
(refused five sessions running).

**Outcome:** the sweep split cleanly. `ccr_axiom` (bosonic CCR) is the
**second false axiom** — same unbounded-operator mechanism — and was removed,
`ccr` restated on the finite-particle domain as an honest sorry. `car_axiom`
(fermionic CAR) is **sound** and was kept: fermionic creation/annihilation
are uniformly bounded by `‖f‖` (Pauli exclusion), so their `dite` bad branch
is unreachable. The root cause of the asymmetry is the
commutator-vs-anticommutator sign. Both verdicts adversarially confirmed.
Full build clean (8605 jobs).

## What we proved / corrected

- `ccr` (corrected, honest open sorry) — the bosonic CCR
  `[a(f), a†(g)] Ψ = ⟨f,g⟩·Ψ` restated on the **finite-particle domain**
  (`hΨ : ∃ N, ∀ n ≥ N, Ψ.1 n = 0`), where every intermediate image is
  square-summable and each `dite` takes its good branch. Body is a documented
  `sorry` with a precise build-queue referent: it needs the general
  sector-level CCR operator identity (only `ccr_vacuum` is currently proved)
  + the completion lift (the s650 `creationH_adjoint` recipe) + finite-support
  branch assembly (~200–300 LOC, charter Layer 1, no Mathlib blocker). The
  false `ccr_axiom` it used to discharge against is removed; the
  `assert_no_sorry BoseFockSpace.ccr` guard is removed (the theorem is now
  legitimately open). Axiom trail: `[propext, sorryAx, Classical.choice,
  Quot.sound, bosonGramPerm_cons_laplace]` — the false axiom is gone,
  replaced by an honest `sorryAx`.
- `car_axiom` (kept, sound, docstring corrected) — confirmed TRUE as
  universally stated. Documented the soundness + the discharge path
  (the uniform bounds are now proven, so only the Fock-level dite-branch lift
  remains, ~120 LOC). De-staled the docstring's "needs norm bounds" claim
  (the bounds `fermionicCreationComponent_bounded` / `..._annihilation...`
  were retired from axioms to theorems in s333).

## What we advanced but didn't complete

- **`car_axiom` discharge (sound axiom → theorem).** Probed for tractability
  as a possible same-session extension: the per-sector identity
  `car_sector_graded` is proved, `car_vacuum` is proved, and the uniform
  bounds are proved — but there is **no Fock-level "creation/annihilation
  preserve `lp²`" lemma**. `car_vacuum` only resolves its `dite` branches
  because the vacuum is finite-support; the general case needs the
  uniform-bound-to-`lp²`-membership lift (a `ContinuousLinearMap.completion`
  argument), which doesn't exist yet. So the discharge is a genuine
  ~120–200 LOC build, the same order as the `ccr` proof — not a quick win.
  Left as a clean carry-forward, not attempted under time pressure.
- **`ccr` full proof on the finite-particle domain.** The honest sorry's
  build-queue item, scoped above.

## What worked / what didn't

- **Worked: the probe generalised into a *classifier*, not just a catch.**
  s650 found one false axiom; s651 turned the same probe on the whole sibling
  set and it *discriminated* — false for the unbounded bosonic CCR, sound for
  the bounded fermionic CAR. The sweep produced a reusable heuristic (below),
  which is worth more than either individual verdict.
- **Worked: adversarial verification of *both* directions.** The verifier was
  asked to refute "ccr is false" AND "car is true" — and confirmed both,
  reconstructing the bosonic counterexample and proving the fermionic
  `dite` bad-branch unreachable via the uniform bound. Confirming a *negative*
  (car is safe) mattered as much as the positive: it stopped me from
  "correcting" a sound axiom, which would have weakened a true statement.
- **Worked: probe-before-pricing on the car discharge.** The over-estimation
  discipline says probe first. I probed and found the *opposite* of
  over-estimation: the verifier's "~120 lines" was optimistic because the
  load-bearing Memℓp-preservation lemma doesn't exist. Probing saved a
  doomed late-session proof attempt; the discipline cuts both ways.
- **Didn't need: a full proof to land the integrity win.** The honest move
  for a false axiom is removal + a true restatement (sorry'd if the proof is
  a build), not a heroic same-session discharge. The session's value is the
  corrected statements and the documented class, not a sorry-free count bump.

## Proof patterns discovered

- **The suspect class, now sharply bounded.** A universal operator-identity
  axiom over a `dite … else 0`-totalised operator is FALSE iff the operator
  is *unbounded* (the bad branch is reachable). If the operator is uniformly
  bounded across sectors, the bad branch is unreachable and the identity is
  sound. So the probe is: (1) is the conclusion a universal identity over a
  totalised partial operator? (2) is that operator uniformly bounded? Bounded
  ⟹ likely sound; unbounded ⟹ probe for a domain-escaping counterexample.
- **Commutator sign ⟹ boundedness ⟹ soundness.** The physical root: bosonic
  `[a,a†]` has a *plus* sign in the norm recursion (`+‖a(f)ψ‖²`,
  `creationComponent_norm_sq_decomp`) → `√(n+1)` growth → unbounded → CCR
  axiom false. Fermionic `{c,c†}` has the *minus* (anti-commutator) →
  cross-term capped at `‖f‖` (`fermion_car_sector_succ`) → uniform bound →
  CAR axiom sound. Pauli exclusion is exactly what makes the fermionic
  totalisation safe.

## Difficulty calibration

- the class sweep: rated EASY, actually MEDIUM — recon + one Edit-correction +
  docstring updates; the two-verdict result (`ccr_axiom` false, `car_axiom`
  sound) was the deliverable, not the line count.
- `ccr` correction: rated EASY, actually EASY — a one-line restatement on the
  finite-particle domain + an honest `sorry`.
- `car_axiom` discharge: rated MEDIUM, actually HARD — priced at ~120 LOC by the
  verifier + docstrings, actually ~120–200 LOC; the inverse of the usual
  over-estimation, since the published estimate was *under* because it assumed a
  `Memℓp`-preservation lemma that isn't there. Probe obligations before pricing.

## Literature

- M. Reed & B. Simon, *Methods of Modern Mathematical Physics*, Academic Press
  (Vol. I 1972, Vol. II 1975), Vol. I §VIII.5 (bosonic Fock space and CCR) and
  Vol. II Ch. X.7 (fermionic Fock space). The CCR/CAR are stated on the
  finite-particle / dense domain; the domain dependence the false `ccr_axiom`
  elided is textbook.
- O. Bratteli & D. W. Robinson, *Operator Algebras and Quantum Statistical
  Mechanics*, Vol. 2, Springer (1981), Prop. 5.2.3. CAR is a *bounded*
  C*-algebra identity (the fermionic field operators are bounded,
  `‖c(f)‖ = ‖f‖`); CCR is not — the bosonic field operators are unbounded.
  This is the literature statement of the asymmetry the sweep found internally.
- R. Haag, *Local Quantum Physics*, Springer (2nd ed. 1996), §II.1.

## Formalization insights

- A `private axiom` asserting a universal operator identity is the maximally
  dangerous honest-count blind spot: no body to scan, not an open sorry, and
  asserted *true*. Two have now fallen to the same probe
  (`creation_adjoint_axiom` s650, `ccr_axiom` s651), both bosonic, both
  unbounded. The fermionic siblings survive *because* they're bounded — which
  is itself a checkable property, not a guess.
- The decisive tractability signal for lifting a per-sector identity to the
  Fock level is whether a "the operator preserves `lp²`" lemma exists. For
  bosonic creation/annihilation it provably *can't* (unbounded). For
  fermionic it *should* (uniform bound) but **hasn't been built** — the gap
  between "the bound is proven" and "the bound is lifted to lp²-membership"
  is the actual remaining work for the CAR discharge.

## In plain language
Picture two warranty cards, each stamped "holds no matter how much you load it." The first card covers a stack of plates that can grow arbitrarily tall — pile on enough and it topples, so the blanket promise is simply false; the session tore that card up and reissued it to cover only "stacks up to N plates," the honest finite case. The second card covers a slot that admits at most one coin, so it physically cannot be overloaded and its blanket promise is genuinely true — that card was double-checked and kept. The deciding question for each was whether the load has a ceiling: the unbounded bosonic creation operators break the always-true claim, while the one-coin-per-slot fermionic operators (Pauli exclusion caps them) keep theirs safe.
Analogy confidence: 80/100

## How this connects to the mass gap

CCR and CAR are the algebraic backbone of free-field second quantization —
the relations the field operators satisfy, which the Wightman/OS
reconstruction consumes. A false CCR axiom silently weakened the bosonic
free-field layer for 412 sessions (s239→s651). Correcting it to the true
finite-particle statement, and confirming the fermionic CAR is genuinely
sound, keeps both halves of the free-field foundation honest. The mass-gap
road cannot rest on an asserted falsehood, and it also must not over-correct
a true statement into a weaker one — the sweep did both jobs.

## What should happen next

1. **Finish the bosonic side: prove `ccr` on the finite-particle domain.**
   The build-queue item is scoped (general sector-CCR + completion lift +
   branch assembly). The s650 `creationH_adjoint` is the lift template.
2. **Discharge `car_axiom` to a theorem.** It's sound and the per-sector
   identity is proved; the one missing piece is the fermionic
   Memℓp-preservation lemma (uniform bound ⟹ image in `lp²`). Build that,
   then lift `car_sector_graded` to the Fock level. Genuine axiom retirement.
3. **Build the pre-attempt axiom gate (hb 349/351).** A check that flags every
   `axiom` whose conclusion is a universal identity over a totalised operator,
   prompting "is the operator bounded? if not, counterexample-probe." This is
   the instrument that audits what we *assert as true* — the missing third
   detector class. Two false axioms in two sessions argue for automating it.
4. **Glance at the remaining FockSpace axioms** (`bosonGramPerm_cons_laplace`,
   the `fermionDualMapExt` family) — combinatorial/algebraic, out of the
   suspect class (not operator-identities-over-totalised), but worth a look.

## Open questions

- Are there universal operator-identity axioms in *other* files (ScalarField,
  the spectral/PVM modules) over totalised unbounded operators? The bosonic
  Fock pattern may recur wherever an unbounded operator was made total by a
  `dite` to dodge domain bookkeeping.
- Is the "uniform per-sector bound ⟹ Memℓp-preservation" lift worth extracting
  as a *general* lemma (parametric over the sector CLM family), so both the
  fermionic CAR discharge and any future bounded-operator Fock lift reuse it?

## Sorry status changes

- `ccr_axiom` (false bosonic CCR axiom) **removed**; `BoseFockSpace.ccr`
  reclassified axiom-discharged → **open sorry** (honest, finite-particle
  domain). Open sorrys 20 → 21; axiom-discharged 76 → 75.
- `car_axiom` kept (sound); `FermiFockSpace.car` unchanged (still
  axiom-discharged against the sound axiom).
- No silent findings; full build clean.

## Session audit (22 dimensions)

- Honest proof: ✅ removed a false axiom, restated `ccr` truthfully on its
  real domain with an honest sorry; did NOT soften to `True` or a vacuous
  close; the finite-particle hypothesis is load-bearing and non-degenerate.
- Did-not-over-correct: ✅ confirmed `car_axiom` sound and *kept* it rather
  than "correcting" a true statement — the negative verdict is part of the
  deliverable.
- Statement verification: ✅ both axioms probed; counterexample found for CCR,
  soundness proven for CAR; both adversarially confirmed.
- Axiom trail: ✅ `ccr` trail shows `sorryAx` (honest open) not a false axiom;
  `car` trail unchanged (sound `car_axiom` + the fermionDualMapExt family).
  Net false-axiom count −1.
- Build: ✅ full `lake build` clean, 8605 jobs.
- Contagion: ✅ `BoseFockSpace.ccr` is used nowhere downstream (ScalarField
  uses `ccr_vacuum`, the proved vacuum case); the added hypothesis breaks
  nothing.

## Files modified

- `PhysProof/Physics/QFT/FreeField/FockSpace.lean` — removed false
  `private axiom ccr_axiom`; restated `ccr` on the finite-particle domain
  (honest sorry); removed its `assert_no_sorry` guard; corrected the
  `car_axiom` docstring (soundness + discharge path) and the fermion-harness
  comment (now records both s650/s651 bosonic false axioms + the fermionic
  safety).
- `META/axiom-class-sweep-ccr-car-2026-06-13.md` — the sweep write-up
  (per-axiom verdicts, the asymmetry, the heuristic, carry-forward).
- `JOURNAL/session-651.md` — this journal.

## Activity log highlights

- `connection` emitted: ccr_axiom is the second false axiom (same pattern),
  car_axiom sound (Pauli-bounded) — root cause the commutator sign.
- Adversarial verifier (Opus, read-only): A (ccr) FALSE-CONFIRMED, B (car)
  TRUE-CONFIRMED.
- Attempt logged: `verification:class-sweep-found-FALSE-then-corrected`.
