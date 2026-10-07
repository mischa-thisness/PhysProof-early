# s920 wall re-verify: uv_stability

Target: `PhysProof.Constructive.uv_stability`,
PhysProof/Physics/QFT/Constructive/RenormalizationGroup.lean:403 (sorry at :411,
`DO NOT CLOSE` at :412).

## F0 (reading, no compile): the source is unchanged since the s852/s856 verdicts
- `git log` on RenormalizationGroup.lean / RenormalizationGroupStatementAudit.lean /
  .refused-escapes.json: last touches are s904 (e582f9318, registry notes refreshed) and
  s905 (9824fb572, added `oneLoopCouplingRecursion` witness; statement untouched).
  s919 (e844da3bc) did not touch either file. No working-tree diff under Constructive/.
- Statement (live): `∀ N, 2 ≤ N → BalabanStructuralPackage 4 N → ∃ g₀ > 0, ∀ g, 0<g → g<g₀ →
  ∃ rg_steps : ℕ → RGStep 4, (rg_steps 0).coupling_in = g ∧ chain ∧ strict decrease`.
  Conclusion mentions neither N nor the package.
- Definitions mentioned, transitively: `RGStep d` = {blocking : BlockSpinTransformation d,
  coupling_in, coupling_out : ℝ, flow : coupling_out = blocking.effectiveCoupling coupling_in};
  `BlockSpinTransformation d` = {blockFactor : ℕ, 0<blockFactor, effectiveCoupling : ℝ → ℝ
  (FREE field), positivity on positives}. `BalabanStructuralPackage d N` = three OPAQUE Props
  (`BalabanPolymerRepresentation`, `BalabanOscillationBound`, `BalabanLargeFieldSuppression`).
  No `Classical.choose` anywhere in the statement (not a choice-dependence wall).
- No module defines a block-spin / RG map: grep for blockspin|RGMap|effectiveAction hits
  only prose (MassGapFromLattice, ConstructiveProofChain, MathLibDebt) and the two RG files.
  No other file uses BalabanStructuralPackage or its fields; nothing consumes uv_stability.
- Registry (.refused-escapes.json): entry present, shape `geometric-coupling-sequence`,
  refused_since 852, source_comment_line 412 (= the live `DO NOT CLOSE` line), reverified 904;
  the s904 stale-prose side finding (rate-clause recommendation) is FIXED — the note now says
  "REJECTED at s856; no repair is currently proposed".
- .sorry-db: status open, tag statement-bug, 27 attempts; `strategy` field is a truncated
  stale fragment ("This is Balaban's main result, summarized as:"); blocked_by
  [cluster_expansion, thermo_limit] names the road, not the actual blocker (a defined RG map).
- Memory project_uv_stability_statement_bug (s852) is STALE on the repair: it says
  "Repair = rate-bound clause ... prop-2026-08-19-003, awaiting Mischa"; s856 executed that
  clause against itself and REJECTED it (rate_bounded_conclusion_still_gameable).

## F1 (compiled: uv_wall_check.lean, exit 0) — live statement ↔ True, provable as stated
`uv_wall_check.out`: every claimed theorem closes on [propext, Classical.choice, Quot.sound],
no sorryAx; `uv_stability` itself still shows sorryAx (control).
- `live_type_transcribed` (rfl against `type_of% @uv_stability`): live type is exactly
  `∀ N, 2 ≤ N → BalabanStructuralPackage 4 N → UVConcl`, UVConcl a closed Prop.
- `uv_live_iff_true` / `uv_concl_iff_true`: EXACT CHARACTERISATION live statement ↔ True.
- `uv_stability_provable_as_stated : type_of% @uv_stability` — self-contained proof, the
  three binders unused; `uv_stability_provable_via_audit` — same via the registered s852
  term `RenormalizationGroupStatementAudit.uv_stability_conclusion_is_gameable` (still
  pure-kernel, still builds).
- This proves only the DEGENERATE reading. Do not land: it is exactly the registered
  refused escape.

## F2 (compiled) — the RGStep / BlockSpin layer contributes only positivity preservation
- `inner_iff_seqForm g`: (∃ rg_steps : ℕ → RGStep 4, start g ∧ chain ∧ strict decrease) ↔
  (∃ s : ℕ → ℝ, s 0 = g ∧ ∀k, s(k+1) < s k ∧ ∀k, 0 < s k → 0 < s(k+1)). (← direction uses a
  per-step map `x ↦ if x = s k then s(k+1) else x`; each RGStep has its OWN blocking, so the
  steps need not even iterate one map.)
- `seqForm_all` / `inner_all`: the inner existential holds for EVERY real g (g/2^k for g>0,
  g−k for g≤0). So `g₀`, `0 < g` and `g < g₀` are all slack, not just the package.
- Degeneracy class (s919 vocabulary): stub objects — `effectiveCoupling` is a free function
  field and `blockFactor` is never read; the existential ranges over them.

## F3 (compiled) — hypotheses opaque and unused; not VACUOUS, not CHOICE_DEPENDENT
- `#print`: the three package fields are `opaque … : ℕ → ℕ → Prop`; a `fail_if_success`
  block confirms trivial/rfl/decide/simp/⟨⟩ cannot inhabit any of them at (4,2). Their
  inhabitability is undetermined in-kernel, which is immaterial: the conclusion is proved
  without them. No Classical.choose in the statement.

## F4 (compiled) — what gives the statement content: pinning, not clauses
- `Pinned B := ∃ g₀>0, ∀ g∈(0,g₀), ∀ k, B.eC^[k+1] g < B.eC^[k] g` (flow = iterate of ONE map).
  `pinned_id_false : ¬ Pinned idBlockSpin` and `pinned_halving_true` — so for a FIXED map the
  claim is falsifiable both ways; but `exists_pinned : ∃ B, Pinned B` is trivial again. The
  map must be a DEFINED Wilson-action block-spin map (none exists in the tree), and the
  package fields must be predicates ABOUT that map (today they are indexed only by (d,N), so
  they cannot constrain any flow even once given content).

## F5 — registration accuracy
- .refused-escapes.json entry: ACCURATE and current (line 412, shape, s856 rejection noted).
- In-file NOTE (s852/s856) at :412–:440: accurate.
- STALE prose: (a) `BalabanStructuralPackage` docstring "uv_stability becomes conditional but
  honest: IF these three Balaban ingredients hold, THEN UV stability follows" — the
  ingredients are unused and cannot reach the conclusion; (b) the uv_stability DIFFICULTY
  note "Hard (~200 lines) once the bsp ingredients carry real content" — giving the package
  content changes nothing, since the conclusion is ↔ True regardless (F1) and the fields are
  not indexed by any map (F4); (c) .sorry-db `strategy` is a truncated fragment and
  `blocked_by` names the road, not the blocker; (d) memory project_uv_stability_statement_bug
  still names the rejected rate-clause repair as pending.
