# Session 691 — 2026-06-23

> The CHSH `2√2` ceiling — named for ten sessions as "the multi-session
> holdout, scoped C\*-matrix-norm, do not one-shot it" — moved from **asserted
> literal to derived operator bound** in one session. Not because the estimate
> was wrong, but because the wall was already a door: `PauliCHSH.lean` had the
> concrete Pauli observables, their involutions, cross-commutes, and the
> Landau sum-of-squares identity already built (s676); the only missing brick
> was the *C\*-norm itself* — one `open scoped Matrix.Norms.L2Operator` and
> four `IsSelfAdjoint` lemmas. The abstract ceiling `chsh_tsirelson_ceiling`
> then fired on the concrete operator. `‖C‖ ≤ 2√2` is now a kernel-checked
> operator-norm fact, axiom-clean, wired into the Bell validation node.

## Goal

The validation-derivation roadmap (`META/derive-all-validation-physics-roadmap-2026-06-18.md`)
records seven execution passes that harvested the clean single-session
asserted→derived wins (Mermin `M=4`, Bell singlet `⟨ZZ⟩=−1`, superdense
`2 bits`, asymptotic freedom, …). Its standing carry-forward — reinforced by
the s691 briefing narrative and heartbeat 394 — named exactly one remaining
F2 holdout: **CHSH `2√2`, "scoped C\*-matrix-norm, multi-session."** Heartbeat
394 reframed it: *the C\*-matrix-norm instance is a door you may install
yourself, not a wall to wait behind.* This session installed the door.

The 12 open sorrys are all charter-blocked (`Wightman→OS`, `uv_stability`,
`horizontalLift`) or permanent-by-design; none was an honest single-session
target. Per the project's own doctrine — *steer by the roadmap's F-family map
and recon, not the ranker* — the genuine frontier was the asserted→derived
ceiling, not the sealed ranked top-three.

## What we shipped

**1. The concrete Tsirelson ceiling** — `PhysProof/Physics/Quantum/PauliCHSH.lean`:

- `open scoped Matrix.Norms.L2Operator` — activates Mathlib's L2-operator-norm
  C\*-structure on `Matrix n n ℂ` (`Matrix.instL2OpNormedRing` +
  `Matrix.instCStarRing`). This is the *only* matrix norm under which `‖C‖`
  means the operator (spectral) norm — and the one that makes `‖C‖ ≤ 2√2` the
  physically-correct statement.
- `A0/A1/B0/B1_isHermitian` + `_isSelfAdjoint` — the four observables
  `σZ⊗I, σX⊗I, I⊗σZ, I⊗σX` are genuine self-adjoint observables, proved via
  `Matrix.conjTranspose_kronecker` + the Pauli Hermiticity lemmas +
  `conjTranspose_one`.
- `chshOp := A0*B0 + A0*B1 + A1*B0 − A1*B1` and
  **`chsh_pauli_ceiling : ‖chshOp‖ ≤ 2 * Real.sqrt 2`** — a one-line
  instantiation of the abstract `Tsirelson.chsh_tsirelson_ceiling` at the four
  observables (self-adjoint + involution + cross-commute hypotheses all
  already proven in this file since s676). **Axiom-clean**
  (`[propext, Classical.choice, Quot.sound]`; `#print axioms` confirmed).

**2. The validation cross-reference** — `PhysProof/Validation/ParticlePhysics/BellTest.lean`:

- `chsh_tsirelson_matches_derived` —
  `‖chshOp‖ ≤ 2√2 ∧ hensen2015.consistentWith (Set.Icc 0 (2√2))`. The
  conjunction binds the *operator-derived* ceiling to the *measured* Hensen
  value in one kernel-checked statement, realizing part 5 (cross-reference) of
  the `TestablePrediction` scaffold for the Tsirelson ceiling — modelled on the
  `shapiro_step_matches_ac_relation` idiom (operator theorem ∧ measured
  consistency). Axiom-clean.

Full build clean: **8620 jobs, 0 errors, 0 new sorrys, 0 new axioms.**

## How it was built

Recon-first, then inline build. A 3-agent read-only workflow mapped (a) the
Mathlib C\*-matrix machinery, (b) the in-repo Pauli/Kronecker substrate, (c)
the Bell node + `_matches_derived` idiom + an adversarial honesty check. The
single highest-value finding: **`PauliCHSH.lean` already existed** (s676) with
`A0..B1`, the involutions `A0_sq..B1_sq`, the four `*_commute` lemmas, and
`pauli_chsh_sq` / `pauli_chsh_sq_explicit` (`C² = 4 + 4·(σY⊗σY)`). The
"multi-session" estimate had priced building all of that; it was done. What was
genuinely missing was narrow: the norm, the self-adjointness, the assembly.

I verified the C\*-instance path directly before writing a line —
`CStarMatrix` vs the L2Operator-scoped `Matrix` instances — and the recon's
recommendation (scope the norm onto the *same* `Op2` type so the existing facts
reuse verbatim, no `toEuclideanCLM` transport) was decisively cleaner than my
first plan (a `CStarMatrix` + `ofMatrixStarAlgEquiv` transport). One parse
error (`ᴴ` needs `open scoped Matrix`), one rebuild, done.

## What worked

- **Grepping the blocker before trusting its label (heartbeat 395, again).**
  "CHSH `2√2`, multi-session" was a real estimate that had gone stale: s676
  built the substrate the estimate was pricing. The recon's first job was to
  read `PauliCHSH.lean`, and that ten-minute read collapsed the whole session.
- **The simple un-rotated operator already saturates.** I initially worried I'd
  need Bob's 45°-rotated observables `(σZ±σX)/√2` (irrational matrices) to make
  `2√2` tight. The SOS identity `C² = 4 + 4·(σY⊗σY)` (eigenvalues `{0,8}`) shows
  the *un-rotated* `{Z,X}/{Z,X}` operator already has `‖C‖ = 2√2` — no `1/√2`
  matrices needed. The ceiling theorem gives the `≤` direction cleanly.
- **Reusing the abstract theorem as a black box.** `chsh_tsirelson_ceiling`
  was proved abstractly in s675; instantiating it is a 12-argument
  application, not a re-proof. The witness-depth ladder paid off: the abstract
  layer and the concrete layer compose.

## Difficulty calibration

- `chsh_pauli_ceiling` assembly: rated MEDIUM (the "multi-session frontier"),
  actually EASY-MEDIUM — once the substrate was found, it was norm-scope +
  4 Hermitian lemmas + a 1-line application. The estimate was honest *when
  made* but stale by s676.
- `IsSelfAdjoint` bridge: rated where-the-friction-is, actually trivial —
  `conjTranspose_kronecker` + Pauli Hermiticity + `IsHermitian.isSelfAdjoint`.
- The `open scoped Matrix.Norms.L2Operator` instance resolution: rated the one
  real risk (would the scoped C\*-instances fire on `Op2 = Matrix (Fin 2 × Fin
  2) …`?), actually clean — the L2Operator instances are stated for arbitrary
  `[Fintype n] [DecidableEq n]`, and `Nontrivial Op2` resolves via
  `Matrix.nonempty`.

## Patterns discovered

- **"Multi-session" is a perishable estimate.** A target priced as multi-session
  against the state of the repo *at pricing time* can be reduced by an
  intervening session that builds its substrate without re-pricing the apex.
  The carry-forward ledger should re-price, not re-quote. (cf. heartbeat 395's
  "a named referent inherited unverified and wrong.")
- **Scope-the-norm-onto-the-existing-type** beats **transport-through-an-equiv**
  when a scoped C\*-instance exists: zero transport lemmas, existing facts reuse
  verbatim. Worth remembering for `Mermin ‖M‖ ≤ 4` (the sibling holdout).

## Formalization insights

The honest gap this closes is precisely a **witness-depth upgrade**
(`docs/WITNESS-DEPTH.md`): the node was proved at the *stub* level (the `2√2`
interval endpoint asserted, consistency by the arithmetic `2√2 = √8`) and is
now also witnessed at the *rich* level (the `2√2` is the operator norm of a
concrete two-qubit operator). The original consistency theorems are unchanged;
the cross-reference *adds* the operator derivation alongside, exactly as
`singlet_correlation_matches_derived` did for the `−1` anticorrelation point.

## Validation

`chsh_tsirelson_matches_derived` is the part-5 cross-reference for the Bell node:
the four loophole-free experiments (Hensen 2.42, Aspect 2.70, Giustina 2.36,
Shalm 2.37) are validated against `[0, 2√2]`, and that ceiling endpoint is now
backed by `chsh_pauli_ceiling`'s kernel-checked operator computation rather than
a hand-typed literal. Falsifiability is structural: `chsh_pauli_ceiling`'s
conclusion is literally `≤ 2 * Real.sqrt 2`; change the endpoint here, in the
operator theorem, or in the node interval, and a conjunct fails to typecheck.

## In plain language
Picture a scoreboard that adds three quantum measurement-pairs and subtracts a fourth: classical strategies can never push it past 2, but quantum ones can do better. To find exactly how much better, you square the whole scoring gadget instead of tallying it directly — the square collapses into a fixed 4 plus a single wobble term that can add at most another 4, so the squared score tops out at 8. The score itself therefore can't exceed √8 ≈ 2.83, the hard Tsirelson ceiling, which this session computed as the genuine size of a concrete two-qubit device rather than quoting it as a hand-typed number.
Analogy confidence: 80/100

## How this connects to the mass gap

Indirect but real: the same C\*-algebra spectral machinery (operator norm =
spectral radius for self-adjoint elements, the C\*-identity `‖A·A‖ = ‖A‖²`)
that bounds the CHSH operator is the machinery the Yang-Mills `H ≥ 0` / mass-gap
construction leans on. The Tsirelson ceiling is a fully-closed, axiom-clean
demonstration that PhysProof's C\*-layer carries genuine operator-norm content,
not just algebra.

## Sorry status changes

None. This is pure construction over already-proven theorems (0 open sorrys
touched, 0 closed). Like the s686–688 harvest, the headline `open 12` is
unmoved while genuine axiom-clean theorems were added — the sorry-db measures
debt repaid, not value created (heartbeat 392). New axiom-clean theorems:
`A0/A1/B0/B1_isHermitian`, `…_isSelfAdjoint`, `chsh_pauli_ceiling`,
`chsh_tsirelson_matches_derived` (+ `chshOp`).

## Literature

The derivation is the **Khalfin–Tsirelson–Landau identity**: square the CHSH
operator instead of bounding it termwise. L.J. Landau, *On the violation of
Bell's inequality in quantum theory*, Phys. Lett. A **120**, 54–56 (1987),
gives `B² = 4·𝟙 + [a₁,a₂]⊗[b₁,b₂]`; with `‖[x,y]‖ ≤ 2` for dichotomic `x,y`
and the C\*-identity `‖S²‖ = ‖S‖²`, this yields `‖S‖ ≤ √8 = 2√2` — Tsirelson's
1980 bound (B.S. Cirel'son, *Quantum generalizations of Bell's inequality*,
Lett. Math. Phys. **4**, 93–100). Our `TsirelsonBound.chsh_operator_sq` is this
identity over an abstract ring; `chsh_pauli_ceiling` instantiates the whole
chain at the concrete Pauli observables. Confirmed against
[Tsirelson's bound (Wikipedia)](https://en.wikipedia.org/wiki/Tsirelson's_bound)
and [Tsirelson's inequality (qubit.guide §6.5)](https://qubit.guide/6.5-tsirelsons-inequality),
both of which present exactly the SOS-plus-operator-norm route.

## What should happen next

- **The sibling holdout: `Mermin ‖M‖ ≤ 4`.** The same scope-the-norm pattern
  should apply to `MerminGHZ.lean`'s operator (already built for the
  `M|GHZ⟩=4|GHZ⟩` eigenvalue result, s686). Worth a recon: is the operator-norm
  ceiling `‖M‖ ≤ 4` a one-`open-scoped`-away instantiation of an abstract
  Mermin ceiling, or is the abstract ceiling itself unbuilt?
- **Saturation (`‖chshOp‖ = 2√2`).** The lower bound — that the ceiling is
  *attained* — needs an explicit maximal eigenvector of `C` (the `+8`
  eigenvector of `C²`). Honestly a separate result; not claimed this session.
- **Re-price the roadmap's "multi-session" labels.** CHSH is now done; the
  remaining named multi-session targets (MT-from-Robertson, Casimir `π²/240`)
  should be re-checked against the current substrate before being re-quoted as
  multi-session — one of them may also have had its substrate quietly built.

## Reference

- Files: `PhysProof/Physics/Quantum/PauliCHSH.lean` (+norm scope, 4 Hermitian
  + 4 self-adjoint lemmas, `chshOp`, `chsh_pauli_ceiling`),
  `PhysProof/Validation/ParticlePhysics/BellTest.lean` (+import,
  `chsh_tsirelson_matches_derived`).
- Builds on: `TsirelsonBound.chsh_tsirelson_ceiling` (s675),
  `PauliCHSH` substrate (s676), `Pauli.lean` Hermiticity (s676).
- Mathlib anchors: `Matrix.Norms.L2Operator` scope
  (`Mathlib/Analysis/CStarAlgebra/Matrix.lean`), `Matrix.conjTranspose_kronecker`,
  `Matrix.isHermitian_iff_isSelfAdjoint`, `Matrix.nonempty` (Nontrivial).
- Roadmap: `META/derive-all-validation-physics-roadmap-2026-06-18.md`
  (execution pass 8, appended this session).
- Recon workflow + adversarial honesty check: read-only, 3 agents.
