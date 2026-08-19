# Session 854 — 2026-08-19

**Auto-generated:** no

## Goal

Reconcile, not build. The s853 finding left four integrity checks with no
recorded intent, and the day's evidence said the numbers in never-gated
reports should be treated as unverified: three reports checked, three wrong.
So the objective was a **measurement pass** — run each remaining never-gated
check, find the doc or database that states the same quantity, and see whether
the two agree. No policy changes, no new gates; just answering numbers that
nothing had ever forced to be answered.

**Outcome:** four reports reconciled, three with errors, one clean. The
finding is now closed — **0 of 12** unfailable checks have unrecorded intent,
down from 5. Plus two Lean theorems discharging prose claims I had made in a
docstring the session before.

## What we proved

### Two docstring claims, converted

The s853 §Equivariance docstring asserted that transport is "a bijection of
the fibre" and that "composition is free … it is `mul_assoc`". Nothing in the
build checks a docstring.

| Theorem | Content |
|---|---|
| `mul_left_bijective_of_mem_unitary` | for `u ∈ unitary 𝔸`, `a ↦ u · a` is a bijection with explicit inverse `star u` |
| `transport_comp` | transporting by `u` then `v` is transporting by the single element `v · u` |

Together with `matrixLift_eq_fundamental_mul` these say parallel transport
along a path is an **isomorphism of fibres**, not merely a map — the second
half of what "principal connection" buys, the first half being that it is the
*same* map for every point of the fibre.

Both pure kernel. Full build clean, all six linters pass.

## The reconciliation pass

Four never-gated reports, checked against source.

### `sorry-docs` — wrong in both directions

Headline: *"Docs: 26/33 sorrys documented (79%), 7 missing."*

The numerator `documented` is `permanent_admission (26) + fully_documented (0)
+ partial (0)`. **Zero** sorrys in the tree carry `-- SORRY STATUS:`, the field
this scanner enforces — so the 79% is the *exempt* fraction wearing the word
"documented". Meanwhile all seven it calls undocumented carry extensive
`-- NOTE:` blocks, which is the standard `CLAUDE.md` § Sorry Documentation
actually asks for ("Add a brief `-- NOTE:` comment with the sorry"). The 90
`SORRY STATUS` occurrences in the tree are attached to *closed* sorrys: the
enforced convention is historical.

True reading: **0/7 by the convention enforced, 7/7 by the convention stated.**

The report now prints the exempt bucket, both conventions, and a CONVENTION
DRIFT line when they disagree. Self-test added: five assertions pinning both
spellings, the exempt bucket, and that exempt is not counted as documented.

### `imports` — clean

380 lean files (matching `check-orphans`' 380 reachable modules) and 50
whole-Mathlib imports, both reproduced by independent grep. No error.

This one matters as much as the failures: a pass that only ever confirms its
own hypothesis is not a measurement.

### `proof-metrics` — the word "proved"

Headline: *"11467 proved."* That word is the most load-bearing term this
project has, where **proved** means 577 genuine of 677 headline. What the
metaprogram counts is every `.thmInfo` constant under `PhysProof` —
auto-generated theorems included, and, the part that matters, theorems whose
bodies carry a `sorry`.

Labels corrected to "theorem declarations"; a `theorems_with_sorry` field
added via `val.value.hasSorry` in the same pass. It reads **33**, which
cross-checks *exactly* against the source-level 33 sorry tokens (7 open + 26
permanent). A kernel-side count and a text-side count agreeing to the unit is
the strongest evidence in this pass that something measures what it claims.

### `lint` — a shell bug it had been printing on every clean run

The 367 "errors" are Mathlib `#lint` vocabulary for findings from the 13
non-blocking linters, consistent with `docs/AUDIT-PROTOCOL.md`; the real gate
is the Lean build's six build-gated linters. Correct as reported.

But every invocation printed:

```
scripts/run-lint.sh: line 51: [: 0
0: integer expected
```

`grep -c` **prints** `0` and **also** exits 1 on zero matches, so `|| echo 0`
appends a second `0` and the value becomes the two-line string `"0\n0"`. The
import-failure test then threw instead of evaluating. The guard still worked
in the case that mattered — a non-zero count exits 0 and takes no fallback —
which is why it survived.

The project had already hit and documented this hazard **three times**
(`lake-build.sh:175`, `start-session.sh:1083` at s711, `lean-oracle.sh:28`)
and two scripts still carried it. Fixed at all five sites with the house
idiom.

## What we advanced but didn't complete

- **`prop-2026-08-19-004`** still awaits a decision on whether `imports` and
  `proof-metrics` should gain ratchets. Both now have their measurements
  attached to their intent entries, so the decision has evidence under it.
- **The `SORRY STATUS` vs `-- NOTE:` convention question.** The report now
  shows the drift; which convention is the standard is the project's call.
- **The holonomy brick.** With transport now an isomorphism of fibres and
  `SU(n)`-valued, the natural next statement is that the holonomy *group*
  sits inside the structure group — the classical setting for Ambrose–Singer.
  Not started; it needs loop concatenation, which needs the window machinery.

## What worked / what didn't

**Worked — reconciling a number against the other place that states it.**
Every defect this pass came from comparing two surfaces, not from reading one
carefully. `.contagion-db` vs `PROTOCOLS.md` (s853), the sorry-docs numerator
vs its own sub-counts, `proof-metrics`'s "proved" vs the honest-count "proved",
`theorems_with_sorry` vs the sorry-token count. Careful reading of a single
number cannot find any of these, because each number is internally consistent.

**Worked — the clean result.** `imports` reconciled exactly. Without it the
pass would have been a hypothesis confirming itself four times.

**Didn't work — my own NOTE counter, on its first run.** It said 6 of 7. The
live convention writes `-- NOTE (s840):` with a session parenthetical before
the colon and my pattern required `-- NOTE:` exactly. Fifth self-inflicted
instance in two sessions of the same shape: *the pattern I wrote was narrower
than the convention I was measuring.* Caught by checking the seven names
against source rather than believing the six.

**Didn't work — the first self-test fixture.** It put all five documentation
cases in one file, and the permanent-admission check scans ±20 lines, so a
single `HONEST_OPEN_GAP` marker marked all five exempt. The fixture duly
reported 5-of-5 and the self-test failed loudly, which is what a self-test is
for. Split one case per file.

**Didn't work — backticks in a shell string, again.** Inside a
`python3 -c "…"` argument this time, about an hour after I emitted the lesson
about the identical trap in a proposal rationale. Bash tried to run `proved`
and `theorems_with_sorry` as commands. Loud and harmless, and the gap between
knowing a rule and having the reflex is now measured at roughly one hour.

## Proof patterns discovered

**Reconcile, don't re-read.** A number that is internally consistent cannot be
falsified by reading it more carefully. It can be falsified by finding the
other place the same quantity is stated and comparing. Every defect in this
pass came from a pair, never from a single surface. When a report has a
partner (a doc, a database, a second script computing the same thing),
comparing them is cheap and has a high hit rate; when it has none, that
absence is itself the finding.

**A cross-check that agrees to the unit is worth more than a plausible
number.** `theorems_with_sorry = 33` computed by a Lean metaprogram over
`.thmInfo` bodies, against 33 sorry tokens counted from source by an unrelated
scanner. Two independent methods agreeing exactly is the only positive
evidence this pass produced, as opposed to the four negative findings.

**`grep -c` prints AND exits.** `$(grep -c … || echo 0)` yields `"0\n0"` on
zero matches. Use `|| true` then `${VAR:-0}`. Documented in this repo three
times before today and still live in two scripts — a hazard note in a comment
does not propagate to the next author.

## Difficulty calibration

| Target | Predicted | Actual |
|---|---|---|
| the reconciliation pass | "cheap, high hit rate given yesterday's 3/3" | held — 3 of 4, and the fourth being clean was informative |
| `sorry-docs` | "probably a stale convention" | worse: the headline's numerator was a different quantity than its label |
| `lint` | "expensive to run, probably correct" | correct as reported, and printing a shell error on every clean run for years |
| the two docstring theorems | one line each | held |

## Literature

- **Parallel transport as a fibre isomorphism, and the holonomy group as a
  subgroup of the structure group.** The theorems proved this session —
  transport is right multiplication by one group element, is bijective, and
  composes by `mul_assoc` — are the algebraic content of "parallel transport
  along a path is a `G`-equivariant isomorphism between fibres". The holonomy
  group is the image of the loop case, and it is a Lie subgroup of the
  structure group whose Lie algebra is spanned by curvature values
  (Ambrose–Singer) — the natural next brick on this road.
  [Sontz-style survey, *Principal Bundles and Gauge Theories*, arXiv:2110.06334](https://arxiv.org/pdf/2110.06334) ·
  [Nieuwenhuis, *Understanding holonomy and the Ambrose–Singer theorem*](https://studenttheses.uu.nl/bitstream/handle/20.500.12932/47361/Master_Thesis_Anna_Nieuwenhuis.pdf?sequence=1&isAllowed=y) ·
  [holonomy (nLab)](https://ncatlab.org/nlab/show/holonomy)
- **Holonomy groups in Riemannian geometry** — the classification setting the
  matrix-grade work would eventually connect to.
  [arXiv:1206.3170](https://arxiv.org/pdf/1206.3170)
- **Mathlib `#lint`** — the 19 environment linters whose "errors" vocabulary
  the `lint` report inherits, distinct from the six build-gated linters that
  actually block compilation (`docs/AUDIT-PROTOCOL.md` § run-lint).

## Formalization insights

**Lean forced precision on: what "proved" counts.** In prose, "11467 proved"
and "677 proved" are both true sentences about this project and mean entirely
different things. In Lean the difference is a pattern match: `.thmInfo` versus
a `.sorry-db` status field, and one of them includes bodies containing
`sorryAx`. Writing `val.value.hasSorry` next to the counter made the ambiguity
impossible to keep.

**Surprising: the strongest positive result was an agreement, not a proof.**
Two independent counts of sorry-bearing declarations — one from the kernel
environment, one from a text scanner — landing on 33. Nothing was proved by
that, and it is still the most reassuring thing measured today, because every
other number checked this pass turned out to mean something other than its
label.

**Revealing: hazard comments do not propagate.** The `grep -c` trap is
documented in three scripts in this repository, one of the notes dated s711
and written after it caused a visible bug. Two other scripts still had it. A
comment travels with the file it is in and nowhere else; only a check travels
with the project.

## In plain language

Today was meter-reading. Yesterday's discovery was that several of the
instruments certifying this project could not fail — a smoke alarm with the
batteries out looks exactly like one with nothing to detect. So today I went
round the house reading every meter against the bill.

Three of four were wired wrong, and none in the way you would guess. One
reported 79% literacy where the 79 were the pupils excused from the exam and
every pupil who sat it had failed — while the exam itself was in a language
the school stopped teaching. One used the word "proved" for a count that
includes work explicitly marked unfinished, in a project whose entire claim is
that it uses that word carefully. One had been buzzing quietly in a cupboard
for years: a shell error printed on every clean run, harmless, invisible,
because nothing was ever required to answer it.

The fourth was correct, and that is the reassuring part — it means the check
was finding real faults rather than agreeing with whoever held the clipboard.

The one genuinely good number was an accident of two people counting from
opposite ends: a program that reads the compiler's own memory found 33
unfinished proofs, and a completely separate program that reads the text files
found 33. Neither knew about the other. That kind of agreement is worth more
than any single careful count.

Analogy confidence: 89/100

Breaks down where: a meter has one referent and either matches the bill or
does not, but two of these three defects were about what a number *means*
rather than whether its arithmetic is right — no meter-versus-bill comparison
can surface a word being used for the wrong quantity. And the "excused pupils"
are genuinely exempt under a sound policy, so the exemption is not a dodge;
the fault was only calling it documentation.

## How this connects to the mass gap

**Indirectly, and that is the honest framing.** Nothing measured today moves a
theorem toward Yang-Mills. What it moves is the trustworthiness of the
statement "this project's honesty is machine-checked" — which is the whole
basis on which any Clay-class claim from here would be read.

The concrete number: of the checks that certify this library, thirteen could
not fail, two of those were measuring the wrong thing entirely, and one had
been printing an error into its own output unnoticed. All thirteen now have a
recorded intent, two have real gates with two-sided controls, and four have
had their numbers reconciled against an independent source.

**Directly, on the road:** transport is now an isomorphism of fibres, proved,
which with s853's equivariance and s852's `SU(n)`-stay completes the algebraic
content of a principal `SU(n)`-connection at the matrix grade. The next brick
is the holonomy group as a subgroup of the structure group — the classical
setting for Ambrose–Singer, and the point at which curvature enters.

## What should happen next

1. **`prop-2026-08-19-004`** — `imports` and `proof-metrics` ratchets. Both
   now carry their measurements; the decision is which direction counts as a
   regression.
2. **The holonomy brick.** Transport is an isomorphism and `SU(n)`-valued;
   the holonomy group is the loop case. Needs concatenation of solutions
   across windows, for which s851's `matrixLift_mem_unitary_Icc` is the
   template.
3. **`prop-2026-08-19-003`** still awaits Mischa on `uv_stability`.
4. **A partner-check sweep.** The reconciliation pass worked because each
   number had somewhere else to be compared against. Which reported numbers
   have *no* partner? That absence is the next finding, and it is cheap to
   enumerate from `.audit-the-audits.json`.
5. **Do not add another gate before deciding the `SORRY STATUS` question.**
   Enforcing a convention nobody uses is worse than reporting the drift.

## Open questions

- **Which reported numbers have no second source?** Everything found this pass
  came from a pair. A number stated in exactly one place cannot be reconciled
  at all, and I do not know how many of those there are.
- **Should a hazard comment be a check?** The `grep -c` trap was documented
  three times and still live in two scripts. A lint for
  `grep -c … || echo` is four lines and would have caught it — but every such
  lint is another check that has to be maintained, and today's lesson is that
  unmaintained checks are worse than none.
- **Is "0 of 12 undeclared" a finish or a floor?** The intent registry records
  what each check *is*. It does not record whether each check is *correct* —
  four were not, and I only know about the four I looked at.

## Sorry status changes

None. 8 open, 677 done, 7 ready — unchanged. Two theorems added, both
discharging prose rather than closing a sorry.

## Session audit

- Full build clean; all 6 linters pass.
- `contagion-gate` green; `csimp-gate` green; both with two-sided self-tests.
- `sorry-docs` self-test: 5 assertions, added this session.
- `audit-the-audits`: **0 of 12** cannot-fail checks with unrecorded intent
  (was 5).
- `assert_no_sorry` + `assert_pure_kernel` on both new theorems.
- `run-lint.sh` no longer prints `[: integer expected` on clean runs.

## Files modified

```
 PhysProof/Geometry/FiberBundle/MatrixHorizontalLift.lean | +~45
 scripts/sorry-doc-audit.py                               | +~110 (both conventions, self-test)
 scripts/proof-metrics.sh                                 | +~20 (theorems_with_sorry, labels)
 scripts/run-lint.sh                                      | grep -c hazard
 scripts/check-imports.sh                                 | grep -c hazard x4
 Makefile                                                 | +1 target
 .integrity-check-intent.json                             | 9 -> 13 declared
```

## Activity log highlights

- `strategy 854` — reconcile, not build.
- `counterexample sorry_doc_audit` — 79% literacy among the excused.
- `calibration sorry_doc_audit` — and my own fix counted 6 of 7.
- `discovery proof_metrics_vocabulary` — two people counting the warehouse from
  opposite ends, arriving at 33.
- `calibration shell_backtick_substitution` — the same trap, one hour later.
- `milestone integrity_check_intent` — 0 of 12 undeclared; the finding closed.
