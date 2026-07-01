# Session 686 — 2026-06-22

> Validation-derivation vein: three physics benchmarks crossed from
> *asserted literal* to *kernel-derived theorem* in one iteration —
> the Mermin quantum value `M = 4`, the Bell singlet correlation
> `⟨σZ⊗σZ⟩ = −1`, and the AC Josephson relation `V = (ℏ/2e)·dφ/dt`.
> Ten new axiom-clean theorems; full build 8620 clean.

## Goal

Continue the autonomous proof loop on the verified-dry pool. The ranker's
top-three (`Wightman→OS`, `haagKastler`, `latticeGap`) are sealed-by-design
or charter-multi-session — the briefing's own narrative says *do not
re-swing them*. The honest road is the **validation-derivation vein**: take
a kernel-proved physics theorem and use it to turn an *asserted* dashboard
benchmark literal into a *derived* one (the missing fifth part of the
`TestablePrediction` scaffold, per `docs/VALIDATION-AS-PROOF.md`).

The session's enabling predecessor was `mermin_ghz_value`
(`merminOp *ᵥ ghzState = 4 • ghzState`, committed `ddd5787d7`): the GHZ
state value computed from the concrete Pauli–Kronecker operator algebra.
With the eigenvalue `4` in hand, the wiring became landable.

## What we proved

Three asserted→derived landings, all reusing the s686 vector-Kronecker
mixed-product bridge `kron_mulVec_vKron`:

1. **Mermin quantum value `M = 4` (primary).** Three theorems in
   `Validation/QuantumInfo/MerminGHZTest.lean`:
   - `ghzState_ne_zero` — the GHZ state is a genuine nonzero vector
     (its `|000⟩` component is `1`).
   - `mermin_ghz_eigenvalue_unique` — `4` is *the* Mermin eigenvalue:
     any `c` with `M|GHZ⟩ = c|GHZ⟩` equals `4` (read off the nonzero
     `|000⟩` component).
   - `mermin_quantum_value_matches_derived` — the benchmark literal
     `mermin_ghz_qm_ideal.value = 4`, cast to ℂ, **is** that unique
     kernel-derived eigenvalue.

2. **Bell singlet operator correlation `⟨σZ⊗σZ⟩ = −1` (second).**
   New operator content in `Physics/Quantum/MerminGHZ.lean`
   (`σZ_mulVec_e0/e1`, `singletState = |01⟩ − |10⟩`, `ZZ_mulVec_singlet`),
   plus a cross-reference trio in `Validation/ParticlePhysics/BellTest.lean`
   (`singletState_ne_zero`, `singlet_ZZ_eigenvalue_unique`,
   `singlet_correlation_matches_derived`) tying the eigenvalue `−1` to
   `quantumCorrelation_singlet 0 0 = −cos 0 = −1`. This is the *first
   operator-level singlet correlation* in the repo — `BellTheorem` had only
   the `−cos` formula.

3. **AC Josephson relation `V = (ℏ/2e)·dφ/dt` (third).** Three theorems in
   `Physics/CondensedMatter/JosephsonRelation.lean` Part A′
   (`josephsonPhase`, `josephsonPhase_hasDerivAt`, `josephson_ac_voltage`)
   wired into `Validation/CondensedMatter/JosephsonTest.lean` via
   `shapiro_step_matches_ac_relation`. The AC *structure*
   `dφ/dt = (2e/ℏ)V` is now a theorem (was a docstring claim), the
   time-domain twin of s676's DC flux quantum `Φ₀ = h/(2e)`.

## How it was built

Hybrid: scout inline, then a read-only recon workflow. After landing the
Mermin wiring inline (high-confidence, all terrain in hand), a 4-agent
read-only workflow ran in parallel: three agents ranked the pass-5
candidates (Bell singlet, MT-from-Robertson, AC-Josephson), and one ran a
fail-closed adversarial honesty audit of the Mermin wiring. The agents did
**not** build Lean (the worktree-no-oleans constraint, memory s649) — they
read and reported. Their structured verdicts drove target selection; the
proofs themselves were all written and built inline in `main`.

Each landing followed the s686 template exactly: `simp only [..σ-actions,
kron_mulVec_vKron, smul_vKron_*..]` then `module` for the eigenvector
lemmas; a component-read (`congrFun … ((0,0),0)`) for the eigenvalue
uniqueness, avoiding any `NoZeroSMulDivisors (ι → ℂ)` instance question.

## What worked

- **The recon workflow paid off.** The Bell agent's drop-in plan (σZ
  actions + `singletState` + `ZZ_mulVec_singlet`) built first try; the AC
  agent named the exact Mathlib lemmas (`hasDerivAt_const_mul`,
  `HasDerivAt.const_add`, `HasDerivAt.deriv`) and the existing benchmark
  (`shapiro_step_10ghz`). Both confidence ≥0.83, zero named blockers, both
  correct.
- **Empirical falsifiability test.** For the Mermin wiring, flipping the
  literal `value := 4 → 3` and rebuilding **fails** — the
  `(3 : ℂ) = 4` step is unprovable. The benchmark is genuinely locked to
  the operator computation, not decoratively cross-referenced.
- **One brick, three witnesses.** `kron_mulVec_vKron` (the s686 vector
  mixed-product property) is factor-count-general: it drove the 3-qubit
  GHZ value (`M = 4`) and the 2-qubit singlet (`ZZ = −1`) with identical
  tactic shape.

## Difficulty calibration

- `mermin_quantum_value_matches_derived`: rated EASY, actually EASY — built first try; the only step was a `norm_num` cast `(4:ℚ→ℂ)` then `exact mermin_ghz_value`.
- `mermin_ghz_eigenvalue_unique`: rated MEDIUM, actually EASY — the component-read (`congrFun … ((0,0),0)`) sidestepped the `NoZeroSMulDivisors (ι → ℂ)` worry entirely; no instance hunt needed.
- `ZZ_mulVec_singlet`: rated MEDIUM, actually EASY — `module` closed the singlet eigenvector exactly as it closed the four GHZ lemmas; only new brick was the σZ basis action.
- `josephson_ac_voltage`: rated EASY, actually EASY — affine-function derivative; `HasDerivAt.const_mul`/`.const_add`/`.deriv` chained as the recon predicted, no massage.

The honest read: the operator substrate (s680–686) was the hard
multi-session work; these wirings are its harvest, which is why all four
built first try.

## Proof patterns discovered

- **`*ᵥ` needs `open scoped Matrix`; `⊗ₖ` needs `open scoped Kronecker`.**
  BellTest had neither — added `open scoped Matrix Kronecker` in the new
  section.
- **`BellTheorem` is root-namespace** (no `namespace` decl), so
  `quantumCorrelation_singlet` is referenced unqualified from inside
  `namespace PhysProof`.
- **Honesty asymmetry across the three.** Mermin wired to a *measured*
  `Measurement` literal (strongest asserted→derived). Bell wired to a
  *theoretical formula* value (`quantumCorrelation_singlet 0 0`) — a
  genuine operator↔formula consistency cross-check, not a benchmark
  derivation, and only at `θ = 0` (the full `−cos` curve needs rotated
  bases — **not** claimed). AC Josephson derived the relation *structure*
  while the dimensionful `20.68 µV` stays a band literal. Each docstring
  states its scope explicitly.

## Formalization insights

- The fifth `TestablePrediction` scaffold part (the cross-reference theorem) is exactly where "asserted vs derived" lives: parts 1–4 (measurement / bound / consistency / falsifier) all hold even when the theoretical number is a hand-typed literal — only part 5 binds it to a kernel computation.
- Eigenvalue-uniqueness via a single nonzero component is a robust, instance-free idiom: `congrFun` on the eigen-equation at an index where the state is `1` collapses `c • v = λ • v` to `c = λ` with no `NoZeroSMulDivisors` requirement.
- A benchmark can be wired to a *measured literal* (Mermin `4`), a *theoretical formula value* (Bell `quantumCorrelation_singlet 0 0`), or a *relation's structure* (Josephson `dφ/dt = (2e/ℏ)V`) — three distinct provenance strengths, and the docstring must name which one to stay honest.

## Validation

- Full `lake build`: **8620 jobs, all linters passed.**
- `#print axioms` on all 10 new theorems: `[propext, Classical.choice,
  Quot.sound]` only — axiom-clean.
- `assert_no_sorry` on every new theorem.
- Independent fail-closed adversarial audit (4-agent workflow): verdict
  **GENUINE** on the Mermin wiring (not vacuous / circular /
  conditional-form; derived-claim justified; completeness-checked).
- Empirical falsifiability confirmed (Mermin literal `4→3` breaks the
  build).

## In plain language
Three numbers had simply been written by hand onto the project's spec sheet — the Mermin score of 4, a quantum pair's perfect -1 anticorrelation, and the Josephson voltage-versus-frequency relation. This session re-derived each one straight from the underlying gear-work of the quantum operators, like clipping a meter onto a wire to confirm it really carries the voltage printed on its label instead of trusting the sticker. It even checks the seal is tight: scratch out the 4 and write 3, and the machinery refuses to agree — so each printed number is now genuinely pinned to what the math produces, not just asserted next to it.
Analogy confidence: 86/100

## How this connects to the mass gap

Indirectly, via the project's "empirically-certified formal physics"
north star: every benchmark moved from asserted to derived shrinks the
gap between the dashboard's *claimed* validation surface and its *proved*
one. The Mermin/Bell work also feeds the It-from-Bit / nonlocality reading
(local hidden variables ruled out at the operator level), and the
Pauli–Kronecker toolkit is the same `⊗ₖ` machinery the Wightman/Fock
layers use at higher arity.

## Session audit

Honest, disciplined iteration. Did **not** re-swing the sealed top-three
(per briefing narrative). Each landing is a genuine new theorem consuming
prior kernel work, not a softening. Scope honestly stated per-landing.
The recon workflow was used for read-only ranking + an independent honesty
check — not to farm out (non-building) Lean proofs.

## Sorry status changes

None. All ten additions are fresh proved theorems, not sorry closures —
the open count stays **12** (the pool remains genuinely dry of
one-session sorry-closures; the honest road here is construction, not
sorry-ticking).

## Literature

- **Mermin, *Extreme quantum entanglement in a superposition of
  macroscopically distinct states*, PRL 65, 1838 (1990)** — the
  three-particle inequality `|M| ≤ 2` (local realism) vs `M = 4`
  (quantum/GHZ), violation growing exponentially in particle number.
  [PRL](https://link.aps.org/doi/10.1103/PhysRevLett.65.1838). Recent
  follow-on: Yoo et al., *Violation of Qudit Mermin's Inequality*, Adv.
  Quantum Tech. (2026)
  [Wiley](https://advanced.onlinelibrary.wiley.com/doi/full/10.1002/qute.202500925).
- **Greenberger, Horne & Zeilinger (1989)** — the GHZ state and the
  deterministic "all-versus-nothing" refutation of local realism; Pan et
  al., *Nature* 403, 515 (2000) measured `M = 2.83 ± 0.09`
  [DOI](https://doi.org/10.1038/35000514).
- **Bell singlet / EPR correlation** — the QM prediction `−cos(θ_a − θ_b)`,
  perfect anticorrelation `−1` at aligned detectors; the operator form
  `σZ⊗σZ|ψ⁻⟩ = −|ψ⁻⟩` is its eigenvalue at `θ = 0`.
- **Shapiro, PRL 11, 80 (1963)** and the **AC Josephson effect** —
  `V_n = n·h·f/(2e)`; the inverse AC Josephson effect is the basis of all
  primary voltage standards via `K_J = 2e/h`
  ([Josephson voltage standard, Wikipedia](https://en.wikipedia.org/wiki/Josephson_voltage_standard)).
  Contemporary metrology: *Tunable Josephson voltage source for quantum
  circuits* [arXiv:2412.10227](https://arxiv.org/pdf/2412.10227).

## What should happen next

- **MT-from-Robertson** is the remaining named pass-5 candidate but recon
  flagged it **NEEDS-MULTI-SESSION** (general Ehrenfest + fidelity ODE
  unbuilt) — do not one-shot it.
- The CHSH `2√2` ceiling (`BellTest`) stays asserted: it needs the scoped
  C\*-matrix-norm instance (the recurring multi-session piece).
- The validation-derivation vein still has tractable single-session wins
  in the F-family map; keep mining the operator substrate's harvest before
  declaring the vein exhausted. The lesson (heartbeat 395, reconfirmed
  here): a "fatigued"/"blocked" label may be wrong — grep before trusting.

## Reference

- Files: `Physics/Quantum/MerminGHZ.lean`,
  `Validation/QuantumInfo/MerminGHZTest.lean`,
  `Validation/ParticlePhysics/BellTest.lean`,
  `Physics/CondensedMatter/JosephsonRelation.lean`,
  `Validation/CondensedMatter/JosephsonTest.lean`,
  `META/derive-all-validation-physics-roadmap-2026-06-18.md` (pass 5).
- Predecessor: `mermin_ghz_value` (`ddd5787d7`), the vector-Kronecker
  bridge `kron_mulVec_vKron` (s686).
- Recon workflow: 4 read-only agents (3 candidate-scouts + 1 fail-closed
  honesty audit).
