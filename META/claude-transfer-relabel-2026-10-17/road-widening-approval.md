# Approval record: widening road-2026-10-13-001 to every even torus

**Decision.** Mischa approved widening `road-2026-10-13-001` (reflection
positivity for the actual SU(2) Wilson–Gibbs measure) from the side-4,
d = L = 4 torus to every even torus, which is what units C0, C1 and C2 cover.

**Where and when.** Claude project thread "Codex and Gemini activity check",
2026-10-17 16:48:49 UTC. The question asked was: "Record your yes for widening
the reflection-positivity road from side 4 to every even torus? Yes
(recommended: the review found the maths sound) / No". Mischa's answer:
"1. yes".

**Context.** The widening landed before any approval existed: Gemini commit
`921fe41ac` (2026-10-14) added C0 to C2 and marked C0 landed, `c6576b088` and
`e62df7eaa` (2026-10-15) landed C1 and C2 and marked the road landed. A
read-only review on 2026-10-17 (`META/claude-project/gemini-wilson-review-2026-10-17.md`)
found the mathematics of C0 to C2 sound: site reflection positivity for every
d, L = 2m and real β; link reflection positivity for β ≥ 0; and the SU(2) box
W(1,1)^(I·J) ≤ W(I,J), 0 < W(I,J) for I, J ≤ 2m at β > 0, which stays clear
of the side-4 W(5,5) evidence-grade falsifier. This record supplies the
missing authority; it does not change any statement.

**Same exchange.** Renaming the public declarations that overclaim
(`wilsonTransferKernel_*`, `fluctuationProj`,
`openHalvesBlock_heatBath_squareRoot`) was answered "later": after the
docstring correction branch `claude/transfer-relabel-2026-10-17` is
integrated.

**For the integrator.** `.roads.json` is integrator-owned; cite this file as
the authority for C0 to C2 when updating the road entry.
