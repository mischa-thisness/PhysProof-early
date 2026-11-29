---
name: project_graph_node_drift_audit
description: "Graph @dashboard-node drift concentrates in the HIGHEST-velocity subtrees, not neglected ones; 30 spectral-arc modules had no node"
metadata: 
  node_type: memory
  type: project
  originSessionId: 14a999bb-3fd1-4c56-821b-f5b3649bf460
  modified: 2026-07-26T21:20:48.116Z
---

**2026-07-26 (out-of-loop, concurrent with s738)** — Audited whether recent work
actually has dashboard graph nodes. **30 of 333 Lean modules had no `@dashboard`
block**, hence no node, hence undrawable import edges.

**The finding worth keeping: the gap was not random.** Nearly all 30 were the
diagonal/multiplication spectral arc, sessions ~583–732 — the single most active
region of the last 200 sessions (DiagonalOperator → DiagonalRepresents, the
unbounded-multiplication chapter, ClampedIntegral, the antiunitary/CPT layer),
plus SignedRiesz, MassGapToyModel, CybenkoLemma1, KillingForm. s736's BorelPVM
was annotated the same session it was written, so the convention never broke —
it just went unapplied where work moved fastest. **Hypothesis: annotation drift
accumulates in high-velocity subtrees because the node is a separate manual
gesture that in-proof focus crowds out. Falsifier: the next drift audit finds
unannotated modules concentrated in quiet corners instead.** (Recorded as
heartbeat 461.)

**Detection (cheap, repeatable):** diff `git ls-files 'PhysProof/**/*.lean'`
against the `file` fields of `.sorry-db`'s `nodes`. The symptom in tooling was
`python3 scripts/graph-audit.py` warning *import mapping coverage 556/587
(94.7%)* — below its 95% threshold — because BOTH endpoints of an import edge
must map to a node for the Imports overlay to draw it. After the fix: **587/587
(100.0%)**, 0 errors / 0 warnings.

**Method that worked:** 5 parallel agents drafting blocks (6 files each) against
full module text, then a mechanical validator before insertion — `blockedBy`
restricted to node ids of modules the file ACTUALLY imports (from
`.module-import-graph.json`, so edges are real imports not conceptual adjacency);
literature links restricted to a vetted menu of citation lines already in the
repo (no invented DOIs); every `ref:` path existence-checked; comment-nesting
safety; round-trip through sorry-scan's own `DASHBOARD_RE`.

**Two traps hit:**
1. **My validator's regex, not the agents' work.** `^blockedBy:[ \t]*(.*)$` —
   using `\s*` instead lets an EMPTY field swallow the newline and capture the
   next line (`desc:`), producing 11 bogus "errors". A systematic pattern across
   independent producers is evidence against the checker.
2. **A concurrent session's untracked file entered `.sorry-db`.** Regenerating
   produced a 31st node from `Analysis/SpectralTheory/RMKSpectralConstruction.lean`
   (s738's still-failing Stage 1, untracked). Committing it would create a graph
   node for a file not in the repo — the same ghost-node drift being removed.
   **Left `.sorry-db` out of the commit deliberately.**

**Honesty checks that earned their keep:** verified independently of the agents
that all 30 files are sorry-free and exactly one declares an axiom (CybenkoLemma1's
`relu_discriminatory_axiom`). Caught one overclaim — ClampedIntegral's "every
declaration pinned axiom-free" was 22/23 (the 23rd a `private` helper, unpinnable
cross-module) → tightened to "every public declaration". The neighbouring stronger
claim checked out as written (`diagPVM_representsC_diagOpMax` pinned at
PVMIntegrationAxiomAudit.lean:275/277).

**Pre-existing, NOT new drift:** 18 nodes carry `blockedBy`/`blocks` refs to ids
that resolve to nothing — the documented category-label pattern, see
[[project_phantom_blockers]]. My 30 added zero such refs.

**How to apply:** run the ls-files/`.sorry-db` diff as a periodic freshness check;
when it finds a cluster, expect it in the busiest subtree. See
[[project_dashboard_payload_cap]] — this work tripped the sync payload cap.

## Adding a cluster to the graph lens (follow-up, same day)

New nodes land in whatever `SEMANTIC_PATH_RULES` (shell.js ~line 1633) matches
FIRST, so a fresh subtree usually falls to the `^(PhysProof/)?Analysis/`-style
catch-all and renders as one undifferentiated cluster. Gave the 14
`Analysis/UnboundedOperator/Diagonal*` modules their own `cluster:
"diagonal-model"` rule, inserted after the specific UnboundedOperator rules and
before the catch-all.

**No display-name wiring is needed for a new cluster.** `_CLUSTER_NAMES` /
`_CLUSTER_KEYS` are built at render time (`_ensureClusterKeys`) from whatever
`cluster` values the nodes actually carry, and `_clusterLabel()` title-cases the
kebab key (`diagonal-model` → "Diagonal Model"). This is UNLIKE `sub_phase`,
which DOES need entries in the hardcoded `SUB_PHASE_NAMES` +
`SUB_PHASE_CONSTELLATIONS` maps — so adding a new sub_phase is a multi-map
change, while adding a cluster is one line.

**Keep the other axes identical to the rule you are splitting off from** unless
you mean to move them: copying `sub_phase`/`track`/`layer`/`pillar` verbatim from
the catch-all makes the change cluster-only. **Verify by re-classifying every
node in `.sorry-db` with and without the new rule and diffing** — the assertion
worth making is "exactly N nodes changed, and only on the cluster axis." Membership
should come from the import graph, not the filename prefix.

**Second rule, same session: `multiplication-operators`** (7 modules) —
Continuous/UnboundedMultiplication* + Position/Momentum/MassGapToyModel.

**The payoff for using the import graph over the filename: `BoundedMultiplication`
does NOT belong to the multiplication chapter despite its name.** It is `mulLp`,
multiplication of an lp SEQUENCE by a bounded scalar sequence over an arbitrary
family of normed spaces — a different notion from L²(μ) multiplication by a
function. It imports nothing in the subtree, nothing in the multiplication chain
imports it, and its ONLY consumer anywhere is `DiagonalOnHilbertBasis`. Left in
`analysis` rather than filed under a cluster whose subject matter it does not
share. A name-based regex would have mis-grouped it.

Related architecture fact: `ContinuousMultiplicationOnL2` imports
`DiagonalSpectrumOnHilbertBasis`, so the two clusters are NOT disjoint siblings —
the multiplication chapter is built ON the diagonal arc. Clusters group by
subject matter, not by dependency partition.

**Trap hit (already documented in [[feedback_dashboard]] §4, and I still hit it):**
a backtick in a `//` comment inside shell.js closes the giant HTML_BODY template
literal. Writing `` `mulLp` `` produced `esbuild: Expected ";" but found "mulLp"`.
The odd-backtick case fails LOUDLY at `npm run build`, so building before
committing catches it; never type a raw backtick in a shell.js comment.
