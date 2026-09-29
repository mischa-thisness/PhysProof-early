# refute-prose-P-E8 — findings

## R-E8-1 — P-E8 reproduced; NOT refuted (one overstatement in its CLAIM)

**Verdict:** refuted=false. The finding is correct in substance and location; one clause of
its CLAIM is overstated (see R-E8-2).

**Reproduction (text, verified against HEAD 45a20ce86 / landing 000be0c94):**
- `StonesTheorem.lean:2974-2981` reads verbatim as quoted (grep `essentially Stone` hits 2974;
  `semigroup uniqueness ... Mathlib v4.30 also lacks` at 2979-2981).
- Mirror at `StonesTheorem.lean:2928-2933`: "which is itself essentially Stone's theorem
  (forward direction = Hahn-Hellinger spectral theorem + Stone-Bochner construction)" (2930-2932).
- `git log -L2974,2981`: both blocks date from commit 0af596655 (2026-04-26, session 336). The
  s913 commit 000be0c94 did not touch StonesTheorem.lean at all (`git diff --stat` empty), so
  this is pre-existing stale prose that PLAN.md §3 (line 126) scheduled for correction and the
  landing did not perform.
- `META/s912-unbounded-scope/PLAN.md:126` (inside `## 3. Salvage units`): "It is elementary
  (d/dt‖U(t)x−V(t)x‖² = 0 on D(A)). Correct the prose; this claim is reasoned, not probed." —
  exact match. PLAN.md:141-142 names it "Unit 5+"; `skeptic.md:40-41` calls the s336 verdict
  "false as mathematics".
- `META/audit-2026-09-03/raw/findings/U14__audit.jsonl`, id `U14__audit-003` (severity major,
  confidence 90): "... which the s336 postmortem dismissed as 'essentially Stone's theorem in
  disguise' -- it is not; it is a ~150-250 LOC derivative argument using
  generator_domain_invariant / generator_commutes_value already in the file." — exact match.
- `stones_unitary_uniqueness_axiom` does not exist anywhere in `PhysProof/` (grep: only the two
  prose mentions at 2966/2974); it was never declared.

**Bricks kernel-checked** (probe `lensR_01_bricks_exist.lean`, rc=0, no sorry, all three
`#print axioms` = [propext, Classical.choice, Quot.sound]):
- `StronglyContUnitaryGroup.generator_domain_invariant : x ∈ D(A) → U(s)x ∈ D(A)`
- `StronglyContUnitaryGroup.generator_commutes_value : A(U(s)x) = U(s)(Ax)` on D(A)
- `stones_theorem_reverse : G.generator.IsSelfAdjoint` (hence symmetric; `generator_isSymmetric`
  at line 1228). D(A) density is part of `def generator` (`domain_dense` at line 308).

**Mathematical claim** (reasoned, not kernel-checked): with these bricks, for x ∈ D(A),
w(t) := U₁(t)x − U₂(t)x lies in D(A) (domain invariance for both groups, same A), w'(t) = iAw(t)
(generator definition + group law + `generator_commutes_value`), so d/dt‖w‖² = 2Re⟨w, iAw⟩ = 0
by symmetry of A; w(0)=0 gives U₁(t)x = U₂(t)x on the dense D(A), hence U₁(t) = U₂(t) as
bounded operators. This is the standard Reed–Simon VIII.7 / Engel–Nagel II.1.4 uniqueness
argument. It uses no spectral measure, no Borel calculus and no Hille–Yosida. The s336 sentence
"requires either (i) the full spectral / Borel functional calculus ... or (ii) Stone-Hille-Yosida
semigroup uniqueness" is therefore false as a statement of what the proof requires; the
suggested NEW text's description of the argument is correct. The only unproved piece in-tree is
the ~150-250 LOC differentiation-of-the-composite argument itself (Unit 5+), not a Mathlib gap.

**Severity:** medium is right — docstring/postmortem prose, no statement affected, but the
prose mis-states the retirement cost of `stones_theorem_bijection_nontrivial_axiom` and
anchors it to a Mathlib-gated plan that PROTOCOLS.md forbids (already the subject of
U14__audit-003 (b)).

## R-E8-2 — Overstatement in the finding's CLAIM: the leaf header does not call it "elementary"

`BorelGradeUnbounded.lean:116-117` says only: "`stones_theorem_bijection_nontrivial_axiom`
additionally needs a Borel-grade Stone forward port and group-from-generator uniqueness." It
names uniqueness as a missing brick; it does not characterise it as an elementary derivative
argument. Only PLAN.md §3/§4, skeptic.md and U14__audit-003 do. The CLAIM's "the leaf header ...
all treat it as an elementary derivative argument" should be softened to "the leaf header lists
it as a remaining brick, not a Mathlib gap". This does not change the verdict or the fix.

## R-E8-3 — Suggested fix is complete at the two StonesTheorem sites; one sibling worth noting

The proposed NEW text is accurate (audit id, PLAN §3, lemma names, "Unit 5+", "reasoned, not
yet kernel-checked"). Both StonesTheorem sites (2928-2933 and 2974-2981) are correctly
located. `PhysProof/Axioms/MathLibDebt.lean:266-279` carries a related stale retirement plan
(names E_T ↦ U(t) as the missing piece rather than uniqueness) — already covered by
U14__audit-003 (c), not by P-E8; mentioning it here only so the fixer does not miss it.
