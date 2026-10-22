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
