/-
Adapted from AxiomMath/Stacks (https://github.com/AxiomMath/Stacks) at commit
`f8e70c5dd04bfabcb423d5e325461f527c85a5d6` (byte-identical at
`5ed82d14634e8d9576bb844c7bd4e3da66d450e7`), released under the Apache-2.0 license
(see NOTICE.md and LICENSES/Apache-2.0.txt):
- `StacksCore/Tactic/StacksAttribute.lean`
- `StacksCore/Tactic/EgaSgaAttribute.lean`
Original authors: Kenny Lau, Brian Nugent, Ashvin A. Swaminathan, Yunzhou Xie.
PhysProof adaptations and extensions are dedicated to the public domain under CC0 1.0
Universal (see LICENSE), subject to the upstream Apache-2.0 terms recorded in NOTICE.md.
-/

/- @dashboard
id: phys_tag_attribute
label: Elaborator Tag, Literature & Tier Attributes
phase: 0
difficulty: easy
blocks:
blockedBy:
desc: Compile-time elaborator attributes @[phys_tier], @[phys_tag], and @[lit_ref] with PersistentEnvExtension tracking, 24-char clause validation, and kernel_pure tier verification.
relevance: Exposes kernel_pure vs. frontier tiers inside PhysProof's single library and provides Lean environment extensions validated during elaboration.
ref: PhysProof/Util/AssertPureKernel.lean
links:
  - Axiom Math 2026: The Stacks Project Formalized | https://stacks.axiommath.ai/ | code
  - Stacks Project: Tags and Cross-References | https://stacks.math.columbia.edu/tags | doc
integrity: 100
findings: 0
contagion: 0
---
# Elaborator Tag, Literature & Tier Attributes

Compile-time environment extensions for `kernel_pure` vs. `frontier` tier exposure,
prefixed PhysProof tags (`@[phys_tag "PP-xxxx"]`), and structured literature
citations (`@[lit_ref]`).
-/

/- NARRATIVE
This module adapts the elaborator-level cross-reference and tier machinery of
Axiom Math's Stacks Project in Lean into PhysProof while keeping a single Lean
library. Rather than splitting the repository into separate Lake packages that
would duplicate compilation, PhysProof exposes the `kernel_pure` versus `frontier`
distinction directly in the Lean environment via `@[phys_tier kernel_pure]` and
`@[phys_tier frontier]` (`tierExt`), alongside `verify_phys_tier_kernel_pure`,
which checks via `Lean.collectAxioms` that every `kernel_pure`-tagged declaration
in the current module rests solely on Lean's three standard axioms (`propext`,
`Classical.choice`, `Quot.sound`). Second, `@[phys_tag]` (`tagExt`) validates
`PP-xxxx` tags (distinct from 4-character Stacks tags) and `@[lit_ref]`
(`litRefExt`) records structured literature locators (`STACKS`, `EGA`, `SGA`,
`YM`, `GJ`, `OS`, `SW`, `ITFROMBIT`, `AWARENESS`, `ELEPHANT`) at compile time,
enforcing the 24-character clause-marker discipline from
`StacksCore/Tactic/EgaSgaAttribute.lean` so optional comments name the exact
clause realized (`"(ii)"`, `"affine case"`) rather than free-form prose.
-/

/- PLAIN
Think of a museum catalog where every artifact can carry three tamper-proof metal plates stamped at the foundry: whether its proof rests solely on Lean's standard kernel axioms (**kernel_pure**) or sits on the open research frontier (**frontier**), a prefixed catalog code (**phys_tag** `PP-xxxx`), and the exact book, chapter, and clause it realizes (**lit_ref**). Because the stamping machine is built into the Lean compiler itself, a malformed catalog code, a sprawling note where a short clause number belongs, or a non-standard axiom sneaking into a `kernel_pure` declaration stops compilation immediately.
confidence: 85
breaks: The metal-plate image does not show that the annotations live inside serialized Lean PersistentEnvExtensions queryable across imports, nor that `kernel_pure` checks axiom closure (`Lean.collectAxioms`) rather than human semantic review.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="10" y="14" width="26" height="52" rx="3" stroke="var(--green)"/>
  <line x1="15" y1="24" x2="31" y2="24" stroke="var(--green)"/>
  <line x1="15" y1="32" x2="27" y2="32" stroke="var(--text2)"/>
  <circle cx="23" cy="50" r="6" stroke="var(--green)"/>
  <polyline points="20,50 22.2,52.4 26.5,47.5" stroke="var(--green)"/>
  <rect x="44" y="14" width="26" height="52" rx="3" stroke="var(--amber)"/>
  <line x1="49" y1="24" x2="65" y2="24" stroke="var(--amber)"/>
  <line x1="49" y1="32" x2="61" y2="32" stroke="var(--text2)"/>
  <polygon points="57,43 64,56 50,56" stroke="var(--amber)"/>
  <line x1="36" y1="40" x2="44" y2="40" stroke="var(--text2)" stroke-dasharray="2 2"/>
</svg>
-/

/- REFERENCES
CODE: Axiom Math, "Stacks Project in Lean" (2026)
  url: https://github.com/AxiomMath/Stacks
  "Upstream source for StacksAttribute.lean and EgaSgaAttribute.lean"

ONLINE: The Stacks Project Authors, "The Stacks Project" (2026)
  url: https://stacks.math.columbia.edu
  "Four-character immutable tag system (0000-0HB3 at stacks-project a04446e5) for algebraic geometry and homological algebra"

BOOK: Glimm & Jaffe, "Quantum Physics: A Functional Integral Point of View", 2nd ed., Springer (1987)
  doi: 10.1007/978-1-4612-4728-9
  "Canonical GJ corpus for `@[lit_ref GJ ...]` section locators"
-/

import Lean.Elab.Command
import Lean.Util.CollectAxioms
import PhysProof.Util.AssertPureKernel

/-! # Elaborator Tag, Literature & Tier Attributes

This module defines three persistent environment extensions and their associated
attributes/commands for PhysProof:

1. **Kernel-Pure vs. Frontier Tier Exposure (`@[phys_tier kernel_pure]` / `@[phys_tier frontier]`):**
   Exposes axiom-purity tiers inside the single `PhysProof` library, with
   `@[phys_tier kernel_pure]` (at `afterCompilation` time) and `verify_phys_tier_kernel_pure`
   checking via `Lean.collectAxioms` that every `kernel_pure`-tagged declaration rests only on
   `propext`, `Classical.choice`, and `Quot.sound`.
2. **Prefixed PhysProof Tags (`@[phys_tag]`, `add_to_phys_tag`, `#phys_tags?`):**
   Validates `PP-xxxx` tags (distinct from 4-character Stacks Project tags) at elaboration time.
3. **Structured Literature Citations (`@[lit_ref]`, `add_to_lit_ref`, `#lit_refs?`):**
   Validates structured locators across `STACKS`, `EGA`, `SGA`, `YM`, `GJ`, `OS`, `SW`,
   `ITFROMBIT`, `AWARENESS`, and `ELEPHANT`, enforcing `maxCommentLength := 24`.
-/

open Lean Elab Command

namespace PhysProof.Tag

/-- Normalize whitespace in a string by collapsing spaces and stripping leading/trailing spaces. -/
def normalizeSpaces (s : String) : String :=
  " ".intercalate ((s.splitOn " ").filter (· ≠ ""))

/-- The longest clause comment accepted on `@[phys_tag]`, `@[lit_ref]`, or `@[phys_tier]`:
a concise clause marker (e.g. `"(ii)"` or `"affine case"`),
not an explanation. Matches `Stacks.EgaSga.maxCommentLength`. -/
def maxCommentLength : Nat := 24

/-- Format a short clause comment as a suffix: clauses starting with `(` keep their
own parentheses; anything else is parenthesized. -/
def commentSuffix (comment : String) : String :=
  if comment.isEmpty then ""
  else if comment.startsWith "(" then s!" {comment}"
  else s!" ({comment})"

/-- Validate that a clause comment does not exceed `maxCommentLength`. -/
def validateCommentLength (comment : String) : CoreM Unit := do
  if comment.length > maxCommentLength then
    throwError m!"the comment \"{comment}\" is {comment.length} characters; name the clause \
      realized in at most {maxCommentLength}, e.g. \"(ii)\" or \"affine case\""

/-! ## 1. Kernel-Pure vs. Frontier Tier Exposure (`@[phys_tier]`) -/

/-- Axiom-purity tier within the single `PhysProof` library:
- `kernelPure`: declarations verified by `Lean.collectAxioms` to rest solely on Lean's
  three standard axioms (`propext`, `Classical.choice`, `Quot.sound`). This is a machine
  axiom-closure property, not a claim of human semantic review.
- `frontier`: research-frontier formalizations, Charter Layer 1–10 constructions, and
  conjecture-level or axiom-dependent statements. -/
inductive Tier where
  | kernelPure
  | frontier
  deriving BEq, Hashable, Inhabited, Repr

namespace Tier

/-- Human-readable name for a `Tier`. -/
def asString : Tier → String
  | .kernelPure => "kernel_pure"
  | .frontier => "frontier"

/-- Parse `"kernel_pure"` (or `"kernel-pure"`) or `"frontier"` into a `Tier`. -/
def parse (s : String) : Except String Tier :=
  match (normalizeSpaces s).toLower with
  | "kernel_pure" | "kernel-pure" => .ok .kernelPure
  | "frontier" => .ok .frontier
  | other => .error s!"expected tier 'kernel_pure' or 'frontier', got '{other}'"

end Tier

/-- An environment entry recording the `@[phys_tier]` classification of a declaration. -/
structure TierEntry where
  /-- The declaration carrying the tier classification. -/
  declName : Name
  /-- Whether the declaration is tagged `kernelPure` or `frontier`. -/
  tier : Tier
  /-- Optional short clause/role marker (at most `maxCommentLength` chars). -/
  note : String
  deriving BEq, Hashable, Inhabited, Repr

/-- Persistent environment extension storing explicit `@[phys_tier]` classifications. -/
initialize tierExt : SimplePersistentEnvExtension TierEntry (Array (Array TierEntry)) ←
  registerSimplePersistentEnvExtension {
    addImportedFn := fun entries => entries
    addEntryFn := fun entries _ => entries
  }

/-- All tier entries visible in `env`, including imported modules. -/
def allTierEntries (env : Environment) : Array TierEntry :=
  let state := PersistentEnvExtension.getState tierExt env
  state.2.flatten ++ state.1.toArray.reverse

/-- Tier entries registered in the current module. -/
def localTierEntries (env : Environment) : Array TierEntry :=
  (PersistentEnvExtension.getState tierExt env).1.toArray.reverse

/-- Check whether `decl` rests exclusively on Lean's three standard axioms
(`propext`, `Classical.choice`, `Quot.sound`). Returns the list of non-standard
axioms (including `sorryAx` if present). -/
def nonStandardAxioms (decl : Name) : CoreM (List Name) := do
  let axs ← collectAxioms decl
  let standard : List Name := [``propext, ``Classical.choice, ``Quot.sound]
  return axs.toList.filter (fun a => !standard.contains a)

/-- Look up the explicit `@[phys_tier]` classification of `decl` in `env`, if any.
Untagged declarations return `none` rather than defaulting to `kernelPure`, keeping explicit
tier annotations distinct from unclassified declarations and from semantic review. -/
def findDeclTier? (env : Environment) (decl : Name) : Option Tier :=
  ((allTierEntries env).find? (·.declName == decl)).map (·.tier)

/-- Record a tier classification on `decl`. When `checkKernelNow` is true (the default) and
the tier is `kernelPure`, verifies via `Lean.collectAxioms` that `decl` depends only on `propext`,
`Classical.choice`, and `Quot.sound` (an axiom-closure check, not a semantic review). -/
def addTier (decl : Name) (tierStr note : String) (checkKernelNow : Bool := true) :
    CoreM Unit := do
  let tier ← match Tier.parse tierStr with
    | .ok t => pure t
    | .error e => throwError e
  validateCommentLength note
  if checkKernelNow && tier == .kernelPure then
    let extra ← nonStandardAxioms decl
    if !extra.isEmpty then
      throwError m!"@[phys_tier kernel_pure] rejected '{decl}': declaration depends on \
        non-standard axiom(s) {extra} (kernel_pure tier requires \
        propext, Classical.choice, Quot.sound only)."
  let env ← getEnv
  if (allTierEntries env).any (fun e => e.declName == decl) then
    logWarning m!"'{decl}' already carries a @[phys_tier] classification; skipping duplicate."
  else
    modifyEnv (tierExt.addEntry · { declName := decl, tier, note })

/-- `@[phys_tier kernel_pure]` or `@[phys_tier frontier "layer 7"]`: record whether a
declaration is verified `kernel_pure` or belongs to the `frontier` tier. Applied after
compilation so `@[phys_tier kernel_pure]` immediately checks transitive axiom closure. -/
syntax (name := physTierAttr) "phys_tier " ident (ppSpace str)? : attr

initialize
  registerBuiltinAttribute {
    name := `physTierAttr
    descr := "Classify a PhysProof declaration into the kernel_pure or frontier tier."
    add := fun decl stx kind => do
      unless kind == AttributeKind.global do throwError "this attribute must be global"
      let (tierId, note) ← match stx with
        | `(attr| phys_tier $t:ident $[$c]?) =>
          pure (t.getId.toString, (c.map (·.getString)).getD "")
        | _ => throwUnsupportedSyntax
      addTier decl tierId note true
    applicationTime := .afterCompilation
  }

/-- `add_to_phys_tier kernel_pure "clause" decl` attaches a tier classification to an existing
declaration and immediately verifies pure-kernel status when the tier is `kernel_pure`. -/
syntax (name := addToPhysTier) "add_to_phys_tier " ident (ppSpace str)? ppSpace ident : command

/-- Elaborator for `add_to_phys_tier`. -/
@[command_elab addToPhysTier]
def elabAddToPhysTier : CommandElab := fun stx => do
  let (tierId, note, declStx) ← match stx with
    | `(command| add_to_phys_tier $t:ident $[$c]? $d:ident) =>
      pure (t.getId.toString, (c.map (·.getString)).getD "", d)
    | _ => throwUnsupportedSyntax
  let decl ← liftCoreM <| realizeGlobalConstNoOverloadWithInfo declStx
  liftCoreM <| addTier decl tierId note true

/-- `verify_phys_tier_kernel_pure` checks every `@[phys_tier kernel_pure]` declaration
registered in the current file and fails compilation if any depends on `sorryAx` or a
project axiom. -/
elab (name := verifyPhysTierKernelPure) "verify_phys_tier_kernel_pure" : command => do
  let entries := localTierEntries (← getEnv)
  for e in entries do
    if e.tier == .kernelPure then
      let extra ← liftCoreM <| nonStandardAxioms e.declName
      if !extra.isEmpty then
        throwError m!"verify_phys_tier_kernel_pure failed: kernel_pure declaration '{e.declName}' \
          depends on non-standard axiom(s) {extra}."

/-- `#phys_tiers?` lists the `kernel_pure`/`frontier` tier classifications registered in the
current file. -/
elab "#phys_tiers?" : command => do
  let entries := localTierEntries (← getEnv)
  let lines := entries.toList.map fun e =>
    m!"[{e.tier.asString}]{commentSuffix e.note}: {e.declName}"
  logInfo (MessageData.joinSep lines "\n")

/-! ## 2. Elaborator Tagging (`@[phys_tag]`, `add_to_phys_tag`, `#phys_tags?`) -/

/-- A recorded `PP-xxxx` PhysProof tag on a declaration. -/
structure TagEntry where
  /-- The declaration carrying the tag. -/
  declName : Name
  /-- Validated `PP-xxxx` uppercase alphanumeric tag (e.g. `"PP-0001"`). -/
  tag : String
  /-- Short clause marker (at most `maxCommentLength` characters). -/
  comment : String
  deriving BEq, Hashable, Inhabited, Repr

/-- Persistent environment extension recording every `@[phys_tag]` annotation. -/
initialize tagExt : SimplePersistentEnvExtension TagEntry (Array (Array TagEntry)) ←
  registerSimplePersistentEnvExtension {
    addImportedFn := fun tags => tags
    addEntryFn := fun tags _ => tags
  }

/-- Every `@[phys_tag]` entry visible in `env`, imported modules included. -/
def allTags (env : Environment) : Array TagEntry :=
  let state := PersistentEnvExtension.getState tagExt env
  state.2.flatten ++ state.1.toArray.reverse

/-- `@[phys_tag]` entries introduced in the current module. -/
def localTags (env : Environment) : Array TagEntry :=
  (PersistentEnvExtension.getState tagExt env).1.toArray.reverse

/-- Validate a PhysProof tag in `PP-xxxx` format (`"PP-"` followed by 4 uppercase ASCII
letters or digits, so it can never be mistaken for a 4-character Stacks Project tag). -/
def validateTagString (raw : String) : Except String String := do
  let t := (normalizeSpaces raw).toUpper
  unless t.startsWith "PP-" && t.length == 7 do
    throw s!"PhysProof tag must have format 'PP-XXXX' (7 chars), got '{raw}'"
  let suffix := (t.drop 3).toString
  unless suffix.all (fun c => c.isUpper || c.isDigit) do
    throw s!"PhysProof tag suffix in '{raw}' must consist only of ASCII letters and digits"
  return t

/-- Validate and record a `PP-xxxx` tag on `decl`. -/
def addTag (decl : Name) (rawTag comment : String) : CoreM Unit := do
  let tag ← match validateTagString rawTag with
    | .ok t => pure t
    | .error e => throwError e
  validateCommentLength comment
  let env ← getEnv
  if (allTags env).any (fun r => r.declName == decl && r.tag == tag) then
    logWarning m!"'{decl}' already carries tag '{tag}'; skipping duplicate."
  else
    modifyEnv (tagExt.addEntry · { declName := decl, tag, comment })

/-- Syntax category for a tag token (string literal like `"PP-0001"` or identifier). -/
syntax physTagToken := ident <|> str

/-- Extract raw string from `physTagToken` in `CoreM`. -/
def extractTagTokenCore (stx : TSyntax `PhysProof.Tag.physTagToken) : CoreM String :=
  match stx with
  | `(physTagToken| $id:ident) => pure id.getId.toString
  | `(physTagToken| $s:str) => pure s.getString
  | _ => throwUnsupportedSyntax

/-- `@[phys_tag "PP-0001" "clause"]`: attach a validated `PP-xxxx` tag to a declaration. -/
syntax (name := physTagAttr) "phys_tag " physTagToken (ppSpace str)? : attr

initialize
  registerBuiltinAttribute {
    name := `physTagAttr
    descr := "Attach a PP-xxxx PhysProof tag to a declaration."
    add := fun decl stx kind => do
      unless kind == AttributeKind.global do throwError "this attribute must be global"
      let (tok, comment) ← match stx with
        | `(attr| phys_tag $t:physTagToken $[$c]?) =>
          pure (t, (c.map (·.getString)).getD "")
        | _ => throwUnsupportedSyntax
      let rawTag ← extractTagTokenCore tok
      addTag decl rawTag comment
    applicationTime := .beforeElaboration
  }

/-- `add_to_phys_tag "PP-0001" "clause" decl` attaches a `PP-xxxx` tag to an
existing declaration. -/
syntax (name := addToPhysTag)
  "add_to_phys_tag " physTagToken (ppSpace str)? ppSpace ident : command

/-- Elaborator for `add_to_phys_tag`. -/
@[command_elab addToPhysTag]
def elabAddToPhysTag : CommandElab := fun stx => do
  let (tok, comment, declStx) ← match stx with
    | `(command| add_to_phys_tag $t:physTagToken $[$c]? $d:ident) =>
      pure (t, (c.map (·.getString)).getD "", d)
    | _ => throwUnsupportedSyntax
  let rawTag ← liftCoreM <| extractTagTokenCore tok
  let decl ← liftCoreM <| realizeGlobalConstNoOverloadWithInfo declStx
  liftCoreM <| addTag decl rawTag comment

/-- `#phys_tags?` lists all `@[phys_tag]` annotations introduced in the current file. -/
elab "#phys_tags?" : command => do
  let tags := localTags (← getEnv)
  let lines := tags.toList.map fun t =>
    m!"Tag {t.tag}{commentSuffix t.comment}: {t.declName}"
  logInfo (MessageData.joinSep lines "\n")

/-! ## 3. Structured Literature Reference Attribute (`@[lit_ref]`, `add_to_lit_ref`, `#lit_refs?`)

Modeled on `StacksCore/Tactic/EgaSgaAttribute.lean` and extended to cover both
algebraic/homological sources (`STACKS`, `EGA`, `SGA`) and PhysProof's canonical
physics/information sources (`YM`, `GJ`, `OS`, `SW`, `ITFROMBIT`, `AWARENESS`, `ELEPHANT`).
-/

/-- Canonical reference collections supported by `@[lit_ref]`. -/
inductive LitWork where
  | stacks
  | ega
  | sga
  | ym
  | gj
  | os
  | sw
  | itfrombit
  | awareness
  | elephant
  deriving BEq, Hashable, Inhabited, Repr

namespace LitWork

/-- Short canonical code for a `LitWork`. -/
def code : LitWork → String
  | .stacks => "STACKS"
  | .ega => "EGA"
  | .sga => "SGA"
  | .ym => "YM"
  | .gj => "GJ"
  | .os => "OS"
  | .sw => "SW"
  | .itfrombit => "ITFROMBIT"
  | .awareness => "AWARENESS"
  | .elephant => "ELEPHANT"

/-- Parse an identifier into a `LitWork`. -/
def parse (s : String) : Except String LitWork :=
  match (normalizeSpaces s).toUpper with
  | "STACKS" => .ok .stacks
  | "EGA" => .ok .ega
  | "SGA" => .ok .sga
  | "YM" => .ok .ym
  | "GJ" => .ok .gj
  | "OS" => .ok .os
  | "SW" => .ok .sw
  | "ITFROMBIT" => .ok .itfrombit
  | "AWARENESS" => .ok .awareness
  | "ELEPHANT" => .ok .elephant
  | other => .error
      s!"unknown work '{other}' (expected STACKS, EGA, SGA, YM, GJ, OS, SW, \
        ITFROMBIT, AWARENESS, or ELEPHANT)"

end LitWork

/-- A recorded structured literature reference on a declaration. -/
structure LitRef where
  /-- The declaration realizing the reference. -/
  declName : Name
  /-- The canonical work (`STACKS`, `EGA`, `SGA`, `YM`, `GJ`, `OS`, `SW`, ...). -/
  work : LitWork
  /-- The validated locator string (e.g. `"09UV"`, `"IV 5.8.6"`, `"4 IV 4.9.4"`). -/
  locator : String
  /-- Short clause marker (at most `maxCommentLength` characters). -/
  comment : String
  deriving BEq, Hashable, Inhabited, Repr

/-- Persistent environment extension storing every `@[lit_ref]` citation. -/
initialize litRefExt : SimplePersistentEnvExtension LitRef (Array (Array LitRef)) ←
  registerSimplePersistentEnvExtension {
    addImportedFn := fun refs => refs
    addEntryFn := fun refs _ => refs
  }

/-- All `@[lit_ref]` citations visible in `env`, imported modules included. -/
def allLitRefs (env : Environment) : Array LitRef :=
  let state := PersistentEnvExtension.getState litRefExt env
  state.2.flatten ++ state.1.toArray.reverse

/-- `@[lit_ref]` citations registered in the current module. -/
def localLitRefs (env : Environment) : Array LitRef :=
  (PersistentEnvExtension.getState litRefExt env).1.toArray.reverse

/-- A printed dotted number: at least two dot-separated components of digits, e.g. `5.8.6`. -/
def isDottedNumber (s : String) : Bool :=
  let parts := s.splitOn "."
  parts.length ≥ 2 && parts.all (fun p => !p.isEmpty && p.all Char.isDigit)

/-- The installment of EGA in which section `sec` of volume `vol` is printed
(ported from `StacksCore/Tactic/EgaSgaAttribute.lean`). -/
def egaPart (vol : String) (sec : Nat) : Option String :=
  match vol with
  | "0" =>
    if sec ≤ 7 then some "0_I (in EGA I)"
    else if sec ≤ 13 then some "0_III (in EGA III₁)"
    else if sec ≤ 23 then some "0_IV (in EGA IV₁)" else none
  | "I" => if 1 ≤ sec ∧ sec ≤ 10 then some "I" else none
  | "II" => if 1 ≤ sec ∧ sec ≤ 8 then some "II" else none
  | "III" =>
    if 1 ≤ sec ∧ sec ≤ 5 then some "III₁"
    else if sec ≤ 7 then some "III₂" else none
  | "IV" =>
    if sec = 1 then some "IV₁"
    else if 2 ≤ sec ∧ sec ≤ 7 then some "IV₂"
    else if sec ≤ 15 then some "IV₃"
    else if sec ≤ 21 then some "IV₄" else none
  | _ => none

/-- Validate an EGA reference `"VOL NUMBER"` and return its rendered form (validation only;
nothing is written to docstrings). -/
def parseEgaLocator (ref : String) : Except String String := do
  let [vol, num] := (ref.splitOn " ").filter (· ≠ "") |
    throw s!"expected \"VOLUME NUMBER\", e.g. \"IV 5.8.6\", got \"{ref}\""
  unless isDottedNumber num do throw s!"\"{num}\" is not a printed number such as 5.8.6"
  let sec := ((num.splitOn ".").headD "0").toNat!
  let some part := egaPart vol sec |
    throw s!"EGA {vol} has no section {sec} (volumes: 0, I, II, III, IV)"
  return s!"EGA {part}, §{sec}, ({num})"

/-- SGA volumes (`StacksCore/Tactic/EgaSgaAttribute.lean`). -/
def sgaVolumes : List String := ["1", "2", "3", "4", "4½", "5", "6", "7"]

/-- An SGA exposé numeral (`0` or Roman numeral with optional suffix). -/
def isExposé (s : String) : Bool :=
  s == "0" || (!s.isEmpty && (s.front ∈ ['I', 'V', 'X']) && s.all Char.isAlpha)

/-- An SGA printed number: dot-separated components of letters/digits/parentheses containing
at least one digit. -/
def isSgaNumber (s : String) : Bool :=
  let parts := s.splitOn "."
  let allowed (c : Char) : Bool := c.isAlphanum || c == '(' || c == ')'
  parts.all (fun p => !p.isEmpty && p.all allowed) && s.any Char.isDigit

/-- Validate an SGA reference `"VOL EXPOSÉ NUMBER"` and return its rendered form (validation only;
nothing is written to docstrings). -/
def parseSgaLocator (ref : String) : Except String String := do
  let [vol, exp, num] := (ref.splitOn " ").filter (· ≠ "") |
    throw s!"expected \"VOLUME EXPOSÉ NUMBER\", e.g. \"4 IV 4.9.4\", got \"{ref}\""
  unless vol ∈ sgaVolumes do throw s!"SGA has no volume {vol} (volumes: {sgaVolumes})"
  unless vol == "4½" || isExposé exp do throw s!"\"{exp}\" is not an exposé numeral"
  unless isSgaNumber num do throw s!"\"{num}\" is not a printed number such as 4.9.4"
  let exposé := if vol == "4½" then exp.replace "_" " " else s!"Exp. {exp}"
  return s!"SGA {vol}, {exposé}, ({num})"

/-- Validate a general section/clause locator (non-empty alphanumeric/punctuation token). -/
def validateSectionLocator (workName ref : String) : Except String String := do
  let cleaned := normalizeSpaces ref
  if cleaned.isEmpty then
    throw s!"{workName} locator must not be empty"
  unless cleaned.any (fun c => c.isAlphanum) do
    throw s!"{workName} locator '{ref}' must contain an alphanumeric identifier"
  return s!"{workName} §{cleaned}"

/-- Validate a 4-character Columbia Stacks Project tag locator (e.g., `"09UV"`). -/
def validateStacksLocator (raw : String) : Except String String := do
  let t := raw.toUpper
  if t.length != 4 then
    throw s!"Stacks Project locator must have 4 characters, got '{raw}'"
  unless t.all (fun c => c.isUpper || c.isDigit) do
    throw s!"Stacks Project locator must be alphanumeric, got '{raw}'"
  return t

/-- Validate a `(work, locator)` pair and return its rendered form (validation only). -/
def renderLitLocator (work : LitWork) (locator : String) : Except String String := do
  match work with
  | .stacks =>
    let tag ← validateStacksLocator locator
    return s!"[Stacks Project, Tag {tag}](https://stacks.math.columbia.edu/tag/{tag})"
  | .ega => parseEgaLocator locator
  | .sga => parseSgaLocator locator
  | .ym => validateSectionLocator "Jaffe–Witten Yang–Mills" locator
  | .gj => validateSectionLocator "Glimm–Jaffe" locator
  | .os => validateSectionLocator "Osterwalder–Schrader" locator
  | .sw => validateSectionLocator "Streater–Wightman" locator
  | .itfrombit => validateSectionLocator "It from Bit" locator
  | .awareness => validateSectionLocator "AWARENESS" locator
  | .elephant => validateSectionLocator "In-Verse Elephant" locator

/-- Validate and record a structured literature reference on `decl`. -/
def addLitRef (decl : Name) (workRaw locator comment : String) : CoreM Unit := do
  let work ← match LitWork.parse workRaw with
    | .ok w => pure w
    | .error e => throwError e
  let normLoc := match work with
    | .stacks => (normalizeSpaces locator.trimAscii.toString).toUpper
    | _ => normalizeSpaces locator
  match renderLitLocator work normLoc with
  | .ok _ => pure ()
  | .error e => throwError e
  validateCommentLength comment
  let env ← getEnv
  if (allLitRefs env).any (fun r =>
      r.declName == decl && r.work == work && r.locator == normLoc) then
    logWarning m!"'{decl}' already carries this {work.code} reference; skipping duplicate."
  else
    modifyEnv (litRefExt.addEntry · { declName := decl, work, locator := normLoc, comment })

/-- `@[lit_ref STACKS "09UV" "shrinking lemma"]` or `@[lit_ref EGA "IV 5.8.6" "(ii)"]`:
record a structured literature reference on a declaration. -/
syntax (name := litRefAttr) "lit_ref " ident ppSpace str (ppSpace str)? : attr

initialize
  registerBuiltinAttribute {
    name := `litRefAttr
    descr := "Record a structured literature citation on a declaration."
    add := fun decl stx kind => do
      unless kind == AttributeKind.global do throwError "this attribute must be global"
      let (workId, loc, comment) ← match stx with
        | `(attr| lit_ref $w:ident $r:str $[$c]?) =>
          pure (w.getId.toString, r.getString, (c.map (·.getString)).getD "")
        | _ => throwUnsupportedSyntax
      addLitRef decl workId loc comment
    applicationTime := .beforeElaboration
  }

/-- `add_to_lit_ref STACKS "005N" "tube lemma" generalized_tube_lemma` attaches a structured
literature reference to an existing declaration. -/
syntax (name := addToLitRef)
  "add_to_lit_ref " ident ppSpace str (ppSpace str)? ppSpace ident : command

/-- Elaborator for `add_to_lit_ref`. -/
@[command_elab addToLitRef]
def elabAddToLitRef : CommandElab := fun stx => do
  let (workId, loc, comment, declStx) ← match stx with
    | `(command| add_to_lit_ref $w:ident $r:str $[$c]? $d:ident) =>
      pure (w.getId.toString, r.getString, (c.map (·.getString)).getD "", d)
    | _ => throwUnsupportedSyntax
  let decl ← liftCoreM <| realizeGlobalConstNoOverloadWithInfo declStx
  liftCoreM <| addLitRef decl workId loc comment

/-- `#lit_refs?` lists the structured literature references introduced in the current file. -/
elab "#lit_refs?" : command => do
  let refs := localLitRefs (← getEnv)
  let lines := refs.toList.map fun r =>
    m!"{r.work.code} {r.locator}{commentSuffix r.comment}: {r.declName}"
  logInfo (MessageData.joinSep lines "\n")

-- Two-sided compile-time unit tests for tag, tier, and literature locator parsers
#guard (validateTagString "pp-09uv").toOption == some "PP-09UV"
#guard (validateTagString "PP-YM01").toOption == some "PP-YM01"
#guard (validateTagString "09UV").isOk == false
#guard (validateTagString "PP-09U").isOk == false
#guard (validateTagString "PP-09UVX").isOk == false
#guard (validateTagString "PP-09_V").isOk == false
#guard (Tier.parse "kernel_pure").toOption == some .kernelPure
#guard (Tier.parse "kernel-pure").toOption == some .kernelPure
#guard (Tier.parse "FRONTIER").toOption == some .frontier
#guard (Tier.parse "core").isOk == false
#guard (Tier.parse "unknown").isOk == false
#guard (renderLitLocator .ega "IV 5.8.6").toOption == some "EGA IV₂, §5, (5.8.6)"
#guard (renderLitLocator .sga "4 IV 4.9.4").toOption == some "SGA 4, Exp. IV, (4.9.4)"
#guard (renderLitLocator .ega "IV 99.1").isOk == false
#guard (renderLitLocator .stacks "09uv").toOption ==
  some "[Stacks Project, Tag 09UV](https://stacks.math.columbia.edu/tag/09UV)"

-- Negative compile-time test: `addTier` with `kernel_pure` rejects non-standard axioms
run_elab do
  let extra ← nonStandardAxioms ``sorryAx
  unless extra == [``sorryAx] do
    throwError m!"Expected nonStandardAxioms ``sorryAx == [``sorryAx], got {extra}"
  let rejected ← try
    addTier ``sorryAx "kernel_pure" "negative test" true
    pure false
  catch _ =>
    pure true
  unless rejected do
    throwError "Expected @[phys_tier kernel_pure] to reject sorryAx"

end PhysProof.Tag
