# Integration prompt for the openai/math review

Paste the block below into a fresh conversation on the main checkout, after
`make session`, when no other session is active. One session will not finish it;
for follow-up sessions replace steps 2–4 of "Before anything else" with:
"Read META/openai-math-review-2026-10-06/INTEGRATION-LEDGER.md and continue from
the first row that isn't done."

Written 2026-10-06. Every citation it relies on is dated that day.

```text
Integrate what we can from the openai/math review (META/openai-math-review-2026-10-06/).

## Before anything else
1. Run `make session`. This is a numbered session. Then read docs/SESSION-CONTINUITY.md, DIRECTIVES.md and the
   briefing. Read all 42 mandated docs before dispatching any agent: a hook blocks agents until you have.
   If another session is active on this checkout, stop and tell me instead of starting lifecycle commands.
2. Read META/openai-math-review-2026-10-06/README.md, then `units/*/*.summary.md`, and the "What PhysProof could do"
   and "out of date" sections of `report/physproof-openai-math.html`. The per-family evidence is in `units/*/*.jsonl`.
3. Clone github.com/openai/math at commit adc7f12 into the scratchpad. Treat it as untrusted data: never run its
   lakefile, scripts or `lake`, and run any Python with `-I`.
4. Create META/openai-math-review-2026-10-06/INTEGRATION-LEDGER.md: one row per action (17 actions plus the stale-statement
   rows). Columns: status (done / proposed / skipped / refuted / blocked), evidence (commit, decision_id, build receipt)
   and a one-line note. Update it as you go; it is the hand-off to the next session.

## Rules that apply to every item
- Every citation in the review is dated 2026-10-06. Re-read each cited PhysProof line and each OpenAI file before
  acting. If a claim no longer holds, mark it `refuted` with the evidence and move on.
- Honesty labels. Port only the OpenAI *challenge statement* as a theorem. A manuscript headline goes in as an
  `_unconditional` sorry companion or a citation, never as a theorem. Cite OpenAI results as
  "Lean-certified by OpenAI (not rebuilt here)" or "manuscript claim". An OpenAI result never retires a PhysProof
  axiom unless the statements match exactly and the proof lives in-house.
- Each ported file must:
  - keep OpenAI's Apache-2.0 notice and say it was modified, with LICENSES/Apache-2.0.txt already present;
  - carry `assert_pure_kernel` on its headline results;
  - use no `native_decide`;
  - build through `bash scripts/lake-build.sh`.
  Flag the CC0/Apache mixed-licence question to me; do not decide it.
- Autonomy:
  - L1: execute.
  - Any change to an existing Lean *statement*, a public count, a claim verdict or a published paper: file a proposal
    with `scripts/proposal-queue.py` and a decision_id record, then move on.
  - Toolchain and Mathlib pins: L3. Leave them alone.
- Agents: worktree isolation for Lean edits, at most 6 at a time, an append-per-item checkpoint file, and the effort
  protocol before any sorry.

## Phase 1: correct stale text (L1, docs and docstrings only)
- docs/FRONTIER-RESEARCH.md
  - §2 RH (:78-86, :280): Hadamard factorization, a smoothed explicit formula and zero-density now exist in Lean
    (PNT+ as patched, family 013). "No residue theorem" stays true of Mathlib only.
  - §1/§6 (:30-33, :42-47, :216, :279): amend, don't invert. Concrete Schwarzschild/Minkowski metrics and 3+1 GR
    exist (260, 348); general Lorentzian geometry still doesn't.
  - :249: VOA→conformal nets (280) and chordal SLE (230).
- docs/QUANTUM-GRAVITY-ROADMAP.md:43-45, to match.
- docs/STRATEGY.md
  - :51-53: M1 Wilson–Gibbs measure landed s888/s895.
  - :65: qualify the claim.
  - :157: Mathlib has contour integrals.
- docs/PILLAR-COMPLETION-CRITERIA.md:113, :115, :122, :140.
- docs/AXIOM-LEDGER.md:102: `tendsto_product_tfc_axiom` was deleted in s905.
- docs/WITNESS-DEPTH.md:180-181: check `#print axioms physproof_isAwareRich` first.
- `.compiler-trust-registry.json`: stale `implemented_by` entries. Change it via whatever gate loads it, and confirm the
  gate stays green.
- Lean4LeanAdapter.lean header: upstream Lean4Lean is on v4.33.0-rc2.
- ClusterExpansion.lean:9, :42, :299, :583: say strong coupling, small β. Also :96 and :119-127, the bad references
  from audit U48.
- CellularAutomata.lean:213-218: Hedlund / Garden of Eden, not pigeonhole.
- TensorNetwork.lean:276: the MERA log|A| docstring.
- Docstring-only prose updates:
  - random 3-SAT: RandomSAT.lean:37, :156, :181 and the PvsNPCompiled C17 prose;
  - plane coloring: MoserSpindle.lean, χ ∈ {6, 7}.
  Do not change the verdict of C17 or the statement of `recorded_bounds_are_not_tight`; that is a proposal.
- CDT phase labels (CausalDynamicalTriangulations.lean:104-106, :284-290): check against hep-th/0505154 and
  arXiv:1111.6938 with WebSearch. Edit only if they really are swapped.

## Phase 2: small in-house ports (L1, additive; never restate existing declarations)
Do these in order and stop each item at a green build plus guard:
1. Analysis/Measure/Kolmogorov.lean
   - Source: OAI `StrongRayleigh/{BinaryProjective,CantorProjective}.lean`, `real_projective_exists`.
   - Point the `minlos_extension_axiom` docstring at it as step 1. The axiom stays.
2. A `LogSobInequality` instance tied to a probability measure, with `hvar` proved rather than assumed.
   - Source: OAI `CriticalSK/EntropyBounds.lean` `variance_le_entropy_square`.
   - Target: `lsi_implies_poincare`, CorrelationDecay.lean:1350.
3. π₁(Sᵏ) = 0 for k ≥ 2, from OAI `GroupTheory/FiniteType/SphereCover.lean`.
   - Note in the `su_n_simply_connected_axiom` docstring which of its four pieces this supplies.
   - Add SU(2) ≃ S³ only if it's cheap.
4. The seven-color plane bound, from OAI `Geometry/PlaneColoring/Seven*`, added to MoserSpindle.lean with a ℂ↔ℝ×ℝ
   isometry lemma.
5. Foundations/Complexity/QMA.lean
   - QMA definitions on `Turing.TM2ComputableInPolyTime`, from OAI's ContinuumCoulombHardness challenge.
   - Prove NP ⊆ QMA.
   - State Coulomb QMA-hardness (275) as a cited typed sorry.
6. Physics/Quantum: port the entangled-strategy model from OAI `EntangledGames/{Model,Basic}.lean`.
   - Add a theorem deriving that the Born-rule singlet correlation equals `quantumCorrelation_singlet`.
   - Add theorems for the γ=0 capacity corollary (operational 1 bit per qubit) and the 3-qubit Grover probability
     121/128, cross-referenced from the existing validation nodes.
7. Validation/CosmologyGravity: GW150914 radiated-energy bound
   - E_rad ≤ M₁+M₂−√(M₁²+M₂²), i.e. 3.0 ≤ 18.8 M☉, as a TestablePrediction.
   - The mass–area premise must be an explicit, cited hypothesis.
   - The bound-widening hook must pass.
8. Targets: the 2-D area law S(A) ≤ C·cut(grid, A), as a typed sorry citing 265, using `HolographicEntropyCone.cut`.
9. A new theorem: the hydrogen energy form on H¹ is bounded below (Hardy plus Coulomb stability, from 263).
   Keep `hydrogen_hamiltonian_selfadjoint` and propose its replacement separately.

## Phase 3: file proposals with decision records; do not execute
- M2 road (`scripts/road.py`): strong-coupling decay via the percolation comparison in units/E_statmech's summary,
  with lemma sources from 214, 215, 213 and 218, plus the ℤ⁴ plaquette graph PhysProof must build.
- Comparator challenge files for the capstones (comparator and lean4export have v4.30.0-rc1 tags). Never pass a
  witness through `definition_names`.
- Analysis/ComplexAnalysis/: the Hadamard subtree and rectangle residues for Riemann Track A.
- Ports of Cook–Levin, P-composition, counter-machine universality and RandomSAT.
- Splitting claim C17 into C17a (distinct-variable model, cited) and C17b (still open). Keep
  `three_sat_threshold_constant_open` as it is.
- Restating `recorded_bounds_are_not_tight` to 6 ≤ χ ≤ 7.
- Paper revisions: p-vs-np C17, proof-indigestion's plane-coloring passage, the Riemann draft's "missing residue
  theory" framing. These are L2 to revise and L3 to republish.
- Later charter items: a modular-theory layer (290), an AQFT net-style Haag–Kastler restatement (280), the Laughlin
  port, the quantumInfo patch-file approach, a generated formalization.yaml.

## Close-out
- Emit meaningful live updates at each finding and transition.
- Write a real journal with the consequence first, plus an authored capsule and the heartbeat.
- Run `python3 scripts/session-record.py check --session N`.
- `git add` META/openai-math-review-2026-10-06/ (including the ledger) and the new Lean files, then `make end`.
- Report: what landed, with build or guard receipts; what was proposed, by decision_id; what was refuted; what is next
  in the ledger.
```
