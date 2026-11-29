<!-- Converted from 'PhysProof — Honest-Count Framework.docx' (2026-09-19) on F:\PhysProof — Claude Project Context -->

# The Honest-Count Framework — vocabulary and discipline

Established session 247, extended session 888. This is the project's distinguishing commitment and the vocabulary every chat in this project must use correctly. Source: PROTOCOLS.md § Honest-Count Framework.

## Why it exists

Not every typechecking declaration is a "proof." A sorry-counter counts tokens; it cannot see a theorem that takes its own conclusion as a hypothesis, or one whose body is the axiom it claims to discharge. The framework names those shapes so headline numbers cannot inflate by repackaging hypotheses.

## The six kinds of "done"

| Kind | Meaning | Detector |
| --- | --- | --- |
| genuine | The proof does real mathematical work | default; this is the dashboard's "honest proved" |
| specified | Conditional-form — takes the conclusion as input, projects via tuple | detect-conditional-form.py |
| axiom-discharged | Proof body is some_axiom args | detect-axiom-discharge.py |
| vacuous | exfalso from a false hypothesis, conclusion is True, or structured triviality | detect-vacuous.py + detect-exfalso-vacuous.py |
| warrant-empty (s888) | Transitive axiom closure carries a currently-declared KERNEL-REFUTED axiom — proof form may be genuine, the warrant is void | .refuted-axioms.json × .axiom-closure-census.json |
| inhabitation-only (s888) | Constant witness AND the statement admits no failing input — closes by inhabiting the type, not by establishing the content | curated .inhabitation-only.json |

Headline "done" = genuine + specified + axiom-discharged. Vacuous, warrant-empty, inhabitation-only and stale are held out.

The counts have twice been revised downward on purpose — s837 corrected 684 → 682, s888 dropped 677 → 657. Downward is the honest direction here. Treat a falling count as the framework working, never as a regression to explain away.

## The five core principles behind it

From CLAUDE.md § Core Principles #5, the project's most important rule:

- Preserve the strength of every type signature. Weakening a conclusion to True or ∃ x, True forfeits the proof's content.
- Reserve sorry for what genuinely isn't yet proved. A trivial on a vacuous statement falsely closes work that remains open.
- Earn sorry-free status by proving the original claim, never by softening what you set out to prove.
- Prove the conclusion from genuine premises. A theorem taking (hgap : hasMassGap Δ) and concluding ∃ Δ, hasMassGap Δ is a specification, not a proof.
- Keep the body of a theorem distinct from the axiom it discharges. When the body is some_axiom args and the axiom IS the conclusion, the proof is circular.
When in doubt: sorry is always the right answer.

A typed sorry is a feature — a correct type signature is scientifically valuable. Add a brief -- NOTE: comment; .sorry-db tracks it automatically.

## Permanent-by-design sorrys

A documented set of sorrys is permanent and must not be discharged. They live in HonestGaps.lean (paper §8: is_implies_ought_gap, predicate_extension_gap, vagueness_ontological_gap), ChiangTest, CompressionIntelligence, TaoICM, LanguageOfThought, Sun, and the two paper-§6 falsifier axioms in SheafOfSorries.lean.

Tagged HONEST_OPEN_GAP, honest-open-gap, permanent-by-design. The sorry IS the content of the admission — closing one without a corresponding paper revision would falsify the framework. Closing one is a Level 3 action requiring Mischa's approval alongside a paper revision. They are not a backlog and must never be counted as one.

## The _unconditional companion convention

Every headline-class theorem (capstone, milestone, Clay-class) must carry an honest *_unconditional companion alongside its conditional-form variant. The companion states the claim without taking the conclusion as input, and has a sorry body. Template: yang_mills_existence_and_mass_gap_unconditional.

docs/WITNESS-DEPTH.md covers the fifth dimension the four detectors miss — a theorem can be proved at a declared (stub) witness level and unproved at the intended (rich) one.

## Silent findings stay at zero

The s247 audit exposed "silent axiom-discharged" theorems — detected by the scanner but untracked in .sorry-db. The silent count has been 0 since s273. Keep it there: any new axiom-discharge lives either in .sorry-db or in PhysProof/Axioms/MathLibDebt.lean with a retirement plan naming the in-house file the discharge will live in and rough LOC.

"Retires when Mathlib gains X" is not an acceptable retirement plan.

## Statement verification — before spending time on a sorry

The #1 time sink; sessions 148–153 found a 12% false/circular statement rate.

- Vacuity — can the hypotheses be instantiated at all?
- Circularity — do the strategy's premises require the conclusion?
- Conditional-form — is the body ⟨a, b, c⟩ projecting binder names into an existential?
- Type constraints — hidden constraints (ℕ vs ℚ, bounded vs unbounded operators)?
- Counterexample search — try norm_num, decide, small examples first.
If a sorry has survived 2+ sessions, verify the statement before attempting again: python3 scripts/attempt-log.py <name> --show.

## Tooling

| Command | Catches |
| --- | --- |
| make conditional-form | theorems taking their conclusion as input |
| make axiom-discharge | theorems whose body is some_axiom args |
| make exfalso | discharge via exfalso/absurd from an unsatisfiable hypothesis |
| make unused-hyp | cosmetic binders never referenced |
| make name-exists-lint | names and paths the prose claims exist but which are absent |
| make honest / make honesty / make proof-kind | markdown breakdown / all detectors / classifier |
| make integrity | the full standalone check suite |

## Vocabulary ban

"Mathlib-blocked", "waiting for Mathlib", "needs infrastructure" without a concrete referent are banned outside historical context. Per the s397 Yang-Mills Construction Charter, PhysProof builds every layer of constructive 4-D QFT mathematics in-house; Mathlib is a peer repository, not an upstream to wait on. Replace the phrase with: "scheduled in Layer N at file X.lean, ~Y LOC, current priority Z." (docs/YANG-MILLS-CONSTRUCTION.md §3.)

The meta-review loop greps journals and commits for violations.

## How to talk about results

- Say "typechecks" when a statement compiles; say "proved" only for genuine.
- Name the conditional-form / axiom-discharged status when it applies.
- Never describe a permanent-by-design sorry as outstanding work.
- Never round a count in Mischa's favor, and never quote one from memory — read the live file.
- A wide-but-shallow integration that compiles prose into kernel-checkable statements has stated a correspondence, not proved it. Session 306's RevElephantTaxonomy.lean is explicitly a "tautology of construction" — the content is in the docstrings, not the bijection.
