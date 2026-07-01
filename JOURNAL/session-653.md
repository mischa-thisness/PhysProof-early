# Session 653 — 2026-06-13 ("The false axiom became a theorem: bosonic CCR on the finite-particle domain")

**Act 1 — What happened**

## Goal

Land session 651's explicit #1 carry-forward: **prove `ccr` on the
finite-particle domain.** Session 650 found `creation_adjoint_axiom` false and
replaced it with a genuine domain-restricted theorem; session 651 ran the same
probe across the sibling set and found `ccr_axiom` (bosonic CCR) was the
*second* false axiom — a universal commutator identity asserted over the
`dite … else 0`-totalised *unbounded* creation/annihilation operators, refutable
by a domain-escaping state. s651 deleted it and restated `ccr` as an honest
`sorry` on the finite-particle domain (`hΨ : ∃ N, ∀ n ≥ N, Ψ.1 n = 0`), with a
scoped build-queue referent: the general sector-level CCR operator identity
(only `ccr_vacuum` proved) + the completion lift (the s650 `creationH_adjoint`
recipe) + finite-support branch assembly, ~200–300 LOC, charter Layer 1, no
Mathlib blocker. The briefing ranked `haagKastler` #1; the narrative,
carry-forward, and heartbeats all agreed: do **not** swing at that masked
phantom (degenerately true via `PEmpty.elim`, refused six sessions). Take `ccr`.

**Outcome: `ccr` is proven.** A genuine ~250-line theorem, sorry-free,
**no `sorryAx`** — the honest replacement for the false s239 `ccr_axiom` is now
complete, not just restated. Full build clean (8605 jobs, all linters pass).

## What we proved

- **`BoseFockSpace.ccr`** (genuine theorem) —
  `a(f)a†(g)Ψ − a†(g)a(f)Ψ = ⟨f,g⟩·Ψ` for `f, g ∈ h` and any finite-particle
  `Ψ ∈ F₊(h)`. Axiom trail: `[propext, Classical.choice, Quot.sound,
  bosonGramPerm_cons_laplace]` — the false axiom is gone, **no `sorryAx`**, and
  the only project axiom is the pre-existing sound combinatorial
  `bosonGramPerm_cons_laplace` (inherited via the component-operator boundedness
  infrastructure that defines `creationH`/`annihilationH`; out of the
  operator-identity-over-totalised suspect class). Genuine 714 → 715, headline
  done 811 → 812, open sorrys 21 → 20.

The proof is six supporting lemmas + the assembly, in three layers:

1. **Algebraic sector CCR** (`ccr_sector_alg_zero`, `ccr_sector_alg_succ`) on the
   symmetric powers `Sym[ℂ]^n h`. Built on pure-tensor generators via the
   existing `creationFun_tprod` / `annihilationFun_tprod`, then extended to all
   of `Sym^n` by `SymmetricPower.span_tprod_eq_top` + `LinearMap.ext_on`. The
   two helper computations `ann_cre_tprod` / `cre_ann_tprod` show the
   `j = 0` annihilation contraction yields the `⟨f,g⟩` term and the remaining
   `j = i.succ` contractions cancel `a†(g)a(f)` *termwise*.
2. **Completion lift** (`ccr_sectorH_zero`, `ccr_sectorH_succ`) to the
   Hilbert-completion operators `creationH`/`annihilationH` via
   `UniformSpace.Completion.induction_on` + continuity (the `creationH_adjoint`
   s650 template), reducing on the dense coe-image through
   `ContinuousLinearMap.completion_apply_coe` + `Completion.coe_sub`/`coe_smul`.
3. **Finite-particle assembly** (`creation_memℓp_of_finite`,
   `annihilation_memℓp_of_finite`, then `ccr`): on a finite-particle state the
   creation/annihilation component functions have finite support, so every
   `dite (Memℓp …)` in the operator definitions takes its good branch; the four
   branches resolve and each Fock sector reduces to `ccr_sectorH_{zero,succ}`.

**Act 2 — How it was done**

## How it was done

A single-session inline build in `main` — no worktree proof delegation
(confirmed dead since s645–649: sandboxed agents have no oleans, can't
typecheck). Recon was inline grep + targeted reads of the existing FockSpace
machinery; every lemma was written and compiled against the real (warm) oleans,
iterating on build errors.

The session opened with the s651-mandated **probe before pricing** (hb 352): read
the actual obligation before trusting the ~250 LOC label. The probe paid off in
the *de-risking* direction — the feared hard step turned out easy (see below) —
so the estimate held and the build was tractable in one sitting.

## What worked / what didn't

- **Worked: the probe de-risked the crux.** I went in braced for the CCR
  cancellation to be a permutation inside the symmetric-power quotient (the
  `tprod_equiv` bookkeeping that eats a session). It isn't:
  `(Fin.cons g v) ∘ succAbove(i.succ) = Fin.cons g (v ∘ succAbove i)` is an
  *exact function equality* via `Fin.succ_succAbove_succ` (position 0 ↦ g,
  position k.succ ↦ v(succAbove i k) on both sides). The two sums cancel
  termwise; no quotient reasoning. The five-minute probe that usually surfaces a
  missing lemma instead found the hard part was already easy.
- **Worked: `SymmetricPower.span_tprod_eq_top` + `LinearMap.ext_on`** for the
  generators→all-of-`Sym^n` extension. Phrasing the sector identity as an
  equality of composed `LinearMap`s and discharging it on the tprod spanning set
  is clean; the `comp`/`sub`/`smul • id` packaging is then unfolded by *defeq*
  (`suffices … from LinearMap.congr_fun key x` + `show`), sidestepping the
  `comp_apply`/`sub_apply` rewrite-matching failures entirely.
- **Didn't (at first): the `BosonNParticleSpaceAlg` instance diamond.**
  `BosonNParticleSpaceAlg h n` is a *non-reducible* `def` for `Sym[ℂ]^n h`, so it
  carries its own module/sub instances (from the `InnerProductSpace.Core`
  construction) that are defeq to but *syntactically distinct* from `Sym`'s
  native ones. `rw [map_smul]`, `rw [map_sum]`, `rw [coe_sub]` all failed to
  match terms that *looked* identical — because `rw`'s terminal `rfl` runs at
  **reducible** transparency and won't unfold the `def`. The fixes: `map_sum`
  via `Eq.trans` (unification, not syntactic matching); `map_smul` via `erw`
  (defeq matching); and the cancellation's residual closed by an *explicit*
  `rfl` (default transparency, which unfolds the def and bridges the diamond).
  The lesson, again: "looks the same" and "is the same instance" are different
  claims, separated by exactly a transparency setting.

## Proof patterns discovered (reusable)

- **Reindex-not-permute for symmetric Fock CCR.** The bosonic
  `[a(f),a†(g)]` cancellation on a generator is an *exact* `Fin.cons`/`succAbove`
  function equality (`succ_succAbove_succ` + `succAbove_zero`), not a
  symmetric-quotient permutation. The leading `⟨f,g⟩` term is the `j=0`
  contraction (`succAbove 0 = succ`, `cons_zero`); everything else cancels
  termwise. This is the cheap route through what reads like quotient
  combinatorics.
- **Defeq-unfold beats rewrite for `LinearMap.comp`/`sub`/`smul•id`.** When a
  sector identity is phrased as a bundled-`LinearMap` equation, unfold the
  application by `show`/`exact LinearMap.congr_fun` (defeq) instead of
  `LinearMap.comp_apply`/`sub_apply` rewrites — the rewrites fail on the
  instance diamond, the defeq path doesn't.
- **Transparency-aware diamond bridging.** For a non-reducible type synonym with
  a derived-instance diamond: `Eq.trans` for sum-push (unification),
  `erw` for the smul/coe rewrites (defeq matching), and a terminal *explicit*
  `rfl` (default transparency) to close the alpha+instance residual that `rw`'s
  reducible-`rfl` leaves open.

## Difficulty calibration

- `ccr`: rated HARD, actually MEDIUM-HARD — reason: over-estimation held (hb 336→349) and the probe de-risked the cancellation; ~250 LOC in one session, cost was plumbing not mathematics.
- `ccr_sector_alg_succ`: rated HARD, actually MEDIUM — reason: feared a `tprod_equiv` symmetric-quotient permutation, but the cancellation is an exact `Fin.cons`/`succAbove` function equality (`succ_succAbove_succ`) — sums cancel termwise, no quotient reasoning.
- `cre_ann_tprod`: rated TRIVIAL, actually MEDIUM — reason: the `BosonNParticleSpaceAlg` instance diamond made `rw [map_sum]`/`rw [map_smul]` fail on defeq-identical terms; needed `Eq.trans` + `erw` + explicit `rfl`.

**Act 3 — Reference**

## Literature

- M. Reed & B. Simon, *Methods of Modern Mathematical Physics*, Academic Press
  (Vol. I 1972), §VIII.5 — bosonic Fock space and the CCR on the dense
  finite-particle domain. The domain dependence the false `ccr_axiom` elided is
  exactly this textbook caveat: `a(f)`, `a†(g)` are unbounded, defined on the
  finite-particle states, and the commutator identity holds *there*.
- O. Bratteli & D. W. Robinson, *Operator Algebras and Quantum Statistical
  Mechanics*, Vol. 2, Springer (1981), Prop. 5.2.3 — the CCR as the defining
  algebraic relation of bosonic second quantization; contrasted with the CAR,
  which (Prop. 5.2.1) is a *bounded* C*-algebra identity. The bounded/unbounded
  asymmetry is precisely why the bosonic axiom was false while the fermionic CAR
  axiom is sound (s651).
- R. Haag, *Local Quantum Physics*, Springer (2nd ed. 1996), §II.1.
- Background framing confirmed against the standard references on
  [Fock space](https://en.wikipedia.org/wiki/Fock_space) (the bosonic Fock
  space as the Hilbert-space completion of the symmetric tensors — exactly the
  `lp`-over-`UniformSpace.Completion (Sym[ℂ]^n h)` construction the proof lifts
  through), the
  [canonical commutation relation](https://en.wikipedia.org/wiki/Canonical_commutation_relation),
  and the [Fock state](https://en.wikipedia.org/wiki/Fock_state) basis. No
  proof-assistant formalization of the CCR on a symmetric-tensor Fock space
  surfaced — consistent with this being novel for the pin.

## Formalization insights

- The full Fock-level CCR is genuinely a *three-layer* result, and each layer
  has a distinct character: pure algebra/combinatorics on `Sym^n` (the
  `succAbove` reindexing), functional-analytic continuity (the completion lift),
  and `lp`-membership bookkeeping (the finite-support `Memℓp` resolution). The
  s650 `creation_adjoint`/`creationH_adjoint` work supplied the middle layer's
  template verbatim — building the adjoint first was the right investment.
- A non-reducible `def` for a type that already has rich instances upstream is a
  standing tax: every operation re-derives instances that don't syntactically
  match the upstream ones, and `rw`-based proofs pay it term by term. This proof
  routed *around* the diamond (`erw`/`Eq.trans`/explicit-`rfl`) rather than
  fixing it; the file's own `gemini-suggest` comment names the diamond as an
  open structural wart. See Open questions.
- `LinearMap.ext_on (span_tprod_eq_top …)` is the clean idiom for "two operators
  on `Sym^n` agreeing on generators agree everywhere" — but `span_tprod_eq_top`
  takes `R`, `ι`, `M` as *explicit* arguments; supply them by name.

## In plain language
Picture a coat-check with two clerks: one hangs a coat on the rack (the creation operator a†), the other pulls one down (the annihilation operator a). Hang-then-grab leaves the rack in a different state than grab-then-hang, and the difference is exactly one coat — because the grabber may pull the very coat just hung, and how often that happens is set by how closely the two coats match (the overlap ⟨f,g⟩); every other coat cancels out term by term. The project had earlier asserted this 'the two orders differ by one' rule as a blanket law, but that law is false when the rack can hold unboundedly many coats; this session proved it honestly for the case where only finitely many coats are ever on the rack.
Analogy confidence: 80/100

## How this connects to the mass gap

CCR is the algebraic backbone of bosonic free-field second quantization — the
relation the field operators satisfy, consumed downstream by the Wightman / OS
reconstruction. A false CCR axiom silently weakened the bosonic free-field layer
for 414 sessions (s239 → s651). Session 651 corrected the *statement*; session
653 now supplies the *proof*. Together with the sound fermionic CAR (kept s651,
discharge still pending), both halves of the free-field foundation are honest:
the bosonic CCR is a genuine theorem on its true domain, no asserted falsehood
beneath the mass-gap road.

## What should happen next

1. **Discharge `car_axiom` to a theorem** (s651 #2). Sound; the per-sector
   identity `car_sector_graded` is proved and the uniform bounds exist. The one
   missing piece is the fermionic Memℓp-preservation lemma (uniform bound ⟹
   image in `lp²`) — the fermionic analogue of `creation/annihilation_memℓp_of_finite`,
   except bounded (so it holds on *all* of `lp²`, not just finite-particle
   states). With `ccr` done, the lift template (`ccr_sectorH_*` →
   `creation_memℓp_of_finite` → assembly) now exists in full and can be mirrored.
2. **Build the pre-attempt axiom gate** (hb 349/351, s651 #3). A check flagging
   every `axiom` whose conclusion is a universal identity over a totalised
   operator, prompting "is the operator uniformly bounded? if not,
   counterexample-probe." Three false-or-suspect axioms across s650–653 argue
   for automating the catch.
3. **Consider de-diamonding `BosonNParticleSpaceAlg`** (making it `reducible`, or
   aligning its module instance with `Sym`'s) so future Fock proofs don't pay the
   `erw`/explicit-`rfl` tax. Touches a load-bearing def across the whole FockSpace
   module — propose, don't unilaterally refactor.

## Open questions

- Is routing *around* the `BosonNParticleSpaceAlg` instance diamond
  (`erw`/`Eq.trans`/explicit-`rfl` scattered through the proof) the pragmatic
  right call, or does it quietly make the proof depend on the wart staying
  exactly where it is — a fragility that a Mathlib bump or an instance
  realignment would expose? The honest answer is: the proof is correct today and
  brittle to that one structural fact.
- Should the "uniform per-sector bound ⟹ Memℓp-preservation" lift be extracted
  as a *general* lemma (parametric over the sector-CLM family) so the fermionic
  CAR discharge and any future bounded-operator Fock lift reuse it (s651 open
  question, now more concrete with `ccr`'s assembly in hand)?

## Sorry status changes

- `BoseFockSpace.ccr` reclassified **open sorry → genuine theorem**. Open
  sorrys 21 → 20; genuine 714 → 715; headline done 811 → 812. Six new private
  supporting lemmas (`creationComponent_tprod`, `annihilationComponent_tprod`,
  `ann_cre_tprod`, `cre_ann_tprod`, `ccr_sector_alg_{zero,succ}`,
  `ccr_sectorH_{zero,succ}`, `creation_memℓp_of_finite`,
  `annihilation_memℓp_of_finite`) — all genuine, all sorry-free.
- No silent findings; full build clean (8605 jobs); `ccr` axiom trail carries
  **no `sorryAx`**.

## Session audit (22 dimensions)

- Honest proof: ✅ `ccr` proves the original claim on its real domain — no
  `True`/vacuous softening, no conditional-form repackaging. The finite-particle
  hypothesis `hΨ` is load-bearing (it resolves the `dite` branches) and
  non-degenerate (finite-particle states exist — the vacuum, every n-particle
  state). It is NOT taken as the conclusion.
- Axiom-clean: ✅ `#print axioms` = `[propext, Classical.choice, Quot.sound,
  bosonGramPerm_cons_laplace]` — no `sorryAx`, no false axiom; the one project
  axiom is pre-existing, sound (combinatorial), and inherited, not introduced.
- Did-not-over-claim: ✅ the result is the finite-particle CCR, exactly as s651
  scoped — not a claim about all of `F₊(h)` (which would be false, per the s651
  counterexample). The docstring states the domain restriction plainly.
- Statement verification: ✅ statement is s651's corrected one; the probe
  confirmed the cancellation structure before the build.
- Build: ✅ full `lake build` clean, 8605 jobs, all linters pass.
- Contagion: ✅ purely additive — six new private lemmas + a closed theorem;
  nothing downstream changed (ScalarField uses `ccr_vacuum`, untouched).

## Files modified

- `PhysProof/Physics/QFT/FreeField/FockSpace.lean` — proved `BoseFockSpace.ccr`;
  added the algebraic sector CCR (`ccr_sector_alg_{zero,succ}` + the
  `creationComponent_tprod`/`annihilationComponent_tprod`/`ann_cre_tprod`/`cre_ann_tprod`
  helpers), the completion lift (`ccr_sectorH_{zero,succ}`), and the
  finite-particle Memℓp resolution (`creation_memℓp_of_finite`,
  `annihilation_memℓp_of_finite`).
- `heartbeats.md` — heartbeat 354 (the false axiom became a theorem, through the
  diamond).
- `JOURNAL/session-653.md` — this journal.

## Activity log highlights

- `discovery` emitted: the feared CCR cancellation is an exact `Fin.cons`/`succAbove`
  function equality, not a quotient permutation — sector identity de-risked.
- `stuck` emitted: the `BosonNParticleSpaceAlg` smul/sub instance diamond
  (non-reducible def) — `rw`'s reducible-`rfl` won't bridge it; `erw` + explicit
  default-transparency `rfl` does.
- `milestone` emitted: `ccr` proved, genuine, no `sorryAx`.
