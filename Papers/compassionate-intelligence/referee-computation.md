# Referee review: physical computation, thermodynamics, and interpretation

**Review mode:** Read-only review of manuscript and existing source notes; no manuscript, figure, or Lean edits. This report is authored by the physical-computation researcher, so it is a substantive cross-check rather than an independent replication of that research. Parent and manuscript writer received the actionable findings by message.

**Initial reviewed snapshot:** `paper.md`, 642 lines / approximately 9,472 whitespace-delimited words, read at 2026-10-10 02:22 UTC (9 October local date). SHA-256: `fa879d8c7bf26122c5588c7624e1417da2e88bf1ea7e81f0c1a50a56788998e7`. At this snapshot the manuscript ends after Section 11; theology, final limitations, declaration appendix, figure integration, and the remaining bibliography are still being written. Findings below distinguish present defects from items awaiting review.

**Reference basis:** The verified primary-source research note `research_notes/Compassionate intelligence formal foundations/computation.md`, the separate four-study `figures/physical-evidence-ledger.csv`, and the complete numerical/figure source. No new broad literature search was performed.

## Overall assessment of available text

The numerical hardware claims and thermodynamic observations match the verified source notes. The information and decision inequalities have the correct total-variation and natural-log normalization. The finite coupling argument and metric-error recurrence are mathematically sound with the specified conditional assumptions. The manuscript clearly distinguishes mathematical derivability, physical implementation, a valid welfare interpretation, causal effects, moral commitments, and phenomenology. It does not claim that measured energy proves compassion, that silicon hardware proves machine pain, or that SI was tested.

Three small but important statement repairs are recommended before finalization. None requires changing the paper's central argument or claimed inequalities.

## Actionable findings

### C1. State the physical-history sufficiency assumption explicitly

**Location:** Theorem 11 and the paragraph immediately following its proof (initial lines 399–422).

**Issue:** The proof conditions on an entire agreed history and the current physical state. To use `T_t(h'|h,a)` there, this kernel must be the actual next-state law conditional on that complete physical history, with dependence on the past captured by `H_t`. A merely marginal empirical conditional `P(H_{t+1}|H_t,A_t)` does not suffice if the selected finite abstraction hides additional memory. The notation “physical transition law” normally implies this Markov property, but the later discussion stresses hidden history and could leave readers uncertain which process is assumed Markov.

**Suggested repair:** Add a sentence such as: “Assume the actual next-state law given the complete physical history and chosen action is `T_t(·|H_t,a)`; equivalently, the selected physical state contains the history needed for this transition model. More generally the same proof applies if Equation (14) holds uniformly for the true history-conditional transitions.” Retain the existing distinction that the *decoded* process need not itself be Markov.

**Reason:** This makes the premise used by maximal coupling explicit and prevents an average hardware agreement test from being mistaken for a conditional conformance theorem.

### C2. Connect logical entropy to physical memory entropy in Proposition 14

**Location:** Conditional Landauer derivation, Section 8.2 (initial lines 491–505).

**Issue:** The proof sets `ΔS_mem=-k_B ln2` from logical reset and then applies a physical entropy-production inequality. A cyclic Hamiltonian and equal mean internal energy alone do not ensure that the conditional entropy within each logical region remains unchanged. Internal degrees of freedom could contribute additional entropy. A symmetric ideal memory with unchanged local equilibrium does give the intended result, but that encoding assumption must be stated.

**Suggested repair:** Add that the two initial logical regions have equal conditional internal entropy and that reset returns the occupied region to the same conditional local-equilibrium state (or directly assume unchanged conditional internal entropy). Then explain that the physical memory entropy change equals the logical contribution `-k_B ln2` under that assumption. Keep the initial lack of relevant correlations and the stated bath/first-law assumptions.

**Reason:** This closes the actual logical-to-physical step; otherwise the derivation is stronger than its listed premises justify. It does not undermine the cited experimental erasure protocol or the standard Landauer result.

### C3. Make optimizer existence explicit in Corollary 13.1

**Location:** Corollary 13.1 (initial lines 461–467).

**Issue:** The proof chooses an actual minimizer `a*`. Section 2 explicitly limits its general finite-space convention to Sections 2–6, leaving the action-space condition in Section 7.4 less explicit than the proof needs.

**Suggested repair:** Begin the corollary “For a finite nonempty feasible action set…” or explicitly assume that the actual minimum is attained. The finite interpretation is already intended by the surrounding development.

### C4. Name the Toyabe uncertainty statistic

**Location:** Toyabe paragraph in Section 8.2 (initial line 524).

**Issue:** “Figure uncertainty was reported across seven particles” is correct but less precise than the inspected source.

**Suggested repair:** State “Figure error bars report standard deviations across seven particles.” Do not assign the unsupported scalar `±0.04` to the reported work/free-energy quantity; the manuscript already correctly rejects that repository encoding.

## Checks that passed

### Information and decision bounds

- Equations (8)–(9) use `TV=(1/2)Σ|P-Q|`; Pinsker is therefore `KL≥2TV²` with natural logs. The bits conversion includes `ln2` correctly.
- The upper decision-value proof compares the informed rule under the joint and independent-product laws and uses the correct one-sided consequence of the absolute expectation bound.
- Positive information is not claimed sufficient for useful action; the explicit counterexample is appropriate. Information value is conditional on an unchanged action set, loss, and optional free observation.
- The binary model has `R0=h/2`, `R1=h(3/4-r/2)`, and gain `(h/2)(r-1/2)`. At `r=3/4`, the 25% reduction is explicitly a constructed-model result. Mutual information and its endpoint convention are correct.

### Physical refinement and numerical computation

- Maximal coupling preserves the physical and modeled marginal laws; lifting decoded draws through conditional physical preimages is the needed step and is present.
- The path product bound follows from conditional mismatch probabilities and does not assume independent errors. The union upper bound and clipping at one are correct.
- The distinction between a finite chosen physical abstraction and a claim about fundamentally finite microstates is explicit.
- A hardware-output bound is not silently relabeled as a welfare bound: human/environment response must be included or appended through a separately justified conditional law.
- Distinct deterministic real-valued outputs do have total variation one. Small matrix-output numerical error is not substituted for a TV tolerance.
- The Lipschitz product–sum recurrence is correct; the threshold-policy margin caveat is present.
- The asymmetric preference bound and symmetric `2Lδ` criterion are correct; the optimization regret bound correctly adds the optimization tolerance `η`.
- Actual action-conditioned laws are identified as interventional. The manuscript does not infer policy effects from confounded observational conditionals.
- Stochastic, numerical, operating-system, and proof-assistant kernels are distinguished; CompCert, seL4, and Lean have appropriately scoped claims. No cited verification is said to certify the proposed application end to end.

### Experimental quantities

| Study | Checked values and interpretation | Verdict |
|:--|:--|:--|
| Wan et al. 2022, NeuRRAM | 48 cores, about 3 million RRAM devices; 99.0% MNIST and 85.7% CIFAR-10; voltage-mode conductance-weighted average followed by conversion/correction; FPGA participation | Matches notes; no autonomous-learning or empathy claim |
| Le Gallo et al. 2023, HERMES | 64 PCM cores; 92.81% versus 93.67% CIFAR-10; convolution layer 1.51 μJ and 1.52 μs; LSTM timestep 5.24 μJ and 1.43 μs; four-phase accuracy distinguished from other-mode throughput | Matches notes; operation-level scope retained |
| Jun, Gavrilov and Bechhoefer 2014 | Fitted asymptotic mean reset work `(0.71±0.03)kBT`; no-erasure `(0.05±0.03)kBT`; `ln2≈0.693`; trajectory/potential reconstruction, not direct calorimetry | Matches notes; source fit uncertainty is not presented as a per-cycle floor |
| Toyabe et al. 2010 | 1.1 ms feedback delay; information 0.22 nats; `⟨ΔF−W⟩=0.062kBT` per cycle; 28% efficiency; delay dependence | Matches notes; uncertainty wording can be sharpened as C4 |

The Sagawa–Ueda exponential identity and the sign of its Jensen implication are correct. The paper distinguishes the sourced fluctuation theorem from the separately supplied Jensen argument. It does not interpret the information–work inequality as a monetary, moral, semantic, or phenomenological conversion law.

### Ethical, causal, and phenomenological boundaries

The anti-cruelty comparison explicitly depends on positive suffering weight, a warranted probability, feasible alternatives, and equality of all other morally relevant consequences. It does not manufacture evidence by inserting a positive symbol. A report is neither a necessary condition of suffering nor a sufficient demonstration of machine phenomenology. The substrate-neutral claim concerns the conditional algebra only. The paper expressly declines a human–SI experiment, a universal pain detector, and a theorem that physical computation alone entails felt empathy.

## Figures and source-use checks

The two complete figure packages were already compiled and visually checked before this review. Their analytic formulas agree with Sections 5.1 and 5.3. The mathematical figure clearly labels its values as an illustration, and the architecture diagram marks subjective-experience evidence as separate. Final placement and captions in the manuscript remain to be checked when integration is complete.

The manuscript's source-specific summaries in the available computation sections are compact. Hardware summaries are approximately 100 words per study before small references elsewhere; Jun and Toyabe summaries are similarly bounded. The classical proofs are independently presented derivations, not quotations from source prose. Counting every word in a Markdown table against each source cited in that table would be misleading; the pertinent row, paraphrase, and repeated source-specific statements must be counted. No extended verbatim external passage appears in the reviewed material. Full final-source coverage, especially the Vatican passage and captions, is still pending.

## Pending final review

1. Confirm C1–C4 have been incorporated or resolved in the final prose.
2. Review the official Vatican attribution, date, quotation length, theology/physical-observable distinction, and any annotation response.
3. Check the remaining bibliography against the exact 15-source computation note; inspect final figure captions for unsupported empirical implications.
4. Confirm final source-derived summaries remain within approximately 200 words per individual source and total verbatim quotation from any non-user-provided source remains within 25 words.
5. Do not mistake the present read-only review for a fresh Lean build, experimental replication, or independent reproduction of the source audit.

## Final follow-up: all computation findings resolved

**Final reviewed source:** `paper.md`, 754 lines / approximately 11,840 words, refreshed at 2026-10-10 02:26 UTC. SHA-256: `2ca0359229212c5fe1163e9b05199d206468c691164b94875bac4422f6ee1fee`. The final bibliography has 27 entries, and every manuscript citation key resolves. This final check supersedes the pending status above for the scoped source review.

- **C1 resolved.** Theorem 11 now states that `H_t` is a sufficient controlled state and gives the actual next-state law conditional on the entire physical history and selected action. The full-history alternative is also stated. This is precisely the condition needed by the conditional coupling construction.
- **C2 resolved.** Proposition 14 now assumes restoration of the same local-equilibrium distribution and equal intralogical-state entropies. Its proof explicitly identifies the lost mixing entropy with the physical memory entropy change under those premises.
- **C3 resolved.** Corollary 13.1 explicitly requires a finite nonempty feasible action set.
- **C4 resolved.** The Toyabe paragraph now names standard deviations across seven particles.
- **Figure order resolved during drafting.** An intermediate read had the analytic figure first while Appendix A.3 named the architecture first. The refreshed final source has the architecture at line 39 and the analytic illustration at line 337, matching Appendix A.3. No remaining source-level numbering discrepancy is reported. The typesetter still owns final rendered numbering and placement.

### Theology and attribution

Section 12 correctly identifies Pope Leo XIV, the inauguration of the academic year of the Pontifical Universities, St. Peter's Basilica, and 8 October 2026. The official Vatican URL in `LeoXIV2026` matches the inspected source. The short quotation is exact, allowing punctuation at its integration boundary. The two quoted fragments contain **10 words in total**: six in “Intelligence, therefore, must draw on memory” and four in “engraved upon the heart.” The initial source-summary paragraph is 85 whitespace-delimited words. Subsequent paragraphs are expressly the paper's proposed interpretation and scientific boundary analysis, not claims that the homily contains an information-theoretic argument.

The interpretation is constructive and respectful: persistent memory changes can have observable causal consequences, and reciprocal correction can contribute to a practical relationship. The text explicitly declines to identify a soul with stored information, communion with mutual information, or the Holy Spirit with energy or entropy production. It also declines to infer human exclusivity of subjective meaning from physical experiments. This addresses the motivating theological claim without pretending to validate theology experimentally.

### Bibliography, quotations, and captions

The computation-source author initials, dates, titles, journals, pages, DOI strings, and URLs agree with the verified source note for the 15 entries in this strand. The bibliography accurately labels the Toyabe preprint's differing title and identifies Blackwell as a historical citation rather than a newly audited full-text theorem. Lindley's entry is outside this strand's original 15 sources and is explicitly labeled historical; this review does not independently authenticate its full text. The 11 biological/source-definition entries were assigned to the separate biological reviewer.

No extended external quotation appears. Source-specific summaries in the computation sections remain compact, with repeated mentions and pertinent evidence-table rows not introducing a source-derived treatment approaching 200 words for either hardware paper or either experimental thermodynamics paper. The Landauer argument and classical probability proofs are independently written mathematical derivations; the Vatican section clearly marks its longer interpretive reasoning as the author's proposal. The final captions add no empirical quantities attributed to a source and label the plotted numbers as analytic model values.

The architecture caption preserves the difference between component realization and an entire caring system and separates functional validation from evidence of subjective experience. The analytic caption has the correct cue domain, risk formulas, units, and quarter-risk-reduction example. Neither caption asserts SI performance, biological effect sizes, substrate-equivalent phenomenology, or a reduction of morality to computation.

**Final scoped verdict:** Pass after the four incorporated statement clarifications. No unresolved numerical, source-attribution, physical-refinement, theological-reduction, copyright-quotation, or figure-content issue was found in the final reviewed source. This verdict does not cover independent Lean reruns, all biological source details, or the final typeset PDF, and does not turn the manuscript into a peer-reviewed publication.
