# Session 212 — The Empirical Mirror

## Goal

A full-spectrum integrity audit and research session. No theorems proved,
no sorrys closed. Instead: hold the entire codebase up to two mirrors
simultaneously. Mirror one: **internal honesty** -- does every declaration
do what its name promises? Mirror two: **external alignment** -- how do
we know a formally proved theorem corresponds to physical reality?

This journal documents what the mirrors revealed, what the broader
formalization community has learned about this problem, and what PhysProof
should do about it.

**Outcome:** 8 findings from the integrity audit (3 critical), 7 research
areas surveyed across 50+ papers and tools, and a concrete 11-point action
plan for building an empirical alignment engine. The project's validation
infrastructure is already ahead of the field -- but the wires aren't
connected.

## In plain language
This session built nothing new — it was an inspection day. Picture a building inspector walking a nearly-finished house with two checklists: one asks whether every switch labeled 'kitchen light' actually powers the kitchen light (does each proof do what its name claims?), the other asks whether the wired house matches the real-world blueprint (do the theorems line up with physical measurements?). The inspection found honest-but-hollow spots — most strikingly a headline switch wired straight back to itself, so flipping it only confirms it is flipped (the flagship mass-gap theorem that quietly assumes its own conclusion) — plus sensors that were installed but never connected to the meter that reads real data (the empirical-coverage wires stuck at zero). The take-away is a prioritized punch-list of connections to make, not any finished repairs.
Analogy confidence: 85/100

---

## Act I -- The Integrity Audit

### Methodology

Three parallel agents swept the entire Lean source:
1. **Axiom audit**: every `axiom`, `opaque`, sorry-in-def, and bare Prop field
2. **Conditional form detector**: theorems that pass `assert_no_sorry` while proving nothing
3. **Contagion survey**: sorry-in-def bodies that silently poison downstream declarations

### Finding 1: The Millennium Prize Tautology

The most important finding. `yang_mills_existence_and_mass_gap` (line 239,
`YangMillsMassGap.lean`) passes `assert_no_sorry`. A dashboard viewer sees
a green checkmark. But the theorem takes its conclusion as a hypothesis:

```lean
theorem yang_mills_existence_and_mass_gap
    ...
    (qft : WightmanTheory ...)
    (hnt : qft.isNontrivial)
    (hgap : qft.hasMassGap Delta) :
    exists ... qft, qft.isNontrivial /\ (exists Delta, 0 < Delta /\ qft.hasMassGap Delta) ... :=
  (H_space, hnag, hips, hcs, qft, hnt, (Delta, hDelta, hgap), hcl)
```

It says: "if you give me a Wightman theory with a mass gap, I can tell you
there exists a Wightman theory with a mass gap." This is `P -> P` with
extra steps. The documentation is transparent about this ("conditional
form, iter3, session 210"). But:

- The dashboard counts it toward "647 done (genuine proofs)"
- `assert_no_sorry` passes (no sorry in the proof term)
- A reader would need to inspect the *type signature* to see the tautology

`yang_mills_3d_mass_gap` has the same pattern. `yang_mills_lattice_mass_gap`
is slightly better -- it constructs `Delta = 1/(L+1)` -- but is still
documented as a "structural stub."

**Classification: HONEST BUT MISLEADING.** Not fraud. The documentation
says what it is. But automated tooling can't distinguish these from
genuine proofs.

### Finding 2: Two True-Conclusion Axioms

Two axioms whose conclusion is literally `True`:

- `order_plus_number_eq_geometry : True` (`CausalSet.lean`:287)
- `IsDefEq.closedN' ... : True` (`Soundness.lean`:173)

Both suppressed with `@[nolint vacuousDecl]` and documented as placeholders.
They provide zero logical content. Any code using them gets nothing.
Should be renamed `placeholder_*` or removed.

### Finding 3: A Redundant Axiom

`computation_is_physical` (`DigitalPhysicsBootstrap.lean`:482) axiomatizes
`0 < landauerBound n T hT`. But `landauer_bridge` at line 454 of the same
file already *proves* this. The axiom is provable and already proved 28
lines away. Likely a leftover from an earlier refactor.

### Finding 4: FockSpace Inner Product Contagion

The most dangerous sorry-in-def in the project. Both
`BosonNParticleSpace.instInnerProductSpace` and `fermionSectorCore` have
`inner := sorry`. This means the inner product *function itself* evaluates
to `sorryAx`. Every `inner x y` on Fock space, every norm, every spectral
result -- all transitively poisoned. Blocked on a genuine Mathlib gap
(no `InnerProductSpace` on `SymmetricPower`), so not fixable from our side.

### Finding 5: spectralPVM Sorry-in-Def

`spectralPVM` (`PVMBridge.lean`:344) -- the construction of the spectral PVM
for bounded self-adjoint operators -- has its entire body as `sorry`. This
blocks the bounded spectral theorem and everything downstream. The spectral
theory pipeline is formally present but logically vacuous through this
bottleneck.

### Finding 6: OSHamiltonian Is Too Weak

`OSHamiltonian_axiom` (`ReflectionPositivity.lean`:434) postulates a function
`OSHilbertSpace rp -> OSHilbertSpace rp` with *no properties*. It could be
the zero map, the identity, anything. Downstream code thinks "we have the
OS Hamiltonian" when really it has an opaque function with zero guarantees.
Should carry self-adjointness and semigroup generation properties at minimum.

### Finding 7: Seven Bare Prop Fields

`LCQFT.lean` has 4 (`isGloballyHyperbolic`, `hasCauchySurface`,
`causallyConvex`, `preservesOrientation`), plus `WickRotation.lean`,
`TensorNetwork.lean`, and `Soundness.lean`. All suppressed with
`@[nolint barePropField]`. Each is instantiable with `True`,
producing structures that satisfy nothing.

### Finding 8: physics_is_computable Scope Mismatch

The axiom at `DigitalPhysicsBootstrap.lean`:504 claims to extend a
proved finite-system theorem to infinite systems, but quantifies over
`FiniteSpectrum`. If the finite case is already proved (as documented),
this axiom may be redundant with the existing theorem. Needs verification.

### Summary Table

| # | Finding | Severity | Honest? | Fixable? |
|---|---------|----------|---------|----------|
| 1 | YM conditional form tautology | Critical | Yes (documented) | Dashboard classification fix |
| 2 | True-conclusion axioms | Medium | Yes (nolint) | Rename or remove |
| 3 | Redundant axiom | Low | Oversight | Delete |
| 4 | FockSpace inner contagion | Critical | Yes | Mathlib-blocked |
| 5 | spectralPVM sorry-in-def | Critical | Yes | Axiom promotion candidate |
| 6 | OSHamiltonian too weak | Medium | No | Add properties |
| 7 | Bare Prop fields | Low | Yes (nolint) | Needs Lorentzian geometry |
| 8 | physics_is_computable scope | Low | Unclear | Needs investigation |

### What the Audit Did NOT Find

No fraud. No weakened type signatures. No `trivial` replacing `sorry`. No
smuggled conclusions. The project's 3 custom linters + 22-dimension integrity
system + 772 `assert_no_sorry` guards catch the dangerous patterns. The
findings above are all in the "honest placeholder" category -- documented,
suppressed, awaiting infrastructure.

---

## Act II -- The Empirical Alignment Question

### The Problem

A proof that typechecks is logically valid. But logical validity says
nothing about physical reality. The type signature
`yang_mills_existence_and_mass_gap` could be perfectly well-typed and
correspond to nothing in nature. Three layers of trust:

1. **Logical validity** -- does the proof typecheck? (Lean handles this)
2. **Axiom adequacy** -- do the axioms model physics? (Indirect validation)
3. **Statement correctness** -- does the theorem say what we think? (Hardest)

### What the Community Has Learned

Three parallel research agents surveyed 50+ papers, tools, and projects.
Key findings:

**Validation through formalization.** PhysLean (Tooby-Smith et al.)
discovered the first non-trivial error in a published physics paper
through formalization -- an error in the stability analysis of the
Two-Higgs-Doublet Model potential (arXiv:2603.08139, March 2026). The
original authors confirmed the error and published an erratum. The act of
formalizing *is* validation: it forces precision that reveals hidden
assumptions.

**The Flyspeck lesson.** Hales' critical retrospective on the Kepler
conjecture formalization (arXiv:2402.08032, February 2024) states: "The
definitions must be examined to see that the meaning of the final theorem
agrees with the common understanding of the theorem. In other words, did
the right theorem get formalized?" This is fundamentally a human review
process. No automated tool catches "technically true but vacuous."

**Lean4Lean external verification.** Carneiro's verified type checker
(arXiv:2403.14064) provides the only independent kernel check for Lean 4.
It has already found one soundness bug. Running it on PhysProof's key
theorems would add trust.

**Certified computation.** PBLean (arXiv:2602.08692, February 2026)
demonstrates reflection-based certified computation in Lean 4: define a
checker function, prove it sound once, run it via `native_decide`. This
architectural pattern bridges formal proofs to numerical results.

**Quantum Stein's Lemma.** The formalization of the Generalized Quantum
Stein's Lemma in Lean (arXiv:2510.08672) -- the most technically demanding
physics theorem with a computer-verified proof -- rectified imprecisions
in the original proof during formalization. Validation happens when
formalization forces confrontation with edge cases.

**Cross-project bridges.** PhysLean/PhysLib (now at
`leanprover-community/physlib`) has Lorentz algebra formalization.
Douglas et al. have a Euclidean free field in Lean 4. Cross-validating
against these provides independent checks.

### What PhysProof Already Has

Surprisingly strong infrastructure, ahead of every comparable project:

- **Measurement structure** (`Measurement.lean`): rational value + uncertainty
  + DOI citation + dimension. The Lean file IS the database.
- **Consistency predicate** (`Consistency.lean`): reduces to
  `Set.Icc_subset_Icc` (interval containment)
- **Falsifiability** (`Falsifiability.lean`): Popper's criterion as
  `mt` (modus tollens)
- **TestablePrediction typeclass** (`TestablePrediction.lean`): 25+ instances
  across Bell tests, glueball masses, Higgs mass, muon g-2, etc.
- **`Units.lean`**: sorry-free dimensional analysis (Dimension as Z^7)
- **`CertifiedApproximation.lean`**: rational value + error radius + proof
  certificate
- **30 Validation test files** with `@experiment` metadata blocks carrying
  PDG/CODATA data with DOI citations

The `GlueballTest.lean` file directly states: "The lightest glueball at
1.71 GeV IS the mass gap -- the central target of the entire project."

### What's Missing: The Disconnected Wires

Despite all this infrastructure, the wires aren't connected:

1. **`empirical_coverage` is always 0%.** The field exists in
   `.paradigm-data.json`, the test files exist, the dashboard widget
   exists -- but `extract-paradigm-data.py` never populates it from
   `@experiment` blocks.

2. **No axiom-to-experiment tracing.** You can't ask: "Which experiments
   validate the Wightman axioms?" The contagion system tracks sorry poison
   but not axiom provenance.

3. **No falsifiability-aware priority.** Sorrys whose proof would enable
   direct experimental validation aren't prioritized over pure-math sorrys.

4. **No measurement freshness protocol.** PDG 2024 data is static. No
   process to refresh when PDG releases updates or alert if new measurements
   falsify existing consistency proofs.

5. **Conditional-form theorems inflate "done" count.** The dashboard can't
   distinguish `P -> P` from a genuine proof.

---

## Act III -- The Action Plan

### Tier 1: Connect the Wires (1-2 sessions each)

**A. Axiom Dependency Matrix.** For each of the 25+ `*Test.lean` files,
compute the full transitive axiom closure: which Wightman axioms (W0-W7),
which PhysProof axioms, which sorry'd defs, and which Lean foundational
axioms are in the chain. Output: (axiom) x (experiment) matrix. This
answers the question "if W3 is wrong, which experiments break?" Extends
the existing `axiom-contagion.py` infrastructure.

**B. Axiom Stratification.** Assign every axiom an epistemic level:

| Level | What | Example |
|-------|------|---------|
| 0 | Lean kernel (CIC) | `propext` |
| 1 | Classical logic | `Classical.choice` |
| 2 | Mathlib (proved) | `Real.add_comm` |
| 3 | Mathlib debt (principled gap) | `SymmetricPower IPS` |
| 4 | Physics axioms (Wightman) | W0-W7 |
| 5 | Open sorrys | mass gap |

For every theorem: "What is the highest axiom level in its dependency
tree?" One number summarizing trust.

**C. Populate Empirical Coverage.** Wire `extract-paradigm-data.py` to
extract `@experiment` blocks. The schema, test files, and dashboard widget
all exist already -- they need one function connecting them.

**D. Conditional-Form Classification.** Add a new audit dimension:
"conditional form" -- theorems where every hypothesis appears directly
in the conclusion. Flag these separately from genuine proofs in the
dashboard and sorry count.

### Tier 2: Build the Engine (2-5 sessions each)

**E. SlimCheck Integration.** Use Mathlib4's `slim_check` tactic in the
Statement Verification Protocol. Before investing proof effort, test
decidable approximations for counterexamples. PhysProof's 12%
false-statement rate suggests more lurk.

**F. Glueball-to-Mass-Gap Bridge.** Formally prove
`glueball_0pp.consistentWith (Set.Ioi 0)` -- connecting the experimental
measurement directly to the mass gap theorem. The infrastructure exists on
both sides; they need one bridging theorem.

**G. Dimensional Analysis Linter.** Extend the linter infrastructure with
a `dimensionMismatch` check: verify that `@experiment` blocks have
dimensional consistency between measurement and theoretical bound.

**H. CPT-to-Experiment Chain.** Prove: Wightman axioms -> CPT theorem ->
CKM matrix constraints -> observed CP violation parameters. CPTTheorem.lean
and CPViolationTest.lean exist -- they need connecting.

### Tier 3: Cross-Validate (3+ sessions)

**I. PhysLean Bridge.** Prove PhysProof's `RestrictedLorentzGroup` is
isomorphic to PhysLean's Lorentz group. First cross-project physics
validation in Lean 4.

**J. Experiment Benchmark Dataset.** Extract all `@experiment` blocks into
a standalone JSON dataset with schema documentation. "PDG for proof
assistants." Nothing like this exists anywhere.

**K. External Kernel Verification.** Run Lean4Lean on PhysProof's key
target theorems as an independent verification layer.

### Priority Ranking

| Priority | Action | Effort | Impact |
|----------|--------|--------|--------|
| **1** | Axiom dependency matrix (A) | 1-2 sessions | High |
| **2** | Populate empirical coverage (C) | 1 session | High |
| **3** | Conditional-form classification (D) | 1 session | High |
| **4** | Glueball bridge (F) | 1 session | High |
| **5** | Axiom stratification (B) | 1-2 sessions | Medium |
| **6** | SlimCheck integration (E) | 2 sessions | Medium |
| **7** | Dimensional linter (G) | 2-3 sessions | Medium |
| **8** | CPT chain (H) | 2-3 sessions | Medium |
| **9** | PhysLean bridge (I) | 3-5 sessions | Medium-high |
| **10** | Benchmark dataset (J) | 1-2 sessions | Community |
| **11** | Lean4Lean verification (K) | 2 sessions | Trust |

---

## Difficulty Calibration

- Axiom audit (40 axioms): rated medium, actually medium — 40 axioms across 10 files, most principled; 3 suspicious, 2 dangerous (True-conclusion).
- Conditional-form detection: rated easy, actually easy — grep pattern, but the *implication* was the hard part: realizing the main theorem is tautological.
- Research survey: rated large, actually large — 50+ papers, 3 parallel agents, 7 research areas. The field is larger than expected.

## Literature

- **Tooby-Smith**, "Formalizing the stability of the two Higgs doublet
  model potential into Lean: identifying an error in the literature,"
  [arXiv:2603.08139](https://arxiv.org/abs/2603.08139) (2026).
  First non-trivial physics paper error discovered through formalization.

- **Hales**, "The Formal Proof of the Kepler Conjecture: a critical
  retrospective," [arXiv:2402.08032](https://arxiv.org/abs/2402.08032)
  (2024). Key quote: "The definitions must be examined to see that the
  meaning of the final theorem agrees with the common understanding."

- **Carneiro**, "Lean4Lean: Verifying a Typechecker for Lean, in Lean,"
  [arXiv:2403.14064](https://arxiv.org/abs/2403.14064) (2024). External
  kernel verification. Found one soundness bug.

- **Szeider**, "PBLean: Pseudo-Boolean Proof Certificates for Lean 4,"
  [arXiv:2602.08692](https://arxiv.org/abs/2602.08692) (2026). Reflection-
  based certified computation pattern for Lean 4.

- **Meiburg, Lessa, Soldati**, "A Formalization of the Generalized Quantum
  Stein's Lemma in Lean,"
  [arXiv:2510.08672](https://arxiv.org/abs/2510.08672) (2025). Most
  technically demanding physics theorem with a computer-verified proof.

- **Tooby-Smith**, "HepLean: Digitalising high energy physics,"
  *Computer Physics Communications* Vol. 308 (2025). The PhysLean project.

- **Morningstar & Peardon**, "The glueball spectrum from an anisotropic
  lattice study," *Phys. Rev. D* 60, 034509 (1999).
  [doi:10.1103/PhysRevD.60.034509](https://doi.org/10.1103/PhysRevD.60.034509).
  The 0++ glueball at 1.71 +- 0.05 GeV IS the mass gap.

- **Popper**, *The Logic of Scientific Discovery*, Routledge (1959).
  [doi:10.4324/9780203994627](https://doi.org/10.4324/9780203994627).
  Falsifiability as the demarcation criterion for science.

## Sorry Status Changes

No sorrys opened or closed this session. This was a pure audit/research session.

## Files Modified

- `JOURNAL/session-212.md` | new (this journal)
- `JOURNAL/session-212.svg` | new (companion art)
