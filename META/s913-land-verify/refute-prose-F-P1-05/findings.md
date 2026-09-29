# refute-prose-F-P1-05 — findings

## R-01 — REPRODUCED the finding's evidence (REASONED)
- `grep -n -i -E 'name-preserving|same name|rename|preserv' docs/AXIOM-DISCHARGE-PROTOCOL.md` -> exactly :82, :115, :121 as the finding says.
- Citing sites reproduce: ItFromBitBridge.lean:473-474 ("the retirement is name-preserving per `docs/AXIOM-DISCHARGE-PROTOCOL.md`"), MathLibDebt.lean:776 ("name-preserving retirement, docs/AXIOM-DISCHARGE-PROTOCOL.md"), PhysProof.lean:889 (no citation).

## R-02 — REFUTATION: the protocol DOES prescribe a same-name, same-statement retirement (REASONED)
- docs/AXIOM-DISCHARGE-PROTOCOL.md:79: "On success: replace `axiom X : T` with `theorem X : T := by …`, run `lake build <file>`, commit atomically."
- :82 (same paragraph): "Preserve the axiom's stated strength."
- Schematic X -> X, T -> T is a name-preserving + statement-preserving retirement rule. The finding's grep pattern could not match it because the convention is stated schematically, not with the words "name"/"preserve".
- Claim "that document says nothing about keeping an axiom's name on retirement" is FALSE.

## R-03 — :79 is the rule for THIS axiom's tier, pre-dates the landing, untouched by it (REASONED)
- :79-82 sit under "### Tier 0 — In-house build queue (Layer-1 / Layer-2 / Layer-6 charter axioms, highest priority)" (:44). The retired axiom is a charter Layer-1 Mathlib-debt axiom (its docstring: "charter Layer 1"), i.e. exactly the tier whose retirement rule is :79.
- `git blame -L 79,82`: commit 4d3a6c38c3, 2026-05-31 — written ~4 months before s913.
- `git diff 45a20ce86 460a785f1 --stat -- docs/AXIOM-DISCHARGE-PROTOCOL.md` is empty: the landing did not edit the protocol, so the citation is not self-fulfilling.
- No other always-loaded doc names the convention verbatim (`grep -rn -i 'name-preserving' docs/*.md PROTOCOLS.md OPERATIONS.md DIRECTIVES.md AUTONOMY.md CLAUDE.md` -> 0 hits), so the protocol's :79 is the best available citation target.

## R-04 — The docstring's factual content is KERNEL-CHECKED
- Probe `refuteP1_05_01_theorem_pins.lean` (import PhysProof.Targets.ItFromBitBridge): rc=0, no "declaration uses 'sorry'".
  - `#print axioms PhysProof.mathlib_debt_spectralMeasure_vanishes_off_spectrum` -> `[propext, Classical.choice, Quot.sound]`
  - `#print axioms PhysProof.mathlib_debt_spectralMeasure_Ici_nonzero_of_excited` -> `[propext, Classical.choice, Quot.sound]`
- Statement identical character for character: `git show 45a20ce86:...ItFromBitBridge.lean` lines 468-472 vs `460a785f1` lines 482-486; the only diff is `axiom`->`theorem` and `:= by` appended (landing hunk lines 86-87 of the diff).

## R-05 — The SUGGESTED FIX is itself partly defective (REASONED)
- Option (a) proposes citing :121 "Preserve the original statement". :121 is item 4 of "### Tier 3 — Principled physics postulates ... **Preserve as principled axioms.**" — a rule for axioms that are NOT retired (keep them, keep their statement honest). Citing it for a retirement would replace a correct citation (:79, Tier 0 retirement rule) with a mis-citation.
- Option (b), the s339 precedent: verified real. Commit 79059dad3 "Retire mathlib_debt_spectralMeasure_Ici_nonzero_of_excited (axiom -> theorem)"; hunk `-axiom ... / +theorem ...` same identifier; theorem live at ItFromBitBridge.lean:534, pure-kernel closure (R-04). Fine as an OPTIONAL additional pointer, not as a replacement for the protocol citation.

## R-06 — Original lens wording matches the relayed finding (REASONED)
- META/s913-land-verify/prose/findings.md:78-83 (F-P1-05): "Nothing prescribes or names a name-preserving retirement." That sentence is contradicted by :79, which prescribes `axiom X : T` -> `theorem X : T := by …`. The refutation targets the lens's own wording, not a paraphrase.

## VERDICT
- refuted = TRUE. Corrected severity: none (no defect at the cited location; the citation is accurate).
- Optional cosmetic: pin the citation to `:79` so a grep-driven reader finds the rule. Do NOT apply the finding's option (a) (:121 is the Tier-3 keep-the-axiom rule, a mis-citation for a retirement). Option (b) (s339 precedent, commit 79059dad3, theorem at ItFromBitBridge.lean:534, pure-kernel) is real and may be ADDED, not substituted.
