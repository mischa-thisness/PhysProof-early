# s919 prose cluster `qd` -- append-per-edit log

Scope: stale prose about `strongSubadditivity_axiom` (retired by proof in s919) in the
QuantumDarwinism cluster, plus the DensityOperator.lean section-6 task (mislabelled
`subadditivity_from_strongSubadditivity` docstring; new genuine corollaries).
Source lists: `META/s919-scope/landing/ssa/FOLLOWUPS.md` sections 3 (Lean comments) and 6.
Line numbers below are CURRENT-tree numbers at the time of the edit.

Baseline for the compile comparison: `DensityOperatorBaseline.lean` (the tree file before
any edit by this cluster, plus one appended `#print axioms`).

## 1. DensityOperator.lean:1067-1086 -- `subadditivity_from_strongSubadditivity` docstring
- Old: "Strong subadditivity implies subadditivity as a corollary: S(AB) <= S(A) + S(B).
  Proof: apply SSA with C = trivial ... downstream files (Redundancy, Einselection) need
  subadditivity but not the full SSA."
- New: titled "Strong subadditivity, rearranged (conditional form)". It now states exactly what
  the statement proves: `hSSA` rearranged by linarith, nothing beyond the premise; the premise
  can be supplied by `strongSubadditivity t` (pure kernel since s919). It marks the name as a
  historical misnomer kept to avoid a public rename (owner decision), records the old false claims
  (the S(A) form, C trivial, Redundancy/Einselection need it -- no Lean consumer, only `#check`
  and `assert_no_sorry`), cites the 2026-09-03 audit U34__audit-003, and points to the genuine
  `vonNeumannEntropy_subadditivity` further down.
- Why: FOLLOWUPS section 6. The name is NOT changed.

## 2. DensityOperator.lean:1355-1388 -- ADDED two theorems after `strongSubadditivity`
- `vonNeumannEntropy_subadditivity (ρ : DensityOperator (H_A ⊗[ℂ] H_B)) :
   S ρ ≤ S ρ.traceRight + S ρ.traceLeft` (from QuantumInfo `Sᵥₙ_subadditivity`), and
  `vonNeumannEntropy_triangle_ineq_one_way (ρ ...) : S ρ.traceRight ≤ S ρ.traceLeft + S ρ`
  (from `Sᵥₙ_triangle_ineq_one_way`). Proofs copied verbatim from
  `META/s919-scope/landing/ssa/DensityOperatorCorollaryCheck.lean`; the explicit binders became
  the file's section variables `H_A H_B` (in scope from Part III, line ~435). Both with docstrings.
- Placement: NOT literally "right after" `subadditivity_from_strongSubadditivity` (line ~1079):
  their proofs use `toMState`, `toMState_traceRight/Left` and `vonNeumannEntropy_eq_Sᵥₙ`, which
  are declared later (section SSABridge). They sit directly after `strongSubadditivity`, and
  the mislabelled theorem's docstring points forward to them.
- Why: FOLLOWUPS section 6 owner option (b)/(c) docstring half; the task asked for the corollary.

## 3. DensityOperator.lean:1422-1423 -- `#check` lines for both new theorems.

## 4. DensityOperator.lean:1450-1455 -- end-of-file guard section
- Added a 2-line comment plus `assert_no_sorry` and `assert_pure_kernel` for each new theorem.

## 5. DensityOperator.lean:812-816 -- `quantumMutualInfo_nonneg` docstring
- Old: "Quantum mutual information is non-negative (from subadditivity)."
- New: same first line, plus: the premise `h_subadditive` is a hypothesis on plain reals; for a
  bipartite density operator it is `vonNeumannEntropy_subadditivity` (s919, Part V).
- Why: points the conditional form to the now-genuine premise. Accurate: the instance
  S_AB = S ρ, S_A = S ρ.traceRight, S_B = S ρ.traceLeft matches the new theorem exactly.

## Verification of edits 1-5 (compile of a full copy)
- `DensityOperatorCopy.lean` = tree file after edits 1-5 + 4 appended `#print axioms`.
- Command: `bash META/s919-scope/axiom-sweep/probe.sh -DautoImplicit=false
  -DrelaxedAutoImplicit=false -DmaxSynthPendingDepth=3 -DmaxHeartbeats=500000
  -Dweak.linter.mathlibStandardSet=true <copy>` -> `Copy.out`, rc 0 (8 s wall).
- Baseline (`DensityOperatorBaseline.lean`, pre-edit tree file, same command) -> `Baseline.out`,
  rc 0. Warnings: 3 in each (2 `show` linter, 1 flexible `simp`), identical text once
  positions are stripped (positions shift by +4 lines from edit 5). No new warnings.
- `#print axioms` (Copy.out):
  - `vonNeumannEntropy_subadditivity`: [propext, Classical.choice, Quot.sound]
  - `vonNeumannEntropy_triangle_ineq_one_way`: [propext, Classical.choice, Quot.sound]
  - `strongSubadditivity`, `subadditivity_from_strongSubadditivity`: the same three.
- Mutation control (`DensityOperatorMutant.lean`, `sorry` planted at the head of
  `vonNeumannEntropy_subadditivity`'s proof) -> `Mutant.out`, rc 1: the new
  `assert_no_sorry` ("contains sorry") and `assert_pure_kernel` ("[sorryAx]") lines both fail,
  so the new guards are load-bearing.

## 6. QuantumInfoBridge.lean:298-319 -- `### Strong Subadditivity Status` block (FOLLOWUPS s3)
- Old: "Abstract version: AXIOM-DISCHARGED in DensityOperator.lean (strongSubadditivity :=
  strongSubadditivity_axiom, s204) ... missing plumbing (functorial transfer through
  densityOperator_equiv_MState) is documented at the axiom site." / "Transfer strategy:
  unchanged -- prove the transfer, retire the axiom." / s841 chain routes around "so the headline
  stays kernel-pure regardless".
- New: heading "(prose refreshed s841; refreshed again s919)". Abstract version PROVED s919 in
  DensityOperator.lean: `strongSubadditivity_axiom` is a theorem under its historical name and
  `strongSubadditivity` rests on the three kernel axioms; it was a principled named axiom s204-s919.
  "Transfer (done s919)": NOT via `densityOperator_equiv_MState` (one-way, EuclideanSpace only)
  but via `toMState` / `vonNeumannEntropy_eq_Sᵥₙ` + `toMState_traceRight/Left/BC`; the same bridge
  gives `vonNeumannEntropy_subadditivity` and `vonNeumannEntropy_triangle_ineq_one_way`. The s841
  routing kept the headline kernel-pure while the axiom stood; the reason is gone; whether the
  oracle-level Araki-Lieb premise is now dischargeable is explicitly marked unchecked
  (FOLLOWUPS s7 says the same).

## 7. QuantumInfoBridge.lean:181-187 -- Part II docstring (FOLLOWUPS s3, line 172 item)
- Old: ended at "The proof depends only on standard Lean axioms ... NO sorryAx."
- New: appended a paragraph: since s919 the transfer is proved: `strongSubadditivity_axiom` in
  DensityOperator.lean (a theorem despite its name) applies `Sᵥₙ_strong_subadditivity` (which
  `qcmi_nonneg` repackages -- checked in .lake/packages/quantumInfo SSA.lean:1261-1265) through
  `toMState` / `vonNeumannEntropy_eq_Sᵥₙ`.

## 8. QuantumInfoBridge.lean:92 -- PLAIN body (one long line, kept one line)
- Old: "For now the guide is built in one direction only (the green arrow); the dashed return,
  the landmark-side version of that fact, is still being finished in a neighboring file."
- New: "The guide here runs in one direction only (the green arrow). The dashed return, the
  landmark-side version of that fact, was finished in session 919 in a neighboring file, which
  built its own, more general one-way guide and carried the grid-map proof back across it."
- Why: abstract SSA is proved in DensityOperator.lean (s919) via `toMState`, a one-way map.
  SVG, confidence and breaks unchanged (the dashed arrow still reads as "the return built later").
  The 2026-09-03 audit (U34__audit-004) said not to edit this PLAIN then, because it was then
  accurate; s919 made "still being finished" false.

## 9. QuantumInfoBridge.lean:15-17, 67-69, 86-88 -- the three "sorry'd" bridge claims
- Old: diffRationale "the key sorry is the isomorphism between finite-dim DensityOperator and
  MState"; Bridge-strategy bullet "Bridge theorems (sorry'd) connect the two when needed";
  NARRATIVE "with sorry'd isomorphism theorems connecting them when needed."
- New: the file has no sorry; `densityOperator_equiv_MState` is a one-way map; the SSA transfer
  (s919) goes through `toMState` in DensityOperator.lean, proved.
- Why: beyond the FOLLOWUPS list but in the same file and about the same bridge: these lines
  would contradict the refreshed status block. Facts from U34__audit-004 (grep: no sorry token
  in the file; the def is `DensityOperator (EuclideanSpace ℂ d) → MState d`), re-checked now
  (`grep -n sorry` = prose only).
- LEFT ALONE: the `densityOperator_equiv_MState` docstring (Part III, "there is a bijection ...
  The reverse direction sends ..."): a name-asserts-a-property defect predating s919;
  U34__audit-004 routes it to an L2 owner decision (rename or build the inverse).

## 10. BroadcastCircuit.lean:73-74 -- NARRATIVE (FOLLOWUPS s3)
- Old: "the chain routes entirely around the axiom-discharged strong subadditivity."
- New: "the chain routes entirely around strong subadditivity (axiom-discharged until session 919;
  now pure kernel)."

## 11. BroadcastCircuit.lean:461-466 -- pure-kernel guard comment (FOLLOWUPS s3)
- Old: "never touches the axiom-discharged `strongSubadditivity`: the marginals ..."
- New: "never touches `strongSubadditivity` (axiom-discharged until session 919; now pure kernel):
  the marginals ..." (rest rewrapped, wording unchanged).

## 12. ClassicalBroadcast.lean:419-423 -- pure-kernel guard comment (FOLLOWUPS s3)
- Old: "it routes AROUND the axiom-discharged `strongSubadditivity` (the entropy profile ...)"
- New: "it routes AROUND `strongSubadditivity`, axiom-discharged until session 919 and now pure
  kernel (the entropy profile ...)" (rest rewrapped, wording unchanged).

## 13. DiagonalEntropy.lean:504-506 -- pure-kernel guard comment (FOLLOWUPS s3)
- Old: "nothing here touches the axiom-discharged strongSubadditivity or any other PhysProof axiom."
- New: "nothing here touches strongSubadditivity (axiom-discharged until session 919; now pure
  kernel) or any PhysProof axiom." ("other" dropped: SSA is no longer an axiom.)

## 14. ObjectivityBound.lean:65-73 -- NARRATIVE (NOT in the FOLLOWUPS list; same pattern)
- Old: "the chain deliberately avoids the axiom-discharged strong subadditivity, taking ..."
- New: "the chain deliberately avoids strong subadditivity (then axiom-discharged; pure kernel since
  session 919), taking ..."; the rest of the paragraph rewrapped to <= 100 chars, wording unchanged.

## 15. ObjectivityBound.lean:222-229 -- `hAL` bullet in the Part III docstring (FOLLOWUPS s3)
- Old: "Taking it as a premise keeps this chain OFF the axiom-discharged `strongSubadditivity` and
  hence kernel-pure."
- New: taking it as a premise keeps the chain off `strongSubadditivity`, which kept it kernel-pure
  while that was axiom-discharged (until s919; now pure kernel). The same direction is now proved
  for actual DensityOperator marginals (`vonNeumannEntropy_triangle_ineq_one_way`, s919, added by
  this cluster, compiled pure-kernel in DensityOperatorCopy); whether the oracle-level premise can
  be discharged from it is stated as unchecked (FOLLOWUPS s7 says the same).

## 16. ObjectivityBound.lean:765-769 -- s841 pure-kernel guard comment (FOLLOWUPS s3)
- Old: "deliberately routes AROUND the axiom-discharged `strongSubadditivity` (the Araki-Lieb ...)"
- New: "deliberately routes AROUND `strongSubadditivity`, axiom-discharged until session 919 and now
  pure kernel (the Araki-Lieb ...)". The "design decision into a build invariant" sentence kept.

## 17. ObjectivitySharpness.lean:649-653 -- s845 pure-kernel guard comment (FOLLOWUPS s3)
- Old: "routes AROUND the axiom-discharged `strongSubadditivity` (the classical regime ...)"
- New: "routes AROUND `strongSubadditivity`, axiom-discharged until session 919 and now pure kernel
  (the classical regime ...)" (rest rewrapped, wording unchanged).

## 18. SynergyBroadcast.lean:388-391 -- pure-kernel guard comment (FOLLOWUPS s3)
- Old: "the chain routes AROUND the axiom-discharged `strongSubadditivity`, so every theorem ..."
- New: "the chain routes AROUND `strongSubadditivity` (axiom-discharged until session 919; now pure
  kernel), so every theorem ..."

## Checks on edits 6-18
- No added line contains a stray `/-` or `-/` beyond the closers that were already there.
- All added lines <= 100 chars except the QuantumInfoBridge PLAIN body, which was already one long
  line (metadata-style field).
- `QuantumInfoBridgeCopy.lean` (edited) vs `QuantumInfoBridgeBaseline.lean` (HEAD), same probe
  command: both rc 0, the same 3 pre-existing longLine warnings (PLAIN body, breaks, svg line).
- Other five files: comment-only edits outside declarations; not compiled (delimiter check only).

## Left alone (deliberately)
- QuantumInfoBridge `densityOperator_equiv_MState` docstring ("there is a bijection ... reverse
  direction"): pre-s919 name-asserts-a-property defect; U34__audit-004 routes it to an owner L2
  decision (rename or build the inverse).
- QuantumInfoBridge Part V "What This Unlocks" bullets: U34__audit-005, not s919 material.
- `subadditivity_from_strongSubadditivity` NOT renamed (owner decision; docstring fixed).
- Docs/papers/dashboard/.file-confidence-shards items in FOLLOWUPS s3: outside this cluster.

# Round 2 -- fixes for the adversarial review of edits 1-18

Line numbers are CURRENT-tree numbers after this round.

## R1. QuantumInfoBridge.lean:93-110 -- PLAIN text, breaks and SVG (review item, line 92)
- Problem: text said the return "was finished in session 919", but the SVG still drew it as a
  dashed amber arrow. docs/SVG-PROTOCOL.md uses a dashed seam for open work and amber for
  axiom_discharged. Item accepted.
- SVG: return line (46,52)->(35,52) now solid `var(--green)` (stroke-dasharray removed), with a green
  arrowhead polyline. The landmark-side fact circle (16,50) changed from an amber outline to filled
  green, matching the grid-side circle. Both ends of the return are now proved: `strongSubadditivity`
  closure = three kernel axioms (Copy.out, Copy2.out).
- Text: "(the green arrow) ... The dashed return" became "(the thick green arrow) ... The thin return
  arrow" (forward stroke-width 2.2, return 1.6), so the text and picture name the same shapes.
- breaks: appended "The solid return arrow is not an inverse of the guide: it carries one proved
  fact back through a second one-way map that lives in another file." Two solid arrows could read
  as an isomorphism, which this file does not have.
- confidence re-checked: kept at 70. With the picture matching the text and the new breaks
  sentence naming the two-arrows weakness, nothing justifies moving the number.

## R2. QuantumInfoBridge.lean:307-310 -- status block "principled" (review item, line 304)
- Old: "From session 204 to session 919 it was a principled named axiom (AXIOM-DISCHARGED, no sorry)."
- New: "... it was a named axiom (false as stated until the s797 repair that added `ρ_BC_eq`; see its
  docstring), and `strongSubadditivity` was AXIOM-DISCHARGED through it (no sorry)."
- Verified: commit aa887c059 ("s797: Bundle C -- three FALSE-AS-STATED axioms ...") added
  `ρ_BC_eq` after the ln 8 + ln 2 <= ln 4 countermodel. The DensityOperator docstring of
  `strongSubadditivity_axiom` records the same. Item accepted.

## R3. DensityOperator.lean:1264-1266, 1342-1346, 1437-1439 -- same "principled" defect
- The reviewer put these outside the cluster. DensityOperator.lean IS on this cluster's file
  list, so they were fixed here. All are comment or docstring edits.
- 1264: "This was a principled named axiom from session 204 to session 919" -> "This was a named
  axiom from session 204 to session 919 (false as stated until the s797 repair recorded below)".
  "same name and statement" kept: the docstring's own repair section says the statement text did
  not change in s797, only the structure it quantifies over.
- 1342: "(it was a principled axiom from session 204)" -> "(it was a named axiom from session 204,
  false as stated until the s797 `ρ_BC_eq` repair)". Paragraph rewrapped to <= 100 chars.
- 1437: guard-section comment "rested on the principled axiom strongSubadditivity_axiom" -> "rested
  on the named axiom strongSubadditivity_axiom (false as stated until the s797 `ρ_BC_eq` repair)".
  Only the comment changed. The guard lines are untouched.
- `grep principled` over the 8 cluster files now returns nothing.

## R4. ObjectivityBound.lean:225-231 -- hAL bullet dangling "which" (review item, line 225)
- Old: "keeps this chain OFF `strongSubadditivity`, which kept it kernel-pure while that was
  axiom-discharged (until session 919; now pure kernel)."
- New: "keeps this chain OFF `strongSubadditivity`; while that theorem was axiom-discharged (until
  session 919; now pure kernel), this is what kept the chain kernel-pure." The remaining sentences
  were rewrapped with the wording unchanged. Item accepted (the old sentence said the opposite).

## R5. QuantumInfoBridge.lean:16 -- YAML colon in diffRationale (review item, line 16)
- "no sorry: `densityOperator_equiv_MState` ..." -> "no sorry; `densityOperator_equiv_MState` ...".
- Verified: the extract-experiment-benchmark.py regex + yaml.safe_load now parses the header (it
  failed before this fix).

## R6. QuantumInfoBridge.lean:67-70 -- "Bridge theorems ... `toMState` was proved" (item, line 68)
- `toMState` is a `noncomputable def`. New: "Bridge maps connect the two when needed (none is
  sorry'd; in s919 `DensityOperator.lean` built the orthonormal-basis bridge `toMState` and proved
  its entropy and marginal lemmas, which carry strong subadditivity across)". Item accepted.

## R7. DensityOperator.lean new theorems -- mandate (review item, line 1366)
- No change. The item is answered: the first qd agent's task text explicitly authorized both
  declarations. Source: the workflow transcript
  ~/.claude/projects/-home-mischa-projects-PhysProof/fae2d896-3e92-4d93-8850-cae661f3a80a/
  subagents/workflows/wf_78b7366e-c51/agent-a87c734225180e46e.jsonl. It says: "(2) ADD, right
  after it, the genuine corollary ... a theorem named vonNeumannEntropy_subadditivity ... Also add
  the Araki-Lieb one-way triangle from the same file ONLY if it compiles unchanged. Add an
  assert_no_sorry and an assert_pure_kernel guard line for each new theorem ... and a #check line."
  The triangle compiled unchanged (edit-log entry 2 above), so both were in scope. That task text
  came from the orchestrator script, not from the user, so owner sign-off under FOLLOWUPS s6
  option (b) is still the orchestrator's call. The prose citing the triangle (ObjectivityBound hAL
  bullet; QuantumInfoBridge status block) must be dropped together with it if it is ever removed.

## R8. QuantumInfoBridge.lean:302 -- heading lost "was stale since s204" (review item, line 298)
- New: "### Strong Subadditivity Status *(prose refreshed s841 — was stale since s204; again
  s919)*". The suggested "...; refreshed again s919)*" makes the heading 101 chars, which would
  add a new longLine warning, so "again s919" is used (91 chars). Item accepted.

## R9. QuantumInfoBridge.lean:229-232 -- `densityOperator_equiv_MState` "ALL ... SSA" (item, line 227)
- Kept the "ALL" sentence and the bijection claim (owner-routed, U34__audit-004). Appended:
  "Since s919, SSA is transferred instead through the more general `toMState` in
  `DensityOperator.lean`; `densityOperator_equiv_MState` itself is one-way and covers
  `EuclideanSpace ℂ d` only." The map is named explicitly; the reviewer's "this map" could be read
  as `toMState`. Item accepted.

## Round-2 verification
- Same probe command as in round 1, on fresh copies of the current tree files:
  - `QuantumInfoBridgeCopy2.lean` -> `QuantumInfoBridgeCopy2.out`, rc 0: the same 3 longLine
    warnings as round 1 (PLAIN body, breaks, svg open tag; lines 93/95/96, which were 92/94/95
    before the +1 shift from R6).
  - `DensityOperatorCopy2.lean` (+ the same 4 `#print axioms`) -> `Copy2.out`, rc 0. Warnings
    are identical to `Copy.out` once positions are stripped (3). `strongSubadditivity`,
    `vonNeumannEntropy_subadditivity`, `vonNeumannEntropy_triangle_ineq_one_way` and
    `subadditivity_from_strongSubadditivity` all print [propext, Classical.choice, Quot.sound].
- ObjectivityBound.lean: a docstring-only rewording, with no comment delimiters added. Not compiled.
