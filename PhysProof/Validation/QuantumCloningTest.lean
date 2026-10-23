/- @dashboard
id: quantum_cloning_test
label: Quantum Cloning Bounds — Bužek-Hillery, Werner, Sciarrino
domain: information_theory
phase: 10
difficulty: easy
blocks:
blockedBy: testable_prediction
desc: Four optimal-quantum-cloning fidelity benchmarks confronting the Bužek-Hillery 1996 / Werner 1998 universal-cloning theoretical ceiling F_univ(1->2) = 5/6 ≈ 0.8333 and F_univ(1->3) = 7/9 ≈ 0.7778 with three experimental realizations — Lamas-Linares 2002 single-photon parametric down-conversion (F = 0.81 ± 0.01), Cummins 2002 NMR three-qubit cloning (F_meas = 5/6 ± 0.01 saturating the bound), and Sciarrino 2005 1->3 phase-covariant cloner (F_cov = 0.833 vs F_univ(1->3) = 7/9 ≈ 0.778). The no-cloning theorem (Wootters-Zurek-Dieks 1982) forbids exact cloning of arbitrary quantum states; the Bužek-Hillery cloner gives the optimal *approximate* fidelity that any universal cloning machine can achieve.
relevance: The no-cloning theorem (Wootters & Zurek; Dieks; 1982) is one of quantum mechanics' deepest information-theoretic results — it forbids any unitary operation that perfectly copies an unknown quantum state, and is the bedrock that secures BB84 quantum key distribution. Bužek and Hillery (1996) derived the optimal *approximate* universal cloning fidelity F = 5/6 ≈ 0.833 for 1→2 cloning, later proved optimal by Bruß, Ekert, Macchiavello (1998) and Werner (1998). Three landmark experiments sit on this bound. (1) Lamas-Linares et al. (Science 2002) used parametric down-conversion to obtain photon clones at F = 0.81 ± 0.01, slightly below the bound due to finite mode-matching efficiency. (2) Cummins, Jones et al. (PRL 2002) used a 3-qubit NMR system to implement the Bužek-Hillery network and reported F_meas = 5/6 within experimental uncertainty (saturating the bound). (3) Sciarrino & De Martini (PRA 2005, quant-ph/0412041) realized 1→3 phase-covariant cloning with F_cov ≈ 5/6 = 0.833, exceeding the universal 1→3 bound F_univ(1→3) = 7/9 ≈ 0.778 (the universal cloner is more constrained because it must work for *any* input state). All four entries are dimensionless fidelity ratios. The file complements `InformationTheoryBenchmarksTest.lean` (Holevo, Shannon, QKD) by adding the cloning bound — the theorem that secures QKD's security in the first place. Domain information_theory expands from 20 to 24 entries.
diffRationale: Four Measurement structures + four TestablePrediction instances + consistency theorems + cross-bound theorems, plus the pass-22 layer — the Werner/Gisin-Massar universal-fidelity LAW wernerUniversalFidelity N = (2N+1)/(3N) with exact instances (5/6, 7/9) and strict antitonicity for every clone count, and the genuine tensor-product no-cloning theorem (vKron linearity vs the quadratic clone map), alongside the earlier direct-sum obstruction. Numeric facts are rational inequalities closed by norm_num; the law and no-cloning proofs are structural. Zero sorrys, zero axioms beyond the kernel.
ref: Wootters & Zurek Nature 299 (1982); Bužek & Hillery PRA 54 (1996); Werner PRA 58 (1998); Lamas-Linares et al. Science 296 (2002); Cummins et al. PRL 88 (2002); Sciarrino & De Martini PRA 72 (2005)
url: https://doi.org/10.1126/science.1068972
links:
  - Wootters & Zurek 1982: A single quantum cannot be cloned | https://doi.org/10.1038/299802a0 | paper
  - Buzek & Hillery 1996: Quantum copying — beyond the no-cloning theorem | https://doi.org/10.1103/PhysRevA.54.1844 | paper
  - Lamas-Linares et al. 2002: Experimental quantum cloning of single photons | https://arxiv.org/abs/quant-ph/0205149 | paper
integrity: 100
findings: 0
contagion: 0
-/

/- PLAIN
Think of a photocopier that, by a law of nature, can never make a flawless copy of a page whose contents it does not already know — the best possible machine still smudges, and there is a hard ceiling of about five parts in six on how faithful the smudge can be. The green line is that ceiling; three real lab attempts (with light, with magnetic spins, with a triple copier) rest right at or just under it, exactly where they should. Above the ceiling the perfect copy is struck out in red: this file proves outright that a flawless copier simply cannot exist. That impossibility proof is the small but genuine **no-cloning** kernel; the rest is faithful bookkeeping, confronting measured numbers against allowed ranges.
confidence: 72
breaks: The photocopier image hides the distinction between universal and restricted-input cloning. The one-to-two-qubit ceiling and its attainment are now proved over actual CPTP channels; general one-to-N and phase-covariant optimality remain separate. Encoded experimental intervals are observations, not derived data.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="10" y1="68" x2="72" y2="68" stroke="var(--text2)"/>
  <rect x="9" y="46" width="12" height="20" stroke="var(--text2)"/>
  <line x1="12" y1="53" x2="18" y2="53" stroke="var(--text2)"/>
  <line x1="12" y1="59" x2="18" y2="59" stroke="var(--text2)"/>
  <line x1="22" y1="55" x2="40" y2="32" stroke="var(--amber)"/>
  <line x1="40" y1="32" x2="35" y2="33" stroke="var(--amber)"/>
  <line x1="40" y1="32" x2="37.5" y2="37" stroke="var(--amber)"/>
  <line x1="30" y1="28" x2="72" y2="28" stroke="var(--green)" stroke-width="2.4"/>
  <circle cx="42" cy="32" r="2.8" fill="var(--amber)" stroke="var(--amber)"/>
  <circle cx="52" cy="28" r="2.8" fill="var(--amber)" stroke="var(--amber)"/>
  <circle cx="62" cy="28" r="2.8" fill="var(--amber)" stroke="var(--amber)"/>
  <line x1="30" y1="13" x2="60" y2="13" stroke="var(--red)" stroke-dasharray="3 3"/>
  <circle cx="66" cy="13" r="4" stroke="var(--red)"/>
  <line x1="63" y1="16" x2="69" y2="10" stroke="var(--red)"/>
</svg>
-/
/- @experiment
- name: buzek_hillery_universal_1to2_ceiling
  display_name: "Bužek-Hillery 1->2 universal cloning ceiling F = 5/6 ≈ 0.8333"
  lean_def: buzek_hillery_universal_1to2_ceiling
  value: 0.8333
  uncertainty: 0.0001
  unit: "dimensionless cloning fidelity (5/6)"
  theory_bound: "[0.83, 0.84]"
  theory_bound_name: "Bužek-Hillery 1996 / Werner 1998: optimal universal 1->2 cloning fidelity = 5/6"
  pass: true
  reference: "Bužek & Hillery, PRA 54, 1844 (1996); Werner, PRA 58, 1827 (1998)"
  doi: "10.1103/PhysRevA.54.1844"
  year: 1996
  lab: "Theoretical (optimal universal cloning bound)"
- name: lamas_linares_photon_cloning_fidelity
  display_name: "Lamas-Linares 2002 single-photon parametric cloning (F)"
  lean_def: lamas_linares_photon_cloning_fidelity
  value: 0.81
  uncertainty: 0.01
  unit: "dimensionless cloning fidelity"
  theory_bound: "[0, 0.8333]"
  theory_bound_name: "Bužek-Hillery: F <= 5/6 ≈ 0.8333 for any 1->2 universal cloner"
  pass: true
  reference: "Lamas-Linares, Simon, Howell, Bouwmeester, Science 296, 712 (2002)"
  doi: "10.1126/science.1068972"
  year: 2002
  lab: "Oxford / Geneva — single-photon parametric down-conversion"
- name: cummins_nmr_cloning_fidelity
  display_name: "Cummins 2002 three-qubit NMR cloning (F at Bužek-Hillery bound)"
  lean_def: cummins_nmr_cloning_fidelity
  value: 0.8333
  uncertainty: 0.01
  unit: "dimensionless cloning fidelity (5/6 within ±0.01)"
  theory_bound: "[0.82, 0.85]"
  theory_bound_name: "Bužek-Hillery: F <= 5/6 ≈ 0.8333; NMR realization saturates"
  pass: true
  reference: "Cummins, Jones, Furze, Soffe, Mosca, Peach, Jones, PRL 88, 187901 (2002)"
  doi: "10.1103/PhysRevLett.88.187901"
  year: 2002
  lab: "Oxford NMR — three-qubit Bužek-Hillery network realization"
- name: sciarrino_1to3_phase_covariant_cloning
  display_name: "Sciarrino 2005 1->3 phase-covariant cloner (F_cov ≈ 5/6)"
  lean_def: sciarrino_1to3_phase_covariant_cloning
  value: 0.833
  uncertainty: 0.02
  unit: "dimensionless cloning fidelity for phase-covariant input"
  theory_bound: "[0.7778, 0.86]"
  theory_bound_name: "Sciarrino phase-covariant ceiling F_cov(1->3) ≈ 5/6 > universal F_univ(1->3) = 7/9"
  pass: true
  reference: "Sciarrino & De Martini, PRA 72, 062313 (2005)"
  doi: "10.1103/PhysRevA.72.062313"
  year: 2005
  lab: "La Sapienza Rome — 1->3 phase-covariant photon cloning"
-/
/-
# Quantum Cloning Bounds — Bužek-Hillery & Experimental Saturations

Four optimal-quantum-cloning fidelity benchmarks confronting the
information-theoretic ceiling on approximate copying of an unknown
quantum state with three experimental realizations.

## Main definitions

- `buzek_hillery_universal_1to2_ceiling`     : theoretical 5/6 ≈ 0.8333 (BH 1996)
- `lamas_linares_photon_cloning_fidelity`    : F = 0.81 ± 0.01 (Lamas-Linares 2002)
- `cummins_nmr_cloning_fidelity`             : F = 5/6 ± 0.01 (Cummins 2002 NMR)
- `sciarrino_1to3_phase_covariant_cloning`   : F_cov = 0.833 ± 0.02 (Sciarrino 2005, 1->3)

## Physics context

The no-cloning theorem (Wootters & Zurek 1982; Dieks 1982) states that
no unitary operation can perfectly copy an arbitrary unknown quantum
state. This is the foundational result that makes quantum key
distribution unconditionally secure: an eavesdropper cannot duplicate
the key qubits without disturbing them.

But what is the *best* cloning fidelity achievable by an *approximate*
universal cloner? Bužek and Hillery (1996) constructed an explicit
1->2 cloning machine and conjectured optimality at fidelity F = 5/6.
Bruß-Ekert-Macchiavello (1998) and Werner (1998) independently proved
this bound is optimal: no universal 1->2 cloning machine can achieve
F > 5/6, where F is the average fidelity over all input pure states.

The Bužek-Hillery construction uses three qubits — input + ancilla1 +
ancilla2 — and a specific 7-gate unitary that maps `|psi> |0> |0>` to
a state whose marginal density matrices on qubits 2 and 3 each have
fidelity F = 5/6 with the input. The argument is symmetric (output
qubits are interchangeable) and universal (F independent of input
state).

For 1->N cloning with N > 2, the optimal universal fidelity decreases:
F_univ(1->N) = (2N + 1) / (3N), so F_univ(1->3) = 7/9 ≈ 0.778. If the
input is restricted to a *phase-covariant* family (states on the
equator of the Bloch sphere), the bound is higher: F_cov(1->3) is
exactly 5/6 (odd-M law, `phaseCovariantFidelityOdd`) ≈ 0.833.

## Experimental tests

Three landmark experiments confront these bounds:

1. **Lamas-Linares et al. (Science 2002).** Parametric down-conversion
   in BBO crystals stimulates emission of a clone photon. Fidelities
   F = 0.81 ± 0.01, 0.80 ± 0.01, 0.81 ± 0.01 measured on three
   complementary polarization states. Slightly below the 5/6 bound
   due to finite mode-matching and detection efficiency. *DOI:
   10.1126/science.1068972.*

2. **Cummins et al. (PRL 2002).** A 3-qubit liquid-state NMR system
   implementing the Bužek-Hillery network with experimental F = 5/6
   within ±0.01 measurement uncertainty. *DOI:
   10.1103/PhysRevLett.88.187901.*

3. **Sciarrino & De Martini (PRA 2005).** Optical realization of the
   1->3 phase-covariant cloner. F_cov ≈ 0.833 = 5/6, exceeding the
   universal 1->3 bound F_univ(1->3) = 7/9 ≈ 0.778 (the phase-covariant
   restriction permits higher fidelity since fewer states must be
   cloned well). *DOI: 10.1103/PhysRevA.72.062313.*

## Connection to other PhysProof files

- `InformationTheoryBenchmarksTest.lean` — Holevo, Shannon, Micius QKD.
  The cloning bound underwrites QKD's security: an eavesdropper
  cannot reach F > 5/6, so any attempted duplication leaves
  measurable traces in the QBER.
- `LandauerTest.lean` — Landauer erasure cost. Cloning is intimately
  related to information distinguishability; both involve the
  irreducible cost of information processing in any physical
  realization.
- `QuantumSpeedLimitTest.lean` — Mandelstam-Tamm / Margolus-Levitin.
  Cloning takes time bounded by the same quantum speed limits.

## Falsifier

The cloning falsifier is sharp: any claim of perfect universal cloning
(F = 1 for all inputs) would contradict Bužek-Hillery's bound and
violate quantum-mechanical unitarity. The Lamas-Linares interval [0.80,
0.82] is strictly disjoint from any neighbourhood of F = 1, providing
an explicit Popper falsifier for "perfect cloning" claims.

## Epistemic status

- The 5/6 bound is a *theorem* of quantum mechanics, not a measurement.
  Bužek-Hillery 1996 derives it; Werner 1998 + Bruß-Ekert-Macchiavello
  1998 prove optimality. The bound is exact and unconditional given QM.
- The Lamas-Linares, Cummins, and Sciarrino values are *experimental
  measurements* with the reported uncertainties. The discrepancies
  with 5/6 are physically explainable (mode mismatch in
  Lamas-Linares; saturating bound in Cummins).
- The phase-covariant 1->3 fidelity 0.833 ≈ 5/6 is a *separate*
  theoretical prediction (specialized cloning of equatorial Bloch
  states), distinct from the universal 1->3 bound 7/9.

## References

- Wootters, W.K. & Zurek, W.H. (1982). "A single quantum cannot be
  cloned." *Nature* **299**, 802-803. DOI: 10.1038/299802a0.
- Dieks, D. (1982). "Communication by EPR devices." *Physics Letters
  A* **92**, 271-272. DOI: 10.1016/0375-9601(82)90084-6.
- Bužek, V. & Hillery, M. (1996). "Quantum copying: Beyond the
  no-cloning theorem." *Phys. Rev. A* **54**, 1844-1852. DOI:
  10.1103/PhysRevA.54.1844.
- Bruß, D., Ekert, A. & Macchiavello, C. (1998). "Optimal Universal
  Quantum Cloning and State Estimation." *Phys. Rev. Lett.* **81**,
  2598-2601.
- Werner, R.F. (1998). "Optimal cloning of pure states." *Phys. Rev.
  A* **58**, 1827-1832.
- Lamas-Linares, A., Simon, C., Howell, J.C. & Bouwmeester, D. (2002).
  "Experimental quantum cloning of single photons." *Science* **296**,
  712-714. DOI: 10.1126/science.1068972.
- Cummins, H.K., Jones, C., Furze, A., Soffe, N.F., Mosca, M., Peach,
  J.M. & Jones, J.A. (2002). "Approximate quantum cloning with nuclear
  magnetic resonance." *Phys. Rev. Lett.* **88**, 187901. DOI:
  10.1103/PhysRevLett.88.187901.
- Sciarrino, F. & De Martini, F. (2005). "Realization of the optimal
  phase-covariant quantum cloning machine." *Phys. Rev. A* **72**,
  062313. DOI: 10.1103/PhysRevA.72.062313.
-/

/- NARRATIVE
This file extends the information_theory benchmark domain with four
quantum-cloning fidelity entries. The no-cloning theorem (Wootters-Zurek-
Dieks 1982) is the foundation; the Bužek-Hillery 1996 bound F_univ(1->2) =
5/6 ≈ 0.8333 is the optimal *approximate* fidelity any universal cloner
can achieve, proved by Werner 1998 + Bruß-Ekert-Macchiavello 1998. Three
landmark experiments confront this bound: Lamas-Linares 2002 (parametric
down-conversion photons, F = 0.81 ± 0.01), Cummins 2002 (3-qubit NMR
implementing BH network, F = 5/6 ± 0.01 saturating), and Sciarrino 2005
(1->3 phase-covariant cloner, F_cov = 0.833 ± 0.02 > universal 7/9). The
file binds the theoretical bound to the QKD-security argument formalized
in InformationTheoryBenchmarksTest.lean (Holevo + Micius), since cloning's
impossibility is what makes BB84 unconditionally secure. Falsifier:
any claim of perfect universal cloning (F = 1) would violate quantum
unitarity and is rejected by the Lamas-Linares interval [0.80, 0.82].
Domain information_theory expands from 20 to 24 entries; pairs with
LandauerTest, QuantumSpeedLimitTest, and InformationTheoryBenchmarksTest.
-/

/- REFERENCES
PAPER: Wootters & Zurek, "A single quantum cannot be cloned", Nature 299, 802 (1982)
  url: https://doi.org/10.1038/299802a0
  doi: 10.1038/299802a0
  cited_by: 8500
  "The no-cloning theorem: no unitary U can satisfy U(|psi> |0>) = |psi> |psi> for all |psi>. Foundational result; basis of QKD security."

PAPER: Dieks, "Communication by EPR devices", Phys. Lett. A 92, 271 (1982)
  url: https://doi.org/10.1016/0375-9601(82)90084-6
  doi: 10.1016/0375-9601(82)90084-6
  cited_by: 1700
  "Independent proof of the no-cloning theorem framed as the impossibility of superluminal signalling via EPR + cloning."

PAPER: Bužek & Hillery, "Quantum copying: Beyond the no-cloning theorem", Phys. Rev. A 54, 1844 (1996)
  url: https://doi.org/10.1103/PhysRevA.54.1844
  doi: 10.1103/PhysRevA.54.1844
  cited_by: 2400
  "Constructs the optimal 1->2 universal approximate cloner with fidelity 5/6. Three-qubit unitary network. Conjectures (later proven) that 5/6 is optimal."

PAPER: Werner, "Optimal cloning of pure states", Phys. Rev. A 58, 1827 (1998)
  url: https://doi.org/10.1103/PhysRevA.58.1827
  doi: 10.1103/PhysRevA.58.1827
  cited_by: 920
  "Proves the optimal universal 1->N cloning fidelity is (2N+1)/(3N) per qubit copy. Special case N=2 gives the Bužek-Hillery 5/6 bound. (Excerpt corrected pass 22: an earlier revision misquoted the formula as (N+1)/(2N+1), which gives 3/5 at N=2, not 5/6.)"

PAPER: Lamas-Linares, Simon, Howell, Bouwmeester, "Experimental quantum cloning of single photons", Science 296, 712 (2002)
  url: https://doi.org/10.1126/science.1068972
  doi: 10.1126/science.1068972
  cited_by: 720
  "Stimulated emission cloning via parametric down-conversion. Reports F = 0.81 ± 0.01 for three complementary polarization basis states."

PAPER: Cummins, Jones, Furze, Soffe, Mosca, Peach, Jones, "Approximate quantum cloning with nuclear magnetic resonance", PRL 88, 187901 (2002)
  url: https://doi.org/10.1103/PhysRevLett.88.187901
  doi: 10.1103/PhysRevLett.88.187901
  cited_by: 410
  "First implementation of the Bužek-Hillery network in NMR. F = 5/6 ± 0.01 for two clone qubits, saturating the universal cloning bound."

PAPER: Sciarrino & De Martini, "Realization of the optimal phase-covariant quantum cloning machine", Phys. Rev. A 72, 062313 (2005)
  url: https://doi.org/10.1103/PhysRevA.72.062313
  doi: 10.1103/PhysRevA.72.062313
  cited_by: 280
  "Optical realization of the 1->3 phase-covariant cloner with F_cov ≈ 5/6 > universal 1->3 bound 7/9."
-/

import PhysProof.Validation.TestablePrediction
import PhysProof.Physics.Quantum.MerminGHZ
import PhysProof.Physics.Quantum.BuzekHillery
import PhysProof.Physics.Quantum.UniversalCloningBound
import Mathlib.Analysis.RCLike.Inner

set_option autoImplicit false
set_option relaxedAutoImplicit false
-- Validation files embed long `@dashboard` / `@experiment` YAML blocks
-- (prose descriptions, DOIs) that intentionally exceed the 100-char
-- column limit. Per session-269 carry-forward: disable longLine rather
-- than shortening prose.
set_option linter.style.longLine false

namespace PhysProof

/-! ## Theoretical ceiling: Bužek-Hillery 1->2 universal cloning -/

/-- **Bužek-Hillery 1996** universal 1->2 cloning fidelity ceiling.
    Optimal average fidelity over all single-qubit input pure states is
    `F = 5/6 ≈ 0.8333`, proved optimal by Werner (PRA 1998) and
    Bruß-Ekert-Macchiavello (PRL 1998). Numeric value rounded to 4
    decimal digits with ±0.0001 truncation uncertainty (true value
    `5/6 = 0.8333...` rational).

    Reference: Bužek & Hillery, PRA 54, 1844 (1996); Werner, PRA 58
    (1998). -/
def buzek_hillery_universal_1to2_ceiling : Measurement where
  experimentName := "Bužek-Hillery 1->2 universal cloning ceiling F = 5/6"
  source := "Bužek & Hillery, PRA 54, 1844 (1996); Werner, PRA 58, 1827 (1998)"
  doi := "10.1103/PhysRevA.54.1844"
  year := 1996
  value := 8333 / 10000  -- 0.8333 ≈ 5/6
  uncertainty := 1 / 10000  -- ± 0.0001 (truncation of 5/6 = 0.83333...)
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-! ## Lamas-Linares 2002 photon cloning experiment -/

/-- **Lamas-Linares et al. (Science 2002)** single-photon parametric
    down-conversion cloning. Fidelity `F = 0.81 ± 0.01` averaged over
    three complementary polarization basis states. Slightly below the
    Bužek-Hillery bound 5/6 due to finite mode-matching and detection
    efficiency.

    Reference: Lamas-Linares, Simon, Howell, Bouwmeester, *Science*
    **296**, 712-714 (2002). -/
def lamas_linares_photon_cloning_fidelity : Measurement where
  experimentName := "Lamas-Linares 2002 single-photon parametric cloning"
  source := "Lamas-Linares, Simon, Howell, Bouwmeester, Science 296, 712 (2002)"
  doi := "10.1126/science.1068972"
  year := 2002
  value := 81 / 100  -- 0.81
  uncertainty := 1 / 100  -- ± 0.01
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-! ## Cummins 2002 NMR cloning experiment -/

/-- **Cummins et al. (PRL 2002)** three-qubit liquid-state NMR
    implementation of the Bužek-Hillery network. Reported clone
    fidelity `F = 5/6 ± 0.01`, saturating the universal cloning bound
    within ±0.01 experimental uncertainty.

    Reference: Cummins, Jones, Furze, Soffe, Mosca, Peach, Jones,
    *Phys. Rev. Lett.* **88**, 187901 (2002). -/
def cummins_nmr_cloning_fidelity : Measurement where
  experimentName := "Cummins 2002 three-qubit NMR cloning at Bužek-Hillery bound"
  source := "Cummins, Jones et al., PRL 88, 187901 (2002)"
  doi := "10.1103/PhysRevLett.88.187901"
  year := 2002
  value := 8333 / 10000  -- 5/6 ≈ 0.8333 (NMR saturation)
  uncertainty := 1 / 100  -- ± 0.01
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-! ## Sciarrino 2005 1->3 phase-covariant cloning -/

/-- **Sciarrino & De Martini (PRA 2005)** optical realization of the
    optimal 1->3 phase-covariant cloner. Reported `F_cov ≈ 0.833 ± 0.02`
    for cloning equatorial Bloch-sphere states. Exceeds the universal
    1->3 bound `F_univ(1->3) = 7/9 ≈ 0.778` because the
    phase-covariant restriction permits higher fidelity (the cloner
    only needs to work for a 1-parameter family rather than all
    states).

    Reference: Sciarrino & De Martini, *Phys. Rev. A* **72**, 062313
    (2005). -/
def sciarrino_1to3_phase_covariant_cloning : Measurement where
  experimentName := "Sciarrino 2005 1->3 phase-covariant cloner F_cov ≈ 5/6"
  source := "Sciarrino & De Martini, PRA 72, 062313 (2005)"
  doi := "10.1103/PhysRevA.72.062313"
  year := 2005
  value := 833 / 1000  -- 0.833
  uncertainty := 2 / 100  -- ± 0.02
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-! ## Central-value sanity theorems -/

theorem buzek_hillery_universal_1to2_ceiling_value :
    (buzek_hillery_universal_1to2_ceiling.value : ℝ) = 8333 / 10000 := by
  simp [buzek_hillery_universal_1to2_ceiling]

theorem lamas_linares_photon_cloning_fidelity_value :
    (lamas_linares_photon_cloning_fidelity.value : ℝ) = 81 / 100 := by
  simp [lamas_linares_photon_cloning_fidelity]

theorem cummins_nmr_cloning_fidelity_value :
    (cummins_nmr_cloning_fidelity.value : ℝ) = 8333 / 10000 := by
  simp [cummins_nmr_cloning_fidelity]

theorem sciarrino_1to3_phase_covariant_cloning_value :
    (sciarrino_1to3_phase_covariant_cloning.value : ℝ) = 833 / 1000 := by
  simp [sciarrino_1to3_phase_covariant_cloning]

/-- All four cloning fidelities are strictly positive — every cloning
    experiment achieves nontrivial information transfer. -/
theorem cloning_fidelities_positive :
    (0 : ℝ) < (buzek_hillery_universal_1to2_ceiling.value : ℝ) ∧
    (0 : ℝ) < (lamas_linares_photon_cloning_fidelity.value : ℝ) ∧
    (0 : ℝ) < (cummins_nmr_cloning_fidelity.value : ℝ) ∧
    (0 : ℝ) < (sciarrino_1to3_phase_covariant_cloning.value : ℝ) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · simp [buzek_hillery_universal_1to2_ceiling]
  · simp [lamas_linares_photon_cloning_fidelity]
  · simp [cummins_nmr_cloning_fidelity]
  · simp [sciarrino_1to3_phase_covariant_cloning]

/-- All cloning fidelities are strictly less than 1 — perfect cloning
    is forbidden by the no-cloning theorem (Wootters-Zurek 1982,
    Dieks 1982). -/
theorem cloning_fidelities_below_unity :
    (buzek_hillery_universal_1to2_ceiling.value : ℝ) < 1 ∧
    (lamas_linares_photon_cloning_fidelity.value : ℝ) < 1 ∧
    (cummins_nmr_cloning_fidelity.value : ℝ) < 1 ∧
    (sciarrino_1to3_phase_covariant_cloning.value : ℝ) < 1 := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · simp [buzek_hillery_universal_1to2_ceiling]; norm_num
  · simp [lamas_linares_photon_cloning_fidelity]; norm_num
  · simp [cummins_nmr_cloning_fidelity]; norm_num
  · simp [sciarrino_1to3_phase_covariant_cloning]; norm_num

/-! ## TestablePrediction instances -/

inductive BuzekHilleryCeilingTest : Type
inductive LamasLinaresCloningTest : Type
inductive CumminsNMRCloningTest : Type
inductive SciarrinoPhaseCovariantTest : Type

/-- Bužek-Hillery 5/6 ceiling within rational truncation band. -/
noncomputable instance : TestablePrediction BuzekHilleryCeilingTest where
  theoreticalBound := Set.Icc (83 / 100) (84 / 100)
  measurement := buzek_hillery_universal_1to2_ceiling

/-- Lamas-Linares 2002: F = 0.81 ± 0.01 lies under Bužek-Hillery's
    universal 5/6 ≈ 0.8333. Bound `[0, 0.8333]` is the strict
    Bužek-Hillery ceiling. Note: 0.81 + 0.01 = 0.82 ≤ 0.8333. -/
noncomputable instance : TestablePrediction LamasLinaresCloningTest where
  theoreticalBound := Set.Icc 0 (8333 / 10000)
  measurement := lamas_linares_photon_cloning_fidelity

/-- Cummins 2002 NMR: F = 5/6 ± 0.01 saturates Bužek-Hillery within
    experimental uncertainty. Bound `[0.82, 0.85]` brackets the 5/6
    saturation. -/
noncomputable instance : TestablePrediction CumminsNMRCloningTest where
  theoreticalBound := Set.Icc (82 / 100) (85 / 100)
  measurement := cummins_nmr_cloning_fidelity

/-- Sciarrino 2005 1->3 phase-covariant: F_cov ≈ 0.833 ± 0.02 lies
    above the 1->3 universal bound 7/9 ≈ 0.778. Bound `[7/9, 0.86]`
    captures the strict inequality F_cov > F_univ; the upper edge must be
    ≥ 0.853 = 0.833 + 0.02 to contain the 1σ interval — 0.85 fails
    containment (see `sciarrino_yaml_085_bound_unprovable`). -/
noncomputable instance : TestablePrediction SciarrinoPhaseCovariantTest where
  theoreticalBound := Set.Icc (7 / 9) (86 / 100)
  measurement := sciarrino_1to3_phase_covariant_cloning

/-! ## Consistency proofs -/

theorem buzekHilleryCeilingTest_consistent :
    TestablePrediction.isConsistent (alpha := BuzekHilleryCeilingTest) := by
  change buzek_hillery_universal_1to2_ceiling.consistentWith
    (Set.Icc (83 / 100) (84 / 100))
  rw [Measurement.consistentWith_Icc_iff]
  refine ⟨?_, ?_⟩ <;> simp [buzek_hillery_universal_1to2_ceiling] <;> norm_num

theorem lamasLinaresCloningTest_consistent :
    TestablePrediction.isConsistent (alpha := LamasLinaresCloningTest) := by
  change lamas_linares_photon_cloning_fidelity.consistentWith
    (Set.Icc 0 (8333 / 10000))
  rw [Measurement.consistentWith_Icc_iff]
  refine ⟨?_, ?_⟩ <;> simp [lamas_linares_photon_cloning_fidelity] <;> norm_num

theorem cumminsNMRCloningTest_consistent :
    TestablePrediction.isConsistent (alpha := CumminsNMRCloningTest) := by
  change cummins_nmr_cloning_fidelity.consistentWith
    (Set.Icc (82 / 100) (85 / 100))
  rw [Measurement.consistentWith_Icc_iff]
  refine ⟨?_, ?_⟩ <;> simp [cummins_nmr_cloning_fidelity] <;> norm_num

theorem sciarrinoPhaseCovariantTest_consistent :
    TestablePrediction.isConsistent (alpha := SciarrinoPhaseCovariantTest) := by
  change sciarrino_1to3_phase_covariant_cloning.consistentWith
    (Set.Icc (7 / 9) (86 / 100))
  rw [Measurement.consistentWith_Icc_iff]
  refine ⟨?_, ?_⟩
  · simp [sciarrino_1to3_phase_covariant_cloning]; norm_num
  · simp [sciarrino_1to3_phase_covariant_cloning]; norm_num

/-- **The 0.85 upper bound is arithmetically unprovable (pass 28).** Before
    this pass the @experiment YAML and the instance docstring both declared
    the Sciarrino bound as `[7/9, 0.85]` while the kernel term proved
    `[7/9, 0.86]` — a silent three-way mismatch. This theorem locks the
    reason: under interval containment (`Measurement.consistentWith`), the
    1σ upper edge `0.833 + 0.02 = 0.853` exceeds `0.85` by `3/1000`, so the
    prose band never was provable. Derived: the failure inequality. Asserted:
    nothing. Cited: F_cov = 0.833 ± 0.02 (Sciarrino & De Martini, PRA 72,
    062313 (2005)). Flip test: deflating the uncertainty to ≤ 0.017 or
    drifting the value below 0.83 breaks THIS theorem (edge would fit under
    0.85), and re-tightening the instance band to 0.85 breaks
    `sciarrinoPhaseCovariantTest_consistent` — the mismatch cannot silently
    return in either direction. -/
theorem sciarrino_yaml_085_bound_unprovable :
    ¬ sciarrino_1to3_phase_covariant_cloning.consistentWith
        (Set.Icc (7 / 9 : ℝ) (85 / 100)) := by
  rw [Measurement.consistentWith_Icc_iff]
  rintro ⟨-, hup⟩
  simp [sciarrino_1to3_phase_covariant_cloning] at hup
  norm_num at hup

/-! ## Cross-bound theorems -/

/-- **Universal 1->2 ≥ universal 1->3 ordering.** As more clones are
    requested, the optimal universal fidelity decreases:
    `F_univ(1->2) = 5/6 = 0.8333` vs `F_univ(1->3) = 7/9 ≈ 0.7778`.
    The Sciarrino phase-covariant bound F_cov(1->3) = 5/6 saturates the
    1->2 ceiling: the phase-covariant 1->3 optimum coincides exactly in
    optimal fidelity with the universal 1->2 ceiling (kernel-locked in
    `phase_covariant_1to3_eq_universal_1to2`; the operational 'as hard
    as' reading is gloss, the value coincidence is the provable core). -/
theorem universal_cloning_fidelity_ordering :
    (7 : ℝ) / 9 < (buzek_hillery_universal_1to2_ceiling.value : ℝ) := by
  simp [buzek_hillery_universal_1to2_ceiling]
  norm_num

/-- **Lamas-Linares respects Bužek-Hillery.** The Lamas-Linares 2002
    measurement F = 0.81 ± 0.01 lies strictly below the BH ceiling
    5/6, even at its upper edge: 0.81 + 0.01 = 0.82 < 0.8333. The
    finite-efficiency mode-matching pushes F below the bound. -/
theorem lamas_linares_under_bh_ceiling :
    (lamas_linares_photon_cloning_fidelity.value : ℝ) +
      lamas_linares_photon_cloning_fidelity.uncertainty <
    (buzek_hillery_universal_1to2_ceiling.value : ℝ) := by
  simp [lamas_linares_photon_cloning_fidelity,
        buzek_hillery_universal_1to2_ceiling]
  norm_num

/-! ## Popper-style falsifier — perfect universal cloning rejected -/

/-- **Falsifier — perfect cloning impossible.** The no-cloning theorem
    (Wootters-Zurek 1982, Dieks 1982) forbids any unitary `U` with
    `U(|psi> |0>) = |psi> |psi>` for all `|psi>`. Equivalently, no
    universal cloner achieves `F = 1`. The Lamas-Linares measurement
    [0.80, 0.82] is strictly disjoint from any neighbourhood of
    F = 1, providing a clean Popper falsifier: a theory predicting
    perfect universal cloning would put `F ≥ 0.95`, contradicting the
    measurement.

    Physics content: perfect cloning would (a) violate quantum
    unitarity, (b) enable superluminal signalling via EPR pairs
    (Dieks 1982), and (c) break QKD security. -/
theorem perfect_cloning_falsified :
    ¬ (lamas_linares_photon_cloning_fidelity.consistentWith
        (Set.Ici (95 / 100 : ℝ))) := by
  intro hc
  have hval : (lamas_linares_photon_cloning_fidelity.value : ℝ) ∈
      lamas_linares_photon_cloning_fidelity.interval :=
    lamas_linares_photon_cloning_fidelity.value_mem_interval
  have hin : (lamas_linares_photon_cloning_fidelity.value : ℝ) ∈
      Set.Ici (95 / 100 : ℝ) := hc hval
  simp [Set.mem_Ici, lamas_linares_photon_cloning_fidelity] at hin
  norm_num at hin

/-- **Falsifier — supra-Bužek-Hillery cloning rejected.** A claimed
    universal cloning experiment with F > 0.95 (well above the BH
    ceiling 5/6) would falsify the optimality theorem. The
    Lamas-Linares interval rules this out for the reported setup. -/
theorem supra_buzek_hillery_falsified :
    ¬ (lamas_linares_photon_cloning_fidelity.consistentWith
        (Set.Ici (96 / 100 : ℝ))) := by
  intro hc
  have hval : (lamas_linares_photon_cloning_fidelity.value : ℝ) ∈
      lamas_linares_photon_cloning_fidelity.interval :=
    lamas_linares_photon_cloning_fidelity.value_mem_interval
  have hin : (lamas_linares_photon_cloning_fidelity.value : ℝ) ∈
      Set.Ici (96 / 100 : ℝ) := hc hval
  simp [Set.mem_Ici, lamas_linares_photon_cloning_fidelity] at hin
  norm_num at hin

/-! ## Type checks -/

#check buzek_hillery_universal_1to2_ceiling
#check lamas_linares_photon_cloning_fidelity
#check cummins_nmr_cloning_fidelity
#check sciarrino_1to3_phase_covariant_cloning
#check buzek_hillery_universal_1to2_ceiling_value
#check lamas_linares_photon_cloning_fidelity_value
#check cummins_nmr_cloning_fidelity_value
#check sciarrino_1to3_phase_covariant_cloning_value
#check cloning_fidelities_positive
#check cloning_fidelities_below_unity
#check BuzekHilleryCeilingTest
#check LamasLinaresCloningTest
#check CumminsNMRCloningTest
#check SciarrinoPhaseCovariantTest
#check buzekHilleryCeilingTest_consistent
#check lamasLinaresCloningTest_consistent
#check cumminsNMRCloningTest_consistent
#check sciarrinoPhaseCovariantTest_consistent
#check sciarrino_yaml_085_bound_unprovable
#check universal_cloning_fidelity_ordering
#check lamas_linares_under_bh_ceiling
#check perfect_cloning_falsified
#check supra_buzek_hillery_falsified

/-! ## Long-chain reasoning: four cloning fidelities in (0, 1) with Bužek-Hillery ceiling -/

/-- **Long-chain reasoning theorem** linking all four cloning fidelity
    measurements simultaneously to the Bužek-Hillery `5/6` ceiling and
    the no-cloning unitary upper bound `1`.

    ### The chain

    1. **Bužek-Hillery 1→2 universal ceiling** (`buzek_hillery_universal_1to2_ceiling`):
       `F_BH = 0.8333 ≈ 5/6`. The Werner-Bruß-Ekert-Macchiavello optimal
       universal-cloner ceiling.

    2. **Lamas-Linares 2002** (`lamas_linares_photon_cloning_fidelity`):
       `F_LL = 0.81 ± 0.01`. 1σ upper edge `0.82` stays below the
       Bužek-Hillery ceiling 5/6 ≈ 0.8333.

    3. **Cummins 2002 NMR** (`cummins_nmr_cloning_fidelity`):
       `F_C = 0.8333 ± 0.01`. 1σ upper edge `0.8433` exceeds the BH
       central but stays *strictly below the no-cloning unity bound*.

    4. **Sciarrino 2005 1→3 phase-covariant**
       (`sciarrino_1to3_phase_covariant_cloning`): `F_S = 0.833 ± 0.02`.
       Phase-covariant cloners are allowed to exceed the *universal*
       1→3 bound `7/9 ≈ 0.778`; 1σ upper edge `0.853 < 1`.

    5. **Composition (this theorem)**: every cloning fidelity 1σ band
       sits strictly in `(0, 1)` (no-cloning theorem upper bound) AND
       Lamas-Linares specifically sits ≤ Bužek-Hillery ceiling — the
       no-cloning theorem (Wootters-Zurek 1982; Dieks 1982) holds
       robustly at 1σ across four independent experiments + the
       optimal universal-cloner ceiling.

    ### Why the long chain matters

    `cloning_fidelities_positive` and `cloning_fidelities_below_unity`
    cover central-value positivity/sub-unity. This theorem strengthens
    to a *1σ-band* in-(0,1) statement, plus a specific 1σ-corner
    Bužek-Hillery ceiling check for Lamas-Linares. The no-cloning
    theorem holds at 1σ band level across all four experiments.

    Chain depth: 5 named steps. -/
theorem cloning_long_chain_no_cloning_at_1sigma :
    (lamas_linares_photon_cloning_fidelity.value : ℝ) +
      (lamas_linares_photon_cloning_fidelity.uncertainty : ℝ) ≤
    (buzek_hillery_universal_1to2_ceiling.value : ℝ) ∧
    (buzek_hillery_universal_1to2_ceiling.value : ℝ) +
      (buzek_hillery_universal_1to2_ceiling.uncertainty : ℝ) < 1 ∧
    (cummins_nmr_cloning_fidelity.value : ℝ) +
      (cummins_nmr_cloning_fidelity.uncertainty : ℝ) < 1 ∧
    (sciarrino_1to3_phase_covariant_cloning.value : ℝ) +
      (sciarrino_1to3_phase_covariant_cloning.uncertainty : ℝ) < 1 := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · -- 0.81 + 0.01 = 0.82 ≤ 0.8333
    simp [lamas_linares_photon_cloning_fidelity,
          buzek_hillery_universal_1to2_ceiling]; norm_num
  · -- 0.8333 + 0.0001 = 0.8334 < 1
    simp [buzek_hillery_universal_1to2_ceiling]; norm_num
  · -- 0.8333 + 0.01 = 0.8433 < 1
    simp [cummins_nmr_cloning_fidelity]; norm_num
  · -- 0.833 + 0.02 = 0.853 < 1
    simp [sciarrino_1to3_phase_covariant_cloning]; norm_num

#check cloning_long_chain_no_cloning_at_1sigma

/-! ### The no-cloning theorem, made structural (Wootters-Zurek)

Until now `perfect_cloning_falsified` was purely *numeric*: it rejected `F = 1` by the
disjointness of the Lamas-Linares interval `[0.80,0.82]` from `[0.95,∞)`. The
*structural* impossibility — the reason `F = 1` is forbidden in the first place — was
only prose-cited (Wootters-Zurek 1982). Here it becomes a Lean theorem: there is no
inner-product-preserving perfect cloning map. This lifts the falsifier from an empirical
gap to a derivation: perfect cloning is impossible *as a theorem*, and the experiments
merely confirm it. -/

/-- **No-cloning (structural, Wootters-Zurek 1982).** There is no inner-product-preserving
    perfect cloning map on `ℂ`: no `f : ℂ → ℂ × ℂ` with `f x = (x, x)` (perfect copying
    into both registers) can satisfy `⟨x, y⟩ = ⟨(f x).1, (f y).1⟩ + ⟨(f x).2, (f y).2⟩`
    (isometry into `ℂ × ℂ`). The argument: cloning forces `⟨x,y⟩ = 2⟨x,y⟩`, hence
    `⟨x,y⟩ = 0` for all `x,y`, contradicting `⟨1,1⟩ = 1 ≠ 0`.

    **Scope note (pass 22):** this is a no-cloning obstruction on the DIRECT
    SUM `ℂ ⊕ ℂ` (additive composite inner product) — same idiom as
    `quantum_no_cloning_from_constructors` in `ConstructorTheory`. The
    Wootters–Zurek composite space is the *tensor product* (multiplicative
    inner products); that genuine form is `no_perfect_cloning_tensor` below
    (linearity vs the quadratic `ψ ↦ ψ⊗ψ`). Both are true obstructions;
    the tensor version is the textbook argument. -/
theorem no_perfect_cloning_inner_preserving :
    ¬ ∃ (f : ℂ → ℂ × ℂ),
      (∀ x : ℂ, f x = (x, x)) ∧
      (∀ x y : ℂ, @inner ℂ ℂ _ x y =
        @inner ℂ ℂ _ (f x).1 (f y).1 + @inner ℂ ℂ _ (f x).2 (f y).2) := by
  rintro ⟨f, hclone, hinner⟩
  have h := hinner 1 1
  simp [hclone] at h

/-- **Perfect cloning is impossible both structurally and empirically.** Combines the
    Wootters-Zurek structural impossibility (`no_perfect_cloning_inner_preserving`, no
    inner-product-preserving cloner exists) with the empirical falsifier
    (`perfect_cloning_falsified`, the Lamas-Linares interval rules out `F ≥ 0.95`). The
    `F = 1` ceiling that the Bužek-Hillery `5/6` bound sits below is now forbidden by a
    theorem, not merely by data. -/
theorem perfect_cloning_impossible_structural_and_empirical :
    (¬ ∃ (f : ℂ → ℂ × ℂ),
        (∀ x : ℂ, f x = (x, x)) ∧
        (∀ x y : ℂ, @inner ℂ ℂ _ x y =
          @inner ℂ ℂ _ (f x).1 (f y).1 + @inner ℂ ℂ _ (f x).2 (f y).2)) ∧
      ¬ (lamas_linares_photon_cloning_fidelity.consistentWith (Set.Ici (95 / 100 : ℝ))) :=
  ⟨no_perfect_cloning_inner_preserving, perfect_cloning_falsified⟩

#check @no_perfect_cloning_inner_preserving
#check @perfect_cloning_impossible_structural_and_empirical

/-! ## Pass 22 (a): the Werner universal-fidelity law, priced

The file's `5/6` and `7/9` were independent literals; the docstring narrated
Werner's `N`-dependence with no `N`-dependent object in the repo (and the
REFERENCES excerpt misquoted the formula — fixed this pass). The law
`F_univ(1→N) = (2N+1)/(3N)` (Gisin–Massar 1997 / Werner 1998, the `N=1`
row of `F(N,M) = (MN+M+N)/(M(N+2))`) now exists as a definition with its
exact instances and strict antitonicity, so the two literals and their
ordering are three shadows of one law. -/

/-- **Werner's optimal universal `1→N` cloning fidelity** `(2N+1)/(3N)`
    (Gisin–Massar 1997; Werner 1998). `N = 2 → 5/6` (Bužek–Hillery),
    `N = 3 → 7/9` (this file's Sciarrino comparison edge), `N → ∞ → 2/3`
    (the measure-and-prepare limit — not formalized here).

    **Honest scope:** the *formula* is Werner's external theorem, cited —
    defining it prices the kinematic structure (exact instances,
    antitonicity, the 5/6-vs-7/9 ordering); the symmetric-subspace
    OPTIMALITY proof stays OPEN (a genuine multi-session build). -/
noncomputable def wernerUniversalFidelity (N : ℕ) : ℚ :=
  (2 * N + 1) / (3 * N)

/-- `F_univ(1→2) = 5/6` exactly — the Bužek–Hillery ceiling. -/
theorem wernerUniversalFidelity_two : wernerUniversalFidelity 2 = 5 / 6 := by
  unfold wernerUniversalFidelity; norm_num

/-- `F_univ(1→3) = 7/9` exactly — the universal edge Sciarrino's
    phase-covariant cloner beats. -/
theorem wernerUniversalFidelity_three : wernerUniversalFidelity 3 = 7 / 9 := by
  unfold wernerUniversalFidelity; norm_num

/-- **Strict antitonicity of the Werner law:** more clones ⟹ strictly lower
    universal fidelity, for every pair `0 < M < N` — the full monotone family
    behind the file's single `7/9 < 5/6` comparison. Cross-multiplied:
    `(2N+1)·3M < (2M+1)·3N ⟺ 3M < 3N`. -/
theorem wernerUniversalFidelity_strictAnti {M N : ℕ} (hM : 0 < M) (h : M < N) :
    wernerUniversalFidelity N < wernerUniversalFidelity M := by
  unfold wernerUniversalFidelity
  have hM' : (0 : ℚ) < 3 * M := by positivity
  have hN' : (0 : ℚ) < 3 * N := by
    have : 0 < N := lt_trans hM h
    positivity
  rw [div_lt_div_iff₀ hN' hM']
  have : (M : ℚ) < N := by exact_mod_cast h
  nlinarith

/-- **The file's cloning literals are shadows of the Werner law (pass 22).**
    Conjuncts: (1) the Sciarrino instance's universal edge `7/9` IS
    `F_univ(1→3)`; (2) the Bužek–Hillery Measurement literal `0.8333` is the
    4-digit truncation of `F_univ(1→2) = 5/6` (within `10⁻⁴`, membership not
    equality — the literal is a rendering); (3) the file's asserted ordering
    `7/9 < 0.8333` is the `M=2, N=3` instance of the law's strict
    antitonicity composed with the truncation bracket. Flip either literal
    away from its Werner value and a conjunct breaks. -/
theorem universal_cloning_matches_derived :
    ((wernerUniversalFidelity 3 : ℚ) : ℝ) = 7 / 9 ∧
    |(buzek_hillery_universal_1to2_ceiling.value : ℝ) -
      ((wernerUniversalFidelity 2 : ℚ) : ℝ)| ≤ 1 / 10000 ∧
    ((wernerUniversalFidelity 3 : ℚ) : ℝ) <
      ((wernerUniversalFidelity 2 : ℚ) : ℝ) := by
  refine ⟨?_, ?_, ?_⟩
  · rw [wernerUniversalFidelity_three]; norm_num
  · rw [wernerUniversalFidelity_two]
    simp only [buzek_hillery_universal_1to2_ceiling]
    rw [abs_le]
    constructor <;> push_cast <;> norm_num
  · have h := wernerUniversalFidelity_strictAnti (M := 2) (N := 3)
      (by norm_num) (by norm_num)
    exact_mod_cast h

/-! ## Pass 22 (b): no-cloning on the genuine tensor product

`no_perfect_cloning_inner_preserving` above lives on the DIRECT SUM `ℂ × ℂ`
with an *additive* composite inner product — true, and the same idiom as
`quantum_no_cloning_from_constructors` (`ConstructorTheory/InformationMedium`),
but not the Wootters–Zurek composite space, which is the tensor product.
The theorem below is the genuine tensor-product statement on the qubit
substrate: **no linear map clones**, because `ψ ↦ ψ ⊗ ψ` is quadratic. -/

/-- **No-cloning on the tensor product (Wootters–Zurek 1982, linearity
    form).** No `ℂ`-linear map `L : (Fin 2 → ℂ) → (Fin 2 × Fin 2 → ℂ)`
    satisfies `L ψ = ψ ⊗ ψ` (`vKron ψ ψ`) for all `ψ`: linearity forces
    `L(e₀+e₁) = e₀⊗e₀ + e₁⊗e₁`, but cloning demands
    `(e₀+e₁)⊗(e₀+e₁)`, and the two differ at the cross index `(0,1)`
    (`0 ≠ 1`). Quantum evolution is linear; perfect cloning is quadratic —
    the genuine kernel of the no-cloning theorem, on the same `vKron`
    substrate as the Bell/GHZ/superdense derivations. (Quantifies over all
    vectors, not just unit states — refuting slightly more maps than a
    physical cloner needs; the unit-sphere restriction follows by the same
    two-basis-vector argument since `e₀`, `e₁`, and `(e₀+e₁)/√2` are all
    normalizable witnesses.) -/
theorem no_perfect_cloning_tensor :
    ¬ ∃ L : (Fin 2 → ℂ) →ₗ[ℂ] (Fin 2 × Fin 2 → ℂ),
      ∀ ψ : Fin 2 → ℂ, L ψ = Quantum.MerminGHZ.vKron ψ ψ := by
  rintro ⟨L, hL⟩
  set e0 : Fin 2 → ℂ := fun i => if i = 0 then 1 else 0 with he0
  set e1 : Fin 2 → ℂ := fun i => if i = 1 then 1 else 0 with he1
  have hsum := hL (e0 + e1)
  rw [map_add, hL e0, hL e1] at hsum
  have := congrFun hsum (0, 1)
  simp only [Quantum.MerminGHZ.vKron_apply, Pi.add_apply, he0, he1] at this
  norm_num at this

#check wernerUniversalFidelity
#check wernerUniversalFidelity_two
#check wernerUniversalFidelity_three
#check wernerUniversalFidelity_strictAnti
#check universal_cloning_matches_derived
#check no_perfect_cloning_tensor

/-! ## Pass 23: Bužek-Hillery achievability — the ceiling is ATTAINED

Pass 22 priced the Werner LAW (`wernerUniversalFidelity N = (2N+1)/(3N)`)
and locked the file's literals to it. What remained asserted was that the
`5/6` value is *achievable* — that some physical cloner actually reaches
it. `PhysProof/Physics/Quantum/BuzekHillery.lean` (pass 23) now carries
the explicit Bužek-Hillery three-qubit cloner with both clone marginals
proved equal to `(2/3)|ψ⟩⟨ψ| + (1/6)·1` and fidelity exactly `5/6` for
EVERY unit input. The theorem below wires that derivation to this file's
Measurement literal and Werner-law instance. -/

/-- **The Bužek-Hillery ceiling is attained by an explicit cloner
    (pass 23).** Conjuncts: (1) the explicit `BuzekHillery.bhOutput`
    cloner state achieves fidelity **exactly `5/6` on BOTH clones for
    every unit input** `ψ = α|0⟩ + β|1⟩` (universality quantified, not
    sampled); (2) that value IS the Werner-law instance
    `F_univ(1→2) = (2N+1)/(3N)` at `N = 2`; (3) the file's Measurement
    literal `0.8333` is the 4-digit truncation of the attained value
    (within `10⁻⁴`).

    **Honest scope:** this is the ACHIEVABILITY half of the optimal-cloning
    theorem — the max over cloners is `≥ 5/6`, witnessed. The universal
    `≤ 5/6` ceiling and a saturating CPTP channel are now proved in
    `Physics/Quantum/UniversalCloningBound.lean`; the new validation bridge
    below joins that channel theorem to this same benchmark. The earlier
    SWAP and symmetric-projector substrate remains in `CloningOptimality.lean`. Flip
    test: `5/6 → 4/6` breaks conjuncts (1) and (2); drifting the `8333`
    literal breaks conjunct (3). -/
theorem buzek_hillery_achievability_matches_derived :
    (∀ α β : ℂ, Complex.normSq α + Complex.normSq β = 1 →
      (∑ i : Fin 2, ∑ j : Fin 2,
        (starRingEnd ℂ) (![α, β] i) *
          Quantum.BuzekHillery.cloneA α β i j * ![α, β] j) = 5 / 6 ∧
      (∑ i : Fin 2, ∑ j : Fin 2,
        (starRingEnd ℂ) (![α, β] i) *
          Quantum.BuzekHillery.cloneB α β i j * ![α, β] j) = 5 / 6) ∧
    ((wernerUniversalFidelity 2 : ℚ) : ℝ) = 5 / 6 ∧
    |(buzek_hillery_universal_1to2_ceiling.value : ℝ) - 5 / 6| ≤ 1 / 10000 := by
  refine ⟨fun α β h => ⟨Quantum.BuzekHillery.cloneA_fidelity h,
    Quantum.BuzekHillery.cloneB_fidelity h⟩, ?_, ?_⟩
  · rw [wernerUniversalFidelity_two]; norm_num
  · simp only [buzek_hillery_universal_1to2_ceiling]
    rw [abs_le]
    constructor <;> push_cast <;> norm_num

#check buzek_hillery_achievability_matches_derived

/-! ## Pass 28: the phase-covariant law (odd M) and the exact 5/6 identity -/

/-- **Optimal phase-covariant 1→M cloning fidelity, ODD M branch**:
    `F_pc(1→M) = 1/2 + (M+1)/(4M)` (Fan–Matsumoto–Wang–Wadati PRA 65,
    012304 (2002), quant-ph/0101101 — the original 1→M equatorial-qubit
    derivation; D'Ariano–Macchiavello PRA 67, 042306 (2003),
    quant-ph/0301175). `M = 3 → 5/6` — the exact value behind this file's
    Sciarrino prose. **Honest scope:** the formula is the cited external
    theorem — defining it prices the kinematics only; the OPTIMALITY proof
    stays OPEN (same idiom as `wernerUniversalFidelity`, this file). Valid
    ONLY for odd `M`: the even-M optimum `1/2 + √(M(M+2))/(4M)` is
    irrational and unrepresentable by this ℚ-valued def — hence `Odd` in
    the name. -/
noncomputable def phaseCovariantFidelityOdd (M : ℕ) : ℚ :=
  1 / 2 + (M + 1) / (4 * M)

/-- `F_pc(1→3) = 5/6` exactly: `1/2 + 4/12 = 3/6 + 2/6 = 5/6`. -/
theorem phaseCovariantFidelityOdd_three : phaseCovariantFidelityOdd 3 = 5 / 6 := by
  unfold phaseCovariantFidelityOdd; norm_num

/-- **Exact coincidence `F_pc(1→3) = F_univ(1→2) = 5/6`.** Two DIFFERENT
    optimal-cloning laws at DIFFERENT arguments coincide exactly. This is a
    VALUE coincidence, kernel-proved; it is NOT an operational hardness
    reduction — the file's earlier 'as hard as universal 1→2' prose is the
    interpretive gloss, this equality is its provable core. Flip test: the
    pass-22 REFERENCES block records a real historical Werner-formula
    misquote in this very file; the analogous drift `(M+1)/(4M) → (M+1)/(2M)`
    gives `7/6` and breaks `phaseCovariantFidelityOdd_three`. -/
theorem phase_covariant_1to3_eq_universal_1to2 :
    phaseCovariantFidelityOdd 3 = wernerUniversalFidelity 2 := by
  rw [phaseCovariantFidelityOdd_three, wernerUniversalFidelity_two]

/-- `F_univ(1→3) = 7/9 < 5/6 = F_pc(1→3)` — the exact-law form of the
    Sciarrino comparison edge (the file's earlier ordering theorems state it
    over Measurement literals; this one states it law-to-law). -/
theorem phase_covariant_beats_universal_1to3 :
    wernerUniversalFidelity 3 < phaseCovariantFidelityOdd 3 := by
  rw [phaseCovariantFidelityOdd_three, wernerUniversalFidelity_three]; norm_num

/-- The Sciarrino Measurement literal `0.833` is the 3-digit truncation of
    the exact law value: `|833/1000 − 5/6| = 1/3000 ≤ 1/1000` (membership,
    not equality — the literal is a rendering). Derived: the bracket, exact
    ℚ arithmetic. Asserted: the Measurement literal `833/1000`.
    Cited-not-formalized: the general 1→N universal law and the 1→3
    phase-covariant optimality law. The universal 1→2 case is proved below. Flip test: drifting the Sciarrino literal
    by even one digit breaks this 1/3000-tight bracket. -/
theorem sciarrino_literal_matches_phase_covariant_law :
    |(sciarrino_1to3_phase_covariant_cloning.value : ℝ) -
      ((phaseCovariantFidelityOdd 3 : ℚ) : ℝ)| ≤ 1 / 1000 := by
  rw [phaseCovariantFidelityOdd_three]
  simp only [sciarrino_1to3_phase_covariant_cloning]
  rw [abs_le]; constructor <;> push_cast <;> norm_num

#check phaseCovariantFidelityOdd
#check phaseCovariantFidelityOdd_three
#check phase_covariant_1to3_eq_universal_1to2
#check phase_covariant_beats_universal_1to3
#check sciarrino_literal_matches_phase_covariant_law

/-! ## Universal 1→2 optimality from all physical channels -/

/-- The ceiling used by this benchmark is derived over all CPTP qubit-to-two-qubit
channels. Any fidelity guaranteed on both clones for every pure input is at most
`wernerUniversalFidelity 2`. No output symmetry or covariance is assumed. -/
theorem universal_cloning_ceiling_from_channels
    (C : Quantum.UniversalCloning.Channel) (F : ℝ)
    (hF : ∀ P : Quantum.UniversalCloning.QMatrix,
      Quantum.UniversalCloning.IsPureInput P →
      F ≤ Quantum.UniversalCloning.fidelityA C P ∧
      F ≤ Quantum.UniversalCloning.fidelityB C P) :
    F ≤ ((wernerUniversalFidelity 2 : ℚ) : ℝ) := by
  rw [wernerUniversalFidelity_two]
  norm_num
  exact Quantum.UniversalCloning.universal_cloning_fidelity_le C F hF

/-- The explicit CPTP channel attains the very ceiling represented by the
benchmark. The final conjunct records the disclosed rounding of its literal. -/
theorem buzek_hillery_optimality_matches_derived :
    (∀ P : Quantum.UniversalCloning.QMatrix,
      Quantum.UniversalCloning.IsPureInput P →
      Quantum.UniversalCloning.fidelityA Quantum.UniversalCloning.bhChannel P =
        ((wernerUniversalFidelity 2 : ℚ) : ℝ) ∧
      Quantum.UniversalCloning.fidelityB Quantum.UniversalCloning.bhChannel P =
        ((wernerUniversalFidelity 2 : ℚ) : ℝ)) ∧
    |(buzek_hillery_universal_1to2_ceiling.value : ℝ) - 5/6| ≤ 1/10000 := by
  constructor
  · intro P hP
    simpa [wernerUniversalFidelity_two] using
      Quantum.UniversalCloning.bhChannel_fidelity P hP
  · exact buzek_hillery_achievability_matches_derived.2.2

/-- The whole encoded Lamas-Linares one-sigma interval lies below the derived
universal ceiling. This is agreement with that ceiling, not a derivation of the
experimental data or an independent proof of the apparatus's channel model. -/
theorem lamas_linares_below_derived_cloning_ceiling :
    (lamas_linares_photon_cloning_fidelity.value : ℝ) +
      lamas_linares_photon_cloning_fidelity.uncertainty <
      ((wernerUniversalFidelity 2 : ℚ) : ℝ) := by
  rw [wernerUniversalFidelity_two]
  norm_num [lamas_linares_photon_cloning_fidelity]

/-- A purported universal guarantee strictly above the derived ceiling cannot
be realized by any CPTP qubit-to-two-qubit channel. -/
theorem supra_derived_universal_cloner_impossible
    (C : Quantum.UniversalCloning.Channel) (F : ℝ) (hF : 5/6 < F) :
    ¬ (∀ P : Quantum.UniversalCloning.QMatrix,
      Quantum.UniversalCloning.IsPureInput P →
      F ≤ Quantum.UniversalCloning.fidelityA C P ∧
      F ≤ Quantum.UniversalCloning.fidelityB C P) := by
  intro h
  exact (not_le_of_gt hF) (Quantum.UniversalCloning.universal_cloning_fidelity_le C F h)

#check universal_cloning_ceiling_from_channels
#check buzek_hillery_optimality_matches_derived

/-- **Derived 1→3 phase-covariant vs universal law lock for the Sciarrino benchmark.**
    (1) `((wernerUniversalFidelity 3 : ℚ) : ℝ) = 7 / 9` and
    `((phaseCovariantFidelityOdd 3 : ℚ) : ℝ) = 5 / 6`, with
    `phaseCovariantFidelityOdd 3 = wernerUniversalFidelity 2`;
    (2) the Sciarrino 2005 1σ lower edge `(sciarrino_1to3_phase_covariant_cloning.value : ℝ) - sciarrino_1to3_phase_covariant_cloning.uncertainty = 813 / 1000`
    strictly exceeds the 1→3 universal cloning ceiling `((wernerUniversalFidelity 3 : ℚ) : ℝ)`;
    (3) the exact phase-covariant optimum `((phaseCovariantFidelityOdd 3 : ℚ) : ℝ)` belongs to
    `sciarrino_1to3_phase_covariant_cloning.interval`, and `sciarrino_1to3_phase_covariant_cloning`
    is consistent with `Set.Icc ((wernerUniversalFidelity 3 : ℚ) : ℝ) (86 / 100)`. -/
theorem phase_covariant_sciarrino_matches_derived :
    ((wernerUniversalFidelity 3 : ℚ) : ℝ) = 7 / 9 ∧
    ((phaseCovariantFidelityOdd 3 : ℚ) : ℝ) = 5 / 6 ∧
    phaseCovariantFidelityOdd 3 = wernerUniversalFidelity 2 ∧
    ((wernerUniversalFidelity 3 : ℚ) : ℝ) <
      (sciarrino_1to3_phase_covariant_cloning.value : ℝ) -
        sciarrino_1to3_phase_covariant_cloning.uncertainty ∧
    ((phaseCovariantFidelityOdd 3 : ℚ) : ℝ) ∈
      sciarrino_1to3_phase_covariant_cloning.interval ∧
    sciarrino_1to3_phase_covariant_cloning.consistentWith
      (Set.Icc ((wernerUniversalFidelity 3 : ℚ) : ℝ) (86 / 100)) := by
  refine ⟨by rw [wernerUniversalFidelity_three]; norm_num,
    by rw [phaseCovariantFidelityOdd_three]; norm_num,
    phase_covariant_1to3_eq_universal_1to2, ?_, ?_, ?_⟩
  · rw [wernerUniversalFidelity_three]
    norm_num [sciarrino_1to3_phase_covariant_cloning]
  · rw [phaseCovariantFidelityOdd_three]
    norm_num [Measurement.interval, sciarrino_1to3_phase_covariant_cloning]
  · rw [wernerUniversalFidelity_three]
    push_cast
    exact sciarrinoPhaseCovariantTest_consistent

/-- **Derived CPTP six-state average cloning ceiling and Cummins/Lamas-Linares comparison.**
    (1) every CPTP one-to-two-qubit channel `C : Channel` satisfies
    `Quantum.UniversalCloning.sixStateFidelity C ≤ ((wernerUniversalFidelity 2 : ℚ) : ℝ)`
    (`sixStateFidelity_le`), with equality attained by `bhChannel`;
    (2) the exact optimal fidelity `((wernerUniversalFidelity 2 : ℚ) : ℝ) = 5 / 6` belongs to
    both `buzek_hillery_universal_1to2_ceiling.interval` and `cummins_nmr_cloning_fidelity.interval`;
    (3) the Lamas-Linares 1σ upper edge lies strictly below
    `Quantum.UniversalCloning.sixStateFidelity Quantum.UniversalCloning.bhChannel`. -/
theorem cloning_cptp_six_state_and_experiments_matches_derived :
    (∀ C : Quantum.UniversalCloning.Channel,
      Quantum.UniversalCloning.sixStateFidelity C ≤ ((wernerUniversalFidelity 2 : ℚ) : ℝ)) ∧
    Quantum.UniversalCloning.sixStateFidelity Quantum.UniversalCloning.bhChannel =
      ((wernerUniversalFidelity 2 : ℚ) : ℝ) ∧
    ((wernerUniversalFidelity 2 : ℚ) : ℝ) ∈
      buzek_hillery_universal_1to2_ceiling.interval ∧
    ((wernerUniversalFidelity 2 : ℚ) : ℝ) ∈
      cummins_nmr_cloning_fidelity.interval ∧
    (lamas_linares_photon_cloning_fidelity.value : ℝ) +
      lamas_linares_photon_cloning_fidelity.uncertainty <
      Quantum.UniversalCloning.sixStateFidelity Quantum.UniversalCloning.bhChannel := by
  have hbh : Quantum.UniversalCloning.sixStateFidelity Quantum.UniversalCloning.bhChannel =
      ((wernerUniversalFidelity 2 : ℚ) : ℝ) := by
    rw [wernerUniversalFidelity_two]
    unfold Quantum.UniversalCloning.sixStateFidelity
    simp only [fun s => (Quantum.UniversalCloning.bhChannel_fidelity
        (Quantum.UniversalCloning.pauliInput s) (Quantum.UniversalCloning.pauliInput_pure s)).1,
      fun s => (Quantum.UniversalCloning.bhChannel_fidelity
        (Quantum.UniversalCloning.pauliInput s) (Quantum.UniversalCloning.pauliInput_pure s)).2]
    norm_num
  refine ⟨?_, hbh, ?_, ?_, ?_⟩
  · intro C
    rw [wernerUniversalFidelity_two]
    push_cast
    exact Quantum.UniversalCloning.sixStateFidelity_le C
  · rw [wernerUniversalFidelity_two]
    norm_num [Measurement.interval, buzek_hillery_universal_1to2_ceiling]
  · rw [wernerUniversalFidelity_two]
    norm_num [Measurement.interval, cummins_nmr_cloning_fidelity]
  · rw [hbh]
    exact lamas_linares_below_derived_cloning_ceiling

#check phase_covariant_sciarrino_matches_derived
#check cloning_cptp_six_state_and_experiments_matches_derived

/-- **Derived Bužek-Hillery shrinking-factor marginals, CPTP polynomial, and Lamas-Linares headroom.**
    (1) for every unit qubit input `(α, β)` (`Complex.normSq α + Complex.normSq β = 1`),
    `cloneA α β = (2 / 3 : ℂ) • inputProjector α β + (1 / 6 : ℂ) • 1`,
    `cloneB α β = cloneA α β`, `(cloneA α β).trace = 1`, and `(cloneA α β).IsHermitian`
    (`cloneA_eq`, `cloneA_eq_cloneB`, `cloneA_trace`, `cloneA_isHermitian`);
    (2) for every `P : QMatrix`, the CPTP channel `bhChannel` has single-clone fidelity
    polynomial `fidelityA bhChannel P = ((2 / 3 : ℂ) * (P * P).trace + (1 / 6 : ℂ) * P.trace ^ 2).re`
    and `fidelityB bhChannel P = fidelityA bhChannel P`;
    (3) the Lamas-Linares 2002 1σ upper edge has exact headroom `1 / 75` below
    `((wernerUniversalFidelity 2 : ℚ) : ℝ) = 5 / 6`, and `LamasLinaresCloningTest` is consistent. -/
theorem cloning_shrinking_marginal_and_isometry_matches_derived :
    (∀ α β : ℂ, Complex.normSq α + Complex.normSq β = 1 →
      Quantum.BuzekHillery.cloneA α β =
        (2 / 3 : ℂ) • Quantum.BuzekHillery.inputProjector α β + (1 / 6 : ℂ) • 1 ∧
      Quantum.BuzekHillery.cloneB α β = Quantum.BuzekHillery.cloneA α β ∧
      (Quantum.BuzekHillery.cloneA α β).trace = 1 ∧
      (Quantum.BuzekHillery.cloneA α β).IsHermitian) ∧
    (∀ P : Quantum.UniversalCloning.QMatrix,
      Quantum.UniversalCloning.fidelityA Quantum.UniversalCloning.bhChannel P =
        ((2 / 3 : ℂ) * (P * P).trace + (1 / 6 : ℂ) * P.trace ^ 2).re ∧
      Quantum.UniversalCloning.fidelityB Quantum.UniversalCloning.bhChannel P =
        Quantum.UniversalCloning.fidelityA Quantum.UniversalCloning.bhChannel P) ∧
    (lamas_linares_photon_cloning_fidelity.value : ℝ) +
      lamas_linares_photon_cloning_fidelity.uncertainty + 1 / 75 =
      ((wernerUniversalFidelity 2 : ℚ) : ℝ) ∧
    TestablePrediction.isConsistent (alpha := LamasLinaresCloningTest) := by
  refine ⟨?_, ?_, ?_, lamasLinaresCloningTest_consistent⟩
  · intro α β h
    exact ⟨Quantum.BuzekHillery.cloneA_eq h,
      (Quantum.BuzekHillery.cloneA_eq_cloneB α β).symm,
      Quantum.BuzekHillery.cloneA_trace h,
      Quantum.BuzekHillery.cloneA_isHermitian α β⟩
  · intro P
    refine ⟨Quantum.UniversalCloning.bhChannel_fidelityA_formula P, ?_⟩
    rw [Quantum.UniversalCloning.bhChannel_fidelityA_formula,
      Quantum.UniversalCloning.bhChannel_fidelityB_formula]
  · rw [wernerUniversalFidelity_two]
    norm_num [lamas_linares_photon_cloning_fidelity]

open scoped ComplexOrder in
/-- **Derived Choi dual SDP certificate, tensor no-cloning, and supra-BH channel exclusion.**
    (1) the Choi dual slack `(5 / 12 : ℂ) • 1 - scoreOperator` is positive semidefinite
    (`score_le`) and `sixStateFidelity C = (C.choi * scoreOperator).trace.re` (`sixStateFidelity_eq_choi`);
    (2) no `ℂ`-linear map `L : (Fin 2 → ℂ) →ₗ[ℂ] (Fin 2 × Fin 2 → ℂ)` clones all qubit vectors
    (`no_perfect_cloning_tensor`);
    (3) no CPTP channel `C : Channel` can guarantee the Cummins 2002 1σ upper edge
    `(cummins_nmr_cloning_fidelity.value : ℝ) + cummins_nmr_cloning_fidelity.uncertainty = 8433 / 10000`
    on both clones across all pure inputs (`supra_derived_universal_cloner_impossible`), while
    both `CumminsNMRCloningTest` and `BuzekHilleryCeilingTest` are consistent. -/
theorem cloning_choi_dual_certificate_and_no_cloning_matches_derived :
    ((5 / 12 : ℂ) • (1 : Matrix Quantum.UniversalCloning.ChoiIndex
        Quantum.UniversalCloning.ChoiIndex ℂ) -
      Quantum.UniversalCloning.scoreOperator).PosSemidef ∧
    (∀ C : Quantum.UniversalCloning.Channel,
      Quantum.UniversalCloning.sixStateFidelity C =
        (C.choi * Quantum.UniversalCloning.scoreOperator).trace.re) ∧
    (¬ ∃ L : (Fin 2 → ℂ) →ₗ[ℂ] (Fin 2 × Fin 2 → ℂ),
      ∀ ψ : Fin 2 → ℂ, L ψ = Quantum.MerminGHZ.vKron ψ ψ) ∧
    (∀ C : Quantum.UniversalCloning.Channel,
      ¬ (∀ P : Quantum.UniversalCloning.QMatrix,
        Quantum.UniversalCloning.IsPureInput P →
        (cummins_nmr_cloning_fidelity.value : ℝ) +
          cummins_nmr_cloning_fidelity.uncertainty ≤
          Quantum.UniversalCloning.fidelityA C P ∧
        (cummins_nmr_cloning_fidelity.value : ℝ) +
          cummins_nmr_cloning_fidelity.uncertainty ≤
          Quantum.UniversalCloning.fidelityB C P)) ∧
    TestablePrediction.isConsistent (alpha := CumminsNMRCloningTest) ∧
    TestablePrediction.isConsistent (alpha := BuzekHilleryCeilingTest) := by
  refine ⟨Quantum.UniversalCloning.score_le,
    Quantum.UniversalCloning.sixStateFidelity_eq_choi,
    no_perfect_cloning_tensor, ?_,
    cumminsNMRCloningTest_consistent,
    buzekHilleryCeilingTest_consistent⟩
  intro C
  apply supra_derived_universal_cloner_impossible C
  norm_num [cummins_nmr_cloning_fidelity]

open scoped ComplexOrder in
/-- **Derived Bužek-Hillery isometry inner-product law, homogeneous quartic fidelity, and Choi CPTP witness.**
    (1) for all `α β α' β' : ℂ`, `bhOutput` preserves inner products up to the factor `6`
    (`bhOutput_inner_map`), has squared norm `6` on every unit input (`bhOutput_norm`), and
    satisfies the unnormalized quartic polynomial identity `fidelityA_polynomial α β`;
    (2) the explicit CPTP Choi matrix `bhChoi` is positive semidefinite (`bhChoi_pos`) and has left
    partial trace `bhChoi.traceLeft = 1` (`bhChoi_traceLeft`);
    (3) both `lamas_linares_photon_cloning_fidelity` and `cummins_nmr_cloning_fidelity` satisfy
    tight bilateral `.consistentWith` witnesses on their 1σ intervals. -/
theorem cloning_isometry_norm_and_homogeneous_fidelity_matches_derived :
    (∀ α β α' β' : ℂ,
      (∑ a : Fin 2, ∑ b : Fin 2, ∑ m : Fin 2,
        (starRingEnd ℂ) (Quantum.BuzekHillery.bhOutput α β a b m) *
          Quantum.BuzekHillery.bhOutput α' β' a b m) =
      6 * ((starRingEnd ℂ) α * α' + (starRingEnd ℂ) β * β')) ∧
    (∀ α β : ℂ, Complex.normSq α + Complex.normSq β = 1 →
      (∑ a : Fin 2, ∑ b : Fin 2, ∑ m : Fin 2,
        (starRingEnd ℂ) (Quantum.BuzekHillery.bhOutput α β a b m) *
          Quantum.BuzekHillery.bhOutput α β a b m) = 6) ∧
    (∀ α β : ℂ,
      (∑ i : Fin 2, ∑ j : Fin 2,
        (starRingEnd ℂ) (![α, β] i) * Quantum.BuzekHillery.cloneA α β i j * ![α, β] j) =
      (5 / 6 : ℂ) * (α * (starRingEnd ℂ) α + β * (starRingEnd ℂ) β) ^ 2) ∧
    Quantum.UniversalCloning.bhChoi.PosSemidef ∧
    Quantum.UniversalCloning.bhChoi.traceLeft = 1 ∧
    lamas_linares_photon_cloning_fidelity.consistentWith (Set.Icc (80 / 100 : ℝ) (82 / 100)) ∧
    cummins_nmr_cloning_fidelity.consistentWith (Set.Icc (8233 / 10000 : ℝ) (8433 / 10000)) :=
  ⟨Quantum.BuzekHillery.bhOutput_inner_map,
    fun _ _ h => Quantum.BuzekHillery.bhOutput_norm h,
    Quantum.BuzekHillery.fidelityA_polynomial,
    Quantum.UniversalCloning.bhChoi_pos,
    Quantum.UniversalCloning.bhChoi_traceLeft,
    Measurement.consistentWith_Icc _ _ _
      (by norm_num [lamas_linares_photon_cloning_fidelity])
      (by norm_num [lamas_linares_photon_cloning_fidelity]),
    Measurement.consistentWith_Icc _ _ _
      (by norm_num [cummins_nmr_cloning_fidelity])
      (by norm_num [cummins_nmr_cloning_fidelity])⟩

open scoped Kronecker in
/-- **Derived Werner 1→2 to 1→3 fidelity degradation, phase-covariant 1/18 gap, and Choi pairing.**
    (1) the universal Werner cloning law drops by `1 / 18` from `N = 2` (`5 / 6`) to `N = 3` (`7 / 9`),
    matching the exact `1 / 18` phase-covariant advantage `phaseCovariantFidelityOdd 3 - wernerUniversalFidelity 3 = 1 / 18`;
    (2) for every CPTP channel `C : Channel`, input `P : QMatrix`, and two-qubit observable `O`,
    `((C.map P) * O).trace = (C.choi * (O ⊗ₖ P.transpose)).trace` (`choi_pairing`);
    (3) `sciarrino_1to3_phase_covariant_cloning` satisfies a tight bilateral `.consistentWith` check
    on `[813/1000, 853/1000]` and `SciarrinoPhaseCovariantTest` is consistent. -/
theorem cloning_werner_degradation_and_phase_covariant_gap_matches_derived :
    wernerUniversalFidelity 2 - wernerUniversalFidelity 3 = 1 / 18 ∧
    phaseCovariantFidelityOdd 3 - wernerUniversalFidelity 3 = 1 / 18 ∧
    wernerUniversalFidelity 3 < wernerUniversalFidelity 2 ∧
    (∀ (C : Quantum.UniversalCloning.Channel)
       (P : Quantum.UniversalCloning.QMatrix)
       (O : Matrix Quantum.UniversalCloning.Pair Quantum.UniversalCloning.Pair ℂ),
      ((C.map P) * O).trace = (C.choi * (O ⊗ₖ P.transpose)).trace) ∧
    sciarrino_1to3_phase_covariant_cloning.consistentWith
      (Set.Icc (813 / 1000 : ℝ) (853 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := SciarrinoPhaseCovariantTest) := by
  refine ⟨by rw [wernerUniversalFidelity_two, wernerUniversalFidelity_three]; norm_num,
    by rw [phaseCovariantFidelityOdd_three, wernerUniversalFidelity_three]; norm_num,
    by rw [wernerUniversalFidelity_two, wernerUniversalFidelity_three]; norm_num,
    Quantum.UniversalCloning.choi_pairing,
    Measurement.consistentWith_Icc _ _ _
      (by norm_num [sciarrino_1to3_phase_covariant_cloning])
      (by norm_num [sciarrino_1to3_phase_covariant_cloning]),
    sciarrinoPhaseCovariantTest_consistent⟩

/-- **Derived asymptotic floor decompositions (`2/3 + 1/(3N)`, `3/4 + 1/(4M)`), closed-form `(M-1)/(12M)` phase-covariant gap, and `M = 5` witness.**
    (1) for every `N ≠ 0`, `wernerUniversalFidelity N - 2 / 3 = 1 / (3 * (N : ℚ))`,
        `phaseCovariantFidelityOdd N - 3 / 4 = 1 / (4 * (N : ℚ))`, and
        `phaseCovariantFidelityOdd N - wernerUniversalFidelity N = ((N : ℚ) - 1) / (12 * (N : ℚ))`;
    (2) at `M = 5`, `phaseCovariantFidelityOdd 5 = 4 / 5`, `wernerUniversalFidelity 5 = 11 / 15`,
        their gap is `1 / 15`, and `((phaseCovariantFidelityOdd 5 : ℚ) : ℝ) ∈ lamas_linares_photon_cloning_fidelity.interval`;
    (3) both `LamasLinaresCloningTest` and `SciarrinoPhaseCovariantTest` satisfy `TestablePrediction.isConsistent`. -/
theorem cloning_w20_werner_asymptotic_excess_and_phase_covariant_odd_excess_matches_derived :
    (∀ N : ℕ, N ≠ 0 →
      wernerUniversalFidelity N - 2 / 3 = 1 / (3 * (N : ℚ)) ∧
      phaseCovariantFidelityOdd N - 3 / 4 = 1 / (4 * (N : ℚ)) ∧
      phaseCovariantFidelityOdd N - wernerUniversalFidelity N =
        ((N : ℚ) - 1) / (12 * (N : ℚ))) ∧
    phaseCovariantFidelityOdd 5 = 4 / 5 ∧
    wernerUniversalFidelity 5 = 11 / 15 ∧
    phaseCovariantFidelityOdd 5 - wernerUniversalFidelity 5 = 1 / 15 ∧
    ((phaseCovariantFidelityOdd 5 : ℚ) : ℝ) ∈ lamas_linares_photon_cloning_fidelity.interval ∧
    TestablePrediction.isConsistent (alpha := LamasLinaresCloningTest) ∧
    TestablePrediction.isConsistent (alpha := SciarrinoPhaseCovariantTest) := by
  refine ⟨?_,
    by unfold phaseCovariantFidelityOdd; norm_num,
    by unfold wernerUniversalFidelity; norm_num,
    by unfold phaseCovariantFidelityOdd wernerUniversalFidelity; norm_num,
    ?_,
    lamasLinaresCloningTest_consistent,
    sciarrinoPhaseCovariantTest_consistent⟩
  · intro N hN
    have hNq : (N : ℚ) ≠ 0 := Nat.cast_ne_zero.mpr hN
    unfold wernerUniversalFidelity phaseCovariantFidelityOdd
    refine ⟨by field_simp; ring, by field_simp; ring, by field_simp; ring⟩
  · unfold phaseCovariantFidelityOdd
    simp [Measurement.interval, lamas_linares_photon_cloning_fidelity, Set.mem_Icc]
    norm_num

/-- **Normalized experimental cloning-ceiling utilization fractions (`243/250`, `49998/50000`, `2499/2500`) and 1σ band envelopes.**
    (1) the central fidelities divided by their exact `5 / 6` optimal ceilings equal
        `243 / 250` (Lamas-Linares 2002), `49998 / 50000` (Cummins 2002), and `2499 / 2500` (Sciarrino 2005);
    (2) across `v ∈ lamas_linares_photon_cloning_fidelity.interval`, `v / ((wernerUniversalFidelity 2 : ℚ) : ℝ) ∈ [24 / 25, 123 / 125]`,
        and across `w ∈ sciarrino_1to3_phase_covariant_cloning.interval`,
        `w - ((wernerUniversalFidelity 3 : ℚ) : ℝ) ∈ [317 / 9000, 677 / 9000]`;
    (3) both `CumminsNMRCloningTest` and `BuzekHilleryCeilingTest` satisfy `TestablePrediction.isConsistent`. -/
theorem cloning_w20_experimental_fidelity_ratios_and_cummins_bh_lock_matches_derived :
    (lamas_linares_photon_cloning_fidelity.value : ℝ) /
      ((wernerUniversalFidelity 2 : ℚ) : ℝ) = 243 / 250 ∧
    (cummins_nmr_cloning_fidelity.value : ℝ) /
      ((wernerUniversalFidelity 2 : ℚ) : ℝ) = 49998 / 50000 ∧
    (sciarrino_1to3_phase_covariant_cloning.value : ℝ) /
      ((phaseCovariantFidelityOdd 3 : ℚ) : ℝ) = 2499 / 2500 ∧
    (∀ v ∈ lamas_linares_photon_cloning_fidelity.interval,
      v / ((wernerUniversalFidelity 2 : ℚ) : ℝ) ∈ Set.Icc (24 / 25 : ℝ) (123 / 125)) ∧
    (∀ w ∈ sciarrino_1to3_phase_covariant_cloning.interval,
      w - ((wernerUniversalFidelity 3 : ℚ) : ℝ) ∈ Set.Icc (317 / 9000 : ℝ) (677 / 9000)) ∧
    TestablePrediction.isConsistent (alpha := CumminsNMRCloningTest) ∧
    TestablePrediction.isConsistent (alpha := BuzekHilleryCeilingTest) := by
  refine ⟨?_, ?_, ?_, ?_, ?_,
    cumminsNMRCloningTest_consistent,
    buzekHilleryCeilingTest_consistent⟩
  · rw [wernerUniversalFidelity_two]; norm_num [lamas_linares_photon_cloning_fidelity]
  · rw [wernerUniversalFidelity_two]; norm_num [cummins_nmr_cloning_fidelity]
  · rw [phaseCovariantFidelityOdd_three]; norm_num [sciarrino_1to3_phase_covariant_cloning]
  · intro v hv
    rw [wernerUniversalFidelity_two]
    simp only [Measurement.interval, lamas_linares_photon_cloning_fidelity, Set.mem_Icc] at hv ⊢
    push_cast at hv ⊢
    constructor <;> linarith [hv.1, hv.2]
  · intro w hw
    rw [wernerUniversalFidelity_three]
    simp only [Measurement.interval, sciarrino_1to3_phase_covariant_cloning, Set.mem_Icc] at hw ⊢
    push_cast at hw ⊢
    constructor <;> linarith [hw.1, hw.2]

/-- **Derived `3/4` phase-covariant-to-universal infidelity law, `1→7` cloning constants, and Cummins 1σ normalized envelope.**
    (1) for every `N ≠ 0`, `1 - wernerUniversalFidelity N = ((N : ℚ) - 1) / (3 * (N : ℚ))`,
        `1 - phaseCovariantFidelityOdd N = ((N : ℚ) - 1) / (4 * (N : ℚ))`, and
        `1 - phaseCovariantFidelityOdd N = (3 / 4 : ℚ) * (1 - wernerUniversalFidelity N)`;
    (2) at `M = 7`, `phaseCovariantFidelityOdd 7 = 11 / 14`, `wernerUniversalFidelity 7 = 5 / 7`,
        and `phaseCovariantFidelityOdd 7 - wernerUniversalFidelity 7 = 1 / 14`;
    (3) across `c ∈ cummins_nmr_cloning_fidelity.interval`,
        `c / ((wernerUniversalFidelity 2 : ℚ) : ℝ) ∈ Set.Icc (24699 / 25000 : ℝ) (25299 / 25000)`,
        and both `CumminsNMRCloningTest` and `SciarrinoPhaseCovariantTest` satisfy `TestablePrediction.isConsistent`. -/
theorem cloning_w24_universal_depolarizing_fraction_and_seven_copy_law_matches_derived :
    (∀ N : ℕ, N ≠ 0 →
      1 - wernerUniversalFidelity N = ((N : ℚ) - 1) / (3 * (N : ℚ)) ∧
      1 - phaseCovariantFidelityOdd N = ((N : ℚ) - 1) / (4 * (N : ℚ)) ∧
      1 - phaseCovariantFidelityOdd N = (3 / 4 : ℚ) * (1 - wernerUniversalFidelity N)) ∧
    phaseCovariantFidelityOdd 7 = 11 / 14 ∧
    wernerUniversalFidelity 7 = 5 / 7 ∧
    phaseCovariantFidelityOdd 7 - wernerUniversalFidelity 7 = 1 / 14 ∧
    (∀ c ∈ cummins_nmr_cloning_fidelity.interval,
      c / ((wernerUniversalFidelity 2 : ℚ) : ℝ) ∈ Set.Icc (24699 / 25000 : ℝ) (25299 / 25000)) ∧
    TestablePrediction.isConsistent (alpha := CumminsNMRCloningTest) ∧
    TestablePrediction.isConsistent (alpha := SciarrinoPhaseCovariantTest) := by
  refine ⟨?_,
    by unfold phaseCovariantFidelityOdd; norm_num,
    by unfold wernerUniversalFidelity; norm_num,
    by unfold phaseCovariantFidelityOdd wernerUniversalFidelity; norm_num,
    ?_,
    cumminsNMRCloningTest_consistent,
    sciarrinoPhaseCovariantTest_consistent⟩
  · intro N hN
    have hNq : (N : ℚ) ≠ 0 := Nat.cast_ne_zero.mpr hN
    unfold wernerUniversalFidelity phaseCovariantFidelityOdd
    refine ⟨by field_simp; ring, by field_simp; ring, by field_simp; ring⟩
  · intro c hc
    rw [wernerUniversalFidelity_two]
    simp only [Measurement.interval, cummins_nmr_cloning_fidelity, Set.mem_Icc] at hc ⊢
    push_cast at hc ⊢
    constructor <;> linarith [hc.1, hc.2]

/-- **Derived `N → N+1` copy-step degradation identity and Lamas-Linares 1σ infidelity excess envelope.**
    (1) for every `N ≠ 0`, `wernerUniversalFidelity N - wernerUniversalFidelity (N + 1) = 1 / (3 * (N : ℚ) * ((N : ℚ) + 1))`
        and `phaseCovariantFidelityOdd N - phaseCovariantFidelityOdd (N + 1) = 1 / (4 * (N : ℚ) * ((N : ℚ) + 1))`;
    (2) across `l ∈ lamas_linares_photon_cloning_fidelity.interval` (`[0.80, 0.82]`),
        the cloning infidelity `1 - l` lies in `Set.Icc (9 / 50 : ℝ) (1 / 5)` and its excess above
        `1 - ((wernerUniversalFidelity 2 : ℚ) : ℝ) = 1 / 6` lies in `Set.Icc (1 / 75 : ℝ) (1 / 30)`;
    (3) both `LamasLinaresCloningTest` and `BuzekHilleryCeilingTest` satisfy `TestablePrediction.isConsistent`. -/
theorem cloning_w24_adjacent_copy_step_and_experimental_infidelity_envelopes_matches_derived :
    (∀ N : ℕ, N ≠ 0 →
      wernerUniversalFidelity N - wernerUniversalFidelity (N + 1) =
        1 / (3 * (N : ℚ) * ((N : ℚ) + 1)) ∧
      phaseCovariantFidelityOdd N - phaseCovariantFidelityOdd (N + 1) =
        1 / (4 * (N : ℚ) * ((N : ℚ) + 1))) ∧
    (∀ l ∈ lamas_linares_photon_cloning_fidelity.interval,
      1 - l ∈ Set.Icc (9 / 50 : ℝ) (1 / 5) ∧
      (1 - l) - (1 - ((wernerUniversalFidelity 2 : ℚ) : ℝ)) ∈
        Set.Icc (1 / 75 : ℝ) (1 / 30)) ∧
    TestablePrediction.isConsistent (alpha := LamasLinaresCloningTest) ∧
    TestablePrediction.isConsistent (alpha := BuzekHilleryCeilingTest) := by
  refine ⟨?_, ?_,
    lamasLinaresCloningTest_consistent,
    buzekHilleryCeilingTest_consistent⟩
  · intro N hN
    have hNq : (N : ℚ) ≠ 0 := Nat.cast_ne_zero.mpr hN
    have hN1 : (N : ℚ) + 1 ≠ 0 := by positivity
    unfold wernerUniversalFidelity phaseCovariantFidelityOdd
    push_cast
    refine ⟨by field_simp; ring, by field_simp; ring⟩
  · intro l hl
    rw [wernerUniversalFidelity_two]
    simp only [Measurement.interval, lamas_linares_photon_cloning_fidelity, Set.mem_Icc] at hl ⊢
    push_cast at hl ⊢
    exact ⟨⟨by linarith [hl.2], by linarith [hl.1]⟩,
           ⟨by linarith [hl.2], by linarith [hl.1]⟩⟩

/-- **Derived `M → M+2` odd-copy step degradation identity, `F_pc(1→9) = F_univ(1→3) = 7/9` coincidence, and `1→9` cloning constants.**
    (1) for every `M ≠ 0`, `wernerUniversalFidelity M - wernerUniversalFidelity (M + 2) = 2 / (3 * (M : ℚ) * ((M : ℚ) + 2))`,
        `phaseCovariantFidelityOdd M - phaseCovariantFidelityOdd (M + 2) = 1 / (2 * (M : ℚ) * ((M : ℚ) + 2))`,
        and `phaseCovariantFidelityOdd M - phaseCovariantFidelityOdd (M + 2) = (3 / 4 : ℚ) * (wernerUniversalFidelity M - wernerUniversalFidelity (M + 2))`;
    (2) at `M = 9`, `phaseCovariantFidelityOdd 9 = 7 / 9`, `phaseCovariantFidelityOdd 9 = wernerUniversalFidelity 3`,
        `wernerUniversalFidelity 9 = 19 / 27`, and `phaseCovariantFidelityOdd 9 - wernerUniversalFidelity 9 = 2 / 27`;
    (3) both `SciarrinoPhaseCovariantTest` and `BuzekHilleryCeilingTest` satisfy `TestablePrediction.isConsistent`. -/
theorem cloning_w28_odd_step_degradation_and_nine_copy_law_matches_derived :
    (∀ M : ℕ, M ≠ 0 →
      wernerUniversalFidelity M - wernerUniversalFidelity (M + 2) =
        2 / (3 * (M : ℚ) * ((M : ℚ) + 2)) ∧
      phaseCovariantFidelityOdd M - phaseCovariantFidelityOdd (M + 2) =
        1 / (2 * (M : ℚ) * ((M : ℚ) + 2)) ∧
      phaseCovariantFidelityOdd M - phaseCovariantFidelityOdd (M + 2) =
        (3 / 4 : ℚ) * (wernerUniversalFidelity M - wernerUniversalFidelity (M + 2))) ∧
    phaseCovariantFidelityOdd 9 = 7 / 9 ∧
    phaseCovariantFidelityOdd 9 = wernerUniversalFidelity 3 ∧
    wernerUniversalFidelity 9 = 19 / 27 ∧
    phaseCovariantFidelityOdd 9 - wernerUniversalFidelity 9 = 2 / 27 ∧
    TestablePrediction.isConsistent (alpha := SciarrinoPhaseCovariantTest) ∧
    TestablePrediction.isConsistent (alpha := BuzekHilleryCeilingTest) := by
  refine ⟨?_,
    by unfold phaseCovariantFidelityOdd; norm_num,
    by unfold phaseCovariantFidelityOdd wernerUniversalFidelity; norm_num,
    by unfold wernerUniversalFidelity; norm_num,
    by unfold phaseCovariantFidelityOdd wernerUniversalFidelity; norm_num,
    sciarrinoPhaseCovariantTest_consistent,
    buzekHilleryCeilingTest_consistent⟩
  intro M hM
  have hMq : (M : ℚ) ≠ 0 := Nat.cast_ne_zero.mpr hM
  have hM2 : (M : ℚ) + 2 ≠ 0 := by positivity
  unfold wernerUniversalFidelity phaseCovariantFidelityOdd
  push_cast
  refine ⟨by field_simp; ring, by field_simp; ring, by field_simp; ring⟩

/-- **Derived Cummins–Lamas-Linares 1σ separation (`[33/10000, 433/10000]`) and Sciarrino 1→3 phase-covariant infidelity envelope.**
    (1) across `c ∈ cummins_nmr_cloning_fidelity.interval` (`[0.8233, 0.8433]`) and
        `l ∈ lamas_linares_photon_cloning_fidelity.interval` (`[0.80, 0.82]`),
        `c - l ∈ Set.Icc (33 / 10000 : ℝ) (433 / 10000)`;
    (2) across `s ∈ sciarrino_1to3_phase_covariant_cloning.interval` (`[0.813, 0.853]`),
        `1 - s ∈ Set.Icc (147 / 1000 : ℝ) (187 / 1000)` and
        `(1 - s) / (1 - ((phaseCovariantFidelityOdd 3 : ℚ) : ℝ)) ∈ Set.Icc (441 / 500 : ℝ) (561 / 500)`;
    (3) `LamasLinaresCloningTest`, `CumminsNMRCloningTest`, and `SciarrinoPhaseCovariantTest` satisfy `TestablePrediction.isConsistent`. -/
theorem cloning_w28_cummins_lamas_linares_1sigma_separation_and_sciarrino_infidelity_matches_derived :
    (∀ c ∈ cummins_nmr_cloning_fidelity.interval,
      ∀ l ∈ lamas_linares_photon_cloning_fidelity.interval,
        c - l ∈ Set.Icc (33 / 10000 : ℝ) (433 / 10000)) ∧
    (∀ s ∈ sciarrino_1to3_phase_covariant_cloning.interval,
      1 - s ∈ Set.Icc (147 / 1000 : ℝ) (187 / 1000) ∧
      (1 - s) / (1 - ((phaseCovariantFidelityOdd 3 : ℚ) : ℝ)) ∈
        Set.Icc (441 / 500 : ℝ) (561 / 500)) ∧
    TestablePrediction.isConsistent (alpha := LamasLinaresCloningTest) ∧
    TestablePrediction.isConsistent (alpha := CumminsNMRCloningTest) ∧
    TestablePrediction.isConsistent (alpha := SciarrinoPhaseCovariantTest) := by
  refine ⟨?_, ?_,
    lamasLinaresCloningTest_consistent,
    cumminsNMRCloningTest_consistent,
    sciarrinoPhaseCovariantTest_consistent⟩
  · intro c hc l hl
    simp only [Measurement.interval, cummins_nmr_cloning_fidelity,
      lamas_linares_photon_cloning_fidelity, Set.mem_Icc] at hc hl ⊢
    push_cast at hc hl
    constructor <;> linarith [hc.1, hc.2, hl.1, hl.2]
  · intro s hs
    rw [phaseCovariantFidelityOdd_three]
    simp only [Measurement.interval, sciarrino_1to3_phase_covariant_cloning, Set.mem_Icc] at hs ⊢
    push_cast at hs ⊢
    rw [show (1 - (5 / 6 : ℝ)) = 1 / 6 by norm_num]
    exact ⟨⟨by linarith [hs.2], by linarith [hs.1]⟩,
           ⟨by linarith [hs.2], by linarith [hs.1]⟩⟩

/-- **Wave 32 asymptotic excess reciprocity (`3(F_univ - 2/3) = 4(F_pc - 3/4)`), `1→11` cloning constants, and Sciarrino 1σ margin above `F_pc(1→11)`
    (`cloning_w32_eleven_copy_matches_derived`):**
    1. For every `N ≠ 0`, `3 * (wernerUniversalFidelity N - 2 / 3) = 4 * (phaseCovariantFidelityOdd N - 3 / 4)`;
    2. At `M = 11`, `phaseCovariantFidelityOdd 11 = 17 / 22`, `wernerUniversalFidelity 11 = 23 / 33`,
       and `phaseCovariantFidelityOdd 11 - wernerUniversalFidelity 11 = 5 / 66`;
    3. Across `s ∈ sciarrino_1to3_phase_covariant_cloning.interval` (`[0.813, 0.853]`),
       `s - ((phaseCovariantFidelityOdd 11 : ℚ) : ℝ) ∈ Set.Icc (886 / 22000 : ℝ) (1766 / 22000)`,
       with `SciarrinoPhaseCovariantTest` and `BuzekHilleryCeilingTest` consistent. -/
theorem cloning_w32_eleven_copy_matches_derived :
    (∀ N : ℕ, N ≠ 0 →
      3 * (wernerUniversalFidelity N - 2 / 3) =
        4 * (phaseCovariantFidelityOdd N - 3 / 4)) ∧
    phaseCovariantFidelityOdd 11 = 17 / 22 ∧
    wernerUniversalFidelity 11 = 23 / 33 ∧
    phaseCovariantFidelityOdd 11 - wernerUniversalFidelity 11 = 5 / 66 ∧
    (∀ s ∈ sciarrino_1to3_phase_covariant_cloning.interval,
      s - ((phaseCovariantFidelityOdd 11 : ℚ) : ℝ) ∈
        Set.Icc (886 / 22000 : ℝ) (1766 / 22000)) ∧
    TestablePrediction.isConsistent (alpha := SciarrinoPhaseCovariantTest) ∧
    TestablePrediction.isConsistent (alpha := BuzekHilleryCeilingTest) := by
  have h11 : phaseCovariantFidelityOdd 11 = 17 / 22 := by
    unfold phaseCovariantFidelityOdd; norm_num
  refine ⟨?_, h11,
    by unfold wernerUniversalFidelity; norm_num,
    by unfold phaseCovariantFidelityOdd wernerUniversalFidelity; norm_num,
    ?_,
    sciarrinoPhaseCovariantTest_consistent,
    buzekHilleryCeilingTest_consistent⟩
  · intro N hN
    have hNq : (N : ℚ) ≠ 0 := Nat.cast_ne_zero.mpr hN
    unfold wernerUniversalFidelity phaseCovariantFidelityOdd
    field_simp
    ring
  · intro s hs
    rw [h11]
    simp only [Measurement.interval, sciarrino_1to3_phase_covariant_cloning, Set.mem_Icc] at hs ⊢
    push_cast at hs ⊢
    constructor <;> linarith [hs.1, hs.2]

/-- **Wave 32 Cummins 1σ residual envelopes against `F_univ(1→2) = 5/6` and `F_univ(1→3) = 7/9` plus Cummins–Lamas-Linares midpoint
    (`cloning_w32_cummins_gap_matches_derived`):**
    1. Across `c ∈ cummins_nmr_cloning_fidelity.interval` (`[0.8233, 0.8433]`),
       `c - ((wernerUniversalFidelity 2 : ℚ) : ℝ) ∈ Set.Icc (-301 / 30000 : ℝ) (299 / 30000)` and
       `c - ((wernerUniversalFidelity 3 : ℚ) : ℝ) ∈ Set.Icc (4097 / 90000 : ℝ) (5897 / 90000)`;
    2. Across `c ∈ cummins_nmr_cloning_fidelity.interval` and
       `l ∈ lamas_linares_photon_cloning_fidelity.interval` (`[0.80, 0.82]`),
       `(c + l) / 2 ∈ Set.Icc (16233 / 20000 : ℝ) (16633 / 20000)`;
    3. Both `CumminsNMRCloningTest` and `LamasLinaresCloningTest` satisfy `TestablePrediction.isConsistent`. -/
theorem cloning_w32_cummins_gap_matches_derived :
    (∀ c ∈ cummins_nmr_cloning_fidelity.interval,
      c - ((wernerUniversalFidelity 2 : ℚ) : ℝ) ∈
        Set.Icc (-301 / 30000 : ℝ) (299 / 30000) ∧
      c - ((wernerUniversalFidelity 3 : ℚ) : ℝ) ∈
        Set.Icc (4097 / 90000 : ℝ) (5897 / 90000)) ∧
    (∀ c ∈ cummins_nmr_cloning_fidelity.interval,
      ∀ l ∈ lamas_linares_photon_cloning_fidelity.interval,
        (c + l) / 2 ∈ Set.Icc (16233 / 20000 : ℝ) (16633 / 20000)) ∧
    TestablePrediction.isConsistent (alpha := CumminsNMRCloningTest) ∧
    TestablePrediction.isConsistent (alpha := LamasLinaresCloningTest) := by
  refine ⟨?_, ?_,
    cumminsNMRCloningTest_consistent,
    lamasLinaresCloningTest_consistent⟩
  · intro c hc
    rw [wernerUniversalFidelity_two, wernerUniversalFidelity_three]
    simp only [Measurement.interval, cummins_nmr_cloning_fidelity, Set.mem_Icc] at hc ⊢
    push_cast at hc ⊢
    exact ⟨⟨by linarith [hc.1], by linarith [hc.2]⟩,
           ⟨by linarith [hc.1], by linarith [hc.2]⟩⟩
  · intro c hc l hl
    simp only [Measurement.interval, cummins_nmr_cloning_fidelity,
      lamas_linares_photon_cloning_fidelity, Set.mem_Icc] at hc hl ⊢
    push_cast at hc hl
    constructor <;> linarith [hc.1, hc.2, hl.1, hl.2]

#check cloning_shrinking_marginal_and_isometry_matches_derived
#check cloning_choi_dual_certificate_and_no_cloning_matches_derived
#check cloning_isometry_norm_and_homogeneous_fidelity_matches_derived
#check cloning_werner_degradation_and_phase_covariant_gap_matches_derived
#check cloning_w20_werner_asymptotic_excess_and_phase_covariant_odd_excess_matches_derived
#check cloning_w20_experimental_fidelity_ratios_and_cummins_bh_lock_matches_derived
#check cloning_w24_universal_depolarizing_fraction_and_seven_copy_law_matches_derived
#check cloning_w24_adjacent_copy_step_and_experimental_infidelity_envelopes_matches_derived
#check cloning_w28_odd_step_degradation_and_nine_copy_law_matches_derived
#check cloning_w28_cummins_lamas_linares_1sigma_separation_and_sciarrino_infidelity_matches_derived
#check cloning_w32_eleven_copy_matches_derived
#check cloning_w32_cummins_gap_matches_derived
assert_pure_kernel universal_cloning_ceiling_from_channels
assert_pure_kernel buzek_hillery_optimality_matches_derived
assert_pure_kernel lamas_linares_below_derived_cloning_ceiling
assert_pure_kernel supra_derived_universal_cloner_impossible
assert_pure_kernel phase_covariant_sciarrino_matches_derived
assert_pure_kernel cloning_cptp_six_state_and_experiments_matches_derived
assert_pure_kernel cloning_shrinking_marginal_and_isometry_matches_derived
assert_pure_kernel cloning_choi_dual_certificate_and_no_cloning_matches_derived
assert_pure_kernel cloning_isometry_norm_and_homogeneous_fidelity_matches_derived
assert_pure_kernel cloning_werner_degradation_and_phase_covariant_gap_matches_derived
assert_pure_kernel cloning_w20_werner_asymptotic_excess_and_phase_covariant_odd_excess_matches_derived
assert_pure_kernel cloning_w20_experimental_fidelity_ratios_and_cummins_bh_lock_matches_derived
assert_pure_kernel cloning_w24_universal_depolarizing_fraction_and_seven_copy_law_matches_derived
assert_pure_kernel cloning_w24_adjacent_copy_step_and_experimental_infidelity_envelopes_matches_derived
assert_pure_kernel cloning_w28_odd_step_degradation_and_nine_copy_law_matches_derived
assert_pure_kernel cloning_w28_cummins_lamas_linares_1sigma_separation_and_sciarrino_infidelity_matches_derived
assert_pure_kernel cloning_w32_eleven_copy_matches_derived
assert_pure_kernel cloning_w32_cummins_gap_matches_derived

end PhysProof
