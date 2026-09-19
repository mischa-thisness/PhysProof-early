# Census unit QuantumInfoBridge — session 905 (relaunch)

Structure: `InformationMassGap` at PhysProof/Bridge/QuantumInfoBridge.lean:200 (3 binder sites, 1 file)

## Pre-attempt check (done, re-verified on resume)
- Binder sites read: `InformationMassGap.correlationBound` (def), `correlationBound_pos`, `correlationBound_decreasing` — all take `(img : InformationMassGap)`, use only `gap_pos` and `prefactor_nn`.
- Fields: gap : ℝ, gap_pos : 0 < gap, decayRate : ℝ := gap (default), prefactor : ℝ, prefactor_nn : 0 ≤ prefactor.
- No anonymous `⟨…⟩` / `.mk` witness anywhere in the tree (grep over all .lean outside .lake: the name occurs ONLY in this file; this file has none).
- Not Prop-valued → witness is a named `noncomputable def` + `_nonempty` theorem.
- Structure is obviously inhabited (gap := 1, prefactor := 1); not the S6 pattern.

## Edit (done, worktree wf_6ddbca53-50a-3)
- Added imports Mathlib.Util.AssertNoSorry + PhysProof.Util.AssertPureKernel.
- Added `trivialInformationMassGap : InformationMassGap` (gap := 1, prefactor := 1, decayRate default) right after the structure,
  `informationMassGap_nonempty`, `assert_no_sorry`, `assert_pure_kernel`, a concrete `example` (bound = exp(-r)), #checks.
- Temporary `#print axioms` lines in the #check block — REMOVE after reading.

DONE: pre-attempt check; cache set up; edit written
NEXT: build PhysProof.Bridge.QuantumInfoBridge; read axioms; remove #print; census re-run; write diff; touch .done
