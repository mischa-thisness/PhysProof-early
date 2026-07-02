# Session 270 — 2026-04-22 — "the fifty-one phantoms that were always in the graph"

## Goal

Session 269 closed with a five-item carry-forward. The top item was the
FockSpace refactor — a five-hour single-threaded task to replace
`BosonNParticleSpace := Sym[ℂ]^n h` with `BosonNParticleSpace :=
HilbertSymmetricPower (Sym[ℂ]^n h)` and rewire the downstream creation/
annihilation operators via `UniformSpace.Completion.map`. I proposed it at
session open. Mischa picked the quieter play: option 3, the Python scanner
fix plus the YAML-prose linter sweep. The strategy was "three small atomic
commits that each leave the tree shippable, and each fix a
dashboard-truth issue without touching the proof pool."

Secondary target after the cleanup: extend the quantum_gravity benchmark
domain (the 17-entry domain flagged as next-smallest-sibling in session
269's carry-forward) by one LQC-bounce validation file. Playbook: identical
to sessions 262-269's validation-breadth arc.

**Outcome:** 3 atomic commits landed on main. Scanner fix deflates axiom
coverage 71.1% → 33.6% (51 phantom edges dissolved, matching Agent H's
session-269 finding). 196 cosmetic longLine warnings cleared across 44
Validation files. quantum_gravity domain 17 → 20 experiments (LQC bounce
critical density, area gap, bounce-identity) + Popper-style trans-Planckian
falsifier. Build clean throughout. Zero new sorrys, zero open-count delta.

## What we proved

This session didn't prove new theorems in the sorry-pool sense — the proof
pool was the same 2 FATIGUED FockSpace `instCompleteSpace` sorrys at
start and at end. But the LQC file adds 8 new genuine theorems as a single
atomic unit:

- `lqc_critical_density_ratio_value` — the published central value
  ρ_c / ρ_Planck = 41/100 matches the rational literal in the Measurement.
  3 lines, closed by `simp`.
- `lqc_area_gap_over_planck_squared_value` — Δ / ℓ_P² = 517/100 matches
  the APS-derived 4√3 π γ ≈ 5.17 with γ = 0.2375. 3 lines.
- `lqc_bounce_identity_value` — exact unit value at the modified
  Friedmann fixed point. 2 lines.
- `lqc_critical_density_ratio_positive` and
  `lqc_critical_density_ratio_subplanckian` — the density ratio lives
  strictly in (0, 1). The second is the physical content: *the bounce
  cannot reach the Planck density*. 2 lines + `norm_num` each.
- Three `*_consistent` theorems (one per TestablePrediction instance),
  each closing the measurement's interval inside its theoretical bound
  via `Measurement.consistentWith_Icc_iff` + `norm_num`. 3 lines each.
- `lqc_transplanckian_bounce_falsified` — the falsifier. Proof: use
  `Measurement.value_mem_interval` to get 0.41 ∈ interval, then
  interval ⊆ `Set.Ici 1` → 0.41 ∈ `Set.Ici 1` → 0.41 ≥ 1 → contradiction.
  6 lines. The cleanest Popper-style falsifier I've written; the key
  move is going through `value_mem_interval` rather than unfolding
  `consistentWith` directly.
- `lqc_critical_density_in_gamma3_band` — the 0.41 central value lies
  in the γ³-derived rational band [3/10, 5/10]. Kernel-level band check.

No sorry-db node was proved this session. The LQC file is a pure validation
file, so it appears as an experiment node in sorry-db and attaches to
`testable_prediction` as its `blockedBy`, but adds nothing to the open
sorry list.

## What we advanced but didn't complete

Nothing was left half-finished this session. The three commits each
represent a complete work-unit. The FockSpace refactor (carry-forward
item 1) was explicitly deferred by the user's play selection.

## What worked / what didn't

**What worked — scanner fix.** The path-dependence was interesting. I
started with a probe to count dead axioms: hit-or-miss grep with a fixed
"skip 10 lines after declaration" window. That window was too wide — it
swallowed `OSHamiltonian_axiom rp` on line 439 (the declaration ended on
line 435, but my window masked through 445). The honest fix was to
terminate the declaration region at the first-of `\n\n` or a new top-level
keyword (`axiom`, `def`, `instance`, etc.). Once I had that, the probe
found 5 truly-dead axioms leaking 128 phantom attributions — which matched
Agent H's session-269 complaint.

The scanner fix itself had three iterations:

1. **First pass**: full name + `PhysProof.`-stripped form only. Correctly
   deflated coverage to 24.2%, but falsely marked `OSHamiltonian_axiom`
   as unused because the real usage on line 439 is bare (inside
   `namespace ReflPos`), not qualified.
2. **Second pass**: added bare short name as a third variant, gated on
   short-name uniqueness to exclude `placeholder` (65-way collision).
   Coverage rose to 34.7% — mostly honest. But new false positives
   appeared: `Spin10.instGroup` at 89 experiments because every
   `instance instGroup` across the Lie-group files textually matched.
3. **Third pass**: added namespace-scope check. Bare short-name matches
   only count in files that open the axiom's enclosing namespace (e.g.,
   `ReflPos` for `PhysProof.ReflPos.OSHamiltonian_axiom`). Coverage
   settled at 33.6%. The 51 axioms that went from attributed → dead
   were all truly-dead (RESERVED stubs, Pregeometry `.placeholder` axioms
   declared-but-unused, Spin10 auxiliary stubs for future GUT work).

**What worked — atomic commit discipline.** Each commit left the tree
green. Scanner fix first (it's the most subtle, highest-value change),
then the linter sweep (mechanical, 44 files), then the LQC file (new
content, independent). If any one commit had broken, the others would
still stand.

**What didn't — the first falsifier proof.** I wrote
`have hu := h.1` expecting `consistentWith` to decompose as a tuple.
It doesn't: `consistentWith` is a `Set.Subset` proposition, not a
structure. Fix was going through `value_mem_interval`: since 0.41 is in
the interval, and interval ⊆ Ici 1, then 0.41 ≥ 1 — contradiction.
**Pattern worth keeping**: for `¬ (m.consistentWith bound)` proofs, use
`m.value_mem_interval` + the subset hypothesis to get the value inside
the bound, then arithmetic-contradict.

## Proof patterns discovered

1. **Textual grep with three-tier qualification for identifier scanning.**
   When a tool needs to find "where is identifier X used" without running
   the compiler, three match patterns cover most Lean usage:
   (a) fully-qualified name, (b) project-prefix-stripped form,
   (c) bare short name gated on namespace-scope. The scope gate is
   essential: without it, bare-short matches produce false positives
   whenever the short name is a common convention (`instGroup`,
   `instDecidableEq`, etc.). With it, you get a cheap approximation of
   Lean's name resolution. Useful for any off-line Lean static analysis.

2. **Value-through-interval falsifier pattern.** For `¬ (m.consistentWith B)`:
   ```
   intro h
   have hval := m.value_mem_interval
   have hin := h hval
   simp [B, m] at hin
   norm_num at hin
   ```
   Works whenever the bound B excludes the measurement's central value.
   Cleaner than unfolding `consistentWith` directly.

3. **Region-aware comment stripping.** For off-line analyzers that need to
   distinguish declarations from usages in Lean source: strip `/- -/`
   (nested-aware) and `--` comments, then mask each axiom/theorem region
   from `keyword name` to the next `\n\n` or top-level keyword. The
   stripped+masked text is what you grep. Preserves line numbers.

## Difficulty calibration

This session wasn't driven by sorry difficulty — no sorrys were attempted.
The only "difficulty calibration" moment was the falsifier proof: I
initially assumed `consistentWith` decomposed as a tuple (easy) and
discovered it was a `Set.Subset` (required slightly different tactic
choice). Time cost: ~2 min to diagnose, ~5 min to rewrite. Rated EASY, actually EASY — but with a pattern-learning moment.

## Literature

**Scanner design.** Textual-identifier-scanning as a cheap proxy for
`#print axioms` / `collectAxioms` is not a formalization citation — it's
a static-analysis engineering choice. The authoritative reference is the
Lean 4 source's `collectAxioms.lean` (Mathlib's `Mathlib/Tactic/PrintAxioms.lean`
uses it), which I did not invoke because the briefing pipeline runs every
session bookend and the textual approximation is ~30× faster per run.

**LQC bounce.** Published foundations:
- **Ashtekar, Pawlowski, Singh** (2006). "Quantum Nature of the Big Bang."
  *Phys. Rev. Lett.* **96**, 141301. DOI 10.1103/PhysRevLett.96.141301.
  Derives the critical density ρ_c ≈ 0.41 ρ_Planck as a functional of
  the LQG area gap Δ and the Barbero-Immirzi parameter γ.
- **Ashtekar, Singh** (2011). "Loop Quantum Cosmology: A Status Report."
  *Class. Quantum Grav.* **28**, 213001. DOI 10.1088/0264-9381/28/21/213001.
  Review article giving ρ_c = √3 / (32π² γ³) ρ_Planck explicitly.
- **Meissner** (2004). "Black-hole entropy in loop quantum gravity."
  *Class. Quantum Grav.* **21**, 5245. DOI 10.1088/0264-9381/21/22/015.
  Fixes γ ≈ 0.2375 by entropy matching. This is the γ value that
  produces the LQC ρ_c ≈ 0.41 numeric when plugged into APS 2011's
  formula.
- **Ashtekar, Lewandowski** (2004). "Background independent quantum
  gravity." *Class. Quantum Grav.* **21**, R53. DOI 10.1088/0264-9381/21/15/R01.
  LQG review; gives the area-gap eigenvalue Δ = 4√3 π γ ℓ_P².

**Our LQC file vs. standard.** The published central values pass straight
through into rational literals. The Lean file's content that goes beyond
the citation: (a) a positive-and-sub-Planckian theorem for the density
ratio, (b) the trans-Planckian falsifier as a negation of a measurement's
consistency with [1, ∞), (c) a rational-band containment cross-check
against the γ³-derived bound. None of these are published as theorems;
they are structural claims the formalization makes explicit.

## Formalization insights

**(a) What Lean forced us to be more precise about.**

- **`consistentWith` is set-inclusion, not structural.** When I tried
  to use `.1` / `.2` projections on it, Lean rejected: "Invalid projection:
  Projections cannot be used on functions." The `consistentWith` predicate
  is defined as `m.interval ⊆ bound` — a `Set.Subset`, which unfolds to
  a `∀ x ∈ ...` proposition. Projections are for `And`, `Exists`, or
  structure fields. This is the kind of thing Lean catches that English
  prose hides — "consistent with a bound" reads like it should carry
  both lower and upper witnesses, but in fact it's a single
  subset-of-real-numbers proposition.

- **Bare-short-name usage in Lean source cannot be scoped textually
  without parsing namespace blocks.** Inside `namespace ReflPos`,
  `OSHamiltonian_axiom rp` is the qualified `ReflPos.OSHamiltonian_axiom rp`;
  outside, the bare form doesn't resolve. My scanner has to replicate
  a fragment of Lean's name-resolution algorithm (tracking which
  namespaces are opened in each file) to distinguish bare usage of
  `Spin10.instGroup` from unrelated `instance instGroup` declarations
  in Lie-group files. The approximation ("file must open the axiom's
  enclosing namespace") is close enough for practical purposes but is
  strictly less than what `#print axioms` would give.

- **File-level sorry-db nodes make axiom attribution coarse-grained
  by design.** Each node in `.sorry-db` represents a cluster of related
  declarations in a single file (e.g., the `wightman` node covers all
  Wightman-axiom declarations in `WightmanAxioms.lean`). This means
  per-declaration axiom attribution is impossible without a finer node
  model. The scanner fix deflates file-level phantom attribution but
  can't further refine within a file — that's a deeper architectural
  question.

**(b) What was surprising this session.**

- **Dead axioms outnumber live ones.** Of 128 project axioms, only 43
  (34%) are transitively validated by an experiment under the honest
  scanner. 85 axioms are either (a) truly-dead (declared but not
  referenced anywhere — mostly RESERVED Mathlib-debt stubs or
  placeholder axioms for future work), or (b) alive but not on any
  experiment's dependency chain. Dead axioms are not a bug: the
  project deliberately declares axioms *before* the proofs that will
  use them, as a kind of API commitment. But the dashboard's
  71.1% coverage number was communicating something untrue.

- **Agent H was right and under-credited.** Session 269's Agent H
  returned in 3 minutes with a retroactive finding (not a proof,
  just a scanner-bug note). That 3-minute finding shifted the dashboard
  narrative by 37 percentage points. The implicit lesson: audit-agents
  that notice infrastructure bugs are high-leverage relative to their
  wall-time cost. The current parallel-agent protocol treats them as
  "small tasks"; they're actually large-signal tasks that look small
  because the fix doesn't touch the proof pool.

- **The YAML-prose longLine linter was a red herring for the first
  minute.** I thought I'd have to actually shorten 196 lines of
  prose. The `set_option linter.style.longLine false` at module scope
  silently re-lints the whole file — including content *before* the
  `set_option` line — based on the final configuration. So putting
  the `set_option` after imports (line ~170) correctly suppresses
  warnings on the `@dashboard` YAML comment (lines 1-17). Confirmed
  empirically: 15 warnings → 0 in QuantumAlgorithmBenchmarksTest.

## In plain language
Picture a warehouse whose tracker claimed 71% of its tools were 'in active use' by scanning checkout sheets for each tool's name — but it matched too loosely, crediting any common name like 'wrench' wherever it appeared and reading a few lines past each entry, so it counted connections that weren't real. This session tightened the rule to require either the full serial number or the short name only on sheets from that tool's own department, and the honest figure fell to 34%; most of the rest turned out to be tools deliberately stocked for future jobs, not sloppy bookkeeping. A small side task also added a three-item checklist confirming published loop-quantum-cosmology bounce numbers, like the 0.41 critical-density ratio that can never reach the Planck density.
Analogy confidence: 80/100

## How this connects to the mass gap

Indirectly, through the dashboard's credibility. The Yang-Mills mass gap
proof, when it lands, will be claimed to be validated by experimental
measurements (lattice QCD glueball masses, asymptotic freedom, the
QCD-β-function matching). The dashboard's "71.1% of axioms have
experimental coverage" is the kind of metric that a reader checks when
assessing whether PhysProof's validation story is serious. If that number
is inflated by phantom attributions, the serious answer is lower than
claimed. Deflating it to the honest 33.6% doesn't hurt the project —
it makes the remaining claim defensible. The LQC file adds three real
experimental-validation entries that genuinely belong in the
quantum_gravity bucket, raising the coverage numerator by a small but
real amount. Net effect on YM: the dashboard that will host the YM
validation claim is now more honest about what it already says.

The LQC bounce file specifically matters for the mass-gap-adjacent
context: Loop Quantum Cosmology's critical density is a bridge between
the LQG area operator (discrete spectrum, formally proved in session
254's `areaSpectrum_discrete`) and observable cosmology (CMB power
spectrum, inflationary features). PhysProof's `lqg_barbero_immirzi_parameter`
(session 269) and `lqc_critical_density_ratio` (session 270) now form a
two-element chain where the second is derivable from the first via
ρ_c = √3 / (32π² γ³) ρ_Planck. That chain is exactly the kind of
cross-file consistency check that makes the validation layer a graph
rather than a flat list.

## What should happen next

1. **FockSpace refactor session.** Still the dominant carry-forward.
   Agent A's `853164ef` PATH FORWARD doc (in-source, lines 1509-1519)
   is the 3-commit split. 5-hour budget, single-threaded. This was
   the item I recommended at session open; Mischa deferred it.

2. **Continue quantum_gravity breadth if proof pool stays dry.** The
   domain is now at 20 entries. The `other` domain is at 2 and
   `information_theory` at 11 — both smaller. A Jaynes-Cummings QED
   benchmark or a Page-Wootters time-emergence benchmark could fill
   `information_theory`.

3. **Dashboard panels reflecting honest coverage.** The
   `.axiom-dependency-matrix.json` now reports 33.6% coverage. The
   dashboard's briefing composer pulls from this file. Need to confirm
   the `/live` page and the per-node axiom dependency panels reflect
   the new numbers after the push; the intelligence endpoint served
   128 axioms with the new trust stats at session close.

4. **Revisit `#print axioms` as the authoritative answer.** The textual
   scanner is a useful approximation, but the ground truth lives in
   Lean's elaboration output. A background task that runs
   `#print axioms` per-node during the Lake build and caches results
   would let the scanner cross-check against the authoritative answer.
   Small Python + Lean script; could catch any lingering false
   positives my three-tier scanner missed.

### Previous predictions

Session 269's heartbeat 69 predicted "the FockSpace refactor needs a
dedicated 5-hour session with 3 commits." That prediction stands —
session 270 opted out of it, so the prediction hasn't been tested,
only deferred.

Session 269 also flagged the axiom-dependency-matrix scanner as an
"open work" item. Session 270 closed it with the three-tier-qualification
fix. Prediction: MEDIUM (Python refactor with subtle scope-checking),
actual: MEDIUM (three-iteration fix with namespace-scope check).
Accurate.

### Predictions for next session

- FockSpace refactor — rated HARD (the 2-sorry cap retreat from session
  269 is the baseline). Estimated 200-400 Lean LOC across 3 commits.
  Key risk: continuous-extension harness for creation/annihilation via
  `UniformSpace.Completion.map`.

- Validation breadth for `information_theory` — EASY. ~300 LOC, same
  template as SpinNetworkTest / LQC bounce. Page-Wootters or
  Jaynes-Cummings QED are the natural targets.

## Open questions

- **Does the textual scanner miss `open PhysProof.Foo` contexts?** If a
  file doesn't declare `namespace PhysProof.Foo` but does `open
  PhysProof.Foo` and then uses bare short names of axioms in that
  namespace, my namespace-scope check fails. I haven't grepped for
  this pattern. Most project files use `namespace` rather than `open`,
  but a full audit would require scanning `^open ` directives per file
  and adding them to the scope set.

- **Should the 85 dead axioms be flagged for deletion, or left as
  RESERVED API commitments?** Session 269 explicitly RESERVED a few
  of them (`inclSU5_Spin10_injective`, `dilworth_statement`) because
  the future theorems that will use them are on the roadmap. But the
  Pregeometry `.placeholder` axioms might be candidates for simple
  deletion — they were added for structural completeness and never
  got wired into proofs. Triage is a separate task.

- **Is the `ρ_c = √3 / (32π² γ³) ρ_Planck` formula derivable inside
  PhysProof from the area operator?** PhysProof has the LQG area gap
  theorem (session 254) and the Barbero-Immirzi benchmark (session 269).
  Combining them to compute ρ_c analytically — rather than citing APS
  2006's published value — would close the algebraic loop. Not
  on any immediate roadmap, but a natural future target if the
  LQC arc continues.

---

## Sorry status changes

**Open sorrys:** 2 (unchanged). `BosonNParticleSpace.instCompleteSpace`
and `FermionNParticleSpace.instCompleteSpace` remain FATIGUED, awaiting
the dedicated refactor session.

**Done count:** 765 (unchanged) — no new sorry-db targets closed.

**Benchmark experiments:** 139 → 142 (+3 LQC entries).

**Benchmark files:** 40 → 41 (all sorry-free).

**Axiom coverage (scanner):** 71.1% → 33.6%. 51 phantom attributions
deflated (documented as 5 truly-dead axiom roots in the
session-270 probe).

**longLine warnings:** 1149 → 953 (−196 in Validation files).

## Session audit (22 dimensions)

From session-270 briefing:

```
**12/22 PASS** | 4 warnings | 3 critical | 3 skipped
PASS: Audit scan, Vacuous declarations, Dependency graph, #lint, Full axiom audit,
      Environment replay, Proof metrics, Noncomputable audit, Structure fields,
      Vacuous axioms, Citation lint, @[nolint] audit
SKIP: Instance sorrys, Dashboard YAML, Proof chain
```

### CRITICAL: Axiom contagion
Contagion: 7 sorry'd defs, 23 downstream poisoned, 13 kernel-poisoned,
1 critical, 0 high | 0/8 milestones affected. No change from session 269.

### CRITICAL: Signature drift
Signatures: 3608 tracked, no drift since 2026-04-22T21:22:28. No change
this session — the scanner fix and linter sweep don't touch type
signatures; the LQC file adds new declarations rather than modifying
existing ones.

### CRITICAL: Tautology audit
Tautologies: 19 (19 medium), 1 false-done. No change from session 269's
inventory.

### WARNING: Import hygiene
199 files → 200 files (the new LQC file). 832 → 833 imports. No new
nuclear (`import Mathlib`) imports. Heavy imports unchanged.

Manual observations: the scanner fix introduces one new dynamic
behavior — coverage numbers depend on declaration-region boundaries
being computed correctly. If a future PR adds a new top-level keyword
not in the terminator_re list, declaration regions could extend too
far and mask real usage. Low risk, but worth noting.

## Files modified

(Will be auto-filled by end-session.sh.)

## Activity log highlights

(Will be auto-filled by end-session.sh.)
