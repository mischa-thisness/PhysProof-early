/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/- @dashboard
id: axiom_cooccurrence
label: axiom co-occurrence guard
phase: 0
difficulty: easy
blocks:
blockedBy:
desc: A build-gated whole-environment sweep that fails compilation if any declaration's transitive axiom closure contains two named axioms at once. Written for the s787 finding that horizontalLift_ode_existence and horizontalLift_ode_uniqueness are jointly inconsistent while no single declaration currently uses both.
relevance: When two axioms are known to be jointly inconsistent but neither can yet be retired, the only thing standing between the project and a proof of False is that no declaration happens to reach both. Session 787 established that property by hand and called it "a property of today's code that any new theorem using both would destroy." This command turns that observation into a build invariant, so the destroying commit fails to compile instead of shipping.
ref: PhysProof/Util/AssertPureKernel.lean, Lean.collectAxioms, PhysProof/Geometry/FiberBundle/BundleHorizontalLift.lean
links:
  - de Moura & Ullrich, The Lean 4 Theorem Prover and Programming Language, CADE 28 (2021) | https://doi.org/10.1007/978-3-030-79876-5_37 | paper
integrity: 100
findings: 0
contagion: 0
---
# axiom co-occurrence guard

A build-gated assertion that no declaration anywhere in the environment
depends on both members of a named axiom pair.
-/

/- NARRATIVE
The existing mechanical-honesty family — `assert_no_sorry`, `assert_not_axiom`,
`assert_pure_kernel` — all answer questions of the form "what does THIS
declaration rest on?". Session 787 produced a question none of them can answer.
Two axioms in `Connection.lean`, `horizontalLift_ode_existence` and
`horizontalLift_ode_uniqueness`, were found to be *jointly* inconsistent: each is
individually harmless, and together they prove `False`. The containment patch
attempted in that session (adding `[Nontrivial G]` to the existence axiom) was
broken by an adversarial re-attack within the same session, and the general
obstruction was then landed as two pure-kernel theorems — horizontality is
bundle-blind, so no hypothesis constraining a single bundle can help, because the
attacker is free to use two bundles sharing a total space.

What keeps the project sound today is therefore not a fix but an accident of
coverage: `horizontalLift_exists`, `parallelTransport` and `holonomy` carry the
existence axiom only, `horizontalLift_unique` carries uniqueness only, and no
live declaration reaches both. Session 787's own commit message names the
fragility exactly — "a property of today's code that any new theorem using both
would destroy."

This module makes that property mechanical. `assert_axioms_never_cooccur A B`
walks every constant in the environment, takes each one's transitive axiom
closure via `Lean.collectAxioms`, and throws if any single closure contains both
`A` and `B`. Placed in the root module — which imports the whole library — it is
a whole-project invariant rather than a per-declaration pin: the commit that
first writes a theorem reaching both axioms fails to compile, with the offending
declaration named. The companion `#axiom_cooccurrence` reports the same sweep
without failing, for investigation.

Two properties matter for trusting the guard itself. It is *fail-closed against
rot*: both axiom names are resolved as global constants, so renaming or retiring
either one breaks the build here rather than silently turning the assertion
vacuous. And it is *auditable*: the diagnostic form reports how many declarations
were scanned, so "no co-occurrence" can be distinguished from "nothing was
looked at" — the failure mode that makes a silent instrument worse than none.
-/

/- PLAIN
Two chemicals sit on a shelf. Either one alone is safe; combined in a single
container they explode. Nobody can remove either bottle yet, so the safety rule
is that no recipe may ever call for both. Today no recipe does — but that is
luck, not a rule, and the next cook does not know. This command is the automatic
check at the kitchen door: it reads **every** recipe in the building, traces each
one all the way down to its raw ingredients, and refuses to open the kitchen at
all if any single recipe reaches both bottles. It does not make the chemicals
safe; it guarantees you find out the moment someone writes the dangerous recipe,
instead of after it ships.
confidence: 88
breaks: The metaphor's "explosion" is a derivation of `False`, which is silent
rather than dramatic — an unsound library keeps compiling and keeps looking
correct, which is precisely why the mechanical check is needed. The metaphor also
suggests the two bottles are symmetric and equally suspect; in the real case the
existence axiom is the over-strong one (it collapses to a claim about every path
over every bundle) and uniqueness is closer to the intended mathematics.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="20" cy="12" r="3.4" stroke="var(--text2)"/>
  <circle cx="40" cy="12" r="3.4" stroke="var(--text2)"/>
  <circle cx="60" cy="12" r="3.4" stroke="var(--text2)"/>
  <line x1="19" y1="15.2" x2="15" y2="40" stroke="var(--green)"/>
  <line x1="40" y1="15.4" x2="40" y2="40" stroke="var(--green)"/>
  <line x1="59.2" y1="15.2" x2="52" y2="38" stroke="var(--red)" stroke-width="2.4"/>
  <line x1="61" y1="15.2" x2="68" y2="38" stroke="var(--red)" stroke-width="2.4"/>
  <circle cx="14" cy="46" r="5" stroke="var(--green)"/>
  <text x="14" y="49.5" font-size="7" text-anchor="middle" fill="var(--green)" stroke="none">A</text>
  <circle cx="50" cy="46" r="5" stroke="var(--red)"/>
  <text x="50" y="49.5" font-size="7" text-anchor="middle" fill="var(--red)" stroke="none">A</text>
  <circle cx="70" cy="46" r="5" stroke="var(--red)"/>
  <text x="70" y="49.5" font-size="7" text-anchor="middle" fill="var(--red)" stroke="none">B</text>
  <circle cx="40" cy="46" r="5" stroke="var(--green)"/>
  <text x="40" y="49.5" font-size="7" text-anchor="middle" fill="var(--green)" stroke="none">B</text>
  <polyline points="10,62 14,66 20,57" stroke="var(--green)"/>
  <polyline points="36,62 40,66 46,57" stroke="var(--green)"/>
  <circle cx="60" cy="64" r="6.5" stroke="var(--red)" stroke-width="2.4"/>
  <line x1="55.4" y1="59.4" x2="64.6" y2="68.6" stroke="var(--red)" stroke-width="2.4"/>
</svg>
-/

/- REFERENCES
PAPER: de Moura & Ullrich, "The Lean 4 Theorem Prover and Programming Language", CADE 28 (2021)
  url: https://doi.org/10.1007/978-3-030-79876-5_37
  doi: 10.1007/978-3-030-79876-5_37
  "CommandElabM + environment access used to sweep every constant"

REFERENCE: PhysProof/Geometry/FiberBundle/BundleHorizontalLift.lean § S5e (session 787)
  "The joint-inconsistency finding this guard exists to contain, and the record
   that the [Nontrivial G] containment attempt FAILED under adversarial re-attack"

REFERENCE: PhysProof/Util/AssertPureKernel.lean
  "Per-declaration sibling; this module is its whole-environment, pairwise form"
-/

import Lean.Elab.Command
import Lean.Util.CollectAxioms
import PhysProof.Util.AssertNativeCount

open Lean Elab Command

namespace PhysProof.Util

/-- Every constant name in the environment, imported and local alike. -/
private def allConstantNames (env : Environment) : Array Name :=
  env.constants.fold (fun acc n _ => acc.push n) #[]

/-- Sweep the whole environment for declarations whose transitive axiom closure
contains both `na` and `nb`.

Returns `(scanned, offenders)`. `scanned` is reported alongside the verdict on
purpose: an empty offender list is only meaningful next to the size of the set it
was drawn from, and a guard that silently scans nothing is worse than no guard. -/
private def sweepCooccurrence (na nb : Name) : CommandElabM (Nat × Array Name) := do
  let env ← getEnv
  let names := allConstantNames env
  let mut offenders : Array Name := #[]
  for n in names do
    let axs ← collectAxioms n
    if axs.contains na && axs.contains nb then
      offenders := offenders.push n
  return (names.size, offenders)

/-- Is `n` an axiom declared inside this project rather than in Mathlib or Lean core?

Criterion, stated plainly because it is a heuristic and not a lookup: the fully-qualified
name has `PhysProof` as one of its components. This catches public axioms
(`PhysProof.horizontalLift_ode_existence`) and `private` ones, whose mangled form
`_private.PhysProof.….0.PhysProof.foo` still carries the component. It cannot produce a
false positive against Mathlib or core, since no name there contains `PhysProof`. -/
private def isProjectAxiom (n : Name) : Bool :=
  n.components.any (· == `PhysProof)

/-- Is `n` a **generated** compiler-trust axiom rather than a declared one?

Native evaluation mints a fresh axiom per use, named `Foo._native.<tactic>.ax_1_1`, where
the tactic is `native_decide`, `decide` (for `decide +native`) or `bv_decide`. The test is
the shared shape test `PhysProof.NativeCount.isGeneratedNativeAxiom` (name and type), so it
covers all three. Until 2026-11-09 it keyed on the `native_decide` component, which missed
the other two and also exempted any hand-written axiom whose name merely carried it.
These live in the `PhysProof` namespace and so pass `isProjectAxiom`, but they are a
different trust story from a hand-written `axiom`: one is recorded mathematical debt, the
other is "the Lean compiler and the CPU computed this correctly."

Separating them is not cosmetic. The census's own first run conflated the two and reported
`gapDetectorBitmap_correct` as carrying 23 project axioms; all 23 are generated
`native_decide` axioms and none is declared debt. Cf. the s787 finding that these generated
axioms fall between both of the project's existing censuses. -/
private def isGeneratedNativeAxiom (env : Environment) (n : Name) : Bool :=
  PhysProof.NativeCount.isGeneratedNativeAxiom env n

/-- A hand-written `axiom` declared in this project: the recorded-debt sense of "project
axiom", excluding compiler-generated ones. -/
private def isDeclaredProjectAxiom (env : Environment) (n : Name) : Bool :=
  isProjectAxiom n && !isGeneratedNativeAxiom env n

/-- Every unordered pair of project axioms that meet inside **some** declaration's axiom
closure, together with the census totals.

This is the surface on which a joint-inconsistency defect could actually bite. Two axioms
that never co-occur cannot damage anything even if they contradict each other, because no
proof rests on both; the pairs listed here are exactly the ones for which "are these two
mutually satisfiable?" is a question with live stakes. It is a *map of where to look*, not a
consistency claim about anything on it. -/
private def censusPairs :
    CommandElabM (Nat × Nat × Nat × Nat × Array (Name × Nat)) := do
  let env ← getEnv
  let names := allConstantNames env
  let mut seenDeclared : NameSet := {}
  let mut seenNative : NameSet := {}
  let mut pairs : Std.HashSet (Name × Name) := {}
  let mut heaviest : Array (Name × Nat) := #[]
  for n in names do
    let axs ← collectAxioms n
    for a in axs do
      if isGeneratedNativeAxiom env a then seenNative := seenNative.insert a
    let proj := (axs.filter (isDeclaredProjectAxiom env)).qsort Name.lt
    for a in proj do
      seenDeclared := seenDeclared.insert a
    if proj.size ≥ 2 then
      for i in [:proj.size] do
        for j in [i+1:proj.size] do
          pairs := pairs.insert (proj[i]!, proj[j]!)
      -- s802: report only declarations a person wrote. The heaviest list is a
      -- *ranking*, and before this filter it carried
      -- `freeScalarField_isWightman.match_1_1` — a compiler-minted match
      -- auxiliary — alongside the seven genuine free-scalar-field declarations
      -- at 17 axioms each. An auxiliary inherits its parent's whole closure, so
      -- it always ties the parent and pads the top of the list with duplicates
      -- of what is already there.
      --
      -- Deliberately NOT applied to `pairs` above: an auxiliary contributes no
      -- pair its parent does not already contribute, so the co-occurrence count
      -- is provably unaffected and the published 244 (s789) / 248 (s802) lineage
      -- stays comparable. Fix the number that is wrong; leave the one that is
      -- right. Found by the s802 audit of the sibling carrier sweep, whose own
      -- first run had the same defect.
      -- s804: and this ranking had the SAME defect one layer down.
      -- `isInternalDetail` answers `true` for every `_private.…` name — the
      -- form Lean mangles EVERY `private` declaration into — so this list was
      -- excluding all 1078 private declarations in `PhysProof/` along with the
      -- match auxiliaries it was aimed at. Same one-line repair as
      -- `AxiomCarriers.isGeneratedName`: map back through `privateToUserName`,
      -- which is the identity on genuinely internal names.
      --
      -- Scope, stated because the halves differ: the headline PAIR count is
      -- untouched (this filter was never applied to `pairs`), and
      -- `assert_axiom_cooccurrence_confined` is unfiltered and fail-closed. Only
      -- the ranking was ever blind.
      if proj.size ≥ 6 && !(privateToUserName n).isInternalDetail then
        heaviest := heaviest.push (n, proj.size)
  let top := (heaviest.qsort (fun a b => a.2 > b.2)).extract 0 10
  return (names.size, seenDeclared.toList.length, seenNative.toList.length, pairs.size, top)

/-- Render at most `cap` offender names for an error message. -/
private def renderOffenders (offenders : Array Name) (cap : Nat := 12) : String :=
  let shown := offenders.toList.take cap
  let body := String.intercalate "\n  - " (shown.map toString)
  if offenders.size > cap then
    s!"\n  - {body}\n  … and {offenders.size - cap} more"
  else
    s!"\n  - {body}"

end PhysProof.Util

open PhysProof.Util in
/-- `assert_axioms_never_cooccur A B` throws an elaboration error if **any**
declaration in the current environment has both `A` and `B` in its transitive
axiom closure.

This is the pairwise, whole-environment member of the mechanical-honesty family.
Where `assert_pure_kernel foo` asks what one declaration rests on, this asks a
question about the entire library at once: *is there anywhere that these two
assumptions meet?*

It exists for the case where two axioms are known to be **jointly inconsistent**
and neither can yet be honestly retired. Individually each is a normal piece of
recorded debt; together they derive `False`, so the library's soundness rests on
no declaration reaching both. Placed in the root module, this command converts
that coverage accident into a build invariant — the commit that first writes such
a declaration fails to compile, naming it.

**What it does not claim.** Passing says nothing about whether the two axioms are
consistent; it says the known contradiction has no carrier in this environment.
That is containment, not a consistency proof.

**Rot guard.** Both names are resolved as global constants, so a rename or
retirement of either axiom breaks the build here rather than turning the
assertion silently vacuous. -/
elab "assert_axioms_never_cooccur " a:ident b:ident : command => do
  let na ← liftCoreM <| realizeGlobalConstNoOverloadWithInfo a
  let nb ← liftCoreM <| realizeGlobalConstNoOverloadWithInfo b
  let (scanned, offenders) ← sweepCooccurrence na nb
  if !offenders.isEmpty then
    throwError
      "assert_axioms_never_cooccur failed: {offenders.size} declaration(s) of \
       {scanned} scanned depend on BOTH '{na}' and '{nb}'.\n\
       These axioms are recorded as jointly inconsistent, so any declaration \
       reaching both is unsound (its statement is derivable from False).\
       {renderOffenders offenders}"

open PhysProof.Util in
/-- `assert_axiom_cooccurrence_confined A B to d₁ d₂ …` — the form for a
co-occurrence that **already exists** and cannot yet be removed.

Session 787 found `horizontalLift_ode_existence` and
`horizontalLift_ode_uniqueness` jointly inconsistent, and the repair
(`prop-2026-08-04-007`) is a decision on a signature nine declarations depend on.
Meanwhile two theorems genuinely reach both, so the absolute
`assert_axioms_never_cooccur` cannot be satisfied by any honest edit. This
command states the weaker true thing and enforces it in **both** directions:

* it fails if any declaration **outside** the listed set reaches both axioms —
  so the damage cannot grow without the build breaking, and
* it fails if any **listed** declaration no longer reaches both — so the list
  cannot rot into a set of stale names that quietly excuses nothing, and a
  genuine repair is forced to update the list rather than being absorbed
  silently.

The second direction is the same positive-control discipline as
`assert_uses_axiom_matching` in `AssertNotAxiom.lean`, and it is what keeps this
from being an ordinary suppression list: every name here is a live, checked
claim that a specific theorem is currently unsound, not a permission slip. -/
elab "assert_axiom_cooccurrence_confined " a:ident b:ident " to " ds:ident* : command => do
  let na ← liftCoreM <| realizeGlobalConstNoOverloadWithInfo a
  let nb ← liftCoreM <| realizeGlobalConstNoOverloadWithInfo b
  let mut acknowledged : Array Name := #[]
  for d in ds do
    acknowledged := acknowledged.push (← liftCoreM <| realizeGlobalConstNoOverloadWithInfo d)
  let (scanned, offenders) ← sweepCooccurrence na nb
  let unexpected := offenders.filter (fun o => !acknowledged.contains o)
  if !unexpected.isEmpty then
    throwError
      "assert_axiom_cooccurrence_confined failed (NEW carrier): {unexpected.size} \
       declaration(s) of {scanned} scanned depend on BOTH '{na}' and '{nb}' without \
       being listed as acknowledged.\n\
       That axiom pair is recorded as jointly inconsistent, so each of these is \
       derivable from False and proves nothing.{renderOffenders unexpected}"
  let stale := acknowledged.filter (fun d => !offenders.contains d)
  if !stale.isEmpty then
    throwError
      "assert_axiom_cooccurrence_confined failed (STALE acknowledgement): \
       {stale.size} listed declaration(s) no longer depend on both '{na}' and \
       '{nb}'.\n\
       If that is a genuine repair, remove them from the list so the remaining \
       names keep meaning what they say.{renderOffenders stale}"

open PhysProof.Util in
/-- `#axiom_cooccurrence A B` — the reporting sibling of
`assert_axioms_never_cooccur`. Runs the same whole-environment sweep and logs how
many declarations were scanned and which (if any) reach both axioms, without
failing the build. For investigation; the assertion form is what gates. -/
elab "#axiom_cooccurrence " a:ident b:ident : command => do
  let na ← liftCoreM <| realizeGlobalConstNoOverloadWithInfo a
  let nb ← liftCoreM <| realizeGlobalConstNoOverloadWithInfo b
  let (scanned, offenders) ← sweepCooccurrence na nb
  if offenders.isEmpty then
    logInfo m!"#axiom_cooccurrence: scanned {scanned} declaration(s); \
               none depend on both '{na}' and '{nb}'."
  else
    logInfo m!"#axiom_cooccurrence: scanned {scanned} declaration(s); \
               {offenders.size} depend on BOTH '{na}' and '{nb}':\
               {renderOffenders offenders}"

open PhysProof.Util in
/-- `#axiom_pair_census` — how many pairs of project axioms actually MEET?

Session 788 measured one axiom pair and found it jointly inconsistent with two live
carriers. The obvious next worry is unbounded: the project declares on the order of 160
axioms, hence on the order of 13,000 pairs, and nobody has checked any of the others.

This narrows it to the part that can bite. A pair that never appears together in **any**
declaration's axiom closure is harmless even if the two axioms contradict each other,
because no proof rests on both — exactly the property that bounded the s788 defect. So the
live surface is the set of pairs that DO co-occur, and this command counts it.

Reports: declarations scanned · distinct declared project axioms reached by some proof ·
generated `native_decide` axioms (counted apart, never paired) · distinct co-occurring pairs
· the declarations carrying the most declared axioms at once, which are the natural places
for a new co-occurrence to appear. It makes no claim about the consistency of anything it
lists.

**Measured s789**, over 774,024 declarations: **162** declared project axioms reached by
some proof, **42** generated `native_decide` axioms, and **244** distinct co-occurring
pairs — against `162 × 161 / 2 = 13,041` pairs that are combinatorially possible. The live
surface is under 2 % of the naive worry. Heaviest carriers are the free-scalar-field cluster
(`freeScalarField`, `freeScalarField_isWightman`, `free_scalar_has_mass_gap`,
`OS_reconstruction_unconditional`, `hydrogen_hamiltonian_selfadjoint_unconditional`) at 17
declared axioms each (16 since s904: `freeScalarField_fieldMap_map_smul_axiom` retired to a
theorem, and the refuted `freeScalarField_fieldMap_map_add_axiom` replaced by the true
`freeScalarField_poincareRep_domain_axiom` under `prop-2026-09-09-002`), then the `Spin(10)`
grand-unification pair at 10 and 9.

Two independent cross-checks on that run, both from instruments this module did not write:
`.axiom-dependency-matrix.json` reports **163** axioms in total against this census's 162
*reached*, and session 787's journal records exactly **42** retained `native_decide` sites.
The second agrees exactly. The first is close but should not be read as agreement — two open
proposals (`prop-2026-08-04-001`, `prop-2026-08-04-005`) report *phantom* entries in the
source-parsed axiom registries, harvested from quoted strings. A closure-based census cannot
invent an axiom, because it only ever sees what a proof actually used; that is a reason to
prefer it here, not a reason to assume the two numbers describe the same set. -/
elab "#axiom_pair_census" : command => do
  let (scanned, declared, native, pairs, heaviest) ← censusPairs
  let rows := String.intercalate "\n  " (heaviest.toList.map (fun (n, k) => s!"{k}  {n}"))
  logInfo m!"#axiom_pair_census: scanned {scanned} declaration(s).\n\
             DECLARED project axioms reached by some proof: {declared}\n\
             (generated native-evaluation axioms, counted separately and excluded from \
             pairing: {native})\n\
             DISTINCT CO-OCCURRING PAIRS of declared axioms — the surface on which a joint \
             inconsistency could bite: {pairs}\n\
             heaviest carriers (declared project axioms in one closure):\n  {rows}"
