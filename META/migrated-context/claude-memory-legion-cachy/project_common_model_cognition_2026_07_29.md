---
name: common_model_cognition_2026_07_29
description: "s763 — CMCB corpus compiled into Foundations/Cognition/ (6 modules); the headline is that all 9 architectural claims proved while 4 of 6 quantitative claims needed correcting, and A2 is the only AWARENESS condition with zero arrivals in the literature"
metadata: 
  node_type: memory
  type: project
  originSessionId: eb47d0b1-cae1-443d-a73f-ab2987512ac9
  modified: 2026-07-30T02:53:59.988Z
---

**s763** (2026-07-29) — ingested the **Common Model of Cognition Bulletin**
(Carleton OJS, `ojs.library.carleton.ca/index.php/cmcb`, three issues reprinting
the 2013/2017/2018 AAAI-BICA symposia). Six new modules in
`PhysProof/Foundations/Cognition/` + `Validation/CognitiveArchitectureTest.lean`
+ `Metatheory/CommonModelCompiled.lean`, and the paper
`Papers/common-model/` live at `/common-model`.

**The headline finding, reusable as a method result:** sorting twenty claims by
register gave **9 provenInHouse / 4 correctedInHouse / 2 empiricallyAnchored /
1 notFinitelyTestable / 3 permanentGap / 1 openElsewhere** — and *all nine
architectural claims proved while four of six quantitative claims needed
correcting*. Every correction came from recomputing a number the authors had
printed. **A consensus literature reasons carefully about structure and carries
its arithmetic loosely** — the reverse of what a formalizer expects. Why: the
number is usually not the point of the sentence it appears in.

**Why this matters for AWARENESS.** Reading eleven papers back against A1–A4:
A1 has **four** independent arrivals, A3 four, A4 five, **A2 zero**. The corpus
prices cognition in seconds, chunks and vector dimensions, never in joules.
So **A2 thermodynamic grounding is the condition carrying new content**, not the
redundant one — the strongest external evidence the four conditions are not
idiosyncratic, and Bello & Bringsjord's self-relation-vs-self-representation
inequivalence is a *better* argument for A1's choice than the AWARENESS paper
gives. Scope is restricted in-module to the eleven papers read; the
free-energy-minimization CMC realization (arXiv 2310.15177) is the paper most
likely to refute the census and is named in the journal Literature section.

**Next step that exists and was not built:** an A2 *constraint in CogArch-ADL's
own syntax* (`constraint … is { assert … when … }`, Romero CMCB 1(3) 788–796).
`finitePrecision_finite_net` + `landauer_brain_ceiling_bracket` are the content;
Larue's reward-from-self-measured-cost is the substitution site. Small and
buildable — would make the A2 gap constructive rather than observed.

**Cross-anchor reuse that paid out:** `Foundations/ProofEconomy/Pipeline.lean`
(built s738 for Tao's proof-digestion argument) applies **unmodified** to the
cognitive cycle — A3 parallelism + A4 serial ~50 ms selection is a parallel
supply feeding a serial selector, giving a 20 Hz ceiling on deliberate acts
invariant under arbitrary module parallelism. Zero new mathematics. This is the
in-house construction charter paying out across domains.

Related: [[docstring_is_a_proposition]], [[lean_deriving_beq_lawfulbeq_trap]],
[[awareness_rich_witness_grade]], [[proof_indigestion_tao_icm]]
