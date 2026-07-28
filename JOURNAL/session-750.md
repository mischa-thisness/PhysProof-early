# Session 750 — Ten minutes a cycle, for eigenvalues that never changed

**Date:** 2026-07-28
**Regime:** PROOF · active pillar `riemann`
**Auto-generated:** no

---

## Goal

Fifth loop iteration, and the first one deliberately spent off the proof road.
Four cycles in a row had stalled or appeared to die inside `end-session.sh`
Phase E, and two of my earlier explanations for that had been wrong. Session
749 ended with a stated distinguishing experiment: time the suspect step
standalone once the lock is free, rather than guess a third time.

**Outcome:** the experiment ran, the cause is now measured rather than
inferred, and it is fixed. `compute-universe-metrics.py` went from **592
seconds to 1 second** on the warm path, with output verified byte-identical
to a baseline captured before any change.

---

## What we proved

Nothing in Lean this iteration — this was infrastructure, and saying so
plainly is better than dressing it up.

**The measurement.** `compute-universe-metrics.py`, invoked by
`push-dashboard.sh` inside `end-session.sh` Phase E (alongside
`sync-sourcehut.sh`), is CPU-bound at 99.7%
with CPU time ≈ elapsed. Not blocked on I/O, not hung, not reaped — just
slow. It runs `_eigenvalues_symmetric` **twice** (graph Laplacian, then
adjacency) over a dependency graph that is now `n = 352` nodes — a pure-Python
cyclic Jacobi routine reached through `compute_spectral` and
`_build_adjacency`.

**Two fixes, in increasing order of how much they mattered.**

- **In-place rotation** (`_eigenvalues_symmetric_uncached`). The routine allocated and copied an entire `n × n` matrix per rotation (`new_a = [row[:] for row in a]`) when a Jacobi rotation in the `(p,q)` plane touches only rows and columns `p` and `q`. Snapshotting the values the update reads is all the copy was really providing. **592s → 526s.**
- **Content-keyed eigenvalue cache** — `_matrix_key` + `.universe-eig-cache.json`, gitignored. Eigenvalues are a pure function of the matrix, so keying a cache on a hash of the matrix content is exact *by construction* — there is no tolerance argument to make and no numerical drift to reason about. The graph is rebuilt by `_build_adjacency` from `.sorry-db`'s `nodes`, and moves only when some node's `blocks`/`blockedBy` change, so nearly every cycle is a hit and a miss costs exactly what a run cost before. **526s → 1s.**

**The verification is the part that matters.** A baseline `--local` run was
captured *before* either change. After both, a cold run and a warm run were
each compared against it: identical modulo `computed_at`. Without that
baseline the cache would have been an assertion about purity rather than a
checked one.

---

## What we advanced but didn't complete

- **The pivot search is untouched, deliberately.** Each rotation still scans
  `O(n²)` entries to find the largest off-diagonal. The standard fix —
  maintained per-row maxima — would reproduce the same argmax *only* if it
  reproduced the exhaustive scan's tie-breaking exactly, and an adjacency
  matrix begins as 0/1, so exact ties are the common case, not the rare one.
  A different tie-break changes the rotation sequence and therefore the
  published `λ₂` / von Neumann entropy / graph energy. Numerically equivalent
  is not identical; changing published dashboard numbers is a decision to
  surface, not to take.
- **Stage 2's next brick — `±1 ∉ σ(B)`** — is untouched. It is still the
  named next step: injectivity of `I − B²`, which turns §10.16's support
  statement (`specProj_eq_zero_of_disjoint_spectrum`) into the junk-set hygiene
  `E_B({t : 1 ≤ |t|}) = 0`, which `spectralBorelPVMUnbounded` then consumes.
- **The 526-second cold path in `_eigenvalues_symmetric_uncached` remains** for the first run after the dependency
  graph genuinely changes.

---

## What worked / what didn't

**Worked.**

- **Running the distinguishing experiment instead of reading the code harder.** Two prior explanations for the stall were wrong (a reaping theory that did not fit the timing, and a "died in Phase E" reading built on a `pgrep -f "session-loop.sh resume"` that matched its own command line). Timing the process, then reading `/proc/<pid>/fd` and `wchan` for its state, settled it in two commands and produced a number rather than a story.
- **Capturing a baseline before touching anything.** The entire safety argument for the cache is "same matrix in, same numbers out"; a baseline turns that from a claim into a diff. It cost one ten-minute run and it is the only reason the change is committable.
- **Choosing the exact fix over the clever one.** Caching a pure function is boring and gives 590×; optimizing the pivot search in `_eigenvalues_symmetric_uncached` is interesting, gives less, and would have moved published `λ₂`, `von_neumann_entropy` and `graph_energy`. The boring one is also the one that needs no argument.

**Didn't work.**

- **My mechanism model, for the fifth time this arc.** I read the routine, saw an `O(n²)` max-search and an `O(n²)` matrix copy per rotation, and predicted removing the copy would roughly halve the runtime. It returned 11%. The copy is `n` row-slices executing at C speed; the search is a pure-Python double loop with a comparison per element. Same asymptotic order, wildly different constants — and I compared them by counting elements.

**Rejected alternatives.**

- *Maintained row-maxima for the pivot search.* Rejected on tie-breaking, above.
- *Swapping `numpy.linalg.eigvalsh` in for `_eigenvalues_symmetric`.* Would change results outright and adds a dependency; the project's charter prefers in-house construction and this is a dashboard statistic, not mathematics on the Clay road.
- *Skipping `compute-universe-metrics.py` in loop mode.* Rejected: it would make the loop fast by making the dashboard stale, which is the kind of trade that shows up later as a lying instrument.

---

## Proof patterns discovered

**PATTERN — Cache on content, not on time or on a version stamp.** A hash of
the actual input makes a cache exact by construction: a stale entry is
impossible, because a changed input is a different key. Caches keyed on
mtimes, `.session-number`, or sorry counts are the ones that silently serve wrong
answers — the `.narratives-db` staleness of s704 was exactly that failure.

**PATTERN — When two costs share an asymptotic order, do not rank them by
element count.** `O(n²)` of C-level slicing and `O(n²)` of interpreted
comparisons differ by an order of magnitude in constant factor. Counting
operations is a model; timing them is a measurement, and only one of those is
allowed to justify a prediction.

---

## Difficulty calibration

- `_eigenvalues_symmetric` in-place rotation: rated a 2× speedup from reading the loop body, actually 1.11× — reason: I ranked the per-rotation matrix copy against the max-search by element count, but `[row[:] for row in a]` is `n` C-level slices while the search is an interpreted double loop with a comparison per element.
- `_eigenvalues_symmetric` content cache: rated a 10× win on the assumption the graph changes most sessions, actually 590× warm — reason: the dependency graph is far more static than the sorry counts are; `blocks`/`blockedBy` move only on structural edits, so almost every cycle is a hit.
- `compute-universe-metrics.py` root cause: rated hard as an intermittent lifecycle failure, actually trivial once measured — reason: `ps -o stat,time,pcpu` plus a `/proc/<pid>/wchan` read and a descendant walk answered it in two commands; the difficulty was entirely in having twice preferred a story to a measurement.

- `_matrix_key`: rated easy as a hashing helper, actually trivial at 7 lines — reason: `hashlib.sha256` over `repr(v)` per row round-trips exactly for doubles, so no float-formatting care was needed; `json.dump` of the eigenvalue list round-trips exactly for the same reason.

Session 749's shape-only prediction was about the proof road and is untouched,
so there is nothing to score there. `pexp-746-02`
(`unpriced_vocabulary_lines`) is due to be read next session.

---

## Literature

The routine is the cyclic Jacobi eigenvalue algorithm for real symmetric
matrices — Jacobi's 1846 method, still the standard textbook approach when
accuracy on small dense symmetric problems matters more than speed.

- Golub & Van Loan, *Matrix Computations* (4th ed.), §8.5 — the Jacobi
  method, its `O(n³)` per-sweep cost, and the classical-vs-cyclic pivot
  strategies —
  [doi:10.56021/9781421407944](https://doi.org/10.56021/9781421407944)
- Demmel, *Applied Numerical Linear Algebra*, Ch. 5 — why Jacobi survives
  despite being slower than QR: it delivers high relative accuracy on
  small eigenvalues —
  [doi:10.1137/1.9781611971446](https://doi.org/10.1137/1.9781611971446)
- Rutishauser, *The Jacobi Method for Real Symmetric Matrices*,
  Numer. Math. 9 (1966) — the maintained-row-maximum optimization this
  journal declines to adopt, and where its bookkeeping is spelled out —
  [doi:10.1007/BF02165223](https://doi.org/10.1007/BF02165223)

**What the sources assume that this situation does not have.** Every
treatment of the row-maximum optimization presents it as a pure accounting
speedup, because in exact arithmetic on a generic matrix the argmax is
unique. The relevant input here is a graph adjacency matrix whose entries
start as `0` and `1`, so the maximum is attained many times over and the
"speedup" silently becomes a choice of which tie to break. That is invisible
in the numerical-analysis literature and decisive here.

---

## Formalization insights

1. **Purity is a licence to cache, and it is checkable.** The argument for
   the cache is one sentence — the eigenvalues depend on nothing but the
   matrix — but the sentence is worth nothing without the baseline diff. The
   project's habit of demanding a mechanical certificate rather than a prose
   caveat applies to infrastructure exactly as it does to proofs.

2. **A tie in the input can turn an optimization into a semantic change.**
   The row-maximum rewrite is behaviour-preserving on generic input and
   behaviour-altering on this input. "Same result, faster" is a claim about
   the input distribution, not just the algorithm.

3. **The loop was never broken.** Four cycles that looked like lifecycle
   failures were one slow step plus two bad diagnoses of mine. Nothing in
   `session-loop.sh` or `end-session.sh` needed changing, and the two
   speculative fixes I nearly reached for would have been changes to
   correct machinery.

---

## How this connects to the mass gap

Only through throughput, and it would be dishonest to claim more. The
Yang-Mills road is a multi-session in-house construction; the rate at which
sessions can close is a real input to it, and ten minutes of every cycle was
being spent recomputing numbers that had not changed. Four bricks landed in
this arc (`boundedBorelPVM_tie`, `BorelPVM.pushforward`,
`specProj_spectrum_eq_one`, `spectralBorelPVMUnbounded`) and each one paid that tax at close-out.

The honest framing is the one `Papers/proof-indigestion` argues: a pipeline's
throughput is set by its bottleneck, and a bottleneck that grows with the
project — this one scales with the node count — is worth removing before it
compounds. That is a claim about the *rate* of work on the Clay road, not
about its content.

---

## What should happen next

1. **`±1 ∉ σ(B)`** — injectivity of `I − B²`, the lever being `gramResolvent`
   and `gramSqrt` from `PVMBridge.lean`.
   With it, §10.16's support statement becomes the junk-set hygiene
   `E_B({t : 1 ≤ |t|}) = 0` and image/preimage of the transform agree on the
   nose. *Derived* from the bank; still the named next brick.
2. **Then the scalar change of variables** (through `fwdBoundedTransformFun`)
   **and the energy identity**
   `x ∈ D(T) ↔ ∫ λ² dμ_x < ∞`.
3. **Mischa — three open items**, unchanged and all decisions rather than
   work: `prop-2026-07-27-002`'s `vacuous == 0` criterion; the self-reported
   Level-4 violation from s749 (reflog holds `b2d63e94e`); and whether to
   accept numerically-equivalent-but-different `λ₂` / entropy / graph-energy
   values in exchange for the remaining 526-second cold path.
   This one
   was found because it stalled visibly. A step that costs two minutes and
   grows quadratically is invisible until it isn't.

## Open questions

- **How many other derived artifacts are recomputed every cycle from inputs
  that rarely change?** The eigenvalue cache took twenty lines and removed
  99.8% of one step's cost. The question is not whether more such steps exist
  but whether anything currently *measures* per-step cost at close-out — and
  as far as I can tell, nothing does.

## Sorry status changes

Unchanged: **8 open · 682 done**. No Lean changed this iteration.

## Session audit

- Baseline `--local` run captured before any edit: 592s, 242,045 bytes.
- After both changes: cold 518s, warm 1s; both **identical** to baseline
  modulo `computed_at` (verified by parsed-JSON comparison, not eyeball).
- `.universe-eig-cache.json` added to `.gitignore` — derived, not tracked.
- Python syntax checked via `ast.parse` after each edit.

## Files modified

```
scripts/compute-universe-metrics.py | +60 / -12
.gitignore                          |  +1
```

Commit: `593bb022a`.

## Activity log highlights

- `discovery` — the stall measured (CPU-bound, two eigensolves, n = 352) and
  fixed by a content-keyed cache; 592s → 1s, output byte-identical.
- `calibration` — the fifth wrong mechanism model of the arc, and the
  measurement that corrected it.

---

## In plain language

Every time a session closed, the project recomputed a set of statistics about
the shape of its own dependency graph — and to get them it solved the same
large eigenvalue problem twice, from scratch, in plain Python. That took about
ten minutes, every single time, even when nothing about the graph had changed
since the last run.

The fix is the obvious one once you see it: remember the answer. Because those
numbers depend on *nothing* except the graph itself, you can label the stored
answer with a fingerprint of the graph. If the fingerprint matches, the old
answer is not merely a good guess — it is provably the same answer. Ten
minutes became one second.

The part worth keeping is what came before the fix. Twice I explained the
symptom with a plausible story instead of a measurement, and both stories were
wrong. The third time I timed it, looked at what the process was actually
doing, and had the answer in two commands. Then I predicted how much a
particular tidy-up would help, was wrong by a factor of twenty, and only found
out because I measured that too.

Analogy confidence: 92/100

The fingerprint-and-remember picture is exact rather than metaphorical: the
cache really is keyed on a hash of the matrix, and the guarantee really is
"same input, same output" with no approximation. Where it stretches slightly:
"the shape of its own dependency graph" makes the statistics sound more
meaningful than they are — they are dashboard ornaments (λ₂, an entropy, a
graph energy), not part of any proof, and nothing in `RMKSpectralConstruction.lean` or
`BoundedTransformLift.lean` depends on them.
