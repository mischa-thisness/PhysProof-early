# Session 589 — Wheeler's network universe is confluent: a structural carrier promoted to a genuine theorem

## Goal

Iteration 2 of the autonomous loop. The open-sorry pool is dry of attackable
targets (same as s588: `horizontalLift` Layer-7-frozen, `SheafOfSorries`
opaque-Prop, `LCQFT`/`latticeGap` YM-hard), and the two natural depth
continuations of s588's spectral work are infrastructure-blocked:

- **Fock number operator** sits on the *sorry'd* `Sym[ℂ]^n h` sector instances
  (Mathlib lacks symmetric-tensor-power norms for `n > 0`) — not a clean build.
- **Full spectrum via the closure `D̄`** needs an operator-`closure` construction
  that does not exist (only `IsClosed`/`IsClosable`/`IsCore` *predicates* are in
  `Basic.lean`) — charter-level multi-session infrastructure.

So this iteration takes the explicitly-flagged, completable carry-forward (s587
#9): **promote a Wheeler structural carrier to a genuine theorem** — specifically
the `NetworkMachine` confluence the module docstring itself promised as "genuine
research, not asserted here."

## What we proved

In `PhysProof/Wheeler/Architecture.lean` (the `NetworkMachine` home), 3 new
sorry-free theorems + 2 supporting defs + a concrete test:

1. **`NetworkMachine.asyncStep`** (def) — one asynchronous single-node step:
   `asyncStep M i s = Function.update s i (M.update i s)`. The no-global-clock
   counterpart of `globalStep` (which fires all nodes at once).
2. **`NetworkMachine.LocalUpdates`** (def) — `M.update i` reads only coordinate
   `i`: `∀ i s t, s i = t i → M.update i s = M.update i t`.
3. **`NetworkMachine.ofParallel_localUpdates`** — the independent-parallel network
   has local updates, so the `LocalUpdates` hypothesis is genuinely **inhabited,
   not vacuous**. (Depends on **no axioms at all**.)
4. **`NetworkMachine.asyncStep_comm`** — *the diamond property.* Under
   `LocalUpdates`, the async steps at any two distinct nodes commute:
   `asyncStep i ∘ asyncStep j = asyncStep j ∘ asyncStep i` for `i ≠ j`. The
   result of an asynchronous local network is independent of the order in which
   non-coincident nodes fire — the precise, non-vacuous sense in which a *local*
   network computer is deterministic despite having "no global clock."
5. **`NetworkMachine.ofParallel_asyncStep_comm`** — corollary: `ofParallel`
   networks are *unconditionally* confluent (no side condition).
6. A concrete inline `example`: a 2-node Boolean toggle network's async flips
   commute for every starting configuration.

**Axiom footprint** (`#print axioms`): `asyncStep_comm` and the corollary depend
only on `[propext, Classical.choice, Quot.sound]`; `ofParallel_localUpdates`
depends on **no axioms whatsoever**. All three carry `assert_pure_kernel` guards
(the subtree's contagion firewall). The proof core is a single `Function.update_comm`
after two `LocalUpdates`-applications discharge the cross-reads.

## Reclassification (honest-count bookkeeping)

Metaphor 5 (hierarchy / network) was `structuralOnly` — "an honest carrier, no
theorem." It now has a genuine theorem, so it is promoted to **`hasKernel`**,
anchored to `NetworkMachine.asyncStep_comm`. The surjectivity omnibus
`classifyMetaphor_uses_all_buckets` is unaffected (its `structuralOnly` witness
is metaphor 4, index 3 — not metaphor 5). Bucket tally **16→17 hasKernel,
12→11 structuralOnly**, synced across three surfaces:

- `PhysProof/Wheeler/Catalogue.lean` (source of truth — classifier + the
  prose counts at lines ~9/37/42/122),
- `Wheeler-UniverseAsComputer.html` (the publish-pending essay's tally ¶),
- `dashboard/src/assets/wheeler-essay.js` (the dashboard's escaped copy).

**Note for the user:** the publish-pending Wheeler essay's count paragraph was
edited (16/12 → 17/11) to stay consistent with the verified Lean. The prose
describing metaphor 5's network as "the structural carrier where independence
provably fails" is unchanged — it is still true (the confluence theorem *requires*
locality precisely because general networks break independence).

## What worked / what didn't

- **Worked:** scoping by recon. Two greps ruled out the Fock route (sorry'd
  sector instances) and the closure route (no `closure` def), redirecting to a
  completable target before any code was written — the s588 discipline again.
- **Worked:** the proof is short and robust — `Function.update_of_ne` +
  `Function.update_comm` are exactly the right levers; the only subtlety is that
  `i`'s update is blind to `j`'s freshly-written coordinate (locality + `i ≠ j`).
- **Didn't (lint):** my first pass used `show` to unfold `ofParallel`'s update;
  the linter wants `change` when the tactic changes the goal. One-token fix.

## Proof patterns discovered

- **Local confluence from coordinate-locality + `Function.update_comm`.** When
  parallel/async updates each touch one coordinate and read only that coordinate,
  commutation of distinct-index `Function.update`s gives the diamond property
  directly. The locality hypothesis is what lets each update ignore the other's
  write. Reusable for any "componentwise process" confluence.
- **Promotion as honest-count event.** Turning a `structuralOnly` carrier into
  `hasKernel` is a real classification change with a 3-surface count cascade
  (Lean / essay / dashboard). The Lean classifier is the source of truth; the
  prose surfaces must be re-synced, and the surjectivity omnibus must be checked
  to still hold (here it did — its witnesses don't include the promoted metaphor).

## Difficulty calibration

Predicted: a small, completable promotion. Actual: matched — ~40 LOC of genuine
theorem, one lint fix. The unexpected work was the count-sync cascade across the
essay + dashboard surfaces (correct but more bookkeeping than the proof itself).

## Literature

- **A. Church & J. B. Rosser**, *Some properties of conversion*, Trans. AMS
  **39** (1936) — the Church–Rosser / confluence property this generalizes.
- **M. H. A. Newman**, *On theories with a combinatorial definition of
  "equivalence"*, Ann. of Math. **43** (1942) — Newman's lemma: local confluence
  + termination ⇒ global confluence (the `asyncStep_comm` diamond is the local
  ingredient).
- **D. Mattingly**, *Modern tests of Lorentz invariance*, Living Rev. Relativity
  **8** (2005) — the "no global clock" network is exactly where Lorentz
  covariance becomes the obstruction (cited in the essay §10).

## In plain language
Picture a street of mailboxes where each resident only ever flips the flag on their own box, deciding purely from what their own box already shows. If two residents on different boxes each go make their flip, it makes no difference who acts first — the final pattern of raised and lowered flags is identical either way. This session proved exactly that 'diamond' property for a clockless network computer: when every node updates only its own coordinate and reads only its own coordinate, the steps at two distinct nodes commute, so the whole system reaches the same answer no matter what order the nodes fire in.
Analogy confidence: 90/100

## How this connects to the bigger picture

Wheeler's metaphor 5 ("the universe as a hierarchical network/computer") is the
one with "no global clock" — the same absence-of-simultaneity that relativity
forces. The honest worry is that a clockless network is nondeterministic (the
result depends on the firing schedule). This theorem isolates the exact condition
that dissolves the worry: **locality**. A local clockless network is confluent —
schedule-independent, hence deterministic. It is a clean formal foothold on the
"It from Bit" reading: information processing without a global clock is
well-defined *when and only when* the updates are local — and locality is
precisely the property that relativistic causality also demands.

## What should happen next

- The asymmetric next rung: **global confluence via Newman's lemma** for a
  *terminating* local network (e.g. a monotone Boolean network) — the diamond is
  the local half; termination + Newman gives the global statement.
- Per-bucket **cardinality lemmas** for the Wheeler classifier (`#hasKernel = 17`
  by `decide`) — a stronger honesty claim than the surjectivity omnibus, now that
  the counts have moved (flagged in `project_wheeler_subtree` memory).
- The unbounded-operator depth arc still wants the operator-`closure` construction
  (the genuine blocker for s588's full spectrum) — a real charter build when the
  pool stays dry.

## Open questions

- Is `asyncStep_comm` enough to anchor metaphor 5 as `hasKernel`, or should the
  bar be a *global* confluence statement (Newman)? Curatorial judgment; the
  diamond property is a genuine, non-vacuous theorem about the network notion, so
  `hasKernel` is defensible — but the stronger statement would be more decisive.

## Sorry status changes

None. New sorry-free theorems; no pre-existing sorry closed. Open pool unchanged
at 11 (charter / breadth construction).

## Files modified

- `PhysProof/Wheeler/Architecture.lean` (3 theorems + 2 defs + example + guards;
  NetworkMachine docstring de-staled)
- `PhysProof/Wheeler/Catalogue.lean` (metaphor 5 → hasKernel; counts 17/11)
- `Wheeler-UniverseAsComputer.html` (tally ¶ synced)
- `dashboard/src/assets/wheeler-essay.js` (tally synced)

## Session audit

- Full build: green (8567 jobs).
- `assert_pure_kernel` guards on all 3 new theorems.
- `#print axioms`: clean (one theorem axiom-free entirely).
- Surjectivity omnibus re-verified (Catalogue.lean builds).

## Activity log highlights

scope recon (Fock blocked / closure absent) → NetworkMachine confluence build →
green + axiom-clean → metaphor 5 promotion → 3-surface count sync → full build green.
