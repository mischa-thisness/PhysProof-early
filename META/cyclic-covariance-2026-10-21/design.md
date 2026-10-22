# Cyclic covariance uniqueness

Worker: codex:cyclic-covariance, unassigned investigation, no lifecycle or publishing.
Base: 85c4d81a79765e098c7f06a4ebec0b32e4982553.
Scope: new CyclicCovariance.lean and this META directory only.

Inspected ScalarField scalarFPDomain, segalFieldFn_mem_fp, covariance and domain
preservation assumptions. The actual covariance is on an invariant finite-particle
domain and uses total whole-Fock functions, which are not globally additive.
The generic helper therefore imposes no global linearity on fields. Bounded
implementers remain continuous linear maps. Cyclicity and label-action laws are
independent premises; multiplicativity of the implementers is a conclusion.

Mathlib's ContinuousLinearMap.ext_on gives equality from dense-span agreement.
The new algebraic step is invariant-domain word induction. The physics worker
owns Fock cyclicity, foundations owns the Poincare label action law, and root owns
any later exact-statement retirement. No source axiom is retired in this leaf.

The final multiplication theorem is stronger than the initial plan: no U(D)⊆D
premise is needed. Each implementer maps a source word to its explicit transformed
word; this word belongs to D because the fields preserve D. Applying the next
implementer is consequently legitimate without assuming global domain preservation.

Controls: a coordinate-swap field on complex two-space has a cyclic vacuum;
first-coordinate projection counterexamples prove the roles of intertwining and
density. Pure-kernel guards cover all thirteen principal proofs and controls.

Build attempts: 01 core pass; 02 control definition required noncomputable plus
unused-binder cleanup; 03 all controls pass; 04 stronger word-map proof needed
function extensionality for the label map (strict guard correctly rejected the
unfinished elaboration); 05 final stronger theorem and all controls pass. Every
attempt log is retained losslessly, including failures.
