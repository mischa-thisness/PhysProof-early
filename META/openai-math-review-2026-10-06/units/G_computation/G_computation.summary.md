# G_computation: summary (48 families)

**Bottom line.** None of these results proves or disproves P vs NP. The p-vs-np paper's argument, and the 24 claims in `PvsNPCompiled.lean`, depend on no derandomization, PCP/UGC or circuit-lower-bound result. What matters to PhysProof is OAI's **infrastructure**. Several families build machine-level complexity theory on the **same Mathlib `Turing.TM2ComputableInPolyTime` / `FinTM2` model** that `PhysProof/Foundations/Complexity/PolyTime.lean` uses. Separately, one cross-cluster result is LEAN-CERTIFIED and makes a permanent-sorry docstring stale.

## Cross-cluster lead (family 235, owned by another reviewer): ranked first

- **The OAI claim is LEAN-CERTIFIED.** `FixedClauseThreshold.main`: for every k ≥ 3 there is a positive threshold α_k with sat-probability → 1 below it and → 0 above it. `SATComputability.main` adds that α_3 is a computable real. The model is "proper" clauses: k *distinct* variables with fair signs, clauses drawn with replacement. That is PhysProof's "model D". Solution: `OAI/Probability/RandomSAT/` (15 files, ~4.8k lines). Carenini's ECCC TR26-229 is credited with priority.
- **Stale if the OAI claim stands, for existence (not value):**
  - `PvsNPCompiled.lean:180`, `:241`, `:582-586`, `:721-724`: "for k = 3 the existence of a constant is open".
  - `RandomSAT.lean:181`: "the k = 3 threshold remains open".
  - `Papers/p-vs-np/index.html:422`: C17, "Ding, Sly and Sun prove the limit for k ≥ k0 and k = 3 is open".
  - Also `index.html:133` and `:292`.
  - `RandomSAT.lean:11` and `:37` ("exact threshold is open") stay true if read as the *value*.
- **The permanent sorry is not directly discharged.** `three_sat_threshold_constant_open` (`PvsNPCompiled.lean:738`) is stated for **model W** (`RandomSAT.satProb`: three independent literals, so repeats and tautologies are allowed). Its own CANDOR (`:727-730`) says a model W ⇄ model D bridge is needed. OAI's `Replacement.lean` (comparing a shorter clause with blocks of proper clauses) may help, but is unverified for this purpose.
- **Action (L2, paper revision).** Re-label C17 from openProblem to a cited/LEAN-CERTIFIED theorem for model D. Then restate the residual open item as the model bridge, or port the module plus the bridge.

## T1-ACTIONABLE (ranked)

1. **102: machine-level Cook–Levin on Mathlib TM2 (port).**
   - What exists: `OAI/Computability/DirectedFeedback/CookLevin/{NPTableau,PolynomialMachine}.lean` (~2.05k lines) plus `DirectedFeedback/Main.lean`. Its `canonicalFormula_correct : (canonicalFormula V input).Satisfiable ↔ V.Accepts input` covers every TM2-polytime NP verifier, with FinalCNF* machines doing the timing. Kernel-checked inside the certified `DirectedFeedback.main`.
   - Stale text: `Papers/p-vs-np/index.html:440` says "the mechanisations that exist are in other proof assistants".
   - Action: build the queued `Complexity/CookLevin.lean` (`PvsNPCompiled.lean:504-508`, planned at "~8k lines on Balbach's model") as a port instead. That moves C4, and with a 3SAT gadget C5, toward provenInHouse.
   - Gaps:
     - Toolchain: v4.34.1 → v4.30.0-rc1.
     - OAI's NP needs **finite work alphabets** and pairBits framing (unary(|x|)++x++w, |w| ≤ p). PhysProof's `InP`/`InNP` (`PolyTime.lean:277-298`) has no finite-alphabet clause and uses x ++ u with |u| = p(|x|) exactly. A bridge lemma is needed.
   - Autonomy: L2 (propose).
2. **125: closure of P under composition.**
   - What exists: `OAI/Combinatorics/KMedian/Hardness/Composition.lean:692 FinitePolyTime.comp` (one 707-line file over Mathlib TM2 and List Bool encodings). It plays the role of Mathlib's `proof_wanted TM2ComputableInPolyTime.comp`, for finite-alphabet machines.
   - Action: port it to address the composition half of C7 (`PvsNPCompiled.lean:524-529`, outOfScope; `PolyTime.lean:100-102`).
   - Gaps: same finite-alphabet mismatch; complement closure is not provided.
   - Autonomy: L2.
3. **242: r.e. sets to register machines, and MRDP (single-fold).**
   - What exists: LEAN-CERTIFIED `SingleFold.main`: every Mathlib-`REPred` S ⊆ ℕ^n has a Diophantine representation with a unique witness. Mathlib's `Dioph.lean` stops at `pow_dioph`. Inside the proof, `RecursiveEnumeration.lean:143 exists_counter` shows every REPred predicate is the halting set of an inc/test/halt Minsky machine, built through PartrecToTM2.
   - Action: port `exists_counter` (~1–2k lines: TuringSimulation, MacroMachine, RecursiveEnumeration, plus the semantic part of CounterMachine). That turns the prose at `ItFromBit/TuringComplete.lean:80-82` ("register machines… equivalent to Turing machines") into a theorem. PhysProof's `RMInstruction` (`RegisterMachine.lean:134-138`) is the same instruction family.
   - **Real gap:** PhysProof's BF simulation is bounded: registers < 256 (`rmTraceSmall`, `RegisterMachine.lean:203-217`) and ≤ 256 instructions (`TuringComplete.lean:4430-4443`). Composing it with `exists_counter` still does not give unbounded BF universality.
   - Bearing on the open sorry `self_verification_chain` (`Metatheory/Soundness.lean:562`): its closure plan needs "RM simulation correctness". `exists_counter` covers only the halting form and is a partial ingredient, not a discharge.
   - Also: a "single-needle haystack" specimen for the s902/p-vs-np asymmetry. The ≤1-solution undecidability corollary is manuscript-only.
   - Autonomy: L2.

## T2-SUBSTANTIVE

- **118 (bin packing).** LEAN-CERTIFIED `(∃ c, AbsoluteAdditiveAlgorithm c) ↔ PEqualsNP` on finite-alphabet TM2 classes, plus NP-hardness for every NP language and search-to-decision under P = NP. A second copy of the Cook–Levin and composition stack. No PhysProof claim is stale.

## Answers to the key questions

- **(1) Stale or superseded statements.**
  - Only the 235 lead above (LEAN-CERTIFIED) and `index.html:440` under 102 (LEAN-CERTIFIED, as a dependency).
  - Mildly dated: `index.html:206` calls Williams 2025 "the newest structural result". Family 137's T^{2/5}-space simulation (MANUSCRIPT-CLAIM) covers one-writable-tape machines only, so the multitape statement stays accurate.
  - No PhysProof text mentions UGC, PCP, BPL/RL, ω, Schönhage–Strassen, Weisfeiler–Leman, Hilbert's tenth problem, Turing degrees, PTS normalization or Boone–Higman. Every grep hit was a substring false positive.
- **(2) Dependencies of the paper and register.** None on these results. The barriers are cited in prose (`index.html:215-223`), and Williams' ACC result and GCT appear only as citations. C4, C5 and C7 could be upgraded through the ports above. C17 is hit by 235.
- **(3) Reusable OAI infrastructure** (all on Mathlib TM2 unless noted):
  - Cook–Levin: DirectedFeedback/CookLevin and Main; KMedian/CookLevin (26 files); BinPacking/CookLevin.
  - Composition: `KMedian/Hardness/Composition.lean`; `Superstring/Encoding.lean` (`RunsInPolyTime.comp`).
  - P and NP classes: `KMedian/Hardness/{Model,Classes}.lean` (`P_subset_NP`).
  - Machine-level 3SAT over List Bool: the UniqueGamesTheorem challenge. Like PhysProof's model W, it allows repeated literals.
  - Partrec to counter machines: `SingleFold/RecursiveEnumeration.lean`.
  - Bespoke models: logspace with coin tape (`Computability/Logspace/Deterministic.lean`); a universal one-tape machine with diagonalization (`WeisfeilerLeman/{Universal,Diagonal}.lean`, the only Lean hierarchy-style argument here; compare `index.html:202-204,400`).
  - Degree theory on Mathlib `TuringReducible` (DegreeRigidity, 975 files; not needed).
  - Cross-cluster: `MathematicalPhysics/ContinuumCoulomb` (151 files on TM2ComputableInPolyTime; QMA-hardness, family 275).
- **Other cross-cluster lead.** 142 (deterministic factoring over F_p) depends on family 029's claimed GRH-free Hecke zero-free theorem. That belongs to the Riemann-pillar reviewer.

## T3-CONTEXT (one line each)

- 004 Hilbert's tenth over ℚ: a natural undecidability analogue to the Cubitt story; manuscript-only, no Lean.
- 103 L = RL = BPL: no PhysProof dependency; `index.html:258` mentions BPP only. Lean has definitions and easy inclusions only.
- 108 cubic perm-vs-det bound: could be cited in the p-vs-np barriers section (`index.html:223`).
- 112 depth-3 circuit lower bound: Lean-certified; could be cited where the paper notes circuits are undefined in PhysProof (`index.html:215`).
- 133 Weisfeiler–Leman: a Lean diagonalization giving unconditional lower bounds, a citation for the time-hierarchy passage.
- 137 T^{2/5} one-tape space: see the dated wording at `index.html:206`.
- 138 Subset Sum 2^{0.49n}: optional footnote. Nothing claims brute force is optimal.
- 141 ETR ∈ CH: no effect on the `finite_lattice_gap_decidable_axiom` retirement path (`SpectralGapUndecidability.lean:1175-1215`).
- 245 PTS weak ⇒ strong normalization: Lean's type theory is not a PTS (VExpr cites Coquand–Abel); no transfer.

## T4-NONE

104, 105, 106, 107 (ω ≤ 9/4: LEAN-CERTIFIED and spectacular, but no PhysProof link), 109, 110, 111, 113 (no dimer module), 114, 115, 116, 117, 120, 121, 122, 124, 126, 127, 128, 129, 130 (subsequential Lean only), 131, 132, 134, 135, 136, 139, 140, 142, 206, 240, 241, 243, 244, 250.
