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
The integrator's review (2026-11-09, two verifiers) corrected the first version of this file and of
the code; the figures below are the corrected run.

## What `--decl` does

For every curated edge "A blockedBy B" whose module has an import path to B's module, it reads the
`.ilean` reference tables and puts the edge in one of three classes:

| class | meaning |
|---|---|
| used | A declaration in A names a constant of B, or names a module that in turn reaches B by such uses. |
| command-only | A names B's constants only in commands. That covers `assert_*` guards and `#print axioms`, which have no enclosing entry, and `#check`, `example` and `#eval`, which Lean 4.36 ileans file under the pseudo-declarations `_check`, `_example` and `_eval`. This is an audit dependency, not a mathematical one. |
| import-without-use | A never names a constant of B, directly or through other named uses. |

Two limits apply to the classes:
- **Aggregation over-approximates "used".** Uses are aggregated per module, so "used" can include
  paths no single declaration chain takes. The two finding classes are therefore lower bounds on
  the edges that lack a real declaration-level dependency.
- **Ileans record only identifiers written in source.** Instances found by typeclass resolution,
  `simp` lemmas applied unnamed, and notation are invisible. A dependency carried only by those is
  falsely reported as import-without-use.

## Run

```sh
python3 -I -B scripts/edge-provenance-diff.py --self-test        # fixtures incl. a #check pseudo-declaration and a negated control: all pass
python3 -I -B scripts/edge-provenance-diff.py --decl \
  --ilean-root /home/mischa/projects/PhysProof/.lake/build/lib/lean \
  --lean-root  /home/mischa/projects/PhysProof \
  --out META/claude-edge-provenance-decl-2026-11-09/decl-report.json
python3 -I -B META/claude-edge-provenance-decl-2026-11-09/finding-audit.py \
  META/claude-edge-provenance-decl-2026-11-09/decl-report.json \
  /home/mischa/projects/PhysProof/.lake/build/lib/lean . \
  META/claude-edge-provenance-decl-2026-11-09/finding-audit.json
```

- **Inputs.** The curated edges (`.sorry-db`) and the import graph (`.module-import-graph.json`)
  come from the script's own checkout (this worktree, at `2111aff66`). The ileans come from the
  main checkout's build of `2111aff66`. Main has no modified `.lean` files, the newest root ilean is
  2026-11-07T06:50Z, and the staleness check found 1,212 ileans read, 0 missing and 0 stale.
- **Side effects.** The run reads main's ileans and sources and writes only `--out`. `git status` of
  this worktree showed only the intended files.

## Results

The module-level figures come from `run()`, called without writing its report; the declaration
classes come from `decl-report.json`. All 1,192 curated edges:

| class | edges | share |
|---|---|---|
| used: a declaration path exists | 776 | 65.1% |
| command-only | 29 | 2.4% |
| import-without-use | 134 | 11.2% |
| no import path at all (story-without-structure, module level) | 248 | 20.8% |
| same module | 4 | 0.3% |
| unmappable (node id or file missing) | 1 | 0.1% |

Comparing like with like: the first module-level run (2026-08-21) counted 622 of 835 curated edges
as backed. 4 of those were same-module edges, so 618 (74.0%) had an import path between different
modules (rerun of `run()` on that commit's `.sorry-db` and `.module-import-graph.json`). Now 939 of
1,192 (78.8%) do. Only 776 of those reach the dependency through a declaration use.

## Audit of the 134 import-without-use findings

`finding-audit.py` produced `finding-audit.json`. For each finding it strips comments and strings
from A's source and searches for B's declaration short names. It also scans B for global instances
in three ways: auto-named `inst*` declarations in B's ilean, `instance` declarations in B's
comment-stripped source, and `attribute [instance]`. This is a heuristic aid, not a proof:

| audit class | count | reading |
|---|---|---|
| B's names appear only in A's comments | 68 | Often an analogy. ContinuousMultiplicationOnL2 says it mirrors the discrete `mulLp_spectrum` skeleton of DiagonalSpectrumOnHilbertBasis, imports it, and uses none of it (checked in the ilean). Some hits are generic words such as `placeholder` or `trivial`, so this class over-counts true analogy cases. |
| no mention at all | 62 | The import and the curated edge carry no named use. Examples: `refl_pos` → `gaussian`, `perron_frobenius` → `hilbert_schmidt`, `algorithmic_probability` → `kolmogorov_complexity`. |
| B's names appear in A's code | 4 | A parallel definition rather than a use: A defines its own `recordChannel` (Aharonov-Bohm), `Spacetime` (Poisson-Minkowski), `conditional` (Page-Wootters), `all_length`/`mem_all` (cognitive cycle). Checked in both ileans. |

Instances. The `inst*`-name heuristic alone flags 17 findings, for example `gut_anomaly` →
`gut_georgi_glashow` (SU(5) instances) and three `*_test` → `testable_prediction`. The source scan
finds 26 more whose B declares a global instance by `instance` or `attribute [instance]`. So up to
43 of the 134 could carry an instance-only dependency, which ileans cannot see.
- **Instances on B's own types.** Most of these are instances on types B itself defines. A could use
  one only after naming the type, which the ilean would record.
- **Orphan instances.** These are the real risk: an instance whose class and type both come from
  elsewhere. One example is `Representations.lean:456`, an instance of `Zero (LieAlgebraOf G)`, where
  `LieAlgebraOf` is defined in `Connection.lean`.
In the other 91, B declares no instance, and 12 of them only derive instances on their own types.
For these 91 the instance blind spot cannot explain the finding; unnamed `simp` lemmas or notation
still could. The integrator's verifiers found the 26 extra rows first, with their own scan
(`PhysProof-scratch/claude-integrate-2026-11-09/review3/adv/tools/inst_scan2.py`). The counts above
are reproduced by `finding-audit.py`.

Whether a curated edge with no named use should be removed, re-annotated (for example as "analogy"
or "parallel"), or backed by a real use is an editorial question for each module's owner. This run
recommends none of those changes.

## Files
- `decl-report.json`: the `--decl` report, with every import-without-use and command-only edge.
- `finding-audit.json`, `finding-audit.py`: the heuristic audit above.
- The code change is in `scripts/edge-provenance-diff.py`: `load_uses`, `run_decl`,
  `COMMAND_PSEUDO_DECLS`, the `--decl` options and the extended `--self-test`. The default
  behaviour without `--decl` is unchanged.
