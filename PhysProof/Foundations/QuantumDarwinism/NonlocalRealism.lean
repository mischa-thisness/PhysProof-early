import PhysProof.Physics.Quantum.BellTheorem
import PhysProof.Foundations.QuantumDarwinism.Einselection
import PhysProof.Foundations.QuantumDarwinism.Envariance
import PhysProof.Foundations.QuantumDarwinism.Redundancy

/- @dashboard
id: nonlocal_realism
label: Nonlocal Realism
phase: 9
difficulty: medium
blocks: digital_physics
blockedBy: bell_theorem, qd_einselection, qd_envariance
desc: Bridges Bell nonlocality with quantum Darwinism objectivity — pointer states are selected by decoherence, not hidden variables
relevance: The formal answer to "Is It from Bit a hidden variable theory?" No. Bell's theorem eliminates LHV. Einselection selects pointer states dynamically. Envariance derives Born rule from symmetry. Together they show: classical reality (the "it") emerges from quantum measurement (the "bit") WITHOUT hidden variables.
diffRationale: Medium. The definitions are type-level; the theorems connect structures already defined in BellTheorem, Einselection, and Envariance.
ref: Zurek (2003, 2009), Bell (1964)
url: https://en.wikipedia.org/wiki/Quantum_Darwinism
links:
  - Quantum Darwinism (Wikipedia) | https://en.wikipedia.org/wiki/Quantum_Darwinism | wiki
  - Bell's theorem (Wikipedia) | https://en.wikipedia.org/wiki/Bell%27s_theorem | wiki
  - Zurek, Quantum Darwinism (2009) | https://doi.org/10.1038/nphys1202 | paper
  - Zurek, Decoherence and einselection (2003) | https://doi.org/10.1103/RevModPhys.75.715 | paper
integrity: 100
findings: 0
contagion: 0
-/

/- NARRATIVE
This file answers the critical question "Is It from Bit a hidden variable theory?" with a
definitive no, by connecting Bell's theorem to the quantum Darwinism framework. Bell's theorem
(formalized in BellTheorem.lean) eliminates local hidden variable models -- no pre-existing
classical values can reproduce all quantum correlations. Einselection (Einselection.lean)
explains how pointer states are selected dynamically by decoherence rather than by hidden
variables. Envariance (Envariance.lean) derives the Born rule from entanglement symmetry
rather than postulating it. This file synthesizes all three: the QuantumBitSource structure
generates classical bits from quantum measurements via the Born rule (not hidden variables),
and the QuantumToClassicalChain connects the full pipeline from quantum state to classical
reality. The Bell obstruction itself is carried by bells_theorem and restated here as
wheeler_bit_not_hidden_variable (a corollary alias — the 2026-06-11 audit dropped two
decorative QuantumBitSource binders that the type never used) and wheeler_survives_bell;
quantum_classical_without_LHV is an accessor unpacking the decoherence and no-LHV fields
of a QuantumToClassicalChain hypothesis. Together these cleanly distinguish Wheeler's
information-theoretic "It from Bit" from Zuse/Wolfram/Fredkin naive digital physics
(which posits reality IS a deterministic computation -- a claim killed by Bell); the
formal link from a QuantumBitSource's born_rule statistics to LHV correlations is not
yet stated and remains an honest strengthening target.
-/

/- PLAIN
Imagine asking whether a coin's heads-or-tails was secretly stamped inside it before the flip, a hidden answer just waiting to be read out. This file formalizes the verdict that the world's coin carries no such stamp: the everyday, agreed-upon outcome (its **classical reality**) is genuinely produced by the act of measuring, then copied onto many witnesses, not read off a pre-written slip. It ties a no-hidden-stamp result (Bell's theorem) to a picture where shared agreement comes from spreading copies of the record around (quantum Darwinism).
confidence: 68
breaks: The fanned copy-lines read as a derived spreading mechanism, but the file proves only the Bell no-stamp obstruction and bundles the decoherence-and-redundancy stages as structure fields, not as a derived quantum-to-classical pipeline.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <path d="M 11 23 Q 24 11 37 23" stroke="var(--text2)"/>
  <circle cx="24" cy="40" r="15" stroke="var(--green)" stroke-width="2.4"/>
  <rect x="17" y="33" width="14" height="14" stroke="var(--red)"/>
  <line x1="17" y1="47" x2="31" y2="33" stroke="var(--red)"/>
  <line x1="38" y1="40" x2="58" y2="18" stroke="var(--green)"/>
  <line x1="39" y1="40" x2="65" y2="40" stroke="var(--green)"/>
  <line x1="38" y1="40" x2="58" y2="62" stroke="var(--green)"/>
  <circle cx="61" cy="16" r="3.6" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="68" cy="40" r="3.6" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="61" cy="64" r="3.6" fill="var(--green)" stroke="var(--green)"/>
</svg>
-/

/- REFERENCES
PAPER: Bell, "On the Einstein Podolsky Rosen Paradox", Physics 1 (1964) 195-200
  url: https://doi.org/10.1103/PhysicsPhysiqueFizika.1.195
  doi: 10.1103/PhysicsPhysiqueFizika.1.195
  cited_by: 12841
  "The original Bell inequality paper, ruling out local hidden variables."

PAPER: Zurek, "Quantum Darwinism", Nature Physics 5 (2009) 181-188
  url: https://doi.org/10.1038/nphys1202
  doi: 10.1038/nphys1202
  cited_by: 1185
  "Quantum Darwinism framework: objectivity from redundant encoding, not hidden variables."

PAPER: Zurek, "Decoherence, einselection, and the quantum origins of the classical", Rev. Mod. Phys. 75 (2003) 715-775
  url: https://doi.org/10.1103/RevModPhys.75.715
  doi: 10.1103/RevModPhys.75.715
  cited_by: 4326
  "Comprehensive review of decoherence and einselection as the mechanism for classicality."
-/

/-! # Nonlocal Realism: Bell + Quantum Darwinism

This file connects Bell's theorem to the Quantum Darwinism framework,
establishing that the objectivity of measurement outcomes (from
einselection + redundancy) is fundamentally nonlocal — pointer states
are selected by *decoherence*, not by pre-existing hidden values.

## Main definitions

- `QuantumBitSource` : generates classical bits from quantum measurements (Born rule)
- `QuantumToClassicalChain` : the full chain from quantum to classical reality

## Main results

- `wheeler_bit_not_hidden_variable` : the Bell obstruction at the CHSH singlet
  settings, under the Wheeler reading (a corollary alias of `bells_theorem`)
- `quantum_classical_without_LHV` : accessor unpacking the decoherence and
  no-LHV fields of a `QuantumToClassicalChain`
- `wheeler_survives_bell` : no LHV model reproduces the singlet correlations

## Physics context

Wheeler's "It from Bit" is NOT Zuse/Wolfram/Fredkin naive digital physics.
The distinction is load-bearing:
- Zuse: reality IS a deterministic computation (LHV — killed by Bell)
- Wheeler: reality EMERGES from measurement/information (consistent with QM)

Bell's theorem kills the former. Quantum Darwinism explains the latter.
-/

open MeasureTheory Real

namespace PhysProof

/-! ## Part I: Quantum Darwinism is NOT a hidden variable theory -/

/-- A "QuantumBitSource" generates classical bits from quantum measurements.
Unlike an LHV model where outcomes are predetermined, here the bit is
produced by the measurement process itself (Born rule + einselection). -/
structure QuantumBitSource where
  /-- The Hilbert space dimension (finite for simplicity) -/
  dim : ℕ
  /-- Born rule determines probabilities (not hidden variables) -/
  born_rule : EuclideanSpace ℂ (Fin dim) →
    EuclideanSpace ℂ (Fin dim) → ℝ
  /-- Born rule is non-negative -/
  born_nonneg : ∀ φ ψ, 0 ≤ born_rule φ ψ

/-- **Wheeler's "bit" is not a hidden variable: the Bell obstruction
at the CHSH singlet settings.**

No LocalHiddenVariableModel reproduces the four singlet correlations
at the CHSH angles. This is `bells_theorem` restated under the Wheeler
reading: the classical data produced by quantum measurement cannot be
a readout of pre-existing local values, so the "bit" in "It from Bit"
is a genuine measurement outcome.

**Honesty note (audit 2026-06-11).** An earlier version took two
`QuantumBitSource` binders that appeared in neither the hypothesis nor
the conclusion — the bit-source framing was purely decorative, so the
dead binders were dropped. The type now states exactly what is proved:
the Bell obstruction itself (this theorem is a corollary alias of
`bells_theorem`, kept under this name for the Wheeler reading and for
cross-reference stability). A statement genuinely connecting a
`QuantumBitSource`'s `born_rule` statistics to an LHV model's
correlations awaits a formalized measurement-statistics map from bit
sources to correlation functions; until that exists, the
"bit-source-cannot-be-simulated" reading lives in this docstring, not
in the type. -/
theorem wheeler_bit_not_hidden_variable
    (h : ∃ (model : LocalHiddenVariableModel),
        model.correlation 0 0 = quantumCorrelation_singlet 0 (π / 4) ∧
        model.correlation 0 1 = quantumCorrelation_singlet 0 (-(π / 4)) ∧
        model.correlation 1 0 =
          quantumCorrelation_singlet (π / 2) (π / 4) ∧
        model.correlation 1 1 =
          quantumCorrelation_singlet (π / 2) (-(π / 4))) :
    False :=
  bells_theorem h

/-! ## Part II: Objectivity from decoherence, not hidden variables -/

/-- The chain from quantum to classical goes through four stages,
none of which involve hidden variables:

1. **Einselection**: environment selects pointer states (not predetermined)
2. **Decoherence**: off-diagonal terms decay (not reading hidden values)
3. **Redundancy**: pointer state info copied to many environment fragments
4. **Objectivity**: multiple observers agree (consensus, not pre-existence)

This structure formalizes the chain, parameterized by the
system/environment Hilbert spaces and pointer state dimension. Unlike the
previous bare-Prop version, each field now carries mathematical content that
cannot be satisfied by `True`.

**Which stages this type carries (corrected s905, `prop-2026-08-20-004`).**
Until s905 the sentence above read "formalizes the complete chain". It
carries stages 1–2 (`decoherence_model`, `has_decoherence`), stage 3 only
through `PureDecoherenceModel`'s own fields, the Born rule from envariance,
and the Bell obstruction — and NO field for stage 4, Objectivity: nothing
here says that multiple observers can learn the pointer state. The
companion `ObjectiveQuantumToClassicalChain` below adds it, using the
tree's own formal definition of objectivity (`HasQuantumDarwinism`,
Redundancy.lean) with redundancy at least two; this type and its uses are
unchanged. -/
structure QuantumToClassicalChain (d : ℕ) (H_S H_E : Type*)
    [NormedAddCommGroup H_S] [InnerProductSpace ℂ H_S] [FiniteDimensional ℂ H_S]
    [NormedAddCommGroup H_E] [InnerProductSpace ℂ H_E] [FiniteDimensional ℂ H_E] where
  /-- Pointer states exist (einselection): a pure decoherence model
  with d pointer states that undergo genuine decoherence. -/
  decoherence_model : QuantumDarwinism.PureDecoherenceModel d H_S H_E
  /-- The decoherence model exhibits actual decoherence:
  off-diagonal environment overlaps vanish asymptotically. -/
  has_decoherence : decoherence_model.HasDecoherence
  /-- Born rule derived from envariance, not postulated.
  The envariance axiom holds for the Schmidt decomposition
  arising from the decoherence model. -/
  schmidt : QuantumDarwinism.SchmidtDecomposition d H_S H_E
  probabilities : Fin d → ℝ
  born_rule_axiom : QuantumDarwinism.EnvarianceAxiom d probabilities schmidt
  /-- No hidden variables needed: Bell's theorem eliminates LHV models
  that reproduce all quantum correlations. The specific CHSH setting
  shows no LHV model matches the singlet state. -/
  no_hidden_variables :
    ¬ ∃ (model : LocalHiddenVariableModel),
      model.correlation 0 0 = quantumCorrelation_singlet 0 (π / 4) ∧
      model.correlation 0 1 = quantumCorrelation_singlet 0 (-(π / 4)) ∧
      model.correlation 1 0 = quantumCorrelation_singlet (π / 2) (π / 4) ∧
      model.correlation 1 1 = quantumCorrelation_singlet (π / 2) (-(π / 4))

/-- The two load-bearing components of the quantum-to-classical chain,
unpacked: decoherence is real AND no LHV model reproduces the singlet
correlations.

**Honesty note (audit 2026-06-11).** The body is the two-field
projection `⟨chain.has_decoherence, chain.no_hidden_variables⟩` — an
accessor on the `QuantumToClassicalChain` hypothesis, not an
independent result. It records what any instance of the chain must
already prove; the conjunction is not derived here. What keeps the
projection from being empty content is the provability of the fields:
`no_hidden_variables` is discharged by `bells_theorem` (proved in
BellTheorem.lean), and the decoherence/envariance fields are the
PureDecoherenceModel / SchmidtDecomposition / EnvarianceAxiom
structures from Einselection.lean and Envariance.lean. The "Wheeler
was right and Zuse/Wolfram/Fredkin were wrong" reading is carried by
those structures and by `wheeler_survives_bell` below, not by this
projection. Exhibiting a concrete `QuantumToClassicalChain` instance
(turning this accessor into a genuine existence result) is the honest
strengthening target. -/
theorem quantum_classical_without_LHV
    {d : ℕ} {H_S H_E : Type*}
    [NormedAddCommGroup H_S] [InnerProductSpace ℂ H_S] [FiniteDimensional ℂ H_S]
    [NormedAddCommGroup H_E] [InnerProductSpace ℂ H_E] [FiniteDimensional ℂ H_E]
    (chain : QuantumToClassicalChain d H_S H_E) :
    -- Decoherence is real AND no hidden variables explain QM
    chain.decoherence_model.HasDecoherence ∧
    ¬ ∃ (model : LocalHiddenVariableModel),
      model.correlation 0 0 = quantumCorrelation_singlet 0 (π / 4) ∧
      model.correlation 0 1 = quantumCorrelation_singlet 0 (-(π / 4)) ∧
      model.correlation 1 0 = quantumCorrelation_singlet (π / 2) (π / 4) ∧
      model.correlation 1 1 = quantumCorrelation_singlet (π / 2) (-(π / 4)) :=
  ⟨chain.has_decoherence, chain.no_hidden_variables⟩

/-- **The quantum-to-classical chain with stage 4 (Objectivity) carried.**
(s905, `prop-2026-08-20-004`, approved by Mischa 2026-09-18 as an additive
companion.) Extends `QuantumToClassicalChain` with a quantum-Darwinism setup
of `N` environment fragments whose redundancy `R_δ` is at least `R₀ ≥ 2`:
the system's classical information is available, to accuracy `1 - δ`, to at
least two observers each reading a disjoint fragment — "multiple observers
agree", in the form `HasQuantumDarwinism` defines it.

**Honest scope.** The Darwinism setup is a separate object: nothing here pins
its system to the chain's `H_S` or its fragment entropies to partial traces
of the decoherence model's global state. That pinning needs the partial-trace
map from a `PureDecoherenceModel` to fragment von Neumann entropies, which
is not built; until it is, this companion asserts that an objective
Darwinism structure accompanies the chain, not that the chain produces it.
And like its base type, it has no exhibited instance yet. -/
structure ObjectiveQuantumToClassicalChain (d : ℕ) (H_S H_E : Type*)
    [NormedAddCommGroup H_S] [InnerProductSpace ℂ H_S] [FiniteDimensional ℂ H_S]
    [NormedAddCommGroup H_E] [InnerProductSpace ℂ H_E] [FiniteDimensional ℂ H_E]
    (N : ℕ) extends QuantumToClassicalChain d H_S H_E where
  /-- Stage 3 made explicit: the environment as `N` fragments (system and
  fragment spaces in `Type`, like the chain's own). -/
  darwinism : QuantumDarwinism.QDarwinismSetup.{0, 0} N
  /-- Information deficit tolerated by each observer. -/
  δ : ℝ
  δ_nonneg : 0 ≤ δ
  δ_lt_one : δ < 1
  /-- The redundancy floor. -/
  R₀ : ℝ
  /-- "Multiple observers": at least two independent fragments suffice. -/
  two_le_R₀ : 2 ≤ R₀
  /-- Stage 4, Objectivity: the redundancy is at least `R₀`. -/
  objectivity : QuantumDarwinism.HasQuantumDarwinism darwinism δ R₀

/-- Objectivity, projected: in an `ObjectiveQuantumToClassicalChain` the
system's information is redundantly recorded at least twice. An accessor on
the structure, not an independent result. -/
theorem ObjectiveQuantumToClassicalChain.redundancy_ge_two
    {d : ℕ} {H_S H_E : Type*}
    [NormedAddCommGroup H_S] [InnerProductSpace ℂ H_S] [FiniteDimensional ℂ H_S]
    [NormedAddCommGroup H_E] [InnerProductSpace ℂ H_E] [FiniteDimensional ℂ H_E]
    {N : ℕ} (c : ObjectiveQuantumToClassicalChain d H_S H_E N) :
    2 ≤ QuantumDarwinism.redundancy c.darwinism c.δ :=
  le_trans c.two_le_R₀ c.objectivity

/-! ## Part III: The categorical distinction -/

/-- **The categorical distinction between Wheeler and Zuse.**

In Zuse/Wolfram/Fredkin digital physics:
- The universe IS a deterministic cellular automaton
- Measurement outcomes are PREDETERMINED by the CA state
- This is a local hidden variable theory → KILLED by Bell's theorem

In Wheeler's "It from Bit":
- The universe EMERGES from information/measurement
- Measurement outcomes are CREATED by the measurement process
- This is consistent with quantum mechanics → SURVIVES Bell's theorem

This theorem formalizes the distinction: any theory that reproduces all
QM correlations cannot be an LHV theory (by Bell), so it must be
fundamentally quantum — which is exactly what Wheeler claimed. -/
theorem wheeler_survives_bell :
    ¬ ∃ (model : LocalHiddenVariableModel),
        model.correlation 0 0 = quantumCorrelation_singlet 0 (π / 4) ∧
        model.correlation 0 1 =
          quantumCorrelation_singlet 0 (-(π / 4)) ∧
        model.correlation 1 0 =
          quantumCorrelation_singlet (π / 2) (π / 4) ∧
        model.correlation 1 1 =
          quantumCorrelation_singlet (π / 2) (-(π / 4)) :=
  bells_theorem

-- Sorry regression guards
assert_no_sorry wheeler_bit_not_hidden_variable
assert_no_sorry quantum_classical_without_LHV
assert_no_sorry wheeler_survives_bell
-- s905 (prop-2026-08-20-004): the stage-4 companion's projection.
assert_no_sorry ObjectiveQuantumToClassicalChain.redundancy_ge_two

end PhysProof
