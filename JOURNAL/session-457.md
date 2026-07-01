# Session 457 — 2026-05-22: the generic Lie algebra

## Goal

Autonomous-loop iteration 5. Regime **PROOF** but **0 attackable sorrys** — the
3 open sorrys are all permanent paper-§8 admissions. Honest situation: charter
construction. Session 456 closed the generic Jacobi capstone; this iteration
closes the `GaugeLieAlgebra` arc by making the *whole* Lie-algebra bundling
generic — any valid structure-constant table mints a Mathlib `LieAlgebra ℝ`.

## What we proved

Seven new declarations in `Curvature.lean` (`GaugeLieAlgebra` namespace), all
sorry-free, all axiom-clean (`#print axioms` → only `propext`,
`Classical.choice`, `Quot.sound`):

- **`bracketSC_neg_left`** — `[-X, Y] = -[X, Y]`, the `r = -1` instance of
  `bracketSC_smul_left`.
- **`bracketSC_leibniz`** — the **generic Leibniz identity**
  `[X,[Y,Z]] = [[X,Y],Z] + [Y,[X,Z]]`, the form Mathlib's `LieRing` typeclass
  consumes. Derived from `bracketSC_jacobi_of_satisfiesJacobi` (s456) together
  with `bracketSC_skew` and `bracketSC_neg_left`. This is the last generic
  Lie-algebra axiom.
- **`ValidSC`** — a structure bundling a table `f : StructureConstants n` with
  proofs `antisym : IsAntisym f` and `jacobi : SatisfiesJacobi f`.
- **`ValidSC.Carrier`** + `AddCommGroup` / `Module ℝ` / `Bracket` instances.
- **`ValidSC.instLieRing`** — any valid table's carrier is a `LieRing`, every
  axiom discharged by a generic `bracketSC_*` lemma.
- **`ValidSC.instLieAlgebra`** — and a `LieAlgebra ℝ` (ℝ-bilinearity via
  `bracketSC_smul_right`).
- **`su2ValidSC`** + a sanity `example : LieAlgebra ℝ su2ValidSC.Carrier :=
  inferInstance` — `su(2)` recovered through the generic machine.

This **closes the `GaugeLieAlgebra` arc** (sessions 455–457): predicate
(`SatisfiesJacobi`), generic Jacobi capstone, generic Leibniz, and generic
`LieRing` / `LieAlgebra` instances. The s455 journal called `SatisfiesJacobi`
"the interface between a structure-constant table and a Lie algebra"; it is now
load-bearing in the literal Lean sense — `inferInstance` finds the Lie algebra.

## What worked / what didn't

**Worked.** The `ValidSC` structure design. Bundling the table with its two
proofs means the `LieRing` / `LieAlgebra` structure on the carrier is carried by
genuine `instance`s — the proofs travel inside the bundle, leaving no free
hypotheses. This is the `Su2` pattern (instances-all-the-way), generalised.

**Didn't.** The first design — `def lieAlgebra` taking the two proofs as
arguments and returning `@LieAlgebra ℝ (SCCarrier f) _ (lieRing f ha hj)` — fought
the typeclass diamond across three builds: `failed to synthesize LieRing` →
`Fields missing: smul_zero, smul_add, …` → `failed to synthesize instance`. The
root cause was constant: a `LieAlgebra` cannot cleanly sit on a `LieRing` that is
a `def` rather than an `instance`. Patching the symptom (`letI`,
`toModule := inferInstance`) never reached it. The fix was structural — the
`ValidSC` bundle — after which both instances resolved on the first try.

## Proof patterns discovered

- **Bundle data + proofs into a `structure` to make dependent instances
  genuine.** When a typeclass instance would need free hypotheses (here
  `IsAntisym f`, `SatisfiesJacobi f`), it cannot be an `instance` and a
  `def`-valued workaround fights every downstream typeclass that expects a
  canonical instance. Bundling the hypotheses into a structure field moves them
  inside the term, and `instance (v : Bundle) : Class v.carrier` becomes a
  genuine, diamond-consistent instance. Generalises the `Su2` pattern.
- **`linear_combination` works over `Fin n → ℝ`.** The function type is a
  pointwise `CommRing`, so `linear_combination -hjac` closes a function-valued
  goal, treating each `bracketSC` term as a ring atom — no `funext` needed.

## Difficulty calibration

Session 456's carry-forward named `su(3)` as the next target (MEDIUM-HARD, the
`8⁴`-case concern). I chose instead to close the arc with the generic Leibniz +
generic packaging — a smaller, completable brick. This was the right call: the
packaging *reduces* su(3) to just two proofs (see What should happen next). The
Leibniz identity was EASY-MEDIUM (~15 LOC of algebra over the s456 capstone); the
packaging was MEDIUM but cost three extra builds on the typeclass diamond before
the structural fix landed.

## Literature

The Leibniz identity `[X,[Y,Z]] = [[X,Y],Z] + [Y,[X,Z]]` is the Jacobi identity
rewritten as a derivation property: `ad X` acts as a derivation of the bracket.
It is equivalent to the cyclic Jacobi form given skew-symmetry. Mathlib's
`LieRing` typeclass takes `leibniz_lie` (the derivation form) as its axiom rather
than the cyclic form — `bracketSC_leibniz` is proved in exactly that shape so it
discharges the field directly. Reference: standard — Humphreys, *Introduction to
Lie Algebras and Representation Theory*, §1.

## Formalization insights

An interface becomes load-bearing when the type checker can *use* it. Session 455
defined `SatisfiesJacobi` and called it the contract; session 456 proved the
contract sufficient for the Jacobi identity. But until this iteration, applying
the contract still meant invoking a theorem by hand. With `ValidSC` and its
instances, a valid table's carrier simply *is* a `LieAlgebra ℝ` — `inferInstance`
discharges it. The contract is no longer a theorem you cite; it is a typeclass
the elaborator satisfies. That is the difference between a predicate that
*describes* an interface and one that *is* one.

## In plain language
Picture a chart that lists, for every pair of directions you can push, exactly what combined push results — a mixing table. This session built an automatic certification machine: staple to that table two passed inspection stamps (swapping the two inputs flips the sign, and a bookkeeping rule for nested combinations holds), drop the stapled packet in, and the machine hands back a fully guaranteed algebraic gadget with no further hand-assembly. The weak-force table su(2) was run through as a live test, and the quark-force table su(3) is now reduced to just earning those same two stamps.
Analogy confidence: 76/100

## How this connects to the mass gap

The gauge group of Yang-Mills is compact and simple; its Lie algebra is presented
by structure constants. `ValidSC` is the verified machine that turns any such
table into a first-class Mathlib Lie algebra — reusable infrastructure for the
gauge-group layer (charter Layer 6). `su(2)` (weak force) already rides it; `su(3)`
(QCD) is now a short step away.

## What should happen next

- **su(3) via `ValidSC`.** Build `gellMann : StructureConstants 8` (the Gell-Mann
  structure constants), prove `IsAntisym gellMann` and `SatisfiesJacobi gellMann`,
  and `⟨gellMann, _, _⟩ : ValidSC 8` is the QCD gauge algebra — `LieRing` and
  `LieAlgebra` for free. **The value of this iteration:** su(3) is now reduced to
  exactly two proofs; the Lie-algebra structure is automatic.
- The Layer-1 unbounded-operator spectral theorem (build-queue #1).
- The `dω` exterior derivative on 𝔤-valued forms.

### Predictions for next session

- **su(3)**: the remaining work is the `gellMann` table (a moderately large
  `if`-then-else or lookup over `Fin 8`, encoding ~9 base values × antisymmetric
  extension) and the two predicate proofs. `IsAntisym` should fall to `decide`
  or case-bash if the table is defined antisymmetrically. `SatisfiesJacobi` over
  `Fin 8` is `8⁴ = 4096` quadruples — `fin_cases`-exhaustion is likely too slow;
  predict a `decide`-based or structural route is needed. MEDIUM-HARD, plausibly
  its own 2–3 iteration arc (table → antisymmetry → Jacobi).

## Open questions

su(3)'s `SatisfiesJacobi` proof: is there a route avoiding `8⁴`-case
enumeration? The Gell-Mann constants involve `√3/2`, so `decide` cannot run on
the table directly (irrational entries). But the *products* `f·f` summed in the
Jacobi constraint may all be rational — worth checking whether a `norm_num`
extension or a structural argument from total antisymmetry closes it.

## Sorry status changes

None. All seven new declarations sorry-free. Open sorrys remain **3** (the
`HonestGaps` paper-§8 permanent admissions).

## Session audit (23 dimensions)

- **Build:** clean — full `lake build`, 8534 jobs, 0 errors in 5660+
  declarations, all 6 linters pass.
- **Contagion:** clean — no sorry'd definitions.
- **Honest-count:** `bracketSC_leibniz` is **genuine** — it takes `IsAntisym f`
  and `SatisfiesJacobi f` as genuine premises and derives a distinct conclusion;
  not conditional-form, not axiom-discharged, not vacuous.
- **Axioms:** `#print axioms` clean for `bracketSC_leibniz`, `instLieRing`,
  `instLieAlgebra` — only `propext`, `Classical.choice`, `Quot.sound`.
- **Guards:** `bracketSC_neg_left`, `bracketSC_leibniz`, `ValidSC.instLieRing`,
  `ValidSC.instLieAlgebra` added to the manual `assert_no_sorry` block.

## Files modified

- `PhysProof/Geometry/FiberBundle/Curvature.lean` (+~95) — `bracketSC_neg_left`,
  `bracketSC_leibniz`, `ValidSC` structure + `Carrier` + 5 instances +
  `su2ValidSC` + sanity example, 4 guards.
- `JOURNAL/session-457.md`, `JOURNAL/session-457.svg` (new).
- `Claude.Nature.md` — Heartbeat 195.

## Activity log highlights

`strategy` (iteration-5 plan), `proved` (`bracketSC_leibniz`), `milestone`
(`ValidSC.instLieAlgebra` — arc closes), `insight` (Heartbeat 195). The reusable
lesson: when a typeclass instance would need free hypotheses, bundle them into a
structure — the workaround of a `def`-valued instance fights every downstream
typeclass and never reaches the root cause.
