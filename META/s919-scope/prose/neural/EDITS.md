# s919 prose pass, cluster `neural` (append-per-edit log)

Scope: comments, docstrings, NARRATIVE, PLAIN and @dashboard text only, in
NeuralVerification.lean, NeuralGapDetection.lean, NeuralApproximation.lean,
CybenkoLemma1.lean, SignedRiesz.lean, AnalyticVector.lean. No declaration,
statement, proof, import, attribute or guard line touched. No build run.

Evidence base: META/s919-scope/landing/{eigen,uat,relu}/FOLLOWUPS.md,
landing/{uat,relu}-check/FOLLOWUPS.md, landing/DIGEST.md (reviewer nits a, b),
and the root pins in PhysProof.lean (the s919 retirement block, which pins
`neural_extends_bf_gap_detection_unconditional` with `assert_pure_kernel`).
The capstone's kernel-three closure is derived: its measured pre-landing
closure was K3 + hermitian_eigenvalues₀_continuous + the UAT axiom, and both
were measured K3 theorems after their landings.

## NeuralGapDetection.lean

1. Weyl section doc, CauchyInterlacing paragraph (was ~:143-148). Old: "would need a
   complexification bridge (the eigenvalues of A.map ofReal against those of A) that
   neither Mathlib nor this project has". New: "multiplicity-aware complexification
   bridge: equality of the eigenvalue multisets"; names the Mathlib ingredients
   (Matrix.charpoly_map, Matrix.IsHermitian.charpoly_eq) and FiniteDimSpectral's
   spectrum-set-level RatHermitian bridge; "session 919 found no statement of the
   multiset bridge". Why: reviewer nit (b), DIGEST eigen-check; old wording over-claimed
   absence (a set-level bridge exists). Names verified by grep.
2. Main-theorem docstring of neural_extends_bf_gap_detection_unconditional. Old: UAT
   closure "carried the Mathlib-debt axiom ... when session 919 measured it". New: carried
   it until s919, when it was proved under the same name (Stone-Weierstrass on ridge
   cosines, ShallowRelu); added paragraph: both axioms retired s919, closure is the kernel
   three, pinned assert_pure_kernel at the root. Why: reviewer nit (c).
3. Guard-block comment above the s919 pins. Old: "the five consumers that carried the
   axiom are pinned". New: "five of the six consumers ... pinned here. All six are pure
   kernel after s919; the sixth (neural_extends...) also carried the UAT axiom, its pin
   sits at the root". Why: reviewer nit (a); the guard lines themselves untouched.
4. NARRATIVE (single long line). Appended one sentence: the UAT rested on
   multivariate_continuous_to_shallow_relu_uat_axiom until s919 proved it, so with both
   retired the capstone is pure kernel (pinned at the root). Why: NARRATIVE described only
   the Weyl retirement; capstone status now differs.

## NeuralApproximation.lean

5. @dashboard `diffRationale:` (one long line, already >100). Old: "depend on
   NeuralVerification.lean's sorry'd universal_approximation_scalar". New: names
   universal_approximation_scalar_unconditional (proved s249) and adds that the
   multivariate shallow-ReLU lift was a Mathlib-debt axiom s348-s919, proved here.
   Why: uat FOLLOWUPS §3 pre-existing stale item (the scalar UAT has no sorry).
6. `universal_approximation_certified` docstring. Old: "The proof (sorry'd) would follow
   from Cybenko's theorem ...". New: conditional form (no sorry), certificate is a
   hypothesis; unconditional statement is universal_approximation_certified_unconditional,
   whose last axiom was proved s919 (kernel three). Why: uat FOLLOWUPS §3 pre-existing item;
   closure of the _unconditional form is measured K3 in uat FOLLOWUPS §4.
7. `coordPolynomialFunction_uniform_relu_approximable` docstring. Old: "This is the residual
   axiom after ...". New: "This was the residual axiom (sessions 345-347) after ...". Why:
   present-tense false since s348 (its own later paragraph already says theorem).
8. Shallow-UAT section doc, "textbook route" paragraph. Old: "Its prerequisites are tracked
   in-house in SignedRiesz.lean and CybenkoLemma1.lean". New: both are proved in-house
   (signed RMK in SignedRiesz.lean; CybenkoLemma1.relu_discriminatory_axiom, an axiom until
   s919); the proof below uses neither. Why: relu landing proved the second prerequisite;
   SignedRiesz has no sorry/axiom (grep) and relu-check measured signed_riesz_nonzero_measure K3.

## CybenkoLemma1.lean

9. @dashboard `relevance:` (one long line). Old: "second of two named prerequisites ... for
   the Hahn-Banach route to the UAT axiom ... in MathLibDebt.lean; both now proved". New:
   "Planned (s402 charter audit) as ..."; adds that s919 proved the UAT axiom by another route
   (Stone-Weierstrass on ridge cosines, NeuralApproximation.lean) using neither prerequisite,
   so this file is off that path, stands on its own terms, and no Lean declaration consumes it.
   Dropped "in MathLibDebt.lean" (the ledger edit is another agent's; avoid stating its state).
   Why: uat FOLLOWUPS §3; relu-check §5 (carriers = itself only).
10. @dashboard markdown body (after "both named prerequisites ... are now proved"). Added: the
   UAT itself was proved s919 by another route that uses neither.
11. Lean module docstring, after "(closed session 419)". Added a paragraph: s919 retired the UAT
   axiom by a different route (ShallowRelu); this file is no longer on its retirement path; the
   discriminatory property remains correct on its own terms, proved here the same session.
12. "How it composes" section, after step 6. Added: no Lean file assembles steps 1-6; this file
   does not import SignedRiesz.lean; the project's UAT is proved without steps 3 or 5. Verified
   by the import list and grep.
13. PLAIN paragraph. Old: "that pins down the credits and the debits separately". New: credits
   and debits put the same ink on each side of every line, which forces them to be the same
   smear, then disjointness empties both. Why: relu-check reviewer nit 4 (proof gets equal
   half-space masses then P = N, not separate determination). confidence/breaks unchanged.

## SignedRiesz.lean

14. @dashboard `relevance:` (one long line). Old: "the first of two named prerequisites for
   retiring the Cybenko UAT axiom (... in MathLibDebt.lean) ... CybenkoLemma1.lean consumes the
   corollary." New: "planned (s402 charter audit) as the first of two ..."; s919 proved that
   axiom by a different route not using this file; "No Lean file outside this one uses the
   corollary; CybenkoLemma1.lean ... does not import this module." Why: the consumes-claim was
   false before and after s919 (relu FOLLOWUPS §3; verified: CybenkoLemma1 imports list has no
   SignedRiesz, and grep finds signed_riesz_nonzero_measure outside this file only in prose).
15. @dashboard markdown body. Old: "This is the measure-theoretic half of the in-house
   retirement path for the Cybenko UAT axiom." New: "It was planned as ...; session 919 retired
   that axiom by a route that does not use it". Why: uat FOLLOWUPS §3 (:32-33).
16. Lean module docstring (:71-74). Appended: s919 retired the UAT axiom by a different route
   (ShallowRelu, NeuralApproximation.lean) not using this file; the representation theorem
   stands on its own terms. Why: uat FOLLOWUPS §3 (:71-74).
17. `signed_riesz_nonzero_measure` docstring. Old header "(statement only)" and "(CybenkoLemma1
   to be built)". New: "(proved)", cites CybenkoLemma1.relu_discriminatory_axiom (a theorem
   since s919), adds that no Lean file assembles the argument and nothing outside this file uses
   the corollary. Why: relu FOLLOWUPS §3 (:1312-1313); "(statement only)" was false (the
   declaration has a proof body and an assert_no_sorry guard).

## AnalyticVector.lean

18. Module doc, s422-s918 history sentence (:180-181). Appended "(itself proved in s919)" after
   the CybenkoLemma1 reference. Why: optional item in relu FOLLOWUPS §3.

## NeuralVerification.lean

19. PLAIN `breaks:` (one long line). Old: capstones "close unconditionally only downstream over
   Mathlib-debt axioms". New: the spectral-gap one closes only downstream (NeuralGapDetection,
   over two Mathlib-debt axioms until s919 proved both); the Yang-Mills one has no unconditional
   companion. Why: eigen+uat landings; the YM half was never accurate (grep: no Lean file outside
   NeuralVerification uses neural_yangmills_gap_bound, and the file has no _unconditional of it).
20. NARRATIVE (one long line). Old: "(pending a Mathlib Weyl-perturbation API)" and "where it
   depends on Mathlib-debt axioms". New: hypotheses discharged downstream by
   hermitian_eigenvalues₀_continuous (axiom s250 until s919 proved it in-house); the downstream
   extension depended on two Mathlib-debt axioms until s919 proved both, now pure kernel. Why:
   DIGEST eigen-check "FOLLOWUPS omissions" (NeuralVerification:162).
21. `spectralGapMatrix_continuous` docstring. Old: "Once Mathlib ships a Weyl-style perturbation
   bound ..., the hypothesis discharges." New: that was the plan; s919 proved the bound in-house
   (WeylPerturbation.weyl, hermitian_eigenvalues₀_continuous) which discharges it for every n
   (spectralGapMatrix_continuous_unconditional). Kept the Mathlib v4.30 history sentence.
22. `spectralGapMatrix_continuous_split` docstring. Old: n-2 slice "genuinely requires the
   Mathlib-debt axiom", caller pattern "(Mathlib-debt axiom, still required ...)", original kept
   "for backward-compatibility with the existing call sites (continuous_gapExtendedScalar,
   continuous_gapExtended); migration ... out of scope", "genuinely Mathlib-blocked slice". New:
   past tense ("reduced", "needed the general ... (axiom s250 until s919, now a theorem)"),
   caller note "an axiom until s919, a theorem since; n <= 4 also elementary", call-site sentence
   corrected (both migrated to the split form in s347 - verified in the bodies, "Migrated session
   347"; the original's remaining call site is the n >= 5 branch of
   spectralGapMatrix_continuous_unconditional - verified by grep), "then Mathlib-blocked".
   Why: eigen FOLLOWUPS §5 (:1027, :1033-1034); the call-site claim was stale since s347.
23. `neural_extends_bf_gap_detection` docstring. Old: "the `sorry` encodes the construction".
   New: conditional form, network and bound are hypotheses (no sorry); the construction is
   neural_extends_bf_gap_detection_unconditional in NeuralGapDetection.lean. Why: false
   present-tense claim (the body is the anonymous constructor; assert_no_sorry guards it).
24. "UNCONDITIONAL neural gap detection extension" comment block. Old: composes "session 250
   Mathlib-debt axiom multivariate_UAT_relu_mlp_certified" with "a new Mathlib-debt axiom
   hermitian_eigenvalues₀_continuous". New: both entered s250 as Mathlib-debt axioms; the UAT
   became a theorem s345, resting from s348 on the shallow-ReLU axiom; s919 proved that axiom and
   the Weyl theorem, so the unconditional theorem is pure kernel. Why: eigen FOLLOWUPS §5
   (:1133-1134), uat FOLLOWUPS §3 (:1131-1134). History verified: git log -S shows
   `theorem multivariate_UAT_relu_mlp_certified` introduced by the s345 Stream C commit.
25. Axiom-trace comment at the end. Old: "line ~676", "The multivariate UAT is closed via
   Mathlib-debt axiom multivariate_UAT_relu_mlp_certified; ... (Weyl perturbation,
   Mathlib-debt)". New: "line ~629" (current location by grep); the UAT was an axiom s250, a
   theorem since s345, resting on the shallow-ReLU axiom until s919; Weyl an axiom until s919;
   "Since session 919 both theorems are pure kernel." Why: eigen FOLLOWUPS §5 (:1298, :1300),
   uat FOLLOWUPS §3 (:1296-1299).

## Follow-up touches

26. NeuralGapDetection main-theorem docstring (item 2), second pass: "Until session 919 this
   theorem's closure carried both axioms" -> "Measured at the start of session 919, this
   theorem's closure was the kernel three plus both axioms". Why: before s348 the UAT side
   carried different axioms (multivariate_UAT_relu_mlp_certified s250-s345, the residual
   s345-s348), so "until s919 ... both" over-claimed; the pristine measurement (eigen
   pristine-closure.out) is exactly K3 + both.
27. NeuralVerification `spectralGapMatrix_continuous` docstring (item 21), second pass:
   "is not yet available" -> "is not available there" (the sentence is about Mathlib v4.30;
   the in-house proof now exists, stated in the following sentences).

28. CybenkoLemma1 PLAIN paragraph, second pass: "the key fact behind why one-layer neural
   networks can approximate anything" -> "the key fact behind Cybenko's classical proof that
   one-layer neural networks can approximate anything". Why: the project's own UAT (s919) does
   not go through this file, so the unqualified "behind why" over-claimed its role.

## Deliberately left

- NeuralApproximation s345-s347 "residual axiom" docstrings (Phase B-E, affine/k0/K_empty/zero
  partial retirements, Phase C intro, ~:1091-1394 and the s348 Phase F text): dated history of
  coordPolynomialFunction_uniform_relu_approximable, a theorem since s348; the s345 section's
  "Status (session 919)" note (landing) covers them, per uat FOLLOWUPS §3.
- NeuralApproximation in-proof POSTMORTEM (session 250) block in
  universal_approximation_certified_unconditional: already marked "kept as the record;
  superseded" by the landing.
- NeuralVerification `neural_extends_bf_gap_detection` binder comment "Conditional form (session
  209): axiomatize the UAT ..." sits inside the signature; it is accurate history for the
  conditional form and edits inside a signature were avoided.
- NeuralVerification REFERENCES note (:158) "the spectralGapMatrix_continuous sorry label": an
  s738 DOI-correction note about a sorry-db label, not a claim about the proof.
- NeuralVerification `neural_simulation_thesis` axiom-trace bullets (it_from_bit / sorryAx):
  not about s919; its own honesty note already says they describe intended dependence.
- NeuralGapDetection `continuous_gapExtendedScalar` comment "a Mathlib-debt axiom from s250 and a
  theorem since s919": accurate as written.
- AnalyticVector: only the optional "(itself proved in s919)" added; the rest is Nelson history.
- HaagKastler.lean: outside the cluster, left alone per instructions.


## Review round 2 (adversarial reviewer findings)

Evidence for the session relabels: `git log -S "axiom multivariate_continuous_to_shallow_relu_uat_axiom"`
-> 04ddc42c5 "session 346 iter 10: Phase F residual axiom retired via principled sub-axiom"
(2026-04-28 23:05, before the s346 close 15fc1e0ea and every s347/s348 commit); the same commit
removes `axiom coordPolynomialFunction_uniform_relu_approximable` (introduced 9c440e919, s345
Stream C). Phase D (`multiply_via_squaring`) entered c2ea70203 "session 346 iter 7", Phase E
(`polynomial_uniform_relu_approximable_via_yarotsky`) a87f42401 "session 346 iter 8", Phase F
partials (`..._n1`, `..._value_level_approximable`) and the Phase F section 7d3174eeb "session
346 iter 9". JOURNAL/session-346.md iteration table (iters 8-10) agrees. The "Stream C iter N"
labels are s346 iter N; the in-file "session 347/348" stamps on Phase D-F were wrong from the
day they were written (04ddc42c5's own hunks say "session 348"). Genuine s347/s348 labels
(71fb8d2f8 s347 iter 6 `_k2`; faa2b7494 s348 `_k3` and the offset pos-neg identity; 8415190aa
s348 iter 3) are untouched.

29. NeuralApproximation @dashboard diffRationale (R1). "from s348 until s919" -> "from s346 until
   s919". Why: reviewer finding 1.
30. NeuralApproximation coordPolynomialFunction_uniform_relu_approximable docstring (R2). Header
   "sessions 345-348" -> "sessions 345-346"; "This was the residual axiom (sessions 345-347)" ->
   "(stated s345, retired s346 iter 10)"; "Session 348 Stream C iter 10 update" -> "Session 346
   ..."; "was an axiom from s348 to s918" -> "from s346 to s918"; "Phases A-E, fully proved across
   sessions 345-347" -> "345-346". Why: reviewer finding 2 (+ header alignment it suggested).
31. NeuralApproximation, remaining Phase F / shallow-ReLU-axiom session stamps (R4, the part in
   this cluster's file): s345 status note "since s348" -> "since s346"; shallow-UAT section header
   "an axiom from session 348" -> "346"; "Session 348 stated it" -> "Session 346"; "Why the s348
   axiom" and "The s348 axiom contained" -> s346; axiom-turned-theorem docstring "session 348 to
   session 918" -> "346"; Phase F section "(Stream C iter 9, session 348)", "Session 348 read the
   n >= 2 lift", "estimated in s348" -> 346; both Phase F partial docstrings "(Stream C iter 9,
   session 348, ...)" -> 346; multivariate_UAT_relu_mlp_certified docstring "a theorem since s348"
   (x2) -> s346 and "an axiom in s345" -> "an axiom from s345"; trailing #check / assert comment
   stamps "Stream C iter 9/10 (session 348)" (x4) -> 346.
32. NeuralApproximation Phase D/E stamps "Stream C iter 7/8, session 347" (section headers, two
   docstrings, two #check comments, two assert comments; 8 places) -> "session 346". Not flagged by
   the reviewer, same error class (c2ea70203, a87f42401); fixed so the corrected "sessions 345-346"
   span in item 30 does not contradict Phase D/E stamps two thousand lines later.
   Left: ":2528 List-based PL-to-2-layer scaffolding (session 348 iter 7)" is also misstamped
   (git -S gives 63cfa8ace "session 354 (loop iter 7)"), but it is unrelated to the axiom history;
   reported, not changed.
33. NeuralVerification "UNCONDITIONAL neural gap detection extension" block (R3). "resting from
   session 348 on `multivariate_continuous_to_shallow_relu_uat_axiom`" -> "resting on the residual
   axiom `coordPolynomialFunction_uniform_relu_approximable` and, from session 346, on
   `multivariate_continuous_to_shallow_relu_uat_axiom`". Why: reviewer finding 3; between the
   s345 Stream C commit (9c440e919) and 04ddc42c5 the theorem rested on the residual axiom.
   Same block, R6: "so the unconditional theorem is now pure kernel" -> each landing measured it
   with only the other axiom left, so its closure is derived to be the kernel three, which the
   root `assert_pure_kernel` pin checks at build time.
34. NeuralGapDetection, three capstone-closure sentences (R6): NARRATIVE last sentence, main-theorem
   docstring closing paragraph, guard comment above the s919 pins. Old: present-tense "is pure
   kernel" / "its closure is the kernel three" / "All six are pure kernel after session 919". New:
   the two landings each measured the capstone with only the other axiom left (DIGEST.md:239 eigen:
   K3 + UAT axiom; uat FOLLOWUPS §4 table: K3 + hermitian), so the kernel-three closure is DERIVED;
   the root `assert_pure_kernel PhysProof.neural_extends_bf_gap_detection_unconditional` pin
   (PhysProof.lean, now :1179) checks it when the root module builds. Guard comment keeps the
   measured claim for the five in-file consumers (DIGEST.md:237-238, :281). Why: no combined
   measurement exists and no build has run since the landing (oleans for NeuralGapDetection,
   NeuralApproximation, NeuralVerification, CybenkoLemma1 dated 2026-10-05; PhysProof.olean 16:05
   vs PhysProof.lean 17:15, checked by stat at 17:35). The task rules forbid this agent a build,
   so the wording states what is measured and what is derived; it stays true whether or not the
   pin passes. If the full build passes, the orchestrator may restore "is pure kernel".
35. NeuralVerification NARRATIVE last sentence and the end-of-file axiom-trace comment (R6). Old:
   "and it is now pure kernel" / "Since session 919 both theorems are pure kernel". New: NARRATIVE
   as in item 34; trace comment: the multivariate UAT is measured pure kernel (uat FOLLOWUPS §4),
   the extension's kernel-three closure is derived and checked by its root pin.
36. CybenkoLemma1 PLAIN `breaks:` (R5). Old quote "every straight line pins it down" (no longer in
   the gloss after item 13). New: quotes the gloss verbatim: "subtract to a sharp step" compresses
   the dominated-convergence limit; "that forces the credits and the debits to be the same smear"
   compresses characteristic-function uniqueness; the picture shows neither. confidence 72 kept:
   the item-13 gloss follows the proof's actual order (equal half-space masses, then P = N, then
   mutual singularity), and the two compressions it hides are now both named. Validated:
   plg_lib.validate_plg on the parsed block -> (True, []).

Round 2, left alone:
- PhysProof.lean:1167-1168 (reviewer: :1099-1100) "axiom s348–s918" (R4): not in this
  cluster; the correct stamp is s346-s918 (04ddc42c5). Needs the owner of PhysProof.lean.
- NeuralApproximation :2528 "session 348 iter 7" (actually 63cfa8ace, session 354 loop iter 7):
  wrong stamp, unrelated to the axiom history; not changed.
- NeuralGapDetection NARRATIVE "sessions 344-347 retired SLICES": slices are s344-s346 per git and
  the eigen-check note, but "Migrated session 347" (6900126b8) is genuine s347 consumer work, so
  the span is defensible as written; not changed.
