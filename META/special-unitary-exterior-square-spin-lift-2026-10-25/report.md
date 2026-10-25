# A faithful exterior-square lift from SU(4) to Spin(6)

The new `exteriorSpinLift` is a continuous injective homomorphism from native
matrix SU(4) into the actual even Clifford Spin(6). Its vector projection is
exactly the previously constructed real exterior-square action. In particular,
negative identity maps to the genuine Clifford scalar minus-one. This is a
construction theorem for that concrete map; no existing GUT axiom is removed.

The leaf is `PhysProof/Algebra/LieGroup/SpecialUnitaryExteriorSquareSpinLift.lean`,
based exactly on accepted kernel predecessor
`c9350f37557b4f5d357efe9a2d1601df9957c9b8`. The integrator should add the leaf import
after the exterior-square kernel import. The worker leaves all earlier source,
canonical reports, and `PhysProof.lean` unchanged.

## Mathematical argument

Native SU(4) is already proved simply connected and locally path connected.
The actual Spin covering therefore supplies a unique continuous lift fixing the
identity. Covering uniqueness applied to its left translates proves its
multiplication law. Another uniqueness theorem characterizes the resulting
continuous homomorphism by its prescribed exterior-square vector projection.

The sign needed for injectivity is independently earned. On the balanced circle
`diag(exp(it), exp(it), exp(-it), exp(-it))`, four real coordinates are fixed and
the final plane rotates through angle `-2t`. The explicit Clifford product of
the fifth unit axis with the normal `(0,0,0,0,cos(t),sin(t))` has exactly that
six-coordinate vector action. It starts at one; at `t = pi`, the product is
computed inside the Clifford algebra as scalar minus-one. Uniqueness of lifts
over the real line identifies these entire continuous paths, and hence proves
`exteriorSpinLift negativeIdentity = minusOne`.

Only after this computation does the exact action kernel `{I,-I}` prove
injectivity: the nonidentity point cannot lie in the lift kernel. Controls
include the negative sign invisible to vectors, the central quarter-turn acting
as `-I` on all six vectors, and the balanced-circle midpoint with nonidentity
vector action. The full mixed-coordinate vector action is also retained as a
public theorem.

## Evidence and limits

Final attempt 06 passed the target wrapper with 8,310 jobs: 75 seconds for the
new leaf and 79.374 seconds wrapper time. All 22 strict kernel guards passed;
six printed closures contain only `propext`, `Classical.choice`, and `Quot.sound`.
Three inline examples instantiate identity, negative identity, and quarter
identity. The final leaf has zero warnings or errors. The raw log preserves
502 inherited warnings and contains no PANIC lines. Eight scoped scans report
zero findings. All 2,292 previously tracked Lean files and the pinned
configuration are unchanged. Session-record check for assigned worker session
1015 returned `ok: true`; this worker did not start or close the global lifecycle.

The exact final source, raw target-build log, all attempt snapshots, pinned
inputs, compiled artifacts, strict export guards, and printed axiom closures
are recorded in [validation.json](validation.json). Structural scans in
[scans.json](scans.json) cover the new leaf only. Their missing headline and
registry advisories reflect this intentionally bounded scan scope; they make no
claim about every declaration in the imported environment. The strict guards
check the actual transitive closures of the named exports.

The local build uses `bash scripts/lake-build.sh`, `LAKE_NO_EMIT=1`, two Lean
threads, and private reflink-copied dependency artifacts. It is not an
independent kernel replay or a clean compilation of all dependencies. Root
integration, full build, and publication remain separate obligations.

Six attempts are retained. Attempt 01 lacked the explicit Spin-lift import and
matrix notation namespace. Attempt 02 resolved those and exposed a nonexistent
coordinate simp lemma. Attempts 03 and 04 corrected complex coercions and finite
vector evaluations. Attempt 05 made the coordinate formulas explicit on the
left; attempt 06 also normalized the two right-hand coordinate expressions.
No failed attempt is counted as a proved theorem or mathematical refutation.
No proof-limit override, new axiom, admission, or compiler-trust escape is used.

SO(6) surjectivity, a full SU(4)-Spin(6) equivalence, the Pati-Salam quotient
embedding, and replacement of the old GUT maps remain separate work. Injectivity
here supplies one required concrete ingredient without asserting those results.

## Worker reflection

The exact vector kernel did not by itself prove faithfulness upstairs. The
explicit double-angle circle determines the missing sign: a full turn of the
vector plane reaches minus-one in Spin, so the two native SU(4) signs stay
distinct there. Analogy confidence: 95/100; the proof uses the actual Clifford
product and covering uniqueness, while the turn description suppresses the
fixed-subspace construction of the vector coordinates.
