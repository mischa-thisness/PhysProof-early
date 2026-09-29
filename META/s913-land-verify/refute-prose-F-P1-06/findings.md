# refute-prose-F-P1-06 — findings (append-only)

## R-01 (info, REASONED) — cited locations reproduce
HEAD a0d7bbc2f. `grep -n` on PhysProof/Targets/ItFromBitBridge.lean: the sentence "`_hab` is not used, as it
was not used by the axiom's consumers" spans lines 475-476 (finding says :475 — correct). The theorem binder
`(_hab : a < b)` is line 484. The sole consumer call `mathlib_debt_spectralMeasure_vanishes_off_spectrum T hsa E 0 (Δ₀ : ℝ)`
starts at :771 and its next line :772 is `hΔ₀_real_pos hspec_empty` — the a<b argument IS supplied (finding says :771; the
token is on :772, one-line imprecision only).

## R-02 (info, REASONED) — there is exactly one consumer and it has always supplied the binder
`grep -rn mathlib_debt_spectralMeasure_vanishes_off_spectrum PhysProof/ --include=*.lean` minus asserts/docstrings: the only
term-level use is ItFromBitBridge.lean:771. At the pre-session tree 45a20ce86 the same call (then :745-746) already passed
`hΔ₀_real_pos`. So "consumers" (plural) is one consumer, and it supplied `a < b` before and after the retirement.

## R-03 (info, REASONED) — the underscore predates s913: the s258 AXIOM already read `(_hab : a < b)`
`git show 45a20ce86:PhysProof/Targets/ItFromBitBridge.lean` line 470: `(E : SpectralMeasure T hsa) (a b : ℝ) (_hab : a < b)`.
`git log -S'_hab : a < b'` → only 16e7ab9ef (session 258). The s913 retirement inherited the binder name unchanged
(consistent with the docstring's "character for character"). This is context the finding omits but does not contradict it:
an axiom has no proof, so its underscore cannot have meant "unused by a proof"; and a consumer of an explicit binder
cannot "not use" it — it must supply it.

## R-04 (info, REASONED) — not already addressed in the tree
`git log --oneline 460a785f1..HEAD -- PhysProof/Targets/ItFromBitBridge.lean` is empty; `git status --short` on the file is
clean. The sentence is live at HEAD.

## R-05 (low, REASONED) — the relayed status label "KERNEL-CHECKED" is the finding's own defect
META/s913-land-verify/prose/findings.md:59 labels F-P1-06 "(low, REASONED)". The kernel-checked item is the neighbouring
F-P4-01 (binder dispensable via lensP_02_bridge_kernel.lean). The claim of F-P1-06 itself — that a docstring clause misdescribes
a reason — is a reading of prose and can only be REASONED; the kernel fact it rests on (binder dispensable) is what was checked.

## R-06 (info, KERNEL-CHECKED) — "`_hab` is not used" is true OF THE PROOF, by the direct witness
Probe META/s913-land-verify/refute-prose-F-P1-06/lensR_01_hab_unused.lean, rc=0, no "declaration uses 'sorry'".
`vanishes_off_spectrum_same_route_no_hab` = the landed body of ItFromBitBridge.lean:487-500 copied verbatim with the
`(_hab : a < b)` binder DELETED; it compiles, and
  'vanishes_off_spectrum_same_route_no_hab' depends on axioms: [propext, Classical.choice, Quot.sound]
So the landed route (eq_unbOperatorB_of_spectralMeasure → proj_Ioo_eq_zero_of_forall_mem_resolventSet → proj_eq_zero_of_subset_of_toBorelPVM)
never consults `a < b`; the §10 support lemma's signature (BorelGradeUnbounded.lean:1760-1762) has no `a < b` binder at all.
This is stronger than the prose lens's evidence (which showed the binder is dispensable from the STATEMENT, not that the proof ignores it).

## R-07 (info, KERNEL-CHECKED) — the prose lens's dispensability probe reproduces independently
Same probe: `vanishes_off_spectrum_no_hab_via_empty` (rcases lt_or_ge; a<b → landed theorem; a≥b → Set.Ioo_eq_empty + E.pvm.proj_empty):
  'vanishes_off_spectrum_no_hab_via_empty' depends on axioms: [propext, Classical.choice, Quot.sound]
`#check @PhysProof.ProjectionValuedMeasure.proj_empty` : `self.proj ∅ = OrthogonalProjection.zero` — the declaration the suggested
fix cites exists (field of the all-sets structure, SpectralMeasure.lean:203). The `#check` of the landed theorem prints the binder
as an explicit `a < b →`, so every consumer MUST supply it — a consumer "not using" it is type-impossible.

## R-08 (info, REASONED) — the docstring sentence has a traceable source that says something different
META/s913-verify/support/findings.md:80 (the earlier fleet, pre-landing) reads "Hypothesis `_hab : a < b` is unused by the proof,
as it was unused by ..." — see context in progress/R-09. The landed docstring appears to be a paraphrase of that line.

## R-09 (low, REASONED) — the wording's provenance: the pre-landing support lens carried the same error
META/s913-verify/support/findings.md:80-81: "(Hypothesis `_hab : a < b` is unused by the proof, as it was unused by the axiom's
own consumers — it is kept only because the statement is copied verbatim.)" The landed docstring (ItFromBitBridge.lean:475-476)
paraphrases this. The clause was already wrong there: the sole consumer supplied `hΔ₀_real_pos` at 45a20ce86:745-746, and the
binder is explicit (R-07), so a consumer cannot "not use" it. The causal "as" attributes the proof's non-use of `_hab` to a fact
about consumers; the proof's non-use is a fact about the route (R-06) and the hypothesis's redundancy (R-07). The support lens's
own tail — "kept only because the statement is copied verbatim" — is the true part and is what the fix should keep.

## VERDICT — F-P1-06 NOT refuted; severity low confirmed; fix correct, sharpened
refuted=false. Claim reproduces at every cited point (R-01..R-04, R-06..R-09). Two corrections to the finding itself:
(i) status: the prose claim is REASONED (the prose lens's own file says so at :59); its kernel support is R-06/R-07 + F-P4-01;
(ii) the a≥b/proj_empty argument shows the hypothesis is REDUNDANT; the landed proof does not go through proj_empty — it simply
never consults `a < b` (direct witness R-06). Corrected fix text:
"`_hab` is not used by the proof — the route never consults `a < b`, and the hypothesis is redundant (for a ≥ b the interval is
empty and the conclusion is `ProjectionValuedMeasure.proj_empty`). The binder, already `_hab` in the s258 axiom, is kept so the
statement is unchanged character for character."
Do not edit META/s913-verify/support/findings.md (committed evidence record, 07093f129); the provenance is noted here instead.
