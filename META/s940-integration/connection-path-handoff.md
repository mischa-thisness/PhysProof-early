# Connection-to-path scout, session 940

Read-only scout: Codex plaquette-path proof worker. This is a proposed later unit, not a compiled connection theorem.

Use actual `LatticeRectangle.Site/Edge` consumed by WilsonPlaquetteGraph, not the older LatticeGaugeTheory scaffold. For C : Activation(torusPlaquettes d L), define Active C p by plaqTuple p membership in C. LinkStep C e f means some active plaquette contains both links in plaqEdges. LinkReach is its reflexive-transitive closure. Cluster C S consists of links reachable from S, including S by reflexivity. Connected C S T means a reachable pair of links, one in each support. Define touching S = S.biUnion plaqsThrough.

Minimal acceptance: Connected iff the supports overlap OR there is an actual simple plaqGraph path from touching S to touching T whose support's tuple image is contained in C. Also prove cluster contains S, is closed under crossing active plaquettes, and is the least such link set. Every active plaquette is then either wholly inside the cluster or disjoint from it, the needed swap closure.

Route: induct on ReflTransGen, maintaining equality or reachability in the induced active plaquette graph. Adjacent witness plaquettes share the intermediate link; equal plaquettes use Reachable.rfl, unequal ones satisfy actual Adj. Reachable.elim_path followed by Path.mapEmbedding (Embedding.induce _) yields an actual simple path; support_map retains activity. Existing torus_path_tuple_card gives length+1 distinct tuples. Walk.toPath/support_toPath_subset is an alternative.

Use extended graph distance edist : N-infinity for the infimum between touching sets. Empty incident sets give infinity. Avoid dist, whose disconnected value is zero. Walk.edist_le gives cutoff m <= path length from m <= support separation. No comparison to a site-coordinate metric is supplied yet.

Endpoint count: touching(S).card <= S.card * (2*(d-1)), via card_biUnion_le and card_plaqsThrough_le. pathCount already sums endpoints, so do not multiply by T.card unnecessarily.

A later generic probability lemma may assume the explicit prescribed-mark bound for every R subset torusPlaquettes. With disjoint supports, m <= separation, q >=0, Dq<1, connection mass is at most ofReal(touching(S).card*q*(Dq)^m/(1-Dq)). Use measure_iUnion_le, measure_biUnion_finset_le and fixed-length path finsets. ofReal_tsum_of_nonneg requires the existing explicit Summable theorem. Actual single/two-copy specializations are separate theorems, the latter waiting for the actual union-law worker.

Controls: empty C gives exactly support overlap; isolated initial links remain in cluster; disjoint links on one active plaquette connect via a length-zero plaquette path charged once. On d2,L1 the sole plaquette has only two distinct links, not four. d<=1 has no plaquettes but still detects overlap. Require NeZero L: ZMod0 is the integers, not an empty finite torus. Repetitions cannot earn extra powers. Empty supports give empty connection. Covariance and decay are outside this combinatorial unit.
