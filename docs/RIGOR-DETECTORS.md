# RIGOR-DETECTORS — nine new axes of machine-checked honesty

> Session 739. Nine detectors, each with a planted-fraud fixture and a
> passing self-test, wired to `make rigor` / `make rigor-selftest`.
> Companion to **[AUDIT-PROTOCOL.md](AUDIT-PROTOCOL.md)** (the existing
> integrity system: 22 reported dimensions / <!-- AUTO-STATE:integrity-checks -->49<!-- /AUTO-STATE:integrity-checks --> standalone checks) and **[WITNESS-DEPTH.md](WITNESS-DEPTH.md)**
> (the witness-depth honest-count dimension). This file documents the nine
> session-739 rigor detectors and subsequent additions.

---

## The gap these close

The existing honesty machinery answers one question extremely well: **is
this "done" declaration really a proof?** The proof-kind classifier partitions `done`
into genuine / specified / axiom-discharged / vacuous (expanded in s888/s920+ with
`warrant-empty`, `inhabitation-only`, and `sorry-transitive`), `detect-witness-depth`
adds the declared-vs-rich axis, and `detect-degenerate-witness` catches
trivial inhabitants.

Every one of those is a check on *logical form*. None of them can see:

| Blind spot | Why the existing detectors miss it |
|---|---|
| A theorem comparing a **temperature to an energy** | Both are `ℝ`. It typechecks; the form is genuine. |
| A measurement quoting **more digits than its error bar supports** | The numbers are opaque data, not proof structure. |
| A consistency proof whose bound is **11 orders of magnitude** too wide | `M ⊆ B` is a real theorem. It just could never have failed. |
| A prediction whose falsifier has **no reachable violator** | `falsify` is a genuine modus-tollens theorem. |
| A correspondence that was **stipulated, then closed by `rfl`** | `rfl` is a real proof — of a definitional identity. |
| A result closed by `native_decide`, which **never reaches the kernel** | Zero sorrys, zero project axioms, and yet not kernel-checked. |
| A "four-condition" predicate whose four conditions are **not independent** | Each conjunct is separately proved. |
| A premise **nothing in the corpus can supply** | The theorem is proved; it is simply unreachable. |
| Prose claiming "the type system enforces this" over a **phantom index** | The type checks. It just does not constrain anything. |

Nine detectors, two families.

---

## The suite

```
make rigor            # run all nine
make rigor-selftest   # every planted-fraud fixture (positives AND controls)
make rigor-gate       # opt-in; red today by design (see Triage below)
```

### Physics rigor — Lean typechecks everything and checks no physics

| Target | Script | Asks |
|---|---|---|
| `dimension-lint` | `detect-dimensional-inconsistency.py` | Are units homogeneous, and do `Measurement` tags match reality? |
| `measurement-hygiene` | `detect-measurement-hygiene.py` | Is the experimental data metrologically coherent? |
| `empirical-slack` | `detect-empirical-slack.py` | How many decades of room did this "test" have before it failed? |
| `falsifier-lint` | `detect-unfalsifiable-prediction.py` | Could any experimental outcome trigger this falsifier? |

### Honesty — new axes

| Target | Script | Asks |
|---|---|---|
| `construction-tautology` | `detect-construction-tautology.py` | Was the correspondence proved, or stipulated and then read back? |
| `kernel-trust` | `detect-kernel-trust-extension.py` | Machine-checked, or *kernel*-checked? |
| `conjunct-independence` | `detect-conjunct-dependence.py` | Has an n-condition predicate earned its advertised arity? |
| `orphan-premise` | `detect-orphan-premise.py` | Can anything in the corpus supply this hypothesis? |
| `phantom-enforcement` | `detect-phantom-enforcement.py` | Does "the type system enforces this" have a mechanism behind it? |

Live counts at introduction:

```
Dimensional homogeneity  111 findings [0 crit / 16 high / 36 med / 59 info]  over 257 Measurements (69.7% tagged dimensionless)
Measurement hygiene       51 findings [2 crit /  5 high /  0 med / 21 low / 23 info]  over 257/262 parsed (98.1%)
Empirical discrimination  42 findings over 344/356 claims parsed (96.63% coverage); median approach margin 0.76 decades
                          DISCRIMINATING 120 / WEAK 68 / NON_DISCRIMINATING 17 / UNFALSIFIABLE_BY_WIDTH 2
Unfalsifiable prediction  17 findings + 27 informational  over 195 TestablePrediction instances
Construction tautology   190 findings (99 undisclosed [24 high] / 91 disclosed)
Kernel trust             106 escape sites / 103 findings; modules 76.5% kernel-pure, 4.7% direct, 18.8% transitive
Conjunct independence     arity EARNED 1 / unaudited 60 of 67 predicates with n ≥ 3
Orphan premise            58 findings over 2663 premise-bearing theorems
Phantom enforcement        2 crit / 1 high / 15 med / 12 info  over 504 type formers, 22 enforcement claims
```

---

## What they found

Every finding below was opened in the Lean source and read before being
written down. Findings not read are marked as such in the JSON reports.

### The dimensional layer enforced nothing — found, verified, and fixed

`PhysProof/Foundations/Units.lean` defined
`abbrev Quantity (_d : Dimension) : Type := ℝ`. The index was a phantom, so
every dimension was the same type. Four probes, run with `lake env lean`:

| Probe | `Quantity` | prototype `structure Qty (d) where val : ℝ` |
|---|---|---|
| `(e : Quantity energy) + (l : Quantity length_)` | **accepted** | rejected |
| `example (e : Quantity energy) : Quantity length_ := e` | **accepted** | rejected |
| `Quantity.add e l` — the *hand-guarded* operation | **accepted** | rejected |
| `example : Quantity energy := (3 : ℝ)` | **accepted** | rejected |

`PhysicalConstants.lean:68` stated these were "typed `Quantity` values
carrying their SI dimensions at the type level, **so that dimensional
errors are caught at compile time**" and "all enforced by the type system".
Neither sentence was true.

**Both are now fixed** (session 739). `Quantity` is a `structure`, the two
claims were rewritten to state exactly what is enforced — same-dimension
addition, graded multiplication, `cast` along a proved `Dimension` equality —
and `make phantom-enforcement` went from **2 critical to 0**. The full library
rebuilds clean: 0 errors in 9122 declarations. The migration also surfaced a
call site the original grep missed: `SchrodingerEquation.lean` was writing
`PhysConst.hbar ^ 2` and relying on the reduction to `ℝ`, which is precisely
the class of latent dimensional slip the phantom index was concealing.

The contrast case is what makes this checkable rather than a matter of
taste: `Geometry/FiberBundle/GaugeQuotient.lean` makes a near-identical
claim ("an observable that accidentally depends on the gauge choice simply
won't typecheck") and that claim is **earned** — the backing type is a real
`Quotient`, so functions out of it genuinely are gauge-invariant. Prose
cannot tell the two apart. `phantom-enforcement` can.

### Mis-tagged units are a house convention, not a slip

Fifteen `Measurement` records tag a dimensionful quantity
`Dimension.dimensionless`, most with an in-source excuse. A representative
sample:

- `nb_critical_temp` (9.25 K) — *"temperature in K, not in our dimension system"*.
  `Dimension.temperature_` is defined at `Units.lean:274`. **The excuse is a
  false claim about the codebase.** `cmb_temperature` (2.7255 K) repeats it verbatim.
- `hubble_planck` and `hubble_shoes` — the Hubble-tension pair, both dimensionally
  T⁻¹, both tagged dimensionless. Because *both* operands are wrong the same way,
  a homogeneity check cannot catch it; only the tag audit can.
- `von_klitzing_constant_RK_2019`, `josephson_constant_KJ_2019` — the two 2019-SI
  defining electrical constants, in the file whose subject *is* metrology, both
  claiming to be pure numbers.
- `shapiro_step_10ghz` (µV), `flux_quantum_deaver_fairbank` (fWb) —
  *"voltage in scaled units"*. Rescaling does not remove a dimension.

### A test that could not have failed

`gwSpeedTest_consistent` checks GW170817's v_GW/c = 1 ± 3×10⁻¹⁵ — one of the
tightest measurements in physics — against a bound of ±10⁻³. **Approach margin
11.22 decades.** The measurement would have had to be wrong by a factor of
10¹¹ relative to its own error bar for the theorem to break.

Sharper still, `hom_1987_within_observation_window` and `hom_modern_near_unity`
use a bound that is *exactly* the measurement's own ±σ window. The theorem is
`M ⊆ M`; both margins are exactly zero. 23 such self-banded claims exist.

The corpus is not uniformly weak — median approach margin is 0.76 decades and
120 of 344 parsed claims are genuinely DISCRIMINATING. That distribution is the
deliverable: it makes "our benchmarks are validated" a number instead of a mood.

### An error bar off by 10×

`proton_charge_radius`: `value := 84075/100000` (0.84075 fm) with
`uncertainty := 640/100000`. CODATA's concise form is 0.84075(64) — the error
bar should be 0.00064, not 0.00640. Also 42 records carry `uncertainty := 0`;
only seven constants have been exact since the 2019 SI redefinition, and
`entanglement_distance` (1400 km, real Science DOI) is not one of them.

### Not kernel-checked: the compiler-trust chain

`native_decide` discharges a goal by running the **compiled** evaluator and
adds a per-use axiom `<decl>._native.native_decide.ax_N_M` (on the current
toolchain; older releases emitted the single `Lean.ofReduceBool`, which now
appears in no closure in this repository) — a trust assumption on the Lean
compiler and the CPU, strictly outside the kernel. Since s904 all remaining
tactic sites are in `PhysProof/Foundations/ItFromBit/`; `it_from_bit` itself
is the bare kernel trio.

The project discloses the compiler-trust link at each site. What was **not**
disclosed until the s903 audit — and was repaired in s904 by dropping the
attribute and landing `bfRunOnInputImplFast_ne_bfRunOnInput` — is the second
link:

```lean
attribute [implemented_by bfRunImplFast]        bfRun
attribute [implemented_by bfRunOnInputImplFast] bfRunOnInput
```

Every `native_decide` in the ItFromBit subtree — 94 comment-stripped escape
sites across 10 files, 90% of the corpus total —
evaluates `bfRunImplFast`, a hand-written ByteArray reimplementation, **not**
`bfRun`, the interpreter the theorems are about. `@[implemented_by]` carries no
proof obligation (`@[csimp]` would have), and a repo-wide grep finds **no
theorem, lemma, or `@[csimp]` anywhere establishing that the two agree.** The
trust chain is: kernel → Lean compiler → an unverified replacement implementation.

The honest framing this suggests for publication: *sorry-free and
project-axiom-free is not the same as kernel-checked.* `make kernel-trust`
reports the split — 76.5% of modules kernel-pure, 4.7% directly
compiler-trusted, 18.8% transitively.

### Stipulated, then read back

`bianchi_identity_bundle` proves `D_ω F_ω = 0`. Its docstring gives the real
physics argument (*"D_ω² = [F_ω, ·] by the structure equation, and
D_ω F_ω = [F_ω, F_ω] = 0 by antisymmetry"*). The actual proof is `rfl`, because
`covariantExteriorDerivative` twenty lines above returns
`LieAlgValued2Form.zero` unconditionally. The placeholder **is** disclosed in a
code comment; the docstring nonetheless reads as though the argument were
formalized. Disclosed placeholder + undisclosed docstring is its own category.

`total_proved_count : totalProved = 5 := by rfl` — the project's own DAG
progress metric is 5 because `.proved` is written five times in the same file.

`task_composition_assoc` presents Deutsch's constructor-theory associativity as
categorical structure; `Task.compose` is defined so that it holds definitionally.

48% of the 190 findings are already **disclosed** — this is the project's honest
idiom working. The actionable half is the 99 undisclosed, and the recommended
fix is one sentence, not a deletion.

### A class with no instances, under eleven theorems

`class PolymerType (γ : Type*)` in `ClusterExpansion.lean:199` has no `instance`
anywhere in the repo. Eleven theorems — including
`cluster_expansion_convergence` — take it as an instance-implicit premise, so
typeclass resolution can never discharge them. Similarly
`hilbertSchmidt_isCompact` and `born_rule_preserved` rest on predicates nothing
in the corpus ever exhibits.

---

## Two methods, not just detectors

**1. Make the dimension index load-bearing.** *(Applied in session 739.)*
The core is three lines:

```lean
structure Qty (d : Dimension) where val : ℝ
def Qty.add {d : Dimension} (q r : Qty d) : Qty d := ⟨q.val + r.val⟩
def Qty.cast {d e : Dimension} (h : d = e) (q : Qty d) : Qty e := ⟨q.val⟩
```

All four probes flip from accepted to rejected. `Dimension` already derives
`DecidableEq`, so `Quantity.cast` obligations close by `decide`. Two design
choices are load-bearing and worth restating: the old `Field (Quantity d)`
instance is **gone** (it made `1 : Quantity d` and `q * r : Quantity d`
well-typed, both dimensionally meaningless), and there is deliberately **no
coercion `Quantity d → ℝ`**, because Lean's `binop%` elaborator inserts
coercions on both operands of `+` and would silently re-admit probe 1 at
expected type `ℝ`. Call sites write `.val`. Total blast radius: 11 sites in
`PhysicalConstants.lean` and 2 in `SchrodingerEquation.lean`.

**2. Report discrimination, not just consistency.** `empirical-slack` turns
"the measurement is consistent with the bound" into a number: how many
measurement-widths of room the data had. A validation suite's honest headline
is its *distribution* of approach margins, not its pass count. This also
supplies the mechanical version of what `MutationTest.lean` does by hand for
five mutants and already admits in prose: *"interval containment against wide
bands is a weak mutation killer."*

---

## Calibration, and what is still wrong with these

Each detector was implemented by one agent and then adversarially audited by a
second, whose brief was to refute it. Every one came back **SHIP_WITH_FIXES** —
none clean. The audits are the reason the numbers above are trustworthy, and
the residual defects below are stated because a detector that oversells is the
exact failure this suite exists to catch.

- **`empirical-slack` originally reported 70 findings. It was 42**, over 356
  claims — 28 duplicate rows from a dead de-duplication path. Any text quoting
  70 is wrong.
- **`dimension-lint` silently skipped `Dimension.dimensionless`** — the tag on
  179 of 257 measurements — because its tuple regex required one line. Fixed
  during the audit; the docstring's "20 named dimensions" should read 21.
- **`construction-tautology`'s top HIGH findings were 3-of-5 false positives**:
  `native_decide` over a local `def foo_check := (List.range 256).all …` is a
  real exhaustive computation, not a stipulation. A new `opaque_computation`
  class now de-escalates these (HIGH 37 → 24) and the two auditor-confirmed
  genuine findings rose to the top. The residual complaint about them is
  statement *opacity*, which is a different and milder defect.
- **`kernel-trust`: all 32 spot-checked sites were real escapes** — the census
  layer has no false positives — but only 11 findings were fully correct as
  reported; the rest differ in attribution or severity, not existence.
- **`orphan-premise` is the weakest of the nine.** 5 of 5 spot-checked findings
  were genuinely zero-producer and **0 of 5 were actionable** — ∃-shaped
  predicates that any caller supplies inline. A suppression rule for that class
  was written and **reverted**: it collapsed findings 58 → 14 with
  `unreachable 0` and broke the fixture. Over-suppression is worse than
  documented noise. Treat this one as a ranked reading list, never a gate.
- **`construction-tautology` and `kernel-trust` overlap** on 21 of 99
  undisclosed findings (both see `native_decide`). Disclosed in both docstrings.
- **`kernel-trust`'s transitive half has never run under its own self-test**
  (s859). The self-test calls `scan_file` on one fixture and checks disclosure
  classification; it never builds the import graph, so `shortest_path_to` and
  `transitive_closure` — the two functions that produce the *18.8% transitively
  compiler-trusted* figure quoted above — do not execute. The roster reads
  11/11 PASS either way. Screen the rest with
  `python3 scripts/audit-selftest-coverage.py`, which traces each `--self-test`
  and buckets the unrun lines into plumbing / whole-tree traversal / **analysis**
  (only the third matters — a fixture legitimately skips the first two).
  Logged as `pexp-859-01`; by that experiment's own falsifier two instances is
  the boundary between an incident and a class, so this is recorded as two
  instances and a cheap way to check the other nine, **not** as a class.

### Triage state (s739 introduction snapshot; updated s849+)

| Detector | Gate (at s739 introduction) | Current status |
|---|---|---|
| `dimension-lint` | available, **not wired** | 16 high findings (15 mis-tagged measurements + 1 inhomogeneous comparison; 5 comparison findings overall) need author triage: retag, or acknowledge with `dimensionless-by-design` |
| `measurement-hygiene` | available, not wired | 2 criticals are real data defects; fix before gating |
| `falsifier-lint`, `kernel-trust`, `phantom-enforcement` | available, not wired at s739 | `kernel-trust-gate` (ratchet at 94 direct escape sites) is now wired into `INTEGRITY_CHECKS` |
| `empirical-slack`, `construction-tautology`, `conjunct-independence`, `orphan-premise` | advisory only at s739 | `construction-tautology-gate` (ratchet at 24 HIGH) and `rigor-gate-advisory` are now wired into `INTEGRITY_CHECKS` |

*(Historical s739 note: at introduction none were folded into `INTEGRITY_CHECKS`; subsequent sessions wired `construction-tautology-gate`, `kernel-trust-gate`, and `rigor-gate-advisory` into `Makefile` `INTEGRITY_CHECKS`, which now totals <!-- AUTO-STATE:integrity-checks -->49<!-- /AUTO-STATE:integrity-checks --> standalone checks alongside the frozen 22 reported dimensions in `integrity-summary.py`.)*

### Suppression idioms

Each detector honours an in-source comment within 4 lines above the
declaration, recording a human verdict rather than silencing a class:
`dimensionless-by-design`, `exact-by-definition`, `slack-by-design`,
`unfalsifiable-by-design`, `tautology-of-construction`,
`compiler-trusted-by-design`, `orphan-premise-by-design`, `phantom-by-design`.

### Fixtures

Every detector ships a planted-fraud fixture in `tests/honesty-fraud-corpus/`
carrying **both** positives and negative controls, and `make rigor-selftest`
runs all twelve (the twelfth, `detect-warrant-empty`, keeps its fixtures inline
in its `--self-test`; see the s905 section below). An unvalidated detector is
an unsupported claim.

**And a fixture that never reaches a branch does not validate it** (s859–s861,
`pexp-859-01`). Four confirmed instances: `detect-unrealized-clause`'s index
path, `detect-kernel-trust-extension`'s entire transitive half — which produces
the *18.8 % transitively compiler-trusted* figure quoted above — and the
`Set.Iic`/`Set.Iio` arm of both `detect-unfalsifiable-prediction` and
`detect-empirical-slack`, in the second of which it is a bare unguarded
fallthrough. All four self-tests were green throughout. Screen with
`python3 scripts/audit-selftest-coverage.py`.

**The standard for a new fixture entry is a planted mutation, not a coverage
number** (`pexp-861-01`). Coverage cannot distinguish an entry that *asserts*
from one that merely *executes*: adding the `Iic` cases moved
`detect-empirical-slack` from 83 % to 84 %, a delta that would read identically
if the entries asserted nothing. What settles it is copying the detector,
introducing the exact defect the entry exists to catch — moving `Iic`/`Iio`
into the lower-bound tuple — and requiring `--self-test` to flip PASS → FAIL,
naming the new entries. That costs one `cp`, one edit and two runs, and it is
the same move `Validation/MutationTest.lean` makes on the physics side.

---

## Session 845 addition — the witness census (tenth detector)

`make witness-census` · `scripts/detect-unwitnessed-structure.py` ·
report: `.unwitnessed-structure-report.json` · fixture:
`unwitnessed_structure_fixture.lean` (in `make rigor-selftest`)

Asks the question the s841 arc answered by hand: **does anything in the
tree inhabit this structure at all?** `QDarwinismSetup` sat 600+
sessions with zero instances — every theorem quantifying over it could
have been vacuously true, and no detector could see it (hb 557 asked
whether the class deserves one; `CausalSet` was the second sighting,
s842). Distinct from `orphan-premise`, which asks the per-THEOREM
supply question — the s841/s842 instances were visible to neither.

Findings: structures/classes with ≥3 binder sites (`(x : S …)`,
`[S …]`, `{x : S …}`) and zero `def`/`instance`/`abbrev` whose type
ascription's final arrow-segment produces S. `example : S` witnesses are
tiered separately as **anonymous-witness-only** — inhabitation shown but
unnameable, the s826 wall class. Suppression idiom:
`unwitnessed-by-design` within 4 lines above the declaration.

Live counts at introduction: **49 unwitnessed of 228 structures + 3
anonymous-witness-only** across 375 files. Headline finding:
`Observable` (`Physics/Quantum/HilbertSpaceQM.lean`) — the backbone type
of the quantum layer — has 55 binder sites and **no named producer
anywhere in the tree**; `PolymerType` (15 sites), `LocalHiddenVariableModel`
(19), `LorentzianManifold` (16), `LocCovQFTTheory` (15) follow.

Calibration, per the house first-run discipline (a new detector's first
run measures the DETECTOR): two real bugs were caught against ground
truth before shipping — `^\s*` in MULTILINE crossing newlines (broke
line numbers → suppression misses; caught by the fixture), and the
witness pass taking the first colon in a declaration, which can be a
BINDER colon (`def pressure {γ : Type*} [PolymerType γ] : ℝ` counted as
a PolymerType witness; caught because the rigor doc's own known
positive was missing from the first live run — findings tripled 14 → 49
after the fix). Disclosed false-negative surfaces: witnesses minted via
anonymous constructors `⟨…⟩` inside proofs, `S.mk` applications, or
under lambdas are not seen; a "finding" therefore means *no named
producer*, not proved uninhabitedness. **Report-form only — never a
gate**, per the standing never-gate-on-a-first-run rule.

---

## Session 859 addition — the unrealized-clause detector (eleventh)

`make unrealized-clause` · `scripts/detect-unrealized-clause.py`
(+ `--self-test`, in `make rigor-selftest`) · report:
`.unrealized-clause-report.json`

Asks: **does every enumerated clause in a structure's docstring have a
field behind it?** `Pregeometry.FaithfulEmbedding` promises two
conditions — order preservation and matching element density to
spacetime volume — and carries three fields, all three of which realise
clause 1. Clause 2 has no field at all. That single absence is why a
target spacetime with `volume ≡ 0` satisfies `FaithfulEmbedding`, why
the s440 closure of `bits_to_geometry_unconditional` could pick that
witness, and why the s647 audit had to disclose the vacuity in prose.
One missing field, three downstream findings, and the same promise
repeated in the module header and the `@dashboard` relevance line.

Distinct from every existing detector, which read the *proof*: this one
compares a structure's advertised obligations against its type. Nearest
neighbour is `phantom-enforcement` (does "the type system enforces this"
have a mechanism), but that asks about a claim made *for* a type former,
not about clauses enumerated *inside* a docstring.

Findings: a numbered clause whose discriminating content words appear in
no field name, no field type, no `extends` parent, and no structure named
by an instance binder. Suppression idiom: `unrealized-clause-by-design`
within 4 lines above the declaration.

**Report-form only — never a gate**, per the never-gate-on-a-first-run
rule, and because the signal is lexical: a clause realised under
different vocabulary reads as missing.

Calibration, per the house first-run discipline: five mechanical bugs,
found by reading the hits rather than the count, arc 12 → 8 → 7 → 4 → 5.
The one worth carrying forward is the last — folding parameter binders
into the haystack dropped the detector's own founding instance while the
**self-test stayed green**, because the fixture never defined the type
the index needed and so the index path was never exercised. A green
self-test over a fixture that avoids the code path is not a test of that
path. Full arc, and the read of every first-run hit (four of the five
were genuine), in the script docstring.

**Session 864 — bug 6, and the false positive retired.** s859 left the
one false positive (`C0Semigroup`) unsuppressed on purpose: suppressing
a finding in a file that session had no other business in is how a
reading list becomes a list of things someone already agreed with. The
right repair was a rule fix, not a suppression — the clause is not
"unrealized by design", it is realized, in an *equation*
(`map_add : T(s+t) = (T s).comp (T t)`), and the only word it has is
`semigroup`, the structure's own name. A clause whose discriminating
vocabulary is entirely the structure's name is now **unjudgeable**
rather than missing (`clauses_selfnamed`), alongside pure-symbol
clauses. 5 → 4 findings, all four read as genuine. The self-test carries
a **mutation control**: `fixture_selfnamed` is silent only because of
the rule, and neutralising the rule reproduces exactly the live false
positive — the s861 standard that a fixture must fail when the code it
certifies is removed.

---

## Session 849 addition — the axiom-closure census + the genuine-closure check

`make axiom-carriers` · `make genuine-closure-check` ·
`scripts/axiom-closure-census.py` (+ `--self-test`, `make axiom-census-selftest`) ·
`scripts/genuine-closure-check.py` · reports: `.axiom-closure-census.json`
(tracked, ~250 KB) + `.axiom-closure-pure.json` (gitignored, the ~15k
pure-kernel names) + `.genuine-closure-report.json`.

**One primitive, two questions.** A single `Lean.collectAxioms` sweep over every
project constant (public and private — `privateToUserName?`, not `getRoot`;
the first run's `getRoot` filter silently dropped every private declaration
and showed up as 64 unresolved names), cached on Lean mtime, ~3 s. From it:

1. **axiom → carriers.** The batch/JSON form of `#axiom_carriers` /
   `#axiom_carrier_census` (`PhysProof/Util/AxiomCarriers.lean`), which until
   s849 existed only one axiom at a time inside a Lean file. `push-dashboard.sh`
   now attaches it as `intelligence.axioms[].dependents` (157/157 axioms
   matched by full-name suffix, compiler auxiliaries such as `.eq_1` /
   `.casesOn` filtered) and ships `.axiom-dependency-matrix.json` as
   `intelligence.axiom_matrix` — the `/axiom-simulator` dependents panel had
   rendered "No tracked dependents" for every axiom since it shipped, because
   it read a key nothing sent. Grok's "axiom impact report" was two-thirds
   built and one dead wire.
2. **genuine-classified declarations with a non-kernel closure.**
   `classify-proof-kind.py` never calls Lean; `genuine` is the residual of
   four proof-FORM detectors. First run (s849): of **577** genuine-classified
   done declarations, **458 pure-kernel · 114 impure · 5 unresolved**
   (the sorry-scanner's synthetic `inst_X_L216` names for anonymous instances).
   Impure by bucket: project-axiom 98 · `native_decide` 9 · **`sorryAx` 7** —
   five `Connection.lean` defs (`holonomy`, `holonomyGroup`,
   `parallelTransport`, …) inheriting from the s840 honest-open
   `horizontalLift_exists`, and two `WickRotation.lean` theorems inheriting
   from `Wightman_massGap_implies_OS_massGap`. At s849 those seven were `done` +
   `genuine` in `.sorry-db` and sorry-poisoned in the kernel; the headline
   `genuine` count included them. That was a proof-FORM verdict being read as an
   axiom-FREE one, which is the gap this report existed to size (`prop-2026-08-05-002`;
   subsequently resolved by adding `sorry-transitive` as the seventh proof-kind bucket
   in `classify-proof-kind.py`, holding those 7 declarations out of the headline count).

**Calibration.** `--self-test` is two-sided against the live tree: every name in
`.kernel-sorry-db` `poisoned_full` must be a `sorryAx` carrier here (43 = 43),
the `assert_pure_kernel`-guarded `it_from_bit` must be pure, and
`yang_mills_existence_and_mass_gap` must carry `compact_simple_classification`
(docs/AXIOM-LEDGER.md §1). **Report-form only — no gate**, per the
never-gate-on-a-first-run rule; the hits above were read against source before
this section was written.

---

## Session 905 addition — warrant-empty joins the roster (twelfth)

`make warrant-empty` (now the LAST step of `make rigor`) ·
`scripts/detect-warrant-empty.py` (+ `--self-test`, in `make rigor-selftest`) ·
report: `.warrant-empty-report.json`

The s887 detector joins `.refuted-axioms.json` against the census above: every
declaration whose closure carries a kernel-refuted axiom is warrant-empty. s905
(prop-2026-08-12-014) added three things.

1. **Freshness by mtime.** The age rule (14 days) printed no banner over a 9-day-
   old census that predated the s905 deletions, which listed ten deleted
   declarations as live carriers. Fresh now means the census's `lean_max_mtime`
   equals the tree's, which is the census's own cache key. Anything else prints
   a STALE banner.
2. **Contamination by module, as a fraction.** Actionable carriers / all declarations
   of the module. The denominator is the census's new additive `module_totals`
   key, built from the Lean query's per-row module. When the census predates
   the key, the denominator is reported unavailable, not invented. A fixture
   pins the order: 1/2 ranks above 2/8.
3. **Registry consistency (advisory, read off the census).** A *stale member*
   is a registered axiom that is no longer declared. An *unregistered
   candidate* is a declared axiom with a refutation-shaped sibling
   (`_yields_false` / `_refuted`, stems stripped of `_hypothesis`, `_general`,
   `_axiom`). The check never edits the registry.

It runs last in `make rigor` because it exits 2 on a missing census, which would
abort the steps after it. It is not in `scripts/rigor-summary.py`: that
script's severity walker would read a silent 0 from a report with no severity
field. It is not in INTEGRITY_CHECKS, under the three-clean-runs rule. The
first fresh run (s905): 11 carriers, 9 actionable, headline 4, one module
(PVMIntegration, 9/221), 0 stale members, 0 unregistered candidates.

---

## 2026-10-26 addition — mutant controls on the four core honesty detectors

No session reserved; a Claude worker thread ("honesty loose ends", Mischa's
item 4), branch `claude/honesty-loose-ends-2026-10-26`. Evidence:
`META/honesty-loose-ends-2026-10-26/detector-mutants/`. Nothing in `scripts/`
was changed. Everything below is measurement and proposal.

The four detectors are the ones AGENTS.md tells every author to run before
calling a proof done: `make conditional-form`, `make axiom-discharge`,
`make exfalso` and `make unused-hyp`. They are not among the nine rigor
detectors above, but they share the same failure, and this file records
calibration.

### What happened

While reviewing the E8 compact-simple leaf on 2026-10-26, a reviewer planted
two small sets of known-bad proofs and ran the four detectors with `--root`
(`META/e8-geck-compact-simple-2026-10-26/claude-validation.json`, branch
`claude/e8-geck-compact-simple-2026-10-26`). Set A was written in term mode and
set B in tactic or constructor form. In set A only axiom-discharge flagged its
mutant. Conditional-form (`(hP : P) : P := hP`), exfalso-vacuous
(`absurd h (by decide)`) and unused-hypothesis (`(ha hb hc) : 0 = 0 := rfl`)
each missed theirs. In set B all three flagged their mutant. Re-measured here,
two parts of that record need correcting:

- **Unused-hypothesis did not miss because of term mode.** It missed because
  of its trivial-proof exemption (`detect-unused-hypothesis.py:51-54`,
  `:257-262`, `:353-354`). Any proof starting with `rfl`, `decide`, `trivial`,
  `simp`, `norm_num`, `ring`, `omega` or `positivity` returns no finding before
  any binder is checked. Term-mode mutants are otherwise handled.
- **Set B planted no axiom.** Axiom-discharge's 0 findings on set B are
  correct, not a miss. The set-A mutants for conditional-form also carried a
  docstring saying "MUTANT conditional form", which counts as a disclosure,
  so `--gate` could not have failed on them even if they had been flagged.

The "three of four detectors miss" headline is therefore right in its count
but not in which three. The broader measurement below shows that all four
miss whole families of shapes.

### Mutant matrices

Each detector got a matrix of planted shapes plus clean controls, built by an
independent agent. Every file typechecks with `lake env lean`, and every
should-flag case was confirmed bad by `#print axioms` or by reading the proof
term. A second agent then re-ran the files against the unmodified script and
reproduced every number. "Prototype" is a patched copy kept outside the repo
(`prototype.patch` in each evidence folder). Some prototype figures are
in-sample: the exfalso holdout was refit, and the axiom-discharge matrix was
written alongside its fix. The held-out and live-tree columns are the honest
measures.

| Detector | Planted shapes caught (current script) | False alarms on clean controls | Prototype | Live-tree change with prototype |
|---|---|---|---|---|
| conditional-form | 4 of 37 | 0 of 24 | 30 of 37, 0 false alarms | 4 new findings, 0 gone (1 true positive is done-counted) |
| exfalso-vacuous | 9 of 64 (matrix + holdout) | 5 of 26 | 61 of 64, 0 false alarms (partly in-sample) | 1 false positive gone, 1 true positive new |
| unused-hypothesis | 20 of 43 | 4 of 19 (2 at high confidence) | 34 of 43, 8 low-confidence false alarms | 470 → 581 findings (16 → 20 high) |
| axiom-discharge | 34 of 81 | 7 of 34 | held-out 36 of 40, 0 false alarms | 56 → 57 findings (1 false positive gone, 2 true positives new) |

### Why each one misses

All four are line-and-regex scanners over source text. Their root causes are
shared more than they differ:

- **The body is found by splitting at the first textual `:=`.** A named
  argument `(G := G)`, a binder default `(k : ℕ := 3)` or a `let` in the
  statement cuts the signature short, and the scanner then reads the wrong
  text as the proof. This is how conditional-form misses
  `lattice_massGap_uniform` (`MassGapFromLattice.lean`). That theorem is
  counted `genuine` in `.sorry-db`, but its body is `⟨Δ₀, hΔ₀, hbound⟩` and its
  own docstring says its bucket "remains conditional-form".
  Locations: `detect-conditional-form.py:160-178`,
  `detect-exfalso-vacuous.py:109-116`, `detect-axiom-discharge.py:144,151`.
- **Body-stop keywords have no word boundary.** The pattern
  `(theorem|lemma|def|…|class|structure|instance…)` ends a body at
  `classical`, `classifyTaoClaim…`, `instanceP` or `definition…`. There are
  420 indented lines starting with `classical` alone, and 1,095 lines in 383
  files match only through such a prefix. The shared
  `scripts/_lean_decl_re.py` `BODY_STOP_RE` (`:93-99`) has the same defect,
  and `detect-degenerate-witness.py` and `detect-conjunct-dependence.py` use
  it. They were not measured here.
- **Only a few textual shapes are recognised.**
  - Conditional-form has no identity signal at all (`classify_theorem`,
    `:304-339`), and its constructor test requires the proof text to start
    with `⟨` (`:366-370`).
  - Exfalso-vacuous returns early for any proof not starting with `by`
    (`:154`); this was already reported as U21__audit-023 in
    `META/audit-2026-09-03` and is still open. It then matches only
    `exfalso`/`absurd` at the start of the first four tactic lines (`:157-160`).
  - Axiom-discharge compares only the first whitespace token of the body
    (`:184-237`), so `show … from`, `id`, `(ax)`, `simpa using`,
    `exact ax.mp`, and constructors built from axioms are all invisible.
- **Declaration headers are matched narrowly.** Unused-hypothesis requires
  the keyword at the start of the line (`:115`), so it never scans 761
  `@[…] theorem`, 670 `private theorem` and 525 `private lemma` declarations.
  None of the four scans `def`, `instance` or `example`, and
  conditional-form and exfalso-vacuous miss a proof carried by a `where`
  auxiliary.
- **Comments and strings are not lexed.** Axiom-discharge reads axiom
  declarations out of string literals (`PhysProof/Linter.lean:226`,
  `Util/AxiomCarriers.lean:504, :649`). It therefore reports 106 axioms where
  the stratification counts 103, and one live false positive,
  `classical_counts_with_background_floor`, comes from the phantom axiom
  `contagion.`. Conditional-form reads 49 prose lines as theorem headers and
  misses 43 real theorems. Exfalso-vacuous matches the word `exfalso` inside
  block comments.
- **Unused-hypothesis drops every binder whose type contains brackets**
  (`:204-209`: `open_ch` is reset at any closing bracket). Fixing that alone
  raises the parsed explicit binders by 31%.

### Why the self-test stayed green

`make honesty-self-test` passes 10/10 with every current script and with
every prototype, so it cannot tell them apart. Each fixture was written in
the one shape its regex was built for:

- conditional-form's positives are all term-mode `⟨…⟩` with two or more
  hypotheses;
- exfalso's are all tactic-mode `exfalso` on the first line, and the exfalso
  fixture file is not valid Lean;
- unused-hypothesis's corpus asserts the trivial-proof exemption as a clean
  control (`clean_trivial_proof (a b : ℕ) : 1 + 1 = 2 := by decide`, with
  `a` and `b` unused);
- axiom-discharge has no fixture for any of its 47 missed shapes.

This is the s861 lesson again (`pexp-861-01`): a fixture validates a
detector only for the shapes it plants.

### What the live tree looked like

On 2026-10-26 each committed report reproduced exactly from a fresh run at
`ba5f0cd1e`, apart from timestamps:

| Detector | Findings |
|---|---|
| conditional-form | 24 conditional-form + 4 tautological, 0 undisclosed |
| axiom-discharge | 56 |
| exfalso-vacuous | 1, a false positive (`K_auxInterp_one`) |
| unused-hypothesis | 470 (16 high confidence) |

The detectors are therefore not silently missing done-counted fraud on
today's tree, with one exception. `lattice_massGap_uniform` is done-counted as
genuine although it is conditional form.

Two weaker-instrument effects do reach other numbers:

- **Unused-hypothesis low-confidence findings.** An Expr-level census of the
  built oleans shows that 427 of the 454 are wrong: the hypothesis is used.
  Yet `scripts/trust-factor.py:412` applies the ×0.7 unused-hypothesis
  penalty to every finding, whatever its confidence.
- **Exfalso severity.** It is high only when the docstring self-indicts, and
  the `--gate` and the `vacuous` bucket read only high findings. An
  unannotated vacuous proof is never gated or counted.

Separately, reading the flagged declarations during triage turned up 38
places where the docstring still claimed more than the Lean, even when a
trailing comment or a tag already counted as the disclosure. Examples: conditional-form theorems described as
the theorem they specify, axiom-held placeholders described as proved, and
unused hypotheses presented as conditions. Their docstring fixes are on this
branch and on its parked sibling (see `META/honesty-loose-ends-2026-10-26/`).

### Proposals (not implemented; owner decisions)

1. **Make the kernel the instrument; keep the regex as a fast pre-filter.**
   Each core question has an exact Expr-level answer after a build, and a
   prototype exists for three of them:
   - axiom discharge: a scan of every theorem whose compiled proof is an axiom
     head, through wrappers, or a constructor built only from axioms. It found
     the prototype's 57 findings plus one policy-excluded case.
   - vacuous closure: a 145-line meta check that walks the proof term's root
     to an empty-type eliminator. Over 35,757 constants it flags exactly
     `mlrandom_implies_incompressible`, the one true positive, in 3.5 minutes.
   - unused binders: a 55-line telescope check (`hasLooseBVar`) that takes
     13 s over 29,912 declarations. It catches 41 of the 43 planted shapes with
     0 false alarms; Lean's own `unusedVariables` linter catches the same 41.
   - conditional form: the analogous check is whether the proof, under its
     binder telescope, is a bound variable or a constructor applied only to
     bound variables. It was not prototyped.

   Wire them as `make *-kernel` targets next to `make axioms`, and diff each
   against its regex report. A disagreement then measures the regex instead
   of passing silently.
2. **Short-term regex patches with the measured deltas.**
   - conditional-form (+321/−22): moves `lattice_massGap_uniform` from
     genuine to specified (565 → 564 genuine). Two adjustments before <!-- freshness-ok: historical prototype delta -->
     landing: treat `_` binders as holes, and make the disclosure match
     reject negations such as "not conditional-form", which appear at
     `ItFromBitUAT.lean:233` and `PolyTime.lean:323`.
   - exfalso-vacuous (+616/−57): the detector's runtime goes from 1 s to 17 s.
   - unused-hypothesis: lands together with its fixture patch, and
     `trust-factor.py:412` should count high-confidence findings only.
   - axiom-discharge: not a safe drop-in as written. Its reviewer found four
     regressions: `|x|` on a continuation line read as a pattern arm
     (311 live signatures), dotted declaration names (734), `mutual … end`
     inside a namespace, and `export`. It also found one new false alarm, a
     data def `n ≠ 0 → Nat`. The corrections are listed in the evidence
     README.
3. **Fix `BODY_STOP_RE`** in `_lean_decl_re.py` and in each detector's inline
   copy (add `\b`). Then re-measure the scanners that share it.
4. **Fixtures must typecheck, and every new detector shape needs a planted
   mutant.** Add the missed shapes listed in each evidence folder's README to
   `tests/honesty-fraud-corpus/`. Compile the corpus as part of
   `make honesty-self-test`.
5. **Policy questions for Mischa:**
   - Should exfalso findings count toward `vacuous` without a self-indicting
     docstring?
   - Should the four detectors gate on kernel results once those exist?
   - Should `lattice_massGap_uniform` move to `specified` now, by a ledger
     edit, before any detector change?

---

## 2026-11-09 addition — guarding the guards

The kernel guards (`assert_pure_kernel` and the axiom census) carry the
weight that the source scanners cannot. The 2026-11-01 study
([proposal](../META/claude-project/honesty-validation-lean436-2026-11-01.md))
found two ways for them to pass on something they should refuse. Both are
now covered by checks that have been shown able to fail.

**Lean's stored axiom tables can drop an axiom** (leanprover/lean4#15226,
present since v4.30.0, still in v4.36.0-rc2). An importing module's
`collectAxioms`, and so `#print axioms` and `assert_pure_kernel`, can omit a
`sorry` or project axiom reached only through an imported structure's field
type. `scripts/axiom-closure-census.py` now walks the kernel constants
itself, with the edges of `CollectAxioms.collect`, and compares every
scanned declaration's non-standard axioms with the table's answer
(`table_check` in the census). A missing, partial or disagreeing check makes
the census not current, so every consumer shows unknown counts instead of
trusting a guard that may have passed wrongly. On 2026-11-09 the check found
0 disagreements over 69,731 declarations. The query takes about 90 s, against
23 s for the first version of the check; most of the difference is the
upstream `sorryAx` scan described below. Only an importing module is exposed: a guard in the module
that defines the structure is not fooled.

No imported code runs in the census process. It imports with environment
extensions unloaded and initializers disabled, reads the per-module axiom
tables straight from the module data, and answers each declaration with a copy
of Lean's own `CollectAxioms.collect` over those tables. On the live tree that
copy gives the same answer as Lean's `collectAxioms` for all 69,731
declarations. Each constant is attributed to the first module whose own
constant list declares it, not by `getModuleIdxFor?`, which also answers for
compiler-internal names (`_redArg`, `_boxed`) an earlier module registered.

The walk leaves upstream libraries (`Init`, `Lean`, `Mathlib`, `Batteries`
and the other roots listed in the query) out of its graph. That is sound only
while nothing non-standard can sit inside them, so instead of walking them
the query checks three things, each of which refuses the census: an upstream
axiom other than the standard three and `sorryAx`; an upstream constant that
uses `sorryAx` itself; and an upstream-rooted module that imports a module
outside those roots, which is what a project file compiled under a name such
as `Mathlib.Evil` would look like. A name whose printed form holds a tab,
newline or carriage return (a `«…»` identifier can) is never printed, since
it could split or forge a query row; it is counted, and any count refuses.
These four came from an adversarial review of the first version (method
`kernel-reverse-walk-v1`), which built a probe for each: a module named
`Mathlib.Evil`, a `sorry` in a fake `Batteries` module, and a forged
`TABLE_CHECK` row. Each probe gave a clean census under v1 and is refused
under v2.

A second review of v2, with three lenses and two skeptics per finding, built
five more. Two of them are closed by the paragraph above. The first was an
`initialize` block in a project module that rewrote, filtered or replaced the
query's output, which loading extensions had required running. The second was a
project declaration named like an `Init` compiler-internal name, which was
attributed to `Init` and never scanned. Further hardening came from the same
review: the parser splits on `\n` alone, refuses anything after the one census
block, and checks a printed mismatch count. Names holding any character Python
treats as a line break, or a comma, are counted instead of printed. The check
also refuses a project module that carries no axiom table and a constant that
no module declares. On those probes, v3 refuses every forgery and hiding
attempt. The one probe it accepts is the `initialize` that forged a clean
block: under v3 that code never runs, so the census reports the theorem's
axiom.

A third review (v3, same method) built eight more probes, and v4
(`kernel-reverse-walk-v4`) handles each:
- A build-time `#eval` can add a second axiom-table record to a module. Lean
  reads the last record and the census read the first. The census now reads the
  last, and refuses a module with more than one record or a table entry for a
  name the module does not declare.
- A project module can re-declare an upstream theorem (Lean accepts a
  re-declaration it subsumes), with a `sorry` or a project axiom as its proof.
  It was attributed upstream and never scanned. Its own body is now checked and
  refused if it reaches a non-standard axiom.
- A project copy of an upstream axiom switched off the foreign-axiom check. The
  upstream checks now read each upstream module's own declarations.
- Two false alarms are gone: unsafe axioms (`lcProof`) on the table side, and
  modules whose declarations are all private.

Out of scope: arbitrary code run at build time (an `#eval`, `run_cmd` or
`initialize` doing IO) can rewrite any artifact the census reads, including
other modules' compiled files. No reading of build outputs survives that; the
answer there is review of metaprograms and replay of the kernel environment.

**`debug.skipKernelTC` leaves no trace.** A declaration added under it never
reaches the kernel, and `#print axioms` reports nothing. Only replay sees it.

**Replay's own census could not fail.** `scripts/EnvcheckCoverage.lean`
printed an acknowledgement for every module in its input list after the
workers finished, so a loop that skipped modules still read as complete. It
now acknowledges only modules whose `replayFromImports` returned, collected
from each worker. With a planted skip-the-last-module mutant, the old adapter
reported CLEAN and the new one fails with "acknowledgements did not match".

**Controls.** `scripts/compiled-honesty-check.py` gained four trust
controls. They run wherever that script runs: `make proof-evidence-prepare`
(through `verify-checkout.py --proof-evidence`) and
`scripts/test-honesty-detectors.py --compiled`. They need real Lean builds,
so they are not part of `make test` or `make integrity`:

| Control | Requires |
|---|---|
| `replay_rejects_bypass` | `tests/compiled-honesty/KernelBypass.lean` builds and its `assert_pure_kernel` passes (the known blind spot), and the real `envcheck.sh` rejects it with the kernel's own message, in two placements, so that at two workers each worker's loop is the one that meets it |
| `replay_clean` | a clean package replays CLEAN |
| `replay_ack_detects_skip` | the real adapter, mutated so each replay loop skips its last module, is refused on its acknowledgements at one and at two workers; an adapter that acknowledges its input list instead reads CLEAN and fails this |
| `table_drop_accounted` | at least one planted drop is reproduced; every planted carrier in `TableDrop.lean` / `TableDropUse.lean` is either reported by the table or caught by the census; no mismatch shows the walk missing something the table has, or names anything outside the fixture; and the census refuses for the disagreement and for nothing else |

Every replay control runs once with `ENVCHECK_WORKERS=1` and once with `2`.
The adapter writes its own attestation beside the module list
(`.lake/envcheck-adapter-loop.json`): the count it parsed, the loop it took, and
which worker started each module. Each run must attest the count it was given
and the loop that count selects.
`ENVCHECK_WORKERS` is what `envcheck.sh` reads; it sets the adapter's own
variable itself. Until the second review the controls passed the adapter's
variable, which `envcheck.sh` overwrote, so every run used the Linux default of
two workers and the one-worker loop was never tested.

Each control was shown to fail on its own planted fault, with the others still
passing: the census comparison silenced (`table_drop_accounted`), the bypass
made well-typed so replay accepts it (`replay_rejects_bypass`), and the adapter
reverted to its pre-2026-11-09 version (`replay_ack_detects_skip`). A fourth
fault, a one-worker loop that swallows kernel errors and acknowledges its
input list, fails both `replay_ack_detects_skip` and `replay_rejects_bypass`.
On rc2 the fixture reproduces 3 planted drops (`s11`, `s17`, `s22`); none of
the 48 `sorry` carriers drops. If a toolchain stops dropping them,
`table_drop_accounted` fails rather than passing with nothing to catch, and
the fixture must be re-planted or the control retired.

`make honesty-self-test` (already in `INTEGRITY_CHECKS`) now also runs the
twelve rigor-detector fixtures, which previously ran only inside `make test`.

Not covered: a bypass in a module that replay does not replay (imports are
trusted; only the export path rechecks them), and a drop inside an upstream
library that involves only upstream constants and standard axioms, which by
the checks above can carry nothing non-standard.
