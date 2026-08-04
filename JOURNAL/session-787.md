# Session 787 — The reason nobody ran

## Goal

Mischa asked what it would take for PhysProof to have zero axioms and for its
theorems to be derived from experimental validation, then said: do what needs to
be done. So the session's target was not a sorry. It was the *trust base* — what
this project actually assumes, as opposed to what it says it assumes.

## What we proved

- **`it_from_bit` is now genuinely kernel-checked.** Axiom closure **26 → 3**
  (exactly `propext`, `Classical.choice`, `Quot.sound`). Its module docstring had
  claimed "a complete, kernel-checked theorem" for a long time; the claim was
  written unverified and was false the whole time. It is true now.
- **`physproof_isAwareRich` (AWARENESS rich grade): 33 → 3.**
- **`gribov_hypothesis_is_necessary`** — a new theorem exhibiting a continuous
  gauge slice in the discrete topology, which is what makes the repaired Gribov
  axiom's admissibility hypothesis load-bearing rather than decorative.
- **`Measurement.withinBandQ_one_iff`** — an exact `iff` between a new decidable
  ℚ-level band predicate and the existing real-valued `consistentWith`, so the
  rational layer is a reformulation and never a weakening.
- **`EmpiricalDischarge.discharge`** — `claim datum.value` with no hypothesis and
  no axiom, the first typed positive direction in the validation scaffold.
- `tenRep_dim`, `triangleAdmissible_singlet`, `K_hasGap_bounded` now depend on
  **no axioms at all** — not even the standard three.

## The finding that matters most: a false axiom

`gribov_no_global_gauge_axiom` (session 239) quantified over an **arbitrary**
topology τ on the connection space and concluded that no continuous gauge slice
exists. Instantiate at the discrete topology: continuity is free, and the
set-theoretic slice that `IsContinuousGaugeSlice`'s own docstring says always
exists by choice becomes a *continuous* one. `False` is derivable. It compiled on
the first serious attempt.

The physical content lived entirely in a parenthetical — "a topology τ
(*representing the Sobolev W^{k,p} topology*)". The type carried none of it. A
Gribov obstruction is a claim **about** the topology of the orbit space, so a
τ-free statement could never have been right; it was suspicious on its face and
nobody looked.

Contamination was zero — `gribov_no_global_gauge` had no call sites outside its
own file, and the 11 nodes carrying it in `.axiom-stratification.json` are
import-graph reachability, not real `#print axioms` closure. But it was live in
the build for **548 sessions**, and a false axiom is strictly worse than an open
one: everything downstream would have been unsound rather than merely unproved.

Repaired with an opaque `GribovAdmissibleTopology` hypothesis (the project's own
documented idiom for debt that cannot yet be stated), and the necessity of that
hypothesis is now a theorem instead of a hope.

## The mathematics, stated honestly

`EmpiricalDischarge` is the only genuinely new mathematics here, and it is small.
The observation it rests on: `Measurement.value` and `.uncertainty` are **ℚ**,
because instruments have finite precision. So containment of a rational literal
interval inside a concrete theoretical window is *decidable*, and when
`norm_num` closes it the resulting theorem is unconditional and axiom-free. The
citation carries the empirical warrant; the kernel carries the inference.

The honesty is in one design decision: `claim : ℚ → Prop`, indexed by the
measured value. With a bare `Prop`, the `derivation` field would be provably
equivalent to the claim itself and the certificate would be decoration. Indexed,
the theory side must produce the claim for **every** rational in the window —
content the data cannot supply. Three further fields kill the remaining
degeneracies: `refutable` (claim ≠ `True`), `notTheWindow` (claim ≠ the window),
`discriminating` (window not arbitrarily wide against the error bar). The theory
side is stated with `datum` out of scope so the window cannot be drawn around the
answer.

What is **not** claimed: this does not derive physics from data. The window still
comes from theory, and a certificate is only as good as the derivation inside it.

## What worked / what didn't

**Worked: adversarial verification, decisively.** Six audit agents produced
per-site judgements; six verifiers were told to assume the reports contained a
confident error and go find it in the source. Every one came back
`partly-refuted`. The most valuable refutation overturned the session's own
working assumption — auditors judged the Brainfuck `native_decide` sites
irreducible because they read **fuel as a step count**. Fuel is an upper bound.
The verifiers *ran Lean* instead of reasoning about it and closed the goals in
about a second each. Without the adversarial pass the headline result of this
session does not happen.

**Didn't work: inheriting prose.** Four hours in I wrote, in a commit message,
that the remaining BF sites were "defensible — the kernel cannot execute a BF
interpreter over thousands of fuel steps, and the alternative is not a kernel
proof but no proof." It reads well. It is false, and I had taken it from the
file's own comments rather than testing it. `bfGap_empty` closes with plain
`decide` in 1.8 seconds carrying no axioms, and
`GapCorrectnessComputation.lean` now builds in **7 seconds** where its own header
still warns of "25 min native_decide rebuilds".

**Didn't work: trusting a detector's tiers.** The kernel-trust detector reported
96 of 106 escape sites as undisclosed. Auditing against source found ~12 of those
are section-level disclosures the detector's window cuts off — always in the
"more disclosed than reported" direction, never the reverse. The detector is
conservative and honest; the *number* was still wrong to act on directly.

## Proof patterns discovered

1. **`decide +kernel` beats plain `decide` under well-founded recursion.** WF
   recursion blocks the *elaborator's* definitional unfolding, so `decide` fails
   — but the kernel's own evaluator gets there. This one fact retired seven sites
   whose in-file comments said the kernel could not reach them.
2. **`set_option maxRecDepth` is trust-free.** Unlike `native_decide` it adds no
   axiom. Raising it is the cheapest possible way to buy kernel reduction.
3. **`norm_num` has no `Nat.choose` extension.** `decide` and `rfl` both close
   `Nat.choose 5 2 = 10`; `norm_num` does not.
4. **`@[implemented_by]` stops mattering once proofs are kernel-checked.** It
   substitutes only the *compiled* implementation, which the kernel never
   consults. The audit's "undisclosed second trust layer" finding was correct
   while `native_decide` was in use and dissolves when it is not.

## The pattern all four false claims shared

Every one was a **stated reason that had never been executed**:

| Claim, verbatim from source | Verdict |
|---|---|
| "`bfParse` is well-founded-recursive, so the kernel cannot reduce it" | half true, load-bearing on the false half |
| BF runs at 1200–1250 fuel are past kernel reach | false — fuel is a bound, not a count |
| Gribov holds "for any topology τ (representing Sobolev)" | false, and inconsistent |
| `Nat.choose 5 2 = 10` needs `native_decide` | false |

A docstring is a proposition and nothing in the build checks it. A justification
written once at the moment of difficulty hardens into a fact that every later
reader inherits instead of tests — including its own author an hour later. Logged
as process experiment `pexp-787-01` (metric `stated_reason_refutation_rate`,
direction **higher**, recheck s790) with an explicit falsifier: if four or more of
the next five such sentences hold up, this was one lucky afternoon and not a
property of the codebase.

The fix that generalizes is not better prose. It is `assert_pure_kernel`, which
the project already had — 265 uses — and had never pointed at the AWARENESS
capstone, any Triangle family, or the Yang-Mills continuum limit. **50 guards
added.** Purity was measured before; now it is enforced.

## In plain language

Imagine a building with a fire-safety certificate that says "checked by the city
inspector." Nobody had looked at who signed it. This session read the signatures.
Most were genuine. A few said "checked by the contractor's own crew" — still a
check, but not the one advertised. One certificate turned out to certify a
building that does not satisfy the code it cites, and had been on the wall for
five hundred days without anyone noticing, saved only by the accident that no
tenant ever relied on it.

Then the surprise: the reason everyone had accepted the contractor's signature
was a note in the file saying "the city inspector cannot reach this floor." The
inspector reached it in a second and a half.

## The sweep, and where the kernel actually stops

After the headline anchors were clean, 88 `native_decide` sites remained, all in
the ItFromBit subtree. Converting them turned out to be the session's second real
finding, because the answer is neither "all of them" nor "none of them".

**Final: 46 of 88 converted, 42 retained.** Converted (no axiom, build-verified):
Brainfuck 10 (**1 s**), GapCorrectnessComputation 18 of 20 (**7 s**),
GapCorrectness 8, GapDetector 2 including `parse_unary`, Compiler 4,
TuringComplete 4. Full `lake build` clean in 623 s; `it_from_bit`,
`physproof_isAwareRich`, `parse_unary` and `jun_is_landauer_compatible` all
re-probed afterwards and all read exactly `[propext, Classical.choice,
Quot.sound]`. Reverting the four heavy modules does **not** reintroduce axioms
into `it_from_bit` — they were never in its closure, which I checked rather than
inferred.

**Retained as `native_decide`, each disclosed at its own site with the measured
cost** rather than a justification:

| site(s) | size | kernel attempt |
|---|---|---|
| `bitmap_correct_{zero,nonzero}_tail` | 256 runs × 22000 fuel ≈ 5.6 M steps | ~20 min, dies at `whnf` |
| `scan_iter_frame_*` (×5) | 15,872 runs × 600 fuel ≈ 9.5 M steps each | ~33 min, dies at `whnf` |
| `GapCorrectnessStructureNative` (×12) | the file's own comments record 2,023,680 cases / ~90 min | >34 min, no completion |

**The threshold sits between roughly 10³ and 10⁶ interpreter steps**, and one
sentence used to cover both sides of it. The sharpest number: two sites out of
twenty carried a twenty-minute build, and reverting just those two took the module
to seven seconds. A blanket justification does not merely assert something false —
it makes a spread of three orders of magnitude invisible by covering it evenly.

### I committed the same defect while fixing it

The conversion script rewrote `native_decide` everywhere, including inside
comments, so "the original monolithic file had ~57 native_decide proofs" became a
claim about ~57 `decide +kernel` proofs — false history manufactured by the tool
being used to remove false claims. 35 occurrences across 9 files. Worse, the note
the script inserted about `maxRecDepth` rewrote *itself* into "unlike decide
+kernel it adds no axiom", which is not even wrong. All restored verbatim, with
the current state moved into a per-file banner beside the history rather than on
top of it, and every repair dry-run on copies before touching the tree.

The second correction, logged as `pexp-787-02`: a correction that names no
threshold is the same failure mode as the claim it replaces. Heartbeat 514.

## The sweep landed under another session's commit message

Two sessions ran as 787 in this one working tree — this one on the trust base,
the other on Layer-7 Stages 4 and 5. They share a git index. At 21:34 I staged
the twelve files of the sweep; the other session committed in the same second,
and `git commit` reported *"no changes added to commit"* because its commit,
`16452da21`, had already taken all twelve.

The content is safe and correct — the sweep is in the tree, the build is clean,
the axiom probes pass. What is wrong is the **record**: `16452da21`'s message
describes Stage 5's bundle-level lift and its negative result, and says nothing
about 46 `native_decide` retirements, a restated `@[implemented_by]` disclosure,
or 35 restored prose lines. It was pushed before I noticed, and rewriting a
pushed commit belongs to Mischa, not to me. So the accounting lives here instead.

**Files carried by `16452da21` that belong to this session's work:**
`PhysProof/Foundations/ItFromBit/{Brainfuck, Compiler, GapCorrectness,
GapCorrectnessComputation, GapCorrectnessFrames, GapCorrectnessStructureNative,
GapCorrectnessStructureScanChecks, GapDetector, Interpreter, TuringComplete}.lean`,
`PhysProof/Validation/LandauerTest.lean`, `.sorry-db`.

I had announced the claim on the live feed an hour earlier — which files were
mine, and that we shared the lake flock. That was necessary and not sufficient:
announcing does not make `git add` atomic. The mitigation that would actually
have worked is committing in smaller, faster batches, which I had already started
doing for the build-independent half and should have done here too.

## Sorry status changes

None. No sorry was opened or closed. This session moved *axioms*, not sorrys —
16 native_decide sites retired to the kernel, one false axiom repaired, 13 axioms
reclassified from "frontier physics" to the in-house build queue.

## What should happen next

1. **Finish the repo-wide `native_decide` sweep** — 88 sites remained in the
   ItFromBit subtree after the headline anchors were cleared.
2. **Charter Layer 6 (Killing–Cartan).** The census makes the leverage explicit:
   `compact_simple_classification` gates **every** Yang-Mills headline theorem.
   It is the single highest-value retirement in the project.
3. **Give the 208 already-unconditional empirical theorems their type.** They are
   already hypothesis-free rational arithmetic over cited data; `EmpiricalDischarge`
   now gives them a name and a criterion.

## Open questions

- Is the stated-reason pattern real or is `pexp-787-01` measuring my own
  sampling bias? Falsifier is on the record; s790 decides.
- The five axioms left unclassified are unclassified *on purpose*. Three want a
  level-3 route the classifier reaches only by docstring keyword heuristics —
  should level 3 have an explicit registry the way level 2 does?

## Scope not delivered

- `make deploy` failed on 1Password auth; `op signin` is interactive and is
  Mischa's to run. Everything is committed and pushed.
- The `contagion.` phantom axiom (a stratification parser artifact matching a
  string literal in `Linter.lean`) was documented and filed as
  `prop-2026-08-04-001`, not fixed — it touches honest-count tooling.
- `prop-2026-08-03-001`: the pre-commit `sorry-db-guard`'s advised remediation
  erases all 26 `proof_kind: permanent` tags, because `sorry-scan.sh` does not
  classify. Worked around by hand every commit this session; not fixed at source.

## Session audit

Seven commits, all pushed. Full `lake build` clean (8670 jobs). `.sorry-db`
rebuilt with scan **then** classify on every commit, 26 permanent tags intact,
`meta.vacuous_count` restored from the correct detector each time.

The protocol's guard — *"if a session ends with 'all axioms discharged': roll
back"* — is worth reading against this session in both directions. Sixteen axioms
genuinely went away. The same afternoon, a *false* one was found that had been
sitting in the build since session 239. Counting axioms down is not the same as
being right.
