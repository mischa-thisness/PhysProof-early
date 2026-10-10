# Figure package for the compassionate-intelligence paper

These figures are an original explanatory diagram and an analytic illustration. They contain no newly measured biological or artificial-intelligence data. The four-study evidence CSV is a manually transcribed literature ledger, kept separate from the analytic dataset.

## Figure 1: proposed architecture and validation boundaries

**Files:** `physical-care-loop.pdf`, `physical-care-loop.svg`, `physical-care-loop.png`, `physical-care-loop.tikz.tex`.

**Suggested caption:** Proposed architecture for responsive care across biological and electronic realizations. Signals and testimony alter physical memory, support belief and inference, and inform a policy constrained by explicit welfare and agency commitments. Action outcomes are evaluated through recipient feedback, including correction and refusal. Neural and synaptic states, electronic registers, resistive random-access memory (RRAM), and phase-change memory (PCM) illustrate possible physical realizations; they do not establish equivalent experiences or capabilities. Functional tests concern memory, calibration, action, and human outcomes. Evidence about subjective experience is a separate question. The normative constraints are stated premises, not consequences of circuit laws.

**Interpretive constraint:** The arrows show a proposed functional organization. They do not assert that the listed chips implement the entire loop, that recipients are restricted to humans, that subjective experience is reducible to this diagram, or that every intelligent act requires episodic memory.

The vector art is six inches wide. The Python version is 3.7 inches high. The plain-TikZ version uses a nominal 15.24 cm width and has no external image or data dependency. The policy title is split across two lines so it stays inside the box at publication width.

## Figure 2: binary care model

**Files:** `binary-information-value.pdf`, `binary-information-value.svg`, `binary-information-value.png`, `binary-information-value.tikz.tex`, `binary-model.csv`, `binary-model.json`.

**Suggested caption:** Mathematical illustration of the distinction between relevant information and its decision value. Let the adverse state be fair, let a symmetric binary cue have accuracy \(r\in[1/2,1]\), and let ignoring incur loss \(S\) while care incurs certain cost \(c=1/2\), in units with harm \(h=1\). (A) The minimum no-cue risk is \(R_0=1/2\), while the rule “care when the cue is 1” has optimal risk \(R_1=3/4-r/2\). (B) The resulting gain \(V=r/2-1/4\) lies below \(\min\{\operatorname{TV}(P_{SM},P_SP_M),\sqrt{I(S;M)/2}\}\). Here \(\operatorname{TV}=r-1/2\) and \(I=\ln2+r\ln r+(1-r)\ln(1-r)\) in nats, so the combined bound equals the total-variation curve and Pinsker gives the looser dashed curve. At \(r=3/4\), the risks are 0.5 and 0.375 and the gain is 0.125. These are analytic model values, not measured empathy, pain, or superintelligence performance.

**Model and units:** In the state order 0,1 and cue order 0,1,

\[
P_{SM}=\begin{pmatrix}r/2&(1-r)/2\\(1-r)/2&r/2\end{pmatrix},
\qquad P_SP_M=\begin{pmatrix}1/4&1/4\\1/4&1/4\end{pmatrix}.
\]

Thus \(\operatorname{TV}=\tfrac12\sum_{s,m}|P(s,m)-1/4|=r-1/2\). The loss range is \([0,1]\), so the theorem's factor \(L\) equals one. Every plotted vertical coordinate in panel B is therefore an expected-loss bound or gain. Mutual information is on the horizontal axis in nats; it is not given the units of pain or welfare. The baseline policies tie at \(r=1/2\); the cue rule is optimal throughout the stated domain.

The 101-row CSV uses the grid \(r=0.5+i/200\), \(i=0,\ldots,100\), with double-precision evaluation and the continuous convention \(0\ln0=0\). The plot uses connected analytic samples; its curves are not fitted measurements. The formulas, assumptions, selected values, versions, and check status are in the JSON. At \(r=3/4\), \(I\approx0.130812035941\) nats and \(\operatorname{TV}=0.25\).

The Python figure is 6 by 3.2 inches; axes remain about 1.66 inches tall. Panel headings and the global subtitle do not overlap. The TikZ version uses the same analytic grid, with static coordinates, 8-point labels, and additional left-axis space. It needs no `pgfplots` or file reads.

## Integration into the manuscript

For a normal multi-file LaTeX build, use `\includegraphics[width=\linewidth]{figures/physical-care-loop.pdf}` and the corresponding binary-information PDF, with `graphicx` loaded. Keep the rendered width near six inches; avoid placing these two-panel figures in a narrow single column.

For the built-in compiler's standalone source, add `\usepackage{tikz}` and paste the entire contents of each `.tikz.tex` snippet directly inside its figure environment. Add the caption and label after the snippet. **Do not use `\input`, external images, or external CSV files in that self-contained manuscript.** Both snippets use only base TikZ commands and local color definitions. The complete `figures-preview.tex` demonstrates both snippets inlined into one document. The manuscript writer owns integration; no manuscript source has been modified by the figure author.

For Markdown, the relative preview references are `figures/physical-care-loop.png` and `figures/binary-information-value.png`; SVG versions are supplied when the reader supports vector rendering.

## Reproduction and validation

The generator is `make_figures.py`; the observed package versions are pinned in `requirements.txt`. It uses no network, random sampling, or empirical inputs. From the paper directory:

```sh
python3 -m venv /tmp/compassion-figures
/tmp/compassion-figures/bin/pip install -r figures/requirements.txt
/tmp/compassion-figures/bin/python figures/make_figures.py
```

The successful run reported: `Verified 101 analytic rows, endpoints, r=3/4, joint/product TV, and inequalities.` Checks include nonnegative gain, gain below the combined bound, total variation below Pinsker, risk difference equal to gain, direct joint/product total variation, and endpoint values. Python syntax compilation also passed. These are arithmetic/reproduction checks, not a Lean proof receipt or an empirical validation.

Both Python PNG previews and the locally compiled TikZ PDF pages were visually inspected. The initial built-in compiler attempt could not download its Tectonic bundle; that was an environment failure before source processing. Tectonic 0.17.0 with the coordinator's cached bundle successfully compiled the fully inlined two-page `figures-preview.tex`. No TeX errors or overfull/underfull boxes were reported. Fontconfig warnings concerned host configuration and did not prevent PDF output. The PDF and `.log` are included as the preview compilation evidence.

The PNGs are preview products. The PDFs and SVGs are the publication exports. The hand-authored architecture TikZ is a parallel rendition of the same content; its precise typography need not match the matplotlib export. The generator rebuilds the analytic TikZ, but not the hand-authored architecture snippet or the standalone preview wrapper.

## Literature ledger

`physical-evidence-ledger.csv` contains four previously verified primary-source observations: Wan et al. (2022) NeuRRAM; Le Gallo et al. (2023) HERMES; Jun, Gavrilov and Bechhoefer (2014) erasure; and Toyabe et al. (2010) feedback. Each row retains the observation, uncertainty/scope, physical link, discriminating control or falsifier, excluded inference, DOI, source URL, and locator. It is a read-only extraction from the research note, not an addition to PhysProof's experimental registry.

The Toyabe row explicitly distinguishes 28% efficiency from the reported \(0.062k_BT\) mean free-energy gain per cycle. It excludes the repository's known encoding of 0.28 as a work ratio and its unsupported scalar uncertainty. Nothing in the figure package repairs that separate Lean source or claims that it validates the experiment.
