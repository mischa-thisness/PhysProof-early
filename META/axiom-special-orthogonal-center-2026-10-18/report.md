# Center and parity support for SO(n)

Checked prerequisite build03 passes 8273 jobs and seven pure-kernel guards.
The module proves the scalar characterization of the center for n>=3, proves
that it is finite, and proves that every connected subgroup contained in it is
bottom. The concrete topology is the existing matrix subtype topology; a local
T1 instance unfolds that definition, and the finite connected discrete subgroup
is singleton. No closedness premise is needed or introduced.

The additional coordinate lemma `eq_scalar_of_orthogonal_line_block` takes a=1,
Odd b, a block shape diag(C,mu I_b), orthogonality, and determinant one. It proves
the full matrix scalar. The proof extracts mu squared=1, writes the 1x1 block
as c I, and uses the determinant and odd parity to force c=mu.

The center controls exhibit the genuine nonidentity -I_4 and prove the SO(4)
center is not connected, so connectedness cannot be omitted from the topological
conclusion. An initial low-confidence scan flags the equality ha:a=1 because
`subst a` uses it without spelling its name; it is logically essential and will
be referenced explicitly in the final source.

This is support, not an independent retirement. The reviewed dependency is
56c6ab33494a8dfe398ae2b41130043055dafdde, merged from the fresh origin/main base
3aecebab5513f1cbebc199eb30ebd2efe37c6e10. Work uses a private COW cache, explicit
worker identity, no assigned session and LAKE_NO_EMIT=1. No canonical lifecycle,
report or publication operation was performed. Failed build01/02 logs are
retained: missing explicit T1 unfolding, a closed numeric normalization, and a
reserved identifier in the block lemma. The mathematical premises were preserved.
