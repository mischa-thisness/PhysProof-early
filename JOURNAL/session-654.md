# Session 654 — 2026-06-14 ("The fermionic sibling, discharged: CAR on all of F₋(h)")

**Act 1 — What happened**

## Goal

Land session 653's explicit #1 carry-forward: **discharge `car_axiom` to a
theorem.** The arc is now three sessions long. Session 650 found
`creation_adjoint_axiom` false; session 651 ran the probe across the sibling set,
found `ccr_axiom` (bosonic CCR) was a *second* false axiom (a universal commutator
identity over the `dite`-totalised *unbounded* bosonic operators, refutable by a
domain-escaping state) and classified the suspect class — and confirmed the
*fermionic* `car_axiom` is **sound**, not false: fermionic creation/annihilation
are bounded by `‖f‖` uniformly (Pauli exclusion), so their `dite` bad branch is
unreachable. Session 653 *proved* the bosonic `ccr` on the finite-particle
domain. Session 654 closes the fermionic half: the sound-but-undischarged
`car_axiom` is now a genuine theorem.

The briefing again ranked the degenerate phantom
`haagKastler_…_unconditional` as #1; the LLM narrative, the strategic
carry-forward, and heartbeat 354 all agreed — do **not** swing at it (degenerately
true via `PEmpty.elim`, refused seven sessions). Take `car`.

**Outcome: `car` is proven.** The s239 `private axiom car_axiom` is deleted and
`FermiFockSpace.car` is a genuine tactic proof. Full `lake build` clean (8605
jobs, all linters pass). Axiom trail:
`[propext, Classical.choice, Quot.sound, fermionDualMapExt(_add/_smul/_ιMulti)]`
— **no `sorryAx`, no `car_axiom`**; the only project axioms are the pre-existing,
sound `fermionDualMapExt` family (inherited via the exterior-power adjoint
machinery — out of the suspect "operator-identity-over-totalised-unbounded"
class, exactly as the s651 carry-forward #15 noted), analogous to `ccr`
inheriting `bosonGramPerm_cons_laplace`.

## What we proved

- **`FermiFockSpace.car`** (genuine theorem) —
  `c(f)c†(g)Ψ + c†(g)c(f)Ψ = ⟨f,g⟩·Ψ` for all `f, g ∈ h` and **every**
  `Ψ ∈ F₋(h)` — no domain restriction. This is the structural asymmetry with the
  bosonic `ccr` (s653), which needs the finite-particle hypothesis: the boson
  operators are unbounded (`‖a(f)‖ₙ ~ √(n+1)·‖f‖`) and can escape `lp²`, so the
  unrestricted identity is *false*; the fermion operators are uniformly bounded
  by `‖f‖`, so the image of any `Ψ ∈ lp²` stays in `lp²` and the `dite` always
  takes its good branch. The anticommutator's *subtracted* cross term is the root
  cause — where the boson commutator's added term grows without bound, the
  fermion's is capped at `‖f‖` (Pauli).

The discharge is a mirror of the s653 `ccr` three-layer template, plus one
genuinely new ingredient. Ten new sorry-free lemmas:

1. **Uniform completion bound** (`fermionicCreationH_norm_le`,
   `fermionicAnnihilationH_norm_le`): `‖·‖ ≤ ‖f‖·‖y‖` on the Hilbert-completion
   operators, uniform in the sector index. Proved by `Completion.induction_on`
   + `completion_apply_coe` + `norm_coe` + the s333 component bounds. The genuinely
   new piece versus `ccr` (whose per-sector bound is *not* uniform — it grows).
2. **Memℓp on all of `lp²`** (`fermi_creation_memℓp`, `fermi_annihilation_memℓp`):
   for ANY `Ψ` the image sequence is square-summable, by `memℓp_gen` + domination
   against `‖f‖²·‖Ψₙ‖²` (`Summable.of_nonneg_of_le`, the tail via
   `Summable.comp_injective`, `Real.rpow_le_rpow`/`mul_rpow`). The contrast with
   the bosonic `creation_memℓp_of_finite` (finite-support only) is the whole point.
3. **General-`f,g` algebraic sector CAR** (`car_sectorAlg_zero`,
   `car_sectorAlg_succ`): generalize the proved `f=g` lemmas
   (`fermion_car_sector_{zero,succ}`) to general `f,g`, from `car_sector_graded`.
4. **Sector CAR on the completion** (`car_sectorH_zero`, `car_sectorH_succ`):
   lifted through `UniformSpace.Completion.induction_on` + continuity — the
   `ccr_sectorH_*` idiom, with `+`/`coe_add` instead of `−`/`coe_sub`.

Plus the extraction of `fermionicAnnihilationComponent_norm_le` (the pointwise
uniform `‖f‖` bound) from the existential `fermionicAnnihilationComponent_bounded`,
which now delegates to it (single source of truth — the existential hides `C`,
which the per-sector summability argument cannot consume).

**Act 2 — How it was done**

## How it was done

A single-session inline build in `main` — no worktree proof delegation (dead
since s645–649; sandboxed agents have no oleans). Recon was inline grep +
targeted reads of the existing fermionic CAR machinery (`car_sector_graded`,
`fermion_car_sector_{zero,succ}`, `fermionic{Creation,Annihilation}H`,
`creation`/`annihilation` defs), then the s653 `ccr` template read in full as the
spine to mirror. Every lemma written and compiled against the warm oleans,
iterating on build errors.

The session opened with the recon-pins-everything discipline (hb 349): I read the
*obligation* — what `car` literally claims, how `creation`/`annihilation` resolve
their `dite`, what `car_sector_graded` already gives — before pricing. The probe
paid off in the de-risking direction: the algebraic sector CAR was already a
proved theorem, so the discharge never had to re-enter the symmetric-quotient /
combinatorial layer that taxed `ccr`'s `cre_ann_tprod`.

## What worked / what didn't

- **Worked: the s653 template mirrored almost verbatim.** `car_sectorH_zero/_succ`
  are line-for-line `ccr_sectorH_zero/_succ` with `c`/`fermionic*`/`+`/`coe_add`
  substituted for `a`/`*`/`−`/`coe_sub`. The completion-lift idiom
  (`completion_apply_coe` → `coe_add`/`coe_smul`) ported directly. The assembly
  (`car`) is `ccr`'s assembly with the finite-particle bookkeeping *deleted*
  (the Memℓp witnesses hold unconditionally).
- **Worked: the diamond probe was right.** Task #2 predicted that because
  `car_sector_graded` is already proved, `car`'s discharge would only touch the
  *localized* completion-lift `erw`/`coe_add` bridges (which `ccr` already paid),
  not the algebraic-sector diamond combinatorics. Confirmed: the only diamond
  contact was the `erw [← coe_add]` in `car_sectorH_succ` and two `congr 1`
  closers in `car_sectorAlg_*`. No `BosonNParticleSpaceAlg`-style re-derivation.
  **De-diamonding was not required for `car`** — so no Level-2 refactor proposal.
- **Didn't (at first): a *second* flavor of the instance diamond — norms.** The
  per-sector norm bound's base case (`‖c†(f)↑a‖ ≤ ‖f‖·‖↑a‖` on coe points) would
  not close: `simp only [UniformSpace.Completion.norm_coe]` "made no progress".
  Diagnosis: `‖·‖` on `FermionNParticleSpace h n` is
  `inferInstanceAs (NormedAddCommGroup (HilbertExteriorPower …))` — a different
  *instance head* than the `Completion` instance `norm_coe` is stated against,
  even though the two are definitionally equal. `rw`/`simp` match syntactically up
  to instances and won't bridge it. Fix: a defeq `change` to a Completion-typed
  goal flips the norm instance, then `norm_coe` fires. The s653 wart taxes norms,
  not just smul.
- **Didn't (briefly): a double docstring.** Extracting the annihilation norm bound
  left the old theorem docstring stacked above the new lemma's docstring →
  `unexpected token '/--'; expected 'lemma'`, which desync'd the parser and
  cascaded into spurious downstream errors. Deleting the stale docstring cleared
  all of them.
- **Didn't (briefly): `ℝ≥0∞` notation.** `FockSpace.lean` does not
  `open scoped ENNReal`, so `(2 : ℝ≥0∞).toReal` was an "expected token". Switched
  to the full name `(2 : ENNReal).toReal` (same term, no notation needed).

## Proof patterns discovered (reusable)

- **Bounded ⟹ Memℓp on all of `lp²` (the uniform-bound Fock lift).** When the
  per-sector operators carry a *uniform* norm bound `C` (independent of the sector
  index), the Fock-level image of any `Ψ ∈ lp²` is square-summable: `memℓp_gen` +
  `Summable.of_nonneg_of_le` dominating `‖Tₙ(Ψ_shift)‖^q` by `C^q·‖Ψ_shift‖^q`,
  with the tail/shift handled by `Summable.comp_injective (add_left_injective 1)`
  and the squaring by `Real.rpow_le_rpow`/`Real.mul_rpow`. This is the template
  for lifting *any* bounded sector-operator family to a bounded Fock operator —
  the fermionic analogue of, and the general successor to, the bosonic
  finite-support `*_memℓp_of_finite`.
- **Defeq `change` to flip a wrapper-def's instance head.** A `def`-wrapped type
  (`FermionNParticleSpace = HilbertExteriorPower = Completion`) re-declares its
  norm/smul/module instances via `inferInstanceAs`. A Mathlib lemma stated against
  the *underlying* type's instance won't `rw`/`simp`-match the wrapper's instance,
  though they're defeq. `change`-ing the whole goal to the underlying-typed form
  (e.g. `‖(x : UniformSpace.Completion E)‖ …`) re-synthesizes the underlying
  instance and lets the lemma fire. The transparency-aware sibling of s653's
  `erw`/explicit-`rfl` smul bridge, for norms.
- **Mirror, don't re-derive, the sibling lift.** With one half of a boson/fermion
  pair proved, the other half's completion lift is a substitution (`+`↔`−`,
  `coe_add`↔`coe_sub`, the relevant `*Component`/`*H` names) provided the algebraic
  sector identity already exists. The cost is in the *new* ingredient (here the
  uniform bound), not the scaffold.

## Difficulty calibration

- `car` (discharge): rated MEDIUM (s653/s651 carry-forward), actually MEDIUM —
  reason: the s653 template held and the sector CAR was pre-proved, so the only
  real work was the uniform-bound Memℓp lemma; the surprises were two instance-
  diamond skirmishes (norm flavor + double-docstring), both plumbing not math.
- `fermionic*H_norm_le`: rated TRIVIAL, actually MEDIUM — reason: the norm-instance
  diamond (`HilbertExteriorPower` vs `Completion` head) blocked `norm_coe`; needed
  a defeq `change` to flip the instance, a wrinkle not present on the boson side
  (which never proved a completion norm bound).
- `fermi_*_memℓp`: rated MEDIUM, actually MEDIUM — reason: the summability/rpow
  domination went through cleanly once the exponent was kept as
  `(2:ENNReal).toReal` symbolically and the tail handled by `comp_injective`.

**Act 3 — Reference**

## Literature

- M. Reed & B. Simon, *Methods of Modern Mathematical Physics*, Vol. II
  (Academic Press, 1975), §X.7 — the fermionic Fock space as the Hilbert
  completion of the exterior powers, and the boundedness theorem (Thm X.41):
  fermionic creation/annihilation are bounded operators with
  `‖c(f)‖ = ‖c†(f)‖ = ‖f‖`. This uniform bound is exactly what makes `car` hold
  on all of `F₋(h)` — the formal counterpart of the textbook "they extend to
  bounded operators on all of `ℱ`".
- O. Bratteli & D. W. Robinson, *Operator Algebras and Quantum Statistical
  Mechanics*, Vol. 2 (Springer, 1981), Prop. 5.2.1–5.2.2 — the CAR as the
  defining relation of a *bounded* C*-algebra, contrasted with the CCR
  (Prop. 5.2.3), which is unbounded. The bounded/unbounded asymmetry is precisely
  why the fermionic `car_axiom` was sound while the bosonic `ccr_axiom` was false
  (s651) — and why the fermionic discharge needs no domain hypothesis.
- J. Dereziński & C. Gérard, *Introduction to Representations of the Canonical
  Commutation and Anticommutation Relations* (the standard modern reference) —
  the CAR algebra `CAR(H)` as a universal unital C*-algebra with
  `a(f)a(g)* + a(g)*a(f) = ⟨f,g⟩·𝟙` and `‖a(f)‖ = ‖f‖`.
- "Boundedness properties of fermionic operators" ([arXiv:0911.4438](https://arxiv.org/abs/0911.4438))
  — confirms the boundedness/norm structure used here.
- Background framing confirmed against the standard references on the
  [canonical anticommutation relations](https://en.wikipedia.org/wiki/Canonical_commutation_relation)
  and [fermionic Fock space](https://en.wikipedia.org/wiki/Fock_space). No
  proof-assistant formalization of the CAR on a (completed) exterior-power Fock
  space surfaced — consistent with this being novel for the pin (as with `ccr`,
  s653).

Sources:
- [Boundedness properties of fermionic operators (arXiv:0911.4438)](https://arxiv.org/abs/0911.4438)
- [Construction of the unitary free fermion Segal CFT (arXiv:1608.02095)](https://arxiv.org/pdf/1608.02095)
- [Introduction to Representations of the CCR and CAR (Dereziński–Gérard)](https://www.researchgate.net/publication/226576103_Introduction_to_Representations_of_the_Canonical_Commutation_and_Anticommutation_Relations)

## Formalization insights

- The CAR discharge is genuinely *easier* than the CCR proof it mirrors, despite
  the same three-layer shape — and the reason is physics, not Lean. Boundedness
  collapses the hardest layer: the bosonic `ccr` needs the finite-particle
  hypothesis to resolve the `dite` (because the unbounded operators escape `lp²`),
  and that hypothesis threads through the whole assembly; the fermionic uniform
  bound discharges the `dite` for *all* states, deleting the bookkeeping. The
  Lean difficulty tracks the operator theory exactly: the place the boson is hard
  (domain control) is the place the fermion is free.
- The "uniform per-sector bound ⟹ Memℓp-preservation" lift (s653 open question 2)
  is now concrete and arguably *should* be extracted as a general lemma parametric
  over the sector-CLM family — any future bounded-operator Fock lift (e.g. the
  number operator's bounded pieces, or a bounded field smearing) would reuse it
  verbatim. Held as a carry-forward rather than done speculatively (no second
  consumer yet — the YAGNI line).
- The instance-diamond wart now has two confirmed faces: smul (s653) and norm
  (s654). Both are bridged by the same principle — force the underlying-type view
  at default transparency (`erw`/explicit-`rfl` for smul, `change` for norm) — but
  each bridge is a tax. The structural question (de-diamond the def vs keep
  routing around) is now better-posed: two sessions of evidence say the routes are
  *localized and cheap per use*, which is a real argument for leaving the def as-is
  until a third consumer makes the aggregate tax visible.

## In plain language
Picture a coat-check where every hook holds at most one coat (that one-coat-per-hook rule is the Pauli exclusion that defines fermions). Two clerks work it: one hangs a coat, one takes one down. This session proves a balancing law that had previously just been assumed: doing the hang and the take in both orders and adding the two results always equals a fixed overlap tally between the two coats, no matter how many coats are already on the racks. The proof works because each single hang or take is capped in size (a hook can never overflow), so the operation never swamps the count — unlike the previous session's boson version, where a hook could hold unlimited coats and the same law only balanced if you started with a finite pile.
Analogy confidence: 80/100

## How this connects to the mass gap

The CAR is the algebraic backbone of fermionic free-field second quantization —
the relation the fermion field operators satisfy, consumed downstream by the
Wightman / OS reconstruction (the matter sector of any gauge theory with quarks).
For 415 sessions (s239 → s654) the fermionic CAR sat as a Mathlib-debt axiom;
it is now a theorem. Together with s653's bosonic `ccr`, **both halves of the
free-field foundation are honest theorems on their true domains**: the bosonic
CCR on the finite-particle domain, the fermionic CAR on all of `F₋(h)`. The
suspect "operator-identity-over-`dite`-totalised" class — which produced two
*false* axioms (s650, s651) — is now fully cleared on the FockSpace free-field
layer: every member is either proved (`creation_adjoint`, `ccr`, `car`) or
deleted. No asserted operator falsehood remains beneath the mass-gap road here.

## What should happen next

1. **Extract the general bounded-Fock-lift lemma** (s653 open Q2, now ripe): the
   "uniform per-sector bound ⟹ Memℓp on all `lp²`" argument is duplicated across
   `fermi_creation_memℓp` / `fermi_annihilation_memℓp` and would serve any future
   bounded sector-operator family. Parametrize over the CLM family + the uniform
   constant. EASY–MEDIUM; do it when a second consumer appears (number operator,
   field smearing), not speculatively.
2. **Build the pre-attempt axiom gate** (hb 349/351, s651 #3, still open). A check
   flagging every `axiom` whose conclusion is a universal identity over a totalised
   operator, prompting "is the operator uniformly bounded? if not,
   counterexample-probe." The class now has confirmed false members (CCR,
   creation-adjoint) *and* confirmed sound-then-discharged members (CAR) — the gate
   would have routed all three correctly. Two false axioms in three sessions argue
   for automating the catch.
3. **Decide the `BosonNParticleSpaceAlg` / `FermionNParticleSpaceAlg` diamond**
   (s653 #3, propose-don't-refactor). Two sessions of evidence: the routes around
   the diamond (smul + norm) are localized and cheap *per use*, but each new Fock
   proof pays them. With both CCR and CAR done, the next consumer is the extraction
   in #1 — a good moment to weigh making the defs `reducible` (or aligning their
   instances with the upstream powers) once, versus paying the tax a third time.
   Level-2; propose.
4. **Do NOT swing at `haagKastler_…_unconditional`** (ranked #1, degenerate). Eight
   refusals now; degenerately true via `PEmpty.elim`, no non-gameable strengthening
   expressible until the Lorentzian-metric + algebra layers exist. The ranking
   pipeline still cannot see witness-shallowness on open sorrys.

## Open questions

- With both the false (bosonic, unbounded) and sound (fermionic, bounded) members
  of the suspect class now resolved, is the *boundedness* of the totalised operator
  the complete discriminant for soundness, or merely sufficient? A totalised
  operator that is unbounded but whose `dite` bad branch is still
  measure-zero-unreachable on a dense domain could be sound-but-domain-restricted
  (like `ccr`). The discriminant "bounded ⟹ all states / unbounded ⟹
  finite-particle-or-false" held 3-for-3; is there a fourth case?
- Should the instance-diamond bridges (now two flavors, smul + norm) be read as a
  standing argument *for* de-diamonding the n-particle-Alg defs? Each session that
  routes around them is correct today and one Mathlib-bump away from re-proving the
  bridges. The honest answer remains: the proofs are correct now and locally
  brittle to that one structural fact — and the brittleness is bounded by how many
  bridges exist (currently a handful, all in `FockSpace.lean`).

## Sorry status changes

- `FermiFockSpace.car` reclassified **axiom-discharged → genuine theorem**
  (`.sorry-db`: `theorem car | proof_kind = genuine | status = done`). The s239
  `private axiom car_axiom` is deleted (one fewer project axiom). Ten new
  sorry-free private lemmas (`fermionic{Creation,Annihilation}H_norm_le`,
  `fermionic{Creation,Annihilation}Component_norm_le`,
  `fermi_{creation,annihilation}_memℓp`, `car_sectorAlg_{zero,succ}`,
  `car_sectorH_{zero,succ}`) plus the delegated existential
  `fermionicAnnihilationComponent_bounded`.
- `#print axioms PhysProof.FermiFockSpace.car` =
  `[propext, Classical.choice, Quot.sound, fermionDualMapExt, fermionDualMapExt_add,
  fermionDualMapExt_smul, fermionDualMapExt_ιMulti]` — no `sorryAx`, no `car_axiom`;
  the four `fermionDualMapExt*` are pre-existing, sound (algebraic, out of the
  suspect class), inherited not introduced.
- **Honest-count note (s648 instrument caveat).** The per-entry classification is
  correct (`car` = genuine in `.sorry-db`). The `classify-proof-kind.py` aggregate
  still printed `axiom-discharged 76 / genuine 715` unchanged this session — a
  report-join staleness between `classify-proof-kind.py` and `axiom-discharge.py`
  (which freshly reports 72 findings, `car` absent). Reported as ground truth, not
  fudged; `make end`'s authoritative rescan reconciles the aggregate. The
  scientific facts are the build, the axiom trail, and the `assert_no_sorry`.

## Session audit (22 dimensions)

- Honest proof: ✅ `car` proves the original claim on its real domain (all of
  `F₋(h)`) — no `True`/vacuous softening, no conditional-form repackaging. The
  Memℓp hypotheses are *discharged*, not assumed; the statement takes no
  domain hypothesis (and correctly so — the bound makes it unconditional).
- Axiom-clean: ✅ `#print axioms` carries no `sorryAx`, no `car_axiom`; the
  inherited `fermionDualMapExt` family is pre-existing and sound.
- Did-not-over-claim: ✅ the result is the full-domain CAR, which the uniform
  bound genuinely supports (contrast `ccr`, where the analogous unrestricted
  claim is false). The docstring states this explicitly.
- Statement verification: ✅ statement is the s239 `car_axiom`'s, verbatim, now
  proved; the soundness probe (s651) confirmed it before the build.
- Build: ✅ full `lake build` clean, 8605 jobs, all linters pass.
- Contagion: ✅ purely additive — ten new private lemmas + a discharged theorem;
  downstream consumers of `car` see the same statement (axiom → theorem is
  transparent to them).

## Files modified

- `PhysProof/Physics/QFT/FreeField/FockSpace.lean` — discharged `car_axiom` (deleted
  the axiom; proved `FermiFockSpace.car`); added the uniform completion bounds
  (`fermionic{Creation,Annihilation}H_norm_le`), the pointwise component bounds
  (`fermionic{Creation,Annihilation}Component_norm_le`, the latter extracted from
  `fermionicAnnihilationComponent_bounded` which now delegates), the Memℓp lemmas
  (`fermi_{creation,annihilation}_memℓp`), the general-`f,g` algebraic sector CAR
  (`car_sectorAlg_{zero,succ}`), and the completion lift
  (`car_sectorH_{zero,succ}`); refreshed the now-stale `car_axiom`-is-sound
  narrative comments to record the discharge.
- `JOURNAL/session-654.md`, `JOURNAL/session-654.svg` — this journal + session art.
- `heartbeats.md` — heartbeat 355.

## Activity log highlights

- `strategy` emitted: mirror the s653 `ccr` template but drop the finite-particle
  hypothesis — fermionic ops are uniformly `‖f‖`-bounded (Pauli), Memℓp holds on
  all `lp²`.
- `discovery` emitted: the second diamond flavor — `norm_coe` won't unify across
  the `HilbertExteriorPower` vs `Completion` norm-instance head; a defeq `change`
  bridges it.
- `proved` + `milestone` emitted: `car_axiom` discharged → genuine theorem; both
  free-field foundation axioms (CCR s653, CAR s654) now honest.
