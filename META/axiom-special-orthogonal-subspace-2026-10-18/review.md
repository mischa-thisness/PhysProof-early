# Independent read-only review

Reviewer: Codex physics worker /root/axiom_triage_physics.
Source SHA256: c927cd22866dd0a5e24944cbcbfbf62ac2518de2afa63d714748c72fac8b146a.

The orientation correction works in every ambient dimension. K=bottom forces
L=bottom and is handled by identity. Otherwise a nonzero v in K gives a
hyperplane reflection of determinant -1 that preserves K, including K=top.
Precomposing corrects orientation without changing the subspace image.

The range converse proves determinant(restriction)=1 from det_extend and
extend_restrict. The conjugate-range equivalence and normal-subgroup propagation
use the correct V A V^-1 direction. The SO(3) control uses the actual -I_2,
proves determinant one and nonidentity, and preserves nonidentity by injectivity.
No new axioms, sorry or SOConnectivity imports were found. No changes requested.

This review is source inspection, separate from the local targeted build.
