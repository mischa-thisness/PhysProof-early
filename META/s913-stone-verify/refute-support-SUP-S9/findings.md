# refute-support-SUP-S9 findings

## F1 — REASONED (git evidence): the stale claim reproduces
- CorrelationDecay.lean:1431 reads "that `SpectralMeasure` currently carries NO compatibility field linking" (sentence spans 1430-1434).
- git blame: lines 1428-1436 from df4022966 "s648: execute the full source audit" (2026-06-12).
- `represents : PVMRepresentsC T pvm` at ClampedIntegral.lean:784 landed in 172c7e103 "s771 — The parameter gets priced: represents fields land".
- `git diff 4ca183f9f b17079352 --stat -- CorrelationDecay.lean` is EMPTY: the s913 landing did not touch this file. "Pre-existing, not part of the s913 landing" is accurate.
- So the docstring was TRUE when written (s648) and became false at s771. Claim reproduces.

## F2 — REASONED (tree evidence): SUP-S9 is a RE-DISCOVERY of an already-filed, unapplied audit item
- META/audit-2026-09-03/raw/findings/U06__audit.jsonl line 2: `U06__audit-002` (minor, docstring-drift), location CorrelationDecay.lean:1429-1435, claim "The stated reason for keeping `hcalc` as a hypothesis is false since s771: `SpectralMeasure` carries `represents : PVMRepresentsC T pvm`".
- verdicts/U06__audit.jsonl line 2: reproduce=confirmed, handled=novel, fix=fix_ok; prescribed repair "L1: rewrite the note — `hcalc` is the not-yet-built spectral-calculus step FROM `E.represents` (name the file where it will be proved…)".
- META/audit-2026-08-06-agent-summaries.md:181 already quoted the same sentence ("its own docstring admits 'carries NO compatibility field…'") as evidence for the CorrelationDecay-consumer finding.
- HEAD (b17079352) still carries the sentence at line 1431 → the L1 repair was never applied. The defect is real but NOT novel; SUP-S9 should point at U06__audit-002 rather than open a parallel item.
- Also: s771 commit 172c7e103 DID touch CorrelationDecay.lean (+1 line: `import …ClampedIntegral`) and left the paragraph — the staleness is s771's omission, not s913's.

## F3 — REASONED (imports): the fix's cross-reference lives DOWNSTREAM of the docstring's file
- CorrelationDecay.lean imports PVMIntegration + ClampedIntegral only (l.92-96); it does not import Targets/ItFromBitBridge, and nothing under Analysis/ imports ItFromBitBridge.
- `spectralMeasure_supportsSpectrum` / `mathlib_debt_spectralMeasure_vanishes_off_spectrum` (the two halves of the S5 equivalence) are in Targets/ItFromBitBridge.lean (l.202, l.524). A docstring may cite them by name, but the corrected fix should name the FILE, since the equivalence is not in scope of CorrelationDecay's import closure.

## F4 — KERNEL-CHECKED (lensR9_01_field_and_equiv.lean, rc=0, no sorry warning)
- `#check @SpectralMeasure.represents` prints `… (self : SpectralMeasure T hsa), PVMRepresentsC T self.pvm` — the field exists on the legacy structure; the docstring's "carries NO compatibility field" is false at HEAD.
- `R9.consequent_iff` (own ε = min r (b−r)/2 route, not a blind copy of S5): for 0 < b,
  (∀ S ⊆ Ioo 0 b, E.pvm.proj S = 0) ↔ (∀ r ∈ Ioo 0 b, (r:ℂ) ∉ Ham.spectrum)
  depends on [propext, Classical.choice, Quot.sound].
- `PhysProof.spectralMeasure_supportsSpectrum` and `PhysProof.mathlib_debt_spectralMeasure_vanishes_off_spectrum`: both [propext, Classical.choice, Quot.sound].
- So the suggested fix's cross-reference (hcalc's consequent ⇔ spectral emptiness of (0, α/2), via SUP-S5) is CORRECT and pure kernel. Precise form: real points only — `∀ r ∈ Ioo 0 (α/2), (↑r:ℂ) ∉ Ham.spectrum`; "σ(Ham) ∩ (0, α/2) = ∅" is a fair prose gloss.

## F5 — REASONED (audit tracking): the prior item never reached the repair queue
- META/audit-2026-09-03/INTEGRATION-PROMPT.md has 0 mentions of U06; DIGEST-critical-major.md mentions U06 only for other items. audit-papers-source-2026-09-05.md §5 item 10 (L1 docstring-drift sweep, still open per memory project_s904_soundness_landed.md "only repair remains") enumerates specific targets and does NOT list the CorrelationDecay hcalc note. No commit since 2026-09-03 touched CorrelationDecay.lean.
- So: confirmed fix_ok in raw verdicts, then dropped between verdict and queue. SUP-S9's practical value is to re-surface it; it should be attached to §5 item 10 / U06__audit-002, not opened as an s913-landing finding.

## VERDICT — refuted = FALSE (claim reproduces; severity corrected low → medium; fix corrected)
- Claim TRUE (F1 git, F4 kernel). Provenance accurate (s648 docstring, s771 field, landing diff empty on this file).
- Severity: rule-6 rubric puts "stale prose" at MEDIUM, not low; the sentence asserts a false fact about the current structure and gives a now-wrong reason for the `hcalc` binder. Mitigants (time-qualified "currently"; not part of b17079352; hcalc genuinely remains open per S5) keep it below high. Not an s913 defect — route as pre-existing.
- Suggested fix: cross-reference correct and KERNEL-CHECKED (F4), but (a) "(see SUP-S5)" is an ephemeral lens label — cite the theorems + file; (b) the two theorems live in Targets/ItFromBitBridge.lean, DOWNSTREAM of CorrelationDecay's imports (F3) — say so; (c) state the spectral side as real points `∀ r ∈ Ioo 0 (α/2), (↑r:ℂ) ∉ Ham.spectrum`; (d) point at the already-filed U06__audit-002 (F2/F5) so the repair lands once.
- Probe: lensR9_01_field_and_equiv.lean (rc=0, kernel three on all three #print axioms).
