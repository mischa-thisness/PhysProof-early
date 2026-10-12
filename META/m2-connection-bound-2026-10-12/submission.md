# Actual connection-bound worker submission

Author: Codex connection-bound proof worker. Investigation: `m2-connection-bound-2026-10-12`. Claim, source preparation, private cache setup and targeted compilation were explicitly unassigned. The coordinator authorized the private build slot while canonical publication continued. Both session environment variables were unset, and `LAKE_NO_EMIT=1` suppressed emissions; this evidence has session null and must retain that chronology after any later assignment.

The new module bounds the actual two-copy union mark's connection event between disjoint link supports. For nonnegative beta, q2=activationBound(2*beta), actual graph degree bound D=4*(2*(d-1)-1), D*q2<1, and a natural cutoff m no larger than every touching-endpoint extended graph distance, it proves

`K(H x connection(S,T)) <= ofReal(touching(S).card*q2*(D*q2)^m/(1-D*q2)) * K(H x univ)`.

H is an arbitrary measurable event on the pair of link configurations. Its undivided mass remains a factor throughout the proof. The actual connectivity bridge extracts a simple plaquette path with n+1 distinct marked tuples; unionJoint_prescribed_links supplies its weight. Fixed-length enumeration already sums over every terminal plaquette, so only the starting-support incidence is charged. The source-cardinality corollary replaces touching(S).card by S.card*2*(d-1), and the four-dimensional corollary gives the explicit doubled-weight interval beta<1/80. A separate H=univ corollary states the actual connection probability bound.

The distance hypothesis uses edist in natural numbers with infinity. Disconnected endpoints yield an empty connection event, rather than being assigned distance zero. The real weighted path series is explicitly proved summable before converting its sum to ENNReal.

The exact reviewed related predecessor is `5bab42e55b589771a3484391b51afef91f7ee400`, combining dependencies `m2-activation-connectivity-2026-10-12` and `m2-two-copy-union-2026-10-12`. The branch is `codex/m2-connection-bound`; the registry pins the exact submitted commit. Only `PhysProof/Physics/QFT/Constructive/WilsonActivatedConnectionBound.lean` and this META directory are owned. No existing Lean statement, root import, canonical report or lifecycle record changed.

Validation: `bash scripts/lake-build.sh PhysProof.Physics.QFT.Constructive.WilsonActivatedConnectionBound` exited 0 with 3323 jobs; the actual new module built in 2.2 seconds with no module warnings/errors. All 19 pure-kernel guards passed. The complete successful wrapper log is losslessly preserved as `build-final.log.gz`; `validation.json` binds its compressed/uncompressed hashes and the final source hash, also listed in `source.sha256`. `build-final-excerpt.log` is explicitly an excerpt. Earlier raw attempts remain in this worktree's private Git-admin build-history directory. The first attempt required elaboration repairs only; all theorem statements were preserved.

Controls include empty source, stationary one-plaquette activation, direct overlap giving exactly the conditioning mass, zero coupling with disjoint supports, zero conditioning mass at arbitrary coupling, and cutoff at least the graph's vertex count giving an empty event at arbitrary coupling. The actual SU(2) examples include the one-site degenerate torus, a positive-coupling four-dimensional bound 3/10, and a positive-coupling positive-distance two-dimensional side-three bound 1/180 for horizontal links displaced by one in x. Touching-set disjointness in the last example is checked by kernel decide. These examples give upper bounds, without asserting a positive-mass lower bound.

Final independent read-only source/evidence review is recorded in validation.json. It does not substitute for compilation. The worker performed the targeted build; the integrator owns full-project checks.

Remaining work: measure-preserving cluster swap, covariance comparison, and any derived correlation decay remain separate units. No physical covariance bound, continuum limit or mass gap is claimed; the historical area-law statement remains unchanged and open.

Integrator action: review and merge the registry's fixed SHA, add `import PhysProof.Physics.QFT.Constructive.WilsonActivatedConnectionBound` to the root if accepted, then perform full integration validation. Source push/submission, integration, and publication are distinct statuses.
