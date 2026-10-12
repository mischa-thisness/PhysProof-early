# Actual union-law connection probability

Author: Codex connection-bound proof worker.
Investigation: `m2-connection-bound-2026-10-12`.
Initial session: unassigned, with `LAKE_NO_EMIT=1` and no emitter fallback.

The coordinator approved this unit at exact reviewed signed merge `5bab42e55b589771a3484391b51afef91f7ee400`. It combines dependencies `m2-activation-connectivity-2026-10-12` and `m2-two-copy-union-2026-10-12`; the new managed worktree is `/home/mischa/.codex/worktrees/m2-connection-bound/PhysProof`, branch `codex/m2-connection-bound`.

The only Lean scope is `PhysProof/Physics/QFT/Constructive/WilsonActivatedConnectionBound.lean`; evidence is confined to this directory. The main target is the actual constructed two-copy union law's connection probability for disjoint link supports, retaining an arbitrary measurable configuration-pair event H and its undivided mass factor. No independent activation model substitutes for that law.

For q2=activationBound(2*beta), D=4*(2*(d-1)-1), beta>=0, D*q2<1, and a natural cutoff m bounded by the extended graph distance between all touching endpoint plaquettes, prove

`K(H x connection(S,T)) <= ofReal(touching(S).card*q2*(D*q2)^m/(1-D*q2)) * K(H x univ)`.

The degree is the existing proved torus degree bound. Replace touching(S).card by S.card*2*(d-1), and specialize four dimensions to beta<1/80. Enumeration already counts all terminal plaquettes, so no T.card factor is introduced.

Proof route: finite union bound over endpoints and actual simple fixed-length walks; apply unionJoint_prescribed_links to their distinct tuple supports; use the connection-to-path bridge and Walk.edist_le to obtain length=m+k; bound the countable union over k. Use summable_pathWeight_tail before ENNReal.ofReal_tsum_of_nonneg, then the existing real geometric tail. The conditioned factor remains multiplicative, including zero conditioning mass.

Controls: empty supports; beta zero gives zero for disjoint supports and exactly the conditioning mass for overlapping supports (one only when H=univ); stationary paths have one active mark; disconnected endpoint distance gives an empty event; a concrete empty graph demonstrates edist=infinity rather than dist's disconnected zero.

Mathlib source APIs inspected: measure_biUnion_finset_le, measure_iUnion_fintype_le, measure_iUnion_le, ENNReal.tsum_le_tsum, ENNReal.tsum_mul_right, ENNReal.ofReal_tsum_of_nonneg, Set.prod_iUnion, Walk.edist_le, ENat.coe_le_coe and Nat.exists_eq_add_of_le. Existing declaration/proposal/attempt searches found no duplicate of this target.

Preparation status: source/API work only. The coordinator owns the compiler/cache slot through session 941 publication; no cache setup or compilation is authorized yet. Existing statements, root import and lifecycle records remain untouched. This unit proves probability bounds only; swap invariance and covariance comparison remain separate work.

Plain-language gloss: a connection between disjoint supports must pay for every distinct tile along a route. Sum those route costs, even after restricting the pair of fields to a specified measurable event. Analogy confidence: 94/100; the route weights bound the actual auxiliary connection probability, not yet the physical covariance.

Additional explicit controls: zero conditioning mass implies zero connection mass by event containment for arbitrary coupling; a separated cutoff at least the finite vertex cardinality makes the connection event empty, also at arbitrary coupling. Positive-coupling controls retain the d4 side3 m0 bound 3/10 and add actual SU(2), d2 side3 horizontal links displaced by one in x, m1,  beta 1/160, with upper bound 1/180. The touching-set disjointness is a pure-kernel `decide` goal, and all three new statements are guarded. These are source drafts pending the reserved compiler slot.

Build follow-up: the coordinator explicitly cleared private cache setup and targeted compilation while canonical publication continued. Both PHYSPROOF_SESSION_ID and SESSION_ID were unset, with LAKE_NO_EMIT=1. Build02 passed all 3323 jobs with no new-module warning, and all 19 pure-kernel guards passed. Build01 exposed only proof elaboration issues (finite ENNReal conversion, multiplication orientation, and normalization); theorem statements were preserved. The heavy slot was released immediately after the passing build. These builds remain attributed to the unassigned investigation even if a later session is assigned.
