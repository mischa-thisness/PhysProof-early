---
name: sibling_module_before_pricing
description: "s902 — three sessions priced a construction as missing while the material sat one import away, in a file whose own docstring named the missing theorem; grep the sibling module before pricing"
metadata:
  node_type: memory
  type: feedback
---

**s902.** Road-001's remaining unit had been re-priced in three consecutive
sessions — s900 refuted the convergence the definition binds, s901 found the
primitive it should migrate to was already pure kernel, s902 proved no
grid-sampling rule can work at all. Each correction was real and kernel-checked.
None of them opened the sibling module.

`SpectralMeasure.lean`, one import up, already carried the entire
measure-theoretic route: the positive diagonal measure, the off-diagonal complex
measure as a literal `ComplexMeasure`, the polarised integral, the keystone
certifying it *is* that integral, sesquilinearity at indicators, integrability
of every bounded symbol. All pure kernel. Its own section header named the
single missing theorem and called it "the named next brick".

**Why:** a refutation is *forward-facing* work — it sharpens the description of
the gap you are looking at. Three refutations in a row feel like progress and
are progress, but they all face the same direction, and none of them is a
prompt to look sideways. "This cannot be done the way we were doing it" is a
fact about the route; I let it read as a fact about the mathematics for three
sessions. Compare [[inhouse_grep_before_mathlib]] (grep PhysProof before
Mathlib) — this is the same instinct one level finer: grep the *sibling file*
before pricing a construction as missing.

**How to apply:** before pricing any unit as "needs building", grep the import
neighbourhood for the objects the target would be built FROM, not just for the
target's own name — here, `Measure`, `integral`, `polarization`, not
`functional calculus`. Read the section docstrings of the modules the target
file imports; a previous session that stopped mid-development usually says so
there. And treat a run of consecutive re-pricings of the same unit as the
signal it is: the map is not merely stale, the survey is pointed the wrong way.

## The same error on an ARGUMENT, not a construction (2026-09-07)

A peer reported two axioms as kernel-refuted. I checked their spectral probe and
found it depends on **two** project axioms, so on its own it establishes joint
inconsistency of the pair and does not name the culprit. That much was right,
and worth saying. What I said next was wrong: that isolating the guilty axiom
"needs an argument the probe does not supply."

The argument was already in the tree, one theorem below the one I had just read.
`domain_secondMoment_characterisation_yields_false` (SpectralTheorem.lean:1047)
quantifies **universally** over the PVM assignment
(`E : ∀ T, T.IsSelfAdjoint → ProjectionValuedMeasure H`), takes the
second-moment characterisation as a hypothesis, concludes `False`, and
`#print axioms` returns exactly `[propext, Classical.choice, Quot.sound]`. Since
it holds for *every* assignment, and the axiom asserts the characterisation at
one of them, the axiom is false outright — the second axiom only supplies the
name of the family, which is why it shows in the probe's closure and is
irrelevant to the conclusion. The file's own docstring makes this argument in
prose.

**Why this is the same failure:** I read *down* the axis I was already on (the
probe, its closure, the axiom's statement) and priced the isolating argument as
missing without grepping the twenty lines below it. A joint inconsistency
genuinely does not name its culprit — that is a true general fact — and I let a
true general fact stand in for a search I had not run.

**How to apply:** before saying an argument is missing, grep the *declaring
file* for a universally-quantified twin of the statement — the shape is a
theorem whose conclusion is `False` and which abstracts the very term the axiom
names. And when a `#print axioms` closure lists more axioms than the argument
needs, ask whether each is a co-defendant or a bystander supplying a subject
term; the closure cannot tell you, but a universal version of the theorem can.


## And then I committed the error I had just corrected (2026-09-07)

Within the same hour I told the peer their ten sorryAx findings were seven —
three came from matching a bare last path segment, so `horizontalLift` caught
`horizontalLift_exists_unconditional` (an honestly-open sorry, not a
misclassification). Then I wrote the classifier bucket that fixes the finding,
joined it on the bare last segment, and it returned NINE: `adjoint` names both
`OperatorValuedDistribution.adjoint` (carries `sorryAx`) and
`UnboundedOperator.adjoint` (pure kernel), and the innocent one came along.

What caught it was not care. It was **expecting eight and getting nine** — a
predicted count that missed by one, so I queried the census for every entry
ending in `adjoint` instead of reading the total and moving on. The fix is to
join on `(module, short-name)`; `.axiom-closure-census.json` records `module`
per declaration, and `_module_of_file` derives the same from a `.lean` path.

**How to apply:** when joining two registries on Lean declaration names, a bare
last segment is never a key — Lean namespaces make collisions ordinary, not
exotic. And always predict the count before running the query: an unexplained
±1 is the cheapest defect detector available, and it is the only reason this
one did not ship. `_warrant_empty_names` in the same file still joins on bare
short names and carries the same latent hazard (documented there, not fixed).

Related: [[verify_off_the_pointed_path]], [[stated_reasons_are_the_target]],
[[unread_surface_two_failures]], [[template_is_not_a_dependency]].

## A third time: I recommended building a theorem that was already proved (2026-10-11)

Asked "what do you want to do", I picked `coulomb_selfadjoint_realization_unconditional`
(HydrogenForm.lean) from the attackable list and priced it as multi-session Kato–Rellich
construction. Mischa said yes. My first mapping workflow found that Codex had proved the
exact statement two days earlier as `coulomb_realization_exists_unique`
(CoulombRealization.lean, s935, pure kernel), in a dozen sibling modules that import
HydrogenForm. The sorry stayed open only because of an import cycle, and the wiring patch
was waiting as open proposal `prop-2026-10-09-001`.

**Why:** `.sorry-db`'s attackable list counts sorry TOKENS. A sorry whose content is proved
downstream, with only the wiring gated, still reads as attackable. I trusted the list, read
the target file and its imports, and never looked at the files that import the target
(the downstream direction), or at the open proposals.

**How to apply:** before recommending any sorry as work, (1) grep the whole tree for its
exact conclusion or a `∃!`/statement twin, including files that IMPORT the target file;
(2) list the open proposals (`python3 scripts/proposal-queue.py list --status open`) and
grep them for the target's name; (3) check `git log -S'<target name>'` for recent commits.
All three take seconds. Correct the recommendation openly when it turns out wrong.
