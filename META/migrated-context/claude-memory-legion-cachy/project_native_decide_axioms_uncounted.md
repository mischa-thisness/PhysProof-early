---
name: native_decide_axioms_uncounted
description: "s787 — generated _native.native_decide.ax_* axioms never appear in the 163-axiom census; it_from_bit carries 22, rich AWARENESS 29, declared AWARENESS 0"
metadata: 
  node_type: memory
  type: project
  originSessionId: 7fdd4ec3-f2df-4052-9545-1a6e4ae3f9f0
  modified: 2026-08-03T20:42:56.665Z
---

PhysProof has **two disjoint axiom censuses and neither sees the other's set.**

`.axiom-stratification.json` counts 163 **source-level** `axiom` declarations
(levels 2/3/4/5 = 53/28/81/1). `scripts/detect-kernel-trust-extension.py` counts
106 **escape sites** (104 `native_decide` + 2 `implemented_by`). Neither reports
what `#print axioms` actually returns, and on this toolchain `native_decide`
generates a **named per-use axiom** — `Foo._native.native_decide.ax_1_N` — rather
than the single `Lean.ofReduceBool` the detector's methodology was written
against. So the generated axioms appear in **no** census.

Measured s787 (`lake env lean` on a scratch `#print axioms` probe):

| declaration | axioms |
|---|---|
| `it_from_bit` | 26 = kernel 3 + **23 generated** |
| `physproof_isAwareRich` (s706 rich grade) | 33 = kernel 3 + **30 generated** |
| `physproof_isAware` (declared grade) | 3 — **pure** |
| `physproof_isAware_unconditional` | 3 — **pure** |
| `kernel_simulable_by_bf` | 4 (and lacks `Classical.choice`) |
| `K_hasGap_bounded` | 1 generated, **no kernel axioms at all** |

**Counting warning:** read these off `Lean.collectAxioms`, not off eyeballing a
`#print axioms` list — the generated names sort lexicographically
(`ax_1_1, ax_1_10, …, ax_1_2`) and are trivially miscounted by hand. The s787
commit message `340ee114c` says 25/22 for `it_from_bit`; the metaprogram says
26/23, and the metaprogram is right.

**FINAL s787 STATE: 341/363 pure (93.9%), ZERO compiler-trusted.** The five that
were (it_from_bit + four in `Awareness/Rich.lean`) were all retired the same
session — see [[stated_reasons_are_the_target]]. `it_from_bit` 26 axioms
-> 3; `physproof_isAwareRich` 33 -> 3. The remaining 22 carry project axioms or
permanent-by-design sorrys, 16 of which are supposed to be there. The
source-level detector's "7 of 19 anchors transitive-possible" and "23.2% of
modules compiler-trusted" are **import-graph upper bounds** and badly overstate
the real closure — always confirm with `collectAxioms` before quoting them.

Two consequences worth remembering:

1. **The witness-depth ordering and the trust ordering run opposite ways.** The
   paper's `declared_strictly_below_rich` makes the rich grade strictly stronger
   in witness depth. In trust base it is strictly *weaker*: declared is
   kernel-pure, rich carries 26 generated axioms. Both facts are true; they are
   different axes and should be stated together.
2. **`ItFromBit.lean`'s module docstring calls it "a complete, kernel-checked
   theorem".** That is false as written. The neighbouring "zero sorrys and zero
   local axioms *in this file*" is true and carefully hedged — the falsehood is
   only in the whole-chain claim.

**How to apply:** the tool that settles any "is X axiom-free?" question is
`assert_pure_kernel` (`PhysProof/Util/AssertPureKernel.lean`, 265 uses) — it
fails the *build* unless the closure is exactly {propext, Classical.choice,
Quot.sound}. Prefer adding that guard over asserting purity in a docstring; a
docstring is checked by nothing. Probe ad-hoc with a scratch file + `lake env
lean` (no rebuild needed when oleans are current).

Cheap wins exist: a `native_decide` whose goal is small closed-form arithmetic
is usually kernel-reducible by plain `decide` — s787 retired
`tenRep_dim` (`Nat.choose 5 2 = 10`) and `triangleAdmissible_singlet` this way,
both to **zero** axioms. Note `norm_num` does *not* close `Nat.choose` goals.

Related: [[rigor_detector_suite]], [[awareness_rich_witness_grade]].
