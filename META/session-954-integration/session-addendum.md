# Session 954 followup — completing link reflection

Author: Codex link-reflection coordinator. Investigation: `wilson-link-reflection-2026-10-13`.

Mischa subsequently authorized Stage B with “make session and do it.” The startup reused session 954 because the Stage A journal was still on its submitted branch. This dated followup preserves the earlier checkpoint and supersedes its pending Stage B decision.

The finite-lattice proof now includes odd extents. For the original normalized SU(2) Wilson law on the four-dimensional torus of side four, distinct directions, beta > 0 and 0 <= I,J <= 4, Lean proves `W(1,1)^(I*J) <= W(I,J)` and hence strict positivity. The 3x3 case is included.

The essential correction was to split crossing links into independent Haar half-links. Arbitrary dependence on a raw crossing link would make the proposed positivity statement false because reflection inverts it. The proved doubled law pushes forward to the original law with the same partition function. The full action factors into identical half weights and a positive exponential kernel, accounting for both periodic cuts. Matrix Cauchy–Schwarz gives `W(I,2)^2 <= W(I,1) W(I,3)`; the site-reflection doubling bound and an explicit zero case then give the cubic lower bound.

All nine new modules are independently reviewed, with 238 strict kernel guards and only the three standard Lean axioms. The full new dependency chain passed 3395 jobs and the pre-integration root passed 9036. Existing interfaces and unrelated admissions are preserved. A slow continuity elaboration was repaired by proving the scalar density continuous first, then composing with the action and gluing map; the final compile needed no increased heartbeat limit.

## In plain language

Cut a crossing link into two independent pieces, like joining two matching handles. The reconstructed field has exactly the original probability law. Pairing one half with its reflection then produces sums of squares, which provide a positive lower bound for the odd rectangles as well as the even ones.

Analogy confidence: 93/100

Breaks down where: The handles are group-valued random variables, and the squares arise after matrix expansion and integration. The proof concerns a finite four-site torus, not arbitrary lattices or continuum Yang–Mills.

## Evidence and next decision

The source-complete evidence is in `META/wilson-link-reflection-2026-10-13/review/validation.json`, and signed submitted tip `37a7b243e166f91e400e59c8946d5083099179b6` preserves every worker's submitted ancestry. Main integration and public code/data verification are separate later records. General even lattice size still requires interval-support mathematics and a strict seed at that size; no mass-gap or infinite-volume result is asserted.
