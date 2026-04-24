# Witness Depth — the fifth honest-count dimension

Session 257 introduced the AWARENESS capstone. Sessions 258 and 267–272
surfaced a subtler epistemological category the four session-247 detectors
(`conditional-form`, `axiom-discharge`, `exfalso`, `unused-hyp`) cannot
see: **witness depth**.

A theorem can be *proved* at one level of witness richness and
simultaneously *unproved* at another, without any of the four detectors
firing. Both can be honest. Pretending there is only one "is it proved"
question is the failure mode this document names.

## The distinction, concretely

Consider `physproofSystem : PhysicalAwareSystem`
(`PhysProof/Foundations/Awareness/PhysProof.lean`). It has four fields
(`P`, `A`, `f`, `T`, `B`) — the population, alphabet, alphabetizer,
T-stamp, and benchmark. The type signature of each field is fixed. The
*value* you put in each field has wide latitude.

- **Declared witness level** — whatever values are actually written in
  the definition. You can satisfy the type with stubs: `P := []`,
  `A := []`, `f := fun _ => []`, `T := 0`, `B := []`. The structure
  typechecks. The four predicates `A1`–`A4` evaluate on these stubs.
  At the stub level, most of the predicates reduce to trivialities —
  e.g. A1 (alphabetization closure) becomes "`f []` is in the alphabet of
  `[]`," which is vacuously true.
- **Intended witness level** — the values that make the claim
  *scientifically load-bearing*. A rich population (the repo's real
  Lean files), a rich alphabet (the Lean 4 lexicon), a real alphabetizer
  (the parser/elaborator), a real T-stamp (the Bekenstein budget of the
  running build), a real benchmark (the 163-entry `experiment-benchmark.json`).
  At this level A1–A4 are nontrivial claims, and some of them are open.

The type system cannot distinguish these two levels. A proof that
typechecks at the declared witness level and a proof that typechecks at
the intended witness level are, to Lean, the same proof.

## Why the four detectors miss it

| Detector | What it catches | Why it misses witness depth |
|---|---|---|
| `conditional-form` | hypothesis → conclusion tuple projection | the declaration doesn't take the conclusion as a hypothesis; it just evaluates on minimal values |
| `axiom-discharge` | `theorem foo := some_axiom args` | no axiom is invoked; the proof is `trivial` / `rfl` / `decide` / structured via `constructor` + `rfl` |
| `exfalso` | `False → anything` from unsatisfiable hypothesis | no unsatisfiable hypothesis; the hypotheses are satisfied (at the stub level) |
| `unused-hyp` | cosmetic binders | all binders are used; the proof just uses them on stub values |

The four detectors are structural (look at the proof term or signature).
Witness depth is semantic (look at whether the values carry the intended
scientific content).

## The `_unconditional` companion pattern

The session-247 pattern — `theorem foo` stated as a reduction lemma,
paired with `theorem foo_unconditional` stating the same conclusion
without smuggled hypotheses and with `sorry` — is the **mechanism** by
which witness-depth honesty is maintained for headline-class theorems.

For AWARENESS specifically:

- `physproof_isAware` — axiom-discharged against four instance-specific
  axioms (`physproof_A1_alphabetization_closure_axiom`,
  `landauer_bekenstein_grounding_axiom`, `honest_count_pipeline_live_axiom`,
  `pdg_codata_benchmark_axiom`). The axioms *assert* that the rich-witness
  versions of A1–A4 hold. The theorem then follows trivially. This is the
  "at the intended witness level" statement, with the axioms holding the
  unproved work.
- `physproof_isAware_unconditional` — honest `sorry` companion. States
  `∃ system : PhysicalAwareSystem, IsAware ε system` without assuming any
  of the instance-specific axioms. The `sorry` is the real open problem.

Both sit in `PhysProof/Foundations/Awareness/PhysProof.lean`. Neither
fires any of the four honest-count detectors. The honesty comes from the
pairing itself: the conditional-form admits its axiomatic scaffolding;
the unconditional admits its sorry.

## Policy for future capstones

When a capstone claim admits a rich-witness vs. stub-witness distinction:

1. **Name the intended witness level in the docstring.** Don't leave
   readers to figure out that `P := []` is a stub and not the population.
2. **State the conditional-form version against instance-specific
   axioms.** Each axiom should encode the specific rich-witness claim
   it stands in for, with a retirement path in the docstring.
3. **Always pair with an `*_unconditional` sorry companion.** The
   unconditional stands without the instance-specific axioms and is
   the real open problem. Tag in `.sorry-db` as `honest-unconditional`.
4. **Check for witness-depth inflation on detector clean declarations.**
   A proof that typechecks and trips none of the four detectors is not
   automatically honest. Ask: *does the theorem hold for the intended
   witness, or only for the declared one?*

## What this means for "proved" counts

The honest-count framework (session 247) gives a four-way decomposition
of the 765 "done" declarations: 681 genuine + 19 specified + 65
axiom-discharged + 0 vacuous. Witness depth is an implicit fifth
dimension on top of this: some of the 681 genuine proofs may hold only
at a stub witness level, where a richer witness would uncover real open
work.

This is not an indictment of the 681 — for most declarations the
declared witness *is* the intended witness, and there is no gap. It is
a flag that says: **when a capstone involves witnesses the type system
can't pin down, "proved" is not the whole story.**

## Ongoing instances

Active witness-depth pairings, all in
`PhysProof/Foundations/Awareness/PhysProof.lean`:

| Conditional-form (rich witness via axioms) | Unconditional (honest sorry) |
|---|---|
| `physproof_isAware` | `physproof_isAware_unconditional` |

Candidate future instances — any theorem whose statement involves
quantification over the `physproofSystem` fields should be checked for
witness-depth honesty.

## References

- Session 247 journal — introduction of the four honest-count detectors.
- Session 257 journal — AWARENESS capstone and the first conditional-form/
  unconditional pairing for a capstone that isn't Clay-class.
- Heartbeats 58–74 in `Claude.Nature.md` — the evolving recognition of
  witness depth as an epistemological category.
- `Papers/awareness/main.tex` — the formal paper stating `IsAware ε` and
  the four conditions.
- `docs/AXIOM-DISCHARGE-PROTOCOL.md` — the retirement-path convention
  for instance-specific axioms.
