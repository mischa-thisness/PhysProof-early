# pexp-803-01 — pre-registration

**Written before any grade was returned.** Committed ahead of the results so the
decision rule cannot be fitted to them. That is the entire methodological point
of the experiment, so running it loosely would refute itself.

## Hypothesis (heartbeat 531)

In-file sentences of the form *"now states exactly / now matches / verified
against / re-verified / confirmed against"* are **more often false** than
ordinary citation-bearing prose, because writing one is the moment you stop
looking.

**Origin.** Three of the four false axioms found in the s800–s803 arc carried a
sentence asserting the transcription had already been checked. The sharpest was
session 648's, on the CPW halting axiom: *"The axiom now states exactly the
paper's Theorem 1 reduction."* It was right about the definition it had just
repaired and wrong about the direction, and it carried the error 155 sessions.

## Design

- **Treatment**: docstring blocks containing a self-certifying phrase.
- **Control**: docstring blocks bearing a citation marker and **no**
  self-certifying phrase.
- **Sampling**: `scripts/sample-selfcertifying.py`, deterministic even spacing
  over the (file, line)-sorted pool. No randomness, no re-rolling, rule fixed in
  the script before any hit was read.
- **Grading**: two subagents, **blinded** — neither prompt mentions this
  hypothesis, the existence of two arms, or which arm it holds. Both received
  byte-identical instructions and rubric; only the site list differs. A grader
  who knows which arm is "supposed" to fail is the obvious threat to a rate
  comparison, and it is cheap to remove.
- **Rubric**: `ACCURATE` / `DEFECTIVE` / `UNCHECKABLE`, graded per *site*.

## Measured pool sizes

| arm | pool | sampled |
|---|---:|---:|
| treatment | 11 | 10 |
| control | 964 | 10 |

**The treatment arm is very nearly a census** (10 of 11), so its rate is close
to the true rate for the class. The control arm is a genuine 10-of-964 sample
with wide error bars. Any conclusion is therefore much better supported about
the treatment class than about the baseline.

## Decision rule — fixed in advance

Let `t` and `c` be DEFECTIVE counts out of 10 in each arm.

- **CONFIRMED** if `t − c ≥ 4`.
- **REFUTED** if `t ≤ c`.
- **INCONCLUSIVE** if `0 < t − c < 4`.

Four is not arbitrary and it is not generous to the hypothesis: at n = 10 a
single site moves a rate by 10 points, so a 1–3 site gap is inside the noise of
two independent graders applying a judgement rubric. If the effect is real it
should be large, because the claim is not "slightly worse" — it is that an audit
stamp actively stops the next reader from checking.

`UNCHECKABLE` sites are excluded from both numerator and denominator, and the
adjusted denominators are reported.

## Known limitations, stated before the result

1. **n = 10 per arm.** Only a large effect is detectable. An INCONCLUSIVE
   outcome is the most likely one and would not be a failure of the experiment.
2. **The seed case is not in the sample.** The s648 CPW block still matches the
   pattern — but only because this session's correction *quotes* the retired
   sentence while refuting it. It fell outside the sampled 10 by the spacing
   rule. It should not be counted either way, and I did not engineer its
   exclusion; it is luck, and reporting it as design would be the same defect
   this experiment is about.
3. **Grader disagreement is unmeasured.** One grader per arm, so per-arm
   strictness is confounded with the arm. A second pass with the lists swapped
   would separate them; not run.
4. **The treatment arm is dominated by one genre.** Five of ten sites are PDG
   edition-provenance notes in `Validation/`, which are unusually checkable and
   were written by a single campaign. If the treatment arm fails, "self-certifying
   sentences are unreliable" and "that one campaign was unreliable" are not
   separated by this design.
