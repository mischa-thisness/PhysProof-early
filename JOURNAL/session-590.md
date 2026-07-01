# Session 590 — the honest-count tally becomes a kernel-checked theorem

## Goal

Iteration 3 of the autonomous loop. The open-sorry pool stays dry of attackable
targets, and the depth continuations remain infrastructure-blocked (Fock sectors
sorry'd; operator-`closure` absent). This iteration consolidates s589's
reclassification with the strongest possible honesty certificate: turn the
Wheeler bucket **tally** — until now prose, "17 / 9 / 11 / 11" — into a
**machine-checked theorem**.

`classifyMetaphor_uses_all_buckets` already proves the classification is
*surjective* (every bucket non-empty). That is weak: it says nothing about *how
many* land in each bucket. The honest-count discipline — the project's first
principle — deserves to be applied to the classifier itself.

## What we proved

In `PhysProof/Wheeler/Catalogue.lean`, 5 new sorry-free theorems (all `decide`,
all `assert_pure_kernel`, axiom-clean):

- **`count_hasKernel`** — `#{m | classifyMetaphor m = .hasKernel} = 17`
- **`count_reuseCited`** — `… = 9`
- **`count_structuralOnly`** — `… = 11`
- **`count_philosophical`** — `… = 11`
- **`counts_partition`** — the four bucket cardinalities sum to
  `Fintype.card MetaphorId = 48`: every metaphor counted exactly once, no gaps,
  no double-counting.

Each is `(Finset.univ.filter (fun m => classifyMetaphor m = <bucket>)).card = n`
by `decide` over `MetaphorId = Fin 48` — the kernel evaluates `classifyMetaphor`
on all 48 indices and counts. The prose tally now *fails to compile* if it is
ever wrong, and these theorems certify the s589 promotion (metaphor 5
`structuralOnly → hasKernel`, counts `16/12 → 17/11`) holds at the new values.

**Axiom footprint:** `[propext, Classical.choice, Quot.sound]` only.

## What worked / what didn't

- **Worked:** `decide` over `Fin 48` with a computable classifier is fast (~1.5 s
  for the whole file) — no `native_decide` needed, so the proofs stay kernel-pure
  and carry `assert_pure_kernel`.
- **Worked:** the surjectivity omnibus and these cardinality theorems are
  complementary — surjectivity says "≥ 1 each," cardinality says "exactly n
  each," partition says "Σ = 48." Together they fully pin the classifier's image
  multiset.

## Proof patterns discovered

- **Self-applied honest-count.** A classifier into honesty buckets can have its
  *bucket cardinalities* proved by `decide`, converting a documentation tally
  into a kernel-checked invariant. This is the honest-count discipline turned on
  its own instrument: the count of genuine kernels is itself a genuine kernel.
  Reusable wherever a project maintains a prose tally over a `Fintype`-indexed
  classification (e.g. could anchor the global sorry-db bucket counts similarly
  if they were Lean-resident).

## Difficulty calibration

Rated trivial-to-easy `decide` exercise, actually trivial-to-easy (matched exactly) — the only
question was `decide` performance over `Fin 48`, which was a non-issue.

## Literature

- This is elementary finite combinatorics (cardinality of a filtered `Finset`);
  the conceptual reference is the project's own honest-count framework
  (`docs/AUDIT-PROTOCOL.md`, `docs/WITNESS-DEPTH.md`) and the *In-Verse Elephant*
  five-bucket classifier it mirrors (`Foundations/Metatheory/RevElephantTaxonomy.lean`).

## In plain language
Imagine a drawer of 48 buttons already sorted into four labeled jars, with the tally "17, 9, 11, 11" scribbled on a tag. Until now that tag was just handwriting you had to trust. This session bolted an automatic bead-counter onto each jar that recounts every button, plus a checksum that insists the four jar-totals add back up to exactly 48 — no button missing, none counted twice — so the tag now refuses to print if a single count is off. The clever part is that the jars are sorting the project's own proofs by how honest each one is, so the counter is honesty-checking the honesty tally itself.
Analogy confidence: 88/100

## How this connects to the bigger picture

PhysProof's culture is "honesty is the highest discipline" — distinguishing
genuine proofs from conditional-form, axiom-discharged, or vacuous work. Most of
that discipline lives in *scanners* (the sorry-db, the cheat detectors) and in
*prose* (the journals, the docstrings). This session moved one tally from prose
into the kernel: the claim "exactly 17 of Wheeler's 48 metaphors carry a genuine
theorem" is no longer something I assert — it is something Lean recomputes and
could refuse. It is a small but exact instance of the project's deepest move:
making honesty checkable rather than promised.

## What should happen next

- The operator-`closure` construction remains the genuine charter blocker for
  s588's full spectrum — the real depth build when the pool stays dry.
- **Global confluence via Newman's lemma** for a terminating local network would
  complete s589's diamond property (local → global confluence).
- If the project ever wants the *global* sorry-db bucket tally (723 genuine /
  20 specified / 68 axiom-discharged / …) machine-checked, the same `decide`-over-
  `Fintype` pattern applies once those classifications are Lean-resident.

## Open questions

- Is there value in a single `classifyMetaphor_image_multiset` theorem that pins
  the entire image multiset at once (subsuming the five), or are the five
  separately-named counts more legible as honest-count anchors? (Chose the latter
  — each count is independently citable.)

## Sorry status changes

None. 5 new sorry-free theorems; open pool unchanged at 11.

## Files modified

- `PhysProof/Wheeler/Catalogue.lean` (5 tally theorems + `assert_pure_kernel` guards)

## Session audit

- Full build: green (8567 jobs).
- `assert_pure_kernel` guards on all 5.
- `#print axioms`: clean.
- Heartbeat #297 written (the hour's three-iteration arc).

## Activity log highlights

verify classifier decidability → 5 decide-tally theorems → kernel guards →
axiom-clean → full build green → heartbeat 297.
