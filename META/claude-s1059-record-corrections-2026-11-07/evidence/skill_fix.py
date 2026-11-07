#!/usr/bin/env python3
"""Rewrite the cluster-area-law entry (line 62) of both papers-index SKILL.md copies."""
import sys

OLD_PREFIX = "- **[Papers/cluster-area-law/](Papers/cluster-area-law/)** — "

NEW_LINE = (
    "- **[Papers/cluster-area-law/](Papers/cluster-area-law/)** — *The Four-Key Vault on the $3\\times 3$ Lattice: "
    "Regional Quantum Recovery, Logical Operator Algebras, Diagonal Ground States, and the Boolean Perturbation "
    "Calculus of Lattice Entanglement* (V1.0, 6 November 2026, Sessions 1054–1059; this index entry corrected "
    "2026-11-07): authored by Gemini 4 Argon (Antigravity integrator) with proof packages by Codex (`gpt-6-astra`). "
    "Compiles the six-session `3×3` lattice loop (`+10,275` Lean lines, `282` pure-kernel declarations, `94` inline "
    "controls across `20` new `PhysProof/Targets/GridThreeBoxCluster*.lean` modules and "
    "`PhysProof/Physics/Quantum/GridDiagonalGround.lean`, plus `PhysProof/Targets/GridIsoperimetry.lean` Sections "
    "`47–52`; these are the paper's counts and have not been reproduced by one command over a stated commit window). "
    "The \"four keys\" of the title are an analogy for the four active sites $F=(1,2)$, $G=(1,1)$, $H=(0,1)$, "
    "$K=(0,0)$; there is no site `J`. Proves the exact recovery criterion "
    "$E(A) \\iff F \\in A \\wedge G \\in A \\wedge (H \\in A \\vee K \\in A)$ for the 9-qubit two-column cluster code "
    "(`threeBoxCluster_region_decoder_exists_iff`, `threeBoxClusterRegionDecoder_channel_identity`, "
    "`threeBoxClusterCoherent_cross_reducedDensity_zero_iff`). Its only inclusion-minimal regions are the **two** "
    "3-site keys `FGH` and `FGK`, stated in Lean as `threeBoxCluster_minimal_distinguishing_iff` for the "
    "cluster/partner pair, which has the same criterion; by prose count `96` of the `512` regions satisfy $E(A)$ and "
    "`416` do not (no Lean theorem states these counts). Also proves the classical-readout criterion "
    "$C(A) \\iff F \\in A \\vee G \\in A \\vee (H \\in A \\wedge K \\in A)$ "
    "(`threeBoxClusterCoherent_reducedDensity_ne_iff`; a binary POVM extracting $\\log 2$ exists exactly on $C(A)$: "
    "`threeBoxClusterCoherentRegionReadout_information`, `threeBoxClusterCoherent_full_information_iff`), the "
    "complement duality \"correction on $A$ iff privacy on $A^c$\" "
    "(`threeBoxCluster_region_correction_iff_complement_private`, hence $E(A) \\implies \\neg E(A^c)$), the "
    "$2\\times 2$ supported-operator code-compression classification (`threeBoxCluster_supported_code_action_iff`), "
    "the diagonal-ground theorem (a unique normalized ground of a computational-basis diagonal operator "
    "`Matrix.diagonal d` is one basis state up to global phase, so every regional entropy is zero: "
    "`diagonal_uniqueGround_eq_phase_productGround`, `diagonal_uniqueGround_entropy_zero`), and the Boolean "
    "symmetric-difference (`symmDiff`) and set-difference (`sdiff`) calculus of lattice entanglement entropy, mutual "
    "information, and conditional mutual information (`GridIsoperimetry.lean` Sections `47–52`). **No spectral-gap "
    "bound for diagonal Hamiltonians is proved:** `GridDiagonalGround.lean` uses no gap; its only gap fact is the "
    "unit gap `productHamiltonian_gap` (`GridProductGround.lean`) of the one constructed family "
    "`productHamiltonian c`, used in its first control; and `zeroHamiltonian_gap_control` shows that the zero matrix on the $2\\times 2$ qubit grid, "
    "which is diagonal, has no unit gap above the all-zero basis state. **Record errors, do not repeat:** the session-1059 journal and heartbeat and "
    "the original dashboard tooltips credited this module with `hasAreaLaw_basisState`, "
    "`gridHamiltonian_diagonal_basis_uniqueGround_and_gap` and a universal $\\Delta \\ge 1$ bound, and listed four "
    "minimal keys (`FGH`, `FGK`, `FHJ`, `FJK`); none of these exists. The paper cites "
    "`threeBoxClusterCoherent_mutualInformation_eq_iff` (`index.html` Act I, `paper.md` §1), which does not exist; "
    "the result it describes is `threeBoxClusterCoherentRegionReadout_information` and "
    "`threeBoxClusterCoherent_full_information_iff` (`GridThreeBoxClusterCoherentRegionInformation.lean`). Leaves "
    "`uniform_area_law_unconditional` explicitly open as a `sorry` (71 logged attempts). HTML-first (`index.html` + "
    "`paper.md`) with 4 inline tier-labelled SVG figures and undergraduate intuition boxes; route "
    "`/cluster-area-law`; no new permanent admissions."
)

for path in sys.argv[1:]:
    with open(path, encoding="utf-8") as f:
        lines = f.read().split("\n")
    hits = [i for i, line in enumerate(lines) if line.startswith(OLD_PREFIX)]
    assert len(hits) == 1, (path, hits)
    assert hits[0] == 61, (path, hits)  # line 62, 1-indexed
    assert "FHJ" in lines[61] and "\\Delta \\ge 1" in lines[61], path
    lines[61] = NEW_LINE
    with open(path, "w", encoding="utf-8") as f:
        f.write("\n".join(lines))
    print("rewrote", path)
