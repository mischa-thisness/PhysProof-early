# Declaration-level edge provenance: first run (2026-11-09)

Option A7 of the Stacks review (`META/claude-project/stacks-axiommath-review-2026-11-07.md`).
The review's evidence was that Axiom's site keeps its Lean dependency graph apart from the graph of
citations in the Stacks text; only 41.6% of citations are matched by a Lean edge. PhysProof's own
counterpart is `scripts/edge-provenance-diff.py` (s879). That script checks every hand-written
`@dashboard` `blockedBy`/`blocks` edge against the module import graph. This task adds a
declaration-level pass, `--decl`.

**Status.** Report-form only. Nothing gates on it, it changes no count, and it never writes the
tracked `.edge-provenance-diff.json`; its report is written only to an explicit `--out` path. Per
the project's rule for new detectors, this first run measures the instrument as much as the tree.

## What `--decl` does

For every curated edge "A blockedBy B" whose module has an import path to B's module, it reads the
`.ilean` reference tables and puts the edge in one of three classes:

| class | meaning |
|---|---|
| used | Some declaration in A names a constant of B, or names a module that in turn reaches B by such uses. The ilean records the enclosing declaration. |
| command-only | A names B's constants only outside declarations: `assert_*` guards, `#check`, `#print axioms`, examples. This is an audit dependency, not a mathematical one. |
| import-without-use | A never names a constant of B, directly or through other named uses. |

Two limits apply to the classes:
- **Aggregation over-approximates.** Uses are aggregated per module, so "used" can include paths
  that no single declaration chain actually takes. The two finding classes are not affected by this.
- **Ileans record only identifiers written in source.** Instances found by typeclass resolution,
  `simp` lemmas applied unnamed, and notation are invisible. A dependency carried only by those is
  falsely reported as import-without-use.

## Run

```sh
python3 -I -B scripts/edge-provenance-diff.py --self-test        # 10 fixtures, incl. a negated control: all pass
python3 -I -B scripts/edge-provenance-diff.py --decl \
  --ilean-root /home/mischa/projects/PhysProof/.lake/build/lib/lean \
  --lean-root  /home/mischa/projects/PhysProof \
  --out META/claude-edge-provenance-decl-2026-11-09/decl-report.json
```

- **Inputs.** Curated edges come from `.sorry-db` and imports from `.module-import-graph.json`, both
  at `2111aff66`. The ileans are the main checkout's build of `2111aff66`. Main has no modified
  `.lean` files, the newest root ilean is 2026-11-07T06:50Z, and the staleness check found 1,212
  ileans read, 0 missing and 0 stale.
- **Side effects.** The run reads the main checkout only. `git status` of this worktree showed only
  the intended files.

## Results

The module-level figures come from `run()`, called without writing its report; the declaration
classes come from `decl-report.json`. All 1,192 curated edges:

| class | edges | share |
|---|---|---|
| used: a declaration path exists | 800 | 67.1% |
| command-only | 5 | 0.4% |
| import-without-use | 134 | 11.2% |
| no import path at all (story-without-structure, module level) | 248 | 20.8% |
| same module | 4 | 0.3% |
| unmappable (node id or file missing) | 1 | 0.1% |

The first module-level run (2026-08-21) had 835 curated edges, 622 of them (74.5%) with an import
path. Now 943 of 1,192 (79.1%) have one, but only 800 of them reach the dependency through a named
use.

## Audit of the 134 import-without-use findings

`finding-audit.py` produced `finding-audit.json`. For each finding it strips comments and strings
from A's source and searches for B's declaration short names. This is a heuristic aid, not a proof:

| audit class | count | reading |
|---|---|---|
| B's names appear only in A's comments | 68 | Often an analogy. ContinuousMultiplicationOnL2 says it mirrors the discrete `mulLp_spectrum` skeleton of DiagonalSpectrumOnHilbertBasis, imports it, and uses none of it (checked in the ilean). Some hits are generic words such as `placeholder` or `trivial`, so this class over-counts true analogy cases. |
| no mention at all | 55 | The import and the curated edge carry no named use. Examples: `refl_pos` → `gaussian`, `perron_frobenius` → `hilbert_schmidt`, `algorithmic_probability` → `kolmogorov_complexity`. |
| A defines its own same-named declaration | 4 | A parallel definition rather than a use: `recordChannel` (Aharonov-Bohm), `Spacetime` (Poisson-Minkowski), `conditional` (Page-Wootters), `all_length`/`mem_all` (cognitive cycle). Checked in both ileans. |
| B defines instances, and A could use one implicitly | 7 | Unresolved. Examples: `gut_anomaly` → `gut_georgi_glashow` (SU(5) instances), and three `*_test` → `testable_prediction`. These may be the known blind spot. |

So at least 127 of the 134 findings are not explained by the instance blind spot. Whether a curated
edge with no named use should be removed, re-annotated (for example as "analogy" or "parallel"), or
backed by a real use is an editorial question for each module's owner. This run recommends none of
those changes.

## Files
- `decl-report.json`: the `--decl` report, with every import-without-use and command-only edge.
- `finding-audit.json`, `finding-audit.py`: the heuristic audit above.
- The code change is in `scripts/edge-provenance-diff.py`: `load_uses`, `run_decl`, the `--decl`
  options and the extended `--self-test`. The default behaviour without `--decl` is unchanged.
