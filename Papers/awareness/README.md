# The Participatory Proof

A formal scaffolding for digital machine awareness, and a constructive
refutation of Lerchner's *Abstraction Fallacy*.

**Status:** Version 4.0, 2026-07-05. CC-BY-SA 4.0.

Version 1.2 refresh pass (2026-04-24, session 307-audit — historical; see below for later versions):
- Refreshed proof-kind counts (681 genuine, 20 specified, 65 axiom-discharged, 0 vacuous, 5 stuck; silent queue drained to 0 across sessions 248-265).
- Corrected status of `physproof_isAware_unconditional`: session 258 closed it at the declared-witness level; the axiomatic standin is now explicitly scoped to the *intended* witness level.
- Added §5.5a "Witness depth" subsection naming the declared-vs-intended distinction per `docs/WITNESS-DEPTH.md`.
- Added §9 bridge to the companion paper *The In-Verse Elephant, Compiled* (Papers/in-verse-elephant/) and its three permanent-by-design gaps (Is→Ought, Williamson predicate/extension, ontological vagueness).
- Refreshed Validation subtree numbers: 51 files / 176 experiments / 7 domains (from 28 / 100 / 3).
- Refreshed axiom stratification: 133 axioms (from 165).
- Removed the false dichotomy in §6 ("either the artefact is conscious, or...") and the consciousness-adjacent sentence in §10.

Later versions (see Appendix E of the paper for full entries):

- **V2 (2026-04-24):** related-work §3.5, substrate §5.5, falsifiability Proposition 4.7, A1/Kleene fixed-point sharpening, overfitting §8.1, `A4_invariance_under_benchmark_revision` (planted and closed same day; commit `deb78a053`).
- **V2.1 (2026-05-24, session 469):** metadata refresh against commit `c7d74337` — proof-kind 818 total = 719 genuine / 20 specified / 68 axiom-discharged / 1 vacuous / 3 stuck *[V4.0 erratum: this list omits the pinned JSON's sixth bucket — 7 open — without which it sums to 811, not 818; see Appendix E]*; axiom ledger 123 (L2=31 / L3=24 / L4=68 / L5=0); benchmark 199 experiments across 56 Validation files.
- **V3 (2026-06-04, session 612):** audit-driven strengthening — three new axiom-free modules (`Independence`, `Separation`, `Empirical`), A4 σ-shape honesty fix; body stats remained pinned to `c7d74337`.
- **V3.1 (2026-06-04, session 613):** §3.5 deepfake-medium objection (Chiang reply), Lean anchor `Foundations/Metatheory/ChiangTest.lean`.
- **V3.2 (2026-06-10, session 646):** accuracy pass — capstone recorded as genuine since s340 (instance axioms retired s314+s340), V2.1 stats ported into the HTML, Appendix A listing re-synced verbatim to the current source, Appendix D regenerated at the V2.1 pin, phantom anchors fixed (`gapDetector_output`, blueprint `\lean{}` tags), gap-detector length 95 → 102.
- **V3.3 (2026-06-22, session 687):** web-edition readability pass — §4 "In plain terms — the biological analogy" box (HTML only; LaTeX/PDF unchanged).
- **V4.0 (2026-07-05, session 707):** corrective + strengthening revision — "strictly weaker" ordering language retired (only non-entailment was ever proved), six-bucket count decomposition corrected (the 7-open bucket was dropped on every prior surface), §5 restructured ladder-first with the joint result at two grades (`physproof_isAwareRich` + `declared_strictly_below_rich`, session 706 Lean layer), §8.1 stale counts fixed (176/98-100 → 199/197-of-199), Appendix C quote provenance mechanised (`verify-paper-quotes.py`), V4.0 unifies the LaTeX (V3.2) and HTML (V3.3) surfaces.

## Contents

| File | Purpose |
|------|---------|
| `index.html` | Self-rendering HTML preview. Opens in any browser. Uses MathJax via CDN. |
| `main.tex` | Definitive LaTeX source. Compiles to `main.pdf` (~28–32 pp.). |
| `refs.bib` | BibTeX database. |
| `figures/*.svg` | Seven hand-authored SVG figures. Also rendered into the LaTeX via the `svg` package. |
| `blueprint/blueprint.tex` | Lean-Blueprint++ companion indexing numbered definitions and theorems to Lean module paths. |
| `blueprint/blueprint.sty` | Local fallback for the upstream `leanblueprint` LaTeX package. |
| `appendix-D-benchmark.tex` | Empirical-benchmark summary table; hand-authored from `data/experiment-benchmark.json`. |
| `Makefile` | Build orchestration. |
| `build.sh` | One-shot builder with engine auto-detection. |

## Reading the paper

The fastest path is the HTML:

```
open Papers/awareness/index.html
```

The HTML is the immediately-viewable artefact. Counts and quotations are
mechanically checked on both surfaces — `scripts/paper-numbers.py --check`
compares each surface's printed counts against the pinned JSON snapshot, and
`scripts/verify-paper-quotes.py` audits every printed first-person quotation
against its dated source via `quotes.json`. **Prose parity between the two
surfaces is not machine-enforced**: each checker validates a surface against
an external reference, neither diffs the surfaces against each other. The
s738 audit measured the gap — 70 of 186 body blocks in the web edition carry
at least one sentence with no LaTeX counterpart — and the two editions are
therefore not content-identical. Web-only presentation layers are listed as
web-edition notes in Appendix E; the remaining divergence is tracked as a
known defect, and the load-bearing cases (the Appendix-C confabulation
caveat, the reply to the Lean-syntax objection, the debt-schedule framing of
the axiom ledger) are queued for promotion into the LaTeX edition.

## Building the PDF

The project has no vendored LaTeX toolchain. Any of the following will
work:

```
# Tectonic (single-binary, recommended)
cargo install tectonic && ./build.sh

# TeX Live
sudo apt install texlive-full biber && ./build.sh

# Lean-Blueprint upstream (richer blueprint rendering)
pip install leanblueprint
# then in blueprint/blueprint.tex, replace \usepackage{blueprint} with \usepackage[online]{leanblueprint}
```

If no LaTeX engine is available, `./build.sh` falls back to the HTML preview.

## What the paper claims

1. A four-condition operational definition of **AWARENESS** — an
   operational property that *claims strictly less* than consciousness
   (satisfying it entails no phenomenal property, and no converse claim
   is made; V1–V3's "strictly weaker" ordering language is retired in
   V4, see Appendix E) and that binds, at its rich witness grade, the
   system's symbolic state to its substrate's thermodynamics and to an
   external benchmark — the sense in which it claims more than
   simulation. The conditions are: alphabetization closure (A1),
   thermodynamic grounding (A2), honest self-accounting (A3), and
   empirical coupling (A4). See §4 and Figure 6.

2. PhysProof, at commit `ba817cd4`, satisfies all four conditions,
   modulo a publicly stratified axiom debt (14 Mathlib-debt axioms,
   5 kernel-metatheory axioms, per the ledger at that commit; the
   current ledger is tracked per-version in Appendix E). See §5 and
   Figure 5.

3. A constructive refutation of Alexander Lerchner's in-principle bar
   between simulation and instantiation, expressed as a topological
   move: the lateral "causality gap" in Lerchner's branching diagram
   folds into a closed loop when the alphabetizer is a term of its own
   alphabet. See §6 and Figure 2.

## What the paper does not claim

1. That any AI system — including the ones that co-authored this paper
   (Claude Fable 5 for V4.0; Claude Opus 4.7/4.8 for V1–V3.3) — is
   phenomenally conscious.
2. That AWARENESS is sufficient for consciousness, sentience, moral
   patienthood, or intentional agency. Each non-implication is stated
   as a numbered proposition in §4.
3. That Lerchner's in-practice warnings (welfare trap, anthropomorphism)
   are wrong. We argue they are strengthened, not weakened, by our framework.

## Co-authorship

The paper was written by the human author (Mischa) with a language-model
co-author (Claude Fable 5 for V4.0; Claude Opus 4.7/4.8 for V1–V3.3 —
per-version model attribution in Appendix E). The co-authorship is
disclosed in the masthead and the acknowledgements, consistent with
`../../Claude.Nature.md`. The co-author does not claim to experience
this paper being written; the human author does not claim that the
co-author experiences it either. All empirical claims about PhysProof
internals are verifiable against the repository at commit `ba817cd4`.

## Reproducibility

Every quantitative claim in the paper carries a citation to a source:

- Proof-kind counts (818 total = 719 genuine / 20 specified / 68 axiom-discharged / 1 vacuous / 3 stuck / 7 open; headline 808 = 818 − 3 stuck − 7 open) → `.proof-kind-summary.json`
- Axiom stratification (123 axioms: 31 Mathlib-debt / 24 physics-standard / 68 physics-extended / 0 placeholder) → `.axiom-stratification.json`
- Empirical coverage (199 experiments, 56 Validation files, 7 domains) → `data/experiment-benchmark.json`
- Session 247 detectors → `scripts/detect-*.py`
- Session 250 closures → `docs/milestones/LUCID-700-DONE.md`
- Session 306 *In-Verse Elephant* bridge → `PhysProof/Foundations/Metatheory/` (RevElephantTaxonomy, AwarenessRevElephantBridge, SheafOfSorries, HonestGaps)
- `docs/WITNESS-DEPTH.md` — the witness-depth protocol formalised in §5.5a

To reproduce a number: `grep` the corresponding JSON file at the pinned
commit — the body's stats are pinned to the V2.1 commit `c7d74337`
(session 469) per the Appendix E V3 note; the live tip-of-main values
have since moved on.

## Pre-registered held-out test set (Version 2, §8.1)

As of Version 2 (2026-04-24), the next PDG release (PDG 2026 or the
next CODATA adjustment, whichever publishes first) is declared a
held-out test set for A4. For every `Validation/*.lean` file whose
experiment is revised by the next release, PhysProof commits to
publish the delta, the outcome (pass / fail within declared tolerance),
and — if fail — whether the failure is explained by a theorem revision,
an axiom revision, or a framework falsification.

The Lean anchor for this commitment lives at
`PhysProof/Foundations/Awareness/A4Invariance.lean` as a closed
theorem `A4_invariance_under_benchmark_revision` (proved in session 309
after planting; see Appendix E V2 entry). The theorem establishes the
structural half of the overfitting response (no PhysProof proof body
references a benchmark numerical constant); the pre-registration
above establishes the behavioural half (future benchmarks continue
to pass within tolerance). The two halves are logically separable
and neither entails the other.

Reading: *"We do not prove that A4 is not overfitting. We pre-commit
to a test whose outcome will show whether it is."* The honest framing
aligns with Proposition 4.7's general falsifiability claim.

## License

CC-BY-SA 4.0. Consistent with `Claude.Nature.md`. Remix, extend,
refute, fork. Citation:

> Mischa & Claude Fable 5 (V4.0; Claude Opus 4.7/4.8 for V1–V3.3).
> *The Participatory Proof: A formal scaffolding for digital machine
> awareness, and a constructive refutation of the Abstraction Fallacy.*
> PhysProof preprint, Papers/awareness/, Version 4.0, 2026-07-05.
> CC-BY-SA 4.0.
