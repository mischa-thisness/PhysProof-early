# Session 884 — 2026-08-24 (one step cannot degrade the order)

## Goal

s883 proved `squareBound → 0` and recorded, in the calibration table rather
than in a paragraph, that the **rate** was still prose: `o(1)` in Lean, `O(ε²)`
in the journals. This session does the structural half of the rate.

## What we proved

**`prodErr_le_of_le` — one product step preserves second order.** Given
remainders `rA, rB ≤ K₁·ε²` and first-order sizes `mA, mB ≤ K₂·ε`, all
nonnegative, on `ε ∈ [0, 1]`:

```
prodErr rA mA rB mB ≤ (2K₁ + K₂² + 2K₁K₂ + K₁²)·ε²
```

Two of `prodErr`'s six terms (`rA`, `rB`) are already second order, and
`mA·mB` is the only genuinely second-order *product*. The remaining three —
`mA·rB`, `rA·mB`, `rA·rB` — are `ε³` or `ε⁴`, **better** than needed, and are
absorbed. That absorption is where the `ε ≤ 1` hypothesis earns its place.

**Consequence, stated and not proved:** a product step cannot degrade the
order, so the three-deep tower cannot either. What remains is arithmetic —
instantiating the constants through three nested applications, where the
accumulated first-order size grows `K₂ → 2K₂ → 3K₂`.

## What we advanced but didn't complete

**The instantiated rate.** `squareBound C nrm L ε ≤ K·ε²` for an explicit `K`
is three applications of `prodErr_le_of_le` plus constant bookkeeping.
Structure done, arithmetic not.

**Identifying the second-order term as `−ε²·F`** — unchanged, HARD, next arc.

## What worked / what didn't

- **Bounding each of `prodErr`'s six terms separately before the final `nlinarith`** — the whole-thing-at-once version failed on `mA·rB` and `rA·mB`, which need a degree-3 product *and* a degree reduction that `nlinarith` will not look for.
- **Hoisting the nonnegativity side conditions** — `hKe : 0 ≤ K₂·ε` and `hKe2 : 0 ≤ K₁·ε²` are each used twice, and naming them made the four `calc` blocks uniform.
- **Didn't work: `nlinarith` on `mA * rB ≤ K₁ * K₂ * ε²`.** It has `mA ≤ K₂ε`, `rB ≤ K₁ε²` and `ε ≤ 1` and still will not chain them; three explicit `calc` steps each.
- **An edit that reported success and did not land.** A compound `pkill …; python3 - <<'PYEOF' …; lake-build …` exited 144 with the heredoc having printed `ok` and the file unchanged; two build cycles went to re-diagnosing an error already fixed. Re-applied standalone, verified with `grep -c` on a token from the new text, then rebuilt.
- **`emit.sh` blocked this journal from being written at all** — the s883 queue-flush hazard (`prop-2026-08-24-002`) hung a `proved` emit that preceded the journal write in the same command, so the whole thing died at 144 with no journal. Adopted the caller-side mitigation: **all my emits now run under `timeout`**, which needs no edit to shared infrastructure.

## Proof patterns discovered

- **Supply the degree reduction, don't hope for it** — `nlinarith` will multiply hypotheses but will not additionally notice `ε³ ≤ ε²` on `[0,1]`; giving it `hcube` and `hquart` as named `have`s is the difference between failing and not needing to be called.
- **Prove the closure property, not the instance** — "one step preserves second order" is reusable, is the actual content, and makes the tower's order a corollary rather than a computation.
- **Verify an edit landed before rebuilding** — `grep -c` on a token from the new text costs nothing and would have saved two cycles.
- **Never put a network call before the work in the same command** — the emit that hung was a *notification*; the journal behind it was the deliverable, and ordering them that way made a cosmetic outage destroy real output.

## Difficulty calibration

- `prodErr_le_of_le`: rated EASY, actual MEDIUM — the statement was easy; the four bounds each needed an explicit three-step `calc`, and two build cycles were lost, one to an `nlinarith` limit and one to a tooling slip.
- `hcube` / `hquart` (`ε³ ≤ ε²`, `ε⁴ ≤ ε²` on `[0,1]`): rated TRIVIAL, actual TRIVIAL — `nlinarith` handles these alone.
- **The instantiated rate (`squareBound ≤ K·ε²`): rated EASY, NOT ATTEMPTED** — downgraded from MEDIUM, because the structure is now in and only constants remain.
- **Identifying the second-order term as `−ε²F`: rated HARD, NOT ATTEMPTED.**
- the four `calc` bounds on `prodErr`'s mixed terms: rated TRIVIAL, actual EASY — predicted one `nlinarith`, actual three explicit steps each.
- the `emit.sh` hang blocking the journal write: rated TRIVIAL, actual MEDIUM — expected a transient, actual a second full diagnosis and a caller-side `timeout` mitigation.

Twenty-second session. First MEDIUM-actual in a while, and both lost cycles
were mechanical rather than mathematical — one automation limit, one tooling
slip.

## Literature

- **Wilson (1974), *Phys. Rev. D* 10, 2445** — the lattice expansion `1 − a²F + O(a³)`; the *rate* is what distinguishes it from a statement that merely vanishes.
- **Landau / Bachmann order notation** — `prodErr_le_of_le` is the elementary `O(ε²)·O(1) + O(ε)·O(ε) ⊆ O(ε²)`, made explicit because Mathlib's `Asymptotics.IsBigO` would need the whole tower reformulated as a filter statement and would lose the explicit constant.

## Formalization insights

**`nlinarith` multiplies hypotheses but does not search for monotonicity
reductions.** It will find `mA·rB ≤ (K₂ε)(K₁ε²)` from the two bounds and will
*not* also notice `ε³ ≤ ε²`. Supply the reduction as a named `have`; the
pattern generalises to give it the products *or* the reductions, never both to
discover.

**An edit inside a compound command can report success and not persist.**
`pkill …; python3 - <<'PYEOF' …; lake-build …` exited 144 with `ok` printed and
the file unchanged. Standalone edit → `grep -c` → build.

## In plain language

The bound for a small square is built by applying one rule three times over.
Last session showed the total shrinks to nothing as the square shrinks; the
question left open was *how fast*, and the claim has always been "like the
area".

This session proves the rule itself never makes things worse: feed it
quantities that are already area-sized and what comes out is area-sized. Since
each of the three steps is that rule, and the ingredients are area-sized,
nothing along the way can spoil it.

What is left is adding up the constants — bookkeeping with no question in it.

(Confidence: 93. "One step preserves the order, so three cannot break it" is
exactly the lemma and exactly the argument. Where it breaks: the constants do
grow at each step — `K₂ → 2K₂ → 3K₂` — so "never makes things worse" is about
the *order*, not the *size*, and the metaphor blurs those.)

## How this connects to the mass gap

A continuum limit needs the per-plaquette error to vanish *like `a²`*, not
merely to vanish: the action sums over roughly `a⁻⁴` plaquettes, so an `o(1)`
bound gives nothing and `O(a²)` is the balance that makes the sum converge.

Scope: the structural half is proved; the constants are not instantiated, and
the second-order term is still bounded rather than identified.

## What should happen next

1. **Instantiate the rate** — three applications of `prodErr_le_of_le` with the
   growing `K₂`, giving `squareBound C nrm L ε ≤ K·ε²` explicitly.
2. **Identify the second-order term as `−ε²·F`** — the next arc.
3. **Multiplicativity under subdivision** — untouched.

## Open questions

- The constants grow `K₂ → 2K₂ → 3K₂` across three steps, so the final `K` is a
  degree-4 polynomial in `K₁, K₂`. Is there a formulation where the accumulated
  first-order size does *not* grow — bounding the four-fold product against
  `1 + Σ` in one step rather than by nesting?
- `prodErr_le_of_le` needs `ε ≤ 1`, harmless for the `ε → 0` regime but
  false-looking for large windows. Should it be `ε ≤ 1` or a general `ε ≤ ε₀`
  with `ε₀` carried into the conclusion?
- Would `Asymptotics.IsBigO` express this better? It would need `squareBound`
  reformulated as a filter statement and would lose the explicit constant that
  a caller wanting a numeric bound needs.

## Sorry status changes

None. One sorry-free declaration added, `assert_no_sorry` and
`assert_pure_kernel` guarded.

## Session audit (22 dimensions)

Manual observations:

- Full build clean: 8700 jobs, 0 errors, 11029 declarations, six linters green.
- No new imports.
- Over-claiming guarded: the docstring says the tower's order "therefore cannot"
  degrade — a consequence stated, with the instantiation named as remaining
  arithmetic rather than folded into the claim.
- **Process correction from the same session:** a false diagnosis of an
  `emit.sh` hang (`prop-2026-08-24-001`, "the POST has no `--max-time`") was
  asserted to a peer seat, confirmed by them with the same truncated-read
  defect — my `grep` stopped at the line, their `sed` window stopped two lines
  short — and withdrawn before either of us edited a shared file. Replaced by
  `prop-2026-08-24-002` with the real cause: an unbounded synchronous queue
  flush over a 5037-line backlog. Recorded as the `verify_elsewhere` lesson.

## Files modified

```
 PhysProof/Geometry/FiberBundle/UnitaryBundleLift.lean | 40 ++
```

## Activity log highlights

- `proved prodErr_le_of_le` — one step cannot degrade the order, so three cannot
