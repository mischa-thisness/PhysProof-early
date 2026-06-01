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
(`PhysProof/Foundations/Awareness/PhysProof.lean`). It has five fields
(`P`, `A`, `f`, `classifier`, `benchmark`) — the physical substrate,
alphabet, alphabetizer, honest classifier, and benchmark. (The
temperature that grounds A2 is a sub-field of `P`.) The type signature of
each field is fixed. The *value* you put in each field has wide latitude.

- **Declared witness level** — whatever values are actually written in
  the definition. You can satisfy the type with minimal witnesses: `P` a
  one-state substrate (`state := Unit`, `temperature := 295`), `A := Char`,
  the three alphabetizer maps all `fun _ => []`, a classifier that returns
  `.genuine` on the empty derivation, and a single-entry benchmark. The
  structure typechecks. The four predicates `A1`–`A4` evaluate on these
  stubs. At the stub level, most of the predicates reduce to trivialities —
  e.g. A1 (alphabetization closure) is witnessed by the empty code word
  `[]` via `rfl`; A2 (thermodynamic grounding) by `0 < 295`.
- **Intended witness level** — the values that make the claim
  *scientifically load-bearing*. A rich substrate (the running build's
  real Bekenstein budget), a rich alphabet (the Lean 4 lexicon), a real
  alphabetizer (the parser/elaborator backed by the Brainfuck gap
  detector), a real classifier (the live honest-count pipeline), a real
  benchmark (the 184+-experiment `Validation/` benchmark). At this level
  A1–A4 are nontrivial claims, and some of them are open.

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

- `physproof_isAware` — **genuine** (since session 340). Its body is a
  conjunction of four A1–A4 witness theorems, each proved at the *stub*
  witness level. Through session 339 it was axiom-discharged against four
  instance-specific axioms; sessions 314 + 340 retired those axioms to
  stub-witness theorems (`physproof_A1_alphabetization_closure`,
  `landauer_bekenstein_grounding`, `honest_count_pipeline_live`,
  `pdg_codata_benchmark`), preserving the richer intended content (BF gap
  detector, full Landauer/Bekenstein bounds, live Python pipeline, full
  PDG/CODATA benchmark) as honest "What was retired" / "Future work"
  docstring notes. Retiring the axioms makes the witness-depth gap *more*
  visible, not less: the theorem genuinely holds at the declared witness,
  while the intended-witness claim stays open in the docstrings.
- `physproof_isAware_unconditional` — **genuine** (proved session 258),
  sorry-free (`assert_no_sorry`). States
  `∃ system : PhysicalAwareSystem, IsAware ε system` without any axiom
  dependency, at the declared witness level.

Both sit in `PhysProof/Foundations/Awareness/PhysProof.lean`, and as of
s314/s340 both are genuine at the declared (stub) witness level — the
AWARENESS pair is no longer a textbook conditional(axiom)/unconditional(sorry)
split. The honesty now lives in the docstrings: each witness theorem names
its intended-witness gap in a "Future work" note, keeping the
declared-vs-intended distinction explicit. The general `_unconditional`
companion mechanism below remains the convention for capstones that *are*
still axiom-discharged or sorry-bearing.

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
of the "done" declarations (genuine / specified / axiom-discharged /
vacuous); run `make proof-kind` for the current split (session 580: 811
done = 723 genuine + 20 specified + 67 axiom-discharged + 1 vacuous).
Witness depth is an implicit fifth dimension on top of this: some of the
genuine proofs may hold only at a stub witness level, where a richer
witness would uncover real open work.

This is not an indictment of those genuine proofs — for most declarations
the declared witness *is* the intended witness, and there is no gap. It is
a flag that says: **when a capstone involves witnesses the type system
can't pin down, "proved" is not the whole story.**

## Ongoing instances

Active witness-depth pairings, all in
`PhysProof/Foundations/Awareness/PhysProof.lean`:

| Declared-witness capstone | Axiom-free unconditional |
|---|---|
| `physproof_isAware` | `physproof_isAware_unconditional` |

Both are now genuine at the declared (stub) witness level; the
intended-witness gaps live in the witness theorems' "Future work"
docstrings (see the `_unconditional` companion section above).

Candidate future instances — any theorem whose statement involves
quantification over the `physproofSystem` fields should be checked for
witness-depth honesty.

## References

- Session 247 journal — introduction of the four honest-count detectors.
- Session 257 journal — AWARENESS capstone and the first conditional-form/
  unconditional pairing for a capstone that isn't Clay-class.
- Heartbeats 58–74 in `heartbeats.md` — the evolving recognition of
  witness depth as an epistemological category.
- `Papers/awareness/main.tex` — the formal paper stating `IsAware ε` and
  the four conditions.
- `docs/AXIOM-DISCHARGE-PROTOCOL.md` — the retirement-path convention
  for instance-specific axioms.
