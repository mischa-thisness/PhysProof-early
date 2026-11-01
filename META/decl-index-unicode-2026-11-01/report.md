# Lean source audit and declaration-index fidelity

Author: Codex, source audit worker. Investigation: `decl-index-unicode-2026-11-01`.
Source fixed at `a45df3cc18b83246bf5fa7a4647ba3ddd7583acd`, the fetched `origin/main`
base for both the parent audit and this worker. No Lean source, theorem statement,
honest-count taxonomy, permanent admission, canonical report or public deployment
is changed by this submission.

The source inventory is broad; the semantic review is deliberately bounded. All
1,116 library modules and the root were scanned, imports were checked, existing
static honesty detectors were rerun, and scientific headline statements and known
repair boundaries were inspected. This is not a claim to have reviewed the meaning
of every theorem or performed an independent Lean build/kernel replay. The fresh
worker has no `.lake` artifacts. Existing compiled reports are retained producer
evidence with their own timestamps and limitations.

## The repair

The public declaration index at the fixed source has 32,756 named entries. Its
ASCII-heavy name regex clips 149 identifiers containing Unicode and four names
containing `?`, creating collisions such as `Cφ` and `Cφ_pos` both becoming `C`.
It also retains an erroneous trailing dot for two explicit universe declarations.
The amended scanner returns 32,771 named entries, with:

- 155 corrected identifier spellings: 149 Unicode, four `?`, two universe dots;
- 15 restored declarations whose Unicode first character or indentation was missed;
- 442 corrected namespace prefixes, principally from `noncomputable section` and
  `mutual` blocks whose closing `end` used to pop an enclosing namespace;
- zero removed rows; 587 distinct rows change, since fixes can overlap.

Examples at the source base:

| Source | Original index | Correct name |
| --- | --- | --- |
| `Analysis/ComplexAnalysis/Hadamard/CartanBounds.lean:244` | `C` | `Cφ` |
| same file:247 | `C` | `Cφ_pos` |
| `Analysis/ComplexAnalysis/Hadamard/Counting.lean:51` | `massClosedBall` | `massClosedBall₀` |
| `Analysis/UnboundedOperator/BorelGradeUnbounded.lean:591` | `id` | `idℂ_real` |
| `Foundations/Complexity/CookLevin/NPTableau.lean:572` | `prefixList_getElem` | `prefixList_getElem?` |
| `Physics/QFT/Axioms/HaagKastler.lean:609` | `LocalAlgebraNet.` | `LocalAlgebraNet` |
| `Foundations/ItFromBit/Brainfuck.lean:542` | missing namespace | `PhysProof.parse_instrListToString` |

All paths in that table are under `PhysProof/`. `index-diff.json` contains the
complete row diff. Header modifiers reuse `_lean_decl_re.DECL_PREFIX`. Identifier
character classes match the pinned Lean 4.36 `Init/Meta/Defs.lean` rules; escaped
components preserve spaces, dots, quotes and comment markers. The index retains
source spelling and positions, including `_root_` spellings without prepending an
enclosing namespace. It remains a lexical source-navigation index, not an
elaborated declaration census. Anonymous instances, macro-created declarations,
private compiler names and multiline escaped identifiers remain outside its scope.

Comments and ordinary/multiline/raw strings are blanked without moving any source
offset or newline. The scanner needs a local lexical pass because the existing
generic helper ends ordinary strings at a newline and does not protect escaped
identifiers; changing that shared helper would change other honesty detectors.

### A corrected provisional audit observation

The generic nested-comment stripper originally suggested 32,742 declarations and
would remove 29 Vericoding exports after the `/-/--` opener at
`PhysProof/Validation/VericodingTest.lean:1804`. That interpretation is wrong for the
pinned Lean parser. `Lean/Parser/Basic.lean:585` starts `finishCommentBlock` after
the first content character of an ordinary block comment; doc-comment tokens also
consume three characters. The third-character slash here cannot begin the nested
comment that a generic lexer infers. Those 29 exports are retained. No source
soundness or missing-proof claim follows from that generic lexer result.

This resolution is based on direct inspection of pinned parser source, not an
independent compilation of the entire module. Regression tests cover the exact
opener and the real Vericoding declaration. Local toolchain source hashes:

- `Lean/Parser/Basic.lean`: `4e4df766387e17160470f9188c1f6dff68a80337820736face70ca2f0547b2c8`.
- `Init/Meta/Defs.lean`: `3da99f84ebbe0f56f7870a95565452523c8843198e79dca6998a2c977a7f5a02`.

## Source and report populations

`source-audit.json` records source hashes, counts and fresh command receipts.
Source bytes: 33,821,361; lines: 642,509. All 1,116 modules are root-reachable; no
orphans. The repaired named lexical inventory contains 22,086 theorems, 2,247
lemmas, 6,935 definitions, 387 abbreviations, 274 named instances, 330 structures,
11 classes, 329 inductives, 71 opaque declarations and 101 explicit axioms.

There are 40 actual `sorry` tokens in 19 source files: eight active gaps and 32
permanent admissions. `.sorry-db` contains 866 historical records: 825 done, 32
permanent, eight open and one orphaned; its graph has 627 nodes. The orphan
`spectral_general_case_stage0` has empty file/line 0 and is not a current source
`sorry`. Its inclusion explains a historical `total: 9` active-plus-orphan field;
it must not silently become nine active source gaps.

The current source-form headline is 650: 567 genuine, 21 specified and 62
axiom-discharged. Other buckets include three vacuous, seven inhabitation-only,
seven sorry-transitive and 158 stale. These are tracked target records, not all
24,333 theorem/lemma declarations.

The retained genuine-closure report says: 567 source-form genuine records; 500
observed standard-only closures, 62 nonstandard (53 project-axiom, nine native
evaluation), and five unresolved identities. `counts_complete` is false and
confirmed totals are null. The unresolved records are historical synthetic
instance identities in CompactSimple, MatrixLieGroup, StandardModelGroup and two
SpectralGapUndecidability instances. Unknown must not be upgraded to pure.

The retained full census reports 65,745 compiled constants, 65,175 standard-only
and 570 nonstandard, across a broader generated/private population. It has 51
`sorryAx` carriers; the older `.kernel-sorry-db` has 50. Its declaration total
must not be compared as though it were the named source index or Atlas population.
It does not itself establish source-to-artifact correspondence. In this fresh
checkout `axiom-closure-census.py --status` reports absent pure sibling and 1,117
missing ileans: expected absence of local compilation evidence, not proof that
the integrator's build failed.

The parent captured live API snapshots with source revision equal to this base.
The child compared proof-kind and axiom figures against those snapshots: live
101 axioms, 627 graph nodes, 650 headline, 567 genuine, 62 nonstandard genuine,
five unresolved and null confirmed totals agree with the current source/report
interpretation. The older tracked axiom stratification has 103 axioms/616 nodes;
its two retired placeholders are in Sprinkling and AnomalyCancellation. This is
snapshot lag, not two hidden current axioms. The parent separately reports a
byte-for-byte comparison of all 1,117 public Lean source files; that verification
is parent evidence, not a command run by this child.

Atlas has 33,317 declarations (including a different anonymous/local population),
1,116 modules, 33,534 nodes, 138,027 declaration edges and 4,576 module edges. Its
captured manifest identifies the fixed base and reports no missing/stale ileans.
These are producer assertions, not independent kernel verification here. Its
join rate is 0.9832, docstring coverage 0.7212 and plain-module coverage 0.4946.
Expose those coverage denominators rather than treating every surface's count as
interchangeable.

## Scientific boundaries requiring accurate prose

1. **Yang–Mills.** `Targets/YangMillsMassGap.lean:283` packages supplied QFT,
   nontriviality, positive gap and classical-limit premises. The unconditional
   companion at 552 obtains its result from `constructive_yang_mills_existence_axiom`
   at 492. It has no local `sorry`; it remains axiom-discharged. Lines 258–275
   disclose that the arbitrary classical action/operator formulation is not yet
   the actual Yang–Mills Lagrangian, and the companion docstring says explicitly
   that this is not a proof of Clay. The old dashboard `client-app.js:876`
   reverses these classifications and calls the companion a `sorry`. Its static
   illustrative theorem also omits the supplied premises. This was sent to the
   owning UI worker for a prose correction, without weakening any theorem.

2. **Horizontal lifts.** `Geometry/FiberBundle/Connection.lean:1553–1566`
   documents that the
   existing existence/uniqueness pair is jointly unsatisfiable as typed, with
   formal countermodels and joint restatement required. The `sorry`s at 1606 and
   1629 are honest repair boundaries. `.statement-validation.json` nevertheless
   calls all eight active statements `VALID`: `validate-statements.py:364–370`
   uses that label when no heuristic pattern fires. This is not mathematical
   validation; prefer “no static pattern flagged,” linked to reviewed repairs.

3. **Self-verification.** `Foundations/Metatheory/Soundness.lean:574` retains
   `self_verification_chain` as an active gap. Its following note explains the
   degenerate constant-typechecker/existential-input loophole; the refusal
   registry prevents a vacuous closure. The earlier
   `verified_typeCheck_bf_simulable` at 490 only establishes halting via an empty
   program; its prose says it does not establish compiler simulation. Do not
   promote an inhabitation result to a compiler correctness claim.

4. **It from Bit.** `Foundations/ItFromBit/ItFromBit.lean:322` is the finite
   spectrum/unary detector equivalence with a concrete fuel bound. Its pure
   guards are significant for that theorem, not a claim that all physical law
   has been compiled. The bitmap result in `GapCorrectness.lean:486` and
   `unary_bitmap_agree:641` retain 18 generated native-evaluation dependencies in
   the census. Source-form genuine and standard-axiom closure are separate axes.

5. **Algorithmic complexity.** `AlgorithmicInfo/KolmogorovComplexity.lean:206–250`
   under `Foundations/` says `K_hasGap_bounded` computes 29 top-level AST nodes
   ≤95. It does not mention `kolmogorovComplexity`. The flat BF serialization is
   102 instructions, not 95 bits or bytes. Source prose explicitly discloses this
   historic measurement error. The stronger uncomputability theorem lives in
   KolmogorovUncomputable with a computable simulation hypothesis; the historical
   `K_not_computable` name denotes a weaker length-independence claim.

6. **AWARENESS and area law.** `Awareness/Rich.lean:218` formalizes a conjunction
   of A1–A4 properties including a specific nine-entry benchmark structure and
   a rich/stub distinction. It is not a theorem of sentience or a verification
   of the running service. `GridAreaLaw.lean:60–63` still retains the uniform
   area-law target; the neighboring subvolume bound is explicitly weaker.

The 32 permanent admissions remain deliberate scientific/philosophical boundary
statements. They are neither accidental unfinished chores nor permission to
replace a target with an easier theorem.

## Static validation and its limits

Fresh safe runs (full output and exit codes in `source-audit.json`):

- `check-orphans.sh`: 1,116/1,116 reachable, zero orphans.
- `validate-deps.py --summary`: clean, 3,287 category-label references.
- Vacuity, structure-field and instance-sorry summaries: zero findings in those
  particular source-pattern checks.
- Conditional-form scan: 24 conditional, four tautological over 24,340 parser
  candidates. This detector has a different population and does not prove that
  all unflagged statements are substantively correct.
- Degenerate-witness scan: 30 mode-B candidates, zero critical; five mode-A;
  zero refusal-registry violations and six registry entries.
- Kernel-trust source scan: 37 native-evaluation sites, 29 disclosure findings,
  zero critical. Import reachability conservatively overapproximates theorem
  dependency closure. It must not label every theorem in an importing module
  compiler-trusted.
- `tests/decl-index.py`: ten tests, including current source regressions.

Peer review found two additional lexer edge cases before integration: a
declaration-looking line inside a multiline escaped name could become a phantom
entry, and the `r` suffix in `String.toUpper"a\"b"` could be mistaken for a raw
string prefix and hide following declarations. Both are fixed with regression
controls. Unsupported multiline escaped tokens are now blanked as a whole while
preserving newlines, and raw prefixes require an identifier boundary. The final
corpus totals and all 587 changed rows remain the same after these repairs.

`signature-scan.json` compares pure `extract_signatures`/`detect_drift` results
against the October 25 registry without running its writing main entry point:
32,105 extracted versus 29,350 old signatures; seven removed-declaration candidates,
zero weakening-pattern hits. Five headers did not reach their body and 1,938
stored signatures are truncated. Removed Mathlib helper names and two WickRotation
private helpers need disposition review; these heuristic observations cannot
certify semantic preservation of all statements.

`classify-proof-kind.py --no-write` is **not read-only**: `ensure_fresh_reports()`
runs before the flag is considered and line 790 writes the summary unconditionally;
only the database write is gated. Do not invoke it in a read-only audit and assume
canonical reports are untouched. Use pure helpers or an owned sandbox. The safe
detector commands use `--root PhysProof` where supported to avoid report output.

## Follow-up improvements

Expose a declaration evidence card with independently labeled axes: exact source
identity, current build receipt, source-form classification, transitive axiom set,
statement-review status and physical-model scope. Provide the direct dependency
path to each assumption and keep unavailable evidence visibly unavailable.

Make every headline metric disclose its population and revision: all source
declarations, tracked targets, generated kernel constants, permanent admissions,
active gaps and historical orphan records. Add “show only changed evidence” and
one-click exact-source comparisons. A frontier explorer can rank theorems by the
assumptions they would retire without presenting hypothetical unlocks as proofs.

Automated source-navigation checks should join exact identifier/namespace/line
rows to compiler declarations when compiled evidence is present, with explicit
unknown rows when it is absent. The present patch supplies bounded lexical
regressions and a full corpus diff; it does not replace that future compiler join.

Integration remains the named integrator's job: rederive the generated declaration
index at the landed source, run the relevant dashboard render/smoke checks, and
compare the public endpoint. Worker submission, canonical integration, deployment
and public readback are distinct outcomes.
