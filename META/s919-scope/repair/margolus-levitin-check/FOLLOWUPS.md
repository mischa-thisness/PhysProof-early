# s919 margolus-levitin: adversarial check, follow-ups for the orchestrator

Patch checked: `META/s919-scope/repair/margolus-levitin/margolus-levitin.patch`. It applies at
HEAD `aef777dde` (`git apply --check` rc=0), and my patched copies are byte-identical to
`../margolus-levitin/patched/`.

## Verdict in one line

The substance is correct and kernel-checked. Before it lands, two docstring facts need one-line
text fixes (A and B below). Nothing else blocks.

## Text fixes needed before landing (docstrings / metadata only)

A. Wrong section citation. Margolus–Levitin 1998 (arXiv quant-ph/9710043v2) puts the saturating
   two-level example, `(|0⟩+|2E⟩)/√2` orthogonal at `t = h/4E` (Eqs. 10–11), in **§2.1
   "Orthogonality time"**. §3 is "Interpretation" and has no such example. Replace `§3` with
   `§2.1` at:
   - patched `PhysProof/Axioms/MathLibDebt.lean:1859` (new text):
     `Margolus–Levitin 1998 §3 has` -> `Margolus–Levitin 1998 §2.1 has`
   - patched `PhysProof/Axioms/MathLibDebt.lean:1895` (new text):
     `two-level gate of Margolus–Levitin 1998 §3 meets` -> `... 1998 §2.1 meets`
   - `PhysProof/Foundations/InformationThermodynamics/MargolusLevitin.lean:204` (pre-existing,
     inside a docstring the patch edits): `(Margolus-Levitin §3)` -> `(Margolus-Levitin §2.1)`
   - the ledger insertion text proposed in `../margolus-levitin/FOLLOWUPS.md` §2:
     `(ML 1998 §3)` -> `(ML 1998 §2.1)`

B. A false metadata claim. The patched `diffRationale` in `MargolusLevitin.lean` (line 11) now
   lists the two new guards and then says "All consume the named axiom". Their closures are
   kernel 3 only, as are those of `piHbarHalfJouleSeconds_pos` and the reciprocal check, which
   were already wrong at HEAD. Suggested text: "The structural inequality and the action-product
   threshold consume the named axiom; the positivity, magnitude, reciprocal and h/4 facts are
   kernel-3 only; no new axioms ..."

## Confirmed claims (for the record)

- The ML paper states the bound directly as `τ⊥ ≥ h/(4E)` (Eq. 4), which supports the exact-`h/4`
  choice. The proof in §2.1 uses `cos x ≥ 1 − (2/π)(x + sin x)`, which confirms the repair's
  FOLLOWUPS item 4. The "Cauchy-Schwarz / |S| ≥ cos(πEt/2ℏ)" retirement sketch (ledger
  `MathLibDebt.lean:670-675`, axiom docstring `(ii)`/`(iii)`, `MargolusLevitin.lean:78-81`) does
  not match the paper. This is pre-existing and out of scope.
- The Lean v4.30.0-rc1 axiom-cache bug was reproduced independently, without an overlay. I read
  the `exportedAxiomsExt` entries from oleans emitted via probe.sh (`-o`, `--root`); see
  `OleanAxiomCacheAudit.{lean,out}`.
  - HEAD: 0 mismatches. The control shows these entries are identical to lake's built olean.
  - Patched: 0 mismatches.
  - Guards-inside variant: 7 mismatches. `OrthogonalizingEvolution` is cached as `[]`, and the
    ML axiom's entry loses `ArisesFromOrthogonalizingEvolution`.

## Integration hazard (repeat, HIGH)

Any other s919 repair that adds or removes declarations in `MathLibDebt.lean` can flip the hash
order and truncate cached closures. After merging, compile the merged MathLibDebt with
`bash compile.sh <merged MathLibDebt.lean> out --root=<tree> -o <dir>/MathLibDebt.olean`, point
`OleanAxiomCacheAudit.lean` at it, and require 0 mismatches. This is in addition to the Datum
test build.

## Root pins

The four lines the repair proposed (`assert_no_sorry` plus `assert_pure_kernel` on the two
guards) are syntactically right, and both guards are kernel 3. MargolusLevitin has no inductives,
so its cached entries cannot be hit by the bug.
