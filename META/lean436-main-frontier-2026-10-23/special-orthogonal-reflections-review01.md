# Independent review of SpecialOrthogonalReflections

Reviewed the frozen coordinator source against `5f91241f9d0a57df30a5faef747b3d055d30cff5`. The reviewed source SHA256 is `5d2853d99a926d534498789facecfa6267359a8b7cf78bd416dbacbcb4716ff0`. Root ownership remains with `lean436-special-orthogonal-reflections-2026-10-23`; this reviewer made no source or root-worktree edits.

**No preservation concerns found.** A byte comparison verifies that exactly two prescribed replacements account for the entire diff, both within existing theorem proof bodies. All 25 declaration headers (including declarations with same-line attributes), all seven computational declarations and their bodies, and all 18 assertion commands are unchanged. Imports and options are unchanged; there are still zero `sorry` tokens and zero axiom declarations.

In `matrixHom_orthogonal`, the original Mathlib orthonormal-basis theorem still supplies the same unitary matrix fact. The same three simplifications turn it into real orthogonality. The new `convert h using 1 <;> rfl` explicitly connects the standard-basis matrix representation with the existing `matrixHom` representation; the conversion obligations use definitional equality. No basis, transpose order, matrix representation, premise, or conclusion was changed.

In `exists_even_reflection_factorization`, the proof still transports the same Cartan–Dieudonné factorization through the unchanged monoid homomorphism and preserves the list/product order. Removing `reflectionMatrix` from the simplifier list avoids unnecessary expansion of the unchanged wrapper `matrixHom n ((ℝ ∙ v)ᗮ.reflection)`. The zero-factor filtering, nonzero-factor condition, dimension bound, determinant argument and evenness conclusion are untouched.

`special-orthogonal-reflections-review.json` records hashes and checks; `special-orthogonal-reflections-reviewed.patch` records the exact reviewed diff. This is independent source and representation review, not an independent compilation or kernel replay. Root build41 was in progress when this review was requested; this reviewer has not claimed its outcome.
