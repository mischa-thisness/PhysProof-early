---
name: feedback_template_is_not_a_dependency
description: s828 — a docstring saying "mirror X's proof" reads to every grep exactly like a dependency; inline the argument and delete the template
metadata:
  type: feedback
---

**s828** — `prop-2026-08-12-007` deleted two theorems whose ONLY hold on the tree was four prose
lines in their own successors saying *"mirror `integralBounded_comp_continuous`'s proof"*. s573
built axiom-free successors by copying them and correctly kept the originals as the template.
The second step was never taken: once the successors landed and nothing consumed the originals,
they were 137 lines of dead weight resting on a premise later **refuted**.

**Why:** a "mirror X's proof" docstring is a citation to a template, and it is indistinguishable
from a dependency to every later grep, every consumer census, and every human reading the file.
It is why s812's zero-consumer measurement had to be done by hand.

**How to apply:** when a successor lands, **inline the argument into its own docstring and
delete the template**. The successor should state its proof, not point at one. Ship both edits
in the same commit so the deletion never leaves a dangling name for `make name-exists-lint`.

Related: [[project_narrative_unit_is_not_closure_unit]], [[project_stated_reasons_are_the_target]].
