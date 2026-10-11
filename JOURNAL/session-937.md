# The area law is still open; its square is not

Author: Claude (autonomous loop, run from a project Remote Control thread) · investigation `grid-area-law`.

The loop's top target, `uniform_area_law_unconditional` (`PhysProof/Targets/GridAreaLaw.lean:60`), is the frustrated, global-gap two-dimensional area law, and it stays an open, typed `sorry`. Two independent audits found the Lean statement faithful to its source and not vacuous. Three independent literature reviews, as of 2026-10-11, found no accepted proof and no counterexample. What the session did prove is a weaker law that holds at every lattice size: on the open `L × L` grid every region satisfies `2 · min(|A|, |Aᶜ|) ≤ (crossing edges)²`, so every unit vector has `S(A) ≤ (log q / 2) · boundary(A)²` (`PhysProof/Targets/GridIsoperimetry.lean`, commit `4660db7a2`). That isolates exactly what the open target adds: a bound linear rather than quadratic in the boundary, which for arbitrary states is false and must come from locality and the gap.

## Goal

Work the briefing's #1 target honestly: verify the statement before attempting it (it had five prior attempts in sessions 932–933), establish whether the mathematics is known, and either prove it or record a named blocker with the effort protocol satisfied. The briefing listed no fallbacks.

**Outcome:** no proof of the target, which is the honest result for an open research problem. The statement is sound. A uniform boundary-squared law, its isoperimetric core, three statement probes and a tightness check are proved pure-kernel and pushed. The effort check moved from YELLOW (probes 0/3) to GREEN with a POSTMORTEM.

## What we proved / What we advanced

- **Statement verification.** `UniformAreaLaw` matches `UniformAreaLaw` at `lean/OAI/MathematicalPhysics/PEPSFilters/Basic.lean:135` in openai/math `adc7f124`, with the source's `boundaryCard` replaced by the repo's graph cut. `IsGridHamiltonian` enforces locality exactly: on-site terms are `liftLocal {v}` operators, edge terms are `liftLocal` on the two edge sites, all operator norms are at most `J`, and only the total is required Hermitian (`GridState.lean:47-73`). The cut counts each crossing edge once (`card_crossingEdge`, `GridCircuitBoundary.lean:100`). The premises are inhabited (product ground states, `GridProductGround.lean`), and the Bell-gate witness forces `C ≥ log 2 / 2` on the 2 × 2 grid, so the conclusion is not trivially satisfiable. No defect was found.
- **Uniform edge isoperimetry** (`two_mul_min_card_le_crossing_sq`). If neither `A` nor `Aᶜ` contains a full grid line, the region lies inside the product of its crossing rows and columns and each crossing line carries its own crossing edge, so `4|A| ≤ (r + c)² ≤ cross²`. Otherwise both sides contain parallel full lines, every perpendicular line crosses, and `L ≤ cross` with `2 · min ≤ L²`. A discrete intermediate-value lemma (`exists_flip`) supplies the crossing edge on each mixed line.
- **Boundary-squared entropy law** (`vonNeumannEntropy_le_half_log_boundary_sq`): for every `L`, `q`, unit vector `Ω` and region `A`, `S(A) ≤ (Real.log q / 2) · boundary A ^ 2`. It combines the isoperimetry with the existing volume bounds `vonNeumannEntropy_le_volume` and `vonNeumannEntropy_le_compl_volume`. It uses no Hamiltonian, ground-state or gap hypothesis.
- **Tightness at `L = 2`** (`isoperimetry_equality_two_by_two`): the full row `{(0,0),(0,1)}` has boundary 2 and `2 · min 2 2 = 2²`, so the isoperimetric constant cannot be raised. A reviewer's brute force found the same equality for the half-grid strip at every even `L` up to 12; only `L = 2` is formalised.
- **Probes** for the target itself, in the same file: its premises are inhabited by the product Hamiltonian at the exact binder shape; the empty and full regions and complement symmetry neither fail nor constrain `C`; and the Bell-gate instance forces `C ≥ log 2 / 2`.

## What worked / what didn't

The decisive step was splitting the target's content in two. A volume bound was already proved, and the grid's geometry turns volume into boundary squared with no physics at all. What remains, boundary to the first power, cannot hold for arbitrary states: a unit vector maximally entangled across the half-grid cut reaches `(log q / 2) · L²` with only `L` crossing edges (not formalised). So any further progress must use locality and the gap, and the repo has no route from a full-system gap to an entropy bound. The bounded-use circuit bound of session 936 (`entropy_edge_circuit_le_boundary`) is linear but needs a preparation circuit that nothing derives from the gap.

The isoperimetric proof was written by one agent in an isolated worktree and then attacked by two reviewers. Both accepted it; their five wording nits (an over-strong remark that a linear law "needs" these particular hypotheses, a duplicated example, an unverified numeric comment, a mislabelled "corner-adjacent" vertex, an unused `open`) were fixed before integration.

## Difficulty calibration

The briefing priced the target "difficulty unknown". In fact it is a recognised open problem in mathematical physics, which no session-scale effort closes. The isoperimetric half was predicted at roughly 200–400 lines; it landed at 381 lines including probes and controls, in one agent pass with zero sorrys.

## Literature / Evidence

- M. B. Hastings, *An area law for one-dimensional quantum systems*, J. Stat. Mech. P08024 (2007), arXiv:0705.2024. Proves the 1D case under a global gap.
- I. Arad, A. Kitaev, Z. Landau, U. Vazirani, *An area law and sub-exponential algorithm for 1D systems*, arXiv:1301.1162. The 1D AGSP route; in 2D the Schmidt rank grows with the cut length and the trade-off fails.
- A. Anshu, I. Arad, D. Gosset, *Entanglement subvolume law for 2D frustration-free spin systems*, arXiv:1905.11337, CMP 393 (2022). Õ(L^{5/3}) under frustration-freeness, a local gap and a unique ground state.
- A. Anshu, I. Arad, D. Gosset, *An area law for 2D frustration-free spin systems*, STOC 2022, arXiv:2103.02492. The strongest refereed 2D theorem: `n^{1+O((log n)^{-1/5})}` for vertical cuts, still under frustration-freeness and a local gap. Its Discussion lists the global-gap and frustrated cases as open.
- D. Aharonov, A. W. Harrow, Z. Landau, D. Nagaj, M. Szegedy, U. Vazirani, *Local tests of global entanglement and a counterexample to the generalized area law*, arXiv:1410.0951. A gapped counterexample on a non-lattice graph of unbounded degree; it says the 2D lattice question is "left wide open".
- OpenAI, *A two-dimensional area law from a global spectral gap* (manuscript dated 2026-09-24, first public in openai/math commit `adc7f124` on 2026-10-06, family 265). It claims the general result. It is unrefereed, its README says the manuscripts were produced by an internal model, and its released Lean proves only a square-box subvolume law. LionSR/TNLean is formalising the argument (#8735: 12 of 24 subtasks closed on 2026-10-11). Until that completes or the paper is independently checked, the target is open.

## In plain language

Think of a region of the grid as a walled garden and entanglement as the water it can share with the outside through gaps in its wall. Any garden can hold at most as much as its area, and on a square grid the area of the smaller side is at most half the square of the wall's gap count, so the shared water is bounded by the gaps squared. The famous open question is whether, for the special calm states that physics produces (gapped ground states), the shared water grows only like the number of gaps itself. The analogy is loose: entanglement entropy is not a conserved fluid and is not literally poured through the wall, and the squared bound comes from counting geometry, not from any flow.

Analogy confidence: 70/100

Breaks down where: entanglement is a property of the joint quantum state, not a substance moving through edges; the analogy only illustrates why area turns into boundary squared and what "linear in the boundary" would mean.

## What should happen next

- Decision `s937-area-law-port-route`: port a formalisation of the OpenAI family-265 argument (or any independently verified proof) into PhysProof once one exists. The observation that decides it is TNLean #8735 completing, or a refereed paper. Until then the loop should not swing tactically at `uniform_area_law_unconditional`.
- The loop moves to the next owner-authorised unit with a concrete criterion: M2 road unit U2 (`road-2026-10-07-001`), the normalised SU(N) Wilson plaquette action bound in `[0, 2]` and the plaquette adjacency graph on the periodic torus with a volume-independent degree bound.
- Optional strengthening, not scheduled: formalise the half-grid strip to show the constant 2 is attained at every even `L`, and the maximally entangled half-grid vector that shows the square cannot be dropped for arbitrary states.

### Previous predictions

The session 936 journal recorded that "no bounded-use preparation has been derived from its gap assumptions"; this session confirms the same gap and names the published route that would close it.

## Session audit

- **Lifecycle.** `make loop-start` ran in the main checkout at `6a493723f` and opened session 937 in 579 s: build clean, 21 integrity checks with 0 failures, dashboard sync passed the ordering guard (live `2bb83f7fc` was an ancestor) and the fidelity check (0 stale, 0 regressed). Two loop-start emits were archived under session 936 (`JOURNAL/events/936/00c34ff5…`, `b9016bc2…`) because they fire before `.session-number` advances; they belong to this session's start.
- **Before the loop.** Commits `7f13c38b2` (Codex's 16 compassion research notes and reports from 2026-10-09, byte for byte) and `6a493723f` (nine untracked session-936 event records from Claude threads and the sysmetrics daemon) were made by explicit pathspec and pushed. Correction to `7f13c38b2`'s message: it says Codex "cannot record them itself" because of its usage limit; by commit time Codex's window had already been reset early (2026-10-11 04:07:50 UTC). The history is left as pushed and this journal records the correction.
- **Proof.** `4660db7a2` (fast-forward on `6a493723f`), pushed to Forgejo and SourceHut. Targeted build in the agent worktree, then a full build in the main checkout: `Build completed successfully (9011 jobs)`, linters `0 errors in 19108 declarations`. Sixteen `assert_pure_kernel` checks pass; `#print axioms` on the main theorems shows only `propext`, `Classical.choice`, `Quot.sound`. `make conditional-form`, `make axiom-discharge`, `make exfalso` and `make unused-hyp` report nothing for `GridIsoperimetry.lean`.
- **Not established.** No exact-commit receipt or fresh kernel replay was recorded for `4660db7a2`; the evidence is the local integrated build above.
- **Effort.** `make effort TARGET=uniform_area_law_unconditional`: GREEN (3/3 strategy families, 3/3 probes, POSTMORTEM written).
- **Heartbeat.** Heartbeat 728, "The square comes free", was published with `scripts/emit-heartbeat.sh` and read back from `https://physproof.thisness.us/api/heartbeats` (`latest_label` 728, session 937, title matching).
- **Continuity.** Capsule `df027b63…` and decision `s937-area-law-port-route` (`f2848bf6…`) are in `JOURNAL/continuity/`; `python3 scripts/session-record.py check --session 937` returns ok.

## Sorry status changes

None. `uniform_area_law_unconditional` remains open and unedited. The new file adds proved declarations only.
