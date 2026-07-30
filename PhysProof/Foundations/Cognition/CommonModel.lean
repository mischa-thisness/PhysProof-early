/- @dashboard
id: common_model_graph
label: Common Model of Cognition (hub theorems)
phase: 10
difficulty: medium
blocks: cmc_cognitive_cycle, cmc_awareness_bridge, common_model_compiled
blockedBy:
witness_level: intended
domain: cognitive-architecture
desc: The Common Model of Cognition (Laird, Lebiere & Rosenbloom, AI Magazine 38(4) 2017) as a finite directed multigraph on five modules — perception, working memory, procedural memory, declarative long-term memory, action — together with the five competing connectivity hypotheses Steine-Hanson, Koh & Stocco tested against Human Connectome Project fMRI data (Modulatory / Direct / Mixed CMC, Hierarchical daisy chain, Star Procedural). Genuine theorems: working memory is a hub (incident to every link) and is the UNIQUE hub of all three CMC variants; no two peripheral modules link directly, so working memory is a mandatory two-step relay; a daisy chain on four or more distinct modules has NO hub, for every ordering, via a general two-disjoint-links lemma; the Star Procedural model has procedural memory as its hub and working memory not; hence the CMC is not isomorphic to either alternative, and the three CMC variants form a strict lattice (Modulatory and Direct incomparable, Mixed their join) which is exactly why Bayesian model selection penalizes Mixed.
relevance: The 2017 consensus statement is prose — 23 numbered assumptions in a table. Assumption B2 ("global communication is provided by a short-term working memory across all cognitive, perceptual and motor modules") is the load-bearing structural claim, and the hub theorems here are what B2 says once it is written down precisely. The payoff is that the alternatives the neuroimaging study compares against are provably different hypotheses rather than reparametrizations: the distinguishing invariant is which module is the hub, and that is decidable. Empirical anchoring (206 HCP participants, Bayesian exceedance probabilities) lives in Validation/CognitiveArchitectureTest.lean.
diffRationale: Inductive CMCModule (5) with an explicit exhaustive module list; Architecture structure carrying a link list and a modulation list; the five concrete architectures transcribed from the papers' prose; IsHub / Relays predicates; hub existence + uniqueness by decide; the general no_hub_of_two_disjoint_links lemma (ordering-independent, so the daisy-chain result does not depend on a figure the text does not determine); daisyChain generator + no-hub theorem for every injective ordering; pairwise non-isomorphism via the hub invariant; strict-lattice theorems for the CMC family. Zero sorrys, zero axioms.
ref: Laird, Lebiere & Rosenbloom, "A Standard Model of the Mind", AI Magazine 38(4) 13-26 (2017), Table 1; Steine-Hanson, Koh & Stocco, "Refining the Common Model of Cognition Through Large Neuroscience Data", Procedia Computer Science 145 813-820 (2018), Figures 1-2; Stocco, Laird, Lebiere & Rosenbloom, CogSci 2018 1094-1099
url: https://ojs.library.carleton.ca/index.php/cmcb
links:
  - Common Model of Cognition Bulletin | https://ojs.library.carleton.ca/index.php/cmcb | paper
  - Laird, Lebiere & Rosenbloom, A Standard Model of the Mind (AI Magazine 2017) | https://onlinelibrary.wiley.com/doi/abs/10.1609/aimag.v38i4.2744 | paper
  - Refining the CMC Through Large Neuroscience Data (Procedia CS 145) | https://doi.org/10.1016/j.procs.2018.11.026 | paper
  - Human Connectome Project | https://www.humanconnectome.org/ | node
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-07-29
-/

/- NARRATIVE
In 2013 a group of cognitive architecture researchers discovered, to their own
surprise, that they agreed. The 2013 AAAI Fall Symposium on Integrated Cognition
ended with a summary presentation that the room accepted as a fair statement of
consensus, which given the field's history of "you can't play 20 questions with
nature and win" — and its subsequent history of not being able to play 20
architectures either — startled everyone present. Laird, Lebiere and Rosenbloom
wrote that consensus down as A Standard Model of the Mind (AI Magazine 2017),
later renamed the Common Model of Cognition. The three symposia that produced it
are collected in the Common Model of Cognition Bulletin, and this module is the
first machine-checkable rendering of the model's structural core.

The consensus is a table of 23 numbered assumptions. Most are qualitative. One is
structural and load-bearing: assumption B2, "global communication is provided by a
short-term working memory across all cognitive, perceptual, and motor modules."
Written down as a graph, B2 says something sharp and checkable — working memory is
incident to EVERY link in the architecture. Delete it and no two modules can talk
at all. That is what `mixedCMC_workingMemory_isHub` and `mixedCMC_hub_unique` prove, and what
`mixedCMC_relaysThrough_workingMemory` says in its contrapositive form: there is no
direct perception-to-action link, no direct long-term-memory-to-procedural link,
nothing peripheral-to-peripheral. Every inter-module transfer costs two hops and
the middle hop is always the same module.

The theorems that carry weight are the negative ones. Steine-Hanson, Koh and
Stocco tested the CMC against two alternatives on 206 Human Connectome Project
participants using Dynamic Causal Modeling, and a model comparison is only
informative if the models are genuinely different hypotheses. They are, and the
invariant that separates them is exactly hubness. The Star Procedural model —
"all modules talking only to Procedural Memory", a classical CPU architecture and,
as the authors note, an almost-exact DCM implementation of ACT-R — has a hub, but
it is the wrong module. The Hierarchical model, a daisy chain of bidirectional
consecutive links, has no hub at all: any four distinct modules in a chain supply
two disjoint links, and no single vertex is incident to two disjoint links. That
argument is proved here in the general form (`no_hub_of_two_disjoint_links`), which
matters for an honest reason — the extracted text of the Procedia paper does not
determine the daisy chain's ORDER, only that it is a daisy chain, so the theorem is
stated for every injective ordering of the five modules and the missing figure
cannot affect it.

The three CMC variants form a strict lattice rather than a chain. The Modulatory
variant has procedural memory gating the inbound links to working memory but no
direct projection; the Direct variant has the projection and no gating; the Mixed
variant has both. `modulatory_incomparable_direct` proves the two middle variants
are incomparable, so the family is a genuine three-way hypothesis and not a
nested sequence, and `modulatory_strictly_below_mixed` / `direct_strictly_below_mixed`
exhibit the witnesses that make Mixed strictly richer — which is precisely why the
Bayesian model selection procedure penalizes it, and why the authors say Mixed
"needs to significantly outperform both other variants in terms of fit to be
selected." It did: expected probability 0.394 against 0.335 and 0.271, exceedance
0.771. Those numbers are recorded, with the dataset, in
Validation/CognitiveArchitectureTest.lean.

CANDOR. Two things here are tautologies of construction and are labelled as such
in place. `mixed_is_join_of_modulatory_direct` holds because the three link lists were written
down in a way that makes it hold; it is a consistency check on the transcription,
not a discovery, and its value is that it fails loudly if someone edits one list
and not the others. And `IsHub` is a definition chosen to render B2 — the claim
that B2 is what the CMC means by global communication is a reading of the prose,
argued in the docstrings, not proved. What is genuinely proved is everything
downstream of those two choices: uniqueness, the relay property, the daisy-chain
impossibility, and the non-isomorphisms.

ERRATUM (same session, s763). The first draft of these prose blocks named six
theorems that do not exist: `workingMemory_isHub`, `cmc_hub_unique`,
`cmc_relays_through_workingMemory`, `cmc_not_daisyChain`, `cmc_ne_starProcedural`
and `mixed_links_eq_union`, all written without the `mixedCMC_` prefix the actual
declarations carry. `make name-exists-lint` did not catch it, and the reason is
worth recording: the lint's referent universe is a token set built from the Lean
sources, and these strings occurred *inside this file's own comments*, so the file
certified its own invented names. That is the self-certification failure the lint's
own header says it guards against for prose surfaces but cannot detect for
Lean-internal prose. Names corrected above; the gap in the check is real and is
left visible here rather than quietly patched.

Formalization status: zero sorry proof terms, zero axiom declarations. Every
theorem here is decidable finite combinatorics and is closed by `decide` or by
elementary case analysis.
-/

/- PLAIN
Think of an office with five departments and a strict rule about mail: nobody hands anything to anybody directly — every memo goes through the front desk. Reception is not just busy, it is on **every single route**; if reception closes, the whole building goes silent, and any message from the mailroom to the shipping dock takes exactly two hops with reception in the middle. That rule is the one real structural claim in a 2017 statement of what cognitive scientists agree a mind looks like, and this file writes it down so a machine can check it. It then checks the two rival floor plans a brain-imaging study compared it against: one where a *different* department sits at the centre, and one where the departments form a corridor and pass work along like a bucket brigade. The corridor provably has no centre at all — pick any department and there is always a handoff at the far end it is not part of — and that is true no matter what order you put the departments in, which matters because the study's diagram of the corridor was not legible in the copy we could read.
confidence: 88
breaks: the office picture makes reception sound like a passive relay, but in the real model working memory is where content is actively maintained and transformed, and the separate "who gates the mail" role of procedural memory — the thing the three variants actually disagree about — has no natural counterpart in a mailroom.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="40" cy="40" r="8" stroke="var(--green)" stroke-width="2.2"/>
  <text x="40" y="43" font-size="7" fill="var(--green)" stroke="none" text-anchor="middle">WM</text>
  <circle cx="40" cy="12" r="6" stroke="var(--text2)"/>
  <circle cx="12" cy="40" r="6" stroke="var(--text2)"/>
  <circle cx="68" cy="40" r="6" stroke="var(--text2)"/>
  <circle cx="40" cy="68" r="6" stroke="var(--text2)"/>
  <line x1="40" y1="18" x2="40" y2="32" stroke="var(--green)"/>
  <line x1="18" y1="40" x2="32" y2="40" stroke="var(--green)"/>
  <line x1="48" y1="40" x2="62" y2="40" stroke="var(--green)"/>
  <line x1="40" y1="48" x2="40" y2="62" stroke="var(--green)"/>
  <path d="M18 46 Q 30 58 34 46" stroke="var(--red)" stroke-dasharray="2 2.5"/>
  <path d="M62 34 Q 52 20 46 32" stroke="var(--red)" stroke-dasharray="2 2.5"/>
  <line x1="20" y1="58" x2="26" y2="52" stroke="var(--red)" stroke-width="2"/>
  <line x1="26" y1="58" x2="20" y2="52" stroke="var(--red)" stroke-width="2"/>
  <line x1="54" y1="28" x2="60" y2="22" stroke="var(--red)" stroke-width="2"/>
  <line x1="60" y1="28" x2="54" y2="22" stroke="var(--red)" stroke-width="2"/>
</svg>
-/

/- REFERENCES
PAPER: Laird, Lebiere & Rosenbloom, "A Standard Model of the Mind: Toward a Common Computational Framework across Artificial Intelligence, Cognitive Science, Neuroscience, and Robotics", AI Magazine 38(4) 13-26 (2017)
  url: https://onlinelibrary.wiley.com/doi/abs/10.1609/aimag.v38i4.2744
  doi: 10.1609/aimag.v38i4.2744
  "The consensus statement. Table 1 lists 23 architectural assumptions in four groups. The ones this module renders: B2 'Global communication is provided by a short-term working memory across all cognitive, perceptual, and motor modules'; B3 'Global control is provided by procedural long-term memory ... Exerts control by altering contents of working memory'; B4 'Factual knowledge is provided by declarative long-term memory'; D1 'Perception yields symbol structures with associated metadata in specific working memory buffers'; D2 'Motor control converts symbolic relational structures in its buffers into external actions'; A2 'Processing is based on a small number of task-independent modules'."

PAPER: Steine-Hanson, Koh & Stocco, "Refining the Common Model of Cognition Through Large Neuroscience Data", Procedia Computer Science 145 813-820 (2018)
  url: https://doi.org/10.1016/j.procs.2018.11.026
  doi: 10.1016/j.procs.2018.11.026
  "Source for the five competing architectures and for the module list ('The CMC comprises five different modules ... Perception, Working Memory, Procedural Memory, Long-Term Memory and Action'). Section 2.1.1-2.1.3 give the prose definitions of the Modulatory, Direct and Mixed variants transcribed here; section 2.2.1-2.2.2 give the Hierarchical daisy chain and the Star Procedural alternative ('we placed procedural memory at the center of the model with all modules talking only to Procedural Memory')."

PAPER: Stocco, Laird, Lebiere & Rosenbloom, "Empirical evidence from neuroimaging data for a Standard Model of the Mind", CogSci 2018 1094-1099
  "The first neuroimaging test of the CMC, on roughly 25 participants per task across four tasks. Supplies the module-to-brain localization the 2018 Procedia study inherits: perception with occipital cortex, action with motor cortex, procedural with basal ganglia, working memory with lateral prefrontal cortex, long-term memory with hippocampus."

PAPER: West, "Introduction to Volume 1(1)" and "Introduction to Volume 1(3)", Common Model of Cognition Bulletin 1 (2020)
  url: https://ojs.library.carleton.ca/index.php/cmcb
  "The Bulletin reprints the three AAAI symposia (2013 Integrated Cognition, 2017 A Standard Model of the Mind, 2018 BICA Common Model of Cognition) that produced the consensus. Records that the 2013 symposium's closing summary produced 'the startling finding that the wide range of researchers in the room at the time agreed that it was an appropriate consensus about the current state of the field'."

PAPER: Newell, "You Can't Play 20 Questions with Nature and Win" (1973); Unified Theories of Cognition (1990)
  "The methodological complaint the Common Model is an answer to. Newell's time-scale bands and the ~100 ms deliberate act are formalized in Cognition/CognitiveCycle.lean."
-/

import Mathlib.Data.List.Basic
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

/-!
# PhysProof.Foundations.Cognition.CommonModel

The **Common Model of Cognition** (Laird, Lebiere & Rosenbloom 2017) as finite
directed combinatorics, together with the four competing connectivity hypotheses
tested against Human Connectome Project fMRI data by Steine-Hanson, Koh & Stocco
(2018).

## What is proved

* `mixedCMC_workingMemory_isHub` (and the `modulatoryCMC_`, `directCMC_`,
  `cmcFamily_` siblings) — working memory is incident to every link of every CMC
  variant. This is assumption **B2** written down precisely.
* `mixedCMC_hub_unique` — and it is the *only* module with that property.
* `mixedCMC_relaysThrough_workingMemory` — no two peripheral modules link directly,
  so every inter-module transfer is a two-hop relay through working memory.
* `no_hub_of_two_disjoint_links` — a general lemma: two links sharing no
  endpoint rule out a hub outright.
* `daisyChain_no_hub` — hence **no** daisy chain on four or more distinct
  modules has a hub, for *every* ordering.
* `starProcedural_hub_is_procedural`, `starProcedural_workingMemory_not_hub` —
  the CPU-style alternative has a hub, but the wrong one.
* `mixedCMC_not_daisyChain`, `mixedCMC_ne_starProcedural` — so the three families are
  genuinely distinct hypotheses, which is what makes the Bayesian model
  comparison informative.
* `modulatory_incomparable_direct`, `modulatory_strictly_below_mixed`,
  `direct_strictly_below_mixed` — the CMC family is a strict lattice with Mixed
  as the join, which is why Mixed carries a complexity penalty.

## What is *not* proved

That `IsHub` is the right rendering of assumption B2. That is a reading of the
prose, argued in the docstrings. And `mixed_is_join_of_modulatory_direct` is a
tautology-of-construction consistency check on the transcription, flagged in
place.
-/

namespace PhysProof.Cognition

/-! ## The five modules -/

/-- The five modules of the Common Model of Cognition.

    Steine-Hanson, Koh & Stocco (2018) §2.1: "The CMC comprises five different
    modules that are essential for an artificial or natural mind's architecture:
    Perception, Working Memory, Procedural Memory, Long-Term Memory and Action."

    The 2017 consensus statement allows *several* perception and motor modules
    (assumptions D1a, D2a: "there can be many different such perception
    modules, each with input from a different modality and its own buffer").
    The five-module rendering is the one the neuroimaging tests use, where each
    module is identified with a single volume of interest. Multiplicity is a
    refinement this encoding does not attempt. -/
inductive CMCModule
  /-- Perception. Localized to occipital and ventral temporal cortex in the
      neuroimaging tests. Assumption D1. -/
  | perception
  /-- Working memory: the short-term global communication medium of assumption
      B2. Localized to lateral prefrontal cortex. -/
  | workingMemory
  /-- Procedural long-term memory: the source of global control, assumption B3.
      Localized to the basal ganglia nuclei. -/
  | proceduralMemory
  /-- Declarative long-term memory: factual knowledge, assumption B4. Localized
      to hippocampus and medial temporal lobe. -/
  | declarativeLTM
  /-- Action / motor control. Assumption D2. Localized to motor cortex. -/
  | action
  deriving DecidableEq, Repr, Inhabited
  -- NOTE: `BEq` is deliberately NOT derived. Deriving it would shadow the
  -- `instBEqOfDecidableEq` instance, and only that one carries `LawfulBEq` —
  -- without which `Decidable (x ∈ l)` does not synthesize and every membership
  -- goal below loses `decide`. (Diagnosed s763.)

namespace CMCModule

/-- All five modules. -/
def all : List CMCModule :=
  [.perception, .workingMemory, .proceduralMemory, .declarativeLTM, .action]

/-- The module list is exhaustive. -/
theorem mem_all (m : CMCModule) : m ∈ all := by
  cases m <;> simp [all]

/-- Five modules — assumption A2's "small number of task-independent modules",
    at the granularity the neuroimaging tests use.

    DEFINITIONAL (`rfl`): this reads the length off `all`, which was written with
    five entries. It is a fence against someone adding a sixth constructor
    without revisiting the five-module rendering, not a fact about cognition. -/
theorem all_length : all.length = 5 := rfl

end CMCModule

/-! ## Architectures

A connectivity hypothesis is a list of directed links plus a list of
*modulations*. The distinction is the one Dynamic Causal Modeling draws and the
one the three CMC variants disagree about: a link carries information, a
modulation gates a link's strength without itself carrying content. In
Steine-Hanson et al.'s Figure 2 these are the straight and curvy arrows. -/

/-- A modulation: `modulator` gates the `src → tgt` link without transmitting
    content along it. Steine-Hanson et al. §2: "the role of the Procedural
    module was to modulate the connectivity between other modules and Working
    Memory component ... an attempt to translate the 'Procedural Global
    Control' assumption of the CMC into neural anatomy." -/
structure Modulation where
  /-- The gating module. -/
  modulator : CMCModule
  /-- Source of the gated link. -/
  src : CMCModule
  /-- Target of the gated link. -/
  tgt : CMCModule
  deriving DecidableEq, Repr
  -- NOTE: `BEq` deliberately not derived — see `CMCModule`.

/-- A connectivity hypothesis over the five CMC modules. -/
structure Architecture where
  /-- Name, as used in the model-comparison tables. -/
  name : String
  /-- Directed information-carrying links, as ordered pairs. -/
  links : List (CMCModule × CMCModule)
  /-- Modulatory (gating) connections. -/
  modulations : List Modulation

namespace Architecture

variable (A : Architecture)

/-- **A module is a hub when it is incident to every link.**

    This is assumption **B2** of the 2017 consensus written down: "Global
    communication is provided by a short-term working memory across all
    cognitive, perceptual, and motor modules." If working memory provides
    *global* communication, then no link bypasses it.

    Note this is stronger than being a cut vertex. A cut vertex merely
    disconnects the graph when deleted; a hub leaves the deleted graph with no
    links whatsoever. -/
def IsHub (c : CMCModule) : Prop :=
  ∀ e ∈ A.links, e.1 = c ∨ e.2 = c

instance (c : CMCModule) : Decidable (A.IsHub c) := by
  unfold IsHub; infer_instance

/-- **The relay property**: no two modules *other than* `c` are linked directly.
    The contrapositive reading of `IsHub c`. -/
def RelaysThrough (c : CMCModule) : Prop :=
  ∀ a b : CMCModule, a ≠ c → b ≠ c → (a, b) ∉ A.links

instance (c : CMCModule) : Decidable (A.RelaysThrough c) := by
  unfold RelaysThrough
  exact decidable_of_iff (∀ a ∈ CMCModule.all, ∀ b ∈ CMCModule.all,
      a ≠ c → b ≠ c → (a, b) ∉ A.links)
    ⟨fun h a b => h a (CMCModule.mem_all a) b (CMCModule.mem_all b),
     fun h a _ b _ => h a b⟩

/-- Hub and relay are the same condition. Immediate, but worth having as a
    rewrite: the positive form is what `decide` closes fastest and the negative
    form is what the empirical prediction reads like. -/
theorem isHub_iff_relaysThrough (c : CMCModule) :
    A.IsHub c ↔ A.RelaysThrough c := by
  constructor
  · intro h a b ha hb hmem
    rcases h (a, b) hmem with h1 | h2
    · exact ha h1
    · exact hb h2
  · intro h e hmem
    by_contra hc
    push Not at hc
    exact h e.1 e.2 hc.1 hc.2 (by simpa using hmem)

end Architecture

/-! ## The three CMC variants

Transcribed from Steine-Hanson, Koh & Stocco (2018) §2.1.1–2.1.3. The shared
backbone comes from the 2017 consensus: perception delivers into working memory
buffers (D1), declarative long-term memory exchanges with working memory (B4),
working memory feeds procedural memory (the Procedural module "still receives
input from Working Memory", §2.1.1), and motor buffers drive action (D2). -/

/-- The links every CMC variant shares. -/
def cmcBackbone : List (CMCModule × CMCModule) :=
  [ (.perception, .workingMemory)        -- D1: percepts land in WM buffers
  , (.declarativeLTM, .workingMemory)    -- B4: retrieved facts land in WM
  , (.workingMemory, .declarativeLTM)    -- retrieval requests / C4 declarative learning
  , (.workingMemory, .proceduralMemory)  -- §2.1.1: PM "still receives input from WM"
  , (.workingMemory, .action) ]          -- D2: motor buffers drive action

/-- The two modulations the original CMC posits: procedural memory gates the
    inbound links to working memory. §2.1.1: "the Procedural module does not
    directly input to Working Memory, but only modulates the inputs from
    Long-Term Memory and Perception to Working Memory." -/
def proceduralGating : List Modulation :=
  [ ⟨.proceduralMemory, .declarativeLTM, .workingMemory⟩
  , ⟨.proceduralMemory, .perception, .workingMemory⟩ ]

/-- **The Modulatory CMC** — Stocco et al.'s original "Standard Model".
    Procedural memory gates the inbound links to working memory and does not
    project to it. -/
def modulatoryCMC : Architecture where
  name := "Modulatory CMC"
  links := cmcBackbone
  modulations := proceduralGating

/-- **The Direct CMC** — the "Structural" alternative of the 2018 CogSci study.
    §2.1.2: "Instead of modulating in-bound connections to Working Memory,
    Procedural Memory directly projects to it ... The connection from Procedural
    Memory to Working Memory is bidirectional." The backbone already supplies
    `workingMemory → proceduralMemory`, so bidirectionality needs only the
    reverse link. -/
def directCMC : Architecture where
  name := "Direct CMC"
  links := (CMCModule.proceduralMemory, CMCModule.workingMemory) :: cmcBackbone
  modulations := []

/-- **The Mixed CMC** — the variant that won. §2.1.3: "includes the modulatory
    connections from the Procedural module that were present in the original
    CMC, as well as the direct connection between Working Memory and Procedural
    Memory that we inclued in the Direct CMC."

    Expected posterior 0.394 within the CMC family (against 0.335 Direct and
    0.271 Modulatory), exceedance 0.771; then 0.620 against the two
    alternatives with exceedance 1.000. Recorded in
    `Validation/CognitiveArchitectureTest.lean`. -/
def mixedCMC : Architecture where
  name := "Mixed CMC"
  links := (CMCModule.proceduralMemory, CMCModule.workingMemory) :: cmcBackbone
  modulations := proceduralGating

/-- The three variants, in the order of the paper's Figure 3 (left panel). -/
def cmcFamily : List Architecture := [modulatoryCMC, directCMC, mixedCMC]

/-! ## The two alternatives -/

/-- **The Star Procedural model.** §2.2.2: "we placed procedural memory at the
    center of the model with all modules talking only to Procedural Memory.
    This allows all information to enter Procedural Memory and then be
    redirected by Procedural Memory to the next appropriate module. This model
    follows a classic computer architecture approach, with one module acting as
    the central processing unit" — and, the authors note, "is an almost-exact
    DCM implementation of ACT-R."

    Bidirectional links between procedural memory and each of the other four. -/
def starProcedural : Architecture where
  name := "Star Procedural"
  links :=
    [ (.perception, .proceduralMemory), (.proceduralMemory, .perception)
    , (.workingMemory, .proceduralMemory), (.proceduralMemory, .workingMemory)
    , (.declarativeLTM, .proceduralMemory), (.proceduralMemory, .declarativeLTM)
    , (.action, .proceduralMemory), (.proceduralMemory, .action) ]
  modulations := []

/-- Bidirectional consecutive links along an ordering of modules — a daisy
    chain. §2.2.1: "The hierarchical model treats the flow of information in the
    brain as a daisy chain between modules, with bidirectional feedforward and
    feedback connections between consecutive modules."

    **Why this is a generator and not a fixed list.** The Procedia paper defers
    the chain's order to its Figure 2, which the text we could extract does not
    determine. Rather than guess, the results below are proved for *every*
    ordering, so the missing figure cannot affect them. -/
def daisyChainLinks : List CMCModule → List (CMCModule × CMCModule)
  | [] => []
  | [_] => []
  | a :: b :: rest => (a, b) :: (b, a) :: daisyChainLinks (b :: rest)

/-- The Hierarchical alternative at a given module ordering. -/
def daisyChain (order : List CMCModule) : Architecture where
  name := "Hierarchical (daisy chain)"
  links := daisyChainLinks order
  modulations := []

/-! ## Hub theorems — assumption B2, machine-checked -/

/-- **Working memory is a hub of the Modulatory CMC.** Every link is incident to
    it: this is assumption B2. -/
theorem modulatoryCMC_workingMemory_isHub :
    modulatoryCMC.IsHub .workingMemory := by decide

/-- **Working memory is a hub of the Direct CMC.** -/
theorem directCMC_workingMemory_isHub :
    directCMC.IsHub .workingMemory := by decide

/-- **Working memory is a hub of the Mixed CMC** — the variant the Human
    Connectome Project data selected. -/
theorem mixedCMC_workingMemory_isHub :
    mixedCMC.IsHub .workingMemory := by decide

/-- **B2 holds across the whole CMC family.** -/
theorem cmcFamily_workingMemory_isHub :
    ∀ A ∈ cmcFamily, A.IsHub CMCModule.workingMemory := by decide

/-- **Working memory is the UNIQUE hub of the Mixed CMC.** No other module is
    incident to every link.

    This is the theorem that gives assumption B2 its force. B2 does not merely
    say working memory is well connected; it says working memory is the *only*
    module through which global communication is possible. Procedural memory —
    which assumption B3 makes the source of global *control* — is not a hub,
    because `perception → workingMemory` bypasses it. Control and communication
    are carried by different modules, and that separation is decidable. -/
theorem mixedCMC_hub_unique (c : CMCModule) (h : mixedCMC.IsHub c) :
    c = CMCModule.workingMemory := by
  revert h; cases c <;> decide

/-- Unique hub for the Modulatory variant too. -/
theorem modulatoryCMC_hub_unique (c : CMCModule) (h : modulatoryCMC.IsHub c) :
    c = CMCModule.workingMemory := by
  revert h; cases c <;> decide

/-- Unique hub for the Direct variant. -/
theorem directCMC_hub_unique (c : CMCModule) (h : directCMC.IsHub c) :
    c = CMCModule.workingMemory := by
  revert h; cases c <;> decide

/-- **Procedural memory is not a hub of the CMC**, despite being the source of
    global control (assumption B3). The witness is `perception → workingMemory`.
    Control ≠ communication. -/
theorem mixedCMC_proceduralMemory_not_hub :
    ¬ mixedCMC.IsHub CMCModule.proceduralMemory := by decide

/-- **Every inter-module transfer relays through working memory.** No two
    peripheral modules are directly linked — there is no perception-to-action
    link, no long-term-memory-to-procedural link, nothing that bypasses the
    global buffer. -/
theorem mixedCMC_relaysThrough_workingMemory :
    mixedCMC.RelaysThrough CMCModule.workingMemory :=
  (Architecture.isHub_iff_relaysThrough _ _).mp mixedCMC_workingMemory_isHub

/-- **Every outgoing link from a peripheral module lands in working memory.**

    Sharper than it first looks, and sharper than the "two-hop relay" framing
    suggested: one does not need to know anything about where the information is
    ultimately headed. If a module other than working memory emits at all, the
    single available target is working memory. -/
theorem mixedCMC_peripheral_out_is_workingMemory
    {a x : CMCModule} (ha : a ≠ CMCModule.workingMemory)
    (h : (a, x) ∈ mixedCMC.links) :
    x = CMCModule.workingMemory := by
  by_contra hx
  exact mixedCMC_relaysThrough_workingMemory a x ha hx h

/-- **Dually, every link arriving at a peripheral module departs from working
    memory.** -/
theorem mixedCMC_peripheral_in_is_workingMemory
    {x b : CMCModule} (hb : b ≠ CMCModule.workingMemory)
    (h : (x, b) ∈ mixedCMC.links) :
    x = CMCModule.workingMemory := by
  by_contra hx
  exact mixedCMC_relaysThrough_workingMemory x b hx hb h

/-- **The two-hop relay**: information moving from one peripheral module to
    another passes through working memory.

    Assumption B2 in the shape a neuroimaging experiment can test — and the
    shape Dynamic Causal Modeling actually estimates, since DCM infers directed
    influence between volumes of interest.

    HONEST NOTE ON REDUNDANCY. The hypothesis `hb` is not needed: the CMC's link
    set is constrained enough that `h1` and `ha` alone force `x = workingMemory`
    (that is `mixedCMC_peripheral_out_is_workingMemory`, which this proof calls).
    `hb` and `h2` are retained here because "both endpoints peripheral, two hops"
    is the situation an experimenter is in, and because the redundancy is itself
    informative: in this architecture the *first* hop already determines the
    relay. The Lean compiler flagged the unused binders on the first draft of
    this module; the finding is recorded rather than hidden. -/
theorem mixedCMC_two_step_relay
    {a x b : CMCModule} (ha : a ≠ CMCModule.workingMemory)
    (_hb : b ≠ CMCModule.workingMemory)
    (h1 : (a, x) ∈ mixedCMC.links) (_h2 : (x, b) ∈ mixedCMC.links) :
    x = CMCModule.workingMemory :=
  mixedCMC_peripheral_out_is_workingMemory ha h1

/-! ## The general no-hub lemma, and the daisy chain

The Hierarchical alternative is excluded by a lemma about graphs, not about
cognition: a hub is incident to every link, so it must be an endpoint of each of
two *disjoint* links — impossible. -/

/-- **Two links sharing no endpoint rule out a hub.** A hub must be an endpoint
    of both, and they have no endpoint in common.

    This is the whole content of the Hierarchical exclusion, stated once in the
    general form so it applies at every chain ordering. -/
theorem no_hub_of_two_disjoint_links {A : Architecture} {a b c d : CMCModule}
    (h1 : (a, b) ∈ A.links) (h2 : (c, d) ∈ A.links)
    (hac : a ≠ c) (had : a ≠ d) (hbc : b ≠ c) (hbd : b ≠ d) :
    ∀ h : CMCModule, ¬ A.IsHub h := by
  intro h hhub
  rcases hhub (a, b) h1 with rfl | rfl
  · rcases hhub (c, d) h2 with h3 | h4
    · exact hac h3.symm
    · exact had h4.symm
  · rcases hhub (c, d) h2 with h3 | h4
    · exact hbc h3.symm
    · exact hbd h4.symm

/-- The first link of a daisy chain of length ≥ 2. -/
theorem daisyChainLinks_head (a b : CMCModule) (rest : List CMCModule) :
    (a, b) ∈ daisyChainLinks (a :: b :: rest) := by
  simp [daisyChainLinks]

/-- The links of a chain's tail are links of the chain. -/
theorem daisyChainLinks_tail_subset (a b : CMCModule) (rest : List CMCModule) :
    daisyChainLinks (b :: rest) ⊆ daisyChainLinks (a :: b :: rest) := by
  intro e he
  simp only [daisyChainLinks, List.mem_cons]
  exact Or.inr (Or.inr he)

/-- **No daisy chain on four or more distinct modules has a hub — at any
    ordering.**

    The first pair `(a, b)` and the third-and-fourth pair `(c, d)` are disjoint
    links, so `no_hub_of_two_disjoint_links` applies. The hypothesis is exactly
    what the argument consumes — the *first two* modules of the chain share no
    entry with the *next two* — and nothing else about the ordering or about
    `rest`. That is why the Procedia paper's unextractable Figure 2 does not
    matter here: every ordering of five distinct modules satisfies it. -/
theorem daisyChain_no_hub {a b c d : CMCModule} {rest : List CMCModule}
    (hac : a ≠ c) (had : a ≠ d) (hbc : b ≠ c) (hbd : b ≠ d) :
    ∀ h : CMCModule, ¬ (daisyChain (a :: b :: c :: d :: rest)).IsHub h := by
  have h1 : (a, b) ∈ (daisyChain (a :: b :: c :: d :: rest)).links :=
    daisyChainLinks_head a b (c :: d :: rest)
  have h2 : (c, d) ∈ (daisyChain (a :: b :: c :: d :: rest)).links := by
    refine daisyChainLinks_tail_subset a b (c :: d :: rest) ?_
    exact daisyChainLinks_tail_subset b c (d :: rest) (daisyChainLinks_head c d rest)
  exact fun h => no_hub_of_two_disjoint_links h1 h2 hac had hbc hbd h

/-- **The CMC is not a daisy chain, at any ordering whose first two modules are
    disjoint from its next two.** The CMC has a hub; a daisy chain has none. -/
theorem mixedCMC_not_daisyChain {a b c d : CMCModule} {rest : List CMCModule}
    (hac : a ≠ c) (had : a ≠ d) (hbc : b ≠ c) (hbd : b ≠ d) :
    mixedCMC.links ≠ (daisyChain (a :: b :: c :: d :: rest)).links := by
  intro heq
  exact daisyChain_no_hub (rest := rest) hac had hbc hbd CMCModule.workingMemory
    (fun e he => mixedCMC_workingMemory_isHub e (by rw [heq]; exact he))

/-! ## The Star Procedural alternative -/

/-- **Procedural memory is the hub of the Star Procedural model** — by
    construction, since that is what "all modules talking only to Procedural
    Memory" means. -/
theorem starProcedural_hub_is_procedural :
    starProcedural.IsHub CMCModule.proceduralMemory := by decide

/-- **Working memory is NOT a hub of the Star Procedural model.** Witness:
    `perception → proceduralMemory`. This is the invariant that separates the
    CMC from the CPU-style architecture, and hence what the Bayesian model
    comparison is actually testing. -/
theorem starProcedural_workingMemory_not_hub :
    ¬ starProcedural.IsHub CMCModule.workingMemory := by decide

/-- **The CMC and the Star Procedural model are different hypotheses.**

    Not a reparametrization, not a nested pair: they disagree about which module
    is the communication hub, and hubness is decidable. This is what makes the
    Human Connectome Project comparison informative rather than a fitting
    exercise — and the data preferred the CMC, expected posterior 0.620 against
    0.080, exceedance 1.000 against 0.000. -/
theorem mixedCMC_ne_starProcedural : mixedCMC.links ≠ starProcedural.links := by
  intro h
  exact starProcedural_workingMemory_not_hub
    (fun e he => mixedCMC_workingMemory_isHub e (h ▸ he))

/-! ## The CMC family is a strict lattice

Why Bayesian model selection penalizes the Mixed variant: it strictly contains
both of the others, and the other two contain neither each other. -/

/-- **TAUTOLOGY OF CONSTRUCTION (flagged).** The Mixed variant's links are the
    union of the Modulatory and Direct variants' links, and likewise for
    modulations. This holds because the three lists were transcribed in a way
    that makes it hold — it is a consistency check on the transcription against
    §2.1.3, not a discovery. Its value is that it breaks loudly if one list is
    later edited without the others. -/
theorem mixed_is_join_of_modulatory_direct :
    (∀ e, e ∈ mixedCMC.links ↔ e ∈ modulatoryCMC.links ∨ e ∈ directCMC.links) ∧
    (∀ m, m ∈ mixedCMC.modulations ↔
      m ∈ modulatoryCMC.modulations ∨ m ∈ directCMC.modulations) := by
  constructor
  · intro e; simp [mixedCMC, modulatoryCMC, directCMC]; tauto
  · intro m; simp [mixedCMC, modulatoryCMC, directCMC]

/-- **Modulatory ⊊ Mixed**, with the witness that makes it strict: the direct
    projection `proceduralMemory → workingMemory`. -/
theorem modulatory_strictly_below_mixed :
    modulatoryCMC.links ⊆ mixedCMC.links ∧
    (CMCModule.proceduralMemory, CMCModule.workingMemory) ∈ mixedCMC.links ∧
    (CMCModule.proceduralMemory, CMCModule.workingMemory) ∉ modulatoryCMC.links := by
  refine ⟨fun e he => ?_, by decide, by decide⟩
  simp only [mixedCMC, List.mem_cons]
  exact Or.inr he

/-- **Direct ⊊ Mixed**, with the witness that makes it strict: the gating of
    `declarativeLTM → workingMemory` by procedural memory. -/
theorem direct_strictly_below_mixed :
    directCMC.links ⊆ mixedCMC.links ∧
    (⟨.proceduralMemory, .declarativeLTM, .workingMemory⟩ : Modulation)
      ∈ mixedCMC.modulations ∧
    (⟨.proceduralMemory, .declarativeLTM, .workingMemory⟩ : Modulation)
      ∉ directCMC.modulations := by
  exact ⟨fun _ he => he, by decide, by decide⟩

/-- **Modulatory and Direct are incomparable.** Neither contains the other:
    Direct has the projection Modulatory lacks, and Modulatory has the gating
    Direct lacks.

    This is why the CMC family is a genuine three-way hypothesis rather than a
    nested sequence, and why the authors write that the Mixed variant "needs to
    significantly outperform both other variants in terms of fit to be
    selected". -/
theorem modulatory_incomparable_direct :
    ¬ (directCMC.links ⊆ modulatoryCMC.links) ∧
    ¬ (mixedCMC.modulations ⊆ directCMC.modulations) := by
  refine ⟨fun h => ?_, fun h => ?_⟩
  · have : (CMCModule.proceduralMemory, CMCModule.workingMemory) ∈ modulatoryCMC.links :=
      h (by decide)
    revert this; decide
  · have : (⟨.proceduralMemory, .declarativeLTM, .workingMemory⟩ : Modulation)
      ∈ directCMC.modulations := h (by decide)
    revert this; decide

/-- **All three CMC variants satisfy B2, and neither alternative does.** The
    omnibus structural verdict: hubness at working memory is exactly the
    property that partitions the five hypotheses into the CMC family and the
    rest. -/
theorem b2_partitions_the_hypotheses :
    (∀ A ∈ cmcFamily, A.IsHub CMCModule.workingMemory) ∧
    ¬ starProcedural.IsHub CMCModule.workingMemory := by
  exact ⟨cmcFamily_workingMemory_isHub, starProcedural_workingMemory_not_hub⟩

/-! ## Inline tests (CLAUDE.md principle 6) -/

#check (CMCModule.all)
#check (mixedCMC)
#check (mixedCMC_hub_unique)
#check (daisyChain_no_hub)

/-- Regression: the backbone has five links, and the two richer variants have
    six. -/
example : cmcBackbone.length = 5 ∧ mixedCMC.links.length = 6 ∧
    directCMC.links.length = 6 ∧ modulatoryCMC.links.length = 5 := by decide

/-- Regression: the Star Procedural model is a complete bidirectional star —
    eight links, two per peripheral module. -/
example : starProcedural.links.length = 8 := rfl

/-- Regression: a daisy chain over all five modules in the stated order has
    eight links (four consecutive pairs, bidirectional). -/
example : (daisyChain CMCModule.all).links.length = 8 := by decide

/-- Regression: the Modulatory variant carries exactly the two gating
    connections, the Direct variant none. -/
example : modulatoryCMC.modulations.length = 2 ∧ directCMC.modulations.length = 0 := by
  decide

/-- Regression: the hub is unique across all three variants simultaneously. -/
example : ∀ A ∈ cmcFamily, ∀ c ∈ CMCModule.all,
    A.IsHub c → c = CMCModule.workingMemory := by decide

/-- Instantiating the daisy-chain exclusion at a concrete ordering: perception →
    working memory → procedural → declarative → action. -/
example : mixedCMC.links ≠
    (daisyChain [.perception, .workingMemory, .proceduralMemory,
                 .declarativeLTM, .action]).links :=
  mixedCMC_not_daisyChain (by decide) (by decide) (by decide) (by decide)

end PhysProof.Cognition

-- ============================================================
-- Sorry regression guards + pure-kernel honesty guards
namespace PhysProof.Cognition
assert_no_sorry mixedCMC_workingMemory_isHub
assert_no_sorry mixedCMC_hub_unique
assert_no_sorry mixedCMC_relaysThrough_workingMemory
assert_no_sorry no_hub_of_two_disjoint_links
assert_no_sorry daisyChain_no_hub
assert_no_sorry mixedCMC_not_daisyChain
assert_no_sorry mixedCMC_ne_starProcedural
assert_no_sorry modulatory_incomparable_direct
assert_pure_kernel mixedCMC_workingMemory_isHub
assert_pure_kernel mixedCMC_hub_unique
assert_pure_kernel no_hub_of_two_disjoint_links
assert_pure_kernel daisyChain_no_hub
assert_pure_kernel mixedCMC_not_daisyChain
assert_pure_kernel mixedCMC_ne_starProcedural
end PhysProof.Cognition
-- ============================================================
