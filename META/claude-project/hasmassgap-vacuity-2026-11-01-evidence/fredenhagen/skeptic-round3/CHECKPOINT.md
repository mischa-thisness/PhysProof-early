# Skeptic round 3: abstract Fredenhagen theorem — checkpoint log
Started 2026-11-06 21:29 MST. Subject: ../ (FredenhagenCore … FredenhagenFinal). Sources copied to src/
(sha256 in src.sha256), compiled into an initially empty build/ against main's oleans (build.sh).

## F1 (21:32) Recompile, first three modules
FredenhagenCore, Fredenhagen, FredenhagenOperator: exit 0 from empty build dir. Every #print axioms
in them reads [propext, Classical.choice, Quot.sound] (logs/*.out). Rest of the chain still compiling.

## F2 (21:33) Paper read (fredenhagen-1985.pdf, pp. 461-463)
Theorem: ℋ Hilbert, H selfadjoint, sp H ⊂ {0} ∪ [m,∞), m>0, Ω the unique normalized eigenvector of H
with eigenvalue 0, A,B bounded, [e^{iHt}Ae^{-iHt},B]=0 for |t| ≤ τ, τ>0. Then
|(Ω,ABΩ) − (Ω,AΩ)(Ω,BΩ)| ≤ e^{−mτ}{‖A*Ω‖‖BΩ‖‖AΩ‖‖B*Ω‖}^{1/2}.
Commutation is on the CLOSED interval |t| ≤ τ in the statement (proof text says boundary values
coincide for |Re z| ≤ τ, cut plane uses |Re z| < τ).

## F3 (21:36) Full recompile: all 11 modules exit 0 (logs/build-main.log)
94 `#print axioms` lines across logs/*.out, all exactly [propext, Classical.choice, Quot.sound]
(92 on one line, 2 wrapped). Only warnings: 4 deprecations in L3_Rate.lean. No sorry, native_decide,
axiom, extern, unsafe in sources (only `allowUnsafeReducibility` for local reducible attributes,
which the kernel ignores). Census: closure of fredenhagen_1985 = 48696 names; 14 hits in
FreeScalarComplexTimeCorrelation (symbol/cutoff lemmas), 0 Fock; detector control fires (298).
Colleague's "94 prints, 0 nonstandard" reproduced.
