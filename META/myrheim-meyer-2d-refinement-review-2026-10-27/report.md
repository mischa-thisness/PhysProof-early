# Tested 2D Myrheim–Meyer specification refinement

The candidate replaces the undefined `MyrheimMeyer2dHolds` proposition with a concrete statistical statement for every nondegenerate causal diamond in 1+1 Minkowski spacetime. Its compatibility declaration `MyrheimMeyer2dHolds.placeholder` becomes a proved theorem. `myrheimMeyer_2d` keeps its existing public name and syntactic type. This is an explicit change of specification, not a claimed equivalence to the inaccessible former opaque proposition.

The old prose said every realized finite sample had exactly half its pairs related. That reading is false: the actual construction supplies two-point samples with fractions zero and one in every diamond. The proposed statement proves all of the following using the constructed normalized ambient-volume law:

- Two independent points are comparable with probability 1/2.
- Every fixed iid sample size n ≥ 2 has mean ordering fraction 1/2.
- Actual Poisson sampling with mean size r has mean directed pair count r²/4.
- Its unconditional mean fraction is `(1 − exp(−r) * (1+r))/2`, with empty and singleton samples contributing zero.
- At positive r, conditioning the actual Poisson law on at least two points gives mean fraction 1/2.

The actual Poisson law has previously proved equality to finite-volume sampling at density times the diamond's volume. Integrability, positive probability of the conditioning event, almost-sure distinctness, and membership in the specified diamond are earned by the fixed prerequisite construction, rather than supplied as premises of this interface.

The generic-dimensional formula and convergence of a dimension estimator remain open. The separate general-manifold expected-count axiom, generic dimension axiom, finite deterministic `Sprinkling` structure, and their existing signatures are preserved. This candidate neither equips that legacy skeleton with a probability law nor claims arbitrary curved-manifold statistics. Only this one named axiom would be replaced; canonical counts have not been changed.

The exact predecessor is signed worker commit `15f3a1d754edf76c27396a677452cc8468f95677` (actual Poisson diamond statistics), following `c2957e27a75ab5ff6da64efeaa2194f577f9a64a` (all geometric diamonds) and `ef1151e2d8830a76e917aa617138094c1119b738` (unit model). These are worker submissions, not a claim of canonical integration.

## Concrete review material

- [Current candidate source](../../PhysProof/Foundations/Pregeometry/Sprinkling.lean)
- [Exact patch against the fixed predecessor](candidate.patch)
- [Decision and scope](proposal.json)
- [Validation receipt](validation.json)
- [Independent semantic/source/API review](peer-review.json)
- [Diagnostic disclosure](diagnostics.json)
- [Scanner adjudication](scanner-adjudication.json)
- [Complete attempted-source/log/terminal receipt manifest](retention-manifest.json)

Candidate source SHA-256: `dd1bc94233c1be7e8ae72735c377355a48ed1318f157106f46af37eac52af4e3` (404 lines).

Both attempts passed the unchanged build wrapper. The final source was compiled with its sole direct importing module using `taskset -c 16,17 bash scripts/lake-build.sh PhysProof.Targets.PregeometryTarget`, under an unassigned worker identity with `LAKE_NO_EMIT=1`, private cache and two Lean threads. The final result was **8,416 jobs passed**. Five new strict dependency guards and four printed export closures permit only `propext`, `Classical.choice`, and `Quot.sound`.

The final raw output has **2,209 warnings**, including four inherited admission warnings in `Soundness.lean:574`, `Connection.lean:1598`, `Connection.lean:1620`, and `LCQFT.lean:587`. Three line-length warnings in `Sprinkling.lean` concern exact unchanged source lines. There are zero new candidate diagnostics, errors, or PANIC messages. The selected export closures are clean; the imported environment as a whole is not claimed admission-free.

All 2,662 other baseline Lean/configuration files equal their exact predecessor blobs. Four build/config files and ten clean pinned dependencies are bound. Both complete attempted sources, raw logs and terminal receipts are retained as six deterministic gzip files; the old source and exact patch are also preserved. This is an incremental targeted/direct-importer check, not a full build, independent external-kernel replay, or public deployment.

Independent review read the full diff and the actual predecessor APIs, and passed the mathematical meaning, normalization, positive conditioning event, compatibility and unchanged opaque boundaries. The review is bound to the exact candidate source; it does not substitute for the separately retained compiler receipts.

The change awaits an explicit semantic decision because `DIRECTIVES.md:152–155` says that changes to Lean statements remain gated. The tested candidate is isolated and claimed. `proposal.json` is a task-local proposal for the named integrator to reconcile into the canonical queue. Approval permits normal signed worker submission of the bounded candidate; canonical integration, full build, dashboard smoke and publication are separate responsibilities.
