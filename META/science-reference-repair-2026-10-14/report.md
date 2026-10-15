# Full-Repository Reference Repair & Physics Primary-Source Validation Pass (`science-reference-repair-2026-10-14`)

- **Task ID:** `science-reference-repair-2026-10-14`
- **Branch:** `claude/science-reference-repair`
- **Worktree:** `/home/mischa/projects/PhysProof/.claude/worktrees/science-reference-repair`
- **Base Commit (`origin/main`):** `dfdcdf4141ae4d94573de65b72c0f802dff430f4`
- **Companion Tooling Task:** `science-plugin-tier1-audit-2026-10-13` (`claude/science-plugin-tier1-audit`, SHA `576b18b59ee212793f803070eb72a236bb2f26cf`)

---

## 1. Executive Summary

Following the Physics Primary-Source & Reference Audit (Audit E), we performed a complete, repository-wide audit and deterministic repair of all `/- REFERENCES ... -/` blocks across `PhysProof/` (305 files, 1,432 reference entries, 953 unique enriched tuples) together with primary-source upgrades to the three Physics Validation files identified in Audit E (`TopQuarkTest.lean`, `QuantumDarwinismTest.lean`, and `GlueballTest.lean`).

Across `PhysProof/`, **367 corrupted reference entries across 117 Lean files** were repaired, plus **3 Physics Validation modules** (`120` total Lean files in `PhysProof/`):

| Repair Category | Count | Description |
|---|---:|---|
| **`url_doi != doi` Mismatches Repaired** | **117** | Entries where an authoritative `url: https://doi.org/<DOI1>` (or Springer book link) was contradicted by a pre-s738 grafted `doi: <DOI2>` (plus Crossref-verified fixes for `Araki & Lieb 1970`, `Brunetti & Fredenhagen 2000`, `Fredkin 2003`, `Kotecky & Preiss 1986`, `Zurek 2025`, `Boehm 1964`, and `Lüders 1954`). Post-repair `--audit-mismatches` count: **0**. |
| **`url_doi == doi` False Grafts Replaced with True DOIs** | **134** | Entries where `url:` was generated from a false `doi:` (e.g., `Baez & Huerta 2010` pointing to Mexican agriculture `10.2307/j.cttq955w.10`, `Deutsch & Marletto 2015` pointing to `10.14738/aivp.101.11792`, `Georgi & Glashow 1974` pointing to a 2024 thesis, `Bleecker` pointing to *Grove Music Online*, `Warner` pointing to botany `10.5962/bhl.title.28477`, `Reed & Simon` pointing to *Weather* / book reviews / front-matter copyright pages, etc.), replaced with Crossref-verified authoritative DOIs. |
| **Unresolvable / Book-Review False DOIs Stripped** | **41** | Third-party book reviews (`Science`, `Physics Today`, `Math. Gazette`, `SIAM Review`, `Choice`), predatory-journal grafts (`10.4172/...`, `10.2139/ssrn...`), and empty `doi: ""` placeholders stripped where the cited edition has no Crossref DOI. |
| **Folklore / Mathlib / Internal Proof Notes Cleaned** | **38** | Entries such as `Standard Lie algebra computation`, `Direct from structure fields`, `Mathlib.Analysis.InnerProductSpace.Adjoint`, `Curry-Howard Correspondence`, and `GapDetector.lean lines 484-504 (scan loop body)` stripped of grafted external DOIs, `cited_by`, and `scholar.google.com/scholar?q=Standard...` URLs. |
| **Grafted `abstract:` Lines Stripped** | **54** | 54 of 56 `abstract:` lines in `PhysProof/` were pre-s738 false grafts from unrelated S2/arXiv text searches (e.g., variable-star astronomy on `Deutsch 1999`, solar active-region tilt angles on `Wilson 1974`, Hidden Valleys TASI lectures on `Zurek 2009`). Only the 2 genuine abstracts (`Cubitt, Perez-Garcia & Wolf 2015` and `Padmanabhan 2010`) are retained. |
| **Grafted `open_access:` Lines Stripped** | **47** | 47 of 50 `open_access:` lines in `PhysProof/` were pre-s738 false grafts (e.g., `10.1093/mnras/stu2572` on `Wilson 1974` and `10.1038/nature14474` on `Simon 1974`). Only the 3 genuine open-access links (`Carneiro 2024` in `Soundness.lean`/`VExpr.lean` and `Padmanabhan 2010` in `JacobsonDerivation.lean`) are retained. |
| **Bogus `arxiv:` Lines Stripped or Corrected** | **32** | Stripped 31 anachronistic/unrelated `arxiv:` IDs grafted onto pre-1991 papers and textbooks (e.g., `1412.1355v1` on `Wilson 1974`, `2008.11630v1` on `Bloch 1929`, `1607.04802v2` on `Landauer 1961`, `quant-ph/0605180v6` on `Sakurai`), and corrected `Casini (2008)` in `HolographicEntropy.lean` from `0903.0319` to `0804.2182`. |

---

## 2. Physics Primary-Source Validation Repairs

1. **`PhysProof/Validation/ParticlePhysics/TopQuarkTest.lean`**:
   - Resolved the `s921 CITATION DEFECT` on `top_mass_atlas` ($172.52 \pm 0.42\text{ GeV}$) by inspecting the primary LaTeX source of `arXiv:2402.08713` (`TOP-22-001_temp.tex` line 243 and Table 1 column 3, published as *Phys. Rev. Lett.* 132, 261902 (2024), `doi: "10.1103/PhysRevLett.132.261902"`):
     - Column 1 (joint ATLAS+CMS 7+8 TeV combination): $172.52 \pm 0.14\text{ (stat)} \pm 0.30\text{ (syst)} = 172.52 \pm 0.33\text{ GeV}$ (`top_mass_cms`).
     - Column 2 (ATLAS-only 7+8 TeV combination): $172.71 \pm 0.25\text{ (stat)} \pm 0.41\text{ (syst)} = 172.71 \pm 0.48\text{ GeV}$ (newly encoded as `top_mass_atlas_7_8_tev`).
     - Column 3 (CMS-only 7+8 TeV combination): $172.52 \pm 0.14\text{ (stat)} \pm 0.39\text{ (syst)} = 172.52 \pm 0.42\text{ GeV}$ (`top_mass_atlas`, declaration name and exact rational bounds preserved for compatibility).
   - Added kernel-checked theorems `top_mass_atlas_7_8_tev_consistent` and `top_mass_all_four_overlap`.

2. **`PhysProof/Validation/QuantumInfo/QuantumDarwinismTest.lean`**:
   - Added a structured `/- REFERENCES ... -/` block with `arxiv: 1808.07388` (Chen et al. 2019), `arxiv: 2504.00781` (Touil et al. 2025, `PMID: 40749052`, `PMC12315987`), `arxiv: 0811.2803` (Gühne & Tóth 2009), and `arxiv: 0903.5082` (Zurek 2009).
   - Added the two error-barred pointer-basis decoherence (einselection) measurements from Chen et al. (2019) `Quantum_Darwinism_main.tex` line 145: system relative-entropy coherence $C(\rho_S) = H_{\text{cl}}(\rho_S) - H(\rho_S) = 0.001 \pm 0.004\text{ bits}$ (`qdPhotonicPointerCoherenceA`) and $0.020 \pm 0.006\text{ bits}$ (`qdPhotonicPointerCoherenceB`), together with the kernel-checked theorem `qd_photonic_pointer_coherence_suppressed` (`assert_no_sorry`).

3. **`PhysProof/Validation/ParticlePhysics/GlueballTest.lean`**:
   - Enriched `/- REFERENCES ... -/` with `arxiv: hep-lat/9901004` (Morningstar & Peardon 1999), `arxiv: hep-lat/0510074` (Chen et al. 2006), `arxiv: hep-lat/0003012` (Bali et al. 2000), and `arxiv: 2007.06422` (Athenodorou & Teper 2020), documenting the exact primary-source Sommer scale $r_0\sqrt{\sigma} = 1.160(6)$ ($\sqrt{\sigma} = 485(6)\text{ MeV}$ at $r_0 = 0.472(5)\text{ fm}$ in `arXiv:2007.06422` `paper.tex` L885) vs. $r_0^{-1} = 410(20)\text{ MeV}$ in Morningstar & Peardon (1999) Table VII and Chen et al. (2006) Table IV.
