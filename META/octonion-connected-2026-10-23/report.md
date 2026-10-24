# Path connectedness of the concrete octonion automorphism group

The new leaf proves `joined_one_aut (g : Aut) : Joined 1 g`, installs `PathConnectedSpace Aut`, and exports `aut_connected : ConnectedSpace Aut`. It discharges the actual connectedness obligation of the existing octonion automorphism carrier. It does not assume the compact-simple G₂ instance, a transitivity theorem, surjectivity of a parametrization, or any result from `SOConnectivity`.

The proof first constructs the signed coordinate exchange P sending J↔L, K↔IL, fixing I, and negating JL and KL. Its multiplication-preservation proof is checked directly in real coordinates. The existing unit-quaternion family F(q)(a,b)=(a,q*b) and its conjugates by P and C²P supply the necessary rotations. Quaternion normalization handles zero input explicitly and otherwise uses q=norm(b)⁻¹ • (u*star b), so there is no hidden nonzero-coordinate restriction.

Two factors fixing I send any imaginary x to aI+tJ with t nonnegative. A third conjugate factor sends any unit imaginary x to I. When x is perpendicular to I, the first two factors already send it to J. For an arbitrary automorphism g, normalize g(I), then normalize the image of J while fixing I. Preservation of the I coordinate follows from real parts of multiplication with I, so no new inner-product framework is assumed. The residual automorphism fixes I,J,K=I*J and the real unit, hence fixes the full quaternion subalgebra pointwise. Its path to identity comes from the reviewed stabilizer theorem. Paths of the normalizing factors compose and invert to give a path to g.

These parameter choices do not need to be continuous: each chosen factor lies in a previously proved continuous image of the quaternion unit sphere. Conjugation sends identity paths to identity paths even before a path to the conjugating element is known. This avoids both Cayley-frame extension and local-section prerequisites.

Validation: final targeted wrapper build passed2347 jobs, leaf4.8 seconds, no warnings. All8 pure-kernel guards passed. `joined_one_aut` and `aut_connected` each print exactly `[propext, Classical.choice, Quot.sound]`. `build-summary.txt` preserves compact actual output, `diagnostics.txt` records repaired elaboration failures, and `validation.json` binds the build to the exact source hash and private raw logs.

Base: f9282165a85830021a93f40a1e0d924117854a89

This is an explicitly authorized dependent checkout of the reviewed, fixed `octonion-stabilizer-2026-10-23` submission. That worktree and all its source remain unchanged. Only `PhysProof/Algebra/LieGroup/OctonionAutomorphismConnected.lean` and this META directory were written. The investigation remains unassigned: session unset/null, `LAKE_NO_EMIT=1`, `LEAN_NUM_THREADS=2`. No lifecycle, root import, canonical integration, or publication was performed.

This is local targeted-build evidence using a private reflink cache, not a clean external replay or combined canonical build. Integration requires the stabilizer predecessor first, then this fixed submission and root import `PhysProof.Algebra.LieGroup.OctonionAutomorphismConnected`. Simplicity remains separate and unproved; no existing axiom was removed or restated.
