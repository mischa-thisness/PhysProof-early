/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/- @dashboard
id: axiom_carriers
label: axiom carrier sweep
phase: 0
difficulty: easy
blocks:
blockedBy:
desc: A whole-environment sweep answering "which declarations rest on axiom X?", with a two-sided build gate that fails if the carrier set of a named axiom grows or if a listed carrier stops carrying it. Written for the s801 finding that a refuted axiom's blast radius had been recorded by hand as 4 declarations and was measured at 54 (the raw probe that motivated the module said 56; the module's own filter, corrected in s802, says 54).
relevance: The mechanical-honesty family could ask "what does THIS declaration rest on?" (assert_not_axiom, assert_pure_kernel) and "do these two axioms ever meet?" (assert_axioms_never_cooccur). It could not ask the question a refutation forces - "who is standing on the thing we just proved false?" Session 801 measured weighted_stepFun_L2_convergence at 54 carriers against a docstring naming 4, and found the axiom alone yields False. A hand-maintained blast-radius list is exactly the prose-correcting-prose failure the project keeps rediscovering; this makes the list a measurement with a tripwire.
ref: PhysProof/Util/AxiomCooccurrence.lean, PhysProof/Util/AssertNotAxiom.lean, Lean.collectAxioms
links:
  - de Moura & Ullrich, The Lean 4 Theorem Prover and Programming Language, CADE 28 (2021) | https://doi.org/10.1007/978-3-030-79876-5_37 | paper
integrity: 100
findings: 0
contagion: 0
---
# axiom carrier sweep

Whole-environment answer to "which declarations rest on axiom X?", plus a
two-sided build gate on that set.
-/

/- NARRATIVE
The mechanical-honesty family grew one question at a time, and each command
answers a question about a *declaration*. `assert_no_sorry foo` and
`assert_pure_kernel foo` and `assert_not_axiom foo uses bar` all start from a
named result and look downward at what it rests on. `assert_axioms_never_cooccur
A B` (s788) was the first to invert the direction, but it asks about a *pair*:
is there anywhere these two assumptions meet?

Session 800 produced a question none of them can answer. It refuted
`weighted_stepFun_L2_convergence` — proved, in hypothesis form, that the
statement the axiom asserts is false — and left the axiom in place pending a
re-routing repair. The obvious next question is *who is standing on it*, and the
only recorded answer was a sentence in the axiom's own docstring naming four
consumers from a `#print axioms` sweep run in session 573. Two hundred and
twenty-eight sessions later that sentence was still the project's blast-radius
estimate.

The sweep in this module measured it at **54** reportable project declarations,
across three of the project's pillars rather than the one chain the docstring
names. That gap is not a bookkeeping error; it is the same defect the project
has now found in four separate places — a claim about the code maintained as
prose, in a repository whose entire discipline is that claims about the code
should be checked by the compiler.

So the reporting form (`#axiom_carriers`) exists to measure, and the assertion
form (`assert_axiom_carriers_confined A to d₁ … dₙ`) exists so the measurement
cannot rot. The gate is two-sided, following the s788 rule: a **new** carrier
fails the build, so a known-bad axiom's reach cannot grow silently; and a
**listed** name that stops carrying the axiom also fails, so the list can never
decay into a suppression roster that excuses names which have long since been
repaired. Every name in a confinement list is a live, checked claim that a
specific declaration currently rests on a specific axiom — not a permission slip.

The census form (`#axiom_carrier_census`) ranks every declared project axiom by
how many declarations rest on it. That ordering is the retirement-priority order
the construction charter has always wanted and has never had: an axiom carrying
two declarations is a local debt, and an axiom carrying two hundred is
load-bearing structure.

**s802 — the census's first run measured the census.** Its top two entries were
`LCQFT.CausallyConvexM.placeholder` and `LCQFT.PreservesOrientationM.placeholder`
at 59 carriers each, *above* the refuted `weighted_stepFun_L2_convergence` at 54
(that 54 is itself an s802-era figure; the s803 `private` repair below raises it
to 82 — the ordering conclusion drawn here is unaffected, the magnitude is not).
Checked against source, that ordering was an artefact: both placeholders are
default values of `structure` fields, so each picked up a dozen-odd
`casesOn` / `rec` / `mk` / `injEq` / projection names that Lean mints and nobody
writes. `generatedLeafNames` and the projection check now exclude them, and the
two drop to 30 — below the axiom they had displaced. The pinned sets did not
move (54 and 6 before and after), because those axioms do not sit in a
structure's type; the *ranking* moved, which is the one thing a census is for.

The general lesson is the project's own: a new detector's first run measures the
detector. Audit its hits against source before recording any of them as
findings. Had this run been reported as-is it would have redirected the
retirement-priority order onto two axioms that are honest debt by design.
-/

/- PLAIN
Suppose a building inspector proves one batch of concrete was mixed wrong. The
useful question is not "is the concrete bad" — that is settled — but **which
parts of the building are standing on it**. The old tools could take one room
and trace downward to its foundations; none could start at the bad batch and
sweep upward through the whole structure. This one does: it walks every room in
the building, traces each one all the way down, and lists every room that ends
up on that batch. Then it lets you post the list at the door with an alarm wired
both ways — the alarm rings if a new room gets built on the bad batch, and it
also rings if a room on the list gets moved off it and nobody updated the list.
The second direction matters more than it sounds: a posted list that is allowed
to go out of date stops being a warning and becomes a piece of paper that makes
everyone feel checked.
confidence: 90
breaks: The metaphor's "bad batch" is visible and local; a false axiom is neither
— it has no physical extent, and a proof resting on one keeps compiling and
keeps looking correct, which is the whole reason the sweep has to be mechanical.
The building also cannot collapse: an unsound library fails silently, by proving
things that are not true, not by falling down.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="30" y="62" width="20" height="10" stroke="var(--red)" stroke-width="2.4"/>
  <text x="40" y="69.5" font-size="6" text-anchor="middle" fill="var(--red)" stroke="none">X</text>
  <line x1="34" y1="62" x2="18" y2="46" stroke="var(--red)" stroke-width="2.2"/>
  <line x1="40" y1="62" x2="40" y2="46" stroke="var(--red)" stroke-width="2.2"/>
  <line x1="46" y1="62" x2="62" y2="46" stroke="var(--red)" stroke-width="2.2"/>
  <rect x="11" y="36" width="14" height="10" stroke="var(--red)"/>
  <rect x="33" y="36" width="14" height="10" stroke="var(--red)"/>
  <rect x="55" y="36" width="14" height="10" stroke="var(--red)"/>
  <line x1="18" y1="36" x2="18" y2="26" stroke="var(--red)"/>
  <line x1="62" y1="36" x2="62" y2="26" stroke="var(--red)"/>
  <rect x="11" y="16" width="14" height="10" stroke="var(--red)"/>
  <rect x="55" y="16" width="14" height="10" stroke="var(--red)"/>
  <circle cx="40" cy="21" r="7" stroke="var(--green)" stroke-width="2"/>
  <polyline points="36.5,21 39,23.5 43.5,18" stroke="var(--green)" stroke-width="2"/>
</svg>
-/

/- REFERENCES
PAPER: de Moura & Ullrich, "The Lean 4 Theorem Prover and Programming Language", CADE 28 (2021)
  url: https://doi.org/10.1007/978-3-030-79876-5_37
  doi: 10.1007/978-3-030-79876-5_37
  "CommandElabM + environment access used to sweep every constant"

REFERENCE: PhysProof/Util/AxiomCooccurrence.lean (session 788)
  "The pairwise sibling, and the source of the two-sided-gate rule this module follows"

REFERENCE: PhysProof/Util/AssertNotAxiom.lean (session 573)
  "The per-declaration sibling; this module is its whole-environment inverse"

REFERENCE: PhysProof/Analysis/UnboundedOperator/PVMIntegration.lean § weighted_stepFun_L2_convergence
  "The axiom whose hand-maintained 4-name blast radius measured 54, motivating this module"
-/

import Lean.Elab.Command
import Lean.Util.CollectAxioms
import PhysProof.Util.AssertNativeCount

open Lean Elab Command

namespace PhysProof.Util

/-- Every constant name in the environment, imported and local alike. -/
private def allCarrierCandidates (env : Environment) : Array Name :=
  env.constants.fold (fun acc n _ => acc.push n) #[]

/-- Is `n` a name declared inside this project rather than in Mathlib or core?

Criterion, stated plainly because it is a heuristic and not a lookup: the
fully-qualified name has `PhysProof` as one of its components. It cannot
produce a false positive against Mathlib or core, since no name there
contains `PhysProof`. -/
private def isProjectName (n : Name) : Bool :=
  n.components.any (· == `PhysProof)

/-- Names Lean derives automatically from an `inductive` or `structure`
declaration: eliminators, constructors, injectivity and no-confusion lemmas.

**Why this list exists (s802 correction).** The first version of this module
excluded only `isInternalDetail`, `native_decide` and `congr_simp` names, and
the omission was found by *using* the instrument. Measuring the s802 repair of
`margolus_levitin_action_lower_bound_axiom` reported 24 carriers for the
uninterpreted predicate that repair introduced. Sixteen of the twenty-four were
`OrthogonalizingEvolution.casesOn`, `.rec`, `.mk`, `.noConfusion`,
`.mk.injEq`, the field projections, and their kin — every one of them minted by
Lean the moment a `structure` gains a field, none of them written by anyone.

The inflation is not uniform, which is what makes it dangerous: an axiom that
sits in a *structure's type* picks up a dozen phantom carriers, while an axiom
used only inside proofs picks up none. So the unfiltered numbers are not
comparable across axioms, and the census's ranking — whose entire purpose is
comparison — would have been ordered partly by how structure-shaped each axiom's
consumers happened to be. -/
private def generatedLeafNames : List Name :=
  [`rec, `recOn, `casesOn, `brecOn, `below, `ibelow, `binductionOn,
   `noConfusion, `noConfusionType, `ctorIdx, `toCtorIdx, `mk, `inj, `injEq,
   `sizeOf_spec, `eq_def, `congr_simp, `ofNat]

/-- Is `n` a compiler-generated artefact rather than something a person wrote?

Four families are excluded from the reported carrier set: Lean's own internal
details (`_proof_1`, `.eq_1`, `.match_1`, …), the per-use axioms that native
evaluation mints (`native_decide`, `decide +native` and `bv_decide` all name theirs
`<decl>._native.<tactic>.ax…`, which `isInternalDetail` already covers), the
structure/inductive boilerplate listed in `generatedLeafNames`, and
field projections. All appear and disappear as a side effect of unrelated edits,
so including them in a *pinned* list would make the pin rot for reasons that
have nothing to do with the axiom it is guarding — and, per the note above,
would make counts incomparable between axioms.

They are still counted — `#axiom_carriers` reports the excluded total — because
a filter that silently discards is the failure mode this whole module exists to
prevent.

**s803 correction — `private` is not "compiler-generated".** The first line of
this test used to be `n.isInternalDetail` on the raw name, and
`Name.isInternalDetail` answers `true` for every `_private.…` name. Lean mangles
*every* `private` declaration into that form, so this filter was silently
bucketing all **1078** `private` declarations in `PhysProof/` as Lean-minted
boilerplate — precisely the "filter that silently discards" the paragraph above
says the module exists to prevent. Measured consequence at the site that
surfaced it: `spectralPVM_exists_axiom` reported **1** reportable carrier where
**5** hand-written declarations carry it, four of them private wrappers on the
spectral bridge.

The blast radius was every consumer of this predicate: `#axiom_carriers`,
`#axiom_carriers_matching`, `#axiom_carrier_census` (whose ranking is the
project's stated axiom-retirement priority order), and both
`assert_axiom_carriers_confined` gates — which could not pin a private carrier
at all, so a private declaration could begin carrying a quarantined axiom and
the two-sided gate would stay green. That is the same shape as the s801 finding
that motivated the gate: a containment mechanism that was a sentence.

The repair maps the name back through `privateToUserName` before asking the
internal-detail and component questions; genuinely internal names
(`_proof_1`, `.eq_1`, `.match_1`) are unaffected because the mapping is the
identity on them. The projection lookup stays on the raw `n`, which is the name
the environment knows. -/
private def isGeneratedName (env : Environment) (n : Name) : Bool :=
  let u := privateToUserName n
  u.isInternalDetail
    || u.components.any (· == `_native)
    || (match u.components.reverse with
        | leaf :: _ => generatedLeafNames.contains leaf
        | [] => false)
    || (env.getProjectionFnInfo? n).isSome

/-- A carrier worth naming: a project declaration a person wrote. -/
private def isReportableCarrier (env : Environment) (n : Name) : Bool :=
  isProjectName n && !isGeneratedName env n

/-- Sweep the whole environment for declarations whose transitive axiom closure
contains `na`.

**"The whole environment" means THIS FILE'S import closure, and that is the
one thing that can make every sweep below report a clean result about almost
nothing.** Measured, s906: the root module `PhysProof.lean` sees 24 377
project declarations; `PVMIntegration.lean` sees 631, `SpectralGeneralCaseAudit`
1 644, `WickRotation` 3 461. A confinement gate placed in one of those files
would certify "no unlisted carriers" across 2.6 %, 6.7 % or 14 % of the library
— and any carrier ABOVE the asserting file in the import order, in a module
that imports it, is invisible to the sweep by construction.

The `scanned` count exists so this is visible, but it is only printed on
FAILURE and by `#axiom_carriers`; a passing `assert_axiom_carriers_confined`
says nothing at all. So the convention has to carry it: **every invocation of
these commands belongs in `PhysProof.lean`.** As of s906 all four in the tree
do — checked, not assumed; the other files matching the name carry it only in
prose. See the "WHERE IT MUST BE PLACED" note on `assert_axiom_retired` below,
which has the same dependence with none of the built-in protection (an ident
subject fails to resolve out of scope, and `_matching` fails its own positive
control, but an ABSENCE check has no subject to fail on).

Returns `(scanned, reportable, generated)`. `scanned` and `generated` are
returned alongside the answer on purpose: a carrier list is only meaningful next
to the size of the set it was drawn from and the size of what the filter threw
away. A sweep that silently scanned nothing, or silently discarded everything,
would look exactly like a clean result. -/
private def sweepCarriers (na : Name) : CommandElabM (Nat × Array Name × Nat) := do
  let env ← getEnv
  let names := allCarrierCandidates env
  let mut reportable : Array Name := #[]
  let mut generated : Nat := 0
  for n in names do
    let axs ← collectAxioms n
    if axs.contains na then
      if isReportableCarrier env n then reportable := reportable.push n
      else generated := generated + 1
  return (names.size, reportable.qsort Name.lt, generated)

/-- Every declared project axiom, with the number of declarations resting on it.

Sorted heaviest-first: this is the retirement-priority order. One sweep answers
it for all axioms at once, which is why the census is a separate command rather
than a loop over `#axiom_carriers`. -/
private def carrierCensus : CommandElabM (Nat × Array (Name × Nat)) := do
  let env ← getEnv
  let names := allCarrierCandidates env
  let mut counts : Std.HashMap Name Nat := {}
  for n in names do
    if isReportableCarrier env n then
      let axs ← collectAxioms n
      for a in axs do
        -- A generated native axiom is compiler trust, not declared debt. Until
        -- 2026-11-09 this keyed on the `native_decide` component alone, which
        -- missed `decide +native` and exempted any hand-written axiom whose
        -- name carried it; the shared test checks name and type.
        if isProjectName a && !PhysProof.NativeCount.isGeneratedNativeAxiom env a then
          counts := counts.insert a ((counts.getD a 0) + 1)
  let arr := counts.toList.toArray
  return (names.size, arr.qsort (fun a b => a.2 > b.2))

/-- Does the axiom name `a` match the fully-qualified logical name `pat`?

Either exactly, or as a strict dot-suffix — Lean's private-name mangling
prepends `_private.<module>.<idx>` and keeps the full logical name as a suffix,
so `_private.PhysProof.Foo.0.PhysProof.bar_axiom` matches `PhysProof.bar_axiom`.

Shared convention with `axiomNameMatches` in `AssertNotAxiom.lean`. -/
private def carrierAxiomMatches (pat : String) (a : Name) : Bool :=
  a.toString == pat || a.toString.endsWith ("." ++ pat)

/-- Sweep for carriers of every axiom matching the *string* `pat`.

Returns `(scanned, reportable, generated, matchedAxioms)`.

**Why a string form exists.** `#axiom_carriers` resolves its argument as a
global constant, which means it cannot address a `private` axiom from outside
its module — and when this form was added (session 803) that was most of the
interesting ones: both bisection axioms in `FiniteDimSpectral.lean`
(kernel-refuted and deleted s903), the whole `fermionDualMapExt` cluster in
`FockSpace.lean` (retired s919: constructed as a def, the other three proved),
every `freeScalarField_*` axiom, and `integralBounded_indicatorBdd_tendsto_axiom`
(deleted s905). Half the corrected census was unmeasurable without this. Of
that list only `freeScalarField_*` axioms are still declared (`ScalarField.lean`),
but as of session 919 they are not the only live private axioms: about ten
others remain, among them `spectralPVM_exists_axiom` (`PVMBridge.lean`) and
`su_n_simply_connected_axiom` (`MatrixLieGroup.lean`), and only this form can
address any of them from outside its module.

**Why `matchedAxioms` is returned rather than discarded.** `AssertNotAxiom.lean`
documents the hazard this form carries: "a rename of the target axiom makes
these pins silently vacuous (no resolution error fires, unlike the `ident`
form)", and its remedy is to pair every negative pin with a hand-written
positive control. A carrier sweep can do better, because it already knows which
axioms it matched: a pattern matching **no axiom at all** is reported as an
error by the callers below rather than as "zero carriers". The positive control
is built in, so it cannot be forgotten. -/
private def sweepCarriersMatching (pat : String) :
    CommandElabM (Nat × Array Name × Nat × Array Name) := do
  let env ← getEnv
  let names := allCarrierCandidates env
  let mut reportable : Array Name := #[]
  let mut generated : Nat := 0
  let mut matched : NameSet := {}
  for n in names do
    let axs ← collectAxioms n
    let hit := axs.any (carrierAxiomMatches pat)
    if hit then
      for a in axs do
        if carrierAxiomMatches pat a then matched := matched.insert a
      if isReportableCarrier env n then reportable := reportable.push n
      else generated := generated + 1
  return (names.size, reportable.qsort Name.lt, generated,
          matched.toList.toArray.qsort Name.lt)

/-- Render at most `cap` names for a diagnostic. -/
private def renderNames (ns : Array Name) (cap : Nat := 20) : String :=
  let shown := ns.toList.take cap
  let body := String.intercalate "\n  - " (shown.map toString)
  if ns.size > cap then
    s!"\n  - {body}\n  … and {ns.size - cap} more"
  else
    s!"\n  - {body}"

end PhysProof.Util

open PhysProof.Util in
/-- `#axiom_carriers A` — which declarations rest on axiom `A`?

The whole-environment inverse of `assert_not_axiom`. Where that command starts
from one declaration and asks what it rests on, this starts from one axiom and
sweeps every constant in the environment for the ones whose transitive closure
reaches it.

Reports declarations scanned · reportable carriers (project declarations a
person wrote) · compiler-generated carriers, counted apart because pinning them
would make a guard rot on unrelated edits.

The motivating use is a refuted or suspect axiom: once an axiom is known to be
false or doubtful, "who is standing on it?" is the question that decides what
the repair costs, and a hand-maintained answer in a docstring is exactly the
kind of claim this project has repeatedly found to have gone stale. -/
elab "#axiom_carriers " a:ident : command => do
  let na ← liftCoreM <| realizeGlobalConstNoOverloadWithInfo a
  let (scanned, reportable, generated) ← sweepCarriers na
  logInfo m!"#axiom_carriers {na}: scanned {scanned} declaration(s); \
             {reportable.size} reportable carrier(s) \
             (+{generated} compiler-generated, excluded from pinning):\
             {renderNames reportable 200}"

/-- Resolve a carrier name written in a confinement list.

**s803.** A carrier list has to be able to name `private` declarations: the
s803 repair of `isGeneratedName` made 1078 of them visible, and 28 of the 82
carriers of `weighted_stepFun_L2_convergence` are private. Lean mangles those
into `_private.<Module>.0.<UserName>`, which cannot be written as an ident at
all, and their user-facing name does not resolve outside the declaring module —
so `realizeGlobalConst` cannot reach them from `PhysProof.lean`, which is the
only file that sees the whole environment.

So a listed ident is matched against the swept carrier set by **user-facing
name** (`privateToUserName`), falling back to ordinary global resolution.

Lenient matching is safe here *only because the gate is two-sided*: a name that
matches nothing is reported by the STALE branch and fails the build, so a typo
cannot become a silent no-op — which is exactly what a one-sided suppression
list would have turned it into. -/
private def matchesCarrier (listed : Name) (carrier : Name) : Bool :=
  carrier == listed || privateToUserName carrier == listed

open PhysProof.Util in
/-- `assert_axiom_carriers_confined A to d₁ d₂ … dₙ` — the build gate on a
known-bad axiom's reach.

Fails the build in **both** directions:

* if any declaration **outside** the listed set rests on `A` — so a refuted or
  suspect axiom's blast radius cannot grow without someone noticing; and
* if any **listed** declaration no longer rests on `A` — so the list cannot rot
  into a stale roster that quietly excuses names already repaired, and a genuine
  migration is forced to update the list rather than being absorbed in silence.

The second direction is the s788 rule (`assert_axiom_cooccurrence_confined`) and
is what separates this from an ordinary suppression list: every name here is a
live, checked claim that a specific declaration currently rests on a specific
axiom.

**What it does not claim.** Passing says nothing about whether `A` is true, and
nothing about whether the listed declarations are sound. It says the reach of a
recorded problem is exactly this set, today, mechanically. Containment is not
repair.

**Rot guard.** `A` is resolved as a global constant, so retiring or renaming the
axiom breaks the build here rather than turning the assertion silently vacuous.
When the axiom is finally repaired, this line fails and must be deleted — that
failure is the intended notification, not a bug. -/
elab "assert_axiom_carriers_confined " a:ident " to " ds:ident* : command => do
  let na ← liftCoreM <| realizeGlobalConstNoOverloadWithInfo a
  let acknowledged : Array Name := ds.map (fun d => d.getId)
  let (scanned, reportable, generated) ← sweepCarriers na
  let unexpected := reportable.filter (fun o =>
    !acknowledged.any (fun d => matchesCarrier d o))
  if !unexpected.isEmpty then
    throwError
      "assert_axiom_carriers_confined failed (NEW carrier): {unexpected.size} \
       declaration(s) of {scanned} scanned rest on '{na}' without being listed \
       as acknowledged (+{generated} compiler-generated carriers, not pinned).\n\
       That axiom is recorded as false or suspect, so each of these rests on a \
       premise the project does not stand behind. Either route the declaration \
       off the axiom, or add it to the list and accept the record.\
       {renderNames unexpected}"
  let stale := acknowledged.filter (fun d =>
    !reportable.any (fun o => matchesCarrier d o))
  if !stale.isEmpty then
    throwError
      "assert_axiom_carriers_confined failed (STALE acknowledgement): \
       {stale.size} listed declaration(s) no longer rest on '{na}'.\n\
       If that is a genuine repair, remove them from the list so the remaining \
       names keep meaning what they say.{renderNames stale}"

open PhysProof.Util in
/-- `#axiom_carrier_census` — every declared project axiom, ranked by how many
declarations rest on it.

The retirement-priority order the construction charter has always implied and
never had. An axiom two declarations rest on is a local debt that can be paid
whenever its mathematics is ready; an axiom two hundred rest on is load-bearing
structure, and retiring it is a migration rather than a proof.

Counts only reportable project declarations (compiler-generated artefacts are
excluded on both sides), and makes no claim about whether any listed axiom is
true — only about how much of the library would move if it changed. -/
elab "#axiom_carrier_census" : command => do
  let (scanned, ranked) ← carrierCensus
  let rows := String.intercalate "\n  "
    (ranked.toList.take 40 |>.map (fun (n, k) => s!"{k}  {n}"))
  logInfo m!"#axiom_carrier_census: scanned {scanned} declaration(s); \
             {ranked.size} declared project axiom(s) carried by at least one \
             declaration.\n  Heaviest first (top 40):\n  {rows}"

open PhysProof.Util in
/-- `#axiom_carriers_matching "Full.Logical.Name"` — the string-addressed sibling
of `#axiom_carriers`, for `private` axioms.

`#axiom_carriers` resolves a global constant, so it cannot name a `private`
axiom from outside its module. When this form was added (session 803) that
excluded most of this project's interesting debt: both bisection axioms in
`FiniteDimSpectral.lean` (deleted s903), the `fermionDualMapExt` cluster
(retired s919), every `freeScalarField_*` axiom, and
`integralBounded_indicatorBdd_tendsto_axiom` (deleted s905). It still excludes
every private axiom that remains; as of session 919 those include the surviving
`freeScalarField_*` axioms, `spectralPVM_exists_axiom` and
`su_n_simply_connected_axiom`, among others. This form matches by fully qualified
name or by private-mangled dot-suffix, exactly as `assert_not_axiom_matching` does.

**Fails on a pattern that matches nothing.** `AssertNotAxiom.lean` records that
the string form's hazard is silent vacuity after a rename, and asks callers to
hand-write a positive control beside every pin. A sweep does not need to be
asked: it already knows which axioms it matched, so a pattern that matched none
is an error here rather than a report of zero carriers. That distinction —
"nothing rests on it" versus "nothing answers to that name" — is the same one
`#axiom_carriers` makes by reporting its scanned total.

Reports the matched axiom names alongside the carriers, because a *string*
pattern can match more than one axiom and the caller should see which. -/
elab "#axiom_carriers_matching " ax:str : command => do
  let pat := ax.getString
  let (scanned, reportable, generated, matched) ← sweepCarriersMatching pat
  if matched.isEmpty then
    throwError
      "#axiom_carriers_matching: no axiom in the environment matches '{pat}' \
       ({scanned} declaration(s) scanned).\n\
       This is reported as an error, not as 'zero carriers': an unmatched \
       pattern is a stale name, and reading it as a clean result is the silent \
       vacuity the string form is prone to. Check spelling, or whether the \
       axiom was renamed or retired."
  logInfo m!"#axiom_carriers_matching {pat}: scanned {scanned} declaration(s); \
             matched {matched.size} axiom(s):{renderNames matched 8}\n\
             {reportable.size} reportable carrier(s) \
             (+{generated} compiler-generated, excluded from pinning):\
             {renderNames reportable 200}"

open PhysProof.Util in
/-- `assert_axiom_carriers_confined_matching "Full.Logical.Name" to d₁ … dₙ` —
the two-sided gate for a `private` axiom.

Same contract as `assert_axiom_carriers_confined`: a NEW carrier fails the
build, a LISTED name that stops carrying fails the build, and passing is
containment rather than repair. The one addition is the rot guard the `ident`
form gets for free — a pattern matching no axiom fails here too, so retiring or
renaming the target breaks the build instead of turning this assertion silently
vacuous. -/
elab "assert_axiom_carriers_confined_matching " ax:str " to " ds:ident* : command => do
  let pat := ax.getString
  let acknowledged : Array Name := ds.map (fun d => d.getId)
  let (scanned, reportable, generated, matched) ← sweepCarriersMatching pat
  if matched.isEmpty then
    throwError
      "assert_axiom_carriers_confined_matching failed (STALE PATTERN): no axiom \
       matches '{pat}' among {scanned} declaration(s) scanned. If the axiom was \
       renamed or retired, update or delete this assertion — leaving it would \
       make it silently vacuous."
  let unexpected := reportable.filter (fun o =>
    !acknowledged.any (fun d => matchesCarrier d o))
  if !unexpected.isEmpty then
    throwError
      "assert_axiom_carriers_confined_matching failed (NEW carrier): \
       {unexpected.size} declaration(s) of {scanned} scanned rest on an axiom \
       matching '{pat}' without being listed \
       (+{generated} compiler-generated, not pinned).{renderNames unexpected}"
  let stale := acknowledged.filter (fun d =>
    !reportable.any (fun o => matchesCarrier d o))
  if !stale.isEmpty then
    throwError
      "assert_axiom_carriers_confined_matching failed (STALE acknowledgement): \
       {stale.size} listed declaration(s) no longer rest on an axiom matching \
       '{pat}'.\n\
       If that is a genuine repair, remove them so the remaining names keep \
       meaning what they say.{renderNames stale}"

open PhysProof.Util in
/-- `assert_axiom_retired "Full.Logical.Name"` — the build gate on a **retired**
axiom: one that was deleted (typically after a kernel refutation, recorded in
`.refuted-axioms.json` `retired[]`) or one retired by proof, where a theorem now
carries the same name and statement (s913: `mathlib_debt_spectralMeasure_vanishes_off_spectrum`,
`stones_theorem_bijection_nontrivial_axiom`). The gate matches `axiomInfo` only, so
a theorem of the retired name passes; pair it with `assert_pure_kernel` on that
theorem, which fails if a `sorry` or any other axiom enters its closure.

Fails the build if any axiom matching the pattern is declared in the
environment, exactly or under Lean's private-name mangling. It is the successor
guard to `assert_axiom_carriers_confined` once a refuted axiom is finally gone:
confinement pins the reach of an axiom that still exists, this pins that it does
not exist at all.

**Why the carrier gates cannot say this.** Both confinement forms are about
*who rests on* an axiom, so both need the axiom to be there: the `ident` form
stops resolving and the `_matching` form reports STALE PATTERN. The moment the
retirement actually lands, the instrument that watched the axiom has to be
replaced by one that watches its absence — otherwise the deletion is recorded
only in prose, and a future edit could re-declare the same axiom with nothing in
the build objecting.

That gap was concrete, not hypothetical: road-001 U6's own verify clause asked
for `#axiom_carriers weighted_stepFun_L2_convergence` to read zero, which is
unobservable — the sweep counts the axiom as its own carrier while it exists and
errors once it does not. This command is the observable form of that clause.

**What it does not claim.** Passing says the name is absent. It says nothing
about whether the mathematics the axiom asserted is true (here it is false and
kernel-refuted), and nothing about the declarations that used to rest on it —
those were deleted or migrated, and their own guards say so.

**WHERE IT MUST BE PLACED — the one way this gate goes blind.** It reads the
environment of the file it sits in, so it is exactly as strong as that file's
imports. An `assert_axiom_retired` in a leaf module passes *vacuously* for any
axiom that module does not transitively import, and a vacuous pass looks
identical to a real one.

This is not hypothetical either: the s906 negated control ran the command on
`countEigsBelow_eq_spectrum_count` — at that moment a declared axiom — from a
file importing only `MathLibDebt`, and it passed. Re-run with
`FiniteDimSpectral` imported, it failed correctly, resolving even the mangled
`_private.…` name.

**And then that control decayed, in the same session, which is worth more than
the original demonstration.** Unit I7 of road-2026-09-19-001 proved that axiom
and deleted it a few hours later, so
`META/sturm-interlace-s906/probe_retired_negcontrol2.lean` now compiles CLEAN —
it passes vacuously, for exactly the reason this note warns about, because its
subject no longer exists. It is deliberately left in place as the record of a
control that stopped controlling when the tree moved under it.
`probe_retired_negcontrol3.lean` replaced it, pinned to
`hermitian_eigenvalues₀_continuous` — and decayed the same way in session 919,
when that axiom was proved. At s919, `probe_retired_negcontrol4.lean` was the live
replacement, pinned to the then-declared `minlos_extension_axiom`.

**Completion followup, 2026-10-18.** Minlos is now proved with its original name
and type (checked source `7bed19f3a6c8677ba9519bb4b8a09e48a4cb12b3`). Thus control 4
has decayed in the same way: its assertion now correctly passes because the
subject is a theorem, not an axiom. Its original file is preserved byte-for-byte
as historical evidence. The new live fixture is
`META/axiom-catalogue-followup-2026-10-18/AxiomRetirementControl.lean`. It imports
`SOConnectivity` and uses `#guard_msgs` to require the specific rejection of the
still-declared `PhysProof.son_simple_axiom`. The fixture itself must compile;
a silent gate or a future retirement of its subject makes its expected-error
check fail. A separate missing-import mutant tests that this failure is observed.
The scoped Lake configuration and wrapper commands are in the adjacent report;
these fixtures add no physics declarations and are outside the library root.

**Subsequent sixth-retirement followup, 2026-10-18.** The SO(n) simplicity axiom
has now been proved with the same original type. The preceding five-retirement
fixture is preserved unchanged as history: its expected live-axiom rejection now
fails because that subject is a theorem. The current live fixture is
`META/axiom-son-simplicity-2026-10-18/SixRetirementControl.lean`. It checks all six
retired logical names and requires the specific rejection of the still-declared
`PhysProof.freeScalarField_covariance_axiom`. A missing-ScalarField-import mutant
must fail its expected-error check, and the old SO(n) fixture's decay is checked
as an expected failure. The adjacent validation receipt records the wrapper
commands. No counting rule, schema, or historical fixture changes.

So: **put these assertions in `PhysProof.lean`**, the root module that imports
the whole library. That is the only position from which absence means absence
across the tree. A gate that cannot fail is worse than no gate, because it
reports a green. -/
elab "assert_axiom_retired " ax:str : command => do
  let pat := ax.getString
  let env ← getEnv
  let found : Array Name := env.constants.fold (fun acc n ci =>
    match ci with
    | .axiomInfo _ => if carrierAxiomMatches pat n then acc.push n else acc
    | _ => acc) #[]
  if !found.isEmpty then
    throwError
      "assert_axiom_retired failed: an axiom matching '{pat}' IS declared in \
       this environment.\n\
       This name was retired, either deleted (refuted axioms are recorded in \
       .refuted-axioms.json retired[]) or replaced by a theorem of the same \
       name and statement (retirement by proof, recorded where this assertion \
       sits in PhysProof.lean). Either the retirement was reverted or a new \
       axiom has taken the retired name. Neither may pass silently.{renderNames found}"
