# U61 PhysProof/Validation/QuantumGravity — progress

DONE:
- context: CLAUDE.md core principles, PROTOCOLS 1-60, WITNESS-DEPTH, Measurement/TestablePrediction scaffold
- unit-wide: 0 sorrys, 0 axioms, 0 native_decide, 0 impure census entries, 0 .sorry-db records (all pure kernel — no axiom-hygiene findings expected)
- BekensteinTest.lean (521 lines) — 4 findings (001-004)

NEXT: BenincasaDowkerTest.lean

OPEN QUESTIONS:
- Do the other 10 files use real derived theoretical bounds or [0,100]-style windows? (falsifiability pattern check)

- BenincasaDowkerTest.lean (402 lines) — findings 005-007 (BD2010 full text extracted to agents/U61/bd2010.txt; eq.(13) is the ground truth, no Table I exists)
NEXT: BoussoBoundTest.lean
- BoussoBoundTest.lean (774 lines) — findings 008-011 (Egan-Lineweaver full text at agents/U61/el2010.txt)
NEXT: GravEntanglementTest.lean
- GravEntanglementTest.lean (575 lines) — findings 012-013; numerics of bmvNewtonianPhase_derived (0.50632) and bmvDifferentialPhase_derived (0.31394) INDEPENDENTLY RECOMPUTED and correct
NEXT: GravitonDispersionTest.lean
- GravitonDispersionTest.lean (387 lines) — findings 014-016
NEXT: ImmirziBarberoTest.lean
- ImmirziBarberoTest.lean (475 lines) — findings 017-018; all transcendental brackets INDEPENDENTLY RECOMPUTED and correct (gamma_D=0.123638, gamma_ABCK=0.127384, gamma_M=0.23753)
NEXT: LoopQuantumCosmologyBounceTest.lean
- LoopQuantumCosmologyBounceTest.lean (504 lines) — findings 019-021; all numerics recomputed OK (rho_c=0.409223, area gap=5.169981)
NEXT: LorentzViolationGRBTest.lean (baseline unused-hyp lead at :227)
- LorentzViolationGRBTest.lean (498 lines) — findings 022-024. BASELINE LEAD RESOLVED: livDispersion_deviation_antitone "unused (3/6) hE,h1,h12" is a DETECTOR FALSE POSITIVE — probe2.lean refutes the hypothesis-free statement (E=1, E_QG1=-1, E_QG2=1); `gcongr` consumes the binders without naming them textually.
NEXT: MyrheimMeyerTest.lean
- MyrheimMeyerTest.lean (612 lines) — findings 025 (CRITICAL: mmRatio is the WRONG closed form; Gamma(d/2)->Gamma(d-1), Gamma(3d/2)->Gamma(2d-1), agreeing only at d=2; Monte Carlo confirms f(4)=1/20 not 1/60), 026, 027
NEXT: MyrheimMeyerHighDimTest.lean (expect propagation of 025)
- MyrheimMeyerHighDimTest.lean (729 lines) — findings 028-033. CRITICAL propagation of 025 CONFIRMED FROM THE CITED SOURCE: WebFetch of ar5iv gr-qc/0207103 (Reid 2003, cited by this very file) states verbatim `f(d) = <S_2>/<N>^2 = Gamma(d+1)Gamma(d/2)/(4 Gamma(3d/2))` — same normalisation the file uses, different closed form. Exact correct values recomputed: f(5)=64/3003, f(6)=1/112, f(7)=512/138567. Citation fabrications verified by WebFetch (arXiv 2007.03835 = Kambor & Nomaan 2020, NOT Eichhorn-Mizera-Surya 2017; BHS gr-qc/0605006 has no f(d); Reid tests d=2,3,4 only).
NEXT: SpinNetworkTest.lean (last file)
- SpinNetworkTest.lean (480 lines) — findings 034-041. Meissner root INDEPENDENTLY RECOMPUTED: bisection on sum_{k>=1} 2 exp(-2 pi g sqrt(k(k+2))/2) = 1 gives g = 0.23753295796592067, matching the file's quoted digits exactly; ABCK ln2/(pi sqrt3) = 0.12738402 confirmed; the "would become ~2.77" claim confirmed (2.7726). Citations checked by WebFetch (gr-qc/9602046 = "Quantum Theory of Gravity I: Area Operators" — dashboard link CORRECT; gr-qc/9711031 = volume operators only — Measurement source WRONG).
- unit-wide close: 0 axioms, 0 sorrys, 0 .sorry-db records, 0 census impure entries CONFIRMED; guards present only in GravEntanglementTest + LorentzViolationGRBTest (finding 042); no Mathlib or peer-library (physlib/OSforGFF/gaussian-field/bochner) overlap.
- findings 042 (missing guards) + 043 (THE bridge theorem, probe5.lean, PROVED pure kernel).
NEXT: none — unit complete.
