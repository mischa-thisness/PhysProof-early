# Finite generation and center of concrete octonion automorphisms

The new leaf proves an explicit six-factor expression for every actual octonion automorphism using three fixed conjugate quaternion families. It follows that the pointwise quaternion stabilizer normally generates the full group, and that a normal subgroup containing that stabilizer is the full group. A separate coordinate argument proves that the common centralizer of grading, half-turn, cycle, and quaternion exchange is the identity, so the center is trivial.

Final validation passed: the targeted wrapper built 2,348 jobs, with the leaf taking 6.5 seconds and no warnings. All seven pure-kernel guards passed. The six-factor decomposition, normal-closure equality and center theorem each print exactly [propext, Classical.choice, Quot.sound]. The source-bound receipt records the final source hash, predecessor hashes, command, environment and private raw-log hashes; build-summary.txt preserves actual compact output. diagnostics.txt records the failed elaboration and style-repair attempts as well as the passing outcome.

The factorization retains the actual parameters from the existing normalization proof: three factors normalize the image of I, two factors fixing I normalize the image of J, and the residual automorphism belongs to the pointwise quaternion fixer. Its exact classification supplies the sixth factor. There is no continuous-choice premise and no assumed orbit surjectivity or normal generation.

For the center argument, commuting with grading and half-turn confines the image of I to a real multiple aI. The cycle determines the same coefficient on J and K. Multiplication IJ=K gives a=a², while norm preservation gives a²=1, so a=1. The automorphism therefore fixes the first quaternion summand pointwise. Commuting with the explicit exchange of J and L also fixes L; the stabilizer classification then makes the automorphism the identity.

These results do not prove simplicity. The remaining obligation is to force an arbitrary nontrivial connected closed normal subgroup to contain the quaternion fixer, or construct another route to the same full-group conclusion. A nonidentity commutator in the normal subgroup need not lie in that fixer. No existing axiom is removed or restated.

Base: 619e8672f6fc53c242532cc5d6f78758492800cb. The parent explicitly reviewed the connectedness predecessor and authorized this dependent checkout because its concrete coordinate families supply the factorization. Dependency task: octonion-connected-2026-10-23. Both submitted predecessor leaves remain unchanged.

Only PhysProof/Algebra/LieGroup/OctonionAutomorphismGeneration.lean and META/octonion-generation-2026-10-23 are owned. Assigned session: 1014. Agent: Codex octonion generation worker. Builds use a private reflink dependency cache, LAKE_NO_EMIT=1 and LEAN_NUM_THREADS=2. The worker does not perform lifecycle, root import, canonical integration, or publication.

The inline controls instantiate the decomposition on quaternion exchange, prove that the quaternion fixer is nontrivial by exhibiting grading, prove that exchange is outside that fixer, and show grading is noncentral. These checks distinguish the result from generation by the whole group or by a trivial subgroup.

Authored reflection: the connectedness proof had already built a finite algebraic factorization, but its exported path theorem hid the parameters. Retaining those witnesses yields a useful normal-generation theorem without requiring a Lie manifold. It also makes the exact next gap visible: generation from the quaternion fixer is proved, while forcing an arbitrary normal subgroup to contain that fixer remains unproved.

In plain language, the three quaternion families act like adjustable coordinate rotations: five rotations align two selected axes, and one final rotation corrects the remaining freedom. The analogy describes this factorization, not simplicity of arbitrary normal subgroups. Confidence in this analogy: 95/100.

Integration requires the connectedness predecessor and root import PhysProof.Algebra.LieGroup.OctonionAutomorphismGeneration, followed by the coordinator's combined full build. Local targeted validation with reused dependency artifacts does not establish a clean external kernel replay, canonical integration, or publication.
