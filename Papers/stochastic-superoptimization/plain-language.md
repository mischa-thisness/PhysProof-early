# Let Search Wander — In plain language

Editorial companion to the [full paper](https://physproof.thisness.us/stochastic-superoptimization).

Confidence rates the fidelity of each analogy, not the truth of the science or the probability that a claim is correct. These are editorial judgments, not calibrated measurements; small score differences do not imply measured precision.

**Scale:** 0–29: loose mnemonic; 30–59: evocative but lossy; 60–89: good intuition; 90–100: structurally faithful.

## Abstract

A workshop can try unfinished designs without shipping them. Here the search is the workbench and the incumbent is the last design that passed inspection. The paper proves a small contract for that retained design, shows why an unfinished design can connect two working ones, and reports a limited computer experiment with both successes and failures. The inspection covers only the inputs and behaviors explicitly included in the specification. The experiment and the mathematical proof are separate pieces of evidence.

**Analogy confidence: 94/100.**

**Why this rating:** The workshop separates exploratory changes from the independently checked retained product, matching the central architecture.

**Where the analogy stops:** An inspection metaphor does not establish that the specification covers every real use, or that the Python experiment implements the Lean model.

## 1. What is allowed to be wrong?

A writer may explore a broken sentence while keeping the last usable draft. Requiring every keystroke to leave a finished sentence would rule out many ordinary revisions. Program search can similarly use a wrong intermediate as a step toward a better program, while keeping a checked answer available. The important distinction is which object is being explored and which is approved. Keeping approved answers correct does not tell us how often the search finds something worth approving.

**Analogy confidence: 93/100.**

**Why this rating:** Editing and retaining a usable draft capture the difference between a changing search state and a protected incumbent.

**Where the analogy stops:** Ordinary writing has subjective standards. This model uses an explicit finite specification with an exact executable check.

## 2. A finite contract with successful outputs

Imagine a machine that must produce a listed answer for every item in a fixed test catalogue. Silence does not count as the right answer, even if two machines both stay silent. A replacement enters service only after answering every listed item correctly and meeting the chosen cost limit. If the starting machine already qualifies, repeating this rule keeps the service machine qualified. The guarantee is only as broad as the catalogue, the meaning of an answer, and the cost being measured.

**Analogy confidence: 96/100.**

**Why this rating:** The fixed catalogue maps directly to a finite domain, successful answers to some outputs, and repeated replacement to the acceptance invariant.

**Where the analogy stops:** A real inspection might miss defects. The formal checker here exhausts its declared finite domain; omitted real-world behavior remains a modeling limitation.

## 3. Counterexamples shrink ignorance, not necessarily search time

A practice quiz can miss a student’s misunderstanding. A new question that exposes it can be added to the quiz, so the same answer pattern no longer passes. If the official question bank is finite, only finitely many genuinely new questions can be added. That does not limit how many unproductive attempts happen between additions. The theorem counts fresh counterexamples, not the time or number of guesses needed to find a better answer.

**Analogy confidence: 95/100.**

**Why this rating:** Questions, a finite question bank and fresh additions preserve the proof’s counting structure and distinguish it from the productivity of search.

**Where the analogy stops:** Programs have exact modeled outputs rather than a student’s intentions. Beyond this finite checker, an unsuccessful verification attempt need not identify a counterexample.

## 4. Correct local moves can disconnect good programs

Two flips of a switch leave it as it started; no flips do too. One flip changes it. If each move adds or removes exactly one flip, a route from two flips to zero must pass through a state that does the wrong job. The search can visit that state while the retained solution stays at two flips, then replace it with zero once the final check succeeds. Allowing a move that removes both flips at once would change the example.

**Analogy confidence: 98/100.**

**Why this rating:** A Boolean NOT is exactly a two-state flip, so this comparison preserves both the behavior and the one-instruction neighborhood.

**Where the analogy stops:** The obstruction is specific to the permitted moves. It proves neither that every search needs wrong states nor that stochastic search will find the shortcut.

## 5. A prior detector makes the domain boundary concrete

A short checklist can look powerful because someone has already organized the materials it receives. PhysProof’s earlier 19-instruction detector benefits from an encoding that has done substantial work, and it matches an older 102-instruction detector on those prepared inputs. Feed it a different kind of input and the agreement can fail. The new search contract can retain the short program and protect later replacements on a chosen finite list, but it does not turn that finite list into all possible inputs.

**Analogy confidence: 92/100.**

**Why this rating:** Prepared materials make the contribution of the input encoding and the boundary of the detector’s task visible.

**Where the analogy stops:** Instruction counts are exact here but are not measured runtime or evidence of minimal program length. The short detector was found earlier by hand.

## 6. A small experiment reports its entire search budget

The experiment is a small maze whose entire map can be enumerated. We know the cheapest valid destinations, then give each search a fixed number of moves and record where it ends. Some searches miss destinations that we know exist. The comparison searches are deliberately placed in locations with no valid single-step exit, so the result illustrates a trap rather than proving a general advantage. Keeping every run, including misses and rejected candidates, makes that distinction inspectable.

**Analogy confidence: 94/100.**

**Why this rating:** The fully enumerated maze captures known finite optima, limited search budgets and deliberately isolated starting locations.

**Where the analogy stops:** The program graph has precisely defined instruction edits. This toy experiment does not reproduce x86 benchmarks, hardware timing, or the formal Lean execution.

## 7. Exponential weights do not import a physics theorem

Two recipes can use the same mathematical shape without cooking the same dish. Search weights and some physical probability weights both use an exponential, but the quantities inside it have different meanings. Instruction count is not physical energy, and a tuning parameter is not measured temperature. Changing tests also changes the search’s scoring rule. A formula borrowed for proposing moves does not carry a theorem about physical systems or eventual search success with it.

**Analogy confidence: 90/100.**

**Why this rating:** The comparison highlights that shared algebra does not identify the meanings, assumptions or results of different models.

**Where the analogy stops:** The recipe analogy supplies no probabilistic proof. Stationary-distribution and convergence claims require their own mathematical conditions.

## 8. Reproducibility and the next useful test

A laboratory notebook should connect a result to the exact apparatus, procedure and observations that produced it. This paper’s audit does that for source files, declarations and run records. Local successful checks are documented separately from publication and from a fresh independent rebuild. A useful next trial would choose realistic tasks and costs in advance, count verification work as part of the budget, and retain failures. A reliable acceptance rule earns practical value only when the search finds useful improvements.

**Analogy confidence: 93/100.**

**Why this rating:** The notebook comparison preserves the role of source fingerprints and receipts without turning a local record into independent verification.

**Where the analogy stops:** A build receipt is not a proof of every surrounding implementation or an assessment that the specification captures a real physical application.

## References and evidence

Each supporting item has a different job. The original papers establish historical context; the Lean files state and prove the finite mathematical claims; the executable receipt records what the Python searches did. The audit links these jobs to exact source snapshots and fingerprints, so a reader can inspect what a claim rests on. A reference is a route to evidence, not a way to make one kind of evidence silently stand in for another.

**Analogy confidence: 96/100.**

**Why this rating:** Separating supporting records by their jobs closely matches the paper’s formal, experimental, historical and interpretive claim categories.

**Where the analogy stops:** Source access and matching hashes do not by themselves reproduce a build, verify a model choice, or establish a new empirical result.
