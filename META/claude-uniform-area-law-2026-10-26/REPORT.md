# The uniform 2D area law: a kernel-checked bridge from TNLean

2026-10-26 · Claude Code worker (Opus 5.5), Remote Control thread "Attempt uniform area law" ·
registry task `claude-uniform-area-law-2026-10-26` · branch `claude/uniform-area-law-2026-10-26` ·
base `ba5f0cd1e` (origin/main) · no session assigned (investigation only)

## Result

PhysProof's open target `PhysProof.GridAreaLaw.uniform_area_law_unconditional : UniformAreaLaw`
(`PhysProof/Targets/GridAreaLaw.lean:60`) holds. A separate Lean v4.35.0-rc3 package in this folder
proves the statement, copied verbatim from PhysProof, from the sorry-free theorem
`TNLean.PEPS.AreaLaw.squareEntropyAreaLaw` of [LionSR/TNLean](https://github.com/LionSR/TNLean)
at commit `729d0287cc9d07376a1d1d318420f23cfe08f1c9`. The proof depends only on `propext`,
`Classical.choice` and `Quot.sound`.

**PhysProof's in-tree `sorry` is unchanged.** When this work started PhysProof built on Lean
v4.30.0-rc1; main has since moved to v4.36.0-rc2 (landed 2026-10-31). TNLean's theorem needs an
import closure of about 1,130 modules (about 248k lines, including the companion library
QICLean), and as of 2026-11-06 it does not yet build on main's exact Mathlib (see the rc2 test
below). How the proof enters the tree is Mischa's decision ([options](#landing-options)).

What the target is: the frustrated, global-gap two-dimensional *entanglement* area law
S(A) ≤ C·|∂A| for unique gapped ground states of nearest-neighbour Hamiltonians on the open
L×L grid, uniformly in L, the Hamiltonian, the state and the region. It is not a Wilson-loop or
confinement statement, and it is not on the Yang-Mills pillar's blocker list
(`release-audit.py --pillar yang-mills` lists only the spectral-theorem Mathlib PR). The M1
constraints (WilsonLoopExpectation field, `0 ≤ field`, RP road Stage B) were not touched.

## Where the mathematics comes from

- OpenAI, *A two-dimensional area law from a global spectral gap*, preprint dated
  2026-09-24 (openai/math `adc7f1241b42e322a6451854ab7e4b4c146bf78a`, family 265). Unrefereed.
  The s937 postmortem recorded it as the claimed proof and named "port the TNLean formalisation
  once complete" as the concrete route.
- TNLean formalized it independently from the manuscript (tracking issue
  [#8735](https://github.com/LionSR/TNLean/issues/8735), closed 2026-10-18, 41/41 sub-issues).
  Its `UniformAreaLaw` is more general than PhysProof's: any finite induced domain of ℤ², any
  interaction range R. `squareEntropyAreaLaw` is the range-one open-square specialization.

## What was done and checked

| Step | Evidence |
|---|---|
| TNLean closure trust scan: no `#eval`, `run_cmd`, `initialize`, IO, `unsafe`, `extern`, `implemented_by`, `native_decide`, `axiom`, `sorry`, kernel-skipping options (1,128 files) | `receipts/closure/trust-scan.tsv`, `receipts/closure/arealaw-closure.tsv` |
| Closure built inside a no-network, read-only bubblewrap sandbox after Mischa's "Build it" (2026-10-26 21:10 UTC): 10,087 jobs, 13.5 min | `receipts/tnlean-closure-build.log`, `tools/sandbox-lake.sh` |
| `#print axioms` on `uniformAreaLaw` and `squareEntropyAreaLaw`: standard three | probe in this thread; repeated by the review |
| Mirror: `GridState.lean` byte-identical; `GridAreaLaw.lean` differs only in imports, the removed sorry theorem, and the v4.35 `SimpleGraph` field syntax `symm := ⟨…⟩`; `cut` copied verbatim | `bridge/PhysProofMirror/`, `git diff --no-index` against `PhysProof/` |
| Mathlib v4.30 → v4.35 meaning check of the statement's definitional closure: `UniformAreaLaw`'s own type and value hashes are identical; 772 changed non-proof constants reviewed by group (operators, inner/norm, spectral/entropy, graph/combinatorics, scalars); 5 reviewers + 10 adversarial skeptics found no change of meaning | `receipts/drift/{DepClosure.lean,v430.out,v435.out,diff-nonproof.txt,semantic-review.json}` |
| Bridge proof, 427 lines: edges, support/norm, gap, entropy, boundary, Hamiltonian transport | `bridge/AreaLawBridge/*.lean`, `bridge/AreaLawBridge.lean` |
| Full sandboxed package build: 10,099 jobs, exit 0, main theorem axioms `[propext, Classical.choice, Quot.sound]` | `receipts/bridge-build.log` |
| Five-kernel replay `lake check --paranoid`: the 2026-10-26 run was cut off by a machine restart during the external-kernel stage; the 2026-11-06 rerun passed the build stage (standard axioms only) and was still in the external kernels at submission. The receipt follows separately | `receipts/lake-check-paranoid.log` (partial), `receipts/lake-check-paranoid-2026-11-06.log` (in progress, not committed) |
| 4.36-rc2 compatibility test (2026-11-06): TNLean HEAD `ebbd2b5` (upstream on v4.36.0-rc1) against main's exact Mathlib `9d581dff` (v4.36.0-rc2). Lake resolved the same Mathlib dependency revisions as main's manifest; the new closure's trust scan is clean; 16 of 1,131 closure modules fail with 34 tactic-drift errors (rewrite/simp/unsolved goals), 13 of them in QICLean | `bridge-436/`, `receipts/closure-436/`, `receipts/tnlean-closure-build-436.log` |
| Four honesty detectors (`conditional-form`, `axiom-discharge`, `exfalso`, `unused-hyp`) with `--root` on the bridge and mirror sources only: 0 findings over 18 theorems. Weak evidence on its own (a 2026-10-26 review saw planted mutants pass three of four with `--root`) | `receipts/detectors-bridge-only.txt` |
| Adversarial review, 6 independent skeptics in 3 lenses (statement identity, bridge soundness, trust chain): 0 problems. They confirmed the theorem's type is literally the constant `PhysProof.GridAreaLaw.UniformAreaLaw` (TNLean's lookalike rejected as a negative control), no shadowing, the v4.30 hash dump matches PhysProof's real oleans, TNLean's constant is chosen before L, the Hamiltonian, the state and the region, and its hypotheses are weaker than PhysProof's (the sound direction). One skeptic replayed the full 90,099-constant closure into a fresh kernel with `Lean.Kernel.Environment.replay` (accepted; a bogus `False` proof rejected by the same path). Gametheory (TNLean's Brouwer dependency) has real `sorry`s, but none of its constants is in the closure | `receipts/bridge-review.json` |

## Limits

- Kernel-checked: the mirrored constant in a Lean v4.35.0-rc3 / Mathlib `c55e6e786` environment,
  not PhysProof's v4.30 constant itself. The step between them rests on the source diff and the
  semantic drift review above, not on a kernel.
- The mathematics is an unrefereed manuscript; what makes it trustworthy here is the Lean proof,
  not the paper. Trusted base: Lean's kernel (plus the external checkers, if the replay passes),
  the three standard axioms, and the statement fidelity argument.
- The constant is existential. TNLean records a closed form, but its size is enormous (TNLean
  issue #9638 estimates a tower of exponentials), so this is a qualitative area law.
- Nothing here touches the Yang-Mills pillar, the MERA placeholder
  (`TensorNetwork.lean` `MeraEntanglementAreaLawHolds`) or the subvolume material.

## Landing options

These are Mischa's decisions (toolchain pins, dependencies and public counts are level 3).

**A. TNLean as a pinned Lake dependency (recommended).** Add TNLean to PhysProof's lakefile and
move the 427-line bridge in-tree; the `sorry` then becomes a real, in-tree kernel-checked proof
and the done count rises by one. Main is on v4.36.0-rc2 and TNLean HEAD on v4.36.0-rc1, so this
can land either (A1) when TNLean moves to rc2 or v4.36.0, or (A2) now through a patched copy of
the 16 failing closure modules, kept until upstream catches up. Until then, keep the `sorry` and
let the integrator record this attempt in `.sorry-db` (externally kernel-checked at v4.35,
pointing here) and add a NOTE to the target's docstring; Codex's
`lean436-foundations-port-2026-10-23` claim on that file is now released. Before landing, measure
name clashes between QICLean (root-level names such as `vonNeumannEntropy`) and PhysProof's
quantum libraries.

**B. Port TNLean's closure into the tree.** About 1,130 modules and 248k lines become PhysProof
source. No external dependency, but large, and the copy would diverge from upstream fixes. Not
recommended.

**C. Do nothing in-tree.** Leave the sorry and this folder as the record. Cheapest, but the
target's docstring and `.sorry-db` would keep calling an established result open.

## Submission

- Owned paths: `META/claude-uniform-area-law-2026-10-26/` only. No PhysProof Lean, canonical
  store, journal or dashboard file changed.
- Requested of the integrator: the `.sorry-db` attempt entry and the docstring NOTE while the
  `sorry` stays (option A). This branch adds only files under its own META folder, so its old base
  (`ba5f0cd1e`) does not conflict with main.
- Reproduce: in `bridge/`, `lake update` (network, resolves the pinned manifest), then
  `../tools/sandbox-lake.sh build` (no network). The script's bridge path is absolute; edit it
  for another checkout.
