# Activated connectivity: combinatorial subunit

Author: Codex activated-connectivity proof worker.
Investigation: `m2-activation-connectivity-2026-10-12`.
Initial session: unassigned; `LAKE_NO_EMIT=1`, with no emitter fallback.

The explicitly reviewed predecessor is `55ebe843d983d621e74d3f3020a8eb4117912e93`, the U5 plaquette-path branch on the U3 activated-measure integration. This related dependency supplies actual marks, the torus plaquette graph and its simple-path support count. The registry dependency is `m2-u5-plaquette-paths-2026-10-12`.

Implement only `PhysProof/Physics/QFT/Constructive/WilsonActivatedConnectivity.lean`, with evidence in this META directory. Define actual link steps through marked plaquettes, their reflexive-transitive reachability, clusters of finite link supports, support connection and incident plaquettes. Prove that connection is precisely direct support overlap or an actual active simple plaquette path. Prove that clusters contain starting links, are the least sets closed under active plaquettes, and meet every active plaquette wholly or not at all.

The source proof will build a plaquette walk from the link reachability derivation, compress repeated vertices with Mathlib `Walk.toPath`, and retain active support with `support_toPath_subset`. This is equivalent to the previously scouted induced-graph route while using fewer subtype transports. The mapped tuple support has length plus one distinct plaquettes by the reviewed U5 theorem.

Controls: empty marks reduce connection to overlap; empty supports cannot connect; isolated links remain in their source cluster; two distinct links on one active plaquette connect by a length-zero plaquette path; the one-site 2-D torus has two distinct plaquette links, not four. `[NeZero L]` is explicit: `ZMod 0` is not a finite empty torus. No statement assumes four distinct plaquette links.

Mathlib sources inspected read-only: `Logic/Relation.lean` (`ReflTransGen`, `head`, `tail`, `trans`, `cases_head`); `SimpleGraph/Walk/Operations.lean` (`support_concat`); `SimpleGraph/Paths.lean` (`toPath`, `support_toPath_subset`); and the existing graph/path modules. No pre-existing declaration or sorry attempt matched the new target.

No probability union bound, distance generalization, covariance comparison or correlation decay is included. Existing theorem signatures and historical open statements remain unchanged. Preparation status: cache setup and compilation are waiting for the coordinator's explicit heavy-slot clearance; source preparation is not build evidence.

Plain-language gloss: start with the actual links an observable reads, then flood across each activated tile touching a reached link. A connection either shares an original link or leaves a route of distinct activated tiles after loops are removed. Analogy confidence: 95/100; activation marks are auxiliary mathematical variables, and this combinatorial construction alone says nothing about covariance.

Session assignment followup: the coordinator explicitly assigned session 941 after preparing the first draft. The original claim remains recorded as unassigned. Future commands use the assigned session. Compiler/cache permission is still withheld pending the coordinator and two-copy worker's checks; no build has run for this draft.
